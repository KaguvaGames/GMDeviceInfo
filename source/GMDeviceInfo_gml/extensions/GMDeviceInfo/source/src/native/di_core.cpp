// GMDeviceInfo shared core: listeners, the monitor thread, change detection and simulation. Used by the desktop
// library (with di_windows / di_macos / di_linux) and by the iOS library (compiled from ios/di_core_ios.mm).
#include "di_platform.h"
#include "di_core.h"

#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <mutex>
#include <thread>

using gm::wire::GMFunction;
using namespace gm_structs;
using gm_enums::DeviceBatteryState;
using gm_enums::DeviceGameMode;
using gm_enums::DeviceInfoError;
using gm_enums::DeviceMemoryPressure;
using gm_enums::DeviceThermalState;

namespace di
{
void reset(DeviceBatteryInfo& b)
{
    b.supported = false;
    b.level = -1;
    b.state = (std::int32_t)DeviceBatteryState::Unknown;
    b.source = 0;
    b.plugged = false;
    b.low_power_mode = false;
    b.low_power_mode_supported = false;
    b.seconds_to_empty = -1;
    b.seconds_to_full = -1;
    b.temperature = 0;
    b.has_temperature = false;
    b.simulated = false;
}

void reset(DeviceThermalInfo& t)
{
    t.supported = false;
    t.state = (std::int32_t)DeviceThermalState::Unknown;
    t.platform_status = -1;
    t.headroom = -1;
    t.temperature = 0;
    t.has_temperature = false;
    t.simulated = false;
}

void reset(DeviceMemoryInfo& m)
{
    m.total = -1;
    m.available = -1;
    m.app_used = -1;
    m.app_available = -1;
    m.pressure = (std::int32_t)DeviceMemoryPressure::Unknown;
    m.low_memory = false;
    m.low_ram_device = false;
}

void reset(DeviceInfo& d)
{
    d.model.clear();
    d.manufacturer.clear();
    d.os_name.clear();
    d.os_version.clear();
    d.api_level = 0;
    d.browser.clear();
    d.cpu_cores = -1;
    d.cpu_arch.clear();
    d.cpu_name.clear();
    d.total_memory = -1;
    d.form_factor = 0;
    d.is_emulator = false;
    d.has_battery = false;
}

void reset(DevicePowerInfo& p)
{
    p.power_saver_supported = false;
    p.power_saver = false;
    p.game_mode = (std::int32_t)DeviceGameMode::Unknown;
    p.game_state_supported = false;
    p.perf_hint_supported = false;
    p.perf_session_active = false;
    p.perf_preferred_rate_us = -1;
    p.simulated = false;
}

void reset(DeviceSafeArea& s)
{
    s.supported = false;
    s.left = s.top = s.right = s.bottom = 0;
    s.width = s.height = 0;
}

namespace
{
struct Core
{
    std::mutex mtx;

    GMFunction battery_cb, thermal_cb, memory_cb, power_cb;
    bool has_battery_cb = false, has_thermal_cb = false, has_memory_cb = false, has_power_cb = false;

    // simulation
    bool sim_battery = false, sim_thermal = false, sim_memory = false;
    DeviceBatteryInfo sim_b{};
    std::int32_t sim_t_state = 0;
    std::int32_t sim_pressure = 0;
    bool sim_power = false;
    bool sim_power_saver = false;
    std::int32_t sim_game_mode = -1;

    // what the listeners were last told
    DeviceBatteryInfo last_b{};
    bool last_b_valid = false;
    DeviceThermalInfo last_t{};
    bool last_t_valid = false;
    std::int32_t last_pressure = -2; // -2: not sampled yet
    DevicePowerInfo last_p{};
    bool last_p_valid = false;

    // monitor thread
    double interval = 2.0;
    std::thread thread;
    std::condition_variable cv;
    bool running = false;
    bool stop = false;
    bool woken = false;
    bool platform_started = false;

