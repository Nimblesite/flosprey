#!/usr/bin/env bash
# [FLUTTER-RENDERER-FIDELITY] Builds the Osprey + FerroUI C ABI fidelity comparer into <out> (default: target/fidelity/compare).
# Uses libferroui_capi at FERROUI_CAPI_PREFIX (fetched via scripts/fetch-ferroui-capi.sh if unset) and compiles the tiny C11
# pixel-buffer helper buf.c. Zero Rust, zero Python.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
out=${1:-$repo/target/fidelity/compare}
mkdir -p "$(dirname "$out")"
out=$(cd "$(dirname "$out")" && pwd)/$(basename "$out")
compiler=${OSPREY_BIN:-$("$repo/scripts/osprey-compiler.sh")}
if [ -n "${FERROUI_CAPI_PREFIX:-}" ]; then
    prefix=$FERROUI_CAPI_PREFIX
elif [ -x "$repo/scripts/fetch-ferroui-capi.sh" ]; then
    prefix=$("$repo/scripts/fetch-ferroui-capi.sh")
else
    prefix=$("$repo/scripts/ferroui.sh")
fi
build_dir=$(dirname "$out")/.compare-build
mkdir -p "$build_dir"

"${CC:-cc}" -std=c11 -O2 -Wall -Wextra -Werror -pedantic -c "$here/buf.c" -o "$build_dir/buf.o"
ar rcs "$build_dir/libcmp_buf.a" "$build_dir/buf.o"

LIBRARY_PATH="$prefix/lib:$build_dir${LIBRARY_PATH:+:$LIBRARY_PATH}" \
    "$compiler" build "$here" --memory=arc --quiet --no-warnings -o "$out.bin"

cat > "$out" <<EOF
#!/usr/bin/env bash
export DYLD_LIBRARY_PATH="$prefix/lib\${DYLD_LIBRARY_PATH:+:\$DYLD_LIBRARY_PATH}"
export LD_LIBRARY_PATH="$prefix/lib\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
exec "$out.bin" "\$@"
EOF
chmod +x "$out"
echo "$out"
