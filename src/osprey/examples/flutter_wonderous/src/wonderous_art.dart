// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousArt

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';

/// [FLUTTER-APP-WONDEROUS] gskinner's 2022 WonderIllustrationBuilder.
/// Keep the layers independent. The midground follows the page, the plants
/// respond to vertical pull and the clouds have their own 1500 ms clock.
String wonderFolder(int id) => switch (id) {
  0 => 'pyramids',
  1 => 'great_wall_of_china',
  2 => 'petra',
  3 => 'colosseum',
  4 => 'chichen_itza',
  5 => 'machu_picchu',
  6 => 'taj_mahal',
  _ => 'christ_the_redeemer',
};

String monument(int id) => switch (id) {
  1 => 'great-wall',
  4 => 'chichen',
  5 => 'machu-picchu',
  6 => 'taj-mahal',
  7 => 'redeemer',
  _ => wonderFolder(id),
};

double unit(double t) => t < 0.0 ? 0.0 : (t > 1.0 ? 1.0 : t);
double easeOut(double t) => 1.0 - (1.0 - t) * (1.0 - t);
double mix(double a, double b, double t) => a + (b - a) * t;
int fadeInk(int ink, double t) => satAdd(satSub(ink, 0xFF000000), satMul((255.0 * unit(t)).floor(), 16777216));

Widget placed(double x, double y, double w, double h, Widget child) =>
    Positioned(left: x, top: y, width: w, height: h, child: child);

Widget bitmap(String path, double x, double y, double w, double h, double opacity) =>
    placed(x, y, w, h, Image.asset('assets/images/$path', width: w, height: h, opacity: Animation<double>(opacity)));

/// Fit the original portrait composition to the viewport. Coordinates are
/// logical pixels on the 375 x 812 artboard. Only the anchors move with the
/// aspect ratio, so the architecture and foliage retain their proportions.
class WonderIllustration {
  final WonderData wonder;
  final double width;
  final double height;
  final double elapsed;
  final double page;
  final double pull;
  final double detail;
  final bool departing;
  const WonderIllustration(this.wonder, this.width, this.height, this.elapsed, this.page, this.pull, this.detail, {this.departing = false});

  double _scale() => width < height * .65 ? width / 375.0 : height / 580.0;
  double _x(double x) => width * .5 + (x - 187.5) * _scale();
  double _y(double y) => height * y / 812.0;
  double _intro() => departing ? 1.0 - unit(elapsed / 450.0) : unit(elapsed / 450.0);

  Widget _piece(String name, double x, double y, double w, double h, double alpha) =>
      bitmap('${wonderFolder(wonder.id)}/3.0x/$name.png', x, y, w, h, alpha);

  Widget _orb(double cx, double cy, double diameter, {bool moon = false, double aspect = 1.0}) {
    final size = mix(diameter, 193.0, detail) * _scale();
    final x = _x(mix(cx, 187.5, detail)) - size * .5;
    final y = _y(mix(cy, 132.0, detail)) - size * aspect * .5 + size * .5 * (1.0 - _intro());
    return _piece(moon ? 'moon' : 'sun', x, y, size, size * aspect, _intro());
  }

  Widget _sun() => switch (wonder.id) {
    0 => _orb(288.0, 137.0, 126.0, moon: true),
    1 => _orb(93.0, 78.0, 108.0),
    2 => _orb(145.0, 92.0, 112.0, moon: true),
    3 => _orb(135.0, 126.0, 203.0),
    4 => _orb(248.0, 263.0, 200.0, aspect: 1.73),
    5 => _orb(280.0, 135.0, 125.0),
    6 => _orb(84.0, 101.0, 190.0),
    _ => _orb(246.0, 148.0, 192.0),
  };

  Widget _cloud(double x, double y, double w, double direction) {
    final travel = easeOut(unit(elapsed / 1500.0));
    final offset = direction * 1000.0 * (departing ? -travel : 1.0 - travel);
    final path = detail > 0.0 ? '3.0x/cloud-cream.png' : '2.0x/cloud-white.png';
    return bitmap('_common/$path', _x(x) + offset, _y(y), w * _scale(), w * .198 * _scale(), (.4 + .6 * detail) * _intro());
  }

  List<Widget> _clouds() {
    if (detail > 0.0) {
      return [_cloud(-75.0, 74.0, 207.0, -1.0), _cloud(234.0, 53.0, 210.0, 1.0),
        _cloud(8.0, 130.0, 127.0, -1.0), _cloud(245.0, 119.0, 168.0, 1.0)];
    }
    return switch (wonder.id) {
      1 => [_cloud(-99.0, 73.0, 206.0, -1.0), _cloud(97.0, 86.0, 203.0, 1.0)],
      3 => [_cloud(112.0, 84.0, 281.0, 1.0), _cloud(207.0, 185.0, 261.0, -1.0)],
      _ => [_cloud(-84.0, 90.0, 242.0, -1.0), _cloud(238.0, 163.0, 205.0, 1.0)],
    };
  }

