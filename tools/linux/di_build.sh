#!/bin/bash
# Builds libGMDeviceInfo.so in the Ubuntu 22.04 area of the build VM: bash tools/linux/di_build.sh
cd "$(dirname "$0")/../../source/GMDeviceInfo_gml/extensions/GMDeviceInfo/source" || exit 1
rm -rf out
jammy cmake --preset linux-clang-x64-release </dev/null 2>&1 | tail -4
jammy cmake --build --preset linux-clang-x64-release -j2 </dev/null 2>&1 | grep -E "warning|error|FAILED|Linking|ninja:" | head -40
ls -la ../libGMDeviceInfo.so && ldd ../libGMDeviceInfo.so
objdump -T ../libGMDeviceInfo.so | grep -oE "GLIBC_[0-9.]+|GLIBCXX_[0-9.]+" | sort -Vu | tail -3
nm -D --defined-only ../libGMDeviceInfo.so | grep -c __EXT_NATIVE__