    // device facts (never change)
    bool device_valid = false;
    DeviceInfo device{};
};

Core& core()
{
    static Core* c = new Core(); // never destroyed: the monitor thread may still run while statics are torn down
    return *c;
}

int pct(double level) { return level < 0 ? -1 : (int)std::lround(level * 100.0); }

bool battery_differs(const DeviceBatteryInfo& a, const DeviceBatteryInfo& b)
{
    return a.supported != b.supported || a.state != b.state || a.source != b.source || a.plugged != b.plugged ||
           a.low_power_mode != b.low_power_mode || a.simulated != b.simulated || std::abs(pct(a.level) - pct(b.level)) >= 1;
}

bool thermal_differs(const DeviceThermalInfo& a, const DeviceThermalInfo& b)
{
    if (a.supported != b.supported || a.state != b.state || a.simulated != b.simulated) return true;
    if ((a.headroom < 0) != (b.headroom < 0)) return true;
    return a.headroom >= 0 && std::abs(a.headroom - b.headroom) >= 0.1;
}

DeviceBatteryInfo read_battery_real()
{
    DeviceBatteryInfo b;
    reset(b);
    plat_battery(b);
    if (b.state == (std::int32_t)DeviceBatteryState::Charging || b.state == (std::int32_t)DeviceBatteryState::Full ||
        b.state == (std::int32_t)DeviceBatteryState::NotCharging)
        b.plugged = true;
    if (b.level > 1.0) b.level = 1.0;
    return b;
}

DeviceThermalInfo read_thermal_real()
{
    DeviceThermalInfo t;
    reset(t);
    plat_thermal(t);
    return t;
}

MemorySample read_memory_real()
{
    MemorySample m;
    reset(m.info);
    plat_memory(m);
    return m;
}

// Battery as the game should see it (simulation applied). Caller holds no lock.
DeviceBatteryInfo battery_now()
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (c.sim_battery) return c.sim_b;
    }
    return read_battery_real();
}

DeviceThermalInfo thermal_now()
{
    Core& c = core();
    std::int32_t sim_state = 0;
    bool sim = false;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        sim = c.sim_thermal;
        sim_state = c.sim_t_state;
    }
    DeviceThermalInfo t = read_thermal_real();
    if (sim)
    {
        t.state = sim_state;
        t.platform_status = sim_state;
        t.headroom = -1;
        t.simulated = true;
    }
    return t;
}

// Power info as the game should see it. The power saver is the battery's low power mode (simulated battery
// included) unless device_info_simulate_power overrides it. Desktop and iOS have no game modes or performance hints.
DevicePowerInfo power_now()
{
    Core& c = core();
    const DeviceBatteryInfo b = battery_now();
    DevicePowerInfo p;
    reset(p);
    p.power_saver_supported = b.low_power_mode_supported;
    p.power_saver = b.low_power_mode;
    std::lock_guard<std::mutex> lock(c.mtx);
    if (c.sim_power)
    {
        p.power_saver_supported = true;
        p.power_saver = c.sim_power_saver;
        p.game_mode = c.sim_game_mode;
        p.simulated = true;
    }
    return p;
}

bool power_differs(const DevicePowerInfo& a, const DevicePowerInfo& b)
{
    return a.power_saver_supported != b.power_saver_supported || a.power_saver != b.power_saver ||
           a.game_mode != b.game_mode || a.simulated != b.simulated;
}

void deliver_power(bool force)
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (!c.has_power_cb) return;
    }
    DevicePowerInfo p = power_now();
    GMFunction fn;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (!c.has_power_cb) return;
        if (!force && (!c.last_p_valid || !power_differs(p, c.last_p))) return;
        c.last_p = p;
        c.last_p_valid = true;
        fn = c.power_cb;
    }
    fn.call(p);
}

void deliver_battery(bool force)
{
    Core& c = core();
    DeviceBatteryInfo b = battery_now();
    GMFunction fn;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (!c.has_battery_cb) return;
        // not valid yet: the listen call sends the first one (the monitor thread must not send it twice)
        if (!force && (!c.last_b_valid || !battery_differs(b, c.last_b))) return;
        c.last_b = b;
        c.last_b_valid = true;
        fn = c.battery_cb;
    }
    fn.call(b);
}

void deliver_thermal(bool force)
{
    Core& c = core();
    DeviceThermalInfo t = thermal_now();
    GMFunction fn;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (!c.has_thermal_cb) return;
        if (!force && (!c.last_t_valid || !thermal_differs(t, c.last_t))) return;
        c.last_t = t;
        c.last_t_valid = true;
        fn = c.thermal_cb;
    }
    fn.call(t);
}

