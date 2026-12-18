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
// NOTICE.md. Upstream: material_color_utilities 0.13.0, lib/scheme/scheme_tonal_spot.dart.
// osprey: namespace=material_color_utilities
// osprey: module=SchemeTonalSpotLib
import 'dynamic_scheme_lib.dart';
import 'hct_lib.dart'; // osprey#706: the function names Hct; upstream's super-parameter does not
import 'variant_lib.dart';
import 'tonal_palette_lib.dart';
import 'math_utils_lib.dart';

/// A Dynamic Color theme with low to medium colorfulness and a Tertiary
/// [TonalPalette] with a hue related to the source color. The default
/// Material You theme on Android 12 and 13.
///
/// osprey#706, osprey#736: upstream declares `class SchemeTonalSpot extends DynamicScheme` whose
/// constructor passes these palettes to `super`. A subclass does not inherit its superclass's fields
/// here, and a function cannot be named `SchemeTonalSpot`, so this function builds the scheme.
DynamicScheme schemeTonalSpot({
  required Hct sourceColorHct,
  required bool isDark,
  required double contrastLevel,
}) => DynamicScheme(
  sourceColorHct: sourceColorHct,
  isDark: isDark,
  contrastLevel: contrastLevel,
  variant: Variant.tonalSpot,
  primaryPalette: TonalPalette.of(sourceColorHct.hue, 36.0),
  secondaryPalette: TonalPalette.of(sourceColorHct.hue, 16.0),
  tertiaryPalette: TonalPalette.of(
    MathUtils.sanitizeDegreesDouble(sourceColorHct.hue + 60.0),
    24.0,
  ),
  neutralPalette: TonalPalette.of(sourceColorHct.hue, 6.0),
  neutralVariantPalette: TonalPalette.of(sourceColorHct.hue, 8.0),
);
