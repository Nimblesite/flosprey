// osprey: namespace=samples
// osprey: module=DartTally
import 'package:flutter/material.dart';

class Tally extends StatefulWidget {
  const Tally({super.key});

  @override
  State<Tally> createState() => TallyState();
}

class TallyState extends State<Tally> {
  int count = 0;

  @override
  Widget build(BuildContext _context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12.0,
    children: [
      Text(count == 1 ? '1 tap' : '$count taps'),
      ElevatedButton(
        onPressed: () => setState(() { count = count + 1; }),
        child: const Text('+1'),
      ),
      ElevatedButton(
        onPressed: () => setState(() { count = 0; }),
        child: const Text('Reset'),
      ),
    ],
  );
}

Widget tally() => const Tally();
