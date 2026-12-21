# osprey: flavor=python
# [FLUTTER-BENCH] Startup, frames and memory of the stock Flutter SDK against the Osprey port on FerroUI's C ABI host.
# Runs what `make _stock-flutter-bench` and scripts/bench/build.sh built (`make _bench` runs both of its own steps), or
# with BENCH_PLATFORM=ios what scripts/stock-flutter/bench-ios.sh and scripts/bench/build-ios.sh installed on the
# iPhone BENCH_DEVICE (scripts/bench/ios-run.sh runs each launch there). Runs alternate, BENCH_RUNS per side (default
# 10), for the apps BENCH_APPS lists (default: demo cards buttons wonderous). On macOS each window's top-left corner is
# at BENCH_X, BENCH_Y, and each side's first frame is screenshotted and scored with the fidelity comparer.
# BENCH_DISPLAY names the screen. Writes docs/benchmarks/<platform>.md (and the macOS screenshots).

class Config:
    runs: int
    platform: str
    device: str
    x: str
    y: str
    display: str

class Run:
    startup: int
    fps: int
    footprint: int
    builds: list[int]
    rasters: list[int]
    costs: list[int]

class Pair:
    flutter: Run
    osprey: Run

class Side:
    startups: list[int]
    fps: list[int]
    footprints: list[int]
    builds: list[int]
    rasters: list[int]
    costs: list[int]

class AppBench:
    app: str
    flutter: Side
    osprey: Side
    pixels: str

def envOr(name, fallback):
    match env(name):
        case Success(value=value):
            return value
        case Error:
            return fallback

def number(text):
    match parseInt(trim(text)):
        case Success(value=value):
            return value
        case Error:
            return 0

def word(items, index):
    match listGet(items, index):
        case Success(value=value):
            return value
        case Error:
            return ""

def nth(items, index):
    match listGet(items, index):
        case Success(value=value):
            return value
        case Error:
            return 0

def output(program, arguments):
    match runArgv(program, arguments, "."):
        case Success(value=handle):
            return stdoutOf(handle)
        case Error(message=message):
            print(f"{program}: {message}")
            return ""

def stdoutOf(handle):
    match runStdout(handle):
        case Success(value=text):
            checked("free", runFree(handle))
            return text
        case Error:
            return ""

def checked(what: str, result: Result[int, str]):
    match result:
        case Success:
            return ()
        case Error(message=message):
            return print(f"{what}: {message}")

def forget(result: Result[int, str]):
    match result:
        case Success:
            return ()
        case Error:
            return ()

def ignore(_pid: int, _kind: int, _data: str):
    return ()

def command(config, side, app, report):
    return iosCommand(config, side, app, report) if config.platform == "ios" else macCommand(config, side, app, report)

def iosCommand(config: Config, side, app: str, report: str):
    bundle = f"dev.ospreyflutter.bench.{app}" if side == "flutter" else f"org.ospreylang.examples.{app}"
    return f"/bin/bash scripts/bench/ios-run.sh {config.device} {bundle} {report}"

def macCommand(config: Config, side, app: str, report: str):
    settings = f"/usr/bin/env BENCH_OUT={report} BENCH_IDLE_MS=2500 BENCH_SECONDS=5 BENCH_X={config.x} BENCH_Y={config.y}"
    flutter = f"{settings} target/bench/flutter-{app}.app/Contents/MacOS/bench"
    osprey = f"{settings} target/bench/osprey-{app} --title bench --fonts target/bench/osprey-{app}-fonts"
    return flutter if side == "flutter" else osprey

def firstFrame(report, tries):
    match readFile(report):
        case Success(value=text):
            return startsWith(text, "first ") or (tries > 0 and waited(report, tries))
        case Error:
            return tries > 0 and waited(report, tries)

def waited(report, tries):
    sleep(2)
    return firstFrame(report, satSub(tries, 1))

