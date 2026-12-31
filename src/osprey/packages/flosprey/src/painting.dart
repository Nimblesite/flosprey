// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=Painting

/// Flutter painting and geometry primitives: colors, offsets, sizes, insets,
/// typography and box constraints ([FLAVOR-DART-FLUTTER-PAINTING]).

bool isHanCodePoint(int point) => (point >= 0x2E80 && point <= 0x9FFF) ||
  (point >= 0xF900 && point <= 0xFAFF) || (point >= 0x20000 && point <= 0x323AF);

bool hasHanText(String text) => _containsHan(text, 0, byteLength(text));

bool _containsHan(String text, int offset, int end) {
  if (offset >= end) return false;
  return switch (codePointAt(text, offset)) {
    Success(value: final point) => isHanCodePoint(point) || _containsHan(text, satAdd(offset, 1), end),
    Error(message: _) => _containsHan(text, satAdd(offset, 1), end),
  };
}

/// Packed ARGB color value (`0xAARRGGBB`), matching Flutter's `Color`.
class Color {
  final int value;
  const Color(this.value);
}

/// Construct a color from packed ARGB integer.
Color colorValue(int argb) => Color(value: argb);

/// Standard Material color palette constants.
class Colors {
  /// Fully transparent color (`0x00000000`).
  static const int transparent = 0x00000000;
  /// Opaque black (`0xFF000000`).
  static const int black = 0xFF000000;
  /// Opaque white (`0xFFFFFFFF`).
  static const int white = 0xFFFFFFFF;
  /// Material blue (`0xFF2196F3`).
  static const int blue = 0xFF2196F3;
  /// Material deep purple (`0xFF673AB7`).
  static const int deepPurple = 0xFF673AB7;
  /// Material red (`0xFFF44336`).
  static const int red = 0xFFF44336;
  /// Material green (`0xFF4CAF50`).
  static const int green = 0xFF4CAF50;
  /// Material grey (`0xFF9E9E9E`).
  static const int grey = 0xFF9E9E9E;
  /// Default Material 3 light surface color (`0xFFFFFBFE`).
  static const int lightSurface = 0xFFFFFBFE;
  /// Default Material 3 dark surface color (`0xFF1C1B1F`).
  static const int darkSurface = 0xFF1C1B1F;
}

/// A 2D floating-point offset `(dx, dy)`.
class Offset {
  /// Zero offset `(0.0, 0.0)`.
  static const Offset zero = Offset(0.0, 0.0);
  final double dx;
  final double dy;
  const Offset(this.dx, this.dy);
}

/// Construct an `Offset`.
Offset offset(double dx, double dy) => Offset(dx: dx, dy: dy);

/// Origin offset `(0.0, 0.0)`.
Offset offsetZero() => Offset(dx: 0.0, dy: 0.0);

/// A start and end value representing a range of values, ported from
/// `packages/flutter/lib/src/material/slider_theme.dart`.
class RangeValues {
  final double start;
  final double end;
  const RangeValues(this.start, this.end);
}

/// A 2D floating-point size `(width, height)`.
class Size {
  /// Zero size `(0.0, 0.0)`.
  static const Size zero = Size(0.0, 0.0);
  final double width;
  final double height;
  const Size(this.width, this.height);
  /// Creates a square `Size` with equal width and height `dimension`.
  factory Size.square(double dimension) => Size(width: dimension, height: dimension);
}

/// Construct a `Size`.
Size size(double width, double height) => Size(width: width, height: height);

/// Zero size `(0.0, 0.0)`.
Size sizeZero() => Size(width: 0.0, height: 0.0);

