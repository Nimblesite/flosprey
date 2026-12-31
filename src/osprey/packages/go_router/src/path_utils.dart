// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=go_router
// osprey: module=PathUtils

/// Path matching, concatenation, and parameter extraction ported from
/// `go_router-16.3.0/lib/src/path_utils.dart` (BSD-3-Clause).

/// Split a path on `/` and drop empty segments.
List<String> _nonEmptySegments(String path) {
  final parts = switch (split(path, '/')) {
    Success(value: final segs) => segs,
    Error(message: _) => [],
  };
  return filterList(parts, (segment) => length(segment) > 0);
}

/// Join non-empty segments with a leading `/`.
String _joinSegments(List<String> segments) {
  if (length(segments) == 0) {
    return '/';
  }
  return foldList(segments, '', (acc, seg) => '$acc/$seg');
}

/// Joins parent and child paths with one slash between non-empty segments.
///
/// # Examples
///
/// ```osprey
/// print(concatenatePaths('/books/', '/:id'));
/// ```
/// ```output
/// /books/:id
/// ```
String concatenatePaths(String parentPath, String childPath) {
  final parentSegs = _nonEmptySegments(parentPath);
  final childSegs = _nonEmptySegments(childPath);
  final combined = foldList(childSegs, parentSegs, (acc, seg) => listAppend(acc, seg));
  return _joinSegments(combined);
}

/// Adds a leading slash and removes empty segments. An empty string
/// returns an error, while a path of only slashes resolves to `/`.
///
/// # Examples
///
/// ```osprey
/// final path = switch (canonicalUri('books//42/')) {
///   Success(value: final value) => value,
///   Error(message: final message) => message,
/// };
/// print(path);
/// ```
/// ```output
/// /books/42
/// ```
Result<String, String> canonicalUri(String loc) {
  if (length(loc) == 0) {
    return Error(message: 'Location cannot be empty.');
  }
  final segments = _nonEmptySegments(loc);
  return Success(value: _joinSegments(segments));
}

/// Result of matching a route `pattern` against a concrete `location`.
class PathMatch {
  final bool matched;
  final String matchedLocation;
  final Map<String, String> pathParameters;
  const PathMatch({
    required this.matched,
    required this.matchedLocation,
    required this.pathParameters,
  });
}

PathMatch _noMatch() => PathMatch(matched: false, matchedLocation: '', pathParameters: {});

PathMatch _matchAt(
  List<String> patSegs,
  List<String> locSegs,
  int index,
  Map<String, String> params,
  List<String> matchedSegs,
) {
  return switch (listGet(patSegs, index)) {
    Error(message: _) => PathMatch(
      matched: true,
      matchedLocation: _joinSegments(matchedSegs),
      pathParameters: params,
    ),
    Success(value: final pat) => switch (listGet(locSegs, index)) {
      Error(message: _) => _noMatch(),
      Success(value: final seg) => _matchSegment(patSegs, locSegs, index, pat, seg, params, matchedSegs),
    },
  };
}

PathMatch _matchSegment(
  List<String> patSegs,
  List<String> locSegs,
  int index,
  String pat,
  String seg,
  Map<String, String> params,
  List<String> matchedSegs,
) {
  if (startsWith(pat, ':')) {
    final paramName = switch (substring(pat, 1, length(pat))) {
      Success(value: final name) => name,
      Error(message: _) => pat,
    };
    final nextParams = mapSet(params, paramName, seg);
    return _matchAt(patSegs, locSegs, satAdd(index, 1), nextParams, listAppend(matchedSegs, seg));
  }
  if (pat == seg) {
    return _matchAt(patSegs, locSegs, satAdd(index, 1), params, listAppend(matchedSegs, seg));
  }
  return _noMatch();
}

/// Matches literal segments and captures `:name` segments in `pathParameters`.
/// With `exact` set to false, a parent route can match a prefix of the location.
///
/// # Examples
///
/// ```osprey
/// final match = matchRoutePattern('/books/:id', '/books/42/edit', false);
/// print(match.matchedLocation);
/// print(matchRoutePattern('/books/:id', '/books/42/edit', true).matched);
/// ```
/// ```output
/// /books/42
/// false
/// ```
PathMatch matchRoutePattern(String pattern, String location, bool exact) {
  final patSegs = _nonEmptySegments(pattern);
  final locSegs = _nonEmptySegments(location);
  if (exact && length(patSegs) != length(locSegs)) {
    return _noMatch();
  }
  if (length(locSegs) < length(patSegs)) {
    return _noMatch();
  }
  return _matchAt(patSegs, locSegs, 0, {}, []);
}

/// Replaces named segments with their values. A missing key leaves the
/// corresponding `:name` segment in the path.
///
/// # Examples
///
/// ```osprey
/// print(patternToPath('/books/:id', {'id': '42'}));
/// ```
/// ```output
/// /books/42
/// ```
String patternToPath(String pattern, Map<String, String> pathParameters) {
  final segs = _nonEmptySegments(pattern);
  final filled = mapList(segs, (seg) {
    if (startsWith(seg, ':')) {
      final key = switch (substring(seg, 1, length(seg))) {
        Success(value: final name) => name,
        Error(message: _) => seg,
      };
      return switch (mapGet(pathParameters, key)) {
        Success(value: final val) => val,
        Error(message: _) => seg,
      };
    }
    return seg;
  });
  return _joinSegments(filled);
}
