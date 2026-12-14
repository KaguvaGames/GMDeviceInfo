// GMDeviceInfo: macOS. Battery from IOKit power sources, Low Power Mode and thermal state from NSProcessInfo (with
// their change notifications), memory from Mach / sysctl and a DISPATCH_SOURCE_TYPE_MEMORYPRESSURE source.
#if defined(__APPLE__)
#include <TargetConditionals.h>
#if TARGET_OS_OSX

#include "di_platform.h"

#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>
#include <IOKit/ps/IOPSKeys.h>
#include <IOKit/ps/IOPowerSources.h>
#include <mach/mach.h>
#include <sys/sysctl.h>

#include <mutex>
#include <string>

using namespace gm_structs;

namespace di
{
namespace
{
std::string sysctl_string(const char* name)
{
    size_t size = 0;
    if (sysctlbyname(name, nullptr, &size, nullptr, 0) != 0 || size == 0) return {};
    std::string s(size, '\0');
    if (sysctlbyname(name, s.data(), &size, nullptr, 0) != 0) return {};
    while (!s.empty() && s.back() == '\0') s.pop_back();
    return s;
}

std::mutex g_mtx;
dispatch_source_t g_pressure_source = nil;
id g_thermal_observer = nil;
id g_power_observer = nil;

int pressure_from_flags(unsigned long flags)
{
    if (flags & DISPATCH_MEMORYPRESSURE_CRITICAL) return 2;
    if (flags & DISPATCH_MEMORYPRESSURE_WARN) return 1;
    return 0;
}

bool number(CFDictionaryRef d, CFStringRef key, double& out)
{
    CFTypeRef v = CFDictionaryGetValue(d, key);
    if (!v || CFGetTypeID(v) != CFNumberGetTypeID()) return false;
    return CFNumberGetValue((CFNumberRef)v, kCFNumberDoubleType, &out);
}

bool boolean(CFDictionaryRef d, CFStringRef key, bool& out)
{
    CFTypeRef v = CFDictionaryGetValue(d, key);
    if (!v || CFGetTypeID(v) != CFBooleanGetTypeID()) return false;
    out = CFBooleanGetValue((CFBooleanRef)v);
    return true;
}
} // namespace

void plat_battery(DeviceBatteryInfo& b)
{
    if (@available(macOS 12.0, *))
    {
        b.low_power_mode_supported = true;
        b.low_power_mode = [NSProcessInfo processInfo].isLowPowerModeEnabled;
    }
    CFTypeRef info = IOPSCopyPowerSourcesInfo();
    if (!info) return;
    b.supported = true;
    CFStringRef providing = IOPSGetProvidingPowerSourceType(info);
    const bool on_ac = providing && CFStringCompare(providing, CFSTR(kIOPMACPowerKey), 0) == kCFCompareEqualTo;
    const bool on_battery = providing && CFStringCompare(providing, CFSTR(kIOPMBatteryPowerKey), 0) == kCFCompareEqualTo;

    bool found = false;
    if (CFArrayRef list = IOPSCopyPowerSourcesList(info))
    {
        for (CFIndex i = 0; i < CFArrayGetCount(list) && !found; i++)
        {
            CFDictionaryRef d = IOPSGetPowerSourceDescription(info, CFArrayGetValueAtIndex(list, i));
            if (!d) continue;
            CFTypeRef type = CFDictionaryGetValue(d, CFSTR(kIOPSTypeKey));
            if (!type || CFGetTypeID(type) != CFStringGetTypeID() ||
                CFStringCompare((CFStringRef)type, CFSTR(kIOPSInternalBatteryType), 0) != kCFCompareEqualTo)
                continue;
            bool present = true;
            boolean(d, CFSTR(kIOPSIsPresentKey), present);
            if (!present) continue;
            found = true;
            double cur = -1, max = -1;
            if (number(d, CFSTR(kIOPSCurrentCapacityKey), cur) && number(d, CFSTR(kIOPSMaxCapacityKey), max) && max > 0)
                b.level = cur / max;
            bool charging = false, charged = false;
            boolean(d, CFSTR(kIOPSIsChargingKey), charging);
            boolean(d, CFSTR(kIOPSIsChargedKey), charged);
            if (charging) b.state = 2;
            else if (on_battery) b.state = 1;
            else if (charged || (b.level >= 0.995)) b.state = 3;
            else if (on_ac) b.state = 4;
            double minutes = -1;
            if (b.state == 1 && number(d, CFSTR(kIOPSTimeToEmptyKey), minutes) && minutes > 0) b.seconds_to_empty = minutes * 60.0;
            if (b.state == 2 && number(d, CFSTR(kIOPSTimeToFullChargeKey), minutes) && minutes > 0) b.seconds_to_full = minutes * 60.0;
            double temp = 0;
            if (number(d, CFSTR("Temperature"), temp)) b.temperature = temp, b.has_temperature = true;
        }
        CFRelease(list);
    }
    CFRelease(info);
    if (!found)
    {
        b.state = 5; // NoBattery (Mac mini, iMac, Mac Studio, Mac Pro)
        b.source = 2;
        return;
    }
    b.source = on_ac ? 2 : (on_battery ? 1 : 0);
}

void plat_thermal(DeviceThermalInfo& t)
{
    t.supported = true;
    const NSProcessInfoThermalState s = [NSProcessInfo processInfo].thermalState;
    t.platform_status = (std::int32_t)s;
    switch (s)
    {
    case NSProcessInfoThermalStateNominal: t.state = 0; break;
    case NSProcessInfoThermalStateFair: t.state = 1; break;
    case NSProcessInfoThermalStateSerious: t.state = 2; break;
    case NSProcessInfoThermalStateCritical: t.state = 3; break;
    default: t.state = -1; break;
    }
}

void plat_memory(MemorySample& m)
{
    m.info.total = (double)[NSProcessInfo processInfo].physicalMemory;

    vm_size_t page = 0;
    host_page_size(mach_host_self(), &page);
    vm_statistics64_data_t vm{};
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
    if (host_statistics64(mach_host_self(), HOST_VM_INFO64, (host_info64_t)&vm, &count) == KERN_SUCCESS)
        m.info.available = (double)(vm.free_count + vm.inactive_count + vm.purgeable_count + vm.speculative_count) * (double)page;

    task_vm_info_data_t ti{};
    mach_msg_type_number_t tcount = TASK_VM_INFO_COUNT;
    if (task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&ti, &tcount) == KERN_SUCCESS)
        m.info.app_used = (double)ti.phys_footprint;

