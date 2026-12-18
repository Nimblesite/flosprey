//! [FLUTTER-RENDERER-HOST] The display list an Osprey app records through the `flutter_host_*` exports.
//!
//! Shared by the macOS and iOS hosts: the UI thread records and shapes a [`Frame`], which any render thread
//! replays onto a `ProGPU` drawing context.
#![expect(unsafe_code, reason = "the C ABI between the linked Osprey app and this host")]
#![expect(clippy::float_arithmetic, reason = "layout and hit points are in real-valued logical pixels")]

use ferroui_base::media::immutable::ImmutableSolidColorBrush;
use ferroui_base::media::Color;
use ferroui_base::platform::{
    IDrawingContextImpl, IFontManagerImpl, IGeometryImpl, IGlyphRunImpl, IPlatformRenderInterface, ITextShaperImpl,
};
use ferroui_base::{FerroLocator, LocatorExtensions, Point, Rect};
use osprey_flutter_ferroui::frame::{argb_u32, draw_oval, draw_shadow, draw_stroke_rect, fill_rect, rounded_rect_path};
use osprey_flutter_ferroui::text::{font_file, icon_text, shape, Faces};
use std::cell::RefCell;
use std::ffi::{c_char, CStr};
use std::fmt;
use std::io::{self, Write};
use std::path::Path;
use std::rc::Rc;
use std::sync::Arc;

/// The linked app's content hash, from the build script: a rebuilt app changes it and relinks the host.
pub const APP_STAMP: &str = env!("OSPREY_FLUTTER_APP_STAMP");

unsafe extern "C" {
    /// Runs the Osprey app's top level once; 0 on success.
    pub fn osprey_main() -> i32;
    fn osprey_flutter_ferroui_frame(w: f64, h: f64, tapped: bool, x: f64, y: f64) -> i64;
}

/// One draw call of an Osprey frame, in logical pixels.
#[derive(Clone, Debug)]
pub enum Op {
    /// A rounded rectangle: bounds, corner radius, ARGB.
    Rect(Rect, f64, u32),
    /// A stroked rounded rectangle: bounds, corner radius, stroke width, ARGB.
    StrokeRect(Rect, f64, f64, u32),
    /// A Material shadow: bounds, corner radius, elevation, ARGB.
    Shadow(Rect, f64, f64, u32),
    /// The ellipse inscribed in the bounds, ARGB.
    Oval(Rect, u32),
    /// One run of text.
    Text {
        /// The characters, or the icon's code point.
        text: String,
        /// The font file in the font folder.
        file: &'static str,
        /// Extra advance after each glyph.
        spacing: f64,
        /// The baseline's left end.
        origin: Point,
        /// The font size.
        size: f64,
        /// ARGB.
        argb: u32,
    },
}

thread_local! {
    /// The display list of the frame Osprey is running, if any.
    static RECORDED: RefCell<Option<Vec<Op>>> = const { RefCell::new(None) };
    /// The UI thread's `ProGPU` painter, used for both text measurement during layout and shaping.
    static PAINTER: RefCell<Option<Painter>> = const { RefCell::new(None) };
}

/// Appends `op` to the recording frame: 1, or -1 when no frame is recording.
fn push_op(op: Op) -> i64 {
    RECORDED.with_borrow_mut(|slot| {
        slot.as_mut().map_or(-1, |list| {
            list.push(op);
            1
        })
    })
}

/// Records a rectangle with rounded corners.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_rect(x: f64, y: f64, w: f64, h: f64, radius: f64, argb: i64) -> i64 {
    push_op(Op::Rect(Rect::new(x, y, w, h), radius, argb_u32(argb)))
}

/// Records a stroked rounded rectangle inset inside its bounds.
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
    push_op(Op::StrokeRect(Rect::new(x, y, w, h), radius, width, argb_u32(argb)))
}

/// Records a Material shadow under a rounded rectangle.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_shadow(x: f64, y: f64, w: f64, h: f64, radius: f64, elevation: f64, argb: i64) -> i64 {
    push_op(Op::Shadow(Rect::new(x, y, w, h), radius, elevation, argb_u32(argb)))
}

