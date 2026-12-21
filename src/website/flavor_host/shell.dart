// [WEB-FLAVORS] Material shell presenting one flavor's live stateful tally widget inside the browser canvas.
// osprey: namespace=samples_wasm
// osprey: module=FlavorShell
import 'package:flutter/material.dart';

Widget flavorShell(String flavor, Widget tally) => MaterialApp(
  home: Scaffold(
    backgroundColor: const Color(0xFFFFFFFF),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 14.0,
          children: [
            Text(
              'LIVE WASM · $flavor',
              style: const TextStyle(
                fontFamily: 'B612Mono',
                fontSize: 12.0,
                weight: 700,
                color: Color(0xFF075ADA),
                letterSpacing: 1.2,
              ),
            ),
            tally,
          ],
        ),
      ),
    ),
  ),
);
