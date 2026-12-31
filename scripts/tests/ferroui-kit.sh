#!/usr/bin/env bash
# Exercise the macOS download path with the real release, then replay it offline in a private cache.
set -euo pipefail
cd "$(dirname "$0")/../.."
fetch=scripts/fetch-ferroui-capi.sh
original=$("$fetch")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export FERROUI_CAPI_CACHE="$work/cache"
prefix="$FERROUI_CAPI_CACHE/${original##*/}"
mkdir -p "$prefix" "$work/bin"
cp -R "$original/." "$prefix/"

# A cache miss gets a corrupt response, or the real pin for the mismatched revision test.
cat > "$work/bin/curl" <<'STUB'
#!/usr/bin/env bash
while [ "$1" != -o ]; do shift; done
if [ -n "${REPLAY_PIN:-}" ]; then cp "$REPLAY_PIN" "$2"; else echo corrupt > "$2"; fi
STUB
chmod +x "$work/bin/curl"
export PATH="$work/bin:$PATH"
echo stale > "$prefix/lib/libferroui_capi.dylib"
test "$("$fetch")" = "$prefix"
for file in lib/libferroui_capi.dylib LICENSE NOTICE.md include/ferroui.h; do
    cmp "$original/$file" "$prefix/$file"
done

reject_corrupt() {
    local file=$1
    echo stale > "$prefix/$file"
    if "$fetch" > "$work/log" 2>&1 || ! grep -q 'SHA-256 mismatch' "$work/log"; then
        cat "$work/log" >&2
        echo "Expected a checksum failure for $file" >&2
        exit 1
    fi
    cp "$original/$file" "$prefix/$file"
}
reject_corrupt kit.tar.gz
reject_corrupt include/ferroui.h
reject_corrupt NOTICE.md
pin=("$prefix"/osprey-*.pin)
reject_corrupt "${pin[0]##*/}"

# A pin-only bump must reject the old kit even if the cached archive is intact.
export FERROUI_CAPI_REV=0000000000000000000000000000000000000000
export REPLAY_PIN="${pin[0]}"
other="$FERROUI_CAPI_CACHE/$FERROUI_CAPI_REV-darwin-arm64"
mkdir -p "$other"
cp "$prefix/kit.tar.gz" "$other/"
if "$fetch" > "$work/log" 2>&1 || ! grep -q 'SHA-256 mismatch.*ferroui-capi-version' "$work/log"; then
    cat "$work/log" >&2
    echo "Expected the kit's FerroUI revision to disagree with the new pin" >&2
    exit 1
fi
echo "FerroUI: offline cache, library replacement, corrupt downloads and revision mismatch checked"
