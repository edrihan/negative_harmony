// src/third_party/some_crate/hello/world/mod.rs
#[frb(external)]
impl Change {
    #[frb(sync)] // <-- This attribute will be auto merged to third-party code
    pub fn new() {}
}
