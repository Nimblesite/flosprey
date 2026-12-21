// osprey: namespace=samples
// osprey: module=Ui
import 'package:flutter/material.dart';

/// [WEB-FLAVORS] Pure widget tree node, so all five flavors write the same tally and get the same Flutter UI.
sealed class UiNode {}

class UiText extends UiNode {
  final String data;
  const UiText(this.data);
}

class UiColumn extends UiNode {
  final List<UiNode> children;
  const UiColumn(this.children);
}

class Button extends UiNode {
  final int Function(int) onPressed;
  final UiNode child;
  const Button({required this.onPressed, required this.child});
}

/// [WEB-FLAVORS] TypeScript's object literal for a `Button`.
class ButtonProps {
  final int Function(int) onPressed;
  final UiNode child;
  const ButtonProps(this.onPressed, this.child);
}

/// [WEB-FLAVORS] A stateful widget description: its initial count and pure `build` function returning a `UiNode` tree.
class View {
  final int initial;
  final UiNode Function(int) build;
  const View({required this.initial, required this.build});
}

/// [WEB-FLAVORS] Owns the count in a real `StatefulWidget` and rebuilds the Flutter widget tree via `setState`.
class Stateful extends StatefulWidget {
  final View view;
  const Stateful(this.view);

  @override
  State<Stateful> createState() => StatefulState();
}

class StatefulState extends State<Stateful> {
  int count = 0;

  @override
  void initState() {
    super.initState();
    // The shared count is the default. A tally can request its own nonzero start.
    if (widget.view.initial != 0) {
      count = widget.view.initial;
    }
  }

  List<Widget> renderAll(List<UiNode> nodes) => mapList(nodes, render);

  Widget render(UiNode node) => switch (node) {
    UiText(data: final data) => Text(data),
    UiColumn(children: final children) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12.0,
      children: renderAll(children),
    ),
    Button(onPressed: final next, child: final child) => ElevatedButton(
      onPressed: () => setState(() { count = next(count); }),
      child: render(child),
    ),
  };

  @override
  Widget build(BuildContext _context) => render(widget.view.build(count));
}

/// [WEB-FLAVORS] What every flavor's tally is written with, Dart's included. TypeScript passes object literals where
/// the others name `View` and `Button`, so `button` takes one.
Widget stateful(View view) => Stateful(view);
UiNode column(List<UiNode> children) => UiColumn(children);
UiNode text(String data) => UiText(data);
UiNode button(ButtonProps props) => Button(onPressed: props.onPressed, child: props.child);

Widget flavorShell(Widget tally) => MaterialApp(home: Scaffold(body: Center(child: tally)));
