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
// Modified (Apache-2.0 §4(b)): ported from material_color_utilities 0.13.0 utils/math_utils.dart,
// utils/color_utils.dart, hct/viewing_conditions.dart, hct/cam16.dart, hct/src/hct_solver.dart and
// hct/hct.dart, keeping only what a tonal-spot scheme reads. The workarounds are listed in NOTICE.md.
// osprey: namespace=material_color_utilities
// osprey: module=ColorSpace

import 'dart:math';

/// Color math the HCT solver builds on: vectors, sRGB and L* conversions, viewing conditions and
/// CAM16 ([FLUTTER-APP-SEED]).

/// Three components: a linear RGB or XYZ color, or a row of a matrix. Upstream uses a
/// three-element `List<double>`, whose index reads perform `DartThrow` here.
class Vector3 {
  /// The first component: red, or X.
  final double x;

  /// The second component: green, or Y.
  final double y;

  /// The third component: blue, or Z.
  final double z;

  /// The vector ([x], [y], [z]).
  const Vector3(this.x, this.y, this.z);

  /// The component on [axis]: [x] for 0, [y] for 1 and [z] otherwise.
  double at(int axis) => axis == 0 ? x : (axis == 1 ? y : z);

  /// The dot product with [other].
  double dot(Vector3 other) => x * other.x + y * other.y + z * other.z;

  /// This row vector times the 3x3 matrix with rows [row0], [row1] and [row2]; upstream's
  /// `MathUtils.matrixMultiply`.
  Vector3 times(Vector3 row0, Vector3 row1, Vector3 row2) => Vector3(dot(row0), dot(row1), dot(row2));
}

/// Utility methods for mathematical operations.
class MathUtils {
  /// `dart:math`'s `pi`, which the Dart flavor does not provide (osprey#710).
  static const double pi = 3.141592653589793;

  /// The signum function: 1.0 if [num] > 0, -1.0 if [num] < 0, and 0.0 if [num] = 0.
  static double signum(double num) => num < 0.0 ? -1.0 : (num == 0.0 ? 0.0 : 1.0);

  /// The linear interpolation function.
  static double lerp(double start, double stop, double amount) => (1.0 - amount) * start + amount * stop;

  /// Clamps an integer between two integers.
  static int clampInt(int min, int max, int input) => input < min ? min : (input > max ? max : input);

  /// Clamps a floating-point number between two floating-point numbers.
  static double clampDouble(double min, double max, double input) => input < min ? min : (input > max ? max : input);

  /// Sanitizes a degree measure as a floating-point number in [0.0, 360.0).
  static double sanitizeDegreesDouble(double degrees) {
    final wrapped = degrees % 360.0;
    return wrapped < 0.0 ? wrapped + 360.0 : wrapped;
  }

  /// Dart's `x.round()`, which the Dart flavor gives as a `double` (osprey#710).
  static int roundToInt(double x) => _toInt(x.round());

  /// Dart's `x.floor()` as an `int` (osprey#710).
  static int floorToInt(double x) => _toInt(x.floor());

  /// Dart's `x.ceil()` as an `int` (osprey#710).
  static int ceilToInt(double x) => _toInt(x.ceil());

  /// A whole [whole] as an `int`; 0 for one no `int` holds.
  static int _toInt(double whole) => switch (floatToInt(whole)) {
    Success(value: final v) => v,
    _ => 0,
  };
}

/// Color science utilities.
class ColorUtils {
  /// Linear sRGB to XYZ; upstream multiplies by the matrix `_srgbToXyz`.
  static Vector3 _srgbToXyz(Vector3 linrgb) => linrgb.times(
    const Vector3(0.41233895, 0.35762064, 0.18051042),
    const Vector3(0.2126, 0.7152, 0.0722),
    const Vector3(0.01932141, 0.11916382, 0.95034478),
  );

  /// The standard white point; white on a sunny day.
  static const Vector3 _whitePointD65 = Vector3(95.047, 100.0, 108.883);

  /// Converts a color from RGB components to ARGB format. Multiplication by 2^24, 2^16 and 2^8
  /// stands for upstream's shifts, which perform `DartThrow` here.
  static int argbFromRgb(int red, int green, int blue) =>
      0xFF000000 | (red & 255) * 65536 | (green & 255) * 256 | blue & 255;

  /// Converts a color from linear RGB components to ARGB format.
  static int argbFromLinrgb(Vector3 linrgb) =>
      argbFromRgb(delinearized(linrgb.x), delinearized(linrgb.y), delinearized(linrgb.z));

  /// Returns the red component of a color in ARGB format.
  static int redFromArgb(int argb) => argb ~/ 65536 & 255;

  /// Returns the green component of a color in ARGB format.
  static int greenFromArgb(int argb) => argb ~/ 256 & 255;

  /// Returns the blue component of a color in ARGB format.
  static int blueFromArgb(int argb) => argb & 255;

  /// Converts a color from ARGB to XYZ.
  static Vector3 xyzFromArgb(int argb) =>
      _srgbToXyz(Vector3(linearized(redFromArgb(argb)), linearized(greenFromArgb(argb)), linearized(blueFromArgb(argb))));

