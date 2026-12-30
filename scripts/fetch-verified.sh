#!/usr/bin/env bash
# Downloads <url> to <file> unless <file> already has this SHA-256. A download with any other hash is deleted and fails.
# Usage: scripts/fetch-verified.sh <url> <sha256> <file>
set -euo pipefail
url=${1:?usage: fetch-verified.sh <url> <sha256> <file>}
sha=${2:?usage: fetch-verified.sh <url> <sha256> <file>}
file=${3:?usage: fetch-verified.sh <url> <sha256> <file>}
if command -v sha256sum >/dev/null; then sum=(sha256sum); else sum=(shasum -a 256); fi
verify() { echo "$sha  $1" | "${sum[@]}" -c - >/dev/null 2>&1; }
if ! verify "$file"; then
    mkdir -p "$(dirname "$file")"
    curl -sSfL --retry 3 -o "$file.part" "$url"
    verify "$file.part" || { rm -f "$file.part"; echo "fetch-verified: SHA-256 mismatch for $url" >&2; exit 1; }
    mv "$file.part" "$file"
fi
