// GMDeviceInfo: Linux. Battery from /sys/class/power_supply, thermal state from /sys/class/thermal (temperatures
// against each zone's trip points), memory from /proc/meminfo, /proc/self/statm and PSI (/proc/pressure/memory),
// device facts from DMI / the device tree / /proc/cpuinfo.
#if defined(__linux__) && !defined(__ANDROID__)

#include "di_platform.h"

#include <dirent.h>
#include <dlfcn.h>
#include <sys/utsname.h>
#include <unistd.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <mutex>
#include <sstream>
#include <string>
#include <vector>

using namespace gm_structs;

namespace di
{
namespace
{
bool read_file(const std::string& path, std::string& out)
{
    std::ifstream f(path);
    if (!f) return false;
    std::stringstream ss;
    ss << f.rdbuf();
    out = ss.str();
    while (!out.empty() && (out.back() == '\n' || out.back() == ' ' || out.back() == '\0')) out.pop_back();
    return true;
}

bool read_num(const std::string& path, double& v)
{
    std::string s;
    if (!read_file(path, s) || s.empty()) return false;
    char* end = nullptr;
    v = std::strtod(s.c_str(), &end);
    return end != s.c_str();
}

std::vector<std::string> list_dir(const char* dir)
{
    std::vector<std::string> out;
    if (DIR* d = opendir(dir))
    {
        while (dirent* e = readdir(d))
            if (e->d_name[0] != '.') out.emplace_back(e->d_name);
        closedir(d);
    }
    std::sort(out.begin(), out.end());
    return out;
}

bool exists(const char* path) { return access(path, F_OK) == 0; }

// kB values of /proc/meminfo
bool meminfo(double& total, double& available)
{
    std::ifstream f("/proc/meminfo");
    if (!f) return false;
    std::string key;
    double v = 0;
    std::string unit;
    total = available = -1;
    double free_kb = -1, cached = -1, buffers = -1;
    while (f >> key >> v)
    {
        std::getline(f, unit);
        if (key == "MemTotal:") total = v * 1024.0;
        else if (key == "MemAvailable:") available = v * 1024.0;
        else if (key == "MemFree:") free_kb = v;
        else if (key == "Cached:") cached = v;
        else if (key == "Buffers:") buffers = v;
    }
    if (available < 0 && free_kb >= 0) available = (free_kb + std::max(0.0, cached) + std::max(0.0, buffers)) * 1024.0;
    return total > 0;
}

// "some avg10=1.23 avg60=..." -> 1.23
bool psi(double& some10, double& full10)
{
    std::ifstream f("/proc/pressure/memory");
    if (!f) return false;
    some10 = full10 = 0;
    std::string line;
    bool any = false;
    while (std::getline(f, line))
    {
        const auto p = line.find("avg10=");
        if (p == std::string::npos) continue;
        const double v = std::atof(line.c_str() + p + 6);
        if (line.compare(0, 4, "some") == 0) some10 = v, any = true;
        else if (line.compare(0, 4, "full") == 0) full10 = v, any = true;
    }
    return any;
}

// ---------------------------------------------------------------------------------------------------------------------
// Size of the game's window. The runner draws with GLX straight to its X window (and sets no _NET_WM_PID to find it by),
// so on the game thread the current GLX drawable is that window. libGL is the one the runner has loaded; libxcb is
// loaded at run time and declared by hand, so neither the build nor the game depends on them. xcb rather than Xlib: its
// errors come back with each reply, while Xlib's error handler is shared with the runner and ends the process by default.
// ---------------------------------------------------------------------------------------------------------------------
struct XcbCookie { unsigned int sequence; };
struct XcbGeometryReply
{
    std::uint8_t response_type, depth;
    std::uint16_t sequence;
    std::uint32_t length, root;
    std::int16_t x, y;
    std::uint16_t width, height, border_width;
};

struct GameWindow
{
    unsigned long (*current_drawable)() = nullptr;
    void* (*connect)(const char*, int*) = nullptr;
    int (*has_error)(void*) = nullptr;
    XcbCookie (*get_geometry)(void*, std::uint32_t) = nullptr;
    XcbGeometryReply* (*get_geometry_reply)(void*, XcbCookie, void**) = nullptr;
    void* connection = nullptr;

