// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=Gestures

import 'foundation.dart';
import 'painting.dart';
import 'widgets.dart';
import 'rendering.dart';

/// Flutter gesture recognition types, ported from
/// `packages/flutter/lib/gestures.dart`.

/// Configuration of offset passed to `DragStartDetails`, ported from
/// `packages/flutter/lib/src/gestures/recognizer.dart`.
enum DragStartBehavior {
  down,
  start,
}

/// Whether `widget` takes a tap; with `fire`, also call its tap callback. The
/// callback is called here, where the widget is matched, so its effects stay
/// tracked ([FLAVOR-DART-FLUTTER-RENDERING]).
bool tapWidget(Widget widget, bool fire) {
  return switch (widget) {
    ElevatedButton(onPressed: final f, child: _) => _tap(f, fire),
    TextButton(onPressed: final f, child: _) => _tap(f, fire),
    CupertinoButton(child: _, onPressed: final f) => _tap(f, fire),
    FilledButton(onPressed: final f, child: _, tonal: _) => _tap(f, fire),
    OutlinedButton(onPressed: final f, child: _) => _tap(f, fire),
    IconButton(icon: _, onPressed: final f, tooltip: _, iconSize: _) => _tap(f, fire),
    FloatingActionButton(onPressed: final f, tooltip: _, child: _) => _tap(f, fire),
    ListTile(leading: _, title: _, subtitle: _, trailing: _, selected: _, enabled: final en, dense: _, onTap: final f) =>
      en ? _tap(f, fire) : false,
    GestureDetector(onTap: final f, child: _) => _tap(f, fire),
    InkWell(onTap: final f, borderRadius: _, child: _) => _tap(f, fire),
    // It is hit itself, and has nothing to do: that is how it keeps the pointer from what lies behind.
    AbsorbPointer(absorbing: final absorbing, child: _) => absorbing,
    _ => false,
  };
}

bool _tap(VoidCallback? callback, bool fire) {
  return switch (callback) {
    Some(value: final onTap) => fire ? _fired(onTap) : true,
    null => false,
  };
}

bool _fired(VoidCallback onTap) {
  onTap();
  return true;
}

bool _firedIndex(void Function(int) onTap, int index) {
  onTap(index);
  return true;
}

int _navIndex(double relX, double width, int count) {
  final raw = (relX * toFloat(count) / width).floor();
  final last = satSub(count, 1);
  return raw < 0 ? 0 : (raw > last ? last : raw);
}

bool _tapBottomNav(List<BottomNavigationBarItem> items, void Function(int)? cb, double relX, double width, bool fire) {
  final count = listLength(items);
  if (count <= 0 || width <= 0.0) {
    return false;
  }
  return switch (cb) {
    Some(value: final onTap) => fire ? _firedIndex(onTap, _navIndex(relX, width, count)) : true,
    null => false,
  };
}

bool _tapWidgetAt(Widget widget, double relX, double width, bool fire) {
  return switch (widget) {
    BottomNavigationBar(items: final items, currentIndex: _, onTap: final f, type: _, backgroundColor: _, selectedItemColor: _, unselectedItemColor: _) =>
      _tapBottomNav(items, f, relX, width, fire),
    _ => tapWidget(widget, fire),
  };
}

/// A walk of the laid-out tree in paint order: `next` numbers the node about
/// to be visited, `hit` is the top-most node so far that takes the tap.
class _HitScan {
  final int next;
  final int hit;
  const _HitScan(this.next, this.hit);
}

const int _noHit = -1;

/// Tap the top-most widget under `(px, py)` in the laid-out tree. `false`
/// when the pointer lands on nothing that takes a tap.
bool tapRenderTree(RenderNode root, double px, double py) {
  final point = Offset(dx: px, dy: py);
  final target = _scanNode(root, 0.0, 0.0, point, const _HitScan(0, _noHit)).hit;
  final _ = _fireNode(root, 0.0, 0.0, point, target, 0);
  return target != _noHit;
}

_HitScan _scanNode(RenderNode node, double originX, double originY, Offset p, _HitScan scan) {
  final x = originX + node.offset.dx;
  final y = originY + node.offset.dy;
  final inside = p.dx >= x && p.dx <= x + node.size.width && p.dy >= y && p.dy <= y + node.size.height;
  final hit = inside && _tapWidgetAt(node.widget, p.dx - x, node.size.width, false) ? scan.next : scan.hit;
  final within = childPointer(node, x, y, p);
  return foldList(node.children, _HitScan(satAdd(scan.next, 1), hit), (acc, child) => _scanNode(child, x, y, within, acc));
}

/// Visit the tree in the order `_scanNode` numbered it and tap node `target`.
/// Answers the number of the node after this subtree.
int _fireNode(RenderNode node, double originX, double originY, Offset p, int target, int index) {
  final x = originX + node.offset.dx;
  final y = originY + node.offset.dy;
  final _ = index == target ? _tapWidgetAt(node.widget, p.dx - x, node.size.width, true) : false;
  final within = childPointer(node, x, y, p);
  return foldList(node.children, satAdd(index, 1), (next, child) => _fireNode(child, x, y, within, target, next));
}
