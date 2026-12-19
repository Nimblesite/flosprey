//! [FLUTTER-BENCH] The desktop host's benchmark mode, on when `BENCH_OUT` names a file.
//!
//! It writes, in the line format `scripts/bench/bench.py` reads: `first <ns since epoch>` when the first frame is
//! presented, then after `BENCH_IDLE_MS` (the screenshot) `frame <ns since epoch> <build ns> <raster ns>` for each
//! frame of `BENCH_SECONDS` in which every frame asks for the next, drawn as the display shows them
//! ([FLUTTER-HOST-VSYNC]). The window opens without taking focus at `BENCH_X`, `BENCH_Y`.

use super::pace;
use ferroui_base::threading::{DispatcherPriority, DispatcherTimer};
use ferroui_base::{FerroLocator, PixelPoint};
use ferroui_native::MacOSPlatformOptions;
use std::cell::RefCell;
use std::fs::OpenOptions;
use std::io::Write as _;
use std::path::{Path, PathBuf};
use std::rc::Rc;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

/// Where a run is.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Phase {
    /// No frame presented yet.
    Starting,
    /// The first frame is up; the screenshot is taken.
    Idle,
    /// Each frame asks for the next and is recorded, until the deadline.
    Measuring(Instant),
}

/// One benchmark run.
struct Run {
    /// The report's file.
    out: PathBuf,
    /// The wait after the first frame.
    idle: Duration,
    /// How long frames are recorded.
    span: Duration,
    /// Where the run is.
    phase: Phase,
    /// The frames' report lines so far.
    lines: Vec<String>,
    /// Closes the window.
    close: Rc<dyn Fn()>,
}

thread_local! {
    /// The run, when benchmarking.
    static RUN: RefCell<Option<Run>> = const { RefCell::new(None) };
}

/// A duration in whole nanoseconds.
fn nanos(span: Duration) -> u64 {
    u64::try_from(span.as_nanos()).unwrap_or(u64::MAX)
}

/// Nanoseconds since the Unix epoch.
fn epoch_ns() -> u64 {
    SystemTime::now().duration_since(UNIX_EPOCH).map_or(0, nanos)
}

/// A whole number from the environment, 0 when unset.
fn env_u64(name: &str) -> u64 {
    std::env::var(name).ok().and_then(|value| value.parse().ok()).unwrap_or(0)
}

/// Whether `BENCH_OUT` asks for a benchmark run.
#[must_use]
pub fn active() -> bool {
    std::env::var_os("BENCH_OUT").is_some()
}

/// Keeps a run from taking focus from what the user is typing in: no Dock icon, and no `FerroUI` app delegate,
/// whose launch handler activates the app.
pub fn keep_focus() {
    if active() {
        let quiet = MacOSPlatformOptions { show_in_dock: false, disable_ferro_app_delegate: true, ..MacOSPlatformOptions::default() };
        let _bound: &FerroLocator = FerroLocator::current_mutable().bind_to_self(Rc::new(quiet));
    }
}

/// The window's top-left corner the run asks for, in screen points.
#[must_use]
pub fn position() -> Option<PixelPoint> {
    let coordinate = |name: &str| std::env::var(name).ok()?.parse::<i32>().ok();
    Some(PixelPoint::new(coordinate("BENCH_X")?, coordinate("BENCH_Y")?))
}

/// Starts a run when `BENCH_OUT` is set: `close` ends the app.
pub fn start(close: Rc<dyn Fn()>) {
    let Some(out) = std::env::var_os("BENCH_OUT").map(PathBuf::from) else { return };
    let idle = Duration::from_millis(env_u64("BENCH_IDLE_MS"));
    let span = Duration::from_secs(env_u64("BENCH_SECONDS"));
    RUN.set(Some(Run { out, idle, span, phase: Phase::Starting, lines: Vec::new(), close }));
}

/// What a recorded frame leads to.
enum Next {
    /// Nothing.
    Nothing,
    /// Measuring after the idle wait.
    Measure(Duration),
    /// Another frame.
    Frame,
    /// The report and the end.
    Finish,
}

/// Records a frame in `run` and says what it leads to.
fn record(run: &mut Run, build: Duration, raster: Duration) -> Next {
    match run.phase {
        Phase::Starting => {
            // Written now: bench.py screenshots the window once it sees this line.
            save(&run.out, &format!("first {}\n", epoch_ns()), false);
            run.phase = Phase::Idle;
            Next::Measure(run.idle)
        }
        Phase::Measuring(deadline) => {
            run.lines.push(format!("frame {} {} {}\n", epoch_ns(), nanos(build), nanos(raster)));
            if Instant::now() < deadline { Next::Frame } else { Next::Finish }
        }
        Phase::Idle => Next::Nothing,
    }
}

/// Records a presented frame whose build took `build` and whose raster took `raster`.
pub fn frame(build: Duration, raster: Duration) {
    let next = RUN.with_borrow_mut(|slot| slot.as_mut().map_or(Next::Nothing, |run| record(run, build, raster)));
    match next {
        Next::Measure(wait) => drop(DispatcherTimer::run_once(measure, wait, DispatcherPriority::NORMAL).detach()),
        Next::Frame => pace::request(),
        Next::Finish => finish(),
        Next::Nothing => {}
    }
}

/// Starts recording: asks for the first measured frame.
fn measure() {
    RUN.with_borrow_mut(|slot| {
        if let Some(run) = slot.as_mut() {
            run.phase = Phase::Measuring(Instant::now().checked_add(run.span).unwrap_or_else(Instant::now));
        }
    });
    pace::request();
}

/// Writes `text` to the report, after what is there when `append`.
fn save(out: &Path, text: &str, append: bool) {
    let written = OpenOptions::new()
        .create(true)
        .write(true)
        .append(append)
        .truncate(!append)
        .open(out)
        .and_then(|mut file| file.write_all(text.as_bytes()));
    if let Err(error) = written {
        super::display::log(&format!("bench report not written: {error}"));
    }
}

/// Appends the frames to the report and closes the window.
fn finish() {
    let Some(run) = RUN.take() else { return };
    save(&run.out, &run.lines.concat(), true);
    (run.close)();
}
