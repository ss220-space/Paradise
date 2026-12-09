/// Checks that a human's worn items come back in the same slots after serialize(), JSON and deserialize() into another human.
/datum/unit_test/room_test/human_serialize_equipment

/datum/unit_test/room_test/human_serialize_equipment/Run()
	var/list/slots = list(ITEM_SLOT_CLOTH_INNER, ITEM_SLOT_CLOTH_OUTER, ITEM_SLOT_FEET, ITEM_SLOT_POCKET_LEFT, ITEM_SLOT_LEGCUFFED)
	var/list/item_types = list(/obj/item/clothing/under/color/grey, /obj/item/clothing/suit/apron, /obj/item/clothing/shoes/color/black, /obj/item/pen, /obj/item/restraints/legcuffs)
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	for(var/i in 1 to length(slots))
		var/item_type = item_types[i]
		source.equip_to_slot_or_del(new item_type, slots[i])
	for(var/i in 1 to length(slots))
		var/obj/item/worn = source.get_item_by_slot(slots[i])
		TEST_ASSERT_EQUAL(worn?.type, item_types[i], "The source human does not wear [item_types[i]] in slot [slots[i]]")

	// The admin JSON verb hands deserialize() decoded data
	var/list/data = json_decode(json_encode(source.serialize()))
	// An admin editing the JSON finds the slot flag in plain digits, the largest ones included
	var/list/equip = data["equip"]
	TEST_ASSERT(islist(equip["1048576"]), "serialize() did not save the legcuffs under the key \"1048576\"")
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	target.deserialize(data)
	for(var/i in 1 to length(slots))
		var/obj/item/worn = target.get_item_by_slot(slots[i])
		TEST_ASSERT_EQUAL(worn?.type, item_types[i], "deserialize() put [worn?.type || "nothing"] in slot [slots[i]], expected [item_types[i]]")

/// Checks that deserialize() skips equipment data it cannot use without a runtime: no list, keys that are not slot flags, entries that are not items, and the old 23-entry list.
/datum/unit_test/room_test/human_deserialize_bad_equipment

/datum/unit_test/room_test/human_deserialize_bad_equipment/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/turf/target_turf = get_turf(target)
	var/list/pen_data = list("type" = "[/obj/item/pen]")
	var/list/old_format = list()
	old_format.len = SLOT_HUD_AMOUNT
	old_format[ITEM_SLOT_POCKET_LEFT] = pen_data
	var/list/bad_equipment = list(
		null,
		"not a list",
		list("3" = pen_data, "pocket" = pen_data, "-4" = pen_data),
		list("[ITEM_SLOT_HEAD]" = list("type" = "[/mob/living/carbon/human]")),
		list("[ITEM_SLOT_HEAD]" = list("name" = "no type")),
		list("[ITEM_SLOT_HEAD]" = list("type" = "/obj/item/no_such_item")),
		list("[ITEM_SLOT_HEAD]" = "not a list"),
		old_format,
	)

	var/list/turf_before = target_turf.contents.Copy()
	var/runtimes_before = GLOB.total_runtimes
	var/list/equipped = list()
	for(var/equip in bad_equipment)
		var/list/data = source.serialize()
		data["equip"] = equip
		target.deserialize(data)
		equipped += target.get_equipped_items(INCLUDE_POCKETS | INCLUDE_HELD)
	var/runtimes = GLOB.total_runtimes - runtimes_before
	var/list/created = target_turf.contents - turf_before
	var/list/equipped_types = list()
	for(var/obj/item/item as anything in equipped)
		equipped_types += item.type
	var/list/created_types = list()
	for(var/atom/movable/thing as anything in created)
		created_types += thing.type
	QDEL_LIST(created)

	TEST_ASSERT_EQUAL(runtimes, 0, "deserialize() runtimed [runtimes] times on equipment data it cannot use")
	TEST_ASSERT_EQUAL(length(equipped_types), 0, "deserialize() equipped [jointext(equipped_types, ", ")] from equipment data it cannot use")
	TEST_ASSERT_EQUAL(length(created_types), 0, "deserialize() made [jointext(created_types, ", ")] from equipment data it cannot use")

/// Checks that an item deserialize() cannot equip stays on the mob's turf, or is deleted when the mob has no turf.
/datum/unit_test/room_test/human_deserialize_unequippable_item

/datum/unit_test/room_test/human_deserialize_unequippable_item/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/turf/target_turf = get_turf(target)
	// A pocket needs a jumpsuit, and the saved data has none
	var/list/data = source.serialize()
	data["equip"] = list("[ITEM_SLOT_POCKET_LEFT]" = list("type" = "[/obj/item/pen]"))

	var/list/turf_before = target_turf.contents.Copy()
	target.deserialize(data)
	var/list/created = target_turf.contents - turf_before
	var/list/created_types = list()
	for(var/atom/movable/thing as anything in created)
		created_types += thing.type
	var/pocketed = !isnull(target.get_item_by_slot(ITEM_SLOT_POCKET_LEFT))
	QDEL_LIST(created)

	var/list/nullspace_pens_before = nullspace_pens()
	target.moveToNullspace()
	target.deserialize(data)
	var/list/nullspace_pens_left = nullspace_pens() - nullspace_pens_before
	var/nullspace_left = length(nullspace_pens_left)
	QDEL_LIST(nullspace_pens_left)

	TEST_ASSERT(!pocketed, "deserialize() put a pen in the pocket of a mob with no jumpsuit")
	TEST_ASSERT(created_types ~= list(/obj/item/pen), "deserialize() left [jointext(created_types, ", ") || "nothing"] on the turf, expected the pen it could not equip")
	TEST_ASSERT_EQUAL(nullspace_left, 0, "deserialize() left [nullspace_left] pens it could not equip in nullspace")

/// Returns the pens in nullspace that are not being deleted.
/datum/unit_test/room_test/human_deserialize_unequippable_item/proc/nullspace_pens()
	. = list()
	for(var/obj/item/pen/pen in world)
		if(isnull(pen.loc) && !QDELETED(pen))
			. += pen
