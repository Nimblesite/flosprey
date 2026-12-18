---
trigger: glob
description: "CI, scripts and make targets"
globs: ".github/**, Makefile, scripts/**"
paths:
  - ".github/**"
  - "Makefile"
  - "scripts/**"
---

# CI, scripts and make targets

- Three distinct phases, each once: Phase 1 Build + Analyze + Cache -> Phase 2 Parallel Tests with coverage (on cached build) -> Phase 3 Coverage checks. `CI` is the one required check and needs every job across all phases
- 🔐 Pin each action to a commit SHA with its version in a comment. Pull requests get `contents: read` only
- Pin tools in one place: the compiler (`scripts/osprey-version`), `osprey-pkg` (`scripts/osprey-pkg-version`), deslop (`scripts/install-deslop.sh`), each download verified against its SHA-256
- Cache toolchains, registry packages, vendored upstream trees, deslop, and Stock Flutter SDK/pub cache so total CI stays between 5 and 20 minutes
- A gate is worth having only if it fails: each ledger, coverage, and CI contract gate has failing cases in `scripts/test_scripts.py`
- Public Make targets are app launchers; maintenance targets start with `_` and carry a `##` line for `make _help`
