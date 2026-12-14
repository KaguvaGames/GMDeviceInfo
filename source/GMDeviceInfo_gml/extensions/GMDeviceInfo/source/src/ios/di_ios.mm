// GMDeviceInfo: iOS / iPadOS. Battery from UIDevice (battery monitoring), Low Power Mode and thermal state from
// NSProcessInfo, memory from Mach + os_proc_available_memory, memory warnings from
// UIApplicationDidReceiveMemoryWarningNotification and a DISPATCH_SOURCE_TYPE_MEMORYPRESSURE source, safe area from
// the key window. UIKit is only touched on the main thread; other threads read the last values it left.
#define DI_TARGET_IOS 1
#include "../native/di_platform.h"

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#include <TargetConditionals.h>
#include <mach/mach.h>
#include <os/proc.h>
#include <sys/utsname.h>

#include <atomic>
#include <mutex>
#include <string>

using namespace gm_structs;

namespace di
{
namespace
{
std::mutex g_mtx;
// last values read on the main thread
float g_level = -1.f;
int g_ui_state = 0; // UIDeviceBatteryState
bool g_battery_read = false;
DeviceSafeArea g_safe{false, 0, 0, 0, 0, 0, 0};
std::atomic<int> g_pressure{0};
std::atomic<int> g_pressure_flags{1};

dispatch_source_t g_pressure_source = nil;
NSMutableArray* g_observers = nil;

void on_main(void (^block)(void))
{
    if ([NSThread isMainThread]) block();
    else dispatch_async(dispatch_get_main_queue(), block);
}

// main thread only
void refresh_battery()
{
    UIDevice* d = [UIDevice currentDevice];
    if (!d.batteryMonitoringEnabled) d.batteryMonitoringEnabled = YES;
    std::lock_guard<std::mutex> lock(g_mtx);
    g_level = d.batteryLevel;
    g_ui_state = (int)d.batteryState;
    g_battery_read = true;
}

UIWindow* key_window()
{
    UIWindow* best = nil;
    if (@available(iOS 13.0, *))
    {
        for (UIScene* scene in [UIApplication sharedApplication].connectedScenes)
        {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow* w in ((UIWindowScene*)scene).windows)
            {
                if (w.isKeyWindow) return w;
                if (!best) best = w;
            }
        }
    }
    if (!best)
    {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        best = [UIApplication sharedApplication].keyWindow;
        if (!best) best = [UIApplication sharedApplication].windows.firstObject;
#pragma clang diagnostic pop
    }
    return best;
}

// main thread only
void refresh_safe_area()
{
    UIWindow* w = key_window();
    DeviceSafeArea s{false, 0, 0, 0, 0, 0, 0};
    if (w)
    {
        const CGFloat k = w.screen ? w.screen.nativeScale : w.traitCollection.displayScale;
        const UIEdgeInsets in = w.safeAreaInsets;
        s.supported = true;
        s.left = in.left * k;
        s.top = in.top * k;
        s.right = in.right * k;
        s.bottom = in.bottom * k;
        s.width = w.bounds.size.width * k;
        s.height = w.bounds.size.height * k;
    }
    std::lock_guard<std::mutex> lock(g_mtx);
    g_safe = s;
}

int pressure_from_flags(unsigned long flags)
{
    if (flags & DISPATCH_MEMORYPRESSURE_CRITICAL) return 2;
    if (flags & DISPATCH_MEMORYPRESSURE_WARN) return 1;
    return 0;
}

double available_bytes()
{
    if (@available(iOS 13.0, *)) return (double)os_proc_available_memory();
    return -1;
}
} // namespace

// Called when the extension loads: battery monitoring takes a moment to give its first reading
void ios_prepare()
{
    on_main(^{
        refresh_battery();
    });
}

void plat_battery(DeviceBatteryInfo& b)
{
    if ([NSThread isMainThread]) refresh_battery();
    float level;
    int st;
    bool read;
    {
        std::lock_guard<std::mutex> lock(g_mtx);
        level = g_level;
        st = g_ui_state;
        read = g_battery_read;
    }
    b.low_power_mode_supported = true;
    b.low_power_mode = [NSProcessInfo processInfo].isLowPowerModeEnabled;
    if (!read) return;
    b.supported = true;
    b.level = level >= 0 ? (double)level : -1;
    switch ((UIDeviceBatteryState)st)
    {
    case UIDeviceBatteryStateUnplugged: b.state = 1; b.source = 1; break;
    case UIDeviceBatteryStateCharging: b.state = 2; break;
    case UIDeviceBatteryStateFull: b.state = 3; break;
    default: b.state = 0; break; // Unknown: the simulator, or monitoring not ready yet
    }
#if TARGET_OS_SIMULATOR
    if (b.state == 0) b.supported = false;
#endif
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
    m.info.app_available = available_bytes();
    if (m.info.app_available == 0) m.info.app_available = -1; // 0 = no limit known (simulator)
    m.info.pressure = g_pressure.load();
    m.info.low_memory = m.info.pressure == 2;
    m.platform_level = g_pressure_flags.load();
    m.source = "memorypressure";
}

