// Copyright (c) 2022 gskinner.com (MIT). Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousTimeline

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import "wonderous_world.dart";
import 'wonderous_locale.dart';

/// [FLUTTER-APP-WONDEROUS] WonderEvents and WondersTimelineBuilder, Wonderous 90f5dc3.
/// The three tracks span 3000 BCE to 2200 CE. Short intervals stay visible at 10 px.
class WonderTimeline {
  final WonderData wonder;
  final Size viewport;
  final double elapsed;
  final bool chinese;
  const WonderTimeline(this.wonder, this.viewport, this.elapsed, this.chinese);

  Widget _track(int id, double y) {
    final start = toFloat(satAdd(3000, wonderStart(id))) * viewport.width / 5200.0;
    final span = toFloat(satSub(wonderEnd(id), wonderStart(id))) * viewport.width / 5200.0;
    final w = span < 10.0 ? 10.0 : span;
    final color = wonder.id == 6 ? 0xFF864343 : wonder.fgColor;
    final selected = wonder.id == id;
    return placed(start + (span - w) * .5, y, w, 11.0, Container(decoration: BoxDecoration(
      color: selected ? color : Colors.transparent, borderRadius: BorderRadius.circular(6.0),
      border: Border.all(width: 1.0, color: selected ? color : AppColors.greyMedium))));
  }

  Widget _range() {
    final start = wonderStart(wonder.id);
    final date = '${wonderYear(chinese, start)}${chinese ? ' 至 ' : ' to '}${wonderYear(chinese, wonderEnd(wonder.id))}';
    final style = TextStyle(fontFamily: 'Raleway', fontSize: viewport.width < 370.0 ? 12.0 : 15.0, color: AppColors.accent2);
    return Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 14.0, children: [
      Text(date, style: style),
      Container(width: 4.0, height: 4.0, decoration: BoxDecoration(
        color: AppColors.accent2, borderRadius: BorderRadius.circular(2.0))),
      Text(wonderCopy(chinese, wonderEra(start)), style: style),
    ]);
  }

  Widget _portrait(double h) {
    final span = h < 245.0 ? h * .76 : 200.0;
    final path = 'assets/images/${wonder.folder}/3.0x/flattened.jpg';
    final fade = h < 200.0 ? h : 200.0;
    return placed((viewport.width - span) * .5, 0.0, span, h, ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(span * .5)),
      child: Stack(fit: StackFit.expand, children: [
        Image.asset(path, width: span, height: h, fit: BoxFit.cover, alignment: Alignment(0.0, -.5)),
        placed(0.0, h - fade, span, fade, DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x001E1B18), Color(AppColors.black)])))),
      ])));
  }

  Widget _line(String label, double bottom, double font, {String prefix = ''}) {
    final style = TextStyle(fontFamily: 'Yeseva', fontSize: font, height: 1.0, color: AppColors.offWhite);
    return placed(0.0, bottom - font, viewport.width, font * 1.18, Center(child: RichText(
      textAlign: TextAlign.center, text: TextSpan(style: style, children: [
        if (prefix != '') TextSpan(text: prefix, style: TextStyle(
          fontFamily: 'Yeseva', fontSize: font * .36, color: AppColors.offWhite)),
        if (prefix != '') TextSpan(text: ' '),
        TextSpan(text: label),
      ]))));
  }

  List<Widget> _title(double h) {
    final size = viewport.width < 365.0 ? viewport.width / 6.8 : 54.0;
    final font = h < 182.0 ? h * .24 : size;
    final above = h - font * .93;
    if (chinese) return [_line(wonderName(chinese, wonder.id, wonder.title), h, font)];
    return switch (wonder.id) {
      0 => [_line('Pyramids', above, font), _line('Giza', h, font, prefix: 'of')],
      1 => [_line('Great Wall', above, font), _line('China', h, font, prefix: 'of')],
      4 => [_line('Chichen', above, font), _line('Itza', h, font)],
      5 => [_line('Machu', above, font), _line('Picchu', h, font)],
      6 => [_line('Taj', above, font), _line('Mahal', h, font)],
      7 => [_line('Christ', above, font), _line('Redeemer', h, font, prefix: 'the')],
      _ => [_line(wonder.title, h, font)],
    };
  }

  double headerHeight() => viewport.height * .55;

  Widget header() {
    final h = headerHeight() - 104.0;
    return Stack(fit: StackFit.expand, children: [
      _portrait(h), ..._title(h),
      _track(4, h + 12.0), _track(6, h + 12.0), _track(3, h + 12.0),
      _track(2, h + 31.5), _track(5, h + 31.5),
      _track(1, h + 51.0), _track(0, h + 51.0), _track(7, h + 51.0),
      placed(0.0, h + 71.0, viewport.width, 22.0, _range()),
    ]);
  }

  Widget _date(TimelineEvent event) => Column(mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start, spacing: 3.0, children: [
      Text(event.year, style: TextStyle(fontFamily: 'Tenor', fontSize: 23.0, height: 1.0, color: Colors.white)),
      Text(wonderCopy(chinese, event.suffix), style: TextStyle(fontFamily: 'Raleway', fontSize: 13.0, color: Colors.white)),
    ]);

  Widget _event(TimelineEvent event) => Container(color: AppColors.greyStrong, padding: EdgeInsets.all(16.0),
    child: Stack(children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 75.0, child: _date(event)),
        SizedBox(width: 17.0),
        Expanded(child: Text(wonderEventCopy(chinese, wonder.id, event.year, event.detail), softWrap: true,
          style: TextStyle(fontFamily: 'Raleway', fontSize: 16.0, height: 1.625, color: Colors.white))),
      ]),
      Positioned(left: 75.0, top: 0.0, bottom: 0.0, width: 1.0, child: Container(color: Colors.white)),
    ]));

  Widget events(double offset, Widget hidden) => SingleChildScrollView(controller: ScrollController(initialScrollOffset: offset),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(height: headerHeight()),
      Container(color: AppColors.black, padding: EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 32.0),
        child: Column(mainAxisSize: MainAxisSize.min, spacing: 16.0, children: [
          Container(width: 35.0, height: 5.0, decoration: BoxDecoration(
            color: AppColors.greyMedium, borderRadius: BorderRadius.circular(3.0))),
          ...mapList(eventsFor(wonder.id), (e) => _event(e)),
          hidden,
        ])),
    ]));
}

