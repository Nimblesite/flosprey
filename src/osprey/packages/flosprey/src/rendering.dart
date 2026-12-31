// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=Rendering

import 'foundation.dart';
import 'painting.dart';
import 'widgets.dart';
import 'theme_text.dart';
import 'inherited_scopes.dart';

export 'widgets.dart' show RenderView;

/// Canvas draw operations, Material 3 box layout, and painting for the
/// verbatim non-generic Flutter `Widget` tree ([FLAVOR-DART-FLUTTER-RENDERING]).
/// Every `RenderNode` carries its originating `Widget` (1 node per element),
/// matching Flutter's `Element.widget` model for `flutter_test` finders.

const String _kindDecoratedBox = 'DecoratedBox';

/// Canvas draw operations (`dart:ui` `Canvas` primitives).
sealed class DrawOp {}
/// A rectangle filled by a gradient in the rectangle's alignment space.
class DrawGradient extends DrawOp {
  final double x;
  final double y;
  final double width;
  final double height;
  final double radius;
  final LinearGradient gradient;
  const DrawGradient(this.x, this.y, this.width, this.height, this.radius, this.gradient);
}


/// Filled rectangle draw operation; its corners are rounded by `radius`.
class DrawRect extends DrawOp {
  final double x;
  final double y;
  final double width;
  final double height;
  final int color;
  final double radius;
  const DrawRect(this.x, this.y, this.width, this.height, this.color, {this.radius = 0.0});
}

/// Stroked rounded rectangle draw operation (border inset inside bounds, matching `BorderSide.strokeAlignInside`).
class DrawStrokeRect extends DrawOp {
  final double x;
  final double y;
  final double width;
  final double height;
  final double radius;
  final double strokeWidth;
  final int color;
  const DrawStrokeRect(this.x, this.y, this.width, this.height, this.radius, this.strokeWidth, this.color);
}

/// [FLUTTER-RENDERER-SHADOW] The shadow a Material surface at `elevation` casts (`Canvas.drawShadow`), under its
/// rounded rectangle.
class DrawShadow extends DrawOp {
  final double x;
  final double y;
  final double width;
  final double height;
  final double radius;
  final double elevation;
  final int color;
  const DrawShadow(this.x, this.y, this.width, this.height, this.radius, this.elevation, this.color);
}

/// Filled circle draw operation.
class DrawCircle extends DrawOp {
  final double cx;
  final double cy;
  final double radius;
  final int color;
  const DrawCircle(this.cx, this.cy, this.radius, this.color);
}

/// One line of text whose line box has its top left at `x`, `y`; `run` says how it is set.
class DrawText extends DrawOp {
  final double x;
  final double y;
  final double fontSize;
  final int color;
  final TextRun run;
  const DrawText(this.x, this.y, this.fontSize, this.color, this.run);
}

/// Visual styling of a `DrawImage` command: asset path, tint ARGB (0 = none), blend/fit/repeat codes, alignment.
class ImagePaint {
  final String asset;
  final int color;
  final int blend;
  final int fit;
  final int repeat;
  final double alignX;
  final double alignY;
  const ImagePaint(this.asset, this.color, this.blend, this.fit, this.repeat, this.alignX, this.alignY);
}

int _blendCode(BlendMode mode) => switch (mode) {
  BlendMode.srcIn => 0,
  BlendMode.modulate => 1,
};

int _fitCode(BoxFit fit) => switch (fit) {
  BoxFit.fill => 0,
  BoxFit.contain => 1,
  BoxFit.cover => 2,
  BoxFit.fitWidth => 3,
  BoxFit.fitHeight => 4,
  BoxFit.none => 5,
  BoxFit.scaleDown => 6,
};

int _repeatCode(ImageRepeat repeat) => switch (repeat) {
  ImageRepeat.noRepeat => 0,
  ImageRepeat.repeat => 1,
  ImageRepeat.repeatX => 2,
  ImageRepeat.repeatY => 3,
};

/// Decoded asset image drawn into `(x, y, width, height)` at `opacity` (0..1) with `paint`.
class DrawImage extends DrawOp {
  final double x;
  final double y;
  final double width;
  final double height;
  final ImagePaint paint;
  final double opacity;
  const DrawImage(this.x, this.y, this.width, this.height, this.paint, this.opacity);
}

/// Push/pop canvas layer command (`kind`: 0=pop, 1=clipRect, 2=clipRRect(x,y,w,h,tl,tr,br,bl), 3=opacity, 4=transform, 5=dropShadow).
class CanvasLayer {
  final int kind;
  final double a;
  final double b;
  final double c;
  final double d;
  final double e;
  final double f;
  final double g;
  final double h;
  final int color;
  const CanvasLayer(this.kind, this.a, this.b, this.c, this.d, this.e, this.f, this.g, this.h, this.color);
}

CanvasLayer _popLayer() => const CanvasLayer(0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0);

/// Canvas layer push/pop operation (`Canvas.save`/`saveLayer`/`clipRect`/`clipRRect`/`transform`/`restore`).
class DrawLayer extends DrawOp {
  final CanvasLayer layer;
  const DrawLayer(this.layer);
}

/// Deferred render-node layer state resolved against the node's final painted `(x, y, size)`.
sealed class NodeLayer {}

class _NodeClipRect extends NodeLayer {
  const _NodeClipRect();
}

class _NodeClipRRect extends NodeLayer {
  final BorderRadius borderRadius;
  const _NodeClipRRect(this.borderRadius);
}

class _NodeClipOval extends NodeLayer {
  const _NodeClipOval();
}

class _NodeOpacity extends NodeLayer {
  final double opacity;
  const _NodeOpacity(this.opacity);
}

class _NodeTransform extends NodeLayer {
  final double scaleX;
  final double scaleY;
  final double offsetX;
  final double offsetY;
  final double angle;
  final Alignment alignment;
  const _NodeTransform(this.scaleX, this.scaleY, this.offsetX, this.offsetY, this.angle, this.alignment);
}

/// How a line is set: its `text`, or the icon glyph `codePoint` when that is not 0, in `fontFamily`
/// at `weight`, with its baseline `baseline` below the top of the line box.
class TextRun {
  final String text;
  final int codePoint;
  final String fontFamily;
  final int weight;
  final double letterSpacing;
  final double baseline;
  /// On the first line of a `Text` that wrapped with nothing cut: all of its text. Empty everywhere else.
  final String paragraph;
  const TextRun(this.text, this.codePoint, this.fontFamily, this.weight, this.letterSpacing, this.baseline, this.paragraph);
}

/// Laid-out render box node carrying its originating `Widget` (1 node per element).
class RenderNode {
  final Widget widget;
  final String kind;
  final Offset offset;
  final Size size;
  final int color;
  final double fontSize;
  final double elevation;
  final double thickness;
  final double radius;
  final int borderColor;
  final double borderWidth;
  final TextRun? text;
  final List<Shadow> textShadows;
  final ImagePaint? image;
  final LinearGradient? gradient;
  final NodeLayer? layer;
  final double opacity;
  final bool enabled;
  final bool checked;
  /// What Flutter would report about this node's layout, empty when nothing went wrong.
  final String error;
  final List<RenderNode> children;
  const RenderNode({
    required this.widget,
    required this.kind,
    this.offset = const Offset(0.0, 0.0),
    required this.size,
    this.color = 0x00000000,
    this.fontSize = 14.0,
    this.elevation = 0.0,
    this.thickness = 0.0,
    this.radius = 0.0,
    this.borderColor = 0x00000000,
    this.borderWidth = 0.0,
    this.text,
    this.textShadows = const [],
    this.image,
    this.gradient,
    this.layer,
    this.opacity = 1.0,
    this.enabled = false,
    this.checked = false,
    this.error = '',
    this.children = const [],
  });
}

bool _isPresent<T>(T? value) => value != null;

RenderNode _shiftNode(RenderNode node, Offset delta) =>
    _remade(node, Offset(dx: node.offset.dx + delta.dx, dy: node.offset.dy + delta.dy), node.text, node.children);

/// The lines of a wrapped `Text`, the first one saying that it starts `paragraph`.
RenderNode _headed(RenderNode lines, String paragraph) => switch (listGet(lines.children, 0)) {
  Error(message: _) => lines,
  Success(value: final first) => _remade(lines, lines.offset, lines.text, listConcat([_headLine(first, paragraph)], listDrop(lines.children, 1))),
};

RenderNode _headLine(RenderNode line, String paragraph) => switch (line.text) {
  null => line,
  Some(value: final r) => _remade(line, line.offset, TextRun(text: r.text, codePoint: r.codePoint, fontFamily: r.fontFamily, weight: r.weight, letterSpacing: r.letterSpacing, baseline: r.baseline, paragraph: paragraph), line.children),
};

/// `node` at `offset`, with `text` and `children` in place of its own.
RenderNode _remade(RenderNode node, Offset offset, TextRun? text, List<RenderNode> children) {
  return RenderNode(
    widget: node.widget,
    kind: node.kind,
    offset: offset,
    size: node.size,
    color: node.color,
    fontSize: node.fontSize,
    elevation: node.elevation,
    thickness: node.thickness,
    radius: node.radius,
    borderColor: node.borderColor,
    borderWidth: node.borderWidth,
    text: text,
    textShadows: node.textShadows,
    image: node.image,
    gradient: node.gradient,
    layer: node.layer,
    opacity: node.opacity,
    enabled: node.enabled,
    checked: node.checked,
    error: node.error,
    children: children,
  );
}

RenderNode _emptyNode(BoxConstraints constraints) {
  return RenderNode(
    widget: SizedBox(),
    kind: 'SizedBox',
    size: constrainSize(constraints, Size(width: 0.0, height: 0.0)),
  );
}

RenderNode _layoutOptional(Widget? child, BuildContext ctx, BoxConstraints constraints) {
  return switch (child) {
    Some(value: final w) => layoutWidget(w, ctx, constraints),
    null => _emptyNode(constraints),
  };
}

/// `ctx` with what is given in place of its own: the style of text that names none, the colour and size of icons
/// that name none, and the direction of text and of rows.
BuildContext _derived(BuildContext ctx, ThemeData theme, TextStyle? style, IconThemeData icons, TextDirection? direction) =>
    contextWith(ctx, theme, style ?? ctx.textStyle, IconThemeData(color: icons.color ?? ctx.iconColor, size: icons.size ?? ctx.iconSize), direction ?? ctx.textDirection, ctx.scopes);

/// `ctx` under an `IconTheme` of `icons`, which takes the place of the one around it: what it leaves out is not inherited.
BuildContext _iconContext(BuildContext ctx, IconThemeData icons) => contextWith(ctx, ctx.theme, ctx.textStyle, icons, ctx.textDirection, ctx.scopes);

BuildContext _withTextStyle(BuildContext ctx, TextStyle style) => _derived(ctx, ctx.theme, style, const IconThemeData(), null);

BuildContext _withIconColor(BuildContext ctx, int color) => _derived(ctx, ctx.theme, null, IconThemeData(color: color), null);

BuildContext _withDirection(BuildContext ctx, TextDirection direction) => _derived(ctx, ctx.theme, null, const IconThemeData(), direction);

/// `style` with what it leaves unset taken from the default text style, as Flutter merges an inherited style.
TextStyle _mergedStyle(TextStyle? style, BuildContext ctx) =>
    defaultTextStyle().merge(ctx.textStyle).merge(style);

double _sizeOf(TextStyle s) => s.fontSize ?? 14.0;

/// The metrics of `text` set in `s` with `spacing` after each glyph, from the host's text engine.
TextMetrics _textMetrics(String text, TextStyle s, double spacing, BuildContext ctx) =>
    (ctx.measure ?? estimateTextMetrics)(text, s.fontFamily ?? 'Roboto', s.weight ?? 400, _sizeOf(s), spacing);

/// One line of `text` set in `s` as the node of `w`, `kind`, in a box at most as large as `constraints` allow.
RenderNode _textRun(Widget w, String kind, String text, TextStyle s, double spacing, BuildContext ctx, BoxConstraints constraints) {
  final line = layoutTextLine(_textMetrics(text, s, spacing, ctx), s);
  return RenderNode(
    widget: w,
    kind: kind,
    size: constrainSize(constraints, Size(width: line.width, height: line.height)),
    color: s.color ?? Colors.black,
    fontSize: _sizeOf(s),
    text: TextRun(text: text, codePoint: 0, fontFamily: s.fontFamily ?? 'Roboto', weight: s.weight ?? 400, letterSpacing: spacing, baseline: line.baseline, paragraph: ''),
    textShadows: s.shadows ?? const [],
  );
}

/// The bytes of `text` from `start` up to `end`. Text is measured and cut in bytes of UTF-8 here, with Osprey's own
/// `length` and `substring`: Dart's count UTF-16 units, so the two are never mixed.
String _bytes(String text, int start, int end) => switch (substring(text, start, end)) {
  Success(value: final part) => part,
  Error(message: _) => '',
};

/// Whether a character of `text` starts at byte `at`, or the text ends there.
bool _isBoundary(String text, int at) => at <= 0 || at >= length(text) || switch (codePointAt(text, at)) {
  Success(value: _) => true,
  Error(message: _) => false,
};

/// Where the character that ends at byte `end` of `text` starts.
int _charBefore(String text, int end) => _isBoundary(text, satSub(end, 1)) ? satSub(end, 1) : _charBefore(text, satSub(end, 1));

/// Where the character that starts at byte `start` of `text` ends.
int _charAfter(String text, int start) => _isBoundary(text, satAdd(start, 1)) ? satAdd(start, 1) : _charAfter(text, satAdd(start, 1));

/// The longest start of `text`, of at most `end` bytes, no wider than `room`: Flutter's paragraph
/// takes characters off the end of an overflowing line until the rest and the ellipsis fit.
String _fitted(String text, int end, double Function(String) width, double room) {
  final start = _bytes(text, 0, end);
  return end <= 0 || width(start) <= room ? start : _fitted(text, _charBefore(text, end), width, room);
}

/// A line too long for `constraints`, cut for `TextOverflow.ellipsis`: what fits, then `…` in the same style. A
/// `Text` is as wide as the constraints allow, and a line of one as wide as what it holds.
RenderNode _ellipsized(Widget w, String kind, String data, TextStyle s, BuildContext ctx, BoxConstraints constraints) {
  final spacing = s.letterSpacing ?? 0.0;
  final width = (text) => _textMetrics(text, s, spacing, ctx).width;
  final kept = _fitted(data, length(data), width, constraints.maxWidth - width('…'));
  final line = _textRun(w, kind, kept, s, spacing, ctx, constraints);
  final dots = _textRun(SizedBox(), 'Ellipsis', '…', s, spacing, ctx, constraints);
  return RenderNode(
    widget: w,
    kind: kind,
    size: Size(width: kind == 'Text' && constraints.maxWidth < _unbounded ? constraints.maxWidth : width(kept) + dots.size.width, height: line.size.height),
    color: line.color,
    fontSize: line.fontSize,
    text: line.text,
    children: [_shiftNode(dots, Offset(dx: width(kept), dy: 0.0))],
  );
}

/// Splits `data` on spaces into words for greedy soft-wrapping.
List<String> _wordsOf(String data) => switch (split(data, ' ')) {
  Success(value: final words) => words,
  Error(message: _) => [data],
};

/// Appends `word` onto the last line of `lines` if it fits in `maxWidth`, else starts a new line.
List<String> _wrapWord(List<String> lines, String word, double Function(String) width, double maxWidth, String separator) {
  final count = listLength(lines);
  final last = switch (listGet(lines, satSub(count, 1))) {
    Success(value: final l) => l,
    Error(message: _) => '',
  };
  final joined = length(last) == 0 ? word : '$last$separator$word';
  if (count > 0 && width(joined) <= maxWidth) {
    return listAppend(listTake(lines, satSub(count, 1)), joined);
  }
  return _breakWord(lines, word, width, maxWidth);
}

/// `lines` and then `word`, which is broken wherever it stops fitting in `maxWidth` when it is too long for a line of
/// its own, as Flutter's paragraph breaks it.
List<String> _breakWord(List<String> lines, String word, double Function(String) width, double maxWidth) {
  if (_charAfter(word, 0) >= length(word) || width(word) <= maxWidth) {
    return listAppend(lines, word);
  }
  final fits = length(_fitted(word, length(word), width, maxWidth));
  final cut = fits > 0 ? fits : _charAfter(word, 0);
  return _breakWord(listAppend(lines, _bytes(word, 0, cut)), _bytes(word, cut, length(word)), width, maxWidth);
}

/// `align` with `start` and `end`, and no alignment at all, as the side `direction` makes them.
TextAlign _physicalAlign(TextAlign? align, TextDirection? direction) {
  final rtl = direction == TextDirection.rtl;
  return switch (align ?? TextAlign.start) {
    TextAlign.start => rtl ? TextAlign.right : TextAlign.left,
    TextAlign.end => rtl ? TextAlign.left : TextAlign.right,
    final physical => physical,
  };
}

/// Whether `point` is one of the paired brackets U+3008 to U+301B, where each opening one is even: 《》「」『』【】.
bool _isHanBracket(int point) => (point >= 0x3008 && point <= 0x3011) || (point >= 0x3014 && point <= 0x301B);

