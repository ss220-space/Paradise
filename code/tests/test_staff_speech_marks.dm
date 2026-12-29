/// A mob that keeps the staff marks of the lines it gets. It has a binary channel.
/mob/living/carbon/human/staff_speech_test_listener
	/// For each line heard nearby, whether staff wrote it.
	var/list/heard_near = list()
	/// For each line heard over the radio, whether staff wrote it.
	var/list/heard_on_radio = list()
	/// For each line that `show_message()` got, whether it is confidential.
	var/list/shown = list()

/mob/living/carbon/human/staff_speech_test_listener/hear_say(list/message_pieces, verb = "говор%(ит,ят)%", italics = FALSE, mob/speaker = null, sound/speech_sound, sound_vol, sound_frequency, use_voice = TRUE, is_whisper = FALSE)
	heard_near += has_staff_text(message_pieces)
	return ..()

/mob/living/carbon/human/staff_speech_test_listener/hear_radio(list/message_pieces, verb = "говор%(ит,ят)%", part_a, part_b, atom/movable/speaker = null, hard_to_hear = 0, vname = "", atom/follow_target, check_name_against)
	heard_on_radio += has_staff_text(message_pieces)
	return ..()

/mob/living/carbon/human/staff_speech_test_listener/show_message(msg, type, alt_msg, alt_type, chat_message_type, avoid_highlighting = FALSE, confidential = FALSE)
	shown += confidential
	return ..()

/mob/living/carbon/human/staff_speech_test_listener/binarycheck()
	return TRUE

/// Vocal cords that say each line with new pieces.
/obj/item/organ/internal/vocal_cords/staff_speech_test

/obj/item/organ/internal/vocal_cords/staff_speech_test/handle_speech(list/message_pieces)
	return message_to_multilingual(multilingual_to_message(message_pieces))

/// Forgets every line that the mob got.
/mob/living/carbon/human/staff_speech_test_listener/proc/forget()
	heard_near.Cut()
	heard_on_radio.Cut()
	shown.Cut()

/// Checks that what staff make a mob say is marked for everyone who hears it, and that what the mob says next is not.
/datum/unit_test/room_test/staff_speech_marks
	/// The mob that speaks.
	var/mob/living/carbon/human/staff_speech_test_listener/speaker
	/// The mob next to the speaker, with a radio.
	var/mob/living/carbon/human/staff_speech_test_listener/listener
	/// The mob that sees the speaker whisper but is too far away to hear it.
	var/mob/living/carbon/human/staff_speech_test_listener/watcher

/datum/unit_test/room_test/staff_speech_marks/Run()
	var/turf/near_turf = run_loc_floor_bottom_left
	var/turf/far_turf = locate(near_turf.x + 3, near_turf.y, near_turf.z)
	TEST_ASSERT(far_turf in available_turfs, "the tile three east of the bottom left corner is not in the test room")
	speaker = allocate(/mob/living/carbon/human/staff_speech_test_listener, near_turf)
	listener = allocate(/mob/living/carbon/human/staff_speech_test_listener, near_turf)
	watcher = allocate(/mob/living/carbon/human/staff_speech_test_listener, far_turf)
	var/obj/item/radio/radio = allocate(/obj/item/radio, near_turf)
	radio.instant = TRUE
	radio.set_broadcasting(TRUE)
	radio.set_listening(TRUE)

	for(var/by_staff in list(TRUE, FALSE, TRUE, FALSE))
		check_speech(by_staff)
		check_whisper(by_staff)
		check_actions(by_staff)
		TEST_ASSERT_EQUAL(speaker.staff_speech, 0, "the speech changed the counter of the staff tools")
	check_copies()
	check_cords()
	// A radio needs the mind of a silicon that it picks up, and the one of the test has none.
	radio.set_broadcasting(FALSE)
	check_laws()

/// Forgets the lines so far; the lines until end_line() count as made by staff if `by_staff` is TRUE.
/datum/unit_test/room_test/staff_speech_marks/proc/start_line(by_staff)
	speaker.forget()
	listener.forget()
	watcher.forget()
	if(by_staff)
		speaker.staff_speech++

/// Ends what start_line() began.
/datum/unit_test/room_test/staff_speech_marks/proc/end_line(by_staff)
	if(by_staff)
		speaker.staff_speech--

