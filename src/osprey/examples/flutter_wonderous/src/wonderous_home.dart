// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousHome

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_art.dart';

/// [FLUTTER-APP-WONDEROUS] The home screen of upstream Wonderous (gskinner 90f5dc3): `wonders_home_screen.dart`,
/// `illustration_piece.dart`, `animated_clouds.dart` and each wonder's `*_illustration.dart`, laid out with their own
/// maths on the view the port is given.

/// `Cubic(0.0, 0.0, 0.58, 1.0).transform`, Flutter's `Curves.easeOut`, by its own bisection.
double _bezier(double a, double b, double m) => 3.0 * a * (1.0 - m) * (1.0 - m) * m + 3.0 * b * (1.0 - m) * m * m + m * m * m;

double _bisect(double t, double start, double end) {
  final mid = (start + end) * .5;
  final estimate = _bezier(0.0, .58, mid);
  final gap = t - estimate;
  if (gap < .001 && gap > -.001) return _bezier(0.0, 1.0, mid);
  return estimate < t ? _bisect(t, mid, end) : _bisect(t, start, mid);
}

double easeOutCubic(double t) => t <= 0.0 ? 0.0 : (t >= 1.0 ? 1.0 : _bisect(t, 0.0, 1.0));

/// One `IllustrationPiece`: its image's aspect, alignment, sizes and offsets as upstream declares them. `oyH` is an
/// offset in view heights (`context.heightPx * oyH`); `box` is the bottom share of the view a `FractionallySizedBox`
/// gives the piece.
class Piece {
  final String file;
  final double aspect;
  final double ax;
  final double ay;
  final double heightFactor;
  final double minHeight;
  final double ox;
  final double oyH;
  final double fx;
  final double fy;
  final double ix;
  final double iy;
  final double initialScale;
  final double zoomAmt;
  final double dyn;
  final double box;
  const Piece(this.file, this.aspect, {this.ax = 0.0, this.ay = 0.0, required this.heightFactor, this.minHeight = 0.0,
    this.ox = 0.0, this.oyH = 0.0, this.fx = 0.0, this.fy = 0.0, this.ix = 0.0, this.iy = 0.0, this.initialScale = 1.0,
    this.zoomAmt = 0.0, this.dyn = 0.0, this.box = 1.0});
}

/// A wonder's home layers: its background colour, its sun or moon, its midground and its plants.
class Scene {
  final String folder;
  final int sky;
  final List<Piece> bg;
  final List<Piece> mg;
  final List<Piece> fg;
  final List<List<TitleRun>> title;
  final double titleSize;
  const Scene(this.folder, this.sky, this.bg, this.mg, this.fg, this.title, {this.titleSize = 64.0});
}

/// A run of `WonderTitleText`: "of" and "the" are set small.
class TitleRun {
  final String text;
  final bool small;
  const TitleRun(this.text, {this.small = false});
}

/// One of `AnimatedClouds`' three clouds once settled: its drawn rect and flips, from the seed upstream gives the wonder.
class Cloud {
  final double x;
  final double y;
  final double w;
  final double h;
  const Cloud(this.x, this.y, this.w, this.h);
}

double _larger(double a, double b) => a > b ? a : b;
double _smaller(double a, double b) => a < b ? a : b;

/// `IllustrationPiece.build`: aligned in its box, sized by height, translated, then scaled about its centre.
Widget piece(Piece p, String folder, double w, double h, double anim, double zoom) {
  final curved = easeOutCubic(anim);
  final boxH = h * p.box;
  final ph = _larger(p.minHeight, boxH * p.heightFactor);
  final pw = ph * p.aspect;
  final bw = _smaller(pw, w);
  final bh = _smaller(ph, boxH);
  final dynamicAmt = _smaller(_larger((w - 400.0) / 1100.0, 0.0), 1.0);
  final cx = (w - bw) * .5 * (1.0 + p.ax) + bw * .5 + p.ox + p.ix * (1.0 - curved) + dynamicAmt * p.dyn + p.fx * pw;
  final cy = h - boxH + (boxH - bh) * .5 * (1.0 + p.ay) + bh * .5 + p.oyH * h + p.iy * (1.0 - curved) + p.fy * ph;
  final s = 1.0 + p.zoomAmt * zoom + (p.initialScale - 1.0) * (1.0 - curved);
  return bitmap('$folder/3.0x/${p.file}.png', cx - pw * s * .5, cy - ph * s * .5, pw * s, ph * s, anim);
}

