// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=App

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_art.dart';
import 'wonderous_widgets.dart';

/// Wonderous: an interactive architectural showcase of 8 World Wonders
/// inspired by gskinner's Wonderous app, ported to Dart-flavor Osprey.
class WonderousApp extends StatefulWidget {
  const WonderousApp({super.key});

  @override
  State<WonderousApp> createState() => AppState();
}

class AppState extends State<WonderousApp> {
  int wonderIndex = 0;
  bool inDetails = false;
  int tabIndex = 0;
  int editorialSection = 0;
  int artifactFilter = 0;
  int selectedArtifact = 0;
  bool globalTimeline = false;
  int collectionFilter = 0;
  List<int> discovered = const <int>[];

  void selectWonder(int idx) => setState(() {
    wonderIndex = idx < 0 ? 7 : (idx > 7 ? 0 : idx);
    editorialSection = 0;
    artifactFilter = 0;
    selectedArtifact = 0;
  });

  void openDetails(int tab) => setState(() {
    inDetails = true;
    tabIndex = tab;
  });

  void goHome() => setState(() { inDetails = false; });
  void setTab(int idx) => setState(() { tabIndex = idx; });
  void pickArtifact(int idx) => setState(() { selectedArtifact = idx; });
  void discoverItem(int id) => setState(() { discovered = markCollectible(discovered, id); });

  void _applyChoice(int group, int value) => setState(() {
    if (group == 0) {
      editorialSection = value;
    } else if (group == 1) {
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
    editorialSection = 0;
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

  Widget _dot(int idx) => GestureDetector(
    onTap: () => selectWonder(idx),
    child: Container(
      width: idx == wonderIndex ? 24.0 : 8.0, height: 8.0,
      decoration: BoxDecoration(color: idx == wonderIndex ? AppColors.accent1 : AppColors.dotIdle, borderRadius: BorderRadius.circular(4.0)),
    ),
  );

  Widget _homeIdentity(WonderData w) => Column(
    mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, spacing: 8.0,
    children: [
      Text('${w.region} · WONDER ${satAdd(w.id, 1)} OF 8', style: wonderEyebrowStyle(AppColors.accent1)),
      Text(w.title, style: wonderStyle(26.0, AppColors.offWhite, weight: 700, height: 1.18), textAlign: TextAlign.center),
      Text(w.tagline, style: wonderStyle(14.0, AppColors.accent2, height: 1.42), softWrap: true, textAlign: TextAlign.center),
    ],
  );

  Widget _homeFooter() => Column(
    mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, spacing: 14.0,
    children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 8.0, children: [_dot(0), _dot(1), _dot(2), _dot(3), _dot(4), _dot(5), _dot(6), _dot(7)]),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center,
        children: [_stepPill('Prev', -1), GestureDetector(onTap: () => openDetails(0), child: wonderPrimaryCtaView('Explore Wonder', Icons.arrow_forward)), _stepPill('Next', 1)],
      ),
      Text('8 World Wonders · 24 Artifacts & Collectibles', style: wonderStyle(11.0, AppColors.accent2, weight: 500, letterSpacing: 0.5)),
    ],
  );

