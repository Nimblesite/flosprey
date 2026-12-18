#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Builds a Dart-flavor Flutter example app for macOS, links it into the pure-Rust
# FerroUI ProGPU host (`src/toolchain/hosts/ferroui`, Metal via wgpu 31, zero Skia), and launches the window.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
name=$(basename "${OSPREY_FLUTTER_APP:-flutter_counter}")
title=${OSPREY_MACOS_TITLE:-"$name (FerroUI ProGPU)"}
out="$repo/target/macos/$name"
fonts=$("$repo/scripts/flutter-ferroui-app.sh" macos "$out")
[ "${BUILD_ONLY:-0}" = "1" ] && exit 0

(cd "$repo/src/toolchain/hosts/ferroui" &&
    OSPREY_FLUTTER_APP="$out/app.a" cargo build --release --features macos-window --bin desktop)

exec "$repo/target/ferroui-host/release/desktop" \
    --title "$title" \
    ${fonts:+--fonts "$fonts"} \
    "$@"
