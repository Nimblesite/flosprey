//! [FLUTTER-RENDERER-FIDELITY] How far a frame is from stock Flutter's: CIEDE2000 per pixel.

use std::f64::consts::PI;
use std::path::Path;

/// An image as rows of RGBA bytes.
pub struct Image {
    pub width: u32,
    pub height: u32,
    pub rgba: Vec<u8>,
}

/// The score of a frame against its reference.
pub struct Score {
    /// The part of the pixels within the tolerance, from 0 to 1.
    pub within: f64,
    /// The largest colour difference of any pixel.
    pub worst: f64,
    /// The reference in grey with every pixel outside the tolerance in red.
    pub difference: Image,
}

/// Reads a PNG as RGBA.
///
/// # Errors
/// When the file is missing, is not a PNG, or is not 8-bit RGB or RGBA.
pub fn read(path: &Path) -> Result<Image, String> {
    let failed = |error: &dyn std::fmt::Display| format!("{}: {error}", path.display());
    let file = std::fs::File::open(path).map_err(|error| failed(&error))?;
    let mut reader = png::Decoder::new(std::io::BufReader::new(file))
        .read_info()
        .map_err(|error| failed(&error))?;
    let mut bytes = vec![0; reader.output_buffer_size()];
    let info = reader
        .next_frame(&mut bytes)
        .map_err(|error| failed(&error))?;
    bytes.truncate(info.buffer_size());
    let rgba = match (info.color_type, info.bit_depth) {
        (png::ColorType::Rgba, png::BitDepth::Eight) => bytes,
        (png::ColorType::Rgb, png::BitDepth::Eight) => bytes
            .as_chunks::<3>()
            .0
            .iter()
            .flat_map(|&[red, green, blue]| [red, green, blue, 255])
            .collect(),
        other => return Err(failed(&format!("unsupported pixel format {other:?}"))),
    };
    Ok(Image {
        width: info.width,
        height: info.height,
        rgba,
    })
}

fn linear(channel: u8) -> f64 {
    let value = f64::from(channel) / 255.0;
    if value <= 0.040_45 {
        value / 12.92
    } else {
        ((value + 0.055) / 1.055).powf(2.4)
    }
}

fn lab_curve(value: f64) -> f64 {
    if value > 216.0 / 24389.0 {
        value.cbrt()
    } else {
        (24389.0 / 27.0 * value + 16.0) / 116.0
    }
}

/// CIE L*a*b* (D65) of an sRGB pixel composited on white.
fn lab(pixel: [u8; 4]) -> [f64; 3] {
    let alpha = f64::from(pixel[3]) / 255.0;
    let [red, green, blue] = [0, 1, 2].map(|index| linear(pixel[index]) * alpha + (1.0 - alpha));
    let across =
        lab_curve((0.412_456_4 * red + 0.357_576_1 * green + 0.180_437_5 * blue) / 0.950_47);
    let light = lab_curve(0.212_672_9 * red + 0.715_152_2 * green + 0.072_175 * blue);
    let deep = lab_curve((0.019_333_9 * red + 0.119_192 * green + 0.950_304_1 * blue) / 1.088_83);
    [
        116.0 * light - 16.0,
        500.0 * (across - light),
        200.0 * (light - deep),
    ]
}

fn hue(b: f64, a: f64) -> f64 {
    let angle = b.atan2(a).to_degrees();
    if angle < 0.0 {
        angle + 360.0
    } else {
        angle
    }
}

/// The chroma and hue of a colour after CIEDE2000's rescaling of `a`.
fn rescaled(lab: [f64; 3], mean_chroma: f64) -> (f64, f64) {
    let pow7 = mean_chroma.powi(7);
    let a = lab[1] * (1.0 + 0.5 * (1.0 - (pow7 / (pow7 + 25f64.powi(7))).sqrt()));
    (a.hypot(lab[2]), hue(lab[2], a))
}

fn hue_terms(first: (f64, f64), second: (f64, f64)) -> (f64, f64) {
    if first.0 * second.0 == 0.0 {
        return (0.0, first.1 + second.1);
    }
    let gap = second.1 - first.1;
    let delta = if gap.abs() <= 180.0 {
        gap
    } else if gap > 180.0 {
        gap - 360.0
    } else {
        gap + 360.0
    };
    let sum = first.1 + second.1;
    let mean = if gap.abs() <= 180.0 {
        sum / 2.0
    } else if sum < 360.0 {
        f64::midpoint(sum, 360.0)
    } else {
        f64::midpoint(sum, -360.0)
    };
    (delta, mean)
}

fn hue_weight(mean_hue: f64) -> f64 {
    let cos = |degrees: f64| degrees.to_radians().cos();
    1.0 - 0.17 * cos(mean_hue - 30.0)
        + 0.24 * cos(2.0 * mean_hue)
        + 0.32 * cos(3.0 * mean_hue + 6.0)
        - 0.20 * cos(4.0 * mean_hue - 63.0)
}

