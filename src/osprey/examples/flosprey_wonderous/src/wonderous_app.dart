// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=App

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_art.dart';
import 'wonderous_home.dart';
import 'wonderous_widgets.dart';
import 'wonderous_timeline.dart';
import 'wonderous_editorial_data.dart';
import 'wonderous_editorial.dart';

/// [FLUTTER-APP-WONDEROUS] Selected screens from gskinner's Wonderous.
class WonderousApp extends StatefulWidget {
  const WonderousApp({super.key});

  @override
  State<WonderousApp> createState() => AppState();
}

class AppState extends State<WonderousApp> {
  int wonderIndex = 0;
  bool inDetails = false;
  int tabIndex = 0;
  int artifactFilter = 0;
  int selectedArtifact = 0;
  bool globalTimeline = false;
  double eventScroll = 0.0;
  int collectionFilter = 0;
  List<int> discovered = const <int>[];
  bool menu = false;
  bool cover = false;
  int started = -1;
  int built = -1;
  int fadeFrom = -1;
  double direction = 0.0;
  int previous = 0;
  double released = 0.0;
  bool returning = false;

  void _turn(int step) {
    if (step == 0) return;
    previous = wonderIndex;
    released = dragOffset().dx;
    selectWonder(satAdd(wonderIndex, step));
    direction = step < 0 ? -1.0 : 1.0;
    returning = false;
    _restart();
  }

  void _showCover(bool value) => setState(() {
    cover = value;
    returning = !value;
    menu = false;
    direction = 0.0;
    _restart();
  });

  void _motion() {
    final delta = dragOffset();
    if (isDragging() || menu) return;
    if (inDetails && (tabIndex == 2 || tabIndex == 0)) return;
    if (delta.dy > 75.0) {
      if (inDetails) goHome();
      if (cover) _showCover(false);
    } else if (cover && delta.dy < -75.0) {
      openDetails(0);
    } else if (!cover && !inDetails) {
      final distance = delta.dx < 0.0 ? -delta.dx : delta.dx;
      if (delta.dy <= -100.0 && -delta.dy > distance) {
        _showCover(true);
      } else if (distance > 45.0) {
        _turn(delta.dx < 0.0 ? 1 : -1);
      }
    }
  }

  void _restart() { started = frameTimeMs(); built = -1; fadeFrom = -1; }

  /// Ms since `fadeIn()` began: flutter_animate plays it from `Future.delayed(Duration.zero)`, the frame after the
  /// screen first built, while the illustration's controller starts on the build frame itself.
  double _fade() {
    final now = frameTimeMs();
    if (now == 0) return 1500.0;
    if (built < 0) built = now;
    if (fadeFrom < 0 && now > built) fadeFrom = now;
    return fadeFrom < 0 ? 0.0 : toFloat(satSub(now, fadeFrom));
  }

  double _elapsed() {
    final now = frameTimeMs();
    if (started < 0) started = now;
    final ms = now == 0 ? 1500.0 : toFloat(satSub(now, started));
    if (ms < 1500.0 && !isDragging()) scheduleFrame();
    return ms;
  }

  double _top(Size size) => size.height > 840.0 ? 56.0 : 46.0;

