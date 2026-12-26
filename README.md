# GMDeviceInfo

Battery, thermal state, memory and memory warnings, safe areas, power saving and performance hints, and general device
facts for GameMaker, on Windows, macOS, Linux, Android, iOS and HTML5. Version 1.1.0. Built with extgen (GMIDL spec +
hand-written platform code). Every function is explained in [GUIDE.md](GUIDE.md).

Use it to react when a phone gets hot (lower the frame rate or effects), when the battery is low or Low Power Mode is on,
when the system warns about memory (free caches), and to keep UI out of notches and rounded corners. On Android it also
reports the power saver and the player's game mode, forecasts heat (thermal headroom), and lets the game tell the system
its frame target and real work time (ADPF performance hints) so the CPU runs only as fast as the game needs.

- Every value has an "unknown" answer: numbers are `-1`, enums have an `Unknown` member, each struct has `supported`.
  Nothing throws or blocks.
- Changes arrive through callbacks (extgen `func` callbacks, delivered on the game thread at the start of a frame).
  Nothing to poll.
- `device_info_simulate_*` fire the same callbacks with made-up values on every platform, so low-battery, overheating
  and low-memory code can be tested on a desktop.

## When to use it

**A good choice for:**

- Lowering the frame rate or effects when a phone gets hot, its battery is low or the power saver is on.
- Keeping buttons away from notches and round corners, and freeing memory when the system warns about it.

**Better with something else:**

- Only the device's model or system version: GameMaker's own os_get_info and os_version are enough.
- Finding out which part of your game is slow: use GameMaker's profiler or GMProfiler, since this one describes the device.
- Web games that must react to low memory: browsers give no such warning, and battery and heat only come from Chromium browsers.

## API

The full reference with every field is in the spec:
[spec.gmidl](source/GMDeviceInfo_gml/extensions/GMDeviceInfo/source/spec.gmidl) (and the generated
[docs/extgen_docs.js](docs/extgen_docs.js)).

