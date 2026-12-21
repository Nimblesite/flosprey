# @osprey/dart-ui: licensing and upstream acknowledgement

Osprey's own contributions are provided under the [MIT license](LICENSE), Copyright (c) 2026 NIMBLESITE PTY LTD, Australia. The cumulative expression is `MIT AND BSD-3-Clause`.

`lib/` is the Flutter SDK's own `dart:ui` library, `engine/src/flutter/lib/ui/*.dart`, copied byte for byte from flutter/flutter commit `d3dd271dd42ddc96885bbb1a085665a12dd3a290` under the BSD 3-Clause License (Copyright 2013 The Flutter Authors). `LICENSES/Flutter-Engine-BSD-3-Clause.txt` is that commit's `engine/src/flutter/LICENSE`, and `LICENSES/Flutter-PATENT_GRANT.txt` is Google's patent grant from the same commit. CI checks every file against its upstream Git object (`make _lint`).

It is the base of the direct port [FLUTTER-DIRECT-PORT]: the Flutter framework compiles unchanged on it, and its `@Native` functions are implemented over FerroUI's C ABI. Osprey cannot compile it yet ([osprey#758](https://github.com/Nimblesite/osprey/issues/758)) or supply it as `dart:ui` ([osprey#757](https://github.com/Nimblesite/osprey/issues/757)).

This project is not affiliated with, endorsed by or sponsored by Google or The Flutter Authors.
