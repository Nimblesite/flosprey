// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousHome

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_art.dart';
import "wonderous_data.dart";

/// [FLUTTER-APP-WONDEROUS] The home screen of upstream Wonderous (gskinner 90f5dc3): `wonders_home_screen.dart`,
/// `illustration_piece.dart`, `paint_textures.dart`, `animated_clouds.dart` and each wonder's `*_illustration.dart`,
/// under upstream's names. Each piece is placed by `_IllustrationPieceState.build`'s own maths.

/// `Curves.easeOut`, Flutter's `Cubic(0.0, 0.0, 0.58, 1.0)`, solved by its own bisection.
double _bezier(double a, double b, double m) => 3.0 * a * (1.0 - m) * (1.0 - m) * m + 3.0 * b * (1.0 - m) * m * m + m * m * m;

double _bisect(double t, double start, double end) {
  final mid = (start + end) * .5;
  final estimate = _bezier(0.0, .58, mid);
  final gap = t - estimate;
  if (gap < .001 && gap > -.001) return _bezier(0.0, 1.0, mid);
  return estimate < t ? _bisect(t, mid, end) : _bisect(t, start, mid);
}

double curvesEaseOut(double t) => t <= 0.0 ? 0.0 : (t >= 1.0 ? 1.0 : _bisect(t, 0.0, 1.0));

double _larger(double a, double b) => a > b ? a : b;
double _smaller(double a, double b) => a < b ? a : b;

/// `WonderIllustrationConfig`: the home screen's backgrounds zoom by 1, its midground and plants by the swipe.
class WonderIllustrationConfig {
  final double zoom;
  const WonderIllustrationConfig({this.zoom = 1.0});
}

/// `IllustrationPiece`. `aspectRatio` is the asset's width over its height, which upstream decodes when it loads.
class IllustrationPiece {
  final String fileName;
  final double aspectRatio;
  final double heightFactor;
  final Alignment alignment;
  final double minHeight;
  final Offset offset;
  final Offset fractionalOffset;
  final double zoomAmt;
  final Offset initialOffset;
  final double initialScale;
  final double dynamicHzOffset;
  const IllustrationPiece({required this.fileName, required this.aspectRatio, required this.heightFactor,
    this.alignment = Alignment.center, this.minHeight = 0.0, this.offset = Offset.zero,
    this.fractionalOffset = Offset.zero, this.zoomAmt = 0.0, this.initialOffset = Offset.zero, this.initialScale = 1.0,
    this.dynamicHzOffset = 0.0});
}

/// `_IllustrationPieceState.build`: the `SizedBox` is aligned in the view, which clamps it; the image overflows it,
/// centred, then is translated and scaled about its centre.
Widget illustrationPiece(IllustrationPiece p, String assetPath, WonderIllustrationConfig config, double anim, Size size) {
  final curvedAnim = curvesEaseOut(anim);
  final height = _larger(p.minHeight, size.height * p.heightFactor);
  final width = height * p.aspectRatio;
  final dynamicOffsetAmt = _smaller(_larger((size.width - 400.0) / 1100.0, 0.0), 1.0);
  final dx = p.offset.dx + p.initialOffset.dx * (1.0 - curvedAnim) + dynamicOffsetAmt * p.dynamicHzOffset +
    p.fractionalOffset.dx * width;
  final dy = p.offset.dy + p.initialOffset.dy * (1.0 - curvedAnim) + p.fractionalOffset.dy * height;
  final scale = 1.0 + p.zoomAmt * config.zoom + (p.initialScale - 1.0) * (1.0 - curvedAnim);
  final boxW = _smaller(width, size.width);
  final boxH = _smaller(height, size.height);
  final cx = (size.width - boxW) * .5 * (1.0 + p.alignment.x) + boxW * .5 + dx;
  final cy = (size.height - boxH) * .5 * (1.0 + p.alignment.y) + boxH * .5 + dy;
  return bitmap('$assetPath/3.0x/${p.fileName}.png', cx - width * scale * .5, cy - height * scale * .5,
    width * scale, height * scale, anim);
}

/// `FadeColorTransition`.
Widget fadeColorTransition(double animation, int color) => Container(color: fadeInk(color, animation));

