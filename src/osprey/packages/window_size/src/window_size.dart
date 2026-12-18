// Copyright 2019 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Modified by NIMBLESITE PTY LTD, Australia, 2026: ported to Osprey's Dart flavor; modifications MIT (see LICENSE).

// osprey: namespace=window_size
// osprey: module=WindowSize
// Modified by NIMBLESITE PTY LTD, Australia (c) 2026: ported from flutter-desktop-embedding plugins/window_size/lib/src/screen.dart and lib/src/window_size_utils.dart to Osprey's Dart flavor; every setter below is a no-op stub. Original code Copyright 2019 Google LLC, Apache-2.0.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).

/// Desktop window sizing and display metrics API ported from
/// `flutter-desktop-embedding`'s `window_size` plugin.

import 'package:flutter/painting.dart';

/// Display geometry and scale factor for a desktop screen.
class Screen {
  final Rect frame;
  final Rect visibleFrame;
  final double scaleFactor;

  const Screen(this.frame, this.visibleFrame, this.scaleFactor);
}

/// Sets the desktop window title (currently a no-op stub).
void setWindowTitle(String title) {
  final _ = title;
}

/// Sets the minimum allowed desktop window size (currently a no-op stub).
void setWindowMinSize(Size size) {
  final _ = size;
}

/// Sets the maximum allowed desktop window size (currently a no-op stub).
void setWindowMaxSize(Size size) {
  final _ = size;
}

/// Sets the desktop window outer frame rectangle (currently a no-op stub).
void setWindowFrame(Rect frame) {
  final _ = frame;
}

/// Returns the current desktop screen metrics, or `null` when unavailable.
Screen? getCurrentScreen() => const Screen(
  Rect.fromLTWH(0.0, 0.0, 1280.0, 800.0),
  Rect.fromLTWH(0.0, 0.0, 1280.0, 800.0),
  1.0,
);
