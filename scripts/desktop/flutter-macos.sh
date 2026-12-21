#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Builds a Dart-flavor Flutter example app for macOS, links it with the native host
# (src/osprey/hosts/ferroui/native, scripts/ferroui-native-host.sh) and FerroUI's C ABI library, and launches the window.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
name=$(basename "${OSPREY_FLUTTER_APP:-flutter_counter}")
title=${OSPREY_MACOS_TITLE:-"${name#flutter_} (FerroUI)"}
out="$repo/target/macos/$name"
fonts=$("$repo/scripts/flutter-ferroui-app.sh" macos "$out")
"$repo/scripts/ferroui-native-host.sh" macos "$out" "$name"
# BUILD_ONLY=1 builds the app and its host without launching (scripts/bench/run.py).
[ "${BUILD_ONLY:-0}" = "1" ] && exit 0
[ -n "$fonts" ] || { echo "no Material fonts: set OSPREY_FLUTTER_FONTS or put flutter on PATH" >&2; exit 1; }

exec "$out/$name" --title "$title" --fonts "$fonts" "$@"
