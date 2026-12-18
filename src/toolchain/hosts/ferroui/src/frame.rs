//! [FLUTTER-RENDERER-DISPLAY-LIST] One offscreen frame: each display-list command has one mapping here.
#![expect(clippy::float_arithmetic, reason = "geometry, shadows and device scaling are in real-valued logical pixels")]

use crate::glyphs::Cell;
use crate::text::{shape, Faces};
use ferroui_base::media::immutable::{ImmutablePen, ImmutableSolidColorBrush};
use ferroui_base::media::text_formatting::GlyphInfo;
use ferroui_base::media::{BoxShadow, BoxShadows, Color, IBrush, IImmutableBrush, SweepDirection};
use ferroui_base::platform::{
    IDrawingContextImpl, IFontManagerImpl, IGeometryImpl, IPlatformRenderInterface, IRenderTargetBitmapImpl,
    ITextShaperImpl, PixelFormat,
};
use ferroui_base::{FerroLocator, Matrix, PixelSize, Point, Rect, RoundedRect, Size, Vector};
use ferroui_progpu_rust::{ProGpuFontManager, ProGpuPlatformRenderInterface, ProGpuTextShaper};
use std::fmt;
use std::path::Path;
use std::rc::Rc;
use std::sync::Arc;

/// Why a frame could not be drawn or saved.
#[derive(Debug)]
pub enum FrameError {
    /// A font file is missing or is not a font.
    Font(String),
    /// The image could not be written.
    Image(String),
}

/// An offscreen `ProGPU` target of `width` by `height` logical pixels at `ratio` device pixels each.
pub struct Frame {
    /// `ProGPU`'s renderer, which makes the target and glyph runs.
    render: Rc<dyn IPlatformRenderInterface>,
    /// The font manager that reads faces.
    fonts: Rc<dyn IFontManagerImpl>,
    /// The shaper that lays out glyphs.
    shaper: Rc<dyn ITextShaperImpl>,
    /// The faces read so far.
    faces: Faces,
    /// The offscreen bitmap drawn into.
    target: Arc<dyn IRenderTargetBitmapImpl>,
    /// The drawing context on `target`.
    context: Box<dyn IDrawingContextImpl>,
    /// The size of `target` in device pixels.
    pixels: PixelSize,
    /// Device pixels per logical pixel.
    ratio: f64,
    /// The cell of every glyph drawn so far.
    cells: Vec<Cell>,
}

impl fmt::Debug for Frame {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f
            .debug_struct("Frame")
            .field("pixels", &(self.pixels.width, self.pixels.height))
            .field("ratio", &self.ratio)
            .field("cells", &self.cells.len())
            .finish_non_exhaustive()
    }
}

/// Rounds `value` to the nearest `i32`, clamped to its range (`NaN` gives 0).
#[must_use]
#[expect(
    clippy::as_conversions,
    clippy::cast_possible_truncation,
    reason = "Rust has no checked float-to-int conversion; `as` saturates and maps NaN to 0, which is the clamp wanted"
)]
pub const fn round_to_i32(value: f64) -> i32 {
    value.round() as i32
}

/// A solid brush of an ARGB colour.
fn brush(argb: u32) -> ImmutableSolidColorBrush {
    ImmutableSolidColorBrush::new(Color::from_uint32(argb))
}

/// `ProGPU`'s renderer, font manager and shaper, bound where `FerroUI`'s text code looks its services up.
fn services() -> (
    Rc<dyn IPlatformRenderInterface>,
    Rc<dyn IFontManagerImpl>,
    Rc<dyn ITextShaperImpl>,
) {
    let render: Rc<dyn IPlatformRenderInterface> = Rc::new(ProGpuPlatformRenderInterface::new());
    let fonts: Rc<dyn IFontManagerImpl> = Rc::new(ProGpuFontManager::new());
    let shaper: Rc<dyn ITextShaperImpl> = Rc::new(ProGpuTextShaper::new());
    let _: &FerroLocator = FerroLocator::current_mutable()
        .bind::<dyn IPlatformRenderInterface>()
        .to_constant(Rc::clone(&render))
        .bind::<dyn IFontManagerImpl>()
        .to_constant(Rc::clone(&fonts))
        .bind::<dyn ITextShaperImpl>()
        .to_constant(Rc::clone(&shaper));
    (render, fonts, shaper)
}

/// One of the two shadows Flutter's engine draws under a raised surface, as multiples of its elevation:
/// how far it falls, how much it grows, the sigma of its Gaussian edge, and its share of the colour's alpha.
struct Light {
    /// How far the shadow falls below the surface.
    fall: f64,
    /// How much the shadow grows beyond the surface.
    spread: f64,
    /// The sigma of the shadow's Gaussian edge.
    sigma: f64,
    /// The shadow's share of the colour's alpha, in thousandths.
    alpha: u16,
}

