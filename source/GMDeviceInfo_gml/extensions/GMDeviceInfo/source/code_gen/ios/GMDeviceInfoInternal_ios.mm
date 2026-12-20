// ##### extgen :: Auto-generated file do not edit!! #####

#import <objc/runtime.h>
#import "core/GMExtUtils.h"
#import "GMDeviceInfoInternal_ios.h"


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

extern "C" const char* extGetVersion(char* _ext);

// Adapter: matches const signature expected by the C++ API
static const char* ExtGetVersion(const char* ext)
{
    return extGetVersion(const_cast<char*>(ext));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@interface GMDeviceInfoInternal ()
{
    gm::runtime::DispatchQueue __dispatch_queue;
    id<GMDeviceInfoInterface> __impl;
}@end


@implementation GMDeviceInfoInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMDeviceInfoInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    ri.ExtGetVersion = &ExtGetVersion;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (instancetype)init
{
    self = [super init];
    if (self)
    {
        __impl = (id<GMDeviceInfoInterface>)self;
    }
    return self;
}
- (double)__EXT_NATIVE__device_info_get_battery:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_structs::DeviceBatteryInfo __result = [__impl device_info_get_battery];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceBatteryInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__device_info_get_thermal:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_structs::DeviceThermalInfo __result = [__impl device_info_get_thermal];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceThermalInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__device_info_get_memory:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_structs::DeviceMemoryInfo __result = [__impl device_info_get_memory];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceMemoryInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__device_info_get_device:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_structs::DeviceInfo __result = [__impl device_info_get_device];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__device_info_get_safe_area:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_structs::DeviceSafeArea __result = [__impl device_info_get_safe_area];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceSafeArea
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__device_info_get_power:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm_structs::DevicePowerInfo __result = [__impl device_info_get_power];

    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DevicePowerInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

- (double)__EXT_NATIVE__device_info_battery_level
{
    double __result = [__impl device_info_battery_level];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_battery_state
{
    std::int32_t __result = [__impl device_info_battery_state];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_low_power_mode
{
    bool __result = [__impl device_info_low_power_mode];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_thermal_state
{
    std::int32_t __result = [__impl device_info_thermal_state];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_memory_pressure
{
    std::int32_t __result = [__impl device_info_memory_pressure];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_memory_available
{
    double __result = [__impl device_info_memory_available];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_power_saver
{
    bool __result = [__impl device_info_power_saver];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_game_mode
{
    std::int32_t __result = [__impl device_info_game_mode];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_thermal_headroom:(double)forecast_seconds
{
    double __result = [__impl device_info_thermal_headroom:forecast_seconds];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_perf_session_create:(double)target_us
{
    std::int32_t __result = [__impl device_info_perf_session_create:target_us];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_perf_report_work:(double)actual_us
{
    std::int32_t __result = [__impl device_info_perf_report_work:actual_us];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_perf_update_target:(double)target_us
{
    std::int32_t __result = [__impl device_info_perf_update_target:target_us];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_perf_session_close
{
    std::int32_t __result = [__impl device_info_perf_session_close];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_set_game_state:(double)is_loading arg1:(double)mode
{
    std::int32_t __result = [__impl device_info_set_game_state:is_loading mode:static_cast<std::int32_t>(mode)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_battery_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl device_info_battery_listen:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_battery_unlisten
{
    [__impl device_info_battery_unlisten];

    return 0;
}

- (double)__EXT_NATIVE__device_info_thermal_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl device_info_thermal_listen:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_thermal_unlisten
{
    [__impl device_info_thermal_unlisten];

    return 0;
}

- (double)__EXT_NATIVE__device_info_memory_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl device_info_memory_listen:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_memory_unlisten
{
    [__impl device_info_memory_unlisten];

    return 0;
}

- (double)__EXT_NATIVE__device_info_power_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    std::int32_t __result = [__impl device_info_power_listen:callback];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_power_unlisten
{
    [__impl device_info_power_unlisten];

    return 0;
}

- (double)__EXT_NATIVE__device_info_set_poll_interval:(double)seconds
{
    std::int32_t __result = [__impl device_info_set_poll_interval:seconds];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_simulate_battery:(double)level arg1:(double)state arg2:(double)low_power_mode
{
    std::int32_t __result = [__impl device_info_simulate_battery:level state:static_cast<std::int32_t>(state) low_power_mode:static_cast<bool>(low_power_mode)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_simulate_thermal:(double)state
{
    std::int32_t __result = [__impl device_info_simulate_thermal:state];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_simulate_memory_warning:(double)pressure
{
    std::int32_t __result = [__impl device_info_simulate_memory_warning:pressure];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_simulate_power:(double)power_saver arg1:(double)game_mode
{
    std::int32_t __result = [__impl device_info_simulate_power:power_saver game_mode:static_cast<std::int32_t>(game_mode)];

    return static_cast<double>(__result);
}

- (double)__EXT_NATIVE__device_info_simulate_clear
{
    [__impl device_info_simulate_clear];

    return 0;
}

- (char*)__EXT_NATIVE__device_info_get_version
{
    static std::string __result;
    __result = [__impl device_info_get_version];

    return (char*)__result.c_str();
}

- (double)__EXT_NATIVE__device_info_shutdown
{
    [__impl device_info_shutdown];

    return 0;
}

// Internal function used for fetching dispatched function calls to GML
- (double)__EXT_NATIVE__GMDeviceInfo_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

@end

