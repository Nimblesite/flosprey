// [FLUTTER-BENCH] Unmodified upstream Wonderous (gskinner 90f5dc3, MIT) under the bench of bench.dart: its own
// `main` binds, holds the splash and calls `runApp` before its first `await`, so the bench starts right after it.
// scripts/stock-flutter/bench.sh copies this file and bench.dart into the checkout's lib/bench/.
import 'dart:async';

import 'package:wonders/main.dart' as wonders;

import 'bench.dart';

void main() {
  unawaited(Future.sync(wonders.main));
  startBench();
}