/// Skia's ambient shadow (`kAmbientAlpha` 0.039, a ramp half the elevation wide), as the Gaussian that fits it.
const AMBIENT: Light = Light {
    fall: 0.0,
    spread: 0.19,
    sigma: 0.10,
    alpha: 28,
};
/// Skia's spot shadow (`kSpotAlpha` 0.25 under a directional light of radius 800 at height 600: it falls
/// the elevation and ramps four thirds of it either side of the edge), as the Gaussian that fits it.
const SPOT: Light = Light {
    fall: 0.98,
    spread: -0.18,
    sigma: 0.645,
    alpha: 246,
};

/// The box shadow of `light` at `elevation`, cast by a shape pulled in by `inset`; `ProGPU` takes a blur
/// radius, whose sigma is `0.288675 * blur + 0.5`.
fn box_shadow(light: &Light, elevation: f64, inset: f64, color: Color) -> BoxShadow {
    let thousandths = u16::from(color.a).saturating_mul(light.alpha).saturating_add(500);
    let alpha = u8::try_from(thousandths.checked_div(1000).unwrap_or(0)).unwrap_or(u8::MAX);
    BoxShadow {
        offset_x: 0.0,
        offset_y: light.fall * elevation,
        blur: (light.sigma.mul_add(elevation, -0.5) / 0.288_675).max(0.0),
        spread: light.spread.mul_add(elevation, inset),
        color: Color::from_argb(alpha, color.r, color.g, color.b),
        is_inset: false,
    }
}

/// Converts an Osprey `int` ARGB colour to `u32`.
#[must_use]
pub fn argb_u32(argb: i64) -> u32 {
    u32::try_from(argb & 0xffff_ffff).unwrap_or(0)
}

/// A rectangle with corners of `radius` as a path; `None` when square.
///
/// `ProGPU` fills a path from 8x8 coverage samples a pixel, while its analytic rounded rectangle covers the
/// pixels an arc crosses more than Flutter does.
#[must_use]
pub fn rounded_rect_path(
    render: &dyn IPlatformRenderInterface,
    bounds: Rect,
    radius: f64,
) -> Option<Arc<dyn IGeometryImpl>> {
    let r = radius.min(bounds.width / 2.0).min(bounds.height / 2.0);
    if r <= 0.0 {
        return None;
    }
    let (left, top, right, bottom) = (bounds.x, bounds.y, bounds.right(), bounds.bottom());
    // Each side from the arc before it, then the arc of the corner it runs into, clockwise from the top.
    let sides = [
        (Point::new(right - r, top), Point::new(right, top + r)),
        (Point::new(right, bottom - r), Point::new(right - r, bottom)),
        (Point::new(left + r, bottom), Point::new(left, bottom - r)),
        (Point::new(left, top + r), Point::new(left + r, top)),
    ];
    let mut path = render.create_stream_geometry_builder(None);
    path.begin_figure(Point::new(left + r, top), true);
    for (side, arc) in sides {
        path.line_to(side, false);
        path.arc_to(arc, Size::new(r, r), 0.0, false, SweepDirection::Clockwise, false);
    }
    path.end_figure(true);
    Some(path.to_geometry())
}

/// Fills `path`, or the rectangle `bounds` when it has no rounded path.
pub fn fill_rect(ctx: &mut dyn IDrawingContextImpl, path: Option<&dyn IGeometryImpl>, bounds: Rect, argb: u32) {
    let fill = brush(argb);
    let paint: &dyn IBrush = &fill;
    match path {
        Some(shape) => ctx.draw_geometry(Some(paint), None, shape),
        None => ctx.draw_rectangle(Some(paint), None, RoundedRect::from_rect(bounds), &BoxShadows::default()),
    }
}

/// Strokes a rounded rectangle inset inside `bounds` (matching Flutter's `BorderSide.strokeAlignInside`).
pub fn draw_stroke_rect(
    ctx: &mut dyn IDrawingContextImpl,
    bounds: Rect,
    radius: f64,
    width: f64,
    argb: u32,
) {
    if width <= 0.0 || (argb >> 24) == 0 {
        return;
    }
    let inset = width * 0.5;
    let inner = Rect::new(
        bounds.x + inset,
        bounds.y + inset,
        (bounds.width - width).max(0.0),
        (bounds.height - width).max(0.0),
    );
    let inner_r = (radius - inset).max(0.0);
    let stroke: Rc<dyn IImmutableBrush> = Rc::new(brush(argb));
    let pen = ImmutablePen::with_brush(Some(stroke), width);
    let rounded = RoundedRect::from_radius_xy(inner, inner_r, inner_r);
    ctx.draw_rectangle(None, Some(&pen), rounded, &BoxShadows::default());
}

