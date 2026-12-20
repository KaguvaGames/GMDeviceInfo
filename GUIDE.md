# GMDeviceInfo guide

Every function, what it returns on each platform, and how to use it in a game. Version 1.1.0.

Values that a platform cannot tell are never errors: numbers are `-1`, enums have an `Unknown` member, structs have a
`supported` field. Nothing blocks, nothing throws. Callbacks arrive on the game thread at the start of a frame.

## Errors: `DeviceInfoError`

| Member | Value | Meaning |
|---|---|---|
| `Ok` | 0 | done |
| `Unsupported` | -1 | the platform cannot do or report this (a listener is still registered, for simulated events) |
| `InvalidArgument` | -2 | a value out of range |
| `NoSession` | -3 | a performance call with no performance session open |
| `Failed` | -4 | the system refused (for example Android gave no performance session) |

## Snapshots

Cheap enough to call every frame (desktop reads are cached for 0.2 to 1 s).

| Function | Returns |
|---|---|
| `device_info_get_battery()` | `DeviceBatteryInfo` |
| `device_info_get_thermal()` | `DeviceThermalInfo` |
| `device_info_get_memory()` | `DeviceMemoryInfo` |
| `device_info_get_device()` | `DeviceInfo` (read once, then cached) |
| `device_info_get_safe_area()` | `DeviceSafeArea` |
| `device_info_get_power()` | `DevicePowerInfo` (1.1.0) |

Shortcuts without the struct:

| Function | Returns |
|---|---|
| `device_info_battery_level()` | 0..1, -1 unknown |
| `device_info_battery_state()` | `DeviceBatteryState` |
| `device_info_low_power_mode()` | bool |
| `device_info_power_saver()` | bool, the same as `device_info_low_power_mode()` (1.1.0) |
| `device_info_thermal_state()` | `DeviceThermalState` |
| `device_info_memory_pressure()` | `DeviceMemoryPressure` |
| `device_info_memory_available()` | bytes, -1 unknown |
| `device_info_game_mode()` | `DeviceGameMode` (1.1.0) |
| `device_info_thermal_headroom(forecast_seconds)` | real (1.1.0, below) |

### DeviceBatteryInfo

`supported`, `level` (0..1 or -1), `state` (`DeviceBatteryState`: Unknown, Discharging, Charging, Full, NotCharging,
NoBattery), `source` (`DevicePowerSource`: Unknown, Battery, Mains, Usb, Wireless, Dock), `plugged`, `low_power_mode`,
`low_power_mode_supported`, `seconds_to_empty`, `seconds_to_full` (-1 unknown), `temperature` + `has_temperature`
(Celsius), `simulated`.

### DeviceThermalInfo

