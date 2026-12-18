#!/usr/bin/env bash
# [CI-LINT] Every check but the tests; any finding fails. Tools run at pinned versions through uvx, so a laptop and CI
# agree. Every project's compiler check runs in scripts/test.py, against the known-failures ledger.
set -euo pipefail
cd "$(dirname "$0")/.."

tool() { uvx --quiet --from "$1" "${@:2}"; }
tracked() { git ls-files -co --exclude-standard -- "$@"; }
# Arrays by a loop, not mapfile: macOS ships bash 3.2.
shell=() python=()
while IFS= read -r file; do shell+=("$file"); done < <(tracked '*.sh')
while IFS= read -r file; do python+=("$file"); done < <(tracked "scripts/*.py")

echo "==> No build output, weights or registry copies in git [REPO-NO-ARTIFACTS]"
bad=$(git ls-files -ci --exclude-standard; tracked '*.wasm' '*.o' '*.a' '*.so' '*.dylib' '*.dll' '*.exe' '*.ll' '*.zip' '*.gz')
[ -z "$bad" ] || { echo "$bad"; exit 1; }
raw=$(git -c core.hooksPath=/dev/null lfs fsck --pointers 2>&1) || { echo "$raw"; exit 1; }

echo "==> One copy of each skill and rule: .claude links to .agents"
for skill in .agents/skills/*/; do
  name=$(basename "$skill")
  [ -f ".claude/skills/$name/SKILL.md" ] && [ -L ".claude/skills/$name" ] || { echo ".claude/skills/$name must link to ../../.agents/skills/$name"; exit 1; }
done
[ -L .claude/rules ] || { echo ".claude/rules must link to ../.agents/rules"; exit 1; }

echo "==> Vendored upstream files are byte-identical to their pinned source [FLUTTER-VENDORED]"
node scripts/packages/verify-vendored-upstreams.mjs
python3 scripts/check-links.py
(cd scripts && python3 -m unittest -q test_scripts)


echo "==> Shell, Python, workflows"
tool shellcheck-py==0.12.0.1 shellcheck "${shell[@]}"
tool ruff==0.17.7 ruff check "${python[@]}"
tool ruff==0.17.7 ruff format --check "${python[@]}"
tool actionlint-py==1.7.12.24 actionlint
unpinned=$(grep -rnE 'uses: [^./]' .github | grep -vE '@[0-9a-f]{40} # ' || true)
[ -z "$unpinned" ] || { echo "pin each action to a commit SHA with its version in a comment:"; echo "$unpinned"; exit 1; }

echo "==> Duplication (.deslop.toml)"
[ "$(target/bin/deslop --version 2>/dev/null)" = "deslop $(sed -n 's/^version=//p' scripts/install-deslop.sh)" ] || scripts/install-deslop.sh target/bin
target/bin/deslop . --nohtml --output target/deslop-report --log-to-console --log-level warn --no-color
node --input-type=module <<'JS'
import { readFileSync } from 'node:fs'

const { clusters, literal_findings } = JSON.parse(readFileSync('target/deslop-report.json', 'utf8'))
const failures = [...clusters, ...literal_findings].filter(({ severity }) => ['warning', 'error'].includes(severity))
if (failures.length) {
  console.error(`Deslop reported ${failures.length} warnings or errors. See target/deslop-report.txt.`)
  process.exitCode = 1
}
JS
