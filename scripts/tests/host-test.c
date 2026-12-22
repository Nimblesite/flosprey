// The native host's own logic, run on any machine (scripts/test_scripts.py): which taps and drags a pointer
// makes, and how a bitmap is tinted. Built with AddressSanitizer, so a pixel outside the bitmap fails.
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// The fields and values of scripts/ferroui-capi-version's ferroui.h that tint.h reads.
#define FERRO_PIXEL_BGRA8888 1
#define FERRO_PIXEL_RGBA8888 2
#define FERRO_PIXEL_RGB565 3
#define FERRO_PIXEL_GRAY8 4
#define FERRO_ALPHA_PREMUL 0
#define FERRO_ALPHA_UNPREMUL 1
typedef struct { int32_t format, alpha, width, height, stride; uint8_t *data; int64_t length; } FerroBuffer;

#include "gesture.h"
#include "tint.h"

static void taps_and_drags(void) {
    Gesture g = { 0 };
    assert(gesture_move(&g, 50, 50) == GESTURE_NONE && gesture_release(&g, 50, 50) == GESTURE_NONE);
    gesture_press(&g, 10, 20);
    assert(gesture_move(&g, 20, 30) == GESTURE_NONE);
    assert(gesture_release(&g, 20, 30) == GESTURE_TAP && gesture_release(&g, 20, 30) == GESTURE_NONE);
    gesture_press(&g, 10, 20);
    assert(gesture_move(&g, 10, 37) == GESTURE_NONE && gesture_move(&g, 10, 38) == GESTURE_MOVE);
    assert(g.dx == 0 && g.dy == 18);
    // Back at the start it is still a drag.
    assert(gesture_move(&g, 10, 20) == GESTURE_MOVE && gesture_release(&g, 15, 20) == GESTURE_END && g.dx == 5);
}

static void lost_pointer(void) {
    Gesture g = { 0 };
    assert(gesture_cancel(&g) == GESTURE_NONE);
    gesture_press(&g, 0, 0);
    assert(gesture_cancel(&g) == GESTURE_NONE);
    // Nothing is held any more, so a pointer passing over neither drags nor taps.
    assert(gesture_move(&g, 100, 0) == GESTURE_NONE && gesture_release(&g, 0, 0) == GESTURE_NONE);
    gesture_press(&g, 0, 0);
    assert(gesture_move(&g, 0, -40) == GESTURE_MOVE);
    assert(gesture_cancel(&g) == GESTURE_END && g.dx == 0 && g.dy == -40);
    assert(gesture_move(&g, 100, 0) == GESTURE_NONE && gesture_cancel(&g) == GESTURE_NONE);
    // A lost capture reported after the release changes nothing.
    gesture_press(&g, 0, 0);
    assert(gesture_release(&g, 0, 0) == GESTURE_TAP && gesture_cancel(&g) == GESTURE_NONE);
}

// Tints one row of pixels, held in memory of exactly its size, and expects `want`.
static void tint_row(int32_t format, int32_t alpha, int32_t mode, const uint8_t (*was)[4], const uint8_t (*want)[4], int32_t width) {
    size_t size = (size_t)width * 4;
    uint8_t *data = malloc(size);
    memcpy(data, was, size);
    FerroBuffer buf = { format, alpha, width, 1, (int32_t)size, data, (int64_t)size };
    assert(tint_pixels(&buf, 0x80FF4000, mode));
    assert(memcmp(data, want, size) == 0);
    free(data);
}

static void colours(void) {
    const uint8_t opaque[2][4] = { { 200, 100, 50, 255 }, { 0, 0, 0, 0 } };
    tint_row(FERRO_PIXEL_RGBA8888, FERRO_ALPHA_PREMUL, 0, opaque, (const uint8_t[2][4]){ { 128, 32, 0, 128 }, { 0, 0, 0, 0 } }, 2);
    tint_row(FERRO_PIXEL_BGRA8888, FERRO_ALPHA_PREMUL, 0, opaque, (const uint8_t[2][4]){ { 0, 32, 128, 128 }, { 0, 0, 0, 0 } }, 2);
    tint_row(FERRO_PIXEL_RGBA8888, FERRO_ALPHA_UNPREMUL, 0, opaque, (const uint8_t[2][4]){ { 255, 64, 0, 128 }, { 255, 64, 0, 0 } }, 2);
    tint_row(FERRO_PIXEL_RGBA8888, FERRO_ALPHA_PREMUL, 1, opaque, (const uint8_t[2][4]){ { 100, 13, 0, 128 }, { 0, 0, 0, 0 } }, 2);
    tint_row(FERRO_PIXEL_BGRA8888, FERRO_ALPHA_PREMUL, 1, opaque, (const uint8_t[2][4]){ { 0, 13, 25, 128 }, { 0, 0, 0, 0 } }, 2);
}

static void padding_is_kept(void) {
    uint8_t data[2 * 8];
    memset(data, 0xFF, sizeof data);
    assert(tint_pixels(&(FerroBuffer){ FERRO_PIXEL_RGBA8888, FERRO_ALPHA_PREMUL, 1, 2, 8, data, sizeof data }, 0xFF000000, 0));
    const uint8_t row[8] = { 0, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF };
    assert(memcmp(data, row, 8) == 0 && memcmp(data + 8, row, 8) == 0);
}

// Each bitmap here holds fewer bytes than 4 a pixel, or says so: none may be read or written.
static void refused(void) {
    uint8_t *data = calloc(1, 8);
    const FerroBuffer bad[] = {
        { FERRO_PIXEL_GRAY8, 0, 4, 2, 4, data, 8 }, { FERRO_PIXEL_RGB565, 0, 2, 2, 4, data, 8 },
        { 0, 0, 1, 2, 4, data, 8 }, { FERRO_PIXEL_RGBA8888, 0, 2, 1, 8, NULL, 8 },
        { FERRO_PIXEL_RGBA8888, 0, 2, 2, 4, data, 8 }, { FERRO_PIXEL_RGBA8888, 0, 2, 2, 8, data, 8 },
        { FERRO_PIXEL_RGBA8888, 0, 2, 1, -8, data, 8 }, { FERRO_PIXEL_RGBA8888, 0, 0x40000001, 1, 8, data, 8 },
        { FERRO_PIXEL_RGBA8888, 0, 0, 1, 8, data, 8 }, { FERRO_PIXEL_RGBA8888, 0, 2, -1, 8, data, 8 },
    };
    for (size_t i = 0; i < sizeof bad / sizeof *bad; i++) assert(!tint_pixels(&bad[i], 0xFFFFFFFF, 0));
    for (int i = 0; i < 8; i++) assert(data[i] == 0);
    free(data);
}

int main(void) {
    taps_and_drags();
    lost_pointer();
    colours();
    padding_is_kept();
    refused();
    return 0;
}
