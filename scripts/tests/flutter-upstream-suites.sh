#!/usr/bin/env bash
# [FLAVOR-DART-FLUTTER-TEST] Execute each original suite as its own Dart entry point.
set -euo pipefail
cd "$(dirname "$0")/../.."
compiler=${1:?Pass the Osprey executable}
suite=${2:-}
if [[ "$compiler" != /* ]]; then compiler="$PWD/$compiler"; fi
vendored=0
if [[ "$suite" == --vendored ]]; then
    vendored=1
    suite=${3:?Pass the vendored Flutter suite}
else
    upstream=$(cd "${3:?Pass the Flutter clone}" && pwd -P)
    revision=${4:?Pass the pinned Flutter revision}
fi
check_warnings=$PWD/scripts/tests/suite-warnings.sh
resolve_packages=$PWD/scripts/tests/flutter-upstream-deps.rb
pub_archives=$PWD/target/flutter-pub-archives
timeout_command=$(command -v timeout || command -v gtimeout)
suite_timeout=${FLUTTER_SUITE_TIMEOUT:-90}
packages=src/osprey/packages
mkdir -p target
project=$(mktemp -d "$PWD/target/flutter-upstream-suites.XXXXXXXX")
trap 'rm -rf "$project"' EXIT
tests=$project/lib
mkdir -p "$project/.dart_tool" "$project/flutter" "$project/flutter_test" "$project/material_color_utilities" "$tests"
if [[ "$vendored" == 1 ]]; then
    cp "$packages"/flosprey/src/*.{dart,ospml} "$project/flutter/"
    cp "$packages"/material_color_utilities/src/*.dart "$project/material_color_utilities/"
    cp "$packages"/flosprey_test/src/*.dart "$project/flutter_test/"
    cp -R "$packages/flosprey_test/tests/"{material,widgets} "$tests/"
else
    cp -R "$packages/flosprey/lib" "$project/flutter/"
    cp -R "$packages/flosprey_test/lib" "$project/flutter_test/"
    git -C "$upstream" archive "$revision:packages/flutter/test" | tar -x -C "$tests"
fi

if [[ -n "$suite" ]]; then
    case "$suite" in foundation/*_test.dart|physics/*_test.dart|painting/*_test.dart|rendering/*_test.dart|material/*_test.dart|widgets/*_test.dart) ;; *) exit 2 ;; esac
    [[ -f "$tests/$suite" && "/$suite/" != *"/../"* && "/$suite/" != *"/./"* ]] || exit 2
    suites=("$tests/$suite")
else
    inventory=$(find "$tests/material" "$tests/widgets" -type f -name '*_test.dart' | LC_ALL=C sort)
    [[ -n "$inventory" ]] || exit 2
    suites=()
    while IFS= read -r path; do suites+=("$path"); done <<< "$inventory"
fi

cd "$project"

collect_relative_sources() {
    local path=$1 uri folder
    case "$visited" in *"|$path|"*) return ;; esac
    if [[ ! -f "$path" ]]; then
        printf 'Missing relative Dart source: %s\n' "$path" >&2
        return 1
    fi
    visited+="|$path|"
    printf '%s\n' "$path"
    while IFS= read -r uri; do
        folder=$(cd "$(dirname "$path")/$(dirname "$uri")" && pwd -P) || return 1
        case "$folder" in
            "$project/lib"|"$project/lib/"*) ;;
            *) printf 'Relative import escapes the test library: %s\n' "$uri" >&2; return 1 ;;
        esac
        collect_relative_sources "${folder#"$project/"}/$(basename "$uri")" || return 1
    done < <(sed -En "s/^[[:space:]]*(import|export|part)[[:space:]]+['\"]([^:'\"]+)['\"].*/\2/p" "$path")
}

status=0
# The pinned flutter_test/lib/src/test_compat.dart direct-run reporter.
summary='^[0-9]+:[0-9]{2} \+[0-9]+( ~[0-9]+)?( -[0-9]+)?: (All tests passed!|Some tests failed\.|All tests skipped\.)$'
complete='^[0-9]+:[0-9]{2} \+([1-9][0-9]*): All tests passed!$'
for path in "${suites[@]}"; do
    entry=${path#"$tests/"}
    visited=
    if ! relative_sources=$(collect_relative_sources "lib/$entry"); then
        printf 'FAIL %s (relative source resolution)\n' "$entry" >&2
        status=1
        continue
    fi
    if [[ "$vendored" == 1 ]]; then
        package_sources=$(find flutter flutter_test material_color_utilities -type f -name '*.dart')
    elif ! package_sources=$(printf '%s\n' "$relative_sources" |
        ruby "$resolve_packages" "$upstream" "$revision" "$pub_archives"); then
        printf 'FAIL %s (pinned package resolution)\n' "$entry" >&2
        status=1
        continue
    fi
    sources=$(printf '%s\n%s\n' "$package_sources" "$relative_sources" |
        LC_ALL=C sort | awk '{printf "\"%s\", ", $0}')
    cat > osprey.toml <<EOF
[project]
name = "upstream-suite"
entry = "lib/$entry"
source_roots = ["."]
dart_sources = [${sources%\, }]
[modules]
allow_wildcard_imports = true
EOF
    # A program that throws stops there and still exits 0 (osprey#864), so every case the suite declares must report a pass.
    declared=$(grep -cE '^[[:space:]]*(testWidgets|test)\(' "lib/$entry" || :)
    for memory in ${MEMORIES:-gc arc}; do
        code=0
        "$timeout_command" -k 5 "$suite_timeout" "$compiler" . --memory="$memory" --run --analyse > suite.log 2>&1 || code=$?
        report=$(grep -E "$summary" suite.log || :)
        passed=0
        if [[ "$vendored" == 1 ]] && ! grep -qE '^(FAIL: |Unhandled exception:)' suite.log; then
            passed=$(grep -c '^PASS: ' suite.log || :)
            [[ "$declared" -gt 0 && "$passed" -ge "$declared" ]] || passed=0
        elif [[ "$report" =~ $complete ]]; then
            passed=${BASH_REMATCH[1]}
        fi
        warnings=$("$check_warnings" suite.log) || passed=0
        if [[ "$code" -eq 0 && "$passed" -gt 0 ]]; then
            printf 'PASS %s %s (%s cases)\n' "$memory" "$entry" "$passed"
        else
            printf 'FAIL %s %s\n' "$memory" "$entry" >&2
            if [[ "$code" -eq 124 || "$code" -eq 137 ]]; then
                printf 'Suite exceeded %s seconds.\n' "$suite_timeout" >&2
            elif [[ -n "$report" ]]; then
                printf '%s\n' "$report" >&2
            elif [[ ! -s suite.log ]]; then
                printf 'No widget test results were emitted.\n' >&2
            else
                # Errors first: the warnings of a program that does not compile say nothing about why it fails.
                { grep -E -A1 ':[0-9]+:[0-9]+: |^FAIL: |^Unhandled exception:' suite.log ||
                    { [[ -n "$warnings" ]] && printf '%s\n' "$warnings"; } || cat suite.log; } | sed -n '1,5p' >&2
                printf '%s of %s cases passed.\n' "$(grep -c '^PASS: ' suite.log || :)" "$declared" >&2
            fi
            status=1
        fi
    done
done
exit "$status"
