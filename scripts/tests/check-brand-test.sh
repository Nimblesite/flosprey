#!/usr/bin/env bash
# [BRAND-FLUTTER] A gate is worth having only if it fails: scripts/check-brand.sh passes a compliant tree and fails
# each violation alone, in a throwaway repository.
set -euo pipefail
gate="$(cd "$(dirname "$0")/.." && pwd)/check-brand.sh"
notice='Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.'

tree() {
  local dir
  dir=$(mktemp -d)
  mkdir -p "$dir/scripts" "$dir/src/website" "$dir/src/osprey/examples/flosprey_wonderous" "$dir/src/osprey/examples/flosprey_demo/src" "$dir/src/osprey/packages/flosprey/lib"
  cp "$gate" "$dir/scripts/check-brand.sh"
  printf '<p>A port of the Flutter™ framework. %s</p>\n' "$notice" | tee "$dir/README.md" >"$dir/src/website/index.html"
  echo "Upstream's own: Flutter's FlutterLogo('Flutter Demo')" >"$dir/src/osprey/packages/flosprey/lib/vendored.dart"
  echo "$dir"
}
verdict() { # expect(pass|fail) file content
  local dir
  dir=$(tree)
  [ -z "$2" ] || printf '%s\n' "$3" >"$dir/$2"
  git -C "$dir" init -q && git -C "$dir" add -A
  if bash "$dir/scripts/check-brand.sh" 2>/dev/null; then got=pass; else got=fail; fi
  rm -rf "$dir"
  [ "$got" = "$1" ] || { echo "check-brand: expected $1 for $2: $3" >&2; exit 1; }
}

verdict pass "" ""
verdict fail docs.md "Built on Flutter's widgets."
project=Osprey
verdict fail docs.md "$project Flutter is fast."
verdict fail src/osprey/examples/flosprey_demo/src/app.dart "title: 'Flutter Calculator',"
verdict fail src/osprey/examples/flosprey_demo/src/app.dart "child: FlutterLogo(),"
verdict fail docs.md '<img src="https://docs.flutter.dev/logo.png">'
verdict fail Makefile 'bundle=org.ospreylang.fluttercounter'
verdict fail README.md "<p>A port of the Flutter framework. $notice</p>"
verdict fail src/website/index.html '<p>A port of the Flutter™ framework.</p>'
verdict fail src/website/index.html "<title>Flutter Port</title><p>A port of the Flutter™ framework. $notice</p>"
verdict fail src/website/index.html "<h1>Wonderous <em>live</em></h1><p>A port of the Flutter™ framework. $notice</p>"
verdict pass src/website/index.html "<h1>Wonderous port</h1><p>A port of the Flutter™ framework. $notice The port is independent of gskinner.</p>"
verdict fail src/osprey/examples/flosprey_wonderous/NOTICE.md "Wonderous by gskinner, MIT."
verdict pass src/osprey/examples/flosprey_wonderous/NOTICE.md "Wonderous by gskinner, MIT. Photography from Unsplash."
live="<div data-wonderous-wasm></div><p>A port of the Flutter™ framework. $notice"
verdict fail src/website/index.html "$live</p>"
verdict pass src/website/index.html "$live Our port of Wonderous by gskinner, independent of gskinner. © 2022 gskinner.com, MIT; photography from Unsplash.</p>"
verdict fail docs.md "Demo and Cards are official Flutter SDK samples."
verdict pass docs.md "This is not an official Flutter package."
echo "check-brand: 18 verdicts as expected"
