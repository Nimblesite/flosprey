// Copyright 2021 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// Modified (Apache-2.0 §4(b)): ported from material_color_utilities 0.13.0 contrast/contrast.dart,
// dynamiccolor/src/contrast_curve.dart, dynamiccolor/src/tone_delta_pair.dart,
// palettes/tonal_palette.dart, dynamiccolor/dynamic_scheme.dart, scheme/scheme_tonal_spot.dart,
// dynamiccolor/dynamic_color.dart and dynamiccolor/material_dynamic_colors.dart. The workarounds are
// listed in NOTICE.md.
// osprey: namespace=material_color_utilities
// osprey: module=DynamicColors

import 'dart:math';

import 'color_space.dart';
import 'hct_space.dart';

/// Material 3 color roles resolved against a tonal-spot scheme: palettes, contrast and tone rules
/// ([FLUTTER-APP-SEED]).

/// Color science for contrast utilities.
class Contrast {
  /// Contrast ratio of two tones. T in HCT, L* in L*a*b*. Also known as luminance or perceptual
  /// luminance.
  static double ratioOfTones(double toneA, double toneB) => _ratioOfYs(
    ColorUtils.yFromLstar(MathUtils.clampDouble(0.0, 100.0, toneA)),
    ColorUtils.yFromLstar(MathUtils.clampDouble(0.0, 100.0, toneB)),
  );

  /// Contrast ratio of two Y values.
  static double _ratioOfYs(double y1, double y2) {
    final lighter = y1 > y2 ? y1 : y2;
    final darker = (lighter == y2) ? y1 : y2;
    return (lighter + 5.0) / (darker + 5.0);
  }

  /// Returns T in HCT, L* in L*a*b* >= tone parameter that ensures ratio with input T/L*. Returns -1 if
  /// ratio cannot be achieved.
  static double lighter({required double tone, required double ratio}) {
    if (tone < 0.0 || tone > 100.0) {
      return -1.0;
    }
    final darkY = ColorUtils.yFromLstar(tone);
    final lightY = ratio * (darkY + 5.0) - 5.0;
    return _checked(_ratioOfYs(lightY, darkY), ratio, ColorUtils.lstarFromY(lightY) + 0.4);
  }

  /// Returns T in HCT, L* in L*a*b* <= tone parameter that ensures ratio with input T/L*. Returns -1 if
  /// ratio cannot be achieved.
  static double darker({required double tone, required double ratio}) {
    if (tone < 0.0 || tone > 100.0) {
      return -1.0;
    }
    final lightY = ColorUtils.yFromLstar(tone);
    final darkY = ((lightY + 5.0) / ratio) - 5.0;
    return _checked(_ratioOfYs(lightY, darkY), ratio, ColorUtils.lstarFromY(darkY) - 0.4);
  }

  /// [returnValue] when [realContrast] reaches [ratio] closely enough and it is a tone; -1 otherwise.
  static double _checked(double realContrast, double ratio, double returnValue) {
    if (realContrast < ratio && (realContrast - ratio).abs() > 0.04) {
      return -1.0;
    }
    return returnValue < 0.0 || returnValue > 100.0 ? -1.0 : returnValue;
  }

}

/// A class containing a value that changes with the contrast level. Usually represents the contrast
/// requirements for a dynamic color on its background.
class ContrastCurve {
  /// The value at contrast level -1.0.
  final double low;
  /// The value at contrast level 0.0.
  final double normal;
  /// The value at contrast level 0.5.
  final double medium;
  /// The value at contrast level 1.0.
  final double high;

  /// The curve through [low], [normal], [medium] and [high].
  const ContrastCurve(this.low, this.normal, this.medium, this.high);

  /// Returns the value at a given contrast level, -1.0 to 1.0.
  double get(double contrastLevel) {
    // Separate `if`s: an `else if` chain of returns fails to compile (osprey#713).
    if (contrastLevel <= -1.0) {
      return low;
    }
    if (contrastLevel < 0.0) {
      return MathUtils.lerp(low, normal, contrastLevel + 1.0);
    }
    if (contrastLevel < 0.5) {
      return MathUtils.lerp(normal, medium, contrastLevel / 0.5);
    }
    if (contrastLevel < 1.0) {
      return MathUtils.lerp(medium, high, (contrastLevel - 0.5) / 0.5);
    }
    return high;
  }
}

