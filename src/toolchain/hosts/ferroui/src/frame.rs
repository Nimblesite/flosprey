//! [FLUTTER-RENDERER-DISPLAY-LIST] One offscreen frame: each display-list command has one mapping here.

use crate::glyphs::Cell;
use crate::text::{shape, width, Faces};
use ferroui_base::media::immutable::ImmutableSolidColorBrush;
use ferroui_base::media::text_formatting::GlyphInfo;
use ferroui_base::media::{BoxShadow, BoxShadows, Color, IBrush};
use ferroui_base::platform::{
    IDrawingContextImpl, IFontManagerImpl, IPlatformRenderInterface, IRenderTargetBitmapImpl,
    ITextShaperImpl, PixelFormat,
};
use ferroui_base::{FerroLocator, Matrix, PixelSize, Point, Rect, RoundedRect, Vector};
use ferroui_progpu_rust::{ProGpuFontManager, ProGpuPlatformRenderInterface, ProGpuTextShaper};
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
    render: Rc<dyn IPlatformRenderInterface>,
    fonts: Rc<dyn IFontManagerImpl>,
    shaper: Rc<dyn ITextShaperImpl>,
    faces: Faces,
    target: Arc<dyn IRenderTargetBitmapImpl>,
    context: Box<dyn IDrawingContextImpl>,
    pixels: PixelSize,
    ratio: f64,
    cells: Vec<Cell>,
}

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
    FerroLocator::current_mutable()
        .bind::<dyn IPlatformRenderInterface>()
        .to_constant(render.clone())
        .bind::<dyn IFontManagerImpl>()
        .to_constant(fonts.clone())
        .bind::<dyn ITextShaperImpl>()
        .to_constant(shaper.clone());
    (render, fonts, shaper)
}

/// One of the two shadows Flutter's engine draws under a raised surface, as multiples of its elevation:
/// how far it falls, how much it grows, the sigma of its Gaussian edge, and its share of the colour's alpha.
struct Light {
    fall: f64,
    spread: f64,
    sigma: f64,
    alpha: f64,
}

/// Skia's ambient shadow (`kAmbientAlpha` 0.039, a ramp half the elevation wide), as the Gaussian that fits it.
const AMBIENT: Light = Light {
    fall: 0.0,
    spread: 0.19,
    sigma: 0.10,
    alpha: 0.028,
};
/// Skia's spot shadow (`kSpotAlpha` 0.25 under a directional light of radius 800 at height 600: it falls
/// the elevation and ramps four thirds of it either side of the edge), as the Gaussian that fits it.
const SPOT: Light = Light {
    fall: 0.98,
    spread: -0.18,
    sigma: 0.645,
    alpha: 0.246,
};

/// The box shadow of `light` at `elevation`; `ProGPU` takes a blur radius, whose sigma is `0.288675 * blur + 0.5`.
fn box_shadow(light: &Light, elevation: f64, color: Color) -> BoxShadow {
    #[allow(clippy::cast_possible_truncation, clippy::cast_sign_loss)]
    let alpha = (f64::from(color.a) * light.alpha).round() as u8;
    BoxShadow {
        offset_x: 0.0,
        offset_y: light.fall * elevation,
        blur: ((light.sigma * elevation - 0.5) / 0.288_675).max(0.0),
        spread: light.spread * elevation,
        color: Color::from_argb(alpha, color.r, color.g, color.b),
        is_inset: false,
    }
}

/// Converts an Osprey `int` ARGB colour to `u32`.
#[must_use]
#[allow(clippy::cast_possible_truncation, clippy::cast_sign_loss)]
pub fn argb_u32(argb: i64) -> u32 {
    argb as u32
}

/// Fills a rounded rectangle on any `ProGPU` drawing context.
pub fn draw_rect(ctx: &mut dyn IDrawingContextImpl, bounds: Rect, radius: f64, argb: u32) {
    let fill = brush(argb);
    let rounded = RoundedRect::from_radius_xy(bounds, radius, radius);
    ctx.draw_rectangle(Some(&fill as &dyn IBrush), None, rounded, &BoxShadows::default());
}

