#!/usr/bin/env bash
# Exercise the real fetcher's selection on any runner. Stop at curl or cargo before downloading or building.
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export FERROUI_CAPI_CACHE="$work/cache" FERROUI_SRC_DIR="$work/source" FERROUI_CAPI_REV=test-pin
mkdir -p "$work/bin" "$FERROUI_SRC_DIR"
cat > "$work/bin/probe" <<'STUB'
#!/usr/bin/env bash
case "${0##*/}" in
    uname) case "$1" in -s) echo "$TEST_OS" ;; -m) echo "$TEST_ARCH" ;; *) exit 2 ;; esac ;;
    git) echo "$FERROUI_CAPI_REV" ;;
    otool) echo '@rpath/libferroui_capi.dylib' ;;
    xcrun) echo "$2" ;;
    curl) echo "download ${!#}" >&2; exit 64 ;;
    cargo) echo "build ${SDKROOT:-host} $*" >&2; exit 65 ;;
esac
STUB
chmod +x "$work/bin/probe"
for tool in uname git otool xcrun curl cargo; do ln -s probe "$work/bin/$tool"; done
export PATH="$work/bin:$PATH"

select_target() {
    local expected=$5 message=$6 status=0
    TEST_OS=$1 TEST_ARCH=$2 CI=$3 SDKROOT='' scripts/fetch-ferroui-capi.sh "$4" > "$work/result" 2>&1 || status=$?
    if [[ $status != "$expected" ]] || ! grep -Fq -- "$message" "$work/result"; then
        echo "Unexpected selection for $1 $2 CI=$3 $4 (exit $status)" >&2
        cat "$work/result" >&2
        exit 1
    fi
}

source_target() {
    local prefix="$FERROUI_CAPI_CACHE/$FERROUI_CAPI_REV-$5"
    select_target "$1" "$2" "$3" "$4" 65 "$7"
    mkdir -p "$prefix/lib" "$prefix/include"
    touch "$prefix/lib/libferroui_capi.$6" "$prefix/include/ferroui.h"
    select_target "$1" "$2" "$3" "$4" 0 "$prefix"
}

source_target Darwin arm64 true --ios ios-arm64 a 'build iphoneos build --release --locked --target aarch64-apple-ios '
source_target Darwin arm64 true --ios-sim ios-sim-arm64 a 'build iphonesimulator build --release --locked --target aarch64-apple-ios-sim '
source_target Linux x86_64 true host linux-x86_64 so 'build host build --release --locked -p ferroui-capi'
source_target Linux aarch64 true host linux-aarch64 so 'build host build --release --locked -p ferroui-capi'
source_target Darwin x86_64 false host darwin-x86_64 dylib 'build host build --release --locked -p ferroui-capi'
# Even a populated Intel cache cannot satisfy the macOS CI contract.
select_target Darwin x86_64 true host 1 'No prebuilt FerroUI kit'
select_target Darwin arm64 true host 64 '/osprey-host-ferroui-capi-macos-arm64.tar.gz'
select_target Darwin arm64 false host 64 '/osprey-host-ferroui-capi-macos-arm64.tar.gz'
select_target FreeBSD amd64 true host 1 'Unsupported OS'
select_target Darwin arm64 true --unknown 2 'Usage:'
echo 'FerroUI platform selection passed'