  Widget _building(double cx, double cy, double w, double aspect) {
    final span = mix(w * _scale() * (1.0 + pull * .01), width * (wonder.id == 6 ? 1.015 : 1.19), detail);
    final h = wonder.id == 6 ? mix(span * aspect, _y(259.0), detail) : span * aspect;
    final x = mix(_x(cx) + page, width * .5, detail) - span * .5;
    final y = mix(_y(cy) - h * .5, _y(327.0) - h, detail);
    return _piece(monument(wonder.id), x, y, span, h, _intro());
  }

  Widget _landmark() => switch (wonder.id) {
    0 => _building(187.5, 406.0, 728.0, .498),
    1 => _building(128.0, 365.0, 675.0, .929),
    2 => _building(187.5, 350.0, 750.0, .701),
    3 => _building(187.5, 338.0, 575.0, .675),
    4 => _building(187.5, 312.0, 975.0, .301),
    5 => _building(150.0, 396.0, 937.5, .571),
    6 => _building(187.5, 340.0, 638.0, .6),
    _ => _building(187.5, 520.0, 896.0, .876),
  };

  Widget _plant(String name, double x, double y, double w, double h, double zoom, double enter) {
    final scale = _scale() * (1.0 + pull * .4 * zoom);
    final dx = enter * (1.0 - easeOut(_intro()));
    return _piece(name, _x(x + w * .5 + dx) - w * scale * .5, _y(y) - h * (scale - _scale()) * .5,
      w * scale, h * scale, _intro() * (1.0 - detail));
  }

  List<Widget> _sides(double lx, double ly, double lw, double lh, double rx, double ry, double rw, double rh) => [
    _plant('foreground-left', lx, ly, lw, lh, .3, -.2 * lw),
    _plant('foreground-right', rx, ry, rw, rh, .3, .2 * rw),
  ];

  List<Widget> _plants() => switch (wonder.id) {
    0 => [_plant('foreground-back', -38.0, 420.0, 450.0, 178.0, .2, 0.0),
          _plant('foreground-front', -98.0, 400.0, 570.0, 459.0, .4, -30.0)],
    1 => _sides(-124.0, 441.0, 372.0, 422.0, 209.0, 306.0, 440.0, 493.0),
    2 => [..._sides(-105.0, -16.0, 260.0, 851.0, 220.0, -25.0, 270.0, 816.0),
          _plant('candles', 36.0, 570.0, 304.0, 30.0, .2, 0.0)],
    3 => _sides(-19.0, 445.0, 235.0, 455.0, 186.0, 485.0, 250.0, 446.0),
    4 => [..._sides(-170.0, 406.0, 426.0, 406.0, 230.0, 447.0, 278.0, 268.0),
          _plant('top-left', -127.0, -196.0, 419.0, 446.0, .2, -70.0),
          _plant('top-right', 139.0, -186.0, 423.0, 528.0, .3, 80.0)],
    5 => [_plant('foreground-back', -94.0, 479.0, 563.0, 370.0, .05, 0.0),
          _plant('foreground-front', -263.0, 528.0, 563.0, 474.0, .25, -75.0)],
    6 => _sides(-127.0, 306.0, 319.0, 487.0, 157.0, 306.0, 364.0, 487.0),
    _ => _sides(-310.0, 380.0, 562.0, 445.0, 111.0, 475.0, 563.0, 421.0),
  };

  Widget _texture() {
    final roller = wonder.id == 1 || wonder.id == 4 ? 2 : 1;
    final span = height * .8;
    return bitmap('_common/texture/roller-$roller-white.png', (width - span) * .5, 0.0, span, height, .48 * (1.0 - detail));
  }

  Widget build() => Stack(fit: StackFit.expand, children: [
    Container(color: departing ? wonder.skyTint : fadeInk(wonder.skyTint, _intro())),
    if (detail < 1.0) _texture(),
    _sun(), ..._clouds(),
    if (wonder.id == 6 && detail < 1.0)
      _piece('pool', _x(-131.5) + page, _y(530.0), 638.0 * _scale(), 270.0 * _scale(), _intro() * (1.0 - detail)),
    _landmark(),
    if (detail < 1.0) ..._plants(),
    if (detail < 1.0) _gradient(),
  ]);
  Widget _gradient() {
    final color = wonder.bgColor;
    return placed(0.0, _y(644.0), width, _y(168.0), DecoratedBox(decoration: BoxDecoration(
      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(fadeInk(color, 0.0)), Color(fadeInk(color, 1.0 - detail))]))));
  }

}