/// Records the ellipse inscribed in a rectangle.
#[unsafe(no_mangle)]
pub extern "C" fn flutter_host_oval(x: f64, y: f64, w: f64, h: f64, argb: i64) -> i64 {
    push_op(Op::Oval(Rect::new(x, y, w, h), argb_u32(argb)))
}

/// A NUL-terminated string of the Osprey frame.
///
/// # Safety
/// `text` is a NUL-terminated string that lives as long as the result is used.
unsafe fn borrowed<'a>(text: *const c_char) -> Option<&'a str> {
    // SAFETY: the caller passes a NUL-terminated string that outlives the borrow.
    unsafe { CStr::from_ptr(text) }.to_str().ok()
}

/// Records a run of text, or one icon when `glyph` is a code point.
///
/// # Safety
/// `text` and `family` are NUL-terminated strings that outlive the call, as Osprey passes them.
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
    // SAFETY: see the function's contract.
    let (Some(text), Some(family)) = (unsafe { borrowed(text) }, unsafe { borrowed(family) }) else {
        return -1;
    };
    push_op(Op::Text {
        text: icon_text(glyph).unwrap_or_else(|| text.to_owned()),
        file: font_file(family, weight),
        spacing,
        origin: Point::new(x + spacing / 2.0, baseline),
        size,
        argb: argb_u32(argb),
    })
}

/// Queries the UI thread's `ProGPU` painter for text metrics, if initialized and the font is loaded.
fn measured(measure: impl FnOnce(&mut Painter) -> Option<f64>) -> Option<f64> {
    PAINTER.with_borrow_mut(|slot| slot.as_mut().and_then(measure))
}

/// The advance width of `text` in `family` at `weight` and `size`, each glyph followed by `spacing`.
///
/// # Safety
/// `text` and `family` are NUL-terminated strings that outlive the call, as Osprey passes them.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_text_width(
    text: *const c_char,
    family: *const c_char,
    weight: i64,
    size: f64,
    spacing: f64,
) -> f64 {
    // SAFETY: see the function's contract.
    let (Some(text), Some(family)) = (unsafe { borrowed(text) }, unsafe { borrowed(family) }) else {
        return 0.0;
    };
    let file = font_file(family, weight);
    measured(|painter| painter.text_width(text, file, size, spacing)).unwrap_or_else(|| {
        let count = f64::from(u32::try_from(text.chars().count()).unwrap_or(u32::MAX));
        count * size * 0.6
    })
}

/// The ascent of `family` at `weight` and `size`.
///
/// # Safety
/// `family` is a NUL-terminated string that outlives the call, as Osprey passes it.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_ascent(family: *const c_char, weight: i64, size: f64) -> f64 {
    // SAFETY: see the function's contract.
    let Some(family) = (unsafe { borrowed(family) }) else {
        return size * 1.12;
    };
    let file = font_file(family, weight);
    measured(|painter| painter.vertical_metrics(file, size).map(|(ascent, _)| ascent)).unwrap_or(size * 1.12)
}

/// The descent of `family` at `weight` and `size`.
///
/// # Safety
/// `family` is a NUL-terminated string that outlives the call, as Osprey passes it.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn flutter_host_descent(family: *const c_char, weight: i64, size: f64) -> f64 {
    // SAFETY: see the function's contract.
    let Some(family) = (unsafe { borrowed(family) }) else {
        return size * 0.28;
    };
    let file = font_file(family, weight);
    measured(|painter| painter.vertical_metrics(file, size).map(|(_, descent)| descent)).unwrap_or(size * 0.28)
}

