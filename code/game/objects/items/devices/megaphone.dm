/obj/item/megaphone
	name = "megaphone"
	desc = "A device used to project your voice. Loudly."
	icon = 'icons/obj/device.dmi'
	icon_state = "megaphone"
	item_state = "megaphone"
	w_class = WEIGHT_CLASS_SMALL
	flags = CONDUCT

	var/spamcheck = 0
	var/insults = 0
	var/span = ""
	var/list/insultmsg = list("ИДИТЕ НАХУЙ!", "Я АГЕНТ \"Синдиката\"!", "СБ, ЗАСТРЕЛИТЕ МЕНЯ НЕМЕДЛЕННО!", "У МЕНЯ БОМБА!", "КАПИТАН ГАНДОН!", "ЗА Синдикат!")

/obj/item/megaphone/attack_self(mob/living/user)
	if(check_mute(user.ckey, MUTE_IC))
		to_chat(src, span_warning("You cannot speak in IC (muted)."), confidential = TRUE)
		return
	if(!ishuman(user))
		to_chat(user, span_warning("You don't know how to use this!"))
		return
	if(!user.can_speak())
		to_chat(user, span_warning("You find yourself unable to speak at all."))
		return
	if(ishuman(user))
		var/mob/living/carbon/human/abductor/H = user
		if(isabductor(H))
			to_chat(user, span_warning("Megaphones can't project psionic communication!"))
			return
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H?.mind && HAS_MIND_TRAIT(H, TRAIT_MIMING))
			to_chat(user, span_warning("Your vow of silence prevents you from speaking."))
			return
		if(HAS_TRAIT(H, TRAIT_COMIC) || H.get_int_organ(/obj/item/organ/internal/cyberimp/brain/clown_voice))
			span = "sans"
	if(spamcheck)
		to_chat(user, span_warning("\The [src] needs to recharge!"))
		return

	var/message = tgui_input_text(user, "Shout a message:", "Megaphone")
	if(!message)
		return
	message = sanitize(copytext_char(message, 1, MAX_MESSAGE_LEN))
	if(!message)
		return
	message = capitalize(message)
	var/list/message_pieces = message_to_multilingual(message)
	user.handle_speech_problems(message_pieces)
	message = multilingual_to_message(message_pieces)
	if(loc == user && !user.incapacitated)
		if(obj_flags & EMAGGED)
			if(insults)
				saymsg(user, pick(insultmsg))
				insults--
			else
				to_chat(user, span_warning("*BZZZZzzzzzt*"))
		else
			if(span)
				message = "<span class='[span]'>[message]</span>"
			saymsg(user, message)

		spamcheck = 1
		spawn(20)
			spamcheck = 0

/obj/item/megaphone/proc/saymsg(mob/living/user, message)
	add_say_logs(user, message, language = "Megaphone")
	var/message_tts = message
	message = replace_characters(message, list("+"))
	audible_message(span_gamesay("[span_name("[user.GetVoice()]")] [user.GetAltName()] broadcasts, [span_reallybig("\"[message]\"")]"), hearing_distance = 14)
	for(var/obj/O in range(14, get_turf(src)))
		O.hear_talk(user, message_to_multilingual(span_reallybig("[message]")))

	for(var/mob/M in get_hearers_in_view(7, src))
		if((M.client?.prefs.toggles2 & PREFTOGGLE_2_RUNECHAT) && !HAS_TRAIT(M, TRAIT_DEAF) && M.stat != UNCONSCIOUS)
			M.create_chat_message(user, message, list("yell"))
		var/effect = SOUND_EFFECT_MEGAPHONE
		if(isrobot(user))
			effect = SOUND_EFFECT_MEGAPHONE_ROBOT
		INVOKE_ASYNC(GLOBAL_PROC, /proc/tts_cast, user, M, message_tts, user.tts_seed, FALSE, effect)
		//log_debug("megaphone.saymsg(): [message]")

/obj/item/megaphone/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	insults = rand(1, 3)//to prevent dickflooding
	if(user)
		to_chat(user, span_warning("You overload \the [src]'s voice synthesizer."))
	return TRUE
