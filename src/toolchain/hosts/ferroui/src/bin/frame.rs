//! [FLUTTER-RENDERER-HOST] Draws one fixture of the linked Osprey frame with `ProGPU` and writes it as a PNG:
//! `frame <fixture> <width> <height> <ratio> <font folder> <out.png>`. The cell of each glyph it drew goes to
//! `<out.png>.glyphs`.

use ferroui_base::{Point, Rect};
use osprey_flutter_ferroui::glyphs::write_cells;
use osprey_flutter_ferroui::{save, Frame};
use std::cell::RefCell;
use std::ffi::{c_char, CStr, CString};
use std::path::Path;
use std::process::ExitCode;

/// The font file of a family at a weight, as Flutter's Material fonts name them.
fn font_file(family: &str, weight: i64) -> &'static str {
    match (family, weight) {
        ("MaterialIcons", _) => "MaterialIcons-Regular.otf",
        (_, 700..) => "Roboto-Bold.ttf",
        (_, 500..) => "Roboto-Medium.ttf",
        _ => "Roboto-Regular.ttf",
    }
}

/// A NUL-terminated string of the Osprey frame.
///
/// # Safety
/// `text` is a NUL-terminated string that lives as long as the result is used.
unsafe fn borrowed<'a>(text: *const c_char) -> Option<&'a str> {
    // SAFETY: the caller passes a NUL-terminated string that outlives the borrow.
    unsafe { CStr::from_ptr(text) }.to_str().ok()
}

extern "C" {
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

#[allow(clippy::cast_possible_truncation, clippy::cast_sign_loss)]
fn colour(argb: i64) -> u32 {
    argb as u32
}

/// Fills a rectangle with rounded corners.
#[no_mangle]
pub extern "C" fn flutter_host_rect(x: f64, y: f64, w: f64, h: f64, radius: f64, argb: i64) -> i64 {
    on_frame(|frame| {
        frame.rect(Rect::new(x, y, w, h), radius, colour(argb));
        true
    })
}

/// Fills the ellipse inscribed in the rectangle.
#[no_mangle]
pub extern "C" fn flutter_host_oval(x: f64, y: f64, w: f64, h: f64, argb: i64) -> i64 {
    on_frame(|frame| {
        frame.oval(Rect::new(x, y, w, h), colour(argb));
        true
    })
}

/// Draws the shadow of a Material surface at `elevation` under its rounded rectangle.
#[no_mangle]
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
#[no_mangle]
#[allow(clippy::too_many_arguments)]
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
    let icon = u32::try_from(glyph)
        .ok()
        .filter(|&point| point != 0)
        .and_then(char::from_u32)
        .map(String::from);
    let line = icon.as_deref().unwrap_or(text);
    // Flutter's paragraph puts half of the letter spacing before each glyph and half after it.
    let origin = Point::new(x + spacing / 2.0, baseline);
    on_frame(|frame| {
        frame
            .text(
                line,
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
#[no_mangle]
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
#[no_mangle]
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
#[no_mangle]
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

struct Request {
    fixture: CString,
    width: f64,
    height: f64,
    ratio: f64,
    fonts: String,
    out: String,
}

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

fn draw(request: &Request) -> Result<i64, String> {
    // SAFETY: the linked Osprey frame defines both functions; this is its one host thread.
    if unsafe { osprey_main() } != 0 {
        return Err("the Osprey frame failed to start".to_owned());
    }
    ACTIVE.set(Some(Frame::new(
        request.width,
        request.height,
        request.ratio,
        Path::new(&request.fonts),
    )));
    // SAFETY: as above; the fixture name is NUL-terminated and outlives the call.
    let drawn =
        unsafe { osprey_frame_fixture(request.fixture.as_ptr(), request.width, request.height) };
    let frame = ACTIVE.take().ok_or("the frame was closed while drawing")?;
    if drawn < 0 {
        return Err(format!("the frame refused fixture {:?}", request.fixture));
    }
    write_cells(Path::new(&format!("{}.glyphs", request.out)), frame.cells())?;
    let (size, rgba) = frame.finish();
    save(
        Path::new(&request.out),
        size.width.unsigned_abs(),
        size.height.unsigned_abs(),
        &rgba,
    )
    .map_err(|error| format!("{error:?}"))?;
    Ok(drawn)
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().collect();
    let Some(request) = request(&args) else {
        eprintln!("usage: frame <fixture> <width> <height> <ratio> <font folder> <out.png>");
        return ExitCode::from(2);
    };
    match draw(&request) {
        Ok(drawn) => {
            println!("{}: {drawn} commands (frame {FRAME_STAMP})", request.out);
            ExitCode::SUCCESS
        }
        Err(error) => {
            eprintln!("{error}");
            ExitCode::FAILURE
        }
    }
}
