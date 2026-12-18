//! Links Osprey-compiled Flutter static libraries into the `frame`, `desktop` and `ios` binaries.

/// FNV-1a of the library's bytes: each binary embeds it so a rebuilt archive forces a relink.
fn stamp(bytes: &[u8]) -> u64 {
    bytes.iter().fold(0xcbf2_9ce4_8422_2325, |hash, byte| {
        (hash ^ u64::from(*byte)).wrapping_mul(0x0100_0000_01b3)
    })
}

/// Links the archive named by `env_var` into each of `bins` and exports its stamp as `stamp_var`.
fn link_archive(bins: &[&str], env_var: &str, stamp_var: &str) -> Result<(), String> {
    println!("cargo:rerun-if-env-changed={env_var}");
    let Ok(library) = std::env::var(env_var) else {
        println!("cargo:rustc-env={stamp_var}=none");
        return Ok(());
    };
    println!("cargo:rerun-if-changed={library}");
    for bin in bins {
        println!("cargo:rustc-link-arg-bin={bin}={library}");
    }
    let bytes = std::fs::read(&library).map_err(|error| format!("{env_var} {library}: {error}"))?;
    println!("cargo:rustc-env={stamp_var}={:016x}", stamp(&bytes));
    Ok(())
}

fn main() -> Result<(), String> {
    link_archive(&["frame"], "OSPREY_FLUTTER_FRAME", "OSPREY_FLUTTER_FRAME_STAMP")?;
    link_archive(&["desktop", "ios"], "OSPREY_FLUTTER_APP", "OSPREY_FLUTTER_APP_STAMP")
}
