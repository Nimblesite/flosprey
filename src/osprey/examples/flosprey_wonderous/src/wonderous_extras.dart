// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousExtras

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_museum.dart';
import 'wonderous_museum_data.dart';
import 'wonderous_locale.dart';

Widget _menuLandmark(WonderData item, int current, double span, Widget Function(int, Widget) action) =>
  action(item.id, Container(width: span, height: span, padding: EdgeInsets.all(item.id == current ? 4.0 : 0.0),
    decoration: BoxDecoration(color: item.id == current ? AppColors.offWhite : item.fgColor,
      borderRadius: BorderRadius.circular(10.0)),
    child: ClipRRect(borderRadius: BorderRadius.circular(7.0), child: Container(color: item.fgColor,
      child: Image.asset('assets/images/${item.folder}/3.0x/wonder-button.png', fit: BoxFit.cover)))));

Widget _menuGrid(int current, double span, Widget Function(int, Widget) action) => Column(
  mainAxisSize: MainAxisSize.min, spacing: 12.0, children: [
    for (final row in [0, 1, 2]) Row(mainAxisSize: MainAxisSize.min, spacing: 12.0, children: [
      for (final column in [0, 1, 2])
        if (row == 1 && column == 1)
          SizedBox(width: span, height: span, child: Image.asset('assets/images/_common/3.0x/compass.png'))
        else
          _menuLandmark(wonderAt(satAdd(satMul(row, 3), column) > 4
              ? satSub(satAdd(satMul(row, 3), column), 1) : satAdd(satMul(row, 3), column)), current, span, action),
    ]),
  ]);

Widget _menuLink(String label, IconData icon) => SizedBox(height: 49.0, child: Row(
  mainAxisAlignment: MainAxisAlignment.center, spacing: 10.0, children: [
    Icon(icon, color: AppColors.offWhite, size: 25.0),
    Text(label, style: TextStyle(fontFamily: 'Raleway', fontSize: 16.0, color: AppColors.offWhite, weight: 700)),
  ]));

Widget wonderMenu(WonderData wonder, Size size, double top, double elapsed, bool chinese, Widget underlay,
    Widget Function(int, Widget) action) {
  final span = size.width * .2 < 100.0 ? size.width * .2 : 100.0;
  final progress = easeOut(unit(elapsed / 300.0));
  return Stack(fit: StackFit.expand, children: [
    underlay, Container(color: 0xD8272625),
    Center(child: Opacity(opacity: progress, child: Transform.scale(scale: .8 + .2 * progress,
      child: Column(mainAxisSize: MainAxisSize.min, spacing: 8.0, children: [
        _menuGrid(wonder.id, span, action), const SizedBox(height: 16.0),
        action(-2, _menuLink(wonderCopy(chinese, 'Explore the timeline'), Icons.timeline)),
        action(-3, _menuLink(wonderCopy(chinese, 'View your collection'), Icons.collections_bookmark)),
        action(-4, _menuLink(wonderCopy(chinese, 'About this app'), Icons.info)),
      ])))),
    placed(16.0, top, 48.0, 48.0, action(-1, Container(alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(24.0)),
      child: Icon(Icons.close, color: AppColors.offWhite)))),
    placed(size.width - 112.0, top, 96.0, 48.0,
      action(-5, wonderAction(localeButton(chinese), AppColors.greyStrong, AppColors.offWhite))),
  ]);
}

Widget wonderAbout(Size size, double top, bool chinese, Widget Function(Widget) back) => Stack(fit: StackFit.expand, children: [
  Container(color: AppColors.black),
  placed(24.0, top + 75.0, size.width - 48.0, size.height - top - 75.0, Column(
    mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 22.0, children: [
      Text('Wonderous', style: TextStyle(fontFamily: 'Yeseva', fontSize: 42.0, color: AppColors.offWhite)),
      Text(wonderCopy(chinese, 'A visual showcase of eight wonders of the world.'), style: wonderStyle(19.0, AppColors.offWhite)),
      Text('© 2022 gskinner · MIT', style: wonderStyle(16.0, AppColors.offWhite)),
      Text('Dart-flavor Osprey port by Nimblesite.', style: wonderStyle(16.0, AppColors.offWhite)),
      Text('Open Access artwork from The Metropolitan Museum of Art. Photography from Unsplash.',
        style: wonderStyle(16.0, AppColors.offWhite)),
    ])),
  museumBack(top, back),
]);

Widget collectibleIcon(MuseumObject item, double size, double alpha) =>
  Opacity(opacity: alpha, child: Image.asset('assets/images/collectibles/3.0x/${item.icon}.png', width: size, height: size));

bool collectionContains(List<String> ids, String id) => foldList(ids, false, (yes, found) => yes || found == id);

const double collectionSectionHeight = 252.0;
const double collectionSectionGap = 24.0;

