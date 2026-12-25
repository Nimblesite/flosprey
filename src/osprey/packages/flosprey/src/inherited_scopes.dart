// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter
// osprey: module=InheritedScopes

import 'painting.dart';
import 'widgets.dart';

/// `ctx` under the inherited widget `scope`, which `dependOnInheritedWidgetOfExactType` then finds from below it, as
/// an `InheritedElement` adds itself to the inherited widgets of its subtree
/// (`packages/flutter/lib/src/widgets/framework.dart`).
BuildContext scopedContext(BuildContext ctx, Widget scope) => switch (scope) {
  InheritedScope(typeName: _, data: _, child: _) =>
    contextWith(ctx, ctx.theme, ctx.textStyle, IconThemeData(color: ctx.iconColor, size: ctx.iconSize), ctx.textDirection, listAppend(ctx.scopes, scope)),
  _ => ctx,
};

/// The context under `ctx` that holds `theme`, `textStyle`, `icons`, `direction` and `scopes` exactly as given: a
/// caller passes `ctx`'s own value for whatever it keeps. Every derived context is made here, so a field added to
/// `BuildContext` is carried, or deliberately replaced, in this one place. `mounted` and `widget` belong to the element
/// itself, so a derived context starts with neither.
BuildContext contextWith(BuildContext ctx, ThemeData theme, TextStyle? textStyle, IconThemeData icons, TextDirection? direction, List<Widget> scopes) =>
    Element(theme, ctx.viewportSize, measure: ctx.measure, textStyle: textStyle, iconColor: icons.color, iconSize: icons.size, textDirection: direction, scopes: scopes);
