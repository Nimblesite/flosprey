// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=Material

import 'foundation.dart';
import 'gestures.dart';
import 'painting.dart';
import 'widgets.dart';
import 'rendering.dart';
import 'theme_text.dart';
import 'text_engine.dart';

/// Barrel exports matching `packages/flutter/lib/material.dart`.
export 'foundation.dart';
export 'gestures.dart';
export 'painting.dart';
export 'widgets.dart';
export 'rendering.dart';
export 'text_engine.dart';

/// Material application lifecycle and mounted session ([FLAVOR-DART-FLUTTER-MATERIAL]).

/// Live mounted Flutter application frame.
class MountedApp {
  final Widget app;
  final Size viewportSize;
  final RenderNode root;
  final int frameCount;
  const MountedApp({
    required this.app,
    required this.viewportSize,
    required this.root,
    this.frameCount = 1,
  });
}

/// The surface `runApp` draws on, as Flutter's `WidgetsBinding` owns the
/// view. The host sets its size and the pointer of the event it is handling,
/// runs the app's `main`, and reads back the frame `runApp` painted. Only
/// plain data crosses to the host: the widget tree and its callbacks stay here.
class RootBinding extends ChangeNotifier {
  Size surface = const Size(800.0, 600.0);
  bool pointerDown = false;
  Offset pointer = const Offset(0.0, 0.0);
  List<DrawOp> frame = [];
  // [FLUTTER-HOST-VSYNC] A monotonic frame timestamp and displacement from
  // pointer down. A release with displacement is a drag, never also a tap.
  int stamp = 0;
  Offset displacement = const Offset(0.0, 0.0);
  bool tracking = false;
  bool scheduled = false;
  String enteredText = '';
  String pressedKey = '';
  bool editingText = false;

  void setMotion(int ms, double dx, double dy, bool moving) {
    stamp = ms;
    displacement = Offset(dx, dy);
    tracking = moving;
    scheduled = false;
  }

  int frameTimeMs() => stamp;
  Offset dragOffset() => displacement;
  Offset dragOrigin() => pointer;
  bool isDragging() => tracking;
  void scheduleFrame() { scheduled = true; }
  bool hasScheduledFrame() => scheduled;

  /// Host keyboard input is scoped to this frame, independent of pointer motion.
  void setKeyboard(String text, String key) {
    enteredText = text;
    pressedKey = key;
  }

  String keyboardText() => enteredText;
  String keyboardKey() => pressedKey;

  /// The active editor asks the native host to give its surface keyboard focus.
  void setTextFocus(bool focused) { editingText = focused; }
  bool hasTextFocus() => editingText;

  /// Sets the host viewport surface `size` used by subsequent `drawFrame` calls.
  void setSurface(Size size) {
    surface = size;
  }

  /// Sets the pointer state (`down`, `x`, `y`) delivered on the next frame.
  void setPointer(bool down, double x, double y) {
    pointerDown = down;
    pointer = Offset(x, y);
  }

  /// Returns the painted `DrawOp` list from the last `drawFrame` call.
  List<DrawOp> frameOps() => frame;

  /// Lay `app` out on the surface, deliver the pointer, and paint the frame
  /// the state is left in. A laid-out tree goes straight to the step that
  /// uses it, so the callbacks it carries stay tracked.
  void drawFrame(Widget app) {
    if (pointerDown) {
      final _ = tapRenderTree(layoutRootMeasured(app, surface, measureText), pointer.dx, pointer.dy);
    }
    // Layout may schedule the next frame. Finish it before updating this binding.
    final painted = paintRenderTree(layoutRootMeasured(app, surface, measureText));
    frame = painted;
  }
}

/// Inflate `app` and attach it to the screen (verbatim Flutter `runApp(Widget app)`).
void runApp(Widget app) {
  drawFrame(app);
}

/// Mount `app` into a viewport of `viewportSize`.
MountedApp runAppWithSize(Widget app, Size viewportSize) {
  return MountedApp(app: app, viewportSize: viewportSize, root: layoutRoot(app, viewportSize), frameCount: 1);
}

/// The render tree of `app` filling a viewport of `viewportSize`, its text estimated.
RenderNode layoutRoot(Widget app, Size viewportSize) {
  return layoutWidget(app, Element(fallbackTheme(), viewportSize), BoxConstraints.tight(viewportSize));
}

/// The render tree of `app` filling a viewport of `viewportSize`, its text measured by the host's
/// text engine `measure` ([FLUTTER-RENDERER-TEXT]).
RenderNode layoutRootMeasured(Widget app, Size viewportSize, TextMeasurer measure) {
  return layoutWidget(app, Element(fallbackTheme(), viewportSize, measure: measure), BoxConstraints.tight(viewportSize));
}

/// Rebuild a mounted `MountedApp` frame.
MountedApp rebuildApp(MountedApp mounted) {
  return MountedApp(
    app: mounted.app,
    viewportSize: mounted.viewportSize,
    root: layoutRoot(mounted.app, mounted.viewportSize),
    frameCount: satAdd(mounted.frameCount, 1),
  );
}
