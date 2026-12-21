// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousMuseum

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_museum_data.dart';

Widget museumImage(MuseumObject item, double width, double height, BoxFit fit) =>
  item.hasImage ? Image.asset(item.image, width: width, height: height, fit: fit)
    : Container(color: AppColors.greyStrong, alignment: Alignment.center,
        child: Image.asset('assets/images/collectibles/3.0x/${item.icon}.png', width: 62.0, height: 62.0));

Widget wonderAction(String title, int color, int ink) =>
  Container(color: color, alignment: Alignment.center,
    child: Text(title, style: TextStyle(fontFamily: 'Raleway', fontSize: 14.0, weight: 700, color: ink)));

Widget museumHeading(String title, Size size, double top, List<Widget> actions) =>
  Stack(fit: StackFit.expand, children: [
    placed(60.0, top, size.width - 120.0, 48.0, Center(child: Text(title,
      style: TextStyle(fontFamily: 'Tenor', fontSize: 18.0, color: AppColors.offWhite, letterSpacing: 3.0)))),
    ...actions,
  ]);

int wrappedPage(int index, int count) =>
  index < 0 ? satAdd(index, count) : (index >= count ? satSub(index, count) : index);

class MuseumCarousel {
  final Size size;
  final double top;
  final List<MuseumObject> objects;
  final int index;
  final double travel;
  final Widget Function(int, Widget) select;
  final Widget Function(MuseumObject, Widget) open;
  final Widget Function(Widget) browse;

  const MuseumCarousel(this.size, this.top, this.objects, this.index, this.travel, this.select, this.open, this.browse);

  Widget _pillImage(MuseumObject item, double width, double height) =>
    Container(padding: EdgeInsets.all(5.0),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(width / 2.0),
        border: Border.all(color: AppColors.offWhite, width: 1.0)),
      child: ClipRRect(borderRadius: BorderRadius.circular(width / 2.0),
        child: museumImage(item, width - 10.0, height - 10.0, BoxFit.cover)));

  Widget _card(int offset, double width) {
    final page = wrappedPage(satAdd(index, offset), listLength(objects));
    final large = offset == 0;
    final span = large ? width : width * .8;
    final height = large ? width * 1.5 : span;
    final x = (size.width - span) * .5 + toFloat(offset) * (width + 20.0) + travel;
    final y = size.height * .49 - height * .5 - (large ? 60.0 : 15.0);
    return switch (listGet(objects, page)) {
      Success(value: final item) => placed(x, y, span, height, large ? open(item, _pillImage(item, span, height)) : select(offset, _pillImage(item, span, height))),
      Error(message: _) => const SizedBox(),
    };
  }

  Widget _label(MuseumObject item, double y) => placed(24.0, y, size.width - 48.0, 106.0,
    open(item, Column(mainAxisSize: MainAxisSize.min,
      spacing: 10.0, children: [
        Text(item.title, style: TextStyle(fontFamily: 'Tenor', fontSize: 28.0, color: AppColors.black),
          textAlign: TextAlign.center, softWrap: true),
        Text(item.date, style: TextStyle(fontFamily: 'Raleway', fontSize: 15.0, color: AppColors.black)),
      ])));

  Widget _dot(int page) => select(satSub(page, index),
    Container(width: page == index ? 22.0 : 18.0, height: 38.0, alignment: Alignment.center,
      child: Container(width: page == index ? 16.0 : 8.0, height: 8.0,
        decoration: BoxDecoration(color: page == index ? AppColors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(4.0), border: Border.all(color: AppColors.black, width: 1.0)))));

  Widget _pager() => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
    for (final page in [0, 1, 2, 3, 4, 5, 6, 7]) if (page < listLength(objects)) _dot(page),
  ]);

  Widget _background(MuseumObject item) => Stack(fit: StackFit.expand, children: [
    Image.asset("assets/images/met/blur-${item.id}.jpg", width: size.width, height: size.height, fit: BoxFit.cover),
    Container(color: 0x991E1B18),
    placed((size.width - 2000.0) * .5, size.height * .57, 2000.0, 2000.0,
      Container(decoration: BoxDecoration(color: 0xEEF8ECE5, borderRadius: BorderRadius.circular(1000.0)))),
  ]);

  Widget build() {
    final span = (size.height - 200.0 - size.height / 2.75) * .666;
    final width = span < 134.0 ? 134.0 : (span > 240.0 ? 240.0 : span);
    return switch (listGet(objects, index)) {
      Error(message: _) => const SizedBox(),
      Success(value: final item) => Stack(fit: StackFit.expand, children: [
        _background(item),
        _card(-2, width), _card(2, width), _card(-1, width), _card(1, width), _card(0, width),
        _label(item, size.height * .62),
        placed(0.0, size.height - 102.0, size.width, 38.0, _pager()),
        placed(24.0, size.height - 60.0, size.width - 48.0, 44.0,
          browse(wonderAction('Browse all artifacts', AppColors.black, AppColors.offWhite))),
        museumHeading('ARTIFACTS', size, top, [
          placed(size.width - 60.0, top, 44.0, 44.0, browse(
            Container(alignment: Alignment.center, decoration: BoxDecoration(
              color: AppColors.greyStrong, borderRadius: BorderRadius.circular(22.0)),
              child: Icon(Icons.search, size: 24.0, color: AppColors.offWhite)))),
        ]),
      ]),
    };
  }
}

