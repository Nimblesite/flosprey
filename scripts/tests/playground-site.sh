#!/usr/bin/env bash
# [WEB-FLAVORS-EDITOR] Serves the website already built in target/website and runs the playground's browser test on it.
# The playground compiles in the browser with its own copy of the compiler (src/website/wasm/compiler), so a port that
# builds with scripts/osprey-version can still fail there.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
export PORT=${PORT:-8093}

[[ -f "$repo/target/website/wasm/flosprey-bundle.json" ]] || {
    echo "Build the website first: scripts/website/build.sh target/website" >&2
    exit 1
}
# Only a refused connection (7) means that nothing has the port: a program that never answers has it too.
probe=0
curl --silent --max-time 5 --output /dev/null "http://127.0.0.1:$PORT/" || probe=$?
if [[ $probe -ne 7 ]]; then
    echo "Port $PORT already has a server: set PORT to a free one" >&2
    exit 1
fi
"$repo/scripts/install-playwright.sh" "$repo/target/playwright"
bash "$repo/scripts/website/serve.sh" &
server=$!
trap 'kill "$server"' EXIT
curl --silent --show-error --fail --output /dev/null --retry 20 --retry-delay 1 --retry-connrefused \
    "http://127.0.0.1:$PORT/playground.html"
NODE_PATH="$repo/target/playwright/node_modules" bash "$repo/scripts/tests/playground.sh" "http://127.0.0.1:$PORT/playground.html"
