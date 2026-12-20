/// The dashboard
work_us = get_timer() - frame_start;
draw_set_font(-1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_colour(DI_COL_BG);
draw_rectangle(0, 0, 1280, 720, false);

draw_set_colour(DI_COL_TEXT);
draw_text(12, 10, version);
draw_set_colour(DI_COL_DIM);
draw_text(520, 10, listen_results);
if (!available) exit;

// ---- self-test page ----
if (show_tests && tests != undefined)
{
    draw_set_colour(DI_COL_TEXT);
    draw_text(12, 40, $"Self-test: {tests.passed} passed, {tests.failed} failed{tests.done ? "" : " (running...)"}");
    var _y = 70 - scroll;
    for (var _i = 0; _i < array_length(tests.results); _i++)
    {
        var _r = tests.results[_i];
        if (_y > 50 && _y < 640)
        {
            draw_set_colour(_r.pass ? DI_COL_OK : DI_COL_BAD);
            draw_text(20, _y, (_r.pass ? "PASS  " : "FAIL  ") + _r.name + (_r.pass ? "" : "   " + _r.detail));
        }
        _y += 20;
    }
    if (mouse_wheel_down()) scroll += 60;
    if (mouse_wheel_up()) scroll = max(0, scroll - 60);
    if (di_button(1100, 660, 160, 44, "Back")) show_tests = false;
    if (di_button(930, 660, 160, 44, "Scroll down")) scroll += 300;
    if (di_button(760, 660, 160, 44, "Scroll up")) scroll = max(0, scroll - 300);
    exit;
}

// ---- battery ----
var _x = 10, _y = di_panel(10, 40, 410, 260, "Battery");
var _b = battery;
if (_b != undefined)
{
    var _lvl = _b.level;
    var _col = (_lvl >= 0 && _lvl < 0.2) ? DI_COL_BAD : (_b.plugged ? DI_COL_OK : DI_COL_TEXT);
    // battery icon
    draw_set_colour(DI_COL_DIM);
    draw_rectangle(_x + 12, _y, _x + 132, _y + 50, true);
    draw_rectangle(_x + 132, _y + 16, _x + 140, _y + 34, false);
    if (_lvl >= 0)
    {
        draw_set_colour(_col);
        draw_rectangle(_x + 15, _y + 3, _x + 15 + 114 * _lvl, _y + 47, false);
    }
    draw_set_colour(DI_COL_TEXT);
    draw_text_transformed(_x + 160, _y + 8, _lvl < 0 ? "?" : string(round(_lvl * 100)) + "%", 2, 2, 0);
    if (_b.simulated) { draw_set_colour(DI_COL_SIM); draw_text(_x + 300, _y + 16, "SIMULATED"); }
    _y += 62;
    _x += 12;
    di_row(_x, _y, "supported", _b.supported); _y += 20;
    di_row(_x, _y, "state", di_battery_state_name(_b.state)); _y += 20;
    di_row(_x, _y, "power source", di_power_source_name(_b.source)); _y += 20;
    di_row(_x, _y, "plugged", _b.plugged); _y += 20;
    di_row(_x, _y, "low power mode", _b.low_power_mode_supported ? (_b.low_power_mode ? "on" : "off") : "not supported", _b.low_power_mode ? DI_COL_WARN : DI_COL_TEXT); _y += 20;
    di_row(_x, _y, "time to empty", di_duration(_b.seconds_to_empty)); _y += 20;
    di_row(_x, _y, "time to full", di_duration(_b.seconds_to_full)); _y += 20;
    di_row(_x, _y, "temperature", _b.has_temperature ? string_format(_b.temperature, 1, 1) + " C" : "unknown");
}

// ---- thermal ----
_x = 430; _y = di_panel(430, 40, 410, 260, "Thermal");
var _t = thermal;
if (_t != undefined)
{
    draw_set_colour(di_thermal_colour(_t.state));
    draw_circle(_x + 40, _y + 26, 24, false);
    draw_set_colour(DI_COL_TEXT);
    draw_text_transformed(_x + 80, _y + 8, di_thermal_name(_t.state), 2, 2, 0);
    if (_t.simulated) { draw_set_colour(DI_COL_SIM); draw_text(_x + 300, _y + 16, "SIMULATED"); }
    _y += 62;
    _x += 12;
    di_row(_x, _y, "supported", _t.supported); _y += 20;
    di_row(_x, _y, "platform status", _t.platform_status); _y += 20;
    di_row(_x, _y, "headroom", _t.headroom < 0 ? "unknown" : string_format(_t.headroom, 1, 2)); _y += 20;
    di_bar(_x, _y + 2, 380, 10, _t.headroom < 0 ? -1 : _t.headroom, _t.headroom >= 1 ? DI_COL_BAD : DI_COL_WARN); _y += 20;
    di_row(_x, _y, "temperature", _t.has_temperature ? string_format(_t.temperature, 1, 1) + " C" : "unknown"); _y += 20;
}

// ---- memory ----
_x = 850; _y = di_panel(850, 40, 420, 260, "Memory");
var _m = memory;
if (_m != undefined)
{
    _x += 12;
    draw_set_colour(di_pressure_colour(_m.pressure));
    draw_text_transformed(_x, _y, di_pressure_name(_m.pressure), 2, 2, 0);
    _y += 40;
    di_row(_x, _y, "total", di_bytes(_m.total)); _y += 20;
    di_row(_x, _y, "available", di_bytes(_m.available)); _y += 20;
    di_bar(_x, _y + 2, 390, 10, (_m.total > 0 && _m.available >= 0) ? 1 - _m.available / _m.total : -1, DI_COL_WARN); _y += 20;
    di_row(_x, _y, "this game", di_bytes(_m.app_used)); _y += 20;
    di_row(_x, _y, "app limit left", di_bytes(_m.app_available)); _y += 20;
    di_row(_x, _y, "low memory", _m.low_memory); _y += 20;
    di_row(_x, _y, "low RAM device", _m.low_ram_device); _y += 20;
}

// ---- device ----
_x = 10; _y = di_panel(10, 310, 400, 250, "Device");
var _d = device;
if (_d != undefined)
{
    _x += 12;
    di_row(_x, _y, "model", _d.manufacturer + " " + _d.model); _y += 20;
    di_row(_x, _y, "os", _d.os_name + " " + _d.os_version + (_d.api_level > 0 ? " (API " + string(_d.api_level) + ")" : "")); _y += 20;
    if (_d.browser != "") { di_row(_x, _y, "browser", _d.browser); _y += 20; }
    di_row(_x, _y, "cpu", _d.cpu_name == "" ? "unknown" : _d.cpu_name); _y += 20;
    di_row(_x, _y, "cores / arch", string(_d.cpu_cores) + " / " + (_d.cpu_arch == "" ? "unknown" : _d.cpu_arch)); _y += 20;
    di_row(_x, _y, "memory", di_bytes(_d.total_memory)); _y += 20;
    di_row(_x, _y, "form factor", di_form_factor_name(_d.form_factor)); _y += 20;
    di_row(_x, _y, "emulator", _d.is_emulator); _y += 20;
    di_row(_x, _y, "has battery", _d.has_battery); _y += 20;
}

// ---- power and performance ----
_x = 420; _y = di_panel(420, 310, 300, 250, "Power and performance");
var _p = power_info;
if (_p != undefined)
{
    _x += 12;
    if (_p.simulated) { draw_set_colour(DI_COL_SIM); draw_text(_x + 180, _y - 24, "SIMULATED"); }
    di_row(_x, _y, "power saver", _p.power_saver_supported ? (_p.power_saver ? "on" : "off") : "not supported", _p.power_saver ? DI_COL_WARN : DI_COL_TEXT); _y += 20;
    di_row(_x, _y, "game mode", di_game_mode_name(_p.game_mode)); _y += 20;
    di_row(_x, _y, "game state hint", _p.game_state_supported ? "supported" : "not supported"); _y += 20;
    di_row(_x, _y, "perf hints", _p.perf_hint_supported ? "supported" : "not supported"); _y += 20;
    di_row(_x, _y, "perf session", _p.perf_session_active ? "open" : "closed", _p.perf_session_active ? DI_COL_OK : DI_COL_TEXT); _y += 20;
    di_row(_x, _y, "report every", _p.perf_preferred_rate_us < 0 ? "unknown" : string_format(_p.perf_preferred_rate_us / 1000, 1, 1) + " ms"); _y += 20;
    di_row(_x, _y, "work this frame", string_format(work_us / 1000, 1, 2) + " ms"); _y += 20;
    var _hd = device_info_thermal_headroom(10);
    di_row(_x, _y, "headroom in 10 s", _hd < 0 ? "unknown" : string_format(_hd, 1, 2)); _y += 20;
    if (perf_result != "") { draw_set_colour(DI_COL_DIM); draw_text(_x, _y, perf_result); }
}

// ---- safe area ----
_x = 730; _y = di_panel(730, 310, 180, 250, "Safe area");
var _s = safe;
if (_s != undefined)
{
    var _w = max(1, _s.width), _h = max(1, _s.height);
    var _k = min(150 / _w, 120 / _h);
    var _ox = _x + 15, _oy = _y;
    draw_set_colour(DI_COL_DIM);
    draw_rectangle(_ox, _oy, _ox + _w * _k, _oy + _h * _k, true);
    draw_set_colour(DI_COL_OK);
    draw_rectangle(_ox + _s.left * _k, _oy + _s.top * _k, _ox + (_w - _s.right) * _k, _oy + (_h - _s.bottom) * _k, true);
    _y += 130;
    draw_set_colour(DI_COL_TEXT);
    draw_text(_x + 12, _y, "supported " + (_s.supported ? "yes" : "no")); _y += 20;
    draw_text(_x + 12, _y, $"window {_s.width} x {_s.height}"); _y += 20;
    draw_text(_x + 12, _y, $"L {_s.left}  T {_s.top}"); _y += 20;
    draw_text(_x + 12, _y, $"R {_s.right}  B {_s.bottom}");
}

// ---- events ----
_x = 920; _y = di_panel(920, 310, 350, 250, "Events (callbacks)");
for (var _i = 0; _i < array_length(events) && _i < 10; _i++)
{
    var _e = events[_i];
    draw_set_colour(_e.colour);
    var _line = string_format((current_time - _e.t) / 1000, 1, 0) + "s  " + _e.text;
    var _lh = string_height_ext(_line, 18, 326);
    if (_y + _lh > 556) break; // panel full
    draw_text_ext(_x + 12, _y, _line, 18, 326);
    _y += _lh + 3;
}

// ---- buttons ----
var _bx = 10, _by = 572, _bw = 200, _bh = 44, _g = 10;
if (di_button(_bx, _by, _bw, _bh, "Battery 15% low power")) device_info_simulate_battery(0.15, DeviceBatteryState.Discharging, true);
if (di_button(_bx + (_bw + _g), _by, _bw, _bh, "Battery 80% charging")) device_info_simulate_battery(0.8, DeviceBatteryState.Charging, false);
if (di_button(_bx + (_bw + _g) * 2, _by, _bw, _bh, "Thermal: Serious")) device_info_simulate_thermal(DeviceThermalState.Serious);
if (di_button(_bx + (_bw + _g) * 3, _by, _bw, _bh, "Thermal: Critical")) device_info_simulate_thermal(DeviceThermalState.Critical);
if (di_button(_bx + (_bw + _g) * 4, _by, _bw, _bh, "Memory warning")) device_info_simulate_memory_warning(DeviceMemoryPressure.Warning);
if (di_button(_bx + (_bw + _g) * 5, _by, _bw, _bh, "Memory critical")) device_info_simulate_memory_warning(DeviceMemoryPressure.Critical);
_by += _bh + _g;
if (di_button(_bx, _by, _bw, _bh, "Clear simulation")) device_info_simulate_clear();
if (di_button(_bx + (_bw + _g), _by, _bw, _bh, "Run self-test"))
{
    tests = new DiTests();
    show_tests = true;
    scroll = 0;
}
if (tests != undefined && di_button(_bx + (_bw + _g) * 2, _by, _bw, _bh, "Test results")) show_tests = true;
if (di_button(_bx + (_bw + _g) * 3, _by, _bw, _bh, "Sim. power saver")) device_info_simulate_power(true, DeviceGameMode.Battery);
if (di_button(_bx + (_bw + _g) * 4, _by, _bw, _bh, perf_on ? "Close perf session" : "Open perf session"))
{
    if (perf_on) { perf_result = "close: " + di_error_name(device_info_perf_session_close()); perf_on = false; }
    else
    {
        var _r = device_info_perf_session_create(1000000 / game_get_speed(gamespeed_fps));
        perf_result = "open: " + di_error_name(_r);
        perf_on = (_r == DeviceInfoError.Ok);
    }
}
draw_set_colour(DI_COL_DIM);
draw_text_ext(_bx + (_bw + _g) * 5, _by, "Simulations fire the same callbacks as real events. Clear simulation brings real values back.", 15, 200);
