# GMDeviceInfo

Battery, thermal state, memory and memory warnings, safe areas and general device facts for GameMaker, on Windows,
macOS, Linux, Android, iOS and HTML5. Version 1.0.0. Built with extgen (GMIDL spec + hand-written platform code).

Use it to react when a phone gets hot (lower the frame rate or effects), when the battery is low or Low Power Mode is on,
when the system warns about memory (free caches), and to keep UI out of notches and rounded corners.

- Every value has an "unknown" answer: numbers are `-1`, enums have an `Unknown` member, each struct has `supported`.
  Nothing throws or blocks.
- Changes arrive through callbacks (extgen `func` callbacks, delivered on the game thread at the start of a frame).
  Nothing to poll.
- `device_info_simulate_*` fire the same callbacks with made-up values on every platform, so low-battery, overheating
  and low-memory code can be tested on a desktop.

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
| `device_info_battery_level()`, `_battery_state()`, `_low_power_mode()`, `_thermal_state()`, `_memory_pressure()`, `_memory_available()` | the same values without the struct |
| `device_info_battery_listen(callback)` / `_unlisten()` | callback(`DeviceBatteryInfo`) right away, then on a change of state / source / low power mode or a level move of 1 % |
| `device_info_thermal_listen(callback)` / `_unlisten()` | callback(`DeviceThermalInfo`) right away, then when the state changes (or Android's headroom moves by 0.1) |
| `device_info_memory_listen(callback)` / `_unlisten()` | callback(`DeviceMemoryEvent`) on every system memory warning, or when the pressure level changes |
| `device_info_set_poll_interval(seconds)` | how often desktops read the state for the listeners (0.25..60, default 2) |
| `device_info_simulate_battery(level, state, low_power)`, `_simulate_thermal(state)`, `_simulate_memory_warning(pressure)`, `_simulate_clear()` | testing |
| `device_info_get_version()` | `"GMDeviceInfo 1.0.0 (<platform>)"` |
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

GameMaker already has `display_get_frequency()` (refresh rate), so it is not repeated here.

## What each platform gives

| | Battery | Low power mode | Thermal | Memory warnings | Safe area |
|---|---|---|---|---|---|
| Windows | GetSystemPowerStatus | Energy / Battery Saver | unknown | LowMemoryResourceNotification, memory load >= 90 % | window client area (no insets) |
| macOS | IOKit power sources | Low Power Mode (12+) | ProcessInfo.thermalState | dispatch memorypressure source | notch inset in fullscreen |
| Linux | /sys/class/power_supply | platform_profile low-power | thermal zones vs trip points | PSI, /proc/meminfo | window size (no insets) |
| Android | ACTION_BATTERY_CHANGED | Battery Saver | thermal status listener + headroom (11+) | onTrimMemory, onLowMemory | system bars + display cutout |
| iOS | UIDevice battery monitoring | Low Power Mode | ProcessInfo.thermalState | didReceiveMemoryWarning, memorypressure source | window safeAreaInsets |
| HTML5 | Battery Status API (Chromium) | unknown | Compute Pressure API "cpu" (Chromium 125+) | none (simulated only) | CSS env(safe-area-inset-*) |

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
| Windows | CMake preset (VS 2022), `/W4` clean | `tools/windows/di_build.ps1` + `di_run.ps1` on the Windows PC (autotest via `GMDI_AUTOTEST=1`) |
| macOS | CMake preset, universal dylib | `bash tools/mac/di_run_mac.sh <work dir>` on the Mac mini |
| iOS | preset `ios-xcframework-release`, target `package_ios_xcframework` (on the Mac) | |
| Android | `tools/build_android.ps1` (Igor + Gradle, debug key) | install the APK on an emulator |
| Linux | `bash tools/linux/di_build.sh` on the Ubuntu VM (22.04 area, clang; needs glibc 2.34) | run the demo with `GMDI_AUTOTEST=1`; `tools/linux/di_fake_hw.sh all` repeats it on made-up hardware |
| HTML5 | Igor `HTML5 zip` | headless Edge with `index.html?autotest=1` |

The autotest (`scr_di_tests`) checks every function, invalid arguments, each listener (immediate delivery, simulated
changes, replace, unlisten, clear) and shutdown / restart, writes `gmdi_autotest_log.txt` and a dashboard screenshot to
the save folder, prints a `RESULT` line and ends the game.

## Status (2026-12-09)

| Platform | Builds | Autotest |
|---|---|---|
| Windows | yes (DLL, /W4 clean) | **88/88 pass** on the Windows PC (Lenovo laptop, dead battery: 0 %, NotCharging, Mains) |
| macOS | yes (universal dylib) | **88/88 pass** on the Mac mini (M1, no battery, thermal Nominal) |
| HTML5 | yes | **74/74 pass** in headless Edge (Battery API, no Compute Pressure in headless; callbacks verified) |
| iOS | yes (xcframework) | not run: the Mac's only simulator runtime (iOS 27) refuses GameMaker 2024.14 games |
| Android | yes (APK, arm64 + x86_64, debug key) | **83/83 pass** on the Android 15 emulator (2026-12-11); never run on a phone |
| Linux (2026-12-12) | yes (.so, no warnings) | **83/83 pass** on the Ubuntu 24.04 VM, and 83/83 in each of 6 made-up hardware cases (no battery, no /sys/class, hot laptop on battery, USB-C charging, low memory, memory stalls) |

Android emulator checks to run when one exists: `adb shell dumpsys battery set level 15` / `unplug` / `reset`,
`adb shell am send-trim-memory com.kaguva.gmdeviceinfo RUNNING_CRITICAL`,
`adb shell cmd thermalservice override-status 3` / `reset`, and `adb shell settings put global low_power 1`.

Linux notes: the system state is read at most once a second (battery), twice a second (thermal) or five times a second
(memory), so calling it every frame is cheap. The window size of the safe area comes from the X server; without one the
safe area is "unknown". Not tested on a physical Linux PC, Steam Deck or ARM board: thermal zones, platform profile, battery
drain and memory pressure were checked with substitute /sys and /proc files.

Browser notes: Chrome on a desktop without a battery reports "charging, 100 %", which reads as `Full` with
`has_battery` false; a laptop plugged in at 100 % looks the same. `navigator.deviceMemory` is rounded, and some
browsers cap it at 8 GB (headless Edge 158 reported 32 GB).

## Licence

GMDeviceInfo: free to use, also in games you sell. Your game's credits must say "Uses GMDeviceInfo by Kaguva Games". See [LICENSE](LICENSE).