/// A convenience class for retrieving colors that are constant in hue and chroma, but vary in tone.
class TonalPalette {
  /// The hue of every color in the palette.
  final double hue;
  /// The chroma every color in the palette asks for.
  final double chroma;

  /// The palette of [hue] and [chroma].
  const TonalPalette._(this.hue, this.chroma);

  /// Create colors using [hue] and [chroma].
  static TonalPalette of(double hue, double chroma) => TonalPalette._(hue, chroma);

  /// Returns the ARGB representation of an HCT color at the given [tone].
  int get(double tone) => getHct(tone).toInt();

  /// Returns the HCT color for the given [tone].
  Hct getHct(double tone) => Hct.from(hue, chroma, tone);
}

/// A calm theme, sedated colors that aren't particularly chromatic. Upstream's `SchemeTonalSpot` holds
/// the palettes a `SchemeTonalSpot` passes it; here the one variant ported is the scheme type and its
/// palettes are getters.
class SchemeTonalSpot {
  /// The seed color.
  final Hct sourceColorHct;
  /// Whether the scheme is dark.
  final bool isDark;
  /// The contrast level, from -1.0 to 1.0; 0.0 is the default.
  final double contrastLevel;

  /// The tonal-spot scheme of [sourceColorHct].
  const SchemeTonalSpot({required this.sourceColorHct, required this.isDark, required this.contrastLevel});

  /// Primary colors: the source hue at chroma 36.
  TonalPalette get primaryPalette => TonalPalette.of(sourceColorHct.hue, 36.0);

  /// Secondary colors: the source hue at chroma 16.
  TonalPalette get secondaryPalette => TonalPalette.of(sourceColorHct.hue, 16.0);

  /// Neutral colors: the source hue at chroma 6.
  TonalPalette get neutralPalette => TonalPalette.of(sourceColorHct.hue, 6.0);

  /// Neutral variant colors: the source hue at chroma 8.
  TonalPalette get neutralVariantPalette => TonalPalette.of(sourceColorHct.hue, 8.0);
}

/// The Material Design 3 color roles a tonal-spot scheme resolves. Upstream declares each role as a
/// static `DynamicColor` whose palette, tone, background, contrast curve and tone-delta pair are
/// closures; here each role is an enum case and those closures are its members.
enum MaterialDynamicColors {
  surface,
  surfaceDim,
  surfaceBright,
  surfaceContainerLow,
  surfaceContainerHighest,
  onSurface,
  onSurfaceVariant,
  inverseSurface,
  outline,
  outlineVariant,
  shadow,
  primary,
  onPrimary,
  primaryContainer,
  onPrimaryContainer,
  inversePrimary,
  secondary,
  secondaryContainer,
  onSecondaryContainer,
}

/// The members upstream's `DynamicColor` gives each role: palette, tone, background, contrast curve
/// and tone-delta pair, as switches over the role.
extension DynamicColorRole on MaterialDynamicColors {

  /// The palette this role takes its hue and chroma from.
  TonalPalette palette(SchemeTonalSpot s) => switch (this) {
    MaterialDynamicColors.primary => s.primaryPalette,
    MaterialDynamicColors.onPrimary => s.primaryPalette,
    MaterialDynamicColors.primaryContainer => s.primaryPalette,
    MaterialDynamicColors.onPrimaryContainer => s.primaryPalette,
    MaterialDynamicColors.inversePrimary => s.primaryPalette,
    MaterialDynamicColors.secondary => s.secondaryPalette,
    MaterialDynamicColors.secondaryContainer => s.secondaryPalette,
    MaterialDynamicColors.onSecondaryContainer => s.secondaryPalette,
    MaterialDynamicColors.onSurfaceVariant => s.neutralVariantPalette,
    MaterialDynamicColors.outline => s.neutralVariantPalette,
    MaterialDynamicColors.outlineVariant => s.neutralVariantPalette,
    _ => s.neutralPalette,
  };

