# @osprey/material-color-utilities: licensing and upstream acknowledgement

This package ports part of [material_color_utilities](https://github.com/material-foundation/material-color-utilities/tree/main/dart) 0.13.0, the version Flutter 3.47.4 pins, to Osprey's Dart flavor. material_color_utilities is Apache-2.0 licensed, Copyright 2021 Google LLC. Its copyright, conditions and disclaimer are retained in [LICENSES/material_color_utilities-Apache-2.0.txt](LICENSES/material_color_utilities-Apache-2.0.txt). Every file in `src/` keeps the upstream header and states that it was modified (Apache-2.0 §4(b)).

The Osprey implementation is licensed under MIT, Copyright (c) 2026 NIMBLESITE PTY LTD, Australia; see [LICENSE](LICENSE). This does not replace or claim ownership of Google LLC's rights. The cumulative expression is `MIT AND Apache-2.0`. Reproduce this notice with source and binary distributions containing that material. Upstream project names provide acknowledgement and imply no endorsement.

## What was ported, and how it differs

Only what Flutter's `ColorScheme.fromSeed` reads for its default tonal-spot scheme: `MathUtils`, `ColorUtils`, `ViewingConditions`, `Cam16`, `HctSolver`, `Hct`, `Contrast`, `ContrastCurve`, `TonalPalette`, `SchemeTonalSpot`, `DynamicColor`'s tone rules and the Material 3 roles `ColorScheme` holds. Given the same seed, every role comes out as the same ARGB integer as upstream's, at contrast levels -1 to 1, and `HctSolver.solveToInt` matches upstream's over 14 hues, 4 chromas and 7 tones, including out-of-gamut requests. `tests/expected_output.txt` is upstream's own output for the suite's calls. The logic follows upstream line by line, except where the released Osprey compiler needs another spelling:

| Upstream | Here | Why |
| --- | --- | --- |
| `x.round()`, `x.floor()`, `x.ceil()` as `int` | `MathUtils.roundToInt`, `floorToInt`, `ceilToInt` | [osprey#710](https://github.com/Nimblesite/osprey/issues/710) |
| `i.toDouble()`, `pow(...).toDouble()` | `toFloat(i)`; `pow` already gives a `double` | [osprey#710](https://github.com/Nimblesite/osprey/issues/710) |
| `pi` from `dart:math` | `MathUtils.pi` | [osprey#710](https://github.com/Nimblesite/osprey/issues/710) |
| `import 'dart:math' as math` | the unprefixed import | prefixed `dart:` imports are not supported |
| `if … else if …` chains of `return`s | separate `if`s | [osprey#713](https://github.com/Nimblesite/osprey/issues/713) |
| Static `DynamicColor` fields holding closures | the enum `MaterialDynamicColors` and the extension `DynamicColorRole`, one switch per closure | static closure fields and enum methods with parameters are not lowered |
| `DynamicColor.background` returning `null` | `background` returning the role itself | a nullable enum is not promoted by `== null` |
| `DynamicScheme` plus `SchemeTonalSpot extends DynamicScheme` | `SchemeTonalSpot` alone, its palettes as getters | super-parameter constructors are not lowered |
| `Hct`'s late fields and setters | final fields, no setters | constructor bodies are not lowered; nothing sets them |
| `MathUtils.signum` returning `int` | returning `double` | `int` times `double` does not mix |
| `List<double>` vectors and `List<List<double>>` matrices | `Vector3`, and `Vector3.times` for each matrix product; `listGet` for the critical-plane table | an index read performs `DartThrow`, which then reaches every app that builds a `ColorScheme` (the leak of [osprey#703](https://github.com/Nimblesite/osprey/issues/703)) |
| `<<` and `>>` by 24, 16 and 8 | `*` and `~/` by 2^24, 2^16 and 2^8 | a shift performs `DartThrow` for a negative count, with the same leak |
| `for` loops that reassign locals | recursion: `HueSegment` and `HuedPoint` carry the bisection's loop variables, parameters the Newton iteration's | [osprey#715](https://github.com/Nimblesite/osprey/issues/715) |
| `n.isEven` | `n % 2 == 0` | `isEven` is not available |
| `%` that never fails in Dart | checked arithmetic, which `ColorScheme.fromSeed` handles with `attempt` | [FLAVOR-DART-ARITH](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0057-DartFlavorSyntax.md) |
| The `DynamicColor` and `TonalPalette` caches | none | they only save time |
| `ToneDeltaPair`, `TonePolarity`, `Contrast.lighterUnsafe` and `darkerUnsafe` | their one use written out: the pair of `primary` and `primaryContainer` | less code |
| The CAM16 adaptation and delinearization, written out three and two times | `Cam16.adapted` and `ColorUtils.trueDelinearized` | duplication |

Code paths a tonal-spot scheme at contrast level 0 never takes (other variants, fidelity and monochrome tones, `secondBackground`, key colors, `TonalPalette.fromList`) are left out.
