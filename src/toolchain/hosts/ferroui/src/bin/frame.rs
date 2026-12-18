//! [FLUTTER-RENDERER-HOST] Draws one fixture of the linked Osprey frame with `ProGPU` and writes it as a PNG:
//! `frame <fixture> <width> <height> <ratio> <font folder> <out.png>`. The cell of each glyph it drew goes to
//! `<out.png>.glyphs`.
#![expect(unsafe_code, reason = "the C ABI between the linked Osprey frame and this host")]

use ferroui_base::{Point, Rect};
use osprey_flutter_ferroui::frame::argb_u32 as colour;
use osprey_flutter_ferroui::glyphs::write_cells;
use osprey_flutter_ferroui::text::{font_file, icon_text};
use osprey_flutter_ferroui::{save, Frame};
use std::cell::RefCell;
use std::ffi::{c_char, CStr, CString};
use std::io::{self, Write};
use std::path::Path;
use std::process::ExitCode;

/// A NUL-terminated string of the Osprey frame.
///
/// # Safety
/// `text` is a NUL-terminated string that lives as long as the result is used.
unsafe fn borrowed<'a>(text: *const c_char) -> Option<&'a str> {
    // SAFETY: the caller passes a NUL-terminated string that outlives the borrow.
    unsafe { CStr::from_ptr(text) }.to_str().ok()
}

unsafe extern "C" {
    fn osprey_main() -> i32;
    fn osprey_frame_fixture(name: *const c_char, width: f64, height: f64) -> i64;
}

/// The linked frame's content hash, from the build script: a rebuilt frame changes it and relinks this binary.
const FRAME_STAMP: &str = env!("OSPREY_FLUTTER_FRAME_STAMP");

thread_local! {
    /// The frame the running fixture draws into.
    static ACTIVE: RefCell<Option<Frame>> = const { RefCell::new(None) };
}

/// Runs `draw` on the active frame: 1 when it drew, -1 when no frame is open or it refused.
fn on_frame(draw: impl FnOnce(&mut Frame) -> bool) -> i64 {
    ACTIVE.with_borrow_mut(|active| {
        if active.as_mut().is_some_and(draw) {
            1
        } else {
            -1
        }
    })
}

/// Fills a rectangle with rounded corners.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_rect(x: f64, y: f64, w: f64, h: f64, radius: f64, argb: i64) -> i64 {
    on_frame(|frame| {
        frame.rect(Rect::new(x, y, w, h), radius, colour(argb));
        true
    })
}

/// Strokes a rounded rectangle inset inside its bounds.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_stroke_rect(
    x: f64,
    y: f64,
    w: f64,
    h: f64,
    radius: f64,
    width: f64,
    argb: i64,
) -> i64 {
    on_frame(|frame| {
        frame.stroke_rect(Rect::new(x, y, w, h), radius, width, colour(argb));
        true
    })
}

/// Fills the ellipse inscribed in the rectangle.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_oval(x: f64, y: f64, w: f64, h: f64, argb: i64) -> i64 {
    on_frame(|frame| {
        frame.oval(Rect::new(x, y, w, h), colour(argb));
        true
    })
}

/// Draws the shadow of a Material surface at `elevation` under its rounded rectangle.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_shadow(
    x: f64,
    y: f64,
    w: f64,
    h: f64,
    radius: f64,
    elevation: f64,
    argb: i64,
) -> i64 {
    on_frame(|frame| {
        frame.shadow(Rect::new(x, y, w, h), radius, elevation, colour(argb));
        true
    })
}

/// Draws one line of text, or the icon `glyph` when that is not 0, its baseline starting at `x`, `baseline`.
///
/// # Safety
/// `text` and `family` are NUL-terminated strings that live until this returns.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_text(
    text: *const c_char,
    glyph: i64,
    family: *const c_char,
    weight: i64,
    spacing: f64,
    x: f64,
    baseline: f64,
    size: f64,
    argb: i64,
) -> i64 {
    // SAFETY: the caller passes NUL-terminated strings that outlive the call.
    let (Some(text), Some(family)) = (unsafe { borrowed(text) }, unsafe { borrowed(family) })
    else {
        return -1;
    };
    let line = icon_text(glyph).unwrap_or_else(|| text.to_owned());
    // Flutter's paragraph puts half of the letter spacing before each glyph and half after it.
    let origin = Point::new(spacing.mul_add(0.5, x), baseline);
    on_frame(|frame| {
        frame
            .text(
                &line,
                font_file(family, weight),
                size,
                spacing,
                origin,
                colour(argb),
            )
            .is_ok()
    })
}

/// A measure of the active frame's text engine, or -1 when no frame is open or the font is missing.
fn measured(measure: impl FnOnce(&mut Frame) -> Option<f64>) -> f64 {
    ACTIVE
        .with_borrow_mut(|active| active.as_mut().and_then(measure))
        .unwrap_or(-1.0)
}

