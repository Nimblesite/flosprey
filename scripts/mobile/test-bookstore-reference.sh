#!/usr/bin/env bash
# [FLAVOR-DART-FLUTTER-IMPELLER] Exercise the original Bookstore app on a stock Flutter device.
set -euo pipefail
cd "$(dirname "$0")/../.."
device=${1:-}
app="$PWD/src/osprey/examples/bookstore"
mkdir -p target
host=$(mktemp -d "$PWD/target/bookstore-reference.XXXXXXXX")
trap 'rm -rf "$host"' EXIT
if [[ -n "$device" ]]; then
    flutter create --empty --no-pub --platforms=android,ios --project-name bookstore "$host"
fi
cp -R "$app/lib" "$app/test" "$app/integration_test" "$app/pubspec.yaml" "$app/pubspec.lock" "$host/"
cd "$host"
flutter pub get --enforce-lockfile
if [[ -n "$device" ]]; then
    flutter test --no-pub -d "$device" integration_test/navigation_test.dart
else
    flutter test --no-pub test
fi
