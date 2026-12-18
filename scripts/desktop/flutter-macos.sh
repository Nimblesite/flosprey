#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Builds a Dart-flavor Flutter example app for macOS, links it into the pure-Rust
# FerroUI ProGPU host (`src/toolchain/hosts/ferroui`, Metal via wgpu 31, zero Skia), and launches the window.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
compiler=${OSPREY_BIN:-$("$repo/scripts/osprey-compiler.sh")}
app=${OSPREY_FLUTTER_APP:-"$repo/src/osprey/examples/flutter_counter"}
case "$app" in /*) ;; *) app="$repo/$app" ;; esac
title=${OSPREY_MACOS_TITLE:-"$(basename "$app") (FerroUI ProGPU)"}
name=$(basename "$app")
out="$repo/target/macos/$name"
mkdir -p "$out/proj"

# Stage a tiny manifest sharing flutter_ferroui_host.ospml and flutter_ferroui_sink.ospml across all four examples.
src_dart=$(find "$app/src" -maxdepth 1 -name '*.dart' | head -n 1)
[ -n "$src_dart" ] || { echo "no Dart source found under $app/src" >&2; exit 1; }
rel_dart="../../../../${src_dart#"$repo"/}"
fl="../../../../src/osprey/packages/flutter/src"
cat > "$out/proj/osprey.toml" <<EOF
[project]
name = "${name}_ferroui"
entry = "../../../../src/osprey/examples/flutter_ferroui_host.ospml"
source_roots = ["../../../../src/osprey/examples/flutter_ferroui_host.ospml", "../../../../src/osprey/examples/flutter_ferroui_sink.ospml", "$rel_dart", "$fl"]
dart_sources = ["$fl/foundation.dart", "$fl/gestures.dart", "$fl/painting.dart", "$fl/widgets.dart", "$fl/rendering.dart", "$fl/material.dart", "$rel_dart"]
default_namespace = "flutter_ferroui"

[modules]
allow_wildcard_imports = true

[analysis]
diagnostics = false
EOF

"$repo/scripts/ferroui.sh" >/dev/null
"$compiler" build "$out/proj" --target=macos --memory=arc --quiet --no-warnings -o "$out/app.a"
[ "${BUILD_ONLY:-0}" = "1" ] && exit 0

fonts=${OSPREY_FLUTTER_FONTS:-}
if [ -z "$fonts" ] && command -v "${FLUTTER:-flutter}" >/dev/null 2>&1; then
    fonts=$("${FLUTTER:-flutter}" --version --machine | python3 -c 'import json, sys; print(json.load(sys.stdin)["flutterRoot"])')/bin/cache/artifacts/material_fonts
fi

(cd "$repo/src/toolchain/hosts/ferroui" &&
    OSPREY_FLUTTER_APP="$out/app.a" cargo build --release --features macos-window --bin desktop)

exec "$repo/target/ferroui-host/release/desktop" \
    --title "$title" \
    ${fonts:+--fonts "$fonts"} \
    "$@"