  Widget _buildHome(WonderData w) => Scaffold(
    backgroundColor: Color(w.bgColor),
    body: Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [_homeTopBar(), wonderHeroArt(w), _homeIdentity(w), _homeFooter()]),
    ),
  );

  Widget _tabShell(int bg, List<Widget> children) => Container(
    color: bg, padding: EdgeInsets.all(16.0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10.0, children: children),
  );

  Widget _editorialLead(WonderData w) {
    final lead = switch (listGet(collectiblesFor(w.id), 0)) {
      Success(value: final c) => c,
      Error(message: _) => const CollectibleData(0, 0, 'Relic', 'Wonder artifact'),
    };
    final found = hasCollectible(discovered, lead.id);
    final claim = GestureDetector(onTap: () => discoverItem(lead.id), child: wonderPillView(found ? 'Collected' : 'Claim', !found, AppColors.accent1, AppColors.black, AppColors.accent1));
    return discoveryBannerView(lead, found, claim);
  }

  Widget _editorialTab(WonderData w) {
    final copy = editorialSection == 0 ? w.history : (editorialSection == 1 ? w.architecture : w.geography);
    return _tabShell(AppColors.offWhite, [
      Row(spacing: 8.0, children: [factBox('REGION', w.region), factBox('ERA', w.era), factBox('CULTURE', w.culture)]),
      Row(spacing: 8.0, children: [_choicePill('History', editorialSection == 0, 0, 0, w.bgColor, AppColors.offWhite), _choicePill(catArchitecture, editorialSection == 1, 0, 1, w.bgColor, AppColors.offWhite), _choicePill('Geography', editorialSection == 2, 0, 2, w.bgColor, AppColors.offWhite)]),
      framedBox(bg: AppColors.creamCard, border: AppColors.creamCard, radius: 14.0, padH: 14.0, padV: 14.0, child: Text(copy, style: wonderStyle(14.0, AppColors.body, height: 1.42), softWrap: true)),
      quoteCard(w.quote, w.quoteAuthor),
      _editorialLead(w),
    ]);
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

  Widget _timelineTab(WonderData w) {
    final rows = globalTimeline
        ? mapList(allWonders(), (item) => GestureDetector(onTap: () => jumpToWonder(item.id), child: worldEraRowView(item, item.id == w.id)))
        : mapList(eventsFor(w.id), (ev) => timelineCard(ev));
    return _tabShell(AppColors.black, [
      Row(spacing: 8.0, children: [_darkPill('Wonder Era', !globalTimeline, 2, 0), _darkPill('All 8 Wonders', globalTimeline, 2, 1)]),
      Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8.0, children: rows),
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

  Widget _detailsBody(WonderData w) => switch (tabIndex) {
    0 => _editorialTab(w),
    1 => _artifactsTab(w),
    2 => _timelineTab(w),
    _ => _collectionTab(w),
  };

  Widget _detailsNavBar() => BottomNavigationBar(
    backgroundColor: AppColors.black, selectedItemColor: AppColors.accent1, unselectedItemColor: AppColors.greyMedium,
    currentIndex: tabIndex, onTap: (idx) => setTab(idx),
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.auto_stories, size: 20.0), label: 'Editorial'),
      BottomNavigationBarItem(icon: Icon(Icons.museum, size: 20.0), label: 'Artifacts'),
      BottomNavigationBarItem(icon: Icon(Icons.timeline, size: 20.0), label: 'Timeline'),
      BottomNavigationBarItem(icon: Icon(Icons.collections_bookmark, size: 20.0), label: 'Collection'),
    ],
  );

  Widget _buildDetails(WonderData w) => Scaffold(
    backgroundColor: Color(tabIndex == 0 ? AppColors.offWhite : AppColors.black),
    appBar: AppBar(
      backgroundColor: w.bgColor,
      leading: IconButton(icon: Icon(Icons.arrow_back, color: AppColors.offWhite), onPressed: () => goHome()),
      title: Text(w.title, style: wonderStyle(18.0, AppColors.offWhite, weight: 700), overflow: TextOverflow.ellipsis),
      actions: [GestureDetector(onTap: () => goHome(), child: wonderPillView('Wonders', false, AppColors.accent1, AppColors.black, AppColors.offWhite))],
    ),
    body: _detailsBody(w),
    bottomNavigationBar: _detailsNavBar(),
  );

  @override
  Widget build(BuildContext _context) {
    final wonder = wonderAt(wonderIndex);
    return MaterialApp(title: 'Wonderous', theme: ThemeData.dark(), home: inDetails ? _buildDetails(wonder) : _buildHome(wonder));
  }
}

void main() {
  runApp(const WonderousApp());
}
