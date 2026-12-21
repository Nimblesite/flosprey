// Copyright 2022 Google LLC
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
// Modified by Nimblesite for Osprey: each change is marked with its osprey issue and listed in
// NOTICE.md. Upstream: material_color_utilities 0.13.0, lib/dynamiccolor/material_dynamic_colors.dart.
// osprey: namespace=material_color_utilities
// osprey: module=MaterialDynamicColorsLib

import 'dart:math'; // osprey#724: upstream imports it `as math`

import 'dislike_analyzer_lib.dart';
import 'hct_lib.dart';
import 'dynamic_color_lib.dart';
import 'dynamic_scheme_lib.dart';
import 'contrast_curve_lib.dart';
import 'tone_delta_pair_lib.dart';
import 'variant_lib.dart';

bool _isFidelity(DynamicScheme scheme) =>
    scheme.variant == Variant.fidelity || scheme.variant == Variant.content;

bool _isMonochrome(DynamicScheme scheme) =>
    scheme.variant == Variant.monochrome;

/// Tokens, or named colors, in the Material Design system.
class MaterialDynamicColors {
  static const double contentAccentToneDelta = 15.0;
  static DynamicColor highestSurface(DynamicScheme s) {
    return s.isDark ? surfaceBright : surfaceDim;
  }

  static final DynamicColor primaryPaletteKeyColor = DynamicColor.fromPalette(
    name: 'primary_palette_key_color',
    palette: (s) => s.primaryPalette,
    tone: (s) => s.primaryPalette.keyColor.tone,
  );

  static final DynamicColor secondaryPaletteKeyColor = DynamicColor.fromPalette(
    name: 'secondary_palette_key_color',
    palette: (s) => s.secondaryPalette,
    tone: (s) => s.secondaryPalette.keyColor.tone,
  );

  static final DynamicColor tertiaryPaletteKeyColor = DynamicColor.fromPalette(
    name: 'tertiary_palette_key_color',
    palette: (s) => s.tertiaryPalette,
    tone: (s) => s.tertiaryPalette.keyColor.tone,
  );

  static final DynamicColor neutralPaletteKeyColor = DynamicColor.fromPalette(
    name: 'neutral_palette_key_color',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.neutralPalette.keyColor.tone,
  );

  static final DynamicColor neutralVariantPaletteKeyColor =
      DynamicColor.fromPalette(
        name: 'neutral_variant_palette_key_color',
        palette: (s) => s.neutralVariantPalette,
        tone: (s) => s.neutralVariantPalette.keyColor.tone,
      );

  static final DynamicColor background = DynamicColor.fromPalette(
    name: 'background',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.isDark ? 6.0 : 98.0,
    isBackground: true,
  );

  static final DynamicColor onBackground = DynamicColor.fromPalette(
    name: 'on_background',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.isDark ? 90.0 : 10.0,
    background: (s) => MaterialDynamicColors.background,
    contrastCurve: ContrastCurve(3.0, 3.0, 4.5, 7.0),
  );

  static final DynamicColor surface = DynamicColor.fromPalette(
    name: 'surface',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.isDark ? 6.0 : 98.0,
    isBackground: true,
  );

  static final DynamicColor surfaceDim = DynamicColor.fromPalette(
    name: 'surface_dim',
    palette: (s) => s.neutralPalette,
    tone:
        (s) =>
            s.isDark ? 6.0 : ContrastCurve(87.0, 87.0, 80.0, 75.0).get(s.contrastLevel),
    isBackground: true,
  );

  static final DynamicColor surfaceBright = DynamicColor.fromPalette(
    name: 'surface_bright',
    palette: (s) => s.neutralPalette,
    tone:
        (s) =>
            s.isDark ? ContrastCurve(24.0, 24.0, 29.0, 34.0).get(s.contrastLevel) : 98.0,
    isBackground: true,
  );

  static final DynamicColor surfaceContainerLowest = DynamicColor.fromPalette(
    name: 'surface_container_lowest',
    palette: (s) => s.neutralPalette,
    tone:
        (s) => s.isDark ? ContrastCurve(4.0, 4.0, 2.0, 0.0).get(s.contrastLevel) : 100.0,
    isBackground: true,
  );