  /// The tone this role asks for before contrast adjustments.
  double tone(SchemeTonalSpot s) => switch (this) {
    MaterialDynamicColors.surface => s.isDark ? 6.0 : 98.0,
    MaterialDynamicColors.surfaceDim => s.isDark ? 6.0 : const ContrastCurve(87.0, 87.0, 80.0, 75.0).get(s.contrastLevel),
    MaterialDynamicColors.surfaceBright => s.isDark ? const ContrastCurve(24.0, 24.0, 29.0, 34.0).get(s.contrastLevel) : 98.0,
    MaterialDynamicColors.surfaceContainerLow => s.isDark
        ? const ContrastCurve(10.0, 10.0, 11.0, 12.0).get(s.contrastLevel)
        : const ContrastCurve(96.0, 96.0, 96.0, 95.0).get(s.contrastLevel),
    MaterialDynamicColors.surfaceContainerHighest => s.isDark
        ? const ContrastCurve(22.0, 22.0, 26.0, 30.0).get(s.contrastLevel)
        : const ContrastCurve(90.0, 90.0, 84.0, 80.0).get(s.contrastLevel),
    MaterialDynamicColors.onSurface => s.isDark ? 90.0 : 10.0,
    MaterialDynamicColors.onSurfaceVariant => s.isDark ? 80.0 : 30.0,
    MaterialDynamicColors.inverseSurface => s.isDark ? 90.0 : 20.0,
    MaterialDynamicColors.outline => s.isDark ? 60.0 : 50.0,
    MaterialDynamicColors.outlineVariant => s.isDark ? 30.0 : 80.0,
    MaterialDynamicColors.shadow => 0.0,
    MaterialDynamicColors.primary => s.isDark ? 80.0 : 40.0,
    MaterialDynamicColors.onPrimary => s.isDark ? 20.0 : 100.0,
    MaterialDynamicColors.primaryContainer => s.isDark ? 30.0 : 90.0,
    MaterialDynamicColors.onPrimaryContainer => s.isDark ? 90.0 : 30.0,
    MaterialDynamicColors.inversePrimary => s.isDark ? 40.0 : 80.0,
    MaterialDynamicColors.secondary => s.isDark ? 80.0 : 40.0,
    MaterialDynamicColors.secondaryContainer => s.isDark ? 30.0 : 90.0,
    MaterialDynamicColors.onSecondaryContainer => s.isDark ? 90.0 : 30.0,
  };

  /// Whether this role is a background that other roles keep their contrast against.
  bool get isBackground => switch (this) {
    MaterialDynamicColors.surface => true,
    MaterialDynamicColors.surfaceDim => true,
    MaterialDynamicColors.surfaceBright => true,
    MaterialDynamicColors.surfaceContainerLow => true,
    MaterialDynamicColors.surfaceContainerHighest => true,
    MaterialDynamicColors.primary => true,
    MaterialDynamicColors.primaryContainer => true,
    MaterialDynamicColors.secondary => true,
    MaterialDynamicColors.secondaryContainer => true,
    _ => false,
  };

  /// The role this role keeps its contrast against; itself for none, where upstream has null.
  MaterialDynamicColors background(SchemeTonalSpot s) => switch (this) {
    MaterialDynamicColors.onSurface => highestSurface(s),
    MaterialDynamicColors.onSurfaceVariant => highestSurface(s),
    MaterialDynamicColors.outline => highestSurface(s),
    MaterialDynamicColors.outlineVariant => highestSurface(s),
    MaterialDynamicColors.primary => highestSurface(s),
    MaterialDynamicColors.primaryContainer => highestSurface(s),
    MaterialDynamicColors.onPrimary => MaterialDynamicColors.primary,
    MaterialDynamicColors.onPrimaryContainer => MaterialDynamicColors.primaryContainer,
    MaterialDynamicColors.inversePrimary => MaterialDynamicColors.inverseSurface,
    MaterialDynamicColors.secondary => highestSurface(s),
    MaterialDynamicColors.secondaryContainer => highestSurface(s),
    MaterialDynamicColors.onSecondaryContainer => MaterialDynamicColors.secondaryContainer,
    _ => this,
  };

