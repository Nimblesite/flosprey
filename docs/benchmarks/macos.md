# ⏱️ macos: startup, frames and memory, the stock Flutter™ SDK and the Osprey port

> Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.

Written by `scripts/bench/bench.py` (Python-flavor Osprey) on Mac16,6 (Apple M4 Max), macOS 26.7.1, Flutter 3.50.3 • channel stable • https://github.com/flutter/flutter.git, Osprey v0.49.0, on the built-in Liquid Retina XDR display (120 Hz); 5-minute load average 15.32 at the start. Every number is over 10 launches per side, the sides alternating; the first launch of each starts cold. The method is on the website's benchmarks page.

- 🧩 **Apps.** Release builds of each app on both sides, each as a 393×852-point window that never takes focus. The stock SDK runs the unmodified upstream Dart (Impeller, Metal), its `defaultTargetPlatform` fixed to Android so it draws the look the port draws; Osprey compiles its port of the same file and FerroUI's C ABI (Skia, Metal) draws it. Wonderous is gskinner's app at 90f5dc3, unmodified, on the SDK side; the Osprey side is its port, still in progress, so not every screen and feature matches yet. Demo, cards and buttons compile the same source on both sides.
- 🚀 **Startup** is from the kernel starting the process (`ri_proc_start_abstime`) to the first frame (Flutter: `waitUntilFirstFrameRasterized`; Osprey: the first frame handed to the GPU), read by the app itself.
- 🎞️ **Frames:** for 5 s after 2.5 s idle, every frame rebuilds, lays out and repaints the whole tree (stock Flutter marks every element and render object dirty). *Build* is building, layout and painting into a display list; *raster* is drawing it with the GPU; *frame* is their sum. Both sides pace frames by vsync ([FLUTTER-HOST-VSYNC]). *Ceiling* is 1000 / frame p50.
- 🧠 **Memory** is the kernel's peak physical footprint of the process (`ri_lifetime_max_phys_footprint`, the figure Activity Monitor and Xcode show), read by the app itself as it exits.

## 🚀 Startup (ms to first frame)

| App | Flutter median | Osprey median | Flutter min–max | Osprey min–max |
|---|---:|---:|---:|---:|
| demo | 162 | 138 | 151–167 | 128–252 |
| cards | 174 | 135 | 158–656 | 118–158 |
| buttons | 162 | 136 | 150–1021 | 125–161 |
| wonderous | 182 | 147 | 166–1209 | 131–184 |

## 🎞️ Frames (whole tree every frame)

| App | Side | Frames/s | Ceiling | Build p50 / p99 (ms) | Raster p50 / p99 (ms) | Frame p50 / p99 (ms) |
|---|---|---:|---:|---:|---:|---:|
| demo | Flutter | 120 | 1116 | 0.62 / 2.12 | 0.27 / 0.64 | 0.89 / 2.75 |
| demo | Osprey | 120 | 275 | 3.52 / 4.30 | 0.09 / 0.16 | 3.63 / 4.40 |
| cards | Flutter | 120 | 1845 | 0.28 / 0.88 | 0.25 / 0.61 | 0.54 / 1.50 |
| cards | Osprey | 120 | 2082 | 0.37 / 1.56 | 0.10 / 0.49 | 0.48 / 1.85 |
| buttons | Flutter | 120 | 972 | 0.75 / 2.29 | 0.27 / 0.65 | 1.02 / 2.88 |
| buttons | Osprey | 120 | 279 | 3.48 / 4.18 | 0.09 / 0.15 | 3.58 / 4.29 |
| wonderous | Flutter | 120 | 1112 | 0.58 / 1.65 | 0.31 / 0.78 | 0.89 / 2.42 |
| wonderous | Osprey | 122 | 2438 | 0.34 / 1.27 | 0.06 / 0.18 | 0.41 / 1.43 |

## 🧠 Memory (MiB, median of launches)

| App | Flutter peak footprint | Osprey peak footprint |
|---|---:|---:|
| demo | 412.9 | 394.5 |
| cards | 413.2 | 390.7 |
| buttons | 429.4 | 381.7 |
| wonderous | 467.9 | 1118.8 |

## 📸 The same pixels

Each side's first frame, screenshotted from its window; *difference* is the comparer's map against the Flutter SDK's frame (CIEDE2000, tolerance 2, the fidelity gate's).

### demo: 0.000% of pixels within dE 2, worst dE 86.85; 0 glyphs, ink at most 0.00 px off

| Flutter | Osprey | Difference |
|---|---|---|
| ![demo Flutter](demo.flutter.png) | ![demo Osprey](demo.osprey.png) | ![demo difference](demo.difference.png) |

### cards: 0.009% of pixels within dE 2, worst dE 91.09; 0 glyphs, ink at most 0.00 px off

| Flutter | Osprey | Difference |
|---|---|---|
| ![cards Flutter](cards.flutter.png) | ![cards Osprey](cards.osprey.png) | ![cards difference](cards.difference.png) |

### buttons: 0.009% of pixels within dE 2, worst dE 91.09; 0 glyphs, ink at most 0.00 px off

| Flutter | Osprey | Difference |
|---|---|---|
| ![buttons Flutter](buttons.flutter.png) | ![buttons Osprey](buttons.osprey.png) | ![buttons difference](buttons.difference.png) |

### wonderous: 0.000% of pixels within dE 2, worst dE 85.45; 0 glyphs, ink at most 0.00 px off

| Flutter | Osprey | Difference |
|---|---|---|
| ![wonderous Flutter](wonderous.flutter.png) | ![wonderous Osprey](wonderous.osprey.png) | ![wonderous difference](wonderous.difference.png) |
