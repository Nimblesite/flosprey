//! [FLUTTER-RENDERER-FIDELITY] Scores a frame against stock Flutter's and writes the difference image:
//! `compare <reference.png> <frame.png> <difference.png> <tolerance> <least part within> <glyph slack>`.
//! Pixels are scored by CIEDE2000; the ink of each glyph cell in `<frame.png>.glyphs` may sit at most
//! `<glyph slack>` device pixels from the reference's.

use osprey_flutter_ferroui::glyphs::{read_cells, worst_offset};
use osprey_flutter_ferroui::save;
use osprey_flutter_ferroui::score::{read, score};
use std::path::Path;
use std::process::ExitCode;

const USAGE: &str = "usage: compare <reference.png> <frame.png> <difference.png> <tolerance> <least part within> <glyph slack>";

fn number(text: &str) -> Result<f64, String> {
    text.parse()
        .map_err(|_| format!("{text} is not a number\n{USAGE}"))
}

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
    save(
        Path::new(difference),
        image.width,
        image.height,
        &image.rgba,
    )
    .map_err(|error| format!("{error:?}"))?;
    println!(
        "{frame}: {:.3}% of pixels within dE {tolerance}, worst dE {:.2}; {} glyphs, ink at most {offset:.2} px off",
        result.within * 100.0,
        result.worst,
        cells.len()
    );
    Ok(result.within >= least && offset <= slack)
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().collect();
    match compare(&args) {
        Ok(true) => ExitCode::SUCCESS,
        Ok(false) => ExitCode::FAILURE,
        Err(error) => {
            eprintln!("{error}");
            ExitCode::from(2)
        }
    }
}
