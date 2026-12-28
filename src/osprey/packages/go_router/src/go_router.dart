// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=go_router
// osprey: module=GoRouter

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'path_utils.dart';

/// Declarative routing ported from `go_router-16.3.0/lib/src/{route,state,router}.dart`
/// (BSD-3-Clause), with explicit `Result` handling and zero panics ([FAILURE-EXPLICIT]).

/// Route state passed to `GoRoute.builder`, `ShellRoute.builder`, and `GoRouter.redirect`,
/// ported from `go_router-16.3.0/lib/src/state.dart`.
class GoRouterState {
  final Uri uri;
  final String matchedLocation;
  final String? name;
  final String? path;
  final String? fullPath;
  final Map<String, String> pathParameters;
  final Key pageKey;
  const GoRouterState({
    required this.uri,
    required this.matchedLocation,
    this.name,
    this.path,
    this.fullPath,
    this.pathParameters = const {},
    required this.pageKey,
  });
}

/// Callback signature for route redirects, ported from
/// `go_router-16.3.0/lib/src/configuration.dart` (`GoRouterRedirect`).
typedef GoRouterRedirect = String? Function(BuildContext context, GoRouterState state);

/// Callback signature for `GoRoute.builder`, ported from
/// `go_router-16.3.0/lib/src/configuration.dart` (`GoRouterWidgetBuilder`).
typedef GoRouterWidgetBuilder = Widget Function(BuildContext context, GoRouterState state);

/// Callback signature for `ShellRoute.builder`, ported from
/// `go_router-16.3.0/lib/src/route.dart` (`ShellRouteBuilder`).
typedef ShellRouteBuilder = Widget Function(BuildContext context, GoRouterState state, Widget child);

/// Page descriptor with custom transition, ported from
/// `go_router-16.3.0/lib/src/pages/custom_transition_page.dart`.
class CustomTransitionPage {
  final Key? key;
  final Widget child;
  final Duration transitionDuration;
  final Duration reverseTransitionDuration;
  final bool maintainState;
  final bool fullscreenDialog;
  final bool opaque;
  final bool barrierDismissible;
  final Color? barrierColor;
  final String? barrierLabel;
  const CustomTransitionPage({
    this.key,
    required this.child,
    this.transitionDuration = const Duration(milliseconds: 300),
    this.reverseTransitionDuration = const Duration(milliseconds: 300),
    this.maintainState = true,
    this.fullscreenDialog = false,
    this.opaque = true,
    this.barrierDismissible = false,
    this.barrierColor,
    this.barrierLabel,
  });
}

/// Base class for declarative routes (`GoRoute`, `ShellRoute`), ported from
/// `go_router-16.3.0/lib/src/route.dart`.
sealed class RouteBase {}

/// A route matched by URL `path` with optional nested `routes`, ported from
/// `go_router-16.3.0/lib/src/route.dart` (`GoRoute`).
class GoRoute extends RouteBase {
  final String path;
  final String? name;
  final Key? parentNavigatorKey;
  final GoRouterWidgetBuilder? builder;
  final CustomTransitionPage Function(BuildContext, GoRouterState)? pageBuilder;
  final GoRouterRedirect? redirect;
  final bool caseSensitive;
  final List<RouteBase> routes;
  const GoRoute({
    required this.path,
    this.name,
    this.parentNavigatorKey,
    this.builder,
    this.pageBuilder,
    this.redirect,
    this.caseSensitive = true,
    this.routes = const [],
  });
}

/// A route that displays a UI shell around matching child `routes`, ported from
/// `go_router-16.3.0/lib/src/route.dart` (`ShellRoute`).
class ShellRoute extends RouteBase {
  final Key? navigatorKey;
  final Key? parentNavigatorKey;
  final ShellRouteBuilder? builder;
  final CustomTransitionPage Function(BuildContext, GoRouterState, Widget)? pageBuilder;
  final GoRouterRedirect? redirect;
  final List<RouteBase> routes;
  const ShellRoute({
    this.navigatorKey,
    this.parentNavigatorKey,
    this.builder,
    this.pageBuilder,
    this.redirect,
    this.routes = const [],
  });
}

/// Resolved route entry: matched `GoRoute` pattern, full path, and extracted parameters.
class ResolvedRoute {
  final String fullPath;
  final String matchedLocation;
  final Map<String, String> pathParameters;
  final String? name;
  const ResolvedRoute({
    required this.fullPath,
    required this.matchedLocation,
    required this.pathParameters,
    this.name,
  });
}

/// Thrown when [GoRouter] is used incorrectly, ported from `go_router-16.3.0/lib/src/misc/errors.dart`.
class GoError extends Error {
  /// Constructs a [GoError]
  GoError(this.message);