def screenshot(shot):
    sleep(1000)
    bounds = words(output("target/bench/window", ["bench"]))
    top = satSub(satAdd(number(word(bounds, 1)), number(word(bounds, 3))), 852)
    region = f"-R{word(bounds, 0)},{top},393,852"
    match runArgv("/usr/sbin/screencapture", ["-x", region, shot], "."):
        case Success(value=handle):
            return checked(shot, runFree(handle))
        case Error(message=message):
            return print(f"{shot}: {message}")

def runOnce(config, side, app, shot):
    report = f"{envOr('PWD', '.')}/target/bench/{side}-{app}.txt"
    forget(removeFile(report))
    match spawnProcess(command(config, side, app, report), ignore):
        case Success(value=handle):
            if shot and config.platform == "macos" and firstFrame(report, 15000):
                screenshot(f"docs/benchmarks/{app}.{side}.png")
            if awaitProcess(handle) != 0:
                print(f"{app} {side} exited with an error")
            cleanupProcess(handle)
            return parse(report)
        case Error(message=message):
            print(f"{app} {side}: {message}")
            return parse(report)

def parse(report) -> Run:
    rows = mapList(lines(textOf(report)), words)
    frames = filterList(rows, lambda row: word(row, 0) == "frame")
    stamps = mapList(frames, lambda row: number(word(row, 1)))
    builds = mapList(frames, lambda row: number(word(row, 2)))
    rasters = mapList(frames, lambda row: number(word(row, 3)))
    costs = mapList(frames, lambda row: satAdd(number(word(row, 2)), number(word(row, 3))))
    count = listLength(stamps)
    span = max(satSub(nth(stamps, satSub(count, 1)), nth(stamps, 0)), 1)
    fps = intDiv(satMul(satSub(count, 1), 1000000000), span)
    return Run(startup=intDiv(field(rows, "launch"), 1000000), fps=fps, footprint=field(rows, "memory"),
               builds=builds, rasters=rasters, costs=costs)

def field(rows, name):
    # A `<name> <value>` row the app wrote from the kernel's record of itself (launch ns, peak footprint bytes).
    return foldList(rows, 0, lambda found, row: number(word(row, 1)) if word(row, 0) == name else found)

def textOf(path):
    match readFile(path):
        case Success(value=text):
            return text
        case Error:
            return ""

def pairAt(config, app, index) -> Pair:
    flutter = runOnce(config, "flutter", app, index == 0)
    osprey = runOnce(config, "osprey", app, index == 0)
    print(f"{app} run {index}: startup {flutter.startup} / {osprey.startup} ms, {flutter.fps} / {osprey.fps} fps")
    return Pair(flutter=flutter, osprey=osprey)

def side(runs: list[Run]) -> Side:
    return Side(
        startups=mapList(runs, lambda run: run.startup),
        fps=mapList(runs, lambda run: run.fps),
        footprints=mapList(runs, lambda run: run.footprint),
        builds=foldList(runs, [], lambda all, run: listConcat(all, run.builds)),
        rasters=foldList(runs, [], lambda all, run: listConcat(all, run.rasters)),
        costs=foldList(runs, [], lambda all, run: listConcat(all, run.costs)),
    )

def score(app: str):
    osprey = f"docs/benchmarks/{app}.osprey.png"
    checked("glyphs", writeFile(f"{osprey}.glyphs", ""))
    verdict = output("target/bench/compare", [f"docs/benchmarks/{app}.flutter.png", osprey, f"docs/benchmarks/{app}.difference.png", "2", "0", "1.5"])
    checked("glyphs", removeFile(f"{osprey}.glyphs"))
    match indexOf(verdict, ": "):
        case Success(value=at):
            return trim(drop(verdict, satAdd(at, 2)))
        case Error:
            return "not scored"

