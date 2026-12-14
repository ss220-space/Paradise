/mob/living/silicon/pai/say(message, verb = "говор[PLUR_IT_YAT(src)]", sanitize = TRUE, ignore_speech_problems = FALSE, ignore_atmospherics = FALSE, ignore_languages = FALSE, ignore_emotes = FALSE)
	if(QDELETED(src) || stat == DEAD)
		return
	if(silence_time)
		to_chat(src, span_warning("Коммуникационные цепи всё ещё перегружены!"))
		return
	return ..(message)

/mob/living/silicon/pai/get_whisper_loc()
	if(loc == card)			// currently in its card?
		var/atom/movable/whisper_loc = card
		if(is_pda(card.loc) || istype(card.loc, /obj/item/modular_computer/pda))
			whisper_loc = card.loc
		if(isliving(whisper_loc.loc))
			return whisper_loc.loc	// allow a pai being held or in pocket to whisper
		else
			return whisper_loc		// allow a pai in its card to whisper
	return ..()