/// Immutable edge insets on four sides, matching Flutter's `EdgeInsets`.
class EdgeInsets {
  final double left;
  final double top;
  final double right;
  final double bottom;
  /// Zero edge insets on all four sides.
  static const EdgeInsets zero = EdgeInsets(0.0, 0.0, 0.0, 0.0);
  const EdgeInsets(this.left, this.top, this.right, this.bottom);
  /// Creates insets from explicit left, top, right, and bottom offsets.
  factory EdgeInsets.fromLTRB(double left, double top, double right, double bottom) =>
      EdgeInsets(left: left, top: top, right: right, bottom: bottom);
  /// Creates uniform insets with `value` on all four sides.
  factory EdgeInsets.all(double value) =>
      EdgeInsets(left: value, top: value, right: value, bottom: value);
  /// Creates insets with only the given non-zero sides.
  factory EdgeInsets.only({
    double left = 0.0,
    double top = 0.0,
    double right = 0.0,
    double bottom = 0.0,
  }) => EdgeInsets(left: left, top: top, right: right, bottom: bottom);
  /// Creates insets with symmetrical vertical and horizontal offsets.
  factory EdgeInsets.symmetric({double vertical = 0.0, double horizontal = 0.0}) =>
      EdgeInsets(left: horizontal, top: vertical, right: horizontal, bottom: vertical);

  /// Ported from `packages/flutter/lib/src/painting/edge_insets.dart` (`EdgeInsets.inflateRect`).
  Rect inflateRect(Rect rect) => Rect.fromLTRB(
    rect.left - left,
    rect.top - top,
    rect.right + right,
    rect.bottom + bottom,
  );

  /// Ported from `packages/flutter/lib/src/painting/edge_insets.dart` (`EdgeInsets.deflateRect`).
  Rect deflateRect(Rect rect) => Rect.fromLTRB(
    rect.left + left,
    rect.top + top,
    rect.right - right,
    rect.bottom - bottom,
  );
}

/// Uniform insets on all four sides.
EdgeInsets edgeInsetsAll(double value) => EdgeInsets.all(value);

/// Symmetric horizontal and vertical insets.
EdgeInsets edgeInsetsSymmetric(double horizontal, double vertical) =>
    EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);

/// Zero insets on all sides.
EdgeInsets edgeInsetsZero() => EdgeInsets.all(0.0);

/// Horizontal sum of insets (`left + right`).
double edgeInsetsHorizontal(EdgeInsets e) => e.left + e.right;

/// Vertical sum of insets (`top + bottom`).
double edgeInsetsVertical(EdgeInsets e) => e.top + e.bottom;

/// The thickness of the glyphs of a typeface, matching `dart:ui`'s `FontWeight`.
class FontWeight {
  const FontWeight._(this.index, this.value);

  /// The encoded integer value of this font weight.
  final int index;

  /// The thickness value of this font weight.
  final int value;

  static const FontWeight w100 = FontWeight._(0, 100);
  static const FontWeight w200 = FontWeight._(1, 200);
  static const FontWeight w300 = FontWeight._(2, 300);
  static const FontWeight w400 = FontWeight._(3, 400);
  static const FontWeight w500 = FontWeight._(4, 500);
  static const FontWeight w600 = FontWeight._(5, 600);
  static const FontWeight w700 = FontWeight._(6, 700);
  static const FontWeight w800 = FontWeight._(7, 800);
  static const FontWeight w900 = FontWeight._(8, 900);

  /// The default font weight.
  static const FontWeight normal = w400;

  /// A commonly used font weight that is heavier than normal.
  static const FontWeight bold = w700;
}

/// How text that overflows its box is shown, matching Flutter's `TextOverflow`.
enum TextOverflow {
  clip,
  fade,
  ellipsis,
  visible,
}

/// How horizontal text alignment is applied, matching `dart:ui`'s `TextAlign`.
enum TextAlign {
  left,
  right,
  center,
  justify,
  start,
  end,
}

/// How the extra height of a line is shared above and below its text, matching `dart:ui`'s
/// `TextLeadingDistribution`.
enum TextLeadingDistribution {
  proportional,
  even,
}

/// The weight a style draws in: its `weight`, else its `fontWeight`'s, else `inherited`.
int? _weightOf(int? weight, FontWeight? fontWeight, int? inherited) => weight ?? fontWeight?.value ?? inherited;

/// A single shadow cast behind text or shapes, matching `dart:ui`'s `Shadow`.
class Shadow {
  final Color color;
  final Offset offset;
  final double blurRadius;
  const Shadow({this.color = const Color(0xFF000000), this.offset = Offset.zero, this.blurRadius = 0.0});
}

