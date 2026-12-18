#!/usr/bin/env bash
# FerroUI's source at the pin in scripts/ferroui-version, with its ProGPU submodule, fetched shallow into
# target/ferroui where the host crate's path dependencies name it [FLUTTER-RENDERER-HOST]. Prints the folder.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
pin=$(tr -d '[:space:]' < "$here/scripts/ferroui-version")
dest=$here/target/ferroui
if [ "$(git -C "$dest" rev-parse HEAD 2>/dev/null)" != "$pin" ]; then
    rm -rf "$dest"
    git init -q "$dest"
    git -C "$dest" remote add origin https://github.com/wieslawsoltes/FerroUI
    git -C "$dest" -c core.hooksPath=/dev/null fetch -q --depth 1 origin "$pin"
    git -C "$dest" -c core.hooksPath=/dev/null -c advice.detachedHead=false checkout -q FETCH_HEAD
fi
git -C "$dest" -c core.hooksPath=/dev/null submodule update -q --init --depth 1 third_party/ProGPU >&2
echo "$dest"
