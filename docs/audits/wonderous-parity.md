# Wonderous home entrance: parity with upstream

[FLUTTER-APP-WONDEROUS] The home screen's first second, frame by frame, against upstream Wonderous 90f5dc3.

## Method

- **Upstream frames.** The unmodified Wonderous 90f5dc3 ran under stock Flutter in a widget test at 393×852 logical px, 3× (1179×2556). It was pumped every 100 ms from the first build (`-0000` to `-1000`), plus one settled frame. These frames are never published ([AGENTS.md](../../AGENTS.md)).
- **Port frames.** A headless film build of the Osprey app draws through FerroUI's C ABI at the same size and scale. Frames arrive every 100 ms on the same clock: upstream ms `r` is port frame `1000 + r`.
- **Score.** The share of pixels within CIEDE2000 dE 2 of upstream, from the repository's fidelity comparer.
- **Wonders.** Great Wall (upstream page 0, port id 1) and Colosseum (upstream page 2, port id 3).

## Results

| upstream ms | Great Wall before | Great Wall now | Colosseum before | Colosseum now |
|---|---|---|---|---|
| 0 | 100% | 100% | 100% | 100% |
| 100 | 0.0% | 100% | 0.0% | 100% |
| 200 | 0.0% | 99.5% | 0.0% | 98.8% |
| 300 | 0.5% | 99.0% | 0.5% | 95.4% |
| 400 | 95.0% | 96.9% | 93.0% | 94.3% |
| 500–1000 | 93.2–93.3% | 95.0–95.2% | 93.3–93.5% | 94.6–94.7% |
| settled | 93.4% | 95.2% | 93.5% | 94.8% |

"Before" is the port at 1b52f01. "Now" is the port with the three fixes below.

## What was wrong, and the fixes

1. **The fade started a frame early.** `fadeIn()` comes from flutter_animate 4.5.2. It plays from `Future.delayed(Duration.zero)`, so its ticker starts on the frame after the screen builds. The illustration's controller starts on the build frame itself. The port now times the fade from the next frame (`_fade` in `wonderous_app.dart`).
2. **The fade was applied draw by draw.** Flutter fades the composited stack in one `saveLayer`. FerroUI's `ferro_draw_push_opacity` fades each draw on its own, so the leaves showed through the gradients. At a ⅓ fade the port's mean luma was 94.7, where a group fade predicts 60.4. The C ABI has no group-layer call. Over the opaque black backdrop, a black scrim at `1 − opacity` gives exactly the same pixels. The port now draws that scrim, with the limitation recorded in a comment in `homeScreen`.
3. **The title sat 3–4 px low.** Upstream's `WonderTitleText` is a `RichText`, and the Flutter SDK's `RichText` never merges `DefaultTextStyle`. The port's `RichText` did merge it, so the title picked up Material's `bodyMedium` `leadingDistribution: even`. Upstream gets proportional leading. The fix is in the framework (`_layoutRichText` in `rendering.dart`), and the title is now a `RichText` built from upstream's spans.

The fixes also tidy one detail. Upstream's `PageController` starts at page `800 + index`, so `ExpandingDotsEffect` expands no dot. All 8 dots are 8 px, and the port's dots now are too.

## What is left (settled, about 5%)

- Leaf edges, where image resampling differs.
- Cloud texture and position.
- Sky grain.
- The title's shadow edge.

## Not yet automated

The film harness and upstream frames live outside git (`target/film`, scratch). Gating these numbers in CI needs the upstream frames from a `_stock-flutter-*` target and a fidelity fixture for the home screen. That is the open [FLUTTER-APP-WONDEROUS] item in [the plan](../plans/flosprey.md).
