#define TIMED_RECORDS_TEST_TRAIT "timed_records_test"

/// Shared setup for the attack log and hidden print tests: keyed touchers and readers of the View Variables rows.
/datum/unit_test/room_test/timed_records
	abstract_type = /datum/unit_test/room_test/timed_records
	/// Mobs given a key so that the print procs accept them; the key is cleared before they are deleted
	var/list/keyed_mobs = list()

/datum/unit_test/room_test/timed_records/Destroy()
	for(var/mob/living/toucher as anything in keyed_mobs)
		REMOVE_TRAIT(toucher, TRAIT_NO_FINGERPRINTS, TIMED_RECORDS_TEST_TRAIT)
		toucher.key = null
	keyed_mobs = null
	return ..()

/// Returns a mob of `toucher_type`, a human by default, with a key no other toucher of this test has; Destroy() clears the key
/datum/unit_test/room_test/timed_records/proc/make_toucher(toucher_type = /mob/living/carbon/human)
	var/mob/living/toucher = allocate(toucher_type)
	toucher.key = "timed_records_test_[length(keyed_mobs) + 1]"
	keyed_mobs += toucher
	return toucher

/// Gives `toucher` gloves that hide prints
/datum/unit_test/room_test/timed_records/proc/glove(mob/living/carbon/human/toucher)
	var/obj/item/clothing/gloves/color/black/gloves = allocate(/obj/item/clothing/gloves/color/black)
	toucher.equip_to_slot_or_del(gloves, ITEM_SLOT_GLOVES)
	TEST_ASSERT(toucher.gloves == gloves && !gloves.transfer_prints, "gloves that hide prints were not equipped")

/// Returns the first entry of `records` that is neither a number, null nor one of `allowed_texts`, or null when there is none
/datum/unit_test/room_test/timed_records/proc/find_new_string(list/records, list/allowed_texts)
	for(var/entry in records)
		if(!isnull(entry) && !isnum(entry) && !(entry in allowed_texts))
			return entry

/// Returns the text values a View Variables row lists under its var, in order, still HTML-encoded
/datum/unit_test/room_test/timed_records/proc/vv_values(row)
	. = list()
	var/regex/value_regex = regex("<li>\\d+ = <span class='value'>\"(\[^<\]*)\"</span></li>", "g")
	while(value_regex.Find(row))
		. += value_regex.group[1]

/// Returns how many times `owner`'s VV row of `var_name` lists `text` stamped with any of `stamps`, or bare when `stamps` is null
/datum/unit_test/room_test/timed_records/proc/count_lines(datum/owner, var_name, text, list/stamps)
	. = 0
	for(var/value in vv_values(owner.vv_get_var(var_name)))
		if(isnull(stamps))
			if(value == html_encode(text))
				.++
			continue
		for(var/stamp in stamps)
			if(value == html_encode("\[[stamp]\][text]"))
				.++
				break

/// Returns an attack log text that holds markup and quotes
/datum/unit_test/room_test/timed_records/proc/log_text()
	return "<font color='red'>r77 <b>\"hit\"</b></font>"

/// Returns the text of a hidden print of `toucher`
/datum/unit_test/room_test/timed_records/proc/print_text(mob/living/toucher)
	return "Real name: [toucher.real_name], Key: [toucher.key]"

/// View Variables shows admins the same "[YYYY-MM-DDThh:mm:ss]text" lines as before, encoded, for every writer, and a transfer keeps them.
/datum/unit_test/room_test/timed_records/view

