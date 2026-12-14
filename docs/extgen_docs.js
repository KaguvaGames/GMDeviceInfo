/**
 * @function_partial device_info_get_battery
 * @returns {Struct.DeviceBatteryInfo}
 * @function_end
 */

/**
 * @function_partial device_info_get_thermal
 * @returns {Struct.DeviceThermalInfo}
 * @function_end
 */

/**
 * @function_partial device_info_get_memory
 * @returns {Struct.DeviceMemoryInfo}
 * @function_end
 */

/**
 * @function_partial device_info_get_device
 * @returns {Struct.DeviceInfo}
 * @function_end
 */

/**
 * @function_partial device_info_get_safe_area
 * @returns {Struct.DeviceSafeArea}
 * @function_end
 */

/**
 * @function_partial device_info_battery_level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_battery_state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_low_power_mode
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial device_info_thermal_state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_memory_pressure
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_memory_available
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_battery_listen
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_battery_unlisten
 * @function_end
 */

/**
 * @function_partial device_info_thermal_listen
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_thermal_unlisten
 * @function_end
 */

/**
 * @function_partial device_info_memory_listen
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_memory_unlisten
 * @function_end
 */

/**
 * @function_partial device_info_set_poll_interval
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_simulate_battery
 * @param {Real} level
 * @param {Real} state
 * @param {Bool} low_power_mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_simulate_thermal
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_simulate_memory_warning
 * @param {Real} pressure
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial device_info_simulate_clear
 * @function_end
 */

/**
 * @function_partial device_info_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial device_info_shutdown
 * @function_end
 */

/**
 * @struct_partial DeviceBatteryInfo
 * @member {Bool} supported
 * @member {Real} level
 * @member {Real} state
 * @member {Real} source
 * @member {Bool} plugged
 * @member {Bool} low_power_mode
 * @member {Bool} low_power_mode_supported
 * @member {Real} seconds_to_empty
 * @member {Real} seconds_to_full
 * @member {Real} temperature
 * @member {Bool} has_temperature
 * @member {Bool} simulated
 * @struct_end
 */

/**
 * @struct_partial DeviceThermalInfo
 * @member {Bool} supported
 * @member {Real} state
 * @member {Real} platform_status
 * @member {Real} headroom
 * @member {Real} temperature
 * @member {Bool} has_temperature
 * @member {Bool} simulated
 * @struct_end
 */

/**
 * @struct_partial DeviceMemoryInfo
 * @member {Real} total
 * @member {Real} available
 * @member {Real} app_used
 * @member {Real} app_available
 * @member {Real} pressure
 * @member {Bool} low_memory
 * @member {Bool} low_ram_device
 * @struct_end
 */

/**
 * @struct_partial DeviceMemoryEvent
 * @member {Real} pressure
 * @member {String} source
 * @member {Real} platform_level
 * @member {Real} available
 * @member {Real} app_used
 * @member {Bool} simulated
 * @struct_end
 */

/**
 * @struct_partial DeviceInfo
 * @member {String} model
 * @member {String} manufacturer
 * @member {String} os_name
 * @member {String} os_version
 * @member {Real} api_level
 * @member {String} browser
 * @member {Real} cpu_cores
 * @member {String} cpu_arch
 * @member {String} cpu_name
 * @member {Real} total_memory
 * @member {Real} form_factor
 * @member {Bool} is_emulator
 * @member {Bool} has_battery
 * @struct_end
 */

/**
 * @struct_partial DeviceSafeArea
 * @member {Bool} supported
 * @member {Real} left
 * @member {Real} top
 * @member {Real} right
 * @member {Real} bottom
 * @member {Real} width
 * @member {Real} height
 * @struct_end
 */

/**
 * @enum_partial DeviceInfoError
 * @member Ok
 * @member Unsupported
 * @member InvalidArgument
 * @enum_end
 */

/**
 * @enum_partial DeviceBatteryState
 * @member Unknown
 * @member Discharging
 * @member Charging
 * @member Full
 * @member NotCharging
 * @member NoBattery
 * @enum_end
 */

/**
 * @enum_partial DevicePowerSource
 * @member Unknown
 * @member Battery
 * @member Mains
 * @member Usb
 * @member Wireless
 * @member Dock
 * @enum_end
 */

/**
 * @enum_partial DeviceThermalState
 * @member Unknown
 * @member Nominal
 * @member Fair
 * @member Serious
 * @member Critical
 * @enum_end
 */

/**
 * @enum_partial DeviceMemoryPressure
 * @member Unknown
 * @member Normal
 * @member Warning
 * @member Critical
 * @enum_end
 */

/**
 * @enum_partial DeviceFormFactor
 * @member Unknown
 * @member Phone
 * @member Tablet
 * @member Desktop
 * @member Laptop
 * @member Tv
 * @enum_end
 */