  /// Converts an L* value to an ARGB representation.
  static int argbFromLstar(double lstar) {
    final component = delinearized(yFromLstar(lstar));
    return argbFromRgb(component, component, component);
  }

  /// Computes the L* value of a color in ARGB representation.
  static double lstarFromArgb(int argb) => 116.0 * _labF(xyzFromArgb(argb).y / 100.0) - 16.0;

  /// Converts an L* value to a Y value.
  static double yFromLstar(double lstar) => 100.0 * _labInvf((lstar + 16.0) / 116.0);

  /// Converts a Y value to an L* value.
  static double lstarFromY(double y) => _labF(y / 100.0) * 116.0 - 16.0;

  /// Linearizes an RGB component.
  static double linearized(int rgbComponent) {
    final normalized = toFloat(rgbComponent) / 255.0;
    if (normalized <= 0.040449936) {
      return normalized / 12.92 * 100.0;
    }
    return pow((normalized + 0.055) / 1.055, 2.4) * 100.0;
  }

  /// Delinearizes an RGB component.
  static int delinearized(double rgbComponent) =>
      MathUtils.clampInt(0, 255, MathUtils.roundToInt(trueDelinearized(rgbComponent)));

  /// Delinearizes an RGB component, returning a floating-point number from 0.0 to 255.0; upstream's
  /// `HctSolver._trueDelinearized`, which [delinearized] repeats there.
  static double trueDelinearized(double rgbComponent) {
    final normalized = rgbComponent / 100.0;
    final delinearized = normalized <= 0.0031308 ? normalized * 12.92 : 1.055 * pow(normalized, 1.0 / 2.4) - 0.055;
    return delinearized * 255.0;
  }

  /// Returns the standard white point; white on a sunny day.
  static Vector3 whitePointD65() => _whitePointD65;

  /// The L*a*b* transfer function.
  static double _labF(double t) {
    final e = 216.0 / 24389.0;
    final kappa = 24389.0 / 27.0;
    return t > e ? pow(t, 1.0 / 3.0) : (kappa * t + 16.0) / 116.0;
  }

  /// The inverse of [_labF].
  static double _labInvf(double ft) {
    final e = 216.0 / 24389.0;
    final kappa = 24389.0 / 27.0;
    final ft3 = ft * ft * ft;
    return ft3 > e ? ft3 : (116.0 * ft - 16.0) / kappa;
  }
}

/// In traditional color spaces, a color can be identified solely by the observer's measurement of the
/// color. Color appearance models such as CAM16 also use information about the environment where the
/// color was observed, known as the viewing conditions.
class ViewingConditions {
  /// sRGB-like viewing conditions.
  static final ViewingConditions standard = ViewingConditions.make();

  /// sRGB-like viewing conditions.
  static final ViewingConditions sRgb = standard;

  /// The background's Y relative to the white point's.
  final double backgroundYTowhitePointY;

  /// The achromatic response to the white point.
  final double aw;

  /// The background induction factor.
  final double nbb;

  /// The chromatic induction factor.
  final double ncb;

  /// The exponential nonlinearity of the surround.
  final double c;

  /// The chromatic induction factor of the surround.
  final double nC;

  /// The degree of adaptation per channel.
  final Vector3 rgbD;

  /// The luminance-level adaptation factor.
  final double fl;

  /// [fl] to the power of 0.25.
  final double fLRoot;

  /// The base exponential nonlinearity.
  final double z;

  /// Viewing conditions from their derived values; [make] computes them.
  const ViewingConditions({
    required this.backgroundYTowhitePointY,
    required this.aw,
    required this.nbb,
    required this.ncb,
    required this.c,
    required this.nC,
    required this.rgbD,
    required this.fl,
    required this.fLRoot,
    required this.z,
  });

  /// The default viewing conditions: D65 white point, a gray world, an average surround and no
  /// discounting of the illuminant. Upstream's optional parameters keep these defaults here.
  static ViewingConditions make() {
    final whitePoint = ColorUtils.whitePointD65();
    final adaptingLuminance = 200.0 / MathUtils.pi * ColorUtils.yFromLstar(50.0) / 100.0;
    final rgbW = Vector3(
      whitePoint.x * 0.401288 + whitePoint.y * 0.650173 + whitePoint.z * -0.051461,
      whitePoint.x * -0.250268 + whitePoint.y * 1.204414 + whitePoint.z * 0.045854,
      whitePoint.x * -0.002079 + whitePoint.y * 0.048952 + whitePoint.z * 0.953127,
    );
    // An average surround (2.0) gives f = 1.0 and c = lerp(0.59, 0.69, 1.0).
    final f = 0.8 + (2.0 / 10.0);
    final c = (f >= 0.9) ? MathUtils.lerp(0.59, 0.69, (f - 0.9) * 10.0) : MathUtils.lerp(0.525, 0.59, (f - 0.8) * 10.0);
    final d = MathUtils.clampDouble(0.0, 1.0, f * (1.0 - ((1.0 / 3.6) * exp((-adaptingLuminance - 42.0) / 92.0))));
    final rgbD = Vector3(d * (100.0 / rgbW.x) + 1.0 - d, d * (100.0 / rgbW.y) + 1.0 - d, d * (100.0 / rgbW.z) + 1.0 - d);
    final fl = _luminanceAdaptation(adaptingLuminance);
    final n = ColorUtils.yFromLstar(50.0) / whitePoint.y;
    return _derived(n, c, f, rgbD, fl, rgbW);
  }

