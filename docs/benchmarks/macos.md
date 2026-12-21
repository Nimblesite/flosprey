# ⏱️ macos: startup, frames and memory, the stock Flutter™ SDK and the Osprey port

> Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.

Written by `scripts/bench/bench.py` (Python-flavor Osprey) on Mac16,6 (Apple M4 Max), macOS 26.7.1, Flutter 3.50.3 • channel stable • https://github.com/flutter/flutter.git, Osprey v0.49.0, on a 60 Hz 4K external display (Samsung U32J59x); 5-minute load average 7.64 at the start. Every number is over 10 launches per side, the sides alternating; the first launch of each starts cold. The method is on the website's benchmarks page.

- 🧩 **Apps.** Release builds of each app on both sides, each as a 393×852-point window that never takes focus. The stock SDK runs the unmodified upstream Dart (Impeller, Metal), its `defaultTargetPlatform` fixed to Android so it draws the look the port draws; Osprey compiles its port of the same file and FerroUI's C ABI (Skia, Metal) draws it. Wonderous is gskinner's app at 90f5dc3, unmodified, on the SDK side; the Osprey side is its port, still in progress, so not every screen and feature matches yet. Demo, cards and buttons compile the same source on both sides.
- 🚀 **Startup** is from the kernel starting the process (`ri_proc_start_abstime`) to the first frame (Flutter: `waitUntilFirstFrameRasterized`; Osprey: the first frame handed to the GPU), read by the app itself.
- 🎞️ **Frames:** for 5 s after 2.5 s idle, every frame rebuilds, lays out and repaints the whole tree (stock Flutter marks every element and render object dirty). *Build* is building, layout and painting into a display list; *raster* is drawing it with the GPU; *frame* is their sum; its mean is over every frame of every launch. Both sides pace frames by vsync ([FLUTTER-HOST-VSYNC]). *Ceiling* is 1000 / frame p50.
- 🧠 **Memory** is the kernel's peak physical footprint of the process (`ri_lifetime_max_phys_footprint`, the figure Activity Monitor and Xcode show), read by the app itself as it exits.

## 🚀 Startup (ms to first frame)

| App | Flutter median | Osprey median | Flutter min–max | Osprey min–max |
|---|---:|---:|---:|---:|
| demo | 173 | 171 | 165–190 | 152–183 |
| cards | 189 | 167 | 167–706 | 147–176 |
| buttons | 187 | 166 | 171–1113 | 141–174 |
| wonderous | 201 | 168 | 171–1124 | 147–554 |

## 🎞️ Frames (whole tree every frame)

| App | Side | Frames/s | Ceiling | Build p50 / p99 (ms) | Raster p50 / p99 (ms) | Frame mean (ms) | Frame p50 / p99 (ms) |
|---|---|---:|---:|---:|---:|---:|---:|
| demo | Flutter SDK | 60 | 693 | 1.10 / 2.64 | 0.31 / 1.14 | 1.68 | 1.44 / 3.58 |
| demo | Osprey | 60 | 195 | 4.97 / 5.68 | 0.12 / 0.19 | 4.87 | 5.10 / 5.83 |
| cards | Flutter SDK | 60 | 1364 | 0.42 / 1.68 | 0.30 / 1.18 | 1.08 | 0.73 / 2.72 |
| cards | Osprey | 60 | 804 | 0.88 / 3.02 | 0.20 / 0.93 | 1.18 | 1.24 / 3.46 |
| buttons | Flutter SDK | 60 | 607 | 1.29 / 3.02 | 0.32 / 1.25 | 2.07 | 1.64 / 4.05 |
| buttons | Osprey | 60 | 189 | 5.15 / 5.83 | 0.12 / 0.18 | 5.22 | 5.27 / 5.98 |
| wonderous | Flutter SDK | 60 | 665 | 1.04 / 3.09 | 0.44 / 1.87 | 2.11 | 1.50 / 4.91 |
| wonderous | Osprey | 61 | 777 | 1.06 / 3.28 | 0.19 / 0.57 | 1.42 | 1.28 / 3.58 |

## 🧠 Memory (MiB, median of launches)

| App | Flutter peak footprint | Osprey peak footprint |
|---|---:|---:|
| demo | 402.5 | 397.7 |
| cards | 401.6 | 393.5 |
| buttons | 418.6 | 385.7 |
| wonderous | 471.2 | 1131.1 |

## 📸 The same pixels

Each side's first frame, screenshotted from its window; *difference* is the comparer's map against the Flutter SDK's frame (CIEDE2000, tolerance 2, the fidelity gate's).

### demo: 0.022% of pixels within dE 2, worst dE 100.00; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![demo Flutter](demo.flutter.png) | ![demo Osprey](demo.osprey.png) | ![demo difference](demo.difference.png) |

### cards: 0.022% of pixels within dE 2, worst dE 100.00; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![cards Flutter](cards.flutter.png) | ![cards Osprey](cards.osprey.png) | ![cards difference](cards.difference.png) |

### buttons: 0.022% of pixels within dE 2, worst dE 100.00; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![buttons Flutter](buttons.flutter.png) | ![buttons Osprey](buttons.osprey.png) | ![buttons difference](buttons.difference.png) |

### wonderous: 0.024% of pixels within dE 2, worst dE 100.00; 0 glyphs, ink at most 0.00 px off

| Flutter SDK | Osprey | Difference |
|---|---|---|
| ![wonderous Flutter](wonderous.flutter.png) | ![wonderous Osprey](wonderous.osprey.png) | ![wonderous difference](wonderous.difference.png) |
