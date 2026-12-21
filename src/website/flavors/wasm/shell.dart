// [WEB-FLAVORS] Material shell matching Dart's `main()` so every flavor renders the exact same UI on canvas.
// osprey: namespace=samples_wasm
// osprey: module=FlavorShell
import 'package:flutter/material.dart';

Widget flavorShell(Widget tally) => MaterialApp(
  home: Scaffold(body: Center(child: tally)),
);
