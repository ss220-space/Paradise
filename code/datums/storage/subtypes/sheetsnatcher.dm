/// Storage datum for the sheet snatcher, which merges sheets into compressed stacks.
/datum/storage/sheetsnatcher
	/// Maximum number of sheets the owning sheet snatcher can hold.
	var/capacity = 300

/datum/storage/sheetsnatcher/New(atom/parent, max_slots, max_specific_storage, max_total_storage, rustle_sound, remove_rustle_sound)
	. = ..()
	if(istype(parent, /obj/item/storage/bag/sheetsnatcher))
		var/obj/item/storage/bag/sheetsnatcher/snatcher = parent
		capacity = snatcher.capacity

/datum/storage/sheetsnatcher/proc/get_total_sheets()
	var/total = 0
	if(!real_location)
		return total
	for(var/obj/item/stack/sheet/sheet_stack as anything in real_location)
		total += sheet_stack.amount
	return total

/datum/storage/sheetsnatcher/can_insert(obj/item/to_insert, mob/user, messages = TRUE, force = STORAGE_NOT_LOCKED)
	if(QDELETED(to_insert) || !istype(to_insert))
		return FALSE
	if(to_insert.item_flags & ABSTRACT)
		return FALSE
	if(!istype(to_insert, /obj/item/stack/sheet) || istype(to_insert, /obj/item/stack/sheet/mineral/sandstone) || istype(to_insert, /obj/item/stack/sheet/wood))
		if(messages && user)
			to_chat(user, span_warning("[DECLENT_RU_CAP(parent, NOMINATIVE)] не принимает [to_insert.declent_ru(ACCUSATIVE)]."))
		return FALSE
	if(!to_insert.can_enter_storage(parent, user))
		return FALSE
	if(user)
		var/turf/item_turf = get_turf(to_insert)
		var/turf/storage_turf = get_turf(parent)
		var/turf/user_turf = get_turf(user)
		if(item_turf && storage_turf && user_turf && (!in_range(storage_turf, user_turf) || !in_range(item_turf, user_turf) || !can_be_reached_by(user)))
			if(messages)
				user.balloon_alert(user, "слишком далеко!")
			return FALSE
	if(SEND_SIGNAL(parent, COMSIG_PRE_INSERT_INTO_STORAGE, user) & BLOCK_INSERTING_ITEM)
		return FALSE
	if(!parent.can_insert_into_storage(src, to_insert, user, messages))
		return FALSE
	if(locked > force)
		if(messages && user)
			user.balloon_alert(user, "закрыто!")
		return FALSE
	if(HAS_TRAIT(to_insert, TRAIT_NO_STORAGE_INSERT))
		if(messages && user)
			to_chat(user, span_warning("[DECLENT_RU_CAP(parent, NOMINATIVE)] не подход[PLUR_IT_YAT(parent)] для [to_insert.declent_ru(GENITIVE)]!"))
		return FALSE
	if(HAS_TRAIT(to_insert, TRAIT_NODROP))
		if(messages && user)
			user.balloon_alert(user, "не получается выпустить!")
		return FALSE
	if(get_total_sheets() >= capacity)
		if(messages && user)
			to_chat(user, span_warning("[DECLENT_RU_CAP(parent, NOMINATIVE)] полон[GEND_A_O_Y(parent)]."))
		return FALSE
	return TRUE

/// The sheet snatcher limits contents by sheet count in can_insert(), not by weight class,
/// so stored stacks must not be ejected when their weight class changes.
/datum/storage/sheetsnatcher/contents_changed_w_class(datum/source, obj/item/changed, old_w_class, new_w_class)
	SIGNAL_HANDLER

	return NONE

