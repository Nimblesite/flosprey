//! [FLUTTER-RENDERER-HOST] Draws one fixture of the linked Osprey frame with `ProGPU` and writes it as a PNG:
//! `frame <fixture> <width> <height> <ratio> <font folder> <out.png>`.

use ferroui_base::{Point, Rect};
use osprey_flutter_ferroui::{save, Frame};
use std::cell::RefCell;
use std::ffi::{c_char, CStr, CString};
use std::path::Path;
use std::process::ExitCode;

const REGULAR: &str = "Roboto-Regular.ttf";

extern "C" {
    fn osprey_main() -> i32;
    fn osprey_frame_fixture(name: *const c_char, width: f64, height: f64) -> i64;
}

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

/// Draws one line of text whose line box has its top left at `x`, `y`.
///
/// # Safety
/// `text` is a NUL-terminated string that lives until this returns.
#[no_mangle]
pub unsafe extern "C" fn flutter_host_text(
    text: *const c_char,
    x: f64,
    y: f64,
    size: f64,
    argb: i64,
) -> i64 {
    // SAFETY: the caller passes a NUL-terminated string that outlives the call.
    let Ok(text) = unsafe { CStr::from_ptr(text) }.to_str() else {
        return -1;
    };
    on_frame(|frame| {
        let Ok(line) = frame.line_height(REGULAR, size) else {
            return false;
        };
        frame
            .text(text, REGULAR, size, line, Point::new(x, y), colour(argb))
            .is_ok()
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
            println!("{}: {drawn} commands", request.out);
            ExitCode::SUCCESS
        }
        Err(error) => {
            eprintln!("{error}");
            ExitCode::FAILURE
        }
    }
}
