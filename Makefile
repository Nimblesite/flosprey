# This repository builds from this checkout alone, with released tools only: the compiler at scripts/osprey-version.
# App launchers are public; tooling targets start with `_`.
SHELL = bash
.DEFAULT_GOAL = _help
_COMPILER = $(shell scripts/osprey-compiler.sh)
FLUTTER_UPSTREAM ?= ../flutter-upstream
_FLUTTER_TEST_REVISION = d3dd271dd42ddc96885bbb1a085665a12dd3a290
_MACOS_EXAMPLES = counter-macos calculator-macos stopwatch-macos todo-macos wonderous-macos
_IOS_EXAMPLES = counter-ios calculator-ios stopwatch-ios todo-ios wonderous-ios
_MACOS_APPS = demo-macos cards-macos buttons-macos
_IOS_APPS = demo-ios cards-ios buttons-ios

.PHONY: $(_MACOS_EXAMPLES) $(_IOS_EXAMPLES) $(_MACOS_APPS) $(_IOS_APPS) website-serve _help _setup _lint _host _test _coverage _ci _fidelity _bench _website _wasm-test _playground-test _clean \
	_upstream-suites _stock-flutter-listview _stock-flutter-fidelity _stock-flutter-adaptive _stock-flutter-bookstore _stock-flutter-bench _bench-ios _stock-flutter-bench-ios _bench-sizes _stock-flutter-bench-web

# ⚠️ Every target here runs Osprey, except the `_stock-flutter-*` ones at the end: those run Google's real
# Flutter SDK, quarantined in scripts/stock-flutter/, to draw the reference Osprey is compared against [STOCK-FLUTTER-QUARANTINE].

## counter-macos: Run Counter on macOS with FerroUI's C ABI.
counter-macos:
## calculator-macos: Run Calculator on macOS with FerroUI's C ABI.
calculator-macos:
## stopwatch-macos: Run Stopwatch on macOS with FerroUI's C ABI.
stopwatch-macos:
## todo-macos: Run To-Do on macOS with FerroUI's C ABI.
todo-macos:
## wonderous-macos: Run Wonderous on macOS with FerroUI's C ABI.
wonderous-macos:
$(_MACOS_EXAMPLES): %-macos: _setup
	FLOSPREY_APP=src/osprey/examples/flosprey_$* OSPREY_MACOS_TITLE="$* (FerroUI C ABI)" bash scripts/desktop/flosprey-macos.sh

## demo-macos: Run flutter create's counter app on macOS with FerroUI's C ABI.
demo-macos:
## cards-macos: Run the Flutter SDK's Card variants sample on macOS with FerroUI's C ABI.
cards-macos:
## buttons-macos: Run the Flutter SDK's FilledButton sample on macOS with FerroUI's C ABI.
buttons-macos:
$(_MACOS_APPS): %-macos: _setup
	FLOSPREY_APP=scripts/fidelity/live/$* OSPREY_MACOS_TITLE="$* (FerroUI C ABI)" bash scripts/desktop/flosprey-macos.sh

## counter-ios: Run Counter on the iOS Simulator with FerroUI's C ABI.
counter-ios:
## calculator-ios: Run Calculator on the iOS Simulator with FerroUI's C ABI.
calculator-ios:
## stopwatch-ios: Run Stopwatch on the iOS Simulator with FerroUI's C ABI.
stopwatch-ios:
## todo-ios: Run To-Do on the iOS Simulator with FerroUI's C ABI.
todo-ios:
## wonderous-ios: Run Wonderous on the iOS Simulator with FerroUI's C ABI.
wonderous-ios:
$(_IOS_EXAMPLES): %-ios: _setup
	FLOSPREY_APP=src/osprey/examples/flosprey_$* bash scripts/mobile/flosprey-ios.sh

## demo-ios: Run flutter create's counter app on the iOS Simulator with FerroUI's C ABI.
demo-ios:
## cards-ios: Run the Flutter SDK's Card variants sample on the iOS Simulator with FerroUI's C ABI.
cards-ios:
## buttons-ios: Run the Flutter SDK's FilledButton sample on the iOS Simulator with FerroUI's C ABI.
buttons-ios:
$(_IOS_APPS): %-ios: _setup
	FLOSPREY_APP=scripts/fidelity/live/$* bash scripts/mobile/flosprey-ios.sh

## _help: List the targets.
_help:
	@grep -hE '^## ' Makefile | sed 's/^## //'

## _setup: Fetch the released compiler. Needs git-lfs, python3, node and uv.
_setup:
	git -c core.hooksPath=/dev/null lfs pull
	$(_COMPILER) --version

## _lint: Vendored upstream files, links, shell, Python, workflows and duplication.
_lint: _setup
	scripts/lint.sh