/// `IllustrationTexture`: a tinted, repeating roller texture, flipped and scaled about the view's centre.
Widget illustrationTexture(String path, Size size, {required int color, required double opacity, double scale = 1.0,
    bool flipX = false, bool flipY = false}) =>
  placed(0.0, 0.0, size.width, size.height, ClipRect(child: Transform.scale(
    scaleX: scale * (flipX ? -1.0 : 1.0), scaleY: scale * (flipY ? -1.0 : 1.0),
    child: Image.asset('assets/images/_common/texture/3.0x/$path', width: size.width, height: size.height,
      repeat: ImageRepeat.repeat, fit: BoxFit.contain, alignment: Alignment.topCenter, color: Color(color),
      opacity: Animation<double>(opacity)))));

/// A wonder's three layers, as `WonderIllustrationBuilder` gets them from `bgBuilder`, `mgBuilder` and `fgBuilder`.
class WonderIllustrationBuilder {
  final List<Widget> bg;
  final List<Widget> mg;
  final List<Widget> fg;
  const WonderIllustrationBuilder(this.bg, this.mg, this.fg);
}

const String rollerOne = "roller-1-white.gif";
const String rollerTwo = "roller-2-white.gif";
const String foregroundLeft = "foreground-left";
const String foregroundRight = "foreground-right";

String _wallFolder() => 'great_wall_of_china';
WonderIllustrationConfig _homeBg() => const WonderIllustrationConfig();
WonderIllustrationConfig _homeAtRest() => const WonderIllustrationConfig(zoom: 0.0);

/// The back/right layers rise from the right. Left/front layers enter from the opposite side.
IllustrationPiece _plant(String name, double aspect, double height, Offset offset, double zoom, bool fromRight) =>
    IllustrationPiece(fileName: name, aspectRatio: aspect, alignment: Alignment.bottomCenter,
      heightFactor: height, fractionalOffset: offset, zoomAmt: zoom,
      initialOffset: fromRight ? const Offset(20.0, 40.0) : const Offset(-40.0, 60.0),
      initialScale: fromRight ? .95 : .9, dynamicHzOffset: fromRight ? 150.0 : -150.0);

/// `PyramidsGizaIllustration`.
WonderIllustrationBuilder pyramidsGizaIllustration(double anim, Size size) => WonderIllustrationBuilder([
    fadeColorTransition(anim, 0xFF444B9B),
    illustrationTexture(rollerTwo, size, color: 0xFF797FD8, opacity: anim * .75, flipY: true, scale: 1.15),
    illustrationPiece(IllustrationPiece(fileName: 'moon', aspectRatio: 1.0, initialOffset: Offset(0.0, 50.0),
      heightFactor: .15, minHeight: 100.0, offset: Offset(120.0, size.height * -.35), zoomAmt: .05),
      'pyramids', _homeBg(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'pyramids', aspectRatio: 2.008287, heightFactor: .5,
      minHeight: 300.0, zoomAmt: -2.0, fractionalOffset: Offset(0.0, -.15)), 'pyramids', _homeAtRest(), anim, size),
  ], [
    illustrationPiece(_plant('foreground-back', 3.157778, .55, const Offset(.2, -.01), .1, true), 'pyramids', _homeAtRest(), anim, size),
    illustrationPiece(_plant('foreground-front', 2.970455, .55, const Offset(-.09, .02), .25, false), 'pyramids', _homeAtRest(), anim, size),
  ]);

/// `GreatWallIllustration`. `0xFF8EAE76` is `$styles.colors.shift(fgColor, .15)`.
WonderIllustrationBuilder greatWallIllustration(double anim, Size size) => WonderIllustrationBuilder([
    fadeColorTransition(anim, 0xFF8EAE76),
    illustrationTexture(rollerTwo, size, color: 0xFF688750, opacity: anim, flipX: true, scale: 1.15),
    _celestial('sun', 1.007143, .25, 120.0, Offset(-65.0, size.height * -.3), _wallFolder(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'great-wall', aspectRatio: 1.076586, heightFactor: .65,
      minHeight: 250.0, zoomAmt: .05, fractionalOffset: Offset(0.0, -.15)), _wallFolder(), _homeAtRest(), anim, size),
  ], [
    illustrationPiece(_plant(foregroundLeft, .785714, .85, const Offset(-.4, .45), .25, false), _wallFolder(), _homeAtRest(), anim, size),
    illustrationPiece(_plant(foregroundRight, .812567, 1.0, const Offset(.4, .3), .1, true), _wallFolder(), _homeAtRest(), anim, size),
  ]);