/// Ensures the UI thread's `ProGPU` painter is ready, runs one Osprey frame with real text metrics,
/// and returns its shaped [`Frame`].
///
/// # Errors
/// The frame's size when Osprey refused or faulted it.
pub fn capture_frame(
    width: f64,
    height: f64,
    tap: Option<Point>,
    font_dir: Option<&Path>,
) -> Result<Frame, String> {
    PAINTER.with_borrow_mut(|slot| {
        if slot.is_none() {
            *slot = Some(Painter::new(font_dir));
        }
    });
    RECORDED.set(Some(Vec::new()));
    let (tapped, x, y) = tap.map_or((false, 0.0, 0.0), |pt| (true, pt.x, pt.y));
    // SAFETY: called on the one UI thread; Osprey exports `osprey_flutter_ferroui_frame`.
    let status = unsafe { osprey_flutter_ferroui_frame(width, height, tapped, x, y) };
    let ops = RECORDED.take().unwrap_or_default();
    if status < 0 {
        return Err(format!("Osprey refused frame ({width}x{height})"));
    }
    Ok(PAINTER.with_borrow_mut(|slot| {
        slot.as_mut().map_or_else(Frame::default, |painter| painter.frame(ops))
    }))
}

/// Writes one line of the host's log to standard error; a closed stream drops it.
pub fn log(line: &str) {
    drop(writeln!(io::stderr().lock(), "{line}"));
}

/// Writes one line of a smoke run's report to standard output; a closed stream drops it.
pub fn report(line: &str) {
    drop(writeln!(io::stdout().lock(), "{line}"));
}

/// What an op needs built on the UI thread, where `ProGPU`'s services are, before a render thread draws it.
#[derive(Clone)]
enum Built {
    /// Nothing: the op draws from its own fields.
    Nothing,
    /// The shaped glyphs of a text op whose font loaded.
    Glyphs(Arc<dyn IGlyphRunImpl>),
    /// The path of a rectangle with rounded corners.
    Path(Arc<dyn IGeometryImpl>),
}

/// A display list with its text shaped and its rounded rectangles traced: `Send`, so a render thread can
/// replay it.
#[derive(Clone, Default)]
pub struct Frame {
    /// The draw calls, in paint order.
    pub ops: Vec<Op>,
    /// What each op had built.
    built: Vec<Built>,
}

impl fmt::Debug for Frame {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_struct("Frame").field("ops", &self.ops).finish_non_exhaustive()
    }
}

impl Frame {
    /// Clears to white and draws every op; text draws its shaped glyph run.
    pub fn replay(&self, ctx: &mut dyn IDrawingContextImpl) {
        ctx.clear(Color::from_uint32(0xffff_ffff));
        for (op, built) in self.ops.iter().zip(&self.built) {
            match (op, built) {
                (Op::Rect(bounds, _, argb), Built::Path(path)) => fill_rect(ctx, Some(&**path), *bounds, *argb),
                (Op::Rect(bounds, _, argb), _) => fill_rect(ctx, None, *bounds, *argb),
                (Op::StrokeRect(bounds, radius, width, argb), _) => {
                    draw_stroke_rect(ctx, *bounds, *radius, *width, *argb);
                }
                (Op::Shadow(bounds, radius, elev, argb), _) => draw_shadow(ctx, *bounds, *radius, *elev, *argb),
                (Op::Oval(bounds, argb), _) => draw_oval(ctx, *bounds, *argb),
                (Op::Text { argb, .. }, Built::Glyphs(run)) => {
                    let ink = ImmutableSolidColorBrush::new(Color::from_uint32(*argb));
                    ctx.draw_glyph_run(Some(&ink), &**run);
                }
                (Op::Text { .. }, _) => {}
            }
        }
    }

    /// The centre of the first 56x56 rectangle: a `FloatingActionButton`.
    #[must_use]
    pub fn fab_center(&self) -> Option<Point> {
        self.ops.iter().find_map(|op| match op {
            Op::Rect(b, _, _) if (b.width - 56.0).abs() < 1.0 && (b.height - 56.0).abs() < 1.0 => {
                Some(Point::new(b.x + b.width / 2.0, b.y + b.height / 2.0))
            }
            Op::Rect(..) | Op::StrokeRect(..) | Op::Shadow(..) | Op::Oval(..) | Op::Text { .. } => None,
        })
    }