/// An immutable span of text with an optional style and child spans, ported from
/// `packages/flutter/lib/src/painting/text_span.dart`.
class TextSpan {
  final String? text;
  final List<TextSpan>? children;
  final TextStyle? style;
  const TextSpan({this.text, this.children, this.style});
}

/// How an image should be inscribed into another box, matching Flutter's `BoxFit`.
enum BoxFit {
  fill,
  contain,
  cover,
  fitWidth,
  fitHeight,
  none,
  scaleDown,
}

/// How to paint any portions of a box not covered by an image, matching Flutter's `ImageRepeat`.
enum ImageRepeat {
  repeat,
  repeatX,
  repeatY,
  noRepeat,
}

/// Algorithms to use when painting an image with a color filter, matching `dart:ui`'s `BlendMode`.
enum BlendMode {
  srcIn,
  modulate,
}

/// Text styling attributes. One left out is inherited, as in Flutter.
class TextStyle {
  final double? fontSize;
  final int? color;
  final int? weight;
  final FontWeight? fontWeight;
  final String? fontFamily;
  final double? letterSpacing;
  final double? height;
  final TextLeadingDistribution? leadingDistribution;
  final List<Shadow>? shadows;
  const TextStyle({
    this.fontSize,
    this.color,
    int? weight,
    this.fontWeight,
    this.fontFamily,
    this.letterSpacing,
    this.height,
    this.leadingDistribution,
    this.shadows,
  }) : weight = _weightOf(weight, fontWeight, null);

  /// This style with selected fields overridden.
  TextStyle copyWith({
    int? color,
    double? fontSize,
    int? weight,
    FontWeight? fontWeight,
    String? fontFamily,
    double? letterSpacing,
    double? height,
    TextLeadingDistribution? leadingDistribution,
    List<Shadow>? shadows,
  }) => TextStyle(
    fontSize: fontSize ?? this.fontSize,
    color: color ?? this.color,
    weight: _weightOf(weight, fontWeight, this.weight),
    fontWeight: fontWeight ?? this.fontWeight,
    fontFamily: fontFamily ?? this.fontFamily,
    letterSpacing: letterSpacing ?? this.letterSpacing,
    height: height ?? this.height,
    leadingDistribution: leadingDistribution ?? this.leadingDistribution,
    shadows: shadows ?? this.shadows,
  );

  /// This style with what `other` sets, matching Flutter's `TextStyle.merge`.
  TextStyle merge(TextStyle? other) => switch (other) {
    Some(value: final s) => TextStyle(
      fontSize: s.fontSize ?? fontSize,
      color: s.color ?? color,
      weight: s.weight ?? weight,
      fontWeight: s.fontWeight ?? fontWeight,
      fontFamily: s.fontFamily ?? fontFamily,
      letterSpacing: s.letterSpacing ?? letterSpacing,
      height: s.height ?? height,
      leadingDistribution: s.leadingDistribution ?? leadingDistribution,
      shadows: s.shadows ?? shadows,
    ),
    null => this,
  };
}

/// One line of text as a text engine shapes it: its advance `width` with letter spacing, and the
/// face's `ascent` and `descent` at the font size. Flutter reads these from `dart:ui`'s `Paragraph`.
class TextMetrics {
  final double width;
  final double ascent;
  final double descent;
  const TextMetrics(this.width, this.ascent, this.descent);
}

/// The host's text engine: the metrics of `text` in `fontFamily` at `weight`, `fontSize` and
/// `letterSpacing` ([FLUTTER-RENDERER-TEXT]).
typedef TextMeasurer = TextMetrics Function(String text, String fontFamily, int weight, double fontSize, double letterSpacing);

/// The metrics where no text engine is attached: 0.6 em a character, in a line 1.4 em high.
TextMetrics estimateTextMetrics(String text, String _, int _, double fontSize, double _) =>
    TextMetrics(width: toFloat(length(text)) * fontSize * 0.6, ascent: fontSize * 1.12, descent: fontSize * 0.28);

