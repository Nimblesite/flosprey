#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Builds a Dart-flavor Flutter example app for the iOS simulator, links it into the pure-Rust
# FerroUI ProGPU host's `ios` bin (`src/toolchain/hosts/ferroui`, FerroUI.iOS + Metal via wgpu, zero Skia), bundles it
# with the Material fonts, then installs and launches it on a booted iPhone simulator.
# OSPREY_IOS_SMOKE_TAPS=<n> taps the FAB n times and prints each frame's texts from the app's console.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
host="$repo/src/toolchain/hosts/ferroui"
name=$(basename "${OSPREY_FLUTTER_APP:-flutter_counter}")
title=${OSPREY_IOS_TITLE:-"Flutter ${name#flutter_}"}
bundle_id="org.ospreylang.flutter${name#flutter_}"
triple=aarch64-apple-ios-sim
out="$repo/target/ios/$name"
fonts=$("$repo/scripts/flutter-ferroui-app.sh" ios-sim "$out")
[ "${BUILD_ONLY:-0}" = "1" ] && exit 0
[ -n "$fonts" ] || { echo "no Material fonts: set OSPREY_FLUTTER_FONTS or put flutter on PATH" >&2; exit 1; }

export CARGO_TARGET_DIR="$repo/target/ferroui-host"
(cd "$host" && OSPREY_FLUTTER_APP="$out/app.a" SDKROOT="$(xcrun --sdk iphonesimulator --show-sdk-path)" \
    cargo build --release --target "$triple" --features ios-view --bin ios)
bundle=$(FERROUI_IOS_WORKSPACE="$host" "$repo/target/ferroui/scripts/ios/bundle.sh" --no-build \
    --package osprey-flutter-ferroui --bin ios --target "$triple" --profile release \
    --name "$title" --bundle-id "$bundle_id" --out "$out" | tail -n 1)
cp "$fonts"/Roboto-*.ttf "$fonts"/MaterialIcons-Regular.otf "$bundle/"
codesign --force --sign - --timestamp=none "$bundle" >&2

device=$("$repo/scripts/mobile/ios-simulator.sh" --app)
xcrun simctl install "$device" "$bundle"
taps=${OSPREY_IOS_SMOKE_TAPS:-}
if [ -z "$taps" ]; then
    exec xcrun simctl launch --terminate-running-process "$device" "$bundle_id" "$@"
fi
# The app reports a step every 0.7 s after 1.5 s and keeps running; the console closes after the last.
SIMCTL_CHILD_OSPREY_IOS_SMOKE_TAPS="$taps" \
    timeout "$((3 + taps))" xcrun simctl launch --console-pty --terminate-running-process "$device" "$bundle_id" "$@" ||
    [ $? -eq 124 ]
