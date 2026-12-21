#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Shared by the FerroUI launchers (scripts/desktop/flosprey-macos.sh,
# scripts/mobile/flosprey-ios.sh): builds the example app at FLOSPREY_APP, whose manifest's entry is the shared
# FerroUI host, into <out dir>/app.a for one target, and prints the folder it serves fonts and assets from (empty when
# there are no Material fonts).
#
#   scripts/flosprey-ferroui-app.sh <osprey target> <out dir>
set -euo pipefail

target=$1 out=$2
repo=$(cd "$(dirname "$0")/.." && pwd)
app=${FLOSPREY_APP:-src/osprey/examples/flosprey_counter}
case "$app" in /*) ;; *) app="$repo/$app" ;; esac

mkdir -p "$out"
"${OSPREY_BIN:-$("$repo/scripts/osprey-compiler.sh")}" build "$app" \
    --target="$target" --memory=arc --quiet --no-warnings -o "$out/app.a" >&2

if [ -n "${OSPREY_FLUTTER_FONTS:-}" ]; then
    material=$OSPREY_FLUTTER_FONTS
elif command -v "${FLUTTER:-flutter}" >/dev/null 2>&1; then
    flutter=$(command -v "${FLUTTER:-flutter}")
    material="$(cd "$(dirname "$(readlink -f "$flutter")")/.." && pwd)/bin/cache/artifacts/material_fonts"
else
    exit 0
fi
# An app with an asset bundle (`assets/`, its fonts named by assets/FontManifest.json) is served from one folder:
# the Material fonts with the bundle beside them, as Flutter's asset keys name its files.
[ -d "$app/assets" ] || { echo "$material"; exit 0; }
rm -rf "$out/fonts" && mkdir -p "$out/fonts"
cp "$material"/* "$out/fonts/"
cp -R "$app/assets" "$out/fonts/assets"
if [ -f "$app/NOTICE.md" ]; then
    cp "$app/NOTICE.md" "$out/fonts/assets/NOTICE.md"
fi
echo "$out/fonts"
