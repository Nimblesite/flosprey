// Which tap or drag a pointer makes. Kept apart from host.c, which needs Apple's SDK, so that
// scripts/tests/host-test.c runs it on any machine.
#pragma once
#include <stdbool.h>

typedef enum { GESTURE_NONE, GESTURE_TAP, GESTURE_MOVE, GESTURE_END } GestureStep;
typedef struct { double x, y, dx, dy; bool down, dragged; } Gesture;

static inline void gesture_press(Gesture *g, double x, double y) { *g = (Gesture){ .x = x, .y = y, .down = true }; }

// A pointer that has travelled 18 points, Flutter's touch slop, drags from then on.
static inline GestureStep gesture_move(Gesture *g, double x, double y) {
    if (!g->down) return GESTURE_NONE;
    g->dx = x - g->x;
    g->dy = y - g->y;
    g->dragged |= g->dx * g->dx + g->dy * g->dy >= 18 * 18;
    return g->dragged ? GESTURE_MOVE : GESTURE_NONE;
}

static inline GestureStep gesture_release(Gesture *g, double x, double y) {
    if (!g->down) return GESTURE_NONE;
    (void)gesture_move(g, x, y);
    g->down = false;
    return g->dragged ? GESTURE_END : GESTURE_TAP;
}

// The system took the pointer away. A drag ends where it is, as in Flutter's DragGestureRecognizer; a press is no tap.
static inline GestureStep gesture_cancel(Gesture *g) {
    bool dragging = g->down && g->dragged;
    g->down = false;
    return dragging ? GESTURE_END : GESTURE_NONE;
}
