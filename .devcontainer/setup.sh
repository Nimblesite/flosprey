#!/usr/bin/env bash
# Installs what this repository's Linux checks need and runs none of them. The Claude cloud environment
# (CLOUD-SETUP.md) and the SessionStart hook in .claude/settings.json run it on Ubuntu 24.04. Finished work is
# skipped, so it is safe to run again.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
export DEBIAN_FRONTEND=noninteractive

as_root() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo --preserve-env=DEBIAN_FRONTEND "$@"; fi; }

fetch() { curl -fsSL --retry 3 --connect-timeout 20 "$@"; }

# A variable for the rest of this script and, through CLAUDE_ENV_FILE, for the cloud session.
session_env() {
  export "$1=$2"
  [ -z "${CLAUDE_ENV_FILE:-}" ] || printf 'export %s=%q\n' "$1" "$2" >> "$CLAUDE_ENV_FILE"
}

session_path() {
  export PATH="$1:$PATH"
  [ -z "${CLAUDE_ENV_FILE:-}" ] || printf 'export PATH=%q:"%s"\n' "$1" "\$PATH" >> "$CLAUDE_ENV_FILE"
}

apt_packages() {
  local package missing=()
  for package in "$@"; do dpkg -s "$package" >/dev/null 2>&1 || missing+=("$package"); done
  [ "${#missing[@]}" -gt 0 ] || return 0
  as_root apt-get update -qq
  as_root apt-get install -y -qq --no-install-recommends "${missing[@]}" >/dev/null
}

# CI's Node major. The cloud machine keeps it beside its default one.
node_24() {
  local home=/opt/node24 base=https://nodejs.org/dist/latest-v24.x scratch archive
  [ "$(node --version 2>/dev/null | cut -d. -f1)" != v24 ] || return 0
  if [ ! -x "$home/bin/node" ]; then
    scratch=$(mktemp -d)
    fetch -o "$scratch/sums" "$base/SHASUMS256.txt"
    archive=$(sed -n 's/^[0-9a-f]*  \(node-.*-linux-x64\.tar\.xz\)$/\1/p' "$scratch/sums")
    fetch -o "$scratch/$archive" "$base/$archive"
    (cd "$scratch" && grep " $archive\$" sums | sha256sum --check --quiet)
    as_root mkdir -p "$home"
    as_root tar -xJf "$scratch/$archive" -C "$home" --strip-components=1 --no-same-owner
    rm -rf "$scratch"
  fi
  session_path "$home/bin"
}

# The linters run through uvx.
uv_tool() {
  local version=0.11.3 name=uv-x86_64-unknown-linux-gnu scratch
  ! command -v uvx >/dev/null || return 0
  scratch=$(mktemp -d)
  fetch -o "$scratch/uv.tar.gz" "https://github.com/astral-sh/uv/releases/download/$version/$name.tar.gz"
  echo "c0f3236f146e55472663cfbcc9be3042a9f1092275bbe3fe2a56a6cbfd3da5ce  $scratch/uv.tar.gz" | sha256sum --check --quiet
  as_root tar -xzf "$scratch/uv.tar.gz" -C /usr/local/bin --strip-components=1 --no-same-owner
  rm -rf "$scratch"
}

# The WASI SDK .github/actions/setup-wasi pins, for the WebAssembly builds.
wasi_sdk() {
  local sdk=$HOME/.cache/flosprey-wasi pin=.github/actions/setup-wasi/action.yml url sum archive
  if [ ! -x "$sdk/bin/clang" ]; then
    archive=$(sed -n 's/^ *archive="\(.*\)"$/\1/p' "$pin")
    url=$(grep -oE 'https://[^"$]+' "$pin")
    sum=$(grep -oE '[0-9a-f]{64}' "$pin")
    fetch -o "/tmp/$archive" "$url$archive"
    echo "$sum  /tmp/$archive" | sha256sum --check --quiet
    mkdir -p "$sdk"
    tar -xzf "/tmp/$archive" --strip-components=1 -C "$sdk"
  fi
}

apt_packages clang llvm libssl-dev libsqlite3-dev pkg-config git-lfs zstd
node_24
uv_tool
make _setup
wasi_sdk
# The cloud machine sets no locale, and the brand check in `make _lint` cuts text by character.
session_env LC_ALL C.UTF-8
session_env OSPREY_WASI_SYSROOT "$HOME/.cache/flosprey-wasi/share/wasi-sysroot"
session_env OSPREY_WASM_CC "$HOME/.cache/flosprey-wasi/bin/clang"
session_env OSPREY_WASM_LD "$HOME/.cache/flosprey-wasi/bin/wasm-ld"
