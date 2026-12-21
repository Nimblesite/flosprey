#!/usr/bin/env bash
# ⚠️⚠️⚠️ STOCK FLUTTER SDK — NOT OSPREY ⚠️⚠️⚠️ [STOCK-FLUTTER-QUARANTINE]
# [FLUTTER-APP-WONDEROUS] Google's real Flutter SDK draws the original Wonderous (gskinner, a1e1aa1: the revision the
# port's art and screens come from) into target/wonderous-reference/<shot>.flutter.png, frame by frame on the test
# clock, with wonderous/capture_test.dart: the reference the Osprey port is scored against. a1e1aa1 predates Dart 3,
# so wonderous/dart3.patch moves it onto today's SDK and no further: its own lockfile but the four packages that no
# longer compile, go_router's ShellRoute for the removed navigatorBuilder, gen-l10n's escaping for the placeholders it
# now parses, and Material 2, 2022's default theme.
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/stock-flutter/banner.sh
here=$PWD
revision=a1e1aa156fb6e0531fd2fcbccb73f8c5ea2b74c8
out=$here/target/wonderous-reference
app=$out/app
flutter=${FLUTTER:-flutter}
fonts=$("$flutter" --version --machine | sed -n 's/.*"flutterRoot": *"\([^"]*\)".*/\1/p')/bin/cache/artifacts/material_fonts

[ -d "$app/.git" ] || git init -q "$app"
if [ "$(git -C "$app" rev-parse -q --verify HEAD || true)" != "$revision" ]; then
    git -C "$app" fetch -q --depth 1 https://github.com/gskinnerTeam/flutter-wonderous-app "$revision"
fi
git -C "$app" checkout -q --force "$revision"
git -C "$app" clean -qfd
git -C "$app" apply "$here/scripts/stock-flutter/wonderous/dart3.patch"
mkdir -p "$app/test"
cp scripts/stock-flutter/wonderous/capture_test.dart "$app/test/"
(cd "$app" && "$flutter" pub get >&2 && "$flutter" gen-l10n >&2 &&
    WONDEROUS_FRAMES=$out WONDEROUS_MATERIAL_FONTS=$fonts "$flutter" test test/capture_test.dart)
