#!/usr/bin/env bash
# The deslop duplication gate scripts/lint.sh runs, at the release it pins, SHA-256 verified, into <dir>.
# Caches the verified archive in ~/.cache/flosprey/deslop so CI and local runs reuse it.
# Usage: scripts/install-deslop.sh <dir>
set -euo pipefail
version=0.53.2
dest=${1:?usage: install-deslop.sh <dir>}
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) target=linux-x64; sha=025a902f51ca71a778731693bd01e84f139bcf1fba69812a7e746acd44bab9d1 ;;
    Linux-aarch64) target=linux-arm64; sha=d16475213bfa951e4f27c217ccf4b2d0a44c998953ad9d899283400795877caa ;;
    Darwin-arm64) target=macos-arm64; sha=ea87179ba01db5b5ef0f042b26458e2e00f86d4dc28143251f07d6356f417f9a ;;
    Darwin-x86_64) target=macos-x64; sha=77d5d228bd26d9f425c4879719d90bd3984941d31426bb0fb2cd65364d6a1d56 ;;
    *) echo "install-deslop: no deslop release for $(uname -s)-$(uname -m)" >&2; exit 1 ;;
esac
asset="deslop-$version-$target.tar.gz"
url="https://github.com/Nimblesite/Deslop/releases/download/v$version/$asset"
cache="$HOME/.cache/flosprey/deslop"
archive="$cache/$asset"
"$(dirname "$0")/fetch-verified.sh" "$url" "$sha" "$archive"
tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT
tar -xzf "$archive" -C "$tmp"
mkdir -p "$dest"
install -m 0755 "$(find "$tmp" -type f -name deslop | head -n 1)" "$dest/deslop"
"$dest/deslop" --version
