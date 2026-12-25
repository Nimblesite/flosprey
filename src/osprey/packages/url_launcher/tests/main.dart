// osprey: flavor=dart

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

/// E2E suite for `@osprey/url-launcher`: what a `Link` hands its builder, with and without a target, under GC and ARC
/// ([FLAVOR-DART-FLUTTER-PORT-MATRIX]).

/// The texts laid out under `node`.
_texts(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => '[${run.text}]', null => '' }, (acc, c) => '$acc${_texts(c)}');

/// What `link` hands its builder, which follows the link when it can.
String _shown(Widget link) => _texts(runAppWithSize(link, const Size(400.0, 100.0)).root);

/// The child of a link: it follows the link when it can, and says whether it could.
Widget _child(BuildContext context, FollowLink? follow) {
  final _ = context;
  if (follow == null) {
    return const Text('dead link');
  }
  follow();
  return const Text('followed');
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
