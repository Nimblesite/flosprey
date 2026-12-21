// osprey: namespace=samples
// osprey: module=TallyTest
import 'package:flutter/material.dart';

/// [WEB-FLAVORS] `found` plus the centre of each `Text` reading `label` under `node`, whose parent sits at (`x`, `y`).
List<Offset> centres(RenderNode node, double x, double y, String label, List<Offset> found) {
  final left = x + node.offset.dx;
  final top = y + node.offset.dy;
  final here = switch (node.widget) {
    Text(data: final data) => data == label,
    _ => false,
  };
  final mine = here ? listPrepend(found, Offset(left + node.size.width / 2.0, top + node.size.height / 2.0)) : found;
  return foldList(node.children, mine, (acc, child) => centres(child, left, top, label, acc));
}

List<Offset> find(MountedApp app, String label) => centres(app.root, 0.0, 0.0, label, []);
bool shows(MountedApp app, String label) => listLength(find(app, label)) > 0;

/// Taps `label` where it is painted and lays out the next frame, as `tester.tap` then `tester.pump` do.
MountedApp tap(MountedApp app, String label) {
  final _ = switch (listGet(find(app, label), 0)) {
    Success(value: final at) => tapRenderTree(app.root, at.dx, at.dy),
    Error(message: _) => false,
  };
  return rebuildApp(app);
}

/// [WEB-FLAVORS] Mounts a flavor's tally, taps it as a user would and checks the count it paints after each tap.
/// Answers the number of failed checks.
int checkTally(String flavor, Widget tally) {
  final start = runAppWithSize(MaterialApp(home: Scaffold(body: Center(child: tally))), Size(393.0, 852.0));
  final one = tap(start, '+1');
  final three = tap(tap(one, '+1'), '+1');
  final reset = tap(three, 'Reset');
  final checks = [
    shows(start, '0 taps'), shows(one, '1 tap'), !shows(one, '0 taps'), shows(three, '3 taps'),
    !shows(three, '1 tap'), shows(reset, '0 taps'), !shows(reset, '3 taps'),
  ];
  final failed = listLength(filterList(checks, (ok) => !ok));
  print(failed == 0 ? 'PASS: $flavor tally shows 0, 1 and 3 taps, then resets' : 'FAIL: $flavor tally: $failed of 7 checks');
  return failed;
}