  /// The luminance-level adaptation factor for [adaptingLuminance].
  static double _luminanceAdaptation(double adaptingLuminance) {
    final k = 1.0 / (5.0 * adaptingLuminance + 1.0);
    final k4 = k * k * k * k;
    final k4F = 1.0 - k4;
    return (k4 * adaptingLuminance) + (0.1 * k4F * k4F * pow(5.0 * adaptingLuminance, 1.0 / 3.0));
  }

  /// The viewing conditions whose background is [n] of the white point's Y.
  static ViewingConditions _derived(double n, double c, double f, Vector3 rgbD, double fl, Vector3 rgbW) {
    final nbb = 0.725 / pow(n, 0.2);
    final rA = Cam16.adapted(fl * rgbD.x * rgbW.x / 100.0);
    final gA = Cam16.adapted(fl * rgbD.y * rgbW.y / 100.0);
    final bA = Cam16.adapted(fl * rgbD.z * rgbW.z / 100.0);
    return ViewingConditions(
      backgroundYTowhitePointY: n,
      aw: (40.0 * rA + 20.0 * gA + bA) / 20.0 * nbb,
      nbb: nbb,
      ncb: nbb,
      c: c,
      nC: f,
      rgbD: rgbD,
      fl: fl,
      fLRoot: pow(fl, 0.25),
      z: 1.48 + sqrt(n),
    );
  }
}

/// CAM16, a color appearance model. Colors are not just defined by their hex code, but rather, a hex
/// code and viewing conditions.
class Cam16 {
  /// Like red, orange, yellow, green, etc.
  final double hue;

  /// Informally, colorfulness / color intensity. Like saturation in HSL, except perceptually accurate.
  final double chroma;

  /// Lightness.
  final double j;

  /// The CAM16 color with [hue], [chroma] and lightness [j].
  const Cam16(this.hue, this.chroma, this.j);

  /// Convert [argb] to CAM16, assuming the color was viewed in default viewing conditions.
  static Cam16 fromInt(int argb) => fromXyzInViewingConditions(ColorUtils.xyzFromArgb(argb), ViewingConditions.sRgb);

  /// Given color expressed in the XYZ color space and viewed in [viewingConditions], convert to CAM16.
  static Cam16 fromXyzInViewingConditions(Vector3 xyz, ViewingConditions viewingConditions) {
    final rgbD = viewingConditions.rgbD;
    final rA = adapted(viewingConditions.fl * (rgbD.x * (0.401288 * xyz.x + 0.650173 * xyz.y - 0.051461 * xyz.z)) / 100.0);
    final gA = adapted(viewingConditions.fl * (rgbD.y * (-0.250268 * xyz.x + 1.204414 * xyz.y + 0.045854 * xyz.z)) / 100.0);
    final bA = adapted(viewingConditions.fl * (rgbD.z * (-0.002079 * xyz.x + 0.048952 * xyz.y + 0.953127 * xyz.z)) / 100.0);
    final a = (11.0 * rA + -12.0 * gA + bA) / 11.0;
    final b = (rA + gA - 2.0 * bA) / 9.0;
    final u = (20.0 * rA + 20.0 * gA + 21.0 * bA) / 20.0;
    final p2 = (40.0 * rA + 20.0 * gA + bA) / 20.0;
    final atanDegrees = atan2(b, a) * 180.0 / MathUtils.pi;
    final hue = atanDegrees < 0.0 ? atanDegrees + 360.0 : (atanDegrees >= 360.0 ? atanDegrees - 360.0 : atanDegrees);
    final jLightness = 100.0 * pow(p2 * viewingConditions.nbb / viewingConditions.aw, viewingConditions.c * viewingConditions.z);
    final huePrime = (hue < 20.14) ? hue + 360.0 : hue;
    final eHue = (1.0 / 4.0) * (cos(huePrime * MathUtils.pi / 180.0 + 2.0) + 3.8);
    final p1 = 50000.0 / 13.0 * eHue * viewingConditions.nC * viewingConditions.ncb;
    final t = p1 * sqrt(a * a + b * b) / (u + 0.305);
    final alpha = pow(t, 0.9) * pow(1.64 - pow(0.29, viewingConditions.backgroundYTowhitePointY), 0.73);
    return Cam16(hue, alpha * sqrt(jLightness / 100.0), jLightness);
  }

  /// The post-adaptation response to one cone [component]: upstream writes it out in
  /// `ViewingConditions.make`, `Cam16.fromXyzInViewingConditions` and `HctSolver._chromaticAdaptation`.
  static double adapted(double component) {
    final factor = pow(component.abs(), 0.42);
    return MathUtils.signum(component) * 400.0 * factor / (factor + 27.13);
  }
}