/// Whether a line may break in a word between `left` and `right`: beside a Han character, but never before closing
/// punctuation or after opening punctuation.
bool _hanBoundary(int left, int right) {
  final closes = right == 0x3001 || right == 0x3002 || right == 0xFF0C || right == 0xFF1B || right == 0xFF1A ||
    right == 0xFF01 || right == 0xFF1F || right == 0xFF09 || right == 0x201D || (_isHanBracket(right) && right % 2 == 1);
  final opens = left == 0xFF08 || left == 0x201C || (_isHanBracket(left) && left % 2 == 0);
  return !closes && !opens && (isHanCodePoint(left) || isHanCodePoint(right));
}

/// `lines` and then `word`, whose Han characters may each go to the next line. The character read is at byte `at`, the
/// one before it is `previous`, and the piece being read starts at byte `start`.
List<String> _wrapUnits(List<String> lines, String word, int at, int start, int previous, double Function(String) width, double maxWidth) {
  final separator = start == 0 ? ' ' : '';
  if (at >= length(word)) return _wrapWord(lines, _bytes(word, start, length(word)), width, maxWidth, separator);
  final next = _charAfter(word, at);
  return switch (codePointAt(word, at)) {
    Success(value: final point) => at > start && _hanBoundary(previous, point)
      ? _wrapUnits(_wrapWord(lines, _bytes(word, start, at), width, maxWidth, separator), word, next, at, point, width, maxWidth)
      : _wrapUnits(lines, word, next, start, point, width, maxWidth),
    Error(message: _) => _wrapUnits(lines, word, next, start, previous, width, maxWidth),
  };
}

/// `text` wrapped at `maxWidth`, at its spaces and between its Han characters. A line does not keep the space it is
/// broken at.
List<String> _textLines(String text, double Function(String) width, double maxWidth) =>
    foldList(_wordsOf(text), <String>[], (acc, word) => _wrapUnits(acc, word, 0, 0, 0, width, maxWidth));

/// Horizontal inset for a wrapped line of width `lineW` inside `boxW` under `align`.
double _alignLineX(TextAlign? align, double boxW, double lineW) {
  final spare = boxW - lineW;
  if (spare <= 0.0) {
    return 0.0;
  }
  return align == TextAlign.center ? spare * 0.5 : (align == TextAlign.right ? spare : 0.0);
}

/// How a `Text` asks to be set: what becomes of text that does not fit, where its lines start, whether it wraps and how
/// many lines it may take.
class _TextProps {
  final TextOverflow? overflow;
  final TextAlign align;
  final bool? softWrap;
  final int? maxLines;
  const _TextProps(this.overflow, this.align, this.softWrap, this.maxLines);
}

/// One stretch of text between line feeds, and the lines it is set in.
class _Paragraph {
  final String text;
  final List<String> lines;
  const _Paragraph(this.text, this.lines);
}

/// A line as it is drawn: its text, and whether an ellipsis follows it.
class _SetLine {
  final String text;
  final bool cut;
  const _SetLine(this.text, this.cut);
}

/// What is left of `paragraph` from the start of its line `index`: each earlier line took its own letters, and the
/// space it was broken at when there was one.
String _restFrom(_Paragraph paragraph, int index) {
  final start = foldList(listTake(paragraph.lines, index), 0, (at, String line) {
    final end = satAdd(at, length(line));
    return _bytes(paragraph.text, end, satAdd(end, 1)) == ' ' ? satAdd(end, 1) : end;
  });
  return _bytes(paragraph.text, start, length(paragraph.text));
}

/// The first `limit` lines of `paragraphs`. When `cut` says that more follow and an ellipsis is wanted, the last one
/// holds all that is left of its paragraph, to be cut where the ellipsis goes.
List<_SetLine> _keptLines(List<_Paragraph> paragraphs, int limit, bool cut) =>
    foldList(paragraphs, <_SetLine>[], (kept, _Paragraph paragraph) => foldList(paragraph.lines, kept, (acc, String line) {
      final index = listLength(acc);
      if (index >= limit) {
        return acc;
      }
      final last = cut && satAdd(index, 1) == limit;
      return listAppend(acc, _SetLine(text: last ? _restFrom(paragraph, satSub(index, listLength(kept))) : line, cut: last));
    }));

/// Several lines of one `Text`, each as wide as its own text so that the room beside it can be shared out by `align`,
/// in a box `boxW` wide.
RenderNode _layoutLines(Widget w, List<_SetLine> lines, TextStyle s, TextAlign align, double boxW, BuildContext ctx, BoxConstraints constraints) {
  final spacing = s.letterSpacing ?? 0.0;
  final loose = BoxConstraints(minWidth: 0.0, maxWidth: constraints.maxWidth, minHeight: 0.0, maxHeight: constraints.maxHeight);
  final lineNodes = mapList(lines, (line) => line.cut
      ? _ellipsized(SizedBox(), 'TextLine', line.text, s, ctx, loose)
      : _textRun(SizedBox(), 'TextLine', line.text, s, spacing, ctx, loose));
  return RenderNode(
    widget: w,
    kind: 'Text',
    size: constrainSize(constraints, Size(width: boxW < _unbounded ? boxW : _maxWidth(lineNodes), height: _sumHeight(lineNodes))),
    color: Colors.transparent,
    fontSize: _sizeOf(s),
    children: _stackLines(lineNodes, align, boxW, 0.0, 0, []),
  );
}

List<RenderNode> _stackLines(List<RenderNode> nodes, TextAlign? align, double boxW, double y, int idx, List<RenderNode> acc) {
  return switch (listGet(nodes, idx)) {
    Error(message: _) => acc,
    Success(value: final n) => _stackLines(
      nodes,
      align,
      boxW,
      y + n.size.height,
      satAdd(idx, 1),
      listAppend(acc, _shiftNode(n, Offset(dx: _alignLineX(align, boxW, n.size.width), dy: y))),
    ),
  };
}

/// Sets `data` as Flutter's `RenderParagraph` does: wrapped at the width it may take unless `softWrap` is false, cut
/// at `maxLines`, and with an ellipsis after the last line when text was cut and `overflow` asks for one.
RenderNode _layoutText(Widget w, String data, TextStyle? style, _TextProps props, BuildContext ctx, BoxConstraints constraints) {
  final s = _mergedStyle(style, ctx);
  final width = (text) => _textMetrics(text, s, s.letterSpacing ?? 0.0, ctx).width;
  final ellipsis = props.overflow == TextOverflow.ellipsis;
  // An ellipsis needs the width, so it wraps even text told not to.
  final wrap = (props.softWrap != false || ellipsis) && constraints.maxWidth < _unbounded;
  final paragraphs = mapList(_splitNewlines(data), (text) => _Paragraph(text: text, lines: wrap
      ? _textLines(text, width, constraints.maxWidth)
      : [text]));
  final count = foldList(paragraphs, 0, (sum, _Paragraph paragraph) => satAdd(sum, listLength(paragraph.lines)));
  // An ellipsis with no `maxLines` keeps one line, as Flutter's paragraph does.
  final limit = props.maxLines ?? (ellipsis ? 1 : count);
  final lines = _keptLines(paragraphs, limit, ellipsis && count > limit);
  return switch (listGet(lines, 0)) {
    Success(value: final only) => listLength(lines) > 1
        ? _headed(_layoutLines(w, lines, s, props.align, wrap ? constraints.maxWidth : _unbounded, ctx, constraints), count > limit ? '' : data)
        : (only.cut ? _ellipsized(w, 'Text', only.text, s, ctx, constraints) : _textRun(w, 'Text', only.text, s, s.letterSpacing ?? 0.0, ctx, constraints)),
    Error(message: _) => _textRun(w, 'Text', '', s, 0.0, ctx, constraints),
  };
}

class _StyledPiece {
  final String text;
  final TextStyle style;
  const _StyledPiece(this.text, this.style);
}

class _SpanSplitAcc {
  final List<List<_StyledPiece>> lines;
  final List<_StyledPiece> cur;
  const _SpanSplitAcc(this.lines, this.cur);
}

class _PlacedRowAcc {
  final List<RenderNode> nodes;
  final double x;
  const _PlacedRowAcc(this.nodes, this.x);
}

List<_StyledPiece> _flattenSpan(TextSpan span, TextStyle inherited, List<_StyledPiece> acc) {
  final style = inherited.merge(span.style);
  final withOwn = switch (span.text) {
    Some(value: final t) => length(t) > 0 ? listAppend(acc, _StyledPiece(t, style)) : acc,
    null => acc,
  };
  return switch (span.children) {
    Some(value: final kids) => foldList(kids, withOwn, (out, child) => _flattenSpan(child, style, out)),
    null => withOwn,
  };
}

_SpanSplitAcc _appendParts(_SpanSplitAcc acc, List<String> parts, TextStyle style, int idx) {
  return switch (listGet(parts, idx)) {
    Error(message: _) => acc,
    Success(value: final part) => _appendParts(
      _SpanSplitAcc(
        idx > 0 ? listAppend(acc.lines, acc.cur) : acc.lines,
        length(part) > 0
            ? listAppend(idx > 0 ? <_StyledPiece>[] : acc.cur, _StyledPiece(part, style))
            : (idx > 0 ? <_StyledPiece>[] : acc.cur),
      ),
      parts,
      style,
      satAdd(idx, 1),
    ),
  };
}

List<String> _splitNewlines(String text) => switch (split(text, '\n')) {
  Success(value: final parts) => parts,
  Error(message: _) => [text],
};

List<List<_StyledPiece>> _splitSpanLines(List<_StyledPiece> pieces) {
  final splitAcc = foldList(pieces, const _SpanSplitAcc([], []), (acc, p) => _appendParts(acc, _splitNewlines(p.text), p.style, 0));
  return listLength(splitAcc.cur) > 0 || listLength(splitAcc.lines) == 0
      ? listAppend(splitAcc.lines, splitAcc.cur)
      : splitAcc.lines;
}

/// The lines a paragraph of spans is wrapped into so far: those that are full, the one being filled and its width.
class _SpanWrap {
  final List<List<_StyledPiece>> lines;
  final List<_StyledPiece> cur;
  final double width;
  const _SpanWrap(this.lines, this.cur, this.width);
}

/// `line` wrapped at `room`, breaking only at the spaces inside its spans, as Flutter's paragraph does.
List<List<_StyledPiece>> _wrapSpanLine(List<_StyledPiece> line, BuildContext ctx, double room) {
  final wrapped = foldList(line, const _SpanWrap([], [], 0.0), (_SpanWrap acc, _StyledPiece piece) =>
      _wrapPieceWords(acc, _wordsOf(piece.text), piece.style, ctx, room, 0));
  // A span that opens with a space leaves an empty run where the line broke at it.
  return mapList(listAppend(wrapped.lines, wrapped.cur), (List<_StyledPiece> pieces) => filterList(pieces, (_StyledPiece piece) => piece.text != ''));
}

/// `acc` with the words of one span from `index` on: a word joins the line while it fits, and otherwise starts the next.
_SpanWrap _wrapPieceWords(_SpanWrap acc, List<String> words, TextStyle style, BuildContext ctx, double room, int index) {
  return switch (listGet(words, index)) {
    Error(message: _) => acc,
    Success(value: final word) => _wrapPieceWords(_wrapSpanWord(acc, word, style, ctx, room, index > 0), words, style, ctx, room, satAdd(index, 1)),
  };
}

/// Whether the last of `pieces` ends with a space.
bool _endsWithSpace(List<_StyledPiece> pieces) => switch (listGet(pieces, satSub(listLength(pieces), 1))) {
  Success(value: final last) => last.text.endsWith(' '),
  Error(message: _) => false,
};

/// `acc` with `word`, which follows a space of its own span when `spaced`: the line may break there, or after a span
/// that ends with a space.
_SpanWrap _wrapSpanWord(_SpanWrap acc, String word, TextStyle style, BuildContext ctx, double room, bool spaced) {
  final width = (text) => _textMetrics(text, style, style.letterSpacing ?? 0.0, ctx).width;
  final joined = spaced ? ' $word' : word;
  final count = listLength(acc.cur);
  if ((spaced || _endsWithSpace(acc.cur)) && count > 0 && acc.width + width(joined) > room) {
    return _SpanWrap(listAppend(acc.lines, acc.cur), [_StyledPiece(word, style)], width(word));
  }
  return switch (listGet(acc.cur, satSub(count, 1))) {
    // The words of one span stay one run.
    Success(value: final last) => spaced
        ? _SpanWrap(acc.lines, listAppend(listTake(acc.cur, satSub(count, 1)), _StyledPiece('${last.text}$joined', style)), acc.width + width(joined))
        : _SpanWrap(acc.lines, listAppend(acc.cur, _StyledPiece(joined, style)), acc.width + width(joined)),
    Error(message: _) => _SpanWrap(acc.lines, [_StyledPiece(joined, style)], width(joined)),
  };
}

/// The start of `line` that fits in `room` with an ellipsis in the style of the span it is cut in.
List<_StyledPiece> _ellipsizedSpans(List<_StyledPiece> line, BuildContext ctx, double room) {
  final cut = foldList(line, const _SpanWrap([], [], 0.0), (_SpanWrap acc, _StyledPiece piece) {
    if (listLength(acc.lines) > 0) {
      return acc;
    }
    final width = (text) => _textMetrics(text, piece.style, piece.style.letterSpacing ?? 0.0, ctx).width;
    if (acc.width + width(piece.text) + width('…') <= room) {
      return _SpanWrap(acc.lines, listAppend(acc.cur, piece), acc.width + width(piece.text));
    }
    final kept = _fitted(piece.text, length(piece.text), width, room - acc.width - width('…'));
    return _SpanWrap([listAppend(acc.cur, _StyledPiece('$kept…', piece.style))], [], acc.width);
  });
  return switch (listGet(cut.lines, 0)) {
    Success(value: final shortened) => shortened,
    Error(message: _) => cut.cur,
  };
}

/// How wide `pieces` are side by side.
double _piecesWidth(List<_StyledPiece> pieces, BuildContext ctx) =>
    foldList(pieces, 0.0, (sum, _StyledPiece piece) => sum + _textMetrics(piece.text, piece.style, piece.style.letterSpacing ?? 0.0, ctx).width);

/// The lines of spans a `RichText` shows: its paragraphs wrapped at `room` when it wraps, or with an ellipsis the first
/// line alone, cut when more follows or it is too long.
List<List<_StyledPiece>> _richLines(List<List<_StyledPiece>> paragraphs, bool softWrap, bool ellipsis, BuildContext ctx, double room) {
  final bounded = room < _unbounded;
  final lines = softWrap && bounded
      ? foldList(paragraphs, <List<_StyledPiece>>[], (List<List<_StyledPiece>> all, List<_StyledPiece> paragraph) =>
          foldList(_wrapSpanLine(paragraph, ctx, room), all, (List<List<_StyledPiece>> out, List<_StyledPiece> line) => listAppend(out, line)))
      : paragraphs;
  if (!ellipsis || !bounded) {
    return lines;
  }
  return switch (listGet(paragraphs, 0)) {
    Success(value: final first) => listLength(paragraphs) <= 1 && _piecesWidth(first, ctx) <= room ? lines : [_ellipsizedSpans(first, ctx, room)],
    Error(message: _) => lines,
  };
}

double _runBaseline(RenderNode r) => switch (r.text) {
  Some(value: final run) => run.baseline,
  null => r.size.height,
};

RenderNode _layoutSpanLine(Widget w, List<_StyledPiece> line, BuildContext ctx, BoxConstraints loose) {
  final runs = mapList(line, (p) => _textRun(w, 'RichTextSpan', p.text, p.style, p.style.letterSpacing ?? 0.0, ctx, loose));
  final lineW = _sumWidth(runs);
  final maxBase = foldList(runs, 0.0, (double m, RenderNode r) => _runBaseline(r) > m ? _runBaseline(r) : m);
  final maxDesc = foldList(runs, 0.0, (double m, RenderNode r) => (r.size.height - _runBaseline(r)) > m ? (r.size.height - _runBaseline(r)) : m);
  final placed = foldList(runs, const _PlacedRowAcc([], 0.0), (_PlacedRowAcc acc, RenderNode r) =>
    _PlacedRowAcc(listAppend(acc.nodes, _shiftNode(r, Offset(dx: acc.x, dy: maxBase - _runBaseline(r)))), acc.x + r.size.width));
  return RenderNode(widget: w, kind: 'RichTextLine', size: Size(width: lineW, height: maxBase + maxDesc), children: placed.nodes);
}

/// `RichText` starts from the root span's own style: unlike `Text`, Flutter's never merges `DefaultTextStyle`.
RenderNode _layoutRichText(Widget w, TextSpan root, _TextProps props, BuildContext ctx, BoxConstraints constraints) {
  final pieces = _flattenSpan(root, defaultTextStyle(), []);
  final lines = _richLines(_splitSpanLines(pieces), props.softWrap != false, props.overflow == TextOverflow.ellipsis, ctx, constraints.maxWidth);
  final loose = BoxConstraints.loose(Size(width: constraints.maxWidth, height: constraints.maxHeight));
  final lineNodes = mapList(lines, (line) => _layoutSpanLine(w, line, ctx, loose));
  final maxW = _maxWidth(lineNodes);
  final boxW = constraints.maxWidth < 100000.0 ? constraints.maxWidth : maxW;
  final placed = _stackLines(lineNodes, props.align, boxW, 0.0, 0, []);
  return RenderNode(
    widget: w,
    kind: 'RichText',
    size: constrainSize(constraints, Size(width: boxW, height: _sumHeight(lineNodes))),
    color: Colors.transparent,
    children: placed,
  );
}

