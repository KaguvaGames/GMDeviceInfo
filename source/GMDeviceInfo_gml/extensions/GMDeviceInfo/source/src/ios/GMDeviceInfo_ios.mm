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
- (gm_structs::DevicePowerInfo)device_info_get_power { return di::api_get_power(); }
- (double)device_info_battery_level { return di::api_battery_level(); }
- (std::int32_t)device_info_battery_state { return di::api_battery_state(); }
- (bool)device_info_low_power_mode { return di::api_low_power_mode(); }
- (std::int32_t)device_info_thermal_state { return di::api_thermal_state(); }
- (std::int32_t)device_info_memory_pressure { return di::api_memory_pressure(); }
- (double)device_info_memory_available { return di::api_memory_available(); }
- (bool)device_info_power_saver { return di::api_power_saver(); }
- (std::int32_t)device_info_game_mode { return di::api_game_mode(); }
- (double)device_info_thermal_headroom:(std::int32_t)forecast_seconds { return di::api_thermal_headroom(forecast_seconds); }
- (std::int32_t)device_info_perf_session_create:(double)target_us { return di::api_perf_session_create(target_us); }
- (std::int32_t)device_info_perf_report_work:(double)actual_us { return di::api_perf_report_work(actual_us); }
- (std::int32_t)device_info_perf_update_target:(double)target_us { return di::api_perf_update_target(target_us); }
- (std::int32_t)device_info_perf_session_close { return di::api_perf_session_close(); }
- (std::int32_t)device_info_set_game_state:(bool)is_loading mode:(std::int32_t)mode
{
    return di::api_set_game_state(is_loading, mode);
}
- (std::int32_t)device_info_battery_listen:(gm::wire::GMFunction)callback { return di::api_battery_listen(callback); }
- (void)device_info_battery_unlisten { di::api_battery_unlisten(); }
- (std::int32_t)device_info_thermal_listen:(gm::wire::GMFunction)callback { return di::api_thermal_listen(callback); }
- (void)device_info_thermal_unlisten { di::api_thermal_unlisten(); }
- (std::int32_t)device_info_memory_listen:(gm::wire::GMFunction)callback { return di::api_memory_listen(callback); }
- (void)device_info_memory_unlisten { di::api_memory_unlisten(); }
- (std::int32_t)device_info_power_listen:(gm::wire::GMFunction)callback { return di::api_power_listen(callback); }
- (void)device_info_power_unlisten { di::api_power_unlisten(); }
- (std::int32_t)device_info_set_poll_interval:(double)seconds { return di::api_set_poll_interval(seconds); }
- (std::int32_t)device_info_simulate_battery:(double)level state:(std::int32_t)state low_power_mode:(bool)low_power_mode
{
    return di::api_simulate_battery(level, state, low_power_mode);
}
- (std::int32_t)device_info_simulate_thermal:(std::int32_t)state { return di::api_simulate_thermal(state); }
- (std::int32_t)device_info_simulate_memory_warning:(std::int32_t)pressure { return di::api_simulate_memory_warning(pressure); }
- (std::int32_t)device_info_simulate_power:(bool)power_saver game_mode:(std::int32_t)game_mode
{
    return di::api_simulate_power(power_saver, game_mode);
}
- (void)device_info_simulate_clear { di::api_simulate_clear(); }
- (std::string)device_info_get_version { return di::api_get_version(); }
- (void)device_info_shutdown { di::api_shutdown(); }

@end
