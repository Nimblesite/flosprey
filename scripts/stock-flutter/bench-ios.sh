#!/usr/bin/env bash
# ⚠️⚠️⚠️ STOCK FLUTTER SDK — NOT OSPREY ⚠️⚠️⚠️ [STOCK-FLUTTER-QUARANTINE]
# [FLUTTER-BENCH] Google's real Flutter SDK builds the reference side of the iPhone bench (BENCH_PLATFORM=ios): iOS
# release builds of the apps scripts/stock-flutter/bench.sh builds for macOS, from the project, framework and
# Wonderous checkout it prepared. Each is signed (scripts/mobile/ios-sign.sh, IOS_IDENTITY and IOS_PROFILE) as
# dev.ospreyflutter.bench.<app> into target/bench/ios and, when IOS_DEVICE names an iPhone, installed there.
# Wonderous's home-screen widget extension is left out of the bundle: a development profile cannot grant its app
# group, and the bench never runs it.
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/stock-flutter/banner.sh
apps=${BENCH_APPS:-demo cards buttons wonderous} out=$PWD/target/bench source=$PWD/scripts/stock-flutter/bench-project
project=$out/flutter wonders=$out/wonderous-upstream flutter=${FLUTTER:-flutter}
[ -f "$out/fonts.txt" ] || { echo "make _stock-flutter-bench first: it prepares the project and framework"; exit 1; }
mkdir -p "$out/ios"

deliver() {
    rm -rf "$out/ios/flutter-$1.app" && cp -R "$2" "$out/ios/flutter-$1.app"
    rm -rf "$out/ios/flutter-$1.app/PlugIns"
    scripts/mobile/ios-sign.sh "$out/ios/flutter-$1.app" "dev.ospreyflutter.bench.$1"
    if [ -n "${IOS_DEVICE:-}" ]; then
        xcrun devicectl device install app --device "$IOS_DEVICE" "$out/ios/flutter-$1.app" >/dev/null
    fi
}

[ -d "$project/ios" ] || (cd "$project" && "$flutter" create --platforms=ios --project-name bench --org dev.ospreyflutter .)
rm -rf "${project:?}/lib" && cp -R "$source/lib" "$project/lib"
cp -R scripts/stock-flutter/fidelity-project/lib/upstream "$project/lib/upstream"
for app in $apps; do
    [ "$app" = wonderous ] && continue
    echo "==> $app"
    (cd "$project" && "$flutter" build ios --release --no-codesign "--dart-define=APP=$app")
    deliver "$app" "$project/build/ios/iphoneos/Runner.app"
done

case " $apps " in *" wonderous "*) ;; *) exit 0 ;; esac
echo "==> wonderous: the checkout bench.sh prepared"
cp "$source/lib/bench.dart" "$source/wonderous/bench_main.dart" "$wonders/lib/bench/"
(cd "$wonders" && "$flutter" build ios --release --no-codesign -t lib/bench/bench_main.dart)
deliver wonderous "$wonders/build/ios/iphoneos/Runner.app"
