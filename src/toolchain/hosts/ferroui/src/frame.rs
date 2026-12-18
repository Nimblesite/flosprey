//! [FLUTTER-RENDERER-DISPLAY-LIST] One offscreen frame: each display-list command has one mapping here.

use crate::text::{shape, width, Faces};
use ferroui_base::media::immutable::ImmutableSolidColorBrush;
use ferroui_base::media::{BoxShadows, Color, GlyphTypeface, IBrush};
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

/// The part of a line box above the baseline.
fn ascent_share(face: &GlyphTypeface) -> f64 {
    let metrics = face.metrics();
    let (ascent, descent) = (
        f64::from(metrics.ascent.abs()),
        f64::from(metrics.descent.abs()),
    );
    ascent / (ascent + descent)
}

fn device(logical: f64, ratio: f64) -> i32 {
    #[allow(clippy::cast_possible_truncation)]
    let pixels = (logical * ratio).round() as i32;
    pixels.max(1)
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
        }
    }

    /// Fills a rectangle whose corners are rounded by `radius`.
    pub fn rect(&mut self, bounds: Rect, radius: f64, argb: u32) {
        let fill = brush(argb);
        let rounded = RoundedRect::from_radius_xy(bounds, radius, radius);
        self.context.draw_rectangle(
            Some(&fill as &dyn IBrush),
            None,
            rounded,
            &BoxShadows::default(),
        );
    }

    /// Fills the ellipse inscribed in `bounds`.
    pub fn oval(&mut self, bounds: Rect, argb: u32) {
        let fill = brush(argb);
        self.context
            .draw_ellipse(Some(&fill as &dyn IBrush), None, bounds);
    }

    /// The height of one line of the face of `file` at `size` when the style sets no height: ascent plus descent.
    ///
    /// # Errors
    /// When the font file cannot be read.
    pub fn line_height(&mut self, file: &str, size: f64) -> Result<f64, FrameError> {
        let face = self
            .faces
            .face(&*self.fonts, file)
            .ok_or_else(|| FrameError::Font(file.to_owned()))?;
        let metrics = face.metrics();
        Ok(f64::from(metrics.ascent.abs() + metrics.descent.abs())
            / f64::from(metrics.design_em_height)
            * size)
    }

    /// The advance width of `text` in the face of `file` at `size`.
    ///
    /// # Errors
    /// When the font file cannot be read.
    pub fn text_width(&mut self, text: &str, file: &str, size: f64) -> Result<f64, FrameError> {
        let face = self
            .faces
            .face(&*self.fonts, file)
            .ok_or_else(|| FrameError::Font(file.to_owned()))?;
        Ok(width(&shape(&*self.shaper, &face, text, size)))
    }

    /// Draws one line of `text` in a line box of `line` height whose top left is `origin`. The baseline sits
    /// where Flutter puts it: the box's height shared between ascent and descent in the face's own proportion.
    ///
    /// # Errors
    /// When the font file cannot be read.
    pub fn text(
        &mut self,
        text: &str,
        file: &str,
        size: f64,
        line: f64,
        origin: Point,
        argb: u32,
    ) -> Result<(), FrameError> {
        let face = self
            .faces
            .face(&*self.fonts, file)
            .ok_or_else(|| FrameError::Font(file.to_owned()))?;
        let glyphs = shape(&*self.shaper, &face, text, size);
        let baseline = Point::new(origin.x, origin.y + line * ascent_share(&face));
        let run = self.render.create_glyph_run(&face, size, &glyphs, baseline);
        let ink = brush(argb);
        self.context
            .draw_glyph_run(Some(&ink as &dyn IBrush), &*run);
        Ok(())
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
