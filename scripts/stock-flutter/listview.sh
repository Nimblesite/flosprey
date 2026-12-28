#!/usr/bin/env bash
# ⚠️⚠️⚠️ STOCK FLUTTER SDK — NOT OSPREY ⚠️⚠️⚠️ [STOCK-FLUTTER-QUARANTINE]
# Count itemBuilder calls on a fresh viewport for each case in flosprey/layout_tests.
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/stock-flutter/banner.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R scripts/stock-flutter/listview-project/. "$work/"
(cd "$work" && "${FLUTTER:-flutter}" test -r expanded test/listview_test.dart) | tee "$work/results"
grep '^lazy ' "$work/results" > "$work/actual"
grep '^lazy ' src/osprey/packages/flosprey/layout_tests/expected_output.txt > "$work/expected"
diff -u "$work/expected" "$work/actual"
