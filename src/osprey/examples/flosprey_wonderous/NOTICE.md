# Notice

`flosprey_wonderous` is a Dart-flavor Osprey port from **Wonderous** by gskinner (`gskinnerTeam/flutter-wonderous-app`).

- Museum highlights and collectible selections adapt the pinned revision’s `lib/logic/data/highlight_data.dart` and `collectible_data.dart` (MIT). Object data and photos in `assets/images/met` are from [The Metropolitan Museum of Art’s Open Access collection](https://www.metmuseum.org/hubs/open-access), CC0. Filenames use Met object IDs. The blurred carousel backgrounds are derived from those same Open Access images. The port includes images only where the collection API marked the work public domain and supplied the image. Object 313341 has an icon and title from Wonderous.
- The 2,686 search records and suggestion lists in `src/wonderous_catalog*.dart` adapt `lib/logic/data/wonders_data/search` from Wonderous 90f5dc3, MIT. The search screen uses catalog metadata for every work and bundled images for the verified Open Access selection, including the opening results in each wonder’s default date range where the museum supplied a public-domain image.
- Initial illustration layers, icons, photographs and textures under `assets/images` come from [the initial public release](https://github.com/gskinnerTeam/flutter-wonderous-app/tree/a1e1aa156fb6e0531fd2fcbccb73f8c5ea2b74c8/assets/images). Layout and animation code adapts `lib/ui/wonder_illustrations` and `lib/ui/screens/{home,editorial}` from the same revision. MIT License, Copyright (c) 2022 gskinner.com.
- The updated illustrations, 8 timeline portraits, 8 home buttons, selected tab icons, timeline glyph, editorial photos (`photo-2.jpg`..`photo-4.jpg`), editorial section icons (`history.png`, `construction.png`, `geography.png`), and collectible icons (`collectibles/3.0x/*.png`) come from [Wonderous 90f5dc3](https://github.com/gskinnerTeam/flutter-wonderous-app/tree/90f5dc37cc6c25fdb03dc1ec35414dacc0e01767). The timeline and editorial screens adapt its `wonder_events`, `WonderEditorialScreen`, `WonderDetailsTabMenu`, `WondersTimelineBuilder`, and English editorial/event copy in `lib/l10n/app_en.arb`. Two additional images under `assets/images/_common/3.0x` are raster versions of the upstream SVGs. `cloud-cream.png` uses `cloud-white.svg` tinted `#ffe5c6` and `compass.png` uses `compass-simple.svg` tinted `#f8ece5`.
- The wonder photographs (`assets/images/*/2.0x/photo-*.jpg`) are photography from [Unsplash](https://unsplash.com), credited as upstream credits them in its About screen (`homeMenuAboutPhotography`), and used under the [Unsplash License](https://unsplash.com/license).
- The six native onboarding assets under `assets/native/intro` are unchanged photos and masks from [Wonderous 90f5dc3](https://github.com/gskinnerTeam/flutter-wonderous-app/tree/90f5dc37cc6c25fdb03dc1ec35414dacc0e01767/assets/images/_common/3.0x). The layout and English copy adapt `intro_screen.dart` and `app_en.arb`. The upstream art and code are distributed with gskinner's MIT notice below and upstream credits photography to Unsplash.
- The Simplified Chinese copy for onboarding, editorial, world events and navigation adapts [the pinned `app_zh.arb`](https://github.com/gskinnerTeam/flutter-wonderous-app/blob/90f5dc37cc6c25fdb03dc1ec35414dacc0e01767/lib/l10n/app_zh.arb). macOS and iOS supply the Chinese typefaces through their system font libraries.
- Gallery photo IDs and order adapt the pinned revision’s `lib/logic/data/unsplash_photo_data.dart`. Gallery photographs in `assets/images/unsplash` use the 800 px images hosted by upstream, resized by upstream and re-encoded here. Photography from [Unsplash](https://unsplash.com), under the [Unsplash License](https://unsplash.com/license). Filenames are the original Unsplash photo IDs.
- The Yeseva One, Tenor Sans, Raleway, Cinzel Decorative, and B612 Mono font files come verbatim from upstream Wonderous. See the [copyright notices and SIL Open Font License 1.1](assets/fonts/OFL.txt).
- Osprey port and adaptations: MIT License, Copyright (c) 2026 NIMBLESITE PTY LTD, Australia.
- Uses the `@osprey/flosprey` widget API port (BSD-3-Clause upstream Flutter API). This project is not affiliated with, endorsed by, or sponsored by Google, the Flutter Authors, or gskinner.

```text
MIT License

Copyright (c) 2022 gskinner.com

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
