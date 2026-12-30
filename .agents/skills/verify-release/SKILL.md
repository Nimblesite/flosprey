---
name: verify-release
description: "After a Flosprey release goes live, tests the PUBLISHED release and the live website, logs the evidence on each issue it may have fixed, and closes only those that pass. Use after a release, or when the user says 'verify the release', 'close fixed issues' or 'check issues against the release'."
---

# Verify Release ✅

Issues close only on evidence from the **published** release. A working tree, a branch build or green CI proves nothing here.

## 1. Fetch it and prove what you are testing

In a new, empty scratch directory:

```sh
V=$(gh release view --json tagName -q .tagName); R=<this checkout>
curl -fsSL "https://github.com/Nimblesite/flosprey/archive/refs/tags/$V.tar.gz" -o release.tar.gz
mkdir src && tar -xzf release.tar.gz -C src --strip-components 1 && cd src
git init -q && git config core.hooksPath /dev/null
git -c filter.lfs.process= -c filter.lfs.clean=cat add -A -f
[ "$(git write-tree)" = "$(git -C "$R" rev-parse "$V^{tree}")" ] || echo "🛑 not the tag: stop and report"
```

- GitHub's archive holds Git LFS **pointers**, not the media. Commit, run `git lfs install --local --skip-repo`, set `lfs.storage` to `$R/.git/lfs`, run `git lfs checkout`, then check every file's SHA-256 against its pointer (`git lfs ls-files -l`)
- The compiler is the one `scripts/osprey-compiler.sh` fetches at `scripts/osprey-version`, by absolute path, never `osprey` from `PATH`

## 2. Test it

Run these at the same time, from the extracted release:

| What | Command |
| --- | --- |
| Suites under GC and ARC, then coverage | `python3 scripts/test.py --compiler <BIN> --group suites --coverage-dir target/coverage && python3 scripts/coverage.py` |
| Unmodified Flutter suites | `python3 scripts/test.py --compiler <BIN> --group upstream` |
| Compiler checks | `python3 scripts/test.py --compiler <BIN> --group checks` |
| Native host (macOS) | `make _host`, then `cd scripts && python3 -m unittest test_scripts` |
| Pixels against stock Flutter (macOS) | `make _stock-flutter-fidelity` when `target/fidelity` has no reference frames for these fixtures, then `make _fidelity` |
| iOS Simulator apps | `BUILD_ONLY=1 make counter-ios`, and the other `*-ios` targets |
| The live playground, headless | `scripts/install-playwright.sh target/playwright`, then `NODE_PATH=$PWD/target/playwright/node_modules PLAYWRIGHT_EXECUTABLE=<Chrome> bash scripts/tests/playground.sh https://flosprey.dev/playground.html` |

First compare a few of the website's files with the release's `src/website`. Only the `?v=` stamps the build adds may differ: later pushes to `main` redeploy the site, and then it is no longer this release.

Every row runs, whatever the diff touched. A failure is a regression: file it, and it goes into the next `/release`.

## 3. Test each candidate issue

Candidates: every open issue, plus those named in PRs and commits since the previous tag. For each one:

- Follow its own steps and "done when" on the extracted release, with variants (other sizes, GC and ARC)
- Confirm the pinning test is in the tag. None → the fix is not verified: write the test, land it, leave the issue open

## 4. Log the evidence, then close or keep

- `gh issue comment <n> --body-file <file>`, pass or fail: version and SHA, OS, exact commands, observed output, verdict (✅ fixed in X.Y.Z / 🔴 not fixed in X.Y.Z), and what was not tested
- ✅ `gh issue close <n> --reason completed` only when every step passed
- 🔴 Keep it open; add `regression` if it was said to be fixed
- ❌ closing by PR keyword, without evidence, or from a branch build
- 🧹 Tick or remove in `docs/plans/` what passed on the release

## 5. Clean up

Delete the scratch directory and stop what you started. Report: version, SHA, counts for each row of step 2, issues closed, issues still open with the reason.
