// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#import <Foundation/Foundation.h>

#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class DeviceInfoError : std::int32_t
    {
        Ok = 0,
        Unsupported = -1,
        InvalidArgument = -2,
        NoSession = -3,
        Failed = -4
    };

    enum class DeviceBatteryState : std::int32_t
    {
        Unknown = 0,
        Discharging = 1,
        Charging = 2,
        Full = 3,
        NotCharging = 4,
        NoBattery = 5
    };

    enum class DevicePowerSource : std::int32_t
    {
        Unknown = 0,
        Battery = 1,
        Mains = 2,
        Usb = 3,
        Wireless = 4,
        Dock = 5
    };

    enum class DeviceThermalState : std::int32_t
    {
        Unknown = -1,
        Nominal = 0,
        Fair = 1,
        Serious = 2,
        Critical = 3
    };

    enum class DeviceMemoryPressure : std::int32_t
    {
        Unknown = -1,
        Normal = 0,
        Warning = 1,
        Critical = 2
    };

    enum class DeviceFormFactor : std::int32_t
    {
        Unknown = 0,
        Phone = 1,
        Tablet = 2,
        Desktop = 3,
        Laptop = 4,
        Tv = 5
    };

    enum class DeviceGameMode : std::int32_t
    {
        Unknown = -1,
        Unsupported = 0,
        Standard = 1,
        Performance = 2,
        Battery = 3,
        Custom = 4
    };

    enum class DeviceGameStateMode : std::int32_t
    {
        Unknown = 0,
        None = 1,
        GameplayInterruptible = 2,
        GameplayUninterruptible = 3,
        Content = 4
    };

}


namespace gm_structs
{
    struct DeviceBatteryInfo;
    struct DeviceThermalInfo;
    struct DeviceMemoryInfo;
    struct DeviceMemoryEvent;
    struct DeviceInfo;
    struct DeviceSafeArea;
    struct DevicePowerInfo;

    struct DeviceBatteryInfo
    {
        bool supported;
        double level;
        std::int32_t state;
        std::int32_t source;
        bool plugged;
        bool low_power_mode;
        bool low_power_mode_supported;
        double seconds_to_empty;
        double seconds_to_full;
        double temperature;
        bool has_temperature;
        bool simulated;
    };

    struct DeviceThermalInfo
    {
        bool supported;
        std::int32_t state;
        std::int32_t platform_status;
        double headroom;
        double temperature;
        bool has_temperature;
        bool simulated;
    };

    struct DeviceMemoryInfo
    {
        double total;
        double available;
        double app_used;
        double app_available;
        std::int32_t pressure;
        bool low_memory;
        bool low_ram_device;
    };

    struct DeviceMemoryEvent
    {
        std::int32_t pressure;
        std::string source;
        std::int32_t platform_level;
        double available;
        double app_used;
        bool simulated;
    };

    struct DeviceInfo
    {
        std::string model;
        std::string manufacturer;
        std::string os_name;
        std::string os_version;
        std::int32_t api_level;
        std::string browser;
        std::int32_t cpu_cores;
        std::string cpu_arch;
        std::string cpu_name;
        double total_memory;
        std::int32_t form_factor;
        bool is_emulator;
        bool has_battery;
    };

    struct DeviceSafeArea
    {
        bool supported;
        double left;
        double top;
        double right;
        double bottom;
        double width;
        double height;
    };

