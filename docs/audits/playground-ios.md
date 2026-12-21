# Mobile Safari compiler regression · 21 December 2026

**Release held.** The [phone browser checks](../specs/flosprey.md) passed on two local candidates. Three independent Flosprey reviews must cover the same candidate. A changed compiler or site requires fresh evidence.

## Reproduction

The deployed build `7e7b64ee` overflowed the worker stack on **every fresh compile** on both simulators. The main thread recovered in these runs. An earlier desktop WebKit test missed the worker failure, and switching tabs after a retry could reuse the fallback. The precompiled starter also appeared healthy.

The Dart lowering pass generated 129 nested handler calls with a lambda at each level. Osprey commits `428a77a4e` and `44c2f1633` share immutable generic bodies and group handlers in order. The candidates also included concurrent compiler work. Identify the binary by its hash.

## [WEB-FLAVORS-IOS] Mobile Safari results

Each run used the Safari app in Apple's iOS Simulator. A local test page drove an unchanged playground iframe. For each flavor it loaded a fresh document, changed only the shared count initializer to 15, clicked Compile & Run, checked both compiled filenames, sampled the canvas for painted pixels and checked its labels. It clicked the painted +1 and Reset controls and counted worker overflow messages independently of the preview. Each cell below applies to **each** candidate.

| Flavor | iPhone 15 Pro · iOS 18.6 | iPhone 17 Pro · iOS 27.0 | Worker overflows |
| --- | --- | --- | --- |
| Dart | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| TypeScript | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| ML | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| Default Osprey | 15 → 16 → 0 | 15 → 16 → 0 | 0 |
| Python | 15 → 16 → 0 | 15 → 16 → 0 | 0 |

## Candidate identity

Both sites used a clean export of Flosprey `8b0e289` with the indicated compiler installed before the website build. The phone runs used local HTTP. Physical hardware and production deployment remain unverified for these binaries.

| Playground revision | SHA-256 of 20-file manifest | SHA-256 of osprey-browser.wasm |
| --- | --- | --- |
| `24b62075305de22d` | `1c603b440b40e5f07d53e01c519106a77a701be2a6f0a568a333ff733edffb0c` | `441270cf35084a9d1cc071d1bb768c62651c79562e109741ee17eb42feb501f6` |
| `dad2ca97087f9c29` | `2daf17e9a8d54713bc75bed586e2456171bf1ac1f7545404bf26590a8ab47243` | `00fec8cd5b79af9f3626aa5a045131b79413b13a39da2e6d295075c7e9a08000` |

Run this from the built site directory in Bash to compare the exact files before reusing any review.

```bash
shasum -a 256 playground.html system.css \
  wasm/{highlight.js,playground-worker.js,playground.js,project.js,wonderous-host.js,wonderous.css,flosprey-bundle.json,tally-starter.wasm} \
  wasm/compiler/{browser-compiler.js,osprey-browser.wasm,osprey_runtime_wasm_arc.wasm,wasi-shim.js} \
  flavors/{ui.dart,tally.dart,tally.ts,TallyMl.ospml,TallyDefault.osp,tally.py} | shasum -a 256
```
