/// A UID must not keep its datum alive. Only `qdel` takes a datum out of the UID map,
/// so a counted reference there holds every datum that is dropped without `qdel` until the reboot.
/datum/unit_test/uid_does_not_pin

/// BYOND keeps the last datum that had a var written as one extra reference until the next such write.
/// `UID()` writes `unique_datum_id`, so the write is moved to a throwaway datum before anything is counted.
/datum/unit_test/proc/uid_test_move_last_write()
	var/datum/throwaway = new
	throwaway.UID()

/datum/unit_test/uid_does_not_pin/Run()
	var/datum/thing = new
	var/refs_before = refcount(thing)
	var/uid = thing.UID()
	uid_test_move_last_write()
	TEST_ASSERT_EQUAL(refcount(thing), refs_before, "UID() changed the reference count of its datum")
	TEST_ASSERT(locateUID(uid) == thing, "A live datum did not resolve by its UID")
	TEST_ASSERT_EQUAL(refcount(thing), refs_before, "locateUID() changed the reference count of its datum")

	thing = null
	TEST_ASSERT_NULL(locateUID(uid), "A datum with a UID stayed alive after its last reference was dropped")

	var/datum/weak_target = new
	var/datum/weakref/weak = WEAKREF(weak_target)
	uid_test_move_last_write()
	TEST_ASSERT(weak.resolve() == weak_target, "A weakref did not resolve to its live datum")
	weak_target = null
	TEST_ASSERT_NULL(weak.resolve(), "A weakref kept its datum alive")

/// The reference id of a freed datum is given to the next datum of its kind. A UID of the freed one must not resolve to the new one.
/datum/unit_test/uid_survives_ref_reuse

/datum/unit_test/uid_survives_ref_reuse/Run()
	var/list/stale_uids = list()
	for(var/i in 1 to 20)
		var/datum/short_lived = new
		stale_uids += short_lived.UID()
		short_lived = null
	uid_test_move_last_write()

	var/list/later = list()
	for(var/i in 1 to 40)
		later += new /datum
	var/entries_before = RUSTLIB_CALL(get_uuid_counter_value)
	for(var/stale_uid in stale_uids)
		TEST_ASSERT_NULL(locateUID(stale_uid), "A stale UID resolved to a datum")
	TEST_ASSERT_EQUAL(RUSTLIB_CALL(get_uuid_counter_value), entries_before - length(stale_uids), "Stale UIDs stayed in the UID map after their lookup")
	for(var/datum/other as anything in later)
		TEST_ASSERT(locateUID(other.UID()) == other, "A live datum did not resolve by its UID after stale lookups")

	var/datum/deleted = new
	var/deleted_uid = deleted.UID()
	qdel(deleted)
	TEST_ASSERT_NULL(locateUID(deleted_uid), "A deleted datum still resolved by its UID")

/// A perfect copy is a new datum: it must get its own UID, or the original's UID resolves to the copy.
/datum/unit_test/uid_not_copied_by_duplicate

/datum/unit_test/uid_not_copied_by_duplicate/Run()
	var/obj/item/original = allocate(/obj/item)
	var/uid = original.UID()
	var/obj/item/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	TEST_ASSERT_NOTEQUAL(copy.UID(), uid, "A perfect copy kept its original's UID")
	TEST_ASSERT(locateUID(uid) == original, "The original's UID did not resolve to the original")
	qdel(copy)
