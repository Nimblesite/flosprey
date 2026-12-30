// osprey: flavor=dart

import 'package:flutter/widgets.dart';
import 'package:go_router/path_utils.dart';
import 'package:go_router/go_router.dart';

/// E2E test suite for `@osprey/go-router` covering upstream `path_utils` and
/// the full Bookstore route hierarchy (`/sign-in`, `/books/popular`,
/// `/books/popular/book/:bookId`, `/books/new`, `/books/all`, `/authors`,
/// `/authors/author/:authorId`, `/settings`).

const String _popularPath = '/books/popular';
const String _bookDetailSegment = 'book/:bookId';

GoRouter _bookstoreRouter() {
  return GoRouter(
    initialLocation: _popularPath,
    routes: [
      ShellRoute(
        routes: [
          ShellRoute(
            routes: [
              GoRoute(
                path: _popularPath,
                routes: [GoRoute(path: _bookDetailSegment)],
              ),
              GoRoute(
                path: '/books/new',
                routes: [GoRoute(path: _bookDetailSegment)],
              ),
              GoRoute(
                path: '/books/all',
                routes: [GoRoute(path: _bookDetailSegment)],
              ),
            ],
          ),
          GoRoute(
            path: '/authors',
            routes: [GoRoute(path: 'author/:authorId')],
          ),
          GoRoute(path: '/settings'),
        ],
      ),
      GoRoute(path: '/sign-in'),
    ],
  );
}

_paramOr(params, key) {
  return switch (mapGet(params, key)) {
    Success(value: final v) => v,
    Error(message: _) => '<missing>',
  };
}

/// Where `router` is after a pop, or the error that says it could not pop.
String _popped(GoRouter router) {
  try {
    router.pop();
    return router.currentLocation();
  } on GoError catch (e) {
    return e.toString();
  }
}

/// Where the router found from `context` is, or the error that says there is none. An `on FlutterError` would not
/// catch it, and Osprey 0.51.2 prints the error as this record, where Dart prints its message (osprey#890).
String _found(BuildContext context) {
  try {
    return GoRouter.of(context).currentLocation();
  } catch (e) {
    return switch ('$e') { '{ message: "No GoRouter found in context" }' => 'No GoRouter found in context', final printed => printed };
  }
}

String _resolved(GoRouter router, String location, String parameter) => switch (router.stateFor(location)) {
  Success(value: final s) => '${s.fullPath ?? "<none>"}:${_paramOr(s.pathParameters, parameter)}',
  Error(message: final e) => 'ERR:$e',
};

main() {
  final joined = concatenatePaths(_popularPath, _bookDetailSegment);
  final filled = patternToPath('/books/popular/book/:bookId', {'bookId': '42'});
  print('joined=$joined filled=$filled');
  // A router holds where the app is: it starts at its initial location, with nothing to pop.
  final router = _bookstoreRouter();
  print('start: ${router.currentLocation()} canPop=${router.canPop()} pop=${_popped(router)}');
  router.go('/sign-in');
  print('go: ${router.currentLocation()} canPop=${router.canPop()}');
  router.go(_popularPath);
  router.push('/books/popular/book/1');
  router.push('/authors/author/7');
  print('pushed: cur=${router.currentLocation()} canPop=${router.canPop()}');
  final missing = switch (router.resolve('/does-not-exist')) {
    Success(value: _) => 'UNEXPECTED',
    Error(message: _) => '404',
  };
  print('book=${_resolved(router, '/books/popular/book/1', 'bookId')} author=${_resolved(router, '/authors/author/7', 'authorId')} missing=$missing');
  // Each pop goes back one location, and the last one left cannot be popped.
  print('pop: ${_popped(router)} canPop=${router.canPop()}');
  print('pop: ${_popped(router)} canPop=${router.canPop()}');
  print('pop: ${_popped(router)} at ${router.currentLocation()}');
  // A go replaces the whole stack, and a push from the start keeps the initial location under it.
  router.push('/settings');
  router.go('/books/new');
  print('go after push: ${router.currentLocation()} canPop=${router.canPop()}');
  final other = _bookstoreRouter();
  other.push('/settings');
  print('push from start: ${other.currentLocation()} canPop=${other.canPop()} pop=${_popped(other)} still=${router.currentLocation()}');
  // A router keeps what it was configured with: upstream's defaults unless told otherwise.
  final strict = GoRouter(routes: const [], redirectLimit: 2, debugLogDiagnostics: true);
  print('config: start=${other.initialLocation} redirectLimit=${other.redirectLimit}/${strict.redirectLimit} debug=${other.debugLogDiagnostics}/${strict.debugLogDiagnostics} '
      'redirect=${other.redirect == null} refresh=${other.refreshListenable == null} key=${other.navigatorKey == null} default start=${strict.initialLocation}');
  // A context with no router around it has none to give.
  print('of: ${_found(stateDefaultContext())} maybeOf=${GoRouter.maybeOf(stateDefaultContext()) == null}');
}
