//! [FLUTTER-RENDERER-FIDELITY] Scores a frame against stock Flutter's and writes the difference image:
//! `compare <reference.png> <frame.png> <difference.png> <tolerance> <least part within> <glyph slack>`.
//! Pixels are scored by CIEDE2000; the ink of each glyph cell in `<frame.png>.glyphs` may sit at most
//! `<glyph slack>` device pixels from the reference's.
#![expect(clippy::float_arithmetic, reason = "the report states the part within as a percentage")]

use osprey_flutter_ferroui::glyphs::{read_cells, worst_offset};
use osprey_flutter_ferroui::save;
use osprey_flutter_ferroui::score::{read, score};
use std::io::{self, Write};
use std::path::Path;
use std::process::ExitCode;

/// How to call this program.
const USAGE: &str = "usage: compare <reference.png> <frame.png> <difference.png> <tolerance> <least part within> <glyph slack>";

/// Parses a command-line number.
fn number(text: &str) -> Result<f64, String> {
    text.parse().map_err(|error| format!("{text} is not a number ({error})\n{USAGE}"))
}

/// Scores the frame, writes the difference image and reports; `true` when the frame passes.
fn compare(args: &[String]) -> Result<bool, String> {
    let [_, reference, frame, difference, tolerance, least, slack] = args else {
        return Err(USAGE.to_owned());
    };
    let (tolerance, least, slack) = (number(tolerance)?, number(least)?, number(slack)?);
    let (expected, actual) = (read(Path::new(reference))?, read(Path::new(frame))?);
    let result = score(&expected, &actual, tolerance)?;
    let cells = read_cells(Path::new(&format!("{frame}.glyphs")))?;
    let offset = worst_offset(&expected, &actual, &cells);
    let image = &result.difference;
    save(Path::new(difference), image.width, image.height, &image.rgba).map_err(|error| format!("{error:?}"))?;
    let (percent, worst, glyphs) = (result.within * 100.0, result.worst, cells.len());
    writeln!(
        io::stdout().lock(),
        "{frame}: {percent:.3}% of pixels within dE {tolerance}, worst dE {worst:.2}; {glyphs} glyphs, ink at most {offset:.2} px off"
    )
    .map_err(|error| error.to_string())?;
    Ok(result.within >= least && offset <= slack)
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().collect();
    match compare(&args) {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(error) => writeln!(io::stderr().lock(), "{error}").map_or(ExitCode::FAILURE, |()| ExitCode::from(2)),
    }
}
