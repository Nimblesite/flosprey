# Osprey Flutter builds from this checkout alone, with released tools only: the compiler at scripts/osprey-version and
# the registry packages scripts/packages/osprey.lock pins. App launchers are public; tooling targets start with `_`.
SHELL = bash
.DEFAULT_GOAL = _help
_COMPILER = $(shell scripts/osprey-compiler.sh)
FLUTTER_UPSTREAM ?= ../flutter-upstream
_FLUTTER_TEST_REVISION = d3dd271dd42ddc96885bbb1a085665a12dd3a290
_LAID = src/osprey/packages/native src/osprey/packages/graphics src/osprey/packages/json src/osprey/packages/.lock
_EXAMPLES = counter-ios calculator-ios stopwatch-ios todo-ios

.PHONY: $(_EXAMPLES) bookstore-ios _help _setup _lint _test _ci _bookstore-osprey-ios _clean \
	_upstream-suites _adaptive-reference _bookstore-reference _impeller-android _impeller-ios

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

## _test: Suites under GC and ARC and project checks, against scripts/known-failures.txt. ONLY="go_router" narrows it.
_test: _setup
	python3 scripts/test.py --compiler $(_COMPILER) $(if $(ONLY),--only $(ONLY))

## _ci: Run lint and the Osprey test matrix locally.
_ci: _lint _test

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

## _impeller-android: Render an Osprey Material divider on an arm64 Android device with Impeller and compare every pixel.
_impeller-android: _setup
	bash scripts/mobile/test-flutter-impeller.sh

## _impeller-ios: Compare the Osprey Material frame on Impeller Metal with the same widget on Flutter, on the iOS Simulator.
_impeller-ios: _setup
	bash scripts/mobile/test-ios-flutter-impeller.sh
