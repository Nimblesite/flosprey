// [FLUTTER-RENDERER-HOST] The platform-neutral part of the native host (host.h): the Flutter control, its frames,
// taps, smoke runs and the benchmark ([FLUTTER-BENCH]) in the line format scripts/bench/bench.py reads: `first <ns
// since epoch>` once the first frame is up, then after `BENCH_IDLE_MS` (the screenshot) `frame <ns since epoch>
// <build ns> <raster ns>` for each frame of `BENCH_SECONDS` in which every frame asks for the next, drawn as the
// display shows them ([FLUTTER-HOST-VSYNC]: a frame is asked for once the last one is rendered).
#include "host.h"
#include <dispatch/dispatch.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static FerroHandle content;
static int64_t generation_property, generation;
static double width, height, top;
static void (*finish)(int status);

enum phase { IDLE, STARTING, WAITING, MEASURING };
static struct {
    enum phase phase;
    FILE *out;
    uint64_t deadline, build;
} bench;

static uint64_t now_ns(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW); }
static uint64_t epoch_ns(void) { return clock_gettime_nsec_np(CLOCK_REALTIME); }
static uint64_t env_u64(const char *name) { const char *v = getenv(name); return v ? strtoull(v, NULL, 10) : 0; }
static void after(double seconds, dispatch_block_t block) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), block);
}

// Asks the view to render again: the generation is a property that affects rendering.
static void redraw(void) { ferro_set_i64(content, generation_property, ++generation); }

// Records one frame of the app below `top`, with a tap at `x`, `y` of the view or none.
static void frame(bool tapped, double x, double y) {
    if (width <= 0 || height <= top) return;
    uint64_t started = now_ns();
    if (osprey_flutter_ferroui_frame(width, height - top, tapped, x, y - top) < 0) fprintf(stderr, "refused frame\n");
    bench.build = now_ns() - started;
    redraw();
}

static void measure(void) {
    bench.deadline = now_ns() + env_u64("BENCH_SECONDS") * NSEC_PER_SEC;
    bench.phase = MEASURING;
    frame(false, 0, 0);
}

// What a rendered frame leads to in a benchmark: the first is announced, then each measured one asks for the next.
static void rendered(uint64_t raster) {
    if (bench.phase == STARTING) {
        fprintf(bench.out, "first %llu\n", epoch_ns());
        fflush(bench.out);
        bench.phase = WAITING;
        after(env_u64("BENCH_IDLE_MS") / 1000.0, ^{ measure(); });
    } else if (bench.phase == MEASURING) {
        fprintf(bench.out, "frame %llu %llu %llu\n", epoch_ns(), bench.build, raster);
        if (now_ns() < bench.deadline) dispatch_async(dispatch_get_main_queue(), ^{ frame(false, 0, 0); });
        else { bench.phase = IDLE; fclose(bench.out); finish(0); }
    }
}

static FerroStatus render(__unused void *data, __unused FerroHandle object, int64_t context) {
    uint64_t started = now_ns();
    ferro_draw_push_transform(context, 1, 0, 0, 1, 0, top);
    osprey_flutter_ferroui_render(context);
    ferro_draw_pop(context);
    if (top > 0) ferro_draw_rect(context, 0, 0, width, top, 0, 0, ferro_draw_brush(osprey_flutter_ferroui_topColour(width)), 0);
    if (generation > 0) rendered(now_ns() - started);
    return FERRO_OK;
}

// A released pointer is a tap, recorded once the callback returns.
static FerroStatus pointer(__unused void *data, __unused FerroHandle object, int32_t kind, double x, double y,
                           __unused int64_t modifiers) {
    if (kind != FERRO_POINTER_RELEASED) return FERRO_OK;
    dispatch_async(dispatch_get_main_queue(), ^{ frame(true, x, y); });
    return 1;
}

bool host_start(const char *folder, double ratio) {
    if (osprey_main() != 0 || ferro_app_init_hosted(0) != FERRO_OK) {
        fprintf(stderr, "the app did not start: %s\n", ferro_last_error());
        return false;
    }
    return osprey_flutter_ferroui_start(folder, ratio) == 0;
}

void host_show(FerroHandle view) {
    int64_t class = ferro_class_register("FlutterView", -1, FERRO_BASE_CONTROL);
    generation_property = ferro_property_register(class, "Generation", -1, FERRO_SIGNAL_I64, 0, NULL,
                                                  FERRO_PROPERTY_AFFECTS_RENDER);
    ferro_class_on_render(class, render);
    ferro_class_on_pointer(class, pointer);
    content = ferro_create(class);
    ferro_set_handle(view, ferro_property_id("Content", -1), content);
}

void host_resize(double w, double h, double t) {
    width = w, height = h, top = t;
    frame(false, 0, 0);
}

// Step `step` of a smoke run of `taps`, 0.7 s after the last one's frame (the first after 1.5 s).
static void smoke(int64_t step, int64_t taps) {
    after(step == 0 ? 1.5 : 0.7, ^{
        osprey_flutter_ferroui_smoke(width, height - top, step, taps);
        fflush(stdout);
        redraw();
        if (step < taps) smoke(step + 1, taps);
        else if (finish) finish(0);
    });
}

bool host_benchmarking(void) { return getenv("BENCH_OUT") != NULL; }

void host_drive(const char *name, void (*done)(int status)) {
    finish = done;
    const char *taps = getenv(name);
    if (taps != NULL && *taps != '\0') smoke(0, atoll(taps));
    if (!host_benchmarking()) return;
    bench.out = fopen(getenv("BENCH_OUT"), "w");
    if (bench.out == NULL) { perror("BENCH_OUT"); return; }
    bench.phase = STARTING;
    redraw();
}
