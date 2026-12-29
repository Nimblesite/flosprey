#!/usr/bin/env bash
# Run the actual go_router doc comments as a program or through an exported C entry.
# bash scripts/tests/router-targets.sh [host|wasm|all] (WASI SDK for wasm, Node 24).
set -euo pipefail
cd "$(dirname "$0")/../.."
compiler=${OSPREY_BIN:-$(scripts/osprey-compiler.sh)}
pkg=src/osprey/packages/go_router
mkdir -p target
work=$(mktemp -d target/router.XXXXXX)
trap 'rm -rf "$work"' EXIT
expected=$work/expected
project=$work/project
mkdir "$project"

# Each example gets its own scope. Refuse missing pairs, including a removed example.
awk -v calls="$work/calls" -v expected="$expected" '
    !sub(/^ *\/\/\/ ?/, "") { next }
    /^```osprey$/ && state == 0 {
        n++
        print "void example" n "() {"
        # Delimit each block so a line in the wrong output block also fails the comparison.
        print "  print(\"example " n "\");"
        print "example " n > expected
        state = 1
        next
    }
    /^```output$/ && state == 2 { state = 3; next }
    /^```$/ && state == 1 { print "}"; state = 2; next }
    /^```$/ && state == 3 { state = 0; next }
    /^```/ { exit 1 }
    state == 1 { print }
    state == 3 { print > expected }
    END {
        if (state || n < 14) { print "Expected 14 or more complete router examples" > "/dev/stderr"; exit 1 }
        for (i = 1; i <= n; i++) print "  example" i "();" > calls
    }
' "$pkg/src/go_router.dart" "$pkg/src/path_utils.dart" > "$work/examples"

prepare() {
    # Reuse the suite's dependency list, resolving its relative imports from the scratch project.
    sed -e "s@\\.\\./\\.\\./@../../../src/osprey/packages/@g" -e "s|\"\\.\\./src|\"../../../$pkg/src|g" \
        -e "s/entry = \"main.dart\"/entry = \"$1\"/" "$pkg/tests/osprey.toml" > "$project/osprey.toml"
    {
        if [[ $1 == main.dart ]]; then
            echo "// osprey: flavor=dart"
        else
            echo "// osprey: namespace=router_docs"
            echo "// osprey: module=Examples"
        fi
        grep "^import " "$pkg/tests/main.dart"
        cat "$work/examples"
        if [[ $1 == main.dart ]]; then echo "main() {"; else echo "int examples() {"; fi
        cat "$work/calls"
        if [[ $1 != main.dart ]]; then echo "  return 0;"; fi
        echo "}"
    } > "$project/main.dart"
}

library() {
    prepare entry.ospml
    cat > "$project/entry.ospml" <<'EOF'
namespace router_host
import router_docs::Examples
import dart_core::Errors

run () =
    handle Errors::DartThrow
        raise _ => -1
    try (dartRun Examples::examples) ?: -1
EOF
    cat > "$work/host.c" <<'EOF'
#include "router.h"
int main(void) {
    return osprey_main() || osprey_router_host_run();
}
EOF
}

# Check the source, then verify the emitted program or the exported function.
emit() {
    local target=$1 memory=$2
    echo "go_router examples: $target ($memory)"
    flags=("$project" "--target=$target" "--memory=$memory" --quiet --warnings-as-errors)
    "$compiler" "${flags[@]}" --check
    if [[ $target != wasm32-direct ]]; then
        "$compiler" "${flags[@]}" --llvm > "$work/code.ll"
        if [[ $target == native || $target == wasm32 ]]; then
            test -s "$work/code.ll"
        else
            grep -q '^define .*@osprey_router_host_run(' "$work/code.ll"
        fi
    fi
}

compare() {
    "$@" > "$work/actual"
    diff -u "$expected" "$work/actual"
}

native() {
    local memory
    prepare main.dart
    for memory in gc arc; do
        emit native "$memory"
        "$compiler" "${flags[@]}" --compile -o "$work/docs"
        compare "$work/docs"
        "$compiler" "${flags[@]}" --compile --debug -o "$work/debug"
        compare "$work/debug"
    done
}

# Link the host library directly or run mobile IR with the host runtime on the runner CPU.
call_export() {
    clang -Wno-override-module "$work/host.c" "$@" -lm -ldl -pthread -o "$work/caller"
    compare "$work/caller"
}

archive() {
    emit "$1" arc
    "$compiler" "${flags[@]}" --compile -o "$work/$1.a"
    test -s "$work/$1.a"
    grep -q 'int64_t osprey_router_host_run(void)' "$work/$1.h"
    cp "$work/$1.h" "$work/router.h"
}

android() {
    local runtime="libosprey_runtime_${1//-/_}_arc.a"
    emit "$1" arc
    if "$compiler" "${flags[@]}" --compile -o "$work/$1.a" 2>"$work/error"; then
        test -s "$work/$1.a"
        grep -q 'int64_t osprey_router_host_run(void)' "$work/$1.h"
    else
        # The Mac release lacks Android runtime archives. Still require a real target object.
        grep -Fq "$runtime not found" "$work/error" || { cat "$work/error" >&2; exit 1; }
        echo "$runtime unavailable, checking $1 object and running IR on the host"
        clang -Wno-override-module -target "$2-linux-android24" -c "$work/code.ll" -o "$work/$1.o"
        test -s "$work/$1.o"
    fi
    call_export "$work/code.ll" "$work/macos.a"
}

host() {
    local target suffix=so
    library
    for target in linux-arm64 linux-x64 windows-x64; do
        "$compiler" "$project" --target="$target" --memory=arc --check --quiet --warnings-as-errors
    done
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64)
            suffix=dylib
            archive macos
            call_export "$work/macos.a"
            for target in ios ios-sim; do
                archive "$target"
                call_export "$work/code.ll" "$work/macos.a"
            done
            android android-arm64 aarch64
            android android-x64 x86_64 ;;
        Linux-x86_64) archive linux-x64; call_export "$work/linux-x64.a" ;;
        Linux-aarch64) archive linux-arm64; call_export "$work/linux-arm64.a" ;;
        *) echo "Unsupported Flosprey host" >&2; exit 1 ;;
    esac
    emit python arc
    "$compiler" "${flags[@]}" --compile -o "$work/router.$suffix"
    # The macOS library's install name ends in the compiler's temporary basename.
    if [[ $suffix == dylib ]]; then ln -s router.dylib "$work/library.so"; fi
    DYLD_LIBRARY_PATH="$PWD/$work" call_export "$PWD/$work/router.$suffix"
}

wasm() {
    local target compiler=$compiler
    prepare main.dart
    for target in wasm32 wasm32-direct; do
        if [[ $target == wasm32-direct ]]; then
            cp "$compiler" "$work/osprey"
            cp src/website/wasm/compiler/osprey_runtime_wasm_arc.wasm "$work/"
            compiler=$work/osprey
        fi
        emit "$target" arc
        "$compiler" "${flags[@]}" --compile -o "$work/docs.wasm"
        compare node --input-type=module - "$work/docs.wasm" <<'JS'
import {readFileSync} from 'node:fs';
import {runSource} from './src/website/wasm/compiler/browser-compiler.js';
process.stdout.write(await runSource(readFileSync(process.argv[2])));
JS
    done
}

case "${1:-all}" in
    host) native; host ;;
    wasm) wasm ;;
    all) native; wasm; host ;;
    *) echo "Expected host, wasm or all" >&2; exit 2 ;;
esac
