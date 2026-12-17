/obj/item/clothing/suit/storage
	var/pockets_count = 2 // two slots by default
	var/pockets_max_combined_w_class = 4
	w_class = WEIGHT_CLASS_NORMAL //we don't want these to be able to fit in their own pockets.

/obj/item/clothing/suit/storage/Initialize(mapload)
	. = ..()
	create_storage(max_slots = pockets_count, max_specific_storage = WEIGHT_CLASS_SMALL, max_total_storage = pockets_max_combined_w_class, storage_type = /datum/storage/pockets)

/obj/item/clothing/suit/storage/hear_talk(mob/M, list/message_pieces)
	..()
	for(var/obj/O in contents)
		O.hear_talk(M, message_pieces)

/obj/item/clothing/suit/storage/hear_message(mob/M, msg)
	..()
	for(var/obj/O in contents)
		O.hear_message(M, msg)

/obj/item/clothing/suit/storage/proc/return_inv()
	return atom_storage ? atom_storage.return_inv() : list()

/obj/item/clothing/suit/storage/serialize()
	var/list/data = ..()
	var/list/content_list = list()
	for(var/obj/item/thing in contents)
		content_list += list(thing.serialize())
	data["pockets"] = list(
		"content" = content_list,
		"slots" = atom_storage.max_slots,
		"max_w_class" = atom_storage.max_specific_storage,
		"max_c_w_class" = atom_storage.max_total_storage,
	)
	return data

/obj/item/clothing/suit/storage/deserialize(list/data)
	for(var/obj/item/thing in contents)
		qdel(thing)
	var/list/pocket_data = data["pockets"]
	if(!islist(pocket_data))
		return
	for(var/thing in pocket_data["content"])
		if(islist(thing))
			list_to_object(thing, src)
