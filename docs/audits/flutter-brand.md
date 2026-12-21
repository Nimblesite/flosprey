# Flutter brand and licence audit

[BRAND-FLUTTER] Run with [`/flutter-brand-audit`](../../.agents/skills/flutter-brand-audit/SKILL.md) on 21 December 2026, on branch `wonderous-upstream`. The audit checked the [Flutter Terms of Service](https://docs.flutter.dev/tos), the [brand guidelines](https://docs.flutter.dev/brand), [Representing the Flutter brand](https://flutter.dev/brand), the [Flutter LICENSE](https://github.com/flutter/flutter/blob/master/LICENSE) and every licence in this repository. It covered the website first, then the README and docs, then the code, app UI and builds. `scripts/check-brand.sh` now gates the mechanical rules in `make _lint`, and `scripts/tests/check-brand-test.sh` proves that each rule fails.

🔴 violation · 🟠 risk · 🟡 style · ✅ passes

## Website and README

| | Finding | Rule | Fix |
|---|---|---|---|
| 🔴 | The calculator, counter, stopwatch and to-do screenshots showed app bars titled "Flutter Calculator (Osprey Dart)" and so on. The iOS back label also read "◀ Flutter wonderous" and similar. | The mark may not be part of our product names ([brand](https://docs.flutter.dev/brand)) | Renamed the app titles, iOS display names and bundle IDs in b741ac3. 🚧 The four screenshots and [captures.md](../../src/website/captures.md) are being re-captured from that build |
| 🔴 | `index.html` was titled "Porting the Flutter™ framework to Osprey". | The mark may not be the primary element of a page or its title | Now titled "Framework port for Osprey · From widgets to native code" |
| 🔴 | The README header hotlinked the Flutter logo from docs.flutter.dev, beside the Osprey logo and linked to flutter.dev. | The logo may not be used with our name, linked to other logos or made primary ([flutter.dev/brand](https://flutter.dev/brand)) | Logo removed |
| 🔴 | The README hero named the product "Osprey Flutter", used "Flutter's" twice and used a navy-to-blue gradient close to Flutter Navy and Blue. | Product names, possessives, trade dress | Hero now reads "Framework port for Osprey", with "the Flutter™ framework" in the site palette |
| 🔴 | The README notice was not the required text and had no ™. | ™ and the standard notice at the first use | Standard notice and ™ added at the first mention |
| 🔴 | The README used "Flutter's" six times, plus "Google's real Flutter SDK" and "Osprey Flutter". | Adjective only, no possessive, no Google+Flutter unit | Rewritten ("the Flutter framework's layers", "the stock Flutter SDK") |
| ✅ | Website pages carry the standard notice and ™ at the first mention. Credits link MIT, OFL and BSD. Every image and video is an Osprey capture, recorded in [captures.md](../../src/website/captures.md) and checked by hash. There is no Flutter logo or Dash. The Wonderous screenshots and both videos show no Flutter-named UI. | | |
| 🟡 | The site palette (`--blue #075ADA`, `--sky #66D9FF`) is in the same blue family as Flutter Blue `#0553B1` and Sky `#027DFD`, but uses none of their values. | Trade dress | Kept |

## Docs

| | Finding | Fix |
|---|---|---|
| 🔴 | `docs/benchmarks/README.md` said "Osprey Flutter is not affiliated with … Flutter or Google": a product name, no ™, and not the required notice. | Fixed in its generator, `scripts/bench/bench.py`, and in the generated page |
| 🟠 | About 45 uses of "Flutter's" were in the specs, plans, package READMEs and NOTICEs, `osprey.toml` summaries, `AGENTS.md` and skills. "Osprey Flutter" was in a package summary, the stock-SDK banner and a CI comment. | Rewritten as "the Flutter SDK's" or "the Flutter framework"; the gate now fails on both patterns |
| 🟡 | Internal docs still use "stock Flutter" and "Flutter 3.47.4" as nouns. | Left as factual version references. Public pages use "the Flutter SDK". |

## Code, app UI and builds

| | Finding | Fix |
|---|---|---|
| 🔴 | The macOS host's default window title was "Osprey Flutter" (`src/osprey/hosts/ferroui/native/macos.m`). Make targets titled windows "Flutter calculator (FerroUI C ABI)" and similar. | The host now uses "Osprey". Windows are titled by app name. |
| 🔴 | iOS used `CFBundleDisplayName` "Flutter <app>" and bundle ID `org.ospreylang.flutter<app>`. | Now "Calculator" and `org.ospreylang.examples.calculator`, and the same pattern for each app (`scripts/mobile/flutter-ios.sh`) |
| ✅ | **BSD-3-Clause:** every ported file keeps `Copyright 2014 The Flutter Authors` (2013 for the engine) and marks its changes. Each package that carries Flutter code ships `LICENSES/` with the BSD text and `PATENT_GRANT`, plus a `NOTICE.md`. Vendored `lib/` trees are byte-identical (`verify-vendored-upstreams.mjs`). | |
| ✅ | **Third party:** `material_color_utilities` and `window_size` (Apache-2.0) keep their licence and NOTICE. The Wonderous code and art keep gskinner's MIT notice in [NOTICE.md](../../src/osprey/examples/flutter_wonderous/NOTICE.md), without upstream's "in partnership with the Flutter team" claim. [OFL.txt](../../src/osprey/examples/flutter_wonderous/assets/fonts/OFL.txt) covers all eight bundled fonts with their Reserved Font Names. Roboto and Material Icons (Apache-2.0) are copied from the local SDK at build time and never committed. | |
| ✅ | `FlutterLogo` appears only in Flutter's own vendored tests. No app, page or capture renders it. | |
| 🟠 | No binaries are distributed: `release.yml` publishes release notes only. If an app is ever shipped (a release asset or a store build), its bundle must include the BSD, MIT, OFL and Apache-2.0 texts. | Rule recorded in the skill |

## Decisions for the owner

These are not changed: each one is outward-facing or hard to reverse.

1. 🟠 **Repository name `osprey-flutter`.** It builds the mark into our project's name, which the brand guidelines forbid. Recommendation: rename the GitHub repository to a name without the mark. GitHub redirects the old URLs.
2. 🟠 **Registry packages `@osprey/flutter` and `@osprey/flutter-test`.** They mirror the upstream package `flutter`, so `package:flutter/...` imports resolve unchanged. That is a technical, nominative use, but it is still a published name containing the mark. Recommendation: keep it while API compatibility needs it, and say so in each package README.
3. 🟡 **Internal identifiers** (`flutter_calculator` folders, `flutter_ferroui_*` namespaces, `FlutterSceneDelegate`) are never shown to users. Recommendation: leave them.
4. 🟠 **Benchmark screenshots** in `docs/benchmarks/` are frames rendered by the stock Flutter SDK, and the README links to them. The website rule in `AGENTS.md` bans such images on the website, but these are evidence for a comparison method in docs. Recommendation: keep them out of `src/website/`, as now.
