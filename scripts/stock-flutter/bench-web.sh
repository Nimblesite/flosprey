#!/usr/bin/env bash
# ⚠️⚠️⚠️ STOCK FLUTTER SDK — NOT OSPREY ⚠️⚠️⚠️ [STOCK-FLUTTER-QUARANTINE]
# [FLUTTER-BENCH-SIZE] Google's real Flutter SDK builds the reference side of the WebAssembly size row: upstream
# Wonderous (the checkout scripts/stock-flutter/bench.sh prepared, its own lib/main.dart) as a release
# `build web --wasm` into target/bench/web/flutter-wonderous. scripts/bench/sizes.sh measures it.
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/stock-flutter/banner.sh
wonders=$PWD/target/bench/wonderous-upstream flutter=${FLUTTER:-flutter}
[ -d "$wonders" ] || { echo "make _stock-flutter-bench first: it prepares the Wonderous checkout"; exit 1; }
rm -rf target/bench/web/flutter-wonderous
(cd "$wonders" && "$flutter" build web --wasm --release --no-web-resources-cdn -o "$OLDPWD/target/bench/web/flutter-wonderous")
