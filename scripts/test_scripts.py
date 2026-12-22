#!/usr/bin/env python3
"""Gate tests: ledger verdicts, coverage ratchet, and 3-phase CI workflow contracts."""

from __future__ import annotations

import contextlib
import importlib.util
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import coverage
import test

_spec = importlib.util.spec_from_file_location("check_editor", Path(__file__).with_name("check-editor.py"))
check_editor = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(check_editor)

WORKFLOW = test.ROOT / ".github/workflows/ci.yml"


def workflow_jobs(text: str) -> dict[str, str]:
    jobs_section = text.split("\njobs:\n", 1)[1]
    blocks = re.split(r"(?m)^  ([a-z0-9_-]+):\s*$", jobs_section)
    return {blocks[i]: blocks[i + 1] for i in range(1, len(blocks), 2)}


def job_needs(block: str) -> list[str]:
    match = re.search(r"(?m)^    needs:\s*(.+)$", block)
    if not match:
        return []
    raw = match.group(1).strip().strip("[]")
    return [item.strip() for item in raw.split(",") if item.strip()]


def gated(floor: float) -> dict:
    """A thresholds file gating one project, `demo`, at `floor`."""
    return {"projects": {"demo": {"path": "src/osprey/packages/demo/src", "threshold": floor}}, "exempt": {}}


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

    def test_a_known_failure_must_still_stop_at_the_error_its_line_quotes(self):
        known = {"upstream a_test.dart [gc]": "not ported [error: `is SemanticsFlags`]"}
        cases = [
            (["a.dart:7:1: Dart flavor: `is SemanticsFlags` is not supported yet"], False, "KNOWN"),
            (["b.dart:1:0: unknown import target `material_color_utilities::HctLib`"], True, "STALE"),
            ([], True, "FIXED"),
        ]
        for problems, bad, word in cases:
            with self.subTest(problems=problems):
                got_bad, line = test.verdict("upstream a_test.dart [gc]", problems, known)
                self.assertEqual((got_bad, line.split()[0]), (bad, word))

    def test_every_upstream_line_quotes_its_error(self):
        lines = {name: why for name, why in test.ledger().items() if name.startswith("upstream ")}
        self.assertEqual([name for name, why in lines.items() if not test.LEDGER_ERROR.search(why)], [])

    def test_a_filter_that_matches_no_check_fails(self):
        run = [sys.executable, str(test.ROOT / "scripts/test.py"), "--compiler", "/bin/false", "--only", "no_such_check"]
        result = subprocess.run(run, capture_output=True, text=True, check=False)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("no check matches no_such_check", result.stdout)

    def test_a_group_with_no_checks_says_so(self):
        out = io.StringIO()
        argv = mock.patch.object(sys, "argv", ["test.py", "--compiler", "x", "--group", "suites"])
        with argv, mock.patch.object(test, "checks", return_value=[]), contextlib.redirect_stdout(out):
            self.assertEqual(test.main(), 1)
        self.assertEqual(out.getvalue(), "group suites has no checks\n")

    def test_no_line_quotes_an_error_any_unsupported_feature_would_match(self):
        quotes = {name: found.group(1) for name, why in test.ledger().items() if (found := test.LEDGER_ERROR.search(why))}
        self.assertEqual([name for name, quote in quotes.items() if quote.startswith("is not")], [])

    def test_the_ledger_names_only_real_checks(self):
        names = {name for name, _ in test.checks(test.ROOT / "missing-compiler")}
        self.assertEqual(set(test.ledger()) - names, set())
        self.assertTrue(test.ledger())