void check_memory()
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (!c.has_memory_cb || c.sim_memory) return;
    }
    MemorySample m = read_memory_real();
    if (m.info.pressure < 0) return;
    DeviceMemoryEvent ev{};
    GMFunction fn;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (!c.has_memory_cb || c.sim_memory) return;
        const std::int32_t prev = c.last_pressure;
        c.last_pressure = m.info.pressure;
        // the first reading only sets the baseline, unless the game starts under pressure
        if (prev == m.info.pressure) return;
        if (prev == -2 && m.info.pressure == (std::int32_t)DeviceMemoryPressure::Normal) return;
        fn = c.memory_cb;
    }
    ev.pressure = m.info.pressure;
    ev.source = m.source;
    ev.platform_level = m.platform_level;
    ev.available = m.info.available;
    ev.app_used = m.info.app_used;
    ev.simulated = false;
    fn.call(ev);
}

void monitor_main()
{
    Core& c = core();
    for (;;)
    {
        {
            std::unique_lock<std::mutex> lock(c.mtx);
            const auto wait = std::chrono::milliseconds((long long)(c.interval * 1000.0));
            c.cv.wait_for(lock, wait, [&] { return c.stop || c.woken; });
            c.woken = false;
            if (c.stop || (!c.has_battery_cb && !c.has_thermal_cb && !c.has_memory_cb && !c.has_power_cb))
            {
                c.running = false;
                return;
            }
        }
        deliver_battery(false);
        deliver_thermal(false);
        check_memory();
        deliver_power(false);
    }
}

// Starts the platform notifications and the monitor thread if they are not running. Game thread only.
void ensure_running()
{
    Core& c = core();
    if (!c.platform_started)
    {
        c.platform_started = true;
        plat_start();
    }
    std::unique_lock<std::mutex> lock(c.mtx);
    if (c.running) return;
    if (c.thread.joinable())
    {
        lock.unlock();
        c.thread.join(); // it already returned (running == false)
        lock.lock();
    }
    c.stop = false;
    c.running = true;
    c.thread = std::thread(monitor_main);
}

bool valid_battery_state(std::int32_t s) { return s >= 0 && s <= 5; }
bool valid_time_us(double us) { return us >= 100.0 && us <= 1000000.0; }
} // namespace

// ---- called by platform notification handlers ------------------------------------------------------------------

void wake()
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.woken = true;
    }
    c.cv.notify_all();
}

void push_memory_event(std::int32_t pressure, const char* source, std::int32_t platform_level)
{
    Core& c = core();
    GMFunction fn;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.last_pressure = pressure;
        if (!c.has_memory_cb || c.sim_memory) return;
        fn = c.memory_cb;
    }
    MemorySample m = read_memory_real();
    DeviceMemoryEvent ev{};
    ev.pressure = pressure;
    ev.source = source ? source : "";
    ev.platform_level = platform_level;
    ev.available = m.info.available;
    ev.app_used = m.info.app_used;
    ev.simulated = false;
    fn.call(ev);
}

// ---- API ------------------------------------------------------------------------------------------------------------

DeviceBatteryInfo api_get_battery() { return battery_now(); }
DeviceThermalInfo api_get_thermal() { return thermal_now(); }

DeviceMemoryInfo api_get_memory()
{
    Core& c = core();
    MemorySample m = read_memory_real();
    std::lock_guard<std::mutex> lock(c.mtx);
    if (c.sim_memory)
    {
        m.info.pressure = c.sim_pressure;
        m.info.low_memory = c.sim_pressure == (std::int32_t)DeviceMemoryPressure::Critical;
    }
    return m.info;
}

DeviceInfo api_get_device()
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        if (c.device_valid) return c.device;
    }
    DeviceInfo d;
    reset(d);
    plat_device(d);
    if (d.total_memory < 0)
    {
        MemorySample m = read_memory_real();
        d.total_memory = m.info.total;
    }
    std::lock_guard<std::mutex> lock(c.mtx);
    c.device = d;
    c.device_valid = true;
    return d;
}

DevicePowerInfo api_get_power() { return power_now(); }
bool api_power_saver() { return power_now().power_saver; }
std::int32_t api_game_mode() { return power_now().game_mode; }

// No platform this core runs on (Windows, macOS, Linux, iOS) has a thermal headroom forecast
double api_thermal_headroom(std::int32_t forecast_seconds)
{
    (void)forecast_seconds;
    return -1;
}