/// A laid-out line of text: its box, and how far its baseline sits below the box's top.
class TextLine {
  final double width;
  final double height;
  final double baseline;
  const TextLine(this.width, this.height, this.baseline);
}

/// Lays one line out as Flutter's paragraph does. A style with no `height` takes the face's own ascent
/// and descent; with one, the line is `fontSize * height` and the difference is shared by
/// `leadingDistribution`. Flutter's paragraph then rounds the line's height and its baseline to whole
/// logical pixels.
TextLine layoutTextLine(TextMetrics metrics, TextStyle style) {
  final natural = metrics.ascent + metrics.descent;
  final height = switch (style.height) {
    Some(value: final multiple) => (style.fontSize ?? 14.0) * multiple,
    null => natural,
  };
  final ascent = style.leadingDistribution == TextLeadingDistribution.even
      ? metrics.ascent + (height - natural) * 0.5
      : height * metrics.ascent / natural;
  return TextLine(width: metrics.width, height: round(height), baseline: floor(ascent + 0.5));
}

/// Default body text style (14.0, black, w400).
TextStyle defaultTextStyle() => TextStyle(fontSize: 14.0, color: Colors.black, weight: 400);

/// Custom text style constructor.
TextStyle textStyle(double fontSize, int color, int weight) =>
    TextStyle(fontSize: fontSize, color: color, weight: weight);

/// Main-axis flex distribution, matching Flutter's `MainAxisAlignment`.
enum MainAxisAlignment {
  start,
  center,
  end,
  spaceBetween,
  spaceAround,
  spaceEvenly,
}

/// Cross-axis flex distribution, matching Flutter's `CrossAxisAlignment`.
enum CrossAxisAlignment {
  start,
  center,
  end,
  stretch,
}

/// Primary axis of a flex container.
enum Axis {
  horizontal,
  vertical,
}

/// Different ways to clip a widget's content, matching `dart:ui`'s `Clip`.
enum Clip {
  none,
  hardEdge,
  antiAlias,
  antiAliasWithSaveLayer,
}

/// Direction in which text flows, matching `dart:ui`'s `TextDirection`.
enum TextDirection {
  rtl,
  ltr,
}

/// How much space should be occupied in the main axis, matching Flutter's `MainAxisSize`.
enum MainAxisSize {
  min,
  max,
}

/// A radius for either circular or elliptical shapes, matching `dart:ui`'s `Radius`.
class Radius {
  static const Radius zero = Radius(0.0, 0.0);
  final double x;
  final double y;
  const Radius(this.x, this.y);
  /// Creates a circular radius with equal horizontal and vertical `radius`.
  factory Radius.circular(double radius) => Radius(x: radius, y: radius);
  /// Creates an elliptical radius with separate `x` and `y` axes.
  factory Radius.elliptical(double x, double y) => Radius(x: x, y: y);
}

/// An immutable set of radii for each corner of a rectangle, matching `BorderRadius`.
class BorderRadius {
  static const BorderRadius zero = BorderRadius(
    Radius(0.0, 0.0),
    Radius(0.0, 0.0),
    Radius(0.0, 0.0),
    Radius(0.0, 0.0),
  );
  final Radius topLeft;
  final Radius topRight;
  final Radius bottomLeft;
  final Radius bottomRight;
  const BorderRadius(this.topLeft, this.topRight, this.bottomLeft, this.bottomRight);
  /// Creates a border radius where all corners share `radius`.
  factory BorderRadius.all(Radius radius) => BorderRadius(
    topLeft: radius,
    topRight: radius,
    bottomLeft: radius,
    bottomRight: radius,
  );
  /// Creates a border radius where all corners are circular with `radius`.
  factory BorderRadius.circular(double radius) => BorderRadius.all(Radius.circular(radius));
  /// Creates a vertically symmetric border radius where top and bottom corners share radii.
  factory BorderRadius.vertical({Radius top = Radius.zero, Radius bottom = Radius.zero}) => BorderRadius(
    topLeft: top,
    topRight: top,
    bottomLeft: bottom,
    bottomRight: bottom,
  );
  /// Creates a border radius with only the given non-zero corners.
  factory BorderRadius.only({
    Radius topLeft = Radius.zero,
    Radius topRight = Radius.zero,
    Radius bottomLeft = Radius.zero,
    Radius bottomRight = Radius.zero,
  }) => BorderRadius(
    topLeft: topLeft,
    topRight: topRight,
    bottomLeft: bottomLeft,
    bottomRight: bottomRight,
  );
}

