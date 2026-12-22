#!/bin/bash
# Builds libGMWebRTC.so for Android (arm64-v8a, armeabi-v7a, x86_64) on the Mac with the NDK (r27 or newer) in
# $ANDROID_NDK_HOME, into extensions/GMWebRTC/AndroidSource/libs/<abi>/. Usage: ANDROID_NDK_HOME=<ndk> bash tools/mac/wr_android_mac.sh
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export PATH="$HOME/tools/bin:$PATH"
cd "$ROOT/source/GMWebRTC_gml/extensions/GMWebRTC/source" || exit 1
for abi in arm64-v8a armeabi-v7a x86_64; do
    echo "== $abi"
    rm -rf "out/build/android-$abi-release"
    cmake --preset "android-$abi-release" > /tmp/gmwebrtc_android_$abi.log 2>&1 || { tail -20 /tmp/gmwebrtc_android_$abi.log; exit 1; }
    cmake --build --preset "android-$abi-release" >> /tmp/gmwebrtc_android_$abi.log 2>&1 || { grep -E "error" /tmp/gmwebrtc_android_$abi.log | head -20; exit 1; }
    grep -E "warning:" /tmp/gmwebrtc_android_$abi.log | sort -u | head -5
done
ls -l ../AndroidSource/libs/*/libGMWebRTC.so