/// An icon is one glyph of the Material Icons font in a square line box, its baseline at the bottom.
RenderNode _layoutIcon(Widget w, IconData icon, double? size, int? color, BuildContext ctx, BoxConstraints constraints) {
  final dim = size ?? (ctx.iconSize ?? 24.0);
  return RenderNode(
    widget: w,
    kind: 'Icon',
    size: constrainSize(constraints, Size(width: dim, height: dim)),
    color: color ?? (ctx.iconColor ?? Colors.black),
    fontSize: dim,
    text: TextRun(text: '', codePoint: icon.codePoint, fontFamily: 'MaterialIcons', weight: 400, letterSpacing: 0.0, baseline: dim, paragraph: ''),
  );
}

/// An asset image laid out into its requested `(width, height)` (or bounded constraints) with `paint` and `opacity`.
RenderNode _layoutImage(
  Widget w,
  ImagePaint paint,
  double? width,
  double? height,
  Animation<double>? opacity,
  BoxConstraints constraints,
) {
  final defW = constraints.maxWidth < 100000.0 ? constraints.maxWidth : constraints.minWidth;
  final defH = constraints.maxHeight < 100000.0 ? constraints.maxHeight : constraints.minHeight;
  final alpha = switch (opacity) {
    Some(value: final a) => _clampRange(a.value, 0.0, 1.0),
    null => 1.0,
  };
  return RenderNode(
    widget: w,
    kind: 'Image',
    size: constrainSize(constraints, Size(width: width ?? defW, height: height ?? defH)),
    image: paint,
    opacity: alpha,
  );
}

RenderNode _layoutLayer(Widget w, String kind, NodeLayer layer, Widget? child, BuildContext ctx, BoxConstraints constraints) {
  final inner = _layoutOptional(child, ctx, constraints);
  return RenderNode(widget: w, kind: kind, size: inner.size, layer: layer, children: [inner]);
}

// A vertical viewport gives its child the cross-axis constraints only, then
// clips the translated content to the viewport, including at both scroll limits.
RenderNode _layoutScroll(Widget w, Widget? child, ScrollController? controller, BuildContext ctx, BoxConstraints box) {
  final inner = _layoutOptional(child, ctx, BoxConstraints(minWidth: box.minWidth, maxWidth: box.maxWidth));
  final size = constrainSize(box, inner.size);
  final maxScroll = _max0(inner.size.height - size.height);
  final held = controller ?? const ScrollController();
  final requested = _max0(held.initialScrollOffset);
  final pixels = requested > maxScroll ? maxScroll : requested;
  held.onAttach?.call(ScrollPosition(pixels: pixels, maxScrollExtent: maxScroll));
  return RenderNode(widget: w, kind: 'SingleChildScrollView', size: size, layer: const _NodeClipRect(),
    children: [_shiftNode(inner, Offset(dx: 0.0, dy: -pixels))]);
}

/// At offset zero, RenderSliverList fills the viewport plus RenderAbstractViewport.defaultCacheExtent
/// (250 logical pixels). Measure each row once: its bottom decides whether the next index is needed.
RenderNode _layoutBuiltList(Widget w, Widget Function(BuildContext, int) build, int count, bool shrink, BuildContext ctx, BoxConstraints box) {
  final width = box.maxWidth;
  final childBox = BoxConstraints(minWidth: width < _unbounded ? width : 0.0, maxWidth: width);
  final end = box.maxHeight + 250.0;
  var top = 0.0;
  var rows = <RenderNode>[];
  for (var index = 0; index < count && (box.maxHeight >= _unbounded || top < end); index++) {
    final child = layoutWidget(build(ctx, index), ctx, childBox);
    rows = listAppend(rows, _shiftNode(child, Offset(dx: 0.0, dy: top)));
    top = top + child.size.height;
  }
  final size = constrainSize(box, Size(width: width < _unbounded ? width : _maxWidth(rows), height: _viewportHeight(box, shrink, top)));
  final rtl = width >= _unbounded && ctx.textDirection == TextDirection.rtl;
  return RenderNode(widget: w, kind: 'ListView', size: size, layer: const _NodeClipRect(), children: rtl ? _mirrored(rows, size.width) : rows);
}

/// How tall a vertical viewport is before `box` constrains it: all the height it is given, or its content's where it
/// shrink-wraps (`RenderShrinkWrappingViewport`) or is given no bound (the Flutter SDK throws there; see the plan).
double _viewportHeight(BoxConstraints box, bool shrink, double content) => shrink || box.maxHeight >= _unbounded ? content : box.maxHeight;

/// A list's viewport: as large as it is allowed to be, its children one under the other and each as wide as it is,
/// clipped to it, as `RenderViewport` and `RenderSliverList` lay a `ListView` out.
RenderNode _layoutListView(Widget w, List<Widget> children, bool shrink, BuildContext ctx, BoxConstraints box) {
  final wide = box.maxWidth < _unbounded;
  final column = FlexProps(vertical: true, mainAxisAlignment: MainAxisAlignment.start, mainAxisSize: MainAxisSize.min, crossAxisAlignment: wide ? CrossAxisAlignment.stretch : CrossAxisAlignment.start);
  final inner = _layoutFlex(w, 'ListView', children, column, ctx, BoxConstraints(minWidth: box.minWidth, maxWidth: box.maxWidth));
  final size = constrainSize(box, Size(width: wide ? box.maxWidth : inner.size.width, height: _viewportHeight(box, shrink, inner.size.height)));
  return RenderNode(widget: w, kind: 'ListView', size: size, layer: const _NodeClipRect(), children: inner.children);
}

RenderNode _layoutFractionallySized(
  Widget w,
  Alignment alignment,
  double? wf,
  double? hf,
  Widget? child,
  BuildContext ctx,
  BoxConstraints constraints,
) {
  final outer = constrainSize(constraints, Size(width: constraints.maxWidth, height: constraints.maxHeight));
  final cw = switch (wf) {
    Some(value: final f) => outer.width * f,
    null => outer.width,
  };
  final ch = switch (hf) {
    Some(value: final f) => outer.height * f,
    null => outer.height,
  };
  final inner = _layoutOptional(child, ctx, BoxConstraints.tight(Size(width: cw, height: ch)));
  final dx = (outer.width - inner.size.width) * (alignment.x + 1.0) * 0.5;
  final dy = (outer.height - inner.size.height) * (alignment.y + 1.0) * 0.5;
  return RenderNode(widget: w, kind: 'FractionallySizedBox', size: outer, children: [_shiftNode(inner, Offset(dx: dx, dy: dy))]);
}

/// The constraints an `Align` was given and the factors of its child's size that it shrinks to.
class _AlignBox {
  final BoxConstraints constraints;
  final double? widthFactor;
  final double? heightFactor;
  const _AlignBox(this.constraints, this.widthFactor, this.heightFactor);
}

/// One side of an `Align`, as `RenderPositionedBox` sizes it: the child's side times the factor when there is one or
/// the side has no limit, else all the room there is.
double _alignSide(double child, double? factor, double limit) => switch (factor) {
  Some(value: final f) => child * f,
  null => limit < _unbounded ? limit : child,
};

RenderNode _layoutAlign(Widget w, String kind, Alignment alignment, Widget? child, BuildContext ctx, _AlignBox box) {
  final constraints = box.constraints;
  final loose = BoxConstraints.loose(Size(width: constraints.maxWidth, height: constraints.maxHeight));
  final inner = _layoutOptional(child, ctx, loose);
  final prefW = _alignSide(inner.size.width, box.widthFactor, constraints.maxWidth);
  final prefH = _alignSide(inner.size.height, box.heightFactor, constraints.maxHeight);
  final outer = constrainSize(constraints, Size(width: prefW, height: prefH));
  final dx = (outer.width - inner.size.width) * (alignment.x + 1.0) * 0.5;
  final dy = (outer.height - inner.size.height) * (alignment.y + 1.0) * 0.5;
  return RenderNode(
    widget: w,
    kind: kind,
    size: outer,
    children: [_shiftNode(inner, Offset(dx: dx < 0.0 ? 0.0 : dx, dy: dy < 0.0 ? 0.0 : dy))],
  );
}

RenderNode _layoutPadding(Widget w, EdgeInsets padding, Widget? child, BuildContext ctx, BoxConstraints constraints) {
  final inner = _layoutOptional(child, ctx, deflateConstraints(constraints, padding));
  final width = inner.size.width + edgeInsetsHorizontal(padding);
  final height = inner.size.height + edgeInsetsVertical(padding);
  return RenderNode(
    widget: w,
    kind: 'Padding',
    size: constrainSize(constraints, Size(width: width, height: height)),
    children: [_shiftNode(inner, Offset(dx: padding.left, dy: padding.top))],
  );
}

double _clampRange(double v, double lo, double hi) => v < lo ? lo : (v > hi ? hi : v);

RenderNode _layoutSizedBox(Widget w, double? width, double? height, Widget? child, BuildContext ctx, BoxConstraints constraints) {
  final minW = switch (width) {
    Some(value: final v) => _clampRange(v, constraints.minWidth, constraints.maxWidth),
    null => constraints.minWidth,
  };
  final maxW = switch (width) {
    Some(value: final v) => _clampRange(v, constraints.minWidth, constraints.maxWidth),
    null => constraints.maxWidth,
  };
  final minH = switch (height) {
    Some(value: final v) => _clampRange(v, constraints.minHeight, constraints.maxHeight),
    null => constraints.minHeight,
  };
  final maxH = switch (height) {
    Some(value: final v) => _clampRange(v, constraints.minHeight, constraints.maxHeight),
    null => constraints.maxHeight,
  };
  final box = BoxConstraints(minWidth: minW, maxWidth: maxW, minHeight: minH, maxHeight: maxH);
  return switch (child) {
    Some(value: final c) => _wrapSized(w, layoutWidget(c, ctx, box), constraints),
    null => RenderNode(
      widget: w,
      kind: 'SizedBox',
      size: constrainSize(constraints, Size(width: width ?? 0.0, height: height ?? 0.0)),
    ),
  };
}

RenderNode _wrapSized(Widget w, RenderNode inner, BoxConstraints constraints) {
  return RenderNode(
    widget: w,
    kind: 'SizedBox',
    size: constrainSize(constraints, inner.size),
    children: [inner],
  );
}

/// The constraints a container was given, and `target`: those narrowed by its own width, height and constraints.
class _ContainerBox {
  final BoxConstraints given;
  final BoxConstraints target;
  const _ContainerBox(this.given, this.target);
}

/// `own` kept within `given`, as `BoxConstraints.enforce` does.
BoxConstraints _enforced(BoxConstraints own, BoxConstraints given) => BoxConstraints(
  minWidth: _clampRange(own.minWidth, given.minWidth, given.maxWidth),
  maxWidth: _clampRange(own.maxWidth, given.minWidth, given.maxWidth),
  minHeight: _clampRange(own.minHeight, given.minHeight, given.maxHeight),
  maxHeight: _clampRange(own.maxHeight, given.minHeight, given.maxHeight),
);

/// A container's `constraints` made tight for its `width` and `height`, as `BoxConstraints.tighten` does.
BoxConstraints _tightened(BoxConstraints? bounds, double? width, double? height) {
  final own = bounds ?? const BoxConstraints();
  final w = switch (width) { Some(value: final v) => _clampRange(v, own.minWidth, own.maxWidth), null => -1.0 };
  final h = switch (height) { Some(value: final v) => _clampRange(v, own.minHeight, own.maxHeight), null => -1.0 };
  return BoxConstraints(
    minWidth: w < 0.0 ? own.minWidth : w,
    maxWidth: w < 0.0 ? own.maxWidth : w,
    minHeight: h < 0.0 ? own.minHeight : h,
    maxHeight: h < 0.0 ? own.maxHeight : h,
  );
}

/// A container's padding with the widths of its decoration's border added, as `Container` pads by `decoration.padding`.
EdgeInsets _paddedByBorder(EdgeInsets? padding, BoxDecoration? decoration) => switch ((decoration ?? const BoxDecoration()).border) {
  null => padding ?? EdgeInsets.all(0.0),
  Some(value: final border) => _plusBorder(padding ?? EdgeInsets.all(0.0), border),
};

EdgeInsets _plusBorder(EdgeInsets padding, Border border) => EdgeInsets.fromLTRB(
  padding.left + border.left.width,
  padding.top + border.top.width,
  padding.right + border.right.width,
  padding.bottom + border.bottom.width,
);

/// A container with no child and no tight size of its own holds a box that takes all the room it is given, and none
/// where there is no limit, as `Container.build` gives it one.
Widget? _containerChild(Widget? child, BoxConstraints own) {
  final tight = own.minWidth >= own.maxWidth && own.minHeight >= own.maxHeight;
  return _isPresent(child) || tight ? child : LimitedBox(maxWidth: 0.0, maxHeight: 0.0, child: ConstrainedBox(constraints: BoxConstraints.expand()));
}

/// What `layout` makes in the room `margin` leaves, inside a `Padding` of that margin as `Container` builds one.
RenderNode _withMargin(EdgeInsets? margin, BoxConstraints constraints, RenderNode Function(BoxConstraints) layout) => switch (margin) {
  null => layout(constraints),
  Some(value: final m) => _marginNode(m, constraints, layout(deflateConstraints(constraints, m))),
};

RenderNode _marginNode(EdgeInsets margin, BoxConstraints constraints, RenderNode inner) => RenderNode(
  widget: Padding(padding: margin),
  kind: 'Padding',
  size: constrainSize(constraints, Size(width: inner.size.width + edgeInsetsHorizontal(margin), height: inner.size.height + edgeInsetsVertical(margin))),
  children: [_shiftNode(inner, Offset(dx: margin.left, dy: margin.top))],
);

RenderNode _layoutContainer(
  Widget w,
  String kind,
  int? color,
  EdgeInsets? padding,
  BoxDecoration? decoration,
  Alignment? alignment,
  Widget? child,
  BuildContext ctx,
  _ContainerBox box,
) {
  final pad = padding ?? EdgeInsets.all(0.0);
  final target = box.target;
  final innerBox = deflateConstraints(target, pad);
  final childBox = _isPresent(alignment)
      ? BoxConstraints.loose(Size(width: innerBox.maxWidth, height: innerBox.maxHeight))
      : innerBox;
  final inner = _layoutOptional(child, ctx, childBox);
  final expandW = _isPresent(alignment) && box.given.maxWidth < 100000.0;
  final expandH = _isPresent(alignment) && box.given.maxHeight < 100000.0;
  final boxW = expandW ? target.maxWidth : inner.size.width + edgeInsetsHorizontal(pad);
  final boxH = expandH ? target.maxHeight : inner.size.height + edgeInsetsVertical(pad);
  final outSize = constrainSize(target, Size(width: boxW, height: boxH));
  final shift = _containerChildShift(alignment, outSize, pad, inner.size);
  final border = _decorBorder(decoration);
  return RenderNode(
    widget: w,
    kind: kind,
    size: outSize,
    color: color ?? _decorColor(decoration),
    radius: _decorRadius(decoration),
    gradient: (decoration ?? const BoxDecoration()).gradient,
    borderColor: border.width > 0.0 ? border.color : Colors.transparent,
    borderWidth: border.width,
    children: [_shiftNode(inner, shift)],
  );
}

int _decorColor(BoxDecoration? d) => switch (d) {
  Some(value: final dec) => dec.color ?? Colors.transparent,
  null => Colors.transparent,
};

double _decorRadius(BoxDecoration? d) => switch (d) {
  Some(value: final dec) => switch (dec.borderRadius) {
    Some(value: final br) => br.topLeft.x,
    null => 0.0,
  },
  null => 0.0,
};

BorderSide _decorBorder(BoxDecoration? d) => switch (d) {
  Some(value: final dec) => switch (dec.border) {
    Some(value: final b) => b.top,
    null => BorderSide.none,
  },
  null => BorderSide.none,
};

Offset _containerChildShift(Alignment? alignment, Size outSize, EdgeInsets pad, Size innerSize) {
  return switch (alignment) {
    Some(value: final a) => Offset(
      dx: pad.left + _max0((outSize.width - edgeInsetsHorizontal(pad) - innerSize.width) * (a.x + 1.0) * 0.5),
      dy: pad.top + _max0((outSize.height - edgeInsetsVertical(pad) - innerSize.height) * (a.y + 1.0) * 0.5),
    ),
    null => Offset(dx: pad.left, dy: pad.top),
  };
}

double _max0(double v) => v < 0.0 ? 0.0 : v;

List<RenderNode> _layoutChildrenList(
  List<Widget> items,
  BuildContext ctx,
  BoxConstraints childBox,
  bool vertical,
  double spacing,
  double cursor,
  int index,
  List<RenderNode> acc,
) {
  return switch (listGet(items, index)) {
    Error(message: _) => acc,
    Success(value: final item) => _layoutNextChild(items, item, ctx, childBox, vertical, spacing, cursor, index, acc),
  };
}