    int level = 0;
    size_t size = sizeof(level);
    if (sysctlbyname("kern.memorystatus_vm_pressure_level", &level, &size, nullptr, 0) == 0)
    {
        m.platform_level = level;
        m.info.pressure = (level >= 4) ? 2 : (level >= 2 ? 1 : 0);
        m.source = "memorypressure";
    }
    m.info.low_memory = m.info.pressure == 2;
}

void plat_device(DeviceInfo& d)
{
    d.os_name = "macOS";
    const NSOperatingSystemVersion v = [NSProcessInfo processInfo].operatingSystemVersion;
    d.os_version = std::to_string(v.majorVersion) + "." + std::to_string(v.minorVersion) +
                   (v.patchVersion ? "." + std::to_string(v.patchVersion) : std::string());
    d.model = sysctl_string("hw.model");
    d.manufacturer = "Apple";
    d.cpu_name = sysctl_string("machdep.cpu.brand_string");
    int cores = 0;
    size_t size = sizeof(cores);
    if (sysctlbyname("hw.logicalcpu", &cores, &size, nullptr, 0) == 0) d.cpu_cores = cores;
#if defined(__aarch64__) || defined(__arm64__)
    d.cpu_arch = "arm64";
#else
    int translated = 0;
    size = sizeof(translated);
    d.cpu_arch = "x86_64"; // also under Rosetta 2 (sysctl.proc_translated = 1)
    (void)sysctlbyname("sysctl.proc_translated", &translated, &size, nullptr, 0);
#endif
    d.total_memory = (double)[NSProcessInfo processInfo].physicalMemory;
    DeviceBatteryInfo b;
    reset(b);
    plat_battery(b);
    d.has_battery = b.supported && b.state != 5;
    d.form_factor = d.has_battery ? 4 : 3;
}