    /// Every text run, in paint order.
    #[must_use]
    pub fn texts(&self) -> Vec<String> {
        self.ops
            .iter()
            .filter_map(|op| match op {
                Op::Text { text, .. } => Some(text.clone()),
                Op::Rect(..) | Op::StrokeRect(..) | Op::Shadow(..) | Op::Oval(..) => None,
            })
            .collect()
    }

    /// The colour of the topmost-painted full-width rectangle at the top edge: the app bar's, over the page's.
    #[must_use]
    pub fn top_colour(&self, width: f64) -> Option<u32> {
        self.ops.iter().rev().find_map(|op| match op {
            Op::Rect(b, _, argb) if b.y.abs() < 0.5 && (b.width - width).abs() < 0.5 => Some(*argb),
            Op::Rect(..) | Op::StrokeRect(..) | Op::Shadow(..) | Op::Oval(..) | Op::Text { .. } => None,
        })
    }
}

/// Shapes display lists with the services `ProGPU` registered in the UI thread's locator.
pub struct Painter {
    /// Creates glyph runs.
    render: Rc<dyn IPlatformRenderInterface>,
    /// Loads font faces.
    fonts: Rc<dyn IFontManagerImpl>,
    /// Shapes text into glyphs.
    shaper: Rc<dyn ITextShaperImpl>,
    /// The Material fonts, when a font folder was given.
    faces: Option<Faces>,
}

impl fmt::Debug for Painter {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_struct("Painter").finish_non_exhaustive()
    }
}

impl Painter {
    /// A painter over the UI thread's `ProGPU` services, reading fonts from `font_dir`.
    #[must_use]
    pub fn new(font_dir: Option<&Path>) -> Self {
        let locator = FerroLocator::current();
        Self {
            render: locator.get_required_service::<dyn IPlatformRenderInterface>(),
            fonts: locator.get_required_service::<dyn IFontManagerImpl>(),
            shaper: locator.get_required_service::<dyn ITextShaperImpl>(),
            faces: font_dir.map(Faces::new),
        }
    }

    /// The ascent and descent of the face in `file` at `size`.
    pub fn vertical_metrics(&mut self, file: &str, size: f64) -> Option<(f64, f64)> {
        self.faces.as_mut()?.vertical_metrics(&*self.fonts, file, size)
    }

    /// The advance width of `text` in `file` at `size`, each glyph followed by `spacing`.
    pub fn text_width(&mut self, text: &str, file: &str, size: f64, spacing: f64) -> Option<f64> {
        self.faces.as_mut()?.text_width(&*self.fonts, &*self.shaper, text, file, size, spacing)
    }

    /// Shapes each text op into a glyph run and traces each rounded rectangle; a font that is missing
    /// leaves its text out.
    pub fn frame(&mut self, ops: Vec<Op>) -> Frame {
        let built = ops.iter().map(|op| self.build(op)).collect();
        Frame { ops, built }
    }

    /// What `op` needs built before it is drawn.
    fn build(&mut self, op: &Op) -> Built {
        match op {
            Op::Rect(bounds, radius, _) => rounded_rect_path(&*self.render, *bounds, *radius).map_or(Built::Nothing, Built::Path),
            Op::Text { .. } => self.run(op).map_or(Built::Nothing, Built::Glyphs),
            Op::StrokeRect(..) | Op::Shadow(..) | Op::Oval(..) => Built::Nothing,
        }
    }

    /// The glyph run of `op` when it is text.
    fn run(&mut self, op: &Op) -> Option<Arc<dyn IGlyphRunImpl>> {
        let Op::Text { text, file, spacing, origin, size, .. } = op else { return None };
        let face = self.faces.as_mut()?.face(&*self.fonts, file)?;
        let glyphs = shape(&*self.shaper, &face, text, *size, *spacing);
        Some(self.render.create_glyph_run(&face, *size, &glyphs, *origin))
    }
}
