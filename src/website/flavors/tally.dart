// osprey: namespace=samples
// osprey: module=DartTally
import 'package:flutter/material.dart';
import 'ui.dart';

Widget tally() => stateful(View(initial: 0, build: (count) => column([
  text(count == 1 ? '1 tap' : '$count taps'),
  Button(onPressed: (count) => satAdd(count, 1), child: text('+1')),
  Button(onPressed: (_) => 0, child: text('Reset')),
])));
