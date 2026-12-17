// String predicate helpers for `@osprey/test`, separated so `package:test/test.dart` can export
// Dart's `startsWith`/`endsWith`/`contains` matchers without shadowing the string methods.

bool strStartsWith(String actual, String prefix) => actual.startsWith(prefix);

bool strEndsWith(String actual, String suffix) => actual.endsWith(suffix);

bool strContains(String actual, String needle) => actual.contains(needle);
