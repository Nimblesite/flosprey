// osprey: namespace=fixture
// osprey: module=CounterFixture

import 'package:flutter/material.dart';

/// [FLUTTER-RENDERER-FIDELITY] The counter page of `flutter create`: an app bar, two lines of text and a
/// floating action button, in the default Material 3 theme.
Widget buildCounter() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(fontFamily: 'Roboto', colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
  home: Scaffold(
    appBar: AppBar(backgroundColor: const Color(0xffeaddff), title: const Text('Flutter Demo Home Page')),
    body: const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('You have pushed the button this many times:'),
          Text('0', style: TextStyle(fontSize: 34.0)),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton(onPressed: () {}, tooltip: 'Increment', child: const Icon(Icons.add)),
  ),
);