    struct DevicePowerInfo
    {
        bool power_saver_supported;
        bool power_saver;
        std::int32_t game_mode;
        bool game_state_supported;
        bool perf_hint_supported;
        bool perf_session_active;
        double perf_preferred_rate_us;
        bool simulated;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::DeviceBatteryInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::DeviceBatteryInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.supported);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.source);
        gm::wire::codec::writeValue(_buf, obj.plugged);
        gm::wire::codec::writeValue(_buf, obj.low_power_mode);
        gm::wire::codec::writeValue(_buf, obj.low_power_mode_supported);
        gm::wire::codec::writeValue(_buf, obj.seconds_to_empty);
        gm::wire::codec::writeValue(_buf, obj.seconds_to_full);
        gm::wire::codec::writeValue(_buf, obj.temperature);
        gm::wire::codec::writeValue(_buf, obj.has_temperature);
        gm::wire::codec::writeValue(_buf, obj.simulated);
    }

    template<>
    inline gm_structs::DeviceBatteryInfo readValue<gm_structs::DeviceBatteryInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DeviceBatteryInfo obj;
        obj.supported = gm::wire::codec::readValue<bool>(_buf);
        obj.level = gm::wire::codec::readValue<double>(_buf);
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.source = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.plugged = gm::wire::codec::readValue<bool>(_buf);
        obj.low_power_mode = gm::wire::codec::readValue<bool>(_buf);
        obj.low_power_mode_supported = gm::wire::codec::readValue<bool>(_buf);
        obj.seconds_to_empty = gm::wire::codec::readValue<double>(_buf);
        obj.seconds_to_full = gm::wire::codec::readValue<double>(_buf);
        obj.temperature = gm::wire::codec::readValue<double>(_buf);
        obj.has_temperature = gm::wire::codec::readValue<bool>(_buf);
        obj.simulated = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DeviceThermalInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::DeviceThermalInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.supported);
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.platform_status);
        gm::wire::codec::writeValue(_buf, obj.headroom);
        gm::wire::codec::writeValue(_buf, obj.temperature);
        gm::wire::codec::writeValue(_buf, obj.has_temperature);
        gm::wire::codec::writeValue(_buf, obj.simulated);
    }

    template<>
    inline gm_structs::DeviceThermalInfo readValue<gm_structs::DeviceThermalInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DeviceThermalInfo obj;
        obj.supported = gm::wire::codec::readValue<bool>(_buf);
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.platform_status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.headroom = gm::wire::codec::readValue<double>(_buf);
        obj.temperature = gm::wire::codec::readValue<double>(_buf);
        obj.has_temperature = gm::wire::codec::readValue<bool>(_buf);
        obj.simulated = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DeviceMemoryInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::DeviceMemoryInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.total);
        gm::wire::codec::writeValue(_buf, obj.available);
        gm::wire::codec::writeValue(_buf, obj.app_used);
        gm::wire::codec::writeValue(_buf, obj.app_available);
        gm::wire::codec::writeValue(_buf, obj.pressure);
        gm::wire::codec::writeValue(_buf, obj.low_memory);
        gm::wire::codec::writeValue(_buf, obj.low_ram_device);
    }

    template<>
    inline gm_structs::DeviceMemoryInfo readValue<gm_structs::DeviceMemoryInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DeviceMemoryInfo obj;
        obj.total = gm::wire::codec::readValue<double>(_buf);
        obj.available = gm::wire::codec::readValue<double>(_buf);
        obj.app_used = gm::wire::codec::readValue<double>(_buf);
        obj.app_available = gm::wire::codec::readValue<double>(_buf);
        obj.pressure = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.low_memory = gm::wire::codec::readValue<bool>(_buf);
        obj.low_ram_device = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DeviceMemoryEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::DeviceMemoryEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.pressure);
        gm::wire::codec::writeValue(_buf, obj.source);
        gm::wire::codec::writeValue(_buf, obj.platform_level);
        gm::wire::codec::writeValue(_buf, obj.available);
        gm::wire::codec::writeValue(_buf, obj.app_used);
        gm::wire::codec::writeValue(_buf, obj.simulated);
    }

    template<>
    inline gm_structs::DeviceMemoryEvent readValue<gm_structs::DeviceMemoryEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DeviceMemoryEvent obj;
        obj.pressure = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.source = gm::wire::codec::readValue<std::string>(_buf);
        obj.platform_level = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.available = gm::wire::codec::readValue<double>(_buf);
        obj.app_used = gm::wire::codec::readValue<double>(_buf);
        obj.simulated = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DeviceInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::DeviceInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.model);
        gm::wire::codec::writeValue(_buf, obj.manufacturer);
        gm::wire::codec::writeValue(_buf, obj.os_name);
        gm::wire::codec::writeValue(_buf, obj.os_version);
        gm::wire::codec::writeValue(_buf, obj.api_level);
        gm::wire::codec::writeValue(_buf, obj.browser);
        gm::wire::codec::writeValue(_buf, obj.cpu_cores);
        gm::wire::codec::writeValue(_buf, obj.cpu_arch);
        gm::wire::codec::writeValue(_buf, obj.cpu_name);
        gm::wire::codec::writeValue(_buf, obj.total_memory);
        gm::wire::codec::writeValue(_buf, obj.form_factor);
        gm::wire::codec::writeValue(_buf, obj.is_emulator);
        gm::wire::codec::writeValue(_buf, obj.has_battery);
    }

    template<>
    inline gm_structs::DeviceInfo readValue<gm_structs::DeviceInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DeviceInfo obj;
        obj.model = gm::wire::codec::readValue<std::string>(_buf);
        obj.manufacturer = gm::wire::codec::readValue<std::string>(_buf);
        obj.os_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.os_version = gm::wire::codec::readValue<std::string>(_buf);
        obj.api_level = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.browser = gm::wire::codec::readValue<std::string>(_buf);
        obj.cpu_cores = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.cpu_arch = gm::wire::codec::readValue<std::string>(_buf);
        obj.cpu_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.total_memory = gm::wire::codec::readValue<double>(_buf);
        obj.form_factor = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.is_emulator = gm::wire::codec::readValue<bool>(_buf);
        obj.has_battery = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DeviceSafeArea>(gm::byteio::IByteWriter& _buf, const gm_structs::DeviceSafeArea& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.supported);
        gm::wire::codec::writeValue(_buf, obj.left);
        gm::wire::codec::writeValue(_buf, obj.top);
        gm::wire::codec::writeValue(_buf, obj.right);
        gm::wire::codec::writeValue(_buf, obj.bottom);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
    }

    template<>
    inline gm_structs::DeviceSafeArea readValue<gm_structs::DeviceSafeArea>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DeviceSafeArea obj;
        obj.supported = gm::wire::codec::readValue<bool>(_buf);
        obj.left = gm::wire::codec::readValue<double>(_buf);
        obj.top = gm::wire::codec::readValue<double>(_buf);
        obj.right = gm::wire::codec::readValue<double>(_buf);
        obj.bottom = gm::wire::codec::readValue<double>(_buf);
        obj.width = gm::wire::codec::readValue<double>(_buf);
        obj.height = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::DevicePowerInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::DevicePowerInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.power_saver_supported);
        gm::wire::codec::writeValue(_buf, obj.power_saver);
        gm::wire::codec::writeValue(_buf, obj.game_mode);
        gm::wire::codec::writeValue(_buf, obj.game_state_supported);
        gm::wire::codec::writeValue(_buf, obj.perf_hint_supported);
        gm::wire::codec::writeValue(_buf, obj.perf_session_active);
        gm::wire::codec::writeValue(_buf, obj.perf_preferred_rate_us);
        gm::wire::codec::writeValue(_buf, obj.simulated);
    }

    template<>
    inline gm_structs::DevicePowerInfo readValue<gm_structs::DevicePowerInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::DevicePowerInfo obj;
        obj.power_saver_supported = gm::wire::codec::readValue<bool>(_buf);
        obj.power_saver = gm::wire::codec::readValue<bool>(_buf);
        obj.game_mode = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.game_state_supported = gm::wire::codec::readValue<bool>(_buf);
        obj.perf_hint_supported = gm::wire::codec::readValue<bool>(_buf);
        obj.perf_session_active = gm::wire::codec::readValue<bool>(_buf);
        obj.perf_preferred_rate_us = gm::wire::codec::readValue<double>(_buf);
        obj.simulated = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::DeviceBatteryInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::DeviceThermalInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::DeviceMemoryInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::DeviceMemoryEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::DeviceInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::DeviceSafeArea>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::DevicePowerInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

}

