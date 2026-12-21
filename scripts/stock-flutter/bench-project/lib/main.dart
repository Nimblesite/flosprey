// [FLUTTER-BENCH] Stock Flutter runs one unmodified upstream app (`--dart-define=APP=...`, copied into lib/upstream by
// scripts/stock-flutter/bench.sh) under the bench of bench.dart.
import 'package:flutter/widgets.dart';

import 'bench.dart';
import 'upstream/card_examples.dart' as card_examples;
import 'upstream/filled_button_sample.dart' as filled_button_sample;
import 'upstream/flutter_create.dart' as flutter_create;

const String app = String.fromEnvironment('APP');

/// The upstream app's own `main` passes this widget to `runApp`.
Widget upstreamApp() => switch (app) {
  'demo' => const flutter_create.MyApp(),
  'cards' => const card_examples.CardExamplesApp(),
  'buttons' => const filled_button_sample.FilledButtonApp(),
  _ => throw ArgumentError.value(app, 'APP'),
};

void main() {
  runApp(upstreamApp());
  startBench();
}
