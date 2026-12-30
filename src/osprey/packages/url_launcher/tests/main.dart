// osprey: flavor=dart

import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/link.dart';

/// Following a `Link`, under GC and ARC: a tap on an internal route moves the app's `GoRouter`, which the link finds
/// from its context, and the suite prints where the router then is. An external address is for `launchUrl`, which no
/// platform here implements ([FLAVOR-DART-FLUTTER-PORT-MATRIX]).

/// The texts laid out under `node`.
_texts(RenderNode node) => foldList(node.children, switch (node.text) { Some(value: final run) => '[${run.text}]', null => '' }, (acc, c) => '$acc${_texts(c)}');

/// The child of a link: a box that follows the link when it is tapped, and says whether there is a link to follow.
Widget _child(BuildContext context, FollowLink? follow) {
  final _ = context;
  if (follow == null) {
    return const SizedBox(width: 100.0, height: 40.0, child: Text('dead link'));
  }
  return GestureDetector(onTap: follow, child: const SizedBox(width: 100.0, height: 40.0, child: Text('link')));
}

/// Lays `app` out and taps its link: what the link shows, and whether the tap followed it, missed, or threw.
String _tapped(Widget app) {
  final root = runAppWithSize(app, const Size(400.0, 100.0)).root;
  final shown = _texts(root);
  try {
    return '$shown ${tapRenderTree(root, 200.0, 50.0) ? 'followed' : 'nothing to tap'}';
  } catch (e) {
    return '$shown threw ${_asDart('$e')}';
  }
}

/// What Dart prints for the two errors a link can throw, where Osprey 0.51.2 prints them as these records (osprey#890).
/// Any other text is left as it is, for the golden to show.
String _asDart(String printed) => switch (printed) {
  '{ message: "launchUrl() has not been implemented." }' => 'UnimplementedError: launchUrl() has not been implemented.',
  '{ message: "No GoRouter found in context" }' => 'No GoRouter found in context',
  final other => other,
};

const String _popular = '/books/popular';
const String _newBooks = '/books/new';
const String _authors = '/authors';

/// What the inherited router around a widget says of itself.
class Carried extends StatelessWidget {
  const Carried();

  @override
  Widget build(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<InheritedGoRouter>();
    if (inherited == null) {
      return const Text('no inherited router');
    }
    return Text('carries ${inherited.goRouter.currentLocation()}');
  }
}

GoRouter _router() => GoRouter(initialLocation: _popular, routes: [GoRoute(path: _popular), GoRoute(path: _newBooks), GoRoute(path: _authors)]);

String _where(GoRouter router) => '${router.currentLocation()} canPop=${router.canPop()}';

/// A link to `uri` under `router`, tapped: what happened, and where the router is afterwards.
String _followed(GoRouter router, Uri? uri, LinkTarget target) =>
    '${_tapped(InheritedGoRouter(goRouter: router, child: Link(uri: uri, target: target, builder: _child)))} -> ${_where(router)}';

main() {
  withEstimatedText(() {
    // A tap on a link to a route moves the router that is around the link, whatever the link's target.
    final router = _router();
    print('start: ${_where(router)}');
    print('route: ${_followed(router, Uri.parse(_newBooks), LinkTarget.defaultTarget)}');
    print('self: ${_followed(router, Uri.parse(_authors), LinkTarget.self)}');
    print('blank: ${_followed(router, Uri.parse(_popular), LinkTarget.blank)}');
    // Following replaces the stack, as the framework's route push does for a router: nothing is left to pop.
    router.push(_authors);
    print('pushed: ${_where(router)}');
    print('route after push: ${_followed(router, Uri.parse(_newBooks), LinkTarget.defaultTarget)}');
    // A link with no address has nothing to follow, and the router stays where it is.
    print('none: ${_followed(router, null, LinkTarget.defaultTarget)}');
    // An address with a scheme is external: it never reaches the router.
    print('external: ${_followed(router, Uri.parse('https://ospreylang.dev/docs/'), LinkTarget.blank)}');
    // The link finds the nearest router, through whatever lies between them.
    final outer = _router();
    final inner = _router();
    final nested = InheritedGoRouter(goRouter: outer, child: Center(child: InheritedGoRouter(goRouter: inner,
        child: Padding(padding: const EdgeInsets.all(0.0), child: Link(uri: Uri.parse(_authors), builder: _child)))));
    print('nearest: ${_tapped(nested)} -> inner ${_where(inner)} outer ${_where(outer)}');
    // The inherited router hands its router down to whatever is built under it.
    print('inherited: ${_texts(runAppWithSize(InheritedGoRouter(goRouter: inner, child: const Carried()), const Size(400.0, 100.0)).root)}'
        ' | ${_texts(runAppWithSize(const Carried(), const Size(400.0, 100.0)).root)}');
    // An item a list builds on demand finds the router around the list.
    print('built: ${_texts(runAppWithSize(InheritedGoRouter(goRouter: inner, child: ListView.builder(itemCount: 1, itemBuilder: (context, _index) => Text('router ${GoRouter.of(context).currentLocation()}'))), const Size(400.0, 100.0)).root)}');
    // With no router around it, following a route fails loudly.
    print('no router: ${_tapped(Link(uri: Uri.parse(_newBooks), builder: _child))}');
  });
}