void plat_safe_area(DeviceSafeArea& s)
{
    s.supported = true;
    __block NSRect frame = NSZeroRect;
    __block CGFloat scale = 1.0;
    __block NSEdgeInsets insets = NSEdgeInsetsMake(0, 0, 0, 0);
    void (^read)(void) = ^{
        // the game's window: the largest visible one (mainWindow is nil while the app is in the background, and the
        // runner can own small helper windows)
        NSWindow* w = nil;
        CGFloat best = -1;
        for (NSWindow* cand in [NSApp windows])
        {
            if (!cand.visible) continue;
            const NSSize sz = [cand contentRectForFrameRect:cand.frame].size;
            if (sz.width * sz.height > best)
            {
                best = sz.width * sz.height;
                w = cand;
            }
        }
        if (!w) w = [NSApp mainWindow];
        if (!w) return;
        frame = [w contentRectForFrameRect:w.frame];
        scale = w.backingScaleFactor;
        // the notch only covers a window that fills the screen
        if ((w.styleMask & NSWindowStyleMaskFullScreen) != 0)
            if (@available(macOS 12.0, *)) insets = w.screen.safeAreaInsets;
    };
    static std::mutex cache_mtx;
    static DeviceSafeArea cache{true, 0, 0, 0, 0, 0, 0};
    void (^store)(void) = ^{
        std::lock_guard<std::mutex> lock(cache_mtx);
        cache.width = frame.size.width * scale;
        cache.height = frame.size.height * scale;
        cache.left = insets.left * scale;
        cache.top = insets.top * scale;
        cache.right = insets.right * scale;
        cache.bottom = insets.bottom * scale;
    };
    if ([NSThread isMainThread])
    {
        read();
        store();
    }
    else
    {
        // AppKit wants the main thread; never block on it (it may be waiting for the game thread): answer with the
        // last value and refresh it for the next call
        dispatch_async(dispatch_get_main_queue(), ^{
            read();
            store();
        });
    }
    std::lock_guard<std::mutex> lock(cache_mtx);
    s = cache;
}

void plat_start()
{
    std::lock_guard<std::mutex> lock(g_mtx);
    if (!g_pressure_source)
    {
        g_pressure_source = dispatch_source_create(DISPATCH_SOURCE_TYPE_MEMORYPRESSURE, 0,
            DISPATCH_MEMORYPRESSURE_NORMAL | DISPATCH_MEMORYPRESSURE_WARN | DISPATCH_MEMORYPRESSURE_CRITICAL,
            dispatch_get_global_queue(QOS_CLASS_UTILITY, 0));
        if (g_pressure_source)
        {
            dispatch_source_t src = g_pressure_source;
            dispatch_source_set_event_handler(src, ^{
                const unsigned long flags = dispatch_source_get_data(src);
                di::push_memory_event(pressure_from_flags(flags), "memorypressure", (std::int32_t)flags);
            });
            dispatch_resume(src);
        }
    }
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    if (!g_thermal_observer)
        g_thermal_observer = [nc addObserverForName:NSProcessInfoThermalStateDidChangeNotification object:nil queue:nil
                                         usingBlock:^(NSNotification*) { di::wake(); }];
    if (@available(macOS 12.0, *))
        if (!g_power_observer)
            g_power_observer = [nc addObserverForName:NSProcessInfoPowerStateDidChangeNotification object:nil queue:nil
                                           usingBlock:^(NSNotification*) { di::wake(); }];
}

void plat_stop()
{
    std::lock_guard<std::mutex> lock(g_mtx);
    if (g_pressure_source)
    {
        dispatch_source_cancel(g_pressure_source);
        g_pressure_source = nil;
    }
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    if (g_thermal_observer) [nc removeObserver:g_thermal_observer];
    if (g_power_observer) [nc removeObserver:g_power_observer];
    g_thermal_observer = g_power_observer = nil;
}

bool plat_battery_events() { return true; }
bool plat_thermal_events() { return true; }
bool plat_memory_events() { return true; }
const char* plat_name() { return "macos"; }
} // namespace di

#endif
#endif
