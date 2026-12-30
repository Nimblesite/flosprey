#!/usr/bin/env bash
# [BRAND-FLUTTER] The mechanical floor of /flutter-brand-audit (https://docs.flutter.dev/brand, /tos): what we write
# uses "Flutter" only as an adjective, never in a product, app or bundle name and never beside the logo; every page
# carries the ™ and Google's trademark notice. Vendored upstream and the audit skill (which quotes the rules) are exempt.
set -euo pipefail
cd "$(dirname "$0")/.."

notice='Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.'
ours=(':!src/osprey/examples/bookstore/**' ':!src/osprey/packages/*/lib/**' ':!src/osprey/packages/flosprey_test/tests/**'
  ':!scripts/fidelity/frame/fixtures/**' ':!scripts/fidelity/live/**' ':!scripts/stock-flutter/*-project/**'
  ':!.agents/skills/flutter-brand-audit/**' ':!scripts/check-brand.sh')
prose=('*.md' '*.html' '*.svg' Makefile scripts/bench/bench.py 'src/osprey/packages/*/osprey.toml')
apps=('src/osprey/examples/*/src/*' 'src/osprey/hosts/**' 'scripts/mobile/*' 'scripts/desktop/*' Makefile)
fail=0
gskinner="(independent of|affiliated with or endorsed by) gskinner"
wonder=src/osprey/examples/flosprey_wonderous/NOTICE.md
found() { [ -z "$2" ] || { printf '%s\n%s\n' "$1" "$2" >&2; fail=1; }; }
match() { git grep -nIE "$1" -- "${@:2}" "${ours[@]}" || true; }

found "Possessive or plural mark; write 'the Flutter SDK's':" "$(match "Flutter['’]s|Flutters\b" "${prose[@]}")"
found "No 'official' with the mark; write 'sample apps from the Flutter SDK':" "$(match "official[[:space:]]+Flutter" "${prose[@]}" ':!docs/audits/flutter-brand.md' | grep -ivE 'not( an)? official[[:space:]]+Flutter' || true)"
found "The mark in a product or app name:" "$(match "Osprey Flutter|Google['’]?s? Flutter" .)$(match "['\"@]Flutter [A-Za-z]|TITLE=\"Flutter" "${apps[@]}")"
found "Use Flosprey for the project, repository and package names:" "$(match '@osprey/flutter|[Nn]imblesite/osprey-flutter|<(title|h1)>[^<]*Flutter' README.md 'src/website/*.html' 'src/osprey/packages/*/osprey.toml')"
found "Flutter logo or Dash:" "$(match "flutter\.dev/[^\" ]*logo|/branding/flutter|FlutterLogo|dash-?mascot" "${prose[@]}" "${apps[@]}")"
found "Bundle IDs name our apps, not the mark:" "$(match 'ospreylang\.flutter' "${apps[@]}")"
for page in README.md src/website/*.html; do
  text=$(sed -e 's/<[^>]*>/ /g' -e 's/&amp;/\&/g' "$page" | tr -s ' \n' ' ')
  [[ $text == *"$notice"* ]] || found "$page lacks Google's trademark notice:" "$notice"
  first=$(grep -oE 'Flutter.' <<<"$text" | head -1)
  [[ $first == 'Flutter™' ]] || found "$page: the first \"Flutter\" needs ™:" "$first"
  ! grep -qE '<h[12][^>]*>[^<]*Wonderous' "$page" || [[ $text =~ $gskinner ]] ||
    found "$page heads a section with Wonderous; say the port is independent of gskinner:" "$page"
  ! grep -q 'data-wonderous-wasm' "$page" || [[ $text =~ $gskinner && $text == *"© 2022 gskinner.com"*Unsplash* ]] ||
    found "$page runs the Wonderous port; credit gskinner (©, MIT), Unsplash and independence beside it:" "$page"
done
[ ! -f "$wonder" ] || grep -q Unsplash "$wonder" || found "Credit upstream Wonderous' Unsplash photography:" "$wonder"
exit "$fail"
