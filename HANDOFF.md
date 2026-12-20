# GMDeviceInfo handoff

What someone picking this up needs to know. For the API see [GUIDE.md](GUIDE.md), for results [README.md](README.md).

## Layout

- `source/GMDeviceInfo_gml/`: the demo project (dashboard, simulate buttons, self-test). Build configuration
  `Autotest` runs the self-test when the game opens (for Android and iOS, which have no environment variables).
- `extensions/GMDeviceInfo/source/spec.gmidl`: the API. `src/` is ours: `native/di_core.cpp` (shared core: listeners,
  monitor thread, change detection, simulation, power info) with `di_windows.cpp`, `di_macos.mm`, `di_linux.cpp`;
  `ios/di_ios.mm` + `ios/GMDeviceInfo_ios.mm` (the iOS library compiles the same core).
- `extensions/GMDeviceInfo/AndroidSource/Java/GMDeviceInfo.java`: Android (battery, thermal, headroom, memory, safe
  area, game mode, game state, ADPF performance hints).
- `extensions/GMDeviceInfo/GMDeviceInfo.js`: HTML5, hand written, speaks the extgen wire format. Struct codec ids are
  the order of the structs in spec.gmidl (DevicePowerInfo = 6): adding a struct in the middle shifts them.

## Regenerating

1. Edit `spec.gmidl` (and `src/`).
2. Run extgen on a copy (the Mac has it: `~/tools/extgen/extgen --config ./config.json` in the copy's
   `extensions/GMDeviceInfo/source`), copy back what changed. Do not take its
   `cmake/apple_mobile/extgen_xcframework_package.cmake`: ours sets the iOS minimum to 15.0.
3. `python tools/patch_after_extgen.py` (always): the .yy HTML5 proxy and version, and three HTML5 fixes in the
   generated GML (dispatcher wrapper, web callback handles, buffer used size).
4. Add the new functions to `di_core.cpp`/`di_core.h`, `GMDeviceInfo_native.cpp`, `ios/GMDeviceInfo_ios.mm`,
   `GMDeviceInfo.java` and `GMDeviceInfo.js`.

## Testing

- Windows: `tools/windows/di_build.ps1` then `di_task.ps1` on the Windows PC (runs the game in the desktop session).
- macOS: `bash tools/mac/di_run_mac.sh <work dir>` on the Mac.
- Linux: `bash tools/linux/di_build.sh` on the Ubuntu VM, then the demo with `GMDI_AUTOTEST=1`;
  `tools/linux/di_fake_hw.sh all` repeats it with made-up /sys and /proc files.
- Android: `tools/build_android.ps1 -Config Autotest`, then the emulator (`emu_run.sh` on the Mac). Real changes:
  `adb shell settings put global low_power 1`, `adb shell cmd game mode performance com.kaguva.gmdeviceinfo`,
  `adb shell cmd thermalservice override-status 3`, `adb shell dumpsys battery set level 15`.
- HTML5: Igor `HTML5 zip`, then `index.html?autotest=1` in headless Edge.

## Traps found

- `power` is a GameMaker built-in function: a demo variable named `power` does not compile (`power_info` now).
- Android: a listener registered while the system's first broadcast arrives was told twice (the broadcast saw "no last
  state" and sent too). Non-forced deliveries now never send before the listen call's own first one (Java, C++ core, JS).
- Android: each reading asks the system over Binder several times (0.6 to 2.5 ms on the emulator); battery and thermal
  readings are kept 250 ms, memory 200 ms, and dropped when the receiver or the thermal listener hears a change.
- Android: `GameManager` ignores apps that are not games: `android:isGame="true"` (GameMaker's "Is a game") is not enough
  on Android 15, the app needs `android:appCategory="game"` (Android option "Inject to application tag").
- Android: `getThermalHeadroom` answers NaN when called again within about a second, whatever the forecast.
- The emulator's SystemUI crashes on its low-battery warning (`dumpsys battery set level 15`) and takes the game down:
  the emulator script uses 50 %.
- Android emulator runs: `~/tools/emu_run.sh` stops at the first log line like `autotest] PASS ... <digit>`; use
  `tools/mac/di_android_emu.sh`, which waits for `RESULT:`.

## Open points

- 1.1.0 never ran on a real phone (Android or iPhone), a physical Linux PC or a Steam Deck. 1.0.0 passed on an iPhone 13.
- ADPF worked on the emulator (session, reports, new target, close), but nobody measured whether it changes CPU speed
  on real hardware.
