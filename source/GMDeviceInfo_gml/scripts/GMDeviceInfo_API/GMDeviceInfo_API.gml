// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum DeviceInfoError
{
    Ok = 0,
    Unsupported = -1,
    InvalidArgument = -2,
    NoSession = -3,
    Failed = -4
}

enum DeviceBatteryState
{
    Unknown = 0,
    Discharging = 1,
    Charging = 2,
    Full = 3,
    NotCharging = 4,
    NoBattery = 5
}

enum DevicePowerSource
{
    Unknown = 0,
    Battery = 1,
    Mains = 2,
    Usb = 3,
    Wireless = 4,
    Dock = 5
}

enum DeviceThermalState
{
    Unknown = -1,
    Nominal = 0,
    Fair = 1,
    Serious = 2,
    Critical = 3
}

enum DeviceMemoryPressure
{
    Unknown = -1,
    Normal = 0,
    Warning = 1,
    Critical = 2
}

enum DeviceFormFactor
{
    Unknown = 0,
    Phone = 1,
    Tablet = 2,
    Desktop = 3,
    Laptop = 4,
    Tv = 5
}

enum DeviceGameMode
{
    Unknown = -1,
    Unsupported = 0,
    Standard = 1,
    Performance = 2,
    Battery = 3,
    Custom = 4
}

enum DeviceGameStateMode
{
    Unknown = 0,
    None = 1,
    GameplayInterruptible = 2,
    GameplayUninterruptible = 3,
    Content = 4
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.DeviceBatteryInfo}
 */
function DeviceBatteryInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3942747588;

    self.supported = undefined;
    self.level = undefined;
    self.state = undefined;
    self.source = undefined;
    self.plugged = undefined;
    self.low_power_mode = undefined;
    self.low_power_mode_supported = undefined;
    self.seconds_to_empty = undefined;
    self.seconds_to_full = undefined;
    self.temperature = undefined;
    self.has_temperature = undefined;
    self.simulated = undefined;

}

/**
 * @returns {Struct.DeviceThermalInfo}
 */
function DeviceThermalInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2375030382;

    self.supported = undefined;
    self.state = undefined;
    self.platform_status = undefined;
    self.headroom = undefined;
    self.temperature = undefined;
    self.has_temperature = undefined;
    self.simulated = undefined;

}

/**
 * @returns {Struct.DeviceMemoryInfo}
 */
function DeviceMemoryInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4285083664;

    self.total = undefined;
    self.available = undefined;
    self.app_used = undefined;
    self.app_available = undefined;
    self.pressure = undefined;
    self.low_memory = undefined;
    self.low_ram_device = undefined;

}

/**
 * @returns {Struct.DeviceMemoryEvent}
 */
function DeviceMemoryEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 908273412;

    self.pressure = undefined;
    self.source = undefined;
    self.platform_level = undefined;
    self.available = undefined;
    self.app_used = undefined;
    self.simulated = undefined;

}

/**
 * @returns {Struct.DeviceInfo}
 */
function DeviceInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1448684423;

    self.model = undefined;
    self.manufacturer = undefined;
    self.os_name = undefined;
    self.os_version = undefined;
    self.api_level = undefined;
    self.browser = undefined;
    self.cpu_cores = undefined;
    self.cpu_arch = undefined;
    self.cpu_name = undefined;
    self.total_memory = undefined;
    self.form_factor = undefined;
    self.is_emulator = undefined;
    self.has_battery = undefined;

}

/**
 * @returns {Struct.DeviceSafeArea}
 */
function DeviceSafeArea() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1924567995;

    self.supported = undefined;
    self.left = undefined;
    self.top = undefined;
    self.right = undefined;
    self.bottom = undefined;
    self.width = undefined;
    self.height = undefined;

}

/**
 * @returns {Struct.DevicePowerInfo}
 */
function DevicePowerInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1233098104;

    self.power_saver_supported = undefined;
    self.power_saver = undefined;
    self.game_mode = undefined;
    self.game_state_supported = undefined;
    self.perf_hint_supported = undefined;
    self.perf_session_active = undefined;
    self.perf_preferred_rate_us = undefined;
    self.simulated = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __DeviceBatteryInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DeviceBatteryInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DeviceBatteryInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: supported, type: Bool
        if (!is_bool(self.supported)) show_error($"{_where} :: self.supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.supported);

        // field: level, type: Float64
        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_f64, self.level);

        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: source, type: Int32
        if (!is_numeric(self.source)) show_error($"{_where} :: self.source expected number", true);
        buffer_write(_buffer, buffer_s32, self.source);

        // field: plugged, type: Bool
        if (!is_bool(self.plugged)) show_error($"{_where} :: self.plugged expected bool", true);
        buffer_write(_buffer, buffer_bool, self.plugged);

        // field: low_power_mode, type: Bool
        if (!is_bool(self.low_power_mode)) show_error($"{_where} :: self.low_power_mode expected bool", true);
        buffer_write(_buffer, buffer_bool, self.low_power_mode);

        // field: low_power_mode_supported, type: Bool
        if (!is_bool(self.low_power_mode_supported)) show_error($"{_where} :: self.low_power_mode_supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.low_power_mode_supported);

        // field: seconds_to_empty, type: Float64
        if (!is_numeric(self.seconds_to_empty)) show_error($"{_where} :: self.seconds_to_empty expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds_to_empty);

        // field: seconds_to_full, type: Float64
        if (!is_numeric(self.seconds_to_full)) show_error($"{_where} :: self.seconds_to_full expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds_to_full);

        // field: temperature, type: Float64
        if (!is_numeric(self.temperature)) show_error($"{_where} :: self.temperature expected number", true);
        buffer_write(_buffer, buffer_f64, self.temperature);

        // field: has_temperature, type: Bool
        if (!is_bool(self.has_temperature)) show_error($"{_where} :: self.has_temperature expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_temperature);

        // field: simulated, type: Bool
        if (!is_bool(self.simulated)) show_error($"{_where} :: self.simulated expected bool", true);
        buffer_write(_buffer, buffer_bool, self.simulated);

    }
}

/**
 * @func __DeviceBatteryInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DeviceBatteryInfo}
 * @ignore
 */
function __DeviceBatteryInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DeviceBatteryInfo();
    with (_inst)
    {
        // field: supported, type: Bool
        self.supported = bool(buffer_read(_buffer, buffer_bool));

        // field: level, type: Float64
        self.level = buffer_read(_buffer, buffer_f64);

        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: source, type: Int32
        self.source = buffer_read(_buffer, buffer_s32);

        // field: plugged, type: Bool
        self.plugged = bool(buffer_read(_buffer, buffer_bool));

        // field: low_power_mode, type: Bool
        self.low_power_mode = bool(buffer_read(_buffer, buffer_bool));

        // field: low_power_mode_supported, type: Bool
        self.low_power_mode_supported = bool(buffer_read(_buffer, buffer_bool));

        // field: seconds_to_empty, type: Float64
        self.seconds_to_empty = buffer_read(_buffer, buffer_f64);

        // field: seconds_to_full, type: Float64
        self.seconds_to_full = buffer_read(_buffer, buffer_f64);

        // field: temperature, type: Float64
        self.temperature = buffer_read(_buffer, buffer_f64);

        // field: has_temperature, type: Bool
        self.has_temperature = bool(buffer_read(_buffer, buffer_bool));

        // field: simulated, type: Bool
        self.simulated = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DeviceThermalInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DeviceThermalInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DeviceThermalInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: supported, type: Bool
        if (!is_bool(self.supported)) show_error($"{_where} :: self.supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.supported);

        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: platform_status, type: Int32
        if (!is_numeric(self.platform_status)) show_error($"{_where} :: self.platform_status expected number", true);
        buffer_write(_buffer, buffer_s32, self.platform_status);

        // field: headroom, type: Float64
        if (!is_numeric(self.headroom)) show_error($"{_where} :: self.headroom expected number", true);
        buffer_write(_buffer, buffer_f64, self.headroom);

        // field: temperature, type: Float64
        if (!is_numeric(self.temperature)) show_error($"{_where} :: self.temperature expected number", true);
        buffer_write(_buffer, buffer_f64, self.temperature);

        // field: has_temperature, type: Bool
        if (!is_bool(self.has_temperature)) show_error($"{_where} :: self.has_temperature expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_temperature);

        // field: simulated, type: Bool
        if (!is_bool(self.simulated)) show_error($"{_where} :: self.simulated expected bool", true);
        buffer_write(_buffer, buffer_bool, self.simulated);

    }
}

/**
 * @func __DeviceThermalInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DeviceThermalInfo}
 * @ignore
 */
function __DeviceThermalInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DeviceThermalInfo();
    with (_inst)
    {
        // field: supported, type: Bool
        self.supported = bool(buffer_read(_buffer, buffer_bool));

        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: platform_status, type: Int32
        self.platform_status = buffer_read(_buffer, buffer_s32);

        // field: headroom, type: Float64
        self.headroom = buffer_read(_buffer, buffer_f64);

        // field: temperature, type: Float64
        self.temperature = buffer_read(_buffer, buffer_f64);

        // field: has_temperature, type: Bool
        self.has_temperature = bool(buffer_read(_buffer, buffer_bool));

        // field: simulated, type: Bool
        self.simulated = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DeviceMemoryInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DeviceMemoryInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DeviceMemoryInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: total, type: Float64
        if (!is_numeric(self.total)) show_error($"{_where} :: self.total expected number", true);
        buffer_write(_buffer, buffer_f64, self.total);

        // field: available, type: Float64
        if (!is_numeric(self.available)) show_error($"{_where} :: self.available expected number", true);
        buffer_write(_buffer, buffer_f64, self.available);

        // field: app_used, type: Float64
        if (!is_numeric(self.app_used)) show_error($"{_where} :: self.app_used expected number", true);
        buffer_write(_buffer, buffer_f64, self.app_used);

        // field: app_available, type: Float64
        if (!is_numeric(self.app_available)) show_error($"{_where} :: self.app_available expected number", true);
        buffer_write(_buffer, buffer_f64, self.app_available);

        // field: pressure, type: Int32
        if (!is_numeric(self.pressure)) show_error($"{_where} :: self.pressure expected number", true);
        buffer_write(_buffer, buffer_s32, self.pressure);

        // field: low_memory, type: Bool
        if (!is_bool(self.low_memory)) show_error($"{_where} :: self.low_memory expected bool", true);
        buffer_write(_buffer, buffer_bool, self.low_memory);

        // field: low_ram_device, type: Bool
        if (!is_bool(self.low_ram_device)) show_error($"{_where} :: self.low_ram_device expected bool", true);
        buffer_write(_buffer, buffer_bool, self.low_ram_device);

    }
}

/**
 * @func __DeviceMemoryInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DeviceMemoryInfo}
 * @ignore
 */
function __DeviceMemoryInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DeviceMemoryInfo();
    with (_inst)
    {
        // field: total, type: Float64
        self.total = buffer_read(_buffer, buffer_f64);

        // field: available, type: Float64
        self.available = buffer_read(_buffer, buffer_f64);

        // field: app_used, type: Float64
        self.app_used = buffer_read(_buffer, buffer_f64);

        // field: app_available, type: Float64
        self.app_available = buffer_read(_buffer, buffer_f64);

        // field: pressure, type: Int32
        self.pressure = buffer_read(_buffer, buffer_s32);

        // field: low_memory, type: Bool
        self.low_memory = bool(buffer_read(_buffer, buffer_bool));

        // field: low_ram_device, type: Bool
        self.low_ram_device = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DeviceMemoryEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DeviceMemoryEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DeviceMemoryEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: pressure, type: Int32
        if (!is_numeric(self.pressure)) show_error($"{_where} :: self.pressure expected number", true);
        buffer_write(_buffer, buffer_s32, self.pressure);

        // field: source, type: String
        if (!is_string(self.source)) show_error($"{_where} :: self.source expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.source));
        buffer_write(_buffer, buffer_string, self.source);

        // field: platform_level, type: Int32
        if (!is_numeric(self.platform_level)) show_error($"{_where} :: self.platform_level expected number", true);
        buffer_write(_buffer, buffer_s32, self.platform_level);

        // field: available, type: Float64
        if (!is_numeric(self.available)) show_error($"{_where} :: self.available expected number", true);
        buffer_write(_buffer, buffer_f64, self.available);

        // field: app_used, type: Float64
        if (!is_numeric(self.app_used)) show_error($"{_where} :: self.app_used expected number", true);
        buffer_write(_buffer, buffer_f64, self.app_used);

        // field: simulated, type: Bool
        if (!is_bool(self.simulated)) show_error($"{_where} :: self.simulated expected bool", true);
        buffer_write(_buffer, buffer_bool, self.simulated);

    }
}

/**
 * @func __DeviceMemoryEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DeviceMemoryEvent}
 * @ignore
 */
function __DeviceMemoryEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DeviceMemoryEvent();
    with (_inst)
    {
        // field: pressure, type: Int32
        self.pressure = buffer_read(_buffer, buffer_s32);

        // field: source, type: String
        buffer_read(_buffer, buffer_u32);
        self.source = buffer_read(_buffer, buffer_string);

        // field: platform_level, type: Int32
        self.platform_level = buffer_read(_buffer, buffer_s32);

        // field: available, type: Float64
        self.available = buffer_read(_buffer, buffer_f64);

        // field: app_used, type: Float64
        self.app_used = buffer_read(_buffer, buffer_f64);

        // field: simulated, type: Bool
        self.simulated = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DeviceInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DeviceInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DeviceInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: model, type: String
        if (!is_string(self.model)) show_error($"{_where} :: self.model expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.model));
        buffer_write(_buffer, buffer_string, self.model);

        // field: manufacturer, type: String
        if (!is_string(self.manufacturer)) show_error($"{_where} :: self.manufacturer expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.manufacturer));
        buffer_write(_buffer, buffer_string, self.manufacturer);

        // field: os_name, type: String
        if (!is_string(self.os_name)) show_error($"{_where} :: self.os_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.os_name));
        buffer_write(_buffer, buffer_string, self.os_name);

        // field: os_version, type: String
        if (!is_string(self.os_version)) show_error($"{_where} :: self.os_version expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.os_version));
        buffer_write(_buffer, buffer_string, self.os_version);

        // field: api_level, type: Int32
        if (!is_numeric(self.api_level)) show_error($"{_where} :: self.api_level expected number", true);
        buffer_write(_buffer, buffer_s32, self.api_level);

        // field: browser, type: String
        if (!is_string(self.browser)) show_error($"{_where} :: self.browser expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.browser));
        buffer_write(_buffer, buffer_string, self.browser);

        // field: cpu_cores, type: Int32
        if (!is_numeric(self.cpu_cores)) show_error($"{_where} :: self.cpu_cores expected number", true);
        buffer_write(_buffer, buffer_s32, self.cpu_cores);

        // field: cpu_arch, type: String
        if (!is_string(self.cpu_arch)) show_error($"{_where} :: self.cpu_arch expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.cpu_arch));
        buffer_write(_buffer, buffer_string, self.cpu_arch);

        // field: cpu_name, type: String
        if (!is_string(self.cpu_name)) show_error($"{_where} :: self.cpu_name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.cpu_name));
        buffer_write(_buffer, buffer_string, self.cpu_name);

        // field: total_memory, type: Float64
        if (!is_numeric(self.total_memory)) show_error($"{_where} :: self.total_memory expected number", true);
        buffer_write(_buffer, buffer_f64, self.total_memory);

        // field: form_factor, type: Int32
        if (!is_numeric(self.form_factor)) show_error($"{_where} :: self.form_factor expected number", true);
        buffer_write(_buffer, buffer_s32, self.form_factor);

        // field: is_emulator, type: Bool
        if (!is_bool(self.is_emulator)) show_error($"{_where} :: self.is_emulator expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_emulator);

        // field: has_battery, type: Bool
        if (!is_bool(self.has_battery)) show_error($"{_where} :: self.has_battery expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_battery);

    }
}

/**
 * @func __DeviceInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DeviceInfo}
 * @ignore
 */
function __DeviceInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DeviceInfo();
    with (_inst)
    {
        // field: model, type: String
        buffer_read(_buffer, buffer_u32);
        self.model = buffer_read(_buffer, buffer_string);

        // field: manufacturer, type: String
        buffer_read(_buffer, buffer_u32);
        self.manufacturer = buffer_read(_buffer, buffer_string);

        // field: os_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.os_name = buffer_read(_buffer, buffer_string);

        // field: os_version, type: String
        buffer_read(_buffer, buffer_u32);
        self.os_version = buffer_read(_buffer, buffer_string);

        // field: api_level, type: Int32
        self.api_level = buffer_read(_buffer, buffer_s32);

        // field: browser, type: String
        buffer_read(_buffer, buffer_u32);
        self.browser = buffer_read(_buffer, buffer_string);

        // field: cpu_cores, type: Int32
        self.cpu_cores = buffer_read(_buffer, buffer_s32);

        // field: cpu_arch, type: String
        buffer_read(_buffer, buffer_u32);
        self.cpu_arch = buffer_read(_buffer, buffer_string);

        // field: cpu_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.cpu_name = buffer_read(_buffer, buffer_string);

        // field: total_memory, type: Float64
        self.total_memory = buffer_read(_buffer, buffer_f64);

        // field: form_factor, type: Int32
        self.form_factor = buffer_read(_buffer, buffer_s32);

        // field: is_emulator, type: Bool
        self.is_emulator = bool(buffer_read(_buffer, buffer_bool));

        // field: has_battery, type: Bool
        self.has_battery = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __DeviceSafeArea_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DeviceSafeArea} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DeviceSafeArea_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: supported, type: Bool
        if (!is_bool(self.supported)) show_error($"{_where} :: self.supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.supported);

        // field: left, type: Float64
        if (!is_numeric(self.left)) show_error($"{_where} :: self.left expected number", true);
        buffer_write(_buffer, buffer_f64, self.left);

        // field: top, type: Float64
        if (!is_numeric(self.top)) show_error($"{_where} :: self.top expected number", true);
        buffer_write(_buffer, buffer_f64, self.top);

        // field: right, type: Float64
        if (!is_numeric(self.right)) show_error($"{_where} :: self.right expected number", true);
        buffer_write(_buffer, buffer_f64, self.right);

        // field: bottom, type: Float64
        if (!is_numeric(self.bottom)) show_error($"{_where} :: self.bottom expected number", true);
        buffer_write(_buffer, buffer_f64, self.bottom);

        // field: width, type: Float64
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_f64, self.width);

        // field: height, type: Float64
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_f64, self.height);

    }
}

/**
 * @func __DeviceSafeArea_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DeviceSafeArea}
 * @ignore
 */
function __DeviceSafeArea_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DeviceSafeArea();
    with (_inst)
    {
        // field: supported, type: Bool
        self.supported = bool(buffer_read(_buffer, buffer_bool));

        // field: left, type: Float64
        self.left = buffer_read(_buffer, buffer_f64);

        // field: top, type: Float64
        self.top = buffer_read(_buffer, buffer_f64);

        // field: right, type: Float64
        self.right = buffer_read(_buffer, buffer_f64);

        // field: bottom, type: Float64
        self.bottom = buffer_read(_buffer, buffer_f64);

        // field: width, type: Float64
        self.width = buffer_read(_buffer, buffer_f64);

        // field: height, type: Float64
        self.height = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __DevicePowerInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.DevicePowerInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __DevicePowerInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: power_saver_supported, type: Bool
        if (!is_bool(self.power_saver_supported)) show_error($"{_where} :: self.power_saver_supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.power_saver_supported);

        // field: power_saver, type: Bool
        if (!is_bool(self.power_saver)) show_error($"{_where} :: self.power_saver expected bool", true);
        buffer_write(_buffer, buffer_bool, self.power_saver);

        // field: game_mode, type: Int32
        if (!is_numeric(self.game_mode)) show_error($"{_where} :: self.game_mode expected number", true);
        buffer_write(_buffer, buffer_s32, self.game_mode);

        // field: game_state_supported, type: Bool
        if (!is_bool(self.game_state_supported)) show_error($"{_where} :: self.game_state_supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.game_state_supported);

        // field: perf_hint_supported, type: Bool
        if (!is_bool(self.perf_hint_supported)) show_error($"{_where} :: self.perf_hint_supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.perf_hint_supported);

        // field: perf_session_active, type: Bool
        if (!is_bool(self.perf_session_active)) show_error($"{_where} :: self.perf_session_active expected bool", true);
        buffer_write(_buffer, buffer_bool, self.perf_session_active);

        // field: perf_preferred_rate_us, type: Float64
        if (!is_numeric(self.perf_preferred_rate_us)) show_error($"{_where} :: self.perf_preferred_rate_us expected number", true);
        buffer_write(_buffer, buffer_f64, self.perf_preferred_rate_us);

        // field: simulated, type: Bool
        if (!is_bool(self.simulated)) show_error($"{_where} :: self.simulated expected bool", true);
        buffer_write(_buffer, buffer_bool, self.simulated);

    }
}

/**
 * @func __DevicePowerInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.DevicePowerInfo}
 * @ignore
 */
function __DevicePowerInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new DevicePowerInfo();
    with (_inst)
    {
        // field: power_saver_supported, type: Bool
        self.power_saver_supported = bool(buffer_read(_buffer, buffer_bool));

        // field: power_saver, type: Bool
        self.power_saver = bool(buffer_read(_buffer, buffer_bool));

        // field: game_mode, type: Int32
        self.game_mode = buffer_read(_buffer, buffer_s32);

        // field: game_state_supported, type: Bool
        self.game_state_supported = bool(buffer_read(_buffer, buffer_bool));

        // field: perf_hint_supported, type: Bool
        self.perf_hint_supported = bool(buffer_read(_buffer, buffer_bool));

        // field: perf_session_active, type: Bool
        self.perf_session_active = bool(buffer_read(_buffer, buffer_bool));

        // field: perf_preferred_rate_us, type: Float64
        self.perf_preferred_rate_us = buffer_read(_buffer, buffer_f64);

        // field: simulated, type: Bool
        self.simulated = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

/**
 * @returns {Struct.DeviceBatteryInfo}
 */
function device_info_get_battery()
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __device_info_get_battery(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DeviceBatteryInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.DeviceThermalInfo}
 */
function device_info_get_thermal()
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __device_info_get_thermal(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DeviceThermalInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.DeviceMemoryInfo}
 */
function device_info_get_memory()
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __device_info_get_memory(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DeviceMemoryInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.DeviceInfo}
 */
function device_info_get_device()
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __device_info_get_device(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DeviceInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.DeviceSafeArea}
 */
function device_info_get_safe_area()
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __device_info_get_safe_area(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DeviceSafeArea_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @returns {Struct.DevicePowerInfo}
 */
function device_info_get_power()
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __device_info_get_power(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __DevicePowerInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function device_info_battery_level (no wrapper is required)


// Skipping function device_info_battery_state (no wrapper is required)


// Skipping function device_info_low_power_mode (no wrapper is required)


// Skipping function device_info_thermal_state (no wrapper is required)


// Skipping function device_info_memory_pressure (no wrapper is required)


// Skipping function device_info_memory_available (no wrapper is required)


// Skipping function device_info_power_saver (no wrapper is required)


// Skipping function device_info_game_mode (no wrapper is required)


// Skipping function device_info_thermal_headroom (no wrapper is required)


// Skipping function device_info_perf_session_create (no wrapper is required)


// Skipping function device_info_perf_report_work (no wrapper is required)


// Skipping function device_info_perf_update_target (no wrapper is required)


// Skipping function device_info_perf_session_close (no wrapper is required)


// Skipping function device_info_set_game_state (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function device_info_battery_listen(_callback)
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDeviceInfo_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __device_info_battery_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function device_info_battery_unlisten (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function device_info_thermal_listen(_callback)
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDeviceInfo_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __device_info_thermal_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function device_info_thermal_unlisten (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function device_info_memory_listen(_callback)
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDeviceInfo_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __device_info_memory_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function device_info_memory_unlisten (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function device_info_power_listen(_callback)
{
    var __available__ = __GMDeviceInfo_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMDeviceInfo_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __device_info_power_listen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function device_info_power_unlisten (no wrapper is required)


// Skipping function device_info_set_poll_interval (no wrapper is required)


// Skipping function device_info_simulate_battery (no wrapper is required)


// Skipping function device_info_simulate_thermal (no wrapper is required)


// Skipping function device_info_simulate_memory_warning (no wrapper is required)


// Skipping function device_info_simulate_power (no wrapper is required)


// Skipping function device_info_simulate_clear (no wrapper is required)


// Skipping function device_info_get_version (no wrapper is required)


// Skipping function device_info_shutdown (no wrapper is required)


/// @ignore
function __GMDeviceInfo_get_decoders()
{
    static __decoders__ = [
        __DeviceBatteryInfo_decode,
        __DeviceThermalInfo_decode,
        __DeviceMemoryInfo_decode,
        __DeviceMemoryEvent_decode,
        __DeviceInfo_decode,
        __DeviceSafeArea_decode,
        __DevicePowerInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMDeviceInfo_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buf, _size) { return __GMDeviceInfo_invocation_handler(_buf, _size); }, __GMDeviceInfo_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMDeviceInfo_is_available()
{
    static __available__ = extension_exists("GMDeviceInfo");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export DeviceInfoError, DeviceBatteryState, DevicePowerSource, DeviceThermalState, DeviceMemoryPressure, DeviceFormFactor, DeviceGameMode, DeviceGameStateMode, DeviceBatteryInfo, DeviceThermalInfo, DeviceMemoryInfo, DeviceMemoryEvent, DeviceInfo, DeviceSafeArea, DevicePowerInfo, device_info_get_battery, device_info_get_thermal, device_info_get_memory, device_info_get_device, device_info_get_safe_area, device_info_get_power, device_info_battery_listen, device_info_thermal_listen, device_info_memory_listen, device_info_power_listen
