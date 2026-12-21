#!/usr/bin/env python3
"""Gate merged line coverage recorded by scripts/test.py against scripts/coverage-thresholds.json.

Merges every `*.json` report produced by `osprey test --coverage-json` so any line covered by any suite counts.
Verifies every owned package and Flutter example is either gated or explicitly exempt, and with `--baseline` enforces
that thresholds never drop below `main` ([COVERAGE-RATCHET]). Runs no tests and builds nothing.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
THRESHOLDS = ROOT / "scripts/coverage-thresholds.json"
DEFAULT_REPORTS = ROOT / "target/coverage"


def owned_projects(root: Path = ROOT) -> dict[str, str]:
    found: dict[str, str] = {}
    for folder, pattern in (("src/osprey/packages", "*/osprey.toml"), ("src/osprey/examples", "flosprey_*/osprey.toml")):
        for manifest in sorted((root / folder).glob(pattern)):
            found[manifest.parent.name] = f"{folder}/{manifest.parent.name}/src"
    return found


def normalize_path(raw: str) -> str:
    posix = raw.replace("\\", "/")
    marker = "src/osprey/"
    return posix[posix.index(marker) :] if marker in posix else posix


def merge_reports(reports: list[Path]) -> dict[str, dict[str, int]]:
    merged: dict[str, dict[str, int]] = {}
    for report in reports:
        files = json.loads(report.read_text(encoding="utf-8")).get("files", {})
        for raw_path, body in files.items():
            rel = normalize_path(raw_path)
            if "/tests/" in f"/{rel}/":
                continue
            counts = merged.setdefault(rel, {})
            for line, hits in body.get("lines", {}).items():
                counts[str(line)] = counts.get(str(line), 0) + int(hits)
    return merged


def code_lines(file_path: str, lines: dict[str, int]) -> list[int]:
    """Hits of `lines` that hold code: `--coverage-json` also reports blank and comment lines, among them the
    compiler's own `DartThrow` helpers pinned to a file's first lines (osprey#717)."""
    source = (ROOT / file_path).read_text(encoding="utf-8").splitlines() if (ROOT / file_path).is_file() else []
    texts = {line: source[int(line) - 1].strip() if 0 < int(line) <= len(source) else "?" for line in lines}
    return [hits for line, hits in lines.items() if texts[line].strip("});],") and not texts[line].startswith(("//", "/*", "*", "(*", "@"))]


def measure_project(path_prefix: str, merged: dict[str, dict[str, int]]) -> tuple[int, int]:
    prefix = path_prefix.rstrip("/") + "/"
    counts = [hits for file_path, lines in merged.items() if file_path.startswith(prefix) for hits in code_lines(file_path, lines)]
    return sum(hits > 0 for hits in counts), len(counts)


def check_baseline(projects: dict[str, dict], baseline_path: Path) -> list[str]:
    base = json.loads(baseline_path.read_text(encoding="utf-8")).get("projects", {})
    problems: list[str] = []
    for name, entry in sorted(base.items()):
        floor = float(entry["threshold"])
        if name not in projects:
            problems.append(f"{name}: threshold {floor}% was removed; thresholds only ratchet up")
        elif float(projects[name]["threshold"]) < floor:
            problems.append(f"{name}: threshold {projects[name]['threshold']}% is below main's {floor}%")
    return problems


def check_inventory(projects: dict[str, dict], exempt: dict[str, dict], owned: dict[str, str]) -> list[str]:
    problems: list[str] = []
    for name in sorted(owned):
        if name not in projects and name not in exempt:
            problems.append(f"{name}: owned project is neither gated nor exempt in {THRESHOLDS.name}")
    for name, entry in sorted(exempt.items()):
        if not entry.get("reason"):
            problems.append(f"{name}: exempt entry must give a reason")
    return problems


def evaluate(
    config: dict,
    reports: list[Path],
    owned: dict[str, str],
    baseline_path: Path | None = None,
) -> tuple[list[str], list[str]]:
    projects, exempt = config.get("projects", {}), config.get("exempt", {})
    problems = check_inventory(projects, exempt, owned)
    if baseline_path is not None and baseline_path.is_file():
        problems += check_baseline(projects, baseline_path)
    if not reports:
        return [], problems + ["no coverage reports found"]
    merged = merge_reports(reports)
    summary: list[str] = []
    for name, entry in sorted(projects.items()):
        hit, total = measure_project(entry["path"], merged)
        floor = float(entry["threshold"])
        percent = int((hit / total) * 1000) / 10 if total else 0.0
        summary.append(f"{name:20} {percent:6.1f}%  floor {floor:5.1f}%  ({hit}/{total} lines)")
        if total == 0:
            problems.append(f"{name}: no coverage reported for {entry['path']}")
        elif percent < floor:
            problems.append(f"{name}: {percent:.1f}% is below its {floor:.1f}% floor")
    return summary, problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--reports-dir", type=Path, default=DEFAULT_REPORTS)
    parser.add_argument("--thresholds", type=Path, default=THRESHOLDS)
    parser.add_argument("--baseline", type=Path, default=None)
    args = parser.parse_args()
    config = json.loads(args.thresholds.read_text(encoding="utf-8"))
    reports = sorted(args.reports_dir.glob("*.json")) if args.reports_dir.is_dir() else []
    summary, problems = evaluate(config, reports, owned_projects(), args.baseline)
    for line in summary:
        print(line)
    for problem in problems:
        print(problem, file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
