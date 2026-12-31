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
import "wonderous_catalog.dart";
import "wonderous_index_entry.dart";
import "wonderous_search.dart";
import "wonderous_intro.dart";
import "wonderous_locale.dart";

/// [FLUTTER-APP-WONDEROUS] A Dart-flavor port from gskinner's Wonderous.
class WonderousApp extends StatefulWidget {
  const WonderousApp({super.key});

  @override
  State<WonderousApp> createState() => AppState();
}

class AppState extends State<WonderousApp> {
  IntroFlow intro = const IntroFlow(-1, -1, -1);
  bool chinese = false;
  int wonderIndex = 0;
  bool inDetails = false;
  int tabIndex = 0;
  bool browsingMuseum = false;
  List<MuseumObject> openObjects = const <MuseumObject>[];
  List<ArtifactIndexEntry> searchMatches = const <ArtifactIndexEntry>[];
  String searchQuery = "";
  String searchDraft = "";
  bool showSuggestions = false;
  bool showTimeframe = false;
  int timeframeAt = -1;
  int searchStart = 0;
  int searchEnd = 0;
  bool museumFullscreen = false;
  int artifactDirection = 0;
  int selectedArtifact = 0;
  bool globalTimeline = false;
  bool worldFromMenu = false;
  double worldScroll = 0.0;
  double eventScroll = 0.0;
  double artifactScroll = 0.0;
  bool about = false;
  String discovery = "";
  int photoX = 3;
  int photoY = 2;
  double photoDX = 0.0;
  double photoDY = 0.0;
  bool photoFullscreen = false;
  List<String> discovered = const <String>[];
  List<String> explored = const <String>[];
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
    if (inDetails) {
      if (tabIndex == 4) _photoGesture(delta);
      if (tabIndex == 1) _artifactGesture(delta);
      return;
    }
    if (delta.dy > 75.0) {
      if (cover) _showCover(false);
    } else if (cover && delta.dy < -75.0) {
      openDetails(0);
    } else if (!cover) {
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
  Widget _roundCircle(int mode) =>
    GestureDetector(onTap: () => mode == 2 ? goHome() : _showCover(false), child: wonderBackCircle());

  void _handleHome(int action) {
    if (action == -1) {
      _openMenu();
    } else if (action == -2) {
      _showCover(true);
    } else {
      _turn(satSub(action == 7 ? 0 : satAdd(action, 1), wonderIndex));
    }
  }
  Widget _homeAction(int index, Widget child) => GestureDetector(onTap: () => _handleHome(index), child: child);

  Widget _interactiveHome(WonderData w, Size size, double elapsed) {
    final travel = direction == 0.0 ? 0.0 : (direction * size.width + released) * (1.0 - easeOut(unit(elapsed / 600.0)));
    final page = isDragging() ? dragOffset().dx : travel;
    return interactiveWonderHome(w, wonderAt(previous), size, elapsed, _fade(), page, direction, _homeAction);
  }

  Widget _buildHome(WonderData w, Size size) {
    if (about) return wonderAbout(size, _top(size), chinese,
      (child) => GestureDetector(onTap: () => setState(() { about = false; }), child: child));
    if (menu) return wonderMenu(w, size, _top(size), _elapsed(), chinese,
      homeScreen(w.id, w.bgColor, size.width, size.height, 1500.0, 1500.0), _menuAction);
    final elapsed = _elapsed();
    if (!cover && !returning) return _interactiveHome(w, size, elapsed);
    return wonderCoverTransition(w, size, _top(size), cover, elapsed, chinese, _roundCircle(1), _detailTabAction,
      () => _interactiveHome(w, size, 1500.0));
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
    openObjects = [];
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

  ScrollController _verticalScroll() {
    final offset = eventScroll - dragOffset().dy;
    return ScrollController(initialScrollOffset: offset < 0.0 ? 0.0 : offset, onAttach: _scrolled);
  }

  /// Keeps the offset the page is drawn at, which stops at both of its ends.
  void _scrolled(ScrollPosition position) {
    if (!isDragging()) eventScroll = position.pixels;
  }

  Widget _editorialTab(WonderData w, Size size, double topInset) {
    return WonderEditorialScreen(
      wonder: w, data: editorialFor(w.id, chinese: chinese), size: size, topInset: topInset, controller: _verticalScroll(), chinese: chinese,
      backButton: _roundCircle(2), collectibleCard: _hiddenItem(w.id, 0, 128.0),
    ).build();
  }

  void _artifactGesture(Offset delta) {
    if (browsingMuseum || listLength(openObjects) > 0) return;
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
    openObjects = [item];
    artifactScroll = eventScroll;
    eventScroll = 0.0;
    if (tabIndex == 3 && !collectionContains(explored, item.id) && saveCollectionItem(collectionDirectory, item, true)) {
      explored = listAppend(explored, item.id);
    }
  });

  void _browseMuseum(bool value) => setState(() {
    browsingMuseum = value;
    eventScroll = 0.0;
    if (value) {
      searchQuery = "";
      showSuggestions = false;
      showTimeframe = false;
      timeframeAt = -1;
      searchMatches = artifactIndex(wonderIndex);
      searchStart = catalogStart(wonderIndex);
      searchEnd = catalogEnd(wonderIndex);
    }
  });

  void _closeMuseumObject() => setState(() {
    if (museumFullscreen) {
      museumFullscreen = false;
    } else {
      openObjects = [];
      eventScroll = artifactScroll;
    }
  });

  Widget _museumObjectView(MuseumObject item, Size size) => museumObjectScreen(item, size, museumFullscreen,
    _verticalScroll(), chinese, _museumObjectBackAction,
    (child) => GestureDetector(onTap: () => setState(() { museumFullscreen = item.hasImage; }), child: child));
  Widget _museumObjectAction(MuseumObject item, Widget child) =>
    GestureDetector(onTap: () => _openMuseumObject(item), child: child);
  Widget _museumObjectBackAction(Widget child) => GestureDetector(onTap: _closeMuseumObject, child: child);
  void _submitSearch(String term) {
    searchQuery = term;
    searchMatches = catalogQuery(artifactIndex(wonderIndex), term);
    showSuggestions = false;
    eventScroll = 0.0;
  }
  Widget _searchTerm(String term, Widget child) => GestureDetector(
    onTap: () => setState(() { _submitSearch(term); }), child: child);
  Widget _searchControl(int action, Widget child) => GestureDetector(onTap: () => setState(() {
    if (action == 0) {
      showSuggestions = !showSuggestions;
      searchDraft = searchQuery;
    }
    if (action == 1) { showTimeframe = !showTimeframe; timeframeAt = frameTimeMs(); }
    if (action == 2) {
      searchStart = catalogStart(wonderIndex);
      searchEnd = catalogEnd(wonderIndex);
      eventScroll = 0.0;
    }
  }), child: child);
  void _searchKeyboard() {
    final editing = inDetails && tabIndex == 1 && browsingMuseum && showSuggestions && listLength(openObjects) == 0;
    if (editing) {
      final text = keyboardText();
      final key = keyboardKey();
      if (searchSubmit(text, key)) _submitSearch(searchDraft);
      else if (key == 'Escape' || key == 'Blur') showSuggestions = false;
      else if (text != '' || key != '') searchDraft = searchEdit(searchDraft, text, key);
    }
    setTextFocus(editing && showSuggestions);
  }

  Widget _museumSearch(WonderData wonder, Size size, double top) {
    final track = ArtifactDateTrack(size, searchStart, searchEnd);
    final progress = artifactDateProgress(showTimeframe, timeframeAt);
    final part = showTimeframe && !showSuggestions ? track.draggedPart(top, progress) : 0;
    final bounds = track.move(part, dragOffset().dx);
    if (part > 0 && !isDragging()) {
      searchStart = bounds.start;
      searchEnd = bounds.end;
      eventScroll = 0.0;
    }
    return ArtifactSearch(wonder, size, searchMatches, showSuggestions ? searchDraft : searchQuery,
      bounds.start, bounds.end, showSuggestions || part != 0 ? ScrollController(initialScrollOffset: eventScroll) : _verticalScroll(), showSuggestions,
      progress, chinese, (child) => GestureDetector(onTap: () => _browseMuseum(false), child: child),
      _searchTerm, _searchControl, _museumObjectAction).build();
  }
  Widget _museumPage(WonderData wonder, Size size, double top) {
    if (listLength(openObjects) > 0) {
      return switch (listGet(openObjects, 0)) {
        Success(value: final item) => _museumObjectView(item, size),
        Error(message: _) => const SizedBox(),
      };
    }
    if (browsingMuseum) return _museumSearch(wonder, size, top);
    final progress = easeOut(unit(_elapsed() / 300.0));
    final travel = isDragging() ? dragOffset().dx : toFloat(artifactDirection) * 95.0 * (1.0 - progress);
    final items = wonderHighlights(wonder.id);
    return MuseumCarousel(size, 0.0, items, wrappedPage(selectedArtifact, listLength(items)), travel, chinese,
      (step, child) => GestureDetector(onTap: () => _turnArtifact(step), child: child), _museumObjectAction,
      (child) => GestureDetector(onTap: () => _browseMuseum(true), child: child)).build();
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
    final top = _top(size);
    return WorldTimeline(w, Size(size.width, size.height - top), scroll, chinese, _worldBack, _worldOpen, _worldSelect).build(top);
  }

  Widget _timelineTab(WonderData w, Size size) => wonderHistory(w, size, _elapsed(), _verticalScroll(), chinese,
    _hiddenItem(w.id, 2, 150.0), (child) => GestureDetector(onTap: () => _openWorld(false), child: child));
  void _openMenu() => setState(() { menu = true; _restart(); });
  void _chooseMenu(int choice) {
    if (choice >= 0) {
      setState(() { menu = false; });
      _turn(satSub(choice, wonderIndex));
    } else if (choice == -2) {
      _openWorld(true);
    } else if (choice == -3) {
      _openCollection();
    } else if (choice == -5) {
      setState(() { chinese = saveChinese(collectionDirectory, !chinese); });
    } else {
      setState(() { about = choice == -4; menu = about; });
    }
  }
  Widget _menuAction(int mode, Widget child) => GestureDetector(onTap: () => _chooseMenu(mode), child: child);

  void _openCollection() {
    collectionFrom = inDetails ? tabIndex : -1;
    openDetails(3);
    eventScroll = collectionPosition(discovery);
    discovery = "";
  }

  Widget _seekCollection(String id, Widget child) => GestureDetector(
    onTap: () => setState(() { eventScroll = collectionPosition(id); }), child: child);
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
    discoverySaved = saveCollectionItem(collectionDirectory, item, false);
    discovery = item.id;
    _restart();
  });

  Widget _hiddenItem(int wonder, int index, double span) => switch (listGet(wonderCollectibles(wonder), index)) {
    Success(value: final item) => collectionContains(discovered, item.id)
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
        Success(value: final item) => wonderDiscovery(item, size, _top(size), _elapsed(), discoverySaved, chinese,
          _discoveryBack, _discoveryCollection),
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
    return photoFullscreen ? gallery.fullscreen(_top(size), _photoBack) : gallery.grid();
  }

  Widget _tabPage(WonderData w, Size size, double top) => switch (tabIndex) {
    1 => _museumPage(w, size, top),
    2 => _timelineTab(w, size),
    _ => _photos(w, size),
  };

  Widget _detailTabAction(int index, Widget child) =>
    GestureDetector(onTap: () => index < 0 ? goHome() : openDetails(index), child: child);
  Widget _buildDetails(WonderData w, Size size) {
    if (tabIndex == 3) {
      final top = _top(size);
      if (listLength(openObjects) > 0) return Stack(fit: StackFit.expand, children: [
        Container(color: AppColors.black),
        placed(0.0, top, size.width, size.height - top, _museumPage(w, Size(size.width, size.height - top), top)),
      ]);
      return wonderCollection(size, top, _verticalScroll(), discovered, explored, _elapsed(), chinese,
        _collectionBack, _museumObjectAction, _seekCollection);
    }
    if (tabIndex == 4 && photoFullscreen) return _photos(w, size);
    return wonderDetails(w, size, _top(size), tabIndex, _detailTabAction,
      (inner, top) => tabIndex == 0 ? _editorialTab(w, inner, top) : _tabPage(w, inner, top));
  }

  @override
  Widget build(BuildContext _context) {
    if (!collectionLoaded) {
      collectionDirectory = collectionFolder();
      intro = loadIntro(collectionDirectory);
      chinese = loadChinese(collectionDirectory);
      discovered = loadCollection(collectionDirectory, false);
      explored = loadCollection(collectionDirectory, true);
      collectionLoaded = true;
    }
    final size = MediaQuery.sizeOf(_context);
    if (intro.visible) {
      intro = intro.gesture();
    } else {
      _searchKeyboard();
      _motion();
    }
    final home = intro.visible ? intro.build(size, chinese, (forward, child) => GestureDetector(
      onTap: () => setState(() { intro = forward ? intro.next(collectionDirectory) : intro.step(-1); }), child: child))
      : _screen(wonderAt(wonderIndex), size);
    return MaterialApp(title: "Wonderous", theme: ThemeData.dark(), home: home);
  }
}

void main() => runApp(const WonderousApp());
