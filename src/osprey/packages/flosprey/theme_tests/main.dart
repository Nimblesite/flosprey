// osprey: flavor=dart

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

/// The colour text is drawn in under each theme ([FLUTTER-APP-SEED]). Flutter's `ThemeData` colours its text theme
/// with `colorScheme.onSurface` (`Typography.material2021`), so the expected colour of each line is the scheme's
/// `onSurface`, which the line prints beside what was drawn.

/// The colour of each text the frame draws.
_inks() {
  final inks = mapDrawOps(
    frameOps(),
    (_x, _y, _w, _h, _r, _c, _d) => '',
    (_x, _y, _w, _h, _r, _sw, _c, _d) => '',
    (_x, _y, _w, _h, _r, _e, _c, _d) => '',
    (_cx, _cy, _r, _c, _d) => '',
    (run, _x, _y, _size, argb, _d) => '${run.text}=$argb ',
    (_img, _x, _y, _w, _h, _op, _d) => '',
    (_g, _x, _y, _w, _h, _r, _d) => '',
    (_l, _d) => '',
  );
  return foldList(inks, '', (acc, ink) => '$acc$ink');
}

/// What an app of `theme` draws a body text, a list tile's title and an explicitly coloured text in.
_drawn(ThemeData theme) {
  setSurface(const Size(393.0, 852.0));
  runApp(MaterialApp(theme: theme, home: Scaffold(body: Column(children: const [
    Text('body'),
    ListTile(title: Text('title')),
    Text('own', style: TextStyle(color: 0xFF112233)),
  ]))));
  return _inks();
}

/// What a tree with no `MaterialApp` around it draws an app bar's title and a list tile's title in.
_bare() {
  setSurface(const Size(393.0, 852.0));
  runApp(Scaffold(appBar: AppBar(title: const Text('bar')), body: const ListTile(title: Text('tile'))));
  return _inks();
}

/// What a list item built on demand draws a text in the theme's own `titleLarge` in, with no `MaterialApp`.
_built() {
  setSurface(const Size(393.0, 852.0));
  runApp(ListView.builder(itemCount: 1, itemBuilder: (context, _index) => Text('item', style: Theme.of(context).textTheme.titleLarge)));
  return _inks();
}

/// What a list item built on demand under a `MaterialApp` of `theme` draws a text in that theme's `titleLarge` in: the
/// builder is called with the list's own context, so `Theme.of` gives the app's theme, not the fallback.
_builtUnder(ThemeData theme) {
  setSurface(const Size(393.0, 852.0));
  runApp(MaterialApp(theme: theme, home: ListView.builder(itemCount: 1, itemBuilder: (context, _index) => Text('item', style: Theme.of(context).textTheme.titleLarge))));
  return _inks();
}

main() {
  withEstimatedText(() {
    final red = ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark);
    print('light: onSurface ${ColorScheme.light().onSurface}: ${_drawn(ThemeData.light())}');
    print('dark: onSurface ${ColorScheme.dark().onSurface}: ${_drawn(ThemeData.dark())}');
    print('seeded dark: onSurface ${red.onSurface}: ${_drawn(ThemeData(colorScheme: red))}');
    print('from scheme: onSurface ${red.onSurface}: ${_drawn(ThemeData.from(colorScheme: red))}');
    print('seed colour: onSurface ${ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50)).onSurface}: ${_drawn(ThemeData(colorSchemeSeed: const Color(0xFF4CAF50)))}');
    print('own text theme: ${_drawn(ThemeData(colorScheme: red, textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 14.0, color: 0xFF445566))))}');
    // A style that names the baseline scheme's own `onSurface` on purpose keeps it under another scheme, as any named
    // colour does: `ThemeData` merges the app's text theme over the typography, so only a missing colour is filled in.
    print('named baseline: onSurface ${red.onSurface}: ${_drawn(ThemeData(colorScheme: red, textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 14.0, color: 0xFF1D1B20))))}');
    print('no colour: onSurface ${red.onSurface}: ${_drawn(ThemeData(colorScheme: red, textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 14.0))))}');
    // With no `MaterialApp`, `Theme.of` gives the light fallback theme, whose text is its `onSurface`.
    print('no app: onSurface ${ColorScheme.light().onSurface}: ${_bare()}${_built()}');
    print('built dark: onSurface ${ColorScheme.dark().onSurface}: ${_builtUnder(ThemeData.dark())}| built seeded: onSurface ${red.onSurface}: ${_builtUnder(ThemeData(colorScheme: red))}');
  });
}
