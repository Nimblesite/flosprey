---
trigger: glob
description: "Suites and the ledger"
globs: "**/tests/**, scripts/**"
paths:
  - "**/tests/**"
  - "scripts/**"
---

# Suites and the ledger

- A suite's `expected_output.txt` changes only with its assertions; GC and ARC must both print it, ARC with zero live objects
- `scripts/known-failures.txt`: one line per failing check, with its issue. Delete lines; add one only with a filed issue
- Upstream Flutter tests run unmodified from `flutter_test/tests`; ❌ adapt a test to the port
- CI pins each action to a commit SHA with its version in a comment