/// Fills an ellipse inscribed in `bounds` on any `ProGPU` drawing context.
pub fn draw_oval(ctx: &mut dyn IDrawingContextImpl, bounds: Rect, argb: u32) {
    let fill = brush(argb);
    let paint: &dyn IBrush = &fill;
    ctx.draw_ellipse(Some(paint), None, bounds);
}

/// Draws a Material elevation shadow on any `ProGPU` drawing context.
pub fn draw_shadow(
    ctx: &mut dyn IDrawingContextImpl,
    bounds: Rect,
    radius: f64,
    elevation: f64,
    argb: u32,
) {
    let inset = shadow_inset(bounds, radius);
    let shadows = material_shadows(elevation, inset, Color::from_uint32(argb));
    let rounded = RoundedRect::from_radius_xy(bounds.deflate(inset), radius - inset, radius - inset);
    ctx.draw_rectangle(None, None, rounded, &shadows);
}

/// `ProGPU` keeps a shadow out from under the shape that casts it, but Flutter paints the shadow whole, so the
/// shape's antialiased edge lies over shadow. Pulling the shape in by this much, and spreading the shadow by as
/// much, casts the same shadow with shadow under the shape's edge.
const SHADOW_INSET: f64 = 0.5;

/// How far a shape of `bounds` with corners of `radius` can be pulled in and keep its corners' kind.
fn shadow_inset(bounds: Rect, radius: f64) -> f64 {
    let fits = bounds.width > 2.0 * SHADOW_INSET && bounds.height > 2.0 * SHADOW_INSET;
    let corners_kept = radius == 0.0 || radius > SHADOW_INSET;
    if fits && corners_kept { SHADOW_INSET } else { 0.0 }
}

/// [FLUTTER-RENDERER-SHADOW] Flutter's shadow for `elevation` (`Canvas.drawShadow`), cast by a shape pulled in
/// by `inset`.
#[must_use]
pub fn material_shadows(elevation: f64, inset: f64, color: Color) -> BoxShadows {
    BoxShadows::with_rest(
        box_shadow(&AMBIENT, elevation, inset, color),
        &[box_shadow(&SPOT, elevation, inset, color)],
    )
}

/// `logical` pixels in whole device pixels at `ratio`, at least one.
fn device(logical: f64, ratio: f64) -> i32 {
    round_to_i32(logical * ratio).max(1)
}

/// The cells of `glyphs` set from `origin` on the baseline: each as wide as its advance, from the face's
/// ascent to its descent (`rise`), in device pixels at `ratio`.
fn cells(glyphs: &[GlyphInfo], origin: Point, rise: (f64, f64), ratio: f64) -> Vec<Cell> {
    let edge = |logical: f64| u32::try_from(round_to_i32(logical * ratio).max(0)).unwrap_or(0);
    let (top, bottom) = (edge(origin.y - rise.0), edge(origin.y + rise.1));
    let mut pen = origin.x;
    let cell = |glyph: &GlyphInfo| {
        let left = pen;
        pen += glyph.glyph_advance;
        [edge(left), top, edge(pen), bottom]
    };
    glyphs.iter().map(cell).collect()
}

impl Frame {
    /// Opens a frame cleared to opaque white, reading fonts from `font_folder`.
    #[must_use]
    pub fn new(width: f64, height: f64, ratio: f64, font_folder: &Path) -> Self {
        let (render, fonts, shaper) = services();
        let pixels = PixelSize::new(device(width, ratio), device(height, ratio));
        let target = render.create_render_target_bitmap(pixels, Vector::new(96.0, 96.0));
        let mut context = target.create_drawing_context();
        context.clear(Color::from_uint32(0xffff_ffff));
        context.set_transform(Matrix::create_scale(ratio, ratio));
        Self {
            render,
            fonts,
            shaper,
            faces: Faces::new(font_folder),
            target,
            context,
            pixels,
            ratio,
            cells: Vec::new(),
        }
    }

    /// Fills a rectangle whose corners are rounded by `radius`.
    pub fn rect(&mut self, bounds: Rect, radius: f64, argb: u32) {
        let path = rounded_rect_path(&*self.render, bounds, radius);
        fill_rect(&mut *self.context, path.as_deref(), bounds, argb);
    }

    /// Strokes a rounded rectangle inset inside `bounds`.
    pub fn stroke_rect(&mut self, bounds: Rect, radius: f64, width: f64, argb: u32) {
        draw_stroke_rect(&mut *self.context, bounds, radius, width, argb);
    }

    /// Fills the ellipse inscribed in `bounds`.
    pub fn oval(&mut self, bounds: Rect, argb: u32) {
        draw_oval(&mut *self.context, bounds, argb);
    }

