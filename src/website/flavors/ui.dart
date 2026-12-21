// osprey: namespace=samples
// osprey: module=Ui
import 'package:flutter/material.dart';

/// [WEB-FLAVORS] A button of a tally: its label and the pure step it applies to the count.
class Step {
  final String label;
  final int Function(int) next;
  const Step(this.label, this.next);
}

/// [WEB-FLAVORS] A tally as data: its first count, the line `show` writes for a count, and its buttons.
class View {
  final int initial;
  final String Function(int) show;
  final List<Step> steps;
  const View(this.initial, this.show, this.steps);
}

/// [WEB-FLAVORS] Osprey's TypeScript, Python, ML and default flavors have no classes yet, so they describe their
/// widget as a `View`. This `StatefulWidget` owns the count and calls `setState` with the step of the button tapped.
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

  Widget press(Step step) =>
      ElevatedButton(onPressed: () => setState(() { count = step.next(count); }), child: Text(step.label));

  @override
  Widget build(BuildContext _context) =>
      Column(children: [Text(widget.view.show(count)), for (final step in widget.view.steps) press(step)]);
}

Widget stateful(View view) => Stateful(view);
