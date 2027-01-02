/obj/item/assembly/voice
	name = "voice analyzer"
	desc = "Небольшое электронное устройство, способное записывать образец голоса и отправлять сигнал при его повторении."
	icon_state = "voice"
	materials = list(MAT_METAL=500, MAT_GLASS=50)
	var/listening = FALSE
	var/recorded = null	//the activation message
	var/recorded_type = 0 // 0 for say, 1 for emote
	var/only_noice = FALSE

	bomb_name = "voice-activated bomb"

/obj/item/assembly/voice/get_ru_names()
	return alist(
		NOMINATIVE = "анализатор голоса",
		GENITIVE = "анализатора голоса",
		DATIVE = "анализатору голоса",
		ACCUSATIVE = "анализатор голоса",
		INSTRUMENTAL = "анализатором голоса",
		PREPOSITIONAL = "анализаторе голоса",
	)

/obj/item/assembly/voice/Initialize(mapload)
	. = ..()
	become_hearing_sensitive(ROUNDSTART_TRAIT)

/obj/item/assembly/voice/Destroy()
	lose_hearing_sensitivity(ROUNDSTART_TRAIT)
	. = ..()

/obj/item/assembly/voice/examine(mob/user)
	. = ..()
	if(recorded || listening)
		. += span_notice("A meter on it flickers with every nearby sound.")
	else
		. += span_notice("It is deactivated.")

/obj/item/assembly/voice/hear_talk(mob/living/M, list/message_pieces)
	if(only_noice)
		return

	. = ..()
	hear_input(M, multilingual_to_message(message_pieces), 0, has_staff_text(message_pieces))

/obj/item/assembly/voice/hear_message(mob/living/M, msg)
	hear_input(M, msg, 1, M?.is_staff_speech())

/**
 * Records what is heard as the activation message, or compares it with that.
 *
 * Arguments:
 * * M - Who is heard
 * * msg - What is heard
 * * type - 0 for speech, 1 for an audible emote
 * * by_staff - TRUE if a staff member wrote it
 */
/obj/item/assembly/voice/proc/hear_input(mob/living/M, msg, type, by_staff = FALSE)
	if(!isliving(M))
		return

	var/turf/T = get_turf(src) // Otherwise it won't work in hand
	if(listening)
		if(findtext(msg, "</span>"))
			recorded = strip_html_properly(msg)
		else
			recorded = msg
		recorded = msg
		recorded_type = type
		listening = FALSE
		if(by_staff)
			T.staff_speech++
		T.audible_message("[get_examine_icon(hearers(T))] beeps, \"Activation message is [type ? "the sound when one [recorded]" : "'[recorded]'."]\"")
		if(by_staff)
			T.staff_speech--
	else if(findtext(msg, recorded) && type == recorded_type)
		T.visible_message(span_warning("[get_examine_icon(viewers(T))] beeps!"))
		pulse(0, M)

/obj/item/assembly/voice/activate()
	return // previously this toggled listning when not in a holder, that's a little silly.  It was only called in attack_self that way.

/obj/item/assembly/voice/attack_self(mob/user)
	if(!user || !secured)
		return FALSE

	listening = !listening
	var/turf/T = get_turf(src)
	T.audible_message("[get_examine_icon(hearers(T))] beeps, \"[listening ? "Now" : "No longer"] recording input.\"")
	return TRUE

/obj/item/assembly/voice/toggle_secure()
	. = ..()
	listening = FALSE

/obj/item/assembly/voice/noise
	name = "noise sensor"
	desc = "Простой датчик шума, который срабатывает не только на речь, но и на вокализацию."
	materials = list(MAT_METAL=100, MAT_GLASS=10)
	bomb_name = "noise-activated bomb"
	only_noice = TRUE

/obj/item/assembly/voice/noise/get_ru_names()
	return alist(
		NOMINATIVE = "анализатор шума",
		GENITIVE = "анализатора шума",
		DATIVE = "анализатору шума",
		ACCUSATIVE = "анализатор шума",
		INSTRUMENTAL = "анализатором шума",
		PREPOSITIONAL = "анализаторе шума",
	)

/obj/item/assembly/voice/noise/attack_self(mob/user)
	return

/obj/item/assembly/voice/noise/examine(mob/user)
	. = ..()
	. += span_notice("It does not appear to have any controls.")

/obj/item/assembly/voice/noise/hear_message(mob/living/M, msg)
	pulse(0, M)
	var/turf/T = get_turf(src)  //otherwise it won't work in hand
	T.visible_message(span_warning("[get_examine_icon(viewers(T))] beeps!"))

