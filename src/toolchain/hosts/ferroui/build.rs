//! Links the Osprey-compiled Flutter frame (`OSPREY_FLUTTER_FRAME`, a static library) into the `frame` binary.

fn main() {
    println!("cargo:rerun-if-env-changed=OSPREY_FLUTTER_FRAME");
    if let Ok(library) = std::env::var("OSPREY_FLUTTER_FRAME") {
        println!("cargo:rerun-if-changed={library}");
        println!("cargo:rustc-link-arg-bin=frame={library}");
    }
}
