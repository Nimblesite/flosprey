# Osprey Flutter builds from this checkout alone, with released tools only: the compiler at scripts/osprey-version and
# the registry packages scripts/packages/osprey.lock pins. App launchers are public; tooling targets start with `_`.
SHELL = bash
.DEFAULT_GOAL = _help
_COMPILER = $(shell scripts/osprey-compiler.sh)
FLUTTER_UPSTREAM ?= ../flutter-upstream
_FLUTTER_TEST_REVISION = d3dd271dd42ddc96885bbb1a085665a12dd3a290
_LAID = src/osprey/packages/native src/osprey/packages/graphics src/osprey/packages/json src/osprey/packages/.lock
_EXAMPLES = counter-ios calculator-ios stopwatch-ios todo-ios
_MACOS_EXAMPLES = counter-macos calculator-macos stopwatch-macos todo-macos

.PHONY: $(_EXAMPLES) $(_MACOS_EXAMPLES) bookstore-ios _help _setup _lint _host _test _coverage _ci _fidelity _bookstore-osprey-ios _clean \
	_upstream-suites _adaptive-reference _bookstore-reference

## counter-ios: Run Counter on the iOS Simulator with Osprey.
counter-ios:
## calculator-ios: Run Calculator on the iOS Simulator with Osprey.
calculator-ios:
## stopwatch-ios: Run Stopwatch on the iOS Simulator with Osprey.
stopwatch-ios:
## todo-ios: Run To-Do on the iOS Simulator with Osprey.
todo-ios:
$(_EXAMPLES): %-ios: _setup
	OSPREY_FLUTTER_APP=src/osprey/examples/flutter_$* OSPREY_IOS_NAME=Flutter_$* OSPREY_IOS_ID=org.ospreylang.flutter$* bash scripts/mobile/flutter-ios.sh

## counter-macos: Run Counter on macOS with FerroUI's ProGPU renderer.
counter-macos:
## calculator-macos: Run Calculator on macOS with FerroUI's ProGPU renderer.
calculator-macos:
## stopwatch-macos: Run Stopwatch on macOS with FerroUI's ProGPU renderer.
stopwatch-macos:
## todo-macos: Run To-Do on macOS with FerroUI's ProGPU renderer.
todo-macos:
$(_MACOS_EXAMPLES): %-macos: _setup
	OSPREY_FLUTTER_APP=src/osprey/examples/flutter_$* OSPREY_MACOS_TITLE="Flutter $* (FerroUI ProGPU)" bash scripts/desktop/flutter-macos.sh

## bookstore-ios: Run the unchanged Bookstore app on the iOS Simulator with the Flutter SDK.
bookstore-ios:
	bash scripts/mobile/test-bookstore-reference.sh --run-ios

## _help: List the targets.
_help:
	@grep -hE '^## ' Makefile | sed 's/^## //'

## _setup: Fetch the released compiler and the registry packages (native, graphics, json). Needs git-lfs, python3, node and uv.
_setup:
	git -c core.hooksPath=/dev/null lfs pull
	scripts/osprey-packages.sh
	$(_COMPILER) --version

## _lint: Vendored upstream files, links, shell, Python, workflows and duplication.
_lint: _setup
	scripts/lint.sh

## _host: Fetch pinned FerroUI, lint the Rust ProGPU host with clippy, and run its unit tests.
_host:
	scripts/ferroui.sh >/dev/null
	(cd src/toolchain/hosts/ferroui && cargo clippy --release --all-targets -- -D warnings && cargo test --release --lib)

## _test: Suites under GC (with coverage) and ARC and project checks, against scripts/known-failures.txt. ONLY="go_router" narrows it.
_test: _setup
	python3 scripts/test.py --compiler $(_COMPILER) $(if $(ONLY),--only $(ONLY),--coverage-dir target/coverage)

## _coverage: Gate merged line coverage recorded by `_test` against scripts/coverage-thresholds.json.
_coverage:
	python3 scripts/coverage.py

## _ci: Run lint, FerroUI host checks, the Osprey test matrix with coverage, and the coverage ratchet gate locally.
_ci: _lint _host _test _coverage

## _fidelity: Draw each fixture with stock Flutter and Osprey+FerroUI ProGPU, scored with CIEDE2000 [FLUTTER-RENDERER-FIDELITY].
_fidelity: _setup
	scripts/fidelity/run.sh

## _bookstore-osprey-ios: Build Bookstore with Osprey (blocked by osprey#678). CHECK_ONLY=1 checks without the Swift host.
_bookstore-osprey-ios: _setup
	bash scripts/mobile/bookstore-ios.sh

## _clean: Delete everything the build writes.
_clean:
	rm -rf target $(_LAID)

## _upstream-suites: Compile an unmodified Flutter suite with its relative helpers against the pinned Flutter (SUITE=material/divider_test.dart).
_upstream-suites: _setup
	bash scripts/tests/flutter-upstream-suites.sh "$(_COMPILER)" "$(SUITE)" "$(FLUTTER_UPSTREAM)" "$(_FLUTTER_TEST_REVISION)"

## _adaptive-reference: Run Bookstore's upstream adaptive widget and package suites on stock Flutter, the reference.
_adaptive-reference:
	bash scripts/tests/flutter-adaptive-reference.sh "$(FLUTTER_UPSTREAM)" "$(_FLUTTER_TEST_REVISION)"

## _bookstore-reference: Run Bookstore tests on stock Flutter. DEVICE=<id> runs the device navigation journey.
_bookstore-reference:
	bash scripts/mobile/test-bookstore-reference.sh "$(DEVICE)"
