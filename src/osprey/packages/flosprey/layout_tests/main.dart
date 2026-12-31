// osprey: flavor=dart

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// Layouts of the Flutter widgets in a box 300.0 square ([FLAVOR-DART-FLUTTER]).
///
/// Where the expected values come from: no Flutter SDK runs here, so each line was worked out by hand from the layout
/// rule of the render box named beside it in Flutter's `rendering` library (`RenderWrap.performLayout`,
/// `RenderAspectRatio._applyAspectRatio`, `RenderLimitedBox`, `RenderPositionedBox`, `RenderFittedBox`,
/// `RenderStack.layoutPositionedChild`, `RenderFlex`, `Container.build`,
/// `BoxConstraints.constrainSizeAndAttemptToPreserveAspectRatio`, `applyBoxFit`), then compared with what the port
/// printed. They are not yet the output of stock Flutter: the plan has the item to draw them from a `flutter test` run.
///
/// A second reader then worked the first 79 lines out again from the vendored Flutter sources alone, without the port:
/// 71 agreed. Two hinge on whether the hidden children of an `IndexedStack` and an `Offstage` are listed; this suite
/// lists what is painted. Six did not agree: five were wrong in the port and are fixed there, and the sixth put a grid
/// in unbounded height, where the Flutter SDK throws, so the case was changed. The lines added since (`spans`,
/// `direction of`, the icon theme of a theme, `shrink wrap`, `built`, the tall fitted child, `layout 23 sized`, `nav`,
/// `drawer`, `flip`, `rects`, `cut spans`, `cut text`, `broken words`, `han words`) have had the first reading only.

/// What a widget is told by the context it is built in.
class Ambient extends StatelessWidget {
  const Ambient();

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final media = MediaQuery.of(context);
    final given = Directionality.maybeOf(context) != null;
    return Text('${given ? '${Directionality.of(context)}' : 'no direction'} '
        'icons ${icons.size} ${icons.color} media ${media.size.width}x${media.size.height} primary ${Theme.of(context).colorScheme.primary}', softWrap: false);
  }
}

/// What `Directionality.of` answers, or what it throws: the Flutter SDK's asserts that a `Directionality` is around
/// (`debugCheckHasDirectionality`), so it cannot answer where `maybeOf` is null. Osprey 0.51.2 prints the error as this
/// record, where Dart prints its message (osprey#890).
class Strict extends StatelessWidget {
  const Strict();

  @override
  Widget build(BuildContext context) {
    try {
      return Text('${Directionality.of(context)}', softWrap: false);
    } catch (e) {
      final printed = '$e' == '{ message: "No Directionality widget found." }' ? 'No Directionality widget found.' : '$e';
      return Text('threw $printed', softWrap: false);
    }
  }
}

/// The colour an icon in its place would have.
class Tint extends StatelessWidget {
  const Tint();

  @override
  Widget build(BuildContext context) => Text('${IconTheme.of(context).color} ', softWrap: false);
}

/// What `Strict` says under `around`.
_strict(Widget Function(Widget) around) => _texts(runAppWithSize(around(const Strict()), const Size(640.0, 480.0)).root);

/// What `Ambient` says under `around`.
_ambient(Widget Function(Widget) around) => _texts(runAppWithSize(around(const Ambient()), const Size(640.0, 480.0)).root);

_texts(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => run.text, null => '' }, (acc, c) => '$acc${_texts(c)}');

/// The runs of text under `node`, each closed by a stroke.
_runs(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => '${run.text}/', null => '' }, (acc, c) => '$acc${_runs(c)}');

/// The runs of `text`, 10.0 high, in a box `width` wide.
_set(String text, double width, bool softWrap, int? maxLines, TextOverflow overflow) => _runs(runAppWithSize(Center(child: SizedBox(width: width, height: 100.0,
    child: Text(text, style: const TextStyle(fontSize: 10.0), softWrap: softWrap, maxLines: maxLines, overflow: overflow))), const Size(300.0, 300.0)).root);

/// Where on screen `kind` nodes under `node` are and how large, for `child` in the middle of a 300.0 square.
_placedKind(String kind, Widget child) => _kindBoxes(kind, runAppWithSize(Center(child: SizedBox(width: 300.0, height: 300.0, child: child)), const Size(300.0, 300.0)).root, 0.0, 0.0);

_kindBoxes(String kind, RenderNode node, double left, double top) {
  final x = left + node.offset.dx;
  final y = top + node.offset.dy;
  return foldList(node.children, node.kind == kind ? '$x,$y+${node.size.width}x${node.size.height} ' : '', (acc, c) => '$acc${_kindBoxes(kind, c, x, y)}');
}