/// Each wonder's illustration (`*_illustration.dart`), by the port's wonder id.
Scene sceneOf(int id) => switch (id) {
  1 => const Scene('great_wall_of_china', 0xFF8EAE76, [
      Piece('sun', 1.007143, heightFactor: .25, minHeight: 120.0, ox: -65.0, oyH: -.3, iy: 50.0)],
    [Piece('great-wall', 1.076586, heightFactor: .65, minHeight: 250.0, zoomAmt: .05, fy: -.15)],
    [Piece('foreground-left', .785714, ay: 1.0, initialScale: .9, ix: -40.0, iy: 60.0, heightFactor: .85, fx: -.4,
        fy: .45, zoomAmt: .25, dyn: -150.0),
      Piece('foreground-right', .812567, ay: 1.0, ix: 20.0, iy: 40.0, initialScale: .95, heightFactor: 1.0, fx: .4,
        fy: .3, zoomAmt: .1, dyn: 150.0)],
    [[TitleRun('the', small: true)], [TitleRun('Great Wall')]]),
  3 => const Scene('colosseum', 0xFF2EB0A7, [
      Piece('sun', 1.005319, heightFactor: .25, minHeight: 100.0, ox: 80.0, oyH: -.28, iy: 50.0)],
    [Piece('colosseum', 1.482234, heightFactor: .6, minHeight: 200.0, zoomAmt: .15, fy: -.1)],
    [Piece('foreground-left', .517544, ay: 1.0, initialScale: .9, ix: -40.0, iy: 60.0, heightFactor: .65, fx: -.5,
        fy: .1, zoomAmt: .05, dyn: -150.0),
      Piece('foreground-right', .561044, ay: 1.0, ix: 20.0, iy: 40.0, initialScale: .95, heightFactor: .75, fx: .5,
        fy: .25, zoomAmt: .05, dyn: 150.0)],
    [[TitleRun('Colosseum')]], titleSize: 56.0),
  _ => const Scene('pyramids', 0xFF444B9B, [
      Piece('moon', 1.0, iy: 50.0, heightFactor: .15, minHeight: 100.0, ox: 120.0, oyH: -.35, zoomAmt: .05)],
    [Piece('pyramids', 2.008287, heightFactor: .5, minHeight: 300.0, zoomAmt: -2.0, fy: -.15)],
    [Piece('foreground-back', 3.157778, ay: 1.0, ix: 20.0, iy: 40.0, initialScale: .95, heightFactor: .55, fx: .2,
        fy: -.01, zoomAmt: .1, dyn: 150.0),
      Piece('foreground-front', 2.970455, ay: 1.0, initialScale: .9, ix: -40.0, iy: 60.0, heightFactor: .55,
        fx: -.09, fy: .02, zoomAmt: .25, dyn: -150.0)],
    [[TitleRun('Pyramids')], [TitleRun('of ', small: true), TitleRun('Giza')]]),
};

/// The settled clouds of a 393-wide view, where `_getClouds` seeds `rnd` with the wonder's number.
List<Cloud> cloudsOf(int id) => switch (id) {
  1 => const [Cloud(-185.46, 291.57, 490.64, 97.07), Cloud(121.68, 78.55, 290.47, 57.46), Cloud(-9.83, 152.80, 349.61, 69.17)],
  3 => const [Cloud(91.06, 134.50, 476.28, 94.22), Cloud(-35.01, 215.82, 401.29, 79.39), Cloud(141.02, 350.11, 274.73, 54.36)],
  _ => const [Cloud(220.48, 213.51, 328.74, 65.03), Cloud(57.14, 74.88, 430.34, 85.14), Cloud(86.33, 117.75, 474.93, 93.96)],
};

/// `AnimatedClouds`: each cloud slides 1000 in from alternating sides over 1500 ms, fading to `.4`.
List<Widget> clouds(int id, double elapsed) {
  final t = elapsed / 1500.0;
  final v = t > 1.0 ? 1.0 : t;
  final curved = easeOutCubic(v);
  final all = cloudsOf(id);
  return [for (final i in [0, 1, 2]) _cloud(all, i, v, curved)];
}

Widget _cloud(List<Cloud> all, int i, double v, double curved) {
  final c = switch (listGet(all, i)) {
    Success(value: final found) => found,
    Error(message: _) => const Cloud(0.0, 0.0, 0.0, 0.0),
  };
  final from = i == 1 ? 1000.0 : -1000.0;
  return bitmap('_common/2.0x/cloud-white.png', c.x + from * (1.0 - curved), c.y, c.w, c.h, .4 * v);
}

/// The swipeable gradient of `_buildFgAndGradients`: the lower 60% of the view fading into the wonder's colour.
Widget lowerGradient(int bg, double alpha, double w, double h) => placed(0.0, h * .4, w, h * .6, DecoratedBox(
  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(fadeInk(bg, 0.0)), Color(fadeInk(bg, alpha))]))));