/// `ColosseumIllustration`. `0xFF2EB0A7` is `$styles.colors.shift(bgColor, .15)`.
WonderIllustrationBuilder colosseumIllustration(double anim, Size size) => WonderIllustrationBuilder([
    fadeColorTransition(anim, 0xFF2EB0A7),
    illustrationTexture(rollerOne, size, color: 0xFFFFFFFF, opacity: anim * .75),
    _celestial('sun', 1.005319, .25, 100.0, Offset(80.0, size.height * -.28), 'colosseum', anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'colosseum', aspectRatio: 1.482234, heightFactor: .6,
      minHeight: 200.0, zoomAmt: .15, fractionalOffset: Offset(0.0, -.1)), 'colosseum', _homeAtRest(), anim, size),
  ], [
    illustrationPiece(_plant(foregroundLeft, .517544, .65, const Offset(-.5, .1), .05, false), 'colosseum', _homeAtRest(), anim, size),
    illustrationPiece(_plant(foregroundRight, .561044, .75, const Offset(.5, .25), .05, true), 'colosseum', _homeAtRest(), anim, size),
  ]);

String _petra() => 'petra';
String _chichen() => 'chichen_itza';
String _machu() => 'machu_picchu';
String _taj() => 'taj_mahal';
String _rio() => 'christ_the_redeemer';

Widget _scenery(IllustrationPiece piece, String folder, double anim, Size size) =>
    illustrationPiece(piece, folder, _homeAtRest(), anim, size);

Widget _celestial(String name, double aspect, double factor, double minimum, Offset offset,
    String folder, double anim, Size size) => illustrationPiece(IllustrationPiece(fileName: name, aspectRatio: aspect,
  initialOffset: const Offset(0.0, 50.0), heightFactor: factor, minHeight: minimum, offset: offset),
  folder, _homeBg(), anim, size);

Widget _highSun(double aspect, double factor, double minimum, Offset fractional, String folder, double anim, Size size) =>
  _scenery(IllustrationPiece(fileName: 'sun', aspectRatio: aspect, heightFactor: factor,
    minHeight: minimum, fractionalOffset: fractional, initialOffset: const Offset(0.0, 50.0)), folder, anim, size);

WonderIllustrationBuilder petraIllustration(double anim, Size size) => WonderIllustrationBuilder([
  fadeColorTransition(anim, 0xFF1B1A65),
  illustrationTexture(rollerOne, size, color: 0xFF444B9B, opacity: anim, flipX: true, scale: 1.15),
  _scenery(const IllustrationPiece(fileName: 'moon', aspectRatio: 336.0 / 333.0,
    initialOffset: Offset(0.0, -150.0), heightFactor: .15, minHeight: 50.0,
    alignment: Alignment.topCenter, fractionalOffset: Offset(-.7, 0.0)), _petra(), anim, size),
], [
  Transform.translate(offset: Offset(0.0, size.height * .1),
    child: _scenery(const IllustrationPiece(fileName: 'petra', aspectRatio: 2304.0 / 1614.0,
      heightFactor: .52, minHeight: 500.0, zoomAmt: -1.0), _petra(), anim, size)),
], [
  _scenery(const IllustrationPiece(fileName: foregroundLeft, aspectRatio: 1494.0 / 2448.0, heightFactor: 1.0,
    alignment: Alignment.bottomCenter, initialOffset: Offset(-80.0, 0.0), fractionalOffset: Offset(-.6, 0.0),
    zoomAmt: .03, dynamicHzOffset: -130.0), _petra(), anim, size),
  _scenery(const IllustrationPiece(fileName: foregroundRight, aspectRatio: 1598.0 / 2448.0, heightFactor: 1.0,
    alignment: Alignment.bottomCenter, initialOffset: Offset(80.0, 0.0), fractionalOffset: Offset(.55, 0.0),
    zoomAmt: .12, dynamicHzOffset: 130.0), _petra(), anim, size),
]);

