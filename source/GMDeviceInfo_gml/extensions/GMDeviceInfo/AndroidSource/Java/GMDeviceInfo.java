package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.records.*;

import android.app.Activity;
import android.app.ActivityManager;
import android.app.GameManager;
import android.app.GameState;
import android.app.UiModeManager;
import android.content.BroadcastReceiver;
import android.content.ComponentCallbacks2;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.res.Configuration;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.PerformanceHintManager;
import android.os.PowerManager;
import android.os.Process;
import android.util.Log;
import android.view.DisplayCutout;
import android.view.View;
import android.view.WindowInsets;

import java.io.BufferedReader;
import java.io.FileReader;
import java.util.HashMap;

/**
 * GMDeviceInfo for Android: battery (ACTION_BATTERY_CHANGED, BatteryManager), Battery Saver (PowerManager), thermal
 * status and headroom (PowerManager, API 29 / 30), memory (ActivityManager, /proc/self/statm) and memory warnings
 * (ComponentCallbacks2.onTrimMemory / onLowMemory), safe area (WindowInsets / DisplayCutout), game mode and game
 * state (GameManager, API 31 / 33), performance hints (ADPF PerformanceHintManager, API 31).
 *
 * Mirrors the desktop / iOS core (src/native/di_core.cpp): one listener per kind, the battery and thermal listeners
 * are called right away, simulations override the real values until device_info_simulate_clear().
 * Every callback goes through GMFunction.call() (queued, delivered on the game thread by ExtensionCore).
 */
public class GMDeviceInfo extends GMDeviceInfoInternal {
    private static final String TAG = "GMDeviceInfo";
    private static final String VERSION = "1.1.0";

    // DeviceBatteryState / DevicePowerSource / DeviceMemoryPressure / DeviceInfoError values
    private static final int BS_UNKNOWN = 0, BS_DISCHARGING = 1, BS_CHARGING = 2, BS_FULL = 3, BS_NOT_CHARGING = 4, BS_NO_BATTERY = 5;
    private static final int PS_UNKNOWN = 0, PS_BATTERY = 1, PS_MAINS = 2, PS_USB = 3, PS_WIRELESS = 4, PS_DOCK = 5;
    private static final int MP_UNKNOWN = -1, MP_NORMAL = 0, MP_WARNING = 1, MP_CRITICAL = 2;
    private static final int OK = 0, UNSUPPORTED = -1, INVALID_ARGUMENT = -2, NO_SESSION = -3, FAILED = -4;
    private static final int GM_UNKNOWN = -1;

    private final Object lock = new Object();

    private GMFunction batteryCb, thermalCb, memoryCb, powerCb;

    private boolean simBattery, simThermal, simMemory;
    private DeviceBatteryInfo simB;
    private int simThermalState, simPressure;
    private boolean simPower, simPowerSaver;
    private int simGameMode = GM_UNKNOWN;

    private DeviceBatteryInfo lastB;
    private DeviceThermalInfo lastT;
    private DevicePowerInfo lastP;

    private BroadcastReceiver batteryReceiver;
    private ComponentCallbacks2 memoryCallbacks;
    private Object thermalListener; // PowerManager.OnThermalStatusChangedListener (API 29+)
    private HandlerThread pollThread;
    private Handler pollHandler;

    private DeviceInfo device;

    // getThermalHeadroom() answers NaN when called again within about a second (whatever the forecast): one real call
    // per 1.1 s at most, and the last value of each forecast for calls in between
    private final HashMap<Integer, Float> headroomByForecast = new HashMap<>();
    private long headroomTime = 0;

    // ADPF performance hint session (API 31+): android.os.PerformanceHintManager.Session, kept as Object so the class
    // loads on older Android
    private Object perfSession;

    // ---------------------------------------------------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------------------------------------------------

    private static Context context() {
        Activity a = RunnerActivity.CurrentActivity;
        return a != null ? a.getApplicationContext() : null;
    }

    private static Intent batteryIntent(Context ctx) {
        try {
            return ctx.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
        } catch (Exception e) {
            return null;
        }
    }

    private static double readAppResident() {
        try (BufferedReader r = new BufferedReader(new FileReader("/proc/self/statm"))) {
            String[] parts = r.readLine().trim().split("\\s+");
            return Long.parseLong(parts[1]) * 4096.0;
        } catch (Exception e) {
            return -1;
        }
    }

    private static DeviceBatteryInfo unknownBattery() {
        return new DeviceBatteryInfo(false, -1, BS_UNKNOWN, PS_UNKNOWN, false, false, false, -1, -1, 0, false, false);
    }

