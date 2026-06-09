pub use jazz_chord::*;

#[flutter_rust_bridge::frb(sync)] // Synchronous mode for simplicity of the demo
pub fn greet(name: String) -> String {
    format!("Hello, {name}!")
}

#[flutter_rust_bridge::frb(sync)] // Synchronous mode for simplicity of the demo
pub fn greet2(name: String) -> String {
    format!("Hello there {name}")
}
#[flutter_rust_bridge::frb(non_opaque)]
// #[flutter_rust_bridge::frb(external)]
#[flutter_rust_bridge::frb(mirror(jazz_chord::Change))]
pub struct _Change {
    pub notes: Vec<Note>,
}
impl _Change {
    pub fn from_notes_string(s: String) -> _Change {}
}

#[flutter_rust_bridge::frb(sync)] // Synchronous mode for simplicity of the demo
pub fn parse_chord_string(s: String) -> String {
    let chord_result = jazz_chord::KeySlashQuality::from_string(s.clone());
    if let Some(chord) = chord_result {
        return chord.to_string();
    } else {
        if let Some(_) = Quality::from_string(s.clone()) {
            if let Some(key_slash_quality) = KeySlashQuality::from_string(format!("C{}", s)) {
                key_slash_quality.to_string()
            } else {
                "?".to_string()
            }
            // .expect(format!(
            //     "Shit \"{}\" is not a value thing in KeySlashQuality::from_string()",
            //     s
            // ))
            // .input;
        } else {
            return "?".to_string();
        }
    }
}

#[flutter_rust_bridge::frb(sync)]
pub fn notes_to_chord(s: String) -> String {
    let notes_result = Change::from_notes_string(&s.as_str());
    return notes_result.to_chord_quality().to_string();
    // if let Some(notes) = notes_result {
    //     return notes.to
    // }
}

#[flutter_rust_bridge::frb(sync)]
pub fn chord_to_keys(s: String) -> String {
    let chord = KeySlashQuality::from_string(s);
    if let Some(chord) = chord {
        return format!("{}", chord.keys().to_string());
    } else {
        return "????".to_string();
    }
}

#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    // Default utilities - feel free to customize
    flutter_rust_bridge::setup_default_user_utils();
}