List<RenderNode> _layoutNextChild(
  List<Widget> items,
  Widget item,
  BuildContext ctx,
  BoxConstraints childBox,
  bool vertical,
  double spacing,
  double cursor,
  int index,
  List<RenderNode> acc,
) {
  final laid = layoutWidget(item, ctx, childBox);
  final placed = vertical
      ? _shiftNode(laid, Offset(dx: 0.0, dy: cursor))
      : _shiftNode(laid, Offset(dx: cursor, dy: 0.0));
  final nextCursor = (vertical ? cursor + laid.size.height : cursor + laid.size.width) + spacing;
  return _layoutChildrenList(items, ctx, childBox, vertical, spacing, nextCursor, satAdd(index, 1), listAppend(acc, placed));
}

double _sumWidth(List<RenderNode> nodes) => foldList(nodes, 0.0, (acc, n) => acc + n.size.width);
double _sumHeight(List<RenderNode> nodes) => foldList(nodes, 0.0, (acc, n) => acc + n.size.height);
double _maxWidth(List<RenderNode> nodes) => foldList(nodes, 0.0, (acc, n) => n.size.width > acc ? n.size.width : acc);
double _maxHeight(List<RenderNode> nodes) => foldList(nodes, 0.0, (acc, n) => n.size.height > acc ? n.size.height : acc);

/// How a flex arranges its children, as Flutter's `Flex` names it.
class FlexProps {
  final bool vertical;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;
  /// Its own direction; without one it takes the direction around it.
  final TextDirection? textDirection;
  const FlexProps(this.vertical, this.mainAxisAlignment, this.mainAxisSize, this.crossAxisAlignment, {this.spacing = 0.0, this.textDirection});
}

/// Children packed at the start of both axes, the flex as small as they are.
FlexProps _packed(bool vertical) => FlexProps(
  vertical: vertical,
  mainAxisAlignment: MainAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
);

int _childFlexFactor(Widget item) => switch (item) {
  Expanded(flex: final f, child: _) => f,
  Spacer(flex: final f) => f,
  Flexible(flex: final f, fit: _, child: _) => f,
  _ => 0,
};

bool _childFlexTight(Widget item) => switch (item) {
  Expanded(flex: _, child: _) => true,
  Spacer(flex: _) => true,
  Flexible(flex: _, fit: final fit, child: _) => fit == FlexFit.tight,
  _ => false,
};

BoxConstraints _flexChildBox(FlexProps flex, BoxConstraints constraints) {
  final stretch = flex.crossAxisAlignment == CrossAxisAlignment.stretch;
  return flex.vertical
      ? BoxConstraints(minWidth: stretch ? constraints.maxWidth : 0.0, maxWidth: constraints.maxWidth, minHeight: 0.0, maxHeight: 1000000.0)
      : BoxConstraints(minWidth: 0.0, maxWidth: 1000000.0, minHeight: stretch ? constraints.maxHeight : 0.0, maxHeight: constraints.maxHeight);
}

BoxConstraints _allocatedFlexBox(FlexProps flex, BoxConstraints base, double share, bool tight) {
  final minMain = tight ? share : 0.0;
  return flex.vertical
      ? BoxConstraints(minWidth: base.minWidth, maxWidth: base.maxWidth, minHeight: minMain, maxHeight: share)
      : BoxConstraints(minWidth: minMain, maxWidth: share, minHeight: base.minHeight, maxHeight: base.maxHeight);
}

/// What the children of one flex share: the box of a fixed child, the room the flexible ones divide by `totalFlex`, the
/// flex factor of every child and the fixed children as already laid out, both in order.
class _FlexShare {
  final BoxConstraints base;
  final double free;
  final int totalFlex;
  final List<int> factors;
  final List<RenderNode> fixed;
  const _FlexShare(this.base, this.free, this.totalFlex, this.factors, this.fixed);
}

List<RenderNode> _layoutFlexChildren(
  List<Widget> children,
  FlexProps flex,
  BuildContext ctx,
  BoxConstraints constraints,
  double gaps,
) {
  final base = _flexChildBox(flex, constraints);
  final totalFlex = foldList(children, 0, (sum, item) => satAdd(sum, _childFlexFactor(item)));
  final limit = flex.vertical ? constraints.maxHeight : constraints.maxWidth;
  // No room to share out: endless room leaves flexible children at their own size, as in Flutter.
  if (totalFlex == 0 || limit >= _unbounded) {
    return _layoutChildrenList(children, ctx, base, flex.vertical, flex.spacing, 0.0, 0, []);
  }
  // As `RenderFlex` does, lay each fixed child out once, then give the flexible ones what is left.
  final fixed = foldList(children, <RenderNode>[], (laid, item) => _childFlexFactor(item) > 0 ? laid : listAppend(laid, layoutWidget(item, ctx, base)));
  final free = _max0(limit - (flex.vertical ? _sumHeight(fixed) : _sumWidth(fixed)) - gaps);
  return _placeFlexChildren(children, flex, ctx, _FlexShare(base: base, free: free, totalFlex: totalFlex, factors: mapList(children, _childFlexFactor), fixed: fixed), 0.0, []);
}

/// The children of a flex in order, each fixed child as `share` holds it and each flexible one laid out in its part of
/// the free room, placed one after another from `cursor`.
List<RenderNode> _placeFlexChildren(List<Widget> items, FlexProps flex, BuildContext ctx, _FlexShare share, double cursor, List<RenderNode> acc) {
  return switch (listGet(items, listLength(acc))) {
    Error(message: _) => acc,
    Success(value: final item) => _placeOneFlex(items, flex, ctx, share, cursor, acc, _flexChild(item, flex, ctx, share, listLength(acc))),
  };
}

/// The node of `item`, the child at `index` of its flex.
RenderNode _flexChild(Widget item, FlexProps flex, BuildContext ctx, _FlexShare share, int index) {
  final f = _childFlexFactor(item);
  if (f > 0) {
    return layoutWidget(item, ctx, _allocatedFlexBox(flex, share.base, share.free * toFloat(f) / toFloat(share.totalFlex), _childFlexTight(item)));
  }
  // Counted from the factors: a sub-list of widgets makes the browser compiler copy every kind of widget, deeper than
  // an iPhone's worker stack ([WEB-FLAVORS-IOS]).
  final fixedBefore = foldList(listTake(share.factors, index), 0, (count, int factor) => factor > 0 ? count : satAdd(count, 1));
  return switch (listGet(share.fixed, fixedBefore)) {
    Success(value: final laid) => laid,
    Error(message: _) => layoutWidget(item, ctx, share.base),
  };
}

List<RenderNode> _placeOneFlex(List<Widget> items, FlexProps flex, BuildContext ctx, _FlexShare share, double cursor, List<RenderNode> acc, RenderNode laid) {
  final placed = flex.vertical ? _shiftNode(laid, Offset(dx: 0.0, dy: cursor)) : _shiftNode(laid, Offset(dx: cursor, dy: 0.0));
  final nextCursor = (flex.vertical ? cursor + laid.size.height : cursor + laid.size.width) + flex.spacing;
  return _placeFlexChildren(items, flex, ctx, share, nextCursor, listAppend(acc, placed));
}

/// Lays a flex out as Flutter's `RenderFlex` does: children at their own size along the main axis,
/// the flex as long as its constraints allow when `mainAxisSize` is `max`, the room left over shared
/// by `mainAxisAlignment` and each child placed across by `crossAxisAlignment`.
RenderNode _layoutFlex(Widget w, String kind, List<Widget> children, FlexProps flex, BuildContext ctx, BoxConstraints constraints) {
  final count = listLength(children);
  final gaps = count > 1 ? flex.spacing * toFloat(satSub(count, 1)) : 0.0;
  final laid = _layoutFlexChildren(children, flex, ctx, constraints, gaps);
  final used = (flex.vertical ? _sumHeight(laid) : _sumWidth(laid)) + gaps;
  final thick = flex.vertical ? _maxWidth(laid) : _maxHeight(laid);
  final limit = flex.vertical ? constraints.maxHeight : constraints.maxWidth;
  final extent = flex.mainAxisSize == MainAxisSize.max && limit < _unbounded ? limit : used;
  final size = constrainSize(constraints, flex.vertical ? Size(width: thick, height: extent) : Size(width: extent, height: thick));
  final free = (flex.vertical ? size.height : size.width) - used;
  final placed = _alignFlex(laid, flex, free < 0.0 ? 0.0 : free, flex.vertical ? size.width : size.height);
  final rtl = (flex.textDirection ?? ctx.textDirection) == TextDirection.rtl;
  return RenderNode(
    widget: w,
    kind: kind,
    size: size,
    error: _flexError(children, flex, limit, size.width > 0.0 && size.height > 0.0 ? 0.0 - free : 0.0, rtl),
    children: rtl ? _mirrored(placed, size.width) : placed,
  );
}

/// `placed` as a right-to-left flex `width` wide has them: each child as far from the right edge as it was from the
/// left, which turns a row's order round and swaps the start and end sides of a column, as `RenderFlex` does.
List<RenderNode> _mirrored(List<RenderNode> placed, double width) =>
    mapList(placed, (node) => _shiftNode(node, Offset(dx: width - node.size.width - 2.0 * node.offset.dx, dy: 0.0)));

/// A main-axis limit this long or longer stands for Flutter's `double.infinity`.
const double _unbounded = 100000.0;

/// Flutter's `precisionErrorTolerance`: an overflow no larger is rounding.
const double _precisionErrorTolerance = 1e-10;

/// What `RenderFlex` reports: a child told to fill endless room, or children `overflow` pixels too long (an empty flex
/// paints nothing, so its overflow is never reported).
String _flexError(List<Widget> children, FlexProps flex, double limit, double overflow, bool rtl) {
  final fills = foldList(children, false, (found, item) => found || _fillsRoom(item, flex));
  return limit >= _unbounded && fills
      ? _unboundedFlexMessage(flex.vertical)
      : (overflow > _precisionErrorTolerance ? 'A RenderFlex overflowed by ${_formatPixels(overflow)} pixels on the ${flex.vertical ? 'bottom' : (rtl ? 'left' : 'right')}.' : '');
}

/// Whether `item` needs a bounded main axis in `flex`.
bool _fillsRoom(Widget item, FlexProps flex) =>
    _childFlexFactor(item) > 0 && (flex.mainAxisSize == MainAxisSize.max || _childFlexTight(item));

/// The opening of the error `RenderFlex` throws in unbounded constraints, from
/// `packages/flutter/lib/src/rendering/flex.dart`.
String _unboundedFlexMessage(bool vertical) {
  final identity = vertical ? 'column' : 'row';
  final axis = vertical ? 'vertical' : 'horizontal';
  final dimension = vertical ? 'height' : 'width';
  return 'RenderFlex children have non-zero flex but incoming $dimension constraints are unbounded.\n'
      'When a $identity is in a parent that does not provide a finite $dimension constraint, for example '
      'if it is in a $axis scrollable, it will try to shrink-wrap its children along the $axis '
      'axis. Setting a flex on a child (e.g. using Expanded) indicates that the child is to '
      'expand to fill the remaining space in the $axis direction.\n'
      'See also: https://flutter.dev/unbounded-constraints';
}

/// Pixels as `DebugOverflowIndicatorMixin` words them, but without the zeros it pads values up to 1.0 with.
String _formatPixels(double value) => value > 10.0
    ? '${value.round()}'
    : (value > 1.0 ? '${toFloat((value * 10.0).round()) / 10.0}' : '${toFloat((value * 1000.0).round()) / 1000.0}');

/// The first layout error under `node`, parents before children, or `''`.
String firstLayoutError(RenderNode node) => foldList(node.children, node.error, (found, child) => found == '' ? firstLayoutError(child) : found);

bool _isPositioned(Widget w) => switch (w) {
  Positioned(left: _, top: _, right: _, bottom: _, width: _, height: _, child: _) => true,
  _ => false,
};

/// Lays out a `Stack` by overlaying non-positioned children (aligned by `alignment`) and `Positioned` children.
RenderNode _layoutStack(Widget w, Alignment alignment, StackFit fit, List<Widget> children, BuildContext ctx, BoxConstraints constraints) {
  final childBox = fit == StackFit.expand
      ? BoxConstraints.tight(Size(width: constraints.maxWidth, height: constraints.maxHeight))
      : BoxConstraints.loose(Size(width: constraints.maxWidth, height: constraints.maxHeight));
  final nonPos = foldList(children, <RenderNode>[], (acc, c) => _isPositioned(c) ? acc : listAppend(acc, layoutWidget(c, ctx, childBox)));
  final stackW = fit == StackFit.expand ? constraints.maxWidth : _maxWidth(nonPos);
  final stackH = fit == StackFit.expand ? constraints.maxHeight : _maxHeight(nonPos);
  final stackSize = constrainSize(constraints, Size(width: stackW, height: stackH));
  // The children that sized the stack keep that layout: laying them out again would double the work at every level.
  final placed = foldList(children, const _StackPlaced([], 0), (_StackPlaced acc, Widget c) => switch (c) {
    Positioned(left: final l, top: final t, right: final r, bottom: final b, width: final pw, height: final ph, child: final ch) =>
      _StackPlaced(listAppend(acc.nodes, _placePositioned(c, l, t, r, b, pw, ph, ch, stackSize, alignment, ctx)), acc.sized),
    _ => switch (listGet(nonPos, acc.sized)) {
      Success(value: final laid) => _StackPlaced(listAppend(acc.nodes, _alignInBox(laid, alignment, stackSize)), satAdd(acc.sized, 1)),
      Error(message: _) => acc,
    },
  });
  return RenderNode(widget: w, kind: 'Stack', size: stackSize, children: placed.nodes);
}

/// The children of a stack placed so far, and how many of them were laid out to size it.
class _StackPlaced {
  final List<RenderNode> nodes;
  final int sized;
  const _StackPlaced(this.nodes, this.sized);
}

RenderNode _alignInBox(RenderNode node, Alignment alignment, Size box) {
  final dx = _max0((box.width - node.size.width) * (alignment.x + 1.0) * 0.5);
  final dy = _max0((box.height - node.size.height) * (alignment.y + 1.0) * 0.5);
  return _shiftNode(node, Offset(dx: dx, dy: dy));
}

RenderNode _placePositioned(
  Widget w,
  double? left,
  double? top,
  double? right,
  double? bottom,
  double? width,
  double? height,
  Widget child,
  Size stackSize,
  Alignment alignment,
  BuildContext ctx,
) {
  final tightW = width ?? (_isPresent(left) && _isPresent(right) ? _max0(stackSize.width - (left ?? 0.0) - (right ?? 0.0)) : null);
  final tightH = height ?? (_isPresent(top) && _isPresent(bottom) ? _max0(stackSize.height - (top ?? 0.0) - (bottom ?? 0.0)) : null);
  final box = BoxConstraints(
    minWidth: tightW ?? 0.0,
    maxWidth: tightW ?? stackSize.width,
    minHeight: tightH ?? 0.0,
    maxHeight: tightH ?? stackSize.height,
  );
  final laid = layoutWidget(child, ctx, box);
  // A side with neither edge given is placed by the stack's alignment, as `RenderStack.layoutPositionedChild` does.
  final x = left ?? (_isPresent(right) ? stackSize.width - (right ?? 0.0) - laid.size.width : (stackSize.width - laid.size.width) * (alignment.x + 1.0) * 0.5);
  final y = top ?? (_isPresent(bottom) ? stackSize.height - (bottom ?? 0.0) - laid.size.height : (stackSize.height - laid.size.height) * (alignment.y + 1.0) * 0.5);
  return _shiftNode(_wrapChild(w, 'Positioned', laid), Offset(dx: x, dy: y));
}

/// Moves laid-out flex children to where the alignments put them: `free` is the room left along the
/// main axis and `cross` the flex's extent across it.
List<RenderNode> _alignFlex(List<RenderNode> laid, FlexProps flex, double free, double cross) {
  final gap = _spaceBetween(flex.mainAxisAlignment, free, toFloat(listLength(laid)));
  final lead = _leadingSpace(flex.mainAxisAlignment, free, gap);
  return foldList(laid, <RenderNode>[], (placed, node) {
    final along = lead + gap * toFloat(listLength(placed));
    final across = _crossOffset(flex, cross, node);
    return listAppend(placed, _shiftNode(node, flex.vertical ? Offset(dx: across, dy: along) : Offset(dx: along, dy: across)));
  });
}

/// The room added between `count` children, as Flutter's `MainAxisAlignment._distributeSpace` shares `free` out.
double _spaceBetween(MainAxisAlignment alignment, double free, double count) => switch (alignment) {
  MainAxisAlignment.spaceBetween => count > 1.0 ? free / (count - 1.0) : 0.0,
  MainAxisAlignment.spaceAround => count > 0.0 ? free / count : 0.0,
  MainAxisAlignment.spaceEvenly => free / (count + 1.0),
  _ => 0.0,
};

