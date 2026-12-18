# AGENTS.md 🐦

**Osprey Flutter:** Flutter's framework ported to Osprey's Dart flavor (`@osprey/flutter`, `@osprey/flutter-test`, `go_router`, `url_launcher`, `window_size`), the upstream Dart packages they need, unchanged, four Flutter example apps and the unchanged Bookstore sample. It moved out of [osprey](https://github.com/Nimblesite/osprey), which keeps the Dart flavor itself (frontend, lowering and its tests).

## 🎯 What this repository promises
- 🧩 **Flutter's public API, verbatim** where the language allows; logic as close to upstream as possible. A difference is a plan item, never a silent rename
- 📜 **Licences to the letter and beyond.** Upstream files stay byte-identical (`verify-vendored-upstreams.mjs`); each port keeps Flutter's BSD notice and credits the authors in `NOTICE.md`
- ✅ **Upstream tests are the oracle.** Unmodified Flutter suites and Bookstore's own test, under GC and ARC
- 🧾 **Honest red.** A check that fails on the released compiler is in `scripts/known-failures.txt` with its issue. Once it passes, CI is red until the line goes ([FLUTTER-CHECKS])

## 🏗️ Workspace
- 📍 Released Osprey only: the compiler at `scripts/osprey-version`, `@osprey/native`, `graphics` and `json` from the registry (`scripts/packages/osprey.lock`), laid into gitignored folders. ❌ read or copy an osprey or osprey-native checkout; the iOS host is the one exception, through `OSPREY_NATIVE_SWIFT_HOST`
- 🎯 `make _help` first: `make _setup`, `make _lint`, `make _test` (`ONLY="go_router"`), `make _coverage`, `make _ci`
- 🐛 A compiler or Dart-frontend bug → an issue on [osprey](https://github.com/Nimblesite/osprey/issues) with a repro, plus a ledger line. ❌ work around it silently
- 🧾 Specs and plans: `docs/`. The Dart flavor's spec stays in osprey (spec 0057)
- 🚫📦 No build output in git. Media in Git LFS, without hooks: after `git push`, run `git lfs push origin <branch>`

## 🔒 Safety
- 1️⃣ Memory safety first, 0️⃣ tolerance: an ARC-only failure is a memory-safety bug until proven otherwise
- 🛑 Osprey never panics, aborts or exits: `Result` or a handled effect ([FAILURE-EXPLICIT])

## 🧪 Tests
- ✅ Many inputs, many assertions, end to end. Test before fix. ❌ weaken, skip or delete a test; ❌ add a line to the ledger to make CI green: a new failure is fixed or gets its issue first
- ⬆️ `scripts/coverage-thresholds.json` only goes up ([COVERAGE-RATCHET])
- 🚦 CI = Phase 1 Build & Cache + Analyze → Phase 2 Parallel Tests with coverage → Phase 3 Coverage Gate → one required `CI` check

## ✍️ Code
- 🐛 Duplication and dead code are bugs ([deslop](https://deslop.live/docs/for-ai/)). Vendored upstream code is excluded and never edited
- 📏 Files < 500 LOC, functions < 20 LOC in code we write

## 🤝 Workflow
- 🏷️ TMC names = repo + harness + number (`OspreyFlutterClaude1`)
- 🚢 Only the holder of the TMC lock `branch:<name>` pushes. ❌ subagents, linked worktrees, git hooks
- 🙅 Never commit as co-author
