// osprey: flavor=dart

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

/// What a `Link` hands its builder, with and without a target, under GC and ARC. It does not prove that following a
/// link goes anywhere: `GoRouter.of` returns a new empty router, so it does not yet (see the plan)
/// ([FLAVOR-DART-FLUTTER-PORT-MATRIX]).

/// The texts laid out under `node`.
_texts(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => '[${run.text}]', null => '' }, (acc, c) => '$acc${_texts(c)}');

/// What `link` hands its builder, which follows the link when it can.
String _shown(Widget link) => _texts(runAppWithSize(link, const Size(400.0, 100.0)).root);

/// The child of a link: it calls the follow callback when it is handed one, and says whether it was.
Widget _child(BuildContext context, FollowLink? follow) {
  final _ = context;
  if (follow == null) {
    return const Text('dead link');
  }
  follow();
  return const Text('callback called');
}

String _links(Uri? uri) =>
    '${_shown(Link(uri: uri, builder: _child))} | ${_shown(Link(uri: uri, target: LinkTarget.self, builder: _child))} | '
    '${_shown(Link(uri: uri, target: LinkTarget.blank, builder: _child))}';

main() {
  withEstimatedText(() {
    print('none: ${_links(null)}');
    final _ = foldList(['https://ospreylang.dev/docs/', '/books/popular'], 0, (count, address) {
      print('$address: ${_links(Uri.parse(address))}');
      return count;
    });
  });
}
