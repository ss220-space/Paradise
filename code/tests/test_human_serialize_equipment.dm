/// Checks that a human's worn items, the ones a suit hides and the jumpsuit's accessories included, come back in the same slots after serialize(), JSON and deserialize() into another human.
/datum/unit_test/room_test/human_serialize_equipment

/datum/unit_test/room_test/human_serialize_equipment/Run()
	var/list/slots = list(ITEM_SLOT_CLOTH_INNER, ITEM_SLOT_CLOTH_OUTER, ITEM_SLOT_FEET, ITEM_SLOT_GLOVES, ITEM_SLOT_POCKET_LEFT, ITEM_SLOT_LEGCUFFED)
	var/list/item_types = list(/obj/item/clothing/under/color/grey, /obj/item/clothing/suit/bio_suit, /obj/item/clothing/shoes/color/black, /obj/item/clothing/gloves/color/black, /obj/item/pen, /obj/item/restraints/legcuffs)
	var/list/accessory_types = list(/obj/item/clothing/accessory/blue, /obj/item/clothing/accessory/medal, /obj/item/clothing/accessory/armguard/syndicate, /obj/item/clothing/accessory/head_strip/captain)
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	for(var/i in 1 to length(slots))
		var/item_type = item_types[i]
		source.equip_to_slot_or_del(new item_type, slots[i])
	var/obj/item/clothing/under/source_jumpsuit = source.w_uniform
	for(var/accessory_type in accessory_types)
		source_jumpsuit.attach_accessory(new accessory_type)
	var/hidden = source.check_obscured_slots()
	TEST_ASSERT((hidden & ITEM_SLOT_FEET) && (hidden & ITEM_SLOT_GLOVES), "The bio suit does not hide the shoes and gloves")
	for(var/i in 1 to length(slots))
		var/obj/item/worn = source.get_item_by_slot(slots[i])
		TEST_ASSERT_EQUAL(worn?.type, item_types[i], "The source human does not wear [item_types[i]] in slot [slots[i]]")

	// The admin JSON verb hands deserialize() decoded data
	var/list/data = json_decode(json_encode(source.serialize()))
	// An admin editing the JSON finds the slot flag in plain digits, the largest ones included
	var/list/equip = data["equip"]
	TEST_ASSERT(islist(equip["1048576"]), "serialize() did not save the legcuffs under the key \"1048576\"")
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/runtimes_before = GLOB.total_runtimes
	target.deserialize(data)
	var/runtimes = GLOB.total_runtimes - runtimes_before
	TEST_ASSERT_EQUAL(runtimes, 0, "deserialize() of a dressed human caused [runtimes] runtimes")
	for(var/i in 1 to length(slots))
		var/obj/item/worn = target.get_item_by_slot(slots[i])
		TEST_ASSERT_EQUAL(worn?.type, item_types[i], "deserialize() put [worn?.type || "nothing"] in slot [slots[i]], expected [item_types[i]]")
	var/obj/item/clothing/under/jumpsuit = target.w_uniform
	var/list/attached_types = list()
	for(var/obj/item/clothing/accessory/accessory as anything in jumpsuit.accessories)
		TEST_ASSERT(accessory.has_suit == jumpsuit && accessory.loc == jumpsuit, "[accessory.type] is in the copy's accessory list but not attached to its jumpsuit")
		attached_types += accessory.type
	TEST_ASSERT(attached_types ~= accessory_types, "deserialize() attached [jointext(attached_types, ", ") || "nothing"] to the jumpsuit, expected [jointext(accessory_types, ", ")]")
	var/obj/item/clothing/accessory/armguard/syndicate/armguard = locate() in jumpsuit.accessories
	TEST_ASSERT_EQUAL(armguard?.blade_action.owner, target, "The copy's armguard gave its action to [armguard?.blade_action.owner || "no one"], expected the copy")

/// Checks that earmuffs in either ear come back in that ear with one off ear linked to them in the other, and nothing else.
/datum/unit_test/room_test/human_serialize_earmuffs

/datum/unit_test/room_test/human_serialize_earmuffs/Run()
	var/list/other_ear = list("[ITEM_SLOT_EAR_LEFT]" = ITEM_SLOT_EAR_RIGHT, "[ITEM_SLOT_EAR_RIGHT]" = ITEM_SLOT_EAR_LEFT)
	for(var/ear in list(ITEM_SLOT_EAR_LEFT, ITEM_SLOT_EAR_RIGHT))
		var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
		source.equip_to_slot_or_del(new /obj/item/clothing/ears/earmuffs, ear)
		var/list/data = json_decode(json_encode(source.serialize()))
		var/list/equip = data["equip"]
		TEST_ASSERT_EQUAL(length(equip), 1, "serialize() saved [length(equip)] worn items from earmuffs in ear slot [ear], expected only the earmuffs")
		var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
		var/turf/target_turf = get_turf(target)
		var/list/turf_before = target_turf.contents.Copy()
		target.deserialize(data)
		var/list/created = target_turf.contents - turf_before
		var/list/created_types = list()
		for(var/atom/movable/thing as anything in created)
			created_types += thing.type
		QDEL_LIST(created)

		var/obj/item/earmuffs = target.get_item_by_slot(ear)
		var/obj/item/clothing/ears/offear/offear = target.get_item_by_slot(other_ear["[ear]"])
		TEST_ASSERT_EQUAL(earmuffs?.type, /obj/item/clothing/ears/earmuffs, "deserialize() put [earmuffs?.type || "nothing"] in ear slot [ear], expected the earmuffs")
		TEST_ASSERT(istype(offear), "deserialize() put [offear?.type || "nothing"] in ear slot [other_ear["[ear]"]], expected the off ear")
		TEST_ASSERT_EQUAL(offear.original_ear_UID, earmuffs.UID(), "The off ear in ear slot [other_ear["[ear]"]] does not belong to the earmuffs")
		TEST_ASSERT_EQUAL(length(created_types), 0, "deserialize() left [jointext(created_types, ", ")] on the turf from earmuffs in ear slot [ear]")

