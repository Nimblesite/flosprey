// osprey: flavor=dart

import 'package:flutter/painting.dart';
import 'package:window_size/window_size.dart';

/// E2E suite for `@osprey/window-size` covering `Screen` and all window setter
/// stubs under GC and ARC ([FLAVOR-DART-FLUTTER-PORT-MATRIX]).

main() {
  setWindowTitle('Bookstore');
  setWindowMinSize(const Size(640.0, 480.0));
  setWindowMaxSize(const Size(1920.0, 1080.0));
  setWindowFrame(const Rect.fromLTWH(10.0, 20.0, 1280.0, 800.0));
  final custom = const Screen(
    Rect.fromLTWH(0.0, 24.0, 1440.0, 900.0),
    Rect.fromLTWH(0.0, 24.0, 1440.0, 876.0),
    2.0,
  );
  final screen = getCurrentScreen();
  final summary = switch (screen) {
    Some(value: final s) =>
      'frame=${s.frame.left},${s.frame.top},${s.frame.right},${s.frame.bottom} '
          'visible=${s.visibleFrame.right}x${s.visibleFrame.bottom} '
          'scale=${s.scaleFactor} '
          'custom=${custom.frame.right}x${custom.visibleFrame.bottom}@${custom.scaleFactor}',
    None() => 'none',
  };
  print(summary);
}