/// Checks that there are lines and that each has the expected mark.
/datum/unit_test/room_test/staff_speech_marks/proc/check_marks(list/marks, by_staff, what)
	TEST_ASSERT(length(marks), "[what]: nothing was heard")
	for(var/mark in marks)
		TEST_ASSERT_EQUAL(!!mark, by_staff, "[what]: wrong mark on a line [by_staff ? "forced by staff" : "of the mob itself"]")

/datum/unit_test/room_test/staff_speech_marks/proc/check_speech(by_staff)
	start_line(by_staff)
	speaker.say("Проверка связи")
	end_line(by_staff)
	// The radio sends the line only after say() has returned and the counter is down again.
	sleep(3)
	check_marks(listener.heard_near, by_staff, "speech")
	check_marks(listener.heard_on_radio, by_staff, "radio")

/datum/unit_test/room_test/staff_speech_marks/proc/check_whisper(by_staff)
	start_line(by_staff)
	speaker.whisper("Проверка шёпота")
	end_line(by_staff)
	// The radio next to the speaker picks up the whisper, also only afterwards.
	sleep(3)
	check_marks(listener.heard_near, by_staff, "whisper")
	check_marks(listener.heard_on_radio, by_staff, "whisper over the radio")
	check_marks(watcher.shown, by_staff, "whisper seen from afar")

/datum/unit_test/room_test/staff_speech_marks/proc/check_actions(by_staff)
	start_line(by_staff)
	speaker.audible_message("Проверка звука")
	end_line(by_staff)
	check_marks(listener.shown, by_staff, "audible message")

	start_line(by_staff)
	speaker.atom_say("Проверка речи предмета")
	end_line(by_staff)
	check_marks(listener.shown, by_staff, "speech of an atom")

	// Who carries a mob passes emotes on to it. Those who see an emote by themselves need a client.
	var/mob/living/carbon/human/staff_speech_test_listener/carried = allocate(/mob/living/carbon/human/staff_speech_test_listener, listener)
	listener.status_flags |= PASSEMOTES
	start_line(by_staff)
	speaker.custom_emote(EMOTE_VISIBLE, "проверяет эмоцию", ignore_cooldowns = TRUE)
	end_line(by_staff)
	listener.status_flags &= ~PASSEMOTES
	check_marks(carried.shown, by_staff, "emote for a carried mob")

	start_line(by_staff)
	var/datum/language/binary = GLOB.all_languages[LANGUAGE_BINARY]
	binary.broadcast(speaker, "Проверка канала")
	end_line(by_staff)
	check_marks(listener.shown, by_staff, "binary channel")

	start_line(by_staff)
	var/list/message_pieces = message_to_multilingual("Проверка наушника")
	speaker.mark_staff_text(message_pieces)
	end_line(by_staff)
	// The headset gets the line only after the counter is down again.
	var/obj/item/radio/headset/headset = allocate(/obj/item/radio/headset, run_loc_floor_bottom_left)
	headset.translate_binary = TRUE
	headset.handle_message_mode(speaker, message_pieces, SPEC_FREQ_NAME)
	check_marks(listener.shown, by_staff, "binary channel of a headset")

	speaker.forget()
	listener.forget()
	var/obj/item/organ/internal/cyberimp/brain/bci/implant = allocate(/obj/item/organ/internal/cyberimp/brain/bci, run_loc_floor_bottom_left)
	implant.owner = speaker
	implant.atom_say("Проверка импланта", confidential = by_staff)
	implant.owner = null
	check_marks(listener.heard_near, by_staff, "brain implant")
	// The radio picks up this line too, and must not take it for one of the next lines.
	sleep(3)

	listener.forget()
	var/obj/machinery/newscaster/newscaster = allocate(/obj/machinery/newscaster, run_loc_floor_bottom_left)
	newscaster.stat = NONE
	newscaster.alert_news("Проверка новостей", confidential = by_staff)
	check_marks(listener.shown, by_staff, "newscaster")

/// Checks a line that vocal cords make anew.
/datum/unit_test/room_test/staff_speech_marks/proc/check_cords()
	var/obj/item/organ/internal/vocal_cords/staff_speech_test/cords = new
	cords.insert(speaker)
	for(var/by_staff in list(TRUE, FALSE))
		start_line(by_staff)
		speaker.say(":~ Проверка связок")
		end_line(by_staff)
		check_marks(listener.heard_near, by_staff, "vocal cords")

