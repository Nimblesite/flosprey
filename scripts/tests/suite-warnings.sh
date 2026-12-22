#!/usr/bin/env bash
# [FLUTTER-CHECKS] Fails when a compiler log holds a warning other than the false ones osprey#861 names, each allowed
# only in the file it appears in: the unmodified upstream suites, and three port files that do not compile without the
# annotation or whose state class the Dart flavor generates.
set -euo pipefail
awk '
/^\/.*\.(dart|ospml)$/ { file = $0; sub(/^.*\/flutter-upstream-suites\.[^\/]*\//, "", file); next }
/^ *[0-9]+:[0-9]+ +warning: / {
    redundant = /is not needed because Osprey already infers it/
    generated = /private function `TestHarness::_HarnessState_[a-zA-Z]+` is never used/
    if (redundant && (file ~ /^lib\/(material|widgets)\// || file == "flutter/rendering.dart" ||
        file == "flutter_test/test_harness.dart" || file == "material_color_utilities/tonal_palette_lib.dart")) next
    if (generated && file == "flutter_test/test_harness.dart") next
    print file ": " $0
    unexpected = 1
}
END { exit unexpected }' "${1:?Pass the compiler log}"