WonderIllustrationBuilder chichenIllustration(double anim, Size size) => WonderIllustrationBuilder([
  fadeColorTransition(anim, 0xFFE2CFBB),
  illustrationTexture(rollerTwo, size, color: 0xFFDC762A, opacity: anim * .5, flipY: true, scale: 1.15),
  _highSun(435.0 / 753.0, .4, 200.0, const Offset(.55, -.35), _chichen(), anim, size),
], [
  _scenery(const IllustrationPiece(fileName: 'chichen', aspectRatio: 3351.0 / 885.0, heightFactor: .4,
    minHeight: 180.0, offset: Offset(0.0, -30.0), zoomAmt: -.1), _chichen(), anim, size),
], [
  _scenery(_plant(foregroundRight, 855.0 / 813.0, .4, const Offset(.5, -.1), .1, true), _chichen(), anim, size),
  _scenery(_plant(foregroundLeft, 1326.0 / 1263.0, .65, const Offset(-.4, .2), .25, false), _chichen(), anim, size),
  _scenery(const IllustrationPiece(fileName: 'top-left', aspectRatio: 1155.0 / 1230.0, heightFactor: .65,
    alignment: Alignment.topLeft, initialScale: .9, initialOffset: Offset(-40.0, 60.0),
    fractionalOffset: Offset(-.4, -.4), dynamicHzOffset: 100.0, zoomAmt: .05), _chichen(), anim, size),
  _scenery(const IllustrationPiece(fileName: 'top-right', aspectRatio: 978.0 / 1221.0, heightFactor: .65,
    alignment: Alignment.topRight, initialScale: .95, initialOffset: Offset(20.0, 40.0),
    fractionalOffset: Offset(.35, -.4), dynamicHzOffset: -100.0, zoomAmt: .05), _chichen(), anim, size),
]);

WonderIllustrationBuilder machuIllustration(double anim, Size size) => WonderIllustrationBuilder([
  fadeColorTransition(anim, 0xFFC1D9D1),
  illustrationTexture(rollerOne, size, color: 0xFF1E736D, opacity: anim * .5),
  _celestial('sun', 375.0 / 378.0, .15, 100.0, Offset(150.0, size.height * -.35), _machu(), anim, size),
], [
  _scenery(const IllustrationPiece(fileName: 'machu-picchu', aspectRatio: 2736.0 / 1470.0, heightFactor: .65,
    minHeight: 230.0, fractionalOffset: Offset(-.05, -.12), zoomAmt: -1.0), _machu(), anim, size),
], [
  _scenery(const IllustrationPiece(fileName: 'foreground-back', aspectRatio: 4006.0 / 1152.0, heightFactor: .6,
    alignment: Alignment.bottomCenter, initialScale: .9, initialOffset: Offset(0.0, 60.0),
    fractionalOffset: Offset(0.0, .2), dynamicHzOffset: 150.0, zoomAmt: .05), _machu(), anim, size),
  _scenery(const IllustrationPiece(fileName: 'foreground-front', aspectRatio: 1857.0 / 1563.0, heightFactor: .6,
    alignment: Alignment.bottomCenter, initialScale: 1.2, initialOffset: Offset(20.0, 40.0),
    fractionalOffset: Offset(-.35, .4), dynamicHzOffset: -50.0, zoomAmt: .2), _machu(), anim, size),
]);

Widget _mango(bool right, double anim, Size size) {
  final scale = _larger(size.width - 400.0, 0.0) / 1000.0;
  return _scenery(IllustrationPiece(fileName: right ? foregroundRight : foregroundLeft,
    aspectRatio: right ? 1127.0 / 1509.0 : 1019.0 / 1555.0,
    alignment: right ? Alignment.bottomRight : Alignment.bottomLeft, zoomAmt: .25,
    heightFactor: right ? .5 + .4 * scale : .6 + .3 * scale, initialScale: right ? .85 : .9,
    initialOffset: right ? const Offset(20.0, 40.0) : const Offset(-40.0, 60.0),
    fractionalOffset: Offset(right ? .3 : -.3, 0.0)), _taj(), anim, size);
}

WonderIllustrationBuilder tajIllustration(double anim, Size size) => WonderIllustrationBuilder([
  fadeColorTransition(anim, 0xFF6B2325),
  illustrationTexture(rollerTwo, size, color: 0xFFD45D4C, opacity: anim * .7, flipY: true, scale: 1.15),
  _celestial('sun', 1.0, .3, 140.0, Offset(-150.0, size.height * -.34), _taj(), anim, size),
], [
  _scenery(IllustrationPiece(fileName: 'pool', aspectRatio: 3114.0 / 1320.0, heightFactor: .6, minHeight: 230.0,
    offset: Offset(0.0, size.height * .6), zoomAmt: .05), _taj(), anim, size),
  _scenery(const IllustrationPiece(fileName: 'taj-mahal', aspectRatio: 2190.0 / 1314.0, heightFactor: .6,
    minHeight: 230.0, fractionalOffset: Offset(0.0, -.15), zoomAmt: .05), _taj(), anim, size),
], [_mango(true, anim, size), _mango(false, anim, size)]);