/// Checks what repeats a line later: a tape and a parrot.
/datum/unit_test/room_test/staff_speech_marks/proc/check_copies()
	var/obj/item/taperecorder/recorder = allocate(/obj/item/taperecorder, run_loc_floor_bottom_left)
	TEST_ASSERT_NOTNULL(recorder.mytape, "the tape recorder has no tape")
	for(var/by_staff in list(TRUE, FALSE))
		var/list/message_pieces = message_to_multilingual("Проверка записи")
		start_line(by_staff)
		speaker.mark_staff_text(message_pieces)
		end_line(by_staff)
		recorder.recording = TRUE
		recorder.hear_talk(speaker, message_pieces)
		recorder.recording = FALSE
		listener.forget()
		recorder.recorder_say(record_datum = recorder.mytape.storedinfo[length(recorder.mytape.storedinfo)])
		check_marks(listener.shown, by_staff, "tape")

	var/mob/living/simple_animal/parrot/parrot = allocate(/mob/living/simple_animal/parrot, run_loc_floor_bottom_left)
	parrot.speak_chance = 0 // Its own lines would be counted with those of the checks
	parrot.parrot_hear("Фраза игрока", FALSE)
	parrot.parrot_hear("Фраза администратора", TRUE)
	for(var/by_staff in list(TRUE, FALSE))
		listener.forget()
		parrot.say(by_staff ? "Фраза администратора" : "Фраза игрока")
		// The radio picks up the line only afterwards.
		sleep(3)
		check_marks(listener.heard_near, by_staff, "parrot")
		check_marks(listener.heard_on_radio, by_staff, "parrot over the radio")
	TEST_ASSERT_EQUAL(parrot.staff_speech, 0, "a phrase of staff marks all that the parrot says")

/// Checks laws that a silicon states, by itself or because staff make it. While it waits between two of them its player can speak.
/datum/unit_test/room_test/staff_speech_marks/proc/check_laws()
	var/mob/living/silicon/robot/robot = allocate(/mob/living/silicon/robot, run_loc_floor_bottom_left)
	robot.lawchannel = "State" // Aloud, not over the radio
	var/datum/ui_module/law_manager/manager = allocate(/datum/ui_module/law_manager, robot)
	var/datum/ai_laws/laws = allocate(/datum/ai_laws)
	laws.add_inherent_law("Проверка закона")
	for(var/by_staff in list(TRUE, FALSE))
		listener.forget()
		INVOKE_ASYNC(manager, TYPE_PROC_REF(/datum/ui_module/law_manager, state_laws), laws, by_staff ? speaker : robot)
		TEST_ASSERT_EQUAL(robot.staff_speech, 0, "what a silicon says between two laws counts as written by staff")
		// It waits a second after the heading and after the law.
		sleep(2.5 SECONDS)
		TEST_ASSERT_EQUAL(length(listener.heard_near), 2, "the heading and the law were not both heard")
		check_marks(listener.heard_near, by_staff, "stated law")

