#!/usr/bin/env bash
# [WEB-DESIGN-SYSTEM] Emit the standalone credits page from the authoritative notices.
# bash scripts/website-credits.sh > src/website/credits.html
set -euo pipefail
cd "$(dirname "$0")/../src/website"
wonder=../osprey/examples/flosprey_wonderous
escape() { sed 's/\&/\&amp;/g;s/</\&lt;/g;s/>/\&gt;/g;s/[[:space:]]*$//'; }
section() {
  printf '<section class="section prose" id="%s">\n<h2>%s</h2>\n' "$1" "$2"
  if [[ -n ${3:-} ]]; then printf '<p>%s</p>\n' "$3"; fi
  echo '<pre>'
  escape
  echo '</pre>'
  echo '<a class="link" href="#main">Back to credits ↑</a></section>'
}
sed -n '1,/<main /p' index.html | sed -E '
  s|<title>.*</title>|<title>Credits and licences · Flosprey</title>|
  /<nav /,/<\/nav>/s/href="#/href="index.html#/g
  s/<main id="main">/<main id="main" class="docs wrap credits">/
'
cat <<'HTML'
<section class="section">
  <p class="eyebrow">Flosprey</p>
  <h1>Credits &amp; <em>licences.</em></h1>
  <p class="lead">A port of the Flutter™ framework for Osprey.</p>
  <p class="notice">Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.</p>
HTML
sed -n '/<div class="legal">/,/<\/div>/p' index.html
echo '</section>'
grep '^org\.ospreylang\.' captures.md | section captures 'Capture record' \
  'All six screenshots came from native Osprey apps on the iOS Simulator. Osprey 0.49.0 compiled the apps and <a href="https://ferroui.com">FerroUI</a> drew the frames. These SHA-256 hashes identify the five installed executables. See the <a href="https://github.com/Nimblesite/flosprey/blob/main/src/website/captures.md">verification steps</a>.'
section project 'Project licence' <../../LICENSE
sed -n "/^MIT License$/,/^SOFTWARE\\.$/p" "$wonder/NOTICE.md" | section wonderous 'Wonderous credits &amp; MIT licence' \
  'The port adapts artwork, text and layouts from <a href="https://github.com/gskinnerTeam/flutter-wonderous-app">Wonderous by gskinner</a>. The app uses assets from the initial release and revision 90f5dc3. Wonder photographs: photography from <a href="https://unsplash.com">Unsplash</a>, under the <a href="https://unsplash.com/license">Unsplash License</a>. Museum artwork and catalog data are from <a href="https://www.metmuseum.org/hubs/open-access">The Metropolitan Museum of Art Open Access collection</a> under CC0. The project is independent of gskinner.'
section fonts 'Font licences' <"$wonder/assets/fonts/OFL.txt"
section framework 'Framework licence' <../osprey/packages/flosprey/LICENSES/Flutter-BSD-3-Clause.txt
section patent 'Framework patent grant' <../osprey/packages/flosprey/LICENSES/Flutter-PATENT_GRANT.txt
echo '</main>'
sed -n '/^<footer/,$p' index.html