/datum/unit_test/room_test/timed_records/view/Run()
	var/mob/living/carbon/human/attacker = make_toucher()
	var/list/stamps = list(time_stamp())
	attacker.create_attack_log(log_text())
	attacker.create_attack_log(log_text())
	stamps |= time_stamp()
	TEST_ASSERT_EQUAL(count_lines(attacker, NAMEOF(attacker, attack_log_old), " [log_text()]", stamps), 2, "attack log lines in VV")
	var/row = attacker.vv_get_var(NAMEOF(attacker, attack_log_old))
	TEST_ASSERT(!findtext(row, "<b>\"hit"), "VV shows the attack log text unencoded")
	TEST_ASSERT(findtext(row, "Vars=[VV_LIST_ADDRESS(attacker, NAMEOF(attacker, attack_log_old))]"), "the VV row doesn't link the raw attack log")

	var/mob/living/carbon/human/toucher = make_toucher()
	var/mob/living/carbon/human/gloved = make_toucher()
	glove(gloved)
	var/mob/living/carbon/human/printless = make_toucher()
	ADD_TRAIT(printless, TRAIT_NO_FINGERPRINTS, TIMED_RECORDS_TEST_TRAIT)
	var/mob/living/simple_animal/mouse/mouse = make_toucher(/mob/living/simple_animal/mouse)
	var/obj/item/touched = allocate(/obj/item/pen)
	var/obj/item/hidden = allocate(/obj/item/pen)
	var/obj/item/gloved_hidden = allocate(/obj/item/pen)
	var/obj/item/gloved_touched = allocate(/obj/item/pen)
	var/obj/item/printless_touched = allocate(/obj/item/pen)
	var/obj/item/mouse_hidden = allocate(/obj/item/pen)
	stamps = list(time_stamp())
	touched.add_fingerprint(toucher)
	hidden.add_hiddenprint(toucher)
	gloved_hidden.add_hiddenprint(gloved)
	gloved_touched.add_fingerprint(gloved)
	printless_touched.add_fingerprint(printless)
	mouse_hidden.add_hiddenprint(mouse)
	stamps |= time_stamp()
	var/fingerprints_var = NAMEOF(touched, fingerprintshidden)
	TEST_ASSERT_EQUAL(count_lines(touched, fingerprints_var, print_text(toucher), stamps), 1, "touch line in VV")
	TEST_ASSERT_EQUAL(count_lines(hidden, fingerprints_var, " [print_text(toucher)]", stamps), 1, "hidden print line in VV")
	TEST_ASSERT_EQUAL(count_lines(gloved_hidden, fingerprints_var, " (Wearing gloves). [print_text(gloved)]", stamps), 1, "gloved hidden print line in VV")
	TEST_ASSERT_EQUAL(count_lines(gloved_touched, fingerprints_var, "(Wearing gloves). [print_text(gloved)]", stamps), 1, "gloved touch line in VV")
	TEST_ASSERT_EQUAL(count_lines(printless_touched, fingerprints_var, "(Has no fingerprints) [print_text(printless)]", null), 1, "touch line without prints in VV")
	TEST_ASSERT_EQUAL(count_lines(mouse_hidden, fingerprints_var, " [print_text(mouse)]", stamps), 1, "non-human hidden print line in VV")

	// A second apart, so one person's two touches differ only in time and both must survive; the target's own touch must stay first
	var/obj/item/source = allocate(/obj/item/pen)
	var/obj/item/target = allocate(/obj/item/pen)
	source.add_fingerprint(toucher)
	source.add_fingerprint(gloved)
	sleep(1.1 SECONDS)
	source.add_fingerprint(toucher)
	target.add_fingerprint(gloved)
	var/list/source_values = vv_values(source.vv_get_var(fingerprints_var))
	var/list/expected_values = vv_values(target.vv_get_var(fingerprints_var)) + source_values
	TEST_ASSERT_EQUAL(length(source_values), 3, "source touch lines in VV")
	TEST_ASSERT_NOTEQUAL(source_values[1], source_values[3], "the two touches by the same person show the same time")
	source.transfer_fingerprints_to(target)
	TEST_ASSERT_EQUAL(jointext(vv_values(target.vv_get_var(fingerprints_var)), "|"), jointext(expected_values, "|"), "target lines in VV after a transfer")
	var/transferred_length = length(target.fingerprintshidden)
	source.transfer_fingerprints_to(target)
	TEST_ASSERT_EQUAL(length(target.fingerprintshidden), transferred_length, "a repeated transfer added records")

/// No attack log or hidden print record is a new string: each is a time number (or null) and a text without the time.
/datum/unit_test/room_test/timed_records/storage

