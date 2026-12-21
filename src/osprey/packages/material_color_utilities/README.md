# @osprey/material-color-utilities

Osprey port of [material_color_utilities](https://pub.dev/packages/material_color_utilities) 0.13.0's HCT color space and dynamic color: upstream's own files for everything the Flutter SDK's `ColorScheme.fromSeed` builds, each change marked with its osprey issue. `@osprey/flosprey` uses it for `ColorScheme.fromSeed`. This is not the official package and is not endorsed by its authors; see [NOTICE.md](NOTICE.md) for what was ported and how it differs.

```dart
import 'package:material_color_utilities/hct_lib.dart';
import 'package:material_color_utilities/material_dynamic_colors_lib.dart';
import 'package:material_color_utilities/scheme_tonal_spot_lib.dart';

final scheme = SchemeTonalSpot(sourceColorHct: Hct.fromInt(0xFF673AB7), isDark: false, contrastLevel: 0.0);
final inversePrimary = MaterialDynamicColors.inversePrimary.getArgb(scheme); // 0xFFD3BCFD
```
