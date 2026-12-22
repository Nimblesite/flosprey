// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousSearch

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_catalog.dart';
import 'wonderous_index_entry.dart';
import 'wonderous_museum.dart';
import 'wonderous_museum_data.dart';
import 'wonderous_world.dart';
import 'wonderous_locale.dart';

Widget _label(String text, double size, int color) =>
  Text(text, style: TextStyle(fontFamily: 'Raleway', fontSize: size, color: color), softWrap: true);

const double _resultPitch = 146.0;

int _previousStart(String text, int index) => switch (byteAt(text, index)) {
  Success(value: final byte) => byte >= 128 && byte < 192 ? _previousStart(text, satSub(index, 1)) : index,
  Error(message: _) => 0,
};

String searchEdit(String draft, String text, String key) {
  if (key == 'Backspace' || key == 'BackSpace' || key == 'Back') {
    return take(draft, _previousStart(draft, satSub(byteLength(draft), 1)));
  }
  return take('$draft$text', 512);
}

bool searchSubmit(String text, String key) => key == 'Enter' || key == 'Return' || text == '\n' || text == '\r';

const double _handle = 20.0;
const double _trackHeight = 48.0;
const double _panelHeight = 126.0;
int _clampYear(int value, int low, int high) => value < low ? low : (value > high ? high : value);

double artifactDateProgress(bool open, int toggledAt) {
  final now = frameTimeMs();
  if (now == 0 || toggledAt < 0) return open ? 1.0 : 0.0;
  final progress = unit(toFloat(satSub(now, toggledAt)) / 260.0);
  if (progress < 1.0) scheduleFrame();
  final eased = easeOut(progress);
  return open ? eased : 1.0 - eased;
}

class ArtifactDateTrack {
  final Size size;
  final int start;
  final int end;
  const ArtifactDateTrack(this.size, this.start, this.end);

  double get _span => size.width - 32.0 - _handle * 2.0;
  double get _top => size.height - 68.0;
  double get _left => timelineFraction(start) * _span;
  double get _right => timelineFraction(end) * _span + _handle;

  int draggedPart(double top, double progress) {
    if (dragOffset().dx == 0.0 || progress < 1.0) return 0;
    final origin = dragOrigin();
    return _hit(Offset(origin.dx, origin.dy - top));
  }

  int _hit(Offset origin) {
    if (_span <= 0.0 || origin.dy < _top || origin.dy > _top + _trackHeight) return 0;
    final x = origin.dx - 16.0;
    if (x < _left || x > _right + _handle) return 0;
    if (x <= _left + _handle) return 1;
    return x >= _right ? 3 : 2;
  }

  ArtifactYearRange move(int part, double dx) {
    if (part == 0) return ArtifactYearRange(start, end);
    final delta = (dx / _span * toFloat(satSub(timelineLimit, timelineOrigin))).round();
    if (part == 1) return ArtifactYearRange(_clampYear(satAdd(start, delta), timelineOrigin, satSub(end, 500)), end);
    if (part == 3) return ArtifactYearRange(start, _clampYear(satAdd(end, delta), satAdd(start, 500), timelineLimit));
    final shift = _clampYear(delta, satSub(timelineOrigin, start), satSub(timelineLimit, end));
    return ArtifactYearRange(satAdd(start, shift), satAdd(end, shift));
  }

  Widget _grip(bool right) => Container(alignment: Alignment.center,
    decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(6.0)),
    child: Icon(right ? Icons.chevron_right : Icons.chevron_left, size: _handle, color: AppColors.greyStrong));

  Widget _bar(double x, double y, double width, double height, int color) =>
    placed(x, y, width, height, Container(color: color));

  Widget _wonderBand(int index, bool active) {
    final x = _handle + timelineFraction(wonderStart(index)) * _span;
    final width = (timelineFraction(wonderEnd(index)) - timelineFraction(wonderStart(index))) * _span;
    return placed(x, 10.0 + toFloat(index % 3) * 10.0, width < 8.0 ? 8.0 : width, 6.0,
      Container(decoration: BoxDecoration(color: active ? AppColors.offWhite : AppColors.greyMedium,
        borderRadius: BorderRadius.circular(4.0))));
  }

  Widget _track(List<ArtifactIndexEntry> results, int wonder) => Stack(fit: StackFit.expand, children: [
    Container(decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(6.0))),
    for (final division in [1, 2, 3, 4, 5])
      _bar(_handle + _span * toFloat(division) / 6.0, 0.0, 1.0, _trackHeight, AppColors.greyStrong),
    ...mapList(results, (entry) =>
      _bar(_handle + _span * unit(timelineFraction(entry.year)), 0.0, 2.0, _trackHeight, AppColors.caption)),
    for (final index in [0, 1, 2, 3, 4, 5, 6, 7]) _wonderBand(index, index == wonder),
    for (final y in [0.0, _trackHeight - 2.0])
      _bar(_left + _handle, y, _right - _left - _handle, 2.0, AppColors.offWhite),
    placed(_left, 0.0, _handle, _trackHeight, _grip(false)),
    placed(_right, 0.0, _handle, _trackHeight, _grip(true)),
  ]);

  Widget panel(Widget reset, List<ArtifactIndexEntry> results, int wonder, double progress, bool chinese) =>
    placed(0.0, size.height - _panelHeight * progress, size.width, _panelHeight,
    Container(color: AppColors.greyStrong, child: Stack(children: [
      placed(16.0, 12.0, size.width - 32.0, 38.0, Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_label(wonderYear(chinese, start), 14.0, AppColors.offWhite), reset,
          _label(wonderYear(chinese, end), 14.0, AppColors.offWhite)])),
      placed(16.0, _panelHeight - 68.0, size.width - 32.0, _trackHeight, _track(results, wonder)),
    ])));
}

