// osprey: namespace=fixture
// osprey: module=WonderTypeFixture

import 'package:flutter/material.dart';

/// [FLUTTER-RENDERER-FIDELITY] Wonderous's type scale (lib/styles/styles.dart at gskinner's a1e1aa1) in the families
/// its ported screens draw in (assets/FontManifest.json): Yeseva, Tenor, and Raleway at the weights its files hold
/// (400, 500, 700) and at ones they do not (300, 600), which Flutter matches to the nearest face; and Tenor at 600,
/// which it holds no face for and so emboldens.
Widget _line(String text, String family, double size, FontWeight weight, double spacing) => Text(
  text,
  style: TextStyle(fontFamily: family, fontSize: size, fontWeight: weight, letterSpacing: spacing, color: Colors.black),
);

Widget buildWonderType() => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line('Chichen Itza', 'Yeseva', 56.0, FontWeight.w400, 0.0),
        _line('Great Wall', 'Tenor', 32.0, FontWeight.w400, 0.0),
        _line('EXPLORE THE SITE', 'Tenor', 16.0, FontWeight.w400, 0.8),
        _line('Tenor 600 button', 'Tenor', 12.0, FontWeight.w600, 0.0),
        _line('Raleway 300 light', 'Raleway', 16.0, FontWeight.w300, 0.0),
        _line('Raleway 400 regular', 'Raleway', 16.0, FontWeight.w400, 0.0),
        _line('Raleway 500 medium', 'Raleway', 16.0, FontWeight.w500, 0.0),
        _line('Raleway 600 semibold', 'Raleway', 16.0, FontWeight.w600, 0.0),
        _line('RALEWAY 600 SPACED', 'Raleway', 14.0, FontWeight.w600, 0.7),
        _line('Raleway 700 bold', 'Raleway', 16.0, FontWeight.w700, 0.0),
      ],
    ),
  ),
);
