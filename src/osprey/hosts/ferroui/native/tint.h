// Tints the pixels of a locked bitmap. The includer declares FerroBuffer: host.c through ferroui.h, and
// scripts/tests/host-test.c itself, so that the test needs no FerroUI library.
#pragma once
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

static inline uint32_t tint_scale(uint32_t a, uint32_t b) { return (a * b + 127) / 255; }

// Whether every pixel is 4 bytes with its alpha last, inside the memory the lock gave.
static inline bool tint_fits(const FerroBuffer *buf) {
    return (buf->format == FERRO_PIXEL_BGRA8888 || buf->format == FERRO_PIXEL_RGBA8888) && buf->data
        && buf->width > 0 && buf->height > 0 && buf->stride >= (int64_t)buf->width * 4
        && buf->length >= (int64_t)buf->stride * buf->height;
}

static inline uint8_t tint_channel(uint32_t old, uint32_t tint, uint32_t tint_alpha, uint32_t out_alpha, bool modulate, bool premul) {
    if (modulate) return (uint8_t)tint_scale(tint_scale(old, tint), tint_alpha);
    return (uint8_t)(premul ? tint_scale(tint, out_alpha) : tint);
}

// Answers false, with no pixel changed, for a bitmap it cannot tint.
static inline bool tint_pixels(const FerroBuffer *buf, int64_t argb, int32_t blend_mode) {
    if (!tint_fits(buf)) return false;
    uint32_t alpha = (uint32_t)(argb >> 24) & 0xFF, red = (uint32_t)(argb >> 16) & 0xFF;
    uint32_t green = (uint32_t)(argb >> 8) & 0xFF, blue = (uint32_t)argb & 0xFF;
    bool bgra = buf->format == FERRO_PIXEL_BGRA8888, premul = buf->alpha == FERRO_ALPHA_PREMUL, modulate = blend_mode == 1;
    uint32_t first = bgra ? blue : red, third = bgra ? red : blue;
    for (int32_t y = 0; y < buf->height; y++) {
        uint8_t *row = buf->data + (size_t)y * (size_t)buf->stride;
        for (uint8_t *p = row; p < row + (size_t)buf->width * 4; p += 4) {
            uint32_t out = tint_scale(alpha, p[3]);
            p[0] = tint_channel(p[0], first, alpha, out, modulate, premul);
            p[1] = tint_channel(p[1], green, alpha, out, modulate, premul);
            p[2] = tint_channel(p[2], third, alpha, out, modulate, premul);
            p[3] = (uint8_t)out;
        }
    }
    return true;
}