    template <class F> static bool load(void* lib, F& f, const char* name)
    {
        f = reinterpret_cast<F>(dlsym(lib, name));
        return f != nullptr;
    }

    GameWindow()
    {
        void* gl = dlopen("libGL.so.1", RTLD_LAZY | RTLD_NOLOAD);
        void* xcb = dlopen("libxcb.so.1", RTLD_LAZY | RTLD_LOCAL);
        if (!gl || !xcb) return;
        if (!load(gl, current_drawable, "glXGetCurrentDrawable") || !load(xcb, connect, "xcb_connect") ||
            !load(xcb, has_error, "xcb_connection_has_error") || !load(xcb, get_geometry, "xcb_get_geometry") ||
            !load(xcb, get_geometry_reply, "xcb_get_geometry_reply"))
            return;
        connection = connect(nullptr, nullptr);
    }

    bool size(double& w, double& h)
    {
        if (!connection || has_error(connection)) return false;
        const unsigned long window = current_drawable();
        if (!window) return false;
        void* error = nullptr;
        XcbGeometryReply* r = get_geometry_reply(connection, get_geometry(connection, (std::uint32_t)window), &error);
        const bool ok = r != nullptr && r->width > 0 && r->height > 0;
        if (ok) w = r->width, h = r->height;
        std::free(r);
        std::free(error);
        return ok;
    }
};

// ---------------------------------------------------------------------------------------------------------------------
// Short-lived cache: one battery read opens some fifteen sysfs files, and each can ask the firmware (ACPI), which
// takes milliseconds on some machines. The game may read the state every frame, so it gets a recent copy instead.
// ---------------------------------------------------------------------------------------------------------------------
template <class T> class Recent
{
public:
    explicit Recent(int ms) : max_age_(ms) {}
    template <class Read> void get(T& out, Read read)
    {
        std::lock_guard<std::mutex> lock(mutex_);
        const auto now = std::chrono::steady_clock::now();
        if (!valid_ || now - at_ >= max_age_)
        {
            value_ = out; // the caller's "unknown" values
            read(value_);
            at_ = now;
            valid_ = true;
        }
        out = value_;
    }

private:
    std::mutex mutex_;
    std::chrono::milliseconds max_age_;
    std::chrono::steady_clock::time_point at_{};
    T value_{};
    bool valid_ = false;
};
} // namespace

static void read_battery(DeviceBatteryInfo& b)
{
    const char* root = "/sys/class/power_supply";
    if (!exists(root)) return;
    b.supported = true;

    bool found_battery = false, mains = false, usb = false, wireless = false;
    for (const auto& name : list_dir(root))
    {
        const std::string dir = std::string(root) + "/" + name + "/";
        std::string type;
        read_file(dir + "type", type);
        double online = 0;
        if (type == "Mains" && read_num(dir + "online", online) && online > 0) mains = true;
        else if ((type == "USB" || type.rfind("USB_", 0) == 0) && read_num(dir + "online", online) && online > 0) usb = true;
        else if (type == "Wireless" && read_num(dir + "online", online) && online > 0) wireless = true;
        else if (type == "Battery" && !found_battery)
        {
            std::string scope;
            if (read_file(dir + "scope", scope) && scope == "Device") continue; // a mouse / gamepad battery
            double present = 1;
            if (read_num(dir + "present", present) && present <= 0) continue;
            found_battery = true;
            double cap = -1, now = -1, full = -1, power = -1;
            if (read_num(dir + "capacity", cap)) b.level = cap / 100.0;
            else if (read_num(dir + "energy_now", now) && read_num(dir + "energy_full", full) && full > 0) b.level = now / full;
            else if (read_num(dir + "charge_now", now) && read_num(dir + "charge_full", full) && full > 0) b.level = now / full;

            std::string status;
            read_file(dir + "status", status);
            if (status == "Charging") b.state = 2;
            else if (status == "Discharging") b.state = 1;
            else if (status == "Full") b.state = 3;
            else if (status == "Not charging") b.state = 4;

            double t = 0;
            if (read_num(dir + "temp", t)) b.temperature = t / 10.0, b.has_temperature = true;

            double secs = -1;
            if (read_num(dir + "time_to_empty_now", secs) && secs > 0 && b.state == 1) b.seconds_to_empty = secs;
            if (read_num(dir + "time_to_full_now", secs) && secs > 0 && b.state == 2) b.seconds_to_full = secs;
            // estimate from energy (uWh / uW) or charge (uAh / uA) when the driver gives no times
            bool energy = read_num(dir + "energy_now", now) && read_num(dir + "energy_full", full) && read_num(dir + "power_now", power);
            if (!energy) energy = read_num(dir + "charge_now", now) && read_num(dir + "charge_full", full) && read_num(dir + "current_now", power);
            power = std::fabs(power); // some drivers report the current as negative while discharging
            if (energy && power > 0)
            {
                if (b.state == 1 && b.seconds_to_empty < 0) b.seconds_to_empty = std::floor(now / power * 3600.0);
                if (b.state == 2 && b.seconds_to_full < 0 && full > now) b.seconds_to_full = std::floor((full - now) / power * 3600.0);
            }
        }
    }
    if (!found_battery)
    {
        b.state = 5; // NoBattery
        b.source = 2;
    }
    else
    {
        b.source = wireless ? 4 : (mains ? 2 : (usb ? 3 : (b.state == 1 ? 1 : 0)));
        if (b.state == 1) b.source = 1;
    }
    std::string profile;
    if (read_file("/sys/firmware/acpi/platform_profile", profile))
    {
        b.low_power_mode_supported = true;
        b.low_power_mode = profile == "low-power" || profile == "quiet" || profile == "cool";
    }
}

static void read_thermal(DeviceThermalInfo& t)
{
    const char* root = "/sys/class/thermal";
    double hottest = -1000;
    int state = -1;
    for (const auto& name : list_dir(root))
    {
        if (name.rfind("thermal_zone", 0) != 0) continue;
        const std::string dir = std::string(root) + "/" + name + "/";
        double milli = 0;
        if (!read_num(dir + "temp", milli)) continue;
        const double temp = milli / 1000.0;
        if (temp < -60 || temp > 200) continue; // disconnected sensor
        hottest = std::max(hottest, temp);
        if (state < 0) state = 0;

        double passive = -1, hot = -1, critical = -1;
        for (int i = 0; i < 16; i++)
        {
            std::string type;
            double tp = 0;
            const std::string base = dir + "trip_point_" + std::to_string(i) + "_";
            if (!read_file(base + "type", type)) break;
            if (!read_num(base + "temp", tp) || tp <= 0) continue;
            tp /= 1000.0;
            if (type == "passive" && (passive < 0 || tp < passive)) passive = tp;
            else if (type == "hot") hot = tp;
            else if (type == "critical") critical = tp;
        }
        int zs = 0;
        if ((critical > 0 && temp >= critical - 5.0) || (hot > 0 && temp >= hot)) zs = 3;
        else if (passive > 0 && temp >= passive) zs = 2;
        else if (passive > 0 && temp >= passive - 10.0) zs = 1;
        else if (passive < 0 && critical > 0 && temp >= critical - 20.0) zs = 2;
        else if (passive < 0 && critical > 0 && temp >= critical - 30.0) zs = 1;
        state = std::max(state, zs);
    }
    if (state < 0) return;
    t.supported = true;
    t.state = state;
    t.platform_status = state;
    t.temperature = hottest;
    t.has_temperature = true;
}

static void read_memory(MemorySample& m)
{
    double total = -1, available = -1;
    if (meminfo(total, available))
    {
        m.info.total = total;
        m.info.available = available;
    }
    long pages = 0, resident = 0;
    if (FILE* f = std::fopen("/proc/self/statm", "r"))
    {
        if (std::fscanf(f, "%ld %ld", &pages, &resident) == 2) m.info.app_used = (double)resident * (double)sysconf(_SC_PAGESIZE);
        std::fclose(f);
    }
    const double avail_pct = (total > 0 && available >= 0) ? available / total * 100.0 : -1;
    double some10 = 0, full10 = 0;
    if (psi(some10, full10))
    {
        m.source = "psi";
        m.platform_level = (std::int32_t)std::lround(some10);
        if (full10 >= 10.0 || (avail_pct >= 0 && avail_pct < 5.0)) m.info.pressure = 2;
        else if (some10 >= 10.0 || (avail_pct >= 0 && avail_pct < 10.0)) m.info.pressure = 1;
        else m.info.pressure = 0;
    }
    else if (avail_pct >= 0)
    {
        m.source = "meminfo";
        m.platform_level = (std::int32_t)std::lround(avail_pct);
        m.info.pressure = avail_pct < 5.0 ? 2 : (avail_pct < 10.0 ? 1 : 0);
    }
    m.info.low_memory = m.info.pressure == 2;
}

// Kept until the process ends (never destroyed), like the core
void plat_battery(DeviceBatteryInfo& b)
{
    static auto* recent = new Recent<DeviceBatteryInfo>(1000);
    recent->get(b, read_battery);
}

void plat_thermal(DeviceThermalInfo& t)
{
    static auto* recent = new Recent<DeviceThermalInfo>(500);
    recent->get(t, read_thermal);
}

void plat_memory(MemorySample& m)
{
    static auto* recent = new Recent<MemorySample>(200);
    recent->get(m, read_memory);
}

void plat_device(DeviceInfo& d)
{
    d.os_name = "Linux";
    utsname u{};
    if (uname(&u) == 0) d.os_version = u.release;
    if (!read_file("/sys/class/dmi/id/product_name", d.model)) read_file("/sys/firmware/devicetree/base/model", d.model);
    read_file("/sys/class/dmi/id/sys_vendor", d.manufacturer);
    if (d.manufacturer == "To Be Filled By O.E.M." || d.manufacturer == "System manufacturer") d.manufacturer.clear();
    if (d.model == "To Be Filled By O.E.M." || d.model == "System Product Name") d.model.clear();

    std::ifstream f("/proc/cpuinfo");
    std::string line;
    while (std::getline(f, line))
    {
        if (line.rfind("model name", 0) == 0 || line.rfind("Model", 0) == 0 || line.rfind("Hardware", 0) == 0)
        {
            const auto p = line.find(':');
            if (p != std::string::npos && d.cpu_name.empty())
            {
                d.cpu_name = line.substr(p + 1);
                while (!d.cpu_name.empty() && d.cpu_name.front() == ' ') d.cpu_name.erase(0, 1);
            }
        }
    }
    const long cores = sysconf(_SC_NPROCESSORS_ONLN);
    d.cpu_cores = cores > 0 ? (std::int32_t)cores : -1;
#if defined(__x86_64__)
    d.cpu_arch = "x86_64";
#elif defined(__aarch64__)
    d.cpu_arch = "arm64";
#elif defined(__arm__)
    d.cpu_arch = "armv7";
#elif defined(__i386__)
    d.cpu_arch = "x86";
#endif
    double total = -1, avail = -1;
    if (meminfo(total, avail)) d.total_memory = total;

    DeviceBatteryInfo b;
    reset(b);
    plat_battery(b);
    d.has_battery = b.supported && b.state != 5;
    double chassis = 0;
    if (read_num("/sys/class/dmi/id/chassis_type", chassis))
    {
        const int c = (int)chassis;
        if (c == 8 || c == 9 || c == 10 || c == 14 || c == 31 || c == 32) d.form_factor = 4;          // laptops / convertibles
        else if (c == 30) d.form_factor = 2;                                                           // tablet
        else if ((c >= 3 && c <= 7) || c == 13 || c == 15 || c == 16 || c == 35 || c == 36) d.form_factor = 3; // desktops
    }
    if (d.form_factor == 0) d.form_factor = d.has_battery ? 4 : 3;
}

void plat_safe_area(DeviceSafeArea& s)
{
    // Desktop windows have no notches: the whole window is safe. Without its size (no X server) the insets can't be
    // scaled, so the answer is "unknown"
    double w = 0, h = 0;
    static GameWindow* window = new GameWindow(); // used on the game thread only
    if (!window->size(w, h)) return;
    s.supported = true;
    s.width = w;
    s.height = h;
}

void plat_start() {}
void plat_stop() {}
bool plat_battery_events() { return exists("/sys/class/power_supply"); }
bool plat_thermal_events() { return exists("/sys/class/thermal/thermal_zone0"); }
bool plat_memory_events() { return exists("/proc/meminfo"); }
const char* plat_name() { return "linux"; }
} // namespace di

#endif
