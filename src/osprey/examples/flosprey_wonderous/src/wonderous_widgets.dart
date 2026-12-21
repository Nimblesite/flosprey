// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousWidgets

import 'package:flutter/material.dart';

/// Reusable bordered rounded container shared across all Wonderous panels and pills.
Widget framedBox({
  required int bg,
  required int border,
  required double radius,
  required Widget child,
  double padH = 12.0,
  double padV = 10.0,
  double borderWidth = 1.0,
  double? width,
  double? height,
  Alignment? alignment,
}) => Container(
  width: width, height: height, alignment: alignment,
  padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius), border: Border.all(color: border, width: borderWidth)),
  child: child,
);