// Performance hints and game state are Android only (GMDeviceInfo.java): here they check their arguments the same
// way, then answer Unsupported
std::int32_t api_perf_session_create(double target_us)
{
    if (!valid_time_us(target_us)) return (std::int32_t)DeviceInfoError::InvalidArgument;
    return (std::int32_t)DeviceInfoError::Unsupported;
}

std::int32_t api_perf_report_work(double actual_us)
{
    if (!(actual_us > 0.0 && actual_us <= 60000000.0)) return (std::int32_t)DeviceInfoError::InvalidArgument;
    return (std::int32_t)DeviceInfoError::Unsupported;
}

std::int32_t api_perf_update_target(double target_us)
{
    if (!valid_time_us(target_us)) return (std::int32_t)DeviceInfoError::InvalidArgument;
    return (std::int32_t)DeviceInfoError::Unsupported;
}

std::int32_t api_perf_session_close() { return (std::int32_t)DeviceInfoError::NoSession; }

std::int32_t api_set_game_state(bool is_loading, std::int32_t mode)
{
    (void)is_loading;
    if (mode < 0 || mode > 4) return (std::int32_t)DeviceInfoError::InvalidArgument;
    return (std::int32_t)DeviceInfoError::Unsupported;
}

DeviceSafeArea api_get_safe_area()
{
    DeviceSafeArea s;
    reset(s);
    plat_safe_area(s);
    return s;
}

double api_battery_level() { return battery_now().level; }
std::int32_t api_battery_state() { return battery_now().state; }
bool api_low_power_mode() { return battery_now().low_power_mode; }
std::int32_t api_thermal_state() { return thermal_now().state; }
std::int32_t api_memory_pressure() { return api_get_memory().pressure; }
double api_memory_available() { return read_memory_real().info.available; }

std::int32_t api_battery_listen(const GMFunction& callback)
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.battery_cb = callback; // the previous listener (if any) is released
        c.has_battery_cb = true;
        c.last_b_valid = false;
    }
    ensure_running();
    deliver_battery(true);
    return (std::int32_t)(plat_battery_events() ? DeviceInfoError::Ok : DeviceInfoError::Unsupported);
}

void api_battery_unlisten()
{
    Core& c = core();
    std::lock_guard<std::mutex> lock(c.mtx);
    c.battery_cb = nullptr;
    c.has_battery_cb = false;
    c.last_b_valid = false;
}

std::int32_t api_thermal_listen(const GMFunction& callback)
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.thermal_cb = callback;
        c.has_thermal_cb = true;
        c.last_t_valid = false;
    }
    ensure_running();
    deliver_thermal(true);
    return (std::int32_t)(plat_thermal_events() ? DeviceInfoError::Ok : DeviceInfoError::Unsupported);
}

void api_thermal_unlisten()
{
    Core& c = core();
    std::lock_guard<std::mutex> lock(c.mtx);
    c.thermal_cb = nullptr;
    c.has_thermal_cb = false;
    c.last_t_valid = false;
}

std::int32_t api_memory_listen(const GMFunction& callback)
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.memory_cb = callback;
        c.has_memory_cb = true;
    }
    ensure_running();
    return (std::int32_t)(plat_memory_events() ? DeviceInfoError::Ok : DeviceInfoError::Unsupported);
}

void api_memory_unlisten()
{
    Core& c = core();
    std::lock_guard<std::mutex> lock(c.mtx);
    c.memory_cb = nullptr;
    c.has_memory_cb = false;
}

std::int32_t api_power_listen(const GMFunction& callback)
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.power_cb = callback;
        c.has_power_cb = true;
        c.last_p_valid = false;
    }
    ensure_running();
    deliver_power(true);
    const bool events = plat_battery_events() && read_battery_real().low_power_mode_supported;
    return (std::int32_t)(events ? DeviceInfoError::Ok : DeviceInfoError::Unsupported);
}

void api_power_unlisten()
{
    Core& c = core();
    std::lock_guard<std::mutex> lock(c.mtx);
    c.power_cb = nullptr;
    c.has_power_cb = false;
    c.last_p_valid = false;
}

std::int32_t api_set_poll_interval(double seconds)
{
    if (!(seconds >= 0.25 && seconds <= 60.0)) return (std::int32_t)DeviceInfoError::InvalidArgument;
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.interval = seconds;
    }
    wake();
    return (std::int32_t)DeviceInfoError::Ok;
}