/// A parrot picks what it says from `speak`, which can still hold a phrase that has left the list it was learnt in. A phrase of staff keeps its mark there
/datum/unit_test/room_test/parrot_old_phrase/Run()
	var/mob/living/carbon/human/staff_speech_test_listener/listener = allocate(/mob/living/carbon/human/staff_speech_test_listener, run_loc_floor_bottom_left)
	var/mob/living/simple_animal/parrot/parrot = allocate(/mob/living/simple_animal/parrot, run_loc_floor_bottom_left)
	parrot.clean_speak = list("Начальная фраза")
	parrot.parrot_hear("Фраза администратора", TRUE)
	learn_phrase(parrot)
	parrot.update_speak()
	parrot.parrot_hear("Фраза игрока", FALSE)
	learn_phrase(parrot)
	TEST_ASSERT(!("Фраза администратора" in parrot.clean_speak) && ("Фраза администратора" in parrot.speak), "the phrase of staff is not where this test needs it")
	listener.forget()
	parrot.say("Фраза администратора")
	TEST_ASSERT(length(listener.heard_near) && listener.heard_near[1], "an old phrase of staff counts as one of a player")

	parrot.ears = allocate(/obj/item/radio/headset, parrot)
	parrot.available_channels = list(":e")
	parrot.clean_speak = list("Фраза администратора")
	for(var/attempt in 1 to 100) // The key of a channel is put in front by chance
		parrot.update_speak()
		if(parrot.speak[1] != "Фраза администратора")
			break
	TEST_ASSERT_EQUAL(parrot.speak[1], ":e Фраза администратора", "the phrase has no radio key")
	listener.forget()
	parrot.say(parrot.speak[1])
	TEST_ASSERT(length(listener.heard_near) && listener.heard_near[1], "a phrase of staff with a radio key counts as one of a player")

	listener.forget()
	parrot.say("Фраза администратора и слова игрока")
	TEST_ASSERT(length(listener.heard_near) && !listener.heard_near[1], "a line that only contains a phrase of staff counts as written by staff")

	// Who doesn't know the language of an animal hears one of its own phrases instead of the line.
	var/list/message_pieces = list(new /datum/multilingual_say_piece(GLOB.all_languages[LANGUAGE_SKRELL], "Слова игрока"))
	for(var/phrase in list("Фраза администратора", ":e Фраза администратора", "Фраза игрока"))
		parrot.speak = list(phrase)
		var/by_staff = FALSE
		var/heard = listener.combine_message(message_pieces, parrot, by_staff = &by_staff)
		TEST_ASSERT(findtext(heard, phrase), "the listener understood the parrot")
		TEST_ASSERT_EQUAL(by_staff, phrase != "Фраза игрока", "wrong mark of a line that is heard as \"[phrase]\"")

/// An AI that keeps the lines it gets and understands nobody.
/mob/living/silicon/ai/camera_watch_test/staff_speech_test
	/// For each line that `show_message()` got, its text and whether it is confidential.
	var/list/shown = list()

/mob/living/silicon/ai/camera_watch_test/staff_speech_test/show_message(msg, type, alt_msg, alt_type, chat_message_type, avoid_highlighting = FALSE, confidential = FALSE)
	shown += list(list(msg, confidential))
	return ..()

/mob/living/silicon/ai/camera_watch_test/staff_speech_test/say_understands(mob/other, datum/language/speaking = null)
	return FALSE

/// The line of an animal that an AI hears through a hologram carries the mark of the phrase that is in it. What mobs hear by themselves needs a client.
/datum/unit_test/room_test/relayed_parrot_phrase/Run()
	var/mob/living/silicon/ai/camera_watch_test/staff_speech_test/ai = allocate(/mob/living/silicon/ai/camera_watch_test/staff_speech_test, run_loc_floor_bottom_left, null, null, TRUE)
	sleep(0.6 SECONDS) // Its power supply is made half a second later.
	var/mob/living/simple_animal/parrot/parrot = allocate(/mob/living/simple_animal/parrot, run_loc_floor_bottom_left)
	parrot.speak_chance = 0
	parrot.parrot_hear("Фраза администратора", TRUE)
	var/list/message_pieces = list(new /datum/multilingual_say_piece(null, "Слова игрока"))
	for(var/phrase in list("Фраза администратора", "Фраза игрока"))
		parrot.speak = list(phrase)
		ai.shown.Cut()
		ai.relay_speech(parrot, message_pieces, "говорит")
		TEST_ASSERT_EQUAL(length(ai.shown), 1, "the AI didn't get one line")
		TEST_ASSERT(findtext(ai.shown[1][1], phrase), "the AI got another line: [ai.shown[1][1]]")
		TEST_ASSERT_EQUAL(!!ai.shown[1][2], phrase == "Фраза администратора", "wrong mark of the relayed line \"[phrase]\"")

/// Lets the parrot act by itself until it learns the phrase it heard, which happens by chance.
/datum/unit_test/room_test/parrot_old_phrase/proc/learn_phrase(mob/living/simple_animal/parrot/parrot)
	for(var/attempt in 1 to 1000)
		parrot.forceMove(run_loc_floor_bottom_left)
		parrot.handle_automated_movement()
		if(!length(parrot.speech_buffer))
			return
	TEST_FAIL("the parrot learnt nothing")
