//! Saves the audio of a Silero TTS response to a file.
//!
//! The response body is a JSON object with the base64 audio in `results[0].audio` and the fields the DM side
//! reads for its throttle and stats (`timings.003_tts_time`, `lastSecondRequestCount`, `requestInQueue`).
//! The audio never goes back to DM: it is decoded here and written atomically, and only the small meta object
//! is returned.

use std::{
    borrow::Cow,
    fs::{self, OpenOptions},
    io::{self, Write},
    path::Path,
    sync::atomic::{AtomicU64, Ordering},
};

use base64::{prelude::BASE64_STANDARD, Engine};
use serde::{Deserialize, Deserializer};
use serde_json::{Map, Value};

pub const KEY_ERROR: &str = "error";
pub const KEY_TTS_TIME: &str = "003_tts_time";
pub const KEY_RPS: &str = "lastSecondRequestCount";
pub const KEY_QUEUE: &str = "requestInQueue";

#[derive(Deserialize)]
struct SileroResponse<'a> {
    #[serde(default, borrow)]
    results: Vec<SileroResult<'a>>,
    #[serde(default)]
    timings: Option<SileroTimings>,
    #[serde(rename = "lastSecondRequestCount", default)]
    last_second_request_count: Value,
    #[serde(rename = "requestInQueue", default)]
    request_in_queue: Value,
}

#[derive(Deserialize)]
struct SileroResult<'a> {
    #[serde(default, borrow, deserialize_with = "borrowed_opt_str")]
    audio: Option<Cow<'a, str>>,
}

#[derive(Deserialize)]
struct SileroTimings {
    #[serde(rename = "003_tts_time", default)]
    tts_time: Value,
}

/// `Option<Cow<str>>` alone always copies; the newtype lets serde borrow the base64 text from the body
/// when it has no escapes.
fn borrowed_opt_str<'de: 'a, 'a, D: Deserializer<'de>>(
    deserializer: D,
) -> Result<Option<Cow<'a, str>>, D::Error> {
    #[derive(Deserialize)]
    struct Borrowed<'a>(#[serde(borrow)] Cow<'a, str>);
    Ok(Option::<Borrowed>::deserialize(deserializer)?.map(|text| text.0))
}

/// Parses `body`, writes the decoded audio to `path` and returns the meta object.
/// On any failure the object has an `error` key and the file at `path` is left as it was.
/// The meta fields are filled whenever the body parses as a Silero response (a JSON object whose
/// `results` and `timings`, when present, have the expected types), even if the audio could not be saved.
/// Any other body gives only the `error` key.
pub fn save(body: &str, path: &Path) -> Value {
    let response: SileroResponse = match serde_json::from_str(body) {
        Ok(response) => response,
        Err(err) => return failure(format!("response is not a Silero JSON object: {err}")),
    };

    let mut meta = Map::new();
    let tts_time = response
        .timings
        .map(|timings| timings.tts_time)
        .unwrap_or(Value::Null);
    meta.insert(KEY_TTS_TIME.to_owned(), tts_time);
    meta.insert(KEY_RPS.to_owned(), response.last_second_request_count);
    meta.insert(KEY_QUEUE.to_owned(), response.request_in_queue);

    let audio = response
        .results
        .into_iter()
        .next()
        .and_then(|result| result.audio);
    let outcome = match audio {
        None => Err("response has no results[0].audio".to_owned()),
        Some(audio) => decode_and_write(&audio, path),
    };
    if let Err(err) = outcome {
        meta.insert(KEY_ERROR.to_owned(), Value::String(err));
    }
    Value::Object(meta)
}

pub fn failure(message: String) -> Value {
    let mut meta = Map::new();
    meta.insert(KEY_ERROR.to_owned(), Value::String(message));
    Value::Object(meta)
}

fn decode_and_write(audio: &str, path: &Path) -> Result<(), String> {
    // decode before touching the filesystem, so bad input leaves neither a temp file nor a changed target
    let bytes = BASE64_STANDARD
        .decode(audio)
        .map_err(|err| format!("audio is not valid base64: {err}"))?;
    if bytes.is_empty() {
        return Err("audio is empty".to_owned());
    }
    write_atomic(path, &bytes).map_err(|err| format!("cannot write the audio file: {err}"))
}

