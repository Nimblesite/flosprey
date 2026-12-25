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
  InheritedScope(typeName: _, data: _, child: _) => Element(ctx.theme, ctx.viewportSize,
      measure: ctx.measure, textStyle: ctx.textStyle, iconColor: ctx.iconColor, iconSize: ctx.iconSize, textDirection: ctx.textDirection, scopes: listAppend(ctx.scopes, scope)),
  _ => ctx,
};
