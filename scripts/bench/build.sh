#!/usr/bin/env bash
# [FLUTTER-BENCH] Builds the Osprey side of scripts/bench/bench.py into target/bench: for each app, the desktop host
# linked with its Osprey port (osprey-<app>), plus the window finder and the comparer. The stock Flutter side is
# `make _stock-flutter-bench` (scripts/stock-flutter/bench.sh), which this never runs.
set -euo pipefail
cd "$(dirname "$0")/../.."
out=$PWD/target/bench
[ -f "$out/fonts.txt" ] || { echo "no stock Flutter side in $out: make _stock-flutter-bench first"; exit 1; }
for app in ${BENCH_APPS:-demo cards buttons wonderous}; do
    echo "==> $app: the Osprey port in the desktop host"
    path=scripts/fidelity/live/$app
    [ "$app" = wonderous ] && path=src/osprey/examples/flutter_wonderous
    BUILD_ONLY=1 OSPREY_FLUTTER_APP="$path" OSPREY_FLUTTER_FONTS="$(cat "$out/fonts.txt")" \
        bash scripts/desktop/flutter-macos.sh
    cp "target/macos/$(basename "$path")/$(basename "$path")" "$out/osprey-$app"
    # The folder the host serves fonts and assets from: an app with an asset bundle has its own.
    folder=target/macos/$(basename "$path")/fonts
    [ -d "$folder" ] || folder=$(cat "$out/fonts.txt")
    rm -rf "$out/osprey-$app-fonts" && cp -R "$folder" "$out/osprey-$app-fonts"
done
swiftc -O scripts/bench/window.swift -o "$out/window"
scripts/fidelity/compare/build.sh "$out/compare" >/dev/null