/// The room before the first child.
double _leadingSpace(MainAxisAlignment alignment, double free, double gap) => switch (alignment) {
  MainAxisAlignment.center => free / 2.0,
  MainAxisAlignment.end => free,
  MainAxisAlignment.spaceAround => gap / 2.0,
  MainAxisAlignment.spaceEvenly => gap,
  _ => 0.0,
};

/// How far across the flex a child starts.
double _crossOffset(FlexProps flex, double cross, RenderNode node) {
  final spare = cross - (flex.vertical ? node.size.width : node.size.height);
  return flex.crossAxisAlignment == CrossAxisAlignment.center
      ? spare * 0.5
      : (flex.crossAxisAlignment == CrossAxisAlignment.end ? spare : 0.0);
}

/// Replaces the alpha byte of packed ARGB `argb` with `alpha` (0..255).
int _withAlpha(int argb, int alpha) => (alpha << 24) | (argb & 0x00FFFFFF);

/// Material 3 visual parameters for one button kind in its enabled or disabled state.
class _ButtonSpec {
  final int bg;
  final int fg;
  final double elevation;
  final int borderColor;
  final double borderWidth;
  final double horizontalPad;
  const _ButtonSpec(this.bg, this.fg, this.elevation, this.borderColor, this.borderWidth, this.horizontalPad);
}

_ButtonSpec _buttonSpec(String kind, bool enabled, ColorScheme scheme) {
  final disabledBg = _withAlpha(scheme.onSurface, 0x1F);
  final disabledFg = _withAlpha(scheme.onSurface, 0x61);
  return switch (kind) {
    'ElevatedButton' => _ButtonSpec(enabled ? scheme.surfaceContainerLow : disabledBg, enabled ? scheme.primary : disabledFg, enabled ? 1.0 : 0.0, Colors.transparent, 0.0, 24.0),
    'FilledButton' => _ButtonSpec(enabled ? scheme.primary : disabledBg, enabled ? scheme.onPrimary : disabledFg, 0.0, Colors.transparent, 0.0, 24.0),
    'FilledTonalButton' => _ButtonSpec(enabled ? scheme.secondaryContainer : disabledBg, enabled ? scheme.onSecondaryContainer : disabledFg, 0.0, Colors.transparent, 0.0, 24.0),
    'OutlinedButton' => _ButtonSpec(Colors.transparent, enabled ? scheme.primary : disabledFg, 0.0, enabled ? scheme.outline : disabledBg, 1.0, 24.0),
    'TextButton' => _ButtonSpec(Colors.transparent, enabled ? scheme.primary : disabledFg, 0.0, Colors.transparent, 0.0, 12.0),
    _ => _ButtonSpec(Colors.transparent, enabled ? scheme.primary : disabledFg, 0.0, Colors.transparent, 0.0, 16.0),
  };
}

/// Lays out a Material 3 stadium button centred in its 48 px padded tap target.
RenderNode _layoutButton(Widget w, String kind, bool enabled, Widget? child, BuildContext ctx, BoxConstraints constraints) {
  final spec = _buttonSpec(kind, enabled, ctx.theme.colorScheme);
  final labelStyle = ctx.theme.textTheme.labelLarge.copyWith(color: spec.fg);
  final styledCtx = _withIconColor(_withTextStyle(ctx, labelStyle), spec.fg);
  final pad = EdgeInsets.symmetric(horizontal: spec.horizontalPad);
  final loose = BoxConstraints.loose(Size(width: constraints.maxWidth, height: constraints.maxHeight));
  final inner = _layoutOptional(child, styledCtx, deflateConstraints(loose, pad));
  final visW = inner.size.width + spec.horizontalPad * 2.0;
  final visH = inner.size.height + 16.0;
  final pillSize = constrainSize(constraints, Size(width: visW < 64.0 ? 64.0 : visW, height: visH < 40.0 ? 40.0 : visH));
  final outerSize = constrainSize(constraints, Size(width: pillSize.width, height: pillSize.height < 48.0 ? 48.0 : pillSize.height));
  final childShift = Offset(dx: (pillSize.width - inner.size.width) * 0.5, dy: (pillSize.height - inner.size.height) * 0.5);
  final pill = RenderNode(
    widget: SizedBox(),
    kind: 'Material',
    offset: Offset(dx: 0.0, dy: (outerSize.height - pillSize.height) * 0.5),
    size: pillSize,
    color: spec.bg,
    elevation: spec.elevation,
    radius: pillSize.height * 0.5,
    borderColor: spec.borderColor,
    borderWidth: spec.borderWidth,
    children: [_shiftNode(inner, childShift)],
  );
  return RenderNode(widget: w, kind: kind, size: outerSize, enabled: enabled, children: [pill]);
}

double _shapeRadius(ShapeBorder shape) => switch (shape) {
  RoundedRectangleBorder(side: _, borderRadius: final br) => br.topLeft.x,
  StadiumBorder(side: _) => 0.0,
};

BorderSide _shapeSide(ShapeBorder shape) => switch (shape) {
  RoundedRectangleBorder(side: final s, borderRadius: _) => s,
  StadiumBorder(side: final s) => s,
};

RenderNode _layoutCard(
  Widget w,
  int? color,
  int? shadowColor,
  int? surfaceTintColor,
  double? elevation,
  ShapeBorder? shape,
  EdgeInsets? margin,
  Clip? clipBehavior,
  String variant,
  Widget? child,
  BuildContext ctx,
  BoxConstraints constraints,
) {
  final scheme = ctx.theme.colorScheme;
  final m3 = ctx.theme.useMaterial3;
  final m = margin ?? EdgeInsets.all(4.0);
  final defaultBg = m3
      ? (variant == 'filled'
          ? scheme.surfaceContainerHighest
          : (variant == 'outlined' ? scheme.surface : scheme.surfaceContainerLow))
      : scheme.surface;
  final bg = color ?? defaultBg;
  final shadow = shadowColor ?? scheme.shadow;
  final tint = surfaceTintColor ?? Colors.transparent;
  final elev = elevation ?? (!m3 || variant == 'elevated' ? 1.0 : 0.0);
  final defaultRadius = BorderRadius.all(Radius.circular(m3 ? 12.0 : 4.0));
  final defaultShape = m3 && variant == 'outlined'
      ? RoundedRectangleBorder(side: BorderSide(color: scheme.outlineVariant), borderRadius: defaultRadius)
      : RoundedRectangleBorder(borderRadius: defaultRadius);
  final effectiveShape = shape ?? defaultShape;
  final border = _shapeSide(effectiveShape);
  final clip = clipBehavior ?? Clip.none;
  final inner = _layoutOptional(child, ctx, deflateConstraints(constraints, m));
  final matWidget = makeMaterial(bg, shadow, tint, elev, effectiveShape, clip, child);
  final mat = RenderNode(
    widget: matWidget,
    kind: 'Material',
    size: inner.size,
    color: bg,
    elevation: elev,
    radius: _shapeRadius(effectiveShape),
    borderColor: border.color,
    borderWidth: border.width,
    children: [inner],
  );
  final padWidget = Padding(padding: m, child: matWidget);
  final padNode = RenderNode(
    widget: padWidget,
    kind: 'Padding',
    size: Size(width: inner.size.width + edgeInsetsHorizontal(m), height: inner.size.height + edgeInsetsVertical(m)),
    children: [_shiftNode(mat, Offset(dx: m.left, dy: m.top))],
  );
  return RenderNode(
    widget: w,
    kind: 'Card',
    size: constrainSize(constraints, padNode.size),
    elevation: elev,
    children: [padNode],
  );
}

RenderNode _layoutAxisDivider(
  Widget w,
  String kind,
  bool vertical,
  double? extent,
  double? thickness,
  double? indent,
  double? endIndent,
  int? color,
  BorderRadius? radius,
  BuildContext ctx,
  BoxConstraints constraints,
) {
  final span = extent ?? 16.0;
  final t = thickness ?? (ctx.theme.useMaterial3 ? 1.0 : 0.0);
  final start = indent ?? 0.0;
  final end = endIndent ?? 0.0;
  final preferred = vertical
      ? Size(width: span, height: constraints.maxHeight)
      : Size(width: constraints.maxWidth, height: span);
  final boxSize = constrainSize(constraints, preferred);
  final lineLen = (vertical ? boxSize.height : boxSize.width) - start - end;
  final safeLen = lineLen < 0.0 ? 0.0 : lineLen;
  final lineColor = color ?? ctx.theme.colorScheme.outlineVariant;
  final side = BorderSide(color: lineColor, width: t);
  final dec = BoxDecoration(
    border: vertical ? Border(left: side) : Border(bottom: side),
    borderRadius: radius,
  );
  final line = RenderNode(
    widget: DecoratedBox(decoration: dec),
    kind: _kindDecoratedBox,
    offset: vertical
        ? Offset(dx: (boxSize.width - t) * 0.5, dy: start)
        : Offset(dx: start, dy: (boxSize.height - t) * 0.5),
    size: vertical ? Size(width: t, height: safeLen) : Size(width: safeLen, height: t),
    color: lineColor,
    thickness: t,
  );
  final container = RenderNode(
    widget: Container(
      width: vertical ? t : null,
      height: vertical ? null : t,
      margin: vertical
          ? EdgeInsets(left: 0.0, top: start, right: 0.0, bottom: end)
          : EdgeInsets(left: start, top: 0.0, right: end, bottom: 0.0),
      decoration: dec,
    ),
    kind: 'Container',
    size: boxSize,
    children: [line],
  );
  // Only the line paints: the divider's own box is empty space around it.
  return RenderNode(
    widget: w,
    kind: kind,
    size: boxSize,
    thickness: t,
    children: [container],
  );
}

RenderNode _sizedNode(
  Widget widget,
  String kind,
  double width,
  double height,
  BoxConstraints constraints, {
  int color = 0,
  bool enabled = true,
  bool checked = false,
  List<RenderNode> children = const [],
}) {
  return RenderNode(
    widget: widget,
    kind: kind,
    size: constrainSize(constraints, Size(width: width, height: height)),
    color: color,
    enabled: enabled,
    checked: checked,
    children: children,
  );
}

RenderNode _layoutScaffold(
  Widget w,
  Widget? appBar,
  Widget? body,
  Widget? fab,
  Widget? bottomNav,
  Color? backgroundColor,
  BuildContext ctx,
  BoxConstraints constraints,
) {
  final width = constraints.maxWidth;
  final height = constraints.maxHeight;
  final hasBar = _isPresent(appBar);
  final hasNav = _isPresent(bottomNav);
  final barH = hasBar ? 56.0 : 0.0;
  final navH = hasNav ? 56.0 : 0.0;
  final bodyH = height - barH - navH;
  final kids0 = hasBar ? [_layoutOptional(appBar, ctx, BoxConstraints.tight(Size(width: width, height: barH)))] : [];
  final safeBodyH = bodyH < 0.0 ? 0.0 : bodyH;
  final rawBody = _layoutOptional(body, ctx, BoxConstraints.loose(Size(width: width, height: safeBodyH)));
  final clippedBody = rawBody.size.height > safeBodyH || rawBody.size.width > width
      ? RenderNode(widget: const ClipRect(), kind: 'ClipRect', size: Size(width: width, height: safeBodyH), layer: const _NodeClipRect(), children: [rawBody])
      : rawBody;
  final bodyNode = _shiftNode(clippedBody, Offset(dx: 0.0, dy: barH));
  final kids1 = listAppend(kids0, bodyNode);
  final kids2 = _isPresent(fab)
      ? listAppend(kids1, _shiftNode(_layoutOptional(fab, ctx, BoxConstraints.loose(Size(width: width, height: height))), Offset(dx: width - 72.0, dy: height - navH - 72.0)))
      : kids1;
  final kids3 = hasNav
      ? listAppend(kids2, _shiftNode(_layoutOptional(bottomNav, ctx, BoxConstraints.tight(Size(width: width, height: navH))), Offset(dx: 0.0, dy: height - navH)))
      : kids2;
  return RenderNode(
    widget: w,
    kind: 'Scaffold',
    size: Size(width: width, height: height),
    color: backgroundColor?.value ?? ctx.theme.colorScheme.surface,
    children: kids3,
  );
}

/// The title of an app bar: in `titleLarge`, 16 from the start (56 when a leading widget sits ahead of it)
/// and centred in the 56 of the toolbar.
RenderNode _appBarTitle(Widget? title, BuildContext ctx, double startX, double room) {
  final styled = _withTextStyle(ctx, ctx.theme.textTheme.titleLarge);
  final laid = _layoutOptional(title, styled, BoxConstraints.loose(Size(width: _max0(room), height: 56.0)));
  return _shiftNode(laid, Offset(dx: startX, dy: (56.0 - laid.size.height) * 0.5));
}

List<RenderNode> _appBarChildren(Widget? leading, Widget? title, List<Widget> actions, BuildContext ctx, double width) {
  final hasLead = _isPresent(leading);
  final leadNodes = hasLead ? [_centredAt(_layoutOptional(leading, ctx, BoxConstraints.loose(Size(width: 48.0, height: 56.0))), 4.0, 56.0)] : <RenderNode>[];
  final actRow = listLength(actions) > 0
      ? layoutWidget(Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: actions), ctx, BoxConstraints.loose(Size(width: width * 0.5, height: 56.0)))
      : _emptyNode(BoxConstraints.loose(Size(width: 0.0, height: 0.0)));
  final startX = hasLead ? 56.0 : 16.0;
  final rightPad = actRow.size.width > 0.0 ? actRow.size.width + 12.0 : 16.0;
  final withTitle = listAppend(leadNodes, _appBarTitle(title, ctx, startX, width - startX - rightPad));
  return actRow.size.width > 0.0 ? listAppend(withTitle, _centredAt(actRow, width - actRow.size.width - 8.0, 56.0)) : withTitle;
}

/// Renders `BottomNavigationBar` items as evenly-spaced interactive tab cells.
RenderNode _layoutBottomNav(
  Widget w,
  List<BottomNavigationBarItem> items,
  int currentIndex,
  int? backgroundColor,
  int? selectedItemColor,
  int? unselectedItemColor,
  BuildContext ctx,
  BoxConstraints constraints,
) {
  final count = listLength(items);
  final bg = backgroundColor ?? ctx.theme.colorScheme.surface;
  if (count == 0) {
    return _sizedNode(w, 'BottomNavigationBar', constraints.maxWidth, 56.0, constraints, color: bg);
  }
  final cellW = constraints.maxWidth / toFloat(count);
  final activeFg = selectedItemColor ?? ctx.theme.colorScheme.primary;
  final idleFg = unselectedItemColor ?? ctx.theme.colorScheme.onSurfaceVariant;
  final cells = _navCells(items, currentIndex, cellW, activeFg, idleFg, ctx, 0, []);
  return _sizedNode(w, 'BottomNavigationBar', constraints.maxWidth, 56.0, constraints, color: bg, children: cells);
}

List<RenderNode> _navCells(
  List<BottomNavigationBarItem> items,
  int currentIndex,
  double cellW,
  int activeFg,
  int idleFg,
  BuildContext ctx,
  int index,
  List<RenderNode> acc,
) {
  return switch (listGet(items, index)) {
    Error(message: _) => acc,
    Success(value: final item) => _navCells(
      items,
      currentIndex,
      cellW,
      activeFg,
      idleFg,
      ctx,
      satAdd(index, 1),
      listAppend(acc, _navCell(item, index, index == currentIndex, cellW, activeFg, idleFg, ctx)),
    ),
  };
}

RenderNode _navCell(
  BottomNavigationBarItem item,
  int index,
  bool active,
  double cellW,
  int activeFg,
  int idleFg,
  BuildContext ctx,
) {
  final fg = active ? activeFg : idleFg;
  final styledCtx = _withIconColor(_withTextStyle(ctx, TextStyle(fontSize: 11.0, color: fg, weight: active ? 700 : 500)), fg);
  final cell = SizedBox(
    width: cellW,
    height: 56.0,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 2.0,
        children: [item.icon, Text(item.label, style: TextStyle(fontSize: 11.0, color: fg, weight: active ? 700 : 500))],
      ),
    ),
  );
  return _shiftNode(layoutWidget(cell, styledCtx, BoxConstraints.tight(Size(width: cellW, height: 56.0))), Offset(dx: cellW * toFloat(index), dy: 0.0));
}

/// A floating action button: 56 square with corners of 16, in `primaryContainer` at elevation 6,
/// its child centred and its icons in `onPrimaryContainer`.
RenderNode _layoutFab(Widget w, bool enabled, Widget? child, BuildContext ctx, BoxConstraints constraints) {
  final scheme = ctx.theme.colorScheme;
  final inner = _layoutOptional(child, _withIconColor(ctx, scheme.onPrimaryContainer), BoxConstraints.loose(Size(width: 56.0, height: 56.0)));
  return RenderNode(
    widget: w,
    kind: 'FloatingActionButton',
    size: constrainSize(constraints, Size(width: 56.0, height: 56.0)),
    color: scheme.primaryContainer,
    elevation: 6.0,
    radius: 16.0,
    enabled: enabled,
    children: [_shiftNode(inner, Offset(dx: (56.0 - inner.size.width) * 0.5, dy: (56.0 - inner.size.height) * 0.5))],
  );
}

/// What a list tile shows, as `ListTile` names it.
class TileSlots {
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  const TileSlots(this.leading, this.title, this.subtitle, this.trailing);
}

