/// Fingerprint and fibre touches keep the touch time as a number next to the existing print or fibre text,
/// and lifted evidence shows them as "hh:mm:ss — text" lines with the time of the touch, oldest first, at most 20.
/datum/unit_test/room_test/touch_records
	/// Humans given a key so that add_fingerprint() accepts them; the key is cleared before they are deleted
	var/list/keyed_humans = list()

/datum/unit_test/room_test/touch_records/Destroy()
	for(var/mob/living/carbon/human/toucher as anything in keyed_humans)
		toucher.key = null
	keyed_humans = null
	return ..()

/datum/unit_test/room_test/touch_records/proc/make_toucher()
	var/mob/living/carbon/human/toucher = allocate(/mob/living/carbon/human)
	toucher.key = "touch_records_test_[length(keyed_humans) + 1]"
	keyed_humans += toucher
	return toucher

/// Returns the first entry of a touch list that is neither a number nor one of the allowed texts, or null when there is none
/datum/unit_test/room_test/touch_records/proc/find_new_string(list/touches, list/allowed_texts)
	for(var/entry in touches)
		if(!isnum(entry) && !(entry in allowed_texts))
			return entry

/// Touches a new item up to `touches` times with `wearer`; fails if any touch built a new string or if a fibre in `expected_fibres` never appeared
/datum/unit_test/room_test/touch_records/proc/check_fibre_branches(mob/living/carbon/human/wearer, list/expected_fibres, touches = 300)
	var/obj/item/fibre_target = allocate(/obj/item/pen)
	for(var/i in 1 to touches)
		fibre_target.add_fibers(wearer)
		var/new_string = find_new_string(fibre_target.time_of_touch, fibre_target.suit_fibers)
		TEST_ASSERT_NULL(new_string, "a fibre touch built a new string: [new_string]")
	for(var/fibre in expected_fibres)
		TEST_ASSERT(fibre in fibre_target.suit_fibers, "no '[fibre]' after [touches] touches")

