// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// osprey: namespace=fixture
// osprey: module=CardsFixture

import 'package:flutter/material.dart';

// [FLUTTER-APP-CARDS] Official Flutter Material 3 Card variants sample, ported from
// examples/api/lib/material/card/card.2.dart (Flutter 3.47.4).

void main() {
  runApp(const CardExamplesApp());
}

class CardExamplesApp extends StatelessWidget {
  const CardExamplesApp({super.key});

  @override
  Widget build(BuildContext _context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Card Examples')),
        body: Center(
          child: Column(
            mainAxisAlignment: .center,
            children: <Widget>[
              const Card(child: _SampleCard(cardName: 'Elevated Card')),
              // Card.filled / Card.outlined are static until osprey#718 allows const named constructors with nullable fields.
              Card.filled(child: const _SampleCard(cardName: 'Filled Card')),
              Card.outlined(child: const _SampleCard(cardName: 'Outlined Card')),
            ],
          ),
        ),
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({required this.cardName});
  final String cardName;

  @override
  Widget build(BuildContext _context) {
    return SizedBox(
      width: 300,
      height: 100,
      child: Center(child: Text(cardName)),
    );
  }
}

/// The fixture: the app's root widget, as `main` hands it to `runApp`.
Widget buildCards() => const CardExamplesApp();
