/// Checks that the color of a speaker's name in the chat window leaves the color of the text above the speaker's head alone.
/datum/unit_test/speech_color_apart_from_chat_window

/datum/unit_test/speech_color_apart_from_chat_window/Run()
	var/mob/listener = allocate(/mob)
	var/atom/movable/speaker = allocate(/obj/item/pen)

	var/colored_name = listener.colorize_name(speaker, "Speaker")
	TEST_ASSERT(findtext(colored_name, speaker.chat_window_color), "The name in the chat window has no color of its own: [colored_name]")
	TEST_ASSERT_NULL(speaker.chat_color, "The name in the chat window set the color of the text above the head")

	speaker.chat_color = "#abcdef"
	speaker.chat_color_darkened = "#aabbcc"
	speaker.chat_color_name = "Speaker"
	var/other_name = listener.colorize_name(speaker, "Someone else")
	TEST_ASSERT_NOTEQUAL(copytext(colored_name, 1, findtext(colored_name, ">")), copytext(other_name, 1, findtext(other_name, ">")), "Another name kept the old color in the chat window")
	TEST_ASSERT_EQUAL(speaker.chat_color, "#abcdef", "The name in the chat window changed the color of the text above the head")
	TEST_ASSERT_EQUAL(speaker.chat_color_darkened, "#aabbcc", "The name in the chat window changed the darker color of the text above the head")
	TEST_ASSERT_EQUAL(speaker.chat_color_name, "Speaker", "The name in the chat window changed the name that the color above the head is for")

	speaker.chat_window_color = "#123456"
	TEST_ASSERT(findtext(listener.colorize_name(speaker, "Someone else"), "#123456"), "The color of the same name was made again")