/datum/storage/sheetsnatcher/attempt_insert(obj/item/to_insert, mob/user, override = FALSE, force = STORAGE_NOT_LOCKED, messages = TRUE)
	if(!can_insert(to_insert, user, messages = messages, force = force))
		return FALSE
	if(SEND_SIGNAL(parent, COMSIG_ATOM_PRE_STORED_ITEM, to_insert, user, force, messages) & BLOCK_STORAGE_INSERT)
		return FALSE
	if(SEND_SIGNAL(to_insert, COMSIG_ITEM_PRE_STORAGE_INSERTION, parent, user, force, messages) & BLOCK_STORAGE_INSERT)
		return FALSE

	var/obj/item/stack/sheet/sheet_stack = to_insert
	var/amount_to_insert = min(sheet_stack.amount, capacity - get_total_sheets())
	if(amount_to_insert <= 0)
		if(messages && user)
			to_chat(user, span_warning("[DECLENT_RU_CAP(parent, NOMINATIVE)] полон[GEND_A_O_Y(parent)]."))
		return FALSE

	var/merged_with_existing = FALSE
	for(var/obj/item/stack/sheet/stored_stack as anything in real_location)
		if(stored_stack.type == sheet_stack.type)
			stored_stack.amount += amount_to_insert
			stored_stack.update_weight()
			stored_stack.update_icon()
			sheet_stack.amount -= amount_to_insert
			merged_with_existing = TRUE
			break

	if(!merged_with_existing)
		var/obj/item/stack/sheet/new_stack = new sheet_stack.type(null)
		new_stack.amount = amount_to_insert
		new_stack.update_weight()
		sheet_stack.amount -= amount_to_insert
		new_stack.forceMove(real_location)
		new_stack.update_icon()

	if(sheet_stack.amount > 0)
		sheet_stack.update_weight()
		sheet_stack.update_icon()

	SEND_SIGNAL(parent, COMSIG_ATOM_STORED_ITEM, to_insert, user, force)
	SEND_SIGNAL(src, COMSIG_STORAGE_STORED_ITEM, to_insert, user, force)

	var/delete_input = sheet_stack.amount <= 0
	refresh_views()
	SEND_SIGNAL(parent, COMSIG_ITEM_INSERTED_INTO_STORAGE)
	if(messages)
		item_insertion_feedback(user, to_insert, override)
	parent.update_appearance()
	if(delete_input)
		qdel(sheet_stack)
	return TRUE

/datum/storage/sheetsnatcher/attempt_remove(obj/item/thing, atom/remove_to_loc, silent = FALSE, visual_updates = TRUE)
	if(!istype(thing, /obj/item/stack/sheet) || thing.loc != real_location)
		return ..()

	var/obj/item/stack/sheet/sheet_stack = thing
	if(sheet_stack.amount <= sheet_stack.max_amount)
		return ..()

	var/total_amount = sheet_stack.amount
	sheet_stack.amount = sheet_stack.max_amount
	sheet_stack.update_weight()
	sheet_stack.update_icon()

	var/obj/item/stack/sheet/remainder = new sheet_stack.type(null)
	remainder.amount = total_amount - sheet_stack.max_amount
	remainder.update_weight()
	remainder.update_icon()
	remainder.forceMove(real_location)

	if(!..(sheet_stack, remove_to_loc, silent, visual_updates))
		if(QDELETED(sheet_stack))
			return FALSE
		sheet_stack.amount = total_amount
		sheet_stack.update_weight()
		sheet_stack.update_icon()
		qdel(remainder)
		return FALSE

	if(ismob(remove_to_loc))
		var/mob/destination = remove_to_loc
		destination.put_in_hands(sheet_stack)
	return TRUE

/datum/storage/sheetsnatcher/remove_all(atom/drop_loc = parent.drop_location(), update_storage = TRUE)
	var/was_deferred = defer_refresh
	defer_refresh = TRUE
	while(LAZYLEN(real_location?.contents))
		var/obj/item/thing = real_location.contents[1]
		if(!attempt_remove(thing, drop_loc, silent = TRUE, visual_updates = FALSE))
			break
		thing.pixel_x = thing.base_pixel_x + rand(-8, 8)
		thing.pixel_y = thing.base_pixel_y + rand(-8, 8)
	defer_refresh = was_deferred
	if(update_storage && !was_deferred)
		refresh_views()
		parent.update_appearance()