/// The height of a Material 3 list tile: 72 with a subtitle, 56 without, 48 when dense.
double _tileHeight(bool dense, Widget? subtitle) => dense ? 48.0 : (_isPresent(subtitle) ? 72.0 : 56.0);

/// `node` at `x`, centred in `height`.
RenderNode _centredAt(RenderNode node, double x, double height) =>
    _shiftNode(node, Offset(dx: x, dy: (height - node.size.height) * 0.5));

/// The children of a list tile as Material 3 places them: 16 before the content and 24 after, the leading
/// and trailing widgets centred at the ends and the text 16 from each.
List<RenderNode> _tileChildren(TileSlots slots, double height, BuildContext ctx, double width) {
  final ends = BoxConstraints.loose(Size(width: 48.0, height: height));
  final leading = _layoutOptional(slots.leading, ctx, ends);
  final trailing = _layoutOptional(slots.trailing, ctx, ends);
  final start = 16.0 + (leading.size.width > 0.0 ? leading.size.width + 16.0 : 0.0);
  final end = width - 24.0 - trailing.size.width;
  final room = end - start - (trailing.size.width > 0.0 ? 16.0 : 0.0);
  final text = _tileText(slots, Offset(dx: start, dy: height), ctx, room);
  final placed = foldList(text, [_centredAt(leading, 16.0, height)], (nodes, line) => listAppend(nodes, line));
  return listAppend(placed, _centredAt(trailing, end, height));
}

/// The text of a list tile `room` wide, starting at `place.dx` and centred in a height of `place.dy`: the
/// title in `bodyLarge` over the subtitle in `bodyMedium` and `onSurfaceVariant`.
List<RenderNode> _tileText(TileSlots slots, Offset place, BuildContext ctx, double room) {
  final theme = ctx.theme;
  final loose = BoxConstraints.loose(Size(width: room, height: place.dy));
  final title = _layoutOptional(slots.title, _withTextStyle(ctx, theme.textTheme.bodyLarge), loose);
  final quiet = theme.textTheme.bodyMedium.copyWith(color: theme.colorScheme.onSurfaceVariant);
  final subtitle = _layoutOptional(slots.subtitle, _withTextStyle(ctx, quiet), loose);
  final top = (place.dy - title.size.height - subtitle.size.height) * 0.5;
  return [
    _shiftNode(title, Offset(dx: place.dx, dy: top)),
    _shiftNode(subtitle, Offset(dx: place.dx, dy: top + title.size.height)),
  ];
}

/// `constraints` with each side that has no limit given one, as `RenderLimitedBox` does.
BoxConstraints _limited(BoxConstraints constraints, double maxWidth, double maxHeight) => BoxConstraints(
  minWidth: constraints.minWidth,
  maxWidth: constraints.maxWidth < _unbounded ? constraints.maxWidth : _clampRange(maxWidth, constraints.minWidth, constraints.maxWidth),
  minHeight: constraints.minHeight,
  maxHeight: constraints.maxHeight < _unbounded ? constraints.maxHeight : _clampRange(maxHeight, constraints.minHeight, constraints.maxHeight),
);

/// A placeholder is as large as it is allowed to be: its fallback size only stands in for a limit it was not given.
RenderNode _placeholderNode(Widget w, int color, BoxConstraints limited) =>
    RenderNode(widget: w, kind: 'Placeholder', size: Size(width: limited.maxWidth, height: limited.maxHeight), color: color);

Size _ofWidth(double width, double ratio) => Size(width: width, height: width / ratio);

Size _ofHeight(double height, double ratio) => Size(width: height * ratio, height: height);

/// `start` kept to its `ratio` of width to height while it is brought within `c`, as
/// `BoxConstraints.constrainSizeAndAttemptToPreserveAspectRatio` does.
Size _keptRatio(Size start, double ratio, BoxConstraints c) {
  final narrowed = start.width > c.maxWidth ? _ofWidth(c.maxWidth, ratio) : start;
  final lowered = narrowed.height > c.maxHeight ? _ofHeight(c.maxHeight, ratio) : narrowed;
  final widened = lowered.width < c.minWidth ? _ofWidth(c.minWidth, ratio) : lowered;
  final raised = widened.height < c.minHeight ? _ofHeight(c.minHeight, ratio) : widened;
  return constrainSize(c, raised);
}

bool _isTight(BoxConstraints c) => c.minWidth >= c.maxWidth && c.minHeight >= c.maxHeight;

/// The size `RenderAspectRatio` takes: the widest `ratio` of width to height that the constraints allow, and when they
/// are tight, their own size whatever its ratio.
Size _aspectSize(double ratio, BoxConstraints c) => _isTight(c)
    ? Size(width: c.minWidth, height: c.minHeight)
    : _keptRatio(c.maxWidth < _unbounded ? _ofWidth(c.maxWidth, ratio) : _ofHeight(c.maxHeight, ratio), ratio, c);

/// The size `RenderFittedBox` takes around a child of size `child`: the child's, brought within the constraints at
/// its own ratio, and for `BoxFit.scaleDown` never larger than the child.
Size _fittedSize(BoxFit fit, Size child, BoxConstraints c) {
  if (child.width <= 0.0 || child.height <= 0.0) {
    return constrainSize(c, const Size(width: 0.0, height: 0.0));
  }
  final ratio = child.width / child.height;
  final loose = BoxConstraints.loose(Size(width: c.maxWidth, height: c.maxHeight));
  return fit == BoxFit.scaleDown
      ? constrainSize(c, _keptRatio(child, ratio, loose))
      : (_isTight(c) ? Size(width: c.minWidth, height: c.minHeight) : _keptRatio(child, ratio, c));
}

/// How much `applyBoxFit` scales a child of size `child` to fit a box of size `box`, across and down.
Offset _fitScale(BoxFit fit, Size child, Size box) {
  final across = box.width / child.width;
  final down = box.height / child.height;
  final least = across < down ? across : down;
  final most = across > down ? across : down;
  return switch (fit) {
    BoxFit.fill => Offset(dx: across, dy: down),
    BoxFit.contain => Offset(dx: least, dy: least),
    BoxFit.cover => Offset(dx: most, dy: most),
    BoxFit.fitWidth => Offset(dx: across, dy: across),
    BoxFit.fitHeight => Offset(dx: down, dy: down),
    BoxFit.none => const Offset(dx: 1.0, dy: 1.0),
    BoxFit.scaleDown => least < 1.0 ? Offset(dx: least, dy: least) : const Offset(dx: 1.0, dy: 1.0),
  };
}

/// A fitted box: its child at its own size, drawn scaled by `fit` and placed by `alignment`.
RenderNode _layoutFitted(Widget w, BoxFit fit, Alignment alignment, RenderNode child, BoxConstraints constraints) {
  final size = _fittedSize(fit, child.size, constraints);
  if (child.size.width <= 0.0 || child.size.height <= 0.0) {
    return RenderNode(widget: w, kind: 'FittedBox', size: size, children: [child]);
  }
  final scale = _fitScale(fit, child.size, size);
  final dx = (size.width - child.size.width * scale.dx) * (alignment.x + 1.0) * 0.5;
  final dy = (size.height - child.size.height * scale.dy) * (alignment.y + 1.0) * 0.5;
  return RenderNode(widget: w, kind: 'FittedBox', size: size, layer: _NodeTransform(scale.dx, scale.dy, dx, dy, 0.0, const Alignment(-1.0, -1.0)), children: [child]);
}

/// A child at the size it wants, placed by `alignment` in a box as near that size as the constraints allow.
RenderNode _layoutUnconstrained(Widget w, Alignment alignment, RenderNode child, BoxConstraints constraints) {
  final size = constrainSize(constraints, child.size);
  final dx = (size.width - child.size.width) * (alignment.x + 1.0) * 0.5;
  final dy = (size.height - child.size.height) * (alignment.y + 1.0) * 0.5;
  return RenderNode(widget: w, kind: 'UnconstrainedBox', size: size, children: [_shiftNode(child, Offset(dx: dx, dy: dy))]);
}

/// How a grid is cut up: tiles across, the spacing down and across it, and each tile's ratio of width to height.
class _GridProps {
  final int count;
  final double down;
  final double across;
  final double ratio;
  final bool shrink;
  const _GridProps(this.count, this.down, this.across, this.ratio, this.shrink);
}

/// The tiles placed so far, and the column and row of the next.
class _GridPlaced {
  final List<RenderNode> nodes;
  final int column;
  final int row;
  const _GridPlaced(this.nodes, this.column, this.row);
}

/// A grid's viewport, as large as it is allowed to be, with its tiles in rows of `count`, each the same size, as
/// `SliverGridDelegateWithFixedCrossAxisCount` cuts the width up.
RenderNode _layoutGrid(Widget w, List<Widget> tiles, _GridProps grid, BuildContext ctx, BoxConstraints box) {
  final count = grid.count < 1 ? 1 : grid.count;
  final width = box.maxWidth < _unbounded ? box.maxWidth : box.minWidth;
  final tileW = _max0(width - grid.across * toFloat(satSub(count, 1))) / toFloat(count);
  final tileH = tileW / grid.ratio;
  final placed = foldList(tiles, const _GridPlaced([], 0, 0), (_GridPlaced acc, Widget tile) {
    final at = Offset(dx: toFloat(acc.column) * (tileW + grid.across), dy: toFloat(acc.row) * (tileH + grid.down));
    final node = _shiftNode(layoutWidget(tile, ctx, BoxConstraints.tightFor(width: tileW, height: tileH)), at);
    final wraps = satAdd(acc.column, 1) >= count;
    return _GridPlaced(listAppend(acc.nodes, node), wraps ? 0 : satAdd(acc.column, 1), wraps ? satAdd(acc.row, 1) : acc.row);
  });
  final rows = placed.column > 0 ? satAdd(placed.row, 1) : placed.row;
  final tall = rows > 0 ? toFloat(rows) * tileH + toFloat(satSub(rows, 1)) * grid.down : 0.0;
  final size = constrainSize(box, Size(width: width, height: _viewportHeight(box, grid.shrink, tall)));
  return RenderNode(widget: w, kind: 'GridView', size: size, layer: const _NodeClipRect(), children: placed.nodes);
}

RenderNode _layoutAspectRatio(Widget w, Size size, Widget? child, BuildContext ctx) =>
    RenderNode(widget: w, kind: 'AspectRatio', size: size, children: [_layoutOptional(child, ctx, BoxConstraints.tightFor(width: size.width, height: size.height))]);

/// How a `Wrap` lays out: down or across, how its children and runs are spaced and aligned, and from which side.
class _WrapProps {
  final bool vertical;
  final WrapAlignment alignment;
  final double spacing;
  final WrapAlignment runAlignment;
  final double runSpacing;
  final WrapCrossAlignment cross;
  final bool rtl;
  const _WrapProps(this.vertical, this.alignment, this.spacing, this.runAlignment, this.runSpacing, this.cross, this.rtl);
}

/// One run of a wrap: its children, how long they are with the spacing between them, and how thick the thickest is.
class _WrapRun {
  final List<RenderNode> nodes;
  final double length;
  final double thick;
  const _WrapRun(this.nodes, this.length, this.thick);
}

/// Where the next run starts across the wrap, and the children placed so far.
class _WrapPlaced {
  final double across;
  final List<RenderNode> nodes;
  const _WrapPlaced(this.across, this.nodes);
}

double _alongOf(RenderNode node, bool vertical) => vertical ? node.size.height : node.size.width;

double _acrossOf(RenderNode node, bool vertical) => vertical ? node.size.width : node.size.height;

MainAxisAlignment _wrapSpread(WrapAlignment alignment) => switch (alignment) {
  WrapAlignment.start => MainAxisAlignment.start,
  WrapAlignment.end => MainAxisAlignment.end,
  WrapAlignment.center => MainAxisAlignment.center,
  WrapAlignment.spaceBetween => MainAxisAlignment.spaceBetween,
  WrapAlignment.spaceAround => MainAxisAlignment.spaceAround,
  WrapAlignment.spaceEvenly => MainAxisAlignment.spaceEvenly,
};

/// `node` put on the end of the last run when it fits within `limit` after the spacing, else in a run of its own.
List<_WrapRun> _wrapRunsWith(List<_WrapRun> runs, RenderNode node, _WrapProps wrap, double limit) {
  final length = _alongOf(node, wrap.vertical);
  final thick = _acrossOf(node, wrap.vertical);
  final before = satSub(listLength(runs), 1);
  return switch (listGet(runs, before)) {
    Error(message: _) => [_WrapRun([node], length, thick)],
    Success(value: final last) => last.length + wrap.spacing + length > limit
        ? listAppend(runs, _WrapRun([node], length, thick))
        : listAppend(listTake(runs, before), _WrapRun(listAppend(last.nodes, node), last.length + wrap.spacing + length, thick > last.thick ? thick : last.thick)),
  };
}

double _wrapCrossShift(WrapCrossAlignment cross, double free) => switch (cross) {
  WrapCrossAlignment.start => 0.0,
  WrapCrossAlignment.end => free,
  WrapCrossAlignment.center => free / 2.0,
};

/// The children of `run` placed along a wrap `length` long, the run starting `across` it.
List<RenderNode> _placeWrapRun(_WrapRun run, _WrapProps wrap, double length, double across) {
  final free = length > run.length ? length - run.length : 0.0;
  final spread = _wrapSpread(wrap.alignment);
  final gap = _spaceBetween(spread, free, toFloat(listLength(run.nodes)));
  return foldList(run.nodes, _WrapPlaced(_leadingSpace(spread, free, gap), <RenderNode>[]), (_WrapPlaced placed, RenderNode node) {
    final at = across + _wrapCrossShift(wrap.cross, run.thick - _acrossOf(node, wrap.vertical));
    final moved = _shiftNode(node, wrap.vertical ? Offset(dx: at, dy: placed.across) : Offset(dx: placed.across, dy: at));
    return _WrapPlaced(placed.across + _alongOf(node, wrap.vertical) + gap + wrap.spacing, listAppend(placed.nodes, moved));
  }).nodes;
}

/// Runs of children, as `RenderWrap` lays them out: each child at its own size, a new run when the next does not fit.
RenderNode _layoutWrap(Widget w, List<Widget> children, _WrapProps wrap, BuildContext ctx, BoxConstraints constraints) {
  final limit = wrap.vertical ? constraints.maxHeight : constraints.maxWidth;
  final room = wrap.vertical ? BoxConstraints(maxHeight: limit) : BoxConstraints(maxWidth: limit);
  final runs = foldList(children, <_WrapRun>[], (List<_WrapRun> acc, Widget child) => _wrapRunsWith(acc, layoutWidget(child, ctx, room), wrap, limit));
  final count = listLength(runs);
  final longest = foldList(runs, 0.0, (double most, _WrapRun run) => run.length > most ? run.length : most);
  final thick = foldList(runs, 0.0, (double sum, _WrapRun run) => sum + run.thick) + (count > 1 ? wrap.runSpacing * toFloat(satSub(count, 1)) : 0.0);
  final size = constrainSize(constraints, wrap.vertical ? Size(width: thick, height: longest) : Size(width: longest, height: thick));
  final across = wrap.vertical ? size.width : size.height;
  final free = across > thick ? across - thick : 0.0;
  final spread = _wrapSpread(wrap.runAlignment);
  final gap = _spaceBetween(spread, free, toFloat(count));
  final placed = foldList(runs, _WrapPlaced(_leadingSpace(spread, free, gap), <RenderNode>[]), (_WrapPlaced acc, _WrapRun run) =>
      _WrapPlaced(acc.across + run.thick + gap + wrap.runSpacing, listConcat(acc.nodes, _placeWrapRun(run, wrap, wrap.vertical ? size.height : size.width, acc.across)))).nodes;
  return RenderNode(widget: w, kind: 'Wrap', size: size, children: wrap.rtl ? _mirrored(placed, size.width) : placed);
}

RenderNode _wrapChild(Widget w, String kind, RenderNode child) {
  return RenderNode(widget: w, kind: kind, size: child.size, children: [child]);
}

RenderNode _wrapMaterial(Widget w, MaterialProps mp, BuildContext ctx, BoxConstraints constraints) {
  final inner = _layoutOptional(mp.child, ctx, constraints);
  return RenderNode(
    widget: w,
    kind: 'Material',
    size: inner.size,
    color: mp.color ?? ctx.theme.colorScheme.surface,
    elevation: mp.elevation,
    children: [inner],
  );
}

/// Resolves `ThemeData.colorSchemeSeed` through `ColorScheme.fromSeed` when given.
ThemeData _resolveTheme(ThemeData theme) => onSurfaceText(switch (theme.colorSchemeSeed) {
  Some(value: final seed) => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed.value),
    textTheme: theme.textTheme,
    useMaterial3: theme.useMaterial3,
    defaultFontSize: theme.defaultFontSize,
    iconTheme: theme.iconTheme,
  ),
  null => theme,
});

/// The context under a `MaterialApp` of `theme`: text that names no style is `bodyMedium`, as under `Material`, and text
/// runs left to right, as `Localizations` puts a `Directionality` of the locale's direction around the app.
BuildContext _materialContext(ThemeData theme, BuildContext ctx) {
  final resolved = _resolveTheme(theme);
  return themedContext(ctx, resolved, resolved.textTheme.bodyMedium, TextDirection.ltr);
}

