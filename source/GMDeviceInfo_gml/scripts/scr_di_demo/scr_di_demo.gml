// GMDeviceInfo demo: names for the enums, formatting, and a tiny immediate-mode UI (Draw GUI only).

// The Autotest build configuration runs the self-test when the game opens (Android and iOS have no environment variables)
#macro GMDI_AUTOTEST_BUILD false
#macro Autotest:GMDI_AUTOTEST_BUILD true

#macro DI_COL_BG      make_colour_rgb(20, 22, 28)
#macro DI_COL_PANEL   make_colour_rgb(34, 38, 48)
#macro DI_COL_BTN     make_colour_rgb(52, 58, 72)
#macro DI_COL_BTN_HOT make_colour_rgb(72, 82, 104)
#macro DI_COL_TEXT    make_colour_rgb(230, 232, 238)
#macro DI_COL_DIM     make_colour_rgb(140, 146, 160)
#macro DI_COL_OK      make_colour_rgb(110, 220, 120)
#macro DI_COL_WARN    make_colour_rgb(250, 200, 80)
#macro DI_COL_HOT     make_colour_rgb(255, 140, 60)
#macro DI_COL_BAD     make_colour_rgb(255, 90, 80)
#macro DI_COL_SIM     make_colour_rgb(190, 130, 255)

function di_battery_state_name(_s)
{
    switch (_s)
    {
        case DeviceBatteryState.Unknown: return "Unknown";
        case DeviceBatteryState.Discharging: return "Discharging";
        case DeviceBatteryState.Charging: return "Charging";
        case DeviceBatteryState.Full: return "Full";
        case DeviceBatteryState.NotCharging: return "NotCharging";
        case DeviceBatteryState.NoBattery: return "NoBattery";
    }
    return "?" + string(_s);
}

function di_power_source_name(_s)
{
    switch (_s)
    {
        case DevicePowerSource.Unknown: return "Unknown";
        case DevicePowerSource.Battery: return "Battery";
        case DevicePowerSource.Mains: return "Mains";
        case DevicePowerSource.Usb: return "USB";
        case DevicePowerSource.Wireless: return "Wireless";
        case DevicePowerSource.Dock: return "Dock";
    }
    return "?" + string(_s);
}

function di_thermal_name(_s)
{
    switch (_s)
    {
        case DeviceThermalState.Unknown: return "Unknown";
        case DeviceThermalState.Nominal: return "Nominal";
        case DeviceThermalState.Fair: return "Fair";
        case DeviceThermalState.Serious: return "Serious";
        case DeviceThermalState.Critical: return "Critical";
    }
    return "?" + string(_s);
}

function di_thermal_colour(_s)
{
    switch (_s)
    {
        case DeviceThermalState.Nominal: return DI_COL_OK;
        case DeviceThermalState.Fair: return DI_COL_WARN;
        case DeviceThermalState.Serious: return DI_COL_HOT;
        case DeviceThermalState.Critical: return DI_COL_BAD;
    }
    return DI_COL_DIM;
}

function di_pressure_name(_p)
{
    switch (_p)
    {
        case DeviceMemoryPressure.Unknown: return "Unknown";
        case DeviceMemoryPressure.Normal: return "Normal";
        case DeviceMemoryPressure.Warning: return "Warning";
        case DeviceMemoryPressure.Critical: return "Critical";
    }
    return "?" + string(_p);
}

function di_pressure_colour(_p)
{
    switch (_p)
    {
        case DeviceMemoryPressure.Normal: return DI_COL_OK;
        case DeviceMemoryPressure.Warning: return DI_COL_WARN;
        case DeviceMemoryPressure.Critical: return DI_COL_BAD;
    }
    return DI_COL_DIM;
}

function di_form_factor_name(_f)
{
    switch (_f)
    {
        case DeviceFormFactor.Unknown: return "Unknown";
        case DeviceFormFactor.Phone: return "Phone";
        case DeviceFormFactor.Tablet: return "Tablet";
        case DeviceFormFactor.Desktop: return "Desktop";
        case DeviceFormFactor.Laptop: return "Laptop";
        case DeviceFormFactor.Tv: return "TV";
    }
    return "?" + string(_f);
}

function di_error_name(_e)
{
    switch (_e)
    {
        case DeviceInfoError.Ok: return "Ok";
        case DeviceInfoError.Unsupported: return "Unsupported";
        case DeviceInfoError.InvalidArgument: return "InvalidArgument";
        case DeviceInfoError.NoSession: return "NoSession";
        case DeviceInfoError.Failed: return "Failed";
    }
    return string(_e);
}

function di_game_mode_name(_m)
{
    switch (_m)
    {
        case DeviceGameMode.Unknown: return "unknown";
        case DeviceGameMode.Unsupported: return "not opted in";
        case DeviceGameMode.Standard: return "standard";
        case DeviceGameMode.Performance: return "performance";
        case DeviceGameMode.Battery: return "battery";
        case DeviceGameMode.Custom: return "custom";
    }
    return "?" + string(_m);
}

/// Bytes as "1.5 GB" / "320 MB", or "unknown" for -1
function di_bytes(_b)
{
    if (!is_numeric(_b) || _b < 0) return "unknown";
    if (_b >= 1073741824) return string_format(_b / 1073741824, 1, 2) + " GB";
    if (_b >= 1048576) return string_format(_b / 1048576, 1, 0) + " MB";
    return string_format(_b / 1024, 1, 0) + " KB";
}

/// Seconds as "1 h 05 min", or "-" for -1
function di_duration(_s)
{
    if (!is_numeric(_s) || _s < 0) return "-";
    var _m = floor(_s / 60);
    if (_m < 60) return string(_m) + " min";
    var _mm = _m mod 60;
    return string(floor(_m / 60)) + " h " + (_mm < 10 ? "0" : "") + string(_mm) + " min";
}

/// A button in the GUI layer. Returns true on the frame it is clicked / tapped.
function di_button(_x, _y, _w, _h, _label)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_hot ? DI_COL_BTN_HOT : DI_COL_BTN);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    draw_set_colour(DI_COL_TEXT);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _hot && device_mouse_check_button_pressed(0, mb_left);
}

/// A panel with a title; returns the y where its content starts
function di_panel(_x, _y, _w, _h, _title)
{
    draw_set_colour(DI_COL_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
    draw_set_colour(DI_COL_DIM);
    draw_text(_x + 12, _y + 8, _title);
    return _y + 32;
}

/// "label  value" row inside a panel
function di_row(_x, _y, _label, _value, _colour = DI_COL_TEXT)
{
    draw_set_colour(DI_COL_DIM);
    draw_text(_x, _y, _label);
    draw_set_colour(_colour);
    draw_text(_x + 160, _y, is_bool(_value) ? (_value ? "yes" : "no") : string(_value));
}

/// A horizontal bar 0..1 (nothing drawn for a negative value)
function di_bar(_x, _y, _w, _h, _v, _colour)
{
    draw_set_colour(DI_COL_BG);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    if (_v >= 0)
    {
        draw_set_colour(_colour);
        draw_rectangle(_x, _y, _x + _w * clamp(_v, 0, 1), _y + _h, false);
    }
}
