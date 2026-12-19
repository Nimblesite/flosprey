//! [FLUTTER-RENDERER-FIDELITY] How far a frame is from stock Flutter's: CIEDE2000 per pixel.
#![expect(
    clippy::float_arithmetic,
    reason = "CIEDE2000 and the sRGB to L*a*b* conversion are defined in real numbers"
)]

use std::f64::consts::PI;
use std::path::Path;

/// An image as rows of RGBA bytes.
#[derive(Debug)]
pub struct Image {
    /// Width in pixels.
    pub width: u32,
    /// Height in pixels.
    pub height: u32,
    /// Four bytes a pixel, row by row.
    pub rgba: Vec<u8>,
}

/// The score of a frame against its reference.
#[derive(Debug)]
pub struct Score {
    /// The part of the pixels within the tolerance, from 0 to 1.
    pub within: f64,
    /// The largest colour difference of any pixel.
    pub worst: f64,
    /// The reference in grey with every pixel outside the tolerance in red.
    pub difference: Image,
}

/// Decodes the PNG at `path` into its header and raw pixel bytes.
fn decode(path: &Path) -> Result<(png::OutputInfo, Vec<u8>), String> {
    let failed = |error: &dyn std::fmt::Display| format!("{}: {error}", path.display());
    let file = std::fs::File::open(path).map_err(|error| failed(&error))?;
    let mut reader = png::Decoder::new(std::io::BufReader::new(file))
        .read_info()
        .map_err(|error| failed(&error))?;
    let size = reader.output_buffer_size().ok_or_else(|| failed(&"image too large"))?;
    let mut bytes = vec![0; size];
    let info = reader.next_frame(&mut bytes).map_err(|error| failed(&error))?;
    bytes.truncate(info.buffer_size());
    Ok((info, bytes))
}

/// Reads a PNG as RGBA.
///
/// # Errors
/// When the file is missing, is not a PNG, or is not 8-bit RGB or RGBA.
pub fn read(path: &Path) -> Result<Image, String> {
    let (info, bytes) = decode(path)?;
    let rgba = match (info.color_type, info.bit_depth) {
        (png::ColorType::Rgba, png::BitDepth::Eight) => bytes,
        (png::ColorType::Rgb, png::BitDepth::Eight) => bytes
            .as_chunks::<3>()
            .0
            .iter()
            .flat_map(|&[red, green, blue]| [red, green, blue, 255])
            .collect(),
        other => return Err(format!("{}: unsupported pixel format {other:?}", path.display())),
    };
    Ok(Image { width: info.width, height: info.height, rgba })
}

/// The linear light of an sRGB channel, from 0 to 1.
fn linear(channel: u8) -> f64 {
    let value = f64::from(channel) / 255.0;
    if value <= 0.040_45 {
        value / 12.92
    } else {
        ((value + 0.055) / 1.055).powf(2.4)
    }
}

/// CIE L*a*b*'s companding curve of a relative tristimulus value.
fn lab_curve(value: f64) -> f64 {
    if value > 216.0 / 24389.0 {
        value.cbrt()
    } else {
        (24389.0 / 27.0_f64).mul_add(value, 16.0) / 116.0
    }
}

/// The dot product of a row of the sRGB to XYZ matrix with a linear colour.
fn dot([first, second, third]: [f64; 3], [red, green, blue]: [f64; 3]) -> f64 {
    first.mul_add(red, second.mul_add(green, third * blue))
}

/// CIE L*a*b* (D65) of an sRGB pixel composited on white.
fn lab([red, green, blue, opacity]: [u8; 4]) -> [f64; 3] {
    let alpha = f64::from(opacity) / 255.0;
    let rgb = [red, green, blue].map(|channel| linear(channel).mul_add(alpha, 1.0 - alpha));
    let across = lab_curve(dot([0.412_456_4, 0.357_576_1, 0.180_437_5], rgb) / 0.950_47);
    let light = lab_curve(dot([0.212_672_9, 0.715_152_2, 0.072_175], rgb));
    let deep = lab_curve(dot([0.019_333_9, 0.119_192, 0.950_304_1], rgb) / 1.088_83);
    [116.0_f64.mul_add(light, -16.0), 500.0 * (across - light), 200.0 * (light - deep)]
}

