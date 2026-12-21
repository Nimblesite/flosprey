// [FLUTTER-RENDERER-HOST] Irreducible Apple GCD + C callback bridge for macos.m and ios.m (osprey#797).
// All FerroUI setup, viewport state, rendering, safe-area chrome, smoke logic and benchmarking run in Osprey.
#include "host.h"
#include <TargetConditionals.h>
#include <dispatch/dispatch.h>
#include <mach/mach_time.h>
#include <sys/resource.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// libproc.h ships only in the macOS SDK; libSystem exports this on iOS too.
int proc_pid_rusage(int pid, int flavor, rusage_info_t *buffer);

static bool runtime_ready;
static void (*finish)(int status);

static bool ensure_osprey(void) {
    if (!runtime_ready) runtime_ready = (osprey_main() == 0);
    return runtime_ready;
}

static void after(double seconds, dispatch_block_t block) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), block);
}

static FerroStatus render(__unused void *data, __unused FerroHandle object, int64_t context) {
    int64_t action = osprey_flosprey_ferroui_render(context);
    if (action > 0) after(action / 1000.0, ^{ osprey_flosprey_ferroui_benchMeasure(); });
    else if (action == -1) dispatch_async(dispatch_get_main_queue(), ^{ osprey_flosprey_ferroui_benchNext(); });
    else if (action == -2 && finish) finish(0);
    return FERRO_OK;
}

static void sync_text_focus(FerroHandle object) {
    static bool focused;
    bool requested = osprey_flosprey_ferroui_textFocus() != 0;
    if (focused == requested) return;
    const int64_t property = ferro_property_id("Focusable", -1);
    if (ferro_set_bool(object, property, requested) < 0) return;
    focused = requested && ferro_focus(object) >= 0;
}

static FerroStatus queue_keyboard(FerroHandle object, const char *value, bool text) {
    if (!value || !*value || osprey_flosprey_ferroui_textFocus() == 0) return FERRO_OK;
    char *copy = strdup(value);
    if (!copy) return FERRO_OK;
    dispatch_async(dispatch_get_main_queue(), ^{
        osprey_flosprey_ferroui_keyboard(text ? copy : "", text ? "" : copy);
        sync_text_focus(object);
        free(copy);
    });
    return 1;
}

static FerroStatus text_input(__unused void *data, FerroHandle object, int32_t kind) {
    if (kind == FERRO_INPUT_TEXT) return queue_keyboard(object, ferro_event_text(), true);
    if (kind == FERRO_INPUT_LOST_FOCUS) return queue_keyboard(object, "Blur", false);
    return FERRO_OK;
}

static FerroStatus key_down(__unused void *data, FerroHandle object, int32_t kind,
                            __unused int64_t key, __unused int64_t modifiers) {
    if (kind != FERRO_KEY_DOWN) return FERRO_OK;
    const char *name = ferro_event_key();
    if (!name) return FERRO_OK;
    if (strcmp(name, "Return") && strcmp(name, "Enter") && strcmp(name, "Escape") &&
        strcmp(name, "Back") && strcmp(name, "Backspace") && strcmp(name, "BackSpace")) return FERRO_OK;
    return queue_keyboard(object, name, false);
}

static FerroStatus pointer(__unused void *data, FerroHandle object, int32_t kind, double x, double y,
                           __unused int64_t modifiers) {
    static double start_x, start_y;
    static bool down, dragged;
    if (kind == FERRO_POINTER_PRESSED) {
        start_x = x;
        start_y = y;
        down = true;
        dragged = false;
        return 1;
    }
    if (!down) return FERRO_OK;
    double dx = x - start_x, dy = y - start_y;
    bool moving = kind == FERRO_POINTER_MOVED;
    down = moving;
    dragged |= dx * dx + dy * dy >= 18 * 18;
    if (dragged) {
        double origin_x = start_x, origin_y = start_y;
        dispatch_async(dispatch_get_main_queue(), ^{ osprey_flosprey_ferroui_drag(origin_x, origin_y, dx, dy, moving); });
    }
    else if (!moving) dispatch_async(dispatch_get_main_queue(), ^{
        osprey_flosprey_ferroui_tap(x, y);
        sync_text_focus(object);
    });
    return 1;
}

bool host_start(const char *folder, double ratio, const char *home, const char *language) {
    (void)setenv("FLOSPREY_HOST_HOME", home, 0);
    if (language) (void)setenv("FLOSPREY_HOST_LANGUAGE", language, 0);
#if TARGET_OS_IOS
    (void)setenv("FLOSPREY_HOST_HAN_FONT", "PingFang SC", 0);
#endif
    return ensure_osprey() && osprey_flosprey_ferroui_start(folder, ratio) == 0;
}