  /// The error message.
  final String message;

  /// Formats the message with the `GoError` prefix.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// print(GoError('There is nothing to pop').toString());
  /// ```
  /// ```output
  /// GoError: There is nothing to pop
  /// ```
  @override
  String toString() => 'GoError: $message';
}

/// GoRouter implementation of InheritedWidget, ported from `go_router-16.3.0/lib/src/misc/inherited_router.dart`.
///
/// Used for to find the current GoRouter in the widget tree. This is useful
/// when routing from anywhere in your app.
class InheritedGoRouter extends InheritedWidget {
  /// Default constructor for the inherited go router.
  const InheritedGoRouter({required super.child, required this.goRouter, super.key});

  /// The [GoRouter] that is made available to the widget tree.
  final GoRouter goRouter;
}

/// The route configuration and the navigation stack of an app, ported from
/// `go_router-16.3.0/lib/src/router.dart`. It holds where the app is: `go`, `push` and `pop` move it.
class GoRouter {
  /// Location shown before the first navigation. Defaults to `/`.
  final String initialLocation;

  /// Route tree searched by `resolve` and `stateFor`.
  final List<RouteBase> routes;

  /// Optional redirect callback. This port stores it but does not invoke it yet.
  final GoRouterRedirect? redirect;

  /// Configured maximum number of redirects. Defaults to five.
  final int redirectLimit;

  /// Optional refresh source. This port does not subscribe to it yet.
  final Object? refreshListenable;

  /// Optional key supplied for the navigator.
  final Key? navigatorKey;

  /// Requested diagnostic logging setting. This port stores the flag only.
  final bool debugLogDiagnostics;

  /// The locations on the navigation stack, the current one last. Empty until the router is first moved, when it is
  /// at `initialLocation`.
  List<String> _history;

  GoRouter({
    this.initialLocation = '/',
    required this.routes,
    this.redirect,
    this.redirectLimit = 5,
    this.refreshListenable,
    this.navigatorKey,
    this.debugLogDiagnostics = false,
  }) : _history = [];

  /// Finds the router above `context`. Throws `FlutterError` if none exists.
  /// Use `maybeOf` when a router is optional.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// try {
  ///   GoRouter.of(stateDefaultContext());
  /// } catch (_) {
  ///   print('No router in this context');
  /// }
  /// ```
  /// ```output
  /// No router in this context
  /// ```
  static GoRouter of(BuildContext context) {
    final router = maybeOf(context);
    if (router == null) {
      throw FlutterError('No GoRouter found in context');
    }
    return router;
  }

  /// Returns the inherited router, or `null` outside a router subtree.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// print(GoRouter.maybeOf(stateDefaultContext()) == null);
  /// ```
  /// ```output
  /// true
  /// ```
  static GoRouter? maybeOf(BuildContext context) {
    final inherited = context.dependOnInheritedWidgetOfExactType<InheritedGoRouter>();
    if (inherited != null) {
      return inherited.goRouter;
    }
    return null;
  }

  /// The navigation stack: `initialLocation` alone until the router is first moved.
  List<String> _stack() => length(_history) == 0 ? [initialLocation] : _history;

  /// Returns the top location, starting at `initialLocation`.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(initialLocation: '/books', routes: const []);
  /// print(router.currentLocation());
  /// ```
  /// ```output
  /// /books
  /// ```
  String currentLocation() => _stack().last;

  /// Replaces the entire stack with the normalized location.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(routes: const []);
  /// router.push('/books');
  /// router.go('/sign-in');
  /// print(router.currentLocation());
  /// print(router.canPop());
  /// ```
  /// ```output
  /// /sign-in
  /// false
  /// ```
  void go(String location) {
    _history = [_canonicalOrRoot(location)];
  }

  /// Adds a location above the current one so `pop` can return to it.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(routes: const []);
  /// router.push('/books');
  /// print(router.currentLocation());
  /// print(router.canPop());
  /// ```
  /// ```output
  /// /books
  /// true
  /// ```
  void push(String location) {
    _history = listAppend(_stack(), _canonicalOrRoot(location));
  }

  /// Whether another location remains below the current one.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(routes: const []);
  /// print(router.canPop());
  /// router.push('/books');
  /// print(router.canPop());
  /// ```
  /// ```output
  /// false
  /// true
  /// ```
  bool canPop() => length(_history) > 1;

