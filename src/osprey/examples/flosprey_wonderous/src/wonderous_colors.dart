// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousColors

import 'package:flutter/material.dart';

/// Wonderous brand palette matching gskinner's `lib/styles/colors.dart`.
class AppColors {
  static const int accent1 = 0xFFE4935D;
  static const int accent2 = 0xFFBEABA1;
  static const int accent3 = 0xFFC47642;
  static const int offWhite = 0xFFF8ECE5;
  static const int creamCard = 0xFFFFF7F2;
  static const int caption = 0xFF7D7873;
  static const int body = 0xFF514F4D;
  static const int greyStrong = 0xFF272625;
  static const int greyMedium = 0xFF9D9995;
  static const int black = 0xFF1E1B18;
  static const int panelDark = 0xFF2D2A27;
  static const int borderGold = 0x99E4935D;
  static const int scrimDark = 0xCC1E1B18;
  static const int dotIdle = 0x55F8ECE5;
}

/// Unified Wonderous typography builder.
TextStyle wonderStyle(double size, int color, {int weight = 400, double height = 1.25, double letterSpacing = 0.0}) =>
    TextStyle(fontSize: size, color: color, weight: weight, height: height, letterSpacing: letterSpacing);

/// Bold uppercase eyebrow preset.
TextStyle wonderEyebrowStyle(int color) => wonderStyle(11.0, color, weight: 700, letterSpacing: 1.4);
