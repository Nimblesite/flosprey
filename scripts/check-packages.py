#!/usr/bin/env python3
"""Verify every owned Flutter package's manifest, licences, notices and README ([PACKAGE-LICENSES])."""

from __future__ import annotations

import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGES = ROOT / "src/osprey/packages"
EXAMPLES = ROOT / "src/osprey/examples"
HOLDER = "NIMBLESITE PTY LTD, Australia"
LAID = {"graphics", "json", "native"}


def owned_packages() -> list[Path]:
    return sorted(path.parent for path in PACKAGES.glob("*/osprey.toml") if path.parent.name not in LAID)


def check_package(root: Path) -> list[str]:
    manifest = tomllib.loads((root / "osprey.toml").read_text(encoding="utf-8"))
    package = manifest.get("package", {})
    expected_name = f"@osprey/{root.name.replace('_', '-')}"
    problems: list[str] = []
    if package.get("name") != expected_name:
        problems.append(f"{root.name}: osprey.toml package.name must be {expected_name}")
    license_expr = package.get("license", "")
    if not license_expr:
        problems.append(f"{root.name}: osprey.toml lacks package.license")
    for required in ("LICENSE", "NOTICE.md", "README.md"):
        if not (root / required).is_file():
            problems.append(f"{root.name}: missing {required}")
    for doc in ("LICENSE", "NOTICE.md"):
        if (root / doc).is_file() and HOLDER not in (root / doc).read_text(encoding="utf-8"):
            problems.append(f"{root.name}: {doc} must name {HOLDER}")
    licenses_dir = root / "LICENSES"
    if not (licenses_dir.is_dir() and any(licenses_dir.iterdir())):
        problems.append(f"{root.name}: LICENSES/ must contain upstream licence text")
    return problems


def check_examples() -> list[str]:
    problems: list[str] = []
    for manifest in sorted(EXAMPLES.glob("flutter_*/osprey.toml")):
        app = manifest.parent
        if not (app / "tests/expected_output.txt").is_file():
            problems.append(f"{app.name}: missing tests/expected_output.txt")
    return problems


def main() -> int:
    pkgs = owned_packages()
    problems = [problem for pkg in pkgs for problem in check_package(pkg)] + check_examples()
    print("\n".join(problems) if problems else f"{len(pkgs)} packages: manifests, licences, notices and example suites verified")
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
