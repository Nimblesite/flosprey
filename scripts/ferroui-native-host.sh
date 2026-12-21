#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Links an app built by scripts/flosprey-ferroui-app.sh (<out dir>/app.a) into the native host
# (src/osprey/hosts/ferroui/native) and FerroUI's C ABI library, as the executable <out dir>/<executable>.
#
#   scripts/ferroui-native-host.sh <ios-sim|ios|macos> <out dir> <executable>
set -euo pipefail

platform=$1 out=$2 executable=$3
repo=$(cd "$(dirname "$0")/.." && pwd)
native=$repo/src/osprey/hosts/ferroui/native
case "$platform" in
    ios-sim|ios)
        capi=$("$repo/scripts/fetch-ferroui-capi.sh" "--$platform")
        sdk=iphoneos target=arm64-apple-ios16.0 shell=ios.m
        [ "$platform" = ios ] || sdk=iphonesimulator target=arm64-apple-ios16.0-simulator
        library=("$capi/lib/libferroui_capi.a" -framework UIKit -framework QuartzCore -framework Metal -framework CoreText
            -framework CoreGraphics -framework Security -framework SystemConfiguration -framework IOSurface
            -framework UniformTypeIdentifiers -framework OpenGLES -framework AudioToolbox -lcompression -lc++ -lz) ;;
    macos)
        capi=$("$repo/scripts/fetch-ferroui-capi.sh")
        sdk=macosx target=arm64-apple-macos13.0 shell=macos.m
        library=(-L "$capi/lib" -lferroui_capi -Xlinker -rpath -Xlinker "$capi/lib" -framework AppKit) ;;
    *) echo "usage: $0 <ios-sim|ios|macos> <out dir> <executable>" >&2; exit 2 ;;
esac

xcrun --sdk "$sdk" clang -fobjc-arc -O2 -Wall -Wextra -Werror -target "$target" -I "$capi/include" \
    "$native/host.c" "$native/$shell" "$out/app.a" "${library[@]}" -framework Foundation -framework CoreFoundation \
    -o "$out/$executable"
