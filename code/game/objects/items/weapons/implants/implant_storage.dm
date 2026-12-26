/obj/item/implant/storage
	name = "storage bio-chip"
	desc = "Stores up to two big items in a bluespace pocket."
	icon_state = "storage_old"
	implant_state = "implant-syndicate"
	origin_tech = "materials=2;magnets=4;bluespace=5;syndicate=4"
	item_color = "r"
	implant_data = /datum/implant_fluff/storage
	var/obj/item/storage/hidden/implant/storage
	allow_multiple = TRUE

/obj/item/implant/storage/Initialize(mapload)
	. = ..()
	storage = new /obj/item/storage/hidden/implant(src)

/obj/item/implant/storage/emp_act(severity)
	..()
	storage.emp_act(severity)

/obj/item/implant/storage/activate(cause)
	if(!LAZYLEN(storage.atom_storage?.is_using))
		storage.MouseDrop(imp_in)
	else
		storage.atom_storage.close_all()
	return ..()

/obj/item/implant/storage/removed(mob/living/source)
	. = ..()
	if(!.)
		return .

	for(var/mob/check in range(1))
		if(check.active_storage == storage.atom_storage)
			storage.atom_storage.hide_contents(check)

	for(var/obj/item/item in storage.contents.Copy())
		storage.atom_storage?.attempt_remove(item, drop_location(), silent = TRUE)

/obj/item/implant/storage/implant(mob/living/source, mob/user, force = FALSE)
	// We need to check for the same implant inside before we call parent which will implant it
	var/obj/item/implant/storage/imp_e = locate(src.type) in source
	. = ..()
	if(!.)
		return FALSE

	if(!imp_e)
		return TRUE

	imp_e.storage.storage_slots += storage.storage_slots
	imp_e.storage.max_combined_w_class += storage.max_combined_w_class
	imp_e.storage.sync_storage_settings()
	imp_e.storage.contents += storage.contents

	for(var/mob/check in range(1))
		if(check.active_storage == storage.atom_storage)
			storage.atom_storage.hide_contents(check)
	storage.atom_storage?.show_contents(source)

	qdel(src)
	return TRUE

/obj/item/implant/storage/proc/get_contents() //Used for swiftly returning a list of the implant's contents i.e. for checking a theft objective's completion.
	if(storage?.contents)
		return storage.contents

/obj/item/implanter/storage
	name = "bio-chip implanter (storage)"
	imp = /obj/item/implant/storage

/obj/item/implantcase/storage
	name = "bio-chip case - 'Storage'"
	desc = "A glass case containing a storage bio-chip."
	imp = /obj/item/implant/storage

/obj/item/storage/hidden/implant
	name = "bluespace pocket"
	storage_slots = 2
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = WEIGHT_CLASS_GIGANTIC
	w_class = WEIGHT_CLASS_BULKY
	cant_hold = list(/obj/item/disk/nuclear)
	w_class_override = list(/obj/item/storage/belt)
	silent = TRUE

