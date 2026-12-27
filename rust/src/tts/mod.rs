//! Helpers for the text-to-speech subsystem.

mod cyrillic;
mod silero;

use std::path::Path;

use meowtonin::{byond_fn, ByondResult, ByondValue, ToByond};

/// Saves the audio of a Silero response `body` to `path` and returns a JSON object with the response's
/// `003_tts_time`, `lastSecondRequestCount` and `requestInQueue`, plus `error` when nothing was written.
/// Never fails on the BYOND side: every error, bad arguments included, comes back as the `error` key.
#[byond_fn]
fn tts_save_silero(body: ByondValue, path: ByondValue) -> ByondResult<ByondValue> {
    let meta = match (body.get_string(), path.get_string()) {
        (Ok(body), Ok(path)) => silero::save(&body, Path::new(&path)),
        _ => silero::failure("body and path must be text".to_owned()),
    };
    meta.to_string().to_byond()
}

#[byond_fn]
fn latin_to_cyrillic(text: ByondValue) -> ByondResult<ByondValue> {
    cyrillic::latin_to_cyr(&text.get_string()?).to_byond()
}
