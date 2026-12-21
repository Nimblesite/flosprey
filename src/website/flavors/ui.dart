// osprey: namespace=samples
// osprey: module=Ui
import 'package:flutter/material.dart';

/// [WEB-FLAVORS] Pure widget tree node so TypeScript, Python, ML and default Osprey build the same Flutter UI as Dart.
sealed class UiNode {}

class UiText extends UiNode {
  final String data;
  const UiText(this.data);
}

class UiColumn extends UiNode {
  final List<UiNode> children;
  const UiColumn(this.children);
}

class UiRow extends UiNode {
  final List<UiNode> children;
  const UiRow(this.children);
}

class Button extends UiNode {
  final int Function(int) onPressed;
  final UiNode child;
  const Button(this.onPressed, this.child);
}

class ButtonProps {
  final int Function(int) onPressed;
  final UiNode child;
  const ButtonProps(this.onPressed, this.child);
}

/// [WEB-FLAVORS] A stateful widget description: its initial count and pure `build` function returning a `UiNode` tree.
class View {
  final int initial;
  final UiNode Function(int) build;
  const View(this.initial, this.build);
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
    count = widget.view.initial;
  }

  List<Widget> renderAll(List<UiNode> nodes) => mapList(nodes, render);

  Widget render(UiNode node) => switch (node) {
    UiText(data: final data) => Text(data),
    UiColumn(children: final children) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12.0,
      children: renderAll(children),
    ),
    UiRow(children: final children) => Row(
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

Widget stateful(View view) => Stateful(view);
UiNode text(String data) => UiText(data);
UiNode column(List<UiNode> children) => UiColumn(children);
UiNode row(List<UiNode> children) => UiRow(children);
UiNode elevatedButton(ButtonProps props) => Button(props.onPressed, props.child);
