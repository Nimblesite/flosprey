# Flutter brand and licence audit

[BRAND-FLUTTER] Run with [`/flutter-brand-audit`](../../.agents/skills/flutter-brand-audit/SKILL.md) on 21 December 2026, on branch `wonderous-upstream`. The audit checked the [Flutter Terms of Service](https://docs.flutter.dev/tos), the [brand guidelines](https://docs.flutter.dev/brand), [Representing the Flutter brand](https://flutter.dev/brand), the [Flutter LICENSE](https://github.com/flutter/flutter/blob/master/LICENSE) and every licence in this repository. It covered the website first, then the README and docs, then the code, app UI and builds. `scripts/check-brand.sh` now gates the mechanical rules in `make _lint`, and `scripts/tests/check-brand-test.sh` proves that each rule fails.

🔴 violation · 🟠 risk · 🟡 style · ✅ passes

## Website and README

| | Finding | Rule | Fix |
|---|---|---|---|
| 🔴 | The calculator, counter, stopwatch and to-do screenshots showed app bars titled "Flutter Calculator (Osprey Dart)" and so on. The iOS back label also read "◀ Flutter wonderous" and similar. | The mark may not be part of our product names ([brand](https://docs.flutter.dev/brand)) | Renamed the app titles, iOS display names and bundle IDs in b741ac3. Verified all 13 screenshots and both recordings against the renamed builds in 56828fe. See [the capture record](../../src/website/captures.md). |
| 🔴 | `index.html` was titled "Porting the Flutter™ framework to Osprey". | The mark may not be the primary element of a page or its title | Now titled "Flosprey" |
| 🔴 | The README header hotlinked the Flutter logo from docs.flutter.dev, beside the Osprey logo and linked to flutter.dev. | The logo may not be used with our name, linked to other logos or made primary ([flutter.dev/brand](https://flutter.dev/brand)) | Logo removed |
| 🔴 | The README hero combined both marks in one name, used the framework name twice as a possessive and had a navy-to-blue gradient close to Flutter Navy and Blue. | Product names, possessives, trade dress | Hero now reads "Flosprey", with "the Flutter™ framework" in the site palette |
| 🔴 | The README notice was not the required text and had no ™. | ™ and the standard notice at the first use | Standard notice and ™ added at the first mention |
| 🔴 | The README used six possessives and two combined names. | Adjective only, no possessive, no Google+Flutter unit | Rewritten ("the Flutter framework's layers", "the stock Flutter SDK") |
| ✅ | Website pages carry the standard notice and ™ at the first mention. Credits link MIT, OFL and BSD. Every app image and video is an Osprey capture, recorded in [captures.md](../../src/website/captures.md) and checked by hash. There is no Flutter logo or Dash. The Wonderous screenshots and both videos show no Flutter-named UI. | | |
| 🟡 | The site palette (`--blue #075ADA`, `--sky #66D9FF`) is in the same blue family as Flutter Blue `#0553B1` and Sky `#027DFD`, but uses none of their values. | Trade dress | Kept |

## Docs

| | Finding | Fix |
|---|---|---|
| 🔴 | `docs/benchmarks/README.md` used a combined product name and lacked the required attribution. | Fixed in its generator, `scripts/bench/bench.py`, and in the generated page |
| 🟠 | Possessive uses of the mark were in the specs, plans, package READMEs and NOTICEs, `osprey.toml` summaries, `AGENTS.md` and skills. The combined name was in a package summary, the stock-SDK banner and a CI comment. | Rewritten as "the Flutter SDK's" or "the Flutter framework"; the gate now fails on both patterns |
| 🟡 | Internal docs still use "stock Flutter" and "Flutter 3.47.4" as nouns. | Left as factual version references. Public pages use "the Flutter SDK". |

## Code, app UI and builds

| | Finding | Fix |
|---|---|---|
| 🔴 | The macOS host's default window title combined the two marks (`src/osprey/hosts/ferroui/native/macos.m`). Make targets titled windows "Flutter calculator (FerroUI C ABI)" and similar. | The host now uses "Osprey". Windows are titled by app name. |
| 🔴 | iOS used `CFBundleDisplayName` "Flutter <app>" and bundle ID `org.ospreylang.flutter<app>`. | Now "Calculator" and `org.ospreylang.examples.calculator`, and the same pattern for each app (`scripts/mobile/flosprey-ios.sh`) |
| ✅ | **BSD-3-Clause:** every ported file keeps `Copyright 2014 The Flutter Authors` (2013 for the engine) and marks its changes. Each package that carries Flutter code ships `LICENSES/` with the BSD text and `PATENT_GRANT`, plus a `NOTICE.md`. Vendored `lib/` trees are byte-identical (`verify-vendored-upstreams.mjs`). | |
| ✅ | **Third party:** `material_color_utilities` and `window_size` (Apache-2.0) keep their licence and NOTICE. The Wonderous code and art keep gskinner's MIT notice in [NOTICE.md](../../src/osprey/examples/flosprey_wonderous/NOTICE.md), without upstream's "in partnership with the Flutter team" claim. [OFL.txt](../../src/osprey/examples/flosprey_wonderous/assets/fonts/OFL.txt) covers all eight bundled fonts with their Reserved Font Names. Roboto and Material Icons (Apache-2.0) are copied from the local SDK at build time and never committed. | |
| ✅ | The upstream logo widget is present in the vendored tests. No app, page or capture renders it. | |
| ✅ | The Wonderous WebAssembly demo is distributed with the project and upstream licence texts, attribution, and patent grant in the website credits. | See [credits](../../src/website/credits.html). |

## Flosprey rebrand

| Finding | Change |
|---|---|
| The former project name used the upstream mark in the repository and package names. | The repository and website use **Flosprey**. The owned manifests use `@osprey/flosprey` and `@osprey/flosprey-test`. |
| The port must compile code written for upstream public APIs. | The port retains upstream API names, including `package:flutter/…` and `package:flutter_test/…`. The vendored libraries, tests, assets, fonts and upstream licence texts moved without byte changes. |
| Comparison fixtures include images rendered by the stock SDK. | The benchmark evidence remains in repository documentation. The website screenshot and video checks allow only the recorded Osprey captures. |

## Wonderous licence and name (second run, 21 December 2026)

Sources read fresh: the [Wonderous LICENSE](https://github.com/gskinnerTeam/flutter-wonderous-app/blob/main/LICENSE) (MIT, © 2022 gskinner.com), the [Wonderous page](https://flutter.gskinner.com/wonderous/), the upstream README, and the upstream About copy in [`app_en.arb` at 90f5dc3](https://github.com/gskinnerTeam/flutter-wonderous-app/blob/90f5dc37cc6c25fdb03dc1ec35414dacc0e01767/lib/l10n/app_en.arb) (`homeMenuAboutPhotography`: "Photography from Unsplash").

| | Finding | Rule | Fix |
|---|---|---|---|
| ✅ | The MIT notice is reproduced in full in [NOTICE.md](../../src/osprey/examples/flosprey_wonderous/NOTICE.md) and on [credits.html#wonderous](../../src/website/credits.html), which every page links. The WebAssembly build is the only Wonderous binary we distribute. Release assets carry none. Ported source files keep gskinner's copyright line. | MIT: "The above copyright notice and this permission notice shall be included in all copies or substantial portions" | |
| 🟠 | The wonder photographs (`assets/images/*/2.0x/photo-*.jpg`) are Unsplash photography. Upstream credits them in its About screen, but we credited only gskinner. | Credit third-party content as upstream does | Credited Unsplash and linked the [Unsplash License](https://unsplash.com/license) in NOTICE.md, `scripts/website-credits.sh` (and the regenerated credits.html) and the README licences. `check-brand.sh` now fails if NOTICE.md drops the credit. |
| 🟠 | `wonderous.html` was titled and headed "Wonderous", and its lead said "this Wonderous app" without naming gskinner. The `index.html` section and the README heading did not say we are independent of gskinner. MIT licenses copyright, not the app's name, so the name may only describe what we ported. | No endorsement or affiliation implied (skill §2; MIT grants no trademark rights) | The headings now read "Wonderous port" and the text says "our port of Wonderous by gskinner" plus "The port is independent of gskinner". `check-brand.sh` fails any page or README whose `<h1>` or `<h2>` names Wonderous without that statement. |
| 🟠 | `docs/assets/wonderous.{png,mp4}` in the README had no capture record or hash. The images show only Osprey UI, but their origin couldn't be verified. | Media are ours, recorded in `captures.md` + `captures.sha256` | Deleted. The README, spec and plan now use the hash-recorded `src/website/screens/` captures. |
| 🟠 | `benchmarks.html` said "official Flutter SDK samples". | No "official" | "sample apps from the Flutter SDK" (the `flutter create` app and two API examples) |
| 🟡 | `docs/benchmarks/README.md` labelled the SDK side "Flutter" (a noun) in its tables (`scripts/bench/bench.py:252,257`). | Adjective only | Now "Flutter SDK" in the generator and the generated page (53c02de), matching `benchmarks.html` |
| 🟡 | Locally built iOS and macOS apps are labelled "Wonderous" (`scripts/mobile/flosprey-ios.sh` title, bundle ID `org.ospreylang.examples.wonderous`). | Name use | Kept. These builds are made on the user's own machine and never distributed. Renaming the bundle ID would invalidate the recorded capture hashes. |
| 🔴 | After the Wonderous panel was removed (9b0eda7), the home page ran the live port at the top with its only credit in the footer. | MIT notice and credit beside the work; no implied affiliation | A credit line in the hero intro now names Wonderous by gskinner, © 2022 gskinner.com (MIT), Unsplash and the OFL fonts, and says the port is independent of gskinner. `check-brand.sh` fails any page with `data-wonderous-wasm` that lacks this credit. The iOS videos and their posters are off the site and out of the capture record. |

### Do we need to rename to "Wondrous For Flosprey"? No.

- The MIT licence does not ask for a rename. Its only condition is the notice, which we meet. It grants no rights in the name either way.
- gskinner holds no registered "Wonderous" mark that we found. US registration [6195396](https://tsdr.uspto.gov/statusview/sn90004557) WONDEROUS belongs to Illustrated Syndicate, LLC and covers only "downloadable electronic publications in the nature of graphic novels and comic books" (class 9). gskinner's App Store use still gives it common-law rights in the app name.
- "Wondrous" is worse: US application [98610765](https://tsdr.uspto.gov/statusview/sn98610765) WONDROUS (Wondrous Foundation, Inc. / Wondrous Games, Inc.) covers online computer games (class 41) and the development of video and computer games (class 42). The misspelling would also hide where the code and art come from, which the attribution needs.
- Decision: name gskinner's app only to describe our port ("Wonderous port", "our port of Wonderous by gskinner"), always with the independence statement. The gate now enforces this. A user-facing rename is only needed if we ship a store build. Then the store name must be our own, with Wonderous named only in the description.

## Third run, 30 December 2026: the changes since v0.5.0

Sources read fresh: the [Flutter Terms of Service](https://docs.flutter.dev/tos) (page last updated 5 May 2026), the [brand guidelines](https://docs.flutter.dev/brand) and [Representing the Flutter brand](https://flutter.dev/brand). `scripts/check-brand.sh` passes.

| | Finding |
|---|---|
| ✅ | Since v0.5.0 the website changed only in its browser compiler, that compiler's runtime and JavaScript glue. No page, image or caption changed. |
| ✅ | `index.html`, `benchmarks.html`, `playground.html`, `credits.html` and the README carry ™ at the first mention and the notice verbatim. No title or `<h1>` holds the mark. |
| ✅ | The browser compiler is Osprey's own (MIT, © NIMBLESITE PTY LTD), the same owner as this site. |