/// The advance width of one line of text, each glyph followed by `spacing`.
///
/// # Safety
/// `text` and `family` are NUL-terminated strings that live until this returns.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_text_width(
    text: *const c_char,
    family: *const c_char,
    weight: i64,
    size: f64,
    spacing: f64,
) -> f64 {
    // SAFETY: the caller passes NUL-terminated strings that outlive the call.
    let (Some(text), Some(family)) = (unsafe { borrowed(text) }, unsafe { borrowed(family) })
    else {
        return -1.0;
    };
    measured(|frame| {
        frame
            .text_width(text, font_file(family, weight), size, spacing)
            .ok()
    })
}

/// The ascent of a family's face at `size`.
///
/// # Safety
/// `family` is a NUL-terminated string that lives until this returns.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_ascent(family: *const c_char, weight: i64, size: f64) -> f64 {
    // SAFETY: the caller passes a NUL-terminated string that outlives the call.
    let Some(family) = (unsafe { borrowed(family) }) else {
        return -1.0;
    };
    measured(|frame| {
        frame
            .vertical_metrics(font_file(family, weight), size)
            .ok()
            .map(|(ascent, _)| ascent)
    })
}

/// The descent of a family's face at `size`.
///
/// # Safety
/// `family` is a NUL-terminated string that lives until this returns.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_descent(
    family: *const c_char,
    weight: i64,
    size: f64,
) -> f64 {
    // SAFETY: the caller passes a NUL-terminated string that outlives the call.
    let Some(family) = (unsafe { borrowed(family) }) else {
        return -1.0;
    };
    measured(|frame| {
        frame
            .vertical_metrics(font_file(family, weight), size)
            .ok()
            .map(|(_, descent)| descent)
    })
}

/// What to draw and where, from the command line.
struct Request {
    /// The fixture's name.
    fixture: CString,
    /// Logical width.
    width: f64,
    /// Logical height.
    height: f64,
    /// Device pixels per logical pixel.
    ratio: f64,
    /// The font folder.
    fonts: String,
    /// The PNG to write.
    out: String,
}

/// Parses the command line.
fn request(args: &[String]) -> Option<Request> {
    let [_, fixture, width, height, ratio, fonts, out] = args else {
        return None;
    };
    Some(Request {
        fixture: CString::new(fixture.as_str()).ok()?,
        width: width.parse().ok()?,
        height: height.parse().ok()?,
        ratio: ratio.parse().ok()?,
        fonts: fonts.clone(),
        out: out.clone(),
    })
}

/// Starts the linked Osprey frame and has it draw the fixture into a new frame; the number of commands drawn.
fn run_fixture(request: &Request) -> Result<(i64, Frame), String> {
    // SAFETY: the linked Osprey frame defines both functions; this is its one host thread.
    if unsafe { osprey_main() } != 0 {
        return Err("the Osprey frame failed to start".to_owned());
    }
    let fonts = Path::new(&request.fonts);
    ACTIVE.set(Some(Frame::new(request.width, request.height, request.ratio, fonts)));
    // SAFETY: as above; the fixture name is NUL-terminated and outlives the call.
    let drawn = unsafe { osprey_frame_fixture(request.fixture.as_ptr(), request.width, request.height) };
    let frame = ACTIVE.take().ok_or("the frame was closed while drawing")?;
    if drawn < 0 {
        return Err(format!("the frame refused fixture {:?}", request.fixture));
    }
    Ok((drawn, frame))
}

/// Draws the fixture and writes its PNG and glyph cells; the number of commands drawn.
fn draw(request: &Request) -> Result<i64, String> {
    let (drawn, frame) = run_fixture(request)?;
    write_cells(Path::new(&format!("{}.glyphs", request.out)), frame.cells())?;
    let (size, rgba) = frame.finish();
    let (width, height) = (size.width.unsigned_abs(), size.height.unsigned_abs());
    save(Path::new(&request.out), width, height, &rgba).map_err(|error| format!("{error:?}"))?;
    Ok(drawn)
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().collect();
    let Some(request) = request(&args) else {
        return report(&mut io::stderr().lock(), "usage: frame <fixture> <width> <height> <ratio> <font folder> <out.png>", ExitCode::from(2));
    };
    match draw(&request) {
        Ok(drawn) => {
            let line = format!("{}: {drawn} commands (frame {FRAME_STAMP})", request.out);
            report(&mut io::stdout().lock(), &line, ExitCode::SUCCESS)
        }
        Err(error) => report(&mut io::stderr().lock(), &error, ExitCode::FAILURE),
    }
}

/// Writes `line` to `out` and exits with `code`, or with failure when the line cannot be written.
fn report(out: &mut impl Write, line: &str, code: ExitCode) -> ExitCode {
    writeln!(out, "{line}").map_or(ExitCode::FAILURE, |()| code)
}
