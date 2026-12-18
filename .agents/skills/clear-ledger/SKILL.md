---
name: clear-ledger
description: "Works down scripts/known-failures.txt: picks a known failure, finds whether the port or the compiler is at fault, and fixes or files it. Use when the user says 'clear the ledger', 'what is red' or 'next Flutter item'."
---

# Clear the ledger 🧾

1. 📋 `make _test` and read the KNOWN lines; pick the one whose fix unblocks most (a compiler bug that breaks several checks first)
2. 🔍 Read its issue. Fixed in a newer released compiler? `/bump-osprey`
3. 🔧 The port's fault → fix it here, test first. The compiler's → a minimal repro on its osprey issue
4. 🗑️ Passing → delete its line in the same commit
