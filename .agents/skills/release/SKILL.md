---
name: release
description: "Tags a GitHub release of osprey-flutter. Use when the user says 'release' or 'ship'."
---

# Release 📦

1. ✅ `main` is green on the commit. Review the diff since the last tag: no dropped assertion, no new ledger line without an issue
2. 🏷️ Tag `vX.Y.Z` there and push the tag; `release.yml` creates the release with generated notes
3. 📦 The packages are not in the registry yet: it does not accept `dart_sources` (plan [PORT-PUBLISH])
