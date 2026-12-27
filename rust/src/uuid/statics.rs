use meowtonin::{ByondValue, ByondValueType};

use slotmap::{DefaultKey, SlotMap};
use std::cell::RefCell;

/// A BYOND object remembered by type tag and reference id, without a reference count on it.
/// The map must not keep a datum alive: only `qdel` removes an entry, so a counted reference
/// here would pin every datum that got a UID and was then dropped without `qdel`.
#[derive(Clone, Copy)]
pub(crate) struct WeakValue {
    value_type: ByondValueType,
    ref_id: u32,
}

impl WeakValue {
    /// `None` for a value that is no reference: null or a number.
    pub(crate) fn of(value: &ByondValue) -> Option<Self> {
        Some(Self {
            value_type: value.get_type(),
            ref_id: value.ref_id()?,
        })
    }

    /// The object, with a reference of its own, or `None` when nothing lives under this id any more.
    /// The id may have been given to another object since: the caller compares `unique_datum_id`.
    pub(crate) fn upgrade(self) -> Option<ByondValue> {
        ByondValue::new_ref(self.value_type, self.ref_id)
    }
}

thread_local! {
    pub(crate) static UUID_STORAGE: RefCell<SlotMap<DefaultKey, WeakValue>> = RefCell::new(SlotMap::with_capacity(100_000));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_a_reference_can_be_remembered() {
        assert!(WeakValue::of(&ByondValue::NULL).is_none());
        assert!(WeakValue::of(&ByondValue::new_num(5.0_f32)).is_none());
    }
}