  /// Returns to the previous location. Throws `GoError` if only one remains.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(routes: const []);
  /// router.push('/books');
  /// router.pop();
  /// print(router.currentLocation());
  /// ```
  /// ```output
  /// /
  /// ```
  void pop() {
    if (!canPop()) {
      throw GoError('There is nothing to pop');
    }
    _history = _dropLast(_history, satSub(length(_history), 1), 0, []);
  }

  /// Matches a location against the route tree without navigating.
  /// The result contains the matched pattern or an error for an empty or unknown location.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(routes: [GoRoute(path: '/books/:id')]);
  /// final pattern = switch (router.resolve('/books/42')) {
  ///   Success(value: final route) => route.fullPath,
  ///   Error(message: final message) => message,
  /// };
  /// print(pattern);
  /// ```
  /// ```output
  /// /books/:id
  /// ```
  Result<ResolvedRoute, String> resolve(String location) {
    return switch (canonicalUri(location)) {
      Error(message: final msg) => Error(message: msg),
      Success(value: final norm) => switch (_resolveList(routes, '', norm, 0)) {
        Success(value: final found) => Success(value: found),
        Error(message: _) => Error(message: 'No routes for location: $norm'),
      },
    };
  }

  /// Builds state for a location without changing the stack. The state pairs
  /// `matchedLocation` with the route pattern and its captured parameters.
  ///
  /// # Examples
  ///
  /// ```osprey
  /// final router = GoRouter(routes: [GoRoute(path: '/books/:id')]);
  /// final location = switch (router.stateFor('/books/42')) {
  ///   Success(value: final state) => state.matchedLocation,
  ///   Error(message: final message) => message,
  /// };
  /// print(location);
  /// ```
  /// ```output
  /// /books/42
  /// ```
  Result<GoRouterState, String> stateFor(String location) {
    return switch (this.resolve(location)) {
      Error(message: final msg) => Error(message: msg),
      Success(value: final r) => Success(value: _stateOf(r)),
    };
  }
}

/// `location` as `canonicalUri` writes it, and the root when it cannot be read.
String _canonicalOrRoot(String location) => switch (canonicalUri(location)) {
  Success(value: final uri) => uri,
  Error(message: _) => '/',
};

GoRouterState _stateOf(ResolvedRoute r) {
  return GoRouterState(
    uri: Uri.parse(r.matchedLocation),
    matchedLocation: r.matchedLocation,
    name: r.name,
    path: r.fullPath,
    fullPath: r.fullPath,
    pathParameters: r.pathParameters,
    pageKey: ValueKey(value: r.fullPath),
  );
}

List<String> _dropLast(List<String> items, int keep, int index, List<String> acc) {
  if (index >= keep) {
    return acc;
  }
  return switch (listGet(items, index)) {
    Error(message: _) => acc,
    Success(value: final v) => _dropLast(items, keep, satAdd(index, 1), listAppend(acc, v)),
  };
}

Result<ResolvedRoute, String> _resolveList(
  List<RouteBase> routes,
  String parentPath,
  String location,
  int index,
) {
  return switch (listGet(routes, index)) {
    Error(message: _) => Error(message: 'no match'),
    Success(value: final route) => switch (_resolveOne(route, parentPath, location)) {
      Success(value: final found) => Success(value: found),
      Error(message: _) => _resolveList(routes, parentPath, location, satAdd(index, 1)),
    },
  };
}

Result<ResolvedRoute, String> _resolveOne(RouteBase route, String parentPath, String location) {
  return switch (route) {
    ShellRoute(
      navigatorKey: _,
      parentNavigatorKey: _,
      builder: _,
      pageBuilder: _,
      redirect: _,
      routes: final children,
    ) => _resolveList(children, parentPath, location, 0),
    GoRoute(
      path: final p,
      name: final n,
      parentNavigatorKey: _,
      builder: _,
      pageBuilder: _,
      redirect: _,
      caseSensitive: _,
      routes: final children,
    ) => _resolveGoRoute(p, n, children, parentPath, location),
  };
}

Result<ResolvedRoute, String> _resolveGoRoute(
  String path,
  String? name,
  List<RouteBase> children,
  String parentPath,
  String location,
) {
  final fullPattern = length(parentPath) == 0 ? path : concatenatePaths(parentPath, path);
  final exact = matchRoutePattern(fullPattern, location, true);
  if (exact.matched) {
    return Success(
      value: ResolvedRoute(
        fullPath: fullPattern,
        matchedLocation: exact.matchedLocation,
        pathParameters: exact.pathParameters,
        name: name,
      ),
    );
  }
  final prefix = matchRoutePattern(fullPattern, location, false);
  if (prefix.matched) {
    return _resolveList(children, fullPattern, location, 0);
  }
  return Error(message: 'no match');
}
