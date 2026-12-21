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

class ArtifactSearch {
  final WonderData wonder;
  final Size size;
  final List<ArtifactIndexEntry> matches;
  final String query;
  final int start;
  final int end;
  final double scroll;
  final bool suggestions;
  final bool rangeOpen;
  final Widget Function(Widget) close;
  final Widget Function(String, Widget) select;
  final Widget Function(int, Widget) action;
  final Widget Function(MuseumObject, Widget) open;

  const ArtifactSearch(this.wonder, this.size, this.matches, this.query, this.start, this.end, this.scroll,
    this.suggestions, this.rangeOpen, this.close, this.select, this.action, this.open);

  Widget _input() => Row(spacing: 8.0, children: [
    Expanded(child: action(0, Container(padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(color: AppColors.offWhite,
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(color: suggestions ? AppColors.accent1 : AppColors.offWhite, width: 1.0)),
      child: Row(spacing: 8.0, children: [
        Icon(Icons.search, size: 20.0, color: AppColors.body),
        Expanded(child: _label(query == '' ? 'Search artifacts' : query, 15.0, AppColors.body)),
      ])))),
    if (query != '') select('', wonderAction('Clear', AppColors.greyStrong, AppColors.offWhite)),
  ]);

  Widget _suggestions() => Container(color: AppColors.offWhite, padding: EdgeInsets.all(12.0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 3.0, children: [
      _label('SUGGESTIONS', 12.0, AppColors.caption),
      for (final term in listTake(filterList(catalogSuggestions(wonder.id),
          (term) => startsWith(toLowerCase(term), toLowerCase(query))), 10))
        select(term, Container(padding: EdgeInsets.symmetric(vertical: 8.0),
          child: _label(term, 15.0, AppColors.black))),
    ]));

  Widget _rangeSide(int year, int decrement, int increment) => Expanded(child: Column(
    spacing: 10.0, children: [
      _label(yearLabel(year), 14.0, AppColors.offWhite),
      Row(mainAxisSize: MainAxisSize.min, spacing: 8.0, children: [
        action(decrement, SizedBox(width: 34.0, height: 32.0,
          child: wonderAction('−', AppColors.black, AppColors.offWhite))),
        action(increment, SizedBox(width: 34.0, height: 32.0,
          child: wonderAction('+', AppColors.black, AppColors.offWhite))),
      ]),
    ]));

  Widget _range() => Container(color: AppColors.greyStrong, padding: EdgeInsets.all(10.0), child:
    Column(spacing: 10.0, children: [
      Row(children: [_rangeSide(start, 2, 3), _rangeSide(end, 4, 5)]),
      action(6, SizedBox(height: 34.0, child: wonderAction('Reset dates', AppColors.black, AppColors.offWhite))),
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
        _label(yearLabel(entry.year), 12.0, AppColors.accent2),
      ])));
  }

  Widget _cell(List<ArtifactIndexEntry> items, int index, double width) => switch (listGet(items, index)) {
    Success(value: final item) => _tile(item, width),
    Error(message: _) => const SizedBox(),
  };

  Widget _grid(List<ArtifactIndexEntry> items, double top) {
    final span = (size.width - 44.0) * .5;
    final height = size.height - top;
    final limit = toFloat((toFloat(listLength(items)) * .5).ceil()) * _resultPitch - height;
    final offset = limit < 0.0 ? 0.0 : (scroll > limit ? limit : scroll);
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
      _label('${listLength(items)} of ${listLength(matches)} artifacts', 13.0, AppColors.accent1),
      action(1, SizedBox(width: 96.0, height: 32.0,
        child: wonderAction('Timeframe', AppColors.greyStrong, AppColors.offWhite))),
    ]),
    if (rangeOpen) _range(),
  ]);

  Widget build() {
    final items = catalogYears(matches, start, end);
    final top = rangeOpen ? 266.0 : 137.0;
    return Stack(fit: StackFit.expand, children: [
      Container(color: AppColors.black),
      if (listLength(items) > 0) _grid(items, top),
      if (listLength(items) == 0) placed(16.0, top, size.width - 32.0, 62.0,
        Center(child: _label('No artifacts found', 17.0, AppColors.offWhite))),
      museumHeading('BROWSE ARTIFACTS', size, 0.0, [museumBack(0.0, close)]),
      placed(16.0, 52.0, size.width - 32.0, top - 54.0, _toolbar(items)),
      if (suggestions) placed(16.0, 94.0, size.width - 32.0, size.height - 94.0,
        Align(alignment: Alignment.topCenter, child: _suggestions())),
    ]);
  }
}