/// Where the middles of the `kind` nodes under `node` are, across the screen.
_middles(String kind, RenderNode node, double left) {
  final x = left + node.offset.dx;
  return foldList(node.children, node.kind == kind ? '${x + node.size.width / 2.0} ' : '', (acc, c) => '$acc${_middles(kind, c, x)}');
}

/// A scaffold 300.0 square with a bottom bar of three items, the second of them current, each showing `icon`.
RenderNode _bar(Widget icon, void Function(int)? onTap) {
  final item = (label) => BottomNavigationBarItem(icon: icon, label: label);
  return runAppWithSize(Scaffold(bottomNavigationBar: BottomNavigationBar(currentIndex: 1, onTap: onTap, selectedItemColor: 0xFF010203, unselectedItemColor: 0xFF040506,
      items: [item('Home;'), item('Find;'), item('Me;')])), const Size(300.0, 300.0)).root;
}

/// Taps `node` at `x`, `y`; the callback of what takes the tap prints first.
_tap(RenderNode node, double x, double y) {
  print('tap $x,$y: ${tapRenderTree(node, x, y) ? 'taken' : 'not taken'}');
}

_sides(Rect rect) => '${rect.left},${rect.top},${rect.right},${rect.bottom}';

/// How `app`, drawn 300.0 square, scales what it transforms, across by down, and where that puts its top left corner.
_fittedLayers(Widget app) {
  setSurface(const Size(300.0, 300.0));
  runApp(app);
  final layers = mapDrawOps(
    frameOps(),
    (_x, _y, _w, _h, _r, _c, _d) => '',
    (_x, _y, _w, _h, _r, _sw, _c, _d) => '',
    (_x, _y, _w, _h, _r, _e, _c, _d) => '',
    (_cx, _cy, _r, _c, _d) => '',
    (_run, _x, _y, _sz, _c, _d) => '',
    (_img, _x, _y, _w, _h, _op, _d) => '',
    (_g, _x, _y, _w, _h, _r, _d) => '',
    (l, _d) => l.kind == 4 ? '${l.a}x${l.d}@${l.e},${l.f} ' : '',
  );
  return foldList(layers, '', (acc, layer) => '$acc$layer');
}

/// Count actual builder calls, including any rows discarded before painting.
/// The stock counterpart is scripts/stock-flutter/listview-project/test/listview_test.dart.
class _Rows {
  int calls = 0;

  Widget build(int index, double height) {
    if (index != calls) {
      print('unexpected index $index at $calls');
    }
    calls = satAdd(calls, 1);
    return SizedBox(height: height);
  }
}

void _measureList(String name, int count, double height, double Function(int) row, bool shrink) {
  final rows = _Rows();
  final list = ListView.builder(itemCount: count, shrinkWrap: shrink,
      itemBuilder: (context, index) => rows.build(index, row(index)));
  runAppWithSize(list, Size(300.0, height));
  print('lazy $name: ${rows.calls}');
}

void _listCases() {
  _measureList('fixed', 1000, 150.0, (i) => 50.0, false);
  _measureList('partial', 1000, 151.0, (i) => 50.0, false);
  _measureList('variable', 1000, 150.0, (i) => i % 2 == 0 ? 30.0 : 110.0, false);
  _measureList('tall', 1000, 150.0, (i) => 500.0, false);
  _measureList('short', 2, 150.0, (i) => 50.0, false);
  _measureList('empty', 0, 150.0, (i) => 50.0, false);
  _measureList('zero', 5, 150.0, (i) => 0.0, false);
  _measureList('shrink', 1000, 150.0, (i) => 50.0, true);
  // An unbounded shrink-wrapped list needs every row. The second starts at the first one's bottom.
  final short = ListView.builder(itemCount: 2, shrinkWrap: true, itemBuilder: (context, index) =>
      SizedBox(height: index == 0 ? 30.0 : 80.0, child: const Placeholder()));
  final root = runAppWithSize(Column(children: [short]), const Size(300.0, 150.0)).root;
  print('row boxes: ${_kindBoxes('ListView', root, 0.0, 0.0)}| ${_kindBoxes('Placeholder', root, 0.0, 0.0)}|');
}

