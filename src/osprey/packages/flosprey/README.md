# @osprey/flosprey

Foundational Flutter framework ported to Dart-flavor Osprey ([FLAVOR-DART-FLUTTER](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0057-DartFlavorSyntax.md)).

## Architecture

Modeled on the Flutter SDK's layered architecture with `RootBinding`, `StatelessWidget`/`StatefulWidget`, Material 3 layout, and pointer hit testing:

| File | Layer | Contents |
| --- | --- | --- |
| `src/foundation.dart` | Foundation | `Key`, `ChangeNotifier`, `DiagnosticLevel`, immutable state helpers |
| `src/painting.dart` | Painting | `Color`, `Colors`, `Offset`, `Size`, `Rect`, `EdgeInsets`, `FontWeight`, `TextAlign`, `TextOverflow`, `TextStyle`, `BoxDecoration`, `LinearGradient` (evenly spaced colours), `Border`, `BorderRadius`, `Alignment`, `MainAxisAlignment`, `CrossAxisAlignment`, `Axis`, `StackFit`, `FlexFit`, `BoxConstraints` |
| `src/gestures.dart` | Gestures | `tapRenderTree` hit-test and callback dispatch for buttons, `ListTile`, `GestureDetector`, and `BottomNavigationBar` |
| `src/widgets.dart` | Widgets | `BuildContext`, `StatelessWidget`, `StatefulWidget`, `State`, `IconData`, `Icons`, `ThemeData`, `ColorScheme.fromSeed`, `Image.asset` (bundled images sized to the widget with animated opacity), `TabController`, Material & layout widgets |
| `src/rendering.dart` | Rendering | `DrawOp` canvas commands including `DrawImage` and `DrawGradient`, `RenderNode`, box/flex/`Stack`/`Positioned`/wrapped-text layout engine (`layoutWidget`), `paintRenderTree`, `mapDrawOps` |
| `src/material.dart` | Material | `RootBinding`, `runApp`, `layoutRootMeasured`, barrel re-exports matching `package:flutter/material.dart` |
| `src/text_engine.ospml` | Text Engine | Host text measurement effect bridge (`TextMeasure`, `withEstimatedText`) |
| `tests/main.dart` | E2E Suite | Widget layout, tap dispatch, ellipsis, Material 3 seeded schemes, `FilledButton.tonal`, `Card` variants, and `TabController` tests |

## License

MIT for Osprey's contributions ([LICENSE](LICENSE)); the vendored and ported Flutter code is BSD-3-Clause, Copyright 2014 The Flutter Authors ([LICENSES/Flutter-BSD-3-Clause.txt](LICENSES/Flutter-BSD-3-Clause.txt)); see [NOTICE.md](NOTICE.md).