  static final DynamicColor surfaceContainerLow = DynamicColor.fromPalette(
    name: 'surface_container_low',
    palette: (s) => s.neutralPalette,
    tone:
        (s) =>
            s.isDark
                ? ContrastCurve(10.0, 10.0, 11.0, 12.0).get(s.contrastLevel)
                : ContrastCurve(96.0, 96.0, 96.0, 95.0).get(s.contrastLevel),
    isBackground: true,
  );

  static final DynamicColor surfaceContainer = DynamicColor.fromPalette(
    name: 'surface_container',
    palette: (s) => s.neutralPalette,
    tone:
        (s) =>
            s.isDark
                ? ContrastCurve(12.0, 12.0, 16.0, 20.0).get(s.contrastLevel)
                : ContrastCurve(94.0, 94.0, 92.0, 90.0).get(s.contrastLevel),
    isBackground: true,
  );

  static final DynamicColor surfaceContainerHigh = DynamicColor.fromPalette(
    name: 'surface_container_high',
    palette: (s) => s.neutralPalette,
    tone:
        (s) =>
            s.isDark
                ? ContrastCurve(17.0, 17.0, 21.0, 25.0).get(s.contrastLevel)
                : ContrastCurve(92.0, 92.0, 88.0, 85.0).get(s.contrastLevel),
    isBackground: true,
  );

  static final DynamicColor surfaceContainerHighest = DynamicColor.fromPalette(
    name: 'surface_container_highest',
    palette: (s) => s.neutralPalette,
    tone:
        (s) =>
            s.isDark
                ? ContrastCurve(22.0, 22.0, 26.0, 30.0).get(s.contrastLevel)
                : ContrastCurve(90.0, 90.0, 84.0, 80.0).get(s.contrastLevel),
    isBackground: true,
  );

