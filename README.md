<h1 align="center"><a href="https://flosprey.dev/"><img src="src/website/osprey.png" alt="" height="72"></a><br>Flosprey</h1>

<p align="center"><b>A port of the Flutter™ framework for Osprey.</b><br>Osprey compiles Dart as a syntax flavor; <a href="https://github.com/wieslawsoltes/FerroUI">FerroUI</a> draws the frames. No Dart VM, no Flutter engine.</p>

<p align="center">
  <a href="https://flosprey.dev/"><b>Website</b></a> ·
  <a href="https://flosprey.dev/playground.html">Playground</a> ·
  <a href="https://flosprey.dev/benchmarks.html">Benchmarks</a> ·
  <a href="docs/specs/flosprey.md">Spec</a> ·
  <a href="docs/plans/flosprey.md">Plan</a> ·
  <a href="https://www.ospreylang.dev/">Osprey language</a>
</p>

<p align="center"><a href="https://flosprey.dev/#film"><img src="src/website/film/wonderous.jpg" width="640" alt="Three phones running our Wonderous port, with the title Wonderous on Osprey"></a><br><a href="https://flosprey.dev/#film"><b>▶ Watch the narrated film (1:37)</b></a></p>

<p align="center"><img src="docs/assets/wonderous.gif" width="300" alt="Our Wonderous port, compiled by Osprey and drawn by FerroUI on the iOS Simulator: the Taj Mahal scene"></p>

<p align="center"><sub>Our port of <a href="https://github.com/gskinnerTeam/flutter-wonderous-app">Wonderous by gskinner</a> (MIT, © 2022 gskinner.com), independent of gskinner. <a href="src/website/captures.md">Capture record</a>.<br><i>Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.</i></sub></p>

<h2>What this is</h2>

<p><b>Flutter framework apps, compiled by Osprey.</b> Osprey reads Dart 3 as one of its <a href="https://www.ospreylang.dev/docs/flavors/">flavors</a>. This repository ports the Flutter framework's layers to that flavor and runs Flutter app code with no Dart VM and no Flutter engine: <code>foundation</code>, <code>gestures</code>, <code>painting</code>, <code>rendering</code>, <code>widgets</code> and <code>material</code>. Frames are drawn by <a href="https://github.com/wieslawsoltes/FerroUI">FerroUI</a> through its C ABI and scored against the stock Flutter SDK's: <code>make _fidelity</code> passes a fixture when at least 99.5% of its pixels are within ΔE 2 and the ink of every glyph is within half a logical pixel (<a href="docs/specs/flosprey.md">[FLUTTER-RENDERER]</a>). This is early work: the port covers a foundational subset, and <a href="scripts/known-failures.txt">every check that still fails</a> is listed with the issue that tracks it.</p>

<table>
  <tr>
    <td width="33%" valign="top"><b>🧩 The Flutter framework API</b><br>Widget names, constructors and signatures follow the Flutter framework. Where the language cannot match yet, the plan says why.</td>
    <td width="33%" valign="top"><b>✅ Upstream tests</b><br>Unmodified Flutter suites and Bookstore's own test, under both of Osprey's memory managers.</td>
    <td width="33%" valign="top"><b>📜 Upstream bytes kept</b><br>Vendored files are verified against their pinned upstream source, with every licence.</td>
  </tr>
</table>

<h2>What lives here</h2>

<table>
  <tr><th>Path</th><th>What it is</th></tr>
  <tr><td><a href="src/osprey/packages/flosprey">packages/flosprey</a></td><td><code>@osprey/flosprey</code>: the Flutter framework layers in Dart-flavor Osprey</td></tr>
  <tr><td><a href="src/osprey/packages/flosprey_test">packages/flosprey_test</a></td><td><code>@osprey/flosprey-test</code>: finders, matchers and <code>WidgetTester</code>, plus the Flutter framework's own Material and widget suites</td></tr>
  <tr><td><a href="src/osprey/packages/go_router">go_router</a>, <a href="src/osprey/packages/url_launcher">url_launcher</a>, <a href="src/osprey/packages/window_size">window_size</a></td><td>Ports of <a href="https://github.com/flutter/packages">flutter/packages</a> and <a href="https://github.com/google/flutter-desktop-embedding">flutter-desktop-embedding</a></td></tr>
  <tr><td><a href="src/osprey/packages/material_color_utilities">material_color_utilities</a></td><td>The HCT colour space and tonal-spot scheme behind <code>ColorScheme.fromSeed</code>, ported from <a href="https://github.com/material-foundation/material-color-utilities">material-color-utilities</a></td></tr>
  <tr><td><code>collection</code>, <code>logging</code>, <code>meta</code>, <code>adaptive_*</code>, the platform interfaces</td><td>Upstream Dart packages, unchanged, each with its licence</td></tr>
  <tr><td><a href="src/osprey/examples">examples</a></td><td>Counter, calculator, stopwatch, to-do and Wonderous apps, and the unchanged <a href="https://github.com/flutter/samples/tree/main/navigation_and_routing">Bookstore</a> sample</td></tr>
