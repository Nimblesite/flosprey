#!/usr/bin/env bash
# [FLUTTER-APP-SEED] Writes expected_output.txt by running main.dart, unchanged but for its imports
# and the Osprey-only harness, on upstream material_color_utilities 0.13.0 in the Dart VM.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"
cat > "$work/pubspec.yaml" <<'YAML'
name: mcu_oracle
environment:
  sdk: ^3.0.0
dependencies:
  material_color_utilities: 0.13.0
YAML
{
  echo "import 'package:material_color_utilities/material_color_utilities.dart';"
  echo "import 'package:material_color_utilities/hct/src/hct_solver.dart';"
  echo "int roundToInt(double x) => x.round();"
  sed -e '/^import /d' -e 's/schemeTonalSpot(/SchemeTonalSpot(/' -e '/^\/\/ The harness is/,$d' "$here/main.dart"
  echo 'void main() => report().forEach(print);'
} > "$work/bin/main.dart"
(cd "$work" && dart pub get >/dev/null && dart run bin/main.dart) > "$here/expected_output.txt"
