#!/usr/bin/env bash
# [FLUTTER-WASM-HOST] End-to-end test: builds Wonderous and the 5-flavor tally for wasm32 (ARC) and drives interactions.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
compiler=${1:-$("$repo/scripts/osprey-compiler.sh")}
out=$(mktemp -d "${TMPDIR:-/tmp}/flosprey-wasm-test.XXXXXX")
trap 'rm -rf "$out"' EXIT

"$compiler" "$repo/src/osprey/examples/flosprey_wonderous/wasm" --check --quiet --warnings-as-errors
"$compiler" build "$repo/src/osprey/examples/flosprey_wonderous/wasm" \
    --target=wasm32 --memory=arc --quiet --warnings-as-errors -o "$out/wonderous.wasm"

"$compiler" "$repo/src/website" --check --quiet --warnings-as-errors
"$compiler" build "$repo/src/website" \
    --target=wasm32 --memory=arc --quiet --warnings-as-errors -o "$out/flavors.wasm"

cp "$repo/src/website/wasm/wonderous-host.js" "$out/host.mjs"
node --input-type=module - "$out/host.mjs" <<'EOF'
// The site's pointer handling, on a canvas that only keeps its listeners: what each event sends to the app.
import assert from "node:assert";
globalThis.document = { querySelectorAll: () => [] };
const { listenToPointer } = await import(process.argv[2]);

function sent(...events) {
  const listeners = {}, calls = [];
  const canvas = { addEventListener: (name, run) => { listeners[name] = run; }, setPointerCapture() {} };
  listenToPointer(canvas, (e) => e, (...call) => calls.push(call));
  for (const [name, x, y] of events) listeners[`pointer${name}`]({ x, y, pointerId: 1 });
  return calls;
}
const drag = (dx, dy, moving) => [false, 0, 0, dx, dy, moving];
assert.deepEqual(sent(["down", 10, 10], ["move", 15, 10], ["up", 16, 11]), [[true, 16, 11, 0, 0, false]]);
assert.deepEqual(sent(["down", 10, 10], ["move", 10, 28], ["up", 10, 40]), [drag(0, 18, true), drag(0, 30, false)]);
assert.deepEqual(sent(["down", 0, 0], ["move", 0, -40], ["cancel"], ["move", 9, 9], ["up", 9, 9]), [drag(0, -40, true), drag(0, -40, false)]);
assert.deepEqual(sent(["down", 0, 0], ["cancel"], ["up", 0, 0]), []);
assert.deepEqual(sent(["move", 50, 0], ["up", 50, 0], ["cancel"]), []);
EOF

node - "$out/wonderous.wasm" "$out/flavors.wasm" <<'EOF'
const fs = require("fs");
const assert = require("assert");

function bootWasm(wasmPath) {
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
      v.setUint32(c, 0, true); v.setUint32(b, 0, true);
      return 0;
    },
    fd_prestat_get: (fd, bufPtr) => {
      if (fd !== 3) return 8;
      const v = new DataView(mem.buffer);
      v.setUint8(bufPtr, 0); v.setUint32(bufPtr + 4, 1, true);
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
          f.pos += n; total += n;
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
  const dispatch = (w, h, tapped, x, y, dx, dy, moving, flavor = 0) => {
    ms += 16;
    const req = [
      Math.round(w * 1000), Math.round(h * 1000), tapped ? 1 : 0,
      Math.round(x * 1000), Math.round(y * 1000), ms,
      Math.round(dx * 1000), Math.round(dy * 1000), moving ? 1 : 0, flavor,
    ].join("\t");
    const payload = enc.encode(`${req}\0`);
    const ptr = Number(inst.exports.osp_alloc(BigInt(payload.length)));
    new Uint8Array(mem.buffer, ptr, payload.length).set(payload);
    const res = Number(inst.exports.osprey_web_dispatch(ptr));
    inst.exports.osp_release(ptr);
    assert(res >= 0, `frame faulted: ${res}`);
    return res;
  };
  const textOps = () => cmds.filter((c) => c.startsWith("T\t")).map((c) => {
    const p = c.split("\t");
    return { x: +p[1], y: +p[2], size: +p[3], text: p.slice(10).join("\t") };
  });
  const texts = () => textOps().map((t) => t.text).join(" ");
  const imageOps = () => cmds.filter((c) => c.startsWith("I\t")).map((c) => {
    const p = c.split("\t");
    return { x: +p[1], y: +p[2], w: +p[3], h: +p[4], asset: p.slice(12).join("\t") };
  });
  return {
    bytes, dispatch, textOps, texts, imageOps,
    measures: () => measureCount,
    scheduled: () => scheduled,
    memMb: () => mem.buffer.byteLength / 1048576,
  };
}

