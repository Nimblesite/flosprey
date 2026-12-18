// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be found in the LICENSES/ directory.
// Osprey port; modifications Copyright (c) 2026 NIMBLESITE PTY LTD, Australia, MIT (see LICENSE).
// osprey: namespace=flutter_test
// osprey: module=Matchers

import 'package:flutter/painting.dart';

/// Expected cardinality of a finder query.
sealed class WidgetMatcher {}

class FindsNothing extends WidgetMatcher {
  const FindsNothing();
}

class FindsOneWidget extends WidgetMatcher {
  const FindsOneWidget();
}

class FindsNWidgets extends WidgetMatcher {
  final int count;
  const FindsNWidgets(this.count);
}

class FindsWidgets extends WidgetMatcher {
  const FindsWidgets();
}

class FindsAtLeastNWidgets extends WidgetMatcher {
  final int count;
  const FindsAtLeastNWidgets(this.count);
}

WidgetMatcher findsNothing() => FindsNothing();
WidgetMatcher findsOneWidget() => FindsOneWidget();
WidgetMatcher findsNWidgets(int count) => FindsNWidgets(count: count);
WidgetMatcher findsWidgets() => FindsWidgets();
WidgetMatcher findsAtLeastNWidgets(int count) => FindsAtLeastNWidgets(count: count);

/// Check a match count without throwing or aborting.
Result<String, String> matchCount(int count, WidgetMatcher matcher) {
  final matches = switch (matcher) {
    FindsNothing() => count == 0,
    FindsOneWidget() => count == 1,
    FindsNWidgets(count: final expected) => count == expected,
    FindsWidgets() => count > 0,
    FindsAtLeastNWidgets(count: final minimum) => count >= minimum,
  };
  return matches
      ? Success(value: 'Matched $count widget(s)')
      : Error(message: 'Widget count $count did not satisfy matcher');
}

Result<String, String> _checkEq(bool ok, String label, String failure) =>
    ok ? Success(value: '$label matched') : Error(message: failure);

Result<String, String> checkBool(bool actual, bool expected) =>
    _checkEq(actual == expected, 'Boolean', 'Expected bool $expected, got $actual');

Result<String, String> checkInt(int actual, int expected) =>
    _checkEq(actual == expected, 'Integer', 'Expected int $expected, got $actual');

double _absDouble(double value) => value < 0.0 ? 0.0 - value : value;

/// Compare floating-point values within an explicit inclusive epsilon.
Result<String, String> checkDouble(double actual, double expected, double epsilon) =>
    _checkEq(_absDouble(actual - expected) <= epsilon, 'Double', 'Expected double $expected ±$epsilon, got $actual');

Result<String, String> checkString(String actual, String expected) =>
    _checkEq(actual == expected, 'String', "Expected string '$expected', got '$actual'");

Result<String, String> _checkPair(
  String kind,
  String firstName,
  double a1,
  double e1,
  String secondName,
  double a2,
  double e2,
) {
  return switch (checkDouble(a1, e1, 0.0001)) {
    Error(message: final message) => Error(message: '$kind $firstName: $message'),
    Success(value: _) => switch (checkDouble(a2, e2, 0.0001)) {
      Error(message: final message) => Error(message: '$kind $secondName: $message'),
      Success(value: _) => Success(value: '$kind matched'),
    },
  };
}

Result<String, String> checkSize(Size actual, Size expected) =>
    _checkPair('Size', 'width', actual.width, expected.width, 'height', actual.height, expected.height);

Result<String, String> checkOffset(Offset actual, Offset expected) =>
    _checkPair('Offset', 'dx', actual.dx, expected.dx, 'dy', actual.dy, expected.dy);