Widget _historyButton(Widget child, double radius) => Container(alignment: Alignment.center,
  decoration: BoxDecoration(color: AppColors.greyStrong, borderRadius: BorderRadius.circular(radius)), child: child);

Widget wonderHistory(WonderData wonder, Size size, double elapsed, double scroll, bool chinese,
    Widget hidden, Widget Function(Widget) action) {
  final view = WonderTimeline(wonder, Size(size.width, size.height - 16.0), elapsed, chinese);
  final fade = easeOut(unit((elapsed - 100.0) / 600.0));
  return Stack(fit: StackFit.expand, children: [
    placed(0.0, 16.0, size.width, size.height - 127.0, Stack(fit: StackFit.expand, children: [
      view.header(),
      Opacity(opacity: fade, child: Transform.translate(offset: Offset(0.0, 100.0 * (1.0 - fade)),
        child: view.events(scroll, hidden))),
    ])),
    placed(size.width - 56.0, 12.0, 40.0, 40.0, action(_historyButton(
      Image.asset('assets/images/_common/icons/3.0x/icon-timeline.png', width: 32.0, height: 32.0), 20.0))),
    placed(24.0, size.height - 79.0, size.width - 48.0, 47.0, action(_historyButton(
      Text(wonderCopy(chinese, 'OPEN GLOBAL TIMELINE'), style: TextStyle(fontFamily: 'Raleway', fontSize: 14.0,
        weight: 700, color: Colors.white, letterSpacing: .6)), 8.0))),
  ]);
}
