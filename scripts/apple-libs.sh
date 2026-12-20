#!/usr/bin/env bash
# [FLUTTER-RENDERER-HOST] Prints a folder that links CoreText and CoreFoundation as `-lCoreText` and
# `-lCoreFoundation`: Osprey's `// @link:` names a library, not a framework, so the SDK's text stubs of the two
# frameworks are linked in as libraries. Usage: LIBRARY_PATH="$(scripts/apple-libs.sh)" osprey build ...
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
sdk=$(xcrun --sdk "${APPLE_SDK:-macosx}" --show-sdk-path)
out=$here/target/apple-libs/${APPLE_SDK:-macosx}
mkdir -p "$out"
for framework in CoreText CoreFoundation; do
    ln -sf "$sdk/System/Library/Frameworks/$framework.framework/$framework.tbd" "$out/lib$framework.tbd"
done
echo "$out"