WonderIllustrationBuilder redeemerIllustration(double anim, Size size) => WonderIllustrationBuilder([
  fadeColorTransition(anim, 0xFFED7967),
  illustrationTexture(rollerOne, size, color: 0xFFFAE5C8, opacity: anim * .8, scale: 1.15),
  _highSun(360.0 / 366.0, .25, 120.0, const Offset(.7, -1.35), _rio(), anim, size),
], [
  _scenery(const IllustrationPiece(fileName: 'redeemer', aspectRatio: 2307.0 / 2022.0, heightFactor: 1.0,
    alignment: Alignment.bottomCenter, fractionalOffset: Offset(0.0, .1), zoomAmt: .7), _rio(), anim, size),
], [
  _scenery(const IllustrationPiece(fileName: foregroundLeft, aspectRatio: 1725.0 / 1365.0, heightFactor: .65,
    alignment: Alignment.bottomCenter, initialScale: .95, initialOffset: Offset(-140.0, 60.0),
    fractionalOffset: Offset(-.25, .05), dynamicHzOffset: -100.0, zoomAmt: .15), _rio(), anim, size),
  _scenery(const IllustrationPiece(fileName: foregroundRight, aspectRatio: 1725.0 / 1290.0, heightFactor: .55,
    alignment: Alignment.bottomCenter, initialScale: .9, initialOffset: Offset(120.0, 40.0),
    fractionalOffset: Offset(.35, .2), dynamicHzOffset: 100.0, zoomAmt: .1), _rio(), anim, size),
]);

/// The wonder's illustration by the port's wonder id.
WonderIllustrationBuilder wonderIllustration(int id, double anim, Size size) => switch (id) {
  1 => greatWallIllustration(anim, size),
  2 => petraIllustration(anim, size),
  3 => colosseumIllustration(anim, size),
  4 => chichenIllustration(anim, size),
  5 => machuIllustration(anim, size),
  6 => tajIllustration(anim, size),
  7 => redeemerIllustration(anim, size),
  _ => pyramidsGizaIllustration(anim, size),
};

/// `_Cloud`.
class Cloud {
  final Offset pos;
  final double scale;
  final bool flipX;
  final bool flipY;
  const Cloud(this.pos, {this.scale = 1.0, this.flipX = false, this.flipY = false});
}

/// The first fifteen `nextDouble()`s of Dart's `Random(_getCloudSeed(type))`, which `_getClouds` draws five per cloud.
List<double> cloudDraws(int id) => switch (id) {
  1 => const [.024775, .739595, .968645, .270070, .118080, .560580, .060066, .207314, .875192, .288559, .316281,
    .294566, .454000, .881535, .433631],
  3 => const [.578501, .255634, .919967, .936095, .436434, .287353, .494494, .652911, .522021, .766177, .594458,
    .891487, .137559, .302110, .094896],
  _ => const [.775135, .478283, .369504, .009988, .601535, .487578, .066138, .759109, .110408, .720502, .568244,
    .204070, .915359, .056551, .152592],
};

double _draw(List<double> draws, int i) => switch (listGet(draws, i)) {
  Success(value: final d) => d,
  Error(message: _) => 0.0,
};

/// `_AnimatedCloudsState._getClouds`: `rnd.getDouble(min, max)` is `min + nextDouble() * (max - min)`.
Cloud _getCloud(List<double> d, int i, Size size) => Cloud(
  Offset(-200.0 + _draw(d, i * 5) * (size.width - 100.0 + 200.0), 50.0 + _draw(d, i * 5 + 1) * (size.height - 100.0)),
  scale: .7 + _draw(d, i * 5 + 2) * .3, flipX: _draw(d, i * 5 + 3) < .5, flipY: _draw(d, i * 5 + 4) < .5);

/// `cloud-white.png` is 556 by 110.
const _cloudAspect = 556.0 / 110.0;

