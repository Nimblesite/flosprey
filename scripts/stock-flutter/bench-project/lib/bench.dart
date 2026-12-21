// [FLUTTER-BENCH] Stock Flutter's side of scripts/bench/bench.py, for any app already passed to `runApp`. It reports, in
// the line format bench.py reads from BENCH_OUT: `first <ns since epoch>` when the first frame is rasterized, then
// after BENCH_IDLE_MS (the screenshot) `frame <raster finish ns> <build ns> <raster ns>` for every frame of
// BENCH_SECONDS in which the whole tree is rebuilt, laid out and repainted, which is the work the Osprey host does for
// each of its frames. It also reports `launch <ns since the kernel started the process>` with `first`, and
// `memory <peak footprint bytes>` last, from the kernel's rusage record as the Osprey host reads it.
import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

final Map<String, String> env = Platform.environment;
// A relative BENCH_OUT is under HOME: on iOS the app's own container, where devicectl copies it from.
final String path = env['BENCH_OUT']!;
final IOSink out = File(path.startsWith('/') ? path : '${env['HOME']}/$path').openWrite();
final List<FrameTiming> timings = [];
bool measuring = false;

/// Starts the bench once the app's binding exists: waits for the first rasterized frame.
void startBench() =>
    unawaited(WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) => firstFrame()));

void firstFrame() {
  out.writeln('first ${DateTime.now().microsecondsSinceEpoch * 1000}');
  out.writeln('launch ${sinceLaunchNs()}');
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
    out.writeln('memory ${usage(240)}');
    await out.flush();
    exit(0);
  });
}

// The kernel's record of this process, read as the Osprey host reads it (native/host.c): proc_pid_rusage with
// RUSAGE_INFO_V4, whose ri_proc_start_abstime is at byte 80 and ri_lifetime_max_phys_footprint at byte 240.
final DynamicLibrary libc = DynamicLibrary.process();
final int Function(int, int, Pointer<Uint64>) procPidRusage = libc.lookupFunction<
    Int32 Function(Int32, Int32, Pointer<Uint64>), int Function(int, int, Pointer<Uint64>)>('proc_pid_rusage');
final Pointer<Uint64> Function(int) malloc =
    libc.lookupFunction<Pointer<Uint64> Function(IntPtr), Pointer<Uint64> Function(int)>('malloc');
final void Function(Pointer<Uint64>) free =
    libc.lookupFunction<Void Function(Pointer<Uint64>), void Function(Pointer<Uint64>)>('free');
final int Function() machAbsoluteTime = libc.lookupFunction<Uint64 Function(), int Function()>('mach_absolute_time');
final int Function(Pointer<Uint64>) machTimebaseInfo =
    libc.lookupFunction<Int32 Function(Pointer<Uint64>), int Function(Pointer<Uint64>)>('mach_timebase_info');

/// The 8-byte field at `offset` of this process's rusage_info_v4, or -1 when the kernel cannot say.
int usage(int offset) {
  final info = malloc(512);
  final value = procPidRusage(pid, 4, info) == 0 ? info[offset ~/ 8] : -1;
  free(info);
  return value;
}

/// Nanoseconds since the kernel started this process, or -1 when it cannot say.
int sinceLaunchNs() {
  final now = machAbsoluteTime();
  final start = usage(80);
  final base = malloc(8);
  final known = start >= 0 && machTimebaseInfo(base) == 0;
  final numer = base.cast<Uint32>()[0], denom = base.cast<Uint32>()[1];
  free(base);
  return known ? (now - start) * numer ~/ denom : -1;
}