    /// Draws the shadow a Material surface at `elevation` casts under its rounded rectangle, as Flutter's
    /// `Canvas.drawShadow` does: a soft ambient shadow all round and a spot shadow from a light above.
    pub fn shadow(&mut self, bounds: Rect, radius: f64, elevation: f64, argb: u32) {
        draw_shadow(&mut *self.context, bounds, radius, elevation, argb);
    }

    /// The ascent and descent of the face of `file` at `size`.
    ///
    /// # Errors
    /// When the font file cannot be read.
    pub fn vertical_metrics(&mut self, file: &str, size: f64) -> Result<(f64, f64), FrameError> {
        self.faces
            .vertical_metrics(&*self.fonts, file, size)
            .ok_or_else(|| FrameError::Font(file.to_owned()))
    }

    /// The advance width of `text` in the face of `file` at `size`, each glyph followed by `spacing`.
    ///
    /// # Errors
    /// When the font file cannot be read.
    pub fn text_width(
        &mut self,
        text: &str,
        file: &str,
        size: f64,
        spacing: f64,
    ) -> Result<f64, FrameError> {
        self.faces
            .text_width(&*self.fonts, &*self.shaper, text, file, size, spacing)
            .ok_or_else(|| FrameError::Font(file.to_owned()))
    }

    /// Draws one line of `text` with its baseline starting at `origin`, each glyph followed by `spacing`.
    ///
    /// # Errors
    /// When the font file cannot be read.
    pub fn text(
        &mut self,
        text: &str,
        file: &str,
        size: f64,
        spacing: f64,
        origin: Point,
        argb: u32,
    ) -> Result<(), FrameError> {
        let face = self
            .faces
            .face(&*self.fonts, file)
            .ok_or_else(|| FrameError::Font(file.to_owned()))?;
        let glyphs = shape(&*self.shaper, &face, text, size, spacing);
        let rise = self.vertical_metrics(file, size)?;
        self.cells.extend(cells(&glyphs, origin, rise, self.ratio));
        let run = self.render.create_glyph_run(&face, size, &glyphs, origin);
        let ink = brush(argb);
        let paint: &dyn IBrush = &ink;
        self.context.draw_glyph_run(Some(paint), &*run);
        Ok(())
    }

    /// The cell of every glyph drawn so far, for the glyph score.
    #[must_use]
    pub fn cells(&self) -> &[Cell] {
        &self.cells
    }

    /// Finishes drawing and returns the frame as rows of RGBA bytes.
    #[must_use]
    pub fn finish(mut self) -> (PixelSize, Vec<u8>) {
        self.context.dispose();
        let framebuffer = self.target.lock();
        let layout = Layout {
            row_bytes: usize::try_from(framebuffer.row_bytes().unsigned_abs()).unwrap_or(0),
            columns: usize::try_from(self.pixels.width.unsigned_abs()).unwrap_or(0),
            rows: usize::try_from(self.pixels.height.unsigned_abs()).unwrap_or(0),
            bgra: framebuffer.format() == PixelFormat::BGRA8888,
        };
        let mut rgba = Vec::new();
        framebuffer.with_data(&mut |data| rgba = layout.rgba(data));
        framebuffer.dispose();
        (self.pixels, rgba)
    }
}

/// How a locked framebuffer lays out its pixels.
struct Layout {
    /// Bytes from one row to the next, padding included.
    row_bytes: usize,
    /// Pixels a row.
    columns: usize,
    /// Rows of pixels.
    rows: usize,
    /// Whether pixels are stored blue first.
    bgra: bool,
}

impl Layout {
    /// The framebuffer's pixels as tightly packed RGBA rows.
    fn rgba(&self, data: &[u8]) -> Vec<u8> {
        let row_width = self.columns.saturating_mul(4);
        let mut rgba = Vec::with_capacity(row_width.saturating_mul(self.rows));
        for row in data.chunks(self.row_bytes.max(1)).take(self.rows) {
            let pixels = row.get(..row_width).unwrap_or_default();
            for &[first, green, third, alpha] in pixels.as_chunks::<4>().0 {
                rgba.extend(if self.bgra { [third, green, first, alpha] } else { [first, green, third, alpha] });
            }
        }
        rgba
    }
}

/// Writes rows of RGBA bytes as a PNG.
///
/// # Errors
/// When the file cannot be created or encoded.
pub fn save(path: &Path, width: u32, height: u32, rgba: &[u8]) -> Result<(), FrameError> {
    let image =
        |error: &dyn fmt::Display| FrameError::Image(format!("{}: {error}", path.display()));
    let file = std::fs::File::create(path).map_err(|error| image(&error))?;
    let mut encoder = png::Encoder::new(std::io::BufWriter::new(file), width, height);
    encoder.set_color(png::ColorType::Rgba);
    encoder.set_depth(png::BitDepth::Eight);
    let mut writer = encoder.write_header().map_err(|error| image(&error))?;
    writer.write_image_data(rgba).map_err(|error| image(&error))
}
