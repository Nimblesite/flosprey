#!/usr/bin/env bash
# [FLUTTER-WASM-HOST] End-to-end test: builds Wonderous for wasm32 (ARC) and drives multi-screen interactions.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
compiler=${1:-$("$repo/scripts/osprey-compiler.sh")}
out=$(mktemp -d "${TMPDIR:-/tmp}/wonderous-wasm-test.XXXXXX")
trap 'rm -rf "$out"' EXIT

"$compiler" "$repo/src/osprey/examples/flosprey_wonderous/wasm" --check --quiet --warnings-as-errors
"$compiler" build "$repo/src/osprey/examples/flosprey_wonderous/wasm" \
    --target=wasm32 --memory=arc --quiet --warnings-as-errors -o "$out/wonderous.wasm"

node - "$out/wonderous.wasm" <<'EOF'
const fs = require("fs");
const assert = require("assert");

const wasmPath = process.argv[2];
const bytes = fs.readFileSync(wasmPath);
const mod = new WebAssembly.Module(bytes);

const exportsList = WebAssembly.Module.exports(mod).map((e) => e.name);
for (const name of ["memory", "_start", "osp_alloc", "osp_release", "osprey_web_dispatch"]) {
  assert(exportsList.includes(name), `missing WASM export: ${name}`);
}

let mem;
const dec = new TextDecoder();
const enc = new TextEncoder();
let lastMeasure = "10000\t12000\t3000";
let cmds = [];
let scheduled = false;
let measureCount = 0;
const files = new Map();
let nextFd = 10;

function readCString(ptr) {
  const buf = new Uint8Array(mem.buffer);
  let end = ptr;
  while (buf[end] !== 0) end++;
  return dec.decode(buf.subarray(ptr, end));
}

const wasi = {
  environ_get: () => 0,
  environ_sizes_get: (c, b) => {
    const v = new DataView(mem.buffer);
    v.setUint32(c, 0, true);
    v.setUint32(b, 0, true);
    return 0;
  },
  fd_prestat_get: (fd, bufPtr) => {
    if (fd !== 3) return 8;
    const v = new DataView(mem.buffer);
    v.setUint8(bufPtr, 0);
    v.setUint32(bufPtr + 4, 1, true);
    return 0;
  },
  fd_prestat_dir_name: (fd, pathPtr) => {
    if (fd !== 3) return 8;
    new Uint8Array(mem.buffer, pathPtr, 1).set(enc.encode("."));
    return 0;
  },
  path_open: (_dfd, _df, _pp, _pl, _of, _rb, _ri, _ff, fdOut) => {
    const fd = nextFd++;
    files.set(fd, { data: enc.encode(lastMeasure), pos: 0 });
    new DataView(mem.buffer).setUint32(fdOut, fd, true);
    return 0;
  },
  fd_read: (fd, iovs, iovsLen, nreadPtr) => {
    const f = files.get(fd);
    if (!f) return 8;
    const v = new DataView(mem.buffer);
    let total = 0;
    for (let i = 0; i < iovsLen; i++) {
      const ptr = v.getUint32(iovs + i * 8, true);
      const len = v.getUint32(iovs + i * 8 + 4, true);
      const n = Math.min(len, f.data.length - f.pos);
      if (n > 0) {
        new Uint8Array(mem.buffer, ptr, n).set(f.data.subarray(f.pos, f.pos + n));
        f.pos += n;
        total += n;
      }
    }
    v.setUint32(nreadPtr, total, true);
    return 0;
  },
  fd_seek: (fd, offset, whence, outPtr) => {
    const f = files.get(fd);
    if (!f) return 8;
    const off = Number(offset);
    f.pos = whence === 0 ? off : whence === 1 ? f.pos + off : f.data.length + off;
    new DataView(mem.buffer).setBigUint64(outPtr, BigInt(f.pos), true);
    return 0;
  },
  fd_fdstat_get: (fd, statPtr) => {
    const v = new DataView(mem.buffer);
    v.setUint8(statPtr, fd === 3 ? 3 : 4);
    v.setUint16(statPtr + 2, 0, true);
    v.setBigUint64(statPtr + 8, 0xffffffffn, true);
    v.setBigUint64(statPtr + 16, 0xffffffffn, true);
    return 0;
  },
  fd_fdstat_set_flags: () => 0,
  fd_close: (fd) => { files.delete(fd); return 0; },
  fd_write: (_fd, iovs, iovsLen, nwritten) => {
    const v = new DataView(mem.buffer);
    let total = 0;
    for (let i = 0; i < iovsLen; i++) total += v.getUint32(iovs + i * 8 + 4, true);
    v.setUint32(nwritten, total, true);
    return 0;
  },
  proc_exit: () => {},
};

