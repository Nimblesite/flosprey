#!/usr/bin/env bash
# FerroUI's source at the pin in scripts/ferroui-version, with its ProGPU submodule, fetched shallow into
# target/ferroui where the host crate's path dependencies name it [FLUTTER-RENDERER-HOST]. Prints the folder.
# scripts/ferroui.patch and scripts/progpu.patch go over the pin [FLUTTER-RENDERER-HOST-PATCHES]; a tree that
# already carries its patch is left as it is, so cargo builds nothing again.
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

# Puts the tree at $1 at its pin plus the patch $2, unless it is there already.
patched() {
    # The diff is read whole before anything else runs in the tree: git holds its index lock while it diffs.
    local current
    current=$(git -C "$1" diff -- . ':(exclude)third_party')
    if [ "$current" != "$(cat "$2")" ]; then
        git -C "$1" checkout -q -- .
        git -C "$1" apply "$2"
    fi
}
patched "$dest/third_party/ProGPU" "$here/scripts/progpu.patch"
patched "$dest" "$here/scripts/ferroui.patch"
echo "$dest"
