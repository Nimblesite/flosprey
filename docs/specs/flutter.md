# Flutter on Osprey

The Dart flavor that compiles these packages is specified in [osprey's spec 0057](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0057-DartFlavorSyntax.md). This file specifies the Flutter port built on it.

## Foundational Flutter port — [FLAVOR-DART-FLUTTER]

Package `@osprey/flutter` (`src/osprey/packages/flutter/`) ports enough of Flutter's foundational layers in Dart-flavor Osprey to build, lay out, render, and interactively drive a basic Flutter application (e.g., the Flutter counter app), following `@osprey/native`'s host-independent immutable frame and control-ordinal dispatch model:

- **[FLAVOR-DART-FLUTTER-FOUNDATION]** `src/foundation.dart`: `Key` (`ValueKey`, `UniqueKey`, `NoKey`), `VoidCallback`, `ValueChanged<T>`, `DiagnosticLevel`, immutable state transitions.
- **[FLAVOR-DART-FLUTTER-PAINTING]** `src/painting.dart`: `Color` (`Color.fromARGB`, `Colors` palette), `Offset`, `Size`, `Rect`, `EdgeInsets` (`all`, `symmetric`, `only`, `zero`), `FontWeight`, `TextStyle`, `Alignment`, `MainAxisAlignment`, `CrossAxisAlignment`, `Axis`, `BoxConstraints` (`tight`, `loose`, `constrain`).
- **[FLAVOR-DART-FLUTTER-RENDERING]** `src/rendering.dart`: `DrawOp` canvas commands (`DrawRect`, `DrawCircle`, `DrawText` — `dart:ui` Canvas), `RenderNode` layout tree, `layoutWidget` box layout engine, `paintRenderTree` canvas painter and `mapDrawOps` host sink. `src/gestures.dart` holds `tapRenderTree`, which finds the widget under a pointer and fires its callback where the widget is matched ([FLAVOR-DART-FIELD-ROWS]). Hosts draw the frame's display list ([FLUTTER-RENDERER]) and forward raw `(x, y, down)` touches and viewport resizes — zero host widget mapping.
- **[FLAVOR-DART-FLUTTER-WIDGETS]** `src/widgets.dart`: `BuildContext`, `IconData`, `Icons`, `Widget` algebraic sum type (`Text`, `Icon`, `Center`, `Padding`, `SizedBox`, `Container`, `Column`, `Row`, `ElevatedButton`, `FloatingActionButton`, `AppBar`, `Scaffold`, `MaterialApp`, `Builder`), `FlutterApp<S>` / `runApp` session runner with control-ordinal tap dispatch (`Result`-checked, never panicking) and frame rebuilds.
- **[FLAVOR-DART-FLUTTER-MATERIAL]** `src/material.dart`: `ColorScheme`, `ThemeData` (`light`, `dark`), Material widget constructors and re-exports matching `package:flutter/material.dart`. `runApp(app)` draws one frame on `RootBinding`, a `ChangeNotifier` the host scopes with `RootBinding_scope`: it lays the app out on the surface the host set (`setSurface`), delivers the tap the host reported (`setPointer`) and paints; the host reads the frame with `frameOps()`. An app's `void main() { runApp(const MyApp()); }` is the standard Flutter entry and the host calls it once per event.

## Renderer — [FLUTTER-RENDERER]

Flutter frames are drawn by [FerroUI](https://github.com/wieslawsoltes/FerroUI) with its ProGPU renderer: pure Rust, no Skia, on Metal, Vulkan, Direct3D 12, OpenGL ES and WebGPU, for macOS, Windows, Linux, iOS, Android and the web. No Dart VM and no Flutter engine run.

- **[FLUTTER-RENDERER-DISPLAY-LIST]** `paintRenderTree` emits one display list per frame whose commands follow `dart:ui`'s `Canvas`: rects, rounded rects, ovals, paths, paragraphs, images, clips, transforms, save layers, shadows and gradients. A command has exactly one mapping onto ProGPU's drawing context; a command the host cannot draw refuses the frame with a reason, and the last good frame stays on screen.
- **[FLUTTER-RENDERER-HOST]** One host drives FerroUI through `@osprey/ferroui` and `libferroui_capi` at the FerroUI pin of the released Osprey. It owns the surface, the clock and input; it never decides what a widget means.
- **[FLUTTER-RENDERER-TEXT]** Paragraphs are shaped and drawn by ProGPU's shaper with Flutter's default fonts (Roboto on Material, the platform font on Cupertino), laid out by Flutter's rules for line height, baseline and ellipsis.
- **[FLUTTER-RENDERER-FIDELITY]** Each fixture is drawn twice, by stock Flutter at the pinned SDK and by Osprey through ProGPU, at the same size, device pixel ratio and fonts. The frames pass when at least 99.5% of pixels lie within ΔE 2 (CIEDE2000) of the reference and no glyph's box is off by more than half a logical pixel. `make _fidelity` runs every fixture and writes the two frames and their difference image.
- **[FLUTTER-RENDERER-EXIT]** The renderer stays only while it looks like Flutter. If ProGPU misses the fidelity gate on the counter, divider and Bookstore fixtures and closing the gap means rewriting ProGPU itself, FerroUI's Skia backend is measured on the same gate. If both miss it, FerroUI is dropped and the renderer is chosen again.

## Flutter testing library — [FLAVOR-DART-FLUTTER-TEST]

Package `@osprey/flutter-test` (`src/osprey/packages/flutter_test/`) ports Flutter's `flutter_test` widget testing framework to Dart-flavor Osprey, driven directly against `@osprey/flutter`'s `layoutWidget`, `paintRenderTree`, and `hitTestRenderTree`:

- **[FLAVOR-DART-FLUTTER-TEST-FINDERS]** `src/finders.dart`: `Finder` sum type and `find` constructors (`findText`, `findTextContaining`, `findByKind`, `findByTooltip`, `findByIcon`, `findDescendant`, `findAt`, `findFirst`, `findLast`) plus `findNodes(RenderNode, Finder) -> List<RenderNode>`.
- **[FLAVOR-DART-FLUTTER-TEST-MATCHERS]** `src/matchers.dart`: `WidgetMatcher` (`findsNothing`, `findsOneWidget`, `findsNWidgets`, `findsWidgets`, `findsAtLeastNWidgets`), `expectFinder` returning `Result<Unit, String>`, plus geometry/value assertion helpers (`expectInt`, `expectDouble`, `expectString`, `expectSize`, `expectOffset`).
- **[FLAVOR-DART-FLUTTER-TEST-TESTER]** `src/widget_tester.dart`: `WidgetTester<S, A>` supporting `pumpWidget`, `pump`, `tap(Finder)`, `tapAt(Offset)`, `setSurfaceSize(Size)`, `getSize(Finder)`, `getTopLeft(Finder)`, `getCenter(Finder)`, `getBottomRight(Finder)`, `paintOps()`, and `testWidgets` runner reporting pass/fail counts with zero panics ([FAILURE-EXPLICIT]).
- **[FLAVOR-DART-FLUTTER-TEST-WIDGETS]** Ported widget test suites under `src/osprey/packages/flutter_test/tests/` covering `Text`, `Padding`, `Center`, `SizedBox`, `Container`, `Column`, `Row`, `Icon`, `ElevatedButton`, `FloatingActionButton`, `AppBar`, `Scaffold`, and `MaterialApp`, running under both GC and ARC.

## Vendored upstream packages — [FLUTTER-VENDORED]

`collection`, `logging`, `meta`, `plugin_platform_interface`, `url_launcher_platform_interface`, `adaptive_breakpoints`, `adaptive_navigation` and the `lib/` trees of `go_router`, `url_launcher` and `window_size` are upstream source, unchanged, each with its own `LICENSE`. `scripts/packages/verify-vendored-upstreams.mjs` compares every file with its blob at the pinned upstream commit or tag; a single changed byte fails `make _lint` ([PACKAGE-LICENSES]).

## Checks, coverage and the known-failures ledger — [FLUTTER-CHECKS]

`scripts/test.py` discovers tracked golden suites and vendored Flutter test files, runs them and the Bookstore library test under GC (recording line coverage during the GC pass without re-running) and ARC, and checks every project. Golden suites compare `expected_output.txt` byte for byte and require zero live objects under ARC. The runner also checks the full Bookstore iOS source graph without a Swift host or simulator. Run that check locally with `CHECK_ONLY=1 make _bookstore-osprey-ios`.

- **[FLUTTER-COVERAGE]** `scripts/coverage.py` merges all `target/coverage/*.json` reports and enforces every owned package and Flutter example's floor in `scripts/coverage-thresholds.json` (with explicit exemptions only for compiler-blocked packages) and ratchets thresholds monotonically against `main` ([COVERAGE-RATCHET]).

Compiler warnings and Deslop threshold regressions (`.deslop.toml`) fail CI. A check that fails on the released compiler is listed in `scripts/known-failures.txt` with its issue (and explicit allowed warning codes when blocked by a filed compiler warning bug). A listed check that passes fails the run until its line is deleted. CI runs in three cached phases (Build/Cache + Analyze → Parallel Tests with coverage → Coverage Gate) under one required `CI` check. The stock Flutter job runs Bookstore, the adaptive packages and their Material widget reference suites. Device comparisons use `_bookstore-reference` with a locally provisioned device or simulator; renderer comparisons use `_fidelity` ([FLUTTER-RENDERER-FIDELITY]).
