#[frb(external)]
impl Change {
    #[frb(sync)] // <-- This attribute will be auto merged to third-party code
    pub fn new() {}
}

#[frb(opaque)]
struct Utility;
