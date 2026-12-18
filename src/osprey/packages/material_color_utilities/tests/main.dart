// osprey: flavor=dart

import 'package:material_color_utilities/color_space.dart';
import 'package:material_color_utilities/dynamic_colors.dart';
import 'package:material_color_utilities/hct_space.dart';

/// E2E suite for `@osprey/material-color-utilities` ([FLUTTER-APP-SEED]): every Material 3 role of
/// seven seeds, light and dark, at five contrast levels, and the HCT solver over a grid of hues, chromas and tones.
/// expected_output.txt is upstream material_color_utilities 0.13.0 running the same calls in Dart.

/// The seeds: Flutter's deep purple, blue, red, green and grey, the Material 3 baseline, and a cyan.
const List<int> seeds = [0xFF673AB7, 0xFF2196F3, 0xFFF44336, 0xFF4CAF50, 0xFF9E9E9E, 0xFF6750A4, 0xFF00BCD4];

/// The roles `ColorScheme.fromSeed` reads.
const List<MaterialDynamicColors> roles = [
  MaterialDynamicColors.primary,
  MaterialDynamicColors.onPrimary,
  MaterialDynamicColors.primaryContainer,
  MaterialDynamicColors.onPrimaryContainer,
  MaterialDynamicColors.inversePrimary,
  MaterialDynamicColors.surface,
  MaterialDynamicColors.surfaceDim,
  MaterialDynamicColors.surfaceBright,
  MaterialDynamicColors.surfaceContainerLow,
  MaterialDynamicColors.surfaceContainerHighest,
  MaterialDynamicColors.onSurface,
  MaterialDynamicColors.onSurfaceVariant,
  MaterialDynamicColors.inverseSurface,
  MaterialDynamicColors.outline,
  MaterialDynamicColors.outlineVariant,
  MaterialDynamicColors.secondary,
  MaterialDynamicColors.secondaryContainer,
  MaterialDynamicColors.onSecondaryContainer,
  MaterialDynamicColors.shadow,
];

/// One line per seed, brightness and contrast level: the seed's hue in thousandths of a degree, then every role.
String schemeLine(int seed, bool dark, double contrastLevel) {
  final source = Hct.fromInt(seed);
  final scheme = SchemeTonalSpot(sourceColorHct: source, isDark: dark, contrastLevel: contrastLevel);
  final argbs = [for (final role in roles) '${role.getArgb(scheme)}'];
  return 'seed $seed dark $dark contrast $contrastLevel hue ${MathUtils.roundToInt(source.hue * 1000.0)} roles ${argbs.join(' ')}';
}

/// One line per hue: the solved color at each chroma and tone.
String solverLine(double hue) {
  final argbs = [
    for (final chroma in [0.0, 10.0, 50.0, 120.0])
      for (final tone in [0.0, 5.0, 30.0, 50.0, 70.0, 95.0, 100.0]) '${HctSolver.solveToInt(hue, chroma, tone)}',
  ];
  return 'hue $hue ${argbs.join(' ')}';
}

/// The report, line by line.
List<String> report() => [
  for (final seed in seeds)
    for (final dark in [false, true])
      for (final level in [-1.0, -0.5, 0.0, 0.5, 1.0]) schemeLine(seed, dark, level),
  for (final hue in [0.0, 30.0, 60.0, 90.0, 120.0, 150.0, 180.0, 210.0, 240.0, 270.0, 300.0, 330.0, 359.9, 420.0])
    solverLine(hue),
  'contrast ${MathUtils.roundToInt(Contrast.ratioOfTones(0.0, 100.0) * 1000.0)} '
      '${MathUtils.roundToInt(Contrast.lighter(tone: 40.0, ratio: 4.5) * 1000.0)} '
      '${MathUtils.roundToInt(Contrast.darker(tone: 60.0, ratio: 4.5) * 1000.0)} '
      '${MathUtils.roundToInt(Contrast.lighter(tone: 90.0, ratio: 21.0) * 1000.0)}',
  'palette ${TonalPalette.of(270.0, 36.0).get(40.0)} ${TonalPalette.of(270.0, 36.0).get(80.0)} ${TonalPalette.of(270.0, 36.0).get(95.0)}',
  'lstar ${MathUtils.roundToInt(ColorUtils.lstarFromArgb(0xFF6750A4))} ${ColorUtils.argbFromLstar(50.0)} ${ColorUtils.argbFromLinrgb(const Vector3(20.0, 40.0, 60.0))}',
  'extra ${MathUtils.roundToInt(Contrast.darker(tone: 10.0, ratio: 21.0) * 1000.0)} ${MathUtils.roundToInt(MathUtils.lerp(10.0, 20.0, 0.25) * 1000.0)} ${MathUtils.roundToInt(MathUtils.sanitizeDegreesDouble(-30.0) * 1000.0)}',
];

main() {
  final lines = switch (attempt(() => report())) {
    Success(value: final shown) => shown,
    _ => ['arithmetic fault'],
  };
  for (final line in lines) {
    print(line);
  }
}
