# Flosprey

**Open issues:** [#545](https://github.com/Nimblesite/osprey/issues/545) Dart overfits (OF-08) · [#518](https://github.com/Nimblesite/osprey/issues/518) `dart:core` shims return fixed values · [#504](https://github.com/Nimblesite/osprey/issues/504) Flutter example apps render wrong on the iOS Simulator · [#29](https://github.com/Nimblesite/osprey/issues/29) `.dill` output target

Goal: add Dart 3 syntax as an Osprey language flavor (`--flavor dart`, `.dart`, `dart_sources`) lowering to the canonical `osprey_ast::Program`, and port the Flutter SDK's foundational layers (`foundation`, `painting`, `rendering`, `widgets`, `material`) into `@osprey/flosprey` so a basic Flutter application (counter app) compiles, lays out, renders, and handles interactive events natively on Osprey.

Contracts: [spec 0057](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0057-DartFlavorSyntax.md), [Language Flavors](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0023-LanguageFlavors.md).

## FerroUI renderer over its C ABI [FLUTTER-RENDERER]

The Rust host and its ProGPU patches are gone: Osprey draws through FerroUI's C ABI (Skia), with thin AppKit and UIKit shells. `make _fidelity` against stock Flutter (99.5% of pixels within ΔE 2, the ink of every glyph within half a logical pixel, which is 1.5 device pixels):

| Fixture | Pixels within ΔE 2 | Glyph ink off by at most |
| --- | --- | --- |
| Material divider | 100.00% | no text |
| Counter page | 99.54% | 0.46 device pixels |
| Bookstore's book list | ❌ 99.26% | a glyph unmatched |
| Tiles ending in an ellipsis | ❌ 99.12% | a glyph unmatched |
| `flutter create --empty` (`hello`) | 99.93% | 0.36 device pixels |
| `flutter create` counter (`demo`) | 99.53% | 0.45 device pixels |
| `flutter create` counter after 1 tap (`demo-1`) | 99.54% | 0.45 device pixels |
| `flutter create` counter after 2 taps (`demo-2`) | 99.53% | 0.45 device pixels |
| Material 3 `Card` variants (`cards`) | 99.57% | 0.46 device pixels |
| Material 3 `FilledButton` & tonal (`buttons`) | 99.55% | 0.70 device pixels |
| Wonderous typography (`wondertype`) | ❌ 98.55% | every line within 1 device px; lighter text ([FerroUI#2428](https://github.com/wieslawsoltes/FerroUI/issues/2428)) is about 29% of the missing pixels, the rest is unexplained |
| Canvas layers & transforms (`layers`) | 100.00% | no text |
| Asset images, tint, repeat, flip & oval clip (`images`) | 99.92% | no text |

The five example apps (`counter`, `calculator`, `stopwatch`, `todo`, `wonderous`) and three ported official samples (`demo`, `cards`, `buttons`) run on macOS (`make <name>-macos`) and on the iOS Simulator (`make <name>-ios`).

- [ ] [FLUTTER-RENDERER-TEXT] Headless FerroUI draws text as unhinted outlines at contrast 0 and gamma 1, ignoring `FERROUI_TEXT_*`, about 14% lighter than Skia's text in a window ([FerroUI#2428](https://github.com/wieslawsoltes/FerroUI/issues/2428)). (`buttons` now passes at `99.55%` after priming Roboto Medium (500) before Regular/Bold.) Check: `booklist`, `ellipsis` and `wondertype` pass and leave `scripts/fidelity/known-failures.txt`.
- [ ] [FLUTTER-RENDERER-TEXT] `booklist`, `ellipsis` and `wondertype` each have a glyph the comparer cannot pair with the reference's (ink "inf px off"). Check: every fixture reports a finite glyph offset.
- [ ] [FLUTTER-RENDERER-SHADOW] Drop the pixel-ratio fall once FerroUI applies box-shadow offsets in logical pixels ([FerroUI#2427](https://github.com/wieslawsoltes/FerroUI/issues/2427)). Check: `cast` in `src/osprey/hosts/ferroui/paint.ospml` takes no ratio and `cards` still passes.
- [ ] [FLUTTER-RENDERER-DISPLAY-LIST] Grow `DrawOp` from rounded rects, shadows, circles, text runs, bundled images (with `BoxFit`, `ImageRepeat`, `BlendMode.srcIn`/`modulate` tinting, `opacity`), linear gradients (with `stops`), clips (`ClipRect`, 4-corner `ClipRRect`), `Opacity`, `Transform`, and text `Shadow`s to the rest of `dart:ui`'s `Canvas` (arbitrary paths, radial/conic gradients, save-layer blend modes). Check: a fixture of every Bookstore screen passes the gate.
- [ ] [FLAVOR-DART-FLUTTER-WIDGETS] Replace `Transform`'s explicit affine fields (`scaleX`, `scaleY`, `offsetX`, `offsetY`, `angle`) with the Flutter SDK's `Matrix4 transform` parameter once `vector_math` / `Matrix4` is ported. Check: `Transform(transform: Matrix4.diagonal3Values(...))` runs verbatim.
- [ ] [FLUTTER-RENDERER-TEXT] Wrapping and several lines through FerroUI's text layouts, then `maxLines` above one with an ellipsis. Check: a fixture of a tile whose title wraps onto two lines passes the gate. The layout is in: `Text` wraps unless `softWrap` is false, stops at `maxLines`, ends its last line with an ellipsis and breaks a word too long for a line (`wrap:`, `lines:`, `ellipsis:` and `breaks:` in `flosprey/tests`). Still open: the lines are measured word by word here, not by FerroUI's paragraph layout, and the fixture.
- [ ] [FLUTTER-RENDERER-SHADOW] Draw Skia's shadow ramp itself instead of the Gaussians fitted to it at elevation 6. Check: a fixture of cards at elevations 1, 3, 8 and 12 passes the gate.
- [ ] [FLUTTER-RENDERER-HOST] Android on the FerroUI host. Check: the four example apps run from `make`.
- [ ] [FLUTTER-RENDERER-TEXT] Stock Flutter on Linux, Android and Windows rasterizes text with FreeType, lighter and placed up to 0.75 device pixels from its Core Text frames. Check: a second set of references drawn by Flutter on Linux, and a gate per platform.

- [ ] `DefaultTextStyle.of(context)` is missing: it returns the widget, and a widget's own fields cannot be read from another package ([osprey#859](https://github.com/Nimblesite/osprey/issues/859)), so `DefaultTextStyle.of(context).style` would not compile in an app. `Theme.of`, `IconTheme.of`, `Directionality.of` and `MediaQuery.of` are in. Check: `flosprey/tests` prints the style it reads.
- [ ] `BuildContext.measure`, `.textStyle` and `.iconColor` stand in for `DefaultTextStyle.of` and `IconTheme.of` until `InheritedWidget` is ported; `layoutRootMeasured` and `TextMeasurer` are the port's own names for the engine's paragraph metrics. Check: both lookups go through `InheritedWidget` and the three fields are gone.

## Direct port: apps on verbatim Flutter [FLUTTER-DIRECT-PORT]

Apps run on the vendored, unedited `packages/flutter/lib`: the Flutter SDK's own widgets, element tree, render objects, `GestureBinding` and `SchedulerBinding`. Taps arrive as `dart:ui` `PointerDataPacket`s, so no tap code is written here. The Dart flavor ignores `dart:*` imports, so a project cannot yet supply `dart:ui` ([osprey#757](https://github.com/Nimblesite/osprey/issues/757)). The hand-written `src/*.dart` goes as each piece runs verbatim. Osprey 0.46.1 stops `make _upstream-suites SUITE=widgets/center_test.dart` at `animation.dart:347` ([osprey#755](https://github.com/Nimblesite/osprey/issues/755)) and `animations.dart:678` ([osprey#754](https://github.com/Nimblesite/osprey/issues/754)).

- [x] [FLUTTER-DIRECT-PORT] Vendor the Flutter SDK's `dart:ui` unchanged at the pin: `src/osprey/packages/dart_ui/lib`, checked blob for blob. Its check stops at 126 diagnostics, 107 of them compound field writes ([osprey#758](https://github.com/Nimblesite/osprey/issues/758)).
- [ ] [FLUTTER-DIRECT-PORT] Implement `dart:ui`'s `@Native` functions over FerroUI's C ABI: `PlatformDispatcher` (frames, pointer packets, metrics), `Canvas`, `Picture`, `SceneBuilder`, `Paragraph`. Check: the unchanged `widgets/center_test.dart` passes under GC and ARC.
- [ ] [FLUTTER-DIRECT-PORT] The counter, demo and Bookstore built on `lib/` with the same `main.dart` as `flutter create`. Check: the gate passes on macOS and iOS, and `src/widgets.dart`, `src/rendering.dart` and `src/gestures.dart` are deleted.

- [ ] [FLUTTER-DIRECT-PORT] Platform look: stock Flutter run on iOS or macOS centres the app bar title (`AppBar._getEffectiveCenterTitle`) and sets text in the system font (`Typography` for `TargetPlatform.iOS` and `.macOS`), while the port and the `flutter test` references use Android's left title and Roboto on both. The port pins `defaultTargetPlatform` to iOS but never consults it. Check: references drawn by `flutter run` on the iOS Simulator and on macOS, and the gate passes against each.

- [ ] [FLUTTER-DIRECT-PORT] `dart:async`'s `Timer`, run by the binding's clock, so the stopwatch ticks itself as a Flutter app does (`Timer.periodic(const Duration(seconds: 1), (_) => tick())`) instead of only on `+1s`. Blocked: a constructor body makes `Timer`'s callback fields fail the effect check ([osprey#769](https://github.com/Nimblesite/osprey/issues/769), with [osprey#752](https://github.com/Nimblesite/osprey/issues/752) for initializer lists), a top-level singleton loses its writes ([osprey#767](https://github.com/Nimblesite/osprey/issues/767)), and `field.add(x)` on a user class lowers as `List.add` ([osprey#768](https://github.com/Nimblesite/osprey/issues/768)). Then the hosts run the app's `main` once on its own thread with an event loop (the Flutter SDK's engine and isolate), and the per-event snapshot and restore go. Check: the stopwatch journey waits three seconds after Start and reads `00:03`, and `stopwatch-macos` counts on its own.

## Well-known apps [FLUTTER-APPS]

- [ ] [FLUTTER-APP-DEMO] Drop `demo.dart`'s two workarounds: `.fromSeed` once dot shorthands reach static members ([osprey#709](https://github.com/Nimblesite/osprey/issues/709)) and `_MyHomePageState` once the live host can snapshot and restore a private State's store ([osprey#701](https://github.com/Nimblesite/osprey/issues/701)). Check: `demo.dart` is `flutter create`'s `lib/main.dart` plus the fixture directives and `buildDemo`, and still passes the gate.
- [x] [FLUTTER-APP-DEMO] Gate the tapped frames: `demo-1` and `demo-2` are the counter after 1 and 2 taps on the FAB, 99.755% and 99.751% of pixels within ΔE 2. The pressed FAB needs no frame of its own: stock Flutter paints a held FAB exactly as an idle one (0 pixels differ at 150 ms and 1 s into the press).
- [x] [FLUTTER-APP-CARDS] Port the Flutter SDK's Material 3 `Card` variants sample (`card.2.dart`: elevated, filled, outlined) and gate against unmodified Flutter 3.47.4 (`99.821%` within ΔE 2, `0.18` dev px glyph ink) + run live on iOS Simulator (`make cards-ios`) and macOS (`make cards-macos`). `cards.dart` is the sample verbatim; `Card`'s unnamed constructor still takes `variant` until [osprey#722](https://github.com/Nimblesite/osprey/issues/722) keeps its initializer list.
- [x] [FLUTTER-APP-BUTTONS] Port the Flutter SDK's Material 3 `FilledButton` & `FilledButton.tonal` sample (`filled_button.0.dart`: enabled, disabled, `ThemeData(colorSchemeSeed: ...)`) verbatim using `FilledButton.tonal(...)` on Osprey v0.49.0, gate against unmodified Flutter 3.47.4 (`99.55%` within ΔE 2, `0.70` dev px glyph ink; cleared from `scripts/fidelity/known-failures.txt`), and run live on iOS Simulator (`make buttons-ios`) and macOS (`make buttons-macos`).
- [x] [FLUTTER-APP-WONDEROUS] Bundle gskinner’s original artwork, photographs, typefaces and licences. Replace the geometric placeholders for all eight wonders with separate animated layers.
- [x] [FLUTTER-APP-WONDEROUS] Verify the Great Wall and Colosseum carousel pages, Taj Mahal cover and swipe transitions on the iOS Simulator. Exercise navigation, Photos, artifact filters, timelines, collection and animation scheduling under GC and ARC.
- [x] [FLUTTER-APP-WONDEROUS-TIMELINE] Verify the detail menu, timeline scrolling, global overview and home navigation on the iOS Simulator.
- [x] [FLUTTER-APP-WONDEROUS] Replace invented artifacts and collectibles, the static photo, the placeholder menu and the global wonder list with their upstream flows.
- [x] [FLUTTER-APP-WONDEROUS] Use the upstream home illustration layouts for all eight wonders. Preserve native collection progress across relaunch and verify the saved museum object.
- [x] [FLUTTER-APP-WONDEROUS] Port every pinned Met search record, upstream suggestions and per-wonder date defaults. Check result navigation and date filtering in the Wonderous journey.
- [x] [FLUTTER-APP-WONDEROUS] Distinguish new and explored collection objects, focus the indicated item, and preserve their status across native launches.
- [x] [FLUTTER-APP-WONDEROUS] Bundle verified Met Open Access thumbnails for the opening search results, identified by their Met object IDs.
- [x] [FLUTTER-APP-WONDEROUS] Accept typed artifact searches through the native FerroUI keyboard bridge, with name suggestions, Unicode-safe deletion, submit and cancel.
- [x] [FLUTTER-APP-WONDEROUS] Slide in the artifact date range with timeline marks and draggable start, end and interval. Filter the pinned search data as the range changes.
- [x] [FLUTTER-APP-WONDEROUS] Verify the three pinned onboarding pages with their original masks and photos, forward and back navigation, and the first-launch completion flag after relaunch. The GC and ARC journeys pass, and the first page renders in the iOS simulator app.
- [x] [FLUTTER-APP-WONDEROUS] Port the native English and Simplified Chinese selector and persist it across launches. Exercise translated menu, editorial headings and Artifacts dates in the GC and ARC journeys and inspect iOS onboarding and macOS FerroUI menu glyphs.
- [ ] [FLUTTER-APP-WONDEROUS] Complete the remaining title and metadata localization, apply Chinese line breaking to editorial and timeline prose, and compare both locales against the upstream layouts.
- [ ] [FLUTTER-APP-WONDEROUS] Finish permission-checked artwork throughout the search results and keyboard and platform accessibility. Compare the port’s animated frames to the pinned upstream reference before calling the port complete.
- [x] [WEB-DESIGN-SYSTEM] Check the [website](../../src/website/index.html) on desktop and mobile layouts, retain licences and verify all 15 demo files against the [capture record](../../src/website/captures.md).
- [x] [WEB-DESIGN-SYSTEM] Move the component reference to repository docs and verify the public site no longer serves it.
- [x] [WEB-FLAVORS] Compile all five syntax examples together and compare the highlighted code with the tested sources.
- [x] [WEB-FLAVORS-EDITOR] Compile the highlighted editor contents in the browser, handle invalid edits and run a pasted Dart app with the bundled framework.
- [ ] [FLUTTER-APP-WONDEROUS] Gate the [home entrance comparison](../audits/wonderous-parity.md) in CI: upstream frames from a `_stock-flutter-*` target, the port's from a home-screen fidelity fixture. Measured by hand so far: Great Wall and Colosseum score 94–100% within dE 2 for every 100 ms frame from 0 to 1000 ms.
- [ ] [FLUTTER-APP-SEED] Make `material_color_utilities`' `src/` byte-identical to its vendored `lib/` as the compiler allows (Osprey v0.49.0 dropped workarounds for `#704`, `#710`, `#721`, `#724`–`#734`, `#736`, `#741`, leaving `#706` `SchemeTonalSpot` cross-library `extends`, `#740` integer `Arith.overflow` in two `HctSolver` closures, and `#747` host `DartThrow` handlers). Check: each row of the package's `NOTICE.md` table is gone.
- [x] [FLUTTER-APP-SEED] `ThemeData` colours its text with `colorScheme.onSurface`, as the Flutter SDK's `Typography.material2021` does (`src/theme_text.dart`): a dark or seeded theme no longer draws the baseline's near-black text. `flosprey/theme_tests` prints the colour drawn under light, dark, seeded and `ThemeData.from` themes beside the scheme's `onSurface`. A style that sets the baseline `0xFF1D1B20` itself is taken for one that sets none.
- [ ] [FLUTTER-APP-SEED] Measure coverage from `--coverage-json` as reported once it stops dropping executed lines and stops reporting blank, comment and synthesised-helper lines ([osprey#717](https://github.com/Nimblesite/osprey/issues/717)); until then `scripts/coverage.py` skips blank and comment lines, and lines the journeys run (`flosprey_calculator`'s `CalcOp.none` arm) still read as missed. Check: `code_lines` is gone from `scripts/coverage.py` and every floor still holds.

## Material widgets and ported Material widget test suites

- [ ] [FLAVOR-DART-FLUTTER-PORT-MATRIX] Clear `scripts/known-failures.txt`: (`window_size` has its suite; `url_launcher`'s only proves what `Link` hands its builder); `flutter_test` and its upstream suites still hit Dart-flavor gaps (a relative import with no `// osprey: namespace=` directive, `=` on a field or index, `Uri.scheme`) Check: each line is deleted because its check passes under GC and ARC.
- [ ] [FLAVOR-DART-FLUTTER-PORT-MATRIX] Following a `Link` goes nowhere: `GoRouter.of(context)` returns a new empty router and `go` returns a value that is dropped. It needs the app's router to be found from the context (`InheritedWidget`) and to hold its location. Check: `url_launcher/tests` follows a link and prints the router's new location, and `url_launcher` leaves the coverage exemptions.
- [ ] [FLAVOR-DART-FLUTTER-PORT-MATRIX] `rendering.dart` (2,400 lines) and `widgets.dart` (2,000) are far over the 500-line rule and cannot be split yet: two files that declare the same module are a `duplicate module`, and a Dart `part` is refused for a library outside `lib/` ([osprey#889](https://github.com/Nimblesite/osprey/issues/889)). Until it is fixed, nothing new goes into them that a file of its own can hold. Check: `rendering.dart` is `part`s of at most 500 lines each, text layout first.
- [ ] [FLAVOR-DART-FLUTTER-TEST] The expected values in `flosprey/layout_tests` were worked out by hand from the layout rules of Flutter's render boxes, not printed by Flutter. Check: a `_stock-flutter-*` target lays the same widgets out with `flutter test` and its output is the suite's `expected_output.txt`.
- [ ] [PORT-PUBLISH] Publish `@osprey/flosprey` and the packages built on it once the registry accepts `dart_sources`, and every export has a doc comment and an example. Check: `osprey <package> --check` is clean and the publish workflow ships it.
- [ ] [FLAVOR-DART-FLUTTER-TEST-WIDGETS] Execute the original Flutter Material suites under GC and ARC. The 206 local checks were removed in 7e280530d. The upstream divider suite passes all 14 cases on stock Flutter.

## Implemented vs Missing Flutter APIs (Scope Honesty)

`@osprey/flosprey` is currently a **foundational subset** (~2K LOC) with no Dart VM and no Flutter engine. Its frames are drawn through FerroUI's C ABI ([FLUTTER-RENDERER]):

- **Implemented:** `Key`/`ValueKey`/`NoKey`, `DiagnosticLevel`, `Color`/`Colors`, `Offset`, `Size`, `EdgeInsets`, `TextStyle`, `TextAlign`, `TextOverflow`, `BoxDecoration`/`Border`/`BorderRadius`, `MainAxisAlignment`, `CrossAxisAlignment` (including `stretch`), `BoxConstraints`, `ThemeData`/`ColorScheme` (including `ColorScheme.fromSeed`), `BuildContext`, `StatelessWidget`/`StatefulWidget`/`State.setState`, `TabController`, `Icons`, `RenderNode` box layout + `DrawOp` Canvas (`DrawRect`/`DrawStrokeRect`/`DrawShadow`/`DrawCircle`/`DrawText`) + `tapRenderTree`, `RootBinding`/`runApp`, and Material/layout widgets (`Text` with ellipsis & word wrap, `Icon`, `Center`, `Align`, `Padding`, `SizedBox`, `Container`, `DecoratedBox`, `Column`, `Row`, `Expanded`, `Flexible`, `Stack`, `Positioned`, `ListView`, `SingleChildScrollView`, `GestureDetector`, `ElevatedButton`, `FilledButton`/`FilledButton.tonal`, `TextButton`, `OutlinedButton`, `IconButton`, `FloatingActionButton`, `AppBar` with leading/actions, `Scaffold` with custom backgroundColor, `MaterialApp`, `Card`/`Card.filled`/`Card.outlined`, `Divider`/`VerticalDivider`, `Checkbox`, `Switch`, `Chip`, `ListTile`, `LinearProgressIndicator`, `SnackBar`, `AlertDialog`, interactive `BottomNavigationBar`).
- **Missing (not yet ported):** full `Element` reconciliation, `InheritedWidget` runtime propagation (`DefaultTextStyle.of`/`IconTheme.of`), `RenderObject`/`RenderBox` subclass hierarchy, `TextField` editing/`FocusNode`, `Slivers`/scrollable viewports, `Wrap`/`Opacity`, full `Navigator` route transitions, `AnimationController`/`Tween`/`Ticker`, drag/longPress/scale gestures, `CustomPaint`/`Path` curves, `Radio`, `Slider`, `Drawer` overlay, `TabBarView`, `ExpansionTile`, `Tooltip` overlay, `Badge`, `CircleAvatar`, `MaterialBanner`, `Semantics`/accessibility tree, `Directionality`/RTL, and `dart:async` (`Future`/`Stream`/`Timer`).

## Verbatim Flutter public API: language blockers (2026-12-01)

Porting `go_router`, `provider` and Material with the Flutter SDK's public API verbatim is blocked by the language, not the libraries. Probed against the compiler at a177224f5:

| Flutter API needs | Osprey today | Evidence |
| --- | --- | --- |
| `setState`, `ChangeNotifier`, `State` fields: closures mutating captured state | Rejected: `state mutation is only allowed inside an effect handler arm` | `mut count` mutated in a returned closure |
| Nullable parameters (`Widget? child`, `VoidCallback? onPressed`, `onPressed: null` disables) | No `T?`/`null`: omitted field → `constructor requires field`; `== null` → type error | `class Button { final void Function()? onPressed; }` |
| `class MyApp extends StatelessWidget` in another file/package (open hierarchy, `build` override) | Subclasses lower to a sealed sum type only within one file | [FLAVOR-DART-CLASSES] |
| `context.watch<T>()`, `Provider.of<T>` (type-indexed lookup) | Osprey matches an `any` on its exact type ([TYPE-ANY-REIFIED]) and on a generic family ([TYPE-ANY-FAMILY]): on an `Object`, `is List`, `is Map` and `is Function` lower to family arms, and `is List<int>` or `is Map<String, int>` (a collection of scalars) to an exact arm that promotes the local (`dart_erased_collection_is`). A collection of a type that has subtypes (`is List<num>`, `is List<Widget>`) and type-indexed lookup are still open ([plan](https://github.com/Nimblesite/osprey/blob/main/docs/plans/language/any-type-matching.md)) | spec 0004 |

The [error-model plan](https://github.com/Nimblesite/osprey/blob/main/docs/plans/safety/error-model.md) owns Dart nullability and abort migration under [FLAVOR-DART-NULLABLE], [FLAVOR-DART-THROW], [FLAVOR-DART-NULL-CHECK] and [FLAVOR-DART-ASSERT].

Today's `@osprey/flosprey` is Elm-style (`ElevatedButton(label, onPressed: A)` action values into a `FlutterApp<S, A>` reducer), so its API cannot match the Flutter SDK's callbacks. Each blocker is a language feature, decided once, then the core is rebuilt on the Flutter SDK's `Widget`/`Element`/`State` model.

## Runtime type tests for verbatim Flutter tests [FLAVOR-DART-RUNTIME-TYPE]

Upstream `divider_test.dart` (first Material test to port unchanged) needs `find.byType(Divider)`, `tester.widget(find.byType(Container))` typed by its declaration, `container.decoration! as BoxDecoration` and `tester.firstRenderObject`. The subclass encoding (record-of-closures vtables, [FLAVOR-DART-SUBCLASS]) loses the concrete type, and the AST may not change. Design, Dart frontend only:

- [ ] Each vtable base gets one slot per project subclass `X` (the index knows them all): `__asX: fn() -> X?`. A constructor fills its own and every ancestor's slot; the rest are `null`.
- [ ] `w is X` tests the slot's presence; `w as X` reads it, or raises Dart's `type 'A' is not a subtype of type 'X' in type cast` through the `DartError` path `e!` uses.
- [ ] `runtimeType` is a `__typeName` slot; a type literal (`Divider`) lowers to its class name, so `find.byType` compares names exactly as Flutter compares `runtimeType`.
- [ ] A generic method whose type parameter appears in `as T`/`is T` takes a hidden cast witness per such parameter; call sites pass it from the explicit type argument or the declared type of the binding (`final Container c = tester.widget(...)`).
- [ ] `divider_test.dart` runs byte-for-byte unchanged from `~/Documents/Code/flutter-upstream/packages/flutter/test/material/`, under GC and ARC.

Non-generic vtable instances now retain their concrete class name. The cross-library regression matches stock Dart on GC and ARC for `runtimeType`, superclass and interface membership, negation, and one evaluation of the operand. The checker rejects attempts to project that metadata from erased `Object` values. Cast slots, generic witnesses and dynamic boxing remain open.

Vtable constructors preserve concrete generic superclass arguments across intermediate generic classes ([FLAVOR-DART-GENERIC-VTABLES]). Under GC and ARC, the same `Source<num>` function distinguishes values declared with `Source<double>` and `Source<num>`, including their nested generic interfaces. Its outputs match stock Dart. Divider still stops at `this is Animation<double>` because its vtable family contains concrete classes whose type arguments are supplied at construction.

Generic concrete vtable aliases, constructors, and captured receivers now retain the class parameters. Explicit and inferred constructor arguments and a generic redirecting factory produced the same output as stock Dart on GC and ARC. The compiler rejected a string passed to an explicit `int` constructor. Runtime witnesses for those constructed arguments remain open.

## Dart static types and `Object`/`dynamic` [FLAVOR-DART-STATIC-TYPES]

Verbatim `flutter_test` declares `expect(dynamic actual, dynamic matcher)` and wraps a non-`Matcher` value with `equals` at runtime (`wrapMatcher`); `go_router` passes `Object?` and `Map<String, Object?>`. Osprey has no universal type and the AST may not change, so the Dart frontend must know each expression's Dart static type, as Dart's own front end does. Owner: osprey-publish-driver.

- [ ] A Dart static-type pass over the CST: declared types of locals, fields, parameters and returns across the project index; literal and constructor types; method return types through the class hierarchy.
- [ ] `Object`/`dynamic` lower to one generated sum: `int`, `double`, `String`, `bool`, `null`, and an instance case carrying the root vtable with its `__asX` slots ([FLAVOR-DART-RUNTIME-TYPE]). The pass boxes a value where its static type flows into `Object`/`dynamic` and unboxes on `as`/`is`.
- [ ] `==` on `Object` dispatches to the class's `operator ==` slot, else identity, as Dart does; `equals(expected)` uses it.
- [ ] `expect`, `wrapMatcher`, `findsOneWidget` and the other `flutter_test` matchers are ported from `flutter_test/lib/src/matchers.dart` and `package:matcher` with their Dart signatures.

## Bookstore on device [FLUTTER-BOOKSTORE]

- [ ] Compile the complete Bookstore source graph with its pinned packages. Bookstore locks `go_router` to 16.3.0. The published package's `lib/` matches the [release source](https://github.com/flutter/packages/tree/9ec29b6d23e79e8cb83a29ad29311c903d7cd07d/packages/go_router) byte for byte. With Osprey `69cf792bc`, the app's first diagnostic is at the guarded switch in `app.dart`, and the router reports diagnostics in 18 files, including `Page<void>` inside a callback typedef and the `_NamedPath` named record type. Resolve these in the Dart CST and lower to existing Osprey AST constructs.
- [ ] Run the original routing acceptance tests through Osprey. In the release checkout, `flutter test test/shell_route_system_back_test.dart test/exception_handling_test.dart` passed all 10 cases on stock Flutter 3.47.4. The full release suite reported 386 passes, two skips and one failure. `extra_codec_test.dart`'s restoration test also fails in isolation with `RestorationBucket` used after disposal.
- [ ] Draw full Bookstore frames on the FerroUI host, including text, clipping, scrolling, input and navigation ([FLUTTER-RENDERER]). Check: every Bookstore screen passes `_fidelity`.
- [ ] Run unmodified upstream Material widget suites through Osprey and publish file-level results. The earlier 206 checks are locally written tests. The Flutter lead confirmed their provenance on TMC. Flutter SDK `9584c6713b324636289d067944a46fd6b49df14b` has 920 framework test files matching `packages/flutter/test/**/*_test.dart`, including 195 under `material/`.

Bookstore's pinned `adaptive_navigation` 0.0.10 uses `BottomNavigationBar`, `NavigationRail` and `Drawer`. The three original Flutter suites are in `flutter_test/tests/material` and pass the pinned-source comparison. Stock Flutter 3.47.4 passed all 231 cases with the upstream Skia Gold test configuration. Run `make _stock-flutter-adaptive` (⚠️ Google's real Flutter SDK, not Osprey) with the pinned Flutter clone. Osprey's isolated `bottom_navigation_bar_test.dart` run reaches a parser error at `List<String>.generate` under both GC and ARC.

- [ ] Build the pinned `adaptive_navigation` 0.0.10 and `adaptive_breakpoints` 0.1.7 sources with Osprey. Both Pub archives match the SHA-256 digests in Bookstore's `pubspec.lock`. Their original stock Flutter tests passed all five cases, including the four window-size comparisons. Osprey lowers the comparison declarations and calls on typed static fields ([FLAVOR-DART-ORDERING]). The unchanged `adaptive_breakpoints` source now reaches unsupported `for`-`in` and `throw`. Adaptive navigation also needs constructor assertion initializers and collection `if`/`for` lowering.

A standalone Osprey `--check` of all 195 unmodified Material files at that revision returned 195 failures. The first diagnostics in `divider_test.dart` and `card_test.dart` are at a postfix null assertion followed by a cast and at a nested function declaration, respectively. The menu button theme test reaches import resolution and needs the Flutter and Flutter Test package exports. This checks frontend readiness only. Suite execution requires the project package graph and the widget test harness.

Run `make _upstream-suites SUITE=material/divider_test.dart` to compile the original suite and its relative helpers alongside the pinned Flutter and Flutter Test libraries under GC and ARC. The frontend lowers the Flutter SDK's redirecting factory, assertion statements and the enum shorthand patterns in `animation_controller.dart:425–426` ([FLAVOR-DART-FACTORY-REDIRECT], [FLAVOR-DART-ASSERT], [FLAVOR-DART-ENUM-SHORTHAND]). Both runs stop before widget assertions at `this is Animation<double>` in `animation.dart:346`. The cascade in `animation_controller.dart:787` now parses as a write to its receiver. Its target `Simulation.tolerance` needs shared field mutation. Superclass member access and constructor tear-offs also produce diagnostics. Set `FLUTTER_SUITE_TIMEOUT` to change the 90-second timeout per backend.

Setter cascades in local initializers match stock Dart's receiver, right-hand side, setter, getter, and method evaluation order under GC and ARC. The tested ARC run exits with zero live objects ([FLAVOR-DART-CASCADE-ASSIGN]). The nested expression-block lowering crashed on the same ARC case, so the frontend rejects setter cascades outside local initializers.

The frontend recognizes unnamed constructor tear-offs and lowers supported field initializers in the declaring library ([FLAVOR-DART-CONSTRUCTOR-TEAR-OFF], [FLAVOR-DART-CONSTRUCTOR-INITIALIZERS]). Direct calls and tear-offs match stock Dart's observable initialization order, including a cross-library vtable constructor executed under GC and ARC with zero live ARC objects. The unchanged Divider run advances past the previous `_LerpedCurve.new` diagnostic to the runtime type test in `animation_style.dart:124`. Both backends still report the earlier blockers in `animation.dart` and `animation_controller.dart`, and neither emits a widget test result.

Specialized vtable methods now resolve `this is` and `this is!` for closed supertype arguments ([FLAVOR-DART-GENERIC-VTABLES]). The cross-library regression matches stock Dart under GC and ARC for matching, mismatching, negated and covariant checks. The unchanged Divider suite still needs a runtime witness where the receiver's argument is open in `Animation<T>.drive`, as well as the checked cast that follows the assertion.

Generic vtable constructors with explicit or contextually declared closed arguments now supply Boolean receiver witnesses to inherited methods ([FLAVOR-DART-GENERIC-VTABLES]). The cross-library regression matches stock Dart on GC and ARC for `double`, `int`, and `String`, including covariance and negation. The unchanged Divider run identified open type arguments in `Animation.fromValueListenable` and the unresolved SDK type in `AlwaysStoppedAnimation<Color>`. The abstract `Animation<T>.drive` body and checked cast still require lowering, and the suite completes zero cases on both backends.

Named redirecting factories now forward the target constructor's witnesses ([FLAVOR-DART-FACTORY-REDIRECT], [FLAVOR-DART-GENERIC-VTABLES]). The cross-library regression matches stock Dart on GC and ARC for explicit and contextual type arguments, an omitted default, and reordered named arguments with observable evaluation order. The unchanged Divider suite advances past the factory diagnostic in `Animation.fromValueListenable` and still stops at the type check in `Animation<T>.drive`.


- [ ] Compile the unchanged Bookstore app. Osprey 0.46.2 keeps a setter's `Store` effects to itself ([osprey#703](https://github.com/Nimblesite/osprey/issues/703)), so `TabController` has upstream's `set index` and `_changeIndex` (without the animation, which waits on `TickerProvider`). Behind it, go_router's lowered private-class methods (`_OnEnterHandler_Store_run`) are rejected as private imports ([osprey#701](https://github.com/Nimblesite/osprey/issues/701)). `TabController.vsync` is an `Object` field until the port has `TickerProvider`.
- [x] Expose five app launchers in CommandTree and prefix maintenance targets with `_`. Launch the unchanged Bookstore app with the Flutter SDK while its Osprey build is blocked.
- [x] [FLUTTER-CHECKS] Discover and run every tracked golden suite and vendored Material and widget test on both memory backends, including when lint fails.
- [x] Fix the newly surfaced compiler failures and warnings in the full matrix and drop Deslop duplication from 14.4% to under 8% so the required CI check passes.

Flutter Test's direct-run reporter supplies the suite result. The runner requires a successful process exit, a positive completed case count, and zero failed or skipped cases on each backend. The pinned Divider suite's stock Flutter report ends with 14 passes. The original `AnimationStatus` declaration now runs under GC and ARC, and all 16 combinations of enum case and getter match stock Dart ([FLAVOR-DART-ENUM-MEMBERS], [FLAVOR-DART-SWITCH-OR]).

The runner takes tests and helpers directly from the pinned Flutter Git tree. With no `SUITE` filter it discovers all 195 Material and 393 widget suites, including nested suites. Relative source collection succeeded for all 588 suites. Divider and the nested Material Cupertino theme suite both reached the Flutter library diagnostics under GC and ARC.

- [ ] Compile the pinned Flutter and Flutter Test `lib/` trees. A `--check` of each complete source inventory with the Dec 2 compiler reported diagnostics in 616 of 695 Flutter files and 34 of 41 Flutter Test files. The run used separate manifests for each library and stopped at frontend diagnostics before dependency linking. `make _lint` verifies the complete Dart source inventory and blob contents.

## Code health

- [x] Share one pure journey driver (`driver.ospml`) over each example app's `flutter_app::App` module, deduplicate `rendering.dart`, `widgets.dart`, `painting.dart`, `calculator_app.dart` and `matchers.dart`, and lower `.deslop.toml` from 14.5% to 8.0%.
- [ ] CI builds only `counter`'s live host (`make _host`): Osprey 0.46.2 refused every app's `flutter_ferroui::frame` export (an unhandled `TabController_Store`) and only a local build caught it. Check: CI links every example app and live fixture's host archive for one target.
- [x] The editor showed false errors in three fidelity fixtures (`dot shorthand without a declared enum context`, [osprey#760](https://github.com/Nimblesite/osprey/issues/760)) and five quarantined stock Flutter files under `scripts/stock-flutter/` ([osprey#766](https://github.com/Nimblesite/osprey/issues/766)). Fixed on Osprey v0.49.0: `scripts/editor-known-failures.txt` is empty and `scripts/check-editor.sh` passes with zero known failures.
- [x] Lower `.deslop.toml` below 5% (now 2.5%).
