// osprey: flavor=dart

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the tester itself promises ([FLAVOR-DART-FLUTTER-TEST]). The cases named `fails` must print FAIL.

/// A 300.0 square column of three 50.0 boxes, `spacing` apart.
Widget _column(double spacing, List<Widget> children) => Center(
  child: SizedBox(width: 300.0, height: 300.0, child: Column(spacing: spacing, children: children)),
);

const Widget _box = SizedBox(width: 50.0, height: 50.0);

void main() {
  testWidgets('no error leaves nothing to take', (tester) {
    tester.pumpWidget(_column(75.0, const [_box, _box, _box]));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an overflow is taken once, the first one kept', (tester) {
    tester.pumpWidget(_column(100.0, const [_box, _box, _box]));
    tester.pumpWidget(_column(200.0, const [_box, _box, _box]));
    final error = tester.takeException();
    expect(error, isAssertionError);
    expect(error?.message ?? '', equals('A RenderFlex overflowed by 50 pixels on the bottom.'));
    expect(tester.takeException(), isNull);
    tester.pump();
    expect(tester.takeException(), isNull);
    tester.pumpWidget(_column(0.0, const [_box]));
    tester.pumpWidget(_column(200.0, const [_box, _box, _box]));
    expect(tester.takeException()?.message ?? '', contains('by 250 pixels'));
  });

  testWidgets('endless room for a flexible child is an error', (tester) {
    tester.pumpWidget(_column(0.0, const [Column(children: [Expanded(child: _box)])]));
    final message = tester.takeException()?.message ?? '';
    expect(message, contains('incoming height constraints are unbounded'));
    expect(message, contains('\nSee also:'));
    expect(message, isNot(contains('overflowed')));
  });

  testWidgets('an empty flex paints no overflow', (tester) {
    tester.view.physicalSize = Size.zero;
    tester.pumpWidget(const Center(child: Column(children: [_box])));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType('Column')), equals(Size.zero));
  });

  testWidgets('each test starts with a fresh view', (tester) {
    expect(tester.view.physicalSize, equals(const Size(800.0, 600.0)));
    tester.pumpWidget(const Center(child: _box));
    expect(tester.renderObject(find.byType('SizedBox')).size, equals(const Size(50.0, 50.0)));
  });

  testWidgets('finders match what is on screen', (tester) {
    tester.pumpWidget(MaterialApp(home: Scaffold(
      body: Column(children: [
        const Card(child: Text('alpha')),
        const Text('alpha beta'),
        Row(children: [const Icon(Icons.add), IconButton(icon: const Icon(Icons.close), tooltip: 'Shut', onPressed: () {})]),
      ]),
    )));
    expect(find.text('alpha'), findsOneWidget);
    expect(find.textContaining('alpha'), findsNWidgets(2));
    expect(find.textContaining('alpha'), isNot(findsNWidgets(1)));
    expect(find.textContaining('alpha'), findsAtLeastNWidgets(1));
    expect(find.textContaining('alpha'), isNot(findsAtLeastNWidgets(3)));
    expect(find.text('gamma'), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
    expect(find.byTooltip('Shut'), findsOneWidget);
    expect(find.byTooltip('Open'), findsNothing);
    expect(find.descendant(of: find.byType('Card'), matching: find.byType('Text')), findsOneWidget);
    expect(find.ancestor(of: find.text('alpha beta'), matching: find.byType('Card')), findsNothing);
    expect(find.widgetWithText('Card', 'alpha'), findsOneWidget);
    expect(find.widgetWithIcon('IconButton', Icons.close), findsOneWidget);
    expect(find.byType('Text'), findsWidgets);
    expect(find.byType('Text').at(1), findsOneWidget);
    expect(find.byType('Text').at(2), findsNothing);
    expect(tester.getSize(find.byType('Text').first).width < tester.getSize(find.byType('Text').last).width, isTrue);
  });

  testWidgets('getRect is where the widget is drawn', (tester) {
    tester.view.physicalSize = const Size(200.0, 100.0);
    tester.pumpWidget(const Center(child: _box));
    final rect = tester.getRect(find.byType('SizedBox'));
    expect(rect.left, equals(75.0));
    expect(rect.top, equals(25.0));
    expect(rect.right, equals(125.0));
    expect(rect.bottom, equals(75.0));
  });

  testWidgets('a divider paints a path as thick as asked', (tester) {
    tester.pumpWidget(const Center(child: Divider(thickness: 5.0)));
    expect(find.byType('Divider'), paints..path(strokeWidth: 5.0));
    expect(find.byType('Divider'), isNot(paints..path(strokeWidth: 4.0)));
    expect(find.byType('Center'), isNot(paints));
  });

  testWidgets('fails: a finder with no match', (tester) {
    tester.pumpWidget(const Center(child: _box));
    expect(tester.getSize(find.text('gone')), equals(Size.zero));
  });

  testWidgets('fails: an error the test did not take', (tester) {
    tester.pumpWidget(_column(100.0, const [_box, _box, _box]));
  });

  testWidgets('fails: no error where one is expected', (tester) {
    tester.pumpWidget(_column(0.0, const [_box]));
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('fails: text that is not there', (_tester) {
    expect('RenderFlex', contains('renderflex'));
  });

  testWidgets('fails: two matches for one render object', (tester) {
    tester.pumpWidget(const Column(children: [_box, _box]));
    expect(tester.renderObject(find.byType('SizedBox')).size, equals(const Size(50.0, 50.0)));
  });
}
