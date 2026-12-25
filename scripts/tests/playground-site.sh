#!/usr/bin/env bash
# [WEB-FLAVORS-EDITOR] Serves the website already built in target/website and runs the playground's browser test on it.
# The playground compiles with its own, older compiler (src/website/wasm/compiler), so a port that builds with
# scripts/osprey-version can still fail there.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
export PORT=${PORT:-8093}

[[ -f "$repo/target/website/wasm/flosprey-bundle.json" ]] || {
    echo "Build the website first: scripts/website/build.sh target/website" >&2
    exit 1
}
if curl --silent --output /dev/null "http://127.0.0.1:$PORT/"; then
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