static TEMP_COUNTER: AtomicU64 = AtomicU64::new(0);

/// Writes `bytes` to a new temp file next to `path`, then renames it over `path`,
/// so a reader never sees a partial file and a failed write keeps the old one.
fn write_atomic(path: &Path, bytes: &[u8]) -> io::Result<()> {
    let file_name = path
        .file_name()
        .ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "path has no file name"))?;
    let parent = match path.parent() {
        Some(parent) if !parent.as_os_str().is_empty() => parent,
        _ => Path::new("."),
    };
    fs::create_dir_all(parent)?;

    let temp_path = parent.join(format!(
        ".{}.{}.{}.tmp",
        file_name.to_string_lossy(),
        std::process::id(),
        TEMP_COUNTER.fetch_add(1, Ordering::Relaxed)
    ));
    let result = (|| {
        // create_new: never follow or reuse a file that is already there under the temp name
        let mut file = OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(&temp_path)?;
        file.write_all(bytes)?;
        drop(file);
        fs::rename(&temp_path, path)
    })();
    if result.is_err() {
        let _ = fs::remove_file(&temp_path);
    }
    result
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

    // "OggS" + every byte value, so a text or lossy-UTF-8 write would show up
    fn audio_bytes() -> Vec<u8> {
        let mut bytes = b"OggS".to_vec();
        bytes.extend(0..=255u8);
        bytes
    }

    fn body_with_audio(audio: &str) -> String {
        format!(
            r#"{{"results":[{{"audio":"{audio}","sample_rate":24000}}],"original_sha1":"x","timings":{{"001_x":0.1,"003_tts_time":3.5}},"lastSecondRequestCount":7,"requestInQueue":2}}"#
        )
    }

    fn scratch_dir(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!(
            "rustlibs-tts-{name}-{}-{}",
            std::process::id(),
            TEMP_COUNTER.fetch_add(1, Ordering::Relaxed)
        ));
        let _ = fs::remove_dir_all(&dir);
        fs::create_dir_all(&dir).unwrap();
        dir
    }

    fn dir_entries(dir: &Path) -> Vec<String> {
        let mut names: Vec<String> = fs::read_dir(dir)
            .unwrap()
            .map(|entry| entry.unwrap().file_name().to_string_lossy().into_owned())
            .collect();
        names.sort();
        names
    }

    #[test]
    fn writes_decoded_audio_and_returns_meta() {
        let dir = scratch_dir("ok");
        let target = dir.join("voice.ogg");
        let body = body_with_audio(&BASE64_STANDARD.encode(audio_bytes()));

        let meta = save(&body, &target);

        assert_eq!(meta.get(KEY_ERROR), None, "{meta}");
        assert_eq!(fs::read(&target).unwrap(), audio_bytes());
        assert_eq!(meta[KEY_TTS_TIME], serde_json::json!(3.5));
        assert_eq!(meta[KEY_RPS], serde_json::json!(7));
        assert_eq!(meta[KEY_QUEUE], serde_json::json!(2));
        assert_eq!(dir_entries(&dir), ["voice.ogg"]);
    }

    #[test]
    fn replaces_an_existing_file_and_creates_missing_folders() {
        let dir = scratch_dir("replace");
        let target = dir.join("a/b/voice.ogg");
        fs::create_dir_all(target.parent().unwrap()).unwrap();
        fs::write(&target, b"old contents that are longer than the new audio").unwrap();
        let body = body_with_audio(&BASE64_STANDARD.encode(b"new"));
        assert_eq!(save(&body, &target).get(KEY_ERROR), None);
        assert_eq!(fs::read(&target).unwrap(), b"new");

        let fresh = dir.join("c/d/voice.ogg");
        assert_eq!(save(&body, &fresh).get(KEY_ERROR), None);
        assert_eq!(fs::read(&fresh).unwrap(), b"new");
    }

    #[test]
    fn escaped_slashes_in_audio_decode() {
        let dir = scratch_dir("escaped");
        let target = dir.join("voice.ogg");
        let encoded = BASE64_STANDARD.encode([0xffu8, 0xff, 0xff, 0xfe]);
        assert!(encoded.contains('/'));
        let body = body_with_audio(&encoded.replace('/', "\\/"));
        assert_eq!(save(&body, &target).get(KEY_ERROR), None);
        assert_eq!(fs::read(&target).unwrap(), [0xffu8, 0xff, 0xff, 0xfe]);
    }

    #[test]
    fn missing_meta_fields_are_null() {
        let dir = scratch_dir("nometa");
        let target = dir.join("voice.ogg");
        let body = r#"{"results":[{"audio":"AAEC"}]}"#;
        let meta = save(body, &target);
        assert_eq!(meta.get(KEY_ERROR), None);
        assert_eq!(meta[KEY_TTS_TIME], Value::Null);
        assert_eq!(meta[KEY_RPS], Value::Null);
        assert_eq!(meta[KEY_QUEUE], Value::Null);
        assert_eq!(fs::read(&target).unwrap(), [0u8, 1, 2]);
    }

    fn assert_fails_and_keeps_old_file(body: &str, expected_error: &str) -> Value {
        let dir = scratch_dir("fail");
        let target = dir.join("voice.ogg");
        fs::write(&target, b"old").unwrap();

        let meta = save(body, &target);

        let error = meta[KEY_ERROR].as_str().expect("an error key");
        assert!(error.contains(expected_error), "{error}");
        assert_eq!(fs::read(&target).unwrap(), b"old");
        assert_eq!(dir_entries(&dir), ["voice.ogg"], "a temp file was left");
        meta
    }

    #[test]
    fn bad_base64_keeps_old_file() {
        let meta =
            assert_fails_and_keeps_old_file(&body_with_audio("not base64!"), "not valid base64");
        // the throttle and stats still see the response, as they did when DM decoded it
        assert_eq!(meta[KEY_TTS_TIME], serde_json::json!(3.5));
        assert_eq!(meta[KEY_RPS], serde_json::json!(7));
    }

    #[test]
    fn empty_audio_keeps_old_file() {
        assert_fails_and_keeps_old_file(&body_with_audio(""), "audio is empty");
    }

    #[test]
    fn body_without_audio_keeps_old_file() {
        assert_fails_and_keeps_old_file(r#"{"results":[]}"#, "no results[0].audio");
        assert_fails_and_keeps_old_file(r#"{"results":[{}]}"#, "no results[0].audio");
        assert_fails_and_keeps_old_file(r#"{"results":[{"audio":null}]}"#, "no results[0].audio");
        assert_fails_and_keeps_old_file(r#"{"timings":{}}"#, "no results[0].audio");
    }

    #[test]
    fn body_that_is_not_json_keeps_old_file() {
        let meta = assert_fails_and_keeps_old_file("<html>502</html>", "not a Silero JSON");
        assert_eq!(meta.as_object().unwrap().len(), 1);
        assert_fails_and_keeps_old_file("", "not a Silero JSON");
        assert_fails_and_keeps_old_file("[1,2]", "not a Silero JSON");
        assert_fails_and_keeps_old_file(r#"{"results":"x"}"#, "not a Silero JSON");
    }

    #[test]
    fn write_error_keeps_target_and_leaves_no_temp_file() {
        let dir = scratch_dir("writeerr");
        let target = dir.join("voice.ogg");
        fs::create_dir(&target).unwrap();
        fs::write(target.join("inside"), b"x").unwrap();

        let meta = save(&body_with_audio("AAEC"), &target);

        let error = meta[KEY_ERROR].as_str().expect("an error key");
        assert!(error.contains("cannot write"), "{error}");
        assert!(target.is_dir());
        assert_eq!(dir_entries(&dir), ["voice.ogg"], "a temp file was left");
    }
}
