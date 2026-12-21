# ⏱️ Startup, frame rate and memory: the stock Flutter™ SDK and the Osprey port

> Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.

Written by `scripts/bench/bench.py` (Python-flavor Osprey) on Mac16,6 (Apple M4 Max), macOS 26.7.1, Flutter 3.50.3 • channel stable • https://github.com/flutter/flutter.git, Osprey v0.49.0, on the built-in Liquid Retina XDR display; 5-minute load average 8.32 at the start. Other work shares the machine, so read medians and minimums. Every number is over 10 runs per side, the sides alternating; the first run of each starts cold.

- 🧩 **Same app, same pixels.** The stock Flutter SDK runs the unmodified upstream Dart as a macOS release build (Impeller, Metal); Osprey compiles its port of the same file and FerroUI's C ABI (Skia, Metal) draws it. Both windows are 393×852 points at 2× on the same display, and neither takes focus. The stock SDK build's `defaultTargetPlatform` is fixed to Android, its only change, so it takes the Android look the port and the fidelity references draw; Roboto is bundled.
- 🏛️ **Wonderous** is a whole app: stock Flutter runs gskinner's own Wonderous (90f5dc3, MIT), unmodified with its own look; Osprey runs the port, whose home screens follow that commit and whose other screens are still being ported, so its row compares the same app, not the same pixels. Wonderous's first frame is its own, before its data has loaded.
- 🚀 **Startup** is from the moment the runner starts the process to the first frame rasterized (Flutter: `waitUntilFirstFrameRasterized`; Osprey: the first frame handed to the GPU).
- 🧠 **Memory** is what macOS's `/usr/bin/time -l` reports for the whole process over its run (startup, 2.5 s idle, 5 s of frames): *peak footprint* is the kernel's `phys_footprint` high-water mark, the figure Activity Monitor shows as Memory; *max RSS* is the resident set's peak, shared framework pages included.
- 🎞️ **Frames:** for 5 s every frame rebuilds, lays out and repaints the whole tree. That is what the Osprey host does for each frame; stock Flutter is made to by marking every element and render object dirty. *Build* is building, layout and painting into a display list (the Flutter SDK's UI thread; the Osprey frame); *raster* is drawing that list with the GPU. Both sides pace frames by vsync, so frames/s is the display's refresh rate ([FLUTTER-HOST-VSYNC]). *Ceiling* is 1000 / frame p50, the rate the per-frame work alone allows; Flutter builds and rasters on separate threads that overlap, so its real ceiling is up to 1000 / max(build, raster).

## 🚀 Startup (ms to first frame)

| App | Flutter median | Osprey median | Flutter min–max | Osprey min–max |
|---|---:|---:|---:|---:|
| demo | 187 | 160 | 162–1460 | 143–687 |
| cards | 173 | 135 | 150–935 | 121–507 |
| buttons | 180 | 158 | 148–966 | 135–533 |
| wonderous | 189 | 154 | 182–1319 | 133–533 |

## 🎞️ Frames (whole tree every frame)

| App | Side | Frames/s | Ceiling | Build p50 / p99 (ms) | Raster p50 / p99 (ms) | Frame p50 / p99 (ms) |
|---|---|---:|---:|---:|---:|---:|
| demo | Flutter SDK | 120 | 1257 | 0.56 / 0.67 | 0.23 / 0.34 | 0.79 / 0.98 |
| demo | Osprey | 120 | 268 | 3.59 / 4.45 | 0.12 / 0.16 | 3.71 / 4.74 |
| cards | Flutter SDK | 120 | 1934 | 0.28 / 0.91 | 0.22 / 0.69 | 0.51 / 1.58 |
| cards | Osprey | 121 | 2052 | 0.38 / 1.77 | 0.10 / 0.58 | 0.48 / 2.20 |
| buttons | Flutter SDK | 120 | 1169 | 0.62 / 1.55 | 0.22 / 0.52 | 0.85 / 2.04 |
| buttons | Osprey | 120 | 274 | 3.51 / 4.20 | 0.11 / 0.18 | 3.63 / 4.34 |
| wonderous | Flutter SDK | 120 | 1046 | 0.64 / 1.78 | 0.31 / 0.94 | 0.95 / 2.69 |
| wonderous | Osprey | 124 | 1196 | 0.72 / 2.58 | 0.08 / 0.68 | 0.83 / 2.77 |

## 🧠 Memory (MiB, median of runs)

| App | Flutter peak footprint | Osprey peak footprint | Flutter max RSS | Osprey max RSS |
|---|---:|---:|---:|---:|
| demo | 423.9 | 394.9 | 114.2 | 102.7 |
| cards | 412.7 | 390.9 | 112.3 | 101.6 |
| buttons | 428.7 | 381.7 | 131.2 | 101.5 |
| wonderous | 469.4 | 1106.2 | 145.9 | 359.2 |

## 📸 The same pixels

Each side's first frame, screenshotted from its window; *difference* is the comparer's map against the Flutter SDK's frame (CIEDE2000, tolerance 2, the fidelity gate's).

### demo: 99.946% of pixels within dE 2, worst dE 46.90; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![demo Flutter](demo.flutter.png) | ![demo Osprey](demo.osprey.png) | ![demo difference](demo.difference.png) |

### cards: 99.851% of pixels within dE 2, worst dE 46.90; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![cards Flutter](cards.flutter.png) | ![cards Osprey](cards.osprey.png) | ![cards difference](cards.difference.png) |

### buttons: 61.147% of pixels within dE 2, worst dE 87.55; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![buttons Flutter](buttons.flutter.png) | ![buttons Osprey](buttons.osprey.png) | ![buttons difference](buttons.difference.png) |

### wonderous: 83.779% of pixels within dE 2, worst dE 85.02; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![wonderous Flutter](wonderous.flutter.png) | ![wonderous Osprey](wonderous.osprey.png) | ![wonderous difference](wonderous.difference.png) |