  Widget _roundCircle(int mode) => GestureDetector(
    onTap: () => mode == 2 ? goHome() : (mode == 1 ? _showCover(false) : setState(() { menu = true; })),
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.greyStrong, borderRadius: BorderRadius.circular(30.0)),
      child: mode > 0 ? Text('↑', style: wonderStyle(25.0, AppColors.offWhite))
          : Image.asset('assets/images/_common/icons/3.0x/icon-menu.png', width: 40.0, height: 40.0),
    ),
  );

  Widget _roundButton(bool back, Size size) {
    final diameter = back ? 48.0 : 56.0;
    return placed(16.0, _top(size), diameter, diameter, _roundCircle(back ? 1 : 0));
  }

  Widget _dot(int i) {
    final active = i == wonderIndex;
    return GestureDetector(onTap: () => _turn(satSub(i, wonderIndex)),
      child: Container(width: active ? 24.0 : 16.0, height: 38.0, alignment: Alignment.center,
        child: Container(width: active ? 16.0 : 8.0, height: 8.0,
          decoration: BoxDecoration(color: active ? AppColors.offWhite : Colors.transparent,
            border: Border.all(color: AppColors.offWhite, width: 1.0), borderRadius: BorderRadius.circular(4.0)))));
  }

  Widget _controls(Size size, double pull) => Stack(fit: StackFit.expand, children: [
    _roundButton(false, size),
    placed(0.0, size.height * .847 - 19.0, size.width, 38.0,
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (final i in [0,1,2,3,4,5,6,7]) _dot(i)])),
    placed(0.0, size.height * .915 - 28.0 - pull * 32.0, size.width, 56.0,
      GestureDetector(onTap: () => _showCover(true), child: Center(child: Text('Swipe up to explore',
        style: TextStyle(fontFamily: 'Raleway', fontSize: 14.0, color: AppColors.offWhite))))),
  ]);

  Widget _menu(WonderData w) => Container(color: AppColors.black,
    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 70.0),
    child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      _homeTopBar(),
      Text(w.title, style: TextStyle(fontFamily: 'Yeseva', fontSize: 36.0, color: AppColors.offWhite), textAlign: TextAlign.center),
      Text(w.era, style: wonderStyle(16.0, AppColors.offWhite)),
      Text(w.tagline, style: wonderStyle(16.0, AppColors.accent2), softWrap: true, textAlign: TextAlign.center),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _stepPill('Prev', -1), GestureDetector(onTap: () => openDetails(0),
          child: wonderPrimaryCtaView('Explore Wonder', Icons.arrow_forward)), _stepPill('Next', 1)]),
      GestureDetector(onTap: () => setState(() { menu = false; }), child: wonderPillView('Close', false,
        AppColors.accent1, AppColors.black, AppColors.offWhite)),
    ]));

  Widget _coverTab(String name, String label, int tab) => Expanded(child: GestureDetector(
    onTap: () => openDetails(tab), child: Column(mainAxisSize: MainAxisSize.min, spacing: 6.0, children: [
      Image.asset('assets/images/_common/3.0x/tab-$name.png', width: 24.0, height: 24.0),
      Text(label, style: TextStyle(fontFamily: 'Raleway', fontSize: 10.0,
        color: tab == 0 ? AppColors.accent1 : AppColors.black)),
    ])));

  Widget _coverNav(Size size) => placed(0.0, size.height * .89, size.width, size.height * .11,
    Container(color: Colors.white, padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 14.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _coverTab('editorial-active', 'About', 0), _coverTab('photos', 'Photos', 4),
        _coverTab('artifacts', 'Artifacts', 1), _coverTab('timeline', 'Timeline', 2),
      ])));

  Widget _illustration(WonderData w, Size size, double elapsed, double pull, double t) {
    final travel = 1.0 - easeOut(unit(elapsed / 600.0));
    final start = direction == 0.0 ? 0.0 : direction * size.width + released;
    final page = isDragging() && !cover ? dragOffset().dx : start * travel;
    final turning = direction != 0.0 && elapsed < 450.0;
    return Stack(fit: StackFit.expand, children: [
      if (turning) WonderIllustration(wonderAt(previous), size.width, size.height,
        elapsed, page - direction * size.width, 0.0, 0.0, departing: true).build(),
      if (!turning) Container(color: w.skyTint),
      WonderIllustration(w, size.width, size.height, cover || returning ? 1500.0 : elapsed, page, pull, t).build(),
    ]);
  }

  void _handleHome(int action) {
    if (action == -1) {
      setState(() { menu = true; });
    } else if (action == -2) {
      _showCover(true);
    } else {
      _turn(satSub(action == 7 ? 0 : satAdd(action, 1), wonderIndex));
    }
  }

  Widget _target(Box box, int action) => placed(box.x, box.y, box.w, box.h,
    GestureDetector(onTap: () => _handleHome(action), child: Container(color: Colors.transparent)));

  Widget _interactiveHome(WonderData w, Size size, double elapsed) {
    return Stack(fit: StackFit.expand, children: [
      homeScreen(w.id, w.bgColor, size.width, size.height, elapsed, _fade()),
      _target(menuBox, -1),
      _target(arrowBox(size.width, size.height), -2),
      for (final i in [0,1,2,3,4,5,6,7]) _target(dotBox(i, size.width, size.height), i),
    ]);
  }

  Widget _buildHome(WonderData w, Size size) {
    if (menu) return _menu(w);
    final elapsed = _elapsed();
    final pull = isDragging() ? unit(-dragOffset().dy / 150.0) : 0.0;
    final progress = easeOut(unit(elapsed / 600.0));
    final t = cover ? progress : (returning ? 1.0 - progress : 0.0);
    if (!cover && !returning && hasHomeScreen(w.id)) return _interactiveHome(w, size, elapsed);
    return Stack(fit: StackFit.expand, children: [
      _illustration(w, size, elapsed, pull, t),
      if (returning && t > 0.0) EditorialCover(w, size, t, 1500.0).build(),
      if (!cover) _controls(size, pull),
      if (cover) ...[
        GestureDetector(onTap: () => openDetails(0), child: EditorialCover(w, size, t, elapsed).build()),
        _roundButton(true, size), _coverNav(size),
      ],
    ]);
  }


  void selectWonder(int idx) => setState(() {
    wonderIndex = idx < 0 ? 7 : (idx > 7 ? 0 : idx);
    artifactFilter = 0;
    selectedArtifact = 0;
  });

  void openDetails(int tab) => setState(() {
    inDetails = true;
    cover = false;
    menu = false;
    tabIndex = tab;
    globalTimeline = false;
    eventScroll = 0.0;
    _restart();
  });

  void goHome() => setState(() { inDetails = false; direction = 0.0; returning = false; _restart(); });
  void pickArtifact(int idx) => setState(() { selectedArtifact = idx; });
  void discoverItem(int id) => setState(() { discovered = markCollectible(discovered, id); });

  void _applyChoice(int group, int value) => setState(() {
    if (group == 1) {
      artifactFilter = value;
      selectedArtifact = 0;
    } else if (group == 2) {
      globalTimeline = value == 1;
    } else {
      collectionFilter = value;
    }
  });

  void jumpToWonder(int idx) => setState(() {
    wonderIndex = idx;
    globalTimeline = false;
    tabIndex = 0;
    eventScroll = 0.0;
    selectedArtifact = 0;
  });

  Widget _choicePill(String label, bool active, int group, int value, int activeBg, int activeFg) =>
      GestureDetector(onTap: () => _applyChoice(group, value), child: wonderPillView(label, active, activeBg, activeFg, AppColors.offWhite));

  Widget _darkPill(String label, bool active, int group, int value) =>
      _choicePill(label, active, group, value, AppColors.accent1, AppColors.black);

  Widget _navPill(String label, bool active, int tab) =>
      GestureDetector(onTap: () => openDetails(tab), child: wonderPillView(label, active, AppColors.accent1, AppColors.black, AppColors.offWhite));

  Widget _stepPill(String label, int delta) => GestureDetector(
    onTap: () => selectWonder(delta < 0 ? satSub(wonderIndex, 1) : satAdd(wonderIndex, 1)),
    child: wonderPillView(label, false, AppColors.accent1, AppColors.black, AppColors.offWhite),
  );

  List<ArtifactData> _filteredArtifacts(int wonderId) {
    final items = artifactsFor(wonderId);
    if (artifactFilter == 0) {
      return items;
    }
    final wanted = artifactFilter == 1 ? catSculpture : (artifactFilter == 2 ? catArchitecture : catRelic);
    return filterList(items, (a) => a.category == wanted);
  }

  Widget _homeTopBar() {
    final count = listLength(discovered);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('WONDEROUS', style: wonderEyebrowStyle(AppColors.accent1)),
        Row(mainAxisSize: MainAxisSize.min, spacing: 8.0, children: [_navPill('Timeline', false, 2), _navPill('$count / 24', count > 0, 3)]),
      ],
    );
  }

  Widget _tabShell(int bg, List<Widget> children) => Container(
    color: bg, padding: EdgeInsets.all(16.0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10.0, children: children),
  );

  double _verticalScroll() {
    final offset = eventScroll - dragOffset().dy;
    final scroll = offset < 0.0 ? 0.0 : offset;
    if (!isDragging()) eventScroll = scroll;
    return scroll;
  }

  Widget _editorialLead(WonderData w, EditorialData ed) {
    final lead = switch (listGet(collectiblesFor(w.id), 0)) {
      Success(value: final c) => c,
      Error(message: _) => const CollectibleData(0, 0, 'Relic', 'Wonder artifact'),
    };
    final found = hasCollectible(discovered, lead.id);
    final claim = GestureDetector(
      onTap: () => discoverItem(lead.id),
      child: Text(found ? 'Collected' : 'Claim', style: const TextStyle(fontFamily: 'B612Mono', fontSize: 11.0, color: AppColors.accent3)),
    );
    final openCol = GestureDetector(
      onTap: () => openDetails(3),
      child: const Text('Collection', style: TextStyle(fontFamily: 'Raleway', fontSize: 12.0, weight: 600, color: AppColors.accent3)),
    );
    return editorialCollectibleCard(ed.collectibleIcon, lead.title, found, claim, openCol);
  }

  Widget _editorialTab(WonderData w, Size size, double topInset) {
    final ed = editorialFor(w.id);
    return WonderEditorialScreen(
      wonder: w, data: ed, size: size, topInset: topInset, scroll: _verticalScroll(),
      backButton: _roundCircle(2), collectibleCard: _editorialLead(w, ed),
    ).build();
  }

  Widget _artifactsTab(WonderData w) {
    final shown = _filteredArtifacts(w.id);
    final count = listLength(shown);
    final activeIdx = count > 0 && selectedArtifact < count ? selectedArtifact : 0;
    final nextIdx = count > 0 && satAdd(activeIdx, 1) < count ? satAdd(activeIdx, 1) : 0;
    final nextBtn = GestureDetector(onTap: () => pickArtifact(nextIdx), child: wonderPillView('Next Artifact', true, AppColors.accent1, AppColors.black, AppColors.offWhite));
    final featured = switch (listGet(shown, activeIdx)) {
      Success(value: final a) => artifactShowcaseView(a, activeIdx, count, nextBtn),
      Error(message: _) => Text('No artifacts match this filter.', style: wonderStyle(14.0, AppColors.accent2)),
    };
    return _tabShell(AppColors.black, [
      Row(spacing: 8.0, children: [_darkPill('All', artifactFilter == 0, 1, 0), _darkPill(catSculpture, artifactFilter == 1, 1, 1), _darkPill(catArchitecture, artifactFilter == 2, 1, 2), _darkPill(catRelic, artifactFilter == 3, 1, 3)]),
      featured,
      Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8.0, children: _artifactList(shown, activeIdx, 0, [])),
    ]);
  }

  List<Widget> _artifactList(List<ArtifactData> items, int activeIdx, int idx, List<Widget> acc) {
    return switch (listGet(items, idx)) {
      Error(message: _) => acc,
      Success(value: final item) => _artifactList(items, activeIdx, satAdd(idx, 1), listAppend(acc, GestureDetector(onTap: () => pickArtifact(idx), child: artifactTileView(item, idx == activeIdx)))),
    };
  }

  Widget _globalTimeline(WonderData w) => _tabShell(AppColors.black, [
    GestureDetector(onTap: () => _applyChoice(2, 0), child: Row(spacing: 12.0, children: [
      Icon(Icons.arrow_back, color: AppColors.offWhite), Text('All 8 Wonders', style: wonderStyle(19.0, AppColors.offWhite)),
    ])),
    Text(w.title, style: TextStyle(fontFamily: 'Yeseva', fontSize: 23.0, color: AppColors.offWhite)),
    ...mapList(allWonders(), (item) => GestureDetector(onTap: () => jumpToWonder(item.id),
      child: worldEraRowView(item, item.id == w.id))),
  ]);

  Widget _timelineAction(Widget child) => GestureDetector(onTap: () => _applyChoice(2, 1),
    child: Container(alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.greyStrong,
      borderRadius: BorderRadius.circular(child is Text ? 8.0 : 20.0)), child: child));

  Widget _eventSheet(WonderTimeline view) {
    final scroll = _verticalScroll();
    final t = easeOut(unit((view.elapsed - 100.0) / 600.0));
    return Stack(fit: StackFit.expand, children: [
      view.header(),
      Opacity(opacity: t, child: Transform.translate(offset: Offset(0.0, 100.0 * (1.0 - t)),
        child: view.events(scroll))),
    ]);
  }

  Widget _timelineTab(WonderData w, Size size) {
    if (globalTimeline) return _globalTimeline(w);
    final view = WonderTimeline(w, Size(size.width, size.height - 16.0), _elapsed());
    return Stack(fit: StackFit.expand, children: [
      placed(0.0, 16.0, size.width, size.height - 127.0,
        _eventSheet(view)),
      placed(size.width - 56.0, 12.0, 40.0, 40.0, _timelineAction(
        Image.asset('assets/images/_common/icons/3.0x/icon-timeline.png', width: 32.0, height: 32.0))),
      placed(24.0, size.height - 79.0, size.width - 48.0, 47.0, _timelineAction(
        Text('OPEN GLOBAL TIMELINE', style: TextStyle(fontFamily: 'Raleway', fontSize: 14.0,
          weight: 700, color: Colors.white, letterSpacing: .6)))),
    ]);
  }

  List<CollectibleData> _visibleCollectibles(int wonderId) {
    if (collectionFilter == 0) {
      return collectiblesFor(wonderId);
    }
    final every = allCollectibles();
    return listTake(collectionFilter == 2 ? filterList(every, (c) => hasCollectible(discovered, c.id)) : every, 5);
  }

  Widget _collectionTab(WonderData w) {
    final foundCount = listLength(discovered);
    final items = _visibleCollectibles(w.id);
    final cards = listLength(items) > 0
        ? mapList(items, (c) => GestureDetector(onTap: () => discoverItem(c.id), child: collectibleCardView(c, hasCollectible(discovered, c.id))))
        : [Text('Tap any collectible or Claim in Editorial to begin.', style: wonderStyle(13.0, AppColors.accent2), softWrap: true)];
    return _tabShell(AppColors.black, [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Artifact Collection', style: wonderStyle(18.0, AppColors.offWhite, weight: 700)), Text('$foundCount / 24 Discovered', style: wonderStyle(12.0, AppColors.accent1, weight: 500))]),
      LinearProgressIndicator(value: toFloat(foundCount) / 24.0, color: AppColors.accent1, backgroundColor: AppColors.greyStrong, minHeight: 8.0),
      Row(spacing: 8.0, children: [_darkPill('This Wonder', collectionFilter == 0, 3, 0), _darkPill('All', collectionFilter == 1, 3, 1), _darkPill('Discovered', collectionFilter == 2, 3, 2)]),
      Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8.0, children: cards),
    ]);
  }

  Widget _detailsBody(WonderData w, double width) => switch (tabIndex) {
    1 => _artifactsTab(w),
    4 => Center(child: Image.asset('assets/images/${w.folder}/2.0x/photo-1.jpg', width: width, height: width * 1376.0 / 1200.0)),
    _ => _collectionTab(w),
  };

  Widget _homeButton(WonderData w) => GestureDetector(onTap: () => goHome(),
    child: Container(width: 74.0, height: 74.0, padding: EdgeInsets.all(6.0),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(37.0)),
      child: ClipRRect(borderRadius: BorderRadius.circular(31.0), child: Container(color: w.fgColor,
        child: Image.asset('assets/images/${w.folder}/3.0x/wonder-button.png', width: 62.0, height: 62.0)))));

  Widget _tabButton(String name, int tab, double width) {
    final state = tabIndex == tab ? '-active' : '';
    return GestureDetector(onTap: () => openDetails(tab),
      child: Container(width: width, height: 60.0, alignment: Alignment.center,
        child: Image.asset('assets/images/_common/3.0x/tab-$name$state.png', width: 32.0, height: 32.0)));
  }

  Widget _detailsNavBar(WonderData w, Size size, double top) {
    final available = (size.width - 98.0) * .25;
    final span = available > 100.0 ? 100.0 : available;
    final gap = span > 74.0 ? span - 74.0 : 0.0;
    final x = (size.width - 74.0 - gap - span * 4.0) * .5;
    return Stack(fit: StackFit.expand, children: [
      placed(0.0, top, size.width, size.height - top, Container(color: Colors.white)),
      placed(x, top - 12.0, 74.0, 74.0, _homeButton(w)),
      placed(x + 74.0 + gap, top + 5.0, span * 4.0, 60.0, Row(children: [
        _tabButton('editorial', 0, span), _tabButton('photos', 4, span),
        _tabButton('artifacts', 1, span), _tabButton('timeline', 2, span),
      ])),
    ]);
  }

  Widget _detailPage(WonderData w, Size size) {
    if (tabIndex == 2) return _timelineTab(w, size);
    return Scaffold(
      backgroundColor: Color(tabIndex == 0 ? AppColors.offWhite : AppColors.black),
      appBar: AppBar(
        backgroundColor: w.bgColor,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AppColors.offWhite), onPressed: () => goHome()),
        title: Text(w.title, style: wonderStyle(18.0, AppColors.offWhite, weight: 700), overflow: TextOverflow.ellipsis),
        actions: [GestureDetector(onTap: () => goHome(), child: wonderPillView('Wonders', false, AppColors.accent1, AppColors.black, AppColors.offWhite))],
      ),
      body: _detailsBody(w, size.width < size.height * .65 ? size.width : size.height * .65),
    );
  }

  Widget _buildDetails(WonderData w, Size size) {
    final top = _top(size);
    final bottom = size.height - (size.height > 760.0 ? 104.0 : 78.0);
    return Stack(fit: StackFit.expand, children: [
      Container(color: tabIndex == 2 ? AppColors.black : w.bgColor),
      tabIndex == 0
          ? placed(0.0, 0.0, size.width, bottom, ClipRect(child: _editorialTab(w, Size(size.width, bottom), top)))
          : placed(0.0, top, size.width, bottom - top, ClipRect(child: _detailPage(w, Size(size.width, bottom - top)))),
      _detailsNavBar(w, size, bottom),
    ]);
  }

  @override
  Widget build(BuildContext _context) {
    _motion();
    final wonder = wonderAt(wonderIndex);
    final size = MediaQuery.sizeOf(_context);
    return MaterialApp(title: 'Wonderous', theme: ThemeData.dark(), home: inDetails ? _buildDetails(wonder, size) : _buildHome(wonder, size));
  }
}

void main() {
  runApp(const WonderousApp());
}
