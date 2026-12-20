// GMDeviceInfo shared core: the API behind the generated entry points (desktop: GMDeviceInfo_native.cpp, iOS:
// ios/GMDeviceInfo_ios.mm). Include di_platform.h first.
#pragma once
#include <cstdint>
#include <string>

#define DI_VERSION "1.1.0"

namespace di
{
gm_structs::DeviceBatteryInfo api_get_battery();
gm_structs::DeviceThermalInfo api_get_thermal();
gm_structs::DeviceMemoryInfo api_get_memory();
gm_structs::DeviceInfo api_get_device();
gm_structs::DeviceSafeArea api_get_safe_area();
gm_structs::DevicePowerInfo api_get_power();
bool api_power_saver();
std::int32_t api_game_mode();
double api_thermal_headroom(std::int32_t forecast_seconds);
std::int32_t api_perf_session_create(double target_us);
std::int32_t api_perf_report_work(double actual_us);
std::int32_t api_perf_update_target(double target_us);
std::int32_t api_perf_session_close();
std::int32_t api_set_game_state(bool is_loading, std::int32_t mode);
std::int32_t api_power_listen(const gm::wire::GMFunction& callback);
void api_power_unlisten();
std::int32_t api_simulate_power(bool power_saver, std::int32_t game_mode);
double api_battery_level();
std::int32_t api_battery_state();
bool api_low_power_mode();
std::int32_t api_thermal_state();
std::int32_t api_memory_pressure();
double api_memory_available();
std::int32_t api_battery_listen(const gm::wire::GMFunction& callback);
void api_battery_unlisten();
std::int32_t api_thermal_listen(const gm::wire::GMFunction& callback);
void api_thermal_unlisten();
std::int32_t api_memory_listen(const gm::wire::GMFunction& callback);
void api_memory_unlisten();
std::int32_t api_set_poll_interval(double seconds);
std::int32_t api_simulate_battery(double level, std::int32_t state, bool low_power_mode);
std::int32_t api_simulate_thermal(std::int32_t state);
std::int32_t api_simulate_memory_warning(std::int32_t pressure);
void api_simulate_clear();
void api_shutdown();
std::string api_get_version();
}