</table>

<h2>Build and test</h2>

<p>Osprey builds use the released compiler at <code>scripts/osprey-version</code>, checked against its SHA-256. You need <code>git-lfs</code>, <code>python3</code>, <code>node</code> and <a href="https://docs.astral.sh/uv/">uv</a>, on macOS (Apple silicon) or Linux (x64).</p>

<table>
  <tr><th>Command</th><th>What it does</th></tr>
  <tr><td><code>make _setup</code></td><td>Fetches the compiler</td></tr>
  <tr><td><code>make _test</code></td><td>Every suite under GC (with coverage) and ARC, Bookstore's test, the upstream Flutter suites and every project's check, against the known-failures ledger</td></tr>
  <tr><td><code>make _coverage</code></td><td>Gate merged line coverage against <code>scripts/coverage-thresholds.json</code></td></tr>
  <tr><td><code>make _lint</code></td><td>Vendored files against upstream, package licences, links, Python, shell, Ruby, workflows, duplication, vsync gate self-test and editor diagnostics</td></tr>
  <tr><td><code>make _host</code></td><td>Build the native FerroUI C ABI host on macOS (warnings as errors)</td></tr>
  <tr><td><code>make _fidelity</code></td><td>Draw all eleven fixtures (including Wonderous typography, <code>flutter create</code>, <code>Card</code> variants and <code>FilledButton</code>) with Osprey over FerroUI's C ABI and score them against <code>make _stock-flutter-fidelity</code>'s reference frames: pixel CIEDE2000 (&ge;99.5% within &Delta;E 2) and glyph ink (&le;0.5 logical px)</td></tr>
  <tr><td><code>make _bench</code></td><td>Run the vsync pacing check and time startup, whole-tree frames and peak memory of <code>demo</code>, <code>cards</code>, <code>buttons</code> and Wonderous against <code>make _stock-flutter-bench</code> (<a href="docs/benchmarks/macos.md">results</a>; <code>make _bench-ios</code> for an iPhone)</td></tr>
  <tr><td><code>make counter-macos</code>, <code>calculator-macos</code>, <code>stopwatch-macos</code>, <code>todo-macos</code>, <code>wonderous-macos</code>, <code>demo-macos</code>, <code>cards-macos</code>, <code>buttons-macos</code></td><td>Launch the Osprey examples and ported Flutter samples natively on macOS through FerroUI's C ABI</td></tr>
  <tr><td><code>make counter-ios</code>, <code>calculator-ios</code>, <code>stopwatch-ios</code>, <code>todo-ios</code>, <code>wonderous-ios</code>, <code>demo-ios</code>, <code>cards-ios</code>, <code>buttons-ios</code></td><td>Launch the Osprey examples and ported Flutter samples on the iOS Simulator through FerroUI's C ABI</td></tr>
  <tr><td><code>make _help</code></td><td>Every target</td></tr>
</table>

<p>To work on this repository from your phone or the web, set up its Claude cloud environment once: <a href="CLOUD-SETUP.md">CLOUD-SETUP.md</a>.</p>

> ⚠️ **Every Make target runs Osprey, except the seven <code>_stock-flutter-*</code> ones.** Those run the stock Flutter SDK, quarantined in [scripts/stock-flutter/](scripts/stock-flutter/), only to draw and test the reference the port is compared against. Nothing they run is Osprey.