## _host: Build the native FerroUI host (C ABI) with the counter app for macOS, warnings as errors.
_host: _setup
	BUILD_ONLY=1 bash scripts/desktop/flosprey-macos.sh

## _test: Suites under GC (with coverage) and ARC and project checks, against scripts/known-failures.txt. ONLY="go_router" narrows it.
_test: _setup
	python3 scripts/test.py --compiler $(_COMPILER) $(if $(ONLY),--only $(ONLY),--coverage-dir target/coverage)

## _coverage: Gate merged line coverage recorded by `_test` against scripts/coverage-thresholds.json.
_coverage:
	python3 scripts/coverage.py

## _ci: Run lint, FerroUI host checks, the Osprey test matrix with coverage, and the coverage ratchet gate locally.
_ci: _lint _host _test _coverage

## _fidelity: Draw each fixture with Osprey over FerroUI's C ABI and score it against _stock-flutter-fidelity's frames (CIEDE2000).
_fidelity: _setup
	scripts/fidelity/run.sh

## _bench: Time startup and frames of the Osprey ports against _stock-flutter-bench's builds (docs/benchmarks); BENCH_X, BENCH_Y place the windows.
_bench: _setup
	bash scripts/bench/build.sh
	bash scripts/desktop/paced.sh
	"$(_COMPILER)" scripts/bench/bench.py --run

## _bench-ios: Time the Osprey ports against _stock-flutter-bench-ios's builds on the iPhone IOS_DEVICE (signed with IOS_IDENTITY, IOS_PROFILE).
_bench-ios: _setup
	bash scripts/bench/build-ios.sh
	BENCH_PLATFORM=ios BENCH_DEVICE="$(IOS_DEVICE)" "$(_COMPILER)" scripts/bench/bench.py --run

## _bench-sizes: Measure iOS .app and WebAssembly package sizes of the Osprey ports against the stock builds (docs/benchmarks/sizes.md).
_bench-sizes: _setup
	bash scripts/bench/sizes.sh

## website-serve: Build and serve the static website with live WebAssembly demos on http://127.0.0.1:8080.
website-serve: _setup
	bash scripts/website/serve.sh

## _website: Build the publishable static website with Wonderous and five-flavor WebAssembly into target/website.
_website: _setup
	bash scripts/website/build.sh target/website

## _wasm-test: Compile Wonderous for WebAssembly (ARC) and run its end-to-end interaction test.
_wasm-test: _setup
	bash scripts/tests/wasm-wonderous-test.sh "$(_COMPILER)"

## _playground-test: Build the website and drive its playground in a browser, compiling every flavor there. Needs PLAYWRIGHT_EXECUTABLE=<Chrome>.
_playground-test: _website
	bash scripts/tests/playground-site.sh

## _clean: Delete everything the build writes.
_clean:
	rm -rf target

## _upstream-suites: Compile an unmodified Flutter suite with its relative helpers against the pinned Flutter (SUITE=material/divider_test.dart).
_upstream-suites: _setup
	bash scripts/tests/flutter-upstream-suites.sh "$(_COMPILER)" "$(SUITE)" "$(FLUTTER_UPSTREAM)" "$(_FLUTTER_TEST_REVISION)"

## _stock-flutter-listview: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: count builder calls on the first layout.
_stock-flutter-listview:
	bash scripts/stock-flutter/listview.sh

## _stock-flutter-fidelity: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: draw the reference frames _fidelity scores against.
_stock-flutter-fidelity:
	bash scripts/stock-flutter/fidelity.sh

## _stock-flutter-adaptive: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: Bookstore's adaptive widget suites, the reference.
_stock-flutter-adaptive:
	bash scripts/stock-flutter/adaptive.sh "$(FLUTTER_UPSTREAM)" "$(_FLUTTER_TEST_REVISION)"

## _stock-flutter-bookstore: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: Bookstore's tests, the reference. DEVICE=<id> for the journey.
_stock-flutter-bookstore:
	bash scripts/stock-flutter/bookstore.sh "$(DEVICE)"

## _stock-flutter-bench: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: build the reference apps _bench times.
_stock-flutter-bench:
	bash scripts/stock-flutter/bench.sh

## _stock-flutter-bench-ios: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: build (and install on IOS_DEVICE, if set) the reference apps _bench-ios times.
_stock-flutter-bench-ios:
	bash scripts/stock-flutter/bench-ios.sh

## _stock-flutter-bench-web: ⚠️ STOCK FLUTTER SDK, NOT OSPREY: build upstream Wonderous for WebAssembly, the reference _bench-sizes measures.
_stock-flutter-bench-web:
	bash scripts/stock-flutter/bench-web.sh
