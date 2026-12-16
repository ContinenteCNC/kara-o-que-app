/// Versão do núcleo em Rust.
#[flutter_rust_bridge::frb(sync)]
pub fn core_version() -> String {
    koq_core::VERSION.to_owned()
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}