@protocol GMDeviceInfoInterface <NSObject>
- (gm_structs::DeviceBatteryInfo)device_info_get_battery;
- (gm_structs::DeviceThermalInfo)device_info_get_thermal;
- (gm_structs::DeviceMemoryInfo)device_info_get_memory;
- (gm_structs::DeviceInfo)device_info_get_device;
- (gm_structs::DeviceSafeArea)device_info_get_safe_area;
- (gm_structs::DevicePowerInfo)device_info_get_power;
- (double)device_info_battery_level;
- (std::int32_t)device_info_battery_state;
- (bool)device_info_low_power_mode;
- (std::int32_t)device_info_thermal_state;
- (std::int32_t)device_info_memory_pressure;
- (double)device_info_memory_available;
- (bool)device_info_power_saver;
- (std::int32_t)device_info_game_mode;
- (double)device_info_thermal_headroom:(std::int32_t)forecast_seconds;
- (std::int32_t)device_info_perf_session_create:(double)target_us;
- (std::int32_t)device_info_perf_report_work:(double)actual_us;
- (std::int32_t)device_info_perf_update_target:(double)target_us;
- (std::int32_t)device_info_perf_session_close;
- (std::int32_t)device_info_set_game_state:(bool)is_loading mode:(std::int32_t)mode;
- (std::int32_t)device_info_battery_listen:(gm::wire::GMFunction)callback;
- (void)device_info_battery_unlisten;
- (std::int32_t)device_info_thermal_listen:(gm::wire::GMFunction)callback;
- (void)device_info_thermal_unlisten;
- (std::int32_t)device_info_memory_listen:(gm::wire::GMFunction)callback;
- (void)device_info_memory_unlisten;
- (std::int32_t)device_info_power_listen:(gm::wire::GMFunction)callback;
- (void)device_info_power_unlisten;
- (std::int32_t)device_info_set_poll_interval:(double)seconds;
- (std::int32_t)device_info_simulate_battery:(double)level state:(std::int32_t)state low_power_mode:(bool)low_power_mode;
- (std::int32_t)device_info_simulate_thermal:(std::int32_t)state;
- (std::int32_t)device_info_simulate_memory_warning:(std::int32_t)pressure;
- (std::int32_t)device_info_simulate_power:(bool)power_saver game_mode:(std::int32_t)game_mode;
- (void)device_info_simulate_clear;
- (std::string)device_info_get_version;
- (void)device_info_shutdown;
@end


