// osprey: namespace=fixture
// osprey: module=EllipsisFixture

import 'package:flutter/material.dart';

/// [FLUTTER-RENDERER-TEXT] Tiles whose text is too long for the tile and ends in an ellipsis, over one that fits.
Widget buildEllipsis() => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    body: ListView(
      children: const [
        ListTile(
          title: Text('The Left Hand of Darkness, with a new introduction', overflow: TextOverflow.ellipsis),
          subtitle: Text('Ursula K. Le Guin, Ace Books, New York, nineteen sixty-nine', overflow: TextOverflow.ellipsis),
        ),
        ListTile(
          title: Text('Too Like the Lightning: Terra Ignota, the first book', overflow: TextOverflow.ellipsis),
          subtitle: Text('Ada Palmer', overflow: TextOverflow.ellipsis),
        ),
        ListTile(title: Text('Kindred', overflow: TextOverflow.ellipsis), subtitle: Text('Octavia E. Butler')),
      ],
    ),
  ),
);
