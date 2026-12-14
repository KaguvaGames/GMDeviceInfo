// GMDeviceInfo demo: the self-test. Runs step by step (callbacks arrive on later frames), shown on the dashboard's
// "Run tests" page and run unattended by the autotest (GMDI_AUTOTEST=1 or -autotest).
//
// It takes over the three listeners while it runs; the dashboard registers its own again when it ends.

/// Platform facts the checks expect
function di_expect()
{
    var _web = (os_browser != browser_not_a_browser);
    var _os = "";
    switch (os_type)
    {
        case os_windows: _os = "Windows"; break;
        case os_macosx: _os = "macOS"; break;
        case os_linux: _os = "Linux"; break;
        case os_android: _os = "Android"; break;
        case os_ios: _os = "iOS"; break;
    }
    return {
        web: _web,
        native: !_web,
        os_name: _web ? "" : _os,
        // platforms that always report a thermal state (Android needs API 29+, checked at run time)
        thermal: !_web && (os_type == os_macosx || os_type == os_ios),
        no_thermal: !_web && (os_type == os_windows),
        desktop: !_web && (os_type == os_windows || os_type == os_macosx || os_type == os_linux),
    };
}

function DiTests() constructor
{
    results = [];
    passed = 0;
    failed = 0;
    index = 0;
    frames = 0;
    started = false;
    done = false;
    timeout = 180; // frames a step may wait for its callbacks
    expect = di_expect();
    real_pressure = DeviceMemoryPressure.Unknown;
    log = undefined; // function(line) or undefined

    // events the test listeners received
    global.di_tev = { battery: [], thermal: [], memory: [], battery2: [] };

    static check = function(_name, _cond, _detail = "")
    {
        var _r = { name: _name, pass: bool(_cond), detail: string(_detail) };
        array_push(results, _r);
        if (_r.pass) passed++; else failed++;
        if (log != undefined) log((_r.pass ? "PASS " : "FAIL ") + _name + (_r.pass ? "" : "  (" + _r.detail + ")"));
    };

    static note = function(_line)
    {
        if (log != undefined) log("     " + _line);
    };

    static last = function(_arr) { return array_length(_arr) > 0 ? _arr[array_length(_arr) - 1] : undefined; };

    static on_battery = function(_b) { array_push(global.di_tev.battery, _b); };
    static on_battery2 = function(_b) { array_push(global.di_tev.battery2, _b); };
    static on_thermal = function(_t) { array_push(global.di_tev.thermal, _t); };
    static on_memory = function(_m) { array_push(global.di_tev.memory, _m); };

    // Each step: start() once, then ready() every frame until it is true (or the step times out), then verify(timed_out)
    steps = [
        {
            name: "facts",
            start: function() {},
            ready: undefined,
            verify: function(_to)
            {
                var _v = device_info_get_version();
                check("version", is_string(_v) && string_pos("GMDeviceInfo 1.0.0", _v) == 1, _v);
                note(_v);

                var _d = device_info_get_device();
                check("device is a DeviceInfo", is_instanceof(_d, DeviceInfo), typeof(_d));
                note($"device: {_d.manufacturer} | {_d.model} | {_d.os_name} {_d.os_version} api {_d.api_level} | {_d.browser} | {_d.cpu_name} | {_d.cpu_cores} cores {_d.cpu_arch} | {di_bytes(_d.total_memory)} | {di_form_factor_name(_d.form_factor)} emulator={_d.is_emulator} battery={_d.has_battery}");
                if (expect.native)
                {
                    check("device.os_name", _d.os_name == expect.os_name || (os_type == os_ios && _d.os_name == "iPadOS"), _d.os_name);
                    check("device.os_version", _d.os_version != "", _d.os_version);
                    check("device.cpu_cores > 0", _d.cpu_cores > 0, _d.cpu_cores);
                    check("device.cpu_arch", _d.cpu_arch != "", _d.cpu_arch);
                    check("device.total_memory > 256 MB", _d.total_memory > 268435456, _d.total_memory);
                }
                else
                {
                    check("device.os_name (web)", is_string(_d.os_name), _d.os_name);
                    check("device.browser (web)", _d.browser != "", _d.browser);
                }
                check("device.form_factor in range", _d.form_factor >= 0 && _d.form_factor <= 5, _d.form_factor);
                check("device is cached", device_info_get_device().model == _d.model);

                var _m = device_info_get_memory();
                real_pressure = _m.pressure; // the machine may really be short of memory
                check("memory is a DeviceMemoryInfo", is_instanceof(_m, DeviceMemoryInfo), typeof(_m));
                note($"memory: total {di_bytes(_m.total)} available {di_bytes(_m.available)} app {di_bytes(_m.app_used)} app_available {di_bytes(_m.app_available)} pressure {di_pressure_name(_m.pressure)} low={_m.low_memory} lowram={_m.low_ram_device}");
                if (expect.native)
                {
                    check("memory.total > 0", _m.total > 0, _m.total);
                    check("memory.available in 0..total", _m.available > 0 && _m.available <= _m.total, $"{_m.available} / {_m.total}");
                    check("memory.app_used > 1 MB", _m.app_used > 1048576, _m.app_used);
                    check("memory.pressure known", _m.pressure >= DeviceMemoryPressure.Normal && _m.pressure <= DeviceMemoryPressure.Critical, _m.pressure);
                }
                else check("memory.pressure in range", _m.pressure >= -1 && _m.pressure <= 2, _m.pressure);
                check("memory.total == device.total_memory", _m.total == _d.total_memory || _m.total < 0, $"{_m.total} vs {_d.total_memory}");

                var _b = device_info_get_battery();
                check("battery is a DeviceBatteryInfo", is_instanceof(_b, DeviceBatteryInfo), typeof(_b));
                note($"battery: supported={_b.supported} level={_b.level} {di_battery_state_name(_b.state)} source={di_power_source_name(_b.source)} plugged={_b.plugged} lpm={_b.low_power_mode}/{_b.low_power_mode_supported} empty={_b.seconds_to_empty} full={_b.seconds_to_full} temp={_b.has_temperature ? _b.temperature : "-"}");
                check("battery.state in range", _b.state >= 0 && _b.state <= 5, _b.state);
                check("battery.level -1 or 0..1", _b.level == -1 || (_b.level >= 0 && _b.level <= 1), _b.level);
                check("battery: NoBattery has no level", _b.state != DeviceBatteryState.NoBattery || _b.level == -1, _b.level);
                check("battery.plugged matches state", _b.plugged == (_b.state == DeviceBatteryState.Charging || _b.state == DeviceBatteryState.Full || _b.state == DeviceBatteryState.NotCharging), $"{_b.plugged} {_b.state}");
                check("battery not simulated", !_b.simulated);
                if (expect.desktop && os_type != os_linux) check("battery supported on desktop", _b.supported);
                check("device.has_battery matches", !expect.native || !_b.supported || _d.has_battery == (_b.state != DeviceBatteryState.NoBattery && _b.state != DeviceBatteryState.Unknown) || _b.state == DeviceBatteryState.Unknown, $"{_d.has_battery} {_b.state}");

                var _t = device_info_get_thermal();
                check("thermal is a DeviceThermalInfo", is_instanceof(_t, DeviceThermalInfo), typeof(_t));
                note($"thermal: supported={_t.supported} {di_thermal_name(_t.state)} platform={_t.platform_status} headroom={_t.headroom} temp={_t.has_temperature ? _t.temperature : "-"}");
                check("thermal.state in range", _t.state >= -1 && _t.state <= 3, _t.state);
                check("thermal: unsupported means Unknown", _t.supported || _t.state == DeviceThermalState.Unknown, _t.state);
                if (expect.thermal) check("thermal supported here", _t.supported && _t.state >= 0, _t.state);
                if (expect.no_thermal) check("thermal unsupported here (Windows)", !_t.supported && _t.state == DeviceThermalState.Unknown, _t.state);

                check("battery_level() == struct", device_info_battery_level() == _b.level, device_info_battery_level());
                check("battery_state() == struct", device_info_battery_state() == _b.state, device_info_battery_state());
                check("low_power_mode() == struct", device_info_low_power_mode() == _b.low_power_mode);
                check("thermal_state() == struct", device_info_thermal_state() == _t.state, device_info_thermal_state());
                var _p = device_info_memory_pressure();
                check("memory_pressure() in range", _p >= -1 && _p <= 2, _p);
                var _a = device_info_memory_available();
                check("memory_available()", expect.web ? (_a == -1 || _a > 0) : _a > 0, _a);

                var _s = device_info_get_safe_area();
                check("safe area is a DeviceSafeArea", is_instanceof(_s, DeviceSafeArea), typeof(_s));
                note($"safe area: supported={_s.supported} l{_s.left} t{_s.top} r{_s.right} b{_s.bottom} in {_s.width}x{_s.height}");
                check("safe area insets >= 0", _s.left >= 0 && _s.top >= 0 && _s.right >= 0 && _s.bottom >= 0);
                if (expect.native) check("safe area has a size", _s.supported && _s.width > 0 && _s.height > 0, $"{_s.width}x{_s.height}");
                if (expect.desktop) check("desktop safe area is the whole window", _s.left == 0 && _s.top == 0 && _s.right == 0 && _s.bottom == 0);

                check("simulate_battery(1.5) InvalidArgument", device_info_simulate_battery(1.5, DeviceBatteryState.Discharging, false) == DeviceInfoError.InvalidArgument);
                check("simulate_battery(state 9) InvalidArgument", device_info_simulate_battery(0.5, 9, false) == DeviceInfoError.InvalidArgument);
                check("simulate_thermal(4) InvalidArgument", device_info_simulate_thermal(4) == DeviceInfoError.InvalidArgument);
                check("simulate_thermal(-1) InvalidArgument", device_info_simulate_thermal(-1) == DeviceInfoError.InvalidArgument);
                check("simulate_memory_warning(3) InvalidArgument", device_info_simulate_memory_warning(3) == DeviceInfoError.InvalidArgument);
                check("set_poll_interval(0.1) InvalidArgument", device_info_set_poll_interval(0.1) == DeviceInfoError.InvalidArgument);
                check("set_poll_interval(61) InvalidArgument", device_info_set_poll_interval(61) == DeviceInfoError.InvalidArgument);
                check("set_poll_interval(0.5) Ok", device_info_set_poll_interval(0.5) == DeviceInfoError.Ok);
                check("bad arguments changed nothing", !device_info_get_battery().simulated && !device_info_get_thermal().simulated);

                var _n = 1000;
                var _t0 = get_timer();
                repeat (_n) device_info_get_battery();
                var _t1 = get_timer();
                repeat (_n) device_info_get_memory();
                var _t2 = get_timer();
                repeat (_n) device_info_thermal_state();
                var _t3 = get_timer();
                note($"speed: get_battery {(_t1 - _t0) / _n} us, get_memory {(_t2 - _t1) / _n} us, thermal_state {(_t3 - _t2) / _n} us");
                check("speed: get_battery under 1 ms", (_t1 - _t0) / _n < 1000, (_t1 - _t0) / _n);
                check("speed: get_memory under 1 ms", (_t2 - _t1) / _n < 1000, (_t2 - _t1) / _n);
            }
        },
        {
            name: "battery listen",
            start: function()
            {
                var _r = device_info_battery_listen(on_battery);
                check("battery_listen Ok/Unsupported", _r == DeviceInfoError.Ok || _r == DeviceInfoError.Unsupported, di_error_name(_r));
                if (expect.desktop && os_type != os_linux) check("battery_listen Ok on this desktop", _r == DeviceInfoError.Ok, di_error_name(_r));
            },
            ready: function() { return array_length(global.di_tev.battery) >= 1; },
            verify: function(_to)
            {
                check("battery listener called right away", !_to);
                var _e = last(global.di_tev.battery);
                if (_e != undefined)
                {
                    check("battery event is a DeviceBatteryInfo", is_instanceof(_e, DeviceBatteryInfo), typeof(_e));
                    check("battery event = current state", _e.state == device_info_get_battery().state && !_e.simulated, $"{_e.state} sim={_e.simulated}");
                }
            }
        },
        {
            name: "simulate battery",
            start: function()
            {
                global.di_tev.battery = [];
                check("simulate_battery Ok", device_info_simulate_battery(0.15, DeviceBatteryState.Discharging, true) == DeviceInfoError.Ok);
            },
            ready: function() { return array_length(global.di_tev.battery) >= 1; },
            verify: function(_to)
            {
                check("simulated battery event arrives", !_to);
                var _e = last(global.di_tev.battery);
                if (_e != undefined)
                    check("simulated battery event values", _e.simulated && abs(_e.level - 0.15) < 0.0001 && _e.state == DeviceBatteryState.Discharging && _e.low_power_mode && _e.source == DevicePowerSource.Battery && !_e.plugged && _e.supported,
                          $"sim={_e.simulated} level={_e.level} state={_e.state} lpm={_e.low_power_mode} source={_e.source}");
                var _b = device_info_get_battery();
                check("get_battery returns the simulation", _b.simulated && abs(_b.level - 0.15) < 0.0001);
                check("battery_level() returns the simulation", abs(device_info_battery_level() - 0.15) < 0.0001, device_info_battery_level());
                check("battery_state() returns the simulation", device_info_battery_state() == DeviceBatteryState.Discharging);
                check("low_power_mode() returns the simulation", device_info_low_power_mode());
            }
        },
        {
            name: "simulate charging",
            start: function()
            {
                global.di_tev.battery = [];
                device_info_simulate_battery(0.8, DeviceBatteryState.Charging, false);
            },
            ready: function() { return array_length(global.di_tev.battery) >= 1; },
            verify: function(_to)
            {
                var _e = last(global.di_tev.battery);
                check("charging event", !_to && _e != undefined && _e.state == DeviceBatteryState.Charging && _e.plugged && _e.source == DevicePowerSource.Mains && !_e.low_power_mode,
                      _e == undefined ? "no event" : $"state={_e.state} plugged={_e.plugged} source={_e.source}");
            }
        },
        {
            name: "thermal listen",
            start: function()
            {
                var _r = device_info_thermal_listen(on_thermal);
                check("thermal_listen result", _r == DeviceInfoError.Ok || _r == DeviceInfoError.Unsupported, di_error_name(_r));
                if (expect.thermal) check("thermal_listen Ok here", _r == DeviceInfoError.Ok, di_error_name(_r));
                if (expect.no_thermal) check("thermal_listen Unsupported here (Windows)", _r == DeviceInfoError.Unsupported, di_error_name(_r));
            },
            ready: function() { return array_length(global.di_tev.thermal) >= 1; },
            verify: function(_to)
            {
                check("thermal listener called right away", !_to);
                var _e = last(global.di_tev.thermal);
                if (_e != undefined) check("thermal event = current state", is_instanceof(_e, DeviceThermalInfo) && _e.state == device_info_thermal_state() && !_e.simulated, $"{_e.state}");
            }
        },
        {
            name: "simulate thermal",
            start: function()
            {
                global.di_tev.thermal = [];
                check("simulate_thermal Ok", device_info_simulate_thermal(DeviceThermalState.Serious) == DeviceInfoError.Ok);
            },
            ready: function() { return array_length(global.di_tev.thermal) >= 1; },
            verify: function(_to)
            {
                var _e = last(global.di_tev.thermal);
                check("simulated thermal event", !_to && _e != undefined && _e.state == DeviceThermalState.Serious && _e.simulated,
                      _e == undefined ? "no event" : $"state={_e.state} sim={_e.simulated}");
                check("thermal_state() returns the simulation", device_info_thermal_state() == DeviceThermalState.Serious);
                check("get_thermal returns the simulation", device_info_get_thermal().simulated);
            }
        },
        {
            name: "simulate memory",
            start: function()
            {
                var _r = device_info_memory_listen(on_memory);
                check("memory_listen result", _r == DeviceInfoError.Ok || _r == DeviceInfoError.Unsupported, di_error_name(_r));
                if (expect.native && os_type != os_linux) check("memory_listen Ok here", _r == DeviceInfoError.Ok, di_error_name(_r));
                global.di_tev.memory = [];
                check("simulate_memory_warning Ok", device_info_simulate_memory_warning(DeviceMemoryPressure.Critical) == DeviceInfoError.Ok);
            },
            ready: function() { return array_length(global.di_tev.memory) >= 1; },
            verify: function(_to)
            {
                var _e = last(global.di_tev.memory);
                check("simulated memory event", !_to && _e != undefined && is_instanceof(_e, DeviceMemoryEvent) && _e.pressure == DeviceMemoryPressure.Critical && _e.simulated && _e.source == "simulated",
                      _e == undefined ? "no event" : $"pressure={_e.pressure} sim={_e.simulated} source={_e.source}");
                if (_e != undefined && expect.native) check("memory event carries available / app_used", _e.available > 0 && _e.app_used > 0, $"{_e.available} {_e.app_used}");
                check("memory_pressure() returns the simulation", device_info_memory_pressure() == DeviceMemoryPressure.Critical);
                check("get_memory().low_memory during a Critical simulation", device_info_get_memory().low_memory);
            }
        },
        {
            name: "clear",
            start: function()
            {
                global.di_tev.battery = [];
                global.di_tev.thermal = [];
                device_info_simulate_clear();
            },
            ready: function() { return array_length(global.di_tev.battery) >= 1 && array_length(global.di_tev.thermal) >= 1; },
            verify: function(_to)
            {
                var _b = last(global.di_tev.battery), _t = last(global.di_tev.thermal);
                check("clear: battery listener hears the real state", _b != undefined && !_b.simulated, _b == undefined ? "no event" : "");
                check("clear: thermal listener hears the real state", _t != undefined && !_t.simulated, _t == undefined ? "no event" : "");
                check("clear: snapshots are real again", !device_info_get_battery().simulated && !device_info_get_thermal().simulated);
                check("clear: memory pressure is real again", device_info_memory_pressure() == device_info_get_memory().pressure && (device_info_get_memory().pressure != DeviceMemoryPressure.Critical || real_pressure == DeviceMemoryPressure.Critical) || os_type == os_android);
            }
        },
        {
            name: "replace listener",
            start: function()
            {
                global.di_tev.battery = [];
                global.di_tev.battery2 = [];
                device_info_battery_listen(on_battery2);
                device_info_simulate_battery(0.5, DeviceBatteryState.Discharging, false);
            },
            ready: function() { return array_length(global.di_tev.battery2) >= 2; },
            verify: function(_to)
            {
                check("new battery listener gets initial + simulated events", !_to, array_length(global.di_tev.battery2));
                check("old battery listener gets nothing", array_length(global.di_tev.battery) == 0, array_length(global.di_tev.battery));
            }
        },
        {
            name: "unlisten",
            start: function()
            {
                device_info_battery_unlisten();
                device_info_thermal_unlisten();
                device_info_memory_unlisten();
                global.di_tev.battery2 = [];
                global.di_tev.thermal = [];
                global.di_tev.memory = [];
                device_info_simulate_battery(0.3, DeviceBatteryState.Discharging, false);
                device_info_simulate_thermal(DeviceThermalState.Critical);
                device_info_simulate_memory_warning(DeviceMemoryPressure.Warning);
            },
            ready: function() { return frames >= 20; },
            verify: function(_to)
            {
                check("unlisten: no battery events", array_length(global.di_tev.battery2) == 0, array_length(global.di_tev.battery2));
                check("unlisten: no thermal events", array_length(global.di_tev.thermal) == 0, array_length(global.di_tev.thermal));
                check("unlisten: no memory events", array_length(global.di_tev.memory) == 0, array_length(global.di_tev.memory));
                check("simulation still works without listeners", device_info_thermal_state() == DeviceThermalState.Critical && device_info_memory_pressure() == DeviceMemoryPressure.Warning);
                device_info_simulate_clear();
            }
        },
        {
            name: "shutdown and restart",
            start: function()
            {
                device_info_battery_listen(on_battery);
                device_info_shutdown();
                global.di_tev.battery = [];
                device_info_battery_listen(on_battery);
                device_info_set_poll_interval(0.25);
            },
            ready: function() { return array_length(global.di_tev.battery) >= 1 && frames >= 60; },
            verify: function(_to)
            {
                check("listening again after shutdown", array_length(global.di_tev.battery) >= 1, array_length(global.di_tev.battery));
                check("no spurious battery events while polling fast", array_length(global.di_tev.battery) <= 2, array_length(global.di_tev.battery));
                device_info_battery_unlisten();
                device_info_set_poll_interval(2);
            }
        },
    ];

    /// Call every frame. Returns true when every step has run.
    static update = function()
    {
        if (done) return true;
        if (index >= array_length(steps))
        {
            done = true;
            return true;
        }
        var _s = steps[index];
        if (!started)
        {
            started = true;
            frames = 0;
            method(self, _s.start)();
        }
        frames++;
        var _ready = (_s.ready == undefined) || method(self, _s.ready)();
        var _to = (!_ready && frames > timeout);
        if (_ready || _to)
        {
            method(self, _s.verify)(_to);
            index++;
            started = false;
        }
        return false;
    };
}
