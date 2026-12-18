//! [FLUTTER-RENDERER-FIDELITY] How far each glyph's ink sits from where stock Flutter put it.

use crate::score::Image;
use std::path::Path;

/// A glyph's cell in device pixels: left, top, right and bottom, the last two exclusive.
pub type Cell = [u32; 4];

/// How far the pixel at `x`, `y` is from the colour `ground`: the largest difference of a channel.
fn distance(image: &Image, x: u32, y: u32, ground: [u8; 3]) -> u8 {
    let at = (y as usize * image.width as usize + x as usize) * 4;
    let far = |channel: usize| {
        image
            .rgba
            .get(at + channel)
            .map_or(0, |&level| level.abs_diff(ground[channel]))
    };
    far(0).max(far(1)).max(far(2))
}

/// The box of the ink in `cell`: the pixels at least half as far from the colour of the cell's corner as
/// the farthest one. `None` for a cell with nothing drawn in it.
fn ink(image: &Image, [left, top, right, bottom]: Cell) -> Option<Cell> {
    let (right, bottom) = (right.min(image.width), bottom.min(image.height));
    let corner = (top as usize * image.width as usize + left as usize) * 4;
    let ground: [u8; 3] = image.rgba.get(corner..corner + 3)?.try_into().ok()?;
    let points = || (top..bottom).flat_map(|y| (left..right).map(move |x| (x, y)));
    let farthest = points()
        .map(|(x, y)| distance(image, x, y, ground))
        .max()
        .filter(|&far| far >= 32)?;
    points()
        .filter(|&(x, y)| distance(image, x, y, ground) >= farthest / 2)
        .fold(None, |found, (x, y)| {
            let [l, t, r, b] = found.unwrap_or([x, y, x, y]);
            Some([l.min(x), t.min(y), r.max(x), b.max(y)])
        })
}

/// The farthest an edge of any glyph's ink is from the reference's, in device pixels: infinite when a
/// glyph is drawn in one frame and missing from the other.
#[must_use]
pub fn worst_offset(reference: &Image, frame: &Image, cells: &[Cell]) -> f64 {
    let apart = |cell: Cell| match (ink(reference, cell), ink(frame, cell)) {
        (None, None) => 0.0,
        (Some(expected), Some(actual)) => expected
            .iter()
            .zip(actual)
            .map(|(&edge, other)| f64::from(edge.abs_diff(other)))
            .fold(0.0, f64::max),
        _ => f64::INFINITY,
    };
    cells.iter().map(|&cell| apart(cell)).fold(0.0, f64::max)
}

/// Reads glyph cells, one `left top right bottom` a line.
///
/// # Errors
/// When the file is missing or a line is not four whole numbers.
pub fn read_cells(path: &Path) -> Result<Vec<Cell>, String> {
    let text =
        std::fs::read_to_string(path).map_err(|error| format!("{}: {error}", path.display()))?;
    let cell = |line: &str| {
        let edges: Vec<u32> = line
            .split_whitespace()
            .filter_map(|edge| edge.parse().ok())
            .collect();
        Cell::try_from(edges)
            .map_err(|_| format!("{}: {line:?} is not a glyph cell", path.display()))
    };
    text.lines().map(cell).collect()
}

/// Writes glyph cells as [`read_cells`] reads them.
///
/// # Errors
/// When the file cannot be written.
pub fn write_cells(path: &Path, cells: &[Cell]) -> Result<(), String> {
    let lines: Vec<String> = cells
        .iter()
        .map(|[left, top, right, bottom]| format!("{left} {top} {right} {bottom}"))
        .collect();
    std::fs::write(path, lines.join("\n")).map_err(|error| format!("{}: {error}", path.display()))
}

#[cfg(test)]
mod tests {
    use super::{worst_offset, Image};

    /// A white 12 by 8 image with a black block of 3 by 4 whose left top corner is at `x`, 2.
    fn block(x: usize) -> Image {
        let mut rgba = vec![255; 12 * 8 * 4];
        for (row, column) in (2..6).flat_map(|row| (x..x + 3).map(move |column| (row, column))) {
            rgba[(row * 12 + column) * 4..][..3].fill(0);
        }
        Image {
            width: 12,
            height: 8,
            rgba,
        }
    }

    #[test]
    fn measures_how_far_ink_moved() {
        let blank = Image {
            width: 12,
            height: 8,
            rgba: vec![255; 12 * 8 * 4],
        };
        let cells = [[0, 0, 12, 8], [0, 0, 1, 1]];
        for (shift, expected) in [(0, 0.0), (1, 1.0), (2, 2.0), (5, 5.0)] {
            let offset = worst_offset(&block(2), &block(2 + shift), &cells);
            assert!(
                (offset - expected).abs() < f64::EPSILON,
                "moved {shift}: {offset}"
            );
            assert!(
                (worst_offset(&block(2 + shift), &block(2), &cells) - expected).abs()
                    < f64::EPSILON
            );
        }
        assert!(worst_offset(&blank, &blank, &cells).abs() < f64::EPSILON);
        assert!(worst_offset(&block(2), &blank, &cells).is_infinite());
        assert!(worst_offset(&blank, &block(2), &cells).is_infinite());
        assert!(worst_offset(&block(2), &block(4), &[]).abs() < f64::EPSILON);
        // A cell beyond the image holds no ink in either frame.
        assert!(worst_offset(&block(2), &block(4), &[[40, 40, 50, 50]]).abs() < f64::EPSILON);
    }
}
