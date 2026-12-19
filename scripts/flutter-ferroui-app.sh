#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Shared by the FerroUI ProGPU launchers (scripts/desktop/flutter-macos.sh,
# scripts/mobile/flutter-ios.sh): builds the example app at OSPREY_FLUTTER_APP, whose manifest's entry is the shared
# FerroUI host, into <out dir>/app.a for one target, and prints the folder of the Material fonts (empty when none).
#
#   scripts/flutter-ferroui-app.sh <osprey target> <out dir>
set -euo pipefail

target=$1 out=$2
repo=$(cd "$(dirname "$0")/.." && pwd)
app=${OSPREY_FLUTTER_APP:-src/osprey/examples/flutter_counter}
case "$app" in /*) ;; *) app="$repo/$app" ;; esac

mkdir -p "$out"
"$repo/scripts/ferroui.sh" >/dev/null
"${OSPREY_BIN:-$("$repo/scripts/osprey-compiler.sh")}" build "$app" \
    --target="$target" --memory=arc --quiet --no-warnings -o "$out/app.a" >&2

if [ -n "${OSPREY_FLUTTER_FONTS:-}" ]; then
    echo "$OSPREY_FLUTTER_FONTS"
elif command -v "${FLUTTER:-flutter}" >/dev/null 2>&1; then
    "${FLUTTER:-flutter}" --version --machine |
        python3 -c 'import json, sys; print(json.load(sys.stdin)["flutterRoot"] + "/bin/cache/artifacts/material_fonts")'
fi