def bench(config, app) -> AppBench:
    pairs = mapList(toList(range(0, config.runs)), lambda index: pairAt(config, app, index))
    flutter = side(mapList(pairs, lambda pair: pair.flutter))
    osprey = side(mapList(pairs, lambda pair: pair.osprey))
    return AppBench(app=app, flutter=flutter, osprey=osprey, pixels=score(app) if config.platform == "macos" else "")

def percentile(values, part):
    count = listLength(values)
    return nth(listSort(values), min(intDiv(satMul(count, part), 100), satSub(count, 1)))

def pad2(value: int):
    match padStart(toString(value), 2, "0"):
        case Success(value=padded):
            return padded
        case Error:
            return toString(value)

def ms(ns):
    hundredths = intDiv(ns, 10000)
    return f"{intDiv(hundredths, 100)}.{pad2(hundredths % 100)}"

def mean(values):
    return intDiv(foldList(values, 0, lambda total, value: satAdd(total, value)), max(listLength(values), 1))

def spread(values):
    return f"{ms(percentile(values, 50))} / {ms(percentile(values, 99))}"

def startupRow(result: AppBench):
    flutter = result.flutter.startups
    osprey = result.osprey.startups
    ranges = f"{percentile(flutter, 0)}–{percentile(flutter, 100)} | {percentile(osprey, 0)}–{percentile(osprey, 100)}"
    return f"| {result.app} | {percentile(flutter, 50)} | {percentile(osprey, 50)} | {ranges} |"

def mib(bytes):
    tenths = intDiv(satMul(bytes, 10), 1048576)
    return f"{intDiv(tenths, 10)}.{tenths % 10}"

def memoryRow(result: AppBench):
    flutter = result.flutter
    osprey = result.osprey
    footprints = f"{mib(percentile(flutter.footprints, 50))} | {mib(percentile(osprey.footprints, 50))}"
    return f"| {result.app} | {footprints} |"

def frameRow(app: str, name: str, numbers: Side):
    ceiling = intDiv(1000000000, max(percentile(numbers.costs, 50), 1))
    timings = f"{spread(numbers.builds)} | {spread(numbers.rasters)} | {ms(mean(numbers.costs))} | {spread(numbers.costs)}"
    return f"| {app} | {name} | {percentile(numbers.fps, 50)} | {ceiling} | {timings} |"

def frameRows(result: AppBench):
    return f"{frameRow(result.app, 'Flutter SDK', result.flutter)}\n{frameRow(result.app, 'Osprey', result.osprey)}"

def shots(result: AppBench):
    app = result.app
    images = f"| ![{app} Flutter]({app}.flutter.png) | ![{app} Osprey]({app}.osprey.png) | ![{app} difference]({app}.difference.png) |"
    return f"### {app}: {result.pixels}\n\n| Flutter SDK | Osprey | Difference |\n|---|---|---|\n{images}"

def sysctl(name):
    return trim(output("/usr/sbin/sysctl", ["-n", name]))

def machine(config):
    flutter = trim(textOf("target/bench/flutter-version.txt"))
    osprey = trim(textOf("scripts/osprey-version"))
    load = word(words(sysctl("vm.loadavg")), 2)
    return f"{config.display}, {flutter}, Osprey {osprey}; the Mac driving it had a 5-minute load average of {load}" if config.platform == "ios" else macWhere(config, flutter, osprey, load)

def macWhere(config: Config, flutter: str, osprey: str, load: str):
    macos = trim(output("/usr/bin/sw_vers", ["-productVersion"]))
    host = f"{sysctl('hw.model')} ({sysctl('machdep.cpu.brand_string')}), macOS {macos}"
    return f"{host}, {flutter}, Osprey {osprey}, on {config.display}; 5-minute load average {load} at the start"

