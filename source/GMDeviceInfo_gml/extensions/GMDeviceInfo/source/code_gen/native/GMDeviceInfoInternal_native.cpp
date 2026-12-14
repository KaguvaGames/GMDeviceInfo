// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMDeviceInfoInternal_native.h"
#include "GMDeviceInfoInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMDeviceInfo_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT double __EXT_NATIVE__device_info_get_battery(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = device_info_get_battery();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceBatteryInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_get_thermal(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = device_info_get_thermal();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceThermalInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_get_memory(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = device_info_get_memory();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceMemoryInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_get_device(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = device_info_get_device();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_get_safe_area(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = device_info_get_safe_area();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct DeviceSafeArea
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_battery_level()
{
    auto&& __result = device_info_battery_level();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_battery_state()
{
    auto&& __result = device_info_battery_state();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_low_power_mode()
{
    auto&& __result = device_info_low_power_mode();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_thermal_state()
{
    auto&& __result = device_info_thermal_state();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_memory_pressure()
{
    auto&& __result = device_info_memory_pressure();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_memory_available()
{
    auto&& __result = device_info_memory_available();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_battery_listen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = device_info_battery_listen(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_battery_unlisten()
{
    device_info_battery_unlisten();
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_thermal_listen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = device_info_thermal_listen(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_thermal_unlisten()
{
    device_info_thermal_unlisten();
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_memory_listen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = device_info_memory_listen(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_memory_unlisten()
{
    device_info_memory_unlisten();
    return 0;
}

GMEXPORT double __EXT_NATIVE__device_info_set_poll_interval(double seconds)
{
    auto&& __result = device_info_set_poll_interval(static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_simulate_battery(double level, double state, double low_power_mode)
{
    auto&& __result = device_info_simulate_battery(static_cast<double>(level), static_cast<std::int32_t>(state), static_cast<bool>(low_power_mode));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_simulate_thermal(double state)
{
    auto&& __result = device_info_simulate_thermal(static_cast<std::int32_t>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_simulate_memory_warning(double pressure)
{
    auto&& __result = device_info_simulate_memory_warning(static_cast<std::int32_t>(pressure));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__device_info_simulate_clear()
{
    device_info_simulate_clear();
    return 0;
}

GMEXPORT char* __EXT_NATIVE__device_info_get_version()
{
    static std::string __result;
    __result = device_info_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__device_info_shutdown()
{
    device_info_shutdown();
    return 0;
}