    private static int pct(double level) { return level < 0 ? -1 : (int) Math.round(level * 100.0); }

    private static boolean batteryDiffers(DeviceBatteryInfo a, DeviceBatteryInfo b) {
        return a.supported() != b.supported() || a.state() != b.state() || a.source() != b.source() || a.plugged() != b.plugged()
                || a.low_power_mode() != b.low_power_mode() || a.simulated() != b.simulated() || Math.abs(pct(a.level()) - pct(b.level())) >= 1;
    }

    private static boolean thermalDiffers(DeviceThermalInfo a, DeviceThermalInfo b) {
        if (a.supported() != b.supported() || a.state() != b.state() || a.simulated() != b.simulated()) return true;
        if ((a.headroom() < 0) != (b.headroom() < 0)) return true;
        return a.headroom() >= 0 && Math.abs(a.headroom() - b.headroom()) >= 0.1;
    }

    private static int mapThermalStatus(int status) {
        // PowerManager.THERMAL_STATUS_NONE 0, LIGHT 1, MODERATE 2, SEVERE 3, CRITICAL 4, EMERGENCY 5, SHUTDOWN 6
        if (status <= 0) return 0;
        if (status <= 2) return 1;
        if (status == 3) return 2;
        return 3;
    }

    private static int trimToPressure(int level) {
        switch (level) {
            case ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL:
            case ComponentCallbacks2.TRIM_MEMORY_COMPLETE:
                return MP_CRITICAL;
            case ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN:
                return MP_UNKNOWN; // not a memory warning: the game went to the background
            default:
                return MP_WARNING; // RUNNING_MODERATE, RUNNING_LOW, BACKGROUND, MODERATE
        }
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Readings
    // ---------------------------------------------------------------------------------------------------------------

    // Each reading asks the system several times over Binder (about 0.6 to 2.5 ms on the emulator): keep it for a moment.
    // The broadcast receiver and the thermal listener drop the copies when something changes.
    private static final long BATTERY_CACHE_MS = 250, THERMAL_CACHE_MS = 250, MEMORY_CACHE_MS = 200;
    private DeviceBatteryInfo cachedB;
    private DeviceThermalInfo cachedT;
    private DeviceMemoryInfo cachedM;
    private long cachedBTime, cachedTTime, cachedMTime;
    private int lowRam = -1; // ActivityManager.isLowRamDevice() never changes

    private void dropCaches() {
        synchronized (lock) {
            cachedB = null;
            cachedT = null;
        }
    }

    private DeviceBatteryInfo readBattery() {
        long now = android.os.SystemClock.uptimeMillis();
        synchronized (lock) {
            if (cachedB != null && now - cachedBTime < BATTERY_CACHE_MS) return cachedB;
        }
        DeviceBatteryInfo b = readBatteryNow();
        synchronized (lock) {
            cachedB = b;
            cachedBTime = now;
        }
        return b;
    }

    private DeviceThermalInfo readThermal() {
        long now = android.os.SystemClock.uptimeMillis();
        synchronized (lock) {
            if (cachedT != null && now - cachedTTime < THERMAL_CACHE_MS) return cachedT;
        }
        DeviceThermalInfo t = readThermalNow();
        synchronized (lock) {
            cachedT = t;
            cachedTTime = now;
        }
        return t;
    }

    private DeviceBatteryInfo readBatteryNow() {
        Context ctx = context();
        if (ctx == null) return unknownBattery();
        Intent i = batteryIntent(ctx);
        PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
        boolean lpm = pm != null && pm.isPowerSaveMode();
        if (i == null) return new DeviceBatteryInfo(false, -1, BS_UNKNOWN, PS_UNKNOWN, false, lpm, pm != null, -1, -1, 0, false, false);

        boolean present = i.getBooleanExtra(BatteryManager.EXTRA_PRESENT, true);
        int plugged = i.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0);
        int source;
        if ((plugged & BatteryManager.BATTERY_PLUGGED_WIRELESS) != 0) source = PS_WIRELESS;
        else if ((plugged & BatteryManager.BATTERY_PLUGGED_AC) != 0) source = PS_MAINS;
        else if ((plugged & BatteryManager.BATTERY_PLUGGED_USB) != 0) source = PS_USB;
        else if ((plugged & 8) != 0 /* BATTERY_PLUGGED_DOCK, API 33 */) source = PS_DOCK;
        else source = PS_BATTERY;
        if (!present)
            return new DeviceBatteryInfo(true, -1, BS_NO_BATTERY, plugged != 0 ? source : PS_MAINS, false, lpm, pm != null, -1, -1, 0, false, false);

        int levelRaw = i.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
        int scale = i.getIntExtra(BatteryManager.EXTRA_SCALE, -1);
        double level = (levelRaw >= 0 && scale > 0) ? Math.min(1.0, (double) levelRaw / scale) : -1;

        int status = i.getIntExtra(BatteryManager.EXTRA_STATUS, BatteryManager.BATTERY_STATUS_UNKNOWN);
        int state;
        switch (status) {
            case BatteryManager.BATTERY_STATUS_CHARGING: state = BS_CHARGING; break;
            case BatteryManager.BATTERY_STATUS_FULL: state = plugged != 0 ? BS_FULL : BS_DISCHARGING; break;
            case BatteryManager.BATTERY_STATUS_DISCHARGING:
            case BatteryManager.BATTERY_STATUS_NOT_CHARGING: state = plugged != 0 ? BS_NOT_CHARGING : BS_DISCHARGING; break;
            default: state = plugged != 0 ? BS_UNKNOWN : BS_DISCHARGING; break;
        }
        if (state == BS_DISCHARGING) source = PS_BATTERY;

        int temp = i.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Integer.MIN_VALUE);
        boolean hasTemp = temp != Integer.MIN_VALUE && temp > -500;

