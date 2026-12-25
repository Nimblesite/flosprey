# @osprey/flosprey-test

A host-independent widget testing library for `@osprey/flosprey`, written in
Dart-flavor Osprey. It drives the real `@osprey/flosprey` layout, paint, and hit-test
pipeline rather than maintaining a parallel widget implementation.

## API

Tests import `package:flutter_test/flutter_test.dart`, as in the Flutter SDK.

- `finders.dart`: `find` with `text`, `textContaining`, `byType`, `byIcon`, `byTooltip`, `descendant`, `ancestor`,
  `widgetWithText` and `widgetWithIcon`; `first`, `last` and `at` on any finder.
- `flutter_test.dart`: `testWidgets`, `WidgetTester`, `expect` and the matchers. The tester has `pumpWidget`, `pump`,
  `pumpAndSettle`, `tap`, `widget`, `getRect`, `getSize`, `renderObject`, `firstRenderObject`, `takeException` and `view`.
- `test_harness.dart`: the state behind one test. A layout error that the test does not take with `takeException` fails it.

`addTearDown` accepts a callback but **never runs it**: Osprey cannot track the effects of a stored closure. Each test
starts with a fresh view, so resetting `tester.view` needs no teardown; any other cleanup must go in the test itself.

## Tests

- `harness/` tests the tester, including the cases that must fail.
- `tests/` holds 26 unmodified Flutter suites: 20 Material and 6 widget. `make _test ONLY=upstream` runs them under GC and
  ARC, and `make _lint` checks each file against the pinned Flutter revision. Those that fail on the released compiler are
  in [`scripts/known-failures.txt`](../../../../scripts/known-failures.txt), each with its reason.

[Porting plan](../../../../docs/plans/flosprey.md) · [Source and licence](NOTICE.md)
