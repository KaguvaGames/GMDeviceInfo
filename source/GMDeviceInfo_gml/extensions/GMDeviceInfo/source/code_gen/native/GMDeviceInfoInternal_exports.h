// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMDeviceInfo_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT double __EXT_NATIVE__device_info_get_battery(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_get_thermal(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_get_memory(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_get_device(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_get_safe_area(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_get_power(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_battery_level();
GMEXPORT double __EXT_NATIVE__device_info_battery_state();
GMEXPORT double __EXT_NATIVE__device_info_low_power_mode();
GMEXPORT double __EXT_NATIVE__device_info_thermal_state();
GMEXPORT double __EXT_NATIVE__device_info_memory_pressure();
GMEXPORT double __EXT_NATIVE__device_info_memory_available();
GMEXPORT double __EXT_NATIVE__device_info_power_saver();
GMEXPORT double __EXT_NATIVE__device_info_game_mode();
GMEXPORT double __EXT_NATIVE__device_info_thermal_headroom(double forecast_seconds);
GMEXPORT double __EXT_NATIVE__device_info_perf_session_create(double target_us);
GMEXPORT double __EXT_NATIVE__device_info_perf_report_work(double actual_us);
GMEXPORT double __EXT_NATIVE__device_info_perf_update_target(double target_us);
GMEXPORT double __EXT_NATIVE__device_info_perf_session_close();
GMEXPORT double __EXT_NATIVE__device_info_set_game_state(double is_loading, double mode);
GMEXPORT double __EXT_NATIVE__device_info_battery_listen(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_battery_unlisten();
GMEXPORT double __EXT_NATIVE__device_info_thermal_listen(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_thermal_unlisten();
GMEXPORT double __EXT_NATIVE__device_info_memory_listen(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_memory_unlisten();
GMEXPORT double __EXT_NATIVE__device_info_power_listen(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__device_info_power_unlisten();
GMEXPORT double __EXT_NATIVE__device_info_set_poll_interval(double seconds);
GMEXPORT double __EXT_NATIVE__device_info_simulate_battery(double level, double state, double low_power_mode);
GMEXPORT double __EXT_NATIVE__device_info_simulate_thermal(double state);
GMEXPORT double __EXT_NATIVE__device_info_simulate_memory_warning(double pressure);
GMEXPORT double __EXT_NATIVE__device_info_simulate_power(double power_saver, double game_mode);
GMEXPORT double __EXT_NATIVE__device_info_simulate_clear();
GMEXPORT char* __EXT_NATIVE__device_info_get_version();
GMEXPORT double __EXT_NATIVE__device_info_shutdown();