/// Lay out any verbatim Flutter `Widget` under `ctx` and `constraints`.
RenderNode layoutWidget(Widget widget, BuildContext ctx, BoxConstraints constraints) {
  return switch (widget) {
    Stateless(typeName: final tn, build: final b) => _wrapChild(widget, tn, layoutWidget(b(ctx), ctx, constraints)),
    InheritedScope(typeName: final tn, data: _, child: final ch) => _wrapChild(widget, tn, layoutWidget(ch, scopedContext(ctx, widget), constraints)),
    Builder(builder: final b) => _wrapChild(widget, 'Builder', layoutWidget(b(ctx), ctx, constraints)),
    Text(data: final d, style: final s, textDirection: final td, overflow: final of, textAlign: final ta, softWrap: final sw, maxLines: final ml) =>
      _layoutText(widget, d, s, _TextProps(overflow: of, align: _physicalAlign(ta, td ?? ctx.textDirection), softWrap: sw, maxLines: ml), ctx, constraints),
    SelectableText(data: final d, style: final s) =>
      _layoutText(widget, d, s, _TextProps(overflow: null, align: _physicalAlign(null, ctx.textDirection), softWrap: null, maxLines: null), ctx, constraints),
    RichText(text: final ts, textAlign: final ta, textDirection: final td, softWrap: final sw, overflow: final of) =>
      _layoutRichText(widget, ts, _TextProps(overflow: of, align: _physicalAlign(ta, td ?? ctx.textDirection), softWrap: sw, maxLines: null), ctx, constraints),
    Icon(icon: final ic, size: final sz, color: final c) => _layoutIcon(widget, ic, sz, c, ctx, constraints),
    Image(asset: final path, width: final w, height: final h, opacity: final op, color: final c, colorBlendMode: final bm, fit: final f, repeat: final rep, alignment: final al) =>
      _layoutImage(widget, ImagePaint(path, c?.value ?? 0, _blendCode(bm ?? BlendMode.srcIn), _fitCode(f ?? BoxFit.scaleDown), _repeatCode(rep), al.x, al.y), w, h, op, constraints),
    Opacity(opacity: final op, child: final ch) =>
      _layoutLayer(widget, 'Opacity', _NodeOpacity(_clampRange(op, 0.0, 1.0)), ch, ctx, constraints),
    ClipRect(clipBehavior: final cb, child: final ch) =>
      cb == Clip.none ? _wrapChild(widget, 'ClipRect', _layoutOptional(ch, ctx, constraints))
          : _layoutLayer(widget, 'ClipRect', const _NodeClipRect(), ch, ctx, constraints),
    ClipRRect(borderRadius: final br, clipBehavior: final cb, child: final ch) =>
      cb == Clip.none ? _wrapChild(widget, 'ClipRRect', _layoutOptional(ch, ctx, constraints))
          : _layoutLayer(widget, 'ClipRRect', _NodeClipRRect(br), ch, ctx, constraints),
    ClipOval(clipBehavior: final cb, child: final ch) =>
      cb == Clip.none ? _wrapChild(widget, 'ClipOval', _layoutOptional(ch, ctx, constraints))
          : _layoutLayer(widget, 'ClipOval', const _NodeClipOval(), ch, ctx, constraints),
    Transform(scaleX: final sx, scaleY: final sy, offsetX: final tx, offsetY: final ty, angle: final a, alignment: final al, child: final ch) =>
      _layoutLayer(widget, 'Transform', _NodeTransform(sx, sy, tx, ty, a, al), ch, ctx, constraints),
    FractionallySizedBox(alignment: final al, widthFactor: final wf, heightFactor: final hf, child: final ch) =>
      _layoutFractionallySized(widget, al, wf, hf, ch, ctx, constraints),
    FadeTransition(opacity: final op, child: final ch) =>
      _layoutLayer(widget, 'FadeTransition', _NodeOpacity(_clampRange(op.value, 0.0, 1.0)), ch, ctx, constraints),
    Center(widthFactor: final wf, heightFactor: final hf, child: final ch) => _layoutAlign(widget, 'Center', Alignment.center, ch, ctx, _AlignBox(constraints, wf, hf)),
    Align(alignment: final a, widthFactor: final wf, heightFactor: final hf, child: final ch) => _layoutAlign(widget, 'Align', a, ch, ctx, _AlignBox(constraints, wf, hf)),
    Padding(padding: final p, child: final ch) => _layoutPadding(widget, p, ch, ctx, constraints),
    SizedBox(key: _, width: final w, height: final h, child: final ch) => _layoutSizedBox(widget, w, h, ch, ctx, constraints),
    Placeholder(color: final c, strokeWidth: _, fallbackWidth: final fw, fallbackHeight: final fh, child: _) =>
      _placeholderNode(widget, c, _limited(constraints, fw, fh)),
    LimitedBox(maxWidth: final mw, maxHeight: final mh, child: final ch) => _wrapChild(widget, 'LimitedBox', _layoutOptional(ch, ctx, _limited(constraints, mw, mh))),
    AspectRatio(aspectRatio: final ratio, child: final ch) => _layoutAspectRatio(widget, _aspectSize(ratio, constraints), ch, ctx),
    Theme(data: final data, child: final ch) => _wrapChild(widget, 'Theme', layoutWidget(ch, themedContext(ctx, _resolveTheme(data), null, null), constraints)),
    IconTheme(data: final data, child: final ch) => _wrapChild(widget, 'IconTheme', layoutWidget(ch, _iconContext(ctx, data), constraints)),
    InkWell(onTap: _, borderRadius: _, child: final ch) => _wrapChild(widget, 'InkWell', _layoutOptional(ch, ctx, constraints)),
    Tooltip(message: _, child: final ch) => _wrapChild(widget, 'Tooltip', _layoutOptional(ch, ctx, constraints)),
    LayoutBuilder(builder: final b) => _wrapChild(widget, 'LayoutBuilder', layoutWidget(b(ctx, constraints), ctx, constraints)),
    DefaultTextStyle(style: final st, child: final ch) => _wrapChild(widget, 'DefaultTextStyle', layoutWidget(ch, _withTextStyle(ctx, st), constraints)),
    AnimatedOpacity(opacity: final op, duration: _, child: final ch) =>
      _layoutLayer(widget, 'AnimatedOpacity', _NodeOpacity(_clampRange(op, 0.0, 1.0)), ch, ctx, constraints),
    FittedBox(fit: final fit, alignment: final al, child: final ch) => _layoutFitted(widget, fit, al, _layoutOptional(ch, ctx, const BoxConstraints()), constraints),
    UnconstrainedBox(alignment: final al, child: final ch) => _layoutUnconstrained(widget, al, _layoutOptional(ch, ctx, const BoxConstraints()), constraints),
    GridView(crossAxisCount: final n, mainAxisSpacing: final down, crossAxisSpacing: final across, childAspectRatio: final ratio, children: final tiles, shrinkWrap: final shrink) =>
      _layoutGrid(widget, tiles, _GridProps(n, down, across, ratio, shrink), ctx, constraints),
    IgnorePointer(ignoring: _, child: final ch) => _wrapChild(widget, 'IgnorePointer', _layoutOptional(ch, ctx, constraints)),
    AbsorbPointer(absorbing: _, child: final ch) => _wrapChild(widget, 'AbsorbPointer', _layoutOptional(ch, ctx, constraints)),
    Visibility(child: final ch, replacement: final other, visible: final shown) => _wrapChild(widget, 'Visibility', layoutWidget(shown ? ch : other, ctx, constraints)),
    Wrap(direction: final d, alignment: final a, spacing: final gap, runAlignment: final ra, runSpacing: final runGap, crossAxisAlignment: final ca, textDirection: final td, children: final items) =>
      _layoutWrap(widget, items, _WrapProps(d == Axis.vertical, a, gap, ra, runGap, ca, (td ?? ctx.textDirection) == TextDirection.rtl), ctx, constraints),
    ConstrainedBox(constraints: final c, child: final ch) => _wrapChild(widget, 'ConstrainedBox', _layoutOptional(ch, ctx, _enforced(c, constraints))),
    Expanded(flex: _, child: final ch) => _wrapChild(widget, 'Expanded', layoutWidget(ch, ctx, constraints)),
    Container(color: final c, padding: final p, margin: final m, width: final w, height: final h, decoration: final d, alignment: final a, constraints: final bounds, child: final ch) =>
      _withMargin(m, constraints, (BoxConstraints inside) => _layoutContainer(widget, 'Container', c, _paddedByBorder(p, d), d, a, _containerChild(ch, _tightened(bounds, w, h)), ctx, _ContainerBox(inside, _enforced(_tightened(bounds, w, h), inside)))),
    DecoratedBox(decoration: final d, child: final ch) => _layoutContainer(widget, _kindDecoratedBox, d.color, null, d, null, ch, ctx, _ContainerBox(constraints, constraints)),
    Directionality(textDirection: final direction, child: final ch) => _wrapChild(widget, 'Directionality', layoutWidget(ch, _withDirection(ctx, direction), constraints)),
    SafeArea(child: final ch) => _wrapChild(widget, 'SafeArea', layoutWidget(ch, ctx, constraints)),
    SingleChildScrollView(child: final ch, controller: final ctrl) => _layoutScroll(widget, ch, ctrl, ctx, constraints),
    Column(mainAxisAlignment: final ma, mainAxisSize: final ms, crossAxisAlignment: final ca, textDirection: final td, spacing: final sp, children: final cs) =>
      _layoutFlex(widget, 'Column', cs, FlexProps(vertical: true, mainAxisAlignment: ma, mainAxisSize: ms, crossAxisAlignment: ca, spacing: sp, textDirection: td), ctx, constraints),
    Row(mainAxisAlignment: final ma, mainAxisSize: final ms, crossAxisAlignment: final ca, textDirection: final td, spacing: final sp, children: final cs) =>
      _layoutFlex(widget, 'Row', cs, FlexProps(vertical: false, mainAxisAlignment: ma, mainAxisSize: ms, crossAxisAlignment: ca, spacing: sp, textDirection: td), ctx, constraints),
    Flex(direction: final dir, mainAxisAlignment: final ma, mainAxisSize: final ms, crossAxisAlignment: final ca, textDirection: final td, clipBehavior: _, spacing: final sp, children: final cs) =>
      _layoutFlex(widget, 'Flex', cs, FlexProps(vertical: dir == Axis.vertical, mainAxisAlignment: ma, mainAxisSize: ms, crossAxisAlignment: ca, spacing: sp, textDirection: td), ctx, constraints),
    Flexible(flex: _, fit: _, child: final ch) => _wrapChild(widget, 'Flexible', layoutWidget(ch, ctx, constraints)),
    Stack(alignment: final al, textDirection: _, fit: final sf, clipBehavior: _, children: final cs) =>
      _layoutStack(widget, al, sf, cs, ctx, constraints),
    Positioned(left: _, top: _, right: _, bottom: _, width: _, height: _, child: final ch) => _wrapChild(widget, 'Positioned', layoutWidget(ch, ctx, constraints)),
    ColoredBox(color: final c, child: final ch) => _layoutContainer(widget, 'ColoredBox', c.value, null, null, null, ch, ctx, _ContainerBox(constraints, constraints)),
    GestureDetector(onTap: _, child: final ch) => _wrapChild(widget, 'GestureDetector', _layoutOptional(ch, ctx, constraints)),
    ListView(children: final cs, shrinkWrap: final shrink, itemCount: final n, itemBuilder: final builder) => switch (builder) {
      Some(value: final build) => _layoutBuiltList(widget, build, n, shrink, ctx, constraints),
      null => _layoutListView(widget, cs, shrink, ctx, constraints),
    },
    Card(color: final c, shadowColor: final sc, surfaceTintColor: final st, elevation: final e, shape: final sh, margin: final m, clipBehavior: final cb, variant: final v, child: final ch) =>
      _layoutCard(widget, c, sc, st, e, sh, m, cb, v, ch, ctx, constraints),
    Divider(height: final h, thickness: final t, indent: final ind, endIndent: final end, color: final c, radius: final r) =>
      _layoutAxisDivider(widget, 'Divider', false, h, t, ind, end, c, r, ctx, constraints),
    VerticalDivider(width: final w, thickness: final t, indent: final ind, endIndent: final end, color: final c, radius: final r) =>
      _layoutAxisDivider(widget, 'VerticalDivider', true, w, t, ind, end, c, r, ctx, constraints),
    ElevatedButton(onPressed: final op, child: final ch) => _layoutButton(widget, 'ElevatedButton', _isPresent(op), ch, ctx, constraints),
    TextButton(onPressed: final op, child: final ch) => _layoutButton(widget, 'TextButton', _isPresent(op), ch, ctx, constraints),
    CupertinoButton(child: final ch, onPressed: final op) => _layoutButton(widget, 'CupertinoButton', _isPresent(op), ch, ctx, constraints),
    FilledButton(onPressed: final op, child: final ch, tonal: final t) => _layoutButton(widget, t ? 'FilledTonalButton' : 'FilledButton', _isPresent(op), ch, ctx, constraints),
    OutlinedButton(onPressed: final op, child: final ch) => _layoutButton(widget, 'OutlinedButton', _isPresent(op), ch, ctx, constraints),
    IconButton(icon: final ic, onPressed: final op, tooltip: _, iconSize: _) => _sizedNode(
      widget,
      'IconButton',
      48.0,
      48.0,
      constraints,
      enabled: _isPresent(op),
      children: [_alignInBox(layoutWidget(ic, ctx, BoxConstraints.loose(Size(width: 48.0, height: 48.0))), Alignment.center, const Size(48.0, 48.0))],
    ),
    FloatingActionButton(onPressed: final op, tooltip: _, child: final ch) => _layoutFab(widget, _isPresent(op), ch, ctx, constraints),
    Checkbox(value: final v, onChanged: final oc, activeColor: final ac) => _sizedNode(
      widget,
      'Checkbox',
      48.0,
      48.0,
      constraints,
      color: ac ?? ctx.theme.colorScheme.primary,
      enabled: _isPresent(oc),
      checked: v,
    ),
    Switch(value: final v, onChanged: final oc, activeColor: final ac) => _sizedNode(
      widget,
      'Switch',
      52.0,
      32.0,
      constraints,
      color: ac ?? ctx.theme.colorScheme.primary,
      enabled: _isPresent(oc),
      checked: v,
    ),
    Chip(label: final lbl, backgroundColor: final bg, onDeleted: final od) => _sizedNode(
      widget,
      'Chip',
      96.0,
      32.0,
      constraints,
      color: bg ?? ctx.theme.colorScheme.surfaceContainerHighest,
      enabled: _isPresent(od),
      children: [layoutWidget(lbl, ctx, BoxConstraints.loose(Size(width: 96.0, height: 32.0)))],
    ),
    ListTile(leading: final ld, title: final t, subtitle: final sub, trailing: final tr, selected: final sel, enabled: final en, dense: final dn, onTap: final ot) => _sizedNode(
      widget,
      'ListTile',
      constraints.maxWidth,
      _tileHeight(dn, sub),
      constraints,
      color: sel ? ctx.theme.colorScheme.primary : Colors.transparent,
      enabled: en && _isPresent(ot),
      checked: sel,
      children: _tileChildren(TileSlots(leading: ld, title: t, subtitle: sub, trailing: tr), _tileHeight(dn, sub), ctx, constraints.maxWidth),
    ),
    LinearProgressIndicator(value: final v, color: final c, backgroundColor: final bg, minHeight: final mh) =>
      _layoutLinearProgress(widget, v, c, bg, mh, ctx, constraints),
    CircularProgressIndicator(value: _, color: final c, backgroundColor: _) => _sizedNode(
      widget,
      'CircularProgressIndicator',
      36.0,
      36.0,
      constraints,
      color: c ?? ctx.theme.colorScheme.primary,
    ),
    TextField(controller: _, decoration: _, obscureText: _, onChanged: _) =>
      _sizedNode(widget, 'TextField', constraints.maxWidth, 56.0, constraints),
    Dialog(backgroundColor: _, elevation: _, shadowColor: _, surfaceTintColor: _, insetPadding: final pad, clipBehavior: _, shape: _, alignment: _, child: final ch) =>
      _layoutPadding(widget, pad ?? EdgeInsets.symmetric(horizontal: 40.0, vertical: 24.0), ch, ctx, constraints),
    SnackBar(content: final c, actionLabel: _, onAction: final oa) => _sizedNode(
      widget,
      'SnackBar',
      constraints.maxWidth,
      48.0,
      constraints,
      color: 0xFF323232,
      enabled: _isPresent(oa),
      children: [layoutWidget(c, ctx, BoxConstraints.loose(Size(width: constraints.maxWidth, height: 48.0)))],
    ),
    AlertDialog(title: final t, content: final c, actions: final acts) => _sizedNode(
      widget,
      'AlertDialog',
      280.0,
      180.0,
      constraints,
      color: ctx.theme.colorScheme.surface,
      children: listAppend(listAppend([_layoutOptional(t, ctx, constraints)], _layoutOptional(c, ctx, constraints)), _layoutFlex(widget, 'Row', acts, _packed(false), ctx, constraints)),
    ),
    BottomNavigationBar(items: final it, currentIndex: final ci, onTap: _, type: _, backgroundColor: final bg, selectedItemColor: final sc, unselectedItemColor: final uc) =>
      _layoutBottomNav(widget, it, ci, bg, sc, uc, ctx, constraints),
    Spacer(flex: _) => _sizedNode(widget, 'Spacer', 0.0, 0.0, constraints),
    Drawer(child: final ch) => RenderNode(
      widget: widget,
      kind: 'Drawer',
      size: constrainSize(constraints, Size(width: 304.0, height: constraints.maxHeight)),
      color: ctx.theme.colorScheme.surface,
      children: [_layoutOptional(ch, ctx, BoxConstraints.loose(Size(width: 304.0, height: constraints.maxHeight)))],
    ),
    NavigationRail(destinations: _, selectedIndex: _, onDestinationSelected: _, leading: _, trailing: _, extended: final ext) => RenderNode(
      widget: widget,
      kind: 'NavigationRail',
      size: constrainSize(constraints, Size(width: ext ? 256.0 : 72.0, height: constraints.maxHeight)),
      color: ctx.theme.colorScheme.surface,
    ),
    Tab(text: _, icon: final ic) => RenderNode(
      widget: widget,
      kind: 'Tab',
      size: constrainSize(constraints, Size(width: 96.0, height: 48.0)),
      children: [_layoutOptional(ic, ctx, BoxConstraints.loose(Size(width: 48.0, height: 48.0)))],
    ),
    TabBar(tabs: final ts, currentIndex: _, onTap: _, controller: _) => _layoutFlex(widget, 'TabBar', ts, _packed(false), ctx, constraints),
    AppBar(
      key: _,
      leading: final ld,
      automaticallyImplyLeading: _,
      title: final t,
      actions: final acts,
      flexibleSpace: _,
      bottom: _,
      elevation: _,
      shadowColor: _,
      shape: _,
      backgroundColor: final bg,
      iconTheme: _,
      actionsIconTheme: _,
      primary: _,
      centerTitle: _,
      excludeHeaderSemantics: _,
      titleSpacing: _,
      toolbarOpacity: _,
      bottomOpacity: _,
      toolbarHeight: _,
      leadingWidth: _,
      toolbarTextStyle: _,
      titleTextStyle: _,
      systemOverlayStyle: _,
    ) => RenderNode(
      widget: widget,
      kind: 'AppBar',
      size: constrainSize(constraints, Size(width: constraints.maxWidth, height: 56.0)),
      color: bg ?? (ctx.theme.useMaterial3 ? ctx.theme.colorScheme.surface : ctx.theme.colorScheme.primary),
      children: _appBarChildren(ld, t, acts, ctx, constraints.maxWidth),
    ),
    Scaffold(
      key: _,
      appBar: final ab,
      body: final b,
      floatingActionButton: final f,
      bottomNavigationBar: final bn,
      drawer: _,
      endDrawer: _,
      bottomSheet: _,
      backgroundColor: final sbg,
      resizeToAvoidBottomInset: _,
      primary: _,
      extendBody: _,
      extendBodyBehindAppBar: _,
      drawerScrimColor: _,
      drawerEdgeDragWidth: _,
      drawerEnableOpenDragGesture: _,
      endDrawerEnableOpenDragGesture: _,
      persistentFooterButtons: _,
      floatingActionButtonLocation: _,
      floatingActionButtonAnimator: _,
      drawerDragStartBehavior: _,
    ) =>
      _layoutScaffold(widget, ab, b, f, bn, sbg, ctx, constraints),
    HeroControllerScope(controller: _, child: final ch) => _wrapChild(widget, 'HeroControllerScope', layoutWidget(ch, ctx, constraints)),
    PopScope(canPop: _, child: final ch) => _wrapChild(widget, 'PopScope', layoutWidget(ch, ctx, constraints)),
    Semantics(container: _, explicitChildNodes: _, scopesRoute: _, link: _, child: final ch) => _layoutOptional(ch, ctx, constraints),
    TickerMode(enabled: _, child: final ch) => _wrapChild(widget, 'TickerMode', layoutWidget(ch, ctx, constraints)),
    Offstage(offstage: final off, child: final ch) => off ? _emptyNode(constraints) : _layoutOptional(ch, ctx, constraints),
    IndexedStack(index: final idx, children: final chs) => switch (idx) {
      Some(value: final i) => switch (listGet(chs, i)) {
        Success(value: final shown) => _layoutStack(widget, const Alignment(-1.0, -1.0), StackFit.loose, [shown], ctx, constraints),
        Error(message: _) => _emptyNode(constraints),
      },
      null => _emptyNode(constraints),
    },
    MaterialApp(title: _, theme: final th, home: final h, routerConfig: _, debugShowCheckedModeBanner: _) => RenderNode(
      widget: widget,
      kind: 'MaterialApp',
      size: Size(width: constraints.maxWidth, height: constraints.maxHeight),
      children: [_layoutOptional(h, _materialContext(th ?? ctx.theme, ctx), constraints)],
    ),
    _ => switch (unwrapMaterial(widget)) {
      Some(value: final mp) => _wrapMaterial(widget, mp, ctx, constraints),
      null => _emptyNode(constraints),
    },
  };
}