main() {
  withEstimatedText(() {
    _listCases();
    // A spacer takes the room left in a row, in proportion to its flex.
    const mark = SizedBox(width: 50.0, height: 50.0, child: Placeholder());
    print('spacer: ${_placedKind('Placeholder', Row(children: const [mark, Spacer(), mark]))}| ${_placedKind('Placeholder', Row(children: const [mark, Spacer(flex: 3), mark, Spacer(), mark]))}| ${_placedKind('Placeholder', Column(children: const [Spacer(), mark]))}');
    // A container's margin lies outside its colour, and its constraints bound it together with its width and height.
    print('margin: ${_placedKind('Container', Align(alignment: Alignment.topLeft, child: Container(margin: const EdgeInsets.all(10.0), width: 50.0, height: 40.0, color: 0xFF112233)))}'
        '| ${_placedKind('Container', Container(margin: const EdgeInsets.only(left: 30.0, top: 20.0), color: 0xFF112233))}'
        '| ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Container(margin: const EdgeInsets.all(10.0), padding: const EdgeInsets.all(5.0), child: mark)))}');
    const bounds = BoxConstraints(minWidth: 100.0, maxWidth: 150.0, minHeight: 20.0, maxHeight: 30.0);
    print('constraints: ${_placedKind('Container', Center(child: Container(constraints: bounds, child: const SizedBox(width: 5.0, height: 5.0))))}'
        '| ${_placedKind('Container', Center(child: Container(constraints: bounds, child: const SizedBox(width: 200.0, height: 200.0))))}'
        '| ${_placedKind('Container', Center(child: Container(constraints: bounds, width: 120.0, height: 25.0)))}'
        '| ${_placedKind('Container', Center(child: Container(constraints: bounds, width: 500.0, height: 5.0)))}'
        '| ${_placedKind('Placeholder', Center(child: Container(constraints: bounds, width: 500.0, child: const Placeholder())))}');
    // A constrained box keeps to the constraints it is given as well as its own.
    print('constrained: ${_placedKind('Placeholder', Center(child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 70.0, minHeight: 60.0), child: const SizedBox(width: 5.0, height: 5.0, child: Placeholder()))))}'
        '| ${_placedKind('Placeholder', Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 3.0), child: mark)))}'
        '| ${_placedKind('Placeholder', Center(child: SizedBox(width: 100.0, height: 100.0, child: ConstrainedBox(constraints: BoxConstraints.tightFor(width: 500.0, height: 7.0), child: mark))))}');
    const tile = SizedBox(width: 100.0, height: 40.0, child: Placeholder());
    const small = SizedBox(width: 60.0, height: 20.0, child: Placeholder());
    final tiles = const [tile, small, tile, tile, small];
    // A wrap starts a new run when the next child does not fit: 300 wide holds two tiles and a small one, with spacing two.
    print('wrap: ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Wrap(children: tiles)))}'
        '| ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Wrap(spacing: 50.0, runSpacing: 10.0, children: tiles)))}'
        '| ${_placedKind('Wrap', Align(alignment: Alignment.topLeft, child: Wrap(spacing: 50.0, runSpacing: 10.0, children: tiles)))}'
        '| ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Wrap(direction: Axis.vertical, children: const [tile, tile, tile, tile, tile, tile, tile, tile, tile])))}'
        '| ${_placedKind('Wrap', Align(alignment: Alignment.topLeft, child: const Wrap()))}');
    foldList([WrapAlignment.start, WrapAlignment.end, WrapAlignment.center, WrapAlignment.spaceBetween, WrapAlignment.spaceAround, WrapAlignment.spaceEvenly], 0, (count, spread) {
      print('wrap $spread: ${_placedKind('Placeholder', Wrap(alignment: spread, children: tiles))}'
          '| runs ${_placedKind('Placeholder', Wrap(runAlignment: spread, children: tiles))}');
      return satAdd(count, 1);
    });
    foldList([WrapCrossAlignment.start, WrapCrossAlignment.end, WrapCrossAlignment.center], 0, (count, cross) {
      print('wrap $cross: ${_placedKind('Placeholder', Wrap(crossAxisAlignment: cross, children: tiles))}');
      return satAdd(count, 1);
    });
    print('wrap rtl: ${_placedKind('Placeholder', Directionality(textDirection: TextDirection.rtl, child: Wrap(children: tiles)))}'
        '| ${_placedKind('Placeholder', Wrap(textDirection: TextDirection.rtl, direction: Axis.vertical, children: tiles))}');
    // An aspect ratio takes the widest size of its ratio that fits, and a tight size as it is.
    print('aspect: ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: const AspectRatio(aspectRatio: 2.0, child: Placeholder())))}'
        '| ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: const AspectRatio(aspectRatio: 0.5, child: Placeholder())))}'
        '| ${_placedKind('Placeholder', Row(children: const [AspectRatio(aspectRatio: 0.25, child: Placeholder())]))}'
        '| ${_placedKind('Placeholder', Center(child: const SizedBox(width: 100.0, height: 80.0, child: AspectRatio(aspectRatio: 3.0, child: Placeholder()))))}'
        '| ${_placedKind('AspectRatio', Center(child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 200.0, maxWidth: 100.0), child: const AspectRatio(aspectRatio: 1.0))))}');
    // A limited box limits only the side that has no limit, and a placeholder is one: it fills the room it is given.
    print('limited: ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: const LimitedBox(maxWidth: 40.0, maxHeight: 30.0, child: Placeholder())))}'
        '| ${_placedKind('Placeholder', Row(children: const [LimitedBox(maxWidth: 40.0, maxHeight: 30.0, child: Placeholder())]))}'
        '| ${_placedKind('Placeholder', Column(children: const [LimitedBox(maxWidth: 40.0, maxHeight: 30.0, child: Placeholder())]))}'
        '| ${_placedKind('Placeholder', Column(children: const [Placeholder(fallbackHeight: 70.0)]))}'
        '| ${_placedKind('LimitedBox', Row(children: const [LimitedBox(maxWidth: 40.0)]))}');
    // What is not visible gives its place to its replacement, which is nothing unless one is given.
    print('visibility: ${_placedKind('Placeholder', Column(children: const [Visibility(visible: false, child: tile), small]))}'
        '| ${_placedKind('Placeholder', Column(children: const [Visibility(child: tile), small]))}'
        '| ${_placedKind('Placeholder', Column(children: const [Visibility(visible: false, replacement: small, child: tile), small]))}');
    // Everyday layouts in a box 300 by 300, each checked against the rules of Flutter's render boxes.
    const dot = SizedBox(width: 20.0, height: 10.0, child: Placeholder());
    final pk = (w) => _placedKind('Placeholder', w);
    print('layout 1: ${pk(Align(alignment: Alignment.bottomRight, child: dot))}');
    print('layout 2: ${pk(Column(children: const [dot, Expanded(child: Placeholder()), dot]))}');
    print('layout 3: ${pk(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: const [dot, dot]))}');
    print('layout 4: ${pk(Row(mainAxisSize: MainAxisSize.min, children: const [dot, dot]))}| ${_placedKind('Row', Center(child: Row(mainAxisSize: MainAxisSize.min, children: const [dot, dot])))}');
    print('layout 5: ${pk(Row(children: const [Flexible(child: dot), Expanded(flex: 2, child: Placeholder())]))}');
    print('layout 6: ${pk(Stack(children: const [Positioned(left: 10.0, top: 20.0, child: dot), Positioned(right: 10.0, bottom: 20.0, child: dot), Positioned(left: 5.0, right: 5.0, top: 100.0, height: 30.0, child: Placeholder())]))}');
    print('layout 7: ${pk(Stack(alignment: Alignment.center, children: const [dot]))}| ${_placedKind('Stack', Center(child: Stack(children: const [dot, SizedBox(width: 70.0, height: 5.0)])))}');
    print('layout 8: ${pk(Padding(padding: const EdgeInsets.fromLTRB(10.0, 20.0, 30.0, 40.0), child: const Placeholder()))}');
    print('layout 9: ${pk(FractionallySizedBox(widthFactor: 0.5, heightFactor: 0.25, child: const Placeholder()))}| ${pk(FractionallySizedBox(alignment: Alignment.topLeft, widthFactor: 0.5, child: const Placeholder()))}');
    print('layout 10: ${pk(SizedBox.expand(child: const Placeholder()))}| ${pk(Center(child: SizedBox.square(dimension: 30.0, child: const Placeholder())))}| ${pk(Center(child: const SizedBox(width: 30.0, child: Placeholder())))}');
    print('layout 11: ${pk(Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: const [dot, dot, dot]))}');
    print('layout 12: ${pk(ListView(children: const [dot, SizedBox(height: 50.0, child: Placeholder())]))}');
    print('layout 13: ${pk(SingleChildScrollView(child: Column(children: const [dot, dot])))}');
    print('layout 14: ${pk(IndexedStack(index: 1, children: const [dot, SizedBox(width: 40.0, height: 40.0, child: Placeholder())]))}');
    print('layout 15: ${pk(Center(child: Card(child: dot)))}| ${_placedKind('Card', Center(child: Card(child: dot)))}');
    print('layout 16: ${_placedKind('Divider', Column(children: const [dot, Divider(), dot]))}| ${pk(Column(children: const [dot, Divider(height: 30.0), dot]))}');
    print('layout 17: ${pk(Row(crossAxisAlignment: CrossAxisAlignment.start, children: const [dot, SizedBox(width: 5.0), dot]))}');
    print('layout 18: ${pk(Center(child: Container(padding: const EdgeInsets.all(8.0), alignment: Alignment.bottomRight, width: 100.0, height: 60.0, child: dot)))}');
    print('layout 19: ${pk(Row(children: const [Expanded(child: Placeholder()), SizedBox(width: 100.0, child: Placeholder())]))}');
    print('layout 20: ${pk(Column(children: [Row(children: const [dot, dot]), Row(mainAxisAlignment: MainAxisAlignment.end, children: const [dot])]))}');
    print('layout 21: ${pk(Opacity(opacity: 0.5, child: const Placeholder()))}| ${pk(Transform.scale(scale: 0.5, child: const Placeholder()))}| ${pk(ClipRect(child: Center(child: dot)))}');
    print('layout 22: ${pk(SafeArea(child: const Placeholder()))}| ${pk(Offstage(child: dot))}| ${pk(Offstage(offstage: false, child: dot))}');
    // An align with a factor is that many times its child's size, and without one takes all the room.
    print('factors: ${_placedKind('Center', Align(alignment: Alignment.topLeft, child: Center(widthFactor: 2.0, heightFactor: 3.0, child: dot)))}${pk(Align(alignment: Alignment.topLeft, child: Center(widthFactor: 2.0, heightFactor: 3.0, child: dot)))}'
        '| ${pk(Center(heightFactor: 1.0, child: dot))}'
        '| ${_placedKind('Align', Center(child: Align(alignment: Alignment.bottomRight, widthFactor: 1.5, child: dot)))}${pk(Center(child: Align(alignment: Alignment.bottomRight, widthFactor: 1.5, child: dot)))}'
        '| ${_placedKind('Center', Row(children: const [Center(heightFactor: 2.0, child: dot), Center(widthFactor: 3.0)]))}');
    // Cases where doing nothing would be wrong: `StackFit.expand` forces a sized child to the stack's size, and a box
    // that only paints differently (or pads by nothing) keeps its child's own size and place under a `Center`.
    print('layout 23 sized: ${pk(Stack(fit: StackFit.expand, children: const [dot]))}| ${pk(Stack(children: const [dot]))}| ${pk(Center(child: Opacity(opacity: 0.5, child: dot)))}'
        '| ${pk(Center(child: Transform.scale(scale: 0.5, child: dot)))}| ${pk(Center(child: SafeArea(child: dot)))}');
    print('layout 23: ${pk(Stack(fit: StackFit.expand, children: const [Placeholder()]))}| ${pk(Stack(alignment: Alignment.bottomRight, children: const [dot, Positioned(top: 5.0, child: dot)]))}');
    print('layout 24: ${pk(Stack(alignment: Alignment.center, children: const [Positioned(left: 7.0, child: dot), Positioned(bottom: 3.0, child: dot)]))}');
    print('layout 25: ${pk(Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: const [dot, dot]))}');
    print('layout 26: ${pk(Row(children: const [Flexible(fit: FlexFit.tight, child: dot), dot]))}');
    print('layout 27: ${pk(Row(mainAxisAlignment: MainAxisAlignment.spaceAround, spacing: 10.0, children: const [dot, dot]))}');
    print('layout 28: ${pk(Center(child: Container(decoration: BoxDecoration(border: Border.all(width: 3.0)), child: dot)))}| ${_placedKind('Container', Center(child: Container(decoration: BoxDecoration(border: Border.all(width: 3.0)), child: dot)))}');
    print('layout 29: ${_placedKind('Container', Row(children: [Container(alignment: Alignment.center, child: dot)]))}| ${_placedKind('Container', Container(color: 0xFF000000))}| ${_placedKind('Container', Center(child: Container(color: 0xFF000000)))}| ${_placedKind('Container', Center(child: Container()))}');
    print('layout 30: ${pk(Padding(padding: const EdgeInsets.all(200.0), child: const Placeholder()))}| ${_placedKind('Padding', Center(child: Padding(padding: const EdgeInsets.all(7.0), child: dot)))}');
    print('layout 31: ${pk(Column(children: [Expanded(child: Row(children: const [Expanded(child: Placeholder())])), dot]))}');
    print('layout 32: ${pk(Row(children: [Column(children: const [dot, dot]), Column(mainAxisSize: MainAxisSize.min, children: const [dot])]))}');
    print('layout 33: ${_placedKind('Text', Row(children: const [Text('one two three four five six seven eight nine ten eleven twelve')]))}| ${_placedKind('Text', Row(children: const [Expanded(child: Text('one two three four five six seven eight nine ten eleven twelve'))]))}');
    print('layout 34: ${_placedKind('Text', Center(child: const Text('ab')))}| ${_placedKind('Text', Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: const [Text('ab', textAlign: TextAlign.center)]))}| ${_placedKind('Text', const Text('ab'))}');
    print('layout 35: ${pk(Column(children: const [SizedBox(height: 250.0, child: Placeholder()), SizedBox(height: 100.0, child: Placeholder())]))}');
    print('layout 36: ${pk(SingleChildScrollView(child: const SizedBox(height: 900.0, child: Placeholder())))}| ${_placedKind('SingleChildScrollView', Center(child: SingleChildScrollView(child: dot)))}');
    print('layout 37: ${pk(Center(child: SizedBox.shrink(child: const Placeholder())))}| ${pk(Center(child: SizedBox.fromSize(size: const Size(12.0, 34.0), child: const Placeholder())))}| ${pk(Center(child: const SizedBox(height: 30.0, width: double.infinity, child: Placeholder())))}');
    print('layout 38: ${pk(Column(children: const [Flexible(child: SizedBox(height: 500.0, child: Placeholder())), dot]))}');
    print('layout 39: ${pk(Row(children: const [Expanded(child: SizedBox(height: 20.0, child: Placeholder())), Expanded(flex: 0, child: dot)]))}');
    // A container with no child takes all the room it is given, on each side it has no size for, and none without a limit.
    print('empty container: ${_placedKind('Container', Center(child: Container(width: 50.0, color: 0xFF000000)))}'
        '| ${_placedKind('Container', Center(child: Container(width: 50.0, height: 60.0)))}'
        '| ${_placedKind('Container', Row(children: [Container(color: 0xFF000000)]))}'
        '| ${_placedKind('Container', Center(child: Container(padding: const EdgeInsets.all(10.0), margin: const EdgeInsets.all(5.0))))}'
        '| ${_placedKind('Container', Center(child: Container(constraints: const BoxConstraints(maxWidth: 80.0, maxHeight: 90.0))))}');
    // A fitted box draws its child scaled: the child keeps its own size, and the layer says how it is scaled and moved.
    const wideChild = SizedBox(width: 600.0, height: 150.0, child: Placeholder());
    // A child taller than the box's shape tells `fitWidth` from `contain` and `fitHeight` from `cover` (`applyBoxFit`).
    const tallChild = SizedBox(width: 10.0, height: 20.0, child: Placeholder());
    final fitted = (fit, child) => _fittedLayers(Center(child: SizedBox(width: 300.0, height: 300.0, child: FittedBox(fit: fit, child: child))));
    foldList([BoxFit.fill, BoxFit.contain, BoxFit.cover, BoxFit.fitWidth, BoxFit.fitHeight, BoxFit.none, BoxFit.scaleDown], 0, (count, fit) {
      print('fitted $fit: ${fitted(fit, wideChild)}| small ${fitted(fit, dot)}| tall ${fitted(fit, tallChild)}');
      return satAdd(count, 1);
    });
    print('fitted sizes: ${_placedKind('FittedBox', Center(child: const FittedBox(child: wideChild)))}| ${_placedKind('FittedBox', Center(child: const FittedBox(child: dot)))}'
        '| ${_placedKind('FittedBox', Center(child: const FittedBox(fit: BoxFit.scaleDown, child: wideChild)))}| ${_placedKind('FittedBox', Center(child: const FittedBox()))}'
        '| ${_placedKind('FittedBox', Row(children: const [FittedBox(child: wideChild)]))}');
    // A layout builder is told the constraints it builds in, and a default text style styles the text under it.
    final told = (around) => pk(around(LayoutBuilder(builder: (_c, BoxConstraints given) =>
        SizedBox(width: given.maxWidth / 2.0, height: given.maxHeight < 1000.0 ? given.maxHeight / 3.0 : 7.0, child: const Placeholder()))));
    print('layout builder: ${told((Widget child) => Center(child: child))}| ${told((Widget child) => Padding(padding: const EdgeInsets.all(50.0), child: Align(alignment: Alignment.topLeft, child: child)))}'
        '| ${told((Widget child) => Column(children: [child]))}');
    print('default style: ${_placedKind('Text', Center(child: const DefaultTextStyle(style: TextStyle(fontSize: 28.0), child: Text('ab'))))}'
        '| ${_placedKind('Text', Center(child: const DefaultTextStyle(style: TextStyle(fontSize: 28.0), child: Text('ab', style: TextStyle(fontSize: 14.0)))))}'
        '| ${_placedKind('Text', Center(child: const DefaultTextStyle(style: TextStyle(fontSize: 28.0), child: DefaultTextStyle(style: TextStyle(fontSize: 7.0), child: Text('ab')))))}');
    // A grid cuts its width into equal tiles, the spacing between them, and each tile's height from its ratio.
    final tiles = const [dot, dot, dot, dot, dot];
    print('grid: ${pk(GridView.count(crossAxisCount: 2, children: tiles))}'
        '| ${pk(GridView.count(crossAxisCount: 3, mainAxisSpacing: 6.0, crossAxisSpacing: 30.0, childAspectRatio: 2.0, children: tiles))}'
        '| ${_placedKind('GridView', Center(child: GridView.count(crossAxisCount: 4, children: tiles)))}| ${_placedKind('GridView', Column(children: [Expanded(child: GridView.count(crossAxisCount: 4, children: tiles))]))}');
    // Text of spans that fits keeps all of its letters, though an ellipsis would not fit beside it; a single word too
    // long for the line is cut, whether the text may wrap or not (`RenderParagraph`, `TextOverflow.ellipsis`).
    final spans = (text, softWrap, width) => _texts(runAppWithSize(Center(child: SizedBox(width: width, height: 100.0,
        child: RichText(text: TextSpan(text: text, style: const TextStyle(fontSize: 10.0)), softWrap: softWrap, overflow: TextOverflow.ellipsis))), const Size(300.0, 300.0)).root);
    print('spans: ${spans('abcd', false, 25.0)} | ${spans('abcd', true, 25.0)} | ${spans('abcdefghijkl', false, 40.0)} | ${spans('abcdefghijkl', true, 40.0)}');
    // A line is cut between characters, never inside one. The estimate gives each byte of UTF-8 6.0 at this size, so `’`
    // and `…` are 18.0 wide and an emoji 24.0: what does not leave room for the whole character goes with it.
    print('cut spans: ${spans('ab’cd', false, 40.0)} | ${spans('ab’cdef', false, 50.0)} | ${spans('ab😀cdef', false, 50.0)} | ${spans('ab😀cdef', false, 56.0)} | ${spans('😀bc', false, 20.0)}');
    print('cut text: ${_set('ab’cdefgh', 40.0, false, null, TextOverflow.ellipsis)} | ${_set('ab’cdefgh', 50.0, false, null, TextOverflow.ellipsis)} | ${_set('it’s a long tale', 40.0, true, 2, TextOverflow.ellipsis)}');
    print('broken words: ${_set('a😀😀b', 20.0, true, null, TextOverflow.clip)} | ${_set('’’’’', 30.0, true, null, TextOverflow.clip)} | ${_set('’’’’', 40.0, true, null, TextOverflow.clip)}');
    // Han text breaks between its characters and at its spaces, and a line does not keep the space it is broken at. A
    // bracket stays with what it encloses, a comma or full stop with what it follows (UAX #14: OP, CL, ID). A Han
    // character is three bytes here, 18.0 wide.
    print('han words: ${_set('Hello 世界 again and on', 36.0, true, null, TextOverflow.clip)} | ${_set('Hello 世界 again and on', 60.0, true, null, TextOverflow.clip)} | ${_set('山《水》山「水」山、水。', 60.0, true, null, TextOverflow.clip)}');
    // A shrink-wrapped viewport is only as tall as its content (`RenderShrinkWrappingViewport`), within what it is
    // given: under a `Column`'s unbounded height, centred in loose room, filling tight room, and cut off at the room's
    // height when the content is taller. A list stretches its children across and is as tall as they are.
    print('shrink wrap: ${_placedKind('GridView', Column(children: [GridView.count(crossAxisCount: 4, shrinkWrap: true, children: tiles)]))}'
        '| ${_placedKind('GridView', Center(child: GridView.count(crossAxisCount: 4, shrinkWrap: true, children: tiles)))}| ${_placedKind('GridView', GridView.count(crossAxisCount: 4, shrinkWrap: true, children: tiles))}'
        '| ${_placedKind('GridView', Center(child: GridView.count(crossAxisCount: 1, shrinkWrap: true, children: tiles)))}'
        '| ${_placedKind('ListView', Center(child: ListView(shrinkWrap: true, children: const [dot, dot])))}| ${_placedKind('ListView', Center(child: ListView(children: const [dot, dot])))}'
        '| ${pk(Center(child: ListView(shrinkWrap: true, children: const [dot, dot])))}');
    print('unconstrained: ${pk(UnconstrainedBox(child: dot))}| ${pk(UnconstrainedBox(alignment: Alignment.bottomLeft, child: wideChild))}| ${_placedKind('UnconstrainedBox', Center(child: const UnconstrainedBox(child: dot)))}');
    print('fill: ${pk(Stack(children: [Positioned.fill(child: const Placeholder()), Positioned.fill(left: 10.0, bottom: 20.0, child: const Placeholder())]))}'
        '| ${pk(AnimatedOpacity(opacity: 0.25, duration: const Duration(milliseconds: 200), child: dot))}');
    // A widget reads the direction, text style, icon theme, media and theme around it from its context.
    // Nothing gives a bare tree a direction; a `Directionality` does, and so does `MaterialApp`, whose `Localizations`
    // puts one of the locale's direction around the app. A `Theme` (and so a `MaterialApp`) hands its icon theme down:
    // `kDefaultIconDarkColor`, 0xDD000000, under a light scheme, with the fallback's size.
    print('direction of: ${_strict((Widget child) => child)} | ${_strict((Widget child) => Directionality(textDirection: TextDirection.rtl, child: child))} '
        '| ${_strict((Widget child) => MaterialApp(home: child))} | ${_strict((Widget child) => Directionality(textDirection: TextDirection.rtl, child: MaterialApp(home: child)))}');
    print('ambient: ${_ambient((Widget child) => child)}');
    print('ambient rtl: ${_ambient((Widget child) => Directionality(textDirection: TextDirection.rtl, child: child))}');
    print('ambient icons: ${_ambient((Widget child) => IconTheme(data: const IconThemeData(color: 0xFF010203, size: 40.0), child: IconTheme(data: const IconThemeData(size: 12.0), child: child)))}');
    print('ambient icon colour: ${_ambient((Widget child) => IconTheme(data: const IconThemeData(color: 0xFF010203, size: 40.0), child: child))}');
    print('ambient theme: ${_ambient((Widget child) => Theme(data: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.red)), child: child))}');
    print('ambient app: ${_ambient((Widget child) => MaterialApp(home: child))}');
    // A theme's own `iconTheme` replaces the default whole (a size alone leaves the colour to the fallback's black), a
    // seeded theme carries it through, and a dark scheme's default is `kDefaultIconLightColor`, white.
    print('ambient theme icons: ${_ambient((Widget child) => Theme(data: const ThemeData(iconTheme: IconThemeData(color: 0xFF112233, size: 30.0)), child: child))}'
        ' | ${_ambient((Widget child) => Theme(data: const ThemeData(iconTheme: IconThemeData(size: 30.0)), child: child))}');
    print('ambient seeded icons: ${_ambient((Widget child) => Theme(data: ThemeData(colorSchemeSeed: Color(Colors.red), iconTheme: const IconThemeData(color: 0xFF112233)), child: child))}');
    print('ambient dark: ${_ambient((Widget child) => Theme(data: ThemeData.dark(), child: child))} | ${_ambient((Widget child) => MaterialApp(theme: ThemeData.dark(), home: child))}');
    // A list built on demand calls its builder with the list's own context: each item sees the app's media, direction,
    // theme and icon theme, and is handed its index.
    print('built: ${_texts(runAppWithSize(MaterialApp(theme: ThemeData.dark(), home: ListView.builder(itemCount: 2, itemBuilder: (context, index) =>
        Text('$index ${MediaQuery.of(context).size.width} ${Directionality.of(context)} ${Theme.of(context).colorScheme.primary} ${IconTheme.of(context).color};', softWrap: false))), const Size(640.0, 480.0)).root)}');
    print('icon sizes: ${_placedKind('Icon', Center(child: const Icon(Icons.add)))}| ${_placedKind('Icon', Center(child: const IconTheme(data: IconThemeData(size: 40.0), child: Icon(Icons.add))))}'
        '| ${_placedKind('Icon', Center(child: const IconTheme(data: IconThemeData(size: 40.0), child: Icon(Icons.add, size: 10.0))))}');
    // A bottom bar lies at the foot of its scaffold, `kBottomNavigationBarHeight` (56.0) tall, and its items share its
    // width out evenly (`_BottomNavigationTile` is an `Expanded`), each icon in the middle of its own share. The icon of
    // the current item has the selected colour and the others the unselected one. A tap answers the index of the item it
    // lands in; above the bar, or on a bar with no `onTap`, nothing takes it.
    final icons = _bar(const Icon(Icons.add), (index) => print('item $index'));
    print('nav: ${_kindBoxes('BottomNavigationBar', icons, 0.0, 0.0)}| ${_middles('Icon', icons, 0.0)}| ${_texts(_bar(const Tint(), null))}');
    _tap(icons, 10.0, 290.0);
    _tap(icons, 99.0, 290.0);
    _tap(icons, 101.0, 245.0);
    _tap(icons, 299.0, 299.0);
    _tap(icons, 150.0, 200.0);
    _tap(_bar(const Icon(Icons.add), null), 150.0, 290.0);
    // A drawer is 304.0 wide where there is room, and fills the height (`BoxConstraints.expand(width: _kWidth)`).
    final drawer = (screen) => _kindBoxes('Drawer', runAppWithSize(const Align(alignment: Alignment.topLeft, child: Drawer()), screen).root, 0.0, 0.0);
    print('drawer: ${drawer(const Size(640.0, 480.0))}| ${drawer(const Size(200.0, 300.0))}');
    // A flip mirrors its child about its middle, so the corner that was at the origin lands on the far side.
    print('flip: ${_fittedLayers(Transform.flip(flipX: true, child: const Placeholder()))}| ${_fittedLayers(Transform.flip(flipY: true, child: const Placeholder()))}| ${_fittedLayers(Transform.flip(flipX: true, flipY: true, child: const Placeholder()))}');
    // Insets grow a rectangle outwards on each side by that side's inset, or shrink it inwards.
    const insets = EdgeInsets.fromLTRB(1.0, 2.0, 3.0, 4.0);
    final around = Rect.fromCenter(center: const Offset(50.0, 40.0), width: 20.0, height: 10.0);
    print('rects: ${_sides(around)} middle ${around.center.dx},${around.center.dy} empty ${around.isEmpty} | ${_sides(insets.inflateRect(around))} | ${_sides(insets.deflateRect(around))} | empty ${const EdgeInsets.all(5.0).deflateRect(around).isEmpty}');
  });
}