/// `buildCloud` for a new cloud: it slides 1000 in from alternating sides and fades in, `.4` opaque at most.
Widget _buildCloud(Cloud c, int index, double value, double curvedValue) {
  final stOffset = index % 2 == 0 ? -1000.0 : 1000.0;
  final width = 500.0 * c.scale;
  return placed(c.pos.dx + stOffset * (1.0 - curvedValue), c.pos.dy, width, width / _cloudAspect, Opacity(
    opacity: value, child: Transform.scale(scaleX: c.scale * (c.flipX ? -1.0 : 1.0),
      scaleY: c.scale * (c.flipY ? -1.0 : 1.0), child: Image.asset('assets/images/_common/2.0x/cloud-white.png',
        width: width, height: width / _cloudAspect, fit: BoxFit.fitWidth, opacity: Animation<double>(.4)))));
}

/// `AnimatedClouds` in the top half of the view, 1500 ms after the wonder came on screen.
Widget animatedClouds(int id, double elapsed, Size size) {
  final value = _smaller(elapsed / 1500.0, 1.0);
  final curvedValue = curvesEaseOut(value);
  final area = Size(size.width, size.height * .5);
  final d = cloudDraws(id);
  return placed(0.0, 0.0, area.width, area.height, ClipRect(child: Stack(children: [
    for (final i in [0, 1, 2]) _buildCloud(_getCloud(d, i, area), i, value, curvedValue)])));
}

/// `buildSwipeableBgGradient`: the lower 60% of the view fading into the wonder's colour.
Widget buildSwipeableBgGradient(int bgColor, double alpha, Size size) => placed(0.0, size.height * .4, size.width,
  size.height * .6, DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter,
    end: Alignment.bottomCenter, colors: [Color(fadeInk(bgColor, 0.0)), Color(fadeInk(bgColor, alpha))]))));

/// `$styles.text.wonderTitle` with `$styles.shadows.textSoft`.
TextStyle _titleStyle(double size) => TextStyle(fontFamily: 'Yeseva', fontSize: size, height: .875,
  color: AppColors.offWhite, shadows: [Shadow(color: Color(0x40000000), offset: Offset(0.0, 2.0), blurRadius: 4.0)]);

/// `WonderTitleText`'s spans: a line break after the first word, "of" and "the" at 20.
List<TextSpan> _titleSpans(int id) {
  final small = TextStyle(fontFamily: 'Yeseva', fontSize: 20.0, height: .875, color: AppColors.offWhite);
  return switch (id) {
    1 => [TextSpan(text: 'the\n', style: small), TextSpan(text: 'Great '), TextSpan(text: 'Wall')],
    3 => [TextSpan(text: 'Colosseum')],
    2 => [TextSpan(text: "Petra")],
    4 => [TextSpan(text: "Chichen\n"), TextSpan(text: "Itza")],
    5 => [TextSpan(text: "Machu\n"), TextSpan(text: "Picchu")],
    6 => [TextSpan(text: "Taj\n"), TextSpan(text: "Mahal")],
    7 => [TextSpan(text: "Christ\n"), TextSpan(text: "the ", style: small), TextSpan(text: "Redeemer")],
    _ => [TextSpan(text: 'Pyramids\n'), TextSpan(text: 'of ', style: small), TextSpan(text: 'Giza')],
  };
}

/// `WonderTitleText` with shadows, a centred `RichText` ending 152 above the bottom of the view.
Widget wonderTitleText(int id, Size size) => placed(0.0, 0.0, size.width, size.height - 152.0, Align(
  alignment: Alignment.bottomCenter, child: RichText(textAlign: TextAlign.center,
    text: TextSpan(style: _titleStyle(id == 3 || id == 7 ? 56.0 : 64.0), children: _titleSpans(id)))));

/// Where a control sits: the app lays its tap targets over what this module draws.
class Box {
  final double x;
  final double y;
  final double w;
  final double h;
  const Box(this.x, this.y, this.w, this.h);
}

/// Dot `i` of `AppPageIndicator`. Upstream's `PageView` starts at page `8 * 100 + index`, and `ExpandingDotsEffect`
/// widens the dot at `page.floor()`, which is never 0 to 7, so every dot stays 8 px, the row centred as if one were 16.
Box dotBox(int i, double w, double h) => Box((w - 128.0) * .5 + toFloat(i) * 16.0, h - 117.0, 8.0, 8.0);

Box arrowBox(double w, double h) => Box(w * .5 - 25.0, h - 104.0, 50.0, 80.0);

const Box menuBox = Box(16.0, 67.0, 48.0, 48.0);