  static final DynamicColor onSurface = DynamicColor.fromPalette(
    name: 'on_surface',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.isDark ? 90.0 : 10.0,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor surfaceVariant = DynamicColor.fromPalette(
    name: 'surface_variant',
    palette: (s) => s.neutralVariantPalette,
    tone: (s) => s.isDark ? 30.0 : 90.0,
    isBackground: true,
  );

  static final DynamicColor onSurfaceVariant = DynamicColor.fromPalette(
    name: 'on_surface_variant',
    palette: (s) => s.neutralVariantPalette,
    tone: (s) => s.isDark ? 80.0 : 30.0,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor inverseSurface = DynamicColor.fromPalette(
    name: 'inverse_surface',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.isDark ? 90.0 : 20.0,
  );

  static final DynamicColor inverseOnSurface = DynamicColor.fromPalette(
    name: 'inverse_on_surface',
    palette: (s) => s.neutralPalette,
    tone: (s) => s.isDark ? 20.0 : 95.0,
    background: (s) => MaterialDynamicColors.inverseSurface,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor outline = DynamicColor.fromPalette(
    name: 'outline',
    palette: (s) => s.neutralVariantPalette,
    tone: (s) => s.isDark ? 60.0 : 50.0,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.5, 3.0, 4.5, 7.0),
  );

  static final DynamicColor outlineVariant = DynamicColor.fromPalette(
    name: 'outline_variant',
    palette: (s) => s.neutralVariantPalette,
    tone: (s) => s.isDark ? 30.0 : 80.0,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
  );

  static final DynamicColor shadow = DynamicColor.fromPalette(
    name: 'shadow',
    palette: (s) => s.neutralPalette,
    tone: (s) => 0.0,
  );

  static final DynamicColor scrim = DynamicColor.fromPalette(
    name: 'scrim',
    palette: (s) => s.neutralPalette,
    tone: (s) => 0.0,
  );

  static final DynamicColor surfaceTint = DynamicColor.fromPalette(
    name: 'surface_tint',
    palette: (s) => s.primaryPalette,
    tone: (s) => s.isDark ? 80.0 : 40.0,
    isBackground: true,
  );

  static final DynamicColor primary = DynamicColor.fromPalette(
    name: 'primary',
    palette: (s) => s.primaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 100.0 : 0.0;
      }
      return s.isDark ? 80.0 : 40.0;
    },
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.primaryContainer,
          MaterialDynamicColors.primary,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onPrimary = DynamicColor.fromPalette(
    name: 'on_primary',
    palette: (s) => s.primaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 10.0 : 90.0;
      }
      return s.isDark ? 20.0 : 100.0;
    },
    background: (s) => MaterialDynamicColors.primary,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor primaryContainer = DynamicColor.fromPalette(
    name: 'primary_container',
    palette: (s) => s.primaryPalette,
    tone: (s) {
      if (_isFidelity(s)) {
        return s.sourceColorHct.tone;
      }
      if (_isMonochrome(s)) {
        return s.isDark ? 85.0 : 25.0;
      }
      return s.isDark ? 30.0 : 90.0;
    },
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.primaryContainer,
          MaterialDynamicColors.primary,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onPrimaryContainer = DynamicColor.fromPalette(
    name: 'on_primary_container',
    palette: (s) => s.primaryPalette,
    tone: (s) {
      if (_isFidelity(s)) {
        return DynamicColor.foregroundTone(
          MaterialDynamicColors.primaryContainer.tone(s),
          4.5,
        );
      }
      if (_isMonochrome(s)) {
        return s.isDark ? 0.0 : 100.0;
      }
      return s.isDark ? 90.0 : 30.0;
    },
    background: (s) => MaterialDynamicColors.primaryContainer,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor inversePrimary = DynamicColor.fromPalette(
    name: 'inverse_primary',
    palette: (s) => s.primaryPalette,
    tone: (s) => s.isDark ? 40.0 : 80.0,
    background: (s) => MaterialDynamicColors.inverseSurface,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 7.0),
  );

  static final DynamicColor secondary = DynamicColor.fromPalette(
    name: 'secondary',
    palette: (s) => s.secondaryPalette,
    tone: (s) => s.isDark ? 80.0 : 40.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.secondaryContainer,
          MaterialDynamicColors.secondary,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onSecondary = DynamicColor.fromPalette(
    name: 'on_secondary',
    palette: (s) => s.secondaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 10.0 : 100.0;
      } else {
        return s.isDark ? 20.0 : 100.0;
      }
    },
    background: (s) => MaterialDynamicColors.secondary,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor secondaryContainer = DynamicColor.fromPalette(
    name: 'secondary_container',
    palette: (s) => s.secondaryPalette,
    tone: (s) => _withoutArith(attempt(() {
      final initialTone = s.isDark ? 30.0 : 90.0;
      if (_isMonochrome(s)) {
        return s.isDark ? 30.0 : 85.0;
      }
      if (!_isFidelity(s)) {
        return initialTone;
      }
      return _findDesiredChromaByTone(
        s.secondaryPalette.hue,
        s.secondaryPalette.chroma,
        initialTone,
        s.isDark ? false : true,
      );
    })),
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.secondaryContainer,
          MaterialDynamicColors.secondary,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onSecondaryContainer = DynamicColor.fromPalette(
    name: 'on_secondary_container',
    palette: (s) => s.secondaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 90.0 : 10.0;
      }
      if (!_isFidelity(s)) {
        return s.isDark ? 90.0 : 30.0;
      }
      return DynamicColor.foregroundTone(
        MaterialDynamicColors.secondaryContainer.tone(s),
        4.5,
      );
    },
    background: (s) => MaterialDynamicColors.secondaryContainer,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor tertiary = DynamicColor.fromPalette(
    name: 'tertiary',
    palette: (s) => s.tertiaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 90.0 : 25.0;
      }
      return s.isDark ? 80.0 : 40.0;
    },
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.tertiaryContainer,
          MaterialDynamicColors.tertiary,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onTertiary = DynamicColor.fromPalette(
    name: 'on_tertiary',
    palette: (s) => s.tertiaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 10.0 : 90.0;
      }
      return s.isDark ? 20.0 : 100.0;
    },
    background: (s) => MaterialDynamicColors.tertiary,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor tertiaryContainer = DynamicColor.fromPalette(
    name: 'tertiary_container',
    palette: (s) => s.tertiaryPalette,
    tone: (s) => _withoutArith(attempt(() {
      if (_isMonochrome(s)) {
        return s.isDark ? 60.0 : 49.0;
      }
      if (!_isFidelity(s)) {
        return s.isDark ? 30.0 : 90.0;
      }
      final proposedHct = s.tertiaryPalette.getHct(s.sourceColorHct.tone);
      return DislikeAnalyzer.fixIfDisliked(proposedHct).tone;
    })),
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.tertiaryContainer,
          MaterialDynamicColors.tertiary,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onTertiaryContainer = DynamicColor.fromPalette(
    name: 'on_tertiary_container',
    palette: (s) => s.tertiaryPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 0.0 : 100.0;
      }
      if (!_isFidelity(s)) {
        return s.isDark ? 90.0 : 30.0;
      }
      return DynamicColor.foregroundTone(
        MaterialDynamicColors.tertiaryContainer.tone(s),
        4.5,
      );
    },
    background: (s) => MaterialDynamicColors.tertiaryContainer,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor error = DynamicColor.fromPalette(
    name: 'error',
    palette: (s) => s.errorPalette,
    tone: (s) => s.isDark ? 80.0 : 40.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 7.0),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.errorContainer,
          MaterialDynamicColors.error,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onError = DynamicColor.fromPalette(
    name: 'on_error',
    palette: (s) => s.errorPalette,
    tone: (s) => s.isDark ? 20.0 : 100.0,
    background: (s) => MaterialDynamicColors.error,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor errorContainer = DynamicColor.fromPalette(
    name: 'error_container',
    palette: (s) => s.errorPalette,
    tone: (s) => s.isDark ? 30.0 : 90.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.errorContainer,
          MaterialDynamicColors.error,
          10.0,
          TonePolarity.nearer,
          false,
        ),
  );

  static final DynamicColor onErrorContainer = DynamicColor.fromPalette(
    name: 'on_error_container',
    palette: (s) => s.errorPalette,
    tone: (s) {
      if (_isMonochrome(s)) {
        return s.isDark ? 90.0 : 10.0;
      }
      return s.isDark ? 90.0 : 30.0;
    },
    background: (s) => MaterialDynamicColors.errorContainer,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor primaryFixed = DynamicColor.fromPalette(
    name: 'primary_fixed',
    palette: (s) => s.primaryPalette,
    tone: (s) => _isMonochrome(s) ? 40.0 : 90.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.primaryFixed,
          MaterialDynamicColors.primaryFixedDim,
          10.0,
          TonePolarity.lighter,
          true,
        ),
  );

  static final DynamicColor primaryFixedDim = DynamicColor.fromPalette(
    name: 'primary_fixed_dim',
    palette: (s) => s.primaryPalette,
    tone: (s) => _isMonochrome(s) ? 30.0 : 80.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.primaryFixed,
          MaterialDynamicColors.primaryFixedDim,
          10.0,
          TonePolarity.lighter,
          true,
        ),
  );

  static final DynamicColor onPrimaryFixed = DynamicColor.fromPalette(
    name: 'on_primary_fixed',
    palette: (s) => s.primaryPalette,
    tone: (s) => _isMonochrome(s) ? 100.0 : 10.0,
    background: (s) => MaterialDynamicColors.primaryFixedDim,
    secondBackground: (s) => MaterialDynamicColors.primaryFixed,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor onPrimaryFixedVariant = DynamicColor.fromPalette(
    name: 'on_primary_fixed_variant',
    palette: (s) => s.primaryPalette,
    tone: (s) => _isMonochrome(s) ? 90.0 : 30.0,
    background: (s) => MaterialDynamicColors.primaryFixedDim,
    secondBackground: (s) => MaterialDynamicColors.primaryFixed,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor secondaryFixed = DynamicColor.fromPalette(
    name: 'secondary_fixed',
    palette: (s) => s.secondaryPalette,
    tone: (s) => _isMonochrome(s) ? 80.0 : 90.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.secondaryFixed,
          MaterialDynamicColors.secondaryFixedDim,
          10.0,
          TonePolarity.lighter,
          true,
        ),
  );

  static final DynamicColor secondaryFixedDim = DynamicColor.fromPalette(
    name: 'secondary_fixed_dim',
    palette: (s) => s.secondaryPalette,
    tone: (s) => _isMonochrome(s) ? 70.0 : 80.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.secondaryFixed,
          MaterialDynamicColors.secondaryFixedDim,
          10.0,
          TonePolarity.lighter,
          true,
        ),
  );

  static final DynamicColor onSecondaryFixed = DynamicColor.fromPalette(
    name: 'on_secondary_fixed',
    palette: (s) => s.secondaryPalette,
    tone: (s) => 10.0,
    background: (s) => MaterialDynamicColors.secondaryFixedDim,
    secondBackground: (s) => MaterialDynamicColors.secondaryFixed,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor onSecondaryFixedVariant = DynamicColor.fromPalette(
    name: 'on_secondary_fixed_variant',
    palette: (s) => s.secondaryPalette,
    tone: (s) => _isMonochrome(s) ? 25.0 : 30.0,
    background: (s) => MaterialDynamicColors.secondaryFixedDim,
    secondBackground: (s) => MaterialDynamicColors.secondaryFixed,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  static final DynamicColor tertiaryFixed = DynamicColor.fromPalette(
    name: 'tertiary_fixed',
    palette: (s) => s.tertiaryPalette,
    tone: (s) => _isMonochrome(s) ? 40.0 : 90.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.tertiaryFixed,
          MaterialDynamicColors.tertiaryFixedDim,
          10.0,
          TonePolarity.lighter,
          true,
        ),
  );

  static final DynamicColor tertiaryFixedDim = DynamicColor.fromPalette(
    name: 'tertiary_fixed_dim',
    palette: (s) => s.tertiaryPalette,
    tone: (s) => _isMonochrome(s) ? 30.0 : 80.0,
    isBackground: true,
    background: MaterialDynamicColors.highestSurface,
    contrastCurve: ContrastCurve(1.0, 1.0, 3.0, 4.5),
    toneDeltaPair:
        (s) => ToneDeltaPair(
          MaterialDynamicColors.tertiaryFixed,
          MaterialDynamicColors.tertiaryFixedDim,
          10.0,
          TonePolarity.lighter,
          true,
        ),
  );

  static final DynamicColor onTertiaryFixed = DynamicColor.fromPalette(
    name: 'on_tertiary_fixed',
    palette: (s) => s.tertiaryPalette,
    tone: (s) => _isMonochrome(s) ? 100.0 : 10.0,
    background: (s) => MaterialDynamicColors.tertiaryFixedDim,
    secondBackground: (s) => MaterialDynamicColors.tertiaryFixed,
    contrastCurve: ContrastCurve(4.5, 7.0, 11.0, 21.0),
  );

  static final DynamicColor onTertiaryFixedVariant = DynamicColor.fromPalette(
    name: 'on_tertiary_fixed_variant',
    palette: (s) => s.tertiaryPalette,
    tone: (s) => _isMonochrome(s) ? 90.0 : 30.0,
    background: (s) => MaterialDynamicColors.tertiaryFixedDim,
    secondBackground: (s) => MaterialDynamicColors.tertiaryFixed,
    contrastCurve: ContrastCurve(3.0, 4.5, 7.0, 11.0),
  );

  // Checked integer arithmetic in HctSolver performs `Arith.overflow`, which a function field's row omits.
  static double _withoutArith(Result<double, ArithFault> tone) => switch (tone) {
    Success(value: final v) => v,
    _ => 0.0,
  };

  static double _findDesiredChromaByTone(
    double hue,
    double chroma,
    double tone,
    bool byDecreasingTone,
  ) {
    var answer = tone;

    var closestToChroma = Hct.from(hue, chroma, tone);
    if (closestToChroma.chroma < chroma) {
      var chromaPeak = closestToChroma.chroma;
      while (closestToChroma.chroma < chroma) {
        answer += byDecreasingTone ? -1.0 : 1.0;
        final potentialSolution = Hct.from(hue, chroma, answer);
        if (chromaPeak > potentialSolution.chroma) {
          break;
        }
        if ((potentialSolution.chroma - chroma).abs() < 0.4) {
          break;
        }

        final potentialDelta = (potentialSolution.chroma - chroma).abs();
        final currentDelta = (closestToChroma.chroma - chroma).abs();
        if (potentialDelta < currentDelta) {
          closestToChroma = potentialSolution;
        }
        chromaPeak = max(chromaPeak, potentialSolution.chroma);
      }
    }

    return answer;
  }
}
