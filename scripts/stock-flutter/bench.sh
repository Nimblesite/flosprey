#!/usr/bin/env bash
# ⚠️⚠️⚠️ STOCK FLUTTER SDK — NOT OSPREY ⚠️⚠️⚠️ [STOCK-FLUTTER-QUARANTINE]
# [FLUTTER-BENCH] Google's real Flutter SDK builds the reference side of scripts/bench/bench.py into target/bench: for
# each app, a macOS release build of the unmodified upstream file, or gskinner's Wonderous (flutter-<app>.app), plus
# the SDK's version line (flutter-version.txt) and Material font folder (fonts.txt) so the Osprey side never calls
# the Flutter tool.
#
# The runner is `flutter create`'s, with bench-project/'s app, window and fonts; it is an agent app (LSUIElement), so
# its window shows without taking focus, and unsandboxed, so it can write BENCH_OUT. Its framework is the SDK's own,
# copied with one change: `defaultTargetPlatform` is Android, the look the Osprey port draws.
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/stock-flutter/banner.sh
apps=${BENCH_APPS:-demo cards buttons wonderous} out=$PWD/target/bench project=$PWD/target/bench/flutter source=$PWD/scripts/stock-flutter/bench-project
flutter=${FLUTTER:-flutter}
root=$("$flutter" --version --machine | sed -n 's/.*"flutterRoot": *"\([^"]*\)".*/\1/p')
mkdir -p "$out"
"$flutter" --version | head -1 > "$out/flutter-version.txt"
echo "$root/bin/cache/artifacts/material_fonts" > "$out/fonts.txt"

echo "==> The SDK's framework, defaultTargetPlatform fixed to Android"
rm -rf "$out/framework" && mkdir -p "$out/framework"
cp -R "$root/packages/flutter/lib" "$out/framework/lib"
sed -e '/^resolution: workspace$/d' -e '/^dev_dependencies:/,$d' "$root/packages/flutter/pubspec.yaml" > "$out/framework/pubspec.yaml"
platform=$out/framework/lib/src/foundation/platform.dart
grep -qF 'TargetPlatform get defaultTargetPlatform => platform.defaultTargetPlatform;' "$platform" ||
    { echo "the SDK's defaultTargetPlatform moved"; exit 1; }
sed -i '' 's/=> platform\.defaultTargetPlatform;$/=> TargetPlatform.android;/' "$platform"

echo "==> flutter create's macOS runner with the bench's app"
[ -d "$project/macos" ] || (mkdir -p "$project" && cd "$project" && "$flutter" create --platforms=macos --project-name bench --org dev.ospreyflutter .)
rm -rf "${project:?}/lib" "${project:?}/test" && cp -R "$source/lib" "$project/lib"
cp -R scripts/stock-flutter/fidelity-project/lib/upstream "$project/lib/upstream"
cp "$source/pubspec.yaml" "$project/" && cp "$source/macos/MainFlutterWindow.swift" "$project/macos/Runner/"
plutil -replace LSUIElement -bool YES "$project/macos/Runner/Info.plist"
sed -i '' 's|<true/>|<false/>|' "$project/macos/Runner/Release.entitlements"
mkdir -p "$project/fonts" && cp "$root"/bin/cache/artifacts/material_fonts/Roboto-{Regular,Medium,Bold}.ttf "$project/fonts/"

for app in $apps; do
    [ "$app" = wonderous ] && continue
    echo "==> $app"
    (cd "$project" && "$flutter" build macos --release "--dart-define=APP=$app")
    rm -rf "$out/flutter-$app.app" && cp -R "$project/build/macos/Build/Products/Release/bench.app" "$out/flutter-$app.app"
done

case " $apps " in *" wonderous "*) ;; *) exit 0 ;; esac
# gskinner's Wonderous (MIT) at the commit the port follows, unmodified: the bench's window, an unsandboxed agent app
# named bench, and lib/bench/ (bench.dart, wonderous/bench_main.dart) as the entrypoint are all that is added.
sha=90f5dc37cc6c25fdb03dc1ec35414dacc0e01767 wonders=$out/wonderous-upstream
echo "==> wonderous: gskinnerTeam/flutter-wonderous-app $sha"
if [ "$(git -C "$wonders" rev-parse HEAD 2>/dev/null)" != "$sha" ]; then
    rm -rf "$wonders" && git init -q "$wonders"
    git -C "$wonders" fetch -q --depth 1 https://github.com/gskinnerTeam/flutter-wonderous-app.git "$sha"
    git -C "$wonders" checkout -q FETCH_HEAD
fi
git -C "$wonders" checkout -q -- . && rm -rf "$wonders/lib/bench" && mkdir -p "$wonders/lib/bench"
cp "$source/lib/bench.dart" "$source/wonderous/bench_main.dart" "$wonders/lib/bench/"
cp "$source/macos/MainFlutterWindow.swift" "$wonders/macos/Runner/"
plutil -replace LSUIElement -bool YES "$wonders/macos/Runner/Info.plist"
plutil -replace 'com\.apple\.security\.app-sandbox' -bool NO "$wonders/macos/Runner/Release.entitlements"
sed -i '' 's/^PRODUCT_NAME = .*/PRODUCT_NAME = bench/' "$wonders/macos/Runner/Configs/AppInfo.xcconfig"
# Signed ad hoc, as `flutter create`'s runner is: upstream signs with gskinner's own team.
sed -i '' -e 's/CODE_SIGN_IDENTITY = "Apple Development";/CODE_SIGN_IDENTITY = "-";/' -e 's/DEVELOPMENT_TEAM = S3TL5AY6Y3;/DEVELOPMENT_TEAM = "";/' \
    "$wonders/macos/Runner.xcodeproj/project.pbxproj"
(cd "$wonders" && "$flutter" build macos --release -t lib/bench/bench_main.dart)
rm -rf "$out/flutter-wonderous.app" && cp -R "$wonders/build/macos/Build/Products/Release/bench.app" "$out/flutter-wonderous.app"
