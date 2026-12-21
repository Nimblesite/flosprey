# @osprey/dart-ui

The Flutter SDK's `dart:ui` library, unchanged: the 19 files of `engine/src/flutter/lib/ui` at the commit `@osprey/flosprey` pins. It is the base of the direct port, where the Flutter framework compiles verbatim on `dart:ui` and the `@Native` functions draw through FerroUI's C ABI. It does not compile on Osprey yet ([osprey#758](https://github.com/Nimblesite/osprey/issues/758)). This is not an official Flutter package and is not endorsed by Google or The Flutter Authors; see [NOTICE.md](NOTICE.md).

```dart
import 'package:dart_ui/ui.dart';

final Rect box = Rect.fromLTWH(0, 0, 360, 640);
final Offset middle = box.center; // Offset(180.0, 320.0)
```
