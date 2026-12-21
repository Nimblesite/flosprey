#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Fetches FerroUI's universal C ABI library (`libferroui_capi`) at the pinned revision in
# scripts/ferroui-capi-version (matching `@osprey/ferroui` e1.r7 and osprey-native's fetch-ferroui-capi.sh), caching
# ONLY the library + ferroui.h + licence in ~/.cache/osprey/ferroui-capi/<rev>-<target>. Prints the cached prefix.
# Usage: scripts/fetch-ferroui-capi.sh [--ios-sim | --ios]
set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
rev=${FERROUI_CAPI_REV:-$(tr -d '[:space:]' < "$here/scripts/ferroui-capi-version")}
cache_root=${FERROUI_CAPI_CACHE:-$HOME/.cache/osprey/ferroui-capi}
src=${FERROUI_SRC_DIR:-$HOME/.cache/osprey/ferroui-src}
mode=${1:-host}

case "$mode" in
    --ios-sim)
        os=ios-sim; arch=arm64; lib_name="libferroui_capi.a" ;;
    --ios)
        os=ios; arch=arm64; lib_name="libferroui_capi.a" ;;
    host)
        raw_os=$(uname -s | tr '[:upper:]' '[:lower:]')
        arch=$(uname -m)
        case "$raw_os" in
            darwin) os=darwin; lib_name="libferroui_capi.dylib" ;;
            linux) os=linux; lib_name="libferroui_capi.so" ;;
            *) echo "Unsupported OS for ferroui-capi: $raw_os" >&2; exit 1 ;;
        esac ;;
    *) echo "Usage: $0 [--ios-sim | --ios]" >&2; exit 2 ;;
esac

prefix="$cache_root/${rev}-${os}-${arch}"

fix_macos_id() {
    local dylib="$1"
    if [ "$os" = darwin ]; then
        local current
        current=$(otool -D "$dylib" | tail -n 1)
        if [ "$current" != "@rpath/libferroui_capi.dylib" ]; then
            install_name_tool -id @rpath/libferroui_capi.dylib "$dylib"
            codesign --force --sign - "$dylib" >/dev/null 2>&1 || true
        fi
    fi
}

if [ -f "$prefix/lib/$lib_name" ] && [ -f "$prefix/include/ferroui.h" ]; then
    fix_macos_id "$prefix/lib/$lib_name"
    echo "$prefix"
    exit 0
fi

if [ "$(git -C "$src" rev-parse HEAD 2>/dev/null || true)" != "$rev" ]; then
    rm -rf "$src"
    mkdir -p "$src"
    git -C "$src" init --quiet
    git -C "$src" -c core.hooksPath=/dev/null fetch --quiet --depth 1 https://github.com/wieslawsoltes/FerroUI.git "$rev"
    git -C "$src" -c core.hooksPath=/dev/null -c advice.detachedHead=false checkout --quiet FETCH_HEAD
fi
git -C "$src" -c core.hooksPath=/dev/null submodule update --quiet --init --depth 1 third_party/ProGPU

work=$(mktemp -d "${TMPDIR:-/tmp}/ferroui-capi-build.XXXXXX")
trap 'rm -rf "$work"' EXIT
target_dir="${FERROUI_CAPI_TARGET_DIR:-$work/target}"

if [ "$os" = ios-sim ] || [ "$os" = ios ]; then
    triple=aarch64-apple-ios sdk=iphoneos
    [ "$os" = ios ] || triple=aarch64-apple-ios-sim sdk=iphonesimulator
    (cd "$src" && SDKROOT="$(xcrun --sdk "$sdk" --show-sdk-path)" CARGO_TARGET_DIR="$target_dir" \
        cargo build --release --locked --target "$triple" --no-default-features --features ios,areas,type-tables -p ferroui-capi >&2)
    built="$target_dir/$triple/release/$lib_name"
else
    (cd "$src" && CARGO_TARGET_DIR="$target_dir" cargo build --release --locked -p ferroui-capi >&2)
    built="$target_dir/release/$lib_name"
fi

mkdir -p "$prefix/lib" "$prefix/include"
cp "$built" "$prefix/lib/$lib_name"
fix_macos_id "$prefix/lib/$lib_name"
cp "$src/src/FerroUI.CApi/include/ferroui.h" "$prefix/include/ferroui.h"
[ -f "$src/LICENSE" ] && cp "$src/LICENSE" "$prefix/LICENSE"
[ -f "$src/NOTICE-PROJECT.md" ] && cp "$src/NOTICE-PROJECT.md" "$prefix/NOTICE-PROJECT.md"
echo "$prefix"