/// The hue angle of `a`, `b` in degrees, from 0 to 360.
fn hue(b: f64, a: f64) -> f64 {
    let angle = b.atan2(a).to_degrees();
    if angle < 0.0 { angle + 360.0 } else { angle }
}

/// How far chroma `chroma` is from neutral on CIEDE2000's seventh-power scale, from 0 to 1.
fn chroma_weight(chroma: f64) -> f64 {
    let pow7 = chroma.powi(7);
    (pow7 / (pow7 + 25_f64.powi(7))).sqrt()
}

/// The chroma and hue of a colour after CIEDE2000's rescaling of `a`.
fn rescaled(lab: [f64; 3], mean_chroma: f64) -> (f64, f64) {
    let a = lab[1] * 0.5_f64.mul_add(1.0 - chroma_weight(mean_chroma), 1.0);
    (a.hypot(lab[2]), hue(lab[2], a))
}

/// The hue difference and mean hue of two (chroma, hue) pairs, in degrees.
fn hue_terms(first: (f64, f64), second: (f64, f64)) -> (f64, f64) {
    if first.0 * second.0 == 0.0 {
        return (0.0, first.1 + second.1);
    }
    let gap = second.1 - first.1;
    let delta = match gap {
        _ if gap.abs() <= 180.0 => gap,
        _ if gap > 180.0 => gap - 360.0,
        _ => gap + 360.0,
    };
    let sum = first.1 + second.1;
    let mean = match sum {
        _ if gap.abs() <= 180.0 => sum / 2.0,
        _ if sum < 360.0 => f64::midpoint(sum, 360.0),
        _ => f64::midpoint(sum, -360.0),
    };
    (delta, mean)
}

/// CIEDE2000's hue weighting `T` at `mean_hue` degrees.
fn hue_weight(mean_hue: f64) -> f64 {
    let cos = |degrees: f64| degrees.to_radians().cos();
    let first = 0.17_f64.mul_add(-cos(mean_hue - 30.0), 1.0);
    let second = 0.24_f64.mul_add(cos(2.0 * mean_hue), first);
    let third = 0.32_f64.mul_add(cos(3.0_f64.mul_add(mean_hue, 6.0)), second);
    0.20_f64.mul_add(-cos(4.0_f64.mul_add(mean_hue, -63.0)), third)
}

/// CIEDE2000's rotation term `R_T` for the mean chroma and hue.
fn rotation(mean_chroma: f64, mean_hue: f64) -> f64 {
    let bump = (-((mean_hue - 275.0) / 25.0).powi(2)).exp();
    -2.0 * chroma_weight(mean_chroma) * (PI / 3.0 * bump).sin()
}

/// The CIEDE2000 colour difference of two L*a*b* colours.
#[must_use]
pub fn ciede2000(first: [f64; 3], second: [f64; 3]) -> f64 {
    let mean_chroma = f64::midpoint(first[1].hypot(first[2]), second[1].hypot(second[2]));
    let (one, two) = (rescaled(first, mean_chroma), rescaled(second, mean_chroma));
    let (delta_hue, mean_hue) = hue_terms(one, two);
    let delta_h = 2.0 * (one.0 * two.0).sqrt() * (delta_hue.to_radians() / 2.0).sin();
    let (mean_l, mean_c) = (f64::midpoint(first[0], second[0]), f64::midpoint(one.0, two.0));
    let square = (mean_l - 50.0).powi(2);
    let lightness = 0.015_f64.mul_add(square / (20.0 + square).sqrt(), 1.0);
    let chroma = 0.045_f64.mul_add(mean_c, 1.0);
    let hue = (0.015 * mean_c).mul_add(hue_weight(mean_hue), 1.0);
    let dl = (second[0] - first[0]) / lightness;
    let (dc, dh) = ((two.0 - one.0) / chroma, delta_h / hue);
    let turn = rotation(mean_c, mean_hue) * dc;
    dl.mul_add(dl, dc.mul_add(dc, dh.mul_add(dh, turn * dh))).max(0.0).sqrt()
}

