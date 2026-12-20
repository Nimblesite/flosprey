#!/usr/bin/env bash
# [FLUTTER-HOST-VSYNC] The macOS host draws on the display's frame clock, as Flutter does: each bench binary
# (scripts/bench/build.sh) asks for frames back to back for BENCH_SECONDS, and every app must show at least 30 frames
# a second and at most PACED_MAX_FPS (130: no Mac display refreshes faster than 120 Hz), its median frame no sooner
# than 1/PACED_MAX_FPS after the one before. An unpaced host draws hundreds to thousands a second.
#
#   scripts/desktop/paced.sh [app...]      (default: demo cards buttons)
#   scripts/desktop/paced.sh --self-test   proves paced reports pass and unpaced/broken ones fail
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
seconds=${PACED_SECONDS:-2} failed=0 max=${PACED_MAX_FPS:-130}
report=$(mktemp "${TMPDIR:-/tmp}/paced.XXXXXX")
trap 'rm -f "$report"' EXIT

# Prints "<frames> <fps> <median ms>" of a report's frame lines (O(n log n) via sort -n).
stats() {
    local frames fps median
    read -r frames fps <<<"$(awk '$1 == "frame" { if (!n++) first = $2; last = $2 }
        END {
            if (n < 2) { print n + 0, 0; exit }
            span = last - first; if (span <= 0) span = 1
            printf "%d %.0f\n", n, (n - 1) / (span / 1e9)
        }' "$1")"
    if [ "$frames" -lt 2 ]; then echo "$frames 0 0"; return; fi
    median=$(awk '$1 == "frame" { if (seen++) printf "%.6f\n", ($2 - prev) / 1e6; prev = $2 }' "$1" |
        sort -n | awk -v k=$((frames / 2)) 'NR == k { m = $1 } END { printf "%.2f\n", m }')
    echo "$frames $fps $median"
}

# Evaluates one report against the paced bounds and prints "<PASS|FAIL> <name>: ...".
check_report() {
    local name=$1 file=$2 frames fps median verdict=PASS
    read -r frames fps median <<<"$(stats "$file")"
    if ! grep -q '^first ' "$file" || [ "$frames" -lt $((30 * seconds)) ] || [ "$fps" -gt "$max" ] ||
        awk -v m="$median" -v f="$max" 'BEGIN { exit !(m < 1000 / f) }'; then
        verdict=FAIL
    fi
    echo "$verdict $name: $frames frames, $fps fps, median frame $median ms"
    [ "$verdict" = PASS ]
}

# Writes a synthetic report: <file> <with_first 0|1> <frames> <step_ns>.
write_report() {
    awk -v first="$2" -v n="$3" -v step="$4" 'BEGIN {
        t = 1000000000000
        if (first) printf "first %.0f\n", t
        for (i = 0; i < n; i++) printf "frame %.0f 1000000 500000\n", t + i * step
    }' > "$1"
}

# Proves the gate passes 60/120 Hz paced reports and fails unpaced, bursty, stalled or incomplete ones.
self_test() {
    local status=0 spec label first n step want got
    for spec in "60hz:1:121:16666667:0" "120hz:1:241:8333333:0" "unpaced-347:1:695:2880000:1" \
        "unpaced-1363:1:2727:733000:1" "no-first:0:121:16666667:1" "stalled:1:20:100000000:1"; do
        IFS=: read -r label first n step want <<<"$spec"
        write_report "$report" "$first" "$n" "$step"
        got=0; check_report "$label" "$report" >/dev/null || got=1
        [ "$got" -eq "$want" ] || { echo "self-test: $label returned $got, expected $want" >&2; status=1; }
    done
    awk 'BEGIN { t = 1000000000000; printf "first %.0f\n", t
        for (i = 0; i < 121; i++) { printf "frame %.0f 100000 100000\n", t; t += (i % 12 == 11 ? 189000000 : 1000000) }
    }' > "$report"
    if check_report bursty "$report" >/dev/null; then echo "self-test: passed bursty case" >&2; status=1; fi
    return "$status"
}

run_apps() {
    local apps=("$@") name
    [ $# -gt 0 ] || apps=(demo cards buttons)
    for name in "${apps[@]}"; do
        BENCH_OUT=$report BENCH_IDLE_MS=300 BENCH_SECONDS=$seconds \
            BENCH_X=${BENCH_X:--600} BENCH_Y=${BENCH_Y:-1100} \
            "$repo/target/bench/osprey-$name" --title bench --fonts "$(cat "$repo/target/bench/fonts.txt")"
        check_report "$name" "$report" || failed=1
    done
    return "$failed"
}

if [ "${1:-}" = --self-test ]; then self_test; else run_apps "$@"; fi