void plat_device(DeviceInfo& d)
{
    utsname u{};
    uname(&u);
    d.model = u.machine;
#if TARGET_OS_SIMULATOR
    if (const char* sim = getenv("SIMULATOR_MODEL_IDENTIFIER")) d.model = sim;
    d.is_emulator = true;
#endif
    d.manufacturer = "Apple";
    const UIUserInterfaceIdiom idiom = [UIDevice currentDevice].userInterfaceIdiom;
    d.os_name = (idiom == UIUserInterfaceIdiomPad) ? "iPadOS" : "iOS";
    const NSOperatingSystemVersion v = [NSProcessInfo processInfo].operatingSystemVersion;
    d.os_version = std::to_string(v.majorVersion) + "." + std::to_string(v.minorVersion) +
                   (v.patchVersion ? "." + std::to_string(v.patchVersion) : std::string());
    d.cpu_cores = (std::int32_t)[NSProcessInfo processInfo].activeProcessorCount;
#if defined(__aarch64__) || defined(__arm64__)
    d.cpu_arch = "arm64";
#else
    d.cpu_arch = "x86_64";
#endif
    d.total_memory = (double)[NSProcessInfo processInfo].physicalMemory;
    switch (idiom)
    {
    case UIUserInterfaceIdiomPhone: d.form_factor = 1; break;
    case UIUserInterfaceIdiomPad: d.form_factor = 2; break;
    case UIUserInterfaceIdiomTV: d.form_factor = 5; break;
    default: d.form_factor = 0; break;
    }
    if (@available(iOS 14.0, *))
        if ([NSProcessInfo processInfo].isiOSAppOnMac) d.form_factor = 3;
    d.has_battery = idiom == UIUserInterfaceIdiomPhone || idiom == UIUserInterfaceIdiomPad;
#if TARGET_OS_SIMULATOR
    d.has_battery = false;
#endif
}

void plat_safe_area(DeviceSafeArea& s)
{
    if ([NSThread isMainThread]) refresh_safe_area();
    else on_main(^{ refresh_safe_area(); });
    std::lock_guard<std::mutex> lock(g_mtx);
    s = g_safe;
}

void plat_start()
{
    on_main(^{
        refresh_battery();
        if (g_observers) return;
        g_observers = [NSMutableArray array];
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        NSOperationQueue* q = [NSOperationQueue mainQueue];
        void (^battery)(NSNotification*) = ^(NSNotification*) {
            refresh_battery();
            di::wake();
        };
        [g_observers addObject:[nc addObserverForName:UIDeviceBatteryLevelDidChangeNotification object:nil queue:q usingBlock:battery]];
        [g_observers addObject:[nc addObserverForName:UIDeviceBatteryStateDidChangeNotification object:nil queue:q usingBlock:battery]];
        [g_observers addObject:[nc addObserverForName:NSProcessInfoPowerStateDidChangeNotification object:nil queue:q
                                           usingBlock:^(NSNotification*) { di::wake(); }]];
        [g_observers addObject:[nc addObserverForName:NSProcessInfoThermalStateDidChangeNotification object:nil queue:q
                                           usingBlock:^(NSNotification*) { di::wake(); }]];
        [g_observers addObject:[nc addObserverForName:UIApplicationDidReceiveMemoryWarningNotification object:nil queue:q
                                           usingBlock:^(NSNotification*) {
                                               if (g_pressure.load() < 1) g_pressure.store(1);
                                               di::push_memory_event(g_pressure.load(), "didReceiveMemoryWarning", g_pressure_flags.load());
                                           }]];
    });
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
                g_pressure_flags.store((int)flags);
                g_pressure.store(pressure_from_flags(flags));
                di::push_memory_event(pressure_from_flags(flags), "memorypressure", (std::int32_t)flags);
            });
            dispatch_resume(src);
        }
    }
}

void plat_stop()
{
    if (g_pressure_source)
    {
        dispatch_source_cancel(g_pressure_source);
        g_pressure_source = nil;
    }
    on_main(^{
        if (!g_observers) return;
        for (id o in g_observers) [[NSNotificationCenter defaultCenter] removeObserver:o];
        g_observers = nil;
    });
}

bool plat_battery_events() { return true; }
bool plat_thermal_events() { return true; }
bool plat_memory_events() { return true; }
const char* plat_name() { return "ios"; }
} // namespace di
