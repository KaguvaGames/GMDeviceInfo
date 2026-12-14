package ${YYAndroidPackageName};

import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.records.*;

import android.app.Activity;
import android.app.ActivityManager;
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
import android.os.PowerManager;
import android.util.Log;
import android.view.DisplayCutout;
import android.view.View;
import android.view.WindowInsets;

import java.io.BufferedReader;
import java.io.FileReader;

/**
 * GMDeviceInfo for Android: battery (ACTION_BATTERY_CHANGED, BatteryManager), Battery Saver (PowerManager), thermal
 * status and headroom (PowerManager, API 29 / 30), memory (ActivityManager, /proc/self/statm) and memory warnings
 * (ComponentCallbacks2.onTrimMemory / onLowMemory), safe area (WindowInsets / DisplayCutout).
 *
 * Mirrors the desktop / iOS core (src/native/di_core.cpp): one listener per kind, the battery and thermal listeners
 * are called right away, simulations override the real values until device_info_simulate_clear().
 * Every callback goes through GMFunction.call() (queued, delivered on the game thread by ExtensionCore).
 */
public class GMDeviceInfo extends GMDeviceInfoInternal {
    private static final String TAG = "GMDeviceInfo";
    private static final String VERSION = "1.0.0";

    // DeviceBatteryState / DevicePowerSource / DeviceMemoryPressure / DeviceInfoError values
    private static final int BS_UNKNOWN = 0, BS_DISCHARGING = 1, BS_CHARGING = 2, BS_FULL = 3, BS_NOT_CHARGING = 4, BS_NO_BATTERY = 5;
    private static final int PS_UNKNOWN = 0, PS_BATTERY = 1, PS_MAINS = 2, PS_USB = 3, PS_WIRELESS = 4, PS_DOCK = 5;
    private static final int MP_UNKNOWN = -1, MP_NORMAL = 0, MP_WARNING = 1, MP_CRITICAL = 2;
    private static final int OK = 0, UNSUPPORTED = -1, INVALID_ARGUMENT = -2;

    private final Object lock = new Object();

    private GMFunction batteryCb, thermalCb, memoryCb;

    private boolean simBattery, simThermal, simMemory;
    private DeviceBatteryInfo simB;
    private int simThermalState, simPressure;

    private DeviceBatteryInfo lastB;
    private DeviceThermalInfo lastT;

    private BroadcastReceiver batteryReceiver;
    private ComponentCallbacks2 memoryCallbacks;
    private Object thermalListener; // PowerManager.OnThermalStatusChangedListener (API 29+)
    private HandlerThread pollThread;
    private Handler pollHandler;

    private DeviceInfo device;

    // getThermalHeadroom() answers NaN when called more than about once a second: keep the last value
    private float headroom = -1f;
    private long headroomTime = 0;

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

    private DeviceBatteryInfo readBattery() {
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

    private DeviceThermalInfo readThermal() {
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
        if (Build.VERSION.SDK_INT >= 30) {
            synchronized (lock) {
                long now = System.currentTimeMillis();
                if (now - headroomTime >= 1500) {
                    float h = pm.getThermalHeadroom(10);
                    headroomTime = now;
                    headroom = (Float.isNaN(h) || h < 0) ? -1f : h;
                }
                head = headroom;
            }
        }
        return new DeviceThermalInfo(true, mapThermalStatus(status), status, head, temp, hasTemp, false);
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
        Context ctx = context();
        double used = readAppResident();
        Runtime rt = Runtime.getRuntime();
        double javaLeft = (double) rt.maxMemory() - (double) (rt.totalMemory() - rt.freeMemory());
        ActivityManager.MemoryInfo mi = memoryInfo(ctx);
        if (mi == null) return new DeviceMemoryInfo(-1, -1, used, javaLeft, MP_UNKNOWN, false, false);
        ActivityManager am = (ActivityManager) ctx.getSystemService(Context.ACTIVITY_SERVICE);
        int pressure = mi.lowMemory ? MP_CRITICAL : (mi.availMem < mi.threshold * 2 ? MP_WARNING : MP_NORMAL);
        boolean low = mi.lowMemory;
        synchronized (lock) {
            if (simMemory) {
                pressure = simPressure;
                low = simPressure == MP_CRITICAL;
            }
        }
        return new DeviceMemoryInfo((double) mi.totalMem, (double) mi.availMem, used, javaLeft, pressure, low, am != null && am.isLowRamDevice());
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
            if (!force && lastB != null && !batteryDiffers(b, lastB)) return;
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
            if (!force && lastT != null && !thermalDiffers(t, lastT)) return;
            lastT = t;
            fn = thermalCb;
        }
        fn.call(t);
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
                        deliverBattery(false);
                        deliverThermal(false); // the battery temperature is part of the thermal info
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
                    PowerManager.OnThermalStatusChangedListener l = status -> deliverThermal(false);
                    try {
                        pm.addThermalStatusListener(ctx.getMainExecutor(), l);
                        thermalListener = l;
                    } catch (Exception e) {
                        Log.w(TAG, "thermal listener: " + e);
                    }
                }
            }
            // the headroom has no listener: read it every 2 s while someone listens to thermal changes
            if (pollThread == null && Build.VERSION.SDK_INT >= 30) {
                pollThread = new HandlerThread("GMDeviceInfo");
                pollThread.start();
                pollHandler = new Handler(pollThread.getLooper());
                pollHandler.postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        boolean listening;
                        Handler h;
                        synchronized (lock) {
                            listening = thermalCb != null;
                            h = pollHandler;
                        }
                        if (listening) deliverThermal(false);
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
    public double device_info_memory_available() {
        ActivityManager.MemoryInfo mi = memoryInfo(context());
        return mi != null ? (double) mi.availMem : -1;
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
        boolean b, t;
        synchronized (lock) {
            b = simBattery;
            t = simThermal;
            simBattery = simThermal = simMemory = false;
        }
        if (b) deliverBattery(false);
        if (t) deliverThermal(false);
    }

    @Override
    public String device_info_get_version() { return "GMDeviceInfo " + VERSION + " (android)"; }

    @Override
    public void device_info_shutdown() {
        Context ctx = context();
        GMFunction b, t, m;
        synchronized (lock) {
            b = batteryCb;
            t = thermalCb;
            m = memoryCb;
            batteryCb = thermalCb = memoryCb = null;
            lastB = null;
            lastT = null;
            simBattery = simThermal = simMemory = false;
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
    }
}
