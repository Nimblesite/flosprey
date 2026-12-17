# Osprey Flutter builds from this checkout alone, with released tools only: the compiler at scripts/osprey-version and
# the registry packages scripts/packages/osprey.lock pins. `make help` lists the targets; rarely used ones start with `_`.
SHELL := bash
.DEFAULT_GOAL := help
COMPILER = $(shell scripts/osprey-compiler.sh)
APP ?= counter
FLUTTER_UPSTREAM ?= ../flutter-upstream
FLUTTER_TEST_REVISION := d3dd271dd42ddc96885bbb1a085665a12dd3a290
FLUTTER_SAMPLES ?= target/flutter-samples
BOOKSTORE_REVISION := 0bb92c1cb5da8fb3eeb379ec1e38fd6202e190c4
LAID := src/osprey/packages/native src/osprey/packages/graphics src/osprey/packages/json src/osprey/packages/.lock

.PHONY: help setup lint test ci ios bookstore-ios clean \
	_upstream-suites _adaptive-reference _bookstore-source _bookstore-reference _impeller-android _impeller-ios

## help: List the targets.
help:
	@grep -hE '^## ' Makefile | sed 's/^## //'

## setup: Fetch the released compiler and the registry packages (native, graphics, json). Needs git-lfs, python3, node and uv.
setup:
	git lfs install --local --skip-repo
	git lfs pull
	scripts/osprey-packages.sh
	$(COMPILER) --version

## lint: Vendored upstream files, links, shell, Python, workflows and duplication.
lint: setup
	scripts/lint.sh

## test: Every suite under GC and ARC, the Bookstore test, the upstream Flutter suites and every project's check, against scripts/known-failures.txt. ONLY="go_router" narrows it.
test: setup
	python3 scripts/test.py --compiler $(COMPILER) $(if $(ONLY),--only $(ONLY))

## ci: What GitHub requires: lint, then test.
ci: lint test

## ios: Build a Flutter example app and launch it on the iOS Simulator. APP=counter|calculator|stopwatch|todo; needs Osprey Native's Swift host.
ios: setup
	OSPREY_FLUTTER_APP=src/osprey/examples/flutter_$(APP) OSPREY_IOS_NAME=Flutter_$(APP) OSPREY_IOS_ID=org.ospreylang.flutter$(APP) bash scripts/mobile/flutter-ios.sh

## bookstore-ios: Build the unchanged Bookstore app with its vendored packages and launch it on the iOS Simulator (CHECK_ONLY=1: check only).
bookstore-ios: setup
	bash scripts/mobile/bookstore-ios.sh

## clean: Delete everything the build writes.
clean:
	rm -rf target $(LAID)

## _upstream-suites: Compile an unmodified Flutter suite with its relative helpers against the pinned Flutter (SUITE=material/divider_test.dart).
_upstream-suites: setup
	bash scripts/tests/flutter-upstream-suites.sh "$(COMPILER)" "$(SUITE)" "$(FLUTTER_UPSTREAM)" "$(FLUTTER_TEST_REVISION)"

## _adaptive-reference: Run Bookstore's upstream adaptive widget and package suites on stock Flutter, the reference.
_adaptive-reference:
	bash scripts/tests/flutter-adaptive-reference.sh "$(FLUTTER_UPSTREAM)" "$(FLUTTER_TEST_REVISION)"

## _bookstore-source: Bookstore's sources are byte-identical to the pinned flutter/samples clone at FLUTTER_SAMPLES.
_bookstore-source:
	@set -eu; app=src/osprey/examples/bookstore; upstream=navigation_and_routing; \
	expected=$$(git -C "$(FLUTTER_SAMPLES)" ls-tree -r --name-only "$(BOOKSTORE_REVISION):$$upstream" lib); \
	actual=$$(cd "$$app" && find lib -type f | LC_ALL=C sort); \
	test -n "$$expected" && test "$$expected" = "$$actual" || { echo 'Bookstore source inventory differs' >&2; exit 1; }; \
	for rel in $$expected test/library_test.dart; do \
	  blob=$$(git -C "$(FLUTTER_SAMPLES)" rev-parse --verify "$(BOOKSTORE_REVISION):$$upstream/$$rel"); \
	  test "$$(git hash-object --no-filters "$$app/$$rel")" = "$$blob" || { echo "Bookstore source differs: $$rel" >&2; exit 1; }; \
	done

## _bookstore-reference: Run the original Bookstore navigation journey on a stock Flutter device (DEVICE=<id>).
_bookstore-reference:
	bash scripts/mobile/test-bookstore-reference.sh "$(DEVICE)"

## _impeller-android: Render an Osprey Material divider on an arm64 Android device with Impeller and compare every pixel.
_impeller-android: setup
	bash scripts/mobile/test-flutter-impeller.sh

## _impeller-ios: Compare the Osprey Material frame on Impeller Metal with the same widget on Flutter, on the iOS Simulator.
_impeller-ios: setup
	bash scripts/mobile/test-ios-flutter-impeller.sh
