---
name: release
description: "Tags a GitHub release of Flosprey. Use when the user says 'release' or 'ship'."
---

# Release 📦

🛑 **NO RELEASE WITHOUT OFFICIAL SIGN-OFFS ([RELEASE-SIGN-OFF]).** No merge and no tag until **every agent currently working on this repository on TMC** has officially signed off. **Always at least 2 sign-offs:** with fewer than 2 agents, at least one pi (`zai/glm-5.4`) must review and sign off as well.
- A sign-off is `SIGN-OFF release <name> PASS @ <SHA>` on TMC, after that agent's own review of the diff, including any UI it changes. The captain relays a pi's verdict word for word.
- **All agents are the gate.** Whoever signs off is officially RESPONSIBLE, together with the author and the captain, for every regression and every weakened verification in that SHA: deleted, skipped or loosened tests, dropped assertions, lowered thresholds, lost proofs. So check for both before signing; the sign-off says you did.
- One that gets out: every signer helps find it, pin it with a test and fix it before any other work, and the release report names who signed.
- It counts only for that SHA: a new commit needs every sign-off again. `FAIL`, silence, an ACK or green CI is not a sign-off.
- Every review finding ends in a fix SHA or a stated reason, never ignored. The captain lists the sign-offs in the release report.
- A silent agent is pinged after 15 minutes; after 15 more it is marked `absent` and a pi reviews and signs off in its place.

1. ✅ `main` is green on the commit. Review the diff since the last tag: no dropped assertion, no new ledger line without an issue
2. 🏷️ With every sign-off ([RELEASE-SIGN-OFF]) on that commit, tag `vX.Y.Z` there and push the tag; `release.yml` creates the release with generated notes
3. 📦 The packages are not in the registry yet: it does not accept `dart_sources` (plan [PORT-PUBLISH])
