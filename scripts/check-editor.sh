#!/usr/bin/env bash
# [CI-EDITOR] Every error the editor shows breaks the build, unless its source is in scripts/editor-known-failures.txt
# with its issue; a listed source that shows no error breaks it too, so the list only shrinks.
#
#   scripts/check-editor.sh --compiler BIN   runs scripts/check-editor.py and judges its errors against the ledger
#   scripts/check-editor.sh --self-test      proves new errors and fixed sources fail, and known ones pass
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
ledger="$repo/scripts/editor-known-failures.txt"

# Judges the editor's error lines (`path:line:col: message`, one per line) on stdin against ledger $1.
judge() {
    local known errors failed=0 source
    known=$(grep -v '^#' "$1" | sed 's/ *#.*//' | grep . || true)
    errors=$(grep -E '^[^ ]+:[0-9]+:[0-9]+: ' || true)
    while IFS= read -r line; do
        [ -n "$line" ] || continue
        if grep -qxF "${line%%:*}" <<< "$known"; then echo "KNOWN $line"; else echo "FAIL $line"; failed=1; fi
    done <<< "$errors"
    while IFS= read -r source; do
        [ -n "$source" ] || continue
        grep -q "^$source:" <<< "$errors" || { echo "FIXED $source: delete its line from $(basename "$1")"; failed=1; }
    done <<< "$known"
    return "$failed"
}

self_test() {
    local list
    list=$(mktemp "${TMPDIR:-/tmp}/editor-ledger.XXXXXX")
    trap 'rm -f "$list"' RETURN
    printf '# header\na.dart  # osprey#1\n' > "$list"
    judge "$list" <<< "a.dart:1:1: known" >/dev/null || { echo "self-test: a known error failed" >&2; return 1; }
    ! judge "$list" <<< $'a.dart:1:1: known\nb.dart:2:3: new' >/dev/null || { echo "self-test: a new error passed" >&2; return 1; }
    ! judge "$list" <<< "9 sources: the editor shows no errors" >/dev/null || { echo "self-test: a fixed source passed" >&2; return 1; }
    echo "editor ledger self-test: known errors pass, new errors and fixed sources fail"
}

case "${1:-}" in
    --self-test) self_test ;;
    --compiler) { python3 "$repo/scripts/check-editor.py" --compiler "$2" || true; } | judge "$ledger" ;;
    *) echo "usage: $0 --compiler BIN | --self-test" >&2; exit 2 ;;
esac