/datum/unit_test/room_test/timed_records/storage/Run()
	var/mob/living/carbon/human/attacker = make_toucher()
	attacker.create_attack_log(log_text())
	attacker.create_attack_log(log_text())
	TEST_ASSERT_NULL(find_new_string(attacker.attack_log_old, list(" [log_text()]")), "the attack log stored a new string")

	var/mob/living/carbon/human/toucher = make_toucher()
	var/mob/living/carbon/human/gloved = make_toucher()
	glove(gloved)
	var/obj/item/touched = allocate(/obj/item/pen)
	touched.add_fingerprint(toucher)
	touched.add_fingerprint(gloved)
	touched.add_hiddenprint(toucher)
	TEST_ASSERT_NULL(find_new_string(touched.fingerprintshidden, list(print_text(toucher), "(Wearing gloves). [print_text(gloved)]")), "a touch stored a new string")
	var/obj/item/hidden = allocate(/obj/item/pen)
	hidden.add_hiddenprint(toucher)
	hidden.add_hiddenprint(gloved)
	TEST_ASSERT_NULL(find_new_string(hidden.fingerprintshidden, list(" [print_text(toucher)]", " (Wearing gloves). [print_text(gloved)]")), "a hidden print stored a new string")

	var/mob/living/carbon/human/third = make_toucher()
	var/obj/item/target = allocate(/obj/item/pen)
	target.add_fingerprint(third)
	touched.transfer_fingerprints_to(target)
	var/list/records = target.fingerprintshidden
	TEST_ASSERT_EQUAL(length(records), 6, "records after a transfer")
	for(var/i in 1 to length(records) - 1 step 2)
		TEST_ASSERT(isnum(records[i]), "transferred entry [i] is not a time: [records[i]]")
		TEST_ASSERT(istext(records[i + 1]), "transferred entry [i + 1] is not a text")

/// Lines past the inline list limit, untimed and non-human records.
/datum/unit_test/room_test/timed_records/rendering

/datum/unit_test/room_test/timed_records/rendering/Run()
	var/mob/living/carbon/human/attacker = make_toucher()
	var/list/stamps = list(time_stamp())
	for(var/i in 1 to 60)
		attacker.create_attack_log("r77 line [i]")
	stamps |= time_stamp()
	var/attack_log_var = NAMEOF(attacker, attack_log_old)
	TEST_ASSERT_EQUAL(length(vv_values(attacker.vv_get_var(attack_log_var))), 60, "attack log lines in VV with 60 records")
	TEST_ASSERT_EQUAL(count_lines(attacker, attack_log_var, " r77 line 60", stamps), 1, "the 60th attack log line in VV")

	var/mob/living/carbon/human/printless = make_toucher()
	ADD_TRAIT(printless, TRAIT_NO_FINGERPRINTS, TIMED_RECORDS_TEST_TRAIT)
	var/obj/item/printless_touched = allocate(/obj/item/pen)
	printless_touched.add_fingerprint(printless)
	TEST_ASSERT(length(printless_touched.fingerprintshidden) == 2 && isnull(printless_touched.fingerprintshidden[1]), "a touch without prints stored a time")

	var/mob/living/simple_animal/mouse/mouse = make_toucher(/mob/living/simple_animal/mouse)
	var/obj/item/mouse_touched = allocate(/obj/item/pen)
	stamps = list(time_stamp())
	mouse_touched.add_fingerprint(mouse)
	stamps |= time_stamp()
	TEST_ASSERT(islist(mouse_touched.fingerprintshidden), "a non-human first touch left no list")
	TEST_ASSERT_EQUAL(count_lines(mouse_touched, NAMEOF(mouse_touched, fingerprintshidden), print_text(mouse), stamps), 1, "non-human touch line in VV")

/// A record keeps the midnights passed before it, and its date and clock come from the same time zone.
/datum/unit_test/timed_records_dates

/datum/unit_test/timed_records_dates/Run()
	var/rollovers = GLOB.midnight_rollovers
	GLOB.midnight_rollovers = 2
	var/list/stored = list()
	add_timed_record(stored, "r77 stored")
	// Two midnights have passed since day 0 of the records' time; the second argument is the time zone
	var/list/utc_lines = timed_records_to_text(list(MIDNIGHT_ROLLOVER - 1 SECONDS, "r77 a", MIDNIGHT_ROLLOVER, "r77 b", 2 * MIDNIGHT_ROLLOVER + 12 HOURS, "r77 c"), 0)
	var/list/east_lines = timed_records_to_text(list(MIDNIGHT_ROLLOVER - 1 SECONDS, "r77 d", 2 * MIDNIGHT_ROLLOVER + 22 HOURS, "r77 e"), 3)
	var/list/west_lines = timed_records_to_text(list(MIDNIGHT_ROLLOVER + 1 SECONDS, "r77 f"), -5)
	GLOB.midnight_rollovers = rollovers
	TEST_ASSERT(stored[1] >= 2 * MIDNIGHT_ROLLOVER, "a record made after two midnights stored [stored[1]]")
	// UTC noon of the current day; `world.timeofday` is UTC
	var/today_noon = world.realtime - world.timeofday + 12 HOURS
	var/list/dates = list()
	for(var/day_offset in -2 to 1)
		dates += time2text(today_noon + day_offset * MIDNIGHT_ROLLOVER, "YYYY-MM-DD", 0)
	TEST_ASSERT_EQUAL(jointext(utc_lines, "|"), "\[[dates[1]]T23:59:59\]r77 a|\[[dates[2]]T00:00:00\]r77 b|\[[dates[3]]T12:00:00\]r77 c", "UTC lines over two midnights")
	TEST_ASSERT_EQUAL(jointext(east_lines, "|"), "\[[dates[2]]T02:59:59\]r77 d|\[[dates[4]]T01:00:00\]r77 e", "UTC+3 lines past the UTC date")
	TEST_ASSERT_EQUAL(jointext(west_lines, "|"), "\[[dates[1]]T19:00:01\]r77 f", "UTC-5 line before the UTC date")

