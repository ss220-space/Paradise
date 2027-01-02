/// A mob that keeps the marks of the lines it gets. It has a binary channel.
/mob/living/carbon/human/speech_marks_test_listener
	/// The `confidential` that `show_message()` got for each line; null if the caller gave none.
	var/list/shown = list()

/mob/living/carbon/human/speech_marks_test_listener/show_message(msg, type, alt_msg, alt_type, chat_message_type, avoid_highlighting = FALSE, confidential = null)
	shown += list(confidential)
	return ..()

/mob/living/carbon/human/speech_marks_test_listener/binarycheck()
	return TRUE

/**
 * Checks that the lines of what an atom says or does are public by their own mark.
 * Without one, a line that an admin's proc call makes somebody say would be for staff only, though everyone near heard it.
 * What a mob hears through `hear_say()` goes to its client, and a mob of a test has none.
 */
/datum/unit_test/room_test/speech_marks
	/// The mob that speaks.
	var/mob/living/carbon/human/speech_marks_test_listener/speaker
	/// The mob next to the speaker.
	var/mob/living/carbon/human/speech_marks_test_listener/listener

/datum/unit_test/room_test/speech_marks/Run()
	var/turf/far_turf = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z)
	TEST_ASSERT(far_turf in available_turfs, "the tile three east of the bottom left corner is not in the test room")
	speaker = allocate(/mob/living/carbon/human/speech_marks_test_listener, run_loc_floor_bottom_left)
	listener = allocate(/mob/living/carbon/human/speech_marks_test_listener, run_loc_floor_bottom_left)

	var/mob/living/carbon/human/speech_marks_test_listener/watcher = allocate(/mob/living/carbon/human/speech_marks_test_listener, far_turf)
	speaker.whisper("Проверка шёпота")
	check_marks(watcher, "whisper seen from afar")

	speaker.audible_message("Проверка звука")
	check_marks(listener, "audible message of a mob")

	var/obj/item/item = allocate(/obj/item, run_loc_floor_bottom_left)
	item.audible_message("Проверка звука")
	check_marks(listener, "audible message of an item")

	item.atom_say("Проверка речи предмета")
	check_marks(listener, "speech of an item")

	// Who carries a mob passes emotes on to it. Those who see an emote by themselves need a client.
	var/mob/living/carbon/human/speech_marks_test_listener/carried = allocate(/mob/living/carbon/human/speech_marks_test_listener, listener)
	listener.status_flags |= PASSEMOTES
	speaker.custom_emote(EMOTE_VISIBLE, "проверяет эмоцию", ignore_cooldowns = TRUE)
	listener.status_flags &= ~PASSEMOTES
	check_marks(carried, "emote for a carried mob")

	var/datum/language/binary = GLOB.all_languages[LANGUAGE_BINARY]
	binary.broadcast(speaker, "Проверка канала")
	check_marks(listener, "binary channel")

/// Checks that a mob got lines since the last check and that each is public by its own mark.
/datum/unit_test/room_test/speech_marks/proc/check_marks(mob/living/carbon/human/speech_marks_test_listener/hearer, what)
	TEST_ASSERT(length(hearer.shown), "[what]: nothing was heard")
	for(var/mark in hearer.shown)
		TEST_ASSERT_EQUAL(mark, FALSE, "[what]: a line without the mark of a public one")
	speaker.shown.Cut()
	listener.shown.Cut()
	hearer.shown.Cut()