  /// The contrast this role needs against its background at each contrast level.
  ContrastCurve contrastCurve() => switch (this) {
    MaterialDynamicColors.onSurface => const ContrastCurve(4.5, 7.0, 11.0, 21.0),
    MaterialDynamicColors.onSurfaceVariant => const ContrastCurve(3.0, 4.5, 7.0, 11.0),
    MaterialDynamicColors.outline => const ContrastCurve(1.5, 3.0, 4.5, 7.0),
    MaterialDynamicColors.outlineVariant => const ContrastCurve(1.0, 1.0, 3.0, 4.5),
    MaterialDynamicColors.primary => const ContrastCurve(3.0, 4.5, 7.0, 7.0),
    MaterialDynamicColors.onPrimary => const ContrastCurve(4.5, 7.0, 11.0, 21.0),
    MaterialDynamicColors.primaryContainer => const ContrastCurve(1.0, 1.0, 3.0, 4.5),
    MaterialDynamicColors.onPrimaryContainer => const ContrastCurve(3.0, 4.5, 7.0, 11.0),
    MaterialDynamicColors.inversePrimary => const ContrastCurve(3.0, 4.5, 7.0, 7.0),
    MaterialDynamicColors.secondary => const ContrastCurve(3.0, 4.5, 7.0, 7.0),
    MaterialDynamicColors.secondaryContainer => const ContrastCurve(1.0, 1.0, 3.0, 4.5),
    MaterialDynamicColors.onSecondaryContainer => const ContrastCurve(3.0, 4.5, 7.0, 11.0),
    _ => const ContrastCurve(1.0, 1.0, 1.0, 1.0),
  };

  /// Whether this role's tone is tied to another role's: upstream's `ToneDeltaPair` of [primary]/[primaryContainer]
  /// and [secondary]/[secondaryContainer].
  bool get hasToneDeltaPair => switch (this) {
    MaterialDynamicColors.primary => true,
    MaterialDynamicColors.primaryContainer => true,
    MaterialDynamicColors.secondary => true,
    MaterialDynamicColors.secondaryContainer => true,
    _ => false,
  };

  /// Returns an ARGB integer (i.e. a hex code).
  int getArgb(SchemeTonalSpot scheme) => this.getHct(scheme).toInt();

  /// Returns a color, expressed in the HCT color space, that this role is under the conditions in
  /// [scheme].
  Hct getHct(SchemeTonalSpot scheme) => this.palette(scheme).getHct(this.getTone(scheme));

  /// Returns a tone, T in the HCT color space, that this role is under the conditions in [scheme].
  double getTone(SchemeTonalSpot scheme) {
    final bg = this.background(scheme);
    if (bg == this) {
      return this.tone(scheme);
    }
    final bgTone = bg.getTone(scheme);
    return hasToneDeltaPair ? this._pairedTone(scheme, bgTone) : this._contrastedTone(scheme, bgTone);
  }

  /// The tone of a paired foreground/container role (`primary`/`primaryContainer` or `secondary`/`secondaryContainer`).
  /// Upstream's pairs have delta 10, polarity `nearer` and `stayTogether` false, so the container is the nearer role.
  double _pairedTone(SchemeTonalSpot scheme, double bgTone) {
    final isSecondary = this == MaterialDynamicColors.secondary || this == MaterialDynamicColors.secondaryContainer;
    final nearerRole = isSecondary ? MaterialDynamicColors.secondaryContainer : MaterialDynamicColors.primaryContainer;
    final fartherRole = isSecondary ? MaterialDynamicColors.secondary : MaterialDynamicColors.primary;
    final expansionDir = scheme.isDark ? 1.0 : -1.0;
    final nTone = nearerRole._contrastedInitialTone(scheme, bgTone);
    final fTone = fartherRole._contrastedInitialTone(scheme, bgTone);
    final tones = _outOfBand(_apart(nTone, fTone, 10.0, expansionDir), 10.0, expansionDir);
    return this == nearerRole ? tones.nearer : tones.farther;
  }

  /// This role's own tone, or the nearest tone that meets its contrast with [bgTone].
  double _contrastedInitialTone(SchemeTonalSpot scheme, double bgTone) {
    final ContrastCurve curve = this.contrastCurve();
    final desiredRatio = curve.get(scheme.contrastLevel);
    final initial = this.tone(scheme);
    if (scheme.contrastLevel < 0.0 || Contrast.ratioOfTones(bgTone, initial) < desiredRatio) {
      return DynamicColor.foregroundTone(bgTone, desiredRatio);
    }
    return initial;
  }

