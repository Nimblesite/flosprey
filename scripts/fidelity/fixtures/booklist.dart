// osprey: namespace=fixture
// osprey: module=BookListFixture

import 'package:flutter/material.dart';

/// [FLUTTER-RENDERER-FIDELITY] The tree Bookstore's `BookList` builds for the sample's library: a list of
/// two-line tiles, each a book's title over its author.
Widget buildBookList() => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    body: ListView(
      children: [
        ListTile(title: const Text('Left Hand of Darkness'), subtitle: const Text('Ursula K. Le Guin'), onTap: () {}),
        ListTile(title: const Text('Too Like the Lightning'), subtitle: const Text('Ada Palmer'), onTap: () {}),
        ListTile(title: const Text('Kindred'), subtitle: const Text('Octavia E. Butler'), onTap: () {}),
        ListTile(title: const Text('The Lathe of Heaven'), subtitle: const Text('Ursula K. Le Guin'), onTap: () {}),
      ],
    ),
  ),
);
