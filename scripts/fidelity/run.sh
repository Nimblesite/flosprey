#!/usr/bin/env bash
# [FLUTTER-RENDERER-FIDELITY] Osprey compiles every fixture of fixtures.txt and draws it headless through FerroUI's C ABI
# (Skia on the CPU), and each frame is scored against stock Flutter's reference frame by the Osprey comparer. Frames,
# difference images and scores land in target/fidelity. Fails when a fixture has fewer than LEAST of its pixels within
# TOLERANCE (CIEDE2000) or a glyph's ink is more than half a logical pixel from the reference's.
# Runs no stock Flutter: the reference frames and fonts come from `make _stock-flutter-fidelity` (quarantined in
# scripts/stock-flutter/) or CI's reference artifact. macOS only: the fonts are served through CoreText.
# A fixture listed in scripts/fidelity/known-failures.txt must fail, with its issue; once it passes, this fails.
set -euo pipefail
cd "$(dirname "$0")/../.."
here=$PWD
out=$here/target/fidelity
# The device pixel ratio of flutter_tester's own view: the engine sizes shadows by it whatever a test asks for,
# so only at this ratio is the reference what a device draws.
ratio=3
tolerance=${FIDELITY_TOLERANCE:-2}
least=${FIDELITY_LEAST:-0.995}
# Half a logical pixel, in device pixels: how far a glyph's ink may sit from the reference's.
slack=1.5
fonts=${FIDELITY_FONTS:-$out/fonts}
[ -d "$fonts" ] || { echo "No reference frames or fonts in $out: run make _stock-flutter-fidelity first" >&2; exit 1; }

echo "==> Osprey compiles the fixtures and the comparer over FerroUI's C ABI"
prefix=$(scripts/fetch-ferroui-capi.sh)
apple=$(scripts/apple-libs.sh)
LIBRARY_PATH="$prefix/lib:$apple" "${OSPREY_BIN:-$(scripts/osprey-compiler.sh)}" build scripts/fidelity/frame --memory=arc --quiet --no-warnings -o "$out/frame"
compare=$(FERROUI_CAPI_PREFIX=$prefix scripts/fidelity/compare/build.sh "$out/compare")

# A fixture's verdict against scripts/fidelity/known-failures.txt: a listed fixture must fail, any other must pass.
known=$(sed -e 's/#.*//' scripts/fidelity/known-failures.txt | awk 'NF {print $1}')
judge() {
    local name=$1 passed=$2
    if grep -qx "$name" <<< "$known"; then
        [ "$passed" = 0 ] && { echo "FIXED $name: delete its line from scripts/fidelity/known-failures.txt" >&2; return 1; }
        echo "KNOWN $name: $(grep "^$name " scripts/fidelity/known-failures.txt | sed 's/^[^#]*# *//')"
        return 0
    fi
    return "$passed"
}

failed=0
while read -r name width height; do
    passed=0
    DYLD_LIBRARY_PATH="$prefix/lib" "$out/frame" "$name" "$width" "$height" "$ratio" "$fonts" "$out/$name.osprey.png" >/dev/null &&
        "$compare" "$out/$name.flutter.png" "$out/$name.osprey.png" "$out/$name.difference.png" "$tolerance" "$least" "$slack" ||
        passed=1
    judge "$name" "$passed" || failed=1
done < scripts/fidelity/fixtures.txt
exit "$failed"
