// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// osprey: namespace=fixture
// osprey: module=ButtonsFixture

import 'package:flutter/material.dart';

// [FLUTTER-APP-BUTTONS] Official Flutter Material 3 FilledButton & FilledButton.tonal sample, ported from
// examples/api/lib/material/filled_button/filled_button.0.dart (Flutter 3.47.4).

void main() {
  runApp(const FilledButtonApp());
}

class FilledButtonApp extends StatelessWidget {
  const FilledButtonApp({super.key});

  @override
  Widget build(BuildContext _context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color(0xff6750a4)),
      home: Scaffold(
        appBar: AppBar(title: const Text('FilledButton Sample')),
        body: Center(
          child: Row(
            mainAxisSize: .min,
            children: <Widget>[
              Column(
                children: <Widget>[
                  const SizedBox(height: 30),
                  const Text('Filled'),
                  const SizedBox(height: 15),
                  FilledButton(onPressed: () {}, child: const Text('Enabled')),
                  const SizedBox(height: 30),
                  const FilledButton(onPressed: null, child: Text('Disabled')),
                ],
              ),
              const SizedBox(width: 30),
              Column(
                children: <Widget>[
                  const SizedBox(height: 30),
                  const Text('Filled tonal'),
                  const SizedBox(height: 15),
                  // FilledButton.tonal blocked by osprey#718 (named constructors with nullable fields).
                  FilledButton(tonal: true, onPressed: () {}, child: const Text('Enabled')),
                  const SizedBox(height: 30),
                  const FilledButton(tonal: true, onPressed: null, child: Text('Disabled')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The fixture: the app's root widget, as `main` hands it to `runApp`.
Widget buildButtons() => const FilledButtonApp();