<p>GitHub CI runs in three cached phases: Phase 1 builds/caches the verified toolchain, FerroUI's C ABI and the native host and runs static analysis and lints; Phase 2 runs golden suites with coverage, upstream suites, the FerroUI fidelity gate on macOS and its Stock Flutter reference frames, which are redrawn only when their inputs change, in parallel; Phase 3 gates merged line coverage against <code>scripts/coverage-thresholds.json</code>. A check in the ledger must still fail; once it passes, CI stays red until its line is deleted, so the list only shrinks.</p>

<h2>Website and examples</h2>

<p>To preview Flosprey locally, install a WASI SDK and set <code>WASI_SDK_PATH</code> to its directory. Run <code>git lfs pull</code>, then <code>make _website</code>. Serve the build with <code>python3 -m http.server --bind 127.0.0.1 --directory target/website 42765</code> and open <a href="http://127.0.0.1:42765/">the local preview</a>. The build includes the interactive Wonderous demo.</p>

<p>The <a href="src/website/captures.md">capture record</a> identifies the Osprey binaries behind the screenshots and recordings. Run <code>make _test ONLY=website</code> to check the five syntax flavors under GC and ARC.</p>

<h2>Wonderous port</h2>

<p>Run <code>make wonderous-ios</code> on the iOS Simulator or <code>make wonderous-macos</code> on a Mac. Swipe sideways or tap a dot to visit another wonder. Swipe up or tap the prompt to open the cover, then tap the title to read the story. The menu opens the timeline and collection.</p>

<p><img src="src/website/screens/great_wall_of_china.png" width="40%" alt="The Great Wall in the Osprey port on the iOS Simulator"> <img src="src/website/screens/colosseum.png" width="40%" alt="The Colosseum in the Osprey port on the iOS Simulator"></p>

<p><a href="https://flosprey.dev/">Try it live in your browser</a>: the WebAssembly build runs at the top of the website. This port of <a href="https://github.com/gskinnerTeam/flutter-wonderous-app">Wonderous by gskinner</a> uses its original illustration layers, typefaces and Unsplash photography; it is independent of gskinner. The portrait screens above were matched visually. The typography fixture measures text separately.</p>

<h2>Where this came from</h2>

<p>The <a href="https://github.com/Nimblesite/osprey">Osprey repository</a> maintains the Dart parser, lowering and compiler tests.</p>

<h2>Licences</h2>

<p>Code we wrote is MIT, © NIMBLESITE PTY LTD, Australia (<a href="LICENSE">LICENSE</a>). Ported and vendored code stays under its own licence, which governs it and is not replaced by ours:</p>

<ul>
  <li>The Flutter framework and its tests: BSD-3-Clause, © 2014 The Flutter Authors (<a href="src/osprey/packages/flosprey/LICENSES/Flutter-BSD-3-Clause.txt">licence</a>, <a href="src/osprey/packages/flosprey/LICENSES/Flutter-PATENT_GRANT.txt">patent grant</a>, <a href="src/osprey/packages/flosprey/AUTHORS">authors</a>, <a href="src/osprey/packages/flosprey/NOTICE.md">notice</a>). Every ported file keeps the Flutter Authors' copyright line and states that it was modified.</li>
  <li><code>go_router</code>, <code>url_launcher</code>, <code>window_size</code>, <code>material_color_utilities</code>, the Bookstore sample and every vendored Dart package: the <code>LICENSE</code>, <code>AUTHORS</code> and <code>NOTICE.md</code> in its own folder.</li>
  <li><code>flosprey_wonderous</code> ports selected screens from <a href="https://github.com/gskinnerTeam/flutter-wonderous-app">Wonderous</a> by gskinner (MIT, © 2022 gskinner.com; photography from <a href="https://unsplash.com">Unsplash</a> under the <a href="https://unsplash.com/license">Unsplash License</a>; see <a href="src/osprey/examples/flosprey_wonderous/NOTICE.md">NOTICE.md</a>). Not affiliated with or endorsed by gskinner.</li>
</ul>

<p>Flutter and the related logo are trademarks of Google LLC, used here only to name the framework this repository ports. Neither this repository nor NIMBLESITE PTY LTD is affiliated with, endorsed by or sponsored by Google LLC or the Flutter project. As BSD-3-Clause requires, neither the names of Google LLC or the Flutter Authors nor the names of any contributors are used to endorse or promote this project. The software is provided "as is", without warranty of any kind.</p>
