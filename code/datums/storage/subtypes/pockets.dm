/datum/storage/pockets
	max_slots = 2
	max_specific_storage = WEIGHT_CLASS_SMALL
	max_total_storage = 50
	do_rustle = FALSE

/datum/storage/pockets/attempt_insert(obj/item/to_insert, mob/user, override = FALSE, force = STORAGE_NOT_LOCKED, messages = TRUE)
	if(!messages)
		return ..()
	. = ..(to_insert, user, override = TRUE, force = force, messages = messages)
	if(!.)
		return

	if(silent || override || !user)
		return

	if(quickdraw)
		to_chat(user, span_notice("Вы незаметно кладёте [to_insert.declent_ru(ACCUSATIVE)] в [parent.declent_ru(ACCUSATIVE)]. Нажмите ПКМ, чтобы достать."))
	else
		to_chat(user, span_notice("Вы незаметно кладёте [to_insert.declent_ru(ACCUSATIVE)] в [parent.declent_ru(ACCUSATIVE)]."))


/datum/storage/pockets/belt_shoulder_system
	max_slots = 4

///Small pockets
/datum/storage/pockets/small
	max_slots = 1
	attack_hand_interact = FALSE

///Tiny pockets
/datum/storage/pockets/tiny
	max_slots = 1
	max_specific_storage = WEIGHT_CLASS_TINY
	attack_hand_interact = FALSE