Widget museumBack(double top, Widget Function(Widget) close) =>
  placed(12.0, top, 48.0, 44.0, close(wonderAction('Back', AppColors.black, AppColors.offWhite)));

Widget _museumFact(String label, String value) => Column(
  crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, spacing: 4.0, children: [
    Text(label, style: TextStyle(fontFamily: 'Raleway', fontSize: 13.0, color: AppColors.accent2)),
    Text(value, style: TextStyle(fontFamily: 'Raleway', fontSize: 16.0, color: AppColors.offWhite)),
  ]);

Widget museumDetails(MuseumObject item, Size size, double top, double scroll, Widget Function(Widget) close,
    Widget Function(Widget) zoom) => Stack(fit: StackFit.expand, children: [
  Container(color: AppColors.black),
  placed(24.0, top + 54.0, size.width - 48.0, size.height - top - 54.0, ClipRect(child:
    Transform.translate(offset: Offset(0.0, -scroll), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, spacing: 18.0, children: [
        zoom(museumImage(item, size.width - 48.0, size.height * .42, BoxFit.contain)),
        Text(item.title, style: TextStyle(fontFamily: 'Tenor', fontSize: 30.0, color: AppColors.offWhite)),
        if (item.date != '') _museumFact('Date', item.date),
        if (item.culture != '') _museumFact('Culture', item.culture),
        if (item.medium != '') _museumFact('Medium', item.medium),
        if (item.classification != '') _museumFact('Classification', item.classification),
        Text('The Metropolitan Museum of Art', style: TextStyle(fontFamily: 'Raleway', fontSize: 13.0, color: AppColors.accent2)),
      ])))),
  museumBack(top, close),
]);

Widget _browseTile(MuseumObject item, double width, Widget Function(MuseumObject, Widget) open) =>
  open(item, Column(
    mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 6.0,
    children: [museumImage(item, width, 120.0, BoxFit.cover),
      SizedBox(width: width, child: Text(item.title, overflow: TextOverflow.ellipsis,
        style: TextStyle(fontFamily: 'Raleway', fontSize: 14.0, color: AppColors.offWhite)))]));
    
List<Widget> _browseRows(List<MuseumObject> items, int index, double width, Widget Function(MuseumObject, Widget) open) {
  return switch (listGet(items, index)) {
    Error(message: _) => [],
    Success(value: final item) => [Row(spacing: 12.0, children: [
      _browseTile(item, width, open),
      switch (listGet(items, satAdd(index, 1))) {
        Success(value: final other) => _browseTile(other, width, open),
        Error(message: _) => const SizedBox(),
      },
    ]), ..._browseRows(items, satAdd(index, 2), width, open)],
  };
}

Widget museumBrowse(List<MuseumObject> items, Size size, double top, double scroll, Widget Function(Widget) close,
    Widget Function(MuseumObject, Widget) open) => Stack(fit: StackFit.expand, children: [
  Container(color: AppColors.black),
  placed(16.0, top + 58.0, size.width - 32.0, size.height - top - 58.0, ClipRect(child:
    Transform.translate(offset: Offset(0.0, -scroll), child: Column(
      spacing: 14.0, children: _browseRows(items, 0, (size.width - 44.0) * .5, open))))),
  museumHeading('BROWSE ARTIFACTS', size, top, [museumBack(top, close)]),
]);