/// Checks that a wielded two-handed item comes back in its hand and its offhand is not saved or made.
/datum/unit_test/room_test/human_serialize_wielded_item

/datum/unit_test/room_test/human_serialize_wielded_item/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/obj/item/twohanded/fireaxe/axe = allocate(/obj/item/twohanded/fireaxe)
	source.put_in_active_hand(axe)
	axe.attack_self(source)
	var/axe_slot = source.get_slot_by_item(axe)
	var/other_hand = axe_slot == ITEM_SLOT_HAND_LEFT ? ITEM_SLOT_HAND_RIGHT : ITEM_SLOT_HAND_LEFT
	var/obj/item/offhand = source.get_item_by_slot(other_hand)
	TEST_ASSERT(istype(offhand, /obj/item/twohanded/offhand), "Wielding the fireaxe put [offhand?.type || "nothing"] in the other hand, expected its offhand")

	var/list/data = json_decode(json_encode(source.serialize()))
	var/list/equip = data["equip"]
	TEST_ASSERT_EQUAL(length(equip), 1, "serialize() saved [length(equip)] worn items from a wielded fireaxe, expected only the fireaxe")
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	target.deserialize(data)
	var/obj/item/held = target.get_item_by_slot(axe_slot)
	var/obj/item/other_held = target.get_item_by_slot(other_hand)
	TEST_ASSERT_EQUAL(held?.type, /obj/item/twohanded/fireaxe, "deserialize() put [held?.type || "nothing"] in hand slot [axe_slot], expected the fireaxe")
	TEST_ASSERT_NULL(other_held, "deserialize() put [other_held?.type] in the other hand of a wielded fireaxe")

/// Checks that a jumpsuit's accessory data it cannot use is skipped without a runtime, and that an accessory that does not fit is deleted.
/datum/unit_test/room_test/human_deserialize_bad_accessories

/datum/unit_test/room_test/human_deserialize_bad_accessories/Run()
	var/mob/living/carbon/human/source = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/target = allocate(/mob/living/carbon/human)
	var/turf/target_turf = get_turf(target)
	var/list/talisman_data = list("type" = "[/obj/item/clothing/accessory/necklace/talisman]")
	var/list/data = source.serialize()
	data["equip"] = list("[ITEM_SLOT_CLOTH_INNER]" = list(
		"type" = "[/obj/item/clothing/under/color/grey]",
		"accessories" = list("not a list", list("type" = "[/obj/item/serialize_creation_probe]"), list("type" = "/obj/item/no_such_item"), list("name" = "no type"), talisman_data, talisman_data),
	))

	var/list/turf_before = target_turf.contents.Copy()
	var/runtimes_before = GLOB.total_runtimes
	var/made_before = /obj/item/serialize_creation_probe::made
	target.deserialize(data)
	var/runtimes = GLOB.total_runtimes - runtimes_before
	var/made = /obj/item/serialize_creation_probe::made - made_before
	var/list/created = target_turf.contents - turf_before
	var/list/created_types = list()
	for(var/atom/movable/thing as anything in created)
		created_types += thing.type
	QDEL_LIST(created)
	var/obj/item/clothing/under/jumpsuit = target.w_uniform
	var/list/inside_types = list()
	for(var/atom/movable/thing as anything in jumpsuit?.contents)
		if(!QDELETED(thing))
			inside_types += thing.type

	TEST_ASSERT(istype(jumpsuit, /obj/item/clothing/under/color/grey), "deserialize() did not put the jumpsuit on")
	TEST_ASSERT_EQUAL(runtimes, 0, "deserialize() runtimed [runtimes] times on accessory data it cannot use")
	TEST_ASSERT_EQUAL(made, 0, "deserialize() made [made] items that are not accessories from accessory data")
	TEST_ASSERT(inside_types ~= list(/obj/item/clothing/accessory/necklace/talisman), "The jumpsuit holds [jointext(inside_types, ", ") || "nothing"], expected one talisman")
	TEST_ASSERT_EQUAL(LAZYLEN(jumpsuit.accessories), 1, "The jumpsuit has [LAZYLEN(jumpsuit.accessories)] accessories attached, expected one talisman")
	TEST_ASSERT_EQUAL(length(created_types), 0, "deserialize() left [jointext(created_types, ", ")] on the turf from accessory data")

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
		list("[ITEM_SLOT_EAR_LEFT]" = list("type" = "[/obj/item/clothing/ears/offear]")),
		list("[ITEM_SLOT_HAND_LEFT]" = list("type" = "[/obj/item/twohanded/offhand]")),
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

/// An item that counts how many were made, so a test sees one made and deleted in the same call.
/obj/item/serialize_creation_probe
	/// How many of this item were made this round.
	var/static/made = 0

/obj/item/serialize_creation_probe/Initialize(mapload)
	. = ..()
	made++