| Function | Returns |
|---|---|
| `device_info_get_battery()` | `DeviceBatteryInfo`: level 0..1, state, power source, plugged, low power mode, time to empty / full, temperature |
| `device_info_get_thermal()` | `DeviceThermalInfo`: state (Nominal / Fair / Serious / Critical), platform status, Android headroom, temperature |
| `device_info_get_memory()` | `DeviceMemoryInfo`: total, available, used by the game, left before the OS kills the game, pressure, low-RAM device |
| `device_info_get_device()` | `DeviceInfo`: model, manufacturer, OS name / version, Android API level, browser, CPU cores / arch / name, RAM, form factor, emulator, has battery |
| `device_info_get_safe_area()` | `DeviceSafeArea`: insets in window pixels from each edge, and the size they are measured in |
| `device_info_get_power()` | `DevicePowerInfo` (1.1.0): power saver, game mode, game state / performance hint support, open session, report rate |
| `device_info_power_saver()`, `_game_mode()` | the same without the struct (1.1.0) |
| `device_info_thermal_headroom(forecast_seconds)` | Android 11+: 0 = cool .. 1 = slows down now, `forecast_seconds` ahead (0..60); -1 elsewhere (1.1.0) |
| `device_info_perf_session_create(target_us)`, `_perf_report_work(actual_us)`, `_perf_update_target(target_us)`, `_perf_session_close()` | Android 12+ ADPF performance hint session for the game thread (1.1.0); `Unsupported` elsewhere |
| `device_info_set_game_state(is_loading, mode)` | Android 13+ GameManager game state hint (1.1.0); `Unsupported` elsewhere |
| `device_info_battery_level()`, `_battery_state()`, `_low_power_mode()`, `_thermal_state()`, `_memory_pressure()`, `_memory_available()` | the same values without the struct |
| `device_info_battery_listen(callback)` / `_unlisten()` | callback(`DeviceBatteryInfo`) right away, then on a change of state / source / low power mode or a level move of 1 % |
| `device_info_thermal_listen(callback)` / `_unlisten()` | callback(`DeviceThermalInfo`) right away, then when the state changes (or Android's headroom moves by 0.1) |
| `device_info_memory_listen(callback)` / `_unlisten()` | callback(`DeviceMemoryEvent`) on every system memory warning, or when the pressure level changes |
| `device_info_power_listen(callback)` / `_unlisten()` | callback(`DevicePowerInfo`) right away, then when the power saver or the game mode changes (1.1.0) |
| `device_info_set_poll_interval(seconds)` | how often desktops read the state for the listeners (0.25..60, default 2) |
| `device_info_simulate_battery(level, state, low_power)`, `_simulate_thermal(state)`, `_simulate_memory_warning(pressure)`, `_simulate_power(power_saver, game_mode)`, `_simulate_clear()` | testing |
| `device_info_get_version()` | `"GMDeviceInfo 1.1.0 (<platform>)"` |
| `device_info_shutdown()` | stops the monitor and drops the callbacks (also runs at game end) |

Listen functions return `DeviceInfoError.Ok`, or `Unsupported` when the platform cannot report that kind of change (the
listener stays registered for simulated events). One listener of each kind: listening again replaces it.

```gml
device_info_thermal_listen(function(_t) {
    if (_t.state >= DeviceThermalState.Serious) game_set_speed(30, gamespeed_fps);
    else game_set_speed(60, gamespeed_fps);
});
device_info_memory_listen(function(_e) {
    if (_e.pressure >= DeviceMemoryPressure.Warning) my_free_caches();
});
var _safe = device_info_get_safe_area();
if (_safe.supported) gui_left = _safe.left * display_get_gui_width() / _safe.width;
```

```gml
// Android 12+: let the system fit the CPU speed to the game (Unsupported elsewhere, nothing to check)
device_info_perf_session_create(1000000 / game_get_speed(gamespeed_fps));
// Begin Step:  work_start = get_timer();
// Post-Draw:   device_info_perf_report_work(get_timer() - work_start);
device_info_power_listen(function(_p) {
    var _save = _p.power_saver || _p.game_mode == DeviceGameMode.Battery;
    game_set_speed(_save ? 30 : 60, gamespeed_fps);
});
```

Android only applies game modes and the game state hint to apps marked as games: put `android:appCategory="game"` in the
Android option "Inject to application tag" (see [GUIDE.md](GUIDE.md#game-mode)).

GameMaker already has `display_get_frequency()` (refresh rate), so it is not repeated here.

## What each platform gives

| | Battery | Power saver / low power mode | Thermal | Memory warnings | Safe area | Game mode, game state, performance hints |
|---|---|---|---|---|---|---|
| Windows | GetSystemPowerStatus | Energy / Battery Saver | unknown | LowMemoryResourceNotification, memory load >= 90 % | window client area (no insets) | not supported |
| macOS | IOKit power sources | Low Power Mode (12+) | ProcessInfo.thermalState | dispatch memorypressure source | notch inset in fullscreen | not supported |
| Linux | /sys/class/power_supply | platform_profile low-power | thermal zones vs trip points | PSI, /proc/meminfo | window size (no insets) | not supported |
| Android | ACTION_BATTERY_CHANGED | Battery Saver (ACTION_POWER_SAVE_MODE_CHANGED) | thermal status listener + headroom (11+) | onTrimMemory, onLowMemory | system bars + display cutout | GameManager game mode (12+) and game state (13+), PerformanceHintManager (12+) |
| iOS | UIDevice battery monitoring | Low Power Mode | ProcessInfo.thermalState | didReceiveMemoryWarning, memorypressure source | window safeAreaInsets | not supported |
| HTML5 | Battery Status API (Chromium) | unknown | Compute Pressure API "cpu" (Chromium 125+) | none (simulated only) | CSS env(safe-area-inset-*) | not supported |

"Not supported" answers are plain: `game_mode` is `Unknown`, the performance and game state functions return
`Unsupported`, `device_info_thermal_headroom` returns -1. Apple has no public thermal headroom or performance hint API;
`ProcessInfo.thermalState` and Low Power Mode are its equivalents, and both are reported.

The iOS simulator reports no battery (`Unknown`); the Android emulator's battery is fake but can be set
(`adb shell dumpsys battery set level 15`).

## Repository

- `source/GMDeviceInfo_gml/`: the demo project (live dashboard, buttons to simulate, built-in self-test) with the
  extension in `extensions/GMDeviceInfo/`.
- `extensions/GMDeviceInfo/source/`: `spec.gmidl`, `config.json`, and our code in `src/` (`native/di_core.cpp` shared
  core and monitor thread, `di_windows.cpp`, `di_macos.mm`, `di_linux.cpp`, `ios/di_ios.mm`). `code_gen/` is generated.
- `extensions/GMDeviceInfo/AndroidSource/Java/GMDeviceInfo.java`: Android (Java; `Java/code_gen/` is generated).
- `extensions/GMDeviceInfo/GMDeviceInfo.js`: HTML5 (hand written, speaks the same buffer protocol as the native code).
- `tools/`: build and test scripts (below).

### Regenerating the glue

Edit `spec.gmidl` (and `src/`), run extgen (`extgen --config ./config.json` in `extensions/GMDeviceInfo/source`), then
always run:

```
python tools/patch_after_extgen.py
```

It restores what extgen overwrites: the HTML5 proxy file in `GMDeviceInfo.yy`, and two HTML5 fixes in the generated
GML that belong in extgen's templates:

1. The generated dispatcher passes the extension function `__GMDeviceInfo_invocation_handler` as a value. GameMaker's
   HTML5 compiler cannot take an extension function as a value (it becomes an undefined variable and the first callback
   crashes the game). The patch wraps it in a GML function.
2. ExtensionCore names a callback by `int64(ptr(method))`, which is the same for every method on HTML5, and reads it
   back as an Int64 that a ds_map does not match. On HTML5 the patch uses a counter and plain numbers instead.

## Building and testing

| Platform | Build | Test |
|---|---|---|
| Windows | CMake preset (VS 2022), `/W4` clean | `tools/windows/di_build.ps1` + `di_task.ps1` on the Windows PC (autotest via `GMDI_AUTOTEST=1`) |
| macOS | CMake preset, universal dylib | `bash tools/mac/di_run_mac.sh <work dir>` on the Mac mini |
| iOS | preset `ios-xcframework-release` (on the Mac) | `AUTOTEST=1 bash tools/mac/di_ios_build.sh`, then `bash tools/mac/di_ios_sim.sh` (its own simulator) |
| Android | `tools/build_android.ps1 [-Config Autotest]` (Igor + Gradle, debug key) | `bash tools/mac/di_android_emu.sh <autotest apk> [demo apk]` on the Mac's emulator: the self-test, then real system changes made with adb while the demo runs |
| Linux | `bash tools/linux/di_build.sh` on the Ubuntu VM (22.04 area, clang; needs glibc 2.34) | run the demo with `GMDI_AUTOTEST=1`; `tools/linux/di_fake_hw.sh all` repeats it on made-up hardware |
| HTML5 | Igor `HTML5 zip` | `bash tools/web/run_web.sh` (headless Edge, `index.html?autotest=1`) |

The build configuration `Autotest` makes a game that runs the self-test when it opens (Android and iOS have no
environment variables). The autotest (`scr_di_tests`) checks every function, invalid arguments, each listener (immediate
delivery, simulated changes, replace, unlisten, clear), the performance session and shutdown / restart, writes
`gmdi_autotest_log.txt` and a dashboard screenshot to the save folder, prints a `RESULT` line and ends the game.

## Status (1.1.0, 2026-12-22)

| Platform | Builds | Autotest |
|---|---|---|
| Windows | yes (DLL, /W4 clean) | **140/140 pass** on the Windows PC (laptop with a dead battery: 0 %, NotCharging, Mains; Battery Saver off) |
| macOS | yes (universal dylib) | **140/140 pass** on the Mac mini (M1, no battery, thermal Nominal, Low Power Mode off) |
| Linux | yes (.so, no warnings) | **133/133 pass** on the Ubuntu 24.04 VM, and 133/133 in each of 6 made-up hardware cases (one has the low-power platform profile: power saver on, power listener Ok) |
| HTML5 | yes | **125/125 pass** in headless Edge 159 (power saver, game mode and hints answer "not supported") |
| iOS | yes (xcframework, iOS 15 minimum) | **137/137 pass** in the iOS 27.2 simulator (iPhone 17) |
| iPhone 13 (real) | yes | **137/137 pass** on iOS 27.2.1 (2026-12-22): real safe area (141 / 141 / 63 px), battery, thermal, memory; game mode and hints answer "not supported" |
| Android | yes (APK, debug key) | **136/136 pass** on the emulator (Android 15, API 35); ADPF hints supported there, 1 ms report rate |
| Pixel 9 (real) | yes | **136/136 pass** on Android 17 (API 37, 2026-12-22), on its charger: ADPF session Ok with a real report rate of 83 ms, thermal headroom 0.56, game state accepted, game mode Standard |

Android live test on the emulator (Android 15, API 35), with the demo's own listeners, changes made by adb:
battery saver on and off (`cmd power set-mode 1/0`) reached the power and battery listeners; game mode Performance,
Battery, Standard (`cmd game mode ...`) reached the power listener within the 2 s poll; thermal status Severe and back
(`cmd thermalservice override-status 3`, reported as `Serious`) reached the thermal listener; `am send-trim-memory ... RUNNING_CRITICAL` reached
the memory listener. The emulator has ADPF: a performance session opened, took 30 work reports, a new target and closed;
`setGameState` was accepted (with `android:appCategory="game"`; without it Android ignores it).

### Never tried

- Whether ADPF hints really change CPU speed: the Pixel 9 accepted the session and the reports, but nobody measured
  clocks or power.
- A real Android Battery Saver switched by a person, and the game modes a real phone offers (the Pixel answered Standard;
  the emulator's list was set up with `device_config put game_overlay`). No live changes were made on the real phones.
- Calls for two different headroom forecasts within a second (Android answers only about once a second: the second
  forecast gets -1). A real headroom value was read on the Pixel 9 (0.56).
- Tablets, and Android phones other than the Pixel 9.
- Low Power Mode switched on a real Mac or iPhone during a run (the snapshot was only seen "off"; the change path is the
  same one 1.0.0 used).
- Windows Energy Saver switched on during a run; a physical Linux PC, Steam Deck or ARM board.

Linux notes: the system state is read at most once a second (battery), twice a second (thermal) or five times a second
(memory), so calling it every frame is cheap. The window size of the safe area comes from the X server; without one the
safe area is "unknown". Not tested on a physical Linux PC, Steam Deck or ARM board: thermal zones, platform profile, battery
drain and memory pressure were checked with substitute /sys and /proc files.

Browser notes: Chrome on a desktop without a battery reports "charging, 100 %", which reads as `Full` with
`has_battery` false; a laptop plugged in at 100 % looks the same. `navigator.deviceMemory` is rounded, and some
browsers cap it at 8 GB (headless Edge 158 reported 32 GB).

## Support

GMDeviceInfo is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMDeviceInfo: free to use, also in games you sell. Your game's credits must say "Uses GMDeviceInfo by Kaguva Games". See [LICENSE](LICENSE).
