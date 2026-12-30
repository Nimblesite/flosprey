---
name: release-review
description: "Hostile review of main HEAD (or this branch) against the last release tag: hunts regressions, memory-safety holes, weakened tests and gates, and attacks each behaviour change. Use for 'release review', 'adversarial review' or 'regression review', and at step 3 of /release."
---

# Release Review 🕵️

🔄 **[TMC-SYNC](../../../AGENTS.md):** read TMC every 5 minutes; joining mid-way → read the captain's plan, claim an `open:` job, start now.

Assume the release is broken and prove where. A clean verdict needs evidence for every file, not an absence of findings.

1. 📊 `git fetch --tags && git diff <last tag>...HEAD --stat`. Read **every** changed file beside its old version, riskiest first: `src/osprey/hosts/`, `rendering.dart`, `widgets.dart`, `scripts/test.py`, `.github/workflows/`, goldens. ❌ sampling
2. 🔒 Memory safety first: GC against ARC, the C host (bounds, bitmap formats, lost captures), no panic or silent fallback ([FAILURE-EXPLICIT])
3. 🚨 Every removed guard, error path, default or `Result` is a suspect until a run shows it safe. A public API that no longer matches the Flutter SDK's is a finding
4. 🧪 Weakened proof is a regression: deleted, skipped or hollow tests, dropped assertions, a golden loosened or recorded from our own output, a line added to `scripts/known-failures.txt` or `scripts/proof-guard/allow.txt`, a lowered `coverage-thresholds.json`, raised timeouts, new `if:` skips
5. 📜 Licences: vendored files byte-identical, notices kept, no wording that implies Flutter or Google endorses this
6. ⚔️ **Attack every behaviour change** with a repro (empty, huge, unicode, right-to-left, unbounded, off by one) and run it, beside the last release where behaviour should match. ❌ full CI
7. ✅ Confirm each finding: input → wrong output, with the command. Unproven → keep attacking or drop it
8. 📋 Report severity first, each with its repro, plus the list of files read. A confirmed regression blocks the release