String _subtitle(int id) => switch (id) {
  0 => 'THE ANCIENT WONDER', 1 => 'LONGEST STRUCTURE ON EARTH', 2 => 'THE LOST CITY',
  3 => 'THE ICON OF ROME', 4 => 'THE GREAT MAYAN CITY', 5 => 'CITADEL OF THE INCA',
  6 => 'A SYMBOL OF LOVE', _ => 'A SYMBOL OF PEACE',
};

String _region(int id) => switch (id) {
  0 => 'CAIRO, EGYPT', 1 => 'CHINA', 2 => 'MA’AN, JORDAN', 3 => 'ROME, ITALY',
  4 => 'YUCATAN, MEXICO', 5 => 'CUSCO REGION, PERU', 6 => 'AGRA, INDIA', _ => 'RIO DE JANEIRO, BRAZIL',
};

/// _TopIllustration and _TitleText from the original editorial screen.
/// The hero ends at the colour seam and the two dividers grow after the title.
class EditorialCover {
  final WonderData wonder;
  final Size size;
  final double t;
  final double elapsed;
  const EditorialCover(this.wonder, this.size, this.t, this.elapsed);

  double _y(double y) => size.height * (y / 812.0 + (1.0 - t) * .6);

  Widget _compass() => placed(size.width * .5 - 16.0, _y(624.0) - 16.0, 32.0, 32.0,
    Stack(fit: StackFit.expand, children: [
      placed(7.5, 7.5, 17.0, 17.0, Container(decoration: BoxDecoration(
        border: Border.all(color: AppColors.offWhite, width: .8), borderRadius: BorderRadius.circular(9.0)))),
      Image.asset('assets/images/_common/3.0x/compass.png', width: 32.0, height: 32.0),
    ]));

  Widget _line(double y, double gap) {
    final half = (size.width - gap) * .5;
    final span = (half - 24.0) * easeOut(unit((elapsed - 500.0) / 450.0));
    return Stack(fit: StackFit.expand, children: [
      placed(half - span, _y(y), span, .8, Container(color: wonder.fgColor)),
      placed(half + gap, _y(y), span, .8, Container(color: wonder.fgColor)),
    ]);
  }

  Widget _text(String label, double y, double px, String family, {double tracking = 0.0, int weight = 400, double alpha = 1.0}) {
    final scale = size.width / 375.0;
    final font = px * (scale > 1.2 ? 1.2 : scale);
    final opacity = alpha * unit((elapsed - 100.0) / 500.0);
    return placed(0.0, _y(y) - font * .65, size.width, font * 1.3,
      Center(child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: font, weight: weight, fontFamily: family,
        color: fadeInk(AppColors.offWhite, opacity), height: 1.0, letterSpacing: tracking))));
  }

  List<Widget> _title() => switch (wonder.id) {
    0 => [_text('Pyramids', 443.0, 54.0, 'Yeseva'), _text('of Giza', 506.0, 54.0, 'Yeseva')],
    1 => [_text('Great Wall', 443.0, 51.0, 'Yeseva'), _text('of China', 506.0, 51.0, 'Yeseva')],
    4 => [_text('Chichen', 443.0, 58.0, 'Yeseva'), _text('Itza', 506.0, 58.0, 'Yeseva')],
    5 => [_text('Machu', 443.0, 58.0, 'Yeseva'), _text('Picchu', 506.0, 58.0, 'Yeseva')],
    6 => [_text('ताजमहल', 477.0, 72.0, 'Tenor', alpha: .11),
          _text('Taj', 444.0, 64.0, 'Yeseva'), _text('Mahal', 506.0, 64.0, 'Yeseva')],
    7 => [_text('Christ the', 443.0, 48.0, 'Yeseva'), _text('Redeemer', 506.0, 48.0, 'Yeseva')],
    _ => [_text(wonder.title, 475.0, 49.0, 'Yeseva')],
  };

  Widget build() => Stack(fit: StackFit.expand, children: [
    placed(0.0, _y(326.0), size.width, size.height * .6, Container(color: wonder.bgColor)),
    _line(376.0, wonder.id == 1 ? 262.0 : size.width * .48),
    _text(_subtitle(wonder.id), 376.0, 14.0, 'Tenor'),
    ..._title(),
    _text(_region(wonder.id), 578.0, 16.0, 'Tenor', tracking: .8),
    _line(624.0, 64.0),
    _compass(),
    _text(wonder.id == 6 ? '1632 CE - 1653 CE' : wonder.era, 669.0, 14.0, 'Raleway', tracking: .7, weight: 700),
  ]);
}
