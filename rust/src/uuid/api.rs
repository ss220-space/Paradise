use crate::uuid::statics::{WeakValue, UUID_STORAGE};
use base64::prelude::*;
use meowtonin::{byond_fn, ByondError, ByondResult, ByondValue, ToByond};
use uuid::Uuid;

use slotmap::{DefaultKey, Key, KeyData};

/// The text of a UID: the map's key in base64.
fn encode_uid(key: DefaultKey) -> String {
    BASE64_URL_SAFE_NO_PAD.encode(key.data().as_ffi().to_le_bytes())
}

/// The map's key for a UID. An error when the text can't be one.
fn decode_uid(uid: &str) -> ByondResult<DefaultKey> {
    let bytes = BASE64_URL_SAFE_NO_PAD
        .decode(uid)
        .map_err(ByondError::boxed)?;
    let bytes = bytes
        .try_into()
        .map_err(|_| ByondError::Boxed("UUID not fit.".into()))?;
    Ok(KeyData::from_ffi(u64::from_le_bytes(bytes)).into())
}

/// Puts `object` into the map and returns its new UID.
#[byond_fn]
fn get_uuid(object: &ByondValue) -> ByondResult<String> {
    let weak = WeakValue::of(object).ok_or(ByondError::NotReferenceable)?;
    Ok(encode_uid(
        UUID_STORAGE.with_borrow_mut(|storage| storage.insert(weak)),
    ))
}

/// The object with this UID, or null when it is gone.
#[byond_fn]
fn get_by_uuid(uid: &str) -> ByondResult<Option<ByondValue>> {
    let key = decode_uid(uid)?;
    let Some(weak) = UUID_STORAGE.with_borrow(|storage| storage.get(key).copied()) else {
        return Ok(None);
    };

    let object = weak.upgrade();
    if object.is_none() {
        // Garbage-collected without qdel: forget the entry.
        UUID_STORAGE.with_borrow_mut(|storage| storage.remove(key));
    }
    Ok(object)
}

/// Takes a UID out of the map.
#[byond_fn]
fn untick_by_uuid(uid: &str) -> ByondResult<()> {
    let key = decode_uid(uid)?;
    UUID_STORAGE.with_borrow_mut(|storage| storage.remove(key));
    Ok(())
}

#[byond_fn]
fn get_uuid_counter_value() -> ByondResult<ByondValue> {
    UUID_STORAGE.with_borrow(|storage| storage.len()).to_byond()
}

#[byond_fn]
fn clear_uuid_storage() {
    UUID_STORAGE.with_borrow_mut(|storage| storage.clear());
}

#[byond_fn]
fn uuid_v4() -> ByondResult<ByondValue> {
    Uuid::new_v4().to_string().to_byond()
}

#[byond_fn]
fn uuid_v7() -> ByondResult<ByondValue> {
    Uuid::now_v7().to_string().to_byond()
}

#[cfg(test)]
mod tests {
    use super::*;
    use slotmap::SlotMap;

    #[test]
    fn uid_text_leads_back_to_its_key() {
        let mut map = SlotMap::new();
        let first = map.insert(());
        map.remove(first);
        // The slot is used again, so the two keys differ only in their version.
        let second = map.insert(());
        assert_ne!(encode_uid(first), encode_uid(second));
        assert_eq!(decode_uid(&encode_uid(first)).unwrap(), first);
        assert_eq!(decode_uid(&encode_uid(second)).unwrap(), second);
    }

    #[test]
    fn text_that_is_no_uid_is_an_error() {
        for text in ["", "AAAA", "[0x2100001]", "AAAAAAAAAAAAAAAA"] {
            assert!(decode_uid(text).is_err(), "{text}");
        }
    }
}
