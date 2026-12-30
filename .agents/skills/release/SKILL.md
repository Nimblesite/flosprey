---
name: release
description: "Drives Flosprey to a live, verified release: PR to green, squash merge, hostile review against the last tag, sign-offs, tag, then tests of the published release that close the issues it fixed. Use when the user says 'release', 'ship', 'cut a release' or 'get a release live'."
---

# Release 📦

```
/submit-pr (captain, FREEZE, PR, race CI to green) → squash merge
   → /release-review → regressions? → fix → back to /submit-pr
                     → clean?       → sign-offs → tag → /verify-release
```

🛑 **A live tag is not a finished release.** Done = `/verify-release` has tested the published release and every candidate issue has its evidence. Red CI, a failed review or a broken release workflow is the next fix, not a stopping point.

🛑 **ILLEGAL release:** one shipping a known regression, or whose `/release-review` against the previous tag was skipped, partial, or run on any commit but the one tagged.

🛑 **NO RELEASE WITHOUT SIGN-OFFS ([RELEASE-SIGN-OFF]).** No merge and no tag until every agent working on this repository on TMC has sent `SIGN-OFF release <name> PASS @ <SHA>` after its own review of the diff. Always at least 2: with fewer agents, a pi (`zai/glm-5.4`) reviews and signs too, and the captain relays its verdict word for word.
- **All agents are the gate.** Signers, author and captain are responsible for every regression and every weakened check in that SHA: deleted, skipped or loosened tests, dropped assertions, lowered thresholds, lost proofs.
- One that gets out: every signer helps find it, pin it with a test and fix it before any other work, and the report names who signed.
- A new commit needs every sign-off again. `FAIL`, silence, an ACK or green CI is not one.
- Every finding ends in a fix SHA or a stated reason.
- A silent agent is pinged after 15 minutes; after 15 more it is marked `absent` and a pi signs in its place.
- The user names a commit to release → every step still runs on that commit.

## Steps

1. 🚀 **`/submit-pr`** when there is work to land. Nothing to land → acquire `captain:osprey-flutter` and broadcast the freeze. The captain keeps the lock through step 5; only the captain pushes
2. 🔀 **Squash merge on green:** `gh pr merge <pr> --squash --delete-branch`, then `git switch main && git pull --ff-only`. ❌ red, pending or skipped checks, ❌ admin overrides
3. 🕵️ **`/release-review`** of `main` HEAD against the last tag. A confirmed regression → branch, fix with a pinning test, back to 1. A website or README change since the last tag → `/flutter-brand-audit` too
4. 🏷️ **Tag:** CI green on the exact commit, every sign-off on it. Bump from `gh release view --json tagName -q .tagName` (minor for features, patch for fixes), `git tag -a vX.Y.Z <SHA> -m "Release vX.Y.Z" && git push origin vX.Y.Z`. Where tags can't be pushed, such as a cloud session, start the same workflow instead; it makes the tag after its checks ([RELEASE-DISPATCH]): `gh api -X POST repos/Nimblesite/flosprey/actions/workflows/release.yml/dispatches -f ref=main -f 'inputs[tag]=vX.Y.Z'`, while `main` is still the signed-off commit. Watch `release.yml` to green
5. 🔓 **Unlock:** release the lock, broadcast "RELEASE[flosprey] vX.Y.Z live @ <SHA>. Pushes open, branch off main."
6. ✅ **`/verify-release`**

📦 The packages are not in the registry yet: it does not accept `dart_sources` (plan [PORT-PUBLISH]). The release is the tagged source plus the website.

**Report:** tag, SHA, release URL, sign-offs (name, SHA), review verdict, what was tested on the published release with counts, issues closed, issues still open and why. 
🛑 **A skipped step is run, not reported.** Found out after the tag that a review, sign-off or test was missed → run it at once on the published release, fix what it finds in a patch release, then write the report. ❌ "skipped" or "not run" as a caveat for anything this machine can do.
