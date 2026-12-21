#!/usr/bin/env bash
# [FLUTTER-WASM-HOST] Builds the publishable static website (src/website + Wonderous WASM + artwork) into target/website.
# Never tracks .wasm in git ([REPO-NO-ARTIFACTS]) and never publishes internal docs (system.html / design-system.html).
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
out=${1:-"$repo/target/website"}
compiler=${OSPREY_BIN:-$("$repo/scripts/osprey-compiler.sh")}

rm -rf "$out"
mkdir -p "$out/wasm" "$out/assets"

cp -R "$repo/src/website/." "$out/"
cp -R "$repo/src/osprey/examples/flosprey_wonderous/assets/images" "$out/assets/images"
mkdir -p "$out/assets/fonts"
cp "$repo/src/osprey/examples/flosprey_wonderous/assets/fonts/"*.ttf "$out/assets/fonts/"
cp "$repo/src/osprey/examples/flosprey_wonderous/assets/FontManifest.json" "$out/assets/FontManifest.json"

"$compiler" build "$repo/src/osprey/examples/flosprey_wonderous/wasm" \
    --target=wasm32 --memory=arc --quiet --warnings-as-errors \
    -o "$out/wasm/wonderous.wasm"

# Internal design references stay outside the published site.
if [ -e "$out/system.html" ] || [ -e "$out/design-system.html" ]; then
    echo "Refusing to publish internal design reference in $out" >&2
    exit 1
fi

echo "Built publishable website at $out (wonderous.wasm: $(du -h "$out/wasm/wonderous.wasm" | awk '{print $1}'))"
