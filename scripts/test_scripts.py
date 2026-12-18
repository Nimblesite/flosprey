#!/usr/bin/env python3
"""The ledger gate must fail when it should: a new failure, a listed check that now passes, and a stale entry."""

from __future__ import annotations

import unittest

import test


class Ledger(unittest.TestCase):
    def test_every_verdict(self):
        known = {"bookstore [arc]": "osprey#662"}
        cases = [
            ("suite a [gc]", [], False, "PASS"),
            ("suite a [gc]", ["exit 1"], True, "FAIL"),
            ("bookstore [arc]", ["exit 1"], False, "KNOWN"),
            ("bookstore [arc]", [], True, "FIXED"),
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
