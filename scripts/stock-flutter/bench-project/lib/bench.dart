// [FLUTTER-BENCH] Stock Flutter's side of scripts/bench/bench.py, for any app already passed to `runApp`. It reports, in
// the line format bench.py reads from BENCH_OUT: `first <ns since epoch>` when the first frame is rasterized, then
// after BENCH_IDLE_MS (the screenshot) `frame <raster finish ns> <build ns> <raster ns>` for every frame of
// BENCH_SECONDS in which the whole tree is rebuilt, laid out and repainted, which is the work the Osprey host does for
// each of its frames.
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

final Map<String, String> env = Platform.environment;
final IOSink out = File(env['BENCH_OUT']!).openWrite();
final List<FrameTiming> timings = [];
bool measuring = false;

/// Starts the bench once the app's binding exists: waits for the first rasterized frame.
void startBench() =>
    unawaited(WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) => firstFrame()));

void firstFrame() {
  out.writeln('first ${DateTime.now().microsecondsSinceEpoch * 1000}');
  // Flushed now: bench.py screenshots the window once it sees this line.
  unawaited(out.flush());
  Timer(Duration(milliseconds: int.parse(env['BENCH_IDLE_MS']!)), measure);
}

void measure() {
  SchedulerBinding.instance.addTimingsCallback(timings.addAll);
  measuring = true;
  SchedulerBinding.instance.scheduleFrameCallback(dirtyAll);
  Timer(Duration(seconds: int.parse(env['BENCH_SECONDS']!)), finish);
}

/// Marks every element for rebuild and every render object for layout and paint, then asks for the next frame.
void dirtyAll(Duration _) {
  if (!measuring) return;
  void build(Element element) {
    element.markNeedsBuild();
    element.visitChildren(build);
  }
  void layout(RenderObject object) {
    object
      ..markNeedsLayout()
      ..markNeedsPaint();
    object.visitChildren(layout);
  }
  WidgetsBinding.instance.rootElement!.visitChildren(build);
  RendererBinding.instance.renderViews.forEach((view) => view.visitChildren(layout));
  SchedulerBinding.instance.scheduleFrameCallback(dirtyAll);
}

/// Stops dirtying, waits for the engine's batched timings, writes them and exits.
void finish() {
  measuring = false;
  Timer(const Duration(milliseconds: 1500), () async {
    // The last frame ran after measuring stopped: nothing was dirtied in it.
    for (final t in timings.take(timings.length - 1)) {
      final finished = t.timestampInMicroseconds(FramePhase.rasterFinish) * 1000;
      out.writeln('frame $finished ${t.buildDuration.inMicroseconds * 1000} ${t.rasterDuration.inMicroseconds * 1000}');
    }
    await out.flush();
    exit(0);
  });
}
