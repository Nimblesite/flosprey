#!/usr/bin/env python3
"""Every Flutter check on the released compiler, under GC and ARC, against scripts/known-failures.txt.

A check passes when its program exits 0 and prints its golden byte for byte, and under ARC exits with zero live
objects. A check named in known-failures.txt must still fail: once it passes, CI goes red until its line is deleted,
so the ledger only shrinks. `--check` runs every project's static check the same way.

    scripts/test.py --compiler BIN [--only flutter go_router] [--workers 4]
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from functools import partial
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / "scripts/known-failures.txt"
MEMORIES = ("gc", "arc")
TIMEOUT = 600
WARNING = re.compile(r"^\s*(?:\d+:\d+\s+warning:|\d+ warnings? \()", re.MULTILINE)
WARNING_SUMMARY = re.compile(r"\b\d+ warnings? \(([^)]+)\)")
LEDGER_WARNINGS = re.compile(r"\[warnings:\s*([^\]]+)\]")
FLUTTER_TESTS = Path("src/osprey/packages/flutter_test/tests")


def execute(command: list[str], cwd: Path, memory: str = "") -> subprocess.CompletedProcess[str]:
    env = dict(os.environ, OSPREY_ARC_DEBUG="1", MEMORIES=memory)
    try:
        return subprocess.run(command, cwd=cwd, env=env, capture_output=True, encoding="utf-8", errors="replace", timeout=TIMEOUT, check=False)
    except subprocess.TimeoutExpired:
        return subprocess.CompletedProcess(command, 124, "", f"timed out after {TIMEOUT}s")


def suite(compiler: Path, directory: str, memory: str) -> list[str]:
    result = execute([str(compiler), ".", "--run", "--quiet", f"--memory={memory}"], ROOT / directory)
    problems = [f"exit {result.returncode}: {result.stderr[-3000:]}"] if result.returncode else []
    if result.stdout != (ROOT / directory / "expected_output.txt").read_text(encoding="utf-8"):
        problems.append(f"stdout differs from expected_output.txt:\n{result.stdout[-2000:]}")
    if memory == "arc" and re.findall(r"^\[osp-arc\] exit: (\d+) live objects", result.stderr, re.MULTILINE) != ["0"]:
        problems.append("ARC did not exit with zero live objects exactly once")
    return problems


def script(command: list[str], memory: str = "") -> list[str]:
    result = execute(command, ROOT, memory)
    return [f"exit {result.returncode}: {(result.stdout + result.stderr)[-3000:]}"] if result.returncode else []


def check(compiler: Path, directory: str) -> list[str]:
    result = execute([str(compiler), directory, "--check", "--quiet", "--warnings-as-errors"], ROOT)
    return [(result.stdout + result.stderr)[-3000:]] if result.returncode else []


def tracked(pattern: str) -> list[Path]:
    listed = subprocess.run(["git", "ls-files", "--", pattern], cwd=ROOT, capture_output=True, text=True, check=True).stdout
    return [Path(path) for path in listed.splitlines() if not path.startswith("scripts/")]


def checks(compiler: Path) -> list[tuple[str, object]]:
    projects = sorted(str(path.parent) for path in tracked("*osprey.toml"))
    golden_suites = sorted(str(path.parent) for path in tracked("*expected_output.txt"))
    found = [(f"suite {path} [{memory}]", partial(suite, compiler, path, memory)) for path in golden_suites for memory in MEMORIES]
    upstream = [path.relative_to(FLUTTER_TESTS).as_posix() for path in tracked(str(FLUTTER_TESTS / "*_test.dart"))]
    scripts = {"bookstore": ["scripts/tests/bookstore-tests.sh"]}
    scripts.update({f"upstream {entry}": ["scripts/tests/flutter-upstream-suites.sh", "--vendored", entry] for entry in upstream})
    found += [
        (f"{name} [{memory}]", partial(script, ["bash", path, str(compiler), *args], memory)) for name, (path, *args) in scripts.items() for memory in MEMORIES
    ]
    bookstore_ios = ["env", "CHECK_ONLY=1", f"OSPREY_BIN={compiler}", "bash", "scripts/mobile/bookstore-ios.sh"]
    found.append(("check bookstore-ios", partial(script, bookstore_ios)))
    return found + [(f"check {path}", partial(check, compiler, path)) for path in projects]


def ledger() -> dict[str, str]:
    lines = [line.split("#", 1) for line in LEDGER.read_text(encoding="utf-8").splitlines() if line.strip() and not line.startswith("#")]
    return {name.strip(): why.strip() for name, why in lines}


def warnings_allowed(problems: list[str], reason: str) -> bool:
    if not any(WARNING.search(problem) for problem in problems):
        return True
    declared = LEDGER_WARNINGS.search(reason)
    if not declared:
        return False
    allowed = {code.strip() for code in declared.group(1).split(",") if code.strip()}
    summaries = [match.group(1) for problem in problems for match in WARNING_SUMMARY.finditer(problem)]
    if not summaries:
        return False
    found = {code.strip() for summary in summaries for code in summary.split(",") if code.strip()}
    return bool(found) and found <= allowed


def verdict(name: str, problems: list[str], known: dict[str, str]) -> tuple[bool, str]:
    if name in known and warnings_allowed(problems, known[name]):
        return (False, f"KNOWN {name} ({known[name]})") if problems else (True, f"FIXED {name}: it passes now, so delete its line from {LEDGER.name}")
    return (bool(problems), f"{'FAIL' if problems else 'PASS'} {name}" + "".join(f"\n  {problem}" for problem in problems))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--compiler", type=Path, required=True)
    parser.add_argument("--only", nargs="*", default=[])
    parser.add_argument("--workers", type=int, default=4)
    args = parser.parse_args()
    known, jobs = ledger(), checks(args.compiler.resolve())
    stale = sorted(set(known) - {name for name, _ in jobs})
    jobs = [(name, job) for name, job in jobs if not args.only or any(word in name for word in args.only)]
    with ThreadPoolExecutor(max_workers=args.workers) as pool:
        results = [(name, pool.submit(job)) for name, job in jobs]  # type: ignore[arg-type]
        failed = 0
        for name, future in results:
            bad, line = verdict(name, future.result(), known)
            failed += bad
            print(line, flush=True)
    for name in [] if args.only else stale:
        failed += 1
        print(f"STALE {name}: {LEDGER.name} names a check that does not exist")
    print(f"{len(jobs)} checks, {failed} failed, {sum(name in known for name, _ in jobs)} known failures")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
