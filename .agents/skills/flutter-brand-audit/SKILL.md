---
name: flutter-brand-audit
description: Strict audit of the Flutter trademark, Terms of Service, brand guidelines and every licence this repo ships under. Website first, then README and docs, then code, app UI and assets. Fixes what it finds. Use when the user says 'brand audit', 'licence audit', 'trademark check' or 'are we infringing', before any website or README change ships, and from /release.
---

# Flutter brand & licence audit ⚖️

🎯 **Strict.** Anything these sources don't expressly permit counts as a finding. When you're unsure, take the reading that uses the mark less, and fix it. Read the sources fresh every run; they change:
- 📜 [Flutter Terms of Service](https://docs.flutter.dev/tos): the name and logo are Google's trademarks. They are licensed only under the brand guidelines and are *not* covered by the site's CC-BY 4.0.
- 🏷️ [Flutter Brand Guidelines](https://docs.flutter.dev/brand) and [Representing the Flutter brand](https://flutter.dev/brand).
- ⚖️ [Flutter LICENSE (BSD-3-Clause)](https://github.com/flutter/flutter/blob/master/LICENSE), plus every LICENSE and NOTICE.md under `src/`.
- 🏠 `AGENTS.md` → *Flutter Licensing* and *Website*.

## 1. 🔎 Gate first
Run `bash scripts/check-brand.sh` (also run by `make _lint`). It is only the floor, the patterns a machine can catch. Every step below still applies.

## 2. 🌐 Website (`src/website/`) and README.md: the public face, strictest
Read each page as a stranger would. Each line below is a finding if broken.
- ™ **Mark:** the first or most prominent "Flutter" carries ™, never ®. Next to it is this notice, verbatim: *"Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC."*
- 🔤 **Adjective only.** "Flutter" is followed by a generic noun ("the Flutter™ SDK", "Flutter framework"). It is never a noun or verb, never plural, never possessive (no "Flutter's"). Write "the Flutter SDK's" instead.
- 🚫 **Not our name.** No product, package display name, app title, home-screen label, page title, masthead, heading, domain or social handle uses "Flutter" ("Osprey Flutter", "Flutter Calculator", "Flutter wonderous"). The mark is never the primary element of a page: not the `<title>`, `<h1>` or masthead.
- 🖼️ **No Flutter logo or Dash**, hotlinked or local, in pages, READMEs, app UI (`FlutterLogo`) or screenshots. The logo never sits beside, links to or locks up with Osprey's or anyone else's mark. "Build with Flutter" lockups are for apps built *with the Flutter SDK*, so never here.
- 🤝 **No endorsement.** Nothing implies Google, the Flutter Authors or gskinner sponsor, endorse, partner or certify. No "official", no "Google Flutter"/"Google's Flutter", no reuse of upstream's "in partnership with the Flutter team". BSD-3 clause 3: Google's and contributors' names never promote us, so comparisons and benchmarks state facts only, with method and numbers.
- 🎨 **No trade dress.** No Flutter brand colours as our identity (Navy `#042B59`, Blue `#0553B1`, Sky `#027DFD`) and no Flutter typography mimicry.
- 📸 **Media are ours.** Every screenshot, poster and video is rendered by an Osprey binary through FerroUI (`captures.md` + `captures.sha256`), never by stock Flutter. Look at every image: the app's own UI and the OS chrome (title bars, back-to-app labels, home-screen names) must show no Flutter-named product.
- 🔗 **Credits reachable:** Wonderous (MIT © 2022 gskinner.com), OFL fonts and the BSD framework licence are linked from every page, and the links resolve.

## 3. 📚 Docs (`docs/`, package READMEs and NOTICEs, `osprey.toml` summaries, skills, `AGENTS.md`)
The same word rules as the website. The README hero SVG counts as a page. Generated docs (`docs/benchmarks/macos.md`, `ios.md`) are fixed in their generator (`scripts/bench/bench.py`).

## 4. 🧑‍💻 Code, app UI and builds
- 🏷️ App titles, `AppBar` text, window titles, `CFBundleName`/`CFBundleDisplayName` and bundle IDs (`scripts/mobile/`, `scripts/desktop/`, `Makefile`) carry no "Flutter"-named product.
- 📜 **BSD-3-Clause:** every ported file keeps `Copyright 2014 The Flutter Authors` (`2013` for the engine) and points to `LICENSES/`. Every package that carries Flutter-derived code ships `LICENSES/Flutter-BSD-3-Clause.txt`, `Flutter-PATENT_GRANT.txt` and a `NOTICE.md`. A binary we distribute (a release asset or a store build) reproduces the notice in its bundle or docs.
- 🧾 **Third-party:** each vendored package keeps its own LICENSE byte for byte (`verify-vendored-upstreams.mjs`). Apache-2.0 code (`material_color_utilities`, `window_size`) keeps its NOTICE and marks changes. Wonderous code and art stay under gskinner's MIT notice in `NOTICE.md`. Fonts keep their copyright and OFL 1.1 text in `OFL.txt`, which covers every bundled `.ttf`, with Reserved Font Names unaltered. Material Icons and Roboto (Apache-2.0) never get committed.
- 🚫 Never edit vendored upstream bytes to "fix" a mark. Upstream text such as `FlutterLogo` in an upstream test or "Flutter Demo" in `flutter create`'s sample is Flutter's own BSD code, fine where it is. It never appears in our media or pages.

## 5. 🛠️ Fix, gate, report
1. Fix every finding at its source: generator, app string or capture. Media that show a violation are re-captured from the fixed Osprey build, and `captures.md` and `captures.sha256` are updated.
2. Anything that can't be fixed in this repo goes to the user as a **decision**, with a recommendation: renaming the GitHub repo, a registry package name such as `@osprey/flosprey` or a published URL.
3. When a new pattern can be caught mechanically, add it to `scripts/check-brand.sh`.
4. Write `docs/audits/flutter-brand.md`. Each finding gets the rule it breaks (with a source link), `file:line`, severity (🔴 violation, 🟠 risk, 🟡 style) and its fix or decision. Commit only explicit paths.
