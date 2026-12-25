#!/usr/bin/env bash
# [FLUTTER-WASM-HOST] Builds the publishable static website (src/website + Wonderous WASM + compiler
# virtual source bundle + artwork) into target/website. Builds every .wasm here except the Osprey browser compiler in src/website/wasm/compiler, kept in Git LFS.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
destination=${1:-"$repo/target/website"}
compiler=${OSPREY_BIN:-$("$repo/scripts/osprey-compiler.sh")}

# Keep the running playground's compiler, source bundle and starter available during a rebuild.
mkdir -p "$(dirname "$destination")"
stage=$(mktemp -d "${destination%/}.build.XXXXXX")
out="$stage/site"
cleanup() {
    if [[ -d "$stage/previous" && ! -e "$destination" ]]; then
        mv "$stage/previous" "$destination" || return 1
    fi
    rm -rf "$stage"
}
trap cleanup EXIT
mkdir -p "$out/wasm" "$out/assets"

cp -R "$repo/src/website/." "$out/"
cp -R "$repo/src/osprey/examples/flosprey_wonderous/assets/images" "$out/assets/images"
mkdir -p "$out/assets/fonts"
cp "$repo/src/osprey/examples/flosprey_wonderous/assets/fonts/"*.ttf "$out/assets/fonts/"
cp "$repo/src/osprey/examples/flosprey_wonderous/assets/FontManifest.json" "$out/assets/FontManifest.json"

"$compiler" build "$repo/src/osprey/examples/flosprey_wonderous/wasm" \
    --target=wasm32 --memory=arc --quiet --warnings-as-errors \
    -o "$out/wasm/wonderous.wasm"

"$compiler" build "$repo/src/website" --target=wasm32 --memory=arc --quiet --warnings-as-errors \
    -o "$out/wasm/tally-starter.wasm"

# Bundle the real @osprey/flosprey + five-flavor sources as [manifest, [[path, src], ...]] for in-browser compilation.
node - "$repo" "$out/wasm/flosprey-bundle.json" <<'EOF'
const fs = require("fs");
const path = require("path");

const repo = process.argv[2];
const dest = process.argv[3];
const read = (rel) => fs.readFileSync(path.join(repo, rel), "utf8");

// Sandbox-safe browser bridge (uses estimateTextMetrics directly because browser compiler sandbox disallows readFile).
const sandboxBridge = [
  "namespace flutter_wasm_bridge",
  "import flutter::Painting",
  "extern osprey_web_command (payload : string) -> int ![]",
  "extern osprey_web_render (payload : string) -> int ![]",
  "emit payload = osprey_web_command payload",
  "finish scheduled = match scheduled",
  '    true => osprey_web_render "1"',
  '    false => osprey_web_render "0"',
  "measure (text, family, weight, size, spacing) =",
  "    Painting::estimateTextMetrics (text, family, weight, size, spacing)",
  "",
].join("\n");

const mcu = [
  "math_utils_lib.dart", "color_utils_lib.dart", "viewing_conditions_lib.dart", "cam16_lib.dart",
  "hct_solver_lib.dart", "hct_lib.dart", "contrast_lib.dart", "tonal_palette_lib.dart",
  "dislike_analyzer_lib.dart", "variant_lib.dart", "contrast_curve_lib.dart", "dynamic_scheme_lib.dart",
  "dynamic_color_lib.dart", "tone_delta_pair_lib.dart", "material_dynamic_colors_lib.dart", "scheme_tonal_spot_lib.dart",
];

const dartList = [
  "flavors/ui.dart", "flavors/tally.dart",
  "packages/flosprey/src/foundation.dart", "packages/flosprey/src/gestures.dart", "packages/flosprey/src/painting.dart",
  ...mcu.map((f) => `packages/material_color_utilities/src/${f}`),
  "packages/flosprey/src/widgets.dart", "packages/flosprey/src/theme_text.dart", "packages/flosprey/src/inherited_scopes.dart", "packages/flosprey/src/rendering.dart", "packages/flosprey/src/material.dart",
];

