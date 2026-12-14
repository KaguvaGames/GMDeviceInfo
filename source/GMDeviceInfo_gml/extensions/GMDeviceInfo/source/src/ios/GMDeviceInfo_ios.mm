// GMDeviceInfo iOS entry points: each one forwards to the shared core (src/native/di_core.cpp, compiled by
// di_core_ios.mm), which reads the device through di_ios.mm.
#import "GMDeviceInfo_ios.h"

#define DI_TARGET_IOS 1
#include "../native/di_platform.h"
#include "../native/di_core.h"

namespace di { void ios_prepare(); }

@implementation GMDeviceInfo

- (instancetype)init
{
    self = [super init];
    if (self) di::ios_prepare();
    return self;
}

- (gm_structs::DeviceBatteryInfo)device_info_get_battery { return di::api_get_battery(); }
- (gm_structs::DeviceThermalInfo)device_info_get_thermal { return di::api_get_thermal(); }
- (gm_structs::DeviceMemoryInfo)device_info_get_memory { return di::api_get_memory(); }
- (gm_structs::DeviceInfo)device_info_get_device { return di::api_get_device(); }
- (gm_structs::DeviceSafeArea)device_info_get_safe_area { return di::api_get_safe_area(); }
- (double)device_info_battery_level { return di::api_battery_level(); }
- (std::int32_t)device_info_battery_state { return di::api_battery_state(); }
- (bool)device_info_low_power_mode { return di::api_low_power_mode(); }
- (std::int32_t)device_info_thermal_state { return di::api_thermal_state(); }
- (std::int32_t)device_info_memory_pressure { return di::api_memory_pressure(); }
- (double)device_info_memory_available { return di::api_memory_available(); }
- (std::int32_t)device_info_battery_listen:(gm::wire::GMFunction)callback { return di::api_battery_listen(callback); }
- (void)device_info_battery_unlisten { di::api_battery_unlisten(); }
- (std::int32_t)device_info_thermal_listen:(gm::wire::GMFunction)callback { return di::api_thermal_listen(callback); }
- (void)device_info_thermal_unlisten { di::api_thermal_unlisten(); }
- (std::int32_t)device_info_memory_listen:(gm::wire::GMFunction)callback { return di::api_memory_listen(callback); }
- (void)device_info_memory_unlisten { di::api_memory_unlisten(); }
- (std::int32_t)device_info_set_poll_interval:(double)seconds { return di::api_set_poll_interval(seconds); }
- (std::int32_t)device_info_simulate_battery:(double)level state:(std::int32_t)state low_power_mode:(bool)low_power_mode
{
    return di::api_simulate_battery(level, state, low_power_mode);
}
- (std::int32_t)device_info_simulate_thermal:(std::int32_t)state { return di::api_simulate_thermal(state); }
- (std::int32_t)device_info_simulate_memory_warning:(std::int32_t)pressure { return di::api_simulate_memory_warning(pressure); }
- (void)device_info_simulate_clear { di::api_simulate_clear(); }
- (std::string)device_info_get_version { return di::api_get_version(); }
- (void)device_info_shutdown { di::api_shutdown(); }

@end
