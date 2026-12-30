#!/usr/bin/env bash
# Playwright for the browser tests, at the release pinned here, SHA-256 verified, into <dir>/node_modules. It is unpacked
# without npm, so no install script runs, and it brings no browser: name one in PLAYWRIGHT_EXECUTABLE.
# Usage: scripts/install-playwright.sh <dir>
set -euo pipefail
version=1.63.0
sha=208593d4e1bcd8f8fe5f869cad1cc332dc7f1d70dc1d58c102dc3ac36e30f26c
dest=${1:?usage: install-playwright.sh <dir>}/node_modules/playwright
archive="$HOME/.cache/flosprey/playwright/playwright-core-$version.tgz"
"$(dirname "$0")/fetch-verified.sh" "https://registry.npmjs.org/playwright-core/-/playwright-core-$version.tgz" "$sha" "$archive"
rm -rf "$dest"
mkdir -p "$dest"
tar -xzf "$archive" -C "$dest" --strip-components=1
