#!/usr/bin/env bash
# [FLUTTER-BENCH] One iPhone launch for scripts/bench/bench.py (BENCH_PLATFORM=ios): starts <bundle> on <device>
# with the bench's settings, waits for the report it writes into its own container once its 2.5 s idle and 5 s of
# frames are over, copies it to <report>, and ends the app. The stock SDK side exits by itself; the Osprey host keeps
# running after a bench, so it is terminated here.
#
#   scripts/bench/ios-run.sh <device udid> <bundle id> <report path>
set -euo pipefail
device=$1 bundle=$2 report=$3
# A fresh name per launch: a report left by an earlier launch can never be read back as this one's.
name=tmp/bench-$(uuidgen).txt json=$(mktemp)
trap 'rm -f "$json"' EXIT
rm -f "$report"
xcrun devicectl device process launch --device "$device" --terminate-existing --json-output "$json" \
    --environment-variables "{\"BENCH_OUT\":\"$name\",\"BENCH_IDLE_MS\":\"2500\",\"BENCH_SECONDS\":\"5\"}" \
    "$bundle" >/dev/null
pid=$(plutil -extract result.process.processIdentifier raw "$json")
sleep 9
for _ in $(seq 1 20); do
    xcrun devicectl device copy from --device "$device" --domain-type appDataContainer --domain-identifier "$bundle" \
        --source "$name" --destination "$report" >/dev/null 2>&1 || true
    [ -f "$report" ] && grep -q '^memory ' "$report" && break
    sleep 1
done
grep -q '^memory ' "$report" || { echo "$bundle wrote no complete report" >&2; exit 1; }
# Only the Osprey host is still running here; the stock SDK side has already exited.
if grep -q "^ *$pid " <<<"$(xcrun devicectl device info processes --device "$device" 2>/dev/null)"; then
    xcrun devicectl device process terminate --device "$device" --pid "$pid" >/dev/null
fi
