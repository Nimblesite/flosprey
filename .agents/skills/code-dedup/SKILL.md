---
name: code-dedup
description: "Finds duplicated and dead code with deslop, then merges or deletes the worst. Use when the user says 'deduplicate', 'find duplicates', 'remove dead code' or 'DRY up'."
---

# Code dedup 🧹

1. 🔎 Run `target/bin/deslop .` and inspect `target/deslop-report.txt` ([docs](https://deslop.live/docs/for-ai/))
2. ⚖️ Merge real duplication in owned code; leave vendored upstream files byte-identical and preserve the Flutter SDK's verbatim public API
3. 🗑️ Delete dead code, unused exports and stale files immediately
4. ⬇️ Lower `max_duplication_percent` in `.deslop.toml` to the new ceiling
5. 🟢 `make _ci` stays green
