//! [FLUTTER-RENDERER-FIDELITY] Scores a frame against stock Flutter's and writes the difference image:
//! `compare <reference.png> <frame.png> <difference.png> <tolerance> <least part within>`.

use osprey_flutter_ferroui::save;
use osprey_flutter_ferroui::score::{read, score};
use std::path::Path;
use std::process::ExitCode;

fn compare(args: &[String]) -> Result<bool, String> {
    let [_, reference, frame, difference, tolerance, least] = args else {
        return Err("usage: compare <reference.png> <frame.png> <difference.png> <tolerance> <least part within>".to_owned());
    };
    let tolerance: f64 = tolerance
        .parse()
        .map_err(|_| format!("{tolerance} is not a tolerance"))?;
    let least: f64 = least
        .parse()
        .map_err(|_| format!("{least} is not a part"))?;
    let result = score(
        &read(Path::new(reference))?,
        &read(Path::new(frame))?,
        tolerance,
    )?;
    let image = &result.difference;
    save(
        Path::new(difference),
        image.width,
        image.height,
        &image.rgba,
    )
    .map_err(|error| format!("{error:?}"))?;
    println!(
        "{frame}: {:.3}% of pixels within dE {tolerance}, worst dE {:.2}",
        result.within * 100.0,
        result.worst
    );
    Ok(result.within >= least)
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
