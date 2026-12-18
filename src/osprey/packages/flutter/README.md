# @osprey/flutter

Foundational Flutter framework ported to Dart-flavor Osprey ([FLAVOR-DART-FLUTTER](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0057-DartFlavorSyntax.md)).

## Architecture

Modeled on Flutter's layered architecture with an immutable frame and control-ordinal dispatch model:

| File | Layer | Contents |
| --- | --- | --- |
| `src/foundation.dart` | Foundation | `Key`, `DiagnosticLevel`, immutable state helpers |
| `src/painting.dart` | Painting | `Color`, `Colors`, `Offset`, `Size`, `Rect`, `EdgeInsets`, `FontWeight`, `TextStyle`, `Alignment`, `MainAxisAlignment`, `CrossAxisAlignment`, `Axis`, `BoxConstraints` |
| `src/widgets.dart` | Widgets | `BuildContext`, `IconData`, `Icons`, `Widget` algebraic sum type, `ThemeData`, `ColorScheme` |
| `src/rendering.dart` | Rendering | `RenderNode`, box layout engine (`layoutWidget`), control binding table, structured frame tree |
| `src/material.dart` | Material | `FlutterApp`, `runApp`, `tapControl`, Material app/scaffold/FAB helpers |
| `tests/main.dart` | E2E Suite | Basic Flutter counter app mounted, laid out, tapped, and verified end to end |

## License

MIT for Osprey's contributions ([LICENSE](LICENSE)); the vendored and ported Flutter code is BSD-3-Clause, Copyright 2014 The Flutter Authors ([LICENSES/Flutter-BSD-3-Clause.txt](LICENSES/Flutter-BSD-3-Clause.txt)); see [NOTICE.md](NOTICE.md).
