# @osprey/material-color-utilities: licensing and upstream acknowledgement

This package ports part of [material_color_utilities](https://github.com/material-foundation/material-color-utilities/tree/main/dart) 0.13.0, the version Flutter 3.47.4 pins, to Osprey's Dart flavor. material_color_utilities is Apache-2.0 licensed, Copyright 2021 Google LLC. Its copyright, conditions and disclaimer are retained in [LICENSES/material_color_utilities-Apache-2.0.txt](LICENSES/material_color_utilities-Apache-2.0.txt). `lib/` is upstream's `dart/lib` at commit `5d4397af` (the 0.13.0 release), unchanged; `scripts/packages/verify-vendored-upstreams.mjs` checks it byte for byte. Every file in `src/` is an upstream file, keeps its header and states that it was modified (Apache-2.0 §4(b)).

The Osprey implementation is licensed under MIT, Copyright (c) 2026 NIMBLESITE PTY LTD, Australia; see [LICENSE](LICENSE). This does not replace or claim ownership of Google LLC's rights. The cumulative expression is `MIT AND Apache-2.0`. Reproduce this notice with source and binary distributions containing that material. Upstream project names provide acknowledgement and imply no endorsement.

## What was ported, and how it differs

The 16 files `ColorScheme.fromSeed`'s tonal-spot scheme reads, from `MathUtils` to `MaterialDynamicColors`, are upstream's own source. Every one of the 54 roles, every tone rule and every contrast curve is kept, as are the fidelity, monochrome and contrast-level paths, `ToneDeltaPair`, key colors and `TonalPalette.fromList`. Each change is marked in the file with its issue. `tests/main.dart` is plain Dart against upstream's API: `scripts/stock-flutter/material-color-oracle.sh` runs it on upstream 0.13.0 in the Dart VM and writes `tests/expected_output.txt`, and the Osprey build prints those lines byte for byte (9 seeds × light and dark × 5 contrast levels × 54 roles, 392 `HctSolver.solveToInt` requests, and `Hct`, `Cam16`, `TonalPalette`, `Contrast`, `DislikeAnalyzer`, `ColorUtils`, `MathUtils` and `ViewingConditions` spot checks).

What the released Osprey 0.51.2 compiler still needs written differently:

| Upstream | Here | Why |
| --- | --- | --- |
| `lib/<dir>/<name>.dart` | `src/<name>_lib.dart`, one flat folder | Keeps flat module naming across the package's `dart_sources` |
| Untyped `static const` tables (`_srgbToXyz`, `_criticalPlanes`, …) | the same tables with their `List<double>` / `List<List<double>>` type written | Explicit element types on nested constant tables |
| Instance-field caches: `Cam16._viewedArray`, `DynamicColor._hctCache`, `KeyColor._chromaCache` | none; each answer is computed when asked | Avoids mutable cache stores leaking into pure callers |
| `ListEquality().equals(asList, other.asList)` from `package:collection` | `_listEquals(asList, other.asList)`: the same length, then the same ints in the same order | `package:collection` has no Osprey build ([FLAVOR-DART-FLUTTER-PORT-MATRIX]) |
| `class SchemeTonalSpot extends DynamicScheme` | capitalized `SchemeTonalSpot(...)` function returning `DynamicScheme` | [osprey#706](https://github.com/Nimblesite/osprey/issues/706): cross-library `extends` with `super` parameters |
| Two tone closures reaching `HctSolver` (`secondaryContainer`, `tertiaryContainer`) | the same bodies inside `attempt`, read back by `_withoutArith` | Checked integer arithmetic in `HctSolver` performs `Arith.overflow` |

Faults Dart never raises here: Osprey checks arithmetic and list indexing. `ColorScheme.fromSeed` handles `ArithFault` with `attempt` and falls back to the Material 3 baseline. The `DartThrow` that list indexing performs reaches each host, which handles it.

Upstream leaves many members without `///` comments, so `src/osprey/packages/material_color_utilities`'s `--check` line remains in `scripts/known-failures.txt`.
