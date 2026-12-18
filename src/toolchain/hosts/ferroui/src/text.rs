//! [FLUTTER-RENDERER-TEXT] Faces read from font files, shaped by `ProGPU`'s own shaper.

use ferroui_base::media::text_formatting::{GlyphInfo, TextShaperOptions};
use ferroui_base::media::{FontSimulations, GlyphTypeface};
use ferroui_base::platform::{IFontManagerImpl, ITextShaperImpl};
use ferroui_base::utilities::ReadOnlyMemory;
use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::rc::Rc;

/// The faces of one font folder, by file name, read on first use.
pub struct Faces {
    folder: PathBuf,
    loaded: HashMap<String, Rc<GlyphTypeface>>,
}

impl Faces {
    pub fn new(folder: &Path) -> Self {
        Self {
            folder: folder.to_path_buf(),
            loaded: HashMap::new(),
        }
    }

    /// The face in `file`, or `None` when it cannot be read as a font.
    pub fn face(&mut self, fonts: &dyn IFontManagerImpl, file: &str) -> Option<Rc<GlyphTypeface>> {
        if let Some(face) = self.loaded.get(file) {
            return Some(face.clone());
        }
        let bytes = std::fs::read(self.folder.join(file)).ok()?;
        let platform =
            fonts.try_create_glyph_typeface_from_stream(&mut &bytes[..], FontSimulations::None)?;
        let face = GlyphTypeface::new(platform, FontSimulations::None).ok()?;
        self.loaded.insert(file.to_owned(), face.clone());
        Some(face)
    }
}

/// The glyphs of `text` at `size`, left to right, each followed by `spacing`.
pub fn shape(
    shaper: &dyn ITextShaperImpl,
    face: &Rc<GlyphTypeface>,
    text: &str,
    size: f64,
    spacing: f64,
) -> Vec<GlyphInfo> {
    let units: Vec<u16> = text.encode_utf16().collect();
    let options = TextShaperOptions::with_all(face.clone(), size, 0, None, 0.0, spacing, None);
    shaper
        .shape_text(&ReadOnlyMemory::from_vec(units), &options)
        .glyph_infos()
        .to_vec()
}

/// The advance width of shaped glyphs.
pub fn width(glyphs: &[GlyphInfo]) -> f64 {
    glyphs.iter().map(|glyph| glyph.glyph_advance).sum()
}