const manifest = [
  "[project]",
  'name = "flavor_gallery_wasm"',
  'source_roots = ["flavors/wasm", "flavors/ui.dart", "flavors/tally.dart", "flavors/TallyMl.ospml", "flavors/TallyDefault.osp", "flavors/tally.py", "flavors/tally.ts", "hosts/wasm/bridge.ospml", "hosts/wasm/encode.ospml", "hosts/wasm/request.ospml", "hosts/ferroui/shapes.ospml", "examples/flosprey_display_list.ospml", "packages/flosprey/src", "packages/material_color_utilities/src"]',
  `dart_sources = [${dartList.map((s) => JSON.stringify(s)).join(", ")}]`,
  'python_sources = ["flavors/tally.py"]',
  'typescript_sources = ["flavors/tally.ts"]',
  'default_namespace = "samples"',
  'entry = "flavors/wasm/entry.ospml"',
  "",
  "[modules]",
  "allow_wildcard_imports = true",
  "",
].join("\n");

const files = [
  ["packages/flosprey/src/text_engine.ospml", read("src/osprey/packages/flosprey/src/text_engine.ospml")],
  ["flavors/ui.dart", read("src/website/flavors/ui.dart")],
  ["flavors/tally.dart", read("src/website/flavors/tally.dart")],
  ["flavors/tally.ts", read("src/website/flavors/tally.ts")],
  ["flavors/TallyMl.ospml", read("src/website/flavors/TallyMl.ospml")],
  ["flavors/TallyDefault.osp", read("src/website/flavors/TallyDefault.osp")],
  ["flavors/tally.py", read("src/website/flavors/tally.py")],
  ["flavors/wasm/entry.ospml", read("src/website/flavors/wasm/entry.ospml")],
  ["hosts/wasm/bridge.ospml", sandboxBridge],
  ["hosts/wasm/encode.ospml", read("src/osprey/hosts/wasm/encode.ospml")],
  ["hosts/wasm/request.ospml", read("src/osprey/hosts/wasm/request.ospml")],
  ["hosts/ferroui/shapes.ospml", read("src/osprey/hosts/ferroui/shapes.ospml")],
  ["examples/flosprey_display_list.ospml", read("src/osprey/examples/flosprey_display_list.ospml")],
  ...["foundation.dart", "gestures.dart", "painting.dart", "widgets.dart", "theme_text.dart", "inherited_scopes.dart", "rendering.dart", "material.dart"]
    .map((f) => [`packages/flosprey/src/${f}`, read(`src/osprey/packages/flosprey/src/${f}`)]),
  ...mcu.map((f) => [`packages/material_color_utilities/src/${f}`, read(`src/osprey/packages/material_color_utilities/src/${f}`)]),
];

fs.writeFileSync(dest, JSON.stringify({ manifest, files }));
EOF

# [WEB-FLAVORS-EDITOR] A cached worker can silently drop the editor's ui.dart draft.
# Pin every import and fetch in the playground to the same build, including WebKit's fallback.
(
    cd "$out"
    revision=$(shasum -a 256 playground.html system.css flavors/ui.dart wasm/{*.js,*.css,compiler/*,flosprey-bundle.json,tally-starter.wasm} |
        shasum -a 256 | cut -c1-16)
    for file in playground.html wasm/playground{,-worker}.js wasm/project.js wasm/compiler/browser-compiler.js; do
        sed -E -e "s@((from |import\\(|new URL\\(|asset\\(|loadAsset\\(|src=|href=)['\"][a-zA-Z0-9_./-]+\\.(js|wasm|json|css))(['\"])@\\1?v=$revision\\4@g" \
            -e "s@\"\\.\\./flavors/ui\\.dart\"@\"../flavors/ui.dart?v=$revision\"@g" \
            -e "s@loadAsset\\(\"\\.\\./\" \\+ bridge\\.path,@loadAsset(\"../\" + bridge.path + \"?v=$revision\",@" \
            "$file" > "$file.tmp"
        mv "$file.tmp" "$file"
    done
)

# Internal design references stay outside the published site.
if [ -e "$out/system.html" ] || [ -e "$out/design-system.html" ]; then
    echo "Refusing to publish internal design reference in $out" >&2
    exit 1
fi

if [[ -d "$destination" ]]; then mv "$destination" "$stage/previous"; fi
mv "$out" "$destination"
echo "Built publishable website at $destination (wonderous.wasm: $(du -h "$destination/wasm/wonderous.wasm" | awk '{print $1}'), bundle: $(du -h "$destination/wasm/flosprey-bundle.json" | awk '{print $1}'))"
