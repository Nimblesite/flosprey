---
name: submit-pr
description: "Takes push captaincy on TMC, pushes the branch, opens or updates its PR, and races CI locally until green. Use when the user asks to submit, create or open a PR."
---

# Submit a PR 🚀

1. 🔒 Check `captain:osprey-flutter` and `branch:<name>` locks on TMC; only the captain pushes
2. 🚦 Run `make _ci` locally before/while CI runs; fix every red at its root in one push
3. 📝 Never from `main`; title = the change; body = what, why, how tested, spec IDs; ❌ closing keywords (issues close only after verifying a release)
4. 👀 `gh pr checks --watch`. Red → fix the cause, ❌ rerun a flake or weaken a gate
5. 🟢 All checks green → broadcast on TMC and release locks (outside a release)
