// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousArt

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_widgets.dart';

/// Positioned rounded rectangle building block for architectural monument art.
Widget _block(double left, double top, double w, double h, int color, {double radius = 0.0}) =>
    Positioned(
      left: left, top: top,
      child: Container(width: w, height: h, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))),
    );

/// Celestial sun/moon disc positioned inside the hero arch frame.
Widget _orb(double left, double top, double size, int color) =>
    _block(left, top, size, size, color, radius: size * 0.5);

/// Horizon ground strip tucked cleanly inside the rounded hero frame.
Widget _ground(double top, double h, int color) => _block(4.0, top, 288.0, h, color, radius: 22.0);

/// Stepped pyramid tiers shared by Giza and Chichen Itza.
List<Widget> _tiers(double left, double top, double width, double stepX, double stepY, List<int> colors) =>
    _tierLoop(left, top, width, stepX, stepY, colors, 0, []);

List<Widget> _tierLoop(double left, double top, double width, double stepX, double stepY, List<int> colors, int idx, List<Widget> acc) {
  return switch (listGet(colors, idx)) {
    Error(message: _) => acc,
    Success(value: final c) => _tierLoop(
      left + stepX, top - stepY, width - stepX * 2.0, stepX, stepY, colors, satAdd(idx, 1),
      listAppend(acc, _block(left, top, width, stepY + 2.0, c, radius: 3.0)),
    ),
  };
}

List<Widget> _gizaLayers(int fg) => listConcat([
  _orb(190.0, 34.0, 62.0, 0xFFF4D7A8),
  _ground(208.0, 60.0, 0xFF23266B),
  _block(182.0, 168.0, 88.0, 44.0, fg, radius: 3.0),
  _block(196.0, 144.0, 60.0, 26.0, fg, radius: 3.0),
], listAppend(
  _tiers(48.0, 182.0, 172.0, 22.0, 28.0, [AppColors.accent1, AppColors.accent1, 0xFFE9A572, 0xFFF0BC8E]),
  _block(127.0, 78.0, 14.0, 22.0, AppColors.offWhite, radius: 4.0),
));

List<Widget> _greatWallLayers(int fg) => [
  _orb(42.0, 36.0, 56.0, 0xFFF2C99D),
  _ground(186.0, 82.0, 0xFF471B1B),
  _block(16.0, 156.0, 126.0, 34.0, fg, radius: 14.0),
  _block(150.0, 148.0, 134.0, 42.0, fg, radius: 16.0),
  _block(24.0, 174.0, 248.0, 26.0, AppColors.accent2, radius: 4.0),
  _block(112.0, 96.0, 72.0, 98.0, AppColors.offWhite, radius: 4.0),
  _block(104.0, 88.0, 88.0, 14.0, AppColors.accent1, radius: 3.0),
  _block(136.0, 146.0, 24.0, 48.0, 0xFF471B1B, radius: 12.0),
  _block(122.0, 112.0, 14.0, 18.0, 0xFF471B1B, radius: 6.0),
  _block(160.0, 112.0, 14.0, 18.0, 0xFF471B1B, radius: 6.0),
];

List<Widget> _petraLayers(int fg) => [
  _orb(194.0, 32.0, 52.0, 0xFFF7D5B0),
  _block(4.0, 74.0, 50.0, 194.0, 0xFF333878, radius: 22.0),
  _block(242.0, 74.0, 50.0, 194.0, 0xFF333878, radius: 22.0),
  _ground(214.0, 54.0, 0xFF333878),
  _block(68.0, 82.0, 160.0, 142.0, fg, radius: 4.0),
  _block(122.0, 56.0, 52.0, 32.0, AppColors.accent1, radius: 16.0),
  _block(82.0, 100.0, 132.0, 12.0, AppColors.offWhite, radius: 2.0),
  _block(84.0, 118.0, 16.0, 98.0, 0xFFE39A7E, radius: 2.0),
  _block(116.0, 118.0, 16.0, 98.0, 0xFFE39A7E, radius: 2.0),
  _block(164.0, 118.0, 16.0, 98.0, 0xFFE39A7E, radius: 2.0),
  _block(196.0, 118.0, 16.0, 98.0, 0xFFE39A7E, radius: 2.0),
  _block(136.0, 162.0, 24.0, 56.0, AppColors.black, radius: 12.0),
];

List<Widget> _arches(double top, double h) =>
    mapList([60.0, 104.0, 148.0, 192.0], (x) => _block(x, top, 24.0, h, 0xFF133833, radius: 12.0));

