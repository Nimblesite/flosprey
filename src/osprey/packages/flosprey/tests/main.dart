// osprey: flavor=dart

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

/// Verbatim Flutter Material & Widgets smoke test ([FLAVOR-DART-FLUTTER]).

class CounterApp extends StatelessWidget {
  final int count;
  const CounterApp({required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MaterialApp(
      title: 'Flutter Demo',
      theme: theme,
      home: Scaffold(
        appBar: AppBar(title: Text('Flutter Demo Home Page')),
        body: Center(
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Count: $count'),
                ),
              ),
              Card.filled(child: Text('Filled')),
              Card.outlined(child: Text('Outlined')),
              Divider(thickness: 2.0, indent: 8.0, endIndent: 8.0),
              ElevatedButton(onPressed: () {}, child: Text('Press')),
              TextButton(onPressed: null, child: Text('Disabled')),
              ListTile(title: Text('Item'), subtitle: Text('Sub')),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          tooltip: 'Increment',
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}

/// What a widget is told by the context it is built in.
class Ambient extends StatelessWidget {
  const Ambient();

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final media = MediaQuery.of(context);
    return Text('${Directionality.of(context)} given ${Directionality.maybeOf(context) != null} '
        'icons ${icons.size} ${icons.color} media ${media.size.width}x${media.size.height} at ${media.devicePixelRatio} primary ${Theme.of(context).colorScheme.primary}', softWrap: false);
  }
}

/// What `Ambient` says under `around`.
_ambient(Widget Function(Widget) around) => _texts(runAppWithSize(around(const Ambient()), const Size(640.0, 480.0)).root);

_texts(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => run.text, null => '' }, (acc, c) => '$acc${_texts(c)}');

/// A stateful app the tap journey drives through `runApp`.
class TapCounter extends StatefulWidget {
  const TapCounter({super.key});

  @override
  State<TapCounter> createState() => TapCounterState();
}

class TapCounterState extends State<TapCounter> {
  int taps = 0;
  bool armed = true;

  @override
  Widget build(BuildContext _context) {
    return MaterialApp(
      title: 'Taps',
      home: Scaffold(
        body: Column(
          children: [
            Text('taps=$taps armed=$armed'),
            ElevatedButton(
              onPressed: armed ? () { setState(() { taps = satAdd(taps, 1); }); } : null,
              child: Text('Tap'),
            ),
            TextButton(onPressed: () { setState(() { armed = !armed; }); }, child: Text('Arm')),
          ],
        ),
      ),
    );
  }
}

_countNodes(RenderNode node) {
  return foldList(node.children, 1, (acc, child) => satAdd(acc, _countNodes(child)));
}

/// Each text the frame draws, as `show` writes it.
_inked(show) {
  final runs = mapDrawOps(
    frameOps(),
    (_x, _y, _w, _h, _r, _c, _d) => '',
    (_x, _y, _w, _h, _r, _sw, _c, _d) => '',
    (_x, _y, _w, _h, _r, _e, _c, _d) => '',
    (_cx, _cy, _r, _c, _d) => '',
    (run, _x, _y, size, argb, _d) => show(run, size, argb),
    (_img, _x, _y, _w, _h, _op, _d) => '',
    (_g, _x, _y, _w, _h, _r, _d) => '',
    (_l, _d) => '',
  );
  return foldList(runs, '', (acc, run) => '$acc$run');
}

/// A button in a shape: scaled to half, turned a quarter, moved, flattened, clipped, or as it is.
class Shaped extends StatefulWidget {
  final String shape;
  const Shaped(this.shape);

  @override
  State<Shaped> createState() => _ShapedState();
}

class _ShapedState extends State<Shaped> {
  int taps = 0;

  Widget _shaped(Widget button) => switch (widget.shape) {
    'half' => Transform.scale(scale: 0.5, child: button),
    'turned' => Transform.rotate(angle: 1.5707963267948966, child: button),
    'moved' => Transform.translate(offset: const Offset(0.0, 100.0), child: button),
    'flat' => Transform.scale(scale: 0.0, child: button),
    'clipped' => SizedBox(width: 100.0, height: 40.0, child: ClipRect(child: Transform.translate(offset: const Offset(0.0, 30.0), child: button))),
    'rounded' => ClipRRect(borderRadius: BorderRadius.circular(20.0), child: button),
    'tab' => ClipRRect(borderRadius: const BorderRadius.only(topLeft: Radius.circular(20.0)), child: button),
    'oval' => ClipOval(child: button),
    'ink' => InkWell(onTap: () { setState(() { taps = satAdd(taps, 1); }); }, child: const SizedBox(width: 100.0, height: 40.0)),
    'tooltip' => Tooltip(message: 'Count', child: button),
    'ignored' => IgnorePointer(child: button),
    'heeded' => IgnorePointer(ignoring: false, child: button),
    'absorbed' => AbsorbPointer(child: button),
    'heard' => AbsorbPointer(absorbing: false, child: button),
    'hidden' => Visibility(visible: false, child: button),
    'shown' => Visibility(child: button),
    'under glass' => Stack(children: [button, const IgnorePointer(child: SizedBox(width: 100.0, height: 40.0))]),
    'under a lid' => Stack(children: [button, const AbsorbPointer(child: SizedBox(width: 100.0, height: 40.0))]),
    'under an open lid' => Stack(children: [button, const AbsorbPointer(absorbing: false, child: SizedBox(width: 100.0, height: 40.0))]),
    _ => button,
  };