class UpstreamSuite(unittest.TestCase):
    """flutter-upstream-suites.sh, with a compiler that only prints a log and exits 0, on center_test.dart's two cases."""

    PASSES = "PASS: Can be placed in an infinite box\nPASS: Center does not crash at zero area\n"

    def run_suite(self, log: str, root: Path = test.ROOT, suite: str = "widgets/center_test.dart") -> tuple[int, str]:
        with tempfile.TemporaryDirectory() as tmp:
            compiler = Path(tmp) / "osprey"
            emit = "root=$PWD\nwhile IFS= read -r line; do printf '%s\\n' \"${line/ROOT/$root}\"; done"
            compiler.write_text(f"#!/usr/bin/env bash\n{emit} <<'LOG'\n{log}LOG\n", encoding="utf-8")
            compiler.chmod(0o755)
            runner = str(root / "scripts/tests/flutter-upstream-suites.sh")
            found = test.script(["bash", runner, str(compiler), "--vendored", suite], "gc")
        return len(found), "".join(found)

    def test_a_suite_with_no_case_the_runner_can_count_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            shutil.copytree(test.ROOT / "scripts/tests", root / "scripts/tests")
            for source in (
                "flosprey/src/a.dart",
                "flosprey/src/a.ospml",
                "material_color_utilities/src/a.dart",
                "flosprey_test/src/a.dart",
                "flosprey_test/tests/material/a.dart",
                "flosprey_test/tests/widgets/odd_test.dart",
            ):
                path = root / "src/osprey/packages" / source
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text("void main() { }\n", encoding="utf-8")
            failed, output = self.run_suite("PASS: helper\n", root, "widgets/odd_test.dart")
            self.assertEqual(failed, 1, output)
            self.assertIn("1 of 0 cases passed.", output)
            path.write_text("void main() {\n  test('helper', () {});\n}\n", encoding="utf-8")
            self.assertEqual(self.run_suite("PASS: helper\n", root, "widgets/odd_test.dart"), (0, ""))

    def test_only_a_run_of_every_case_with_no_new_warning_passes(self):
        needless = "  9:50  warning: The type `T` on parameter `t` of `<lambda>` is not needed because Osprey already infers it. Remove it.\n"
        unused = "  30:0  warning: The private function `TestHarness::%s` is never used. Delete it.\n"
        center = "ROOT/lib/widgets/center_test.dart\n"
        cases = [
            ("every case passes", self.PASSES, None),
            ("one case is missing", self.PASSES.splitlines()[0] + "\n", "1 of 2 cases passed."),
            ("an exception after a pass", self.PASSES + "Unhandled exception:\nan unfilled member slot was read\n", "an unfilled member slot was read"),
            ("a case fails", self.PASSES + "FAIL: x -> y\n", "FAIL: x -> y"),
            ("a false warning osprey#861 names", center + needless + self.PASSES, None),
            ("a generated function", "ROOT/flutter_test/test_harness.dart\n" + unused % "_HarnessState_empty" + self.PASSES, None),
            ("the same warning in another file", "ROOT/flutter/widgets.dart\n" + needless + self.PASSES, "flutter/widgets.dart:"),
            ("a function we wrote", "ROOT/flutter_test/test_harness.dart\n" + unused % "helper" + self.PASSES, "TestHarness::helper"),
            ("an unused variable", center + "  9:4  warning: The variable `a` is never used. Remove it.\n" + self.PASSES, "`a` is never used"),
        ]
        for name, log, said in cases:
            with self.subTest(name):
                failed, output = self.run_suite(log)
                self.assertEqual(failed, 0 if said is None else 1, output)
                self.assertIn(said or "", output)


class HostLogic(unittest.TestCase):
    def test_pointers_and_tints_on_this_machine(self):
        native = test.ROOT / "src/osprey/hosts/ferroui/native"
        flags = ["-std=gnu17", "-Wall", "-Wextra", "-Werror", "-g", "-fsanitize=address,undefined", "-fno-sanitize-recover=all"]
        with tempfile.TemporaryDirectory() as tmp:
            binary = f"{tmp}/host-test"
            for command in (["cc", *flags, "-I", str(native), "scripts/tests/host-test.c", "-o", binary], [binary]):
                run = subprocess.run(command, cwd=test.ROOT, capture_output=True, text=True, check=False)
                self.assertEqual(run.returncode, 0, run.stderr)


