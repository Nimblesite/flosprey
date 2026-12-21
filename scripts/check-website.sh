#!/usr/bin/env bash
# [WEB-DESIGN-SYSTEM] [WEB-FLAVORS] Keep the static site tied to verified simulator media and compiled source.
set -euo pipefail
cd "$(dirname "$0")/../src/website"
if [[ -e system.html || -e design-system.html ]] || grep -Ei 'href="[^"]*system\.html' ./*.html; then
  echo "Keep the internal design reference outside src/website." >&2
  exit 1
fi
shasum -a 256 -c captures.sha256
diff -u <(awk '{print $2}' captures.sha256 | sort) <(
  grep -hoE ' (src|poster)="[^"]+"' ./*.html | cut -d'"' -f2 | grep -vE '^wasm/(wonderous-host|playground)\.js$' | sort -u
)
if grep -inE 'srcset=|<svg|<iframe|url\(' ./*.html ||
  (grep -inE '<script' ./*.html | grep -vE '^\./(index\.html:[0-9]+:[[:space:]]*<script type="module" src="wasm/wonderous-host\.js"></script>|playground\.html:[0-9]+:[[:space:]]*<script type="module" src="wasm/playground\.js"></script>)$') ||
  grep -iE 'url\(' system.css wasm/wonderous.css | grep -vE 'assets/fonts/[A-Za-z-]+\.ttf\)'; then
  echo "Only use verified captures, the project logo, local WASM host modules and bundled fonts." >&2
  exit 1
fi
[[ -f wasm/wonderous-host.js && -f wasm/playground.js && -f wasm/highlight.js && -f wasm/playground-worker.js && -f wasm/project.js && -f wasm/wonderous.css ]] || { echo "Missing local WASM host assets." >&2; exit 1; }
if grep -nE 'innerHTML|outerHTML|document\.write|\beval\(' wasm/wonderous-host.js wasm/playground.js wasm/highlight.js wasm/playground-worker.js wasm/project.js ||
  grep -nE 'https?://' wasm/wonderous-host.js wasm/playground.js wasm/highlight.js wasm/playground-worker.js wasm/project.js; then
  echo "Keep WASM host scripts free of unsafe DOM sinks and unauthorized origins." >&2
  exit 1
fi

for page in ./*.html; do
  while read -r link; do
    [[ $link != https://* ]] || continue
    file=${link%%#*}
    file=${file:-$page}
    [[ -f $file ]] || { echo "Missing $link on $page"; exit 1; }
    [[ $link != *'#'* ]] || grep -Fq "id=\"${link#*#}\"" "$file" || { echo "Missing $link on $page"; exit 1; }
  done < <(grep -oE 'href="[^"]+"' "$page" | cut -d'"' -f2)
done

# Ignore presentation line breaks and project-only namespace/module directives.
for file in flavors/{tally.dart,tally.ts,TallyMl.ospml,TallyDefault.osp,tally.py}; do
  snippet=$(awk -v link="href=\"$file\"" '
    /<pre data-snippet=/ { code="" }
    { code=code $0 }
    index($0,link) && index(code,"<pre data-snippet=") { sub(/^.*<pre[^>]*>/,"",code); sub(/<\/pre>.*/,"",code); print code; exit }
  ' playground.html | sed 's/<[^>]*>//g;s/\&lt;/</g;s/\&gt;/>/g;s/\&amp;/\&/g' | tr -d '[:space:]')
  expected=$(sed -E '/osprey: (namespace|module)=/d' "$file" | tr -d '[:space:]')
  [[ $snippet == "$expected" ]] || { echo "Update the snippet for $file"; exit 1; }
done

# Opening the site at its own root must never require serving the repository.
if grep -nE '(href="|url\()\.\./' ./*.html system.css wasm/wonderous.css; then exit 1; fi
for font in assets/fonts/*.ttf; do
  cmp "$font" "../osprey/examples/flosprey_wonderous/$font"
done
bash ../../scripts/website-credits.sh | diff -u credits.html -