/// `AppPageIndicator`: eight white 8-px dots 8 apart.
List<Widget> appPageIndicator(Size size) => [for (final i in [0, 1, 2, 3, 4, 5, 6, 7])
  _dot(dotBox(i, size.width, size.height))];

Widget _dot(Box b) => placed(b.x, b.y, b.w, b.h,
  Container(decoration: BoxDecoration(color: 0xFFFFFFFF, borderRadius: BorderRadius.circular(4.0))));

/// `_AnimatedArrowButton`: over `times.med` (easeOut) the chevron fades out, then drops in from the top and fades back.
Widget animatedArrowButton(double elapsed, Size size) {
  final value = curvesEaseOut(_smaller(elapsed / 600.0, 1.0));
  final opacity = value < .5 ? 1.0 - value / .5 : (value - .5) / .5;
  final yOffset = value < .5 ? 1.0 : -1.0 + 2.0 * (value - .5) / .5;
  final b = arrowBox(size.width, size.height);
  final top = b.y + (b.h - 42.0) * .5 * (1.0 + (-1.0 + yOffset * 2.0));
  return placed(b.x + (b.w - 42.0) * .5, top, 42.0, 42.0, Opacity(opacity: opacity, child: Transform.rotate(
    angle: 1.5707963267948966, child: Icon(Icons.chevron_right, size: 42.0, color: 0xFFFFFFFF))));
}

/// `AppHeader`'s menu button: a 48-px `greyStrong` circle under the status bar holding the 28-px menu icon.
Widget menuButton() => placed(menuBox.x, menuBox.y, menuBox.w, menuBox.h, Container(alignment: Alignment.center,
  decoration: BoxDecoration(color: AppColors.greyStrong, borderRadius: BorderRadius.circular(24.0)),
  child: Image.asset('assets/images/_common/icons/3.0x/icon-menu.png', width: 28.0, height: 28.0,
    color: Color(AppColors.offWhite))));

/// Upstream's wonder order: Great Wall first, the Pyramids last; the port keeps the Pyramids first.
int upstreamIndex(int id) => id == 0 ? 7 : id - 1;

/// `_HomeScreenState.build` for the wonder `id`, `elapsed` ms after it came on screen. The stack's `fadeIn()` runs
/// 300 ms from `fade`, the ms since the frame after the screen first drew ([FLUTTER-APP-WONDEROUS]). Flutter fades
/// the composited stack (one saveLayer); FerroUI's `ferro_draw_push_opacity` fades each draw, so overlapping layers
/// show through. Over the opaque black backdrop a black scrim at `1 - opacity` gives the same pixels exactly.
Widget homeScreen(int id, int bgColor, double w, double h, double elapsed, double fade) {
  final size = Size(w, h);
  final anim = _smaller(elapsed / 450.0, 1.0);
  final bg = wonderIllustration(id, anim, size);
  return Stack(fit: StackFit.expand, children: [
    Container(color: AppColors.black),
    ...bg.bg, animatedClouds(id, elapsed, size), ...bg.mg, buildSwipeableBgGradient(bgColor, .6625, size), ...bg.fg,
    buildSwipeableBgGradient(bgColor, .75, size), wonderTitleText(id, size), ...appPageIndicator(size),
    animatedArrowButton(elapsed, size), menuButton(),
    Container(color: fadeInk(AppColors.black, 1.0 - _smaller(fade / 300.0, 1.0))),
  ]);
}

Widget _homeHitbox(Box box, int id, Widget Function(int, Widget) action) =>
  placed(box.x, box.y, box.w, box.h, action(id, Container(color: Colors.transparent)));

Widget interactiveWonderHome(WonderData wonder, WonderData previous, Size size, double elapsed, double fade,
    double page, double direction, Widget Function(int, Widget) action) => Stack(fit: StackFit.expand, children: [
  if (direction != 0.0 && elapsed < 600.0)
    placed(page - direction * size.width, 0.0, size.width, size.height,
      homeScreen(previous.id, previous.bgColor, size.width, size.height, 1500.0, 1500.0)),
  placed(page, 0.0, size.width, size.height, homeScreen(wonder.id, wonder.bgColor, size.width, size.height, elapsed, fade)),
  _homeHitbox(menuBox, -1, action),
  _homeHitbox(arrowBox(size.width, size.height), -2, action),
  for (final i in [0, 1, 2, 3, 4, 5, 6, 7]) _homeHitbox(dotBox(i, size.width, size.height), i, action),
]);