  /// The tone of a role with a background and no pair; a background role avoids tones 50 to 59.
  double _contrastedTone(SchemeTonalSpot scheme, double bgTone) {
    final ContrastCurve curve = this.contrastCurve();
    final desiredRatio = curve.get(scheme.contrastLevel);
    final answer = this._contrastedInitialTone(scheme, bgTone);
    if (isBackground && 50.0 <= answer && answer < 60.0) {
      return Contrast.ratioOfTones(49.0, bgTone) >= desiredRatio ? 49.0 : 60.0;
    }
    return answer;
  }
}

/// The tones of a tone-delta pair's nearer and farther roles. Upstream keeps them in two local variables.
class PairTones {
  /// The tone of the role nearer the background.
  final double nearer;

  /// The tone of the role farther from the background.
  final double farther;

  /// The pair of tones.
  const PairTones(this.nearer, this.farther);
}

/// The nearer and farther tones of a pair, moved apart until they are at least [delta] apart.
PairTones _apart(double nTone, double fTone, double delta, double expansionDir) {
  if ((fTone - nTone) * expansionDir >= delta) {
    return PairTones(nTone, fTone);
  }
  final farther = MathUtils.clampDouble(0.0, 100.0, nTone + delta * expansionDir);
  if ((farther - nTone) * expansionDir >= delta) {
    return PairTones(nTone, farther);
  }
  return PairTones(MathUtils.clampDouble(0.0, 100.0, farther - delta * expansionDir), farther);
}

/// The pair's tones moved out of 50 to 59, where tones are neither light nor dark.
/// Upstream moves both when the farther is in the band and the pair stays together; this pair does not.
PairTones _outOfBand(PairTones tones, double delta, double expansionDir) {
  final nTone = tones.nearer;
  final fTone = tones.farther;
  if (50.0 <= nTone && nTone < 60.0) {
    final moved = expansionDir > 0.0 ? 60.0 : 49.0;
    final reach = moved + delta * expansionDir;
    return PairTones(moved, expansionDir > 0.0 ? max(fTone, reach) : min(fTone, reach));
  }
  if (50.0 <= fTone && fTone < 60.0) {
    return PairTones(nTone, expansionDir > 0.0 ? 60.0 : 49.0);
  }
  return tones;
}

/// The surface with the highest tone in light themes and the lowest in dark ones.
MaterialDynamicColors highestSurface(SchemeTonalSpot s) =>
    s.isDark ? MaterialDynamicColors.surfaceBright : MaterialDynamicColors.surfaceDim;

/// The tone rules a [MaterialDynamicColors] role follows.
class DynamicColor {
  /// Given a background tone, find a foreground tone, while ensuring they reach a contrast ratio that is
  /// as close to [ratio] as possible.
  static double foregroundTone(double bgTone, double ratio) {
    // Upstream's `Contrast.lighterUnsafe` and `darkerUnsafe`: 100 and 0 when the ratio is out of reach.
    final lighterSafe = Contrast.lighter(tone: bgTone, ratio: ratio);
    final darkerSafe = Contrast.darker(tone: bgTone, ratio: ratio);
    final lighterTone = lighterSafe < 0.0 ? 100.0 : lighterSafe;
    final darkerTone = darkerSafe < 0.0 ? 0.0 : darkerSafe;
    final lighterRatio = Contrast.ratioOfTones(lighterTone, bgTone);
    final darkerRatio = Contrast.ratioOfTones(darkerTone, bgTone);
    if (tonePrefersLightForeground(bgTone)) {
      final negligibleDifference =
          (lighterRatio - darkerRatio).abs() < 0.1 && lighterRatio < ratio && darkerRatio < ratio;
      return lighterRatio >= ratio || lighterRatio >= darkerRatio || negligibleDifference ? lighterTone : darkerTone;
    }
    return darkerRatio >= ratio || darkerRatio >= lighterRatio ? darkerTone : lighterTone;
  }

  /// People prefer white foregrounds on ~T60-70. Observed over time, and also by Andrew Somers during
  /// research for APCA.
  static bool tonePrefersLightForeground(double tone) => MathUtils.roundToInt(tone) < 60;
}
