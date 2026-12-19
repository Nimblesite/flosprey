/* [FLUTTER-RENDERER-FIDELITY] Minimal C11 pixel-buffer accessor for locked FerroUI C ABI bitmaps. */
#include <stdint.h>
#include <stdlib.h>

enum { CMP_BGRA8888 = 1, CMP_ALPHA_PREMUL = 0 };

uint8_t *cmp_alloc(int64_t bytes) {
    return bytes > 0 ? (uint8_t *)calloc((size_t)bytes, 1) : NULL;
}

void cmp_free(uint8_t *buf) {
    free(buf);
}

static uint8_t unpremul(uint8_t c, uint8_t a) {
    uint32_t v = ((uint32_t)c * 255u + (uint32_t)(a / 2u)) / (uint32_t)a;
    return (uint8_t)(v > 255u ? 255u : v);
}

int64_t cmp_pixel(int64_t addr, int64_t stride, int64_t fmt, int64_t alpha, int64_t x, int64_t y) {
    const uint8_t *p = (const uint8_t *)(uintptr_t)addr + (size_t)y * (size_t)stride + (size_t)x * 4u;
    uint8_t r = fmt == CMP_BGRA8888 ? p[2] : p[0];
    uint8_t g = p[1];
    uint8_t b = fmt == CMP_BGRA8888 ? p[0] : p[2];
    uint8_t a = p[3];
    if (alpha == CMP_ALPHA_PREMUL && a > 0u && a < 255u) {
        r = unpremul(r, a);
        g = unpremul(g, a);
        b = unpremul(b, a);
    }
    return ((int64_t)r << 24) | ((int64_t)g << 16) | ((int64_t)b << 8) | (int64_t)a;
}

void cmp_put_pixel(uint8_t *buf, int64_t width, int64_t x, int64_t y, int64_t rgba) {
    uint8_t *p = buf + ((size_t)y * (size_t)width + (size_t)x) * 4u;
    p[0] = (uint8_t)((rgba >> 24) & 0xFF);
    p[1] = (uint8_t)((rgba >> 16) & 0xFF);
    p[2] = (uint8_t)((rgba >> 8) & 0xFF);
    p[3] = (uint8_t)(rgba & 0xFF);
}
