// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=ThemeText

import 'painting.dart';
import 'widgets.dart';

/// `style` in `onSurface` unless it names a colour of its own. The port's `TextTheme` styles name none by default.
TextStyle _onSurfaceStyle(TextStyle style, int onSurface) => style.color == null ? style.copyWith(color: onSurface) : style;

/// `theme` with its text in `colorScheme.onSurface`, as `ThemeData` colours `Typography.material2021`'s styles
/// (`packages/flutter/lib/src/material/theme_data.dart`). A style that names its own colour keeps it.
ThemeData onSurfaceText(ThemeData theme) {
  final ink = theme.colorScheme.onSurface;
  final text = theme.textTheme;
  return ThemeData(
    colorScheme: theme.colorScheme,
    colorSchemeSeed: theme.colorSchemeSeed,
    textTheme: TextTheme(
      headlineMedium: _onSurfaceStyle(text.headlineMedium, ink),
      titleLarge: _onSurfaceStyle(text.titleLarge, ink),
      titleMedium: _onSurfaceStyle(text.titleMedium, ink),
      bodyLarge: _onSurfaceStyle(text.bodyLarge, ink),
      bodyMedium: _onSurfaceStyle(text.bodyMedium, ink),
      bodySmall: _onSurfaceStyle(text.bodySmall, ink),
      labelLarge: _onSurfaceStyle(text.labelLarge, ink),
    ),
    useMaterial3: theme.useMaterial3,
    defaultFontSize: theme.defaultFontSize,
  );
}

/// The light theme a tree with no `MaterialApp` or `Theme` around it reads, as `Theme.of` falls back to
/// `ThemeData.fallback()` (`packages/flutter/lib/src/material/theme.dart`).
ThemeData fallbackTheme() => onSurfaceText(ThemeData.light());
