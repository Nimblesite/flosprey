// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=url_launcher
// osprey: module=Link
// Ported from package:url_launcher (6.3.3) lib/link.dart & lib/src/link.dart.

/// Declarative hyperlink widget ported from `package:url_launcher`.

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Callback that opens the link's target URI when invoked.
typedef FollowLink = void Function();

/// Builder signature receiving the build context and an optional follow callback.
typedef LinkWidgetBuilder = Widget Function(BuildContext context, FollowLink? followLink);

/// Target window or browser context where a `Link` opens its URI.
enum LinkTarget {
  defaultTarget,
  self,
  blank,
}

/// Widget that wraps a child built with a callback to navigate to `uri`.
class Link extends StatelessWidget {
  final Uri? uri;
  final LinkTarget target;
  final LinkWidgetBuilder builder;

  const Link({
    super.key,
    required this.uri,
    this.target = LinkTarget.defaultTarget,
    required this.builder,
  });

  /// Builds the wrapped widget with a navigation callback when `uri` is present.
  @override
  Widget build(BuildContext context) {
    final targetUri = uri;
    if (targetUri == null) {
      return builder(context, null);
    }
    return builder(context, _following(context, targetUri));
  }
}

/// The callback that follows a link to `target`.
FollowLink? _following(BuildContext context, Uri target) => () => _followLink(context, target);

/// Follows a link to `target`, as `DefaultLinkDelegate._followLink` does in `package:url_launcher` `lib/src/link.dart`.
/// A uri that doesn't have a scheme is an internal route name, and goes to the app's router. Any other is external
/// and is for `launchUrl`, which no platform here implements, so it throws what `UrlLauncherPlatform.launchUrl`
/// throws where it is not implemented.
void _followLink(BuildContext context, Uri target) {
  if (target.hasScheme) {
    throw UnimplementedError('launchUrl() has not been implemented.');
  }
  GoRouter.of(context).go(target.toString());
}