class ArtifactSearch {
  final WonderData wonder;
  final Size size;
  final List<ArtifactIndexEntry> matches;
  final String query;
  final int start;
  final int end;
  final ScrollController scroll;
  final bool suggestions;
  final double rangeProgress;
  final bool chinese;
  final Widget Function(Widget) close;
  final Widget Function(String, Widget) select;
  final Widget Function(int, Widget) action;
  final Widget Function(MuseumObject, Widget) open;

  const ArtifactSearch(this.wonder, this.size, this.matches, this.query, this.start, this.end, this.scroll,
    this.suggestions, this.rangeProgress, this.chinese, this.close, this.select, this.action, this.open);

  Widget _input() => Row(spacing: 8.0, children: [
    Expanded(child: action(0, Container(padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(color: suggestions ? AppColors.accent1 : AppColors.offWhite, width: 1.0)),
      child: Row(spacing: 8.0, children: [
        Icon(Icons.search, size: 20.0, color: AppColors.body),
        Expanded(child: _label(query == '' ? wonderCopy(chinese, 'Search artifacts') : query, 15.0, AppColors.body)),
      ])))),
    if (query != '') select('', wonderAction(wonderCopy(chinese, 'Clear'), AppColors.greyStrong, AppColors.offWhite)),
  ]);

  Widget _suggestions() => Container(color: AppColors.offWhite, padding: EdgeInsets.all(12.0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 3.0, children: [
      _label(wonderCopy(chinese, 'SUGGESTIONS'), 12.0, AppColors.caption),
      for (final term in listTake(filterList(catalogSuggestions(wonder.id),
          (term) => startsWith(toLowerCase(term), toLowerCase(query))), 10))
        select(term, Container(padding: EdgeInsets.symmetric(vertical: 8.0),
          child: _label(term, 15.0, AppColors.black))),
    ]));

  Widget _tile(ArtifactIndexEntry entry, double width) {
    final item = catalogObject(entry, wonder.id);
    final artwork = item.hasImage ? museumImage(item, width, 90.0, BoxFit.cover) :
      Container(height: 60.0, alignment: Alignment.center, color: AppColors.greyStrong,
        child: Icon(Icons.museum, color: AppColors.greyMedium, size: 24.0));
    return open(item, Container(width: width, alignment: Alignment.topCenter, child: Column(
      spacing: 5.0, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(borderRadius: BorderRadius.circular(8.0), child: artwork),
        Text(item.title, overflow: TextOverflow.ellipsis, style: wonderStyle(14.0, AppColors.offWhite)),
        _label(wonderYear(chinese, entry.year), 12.0, AppColors.accent2),
      ])));
  }

  Widget _cell(List<ArtifactIndexEntry> items, int index, double width) => switch (listGet(items, index)) {
    Success(value: final item) => _tile(item, width),
    Error(message: _) => const SizedBox(),
  };

  Widget _grid(List<ArtifactIndexEntry> items, double top) {
    final span = (size.width - 44.0) * .5;
    final height = size.height - top - _panelHeight * rangeProgress;
    final overflow = toFloat((toFloat(listLength(items)) * .5).ceil()) * _resultPitch - height;
    final limit = overflow < 0.0 ? 0.0 : overflow;
    final asked = scroll.initialScrollOffset;
    final offset = asked > limit ? limit : asked;
    scroll.onAttach?.call(ScrollPosition(pixels: offset, maxScrollExtent: limit));
    final first = (offset / _resultPitch).floor();
    return placed(16.0, top, size.width - 32.0, height, ClipRect(child: Stack(children: [
      for (final i in [0, 1, 2, 3, 4, 5, 6]) placed(0.0, toFloat(satAdd(first, i)) * _resultPitch - offset,
        size.width - 32.0, _resultPitch - 4.0, Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12.0, children: [
          _cell(items, satMul(satAdd(first, i), 2), span),
          _cell(items, satAdd(satMul(satAdd(first, i), 2), 1), span),
        ])),
    ])));
  }

  Widget _toolbar(List<ArtifactIndexEntry> items) => Column(spacing: 8.0, children: [
    _input(),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      _label(wonderResults(chinese, listLength(items), listLength(matches)), 13.0, AppColors.accent1),
      action(1, SizedBox(width: 96.0, height: 32.0,
        child: wonderAction(wonderCopy(chinese, 'Timeframe'), AppColors.greyStrong, AppColors.offWhite))),
    ]),
  ]);

  Widget build() {
    final items = catalogYears(matches, start, end);
    const top = 137.0;
    return Stack(fit: StackFit.expand, children: [
      Container(color: AppColors.black),
      if (listLength(items) > 0) _grid(items, top),
      if (listLength(items) == 0) placed(16.0, top, size.width - 32.0, 62.0,
        Center(child: _label(wonderCopy(chinese, 'No artifacts found'), 17.0, AppColors.offWhite))),
      museumHeading(wonderCopy(chinese, 'BROWSE ARTIFACTS'), size, 0.0, [museumBack(0.0, close, chinese: chinese)]),
      placed(16.0, 52.0, size.width - 32.0, top - 54.0, _toolbar(items)),
      if (rangeProgress > 0.0) ArtifactDateTrack(size, start, end).panel(
        action(2, wonderAction(wonderCopy(chinese, 'Reset dates'), AppColors.black, AppColors.offWhite)),
        matches, wonder.id, rangeProgress, chinese),
      if (suggestions) placed(16.0, 94.0, size.width - 32.0, size.height - 94.0,
        Align(alignment: Alignment.topCenter, child: _suggestions())),
    ]);
  }
}