@interface GMDeviceInfoInternal : NSObject
- (double)__EXT_NATIVE__device_info_get_battery:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__device_info_get_thermal:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__device_info_get_memory:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__device_info_get_device:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__device_info_get_safe_area:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__device_info_get_power:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__device_info_battery_level;
- (double)__EXT_NATIVE__device_info_battery_state;
- (double)__EXT_NATIVE__device_info_low_power_mode;
- (double)__EXT_NATIVE__device_info_thermal_state;
- (double)__EXT_NATIVE__device_info_memory_pressure;
- (double)__EXT_NATIVE__device_info_memory_available;
- (double)__EXT_NATIVE__device_info_power_saver;
- (double)__EXT_NATIVE__device_info_game_mode;
- (double)__EXT_NATIVE__device_info_thermal_headroom:(double)forecast_seconds;
- (double)__EXT_NATIVE__device_info_perf_session_create:(double)target_us;
- (double)__EXT_NATIVE__device_info_perf_report_work:(double)actual_us;
- (double)__EXT_NATIVE__device_info_perf_update_target:(double)target_us;
- (double)__EXT_NATIVE__device_info_perf_session_close;
- (double)__EXT_NATIVE__device_info_set_game_state:(double)is_loading arg1:(double)mode;
- (double)__EXT_NATIVE__device_info_battery_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__device_info_battery_unlisten;
- (double)__EXT_NATIVE__device_info_thermal_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__device_info_thermal_unlisten;
- (double)__EXT_NATIVE__device_info_memory_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__device_info_memory_unlisten;
- (double)__EXT_NATIVE__device_info_power_listen:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__device_info_power_unlisten;
- (double)__EXT_NATIVE__device_info_set_poll_interval:(double)seconds;
- (double)__EXT_NATIVE__device_info_simulate_battery:(double)level arg1:(double)state arg2:(double)low_power_mode;
- (double)__EXT_NATIVE__device_info_simulate_thermal:(double)state;
- (double)__EXT_NATIVE__device_info_simulate_memory_warning:(double)pressure;
- (double)__EXT_NATIVE__device_info_simulate_power:(double)power_saver arg1:(double)game_mode;
- (double)__EXT_NATIVE__device_info_simulate_clear;
- (char*)__EXT_NATIVE__device_info_get_version;
- (double)__EXT_NATIVE__device_info_shutdown;
- (double)__EXT_NATIVE__GMDeviceInfo_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end