double collectionPosition(String id) => foldList(museumObjects(), 0.0, (pos, item) =>
  item.id == id && item.icon != 'highlight' ? toFloat(item.wonderId) * (collectionSectionHeight + collectionSectionGap) : pos);

Widget _collectionTile(MuseumObject item, double width, List<String> discovered, List<String> unseen,
    Widget Function(MuseumObject, Widget) open) {
  if (!collectionContains(discovered, item.id)) return SizedBox(width: width, height: 194.0,
    child: Container(color: AppColors.black, alignment: Alignment.center,
      child: collectibleIcon(item, width * .66, .2)));
  final fresh = collectionContains(unseen, item.id);
  final inset = fresh ? 3.0 : 0.0;
  return open(item, Container(width: width, height: 194.0, padding: EdgeInsets.all(inset),
    color: fresh ? AppColors.accent1 : AppColors.black,
    child: museumImage(item, width - inset * 2.0, 194.0 - inset * 2.0, BoxFit.cover)));
}

Widget wonderCollection(Size size, double top, ScrollController scroll, List<String> discovered, List<String> explored, double elapsed, bool chinese,
    Widget Function(Widget) back, Widget Function(MuseumObject, Widget) open, Widget Function(String, Widget) seek) {
  final count = listLength(discovered);
  final unseen = filterList(discovered, (id) => !collectionContains(explored, id));
  final unread = listLength(unseen);
  final width = (size.width - 72.0) / 3.0;
  final listTop = top + (unread == 0 ? 52.0 : 92.0);
  return Stack(fit: StackFit.expand, children: [
    Container(color: AppColors.greyStrong),
    _collectionSections(size, listTop, scroll, width, discovered, unseen, open),
    museumHeading(wonderCopy(chinese, 'Collection'), size, top, [museumBack(top, back, chinese: chinese)]),
    if (unread > 0) _unseenButton(size.width, top, unseen, chinese, seek),
    _collectionProgress(size, count, elapsed, chinese),
  ]);
}

Widget _collectionSections(Size size, double top, ScrollController scroll, double width, List<String> discovered,
    List<String> unseen, Widget Function(MuseumObject, Widget) open) =>
  placed(24.0, top, size.width - 48.0, size.height - top - 80.0, SingleChildScrollView(
    controller: scroll, child: Column(mainAxisSize: MainAxisSize.min, spacing: collectionSectionGap, children: [
        for (final wonder in allWonders()) SizedBox(height: collectionSectionHeight, child: Column(spacing: 20.0, children: [
          Text(wonder.title, style: TextStyle(fontFamily: 'Tenor', fontSize: 20.0, color: AppColors.offWhite)),
          Row(spacing: 12.0, children: [
            for (final item in wonderCollectibles(wonder.id)) _collectionTile(item, width, discovered, unseen, open),
          ]),
        ])),
    ])));

Widget _unseenButton(double width, double top, List<String> unseen, bool chinese, Widget Function(String, Widget) seek) {
  final count = listLength(unseen);
  final label = chinese ? '有 $count 件新文物待探索' : '$count new item${count == 1 ? "" : "s"} to explore';
  return switch (listGet(unseen, 0)) {
    Success(value: final id) => placed(0.0, top + 48.0, width, 40.0,
      seek(id, wonderAction(label, AppColors.black, AppColors.accent1))),
    Error(message: _) => const SizedBox(),
  };
}

Widget _collectionProgress(Size size, int count, double elapsed, bool chinese) =>
    placed(24.0, size.height - 70.0, size.width - 48.0, 54.0, Column(spacing: 12.0, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(_discoveredPercent(count, chinese), style: wonderStyle(15.0, AppColors.accent1)),
        Text(chinese ? '$count/24' : '$count of 24', style: wonderStyle(15.0, AppColors.offWhite)),
      ]),
      LinearProgressIndicator(value: easeOut(unit(elapsed / 1500.0)) * toFloat(count) / 24.0,
        minHeight: 5.0, color: AppColors.accent1, backgroundColor: 0x40FFFFFF),
    ]));

String _discoveredPercent(int count, bool chinese) {
  final percent = (toFloat(count) * 100.0 / 24.0).round();
  return chinese ? '已发现 $percent%' : '$percent% discovered';
}

Widget wonderDiscovery(MuseumObject item, Size size, double top, double elapsed, bool saved, bool chinese,
    Widget Function(Widget) back, Widget Function(Widget) collection) {
  final progress = easeOut(unit(elapsed / 700.0));
  return Stack(fit: StackFit.expand, children: [
    Container(color: AppColors.black),
    Center(child: Opacity(opacity: progress, child: Transform.scale(scale: .8 + progress * .2, child: Column(
      mainAxisSize: MainAxisSize.min, spacing: 16.0, children: [
        Text(wonderCopy(chinese, 'Artifact Discovered'),
          style: TextStyle(fontFamily: 'Yeseva', color: AppColors.offWhite, fontSize: 32.0)),
        ClipRRect(borderRadius: BorderRadius.circular(90.0),
          child: museumImage(item, 180.0, 230.0, BoxFit.cover)),
        Text(item.title, textAlign: TextAlign.center, style: wonderStyle(22.0, AppColors.offWhite)),
        if (!saved) Text("Discovery saved for this session", style: wonderStyle(14.0, AppColors.accent2)),
      ])))),
    placed(24.0, size.height - 80.0, size.width - 48.0, 48.0,
      collection(wonderAction(wonderCopy(chinese, 'view in my collection'), AppColors.offWhite, AppColors.black))),
    museumBack(top, back, chinese: chinese),
  ]);
}