std::int32_t api_simulate_battery(double level, std::int32_t state, bool low_power_mode)
{
    if (!(level >= 0.0 && level <= 1.0) || !valid_battery_state(state))
        return (std::int32_t)DeviceInfoError::InvalidArgument;
    DeviceBatteryInfo b;
    reset(b);
    b.supported = true;
    b.level = level;
    b.state = state;
    b.plugged = state == (std::int32_t)DeviceBatteryState::Charging || state == (std::int32_t)DeviceBatteryState::Full ||
                state == (std::int32_t)DeviceBatteryState::NotCharging || state == (std::int32_t)DeviceBatteryState::NoBattery;
    b.source = state == (std::int32_t)DeviceBatteryState::Discharging ? 1 /* Battery */ : (b.plugged ? 2 /* Mains */ : 0);
    b.low_power_mode = low_power_mode;
    b.low_power_mode_supported = true;
    b.simulated = true;
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.sim_battery = true;
        c.sim_b = b;
    }
    deliver_battery(true);
    deliver_power(false); // the power saver follows the simulated battery's low power mode
    return (std::int32_t)DeviceInfoError::Ok;
}

std::int32_t api_simulate_power(bool power_saver, std::int32_t game_mode)
{
    if (game_mode < -1 || game_mode > 4) return (std::int32_t)DeviceInfoError::InvalidArgument;
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.sim_power = true;
        c.sim_power_saver = power_saver;
        c.sim_game_mode = game_mode;
    }
    deliver_power(true);
    return (std::int32_t)DeviceInfoError::Ok;
}

std::int32_t api_simulate_thermal(std::int32_t state)
{
    if (state < 0 || state > 3) return (std::int32_t)DeviceInfoError::InvalidArgument;
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.sim_thermal = true;
        c.sim_t_state = state;
    }
    deliver_thermal(true);
    return (std::int32_t)DeviceInfoError::Ok;
}

std::int32_t api_simulate_memory_warning(std::int32_t pressure)
{
    if (pressure < 0 || pressure > 2) return (std::int32_t)DeviceInfoError::InvalidArgument;
    Core& c = core();
    GMFunction fn;
    bool has = false;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.sim_memory = true;
        c.sim_pressure = pressure;
        has = c.has_memory_cb;
        if (has) fn = c.memory_cb;
    }
    if (has)
    {
        MemorySample m = read_memory_real();
        DeviceMemoryEvent ev{};
        ev.pressure = pressure;
        ev.source = "simulated";
        ev.platform_level = 0;
        ev.available = m.info.available;
        ev.app_used = m.info.app_used;
        ev.simulated = true;
        fn.call(ev);
    }
    return (std::int32_t)DeviceInfoError::Ok;
}

void api_simulate_clear()
{
    Core& c = core();
    bool b = false, t = false, p = false;
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        b = c.sim_battery;
        t = c.sim_thermal;
        p = c.sim_power || c.sim_battery;
        c.sim_battery = c.sim_thermal = c.sim_power = false;
        if (c.sim_memory)
        {
            c.sim_memory = false;
            c.last_pressure = -2; // re-read the real level as a new baseline
        }
    }
    if (b) deliver_battery(false); // `simulated` differs, so listeners hear about the real state
    if (t) deliver_thermal(false);
    if (p) deliver_power(false);
}

void api_shutdown()
{
    Core& c = core();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.battery_cb = nullptr;
        c.thermal_cb = nullptr;
        c.memory_cb = nullptr;
        c.power_cb = nullptr;
        c.has_battery_cb = c.has_thermal_cb = c.has_memory_cb = c.has_power_cb = false;
        c.last_b_valid = c.last_t_valid = c.last_p_valid = false;
        c.last_pressure = -2;
        c.sim_battery = c.sim_thermal = c.sim_memory = c.sim_power = false;
        c.stop = true;
    }
    c.cv.notify_all();
    if (c.thread.joinable()) c.thread.join();
    {
        std::lock_guard<std::mutex> lock(c.mtx);
        c.running = false;
        c.stop = false;
    }
    if (c.platform_started)
    {
        c.platform_started = false;
        plat_stop();
    }
}

std::string api_get_version() { return std::string("GMDeviceInfo " DI_VERSION " (") + plat_name() + ")"; }
} // namespace di