  @override
  Widget build(BuildContext _context) {
    return MaterialApp(home: Column(children: [
      Text('$taps'),
      _shaped(GestureDetector(onTap: () { setState(() { taps = satAdd(taps, 1); }); }, child: const SizedBox(width: 100.0, height: 40.0))),
    ]));
  }
}

/// The frame `runApp` last painted: its text runs, and where each box sits.
_frame() {
  final shapes = mapDrawOps(
    frameOps(),
    (x, y, w, h, _r, _c, _d) => 'box@$x,$y+$w,$h',
    (x, y, w, h, _r, _sw, _c, _d) => 'border@$x,$y+$w,$h',
    (_x, _y, _w, _h, _r, _e, _c, _d) => 'shadow',
    (_cx, _cy, _r, _c, _d) => 'disc',
    (run, _x, _y, _sz, _c, _d) => run.text,
    (img, x, y, w, h, op, _d) => 'img@${img.asset}:${img.color}/${img.fit}/${img.repeat}:$x,$y+$w,$h@$op',
    (_g, x, y, w, h, _r, _d) => "gradient@$x,$y+$w,$h",
    (l, _d) => 'layer#${l.kind}@${l.a},${l.b}',
  );
  return foldList(shapes, '', (acc, shape) => '$acc[$shape]');
}

/// One host event: the pointer lifts at `(x, y)` and the app's frame is drawn.
_tapAt(app, x, y) {
  setPointer(true, x, y);
  runApp(app);
  setPointer(false, 0.0, 0.0);
  return _frame();
}

/// The count after a tap at each place in turn: the middle, near a side, above, low in, below and far below the button,
/// then just inside each corner of its box.
_shapedTaps(shape) {
  final app = Shaped(shape);
  setSurface(const Size(393.0, 852.0));
  runApp(app);
  final places = [Offset(196.5, 40.0), Offset(156.5, 40.0), Offset(196.5, 5.0), Offset(196.5, 55.0), Offset(196.5, 75.0), Offset(196.5, 140.0),
    Offset(149.5, 22.0), Offset(243.5, 22.0), Offset(149.5, 58.0), Offset(243.5, 58.0)];
  return foldList(places, '[$shape', (acc, at) {
    final _ = _tapAt(app, at.dx, at.dy);
    return '$acc ${_inked((run, _size, _argb) => run.text)}';
  }) + ']';
}

/// Where a 300.0 long flex puts its children, and what it reports.
_flexed(MainAxisAlignment alignment, double spacing, bool vertical, List<Widget> children) {
  final root = runAppWithSize(Center(child: SizedBox(width: 300.0, height: 300.0, child: Flex(
    direction: vertical ? Axis.vertical : Axis.horizontal,
    mainAxisAlignment: alignment, spacing: spacing, children: children,
  ))), const Size(800.0, 600.0)).root;
  return '${_flexSpots(root, vertical)}${firstLayoutError(root)}';
}

_flexSpots(RenderNode node, bool vertical) => node.kind == 'Flex'
    ? foldList(node.children, '', (acc, c) => '$acc${vertical ? c.offset.dy : c.offset.dx}+${vertical ? c.size.height : c.size.width} ')
    : foldList(node.children, '', (acc, c) => '$acc${_flexSpots(c, vertical)}');

/// Where a 300.0 square flex puts three children of 50.0, 60.0 and 70.0 along and across itself, under an `ambient`
/// direction and its `own`, and what it reports.
_directed(TextDirection ambient, TextDirection? own, bool vertical, CrossAxisAlignment across, double spacing) {
  final root = runAppWithSize(Center(child: SizedBox(width: 300.0, height: 300.0, child: Directionality(
    textDirection: ambient,
    child: Flex(
      direction: vertical ? Axis.vertical : Axis.horizontal,
      textDirection: own, crossAxisAlignment: across, spacing: spacing,
      children: const [SizedBox(width: 50.0, height: 50.0), SizedBox(width: 60.0, height: 60.0), SizedBox(width: 70.0, height: 70.0)],
    ),
  ))), const Size(800.0, 600.0)).root;
  return '${_flexCorners(root)}${firstLayoutError(root)}';
}

/// The left edge on screen and the width of every `SizedBox` under `node`, whose own left edge is `left`.
_inkedBoxes(RenderNode node, double left) => foldList(node.children, node.kind == 'SizedBox' ? '${left + node.offset.dx}+${node.size.width} ' : '',
    (acc, c) => '$acc${_inkedBoxes(c, left + node.offset.dx)}');

/// Where the lines of a text wrapped in 60.0 start, under an `ambient` direction and the text's `own`.
_wrappedStarts(TextDirection ambient, TextDirection? own, TextAlign? align) => _lineStarts(runAppWithSize(Directionality(textDirection: ambient,
    child: Center(child: SizedBox(width: 60.0, child: Text('aaaa bbbb ccc', softWrap: true, textAlign: align, textDirection: own)))), const Size(800.0, 600.0)).root);

/// Where each wrapped line under `node` starts in its text box.
_lineStarts(RenderNode node) => foldList(node.children, node.kind == 'TextLine' ? '${node.offset.dx} ' : '', (acc, c) => '$acc${_lineStarts(c)}');

_flexCorners(RenderNode node) => node.kind == 'Flex'
    ? foldList(node.children, '', (acc, c) => '$acc${c.offset.dx},${c.offset.dy} ')
    : foldList(node.children, '', (acc, c) => '$acc${_flexCorners(c)}');

/// The runs `text` is set in when it has `width` of room, the height of its box, and how many `Text` nodes it makes.
_set(double width, Widget text) {
  final root = runAppWithSize(Center(child: SizedBox(width: width, child: text)), const Size(800.0, 600.0)).root;
  return '${_runs(root)} ${_textBoxes(root)}';
}

_runs(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => '[${run.text}]', null => '' }, (acc, c) => '$acc${_runs(c)}');

