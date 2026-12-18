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
