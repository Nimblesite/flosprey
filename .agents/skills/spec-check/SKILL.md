---
name: spec-check
description: "Finds disagreements between specs, plans, code, tests and READMEs, then brings them into line. Use when the user says 'check specs', 'spec audit' or 'verify specs'."
---

# Spec check 📐

1. 🧾 Collect the IDs cited here (`git grep -oE '\[[A-Z]+(-[A-Z0-9]+)+\]'`). Each resolves to `docs/specs/` or to [osprey's specs](https://github.com/Nimblesite/osprey/tree/main/docs/specs)
2. 📚 `README.md`, package READMEs, `docs/specs/flosprey.md`, `docs/plans/flosprey.md` and the code agree
3. ✅ Every requirement has a test. Finished plan items are checked or removed
4. ⚔️ Fix the stale side; compiler/language changes go to `Nimblesite/osprey`
5. 📋 Report each mismatch and its fix