`supported`, `state` (`DeviceThermalState`: Unknown -1, Nominal, Fair, Serious, Critical), `platform_status` (the
platform's own number: Android 0..6, Apple 0..3), `headroom` (Android 11+: forecast 10 s ahead, -1 elsewhere),
`temperature` + `has_temperature`, `simulated`.

### DeviceMemoryInfo / DeviceMemoryEvent

Info: `total`, `available`, `app_used`, `app_available` (bytes, -1 unknown), `pressure` (`DeviceMemoryPressure`: Unknown -1,
Normal, Warning, Critical), `low_memory`, `low_ram_device`.
Event: `pressure`, `source` (`"onTrimMemory"`, `"memory warning"`, `"psi"`, `"simulated"`...), `platform_level`,
`available`, `app_used`, `simulated`.

### DeviceInfo

`model`, `manufacturer`, `os_name`, `os_version`, `api_level` (Android), `browser` (HTML5), `cpu_cores`, `cpu_arch`,
`cpu_name`, `total_memory`, `form_factor` (`DeviceFormFactor`: Unknown, Phone, Tablet, Desktop, Laptop, Tv),
`is_emulator`, `has_battery`.

### DeviceSafeArea

`supported`, `left`, `top`, `right`, `bottom` (insets in window pixels), `width`, `height` (what they are measured in).
To use them in the GUI layer, scale by `display_get_gui_width() / width`.

### DevicePowerInfo (1.1.0)

| Field | Meaning |
|---|---|
| `power_saver_supported` | the platform has a power saver and tells its state |
| `power_saver` | Battery Saver (Android), Low Power Mode (iOS, macOS 12+), Energy / Battery Saver (Windows 10+), the low-power platform profile (Linux) |
| `game_mode` | `DeviceGameMode` the player picked (Android 12+) |
| `game_state_supported` | `device_info_set_game_state` reaches the system (Android 13+) |
| `perf_hint_supported` | the device has the ADPF Performance Hint API (Android 12+, when the device supports it) |
| `perf_session_active` | a performance session is open |
| `perf_preferred_rate_us` | how often the system wants work reports, microseconds (-1 unknown) |
| `simulated` | from `device_info_simulate_power` |

`DeviceGameMode`: `Unknown` -1 (no game modes on this platform), `Unsupported` 0 (Android: the device or game has none),
`Standard` 1, `Performance` 2, `Battery` 3, `Custom` 4 (Android 14+).

## Callbacks

One listener of each kind; listening again replaces the old one. Each returns `Ok`, or `Unsupported` when the platform
cannot report that kind of change.

| Function | Callback gets | When |
|---|---|---|
| `device_info_battery_listen(cb)` / `_battery_unlisten()` | `DeviceBatteryInfo` | right away, then on a change of state, source or low power mode, or a level move of 1 % |
| `device_info_thermal_listen(cb)` / `_thermal_unlisten()` | `DeviceThermalInfo` | right away, then when the state changes or Android's headroom moves by 0.1 |
| `device_info_memory_listen(cb)` / `_memory_unlisten()` | `DeviceMemoryEvent` | every system memory warning, or a change of pressure level |
| `device_info_power_listen(cb)` / `_power_unlisten()` (1.1.0) | `DevicePowerInfo` | right away, then when the power saver or the game mode changes |
| `device_info_set_poll_interval(seconds)` | | how often desktops read the state for the listeners (0.25..60 s, default 2) |

Android has no notice for a game mode change: GMDeviceInfo reads it every 2 s while a power listener is registered.
Android's headroom is read every 2 s while a thermal listener is registered.

## Power saving and performance (1.1.0)

### Thermal headroom

`device_info_thermal_headroom(forecast_seconds)` answers how close the device is to slowing itself down because of heat,
`forecast_seconds` (0..60) from now: 0 = cool, 1 = it slows down now (it can answer above 1). Android 11+ only
(`PowerManager.getThermalHeadroom`); -1 elsewhere, when unknown, or for a forecast outside 0..60. Android answers about
once a second: calls in between get the last value for the same forecast, or -1 for a forecast not asked before.

```gml
var _h = device_info_thermal_headroom(10);
if (_h >= 0.9) particles_max = 50;  // close to the limit: do less before the system makes us
```

### Performance hint session (Android ADPF)

Tell Android how long you want each frame's work to take and how long it really took; it sets the CPU speed to fit
(faster when frames run late, slower and cooler when there is room). Android 12+ on devices with ADPF support. On every
other platform each call answers `Unsupported` (after the same argument checks).

| Function | Returns |
|---|---|
| `device_info_perf_session_create(target_us)` | opens the session for the calling thread (call it from the game, which is the game thread) with a target work time in microseconds (16666 for 60 fps; 100..1000000). Opening again closes the old session. `Ok`, `Unsupported`, `InvalidArgument`, `Failed` |
| `device_info_perf_report_work(actual_us)` | the time this frame's work took, microseconds (> 0). Once a frame. `Ok`, `NoSession`, `InvalidArgument`, `Unsupported` |
| `device_info_perf_update_target(target_us)` | a new target (the game changed its frame rate). `Ok`, `NoSession`, `InvalidArgument`, `Unsupported` |
| `device_info_perf_session_close()` | closes it (also done by `device_info_shutdown`). `Ok`, or `NoSession` |

Measure the work without the time spent waiting for the screen, for example from Begin Step to the end of Draw GUI with
`get_timer()`:

```gml
// Create
device_info_perf_session_create(1000000 / game_get_speed(gamespeed_fps));
// Begin Step
work_start = get_timer();
// Post-Draw (or the end of Draw GUI)
device_info_perf_report_work(get_timer() - work_start);
```

### Game state hint

`device_info_set_game_state(is_loading, mode)` tells Android 13+ what the game is doing (`GameManager.setGameState`), so
the system can plan around it. `mode` is a `DeviceGameStateMode`: `Unknown`, `None` (menus), `GameplayInterruptible`,
`GameplayUninterruptible` (a match), `Content` (a cutscene). Returns `Ok`, `Unsupported` (other platforms, older Android)
or `InvalidArgument`.

### Game mode

`device_info_game_mode()` is the mode the player picked for this game in Android 12+'s Game Dashboard or settings:
`Performance` means they want the best frame rate, `Battery` that they want it to last. Off Android it is `Unknown` (-1).

**Your game must be marked as a game** or Android ignores it: `device_info_game_mode()` stays `Unsupported` (0) and
`device_info_set_game_state` answers `Ok` but the system drops it ("No-op ... for non-game app" in logcat). GameMaker's
"Is a game" checkbox (`android:isGame`) is not enough on Android 15. In the Android options, put this in **Inject to
application tag** (`option_android_application_tag_inject`), as the demo does:

```
android:appCategory="game"
```

Which modes the player can pick depends on the device (and on a `android.game_mode_config` resource that GameMaker
cannot add from an extension): many devices offer only Standard.

```gml
device_info_power_listen(function(_p) {
    var _save = _p.power_saver || _p.game_mode == DeviceGameMode.Battery;
    game_set_speed(_save ? 30 : 60, gamespeed_fps);
});
```

## Simulation

On every platform, for testing low battery, heat, memory and power-saving code on a desktop:

| Function | Does |
|---|---|
| `device_info_simulate_battery(level, state, low_power_mode)` | pretend battery; the power saver follows its low power mode |
| `device_info_simulate_thermal(state)` | pretend thermal state (Nominal..Critical) |
| `device_info_simulate_memory_warning(pressure)` | sends a memory event and sets the pressure |
| `device_info_simulate_power(power_saver, game_mode)` (1.1.0) | pretend power saver and game mode (`Unknown`..`Custom`); does not change the battery snapshot |
| `device_info_simulate_clear()` | back to real values; listeners hear the real state |

Each returns `Ok` or `InvalidArgument`; the snapshot structs say `simulated = true` meanwhile.

## General

| Function | Returns |
|---|---|
| `device_info_get_version()` | `"GMDeviceInfo 1.1.0 (<platform>)"` |
| `device_info_shutdown()` | stops the monitor, closes the performance session and drops every callback (also runs at game end); the next listen starts again |