/datum/unit_test/room_test/touch_records/Run()
	var/mob/living/carbon/human/first = make_toucher()
	var/mob/living/carbon/human/second = make_toucher()
	var/first_print = first.get_full_print()
	var/second_print = second.get_full_print()
	TEST_ASSERT_NOTNULL(first_print, "first toucher has no print")
	TEST_ASSERT_NOTEQUAL(first_print, second_print, "both touchers have the same print")

	// Order and the time of the touch, not of the copy
	var/obj/item/touched = allocate(/obj/item/pen)
	touched.add_fingerprint(first)
	var/first_stamp = station_time_timestamp()
	TEST_ASSERT_NULL(find_new_string(touched.fingerprints_time, list(first_print)), "a touch built a new string")
	sleep(1.1 SECONDS)
	touched.add_fingerprint(second)
	var/second_stamp = station_time_timestamp()
	TEST_ASSERT_NULL(find_new_string(touched.fingerprints_time, list(first_print, second_print)), "a touch built a new string")
	sleep(1.1 SECONDS)
	var/obj/item/sample/print/card = allocate(/obj/item/sample/print, null, touched)
	TEST_ASSERT_EQUAL(jointext(card.evidence, "|"), "[first_stamp] — [first_print]|[second_stamp] — [second_print]", "print evidence lines")
	TEST_ASSERT_EQUAL(length(touched.fingerprints_time), 0, "touch times left on the item after lifting")
	TEST_ASSERT_EQUAL(length(touched.fingerprints), 0, "prints left on the item after lifting")

	// At most 20 touches, the oldest dropped first
	touched.add_fingerprint(first)
	for(var/i in 1 to 19)
		touched.add_fingerprint(second)
	touched.add_fingerprint(first)
	var/stamp = station_time_timestamp()
	var/obj/item/sample/print/capped_card = allocate(/obj/item/sample/print, null, touched)
	var/list/expected = list()
	for(var/i in 1 to 19)
		expected += "[stamp] — [second_print]"
	expected += "[stamp] — [first_print]"
	TEST_ASSERT_EQUAL(jointext(capped_card.evidence, "|"), jointext(expected, "|"), "capped print evidence lines")

	// Transfer keeps the cap and the order on the target
	var/obj/item/source = allocate(/obj/item/pen)
	var/obj/item/target = allocate(/obj/item/pen)
	for(var/i in 1 to 15)
		target.add_fingerprint(first)
	for(var/i in 1 to 10)
		source.add_fingerprint(second)
	stamp = station_time_timestamp()
	source.transfer_fingerprints_to(target)
	var/obj/item/sample/print/target_card = allocate(/obj/item/sample/print, null, target)
	expected = list()
	for(var/i in 1 to 10)
		expected += "[stamp] — [first_print]"
	for(var/i in 1 to 10)
		expected += "[stamp] — [second_print]"
	TEST_ASSERT_EQUAL(jointext(target_card.evidence, "|"), jointext(expected, "|"), "print evidence lines after a transfer")
	var/obj/item/sample/print/source_card = allocate(/obj/item/sample/print, null, source)
	TEST_ASSERT_EQUAL(length(source_card.evidence), 10, "print evidence lines left on the transfer source")

	// Fibres
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/gloves/color/black/gloves = allocate(/obj/item/clothing/gloves/color/black)
	wearer.equip_to_slot_or_del(gloves, ITEM_SLOT_GLOVES)
	TEST_ASSERT(wearer.gloves == gloves, "gloves were not equipped")
	TEST_ASSERT(!wearer.wear_suit && !wearer.w_uniform, "the wearer has more than gloves on")
	var/fibre_text = "Material from a pair of [gloves.name]."
	var/obj/item/fibre_target = allocate(/obj/item/pen)
	for(var/i in 1 to 200)
		fibre_target.add_fibers(wearer)
		if(length(fibre_target.time_of_touch))
			break
	TEST_ASSERT(length(fibre_target.time_of_touch), "no fibres left after 200 touches")
	var/fibre_stamp = station_time_timestamp()
	TEST_ASSERT_NULL(find_new_string(fibre_target.time_of_touch, list(fibre_text)), "a fibre touch built a new string")
	sleep(1.1 SECONDS)
	var/obj/item/sample/fibers/bag = allocate(/obj/item/sample/fibers, null, fibre_target)
	TEST_ASSERT_EQUAL(jointext(bag.evidence, "|"), "[fibre_stamp] — [fibre_text]", "fibre evidence lines")
	TEST_ASSERT_EQUAL(length(fibre_target.time_of_touch), 0, "touch times left on the item after lifting fibres")
	TEST_ASSERT_EQUAL(length(fibre_target.suit_fibers), 0, "fibres left on the item after lifting")

	// Every fibre branch: uniform and gloves without a suit, then a suit that covers neither the torso nor the hands
	var/mob/living/carbon/human/dressed = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/under/color/grey/uniform = allocate(/obj/item/clothing/under/color/grey)
	var/obj/item/clothing/gloves/color/black/dressed_gloves = allocate(/obj/item/clothing/gloves/color/black)
	dressed.equip_to_slot_or_del(uniform, ITEM_SLOT_CLOTH_INNER)
	dressed.equip_to_slot_or_del(dressed_gloves, ITEM_SLOT_GLOVES)
	TEST_ASSERT(dressed.w_uniform == uniform && dressed.gloves == dressed_gloves, "uniform and gloves were not equipped")
	var/uniform_fibre = "Fibers from \a [uniform]."
	var/gloves_fibre = "Material from a pair of [dressed_gloves.name]."
	check_fibre_branches(dressed, list(uniform_fibre, gloves_fibre))
	var/obj/item/clothing/suit/storage/labcoat/coat = allocate(/obj/item/clothing/suit/storage/labcoat)
	coat.body_parts_covered = NONE
	dressed.equip_to_slot_or_del(coat, ITEM_SLOT_CLOTH_OUTER)
	TEST_ASSERT(dressed.wear_suit == coat, "the suit was not equipped")
	check_fibre_branches(dressed, list("Material from \a [coat].", uniform_fibre, gloves_fibre))