const osprey_web = {
  command: (ptr) => {
    const s = readCString(ptr);
    if (s === "B") { cmds = []; return; }
    if (s.startsWith("M\t")) {
      measureCount++;
      const parts = s.split("\t");
      const size = parseFloat(parts[3]) || 14;
      const spacing = parseFloat(parts[4]) || 0;
      const text = parts.slice(5).join("\t");
      const w = text.length * (size * 0.56 + spacing);
      lastMeasure = `${Math.round(w * 1000)}\t${Math.round(size * 0.9 * 1000)}\t${Math.round(size * 0.25 * 1000)}`;
      return;
    }
    cmds.push(s);
  },
  render: (ptr) => { scheduled = readCString(ptr) === "1"; },
};

const inst = new WebAssembly.Instance(mod, { wasi_snapshot_preview1: wasi, osprey_web });
mem = inst.exports.memory;
inst.exports._start();

let ms = 100;
function dispatch(w, h, tapped, x, y, dx, dy, moving) {
  ms += 16;
  const req = [
    Math.round(w * 1000), Math.round(h * 1000), tapped ? 1 : 0,
    Math.round(x * 1000), Math.round(y * 1000), ms,
    Math.round(dx * 1000), Math.round(dy * 1000), moving ? 1 : 0,
  ].join("\t");
  const payload = enc.encode(req + "\0");
  const ptr = Number(inst.exports.osp_alloc(BigInt(payload.length)));
  new Uint8Array(mem.buffer, ptr, payload.length).set(payload);
  const res = Number(inst.exports.osprey_web_dispatch(ptr));
  inst.exports.osp_release(ptr);
  assert(res >= 0, `frame faulted: ${res}`);
  return res;
}

const texts = () => cmds.filter((c) => c.startsWith("T\t")).map((c) => c.split("\t").slice(10).join("\t")).join(" ");
const imageOps = () => cmds.filter((c) => c.startsWith("I\t")).map((c) => {
  const p = c.split("\t");
  return { x: +p[1], y: +p[2], w: +p[3], h: +p[4], asset: p.slice(12).join("\t") };
});
const images = () => imageOps().map((o) => o.asset);

// 1. Initial frame and intro reveal
dispatch(390, 844, false, 0, 0, 0, 0, false);
for (let i = 0; i < 6; i++) dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(measureCount > 0, "expected browser text measurements");
assert(images().length >= 3, `expected home artwork images, got ${images().length}`);
const initialTitle = texts();
assert(initialTitle.length > 0, "expected wonder title text on home");

// 2. Swipe left to advance to next wonder
for (let step = 1; step <= 6; step++) dispatch(390, 844, false, 0, 0, -step * 30, 0, true);
dispatch(390, 844, false, 0, 0, -180, 0, false);
for (let i = 0; i < 15; i++) dispatch(390, 844, false, 0, 0, 0, 0, false);
const nextTitle = texts();
assert(nextTitle !== initialTitle, `swipe left did not switch wonder: still "${nextTitle}"`);

// 3. Open wonder detail by swiping up
for (let step = 1; step <= 5; step++) dispatch(390, 844, false, 0, 0, 0, -step * 45, true);
dispatch(390, 844, false, 0, 0, 0, -225, false);
for (let i = 0; i < 10; i++) dispatch(390, 844, false, 0, 0, 0, 0, false);
const timelineIcon = imageOps().find((o) => o.asset.includes("tab-timeline"));
assert(timelineIcon, `expected wonder detail bottom bar tabs after swipe up, got: ${images().slice(0, 10).join(", ")}`);

// 4. Switch to Timeline tab by tapping the rendered timeline icon
dispatch(390, 844, true, timelineIcon.x + timelineIcon.w / 2, timelineIcon.y + timelineIcon.h / 2, 0, 0, false);
for (let i = 0; i < 10; i++) dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(texts().includes("OPEN GLOBAL TIMELINE"), `expected timeline view, got: ${texts().slice(0, 160)}`);

// 5. Return home via rendered wonder medallion button
const medallion = imageOps().find((o) => o.asset.includes("wonder-button"));
assert(medallion, "expected wonder-button medallion in details nav bar");
dispatch(390, 844, true, medallion.x + medallion.w / 2, medallion.y + medallion.h / 2, 0, 0, false);
for (let i = 0; i < 6; i++) dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(!texts().includes("OPEN GLOBAL TIMELINE"), "expected return to home carousel");

// 6. Memory stability after 60+ frames (should remain well under 32 MB under ARC)
const memMb = mem.buffer.byteLength / 1048576;
assert(memMb < 32, `WASM linear memory grew too large: ${memMb.toFixed(2)} MB`);

console.log(`wasm-wonderous-test: PASS (${(bytes.length / 1024).toFixed(0)} KB wasm, ${memMb.toFixed(2)} MB peak RAM, scheduled=${scheduled})`);
EOF