class CoverageGate(unittest.TestCase):
    def _write_json(self, path: Path, payload: dict) -> Path:
        path.write_text(json.dumps(payload), encoding="utf-8")
        return path

    def test_merged_reports_and_ratchet_failures(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            r1 = self._write_json(
                root / "a.json",
                {"files": {"/home/runner/work/x/src/osprey/packages/demo/src/a.dart": {"lines": {"1": 1, "2": 0}}}},
            )
            r2 = self._write_json(
                root / "b.json",
                {"files": {"/Users/dev/x/src/osprey/packages/demo/src/a.dart": {"lines": {"1": 0, "2": 2}}}},
            )
            owned = {"demo": "src/osprey/packages/demo/src"}
            config = gated(100.0)
            summary, problems = coverage.evaluate(config, [r1, r2], owned)
            self.assertEqual(problems, [])
            self.assertIn("100.0%", summary[0])

            _, missing_reports = coverage.evaluate(config, [], owned)
            self.assertTrue(missing_reports)

            low_cfg = gated(80.0)
            _, below_floor = coverage.evaluate(low_cfg, [r1], owned)
            self.assertTrue(any("below" in p for p in below_floor))

            baseline = self._write_json(root / "base.json", config)
            _, dropped = coverage.evaluate(low_cfg, [r1, r2], owned, baseline)
            self.assertTrue(any("below main" in p for p in dropped))

            _, unowned = coverage.evaluate(config, [r1, r2], {**owned, "extra": "src/osprey/packages/extra/src"})
            self.assertTrue(any("neither gated nor exempt" in p for p in unowned))


class CiContract(unittest.TestCase):
    def test_three_phases_caching_and_root_ci_needs_all(self):
        text = WORKFLOW.read_text(encoding="utf-8")
        jobs = workflow_jobs(text)
        self.assertIn("ci", jobs)
        others = sorted(name for name in jobs if name != "ci")
        self.assertEqual(sorted(job_needs(jobs["ci"])), others)
        self.assertIn("build", jobs)
        self.assertIn("analyze", jobs)
        self.assertIn("coverage", jobs)
        for name, block in jobs.items():
            if name.startswith("test-"):
                needs = job_needs(block)
                self.assertIn("build", needs, f"{name} must depend on Phase 1 build")
                self.assertNotIn("analyze", needs, f"{name} should not wait on analyze")
        self.assertIn("test-suites", job_needs(jobs["coverage"]))
        self.assertIn("actions/cache", text)
        self.assertIn("make _host", jobs["build"])
        self.assertNotIn("cargo", "".join(jobs.values()))
        self.assertIn("make _stock-flutter-fidelity", jobs["test-fidelity-reference"])
        self.assertIn("scripts/fidelity/run.sh", jobs["test-fidelity"])
        self.assertNotIn("_stock-flutter-", jobs["test-fidelity"])
        self.assertIn("enable-cache: false", jobs["analyze"])

    def test_macos_runs_every_suite_but_waits_for_few_runners(self):
        """Each macOS job waits for its own runner, up to 35 minutes, so a run asks for at most four."""
        jobs = workflow_jobs(WORKFLOW.read_text(encoding="utf-8"))
        macos = {name for name, block in jobs.items() if "macos-latest" in re.sub(r"(?m)#.*$", "", block)}
        self.assertEqual(macos, {"build", "test-suites", "test-fidelity-reference", "test-fidelity"})
        self.assertRegex(jobs["test-suites"], r"runner\.os == 'macOS'\n        run: python3 scripts/test\.py .*--group upstream")
        self.assertIn("--group upstream", jobs["test-upstream"])
        reference = jobs["test-fidelity-reference"]
        self.assertIn("needs.find-reference.outputs.drawn == 'true' && 'ubuntu-latest' || 'macos-latest'", reference)
        self.assertRegex(reference, r"frames\.outputs\.cache-hit != 'true'\n        run: .*make _stock-flutter-fidelity")

    def test_only_macos_draws_or_keeps_reference_frames(self):
        text = WORKFLOW.read_text(encoding="utf-8")
        jobs = workflow_jobs(text)
        reference = jobs["test-fidelity-reference"]
        restore = reference.split("id: frames\n", 1)[1].split("      - name:", 1)[0]
        self.assertIn("uses: actions/cache/restore@", restore)
        self.assertIn("fail-on-cache-miss: ${{ runner.os != 'macOS' }}", restore)
        keep = r"if: runner\.os == 'macOS' && steps\.frames\.outputs\.cache-hit != 'true'\n        uses: actions/cache/save@"
        self.assertRegex(reference, keep)
        self.assertEqual(text.count("key: *reference-key"), 2)
        self.assertNotIn("matrix", jobs["find-reference"])
        drawn = subprocess.run(
            ["bash", "scripts/stock-flutter/fidelity.sh"],
            cwd=test.ROOT,
            capture_output=True,
            text=True,
            check=False,
            env={**os.environ, "PATH": f"{self.fake_uname()}:{os.environ['PATH']}"},
        )
        self.assertEqual(drawn.returncode, 1)
        self.assertIn("only on macOS", drawn.stderr)

    def fake_uname(self) -> str:
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        uname = Path(folder.name) / "uname"
        uname.write_text("#!/bin/sh\necho Linux\n", encoding="utf-8")
        uname.chmod(0o755)
        return folder.name

    def test_one_flutter_version_names_the_clone_and_every_cache(self):
        text = WORKFLOW.read_text(encoding="utf-8")
        version = re.search(r'(?m)^  FLUTTER_VERSION: "(.+)"$', text).group(1)
        self.assertEqual(text.count(version), 1)
        self.assertEqual(re.findall(r"ref: (refs/tags/.*)", text), ["refs/tags/${{ env.FLUTTER_VERSION }}"] * 2)
        keys = re.findall(r"(?:flutter-sdk|fidelity-reference)-.*", text)
        self.assertTrue(keys)
        for key in keys:
            self.assertIn("${{ env.FLUTTER_VERSION }}", key)


class EditorGate(unittest.TestCase):
    def test_errors_in_owned_sources_fail_and_nothing_else_does(self):
        owned = (test.ROOT / "a.dart").as_uri()
        vendored = (test.ROOT / "lib/b.dart").as_uri()
        at = {"start": {"line": 2, "character": 4}}
        published = {
            owned: [
                {"range": at, "severity": 1, "message": "broken"},
                {"range": at, "message": "no severity is an error"},
                {"range": at, "severity": 2, "message": "a warning"},
                {"range": at, "severity": 3, "message": "information"},
            ],
            vendored: [{"range": at, "severity": 1, "message": "upstream bytes"}],
        }
        found = check_editor.errors(published, {owned})
        self.assertEqual(found, ["a.dart:3:5: broken", "a.dart:3:5: no severity is an error"])
        self.assertEqual(check_editor.errors({owned: []}, {owned}), [])
        self.assertEqual(check_editor.errors(published, set()), [])


if __name__ == "__main__":
    unittest.main()