def method(config: Config, where: str):
    surface = "a full-screen iPhone app" if config.platform == "ios" else "a 393×852-point window that never takes focus"
    return [
        f"# ⏱️ {config.platform}: startup, frames and memory, the stock Flutter™ SDK and the Osprey port",
        "",
        "> Flutter and the related logo are trademarks of Google LLC. We are not endorsed by or affiliated with Google LLC.",
        "",
        f"Written by `scripts/bench/bench.py` (Python-flavor Osprey) on {where}. Every number is over {config.runs} launches per side, the sides alternating; the first launch of each starts cold. The method is on the website's benchmarks page.",
        "",
        f"- 🧩 **Apps.** Release builds of each app on both sides, each as {surface}. The stock SDK runs the unmodified upstream Dart (Impeller, Metal), its `defaultTargetPlatform` fixed to Android so it draws the look the port draws; Osprey compiles its port of the same file and FerroUI's C ABI (Skia, Metal) draws it. Wonderous is gskinner's app at 90f5dc3, unmodified, on the SDK side; the Osprey side is its port, still in progress, so not every screen and feature matches yet. Demo, cards and buttons compile the same source on both sides.",
        "- 🚀 **Startup** is from the kernel starting the process (`ri_proc_start_abstime`) to the first frame (Flutter: `waitUntilFirstFrameRasterized`; Osprey: the first frame handed to the GPU), read by the app itself.",
        "- 🎞️ **Frames:** for 5 s after 2.5 s idle, every frame rebuilds, lays out and repaints the whole tree (stock Flutter marks every element and render object dirty). *Build* is building, layout and painting into a display list; *raster* is drawing it with the GPU; *frame* is their sum; its mean is over every frame of every launch. Both sides pace frames by vsync ([FLUTTER-HOST-VSYNC]). *Ceiling* is 1000 / frame p50.",
        "- 🧠 **Memory** is the kernel's peak physical footprint of the process (`ri_lifetime_max_phys_footprint`, the figure Activity Monitor and Xcode show), read by the app itself as it exits.",
    ]

def page(config, where, results):
    startup = ["", "## 🚀 Startup (ms to first frame)", "", "| App | Flutter median | Osprey median | Flutter min–max | Osprey min–max |", "|---|---:|---:|---:|---:|"]
    frames = ["", "## 🎞️ Frames (whole tree every frame)", "", "| App | Side | Frames/s | Ceiling | Build p50 / p99 (ms) | Raster p50 / p99 (ms) | Frame mean (ms) | Frame p50 / p99 (ms) |", "|---|---|---:|---:|---:|---:|---:|---:|"]
    memory = ["", "## 🧠 Memory (MiB, median of launches)", "", "| App | Flutter peak footprint | Osprey peak footprint |", "|---|---:|---:|"]
    sections = [method(config, where), startup, mapList(results, startupRow), frames, mapList(results, frameRows), memory, mapList(results, memoryRow)]
    pixels = ["", "## 📸 The same pixels", "", "Each side's first frame, screenshotted from its window; *difference* is the comparer's map against the Flutter SDK's frame (CIEDE2000, tolerance 2, the fidelity gate's).", ""]
    shown = listConcat(sections, [pixels, [join(mapList(results, shots), "\n\n")]]) if config.platform == "macos" else sections
    return f"{join(foldList(shown, [], listConcat), chr10())}\n"

def chr10():
    return "\n"

def main():
    match attempt(lambda: benchAll()):
        case Success(value=summary):
            print(summary)
        case Error:
            print("bench: an arithmetic fault stopped the run")

def benchAll():
    config = Config(runs=number(envOr("BENCH_RUNS", "10")), platform=envOr("BENCH_PLATFORM", "macos"),
                    device=envOr("BENCH_DEVICE", ""), x=envOr("BENCH_X", "160"), y=envOr("BENCH_Y", "120"),
                    display=envOr("BENCH_DISPLAY", "the main display"))
    where = machine(config)
    results = mapList(words(envOr("BENCH_APPS", "demo cards buttons wonderous")), lambda app: bench(config, app))
    path = f"docs/benchmarks/{config.platform}.md"
    checked(path, writeFile(path, page(config, where, results)))
    return f"wrote {path} ({where})"