Widget _detailHome(WonderData wonder) => Container(width: 74.0, height: 74.0, padding: EdgeInsets.all(6.0),
  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(37.0)),
  child: wonderMedallion(wonder, 62.0));

Widget _detailTab(String name, bool active, double width) {
  final state = active ? '-active' : '';
  return Container(width: width, height: 60.0, alignment: Alignment.center,
    child: Image.asset('assets/images/_common/3.0x/tab-$name$state.png', width: 32.0, height: 32.0));
}

Widget wonderDetailTabs(WonderData wonder, Size size, double top, int index, Widget Function(int, Widget) action) {
  final available = (size.width - 98.0) * .25;
  final span = available > 100.0 ? 100.0 : available;
  final gap = span > 74.0 ? span - 74.0 : 0.0;
  final x = (size.width - 74.0 - gap - span * 4.0) * .5;
  return Stack(fit: StackFit.expand, children: [
    placed(0.0, top, size.width, size.height - top, Container(color: Colors.white)),
    placed(x, top - 12.0, 74.0, 74.0, action(-1, _detailHome(wonder))),
    placed(x + 74.0 + gap, top + 5.0, span * 4.0, 60.0, Row(children: [
      action(0, _detailTab('editorial', index == 0, span)), action(4, _detailTab('photos', index == 4, span)),
      action(1, _detailTab('artifacts', index == 1, span)), action(2, _detailTab('timeline', index == 2, span)),
    ])),
  ]);
}

Widget _coverTab(String name, String label, bool active) => Column(mainAxisSize: MainAxisSize.min,
  spacing: 6.0, children: [
    Image.asset('assets/images/_common/3.0x/tab-$name.png', width: 24.0, height: 24.0),
    Text(label, style: TextStyle(fontFamily: 'Raleway', fontSize: 10.0,
      color: active ? AppColors.accent1 : AppColors.black)),
  ]);

Widget wonderCoverTabs(Size size, bool chinese, Widget Function(int, Widget) action) =>
  placed(0.0, size.height * .89, size.width, size.height * .11,
    Container(color: Colors.white, padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 14.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: action(0, _coverTab('editorial-active', wonderCopy(chinese, 'About'), true))),
        Expanded(child: action(4, _coverTab('photos', wonderCopy(chinese, 'Photos'), false))),
        Expanded(child: action(1, _coverTab('artifacts', wonderCopy(chinese, 'Artifacts'), false))),
        Expanded(child: action(2, _coverTab('timeline', wonderCopy(chinese, 'Timeline'), false))),
      ])));

Widget wonderDetails(WonderData wonder, Size size, double top, int tab,
    Widget Function(int, Widget) action, Widget Function(Size, double) content) {
  final bottom = size.height - (size.height > 760.0 ? 104.0 : 78.0);
  final y = tab == 0 ? 0.0 : top;
  return Stack(fit: StackFit.expand, children: [
    Container(color: tab == 0 ? wonder.bgColor : AppColors.black),
    placed(0.0, y, size.width, bottom - y, ClipRect(child: content(Size(size.width, bottom - y), top))),
    wonderDetailTabs(wonder, size, bottom, tab, action),
  ]);
}

Widget wonderBackCircle() => Container(
  alignment: Alignment.center,
  decoration: BoxDecoration(color: AppColors.greyStrong, borderRadius: BorderRadius.circular(24.0)),
  child: Text('↑', style: wonderStyle(25.0, AppColors.offWhite)),
);

Widget wonderCoverTransition(WonderData wonder, Size size, double top, bool cover, double elapsed, bool chinese, Widget back,
    Widget Function(int, Widget) tab, Widget Function() underlay) {
  final progress = easeOut(unit(elapsed / 600.0));
  final t = cover ? progress : 1.0 - progress;
  return Stack(fit: StackFit.expand, children: [
    if (!cover) underlay(),
    if (!cover && t > 0.0) EditorialCover(wonder, size, t, 1500.0).build(),
    if (cover) ...[
      WonderIllustration(wonder, size.width, size.height, 1500.0, 0.0, 0.0, t).build(),
      tab(0, EditorialCover(wonder, size, t, elapsed).build()),
      placed(16.0, top, 48.0, 48.0, back), wonderCoverTabs(size, chinese, tab),
    ],
  ]);
}
