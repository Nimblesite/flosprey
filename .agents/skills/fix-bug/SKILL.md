---
name: fix-bug
description: "Fixes a Flutter port bug test-first. Use when the user reports a bug, a wrong layout or something broken."
---

# Fix a bug 🐛

1. 🔍 Reproduce on the released compiler. Does stock Flutter behave differently? That is the expected result
2. 🧭 The port, or the compiler? The same failure in a ten-line Dart program → issue on `Nimblesite/osprey`, ledger line here
3. 🧪 Add the case to the nearest suite (`flutter/tests`, an app's `tests/driver.ospml`) and see it fail
4. 🔧 Fix with the smallest diff in the port, never in vendored code. 🟢 `make _test ONLY="<name>"`
5. 📋 Report cause, fix and test
