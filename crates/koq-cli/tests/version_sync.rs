//! A versão é uma só: Cargo.toml, app/pubspec.yaml e CHANGELOG.md sobem juntos.

fn read(path: &str) -> String {
    let full = format!("{}/../../{path}", env!("CARGO_MANIFEST_DIR"));
    std::fs::read_to_string(&full).unwrap_or_else(|e| panic!("{full}: {e}"))
}

#[test]
fn pubspec_has_the_same_version() {
    let spec = read("app/pubspec.yaml");
    let line = spec
        .lines()
        .find_map(|l| l.strip_prefix("version:"))
        .unwrap();
    assert_eq!(line.trim().split('+').next().unwrap(), koq_core::VERSION);
}

#[test]
fn changelog_starts_with_this_version() {
    let log = read("CHANGELOG.md");
    let line = log.lines().find_map(|l| l.strip_prefix("## ")).unwrap();
    assert_eq!(line.split_whitespace().next().unwrap(), koq_core::VERSION);
}
