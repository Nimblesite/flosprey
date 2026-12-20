// [FLUTTER-RENDERER-HOST] The native FerroUI host of a Dart-flavor Flutter app, shared by its iOS (ios.m) and macOS
// (macos.m) shells: one FerroUI view whose control replays the frame the Osprey app recorded last. The app records a
// frame on each layout and tap, called from here, never inside a FerroUI callback (osprey#797).
#pragma once
#include <stdbool.h>
#include <stdint.h>
#include "ferroui.h"

// The exports of the Osprey app (src/osprey/hosts/ferroui/app.ospml and its entry), as `osprey build` declares them.
int32_t osprey_main(void);
int64_t osprey_flutter_ferroui_start(const char *folder, double ratio);
int64_t osprey_flutter_ferroui_frame(double w, double h, bool tapped, double x, double y);
int64_t osprey_flutter_ferroui_render(int64_t context);
int64_t osprey_flutter_ferroui_topColour(double width);
int64_t osprey_flutter_ferroui_smoke(double w, double h, int64_t step, int64_t taps);

// Starts the Osprey app and FerroUI (hosted: the platform's loop runs) and serves the fonts in `folder` for a
// display of `ratio` pixels a point: false, with the reason logged, when one fails.
bool host_start(const char *folder, double ratio);

// Puts the Flutter control into the FerroUI view `view`.
void host_show(FerroHandle view);

// The view is `width` by `height` with `top` of it under the status bar: records a frame at that size.
void host_resize(double width, double height, double top);

// Runs `OSPREY_*_SMOKE_TAPS` taps when the variable `name` asks for them, and the benchmark when `BENCH_OUT` does;
// `finish` ends the app once a smoke run or a benchmark is done.
void host_drive(const char *name, void (*finish)(int status));

// Whether `BENCH_OUT` asks for a benchmark run, which opens without taking focus.
bool host_benchmarking(void);
