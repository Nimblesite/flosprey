// osprey: flavor=dart

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

/// What an app hands down its tree with an `InheritedWidget` ([FLAVOR-DART-FLUTTER-WIDGETS]).

class Tally extends InheritedWidget {
  final int count;
  const Tally({required this.count, required super.child});

  static Tally? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Tally>();

  @override
  bool updateShouldNotify(Tally oldWidget) => count != oldWidget.count;
}

class Label extends InheritedWidget {
  final String label;
  const Label({required this.label, required super.child});

  static Label? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Label>();

  @override
  bool updateShouldNotify(Label oldWidget) => label != oldWidget.label;
}

class LabelReader extends StatelessWidget {
  const LabelReader();

  @override
  Widget build(BuildContext context) {
    final label = Label.maybeOf(context);
    final tally = Tally.maybeOf(context);
    return Text('${label == null ? 'unlabelled' : label.label} ${tally == null ? 'none' : 'count ${tally.count}'} ');
  }
}

class Reader extends StatelessWidget {
  const Reader();

  @override
  Widget build(BuildContext context) {
    final tally = Tally.maybeOf(context);
    return Text(tally == null ? 'none' : 'count ${tally.count}');
  }
}

_texts(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => run.text, null => '' }, (acc, c) => '$acc${_texts(c)}');

_read(Widget app) => _texts(runAppWithSize(app, const Size(300.0, 300.0)).root);

main() {
  withEstimatedText(() {
    print('no tally: ${_read(const Reader())}');
    print('tally: ${_read(const Tally(count: 7, child: Reader()))}');
    print('nearest: ${_read(const Tally(count: 7, child: Center(child: Tally(count: 9, child: Reader()))))}');
    // Each kind of inherited widget is found by its own type, whatever lies between it and the reader.
    print('two kinds: ${_read(const Tally(count: 3, child: Label(label: 'a', child: LabelReader())))}| ${_read(const Label(label: 'b', child: Tally(count: 4, child: LabelReader())))}'
        '| ${_read(const Label(label: 'c', child: LabelReader()))}');
    print('through: ${_read(MaterialApp(home: Tally(count: 5, child: Directionality(textDirection: TextDirection.rtl, child: IconTheme(data: const IconThemeData(size: 9.0), child: DefaultTextStyle(style: const TextStyle(fontSize: 9.0), child: Padding(padding: const EdgeInsets.all(2.0), child: Builder(builder: (context) => const Reader()))))))))}');
    // What is beside an inherited widget, not under it, does not see it.
    print('beside: ${_read(Column(children: const [Tally(count: 6, child: Reader()), Reader(), Label(label: 'd', child: LabelReader()), LabelReader()]))}');
  });
}
