---
name: bump-osprey
description: "Moves this repository to a newer released Osprey compiler or package and fixes what changed. Use when the user says 'bump osprey' or a new Osprey release is out."
---

# Bump Osprey ⬆️

1. 🏷️ Read the release notes: `gh release view --repo Nimblesite/osprey`
2. 📌 Set `scripts/osprey-version` and its `.sha256` digests from the release; relock `scripts/packages/osprey.lock` for newer `native`, `graphics`, `json`
3. 🧪 `make _ci`. A FIXED line → delete it. A new FAIL → fix the port, or file the compiler bug and stay on the old version
4. 📋 Report versions, fixed lines and new issues
