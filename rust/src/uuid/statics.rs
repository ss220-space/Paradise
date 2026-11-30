use meowtonin::{ByondValue, ByondValueType};

use slotmap::{DefaultKey, SlotMap};
use std::cell::RefCell;

/// A BYOND object remembered by type tag and reference id, without a reference count on it.
/// The map must not keep a datum alive: only `qdel` removes an entry, so a counted reference
/// here would pin every datum that got a UID and was then dropped without `qdel`.
#[derive(Clone, Copy)]
pub struct WeakValue {
    pub value_type: ByondValueType,
    pub ref_id: u32,
}

impl WeakValue {
    pub fn of(value: &ByondValue) -> Self {
        Self {
            value_type: value.get_type(),
            ref_id: value.ref_id().unwrap_or(0),
        }
    }

    /// The object, with a reference of its own, or `None` when nothing lives under this id any more.
    /// The id may have been given to another object since: the caller compares `unique_datum_id`.
    pub fn upgrade(&self) -> Option<ByondValue> {
        let value = ByondValue::new_ref(self.value_type, self.ref_id)?;
        value.inc_ref();
        Some(value)
    }
}

thread_local! {
    pub static UUID_STORAGE: RefCell<SlotMap<DefaultKey, WeakValue>> = RefCell::new(SlotMap::with_capacity(100_000));
}