List<Widget> _colosseumLayers(int fg) => listConcat([
  _orb(204.0, 32.0, 52.0, 0xFFF5DFB8),
  _ground(210.0, 58.0, 0xFF133833),
  _block(42.0, 124.0, 212.0, 92.0, fg, radius: 8.0),
  _block(42.0, 92.0, 136.0, 36.0, 0xFFE5B176, radius: 6.0),
], listConcat(_arches(140.0, 30.0), _arches(180.0, 36.0)));

List<Widget> _chichenLayers(int fg) => listConcat([
  _orb(46.0, 34.0, 54.0, 0xFFF7D59C),
  _ground(208.0, 60.0, 0xFF0E381D),
], listConcat(
  _tiers(42.0, 184.0, 212.0, 20.0, 28.0, [fg, 0xFFE69956, 0xFFECAB6F, AppColors.offWhite]),
  [_block(118.0, 76.0, 60.0, 28.0, AppColors.offWhite, radius: 4.0), _block(134.0, 86.0, 28.0, 126.0, 0xFFBF6D34, radius: 2.0)],
));

List<Widget> _machuLayers(int fg) => [
  _orb(196.0, 34.0, 52.0, 0xFFEAF6F2),
  _block(18.0, 98.0, 118.0, 150.0, 0xFF1E5D63, radius: 48.0),
  _block(136.0, 74.0, 138.0, 174.0, fg, radius: 56.0),
  _ground(188.0, 80.0, 0xFF082D42),
  _block(38.0, 166.0, 220.0, 14.0, 0xFF7CB89E, radius: 4.0),
  _block(56.0, 186.0, 184.0, 14.0, 0xFF66A388, radius: 4.0),
  _block(74.0, 206.0, 148.0, 14.0, 0xFF4F8C73, radius: 4.0),
  _block(96.0, 134.0, 44.0, 32.0, AppColors.offWhite, radius: 3.0),
  _block(152.0, 124.0, 48.0, 42.0, AppColors.accent2, radius: 3.0),
];

List<Widget> _tajLayers(int fg) => [
  _orb(44.0, 32.0, 52.0, 0xFFFFE5CC),
  _ground(212.0, 56.0, 0xFF9C473A),
  _block(116.0, 222.0, 64.0, 36.0, 0xFFE39E8F, radius: 4.0),
  _block(48.0, 198.0, 200.0, 18.0, fg, radius: 3.0),
  _block(88.0, 132.0, 120.0, 68.0, fg, radius: 4.0),
  _block(112.0, 76.0, 72.0, 68.0, AppColors.offWhite, radius: 36.0),
  _block(144.0, 58.0, 8.0, 22.0, AppColors.accent1, radius: 4.0),
  _block(128.0, 150.0, 40.0, 50.0, 0xFFC96454, radius: 20.0),
  _block(56.0, 102.0, 14.0, 96.0, fg, radius: 4.0),
  _block(226.0, 102.0, 14.0, 96.0, fg, radius: 4.0),
];

List<Widget> _redeemerLayers(int fg) => [
  _orb(106.0, 46.0, 84.0, 0xFF344743),
  _block(68.0, 178.0, 160.0, 90.0, 0xFF2D3836, radius: 44.0),
  _block(120.0, 166.0, 56.0, 26.0, fg, radius: 4.0),
  _block(136.0, 86.0, 24.0, 84.0, AppColors.offWhite, radius: 6.0),
  _block(74.0, 94.0, 148.0, 18.0, AppColors.offWhite, radius: 9.0),
  _block(138.0, 66.0, 20.0, 22.0, AppColors.offWhite, radius: 10.0),
];

List<Widget> _monumentLayers(WonderData w) => switch (w.id) {
  0 => _gizaLayers(w.fgColor),
  1 => _greatWallLayers(w.fgColor),
  2 => _petraLayers(w.fgColor),
  3 => _colosseumLayers(w.fgColor),
  4 => _chichenLayers(w.fgColor),
  5 => _machuLayers(w.fgColor),
  6 => _tajLayers(w.fgColor),
  _ => _redeemerLayers(w.fgColor),
};

/// Arched architectural monument showcase frame for the active wonder.
Widget wonderHeroArt(WonderData w) => framedBox(
  width: 296.0, height: 272.0, bg: w.skyTint, border: AppColors.borderGold, borderWidth: 1.5, radius: 28.0, padH: 0.0, padV: 0.0,
  child: Stack(
    fit: StackFit.expand,
    children: listAppend(_monumentLayers(w), Positioned(left: 78.0, bottom: 14.0, child: eraBadge(w.era, 140.0, 14.0, AppColors.scrimDark, AppColors.offWhite, height: 28.0, padV: 0.0))),
  ),
);
