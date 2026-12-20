#!/bin/bash
# Runs GMDeviceInfo on the Mac mini's Android emulator (never a real phone). Holds the emulator lock the whole time.
#     bash tools/mac/di_android_emu.sh <autotest apk> [demo apk]
# 1. The Autotest APK: waits for its "RESULT:" line and prints the self-test log.
# 2. The normal demo APK (optional): while the dashboard runs, changes the real system state with adb (battery saver,
#    game mode, thermal status, battery level, a memory trim) and prints the events the demo's listeners received.
# Everything it changes is put back at the end. Output: ~/emu/gmdeviceinfo/
set -u
export JAVA_HOME=~/tools/jdk17/Contents/Home ANDROID_HOME=~/Library/Android/sdk
B=$ANDROID_HOME/build-tools/35.0.0; A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"
PKG=com.kaguva.gmdeviceinfo; O=~/emu/gmdeviceinfo; rm -rf $O; mkdir -p $O
L=~/emu/.lock; mkdir -p ~/emu
for i in $(seq 1 240); do mkdir $L 2>/dev/null && break; P0=$(cat $L/pid 2>/dev/null); [ -n "$P0" ] && ! kill -0 $P0 2>/dev/null && rm -rf $L; sleep 5; done
[ -d $L ] && [ ! -f $L/pid ] && echo $$ > $L/pid; [ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
restore() {
    $A shell settings put global low_power 0 >/dev/null 2>&1; $A shell cmd power set-mode 0 >/dev/null 2>&1
    $A shell cmd thermalservice reset >/dev/null 2>&1; $A shell dumpsys battery reset >/dev/null 2>&1; $A shell device_config delete game_overlay $PKG >/dev/null 2>&1
    $A shell am force-stop $PKG >/dev/null 2>&1; $A uninstall $PKG >/dev/null 2>&1
    $A emu kill >/dev/null 2>&1; rm -rf $L
}
trap restore EXIT
bash ~/tools/emu_start.sh </dev/null > $O/emu_start.out 2>&1 || { cat $O/emu_start.out; echo "emulator did not start"; exit 7; }
ACT() { $B/aapt2 dump badging "$1" 2>/dev/null | sed -n "s/^launchable-activity: name='\([^']*\)'.*/\1/p" | head -1; }
yoyo() { grep -a "yoyo" "$1" | sed 's/^[0-9-]* [0-9:.]* *[0-9]* *[0-9]* [A-Z] //'; }

echo "== 1. self-test ($(basename "$1"))"
$A uninstall $PKG >/dev/null 2>&1; $A install -r -g "$1" 2>&1 | tail -1
$A logcat -c; $A shell am start -W -n "$PKG/$(ACT "$1")" 2>&1 | grep -E 'Status|Error'
E=$(( $(date +%s) + 240 ))
while [ $(date +%s) -lt $E ]; do sleep 3; $A logcat -d > $O/autotest_logcat.txt 2>/dev/null
    grep -q "autotest\] RESULT:" $O/autotest_logcat.txt && break
    $A shell pidof $PKG >/dev/null || { echo "app gone"; break; }; done
sleep 2; $A logcat -d > $O/autotest_logcat.txt
$A exec-out screencap -p > $O/autotest_shot.png
grep -aE 'FATAL|AndroidRuntime|UnsatisfiedLink|dlopen failed' $O/autotest_logcat.txt | head -8
yoyo $O/autotest_logcat.txt | grep -a "GMDeviceInfo autotest\]" | grep -av "\] PASS " > $O/autotest.txt; cat $O/autotest.txt
$A shell am force-stop $PKG; $A uninstall $PKG >/dev/null

[ -n "${2:-}" ] || exit 0
echo "== 2. live changes on the dashboard ($(basename "$2"))"
$A install -r -g "$2" 2>&1 | tail -1
# a game modes list for the test app (Android offers Performance / Battery only when the device or the game declares them)
$A shell device_config put game_overlay $PKG "mode=2,downscaleFactor=1.0:mode=3,downscaleFactor=1.0" >/dev/null 2>&1
echo "game modes: $($A shell cmd game list-modes $PKG 2>&1 | tr '\n' ' ')"
$A logcat -c; $A shell am start -W -n "$PKG/$(ACT "$2")" 2>&1 | grep -E 'Status|Error'
sleep 12
step() { echo "-- $1"; shift; "$@" 2>&1 | head -3; sleep 6; }
# not 15 %: the emulator's SystemUI crashes on its low-battery warning (missing com.google.android.flipendo) and takes the game down
step "unplug, battery 50 %" $A shell dumpsys battery unplug
$A shell dumpsys battery set level 50; sleep 4
step "battery saver on" $A shell cmd power set-mode 1
echo "   PowerManager says: $($A shell dumpsys power | grep -m1 -iE 'mLowPowerModeEnabled|batterySaver' | tr -d '\r')"
$A exec-out screencap -p > $O/live_saver_on.png
step "battery saver off" $A shell cmd power set-mode 0
step "game mode performance" $A shell cmd game mode performance $PKG
step "game mode battery" $A shell cmd game mode battery $PKG
$A exec-out screencap -p > $O/live_game_mode.png
step "game mode standard" $A shell cmd game mode standard $PKG
step "thermal status 3 (severe)" $A shell cmd thermalservice override-status 3
$A exec-out screencap -p > $O/live_thermal.png
step "thermal reset" $A shell cmd thermalservice reset
step "memory trim RUNNING_CRITICAL" $A shell am send-trim-memory $PKG RUNNING_CRITICAL
step "battery reset" $A shell dumpsys battery reset
$A logcat -d > $O/live_logcat.txt
yoyo $O/live_logcat.txt | grep -a "GMDeviceInfo demo\] event" | sed 's/.*demo\] event //' > $O/live_events.txt
echo "== events the demo received"; cat $O/live_events.txt
echo "output: $O"
