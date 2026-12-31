#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Print the cached FerroUI C ABI prefix for scripts/ferroui-capi-version.
# Apple Silicon Macs use osprey-native's verified kit. Other targets build from source.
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

# Extract only the two shipped files we need. Replace a cached library by rename
# so another process using it never sees a partial write.
install_macos() (
    local stage
    stage=$(mktemp -d "$prefix/stage.XXXXXX")
    trap 'rm -rf "$stage"' EXIT
    tar -xzf "$1" -C "$stage" ./lib/libferroui_capi.dylib ./LICENSE-FerroUI
    fix_macos_id "$stage/lib/$lib_name"
    mkdir -p "$prefix/lib"
    mv "$stage/LICENSE-FerroUI" "$prefix/LICENSE"
    mv "$stage/lib/$lib_name" "$prefix/lib/$lib_name"
)

# The verified kit names the Osprey release that pinned its FerroUI source.
# Verify that release's pin against our revision even on a cache hit.
fetch_macos() {
    local pins="$here/scripts/ferroui-capi-macos.sha256" fetch="$here/scripts/fetch-verified.sh"
    local native=https://github.com/Nimblesite/osprey-native/releases/download
    local raw=https://raw.githubusercontent.com archive="$prefix/kit.tar.gz"
    local sha tag osprey rev_sha
    read -r sha tag < "$pins"
    "$fetch" "$native/$tag/osprey-host-ferroui-capi-macos-arm64.tar.gz" "$sha" "$archive"
    osprey=$(tar -xOf "$archive" ./kit.json | plutil -extract osprey raw -)
    rev_sha=$(printf '%s\n' "$rev" | shasum -a 256 | cut -d' ' -f1)
    "$fetch" "$raw/Nimblesite/osprey/v$osprey/scripts/ferroui-capi-version" "$rev_sha" "$prefix/osprey-$osprey.pin"
    local source="$raw/wieslawsoltes/FerroUI/$rev"
    "$fetch" "$source/src/FerroUI.CApi/include/ferroui.h" "$(awk '$2=="ferroui.h" {print $1}' "$pins")" "$prefix/include/ferroui.h"
    "$fetch" "$source/NOTICE.md" "$(awk '$2=="NOTICE.md" {print $1}' "$pins")" "$prefix/NOTICE.md"
    install_macos "$archive"
}

if [ "$os-$arch" = darwin-arm64 ]; then
    fetch_macos
    echo "$prefix"
    exit 0
fi
if [ "$os" = darwin ] && [ "${CI:-}" = true ]; then
    echo "No prebuilt FerroUI kit for macOS $arch" >&2
    exit 1
fi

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
