#!/usr/bin/env python3
"""The ledger gate must fail when it should: a new failure, a listed check that now passes, unexpected warnings, and stale entries."""

from __future__ import annotations

import unittest

import test


class Ledger(unittest.TestCase):
    def test_every_verdict(self):
        known = {
            "bookstore [arc]": "osprey#662",
            "check pkg": "osprey#692 [warnings: undocumented-export, unexampled-export]",
        }
        cases = [
            ("suite a [gc]", [], False, "PASS"),
            ("suite a [gc]", ["exit 1"], True, "FAIL"),
            ("bookstore [arc]", ["exit 1"], False, "KNOWN"),
            ("bookstore [arc]", [], True, "FIXED"),
            ("bookstore [arc]", ["  1:0  warning: unused\n1 warning (unused-parameter)"], True, "FAIL"),
            ("check pkg", ["  1:0  warning: missing example\n1 warning (unexampled-export)"], False, "KNOWN"),
            ("check pkg", ["  1:0  warning: unused\n2 warnings (unexampled-export, unused-parameter)"], True, "FAIL"),
            ("check pkg", ["  1:0  warning: raw without summary"], True, "FAIL"),
            ("check pkg", [], True, "FIXED"),
        ]
        for name, problems, bad, word in cases:
            with self.subTest(name=name, problems=problems):
                failed, line = test.verdict(name, problems, known)
                self.assertEqual(failed, bad)
                self.assertTrue(line.startswith(word), line)

    def test_the_ledger_names_only_real_checks(self):
        names = {name for name, _ in test.checks(test.ROOT / "missing-compiler")}
        self.assertEqual(set(test.ledger()) - names, set())
        self.assertTrue(test.ledger())


if __name__ == "__main__":
    unittest.main()
