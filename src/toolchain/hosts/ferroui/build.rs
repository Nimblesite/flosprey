//! Links the Osprey-compiled Flutter frame (`OSPREY_FLUTTER_FRAME`, a static library) into the `frame` binary.

/// FNV-1a of the library's bytes: the binary names it, so a rebuilt frame relinks.
fn stamp(bytes: &[u8]) -> u64 {
    bytes.iter().fold(0xcbf2_9ce4_8422_2325, |hash, byte| {
        (hash ^ u64::from(*byte)).wrapping_mul(0x0100_0000_01b3)
    })
}

fn main() {
    println!("cargo:rerun-if-env-changed=OSPREY_FLUTTER_FRAME");
    let Ok(library) = std::env::var("OSPREY_FLUTTER_FRAME") else {
        println!("cargo:rustc-env=OSPREY_FLUTTER_FRAME_STAMP=none");
        return;
    };
    println!("cargo:rerun-if-changed={library}");
    println!("cargo:rustc-link-arg-bin=frame={library}");
    let bytes = std::fs::read(&library)
        .unwrap_or_else(|error| panic!("OSPREY_FLUTTER_FRAME {library}: {error}"));
    println!(
        "cargo:rustc-env=OSPREY_FLUTTER_FRAME_STAMP={:016x}",
        stamp(&bytes)
    );
}
