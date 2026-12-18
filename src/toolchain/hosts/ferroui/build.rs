//! Links Osprey-compiled Flutter static libraries into the `frame` and `desktop` binaries.

/// FNV-1a of the library's bytes: each binary embeds it so a rebuilt archive forces a relink.
fn stamp(bytes: &[u8]) -> u64 {
    bytes.iter().fold(0xcbf2_9ce4_8422_2325, |hash, byte| {
        (hash ^ u64::from(*byte)).wrapping_mul(0x0100_0000_01b3)
    })
}

fn link_archive(bin: &str, env_var: &str, stamp_var: &str) {
    println!("cargo:rerun-if-env-changed={env_var}");
    let Ok(library) = std::env::var(env_var) else {
        println!("cargo:rustc-env={stamp_var}=none");
        return;
    };
    println!("cargo:rerun-if-changed={library}");
    println!("cargo:rustc-link-arg-bin={bin}={library}");
    let bytes = std::fs::read(&library)
        .unwrap_or_else(|error| panic!("{env_var} {library}: {error}"));
    println!("cargo:rustc-env={stamp_var}={:016x}", stamp(&bytes));
}

fn main() {
    link_archive("frame", "OSPREY_FLUTTER_FRAME", "OSPREY_FLUTTER_FRAME_STAMP");
    link_archive("desktop", "OSPREY_FLUTTER_APP", "OSPREY_FLUTTER_APP_STAMP");
}
