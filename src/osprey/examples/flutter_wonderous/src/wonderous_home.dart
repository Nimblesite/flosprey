// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousHome

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_art.dart';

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

String _wallFolder() => 'great_wall_of_china';
WonderIllustrationConfig _homeBg() => const WonderIllustrationConfig();
WonderIllustrationConfig _homeAtRest() => const WonderIllustrationConfig(zoom: 0.0);

/// `PyramidsGizaIllustration`.
WonderIllustrationBuilder pyramidsGizaIllustration(double anim, Size size) => WonderIllustrationBuilder([
    fadeColorTransition(anim, 0xFF444B9B),
    illustrationTexture('roller-2-white.gif', size, color: 0xFF797FD8, opacity: anim * .75, flipY: true, scale: 1.15),
    illustrationPiece(IllustrationPiece(fileName: 'moon', aspectRatio: 1.0, initialOffset: Offset(0.0, 50.0),
      heightFactor: .15, minHeight: 100.0, offset: Offset(120.0, size.height * -.35), zoomAmt: .05),
      'pyramids', _homeBg(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'pyramids', aspectRatio: 2.008287, heightFactor: .5,
      minHeight: 300.0, zoomAmt: -2.0, fractionalOffset: Offset(0.0, -.15)), 'pyramids', _homeAtRest(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'foreground-back', aspectRatio: 3.157778,
      alignment: Alignment.bottomCenter, initialOffset: Offset(20.0, 40.0), initialScale: .95, heightFactor: .55,
      fractionalOffset: Offset(.2, -.01), zoomAmt: .1, dynamicHzOffset: 150.0), 'pyramids', _homeAtRest(), anim, size),
    illustrationPiece(const IllustrationPiece(fileName: 'foreground-front', aspectRatio: 2.970455,
      alignment: Alignment.bottomCenter, initialScale: .9, initialOffset: Offset(-40.0, 60.0), heightFactor: .55,
      fractionalOffset: Offset(-.09, .02), zoomAmt: .25, dynamicHzOffset: -150.0), 'pyramids', _homeAtRest(), anim, size),
  ]);

/// `GreatWallIllustration`. `0xFF8EAE76` is `$styles.colors.shift(fgColor, .15)`.
WonderIllustrationBuilder greatWallIllustration(double anim, Size size) => WonderIllustrationBuilder([
    fadeColorTransition(anim, 0xFF8EAE76),
    illustrationTexture('roller-2-white.gif', size, color: 0xFF688750, opacity: anim, flipX: true, scale: 1.15),
    illustrationPiece(IllustrationPiece(fileName: 'sun', aspectRatio: 1.007143, initialOffset: Offset(0.0, 50.0),
      heightFactor: .25, minHeight: 120.0, offset: Offset(-65.0, size.height * -.3)),
      _wallFolder(), _homeBg(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'great-wall', aspectRatio: 1.076586, heightFactor: .65,
      minHeight: 250.0, zoomAmt: .05, fractionalOffset: Offset(0.0, -.15)), _wallFolder(), _homeAtRest(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'foreground-left', aspectRatio: .785714,
      alignment: Alignment.bottomCenter, initialScale: .9, initialOffset: Offset(-40.0, 60.0), heightFactor: .85,
      fractionalOffset: Offset(-.4, .45), zoomAmt: .25, dynamicHzOffset: -150.0), _wallFolder(), _homeAtRest(),
      anim, size),
    illustrationPiece(const IllustrationPiece(fileName: 'foreground-right', aspectRatio: .812567,
      alignment: Alignment.bottomCenter, initialOffset: Offset(20.0, 40.0), initialScale: .95, heightFactor: 1.0,
      fractionalOffset: Offset(.4, .3), zoomAmt: .1, dynamicHzOffset: 150.0), _wallFolder(), _homeAtRest(),
      anim, size),
  ]);

/// `ColosseumIllustration`. `0xFF2EB0A7` is `$styles.colors.shift(bgColor, .15)`.
WonderIllustrationBuilder colosseumIllustration(double anim, Size size) => WonderIllustrationBuilder([
    fadeColorTransition(anim, 0xFF2EB0A7),
    illustrationTexture('roller-1-white.gif', size, color: 0xFFFFFFFF, opacity: anim * .75),
    illustrationPiece(IllustrationPiece(fileName: 'sun', aspectRatio: 1.005319, initialOffset: Offset(0.0, 50.0),
      heightFactor: .25, minHeight: 100.0, offset: Offset(80.0, size.height * -.28)), 'colosseum', _homeBg(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'colosseum', aspectRatio: 1.482234, heightFactor: .6,
      minHeight: 200.0, zoomAmt: .15, fractionalOffset: Offset(0.0, -.1)), 'colosseum', _homeAtRest(), anim, size),
  ], [
    illustrationPiece(const IllustrationPiece(fileName: 'foreground-left', aspectRatio: .517544,
      alignment: Alignment.bottomCenter, initialScale: .9, initialOffset: Offset(-40.0, 60.0), heightFactor: .65,
      fractionalOffset: Offset(-.5, .1), zoomAmt: .05, dynamicHzOffset: -150.0), 'colosseum', _homeAtRest(), anim, size),
    illustrationPiece(const IllustrationPiece(fileName: 'foreground-right', aspectRatio: .561044,
      alignment: Alignment.bottomCenter, initialOffset: Offset(20.0, 40.0), initialScale: .95, heightFactor: .75,
      fractionalOffset: Offset(.5, .25), zoomAmt: .05, dynamicHzOffset: 150.0), 'colosseum', _homeAtRest(), anim, size),
  ]);