TextStyle _titleStyle(double size) =>
    TextStyle(fontFamily: 'Yeseva', fontSize: size, height: .875, color: AppColors.offWhite);

Widget _titleLine(Scene s, List<TitleRun> runs) => Row(mainAxisAlignment: MainAxisAlignment.center,
  crossAxisAlignment: CrossAxisAlignment.end,
  children: [for (final r in runs) Text(r.text, style: _titleStyle(r.small ? 20.0 : s.titleSize))]);

double _lineHeight(Scene s, List<TitleRun> runs) =>
    foldList(runs, 0.0, (tallest, r) => _larger(tallest, (r.small ? 20.0 : s.titleSize) * .875));

/// `WonderTitleText`, its column translated 30 down, ending 152 above the bottom of the view.
Widget title(Scene s, double w, double h) {
  final tall = foldList(s.title, 0.0, (sum, line) => sum + _lineHeight(s, line));
  return placed(0.0, h - 152.0 - tall, w, tall,
    Column(mainAxisSize: MainAxisSize.min, children: [for (final line in s.title) _titleLine(s, line)]));
}

/// `AppPageIndicator`: `ExpandingDotsEffect` of eight 8-px dots 8 apart, the current one twice as wide.
List<Widget> dots(int current, double w, double h) => [for (final i in [0, 1, 2, 3, 4, 5, 6, 7]) _dot(dotBox(i, current, w, h))];

Widget _dot(Box b) => placed(b.x, b.y, b.w, b.h,
  Container(decoration: BoxDecoration(color: 0xFFFFFFFF, borderRadius: BorderRadius.circular(4.0))));

/// Where a control sits: the port lays its tap targets over what this module draws.
class Box {
  final double x;
  final double y;
  final double w;
  final double h;
  const Box(this.x, this.y, this.w, this.h);
}

/// Dot `i` when `current` is the wonder shown, in upstream order.
Box dotBox(int i, int current, double w, double h) =>
    Box((w - 128.0) * .5 + toFloat(i) * 16.0 + (i > current ? 8.0 : 0.0), h - 117.0, i == current ? 16.0 : 8.0, 8.0);

Box arrowBox(double w, double h) => Box(w * .5 - 25.0, h - 104.0, 50.0, 80.0);

const Box menuBox = Box(16.0, 67.0, 48.0, 48.0);

/// `_AnimatedArrowButton`: over 600 ms (easeOut) the chevron fades out, then drops in from above and fades back.
Widget arrow(double elapsed, double w, double h) {
  final v = easeOutCubic(_smaller(elapsed / 600.0, 1.0));
  final opacity = v < .5 ? 1.0 - v / .5 : (v - .5) / .5;
  final slide = v < .5 ? 1.0 : -1.0 + 2.0 * (v - .5) / .5;
  final top = h - 104.0 + 19.0 * (1.0 + (-1.0 + slide * 2.0));
  final b = arrowBox(w, h);
  return placed(b.x + 4.0, top, 42.0, 42.0, Icon(IconData('expand_more', 0xe246), size: 42.0, color: fadeInk(0xFFFFFFFF, opacity)));
}

/// `AppHeader`'s menu button: a 48-px `greyStrong` circle under the status bar holding the 28-px menu icon.
Widget menuButton() => placed(menuBox.x, menuBox.y, menuBox.w, menuBox.h, Container(alignment: Alignment.center,
    decoration: BoxDecoration(color: AppColors.greyStrong, borderRadius: BorderRadius.circular(24.0)),
    child: Image.asset('assets/images/_common/icons/3.0x/icon-menu.png', width: 28.0, height: 28.0)));

/// Upstream's wonder order: Great Wall first, the Pyramids last; the port keeps the Pyramids first.
int upstreamIndex(int id) => id == 0 ? 7 : id - 1;

/// `_HomeScreenState.build` for the wonder `id`, `elapsed` ms after it came on screen.
Widget homeScreen(int id, int bg, double w, double h, double elapsed) {
  final s = sceneOf(id);
  final anim = _smaller(elapsed / 450.0, 1.0);
  return Stack(fit: StackFit.expand, children: [
    Container(color: AppColors.black),
    Container(color: fadeInk(s.sky, anim)),
    for (final p in s.bg) piece(p, s.folder, w, h, anim, 1.0),
    ...clouds(id, elapsed),
    for (final p in s.mg) piece(p, s.folder, w, h, anim, 0.0),
    lowerGradient(bg, .6625, w, h),
    for (final p in s.fg) piece(p, s.folder, w, h, anim, 0.0),
    lowerGradient(bg, .75, w, h),
    title(s, w, h),
    ...dots(upstreamIndex(id), w, h),
    arrow(elapsed, w, h),
    menuButton(),
  ]);
}
