/// Hook for subtypes that need custom insertion rules.
/atom/proc/can_insert_into_storage(datum/storage/storage, obj/item/to_insert, mob/user, messages = TRUE)
	return TRUE

/// A quick and easy way to create a storage datum for an atom
/atom/proc/create_storage(max_slots, max_specific_storage, max_total_storage, list/canhold, list/canthold, storage_type = /datum/storage, rustle_sound, remove_rustle_sound, list/exception_hold)
	RETURN_TYPE(/datum/storage)

	if(atom_storage)
		QDEL_NULL(atom_storage)

	atom_storage = new storage_type(src, max_slots, max_specific_storage, max_total_storage, rustle_sound, remove_rustle_sound)

	if(canhold || canthold || exception_hold)
		atom_storage.set_holdable(canhold, canthold, exception_hold)

	return atom_storage

/**
 * A quick and easy way to /clone/ a storage datum for an atom (does not copy over contents, only the datum details)
 *
 * Imperfect, does not copy over ALL variables, only important ones (max storage size, etc)
 */
/atom/proc/clone_storage(datum/storage/cloning)
	RETURN_TYPE(/datum/storage)

	if(atom_storage)
		QDEL_NULL(atom_storage)

	atom_storage = new cloning.type(src, cloning.max_slots, cloning.max_specific_storage, cloning.max_total_storage)

	if(cloning.can_hold || cloning.cant_hold)
		if(!atom_storage.can_hold && !atom_storage.cant_hold) //In the event that the can/can't hold lists are already in place (such as from storage objects added on initialize).
			atom_storage.set_holdable(cloning.can_hold, cloning.cant_hold)

	return atom_storage