/// The wonder's illustration by the port's wonder id.
WonderIllustrationBuilder wonderIllustration(int id, double anim, Size size) => switch (id) {
  1 => greatWallIllustration(anim, size),
  3 => colosseumIllustration(anim, size),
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

/// A run of `WonderTitleText`: "of" and "the" are set small.
class TitleRun {
  final String text;
  final bool small;
  const TitleRun(this.text, {this.small = false});
}

List<List<TitleRun>> _titleOf(int id) => switch (id) {
  1 => const [[TitleRun('the', small: true)], [TitleRun('Great Wall')]],
  3 => const [[TitleRun('Colosseum')]],
  _ => const [[TitleRun('Pyramids')], [TitleRun('of ', small: true), TitleRun('Giza')]],
};

double _titleSize(int id) => id == 3 ? 56.0 : 64.0;

/// `$styles.text.wonderTitle` with `$styles.shadows.textSoft`.
TextStyle _titleStyle(double size) => TextStyle(fontFamily: 'Yeseva', fontSize: size, height: .875,
  color: AppColors.offWhite, shadows: [Shadow(color: Color(0x40000000), offset: Offset(0.0, 2.0), blurRadius: 4.0)]);

double _runSize(int id, TitleRun r) => r.small ? 20.0 : _titleSize(id);

Widget _titleLine(int id, List<TitleRun> runs) => Row(mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.end, children: mapList(runs, (r) => Text(r.text, style: _titleStyle(_runSize(id, r)))));

double _lineHeight(int id, List<TitleRun> runs) => foldList(runs, 0.0, (tallest, r) => _larger(tallest, _runSize(id, r) * .875));

/// `WonderTitleText`, its column ending 152 above the bottom of the view.
Widget wonderTitleText(int id, Size size) {
  final lines = _titleOf(id);
  final tall = foldList(lines, 0.0, (sum, line) => sum + _lineHeight(id, line));
  return placed(0.0, size.height - 152.0 - tall, size.width, tall,
    Column(mainAxisSize: MainAxisSize.min, children: mapList(lines, (line) => _titleLine(id, line))));
}

/// Where a control sits: the app lays its tap targets over what this module draws.
class Box {
  final double x;
  final double y;
  final double w;
  final double h;
  const Box(this.x, this.y, this.w, this.h);
}

/// Dot `i` of `AppPageIndicator`'s `ExpandingDotsEffect` when `current` is shown, in upstream order.
Box dotBox(int i, int current, double w, double h) =>
    Box((w - 128.0) * .5 + toFloat(i) * 16.0 + (i > current ? 8.0 : 0.0), h - 117.0, i == current ? 16.0 : 8.0, 8.0);

Box arrowBox(double w, double h) => Box(w * .5 - 25.0, h - 104.0, 50.0, 80.0);

const Box menuBox = Box(16.0, 67.0, 48.0, 48.0);

/// `AppPageIndicator`: eight white 8-px dots 8 apart, the current one twice as wide.
List<Widget> appPageIndicator(int current, Size size) => [for (final i in [0, 1, 2, 3, 4, 5, 6, 7])
  _dot(dotBox(i, current, size.width, size.height))];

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

/// `_HomeScreenState.build` for the wonder `id`, `elapsed` ms after it came on screen; the stack fades in over 300 ms.
Widget homeScreen(int id, int bgColor, double w, double h, double elapsed) {
  final size = Size(w, h);
  final anim = _smaller(elapsed / 450.0, 1.0);
  final bg = wonderIllustration(id, anim, size);
  return Stack(fit: StackFit.expand, children: [
    Container(color: AppColors.black),
    Opacity(opacity: _smaller(elapsed / 300.0, 1.0), child: Stack(fit: StackFit.expand, children: [
      ...bg.bg, animatedClouds(id, elapsed, size), ...bg.mg, buildSwipeableBgGradient(bgColor, .6625, size), ...bg.fg,
      buildSwipeableBgGradient(bgColor, .75, size), wonderTitleText(id, size), ...appPageIndicator(upstreamIndex(id), size),
      animatedArrowButton(elapsed, size), menuButton()])),
  ]);
}

/// The wonders whose `*_illustration.dart` is ported: the Pyramids, the Great Wall and the Colosseum.
bool hasHomeScreen(int id) => id == 0 || id == 1 || id == 3;