/// A passing pixel of the difference image: the reference's pixel faded to a light grey.
fn grey(pixel: [u8; 4]) -> [u8; 4] {
    let [red, green, blue, _] = pixel.map(u32::from);
    let level = red.saturating_add(green).saturating_add(blue).checked_div(3).unwrap_or(0);
    let faded = level.saturating_mul(95).checked_div(255).unwrap_or(0).saturating_add(160);
    let shade = u8::try_from(faded).unwrap_or(u8::MAX);
    [shade, shade, shade, 255]
}

/// Compares the pixels of two images of one size: how many pass, the worst difference and the difference image.
fn compare(reference: &Image, frame: &Image, tolerance: f64) -> (u32, f64, Vec<u8>) {
    let (mut passed, mut worst, mut rgba) = (0_u32, 0_f64, Vec::with_capacity(reference.rgba.len()));
    let pairs = reference.rgba.as_chunks::<4>().0.iter().zip(frame.rgba.as_chunks::<4>().0);
    for (&expected, &actual) in pairs {
        let delta = if expected == actual { 0.0 } else { ciede2000(lab(expected), lab(actual)) };
        worst = worst.max(delta);
        passed = passed.saturating_add(u32::from(delta <= tolerance));
        rgba.extend(if delta <= tolerance { grey(expected) } else { [255, 0, 0, 255] });
    }
    (passed, worst, rgba)
}

/// Scores `frame` against `reference`: a pixel passes within `tolerance` CIEDE2000.
///
/// # Errors
/// When the two images differ in size.
pub fn score(reference: &Image, frame: &Image, tolerance: f64) -> Result<Score, String> {
    let (width, height) = (reference.width, reference.height);
    if (width, height) != (frame.width, frame.height) {
        return Err(format!("sizes differ: {width}x{height} and {}x{}", frame.width, frame.height));
    }
    let (passed, worst, rgba) = compare(reference, frame, tolerance);
    let within = f64::from(passed) / f64::from(width.saturating_mul(height).max(1));
    Ok(Score { within, worst, difference: Image { width, height, rgba } })
}

#[cfg(test)]
mod tests {
    use super::ciede2000;

    /// Pairs from Sharma, Wu and Dalal's CIEDE2000 test data, with their published differences.
    const CASES: [([f64; 3], [f64; 3], f64); 6] = [
        ([50.0, 2.6772, -79.7751], [50.0, 0.0, -82.7485], 2.0425),
        ([50.0, -1.3802, -84.2814], [50.0, 0.0, -82.7485], 1.0),
        ([50.0, 2.5, 0.0], [50.0, 0.0, -2.5], 4.3065),
        ([50.0, 2.5, 0.0], [73.0, 25.0, -18.0], 27.1492),
        ([60.2574, -34.0099, 36.2677], [60.4626, -34.1751, 39.4387], 1.2644),
        ([2.0776, 0.0795, -1.135], [0.9033, -0.0636, -0.5514], 0.9082),
    ];

    #[test]
    fn matches_the_published_test_data() {
        for (first, second, expected) in CASES {
            let delta = ciede2000(first, second);
            assert!((delta - expected).abs() < 1e-4, "{first:?} {second:?}: {delta} is not {expected}");
            let back = ciede2000(second, first);
            assert!((back - expected).abs() < 1e-4, "not symmetric for {first:?} {second:?}");
        }
        let same = ciede2000([50.0, 10.0, 10.0], [50.0, 10.0, 10.0]);
        assert!(same.abs() < f64::EPSILON, "a colour differs from itself by {same}");
    }
}