/// Fills an ellipse inscribed in `bounds` on any `ProGPU` drawing context.
pub fn draw_oval(ctx: &mut dyn IDrawingContextImpl, bounds: Rect, argb: u32) {
    let fill = brush(argb);
    ctx.draw_ellipse(Some(&fill as &dyn IBrush), None, bounds);
}

/// Draws a Material elevation shadow on any `ProGPU` drawing context.
pub fn draw_shadow(
    ctx: &mut dyn IDrawingContextImpl,
    bounds: Rect,
    radius: f64,
    elevation: f64,
    argb: u32,
) {
    let shadows = material_shadows(elevation, Color::from_uint32(argb));
    let rounded = RoundedRect::from_radius_xy(bounds, radius, radius);
    ctx.draw_rectangle(None, None, rounded, &shadows);
}

/// [FLUTTER-RENDERER-SHADOW] Flutter's shadow for `elevation` (`Canvas.drawShadow`).
#[must_use]
pub fn material_shadows(elevation: f64, color: Color) -> BoxShadows {
    BoxShadows::with_rest(
        box_shadow(&AMBIENT, elevation, color),
        &[box_shadow(&SPOT, elevation, color)],
    )
}

fn device(logical: f64, ratio: f64) -> i32 {
    #[allow(clippy::cast_possible_truncation)]
    let pixels = (logical * ratio).round() as i32;
    pixels.max(1)
}

/// The cells of `glyphs` set from `origin` on the baseline: each as wide as its advance, from the face's
/// ascent to its descent (`rise`), in device pixels at `ratio`.
fn cells(glyphs: &[GlyphInfo], origin: Point, rise: (f64, f64), ratio: f64) -> Vec<Cell> {
    #[allow(clippy::cast_possible_truncation, clippy::cast_sign_loss)]
    let edge = |logical: f64| (logical * ratio).round().max(0.0) as u32;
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
        draw_rect(&mut *self.context, bounds, radius, argb);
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
        let face = self
            .faces
            .face(&*self.fonts, file)
            .ok_or_else(|| FrameError::Font(file.to_owned()))?;
        let metrics = face.metrics();
        let scale = size / f64::from(metrics.design_em_height);
        Ok((
            f64::from(metrics.ascent.abs()) * scale,
            f64::from(metrics.descent.abs()) * scale,
        ))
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
        let face = self
            .faces
            .face(&*self.fonts, file)
            .ok_or_else(|| FrameError::Font(file.to_owned()))?;
        Ok(width(&shape(&*self.shaper, &face, text, size, spacing)))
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
        self.context
            .draw_glyph_run(Some(&ink as &dyn IBrush), &*run);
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
        let (row_bytes, bgra) = (
            framebuffer.row_bytes().unsigned_abs() as usize,
            framebuffer.format() == PixelFormat::BGRA8888,
        );
        let (columns, rows) = (
            self.pixels.width.unsigned_abs() as usize,
            self.pixels.height.unsigned_abs() as usize,
        );
        let mut rgba = Vec::with_capacity(columns * rows * 4);
        framebuffer.with_data(&mut |data| {
            for row in data.chunks(row_bytes).take(rows) {
                for &[first, green, third, alpha] in row[..columns * 4].as_chunks::<4>().0 {
                    rgba.extend(if bgra {
                        [third, green, first, alpha]
                    } else {
                        [first, green, third, alpha]
                    });
                }
            }
        });
        framebuffer.dispose();
        (self.pixels, rgba)
    }
}

/// Writes rows of RGBA bytes as a PNG.
///
/// # Errors
/// When the file cannot be created or encoded.
pub fn save(path: &Path, width: u32, height: u32, rgba: &[u8]) -> Result<(), FrameError> {
    let image =
        |error: &dyn std::fmt::Display| FrameError::Image(format!("{}: {error}", path.display()));
    let file = std::fs::File::create(path).map_err(|error| image(&error))?;
    let mut encoder = png::Encoder::new(std::io::BufWriter::new(file), width, height);
    encoder.set_color(png::ColorType::Rgba);
    encoder.set_depth(png::BitDepth::Eight);
    let mut writer = encoder.write_header().map_err(|error| image(&error))?;
    writer.write_image_data(rgba).map_err(|error| image(&error))
}
