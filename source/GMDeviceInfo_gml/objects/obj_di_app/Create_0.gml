/// GMDeviceInfo demo: a live dashboard of everything the extension reports, buttons to simulate events, and the
/// self-test. Unattended run (CI / test machines): GMDI_AUTOTEST=1 or the command-line argument -autotest runs the
/// self-test, saves a screenshot and gmdi_autotest_log.txt to the save folder and quits.

display_set_gui_size(1280, 720);
window_set_caption("GMDeviceInfo demo");

available = extension_exists("GMDeviceInfo") && device_info_get_version() != undefined;
version = available ? device_info_get_version() : "GMDeviceInfo is not available on this platform";
show_debug_message("[GMDeviceInfo demo] " + version);

device = available ? device_info_get_device() : undefined;
battery = undefined;
thermal = undefined;
memory = undefined;
safe = undefined;
power_info = undefined;
perf_on = false;      // the demo's performance session (Android 12+): reports each frame's work time
frame_start = get_timer();
work_us = 0;
perf_result = "";
events = [];     // last events, newest first: { t, text, colour }
tests = undefined;
show_tests = false;
scroll = 0;
refresh = 0;   // frames until the snapshots are read again
listen_results = "";

/// Adds a line to the event log
add_event = function(_text, _colour)
{
    show_debug_message("[GMDeviceInfo demo] event " + _text);
    array_insert(events, 0, { t: current_time, text: _text, colour: _colour });
    if (array_length(events) > 14) array_resize(events, 14);
};

/// (Re)registers the dashboard's listeners (the self-test takes them over while it runs)
listen = function()
{
    if (!available) return;
    var _b = device_info_battery_listen(function(_e)
    {
        with (obj_di_app)
        {
            battery = _e;
            add_event($"battery: {_e.level < 0 ? "?" : string(round(_e.level * 100)) + "%"} {di_battery_state_name(_e.state)} {di_power_source_name(_e.source)}{_e.low_power_mode ? " low-power" : ""}{_e.simulated ? " (simulated)" : ""}",
                      _e.simulated ? DI_COL_SIM : DI_COL_OK);
        }
    });
    var _t = device_info_thermal_listen(function(_e)
    {
        with (obj_di_app)
        {
            thermal = _e;
            add_event($"thermal: {di_thermal_name(_e.state)}{_e.headroom >= 0 ? " headroom " + string_format(_e.headroom, 1, 2) : ""}{_e.simulated ? " (simulated)" : ""}",
                      _e.simulated ? DI_COL_SIM : di_thermal_colour(_e.state));
        }
    });
    var _m = device_info_memory_listen(function(_e)
    {
        with (obj_di_app)
        {
            add_event($"memory: {di_pressure_name(_e.pressure)} from {_e.source} (level {_e.platform_level}, available {di_bytes(_e.available)})",
                      _e.simulated ? DI_COL_SIM : di_pressure_colour(_e.pressure));
        }
    });
    var _p = device_info_power_listen(function(_e)
    {
        with (obj_di_app)
        {
            power_info = _e;
            add_event($"power: saver {_e.power_saver ? "on" : "off"}, game mode {di_game_mode_name(_e.game_mode)}{_e.simulated ? " (simulated)" : ""}",
                      _e.simulated ? DI_COL_SIM : (_e.power_saver ? DI_COL_WARN : DI_COL_OK));
        }
    });
    listen_results = $"listen: battery {di_error_name(_b)}, thermal {di_error_name(_t)}, memory {di_error_name(_m)}, power {di_error_name(_p)}";
};

// ---- autotest -------------------------------------------------------------------------------------------------------
autotest = GMDI_AUTOTEST_BUILD || environment_get_variable("GMDI_AUTOTEST") != "";
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true; // HTML5: index.html?autotest=1 (browsers number the URL parameters 1..count)
autotest_phase = 0;
autotest_timer = 0;

global.di_log_path = game_save_id + "gmdi_autotest_log.txt";
global.di_autotest_log = function(_line)
{
    show_debug_message("[GMDeviceInfo autotest] " + _line);
    var _f = file_text_open_append(global.di_log_path);
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};

if (autotest)
{
    if (file_exists(global.di_log_path)) file_delete(global.di_log_path);
    exception_unhandled_handler(function(_e)
    {
        global.di_autotest_log("GML ERROR: " + string(_e.longMessage) + " " + string(_e.stacktrace));
        global.di_autotest_log("RESULT: FAIL (GML error)");
        return 0;
    });
    global.di_autotest_log($"start os_type={os_type} browser={os_browser} {version}");
    if (!available) global.di_autotest_log("RESULT: FAIL (extension not available)");
}

if (available && !autotest)
{
    listen();
    device_info_set_game_state(false, DeviceGameStateMode.GameplayInterruptible); // Android 13+: tell the system we are in play
}