/// A side of a border of a box, matching Flutter's `BorderSide`.
class BorderSide {
  final int color;
  final double width;
  /// A hairline zero-width border side that is not rendered.
  static const BorderSide none = BorderSide(color: 0xFF000000, width: 0.0);
  const BorderSide({this.color = 0xFF000000, this.width = 1.0});
}

/// A border of a box, comprised of four sides, matching Flutter's `Border`.
class Border {
  final BorderSide top;
  final BorderSide right;
  final BorderSide bottom;
  final BorderSide left;
  const Border({
    this.top = const BorderSide(width: 0.0),
    this.right = const BorderSide(width: 0.0),
    this.bottom = const BorderSide(width: 0.0),
    this.left = const BorderSide(width: 0.0),
  });
  /// Creates a uniform border with `color` and `width` on all four sides.
  factory Border.all({int color = 0xFF000000, double width = 1.0}) => Border(
    top: BorderSide(color: color, width: width),
    right: BorderSide(color: color, width: width),
    bottom: BorderSide(color: color, width: width),
    left: BorderSide(color: color, width: width),
  );
}

/// Base class for shape outlines, matching Flutter's `ShapeBorder`.
sealed class ShapeBorder {}

/// A rectangular border with rounded corners, matching `RoundedRectangleBorder`.
class RoundedRectangleBorder extends ShapeBorder {
  final BorderSide side;
  final BorderRadius borderRadius;
  const RoundedRectangleBorder({
    this.side = const BorderSide(width: 0.0),
    this.borderRadius = const BorderRadius(
      Radius(0.0, 0.0),
      Radius(0.0, 0.0),
      Radius(0.0, 0.0),
      Radius(0.0, 0.0),
    ),
  });
}

/// A border that fits a stadium-shaped border, matching `StadiumBorder`.
class StadiumBorder extends ShapeBorder {
  final BorderSide side;
  const StadiumBorder({this.side = const BorderSide(width: 0.0)});
}

/// An immutable description of how to paint a box, matching `BoxDecoration`.
class BoxDecoration {
  final LinearGradient? gradient;
  final int? color;
  final Border? border;
  final BorderRadius? borderRadius;
  const BoxDecoration({this.gradient, this.color, this.border, this.borderRadius});
}

/// A point within a rectangle, matching Flutter's `Alignment`.
class Alignment {
  final double x;
  final double y;
  /// The top-left corner `(-1.0, -1.0)`.
  static const Alignment topLeft = Alignment(-1.0, -1.0);
  /// The center point along the top edge `(0.0, -1.0)`.
  static const Alignment topCenter = Alignment(0.0, -1.0);
  /// The top-right corner `(1.0, -1.0)`.
  static const Alignment topRight = Alignment(1.0, -1.0);
  /// The center point along the left edge `(-1.0, 0.0)`.
  static const Alignment centerLeft = Alignment(-1.0, 0.0);
  /// The center point horizontally and vertically `(0.0, 0.0)`.
  static const Alignment center = Alignment(0.0, 0.0);
  /// The center point along the right edge `(1.0, 0.0)`.
  static const Alignment centerRight = Alignment(1.0, 0.0);
  /// The bottom-left corner `(-1.0, 1.0)`.
  static const Alignment bottomLeft = Alignment(-1.0, 1.0);
  /// The center point along the bottom edge `(0.0, 1.0)`.
  static const Alignment bottomCenter = Alignment(0.0, 1.0);
  /// The bottom-right corner `(1.0, 1.0)`.
  static const Alignment bottomRight = Alignment(1.0, 1.0);
  const Alignment(this.x, this.y);
}