/// The CIEDE2000 colour difference of two L*a*b* colours.
#[must_use]
pub fn ciede2000(first: [f64; 3], second: [f64; 3]) -> f64 {
    let mean_chroma = f64::midpoint(first[1].hypot(first[2]), second[1].hypot(second[2]));
    let (one, two) = (rescaled(first, mean_chroma), rescaled(second, mean_chroma));
    let (delta_hue, mean_hue) = hue_terms(one, two);
    let delta_h = 2.0 * (one.0 * two.0).sqrt() * (delta_hue.to_radians() / 2.0).sin();
    let (mean_l, mean_c) = (
        f64::midpoint(first[0], second[0]),
        f64::midpoint(one.0, two.0),
    );
    let lightness = 1.0 + 0.015 * (mean_l - 50.0).powi(2) / (20.0 + (mean_l - 50.0).powi(2)).sqrt();
    let chroma = 1.0 + 0.045 * mean_c;
    let hue = 1.0 + 0.015 * mean_c * hue_weight(mean_hue);
    let rotation = -2.0
        * (mean_c.powi(7) / (mean_c.powi(7) + 25f64.powi(7))).sqrt()
        * (PI / 3.0 * (-((mean_hue - 275.0) / 25.0).powi(2)).exp()).sin();
    let (dl, dc, dh) = (
        (second[0] - first[0]) / lightness,
        (two.0 - one.0) / chroma,
        delta_h / hue,
    );
    (dl * dl + dc * dc + dh * dh + rotation * dc * dh)
        .max(0.0)
        .sqrt()
}

fn grey(pixel: [u8; 4]) -> [u8; 4] {
    let level = (u16::from(pixel[0]) + u16::from(pixel[1]) + u16::from(pixel[2])) / 3;
    let faded = u8::try_from(160 + level * 95 / 255).unwrap_or(255);
    [faded, faded, faded, 255]
}

/// Scores `frame` against `reference`: a pixel passes within `tolerance` CIEDE2000.
///
/// # Errors
/// When the two images differ in size.
pub fn score(reference: &Image, frame: &Image, tolerance: f64) -> Result<Score, String> {
    if (reference.width, reference.height) != (frame.width, frame.height) {
        return Err(format!(
            "sizes differ: {}x{} and {}x{}",
            reference.width, reference.height, frame.width, frame.height
        ));
    }
    let (mut passed, mut worst, mut rgba) = (0u32, 0f64, Vec::with_capacity(reference.rgba.len()));
    for (&expected, &actual) in reference
        .rgba
        .as_chunks::<4>()
        .0
        .iter()
        .zip(frame.rgba.as_chunks::<4>().0)
    {
        let delta = if expected == actual {
            0.0
        } else {
            ciede2000(lab(expected), lab(actual))
        };
        worst = worst.max(delta);
        passed += u32::from(delta <= tolerance);
        rgba.extend(if delta <= tolerance {
            grey(expected)
        } else {
            [255, 0, 0, 255]
        });
    }
    let within = f64::from(passed) / f64::from((reference.width * reference.height).max(1));
    Ok(Score {
        within,
        worst,
        difference: Image {
            width: reference.width,
            height: reference.height,
            rgba,
        },
    })
}

#[cfg(test)]
mod tests {
    use super::ciede2000;

    /// Pairs from Sharma, Wu and Dalal's CIEDE2000 test data.
    #[test]
    fn matches_the_published_test_data() {
        let cases = [
            ([50.0, 2.6772, -79.7751], [50.0, 0.0, -82.7485], 2.0425),
            ([50.0, -1.3802, -84.2814], [50.0, 0.0, -82.7485], 1.0),
            ([50.0, 2.5, 0.0], [50.0, 0.0, -2.5], 4.3065),
            ([50.0, 2.5, 0.0], [73.0, 25.0, -18.0], 27.1492),
            (
                [60.2574, -34.0099, 36.2677],
                [60.4626, -34.1751, 39.4387],
                1.2644,
            ),
            ([2.0776, 0.0795, -1.135], [0.9033, -0.0636, -0.5514], 0.9082),
        ];
        for (first, second, expected) in cases {
            let delta = ciede2000(first, second);
            assert!(
                (delta - expected).abs() < 1e-4,
                "{first:?} {second:?}: {delta} is not {expected}"
            );
            assert!(
                (ciede2000(second, first) - expected).abs() < 1e-4,
                "not symmetric for {first:?} {second:?}"
            );
        }
        assert!(ciede2000([50.0, 10.0, 10.0], [50.0, 10.0, 10.0]).abs() < f64::EPSILON);
    }
}