void host_show(FerroHandle view) {
    int64_t cls = ferro_class_register("FlospreyView", -1, FERRO_BASE_CONTROL);
    ferro_class_on_render(cls, render);
    ferro_class_on_pointer(cls, pointer);
    ferro_class_on_input(cls, text_input);
    ferro_class_on_key(cls, key_down);
    ferro_class_set_text_input(cls, true);
    osprey_flosprey_ferroui_attach(view, cls);
}

void host_resize(double w, double h, double t) { osprey_flosprey_ferroui_resize(w, h, t); }

static void smoke(int64_t step, int64_t taps) {
    after(step == 0 ? 1.5 : 0.7, ^{
        int64_t more = osprey_flosprey_ferroui_smoke(step, taps);
        fflush(stdout);
        if (more > 0) smoke(step + 1, taps);
        else if (finish) finish(0);
    });
}

bool host_benchmarking(void) { return ensure_osprey() && osprey_flosprey_ferroui_benchmarking() != 0; }

void host_drive(const char *name, void (*done)(int status)) {
    finish = done;
    int64_t taps = osprey_flosprey_ferroui_smokeTaps(name);
    if (taps >= 0) smoke(0, taps);
    if (host_benchmarking()) osprey_flosprey_ferroui_benchStart();
}

// The Apple app ABI cannot pass FerroGradientStop or FerroBuffer by value.
void *host_stops(int64_t count) {
    return count >= 2 && count <= INT32_MAX ? calloc((size_t)count, sizeof(FerroGradientStop)) : NULL;
}

bool host_set_stop(void *stops, int64_t count, int64_t index, double offset, int64_t argb) {
    if (!stops || index < 0 || index >= count) return false;
    ((FerroGradientStop *)stops)[index] = (FerroGradientStop){ offset, argb };
    return true;
}

int64_t host_tint_bitmap(int64_t bitmap, int64_t argb, int32_t blend_mode) {
    FerroBuffer buf = { .layout = FERRO_BUFFER_LAYOUT };
    int64_t lock = ferro_buffer_lock((FerroHandle)bitmap, FERRO_BUFFER_READ_WRITE, &buf);
    if (lock <= 0) return bitmap;
    uint32_t ta = (uint32_t)((argb >> 24) & 0xFF), tr = (uint32_t)((argb >> 16) & 0xFF);
    uint32_t tg = (uint32_t)((argb >> 8) & 0xFF), tb = (uint32_t)(argb & 0xFF);
    bool bgra = buf.format == FERRO_PIXEL_BGRA8888, premul = buf.alpha == FERRO_ALPHA_PREMUL;
    for (int32_t y = 0; y < buf.height; y++) {
        uint8_t *row = (uint8_t *)buf.data + (size_t)y * (size_t)buf.stride;
        for (int32_t x = 0; x < buf.width; x++) {
            uint8_t *p = row + (size_t)x * 4;
            uint32_t a = p[3], out_a = (ta * a + 127) / 255;
            uint32_t r = bgra ? p[2] : p[0], g = p[1], b = bgra ? p[0] : p[2];
            uint32_t out_r = blend_mode == 1 ? (((r * tr + 127) / 255) * ta + 127) / 255 : (premul ? (tr * out_a + 127) / 255 : tr);
            uint32_t out_g = blend_mode == 1 ? (((g * tg + 127) / 255) * ta + 127) / 255 : (premul ? (tg * out_a + 127) / 255 : tg);
            uint32_t out_b = blend_mode == 1 ? (((b * tb + 127) / 255) * ta + 127) / 255 : (premul ? (tb * out_a + 127) / 255 : tb);
            p[0] = (uint8_t)(bgra ? out_b : out_r); p[1] = (uint8_t)out_g;
            p[2] = (uint8_t)(bgra ? out_r : out_b); p[3] = (uint8_t)out_a;
        }
    }
    ferro_buffer_release(lock);
    return bitmap;
}

// [FLUTTER-BENCH] The kernel's own record of this process, read the same way on macOS and iOS.
static bool usage(struct rusage_info_v4 *info) {
    return proc_pid_rusage(getpid(), RUSAGE_INFO_V4, (rusage_info_t *)info) == 0;
}

int64_t host_peak_footprint(void) {
    struct rusage_info_v4 info;
    return usage(&info) ? (int64_t)info.ri_lifetime_max_phys_footprint : -1;
}

int64_t host_since_launch_ns(void) {
    struct rusage_info_v4 info;
    mach_timebase_info_data_t base;
    if (!usage(&info) || mach_timebase_info(&base) != KERN_SUCCESS) return -1;
    return (int64_t)((mach_absolute_time() - info.ri_proc_start_abstime) * base.numer / base.denom);
}