RenderNode _layoutLinearProgress(
  Widget widget,
  double? value,
  int? color,
  int? backgroundColor,
  double? minHeight,
  BuildContext ctx,
  BoxConstraints constraints,
) {
  final h = minHeight ?? 4.0;
  final w = constraints.maxWidth;
  final barColor = color ?? ctx.theme.colorScheme.primary;
  final bgColor = backgroundColor ?? ctx.theme.colorScheme.surfaceContainerHighest;
  final clamped = switch (value) {
    Some(value: final v) => v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v),
    null => 0.5,
  };
  final bar = RenderNode(
    widget: widget,
    kind: 'ProgressBar',
    size: Size(width: w * clamped, height: h),
    color: barColor,
  );
  return RenderNode(
    widget: widget,
    kind: 'LinearProgressIndicator',
    size: constrainSize(constraints, Size(width: w, height: h)),
    color: bgColor,
    children: [bar],
  );
}

/// Paint a `RenderNode` tree into a flat list of `DrawOp` canvas commands.
List<DrawOp> paintRenderTree(RenderNode root) => _paintNode(root, 0.0, 0.0, []);

List<DrawOp> _paintNode(RenderNode node, double ox, double oy, List<DrawOp> acc) {
  final x = ox + node.offset.dx;
  final y = oy + node.offset.dy;
  return switch (node.layer) {
    Some(value: final l) => _paintLayered(node, l, x, y, acc),
    null => _paintUnlayered(node, x, y, acc),
  };
}

List<DrawOp> _paintLayered(RenderNode node, NodeLayer layer, double x, double y, List<DrawOp> acc) {
  return switch (layer) {
    _NodeOpacity(opacity: final op) => op <= 0.0
        ? acc
        : (op >= 1.0 ? _paintUnlayered(node, x, y, acc) : _wrapLayer(node, CanvasLayer(3, op, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0), x, y, acc)),
    _NodeClipRect() => _wrapLayer(node, CanvasLayer(1, x, y, node.size.width, node.size.height, 0.0, 0.0, 0.0, 0.0, 0), x, y, acc),
    _NodeClipRRect(borderRadius: final br) => _wrapLayer(
      node,
      br.topLeft.x > 0.0 || br.topRight.x > 0.0 || br.bottomRight.x > 0.0 || br.bottomLeft.x > 0.0
          ? CanvasLayer(2, x, y, node.size.width, node.size.height, br.topLeft.x, br.topRight.x, br.bottomRight.x, br.bottomLeft.x, 0)
          : CanvasLayer(1, x, y, node.size.width, node.size.height, 0.0, 0.0, 0.0, 0.0, 0),
      x,
      y,
      acc,
    ),
    _NodeClipOval() => _wrapLayer(node, CanvasLayer(6, x, y, node.size.width, node.size.height, 0.0, 0.0, 0.0, 0.0, 0), x, y, acc),
    _NodeTransform(scaleX: final sx, scaleY: final sy, offsetX: final tx, offsetY: final ty, angle: final a, alignment: final al) =>
      _wrapLayer(node, _transformLayer(sx, sy, tx, ty, a, al, x, y, node.size), x, y, acc),
  };
}

CanvasLayer _transformLayer(
  double sx,
  double sy,
  double tx,
  double ty,
  double angle,
  Alignment alignment,
  double x,
  double y,
  Size size,
) {
  final px = x + size.width * (alignment.x + 1.0) * 0.5;
  final py = y + size.height * (alignment.y + 1.0) * 0.5;
  final c = angle == 0.0 ? 1.0 : cos(angle);
  final s = angle == 0.0 ? 0.0 : sin(angle);
  final m11 = sx * c;
  final m12 = sx * s;
  final m21 = -sy * s;
  final m22 = sy * c;
  return CanvasLayer(4, m11, m12, m21, m22, px + tx - (m11 * px + m21 * py), py + ty - (m12 * px + m22 * py), 0.0, 0.0, 0);
}

Offset _nowhere() => const Offset(dx: -1000000000.0, dy: -1000000000.0);

bool _covers(Size size, double x, double y, Offset p) =>
    p.dx >= x && p.dx <= x + size.width && p.dy >= y && p.dy <= y + size.height;

/// Where a pointer at `p` falls among the children of `node`, laid out at `(x, y)`: a clip keeps off what it hides, and
/// a transform is undone, as in Flutter's `RenderTransform.hitTestChildren`.
Offset childPointer(RenderNode node, double x, double y, Offset p) => _deaf(node.widget) ? _nowhere() : _layerPointer(node, x, y, p);

/// Whether `widget` keeps pointers from its child, as an ignoring `IgnorePointer` and an absorbing `AbsorbPointer` do.
bool _deaf(Widget widget) => switch (widget) {
  IgnorePointer(ignoring: final ignoring, child: _) => ignoring,
  AbsorbPointer(absorbing: final absorbing, child: _) => absorbing,
  _ => false,
};

Offset _layerPointer(RenderNode node, double x, double y, Offset p) => switch (node.layer) {
  Some(value: final layer) => switch (layer) {
    _NodeTransform(scaleX: final sx, scaleY: final sy, offsetX: final tx, offsetY: final ty, angle: final a, alignment: final al) =>
      _unmapped(_transformLayer(sx, sy, tx, ty, a, al, x, y, node.size), p),
    _NodeOpacity(opacity: _) => p,
    _NodeClipRect() => _covers(node.size, x, y, p) ? p : _nowhere(),
    _NodeClipRRect(borderRadius: final br) => _covers(node.size, x, y, p) && _insideCorner(node.size, br, p.dx - x, p.dy - y) ? p : _nowhere(),
    _NodeClipOval() => _insideOval(node.size, p.dx - x, p.dy - y) ? p : _nowhere(),
  },
  null => p,
};

/// Whether `(px, py)`, inside a box of `size`, is within the round of the corner it is nearest to.
bool _insideCorner(Size size, BorderRadius radii, double px, double py) {
  final left = px * 2.0 < size.width;
  final asked = py * 2.0 < size.height ? (left ? radii.topLeft : radii.topRight) : (left ? radii.bottomLeft : radii.bottomRight);
  final most = min(size.width, size.height) * 0.5;
  final r = asked.x < most ? asked.x : most;
  final dx = r - (left ? px : size.width - px);
  final dy = r - (py * 2.0 < size.height ? py : size.height - py);
  return dx <= 0.0 || dy <= 0.0 || dx * dx + dy * dy <= r * r;
}

bool _insideOval(Size size, double px, double py) {
  final rx = size.width * 0.5;
  final ry = size.height * 0.5;
  if (rx <= 0.0 || ry <= 0.0) return false;
  final dx = (px - rx) / rx;
  final dy = (py - ry) / ry;
  return dx * dx + dy * dy <= 1.0;
}

Offset _unmapped(CanvasLayer m, Offset p) {
  final det = m.a * m.d - m.b * m.c;
  if (det == 0.0) return _nowhere();
  final dx = p.dx - m.e;
  final dy = p.dy - m.f;
  return Offset(dx: (m.d * dx - m.c * dy) / det, dy: (m.a * dy - m.b * dx) / det);
}

List<DrawOp> _wrapLayer(RenderNode node, CanvasLayer push, double x, double y, List<DrawOp> acc) =>
    listAppend(_paintUnlayered(node, x, y, listAppend(acc, DrawLayer(push))), DrawLayer(_popLayer()));

List<DrawOp> _paintUnlayered(RenderNode node, double x, double y, List<DrawOp> acc) {
  final painted = switch (node.text) {
    // A node that carries text paints glyphs in its colour, never a box.
    Some(value: final run) => _paintText(node, run, x, y, acc),
    null => _paintSurface(node, x, y, acc),
  };
  final withKids = foldList(node.children, painted, (ops, child) => _paintNode(child, x, y, ops));
  return node.borderWidth > 0.0 && node.borderColor != Colors.transparent
      ? listAppend(withKids, DrawStrokeRect(x: x, y: y, width: node.size.width, height: node.size.height, radius: node.radius, strokeWidth: node.borderWidth, color: node.borderColor))
      : withKids;
}

List<DrawOp> _paintText(RenderNode node, TextRun run, double x, double y, List<DrawOp> acc) {
  final pushed = foldList(node.textShadows, acc, (ops, sh) => listAppend(
    ops,
    DrawLayer(CanvasLayer(5, sh.offset.dx, sh.offset.dy, sh.blurRadius, x, y, node.size.width, node.size.height, 0.0, sh.color.value)),
  ));
  final drawn = listAppend(pushed, DrawText(x: x, y: y, fontSize: node.fontSize, color: node.color, run: run));
  return foldList(node.textShadows, drawn, (ops, _) => listAppend(ops, DrawLayer(_popLayer())));
}

List<DrawOp> _paintSurface(RenderNode node, double x, double y, List<DrawOp> acc) {
  return switch (node.image) {
    Some(value: final img) => node.opacity > 0.0 && node.size.width > 0.0 && node.size.height > 0.0
        ? listAppend(acc, DrawImage(x: x, y: y, width: node.size.width, height: node.size.height, paint: img, opacity: node.opacity))
        : acc,
    null => _paintBox(node, x, y, acc),
  };
}

/// The box of a node: nothing when transparent, else its shadow when raised, then its rounded rectangle.
List<DrawOp> _paintBox(RenderNode node, double x, double y, List<DrawOp> acc) {
  final width = node.size.width;
  final height = node.size.height;
  final lifted = node.elevation > 0.0
      ? listAppend(acc, DrawShadow(x: x, y: y, width: width, height: height, radius: node.radius, elevation: node.elevation, color: Colors.black))
      : acc;
  final filled = node.color == Colors.transparent
      ? acc
      : listAppend(lifted, DrawRect(x: x, y: y, width: width, height: height, color: node.color, radius: node.radius));
  return switch (node.gradient) {
    Some(value: final g) => listAppend(filled, DrawGradient(x, y, width, height, node.radius, g)),
    null => filled,
  };
}

/// Hand each `DrawOp` to the host canvas's primitive builder in paint order
/// (the `dart:ui` `Canvas` sink). The last argument is the paint-order depth.
List<T> mapDrawOps<T>(
  List<DrawOp> ops,
  T Function(double, double, double, double, double, int, int) onRect,
  T Function(double, double, double, double, double, double, int, int) onStrokeRect,
  T Function(double, double, double, double, double, double, int, int) onShadow,
  T Function(double, double, double, int, int) onCircle,
  T Function(TextRun, double, double, double, int, int) onText,
  T Function(ImagePaint, double, double, double, double, double, int) onImage,
  T Function(LinearGradient, double, double, double, double, double, int) onGradient,
  T Function(CanvasLayer, int) onLayer,
) {
  return foldList(ops, <T>[], (shapes, op) {
    final depth = listLength(shapes);
    return listAppend(shapes, switch (op) {
      DrawRect(x: final x, y: final y, width: final w, height: final h, color: final c, radius: final r) =>
        onRect(x, y, w, h, r, c, depth),
      DrawStrokeRect(x: final x, y: final y, width: final w, height: final h, radius: final r, strokeWidth: final sw, color: final c) =>
        onStrokeRect(x, y, w, h, r, sw, c, depth),
      DrawShadow(x: final x, y: final y, width: final w, height: final h, radius: final r, elevation: final e, color: final c) =>
        onShadow(x, y, w, h, r, e, c, depth),
      DrawCircle(cx: final cx, cy: final cy, radius: final r, color: final c) =>
        onCircle(cx, cy, r, c, depth),
      DrawText(x: final x, y: final y, fontSize: final sz, color: final c, run: final run) =>
        onText(run, x, y, sz, c, depth),
      DrawImage(x: final x, y: final y, width: final w, height: final h, paint: final img, opacity: final op) =>
        onImage(img, x, y, w, h, op, depth),
      DrawGradient(x: final x, y: final y, width: final w, height: final h, radius: final r, gradient: final g) =>
        onGradient(g, x, y, w, h, r, depth),
      DrawLayer(layer: final l) => onLayer(l, depth),
    });
  });
}
