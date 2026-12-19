//! [FLUTTER-RENDERER-FIDELITY] How far each glyph's ink sits from where stock Flutter put it.
#![expect(clippy::float_arithmetic, reason = "the centre of ink is a weighted mean in real numbers")]

use crate::score::Image;
use std::path::Path;

/// A glyph's cell in device pixels: left, top, right and bottom, the last two exclusive.
pub type Cell = [u32; 4];

/// The byte offset of the pixel at `x`, `y`, or `None` when it overflows.
fn offset(image: &Image, x: u32, y: u32) -> Option<usize> {
    let row = usize::try_from(y).ok()?.checked_mul(usize::try_from(image.width).ok()?)?;
    row.checked_add(usize::try_from(x).ok()?)?.checked_mul(4)
}

/// How far the pixel at `x`, `y` is from the colour `ground`: the largest difference of a channel.
fn distance(image: &Image, x: u32, y: u32, ground: [u8; 3]) -> u8 {
    let pixel = offset(image, x, y).and_then(|at| image.rgba.get(at..at.checked_add(3)?));
    pixel.map_or(0, |levels| {
        levels.iter().zip(ground).map(|(&level, base)| level.abs_diff(base)).fold(0, u8::max)
    })
}

/// The centre of the ink in `cell`: the mean place of its pixels, each weighed by how far its colour is from
/// that of the cell's corner, so a neighbour's edge that strays into the cell barely moves it. `None` for a
/// cell with nothing drawn in it.
fn ink(image: &Image, [left, top, right, bottom]: Cell) -> Option<(f64, f64)> {
    let (right, bottom) = (right.min(image.width), bottom.min(image.height));
    let corner = offset(image, left, top)?;
    let ground: [u8; 3] = image.rgba.get(corner..corner.checked_add(3)?)?.try_into().ok()?;
    let points = (top..bottom).flat_map(|y| (left..right).map(move |x| (x, y)));
    let (mut weight, mut across, mut down, mut farthest) = (0.0, 0.0, 0.0, 0);
    for (x, y) in points {
        let far = distance(image, x, y, ground);
        farthest = farthest.max(far);
        weight += f64::from(far);
        across = f64::from(far).mul_add(f64::from(x), across);
        down = f64::from(far).mul_add(f64::from(y), down);
    }
    (farthest >= 32).then(|| (across / weight, down / weight))
}

/// The farthest the ink of any glyph is from the reference's, across or down, in device pixels: infinite
/// when a glyph is drawn in one frame and missing from the other.
#[must_use]
pub fn worst_offset(reference: &Image, frame: &Image, cells: &[Cell]) -> f64 {
    let apart = |cell: Cell| match (ink(reference, cell), ink(frame, cell)) {
        (None, None) => 0.0,
        (Some(expected), Some(actual)) => (expected.0 - actual.0)
            .abs()
            .max((expected.1 - actual.1).abs()),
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
        Cell::try_from(edges).map_err(|edges| {
            format!("{}: {line:?} is not a glyph cell ({} numbers)", path.display(), edges.len())
        })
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
        let inked = |row: usize, column: usize| (2..6).contains(&row) && (x..x.saturating_add(3)).contains(&column);
        let rgba = (0..8)
            .flat_map(|row| (0..12).map(move |column| (row, column)))
            .flat_map(|(row, column)| if inked(row, column) { [0, 0, 0, 255] } else { [255; 4] })
            .collect();
        Image { width: 12, height: 8, rgba }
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
            assert!((offset - expected).abs() < 1e-9, "moved {shift}: {offset}");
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
