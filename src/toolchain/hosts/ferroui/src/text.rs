//! [FLUTTER-RENDERER-TEXT] Faces read from font files, shaped by `ProGPU`'s own shaper.

use ferroui_base::media::text_formatting::{GlyphInfo, TextShaperOptions};
use ferroui_base::media::{FontSimulations, GlyphTypeface};
use ferroui_base::platform::{IFontManagerImpl, ITextShaperImpl};
use ferroui_base::utilities::ReadOnlyMemory;
use std::collections::HashMap;
use std::fmt;
use std::path::{Path, PathBuf};
use std::rc::Rc;

/// The faces of one font folder, by file name, read on first use.
pub struct Faces {
    /// The folder the font files are in.
    folder: PathBuf,
    /// The faces read so far, by file name.
    loaded: HashMap<String, Rc<GlyphTypeface>>,
}

impl fmt::Debug for Faces {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f
            .debug_struct("Faces")
            .field("folder", &self.folder)
            .field("loaded", &self.loaded.keys().collect::<Vec<_>>())
            .finish()
    }
}

impl Faces {
    /// No faces yet, to be read from `folder`.
    #[must_use]
    pub fn new(folder: &Path) -> Self {
        Self {
            folder: folder.to_path_buf(),
            loaded: HashMap::new(),
        }
    }

    /// The face in `file`, or `None` when it cannot be read as a font.
    pub fn face(&mut self, fonts: &dyn IFontManagerImpl, file: &str) -> Option<Rc<GlyphTypeface>> {
        if let Some(face) = self.loaded.get(file) {
            return Some(Rc::clone(face));
        }
        let bytes = std::fs::read(self.folder.join(file)).ok()?;
        let platform =
            fonts.try_create_glyph_typeface_from_stream(&mut bytes.as_slice(), FontSimulations::None)?;
        let face = GlyphTypeface::new(platform, FontSimulations::None).ok()?;
        Some(Rc::clone(self.loaded.entry(file.to_owned()).or_insert(face)))
    }

    /// The ascent and descent of the face in `file` at `size`, or `None` when the font is missing.
    #[expect(clippy::float_arithmetic, reason = "scales font design units to logical pixels")]
    pub fn vertical_metrics(
        &mut self,
        fonts: &dyn IFontManagerImpl,
        file: &str,
        size: f64,
    ) -> Option<(f64, f64)> {
        let face = self.face(fonts, file)?;
        let metrics = face.metrics();
        let scale = size / f64::from(metrics.design_em_height);
        Some((
            f64::from(metrics.ascent.abs()) * scale,
            f64::from(metrics.descent.abs()) * scale,
        ))
    }

    /// The advance width of `text` in `file` at `size`, each glyph followed by `spacing`.
    pub fn text_width(
        &mut self,
        fonts: &dyn IFontManagerImpl,
        shaper: &dyn ITextShaperImpl,
        text: &str,
        file: &str,
        size: f64,
        spacing: f64,
    ) -> Option<f64> {
        let face = self.face(fonts, file)?;
        Some(width(&shape(shaper, &face, text, size, spacing)))
    }
}

/// The icon of code point `glyph`, or `None` when it is 0 or not a character.
#[must_use]
pub fn icon_text(glyph: i64) -> Option<String> {
    u32::try_from(glyph).ok().filter(|&point| point != 0).and_then(char::from_u32).map(String::from)
}

/// The glyphs of `text` at `size`, left to right, each followed by `spacing`.
#[must_use]
pub fn shape(
    shaper: &dyn ITextShaperImpl,
    face: &Rc<GlyphTypeface>,
    text: &str,
    size: f64,
    spacing: f64,
) -> Vec<GlyphInfo> {
    let units: Vec<u16> = text.encode_utf16().collect();
    let options = TextShaperOptions::with_all(Rc::clone(face), size, 0, None, 0.0, spacing, None);
    shaper
        .shape_text(&ReadOnlyMemory::from_vec(units), &options)
        .glyph_infos()
        .to_vec()
}

/// The font file of a family at a weight, as Flutter's Material fonts name them.
#[must_use]
pub fn font_file(family: &str, weight: i64) -> &'static str {
    match (family, weight) {
        ("MaterialIcons", _) => "MaterialIcons-Regular.otf",
        (_, 700..) => "Roboto-Bold.ttf",
        (_, 500..) => "Roboto-Medium.ttf",
        _ => "Roboto-Regular.ttf",
    }
}

/// The advance width of shaped glyphs.
#[must_use]
pub fn width(glyphs: &[GlyphInfo]) -> f64 {
    glyphs.iter().map(|glyph| glyph.glyph_advance).sum()
}

#[cfg(test)]
mod tests {
    use super::{font_file, icon_text};

    #[test]
    fn maps_font_families_and_icon_code_points() {
        assert_eq!(font_file("MaterialIcons", 400), "MaterialIcons-Regular.otf");
        assert_eq!(font_file("Roboto", 700), "Roboto-Bold.ttf");
        assert_eq!(font_file("Roboto", 500), "Roboto-Medium.ttf");
        assert_eq!(font_file("Roboto", 400), "Roboto-Regular.ttf");
        assert_eq!(icon_text(0), None);
        assert_eq!(icon_text(-1), None);
        assert_eq!(icon_text(0xe047), Some("\u{e047}".to_owned()));
    }
}