/// Immutable 2D floating-point rectangle, matching `dart:ui`'s `Rect`.
class Rect {
  final double left;
  final double top;
  final double right;
  final double bottom;
  const Rect(this.left, this.top, this.right, this.bottom);
  /// Whether all coordinates of this rectangle are finite.
  bool get isFinite => true;
  /// Whether this rectangle encloses a non-positive area.
  bool get isEmpty => width <= 0.0 || height <= 0.0;
  /// The distance between the left and right edges of this rectangle.
  double get width => right - left;
  /// The distance between the top and bottom edges of this rectangle.
  double get height => bottom - top;
  /// Constructs a rectangle from its left and top edges, `width`, and `height`.
  factory Rect.fromLTWH(double left, double top, double width, double height) =>
      Rect(left: left, top: top, right: left + width, bottom: top + height);
  /// Constructs a rectangle from its left, top, right, and bottom edges.
  factory Rect.fromLTRB(double left, double top, double right, double bottom) =>
      Rect(left: left, top: top, right: right, bottom: bottom);
  /// Constructs a rectangle centered at `center` with `width` and `height`.
  factory Rect.fromCenter({
    required Offset center,
    required double width,
    required double height,
  }) => Rect(
    left: center.dx - width / 2.0,
    top: center.dy - height / 2.0,
    right: center.dx + width / 2.0,
    bottom: center.dy + height / 2.0,
  );
  /// The offset halfway between the edges of this rectangle.
  Offset get center => Offset(dx: (left + right) / 2.0, dy: (top + bottom) / 2.0);
}

/// Platform window/view surface, ported from `dart:ui`.
class FlutterView {
  final int viewId;
  const FlutterView({this.viewId = 0});
}

/// Returns `MainAxisAlignment.start` for cross-module Dart callers.
MainAxisAlignment mainAxisStart() => MainAxisAlignment.start;
/// Returns `MainAxisAlignment.center` for cross-module Dart callers.
MainAxisAlignment mainAxisCenter() => MainAxisAlignment.center;
/// Returns `MainAxisAlignment.end` for cross-module Dart callers.
MainAxisAlignment mainAxisEnd() => MainAxisAlignment.end;
/// Returns `MainAxisAlignment.spaceBetween` for cross-module Dart callers.
MainAxisAlignment mainAxisSpaceBetween() => MainAxisAlignment.spaceBetween;

/// Returns `CrossAxisAlignment.start` for cross-module Dart callers.
CrossAxisAlignment crossAxisStart() => CrossAxisAlignment.start;
/// Returns `CrossAxisAlignment.center` for cross-module Dart callers.
CrossAxisAlignment crossAxisCenter() => CrossAxisAlignment.center;
/// Returns `CrossAxisAlignment.end` for cross-module Dart callers.
CrossAxisAlignment crossAxisEnd() => CrossAxisAlignment.end;
/// Returns `CrossAxisAlignment.stretch` for cross-module Dart callers.
CrossAxisAlignment crossAxisStretch() => CrossAxisAlignment.stretch;

/// Label for `MainAxisAlignment`.
String mainAxisName(MainAxisAlignment alignment) {
  return switch (alignment) {
    MainAxisAlignment.start => 'start',
    MainAxisAlignment.center => 'center',
    MainAxisAlignment.end => 'end',
    MainAxisAlignment.spaceBetween => 'spaceBetween',
    MainAxisAlignment.spaceAround => 'spaceAround',
    MainAxisAlignment.spaceEvenly => 'spaceEvenly',
  };
}

/// Immutable box layout constraints, matching Flutter's `BoxConstraints`.
class BoxConstraints {
  final double minWidth;
  final double maxWidth;
  final double minHeight;
  final double maxHeight;
  const BoxConstraints({
    this.minWidth = 0.0,
    this.maxWidth = 1000000.0,
    this.minHeight = 0.0,
    this.maxHeight = 1000000.0,
  });
  /// Creates box constraints that require the exact given `size`.
  factory BoxConstraints.tight(Size size) => BoxConstraints(
    minWidth: size.width,
    maxWidth: size.width,
    minHeight: size.height,
    maxHeight: size.height,
  );
  /// Creates box constraints that forbid sizes larger than `size`.
  factory BoxConstraints.loose(Size size) => BoxConstraints(
    minWidth: 0.0,
    maxWidth: size.width,
    minHeight: 0.0,
    maxHeight: size.height,
  );
  /// Creates box constraints tight for any non-null `width` or `height`.
  factory BoxConstraints.tightFor({double? width, double? height}) =>
      _boxConstraintsFor(width, height, 0.0);
  /// Creates box constraints that expand to fill another box constraints.
  factory BoxConstraints.expand({double? width, double? height}) =>
      _boxConstraintsFor(width, height, 1000000.0);
}