/// Transfers keep time and text pairs whole, from a source with or without records, and a merge accepts a non-text record from an admin's edit once.
/datum/unit_test/timed_records_merge_edges

/datum/unit_test/timed_records_merge_edges/Run()
	var/obj/item/source = allocate(/obj/item/pen)
	var/obj/item/target = allocate(/obj/item/pen)
	source.fingerprintshidden = null
	target.fingerprintshidden = list(100, "r77 held")
	source.transfer_prints_to(target)
	TEST_ASSERT_EQUAL(length(target.fingerprintshidden), 2, "a transfer from an atom without records changed the target's records")

	source.fingerprintshidden = list(100, "r77 b", null, "r77 a", 100, "r77 a")
	target.fingerprintshidden = null
	source.transfer_prints_to(target)
	TEST_ASSERT_EQUAL(jointext(target.fingerprintshidden, "|"), "100|r77 b||r77 a|100|r77 a", "records an empty target got from a transfer")
	TEST_ASSERT(target.fingerprintshidden != source.fingerprintshidden, "a transfer gave the target the source's own list")
	source.transfer_prints_to(target)
	TEST_ASSERT_EQUAL(jointext(target.fingerprintshidden, "|"), "100|r77 b||r77 a|100|r77 a", "records after a repeated transfer")

	var/list/records = list(100, "r77 held")
	merge_timed_records(records, list(200, 5))
	TEST_ASSERT_EQUAL(length(records), 4, "a merge dropped a record whose text is not text")
	TEST_ASSERT_EQUAL(records[4], 5, "a merge changed a record whose text is not text")

	var/list/nested = list("r77 first", "r77 second")
	merge_timed_records(records, list(300, nested))
	TEST_ASSERT_EQUAL(length(records), 6, "a merge spread a record whose text is a list")
	TEST_ASSERT_EQUAL(records[6], nested, "a merge changed a record whose text is a list")
	merge_timed_records(records, list(205, 5, 300, nested))
	TEST_ASSERT_EQUAL(length(records), 6, "a repeated merge added a record whose text is not text")
	var/list/equal_nested = nested.Copy()
	merge_timed_records(records, list(300, equal_nested, 210, 5))
	TEST_ASSERT_EQUAL(length(records), 10, "a merge dropped a non-text record that another list or another second holds")
	TEST_ASSERT(records[8] == equal_nested && records[9] == 210 && records[10] == 5, "a merge changed a non-text record that another list or another second holds")
	var/list/untimed_value = list(5, 7)
	merge_timed_records(untimed_value, list(null, 7))
	TEST_ASSERT_EQUAL(length(untimed_value), 4, "a merge dropped an untimed record whose non-text value a record in the first second holds")
	var/list/time_slot_value = list(100, 50, 300, "r77 x")
	merge_timed_records(time_slot_value, list(55, 300))
	TEST_ASSERT_EQUAL(length(time_slot_value), 6, "a merge took a stored time for a held non-text value")

	// Lines show whole seconds, so records a few deciseconds apart are the same line
	var/list/same_second = list(10 HOURS + 1, "r77 same")
	merge_timed_records(same_second, list(10 HOURS + 9, "r77 same", 10 HOURS + 1 SECONDS, "r77 same"))
	TEST_ASSERT_EQUAL(jointext(same_second, "|"), "[10 HOURS + 1]|r77 same|[10 HOURS + 1 SECONDS]|r77 same", "a merge of records within one second")

	var/list/mixed = list(5, "r77 mixed")
	merge_timed_records(mixed, list(null, "r77 mixed"))
	TEST_ASSERT_EQUAL(length(mixed), 4, "a merge dropped an untimed record whose text a record in the first second holds")

#undef TIMED_RECORDS_TEST_TRAIT
