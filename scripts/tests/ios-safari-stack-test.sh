#!/usr/bin/env bash
# [FLUTTER-WASM-HOST] [WEB-FLAVORS] Proves the browser compiler and runtime fit inside iOS Safari/Chrome's 512 KB
# WebKit Web Worker stack across all 5 syntax flavors, edited ui.dart, and standalone Dart using Apple's Safari `jsc`.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
site=${1:-"$repo/target/website"}
jsc="/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc"

if [ ! -x "$jsc" ]; then
    echo "ios-safari-stack-test: skipped (Apple JavaScriptCore jsc not present on this OS)"
    exit 0
fi

for req in "$site/wasm/compiler/osprey-browser.wasm" "$site/wasm/compiler/osprey_runtime_wasm_arc.wasm" \
           "$site/wasm/flosprey-bundle.json" "$site/wasm/tally-starter.wasm" "$site/wasm/wonderous.wasm"; do
    [ -f "$req" ] || { echo "Missing built site asset: $req (run scripts/website/build.sh first)" >&2; exit 1; }
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/ios-safari-stack.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

# Pre-build exact projectSpec inputs for all 5 flavors + edited ui.dart + standalone Dart using the built site's project.js.
node --input-type=module - "$site" "$tmp/cases.json" <<'NODE'
import fs from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";

const [, , site, outPath] = process.argv;
const { projectSpec } = await import(pathToFileURL(path.resolve(site, "wasm/project.js")).href);
const bundle = JSON.parse(fs.readFileSync(path.join(site, "wasm/flosprey-bundle.json"), "utf8"));
const ui = fs.readFileSync(path.join(site, "flavors/ui.dart"), "utf8");
const editedUi = ui.replace("int count = 0;", "int count = 15;");
const standalone = `import 'package:flutter/material.dart';
class Counter extends StatefulWidget {
  const Counter({super.key});
  @override
  State<Counter> createState() => _CounterState();
}
class _CounterState extends State<Counter> {
  int count = 5;
  @override
  Widget build(BuildContext _c) => Column(mainAxisSize: MainAxisSize.min, children: [
    Text('$count taps'),
    ElevatedButton(onPressed: () => setState(() { count = count + 1; }), child: const Text('+1')),
  ]);
}
void main() => runApp(MaterialApp(home: Scaffold(body: Center(child: const Counter()))));`;

const specs = [
  ["dart", "flavors/tally.dart", 0, editedUi],
  ["ts", "flavors/tally.ts", 1, editedUi],
  ["ml", "flavors/TallyMl.ospml", 2, editedUi],
  ["osp", "flavors/TallyDefault.osp", 3, editedUi],
  ["py", "flavors/tally.py", 4, editedUi],
].map(([name, file, slot, bridge]) => {
  const src = fs.readFileSync(path.join(site, file), "utf8");
  const spec = projectSpec(bundle.manifest, bundle.files, file, src, bridge);
  return { name, slot, manifest: spec.manifest, files: spec.files };
});

const standaloneSpec = projectSpec(bundle.manifest, bundle.files, "flavors/tally.dart", standalone, "");
specs.push({ name: "standalone-dart", slot: 0, manifest: standaloneSpec.manifest, files: standaloneSpec.files });

fs.writeFileSync(outPath, JSON.stringify(specs));
NODE

