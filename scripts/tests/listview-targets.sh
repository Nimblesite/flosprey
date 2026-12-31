#!/usr/bin/env bash
# The app suite runs as a command. Library targets instead export one layout to a C caller.
# Usage: bash scripts/tests/listview-targets.sh [host|wasm|all]
set -euo pipefail
cd "$(dirname "$0")/../.."
compiler=${OSPREY_BIN:-$(scripts/osprey-compiler.sh)}
suite=src/osprey/packages/flosprey/layout_tests
lib=scripts/tests/listview
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
common=(--quiet --warnings-as-errors)

# Check and emit independently of the final linker. wasm32-direct has no LLVM stage.
frontend() {
    local project=$1 target=$2 memory=$3
    echo "ListView: $target ($memory)"
    local flags=("$project" "--target=$target" "--memory=$memory" "${common[@]}")
    "$compiler" "${flags[@]}" --check
    if [[ $target != wasm32-direct ]]; then
        "$compiler" "${flags[@]}" --llvm > "$out/$target.ll"
        if [[ $project == "$lib" ]]; then
            grep -q '^define .*@osprey_list_host_rows(' "$out/$target.ll"
        else
            test -s "$out/$target.ll"
        fi
    fi
}

native() {
    local memory=$1
    frontend "$suite" native "$memory"
    for opt in release debug; do
        local flags=("${common[@]}")
        if [[ $opt == debug ]]; then flags+=(--debug); fi
        "$compiler" "$suite" --memory="$memory" --compile "${flags[@]}" -o "$out/layout"
        "$out/layout" > "$out/actual"
        diff -u "$suite/expected_output.txt" "$out/actual"
    done
}

# Link the host archive, or a mobile target's IR with the host runtime. This exercises the
# generated code on the runner CPU, independently of producing the mobile object/archive.
call_rows() {
    clang -Wno-override-module -I "$out" "$lib/host.c" "$@" -lm -pthread -ldl -o "$out/caller"
    "$out/caller"
}

archive() {
    local target=$1
    frontend "$lib" "$target" arc
    "$compiler" "$lib" --target="$target" --memory=arc --compile "${common[@]}" -o "$out/$target.a"
    test -s "$out/$target.a"
    grep -q 'int64_t osprey_list_host_rows(' "$out/$target.h"
    cp "$out/$target.h" "$out/rows.h"
}

android() {
    local target=$1 runtime="libosprey_runtime_${1//-/_}_arc.a"
    frontend "$lib" "$target" arc
    if "$compiler" "$lib" --target="$target" --memory=arc --compile "${common[@]}" -o "$out/$target.a" 2>"$out/error"; then
        test -s "$out/$target.a"
        grep -q 'int64_t osprey_list_host_rows(' "$out/$target.h"
    else
        # The released Mac compiler omits these archives. Only that diagnostic permits
        # stopping at the Android object instead of linking a complete library.
        grep -Fq "$runtime not found" "$out/error" || { cat "$out/error" >&2; exit 1; }
        echo "$runtime unavailable, testing Android object and host execution"
        clang -Wno-override-module -target "$2-linux-android24" -c "$out/$target.ll" -o "$out/$target.o"
        test -s "$out/$target.o"
    fi
}

mobile() {
    local target=$1
    case "$target" in
        ios|ios-sim) archive "$target" ;;
        android-*) android "$target" "$2" ;;
    esac
    call_rows "$out/$target.ll" "$out/macos.a"
}

python_library() {
    local suffix=so
    if [[ $(uname -s) == Darwin ]]; then suffix=dylib; fi
    frontend "$lib" python arc
    "$compiler" "$lib" --target=python --memory=arc --compile "${common[@]}" -o "$out/rows.$suffix"
    # The macOS install name uses the compiler's temporary basename.
    if [[ $suffix == dylib ]]; then ln -s rows.dylib "$out/library.so"; fi
    DYLD_LIBRARY_PATH="$out" call_rows "$out/rows.$suffix"
}

host() {
    native gc
    native arc
    for target in linux-arm64 linux-x64 windows-x64; do
        "$compiler" "$lib" --target="$target" --memory=arc --check "${common[@]}"
    done
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64)
            archive macos
            call_rows "$out/macos.a"
            mobile ios
            mobile ios-sim
            mobile android-arm64 aarch64
            mobile android-x64 x86_64 ;;
        Linux-x86_64) archive linux-x64; call_rows "$out/linux-x64.a" ;;
        Linux-aarch64) archive linux-arm64; call_rows "$out/linux-arm64.a" ;;
        *) echo "Unsupported Flosprey host" >&2; exit 1 ;;
    esac
    python_library
}

wasm() {
    local target=$1
    frontend "$suite" "$target" arc
    "$compiler" "$suite" --target="$target" --memory=arc --compile "${common[@]}" -o "$out/layout.wasm"
    node --input-type=module - "$out/layout.wasm" <<'JS' > "$out/actual"
import {readFileSync} from 'node:fs';
import {runSource} from './src/website/wasm/compiler/browser-compiler.js';
process.stdout.write(await runSource(readFileSync(process.argv[2])));
JS
    diff -u "$suite/expected_output.txt" "$out/actual"
}

case "${1:-all}" in
    host|wasm|all) ;;
    *) echo "Expected host, wasm or all" >&2; exit 2 ;;
esac
if [[ ${1:-all} != wasm ]]; then host; fi
if [[ ${1:-all} != host ]]; then
    wasm wasm32
    # Pair a private compiler copy with the direct runtime shipped in the playground.
    cp "$compiler" "$out/osprey"
    cp src/website/wasm/compiler/osprey_runtime_wasm_arc.wasm "$out/"
    compiler=$out/osprey
    wasm wasm32-direct
fi
