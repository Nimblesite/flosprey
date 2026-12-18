# @osprey/material-color-utilities

Osprey port of part of [material_color_utilities](https://pub.dev/packages/material_color_utilities) 0.13.0: the HCT color space and the tonal-spot dynamic scheme that Flutter's `ColorScheme.fromSeed` builds. `@osprey/flutter` uses it for `ColorScheme.fromSeed`. This is not the official package and is not endorsed by its authors; see [NOTICE.md](NOTICE.md) for what was ported and how it differs.

```dart
import 'package:material_color_utilities/dynamic_colors.dart';
import 'package:material_color_utilities/hct_space.dart';

final scheme = SchemeTonalSpot(sourceColorHct: Hct.fromInt(0xFF673AB7), isDark: false, contrastLevel: 0.0);
final inversePrimary = MaterialDynamicColors.inversePrimary.getArgb(scheme); // 0xFFD3BCFD
```
