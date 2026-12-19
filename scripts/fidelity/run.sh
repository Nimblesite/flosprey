#!/usr/bin/env bash
# [FLUTTER-RENDERER-FIDELITY] Draws every fixture of fixtures.txt twice, with stock Flutter and with the Osprey port
# on FerroUI's ProGPU renderer, and scores the second against the first. Frames, difference images and scores land in
# target/fidelity. Fails when a fixture has fewer than LEAST of its pixels within TOLERANCE (CIEDE2000).
# Modes: (default) both reference + Osprey; --reference-only draws stock Flutter PNGs and copies its material_fonts;
# --osprey-only compiles and renders Osprey on ProGPU and scores against existing target/fidelity/*.flutter.png.
set -euo pipefail
cd "$(dirname "$0")/../.."
here=$PWD
out=$here/target/fidelity
mode=${1:-all}
# The device pixel ratio of flutter_tester's own view: the engine sizes shadows by it whatever a test asks for,
# so only at this ratio is the reference what a device draws.
ratio=3
tolerance=${FIDELITY_TOLERANCE:-2}
least=${FIDELITY_LEAST:-0.995}
# Half a logical pixel, in device pixels: how far a glyph's ink may sit from the reference's.
slack=1.5
flutter=${FLUTTER:-flutter}
case "$(uname -s)-$(uname -m)" in
    Darwin-*) default_target=macos ;;
    Linux-aarch64|Linux-arm64) default_target=linux-arm64 ;;
    Linux-*) default_target=linux-x64 ;;
    *) default_target=native ;;
esac
target=${OSPREY_TARGET:-$default_target}
mkdir -p "$out"

fonts=${FIDELITY_FONTS:-}
if [ -z "$fonts" ]; then
    fonts=$("$flutter" --version --machine | python3 -c 'import json, sys; print(json.load(sys.stdin)["flutterRoot"])')/bin/cache/artifacts/material_fonts
fi

if [ "$mode" = all ] || [ "$mode" = --reference-only ]; then
    echo "==> Stock Flutter draws the reference frames"
    rm -rf "$out/reference/lib" "$out/reference/test"
    mkdir -p "$out/reference/lib"
    cp -R scripts/fidelity/reference/. "$out/reference/"
    cp scripts/fidelity/frame/fixtures/*.dart "$out/reference/lib/"
    (cd "$out/reference" && FIDELITY_RATIO=$ratio FIDELITY_FONTS=$fonts FIDELITY_FRAMES=$out \
        FIDELITY_FIXTURES=$here/scripts/fidelity/fixtures.txt "$flutter" test)
    if [ "$mode" = --reference-only ]; then
        rm -rf "$out/fonts"
        cp -R "$fonts" "$out/fonts"
        exit 0
    fi
fi

echo "==> Osprey compiles the same fixtures; FerroUI's ProGPU draws them"
scripts/ferroui.sh >/dev/null
ar_bin=${OSPREY_AR:-$(command -v llvm-ar || command -v ar)}
OSPREY_AR="$ar_bin" "${OSPREY_BIN:-$(scripts/osprey-compiler.sh)}" build scripts/fidelity/frame --target="$target" --memory=arc -o "$out/frame.a"
# From the crate's folder: its .cargo/config.toml puts the build in target/ferroui-host.
(cd src/toolchain/hosts/ferroui && OSPREY_FLUTTER_FRAME=$out/frame.a cargo build --release --bins 2> "$out/host-build.log") ||
    { cat "$out/host-build.log"; exit 1; }
host=$here/target/ferroui-host/release

failed=0
while read -r name width height; do
    "$host/frame" "$name" "$width" "$height" "$ratio" "$fonts" "$out/$name.osprey.png" >/dev/null &&
        "$host/compare" "$out/$name.flutter.png" "$out/$name.osprey.png" "$out/$name.difference.png" "$tolerance" "$least" "$slack" ||
        failed=1
done < scripts/fidelity/fixtures.txt
exit "$failed"