        double toFull = -1;
        if (state == BS_CHARGING && Build.VERSION.SDK_INT >= 28) {
            BatteryManager bm = (BatteryManager) ctx.getSystemService(Context.BATTERY_SERVICE);
            if (bm != null) {
                long ms = bm.computeChargeTimeRemaining();
                if (ms > 0) toFull = Math.floor(ms / 1000.0);
            }
        }
        boolean isPlugged = state == BS_CHARGING || state == BS_FULL || state == BS_NOT_CHARGING;
        return new DeviceBatteryInfo(true, level, state, source, isPlugged, lpm, pm != null, -1, toFull,
                hasTemp ? temp / 10.0 : 0, hasTemp, false);
    }

    private DeviceThermalInfo readThermalNow() {
        Context ctx = context();
        double temp = 0;
        boolean hasTemp = false;
        if (ctx != null) {
            Intent i = batteryIntent(ctx);
            if (i != null) {
                int t = i.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Integer.MIN_VALUE);
                if (t != Integer.MIN_VALUE && t > -500) { temp = t / 10.0; hasTemp = true; }
            }
        }
        if (ctx == null || Build.VERSION.SDK_INT < 29)
            return new DeviceThermalInfo(false, -1, -1, -1, temp, hasTemp, false);
        PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
        if (pm == null) return new DeviceThermalInfo(false, -1, -1, -1, temp, hasTemp, false);
        int status = pm.getCurrentThermalStatus();
        double head = -1;
        if (Build.VERSION.SDK_INT >= 30) head = headroom(pm, 10);
        return new DeviceThermalInfo(true, mapThermalStatus(status), status, head, temp, hasTemp, false);
    }

    private double headroom(PowerManager pm, int forecast) {
        if (Build.VERSION.SDK_INT < 30 || pm == null) return -1;
        synchronized (lock) {
            long now = System.currentTimeMillis();
            if (now - headroomTime >= 1100) {
                headroomTime = now;
                float h = -1f;
                try {
                    h = pm.getThermalHeadroom(forecast);
                } catch (Exception e) {
                    Log.w(TAG, "getThermalHeadroom: " + e);
                }
                headroomByForecast.put(forecast, (Float.isNaN(h) || h < 0) ? -1f : h);
            }
            Float v = headroomByForecast.get(forecast);
            return v != null ? v : -1;
        }
    }

    private static int readGameMode(Context ctx) {
        if (ctx == null || Build.VERSION.SDK_INT < 31) return GM_UNKNOWN;
        try {
            GameManager gm = ctx.getSystemService(GameManager.class);
            return gm != null ? gm.getGameMode() : GM_UNKNOWN;
        } catch (Exception e) {
            return GM_UNKNOWN;
        }
    }

    private static PerformanceHintManager hintManager(Context ctx) {
        if (ctx == null || Build.VERSION.SDK_INT < 31) return null;
        try {
            return ctx.getSystemService(PerformanceHintManager.class);
        } catch (Exception e) {
            return null;
        }
    }

    private DevicePowerInfo readPower() {
        Context ctx = context();
        PowerManager pm = ctx != null ? (PowerManager) ctx.getSystemService(Context.POWER_SERVICE) : null;
        boolean saverSupported = pm != null;
        boolean saver = pm != null && pm.isPowerSaveMode();
        synchronized (lock) {
            if (simBattery && !simPower) saver = simB.low_power_mode(); // the power saver follows a simulated battery
        }
        int mode = readGameMode(ctx);
        PerformanceHintManager hm = hintManager(ctx);
        long rate = hm != null && Build.VERSION.SDK_INT >= 31 ? hm.getPreferredUpdateRateNanos() : -1;
        boolean hint = rate > 0; // -1 when the device has no ADPF support
        boolean active;
        boolean sim, simSaver;
        int simMode;
        synchronized (lock) {
            active = perfSession != null;
            sim = simPower;
            simSaver = simPowerSaver;
            simMode = simGameMode;
        }
        if (sim) {
            saverSupported = true;
            saver = simSaver;
            mode = simMode;
        }
        return new DevicePowerInfo(saverSupported, saver, mode, ctx != null && Build.VERSION.SDK_INT >= 33, hint, active,
                hint ? rate / 1000.0 : -1, sim);
    }

    private static boolean powerDiffers(DevicePowerInfo a, DevicePowerInfo b) {
        return a.power_saver_supported() != b.power_saver_supported() || a.power_saver() != b.power_saver()
                || a.game_mode() != b.game_mode() || a.simulated() != b.simulated();
    }

    private ActivityManager.MemoryInfo memoryInfo(Context ctx) {
        if (ctx == null) return null;
        ActivityManager am = (ActivityManager) ctx.getSystemService(Context.ACTIVITY_SERVICE);
        if (am == null) return null;
        ActivityManager.MemoryInfo mi = new ActivityManager.MemoryInfo();
        am.getMemoryInfo(mi);
        return mi;
    }

    private DeviceMemoryInfo readMemory() {
        long now = android.os.SystemClock.uptimeMillis();
        DeviceMemoryInfo m;
        synchronized (lock) {
            m = (cachedM != null && now - cachedMTime < MEMORY_CACHE_MS) ? cachedM : null;
        }
        if (m == null) {
            m = readMemoryNow();
            synchronized (lock) {
                cachedM = m;
                cachedMTime = now;
            }
        }
        synchronized (lock) {
            if (simMemory)
                return new DeviceMemoryInfo(m.total(), m.available(), m.app_used(), m.app_available(), simPressure, simPressure == MP_CRITICAL, m.low_ram_device());
        }
        return m;
    }

    private DeviceMemoryInfo readMemoryNow() {
        Context ctx = context();
        double used = readAppResident();
        Runtime rt = Runtime.getRuntime();
        double javaLeft = (double) rt.maxMemory() - (double) (rt.totalMemory() - rt.freeMemory());
        ActivityManager.MemoryInfo mi = memoryInfo(ctx);
        if (mi == null) return new DeviceMemoryInfo(-1, -1, used, javaLeft, MP_UNKNOWN, false, false);
        ActivityManager am = (ActivityManager) ctx.getSystemService(Context.ACTIVITY_SERVICE);
        int pressure = mi.lowMemory ? MP_CRITICAL : (mi.availMem < mi.threshold * 2 ? MP_WARNING : MP_NORMAL);
        boolean low = mi.lowMemory;
        if (lowRam < 0) lowRam = (am != null && am.isLowRamDevice()) ? 1 : 0;
        return new DeviceMemoryInfo((double) mi.totalMem, (double) mi.availMem, used, javaLeft, pressure, low, lowRam == 1);
    }

    private DeviceBatteryInfo batteryNow() {
        synchronized (lock) {
            if (simBattery) return simB;
        }
        return readBattery();
    }

    private DeviceThermalInfo thermalNow() {
        DeviceThermalInfo t = readThermal();
        synchronized (lock) {
            if (simThermal) return new DeviceThermalInfo(t.supported(), simThermalState, simThermalState, -1, t.temperature(), t.has_temperature(), true);
        }
        return t;
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Delivery
    // ---------------------------------------------------------------------------------------------------------------

    private void deliverBattery(boolean force) {
        DeviceBatteryInfo b = batteryNow();
        GMFunction fn;
        synchronized (lock) {
            if (batteryCb == null) return;
            if (!force && (lastB == null || !batteryDiffers(b, lastB))) return; // null: the listen call sends the first one
            lastB = b;
            fn = batteryCb;
        }
        fn.call(b);
    }

    private void deliverThermal(boolean force) {
        DeviceThermalInfo t = thermalNow();
        GMFunction fn;
        synchronized (lock) {
            if (thermalCb == null) return;
            if (!force && (lastT == null || !thermalDiffers(t, lastT))) return;
            lastT = t;
            fn = thermalCb;
        }
        fn.call(t);
    }

    private void deliverPower(boolean force) {
        synchronized (lock) {
            if (powerCb == null) return;
        }
        DevicePowerInfo p = readPower();
        GMFunction fn;
        synchronized (lock) {
            if (powerCb == null) return;
            if (!force && (lastP == null || !powerDiffers(p, lastP))) return;
            lastP = p;
            fn = powerCb;
        }
        fn.call(p);
    }

    private void deliverMemory(int pressure, String source, int platformLevel, boolean simulated) {
        GMFunction fn;
        synchronized (lock) {
            if (memoryCb == null) return;
            if (!simulated && simMemory) return;
            fn = memoryCb;
        }
        ActivityManager.MemoryInfo mi = memoryInfo(context());
        fn.call(new DeviceMemoryEvent(pressure, source, platformLevel, mi != null ? (double) mi.availMem : -1, readAppResident(), simulated));
    }

    private void ensureStarted() {
        Context ctx = context();
        if (ctx == null) return;
        synchronized (lock) {
            if (batteryReceiver == null) {
                batteryReceiver = new BroadcastReceiver() {
                    @Override
                    public void onReceive(Context c, Intent intent) {
                        dropCaches();
                        deliverBattery(false);
                        deliverThermal(false); // the battery temperature is part of the thermal info
                        deliverPower(false); // ACTION_POWER_SAVE_MODE_CHANGED
                    }
                };
                IntentFilter f = new IntentFilter(Intent.ACTION_BATTERY_CHANGED);
                f.addAction(PowerManager.ACTION_POWER_SAVE_MODE_CHANGED);
                f.addAction(Intent.ACTION_POWER_CONNECTED);
                f.addAction(Intent.ACTION_POWER_DISCONNECTED);
                try {
                    if (Build.VERSION.SDK_INT >= 33) ctx.registerReceiver(batteryReceiver, f, Context.RECEIVER_EXPORTED);
                    else ctx.registerReceiver(batteryReceiver, f);
                } catch (Exception e) {
                    Log.w(TAG, "battery receiver: " + e);
                }
            }
            if (memoryCallbacks == null) {
                memoryCallbacks = new ComponentCallbacks2() {
                    @Override
                    public void onTrimMemory(int level) {
                        int p = trimToPressure(level);
                        if (p != MP_UNKNOWN) deliverMemory(p, "onTrimMemory", level, false);
                    }

                    @Override
                    public void onLowMemory() { deliverMemory(MP_CRITICAL, "onLowMemory", 80, false); }

                    @Override
                    public void onConfigurationChanged(Configuration c) {}
                };
                ctx.registerComponentCallbacks(memoryCallbacks);
            }
            if (thermalListener == null && Build.VERSION.SDK_INT >= 29) {
                PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
                if (pm != null) {
                    PowerManager.OnThermalStatusChangedListener l = status -> { dropCaches(); deliverThermal(false); };
                    try {
                        pm.addThermalStatusListener(ctx.getMainExecutor(), l);
                        thermalListener = l;
                    } catch (Exception e) {
                        Log.w(TAG, "thermal listener: " + e);
                    }
                }
            }
            // the headroom and the game mode have no listener: read them every 2 s while someone listens
            if (pollThread == null) {
                pollThread = new HandlerThread("GMDeviceInfo");
                pollThread.start();
                pollHandler = new Handler(pollThread.getLooper());
                pollHandler.postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        boolean thermal, power;
                        Handler h;
                        synchronized (lock) {
                            thermal = thermalCb != null && Build.VERSION.SDK_INT >= 30;
                            power = powerCb != null;
                            h = pollHandler;
                        }
                        if (thermal) deliverThermal(false);
                        if (power) deliverPower(false);
                        if (h != null) h.postDelayed(this, 2000);
                    }
                }, 2000);
            }
        }
    }

    // ---------------------------------------------------------------------------------------------------------------
    // API
    // ---------------------------------------------------------------------------------------------------------------

    @Override
    public DeviceBatteryInfo device_info_get_battery() { return batteryNow(); }

    @Override
    public DeviceThermalInfo device_info_get_thermal() { return thermalNow(); }

    @Override
    public DeviceMemoryInfo device_info_get_memory() { return readMemory(); }

    @Override
    public DeviceInfo device_info_get_device() {
        synchronized (lock) {
            if (device != null) return device;
        }
        Context ctx = context();
        String arch = System.getProperty("os.arch", "");
        if (arch.equals("aarch64") || arch.startsWith("arm64")) arch = "arm64";
        else if (arch.startsWith("arm")) arch = "armv7";
        else if (arch.equals("i686") || arch.equals("i386") || arch.equals("x86")) arch = "x86";
        String cpu = "";
        if (Build.VERSION.SDK_INT >= 31) {
            String m = Build.SOC_MANUFACTURER, mo = Build.SOC_MODEL;
            if (m != null && !m.equals(Build.UNKNOWN)) cpu = m;
            if (mo != null && !mo.equals(Build.UNKNOWN)) cpu = cpu.isEmpty() ? mo : cpu + " " + mo;
        }
        if (cpu.isEmpty() && Build.HARDWARE != null) cpu = Build.HARDWARE;

        double total = -1;
        int form = 0;
        boolean hasBattery = false;
        if (ctx != null) {
            ActivityManager.MemoryInfo mi = memoryInfo(ctx);
            if (mi != null) total = mi.totalMem;
            UiModeManager ui = (UiModeManager) ctx.getSystemService(Context.UI_MODE_SERVICE);
            if (ui != null && ui.getCurrentModeType() == Configuration.UI_MODE_TYPE_TELEVISION) form = 5;
            else form = ctx.getResources().getConfiguration().smallestScreenWidthDp >= 600 ? 2 : 1;
            Intent i = batteryIntent(ctx);
            hasBattery = i != null && i.getBooleanExtra(BatteryManager.EXTRA_PRESENT, false);
        }
        String fp = Build.FINGERPRINT != null ? Build.FINGERPRINT : "";
        String hw = Build.HARDWARE != null ? Build.HARDWARE : "";
        String product = Build.PRODUCT != null ? Build.PRODUCT : "";
        boolean emulator = fp.startsWith("generic") || fp.contains("emulator") || hw.equals("goldfish") || hw.equals("ranchu")
                || product.contains("sdk_gphone") || product.startsWith("sdk") || product.contains("emulator");
        DeviceInfo d = new DeviceInfo(Build.MODEL != null ? Build.MODEL : "", Build.MANUFACTURER != null ? Build.MANUFACTURER : "",
                "Android", Build.VERSION.RELEASE != null ? Build.VERSION.RELEASE : "", Build.VERSION.SDK_INT, "",
                Runtime.getRuntime().availableProcessors(), arch, cpu, total, form, emulator, hasBattery);
        synchronized (lock) {
            device = d;
        }
        return d;
    }

    @Override
    public DeviceSafeArea device_info_get_safe_area() {
        Activity a = RunnerActivity.CurrentActivity;
        if (a == null || a.getWindow() == null) return new DeviceSafeArea(false, 0, 0, 0, 0, 0, 0);
        View v = a.getWindow().getDecorView();
        WindowInsets wi = v.getRootWindowInsets();
        double w = v.getWidth(), h = v.getHeight();
        if (wi == null) return new DeviceSafeArea(false, 0, 0, 0, 0, w, h);
        if (Build.VERSION.SDK_INT >= 30) {
            android.graphics.Insets in = wi.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
            return new DeviceSafeArea(true, in.left, in.top, in.right, in.bottom, w, h);
        }
        int l = wi.getSystemWindowInsetLeft(), t = wi.getSystemWindowInsetTop(), r = wi.getSystemWindowInsetRight(), b = wi.getSystemWindowInsetBottom();
        if (Build.VERSION.SDK_INT >= 28) {
            DisplayCutout c = wi.getDisplayCutout();
            if (c != null) {
                l = Math.max(l, c.getSafeInsetLeft());
                t = Math.max(t, c.getSafeInsetTop());
                r = Math.max(r, c.getSafeInsetRight());
                b = Math.max(b, c.getSafeInsetBottom());
            }
        }
        return new DeviceSafeArea(true, l, t, r, b, w, h);
    }

    @Override
    public double device_info_battery_level() { return batteryNow().level(); }

    @Override
    public int device_info_battery_state() { return batteryNow().state(); }

    @Override
    public boolean device_info_low_power_mode() { return batteryNow().low_power_mode(); }

    @Override
    public int device_info_thermal_state() { return thermalNow().state(); }

    @Override
    public int device_info_memory_pressure() { return readMemory().pressure(); }

    @Override
    public double device_info_memory_available() { return readMemory().available(); }

    @Override
    public DevicePowerInfo device_info_get_power() { return readPower(); }

    @Override
    public boolean device_info_power_saver() { return readPower().power_saver(); }

    @Override
    public int device_info_game_mode() { return readPower().game_mode(); }

    @Override
    public double device_info_thermal_headroom(int forecast_seconds) {
        if (forecast_seconds < 0 || forecast_seconds > 60) return -1;
        Context ctx = context();
        if (ctx == null || Build.VERSION.SDK_INT < 30) return -1;
        return headroom((PowerManager) ctx.getSystemService(Context.POWER_SERVICE), forecast_seconds);
    }

    private static boolean validTimeUs(double us) { return us >= 100.0 && us <= 1000000.0; }

    @Override
    public int device_info_perf_session_create(double target_us) {
        if (!validTimeUs(target_us)) return INVALID_ARGUMENT;
        PerformanceHintManager hm = hintManager(context());
        if (hm == null || hm.getPreferredUpdateRateNanos() <= 0) return UNSUPPORTED;
        device_info_perf_session_close();
        try {
            // the calling thread is the game thread: that is the one whose work the reports measure
            PerformanceHintManager.Session session = hm.createHintSession(new int[] { Process.myTid() }, (long) (target_us * 1000.0));
            if (session == null) return FAILED;
            synchronized (lock) {
                perfSession = session;
            }
            return OK;
        } catch (Exception e) {
            Log.w(TAG, "createHintSession: " + e);
            return FAILED;
        }
    }

    private PerformanceHintManager.Session session() {
        synchronized (lock) {
            return (PerformanceHintManager.Session) perfSession;
        }
    }

    @Override
    public int device_info_perf_report_work(double actual_us) {
        if (Build.VERSION.SDK_INT < 31) return UNSUPPORTED;
        if (!(actual_us > 0.0 && actual_us <= 60000000.0)) return INVALID_ARGUMENT;
        PerformanceHintManager.Session s = session();
        if (s == null) return hintManager(context()) == null ? UNSUPPORTED : NO_SESSION;
        try {
            s.reportActualWorkDuration((long) (actual_us * 1000.0));
            return OK;
        } catch (Exception e) {
            Log.w(TAG, "reportActualWorkDuration: " + e);
            return FAILED;
        }
    }

    @Override
    public int device_info_perf_update_target(double target_us) {
        if (Build.VERSION.SDK_INT < 31) return UNSUPPORTED;
        if (!validTimeUs(target_us)) return INVALID_ARGUMENT;
        PerformanceHintManager.Session s = session();
        if (s == null) return hintManager(context()) == null ? UNSUPPORTED : NO_SESSION;
        try {
            s.updateTargetWorkDuration((long) (target_us * 1000.0));
            return OK;
        } catch (Exception e) {
            Log.w(TAG, "updateTargetWorkDuration: " + e);
            return FAILED;
        }
    }

    @Override
    public int device_info_perf_session_close() {
        Object s;
        synchronized (lock) {
            s = perfSession;
            perfSession = null;
        }
        if (s == null) return NO_SESSION;
        try {
            ((PerformanceHintManager.Session) s).close();
        } catch (Exception e) {
            Log.w(TAG, "close hint session: " + e);
        }
        return OK;
    }

    @Override
    public int device_info_set_game_state(boolean is_loading, int mode) {
        if (mode < 0 || mode > 4) return INVALID_ARGUMENT;
        Context ctx = context();
        if (ctx == null || Build.VERSION.SDK_INT < 33) return UNSUPPORTED;
        try {
            GameManager gm = ctx.getSystemService(GameManager.class);
            if (gm == null) return UNSUPPORTED;
            gm.setGameState(new GameState(is_loading, mode));
            return OK;
        } catch (Exception e) {
            Log.w(TAG, "setGameState: " + e);
            return FAILED;
        }
    }

    @Override
    public int device_info_power_listen(GMFunction callback) {
        GMFunction old;
        synchronized (lock) {
            old = powerCb;
            powerCb = callback;
            lastP = null;
        }
        if (old != null && old != callback) old.release();
        ensureStarted();
        deliverPower(true);
        return context() != null ? OK : UNSUPPORTED;
    }

    @Override
    public void device_info_power_unlisten() {
        GMFunction old;
        synchronized (lock) {
            old = powerCb;
            powerCb = null;
            lastP = null;
        }
        if (old != null) old.release();
    }

    @Override
    public int device_info_battery_listen(GMFunction callback) {
        GMFunction old;
        synchronized (lock) {
            old = batteryCb;
            batteryCb = callback;
            lastB = null;
        }
        if (old != null && old != callback) old.release();
        ensureStarted();
        deliverBattery(true);
        return context() != null ? OK : UNSUPPORTED;
    }

    @Override
    public void device_info_battery_unlisten() {
        GMFunction old;
        synchronized (lock) {
            old = batteryCb;
            batteryCb = null;
            lastB = null;
        }
        if (old != null) old.release();
    }

    @Override
    public int device_info_thermal_listen(GMFunction callback) {
        GMFunction old;
        synchronized (lock) {
            old = thermalCb;
            thermalCb = callback;
            lastT = null;
        }
        if (old != null && old != callback) old.release();
        ensureStarted();
        deliverThermal(true);
        return Build.VERSION.SDK_INT >= 29 ? OK : UNSUPPORTED;
    }

    @Override
    public void device_info_thermal_unlisten() {
        GMFunction old;
        synchronized (lock) {
            old = thermalCb;
            thermalCb = null;
            lastT = null;
        }
        if (old != null) old.release();
    }

    @Override
    public int device_info_memory_listen(GMFunction callback) {
        GMFunction old;
        synchronized (lock) {
            old = memoryCb;
            memoryCb = callback;
        }
        if (old != null && old != callback) old.release();
        ensureStarted();
        return context() != null ? OK : UNSUPPORTED;
    }

    @Override
    public void device_info_memory_unlisten() {
        GMFunction old;
        synchronized (lock) {
            old = memoryCb;
            memoryCb = null;
        }
        if (old != null) old.release();
    }

    @Override
    public int device_info_set_poll_interval(double seconds) {
        // Android tells us about every change: nothing to poll
        return (seconds >= 0.25 && seconds <= 60.0) ? OK : INVALID_ARGUMENT;
    }

    @Override
    public int device_info_simulate_battery(double level, int state, boolean low_power_mode) {
        if (!(level >= 0.0 && level <= 1.0) || state < 0 || state > 5) return INVALID_ARGUMENT;
        boolean plugged = state == BS_CHARGING || state == BS_FULL || state == BS_NOT_CHARGING || state == BS_NO_BATTERY;
        int source = state == BS_DISCHARGING ? PS_BATTERY : (plugged ? PS_MAINS : PS_UNKNOWN);
        synchronized (lock) {
            simBattery = true;
            simB = new DeviceBatteryInfo(true, level, state, source, plugged, low_power_mode, true, -1, -1, 0, false, true);
        }
        deliverBattery(true);
        deliverPower(false); // the power saver follows the simulated battery's low power mode
        return OK;
    }

    @Override
    public int device_info_simulate_power(boolean power_saver, int game_mode) {
        if (game_mode < -1 || game_mode > 4) return INVALID_ARGUMENT;
        synchronized (lock) {
            simPower = true;
            simPowerSaver = power_saver;
            simGameMode = game_mode;
        }
        deliverPower(true);
        return OK;
    }

    @Override
    public int device_info_simulate_thermal(int state) {
        if (state < 0 || state > 3) return INVALID_ARGUMENT;
        synchronized (lock) {
            simThermal = true;
            simThermalState = state;
        }
        deliverThermal(true);
        return OK;
    }

    @Override
    public int device_info_simulate_memory_warning(int pressure) {
        if (pressure < 0 || pressure > 2) return INVALID_ARGUMENT;
        synchronized (lock) {
            simMemory = true;
            simPressure = pressure;
        }
        deliverMemory(pressure, "simulated", 0, true);
        return OK;
    }

    @Override
    public void device_info_simulate_clear() {
        boolean b, t, p;
        synchronized (lock) {
            b = simBattery;
            t = simThermal;
            p = simPower || simBattery;
            simBattery = simThermal = simMemory = simPower = false;
        }
        if (b) deliverBattery(false);
        if (t) deliverThermal(false);
        if (p) deliverPower(false);
    }

    @Override
    public String device_info_get_version() { return "GMDeviceInfo " + VERSION + " (android)"; }

    @Override
    public void device_info_shutdown() {
        Context ctx = context();
        device_info_perf_session_close();
        GMFunction b, t, m, p;
        synchronized (lock) {
            b = batteryCb;
            t = thermalCb;
            m = memoryCb;
            p = powerCb;
            batteryCb = thermalCb = memoryCb = powerCb = null;
            lastB = null;
            lastT = null;
            lastP = null;
            simBattery = simThermal = simMemory = simPower = false;
            if (ctx != null) {
                try {
                    if (batteryReceiver != null) ctx.unregisterReceiver(batteryReceiver);
                } catch (Exception ignored) {
                }
                if (memoryCallbacks != null) ctx.unregisterComponentCallbacks(memoryCallbacks);
                if (thermalListener != null && Build.VERSION.SDK_INT >= 29) {
                    PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
                    if (pm != null) pm.removeThermalStatusListener((PowerManager.OnThermalStatusChangedListener) thermalListener);
                }
            }
            batteryReceiver = null;
            memoryCallbacks = null;
            thermalListener = null;
            if (pollThread != null) {
                pollHandler.removeCallbacksAndMessages(null);
                pollThread.quitSafely();
            }
            pollThread = null;
            pollHandler = null;
        }
        if (b != null) b.release();
        if (t != null) t.release();
        if (m != null) m.release();
        if (p != null) p.release();
    }
}
