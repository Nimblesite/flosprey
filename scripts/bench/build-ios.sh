#!/usr/bin/env bash
# [FLUTTER-BENCH] Builds the Osprey side of scripts/bench/bench.py for an iPhone and installs it there: each app's port
# in the iOS host (scripts/mobile/flosprey-ios.sh), signed with IOS_IDENTITY and the development profile IOS_PROFILE,
# on the device IOS_DEVICE. The stock SDK side is scripts/stock-flutter/bench-ios.sh, which this never runs.
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${IOS_DEVICE:?the iPhone udid}" "${IOS_IDENTITY:?a signing identity SHA-1}" "${IOS_PROFILE:?a development profile}"
OSPREY_FLUTTER_FONTS=$(cat target/bench/fonts.txt) || { echo "make _stock-flutter-bench first: it records the fonts"; exit 1; }
export OSPREY_FLUTTER_FONTS
for app in ${BENCH_APPS:-demo cards buttons wonderous}; do
    echo "==> $app: the Osprey port in the iOS host"
    path=scripts/fidelity/live/$app
    [ "$app" = wonderous ] && path=src/osprey/examples/flosprey_wonderous
    FLOSPREY_APP=$path BUILD_ONLY=1 bash scripts/mobile/flosprey-ios.sh
    name=$(basename "$path")
    xcrun devicectl device install app --device "$IOS_DEVICE" "target/ios-device/$name/$name.app" >/dev/null
done