// ── 1. Wonderous WASM multi-screen verification ──────────────────────────────
const w = bootWasm(process.argv[2]);
w.dispatch(390, 844, false, 0, 0, 0, 0, false);
for (let i = 0; i < 6; i++) w.dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(w.measures() > 0, "expected browser text measurements");
assert(w.imageOps().length >= 3, `expected home artwork images, got ${w.imageOps().length}`);
const initialTitle = w.texts();
assert(initialTitle.length > 0, "expected wonder title text on home");

for (let s = 1; s <= 6; s++) w.dispatch(390, 844, false, 0, 0, -s * 30, 0, true);
w.dispatch(390, 844, false, 0, 0, -180, 0, false);
for (let i = 0; i < 15; i++) w.dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(w.texts() !== initialTitle, `swipe left did not switch wonder: still "${w.texts()}"`);

for (let s = 1; s <= 5; s++) w.dispatch(390, 844, false, 0, 0, 0, -s * 45, true);
w.dispatch(390, 844, false, 0, 0, 0, -225, false);
for (let i = 0; i < 10; i++) w.dispatch(390, 844, false, 0, 0, 0, 0, false);
const timelineIcon = w.imageOps().find((o) => o.asset.includes("tab-timeline"));
assert(timelineIcon, "expected wonder detail bottom bar tabs after swipe up");

w.dispatch(390, 844, true, timelineIcon.x + timelineIcon.w / 2, timelineIcon.y + timelineIcon.h / 2, 0, 0, false);
for (let i = 0; i < 10; i++) w.dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(w.texts().includes("OPEN GLOBAL TIMELINE"), `expected timeline view, got: ${w.texts().slice(0, 160)}`);

const medallion = w.imageOps().find((o) => o.asset.includes("wonder-button"));
assert(medallion, "expected wonder-button medallion in details nav bar");
w.dispatch(390, 844, true, medallion.x + medallion.w / 2, medallion.y + medallion.h / 2, 0, 0, false);
for (let i = 0; i < 6; i++) w.dispatch(390, 844, false, 0, 0, 0, 0, false);
assert(!w.texts().includes("OPEN GLOBAL TIMELINE"), "expected return to home carousel");
assert(w.memMb() < 32, `Wonderous WASM RAM grew too large: ${w.memMb().toFixed(2)} MB`);

// ── 2. Five-flavor Tally WASM identical-UI & independent-state verification ──
const f = bootWasm(process.argv[3]);
const flavors = ["DART", "TYPESCRIPT", "ML", "DEFAULT", "PYTHON"];
f.dispatch(320, 300, false, 0, 0, 0, 0, false, 0);
const dartInitialOps = JSON.stringify(f.textOps());
for (let id = 0; id < flavors.length; id++) {
  f.dispatch(320, 300, false, 0, 0, 0, 0, false, id);
  assert.strictEqual(JSON.stringify(f.textOps()), dartInitialOps, `${flavors[id]} UI does not match Dart UI: ${f.texts()}`);
  assert(f.texts().includes("0 taps"), `${flavors[id]} initial render failed: ${f.texts()}`);
  const plus = f.textOps().find((t) => t.text === "+1");
  const reset = f.textOps().find((t) => t.text === "Reset");
  assert(plus && reset, `${flavors[id]} missing +1/Reset buttons`);
  f.dispatch(320, 300, true, plus.x + 8, plus.y + 8, 0, 0, false, id);
  assert(f.texts().includes("1 tap"), `${flavors[id]} after +1 expected '1 tap', got: ${f.texts()}`);
  f.dispatch(320, 300, true, plus.x + 8, plus.y + 8, 0, 0, false, id);
  assert(f.texts().includes("2 taps"), `${flavors[id]} after 2nd +1 expected '2 taps', got: ${f.texts()}`);
  if (id === 0) {
    // Leave Dart at 2 taps to verify switching to TypeScript starts fresh at 0 taps.
    continue;
  }
  f.dispatch(320, 300, true, reset.x + 12, reset.y + 8, 0, 0, false, id);
  assert(f.texts().includes("0 taps"), `${flavors[id]} after Reset expected '0 taps', got: ${f.texts()}`);
}
f.dispatch(320, 300, false, 0, 0, 0, 0, false, 0);
assert(f.texts().includes("2 taps"), `Dart state was not preserved across flavor switches: ${f.texts()}`);
assert(f.memMb() < 32, `Flavors WASM RAM grew too large: ${f.memMb().toFixed(2)} MB`);

console.log(`wasm-site-test: PASS (wonderous ${(w.bytes.length / 1024).toFixed(0)} KB, flavors ${(f.bytes.length / 1024).toFixed(0)} KB)`);
EOF
