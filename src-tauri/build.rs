fn main() {
    println!("cargo:rustc-check-cfg=cfg(bloodcal)");
    println!("cargo:rerun-if-env-changed=BLOODCAL_STANDALONE");
    if std::env::var("BLOODCAL_STANDALONE").as_deref() == Ok("1") {
        println!("cargo:rustc-cfg=bloodcal");
        let out = std::path::PathBuf::from(std::env::var_os("OUT_DIR").unwrap());
        let skill = include_str!("../skills/omacal/SKILL.md")
            .replace("omacal", "bloodcal-engine")
            .replace("OmaCal", "BloodCal");
        std::fs::write(out.join("bloodcal-skill.md"), skill).unwrap();
    }
    tauri_build::build()
}
