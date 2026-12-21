---
trigger: glob
description: "Writing the Flutter port"
globs: "src/osprey/**/*.dart, src/osprey/**/*.ospml"
paths:
  - "src/osprey/**/*.dart"
  - "src/osprey/**/*.ospml"
---

# Writing the Flutter port

- Vendored packages (`collection`, `logging`, `meta`, `plugin_platform_interface`, `url_launcher_platform_interface`, `adaptive_*`, each `lib/` tree, `bookstore/lib`) are upstream bytes: ❌ edit them. Change the port in `src/` instead
- Keep the Flutter SDK's names, parameters and signatures (`static ModalRoute<T>? of<T>(BuildContext context)`). Need a different shape? Record it in `docs/plans/flosprey.md` with the language gap that forces it
- Nullable Dart values are `Option`: match `Some(value: final x)` and `null`
- Host code (`main.ospml`) handles every fault explicitly; ❌ substitute values for a fault
- Dart flavor reference: [spec 0057](https://github.com/Nimblesite/osprey/blob/main/docs/specs/language/0057-DartFlavorSyntax.md)