cat > "$tmp/check.js" <<'JS'
function utf8Encode(str) {
  const out = [];
  for (let i = 0; i < str.length; i++) {
    let c = str.charCodeAt(i);
    if (c < 0x80) out.push(c);
    else if (c < 0x800) out.push(0xc0 | (c >> 6), 0x80 | (c & 0x3f));
    else if (c >= 0xd800 && c <= 0xdbff && i + 1 < str.length) {
      const c2 = str.charCodeAt(++i);
      const cp = 0x10000 + (((c & 0x3ff) << 10) | (c2 & 0x3ff));
      out.push(0xf0 | (cp >> 18), 0x80 | ((cp >> 12) & 0x3f), 0x80 | ((cp >> 6) & 0x3f), 0x80 | (cp & 0x3f));
    } else out.push(0xe0 | (c >> 12), 0x80 | ((c >> 6) & 0x3f), 0x80 | (c & 0x3f));
  }
  return new Uint8Array(out);
}
function utf8Decode(u8) {
  let s = "";
  for (let i = 0; i < u8.length; i++) s += String.fromCharCode(u8[i]);
  return s;
}
function runWasi(mod, stdinBytes, extraImports) {
  let mem, consumed = 0, outChunks = [], errText = "";
  const wasi = new Proxy({
    fd_read: (fd, iovs, count, out) => {
      if (fd !== 0) return 8;
      const dv = new DataView(mem.buffer), b = new Uint8Array(mem.buffer), start = consumed;
      for (let i = 0; i < count && consumed < stdinBytes.length; i++) {
        const ptr = dv.getUint32(iovs + i * 8, true), len = dv.getUint32(iovs + i * 8 + 4, true);
        const chunk = stdinBytes.subarray(consumed, consumed + len); b.set(chunk, ptr); consumed += chunk.length;
      }
      dv.setUint32(out, consumed - start, true); return 0;
    },
    fd_write: (fd, iovs, len, nwritten) => {
      const dv = new DataView(mem.buffer), b = new Uint8Array(mem.buffer); let w = 0;
      for (let i = 0; i < len; i++) {
        const ptr = dv.getUint32(iovs + i * 8, true), l = dv.getUint32(iovs + i * 8 + 4, true);
        if (fd === 1) outChunks.push(b.slice(ptr, ptr + l));
        else errText += utf8Decode(b.subarray(ptr, ptr + l));
        w += l;
      }
      dv.setUint32(nwritten, w, true); return 0;
    },
    environ_sizes_get: (c, b) => { const dv = new DataView(mem.buffer); dv.setUint32(c,0,true); dv.setUint32(b,0,true); return 0; },
    args_sizes_get: (c, b) => { const dv = new DataView(mem.buffer); dv.setUint32(c,0,true); dv.setUint32(b,0,true); return 0; },
    environ_get: () => 0, args_get: () => 0, fd_close: () => 0, fd_seek: () => 0,
    fd_fdstat_get: () => 0, fd_fdstat_set_flags: () => 0, fd_prestat_get: () => 8,
    clock_time_get: (_a,_b,p) => { new DataView(mem.buffer).setBigUint64(p, 0n, true); return 0; },
    random_get: (p, l) => { const b = new Uint8Array(mem.buffer, p, l); for(let i=0;i<l;i++) b[i]=i&255; return 0; },
    proc_exit: (c) => { if (c !== 0) throw new Error("EXIT:" + c + " " + errText.slice(0, 200)); }
  }, { get: (t, k) => t[k] || (() => 52) });
  const inst = new WebAssembly.Instance(mod, { ...(extraImports || {}), wasi_snapshot_preview1: wasi });
  mem = inst.exports.memory;
  inst.exports._start();
  let total = 0;
  for (const c of outChunks) total += c.length;
  const out = new Uint8Array(total);
  let off = 0;
  for (const c of outChunks) { out.set(c, off); off += c.length; }
  return { inst, out };
}
function runAppFrames(wasmBytes, label, w, h, slots) {
  const mod = new WebAssembly.Module(wasmBytes);
  let ops = 0;
  const { inst } = runWasi(mod, new Uint8Array(0), {
    osprey_web: { command: () => { ops++; return 0n; }, render: () => 0n }
  });
  const mem = inst.exports.memory;
  for (const slot of slots) {
    ops = 0;
    const d = utf8Encode(`${w * 1000}\t${h * 1000}\t0\t0\t0\t120\t0\t0\t0\t${slot}\0`);
    const ptr = Number(inst.exports.osp_alloc(BigInt(d.length)));
    new Uint8Array(mem.buffer, ptr, d.length).set(d);
    const r = Number(inst.exports.osprey_web_dispatch(ptr));
    inst.exports.osp_release(ptr);
    if (r < 0 || ops === 0) throw new Error(`${label} slot ${slot} failed: r=${r} ops=${ops}`);
  }
  return ops;
}

const mode = arguments[0];
const site = arguments[1];
if (mode === "apps") {
  runAppFrames(readFile(`${site}/wasm/tally-starter.wasm`, "binary"), "tally-starter", 320, 300, [0, 1, 2, 3, 4]);
  print("PASS 384KB: tally-starter.wasm (5 flavors)");
  runAppFrames(readFile(`${site}/wasm/wonderous.wasm`, "binary"), "wonderous", 390, 844, [0]);
  print("PASS 384KB: wonderous.wasm");
} else if (mode === "compiler") {
  const cases = JSON.parse(readFile(arguments[2]));
  const compMod = new WebAssembly.Module(readFile(`${site}/wasm/compiler/osprey-browser.wasm`, "binary"));
  const rtBytes = readFile(`${site}/wasm/compiler/osprey_runtime_wasm_arc.wasm`, "binary");
  for (const item of cases) {
    const textBytes = utf8Encode("project.json\n" + JSON.stringify([item.manifest, item.files]));
    const stdin = new Uint8Array(4 + rtBytes.length + textBytes.length);
    new DataView(stdin.buffer).setUint32(0, rtBytes.length, true);
    stdin.set(rtBytes, 4);
    stdin.set(textBytes, 4 + rtBytes.length);
    const { out } = runWasi(compMod, stdin);
    if (out.length < 10000) throw new Error(`${item.name}: tiny output ${out.length}`);
    const ops = runAppFrames(out, item.name, 320, 300, [item.slot]);
    print(`PASS 320KB: ${item.name} -> ${out.length}B guest, ${ops} ops`);
  }
}
JS

echo "==> Checking tally-starter.wasm & wonderous.wasm under 384 KB Apple Safari JSC stack"
"$jsc" --maxPerThreadStackUsage=393216 "$tmp/check.js" -- apps "$site"

echo "==> Checking osprey-browser.wasm compiles all 5 flavors + standalone Dart under 320 KB Apple Safari JSC stack (iOS 27 Worker headroom)"
"$jsc" --maxPerThreadStackUsage=327680 "$tmp/check.js" -- compiler "$site" "$tmp/cases.json"

echo "ios-safari-stack-test: ALL PASS!"
