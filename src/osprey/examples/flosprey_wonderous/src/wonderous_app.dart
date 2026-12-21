// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=App

import 'package:flutter/material.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_art.dart';
import 'wonderous_home.dart';
import 'wonderous_timeline.dart';
import 'wonderous_editorial_data.dart';
import 'wonderous_editorial.dart';
import "wonderous_museum.dart";
import "wonderous_museum_data.dart";
import "wonderous_extras.dart";
import "wonderous_photos.dart";
import "wonderous_world.dart";
import "wonderous_saved_collection.dart";

/// [FLUTTER-APP-WONDEROUS] A Dart-flavor port from gskinner's Wonderous.
class WonderousApp extends StatefulWidget {
  const WonderousApp({super.key});

  @override
  State<WonderousApp> createState() => AppState();
}

class AppState extends State<WonderousApp> {
  int wonderIndex = 0;
  bool inDetails = false;
  int tabIndex = 0;
  bool browsingMuseum = false;
  String openObjectId = "";
  bool museumFullscreen = false;
  int artifactDirection = 0;
  int selectedArtifact = 0;
  bool globalTimeline = false;
  bool worldFromMenu = false;
  double worldScroll = 0.0;
  double eventScroll = 0.0;
  bool about = false;
  String discovery = "";
  int photoX = 3;
  int photoY = 2;
  double photoDX = 0.0;
  double photoDY = 0.0;
  bool photoFullscreen = false;
  List<String> discovered = const <String>[];
  bool collectionLoaded = false;
  int collectionFrom = -1;
  String collectionDirectory = "";
  bool discoverySaved = true;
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
    if (isDragging() || menu || discovery != "") return;
    if (inDetails && tabIndex == 4) {
      _photoGesture(delta);
      return;
    }
    if (inDetails && tabIndex == 3) return;
    if (inDetails && (tabIndex == 2 || tabIndex == 0)) return;
    if (inDetails && tabIndex == 1) {
      _artifactGesture(delta);
      return;
    }
    if (delta.dy > 75.0) {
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
    onTap: () => mode == 2 ? goHome() : _showCover(false),
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.greyStrong, borderRadius: BorderRadius.circular(24.0)),
      child: Text('↑', style: wonderStyle(25.0, AppColors.offWhite)),
    ),
  );

  Widget _roundButton(Size size) => placed(16.0, _top(size), 48.0, 48.0, _roundCircle(1));

  void _handleHome(int action) {
    if (action == -1) {
      _openMenu();
    } else if (action == -2) {
      _showCover(true);
    } else {
      _turn(satSub(action == 7 ? 0 : satAdd(action, 1), wonderIndex));
    }
  }

  Widget _target(Box box, int action) => placed(box.x, box.y, box.w, box.h,
    GestureDetector(onTap: () => _handleHome(action), child: Container(color: Colors.transparent)));

  Widget _interactiveHome(WonderData w, Size size, double elapsed) {
    final old = wonderAt(previous);
    final travel = direction == 0.0 ? 0.0 : (direction * size.width + released) * (1.0 - easeOut(unit(elapsed / 600.0)));
    final page = isDragging() ? dragOffset().dx : travel;
    return Stack(fit: StackFit.expand, children: [
      if (direction != 0.0 && elapsed < 600.0)
        placed(page - direction * size.width, 0.0, size.width, size.height,
          homeScreen(old.id, old.bgColor, size.width, size.height, 1500.0, 1500.0)),
      placed(page, 0.0, size.width, size.height, homeScreen(w.id, w.bgColor, size.width, size.height, elapsed, _fade())),
      _target(menuBox, -1),
      _target(arrowBox(size.width, size.height), -2),
      for (final i in [0,1,2,3,4,5,6,7]) _target(dotBox(i, size.width, size.height), i),
    ]);
  }

  Widget _buildHome(WonderData w, Size size) {
    if (about) return wonderAbout(size, _top(size), _aboutBack);
    if (menu) return wonderMenu(w, size, _top(size), _elapsed(),
      homeScreen(w.id, w.bgColor, size.width, size.height, 1500.0, 1500.0), _menuAction);
    final elapsed = _elapsed();
    final progress = easeOut(unit(elapsed / 600.0));
    final t = cover ? progress : (returning ? 1.0 - progress : 0.0);
    if (!cover && !returning) return _interactiveHome(w, size, elapsed);
    return Stack(fit: StackFit.expand, children: [
      if (returning) _interactiveHome(w, size, 1500.0),
      if (cover) WonderIllustration(w, size.width, size.height, 1500.0, 0.0, 0.0, t).build(),
      if (returning && t > 0.0) EditorialCover(w, size, t, 1500.0).build(),
      if (cover) ...[
        GestureDetector(onTap: () => openDetails(0), child: EditorialCover(w, size, t, elapsed).build()),
        _roundButton(size), wonderCoverTabs(size, _detailTabAction),
      ],
    ]);
  }

  void selectWonder(int idx) => setState(() {
    wonderIndex = idx < 0 ? 7 : (idx > 7 ? 0 : idx);
    selectedArtifact = 0;
  });

  void openDetails(int tab) => setState(() {
    inDetails = true;
    cover = false;
    menu = false;
    tabIndex = tab;
    photoX = 3;
    photoY = 2;
    photoDX = 0.0;
    photoDY = 0.0;
    photoFullscreen = false;
    browsingMuseum = false;
    openObjectId = "";
    museumFullscreen = false;
    artifactDirection = 0;
    globalTimeline = false;
    eventScroll = 0.0;
    _restart();
  });

  void goHome() => setState(() { inDetails = false; direction = 0.0; returning = false; _restart(); });
  void jumpToWonder(int idx) => setState(() {
    wonderIndex = idx;
    globalTimeline = false;
    tabIndex = 0;
    eventScroll = 0.0;
    selectedArtifact = 0;
  });

  double _verticalScroll() {
    final offset = eventScroll - dragOffset().dy;
    final scroll = offset < 0.0 ? 0.0 : offset;
    if (!isDragging()) eventScroll = scroll;
    return scroll;
  }

  Widget _editorialTab(WonderData w, Size size, double topInset) {
    final ed = editorialFor(w.id);
    return WonderEditorialScreen(
      wonder: w, data: ed, size: size, topInset: topInset, scroll: _verticalScroll(),
      backButton: _roundCircle(2), collectibleCard: _hiddenItem(w.id, 0, 128.0),
    ).build();
  }

  void _artifactGesture(Offset delta) {
    if (browsingMuseum || openObjectId != '') return;
    if (delta.dx < -42.0) _turnArtifact(1);
    if (delta.dx > 42.0) _turnArtifact(-1);
  }

  void _turnArtifact(int step) => setState(() {
    final count = listLength(wonderHighlights(wonderIndex));
    selectedArtifact = wrappedPage(satAdd(selectedArtifact, step), count);
    artifactDirection = step;
    _restart();
  });

  void _openMuseumObject(MuseumObject item) => setState(() {
    openObjectId = item.id;
    eventScroll = 0.0;
  });

  void _browseMuseum(bool value) => setState(() {
    browsingMuseum = value;
    eventScroll = 0.0;
  });

  void _closeMuseumObject() => setState(() {
    if (museumFullscreen) {
      museumFullscreen = false;
    } else {
      openObjectId = '';
    }
    eventScroll = 0.0;
  });

  Widget _museumObjectView(MuseumObject item, Size size) {
    if (museumFullscreen) return Stack(fit: StackFit.expand, children: [
      museumImage(item, size.width, size.height, BoxFit.contain), museumBack(0.0, _museumObjectBackAction),
    ]);
    return museumDetails(item, size, 0.0, _verticalScroll(), _museumObjectBackAction,
      (child) => GestureDetector(onTap: () => setState(() { museumFullscreen = item.hasImage; }), child: child));
  }

  Widget _artifactPageAction(int step, Widget child) =>
    GestureDetector(onTap: () => _turnArtifact(step), child: child);

  Widget _museumObjectAction(MuseumObject item, Widget child) =>
    GestureDetector(onTap: () => _openMuseumObject(item), child: child);

  Widget _museumObjectBackAction(Widget child) => GestureDetector(onTap: _closeMuseumObject, child: child);
  Widget _museumBrowseAction(Widget child) => GestureDetector(onTap: () => _browseMuseum(true), child: child);
  Widget _museumBrowseBackAction(Widget child) => GestureDetector(onTap: () => _browseMuseum(false), child: child);

  Widget _museumPage(WonderData wonder, Size size) {
    if (openObjectId != '') {
      final matching = filterList(museumObjects(), (item) => item.id == openObjectId);
      return switch (listGet(matching, 0)) {
        Success(value: final item) => _museumObjectView(item, size),
        Error(message: _) => const SizedBox(),
      };
    }
    if (browsingMuseum) return museumBrowse(
      filterList(museumObjects(), (item) => item.wonderId == wonder.id), size, 0.0,
      _verticalScroll(), _museumBrowseBackAction, _museumObjectAction);
    final progress = easeOut(unit(_elapsed() / 300.0));
    final travel = isDragging() ? dragOffset().dx : toFloat(artifactDirection) * 95.0 * (1.0 - progress);
    final items = wonderHighlights(wonder.id);
    return MuseumCarousel(size, 0.0, items, wrappedPage(selectedArtifact, listLength(items)), travel,
      _artifactPageAction, _museumObjectAction, _museumBrowseAction).build();
  }

  void _openWorld(bool fromMenu) => setState(() {
    globalTimeline = true;
    worldFromMenu = fromMenu;
    worldScroll = timelineFraction(wonderStart(wonderIndex)) * timelineHeight;
  });

  Widget _worldBack(Widget child) => GestureDetector(onTap: () => setState(() {
    globalTimeline = false;
    menu = worldFromMenu;
  }), child: child);

  Widget _worldSelect(int i, Widget child) => GestureDetector(onTap: () => setState(() {
    worldScroll = timelineFraction(wonderStart(i)) * timelineHeight;
  }), child: child);

  Widget _worldOpen(int i, Widget child) => GestureDetector(onTap: () {
    openDetails(0);
    jumpToWonder(i);
  }, child: child);

  Widget _world(WonderData w, Size size) {
    final offset = worldScroll - dragOffset().dy;
    final scroll = unit(offset / timelineHeight) * timelineHeight;
    if (!isDragging()) worldScroll = scroll;
    return Stack(fit: StackFit.expand, children: [Container(color: AppColors.black), placed(0.0, _top(size), size.width, size.height - _top(size),
      WorldTimeline(w, Size(size.width, size.height - _top(size)), scroll,
        _worldBack, _worldOpen, _worldSelect).build())]);
  }

  Widget _timelineAction(Widget child) => GestureDetector(onTap: () => _openWorld(false),
    child: Container(alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.greyStrong,
      borderRadius: BorderRadius.circular(child is Text ? 8.0 : 20.0)), child: child));

  Widget _eventSheet(WonderTimeline view) {
    final scroll = _verticalScroll();
    final t = easeOut(unit((view.elapsed - 100.0) / 600.0));
    return Stack(fit: StackFit.expand, children: [
      view.header(),
      Opacity(opacity: t, child: Transform.translate(offset: Offset(0.0, 100.0 * (1.0 - t)),
        child: view.events(scroll, _hiddenItem(view.wonder.id, 2, 150.0)))),
    ]);
  }

  Widget _timelineTab(WonderData w, Size size) {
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

  void _openMenu() => setState(() { menu = true; _restart(); });

  void _chooseMenu(int choice) {
    if (choice >= 0) {
      setState(() { menu = false; });
      _turn(satSub(choice, wonderIndex));
    } else if (choice == -2) {
      _openWorld(true);
    } else if (choice == -3) {
      _openCollection();
    } else {
      setState(() { about = choice == -4; menu = about; });
    }
  }

  Widget _menuAction(int mode, Widget child) => GestureDetector(onTap: () => _chooseMenu(mode), child: child);
  Widget _aboutBack(Widget child) => GestureDetector(onTap: () => setState(() { about = false; }), child: child);

  void _openCollection() {
    collectionFrom = inDetails ? tabIndex : -1;
    openDetails(3);
    discovery = "";
  }

  Widget _collectionBack(Widget child) => GestureDetector(onTap: () {
    if (collectionFrom < 0) {
      goHome();
      _openMenu();
    } else {
      openDetails(collectionFrom);
    }
  }, child: child);

  void _discover(MuseumObject item) => setState(() {
    discovered = listAppend(discovered, item.id);
    discoverySaved = saveDiscovery(collectionDirectory, item);
    discovery = item.id;
    _restart();
  });

  Widget _hiddenItem(int wonder, int index, double span) => switch (listGet(wonderCollectibles(wonder), index)) {
    Success(value: final item) => foldList(discovered, false, (yes, id) => yes || item.id == id)
      ? const SizedBox() : GestureDetector(onTap: () => _discover(item),
          child: Center(child: collectibleIcon(item, span, 1.0))),
    Error(message: _) => const SizedBox(),
  };

  Widget _discoveryBack(Widget child) =>
    GestureDetector(onTap: () => setState(() { discovery = ""; }), child: child);

  Widget _discoveryCollection(Widget child) => GestureDetector(onTap: _openCollection, child: child);

  Widget _screen(WonderData w, Size size) {
    if (globalTimeline) return _world(w, size);
    if (discovery != "") {
      return switch (listGet(filterList(wonderCollectibles(w.id), (item) => item.id == discovery), 0)) {
        Success(value: final item) => wonderDiscovery(item, size, _top(size), _elapsed(), discoverySaved, _discoveryBack, _discoveryCollection),
        Error(message: _) => const SizedBox(),
      };
    }
    return inDetails ? _buildDetails(w, size) : _buildHome(w, size);
  }

  void _movePhoto(int x, int y) {
    if (x < 0 || x > 4 || y < 0 || y > 4) return;
    setState(() {
      photoDX = toFloat(satSub(x, photoX));
      photoDY = toFloat(satSub(y, photoY));
      photoX = x;
      photoY = y;
      _restart();
    });
  }

  void _photoGesture(Offset delta) {
    final dx = delta.dx > 30.0 ? -1 : (delta.dx < -30.0 ? 1 : 0);
    final dy = delta.dy > 30.0 ? -1 : (delta.dy < -30.0 ? 1 : 0);
    if (dx != 0 || dy != 0) _movePhoto(satAdd(photoX, dx), satAdd(photoY, dy));
  }

  Widget _photoAction(int x, int y, Widget child) => GestureDetector(onTap: () {
    if (x == photoX && y == photoY) {
      setState(() { photoFullscreen = true; });
    } else {
      _movePhoto(x, y);
    }
  }, child: child);

  Widget _photoBack(Widget child) =>
    GestureDetector(onTap: () => setState(() { photoFullscreen = false; }), child: child);

  Widget _photos(WonderData w, Size size) {
    final t = 1.0 - easeOut(unit(_elapsed() / 280.0));
    final travel = isDragging() ? dragOffset() : Offset(photoDX * t * size.width * .66, photoDY * t * size.height * .5);
    final gallery = PhotoGallery(w, size, galleryPhotos(w.id), photoX, photoY, travel,
      _hiddenItem(w.id, 1, 100.0), _photoAction);
    return photoFullscreen ? gallery.fullscreen(_photoBack) : gallery.grid();
  }

  Widget _tabPage(WonderData w, Size size) => switch (tabIndex) {
    1 => _museumPage(w, size),
    2 => _timelineTab(w, size),
    _ => _photos(w, size),
  };

  Widget _detailTabAction(int index, Widget child) =>
      GestureDetector(onTap: () => index < 0 ? goHome() : openDetails(index), child: child);

  Widget _buildDetails(WonderData w, Size size) {
    if (tabIndex == 3) {
      if (openObjectId != "") return _museumPage(w, size);
      return wonderCollection(size, _top(size), _verticalScroll(), discovered, _elapsed(), _collectionBack, _museumObjectAction);
    }
    if (tabIndex == 4 && photoFullscreen) return _photos(w, size);
    final top = _top(size);
    final bottom = size.height - (size.height > 760.0 ? 104.0 : 78.0);
    return Stack(fit: StackFit.expand, children: [
      Container(color: tabIndex == 2 || tabIndex == 1 || tabIndex == 4 ? AppColors.black : w.bgColor),
      tabIndex == 0
          ? placed(0.0, 0.0, size.width, bottom, ClipRect(child: _editorialTab(w, Size(size.width, bottom), top)))
          : placed(0.0, top, size.width, bottom - top, ClipRect(child: _tabPage(w, Size(size.width, bottom - top)))),
      wonderDetailTabs(w, size, bottom, tabIndex, _detailTabAction),
    ]);
  }

  @override
  Widget build(BuildContext _context) {
    if (!collectionLoaded) {
      collectionDirectory = collectionFolder();
      discovered = loadCollection(collectionDirectory);
      collectionLoaded = true;
    }
    _motion();
    final wonder = wonderAt(wonderIndex);
    return MaterialApp(title: "Wonderous", theme: ThemeData.dark(), home: _screen(wonder, MediaQuery.sizeOf(_context)));
  }
}

void main() {
  runApp(const WonderousApp());
}
