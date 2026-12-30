# Mobile Safari compiler audits

## 30 December 2026 · v0.51.2's compiler, and a flex that keeps its factors

The playground live with v0.6.0 overflows the worker stack on every compile; the main thread recovers. Two causes:

- its browser compiler predates v0.51.2 and needs 800–1024 KB for any program;
- `_flexChild` in `rendering.dart` took a sub-list of `List<Widget>` (#22), which made the compiler emit copying code for every widget. That alone needs about 448 KB with v0.51.2's compiler.

The candidate has v0.51.2's compiler, and `_FlexShare` keeps the flex factors as a list of `int`. Every case of `scripts/tests/ios-safari-stack-test.sh` compiles in its 320 KB stack; in a manual run they fit 256 KB and failed at 224 KB.

[WEB-FLAVORS-IOS] results, in the Safari app of Apple's iOS Simulator, by the method below. "15 → 16 → 0" is the painted count after Compile & Run, +1 and Reset.

| Flavor | iPhone 15 Pro · iOS 18.6 | iPhone 17 Pro · iOS 27.0 | Worker overflows |
| --- | --- | --- | --- |
| Dart | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| TypeScript | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| ML | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| Default Osprey | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| Python | 15 → 16 → 0 | 15 → 16 → 0 | 0 |

| Playground revision | SHA-256 of 20-file manifest | SHA-256 of osprey-browser.wasm |
| --- | --- | --- |
| `49e1905b7a6c39bc` | `11e5c2d08040310d1ed77caa60e3ae1cb7b1e6e9d974ab27459105046cdfa32f` | `46aff46eb95ae2107e7596201afe52f35f105c8c31a3107b35269097c2041637` |

The site was built from Flosprey `b297591` and served over local HTTP. No physical iPhone was used.

## 21 December 2026 · the first regression

**Release held.** The [phone browser checks](../specs/flosprey.md) passed on local candidate `fffa032f`. Three independent Flosprey reviews must cover the same candidate. A changed compiler or site requires fresh evidence.

### Reproduction

The deployed build `7e7b64ee` overflowed the worker stack on **every fresh compile** on both simulators. The main thread recovered in these runs. An earlier desktop WebKit test missed the worker failure, and switching tabs after a retry could reuse the fallback. The precompiled starter also appeared healthy.

The Dart lowering pass generated 129 nested handler calls with a lambda at each level. Osprey commits `428a77a4e` and `44c2f1633` share immutable generic bodies and group handlers in order. Commit `6e74d6ce8` also fixed duplicate helpers during entry discovery. The build included concurrent compiler work. Identify the binary by its hash.

### [WEB-FLAVORS-IOS] Mobile Safari results

Each run used the Safari app in Apple's iOS Simulator. A local test page drove an unchanged playground iframe. For each flavor it loaded a fresh document, changed only the shared count initializer to 15, clicked Compile & Run, checked both compiled filenames, sampled the canvas for painted pixels and checked its labels. It clicked the painted +1 and Reset controls and counted worker overflow messages independently of the preview.

| Flavor | iPhone 15 Pro · iOS 18.6 | iPhone 17 Pro · iOS 27.0 | Worker overflows |
| --- | --- | --- | --- |
| Dart | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| TypeScript | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| ML | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| Default Osprey | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| Python | 15 → 16 → 0 | 15 → 16 → 0 | 0 |

### Candidate identity

This site used a clean export of Flosprey `8b0e289` with the indicated compiler installed before the website build. The phone runs used local HTTP. Physical hardware and production deployment remain unverified for this candidate.

| Playground revision | SHA-256 of 20-file manifest | SHA-256 of osprey-browser.wasm |
| --- | --- | --- |
| `a1bfc299f3aa4a52` | `fffa032f54f350c5fb9de10f13ed6775c372c3bdad1c1dc1b174b9703e80b97f` | `83ed9bb24e7f5435cbbf27abab3475d2794720bb21ae34e3e44850c8a4dbf0d6` |

Earlier candidates `1c603b44` and `2daf17e9` are superseded. Both predated the entry discovery fix. Their reviews do not apply to this candidate. The local evidence folder `target/phone-proof/fffa032f/` contains the manifest, both simulator logs and ten screenshots.


Run this from the built site directory in Bash to compare the exact files before reusing any review.

```bash
shasum -a 256 playground.html system.css \
  wasm/{highlight.js,playground-worker.js,playground.js,project.js,wonderous-host.js,wonderous.css,flosprey-bundle.json,tally-starter.wasm} \
  wasm/compiler/{browser-compiler.js,osprey-browser.wasm,osprey_runtime_wasm_arc.wasm,wasi-shim.js} \
  flavors/{ui.dart,tally.dart,tally.ts,TallyMl.ospml,TallyDefault.osp,tally.py} | shasum -a 256
```
