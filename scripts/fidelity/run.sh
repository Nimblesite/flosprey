#!/usr/bin/env bash
# [FLUTTER-RENDERER-FIDELITY] Draws every fixture of fixtures.txt twice, with stock Flutter and with the Osprey port
# on FerroUI's ProGPU renderer, and scores the second against the first. Frames, difference images and scores land in
# target/fidelity. Fails when a fixture has fewer than LEAST of its pixels within TOLERANCE (CIEDE2000).
set -euo pipefail
cd "$(dirname "$0")/../.."
here=$PWD
out=$here/target/fidelity
ratio=${FIDELITY_RATIO:-2}
tolerance=${FIDELITY_TOLERANCE:-2}
least=${FIDELITY_LEAST:-0.995}
flutter=${FLUTTER:-flutter}
mkdir -p "$out"

echo "==> Stock Flutter draws the reference frames"
fonts=$("$flutter" --version --machine | python3 -c 'import json, sys; print(json.load(sys.stdin)["flutterRoot"])')/bin/cache/artifacts/material_fonts
rm -rf "$out/reference/lib" "$out/reference/test"
mkdir -p "$out/reference/lib"
cp -R scripts/fidelity/reference/. "$out/reference/"
cp scripts/fidelity/fixtures/*.dart "$out/reference/lib/"
(cd "$out/reference" && FIDELITY_RATIO=$ratio FIDELITY_FONTS=$fonts FIDELITY_FRAMES=$out \
    FIDELITY_FIXTURES=$here/scripts/fidelity/fixtures.txt "$flutter" test)

echo "==> Osprey compiles the same fixtures; FerroUI's ProGPU draws them"
scripts/ferroui.sh >/dev/null
"${OSPREY_BIN:-$(scripts/osprey-compiler.sh)}" build scripts/fidelity/frame --target=macos --memory=arc -o "$out/frame.a"
OSPREY_FLUTTER_FRAME=$out/frame.a \
    cargo build --release --bins --manifest-path src/toolchain/hosts/ferroui/Cargo.toml 2> "$out/host-build.log" ||
    { cat "$out/host-build.log"; exit 1; }
host=$here/target/ferroui-host/release

failed=0
while read -r name width height; do
    "$host/frame" "$name" "$width" "$height" "$ratio" "$fonts" "$out/$name.osprey.png" >/dev/null &&
        "$host/compare" "$out/$name.flutter.png" "$out/$name.osprey.png" "$out/$name.difference.png" "$tolerance" "$least" ||
        failed=1
done < scripts/fidelity/fixtures.txt
exit "$failed"
