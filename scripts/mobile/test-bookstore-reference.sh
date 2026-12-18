#!/usr/bin/env bash
# [FLAVOR-DART-FLUTTER-IMPELLER] Launch or test the unchanged Bookstore app with the Flutter SDK.
set -euo pipefail
cd "$(dirname "$0")/../.."
mode=${1:-}
device=$mode
if [[ "$mode" == --run-ios ]]; then
    device=$(bash scripts/mobile/ios-simulator.sh --app)
fi
app="$PWD/src/osprey/examples/bookstore"
mkdir -p target
host=$(mktemp -d "$PWD/target/bookstore-reference.XXXXXXXX")
trap 'rm -rf "$host"' EXIT
if [[ -n "$device" ]]; then
    platforms=android,ios
    if [[ "$mode" == --run-ios ]]; then platforms=ios; fi
    flutter create --empty --no-pub --platforms="$platforms" --project-name bookstore "$host"
fi
cp -R "$app/lib" "$app/test" "$app/integration_test" "$app/pubspec.yaml" "$app/pubspec.lock" "$host/"
cd "$host"
flutter pub get --enforce-lockfile
if [[ "$mode" == --run-ios ]]; then
    flutter run --no-pub --no-resident -d "$device"
elif [[ -n "$device" ]]; then
    flutter test --no-pub -d "$device" integration_test/navigation_test.dart
else
    flutter test --no-pub test
fi