_textBoxes(RenderNode node) => foldList(node.children, node.kind == 'Text' ? '${node.size.width}x${node.size.height} ' : '', (acc, c) => '$acc${_textBoxes(c)}');

/// The lines a `RichText` of three spans is set in when it has `width` of room: each line's runs, and its box.
_spanned(double width, bool softWrap, TextOverflow overflow, String middle) {
  final root = runAppWithSize(Center(child: SizedBox(width: width, child: RichText(softWrap: softWrap, overflow: overflow, text: TextSpan(
    text: 'one two ',
    style: const TextStyle(fontSize: 10.0),
    children: [TextSpan(text: middle, style: const TextStyle(fontSize: 20.0)), const TextSpan(text: ' five six')],
  )))), const Size(800.0, 600.0)).root;
  return '${_spanLines(root)}${_richBoxes(root)}';
}

_spanLines(RenderNode node) => foldList(node.children, node.kind == 'RichTextLine' ? '/ ' : '', (acc, c) => '$acc${_spanLines(c)}') +
    switch (node.text) { Some(value: final run) => '[${run.text}]@${node.offset.dx} ', null => '' };

_richBoxes(RenderNode node) => foldList(node.children, node.kind == 'RichText' ? '${node.size.width}x${node.size.height}' : '', (acc, c) => '$acc${_richBoxes(c)}');

/// Stacks `depth` deep around a 5.0 wide box, each with a child placed 1.0 from its left as well.
Widget _stacks(int depth) => depth == 0
    ? const SizedBox(width: 5.0, height: 5.0)
    : Stack(alignment: Alignment.center, children: [_stacks(satSub(depth, 1)), const Positioned(left: 1.0, top: 0.0, child: Text('.'))]);

/// Where on screen `kind` nodes under `node` are and how large, for `child` in the middle of a 300.0 square.
_placedKind(String kind, Widget child) => _kindBoxes(kind, runAppWithSize(Center(child: SizedBox(width: 300.0, height: 300.0, child: child)), const Size(300.0, 300.0)).root, 0.0, 0.0);

_kindBoxes(String kind, RenderNode node, double left, double top) {
  final x = left + node.offset.dx;
  final y = top + node.offset.dy;
  return foldList(node.children, node.kind == kind ? '$x,$y+${node.size.width}x${node.size.height} ' : '', (acc, c) => '$acc${_kindBoxes(kind, c, x, y)}');
}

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

