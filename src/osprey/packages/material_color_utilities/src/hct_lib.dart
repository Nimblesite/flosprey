// Copyright 2021 Google LLC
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
// Modified by Nimblesite for Osprey: each change is marked with its osprey issue and listed in
// NOTICE.md. Upstream: material_color_utilities 0.13.0, lib/hct/hct.dart.
// osprey: namespace=material_color_utilities
// osprey: module=HctLib

import 'color_utils_lib.dart';
import 'math_utils_lib.dart'; // osprey#710: for roundToInt
import 'cam16_lib.dart';
import 'hct_solver_lib.dart';
import 'viewing_conditions_lib.dart';

/// HCT, hue, chroma, and tone. A color system that provides a perceptually
/// accurate color measurement system that can also accurately render what
/// colors will appear as in different lighting environments.
class Hct {
  // osprey#704: upstream's four fields are `late`, set by the private constructor's body and by
  // the `hue`, `chroma` and `tone` setters. Here they are final and set once, by [Hct._].
  final double _hue;
  final double _chroma;
  final double _tone;
  final int _argb;

  /// 0 <= [hue] < 360; invalid values are corrected.
  /// 0 <= [chroma] <= ?; Informally, colorfulness. The color returned may be
  ///    lower than the requested chroma. Chroma has a different maximum for any
  ///    given hue and tone.
  /// 0 <= [tone] <= 100; informally, lightness. Invalid values are corrected.
  static Hct from(double hue, double chroma, double tone) {
    final argb = HctSolver.solveToInt(hue, chroma, tone);
    return Hct._(argb);
  }

  @override
  bool operator ==(Object other) {
    if (other is! Hct) {
      return false;
    }
    return other._argb == _argb;
  }

  @override
  int get hashCode => _argb.hashCode;

  @override
  String toString() {
    return 'H${roundToInt(hue).toString()} C${roundToInt(chroma)} T${roundToInt(tone).toString()}'; // osprey#710
  }

  /// HCT representation of [argb].
  static Hct fromInt(int argb) {
    return Hct._(argb);
  }

  int toInt() {
    return _argb;
  }

  /// A number, in degrees, representing ex. red, orange, yellow, etc.
  /// Ranges from 0 <= [hue] < 360
  double get hue {
    return _hue;
  }

  // osprey#704: upstream's `set hue` re-solves the color in place; fields are final here.

  double get chroma {
    return _chroma;
  }

  // osprey#704: upstream's `set chroma` re-solves the color in place; fields are final here.

  /// Lightness. Ranges from 0 to 100.
  double get tone {
    return _tone;
  }

  // osprey#704: upstream's `set tone` re-solves the color in place; fields are final here.

  // osprey#704: upstream's `Hct._(int argb)` assigns the late fields in its body.
  factory Hct._(int argb) {
    final cam16 = Cam16.fromInt(argb);
    return Hct._fields(cam16.hue, cam16.chroma, ColorUtils.lstarFromArgb(argb), argb);
  }

  Hct._fields(this._hue, this._chroma, this._tone, this._argb);

  /// Translate a color into different [ViewingConditions].
  ///
  /// Colors change appearance. They look different with lights on versus off,
  /// the same color, as in hex code, on white looks different when on black.
  /// This is called color relativity, most famously explicated by Josef Albers
  /// in Interaction of Color.
  ///
  /// In color science, color appearance models can account for this and
  /// calculate the appearance of a color in different settings. HCT is based on
  /// CAM16, a color appearance model, and uses it to make these calculations.
  ///
  /// See [ViewingConditions.make] for parameters affecting color appearance.
  Hct inViewingConditions(ViewingConditions vc) {
    // 1. Use CAM16 to find XYZ coordinates of color in specified VC.
    final cam16 = Cam16.fromInt(toInt());
    final viewedInVc = cam16.xyzInViewingConditions(vc);

    // 2. Create CAM16 of those XYZ coordinates in default VC.
    final recastInVc = Cam16.fromXyzInViewingConditions(
      viewedInVc[0],
      viewedInVc[1],
      viewedInVc[2],
      ViewingConditions.make(),
    );

    // 3. Create HCT from:
    // - CAM16 using default VC with XYZ coordinates in specified VC.
    // - L* converted from Y in XYZ coordinates in specified VC.
    final recastHct = Hct.from(
      recastInVc.hue,
      recastInVc.chroma,
      ColorUtils.lstarFromY(viewedInVc[1]),
    );
    return recastHct;
  }
}
