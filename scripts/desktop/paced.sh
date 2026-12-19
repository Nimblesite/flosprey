#!/usr/bin/env bash
# [FLUTTER-HOST-VSYNC] The macOS host draws on the display's frame clock, as Flutter does: each bench binary
# (scripts/bench/build.sh) asks for frames back to back for BENCH_SECONDS, and every app must show at least 30 frames
# a second and at most PACED_MAX_FPS (130: no Mac display refreshes faster than 120 Hz), its median frame no sooner
# than 1/PACED_MAX_FPS after the one before. An unpaced host draws hundreds to thousands a second.
#
#   scripts/desktop/paced.sh [app...]   (default: demo cards buttons)
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
seconds=2 failed=0 max=${PACED_MAX_FPS:-130}
apps=("$@")
[ $# -gt 0 ] || apps=(demo cards buttons)
report=$(mktemp -t paced)
trap 'rm -f "$report"' EXIT

# Prints "<frames> <fps> <median ms>" of a report's frame lines.
stats() {
    awk '$1 == "frame" { t[n++] = $2 }
        END {
            if (n < 2) { print n, 0, 0; exit }
            for (i = 1; i < n; i++) d[i] = (t[i] - t[i-1]) / 1e6
            for (i = 1; i < n; i++) for (j = i + 1; j < n; j++) if (d[j] < d[i]) { s = d[i]; d[i] = d[j]; d[j] = s }
            printf "%d %.0f %.2f\n", n, (n - 1) / ((t[n-1] - t[0]) / 1e9), d[int(n / 2)]
        }' "$1"
}

for name in "${apps[@]}"; do
    BENCH_OUT=$report BENCH_IDLE_MS=300 BENCH_SECONDS=$seconds BENCH_X=-600 BENCH_Y=1100 \
        "$repo/target/bench/osprey-$name" --title bench --fonts "$(cat "$repo/target/bench/fonts.txt")"
    read -r frames fps median <<<"$(stats "$report")"
    verdict=PASS
    if ! grep -q '^first ' "$report" || [ "$frames" -lt $((30 * seconds)) ] || [ "$fps" -gt "$max" ] ||
        awk -v m="$median" -v f="$max" 'BEGIN { exit !(m < 1000 / f) }'; then
        verdict=FAIL failed=1
    fi
    echo "$verdict $name: $frames frames, $fps fps, median frame $median ms"
done
exit "$failed"