/// Boxes `depth` deep, each a row or column holding the next box at its own size beside a child that takes the rest.
Widget _nested(int depth, bool vertical) => SizedBox(
  width: 10.0 + toFloat(depth),
  height: 10.0 + toFloat(depth),
  child: depth == 0
      ? null
      : Flex(direction: vertical ? Axis.vertical : Axis.horizontal, children: [
          _nested(satSub(depth, 1), !vertical),
          Expanded(child: const SizedBox(width: 5.0, height: 5.0)),
        ]),
);

main() {
  withEstimatedText(() {
    final app = CounterApp(count: 3);
    runApp(app);
    final mounted = runAppWithSize(app, const Size(800.0, 600.0));
    final ops = frameOps();
    final nodes = _countNodes(mounted.root);
    print('kind=${mounted.root.kind} size=${mounted.root.size.width}x${mounted.root.size.height} nodes=$nodes ops=${listLength(ops)}');
    const tapApp = TapCounter();
    setSurface(const Size(393.0, 852.0));
    runApp(tapApp);
    print(_frame());
    // Tap twice, disarm, tap the disabled button, re-arm, tap, then miss everything.
    final journey = [
      _tapAt(tapApp, 70.0, 40.0),
      _tapAt(tapApp, 70.0, 40.0),
      _tapAt(tapApp, 70.0, 75.0),
      _tapAt(tapApp, 70.0, 40.0),
      _tapAt(tapApp, 70.0, 75.0),
      _tapAt(tapApp, 70.0, 40.0),
      _tapAt(tapApp, 300.0, 700.0),
    ];
    print(foldList(journey, '', (acc, shown) => '$acc$shown\n'));
    // Text too long for its tile ends in an ellipsis where the rest fits; text that fits is left whole.
    for (final width in [393.0, 240.0, 120.0, 60.0]) {
      setSurface(Size(width, 200.0));
      runApp(const MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ListTile(
                title: Text('A title that is far too long for one line of a tile', overflow: TextOverflow.ellipsis),
                subtitle: Text('Its subtitle is also too long to be shown whole', overflow: TextOverflow.ellipsis),
              ),
              ListTile(title: Text('Short', overflow: TextOverflow.ellipsis), subtitle: Text('Not cut: no overflow is asked for')),
            ],
          ),
        ),
      ));
      print('$width: ${_frame()}');
    }
    // Material 3 seeded theme, tonal/disabled FilledButton, OutlinedButton, and Card variants.
    final lightSeed = ColorScheme.fromSeed(seedColor: const Color(0xff6750a4));
    final darkSeed = ColorScheme.fromSeed(seedColor: const Color(0xff6750a4), brightness: Brightness.dark);
    print('seed light=${lightSeed.primary},${lightSeed.secondaryContainer},${lightSeed.outline} dark=${darkSeed.primary},${darkSeed.secondaryContainer},${darkSeed.outline}');
    setSurface(const Size(360.0, 640.0));
    runApp(MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color(0xff6750a4)),
      home: Scaffold(
        appBar: AppBar(title: const Text('M3')),
        body: Column(
          spacing: 8.0,
          children: [
            Card.filled(child: const Text('Filled')),
            Card.outlined(child: const Text('Outlined')),
            FilledButton(onPressed: () {}, child: const Text('Primary')),
            FilledButton.tonal(onPressed: () {}, child: const Text('Tonal')),
            const FilledButton.tonal(onPressed: null, child: Text('Off')),
            OutlinedButton(onPressed: () {}, child: const Text('Outline')),
          ],
        ),
      ),
    ));
    print('m3: ${_frame()}');
    // TabController: upstream's index setter moves the previous index, and ignores the current index and one-tab controllers.
    final tabs = TabController(length: 3, vsync: Object());
    print('tabs ${tabs.length}: ${tabs.index}<-${tabs.previousIndex}');
    for (final next in [2, 2, 1, 0, 0, 2]) {
      tabs.index = next;
      print('tabs set $next: ${tabs.index}<-${tabs.previousIndex}');
    }
    final started = TabController(initialIndex: 1, length: 2, vsync: Object());
    started.index = 0;
    print('started at 1, set 0: ${started.index}<-${started.previousIndex}');
    final single = TabController(length: 1, vsync: Object());
    single.index = 0;
    print('one tab, set 0: ${single.index}<-${single.previousIndex}');
    // Image.asset stretched layout, opacity Animation<double>, zero-opacity elision, and Positioned offset.
    setSurface(const Size(300.0, 200.0));
    runApp(MaterialApp(
      home: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/bg.png'),
          Positioned(
            left: 12.0,
            top: 24.0,
            child: Image.asset('assets/sun.png', width: 64.0, height: 48.0, opacity: const Animation<double>(0.5)),
          ),
          Image.asset('assets/hidden.png', width: 40.0, height: 40.0, opacity: const Animation<double>(0.0)),
          Positioned(left: 0.0, top: 160.0, width: 300.0, height: 40.0, child: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0x0016184D), Color(0xFF16184D)], stops: const [0.3, 1.0])))),
        ],
      ),
    ));
    print('img: ${_frame()}');
    // Layers: ClipRect, ClipRRect, Opacity (0/0.5/1), Transform.scale(neg=flip)/translate/rotate, FractionallySizedBox, Image color/fit/repeat, RichText spans, TextStyle shadows.
    setSurface(const Size(200.0, 120.0));
    runApp(MaterialApp(
      home: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(child: Transform.scale(
            scaleX: -1.5,
            scaleY: 1.5,
            child: Image.asset('assets/tex.png', color: const Color(0xFF688750), fit: BoxFit.contain, repeat: ImageRepeat.repeat, alignment: Alignment.topCenter, opacity: AlwaysStoppedAnimation<double>(0.8)),
          )),
          Opacity(opacity: 0.0, child: const Text('Hidden')),
          Opacity(opacity: 0.5, child: ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(60.0)),
            child: Transform.translate(offset: const Offset(4.0, 8.0), child: const Text('Half', style: TextStyle(shadows: [Shadow(color: Color(0x80000000), offset: Offset(0.0, 2.0), blurRadius: 4.0)]))),
          )),
          FractionallySizedBox(
            alignment: Alignment.bottomCenter,
            heightFactor: 0.5,
            child: RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: TextStyle(fontSize: 32.0, color: Colors.white),
                children: [
                  TextSpan(text: 'Pyramids\n'),
                  TextSpan(text: 'of ', style: TextStyle(fontSize: 16.0)),
                  TextSpan(text: 'Giza'),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
    print('layers: ${_frame()}');
    // Regression: Container(width: 78, alignment: center) with height: null inside Row inside Column must shrink-wrap vertically, not stretch to viewport height.
    setSurface(const Size(360.0, 600.0));
    runApp(MaterialApp(
      home: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.0,
        children: [
          Container(
            padding: EdgeInsets.all(10.0),
            color: 0xFF222222,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12.0,
              children: [
                Container(width: 78.0, alignment: Alignment.center, padding: EdgeInsets.symmetric(vertical: 5.0), color: 0xFF111111, child: const Text('1632 CE')),
                Expanded(child: const Text('Foundation Laid', softWrap: true)),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(10.0),
            color: 0xFF222222,
            child: const Text('Main Dome Finished'),
          ),
        ],
      ),
    ));
    print('timeline: ${_frame()}');
    // What a style leaves out comes from the span around it, then from the bar, button or page it is on.
    const heavy = TextStyle(fontWeight: FontWeight.w700);
    runApp(MaterialApp(home: Scaffold(
      appBar: AppBar(title: const Text('title', style: TextStyle(fontSize: 10.0))),
      body: Column(children: [
        RichText(text: const TextSpan(
          style: TextStyle(fontSize: 32.0, color: Colors.white, fontWeight: FontWeight.w700),
          children: [
            TextSpan(text: 'all'),
            TextSpan(text: 'size', style: TextStyle(fontSize: 16.0)),
            TextSpan(text: 'color', style: TextStyle(color: 0xFFFF0000), children: [
              TextSpan(text: 'weight', style: TextStyle(weight: 300)),
            ]),
          ],
        )),
        const Text('default'),
        ElevatedButton(onPressed: () {}, child: const Text('button', style: TextStyle(fontSize: 9.0))),
        const Text('small', style: TextStyle(fontSize: 10.0)),
        const Text('red', style: TextStyle(color: 0xFFFF0000)),
        Text('copied', style: heavy.copyWith(weight: 300)),
        Text('kept', style: heavy.copyWith(fontSize: 12.0)),
        Text('black', style: heavy.copyWith(fontWeight: FontWeight.w900)),
      ]),
    )));
    print('styles: ${_inked((run, size, argb) => '[${run.text} $size/$argb/${run.weight}]')}');
    // A tap lands where the button is drawn, never where it would have been without its shape, or where it is cut off.
    // The count is 20.0 tall, so the unshaped button is at (146.5, 20.0), 100.0 by 40.0.
    final taps = foldList(['plain', 'half', 'turned', 'moved', 'flat', 'clipped', 'rounded', 'tab', 'oval'], '', (acc, shape) => '$acc${_shapedTaps(shape)}');
    print('shaped: $taps');
    // How the room left over is shared, for no child, one and three, along both axes.
    const box = SizedBox(width: 50.0, height: 50.0);
    for (final alignment in [MainAxisAlignment.start, MainAxisAlignment.center, MainAxisAlignment.end, MainAxisAlignment.spaceBetween, MainAxisAlignment.spaceAround, MainAxisAlignment.spaceEvenly]) {
      print('${mainAxisName(alignment)}: [${_flexed(alignment, 0.0, true, [])}][${_flexed(alignment, 10.0, false, [box])}][${_flexed(alignment, 0.0, true, [box, box, box])}][${_flexed(alignment, 15.0, false, [box, box, box])}]');
    }
    // Children too long for the flex are reported, and a rounding error is not.
    for (final spacing in [75.0, 75.0000000000001, 75.25, 79.0, 100.0]) {
      print('spacing $spacing: ${_flexed(MainAxisAlignment.center, spacing, true, [box, box, box])}| ${_flexed(MainAxisAlignment.center, spacing, false, [box, box, box])}');
    }
    // A child whose flex is 0 keeps its own size, and one that fills endless room is reported.
    print('flex: ${_flexed(MainAxisAlignment.start, 0.0, true, [Flexible(flex: 0, child: box), Expanded(child: box), Expanded(flex: 0, child: box), Flexible(flex: 4, child: box)])}');
    for (final child in <Widget>[Expanded(child: box), Flexible(child: box), Expanded(flex: 0, child: box), box]) {
      for (final size in [MainAxisSize.max, MainAxisSize.min]) {
        final down = _flexed(MainAxisAlignment.start, 0.0, true, [Column(mainAxisSize: size, children: [child])]);
        final along = _flexed(MainAxisAlignment.start, 0.0, false, [Row(mainAxisSize: size, children: [child])]);
        print('unbounded: ${contains(down, 'height constraints are unbounded')} ${contains(along, 'width constraints are unbounded')}');
      }
    }
    print(_flexed(MainAxisAlignment.start, 0.0, true, [Column(children: [Expanded(child: box)])]));
    // Right to left, a row starts at its right edge and a column's start is its right side; a flex's own direction
    // wins over the one around it, and a row too long overflows on the left.
    for (final vertical in [false, true]) {
      for (final across in [CrossAxisAlignment.start, CrossAxisAlignment.center, CrossAxisAlignment.end]) {
        print('rtl ${vertical ? 'column' : 'row'}: [${_directed(TextDirection.rtl, null, vertical, across, 0.0)}] [${_directed(TextDirection.ltr, TextDirection.rtl, vertical, across, 10.0)}] [${_directed(TextDirection.rtl, TextDirection.ltr, vertical, across, 0.0)}] [${_directed(TextDirection.ltr, null, vertical, across, 0.0)}]');
      }
      print('rtl overflow: ${_directed(TextDirection.rtl, null, vertical, CrossAxisAlignment.start, 70.0)}');
    }
    final inner = runAppWithSize(Directionality(textDirection: TextDirection.rtl, child: Row(children: [
      const SizedBox(width: 100.0, height: 10.0),
      Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: 200.0, height: 10.0, child: Row(children: const [SizedBox(width: 20.0, height: 10.0)]))),
      Padding(padding: const EdgeInsets.all(5.0), child: SizedBox(width: 200.0, height: 10.0, child: Row(children: const [SizedBox(width: 20.0, height: 10.0)]))),
    ])), const Size(800.0, 600.0)).root;
    print('rtl nested: ${_inkedBoxes(inner, 0.0)}');
    // Wrapped lines start at the side the direction gives them: 'ccc' is a letter shorter than the lines above it.
    for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
      final aligned = foldList([TextAlign.start, TextAlign.end, TextAlign.left, TextAlign.right, TextAlign.center], '', (acc, align) =>
          '$acc[${_wrappedStarts(direction, null, align)}| ${_wrappedStarts(direction, TextDirection.rtl, align)}]');
      print('text ${direction == TextDirection.rtl ? 'rtl' : 'ltr'}: [${_wrappedStarts(direction, null, null)}| ${_wrappedStarts(direction, TextDirection.rtl, null)}]$aligned');
    }
    // Text wraps unless told not to, stops at `maxLines`, and ends its last line with an ellipsis when asked. A letter is 8.4 wide.
    const words = 'one two three four five';
    print('wrap: ${_set(84.0, const Text(words))}| ${_set(84.0, const Text(words, softWrap: false))}| ${_set(400.0, const Text(words))}| ${_set(84.0, Row(children: const [Text(words)]))}');
    print('lines: ${_set(84.0, const Text(words, maxLines: 2))}| ${_set(84.0, const Text(words, maxLines: 1))}| ${_set(84.0, const Text(words, maxLines: 9))}| ${_set(84.0, const Text(words, maxLines: 2, softWrap: false))}');
    print('ellipsis: ${_set(84.0, const Text(words, maxLines: 2, overflow: TextOverflow.ellipsis))}| ${_set(84.0, const Text(words, overflow: TextOverflow.ellipsis))}| ${_set(84.0, const Text(words, maxLines: 3, overflow: TextOverflow.ellipsis))}| ${_set(84.0, const Text(words, softWrap: false, overflow: TextOverflow.ellipsis))}');
    print('breaks: ${_set(84.0, const Text('abcdefghijklmnopqrstuvwxyz'))}| ${_set(84.0, const Text('a\nb c'))}| ${_set(84.0, const Text('one two three\nfour\nfive', softWrap: false, maxLines: 2))}| ${_set(84.0, const Text('to abcdefghijklmnopqrstuvwxyz', maxLines: 2, overflow: TextOverflow.ellipsis))}| ${_set(84.0, const Text(''))}');
    // A `RichText` wraps between words across its spans, keeps a word too long on a line of its own, and with an
    // ellipsis keeps one line. A letter is 6.0 wide at size 10.0 and 12.0 at size 20.0.
    for (final width in [400.0, 120.0, 60.0]) {
      print('spans $width: ${_spanned(width, true, TextOverflow.clip, 'three four')} | ${_spanned(width, false, TextOverflow.clip, 'three four')} | ${_spanned(width, true, TextOverflow.ellipsis, 'three four')} | ${_spanned(width, true, TextOverflow.clip, 'three\nfour')}');
    }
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
    // A pointer passes through what ignores it to what lies behind, and stops at what absorbs it.
    print('pointers: ${foldList(['ink', 'tooltip', 'ignored', 'heeded', 'absorbed', 'heard', 'hidden', 'shown', 'under glass', 'under a lid', 'under an open lid'], '', (acc, shape) => '$acc${_shapedTaps(shape)}')}');
    const tile = SizedBox(width: 100.0, height: 40.0, child: Placeholder());
    const small = SizedBox(width: 60.0, height: 20.0, child: Placeholder());
    final tiles = const [tile, small, tile, tile, small];
    // A wrap starts a new run when the next child does not fit: 300 wide holds two tiles and a small one, with spacing two.
    print('wrap: ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Wrap(children: tiles)))}'
        '| ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Wrap(spacing: 50.0, runSpacing: 10.0, children: tiles)))}'
        '| ${_placedKind('Wrap', Align(alignment: Alignment.topLeft, child: Wrap(spacing: 50.0, runSpacing: 10.0, children: tiles)))}'
        '| ${_placedKind('Placeholder', Align(alignment: Alignment.topLeft, child: Wrap(direction: Axis.vertical, children: const [tile, tile, tile, tile, tile, tile, tile, tile, tile])))}'
        '| ${_placedKind('Wrap', Align(alignment: Alignment.topLeft, child: const Wrap()))}');
    for (final spread in [WrapAlignment.start, WrapAlignment.end, WrapAlignment.center, WrapAlignment.spaceBetween, WrapAlignment.spaceAround, WrapAlignment.spaceEvenly]) {
      print('wrap $spread: ${_placedKind('Placeholder', Wrap(alignment: spread, children: tiles))}'
          '| runs ${_placedKind('Placeholder', Wrap(runAlignment: spread, children: tiles))}');
    }
    for (final cross in [WrapCrossAlignment.start, WrapCrossAlignment.end, WrapCrossAlignment.center]) {
      print('wrap $cross: ${_placedKind('Placeholder', Wrap(crossAxisAlignment: cross, children: tiles))}');
    }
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
    final pk = (Widget w) => _placedKind('Placeholder', w);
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
    final fitted = (BoxFit fit, Widget child) => _fittedLayers(Center(child: SizedBox(width: 300.0, height: 300.0, child: FittedBox(fit: fit, child: child))));
    for (final fit in [BoxFit.fill, BoxFit.contain, BoxFit.cover, BoxFit.fitWidth, BoxFit.fitHeight, BoxFit.none, BoxFit.scaleDown]) {
      print('fitted $fit: ${fitted(fit, wideChild)}| small ${fitted(fit, dot)}');
    }
    print('fitted sizes: ${_placedKind('FittedBox', Center(child: const FittedBox(child: wideChild)))}| ${_placedKind('FittedBox', Center(child: const FittedBox(child: dot)))}'
        '| ${_placedKind('FittedBox', Center(child: const FittedBox(fit: BoxFit.scaleDown, child: wideChild)))}| ${_placedKind('FittedBox', Center(child: const FittedBox()))}'
        '| ${_placedKind('FittedBox', Row(children: const [FittedBox(child: wideChild)]))}');
    // A layout builder is told the constraints it builds in, and a default text style styles the text under it.
    final told = (Widget Function(Widget) around) => pk(around(LayoutBuilder(builder: (BuildContext _c, BoxConstraints given) =>
        SizedBox(width: given.maxWidth / 2.0, height: given.maxHeight < 1000.0 ? given.maxHeight / 3.0 : 7.0, child: const Placeholder()))));
    print('layout builder: ${told((Widget child) => Center(child: child))}| ${told((Widget child) => Padding(padding: const EdgeInsets.all(50.0), child: Align(alignment: Alignment.topLeft, child: child)))}'
        '| ${told((Widget child) => Column(children: [child]))}');
    print('default style: ${_placedKind('Text', Center(child: const DefaultTextStyle(style: TextStyle(fontSize: 28.0), child: Text('ab'))))}'
        '| ${_placedKind('Text', Center(child: const DefaultTextStyle(style: TextStyle(fontSize: 28.0), child: Text('ab', style: TextStyle(fontSize: 14.0)))))}'
        '| ${_placedKind('Text', Center(child: const DefaultTextStyle(style: TextStyle(fontSize: 28.0), child: DefaultTextStyle(style: TextStyle(fontSize: 7.0), child: Text('ab')))))}');
    // A grid cuts its width into equal tiles, the spacing between them, and each tile's height from its ratio.
    final nine = const [dot, dot, dot, dot, dot];
    print('grid: ${pk(GridView.count(crossAxisCount: 2, children: nine))}'
        '| ${pk(GridView.count(crossAxisCount: 3, mainAxisSpacing: 6.0, crossAxisSpacing: 30.0, childAspectRatio: 2.0, children: nine))}'
        '| ${_placedKind('GridView', Center(child: GridView.count(crossAxisCount: 4, children: nine)))}| ${_placedKind('GridView', Column(children: [GridView.count(crossAxisCount: 4, children: nine)]))}');
    print('unconstrained: ${pk(UnconstrainedBox(child: dot))}| ${pk(UnconstrainedBox(alignment: Alignment.bottomLeft, child: wideChild))}| ${_placedKind('UnconstrainedBox', Center(child: const UnconstrainedBox(child: dot)))}');
    print('fill: ${pk(Stack(children: [Positioned.fill(child: const Placeholder()), Positioned.fill(left: 10.0, bottom: 20.0, child: const Placeholder())]))}'
        '| ${pk(AnimatedOpacity(opacity: 0.25, duration: const Duration(milliseconds: 200), child: dot))}');
    // A widget reads the direction, text style, icon theme, media and theme around it from its context.
    print('ambient: ${_ambient((Widget child) => child)}');
    print('ambient rtl: ${_ambient((Widget child) => Directionality(textDirection: TextDirection.rtl, child: child))}');
    print('ambient icons: ${_ambient((Widget child) => IconTheme(data: const IconThemeData(color: 0xFF010203, size: 40.0), child: IconTheme(data: const IconThemeData(size: 12.0), child: child)))}');
    print('ambient icon colour: ${_ambient((Widget child) => IconTheme(data: const IconThemeData(color: 0xFF010203, size: 40.0), child: child))}');
    print('ambient theme: ${_ambient((Widget child) => Theme(data: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.red)), child: child))}');
    print('ambient app: ${_ambient((Widget child) => MaterialApp(home: child))}');
    print('icon sizes: ${_placedKind('Icon', Center(child: const Icon(Icons.add)))}| ${_placedKind('Icon', Center(child: const IconTheme(data: IconThemeData(size: 40.0), child: Icon(Icons.add))))}'
        '| ${_placedKind('Icon', Center(child: const IconTheme(data: IconThemeData(size: 40.0), child: Icon(Icons.add, size: 10.0))))}');
    // A flex lays each child out once: at twice per level, 40 levels would be a million million layouts.
    for (final depth in [1, 4, 40]) {
      print('nested $depth: ${_flexed(MainAxisAlignment.start, 0.0, true, [_nested(depth, false)])}');
    }
    // So does a stack, whose children are laid out to size it and then placed.
    final stacked = runAppWithSize(_stacks(40), const Size(800.0, 600.0)).root;
    print('stacked 40: ${_inkedBoxes(stacked, 0.0)}');
  });
}