BoxConstraints _boxConstraintsFor(double? width, double? height, double minFallback) => BoxConstraints(
  minWidth: width ?? minFallback,
  maxWidth: width ?? 1000000.0,
  minHeight: height ?? minFallback,
  maxHeight: height ?? 1000000.0,
);

/// Tight constraints forcing exact `(width, height)`.
BoxConstraints boxConstraintsTight(double width, double height) =>
    BoxConstraints(minWidth: width, maxWidth: width, minHeight: height, maxHeight: height);

/// How a flexible child is inscribed into the available space, ported from
/// `packages/flutter/lib/src/rendering/flex.dart`.
enum FlexFit {
  tight,
  loose,
}

/// How to size the non-positioned children of a `Stack`, ported from
/// `packages/flutter/lib/src/rendering/stack.dart`.
enum StackFit {
  loose,
  expand,
  passthrough,
}

/// Loose constraints from `0` up to `(maxWidth, maxHeight)`.
BoxConstraints boxConstraintsLoose(double maxWidth, double maxHeight) =>
    BoxConstraints(minWidth: 0.0, maxWidth: maxWidth, minHeight: 0.0, maxHeight: maxHeight);

double _clampDouble(double value, double low, double high) {
  if (value < low) {
    return low;
  }
  if (value > high) {
    return high;
  }
  return value;
}

/// Clamp `candidate` to satisfy `constraints`.
Size constrainSize(BoxConstraints constraints, Size candidate) {
  final w = _clampDouble(candidate.width, constraints.minWidth, constraints.maxWidth);
  final h = _clampDouble(candidate.height, constraints.minHeight, constraints.maxHeight);
  return Size(width: w, height: h);
}

/// Shrink constraints by `insets` without dropping below zero.
BoxConstraints deflateConstraints(BoxConstraints constraints, EdgeInsets insets) {
  final dh = edgeInsetsHorizontal(insets);
  final dv = edgeInsetsVertical(insets);
  final maxW = constraints.maxWidth - dh;
  final maxH = constraints.maxHeight - dv;
  final minW = constraints.minWidth - dh;
  final minH = constraints.minHeight - dv;
  final clampedMaxW = maxW < 0.0 ? 0.0 : maxW;
  final clampedMaxH = maxH < 0.0 ? 0.0 : maxH;
  final clampedMinW = _clampDouble(minW, 0.0, clampedMaxW);
  final clampedMinH = _clampDouble(minH, 0.0, clampedMaxH);
  return BoxConstraints(
    minWidth: clampedMinW,
    maxWidth: clampedMaxW,
    minHeight: clampedMinH,
    maxHeight: clampedMaxH,
  );
}

/// Platform channel buffer queue stub, ported from `dart:ui`.
class ChannelBuffers {
  const ChannelBuffers();
  /// Pushes a platform channel message onto the named channel buffer (no-op stub).
  void push(String name, Object? data, void Function(Object?)? callback) {
    final _ = name;
    final _ = data != null;
    final _ = callback != null;
  }
}

/// Global channel buffer singleton, ported from `dart:ui`.
final ChannelBuffers channelBuffers = const ChannelBuffers();

/// Flutter's linear gradient with optional normalized stop offsets (`0.0` to `1.0`).
class LinearGradient {
  final Alignment begin;
  final Alignment end;
  final List<Color> colors;
  final List<double>? stops;
  const LinearGradient({
    this.begin = Alignment.centerLeft,
    this.end = Alignment.centerRight,
    required this.colors,
    this.stops,
  });
}
