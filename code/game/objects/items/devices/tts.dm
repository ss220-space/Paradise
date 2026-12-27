/obj/item/ttsdevice
	name = "TTS device"
	desc = "Небольшое устройство с клавиатурой. Всё, что вводится с клавиатуры, воспроизводится через динамик."
	icon = 'icons/obj/device.dmi'
	icon_state = "gangtool-purple"
	w_class = WEIGHT_CLASS_SMALL
	materials = list(MAT_METAL=200)
	tts_seed = "Xenia"

/obj/item/ttsdevice/get_ru_names()
	 return alist(
		NOMINATIVE = "устройство преобразования текста в речь",
		GENITIVE = "устройства преобразования текста в речь",
		DATIVE = "устройству преобразования текста в речь",
		ACCUSATIVE = "устройство преобразования текста в речь",
		INSTRUMENTAL = "устройством преобразования текста в речь",
		PREPOSITIONAL = "устройстве преобразования текста в речь",
	)

/obj/item/ttsdevice/Initialize(mapload)
	. = ..()
	desc = "A small device with a keyboard attached. Anything entered on the keyboard is played out the speaker. \n[span_notice("Alt-click the device to make it beep.")] \n<span class='notice'>Ctrl-click to name the device."

/obj/item/ttsdevice/attack_self(mob/user)
	if(HAS_TRAIT(user.mind, TRAIT_MIMING))
		user.visible_message("Ваш обет молчания запрещает вам использовать подобное!")
		return

	visible_message("[user] starts typing on [src].", "You begin typing on [src].", "You hear faint, continuous mechanical clicking noises.")
	playsound(src, SFX_TERMINAL_TYPE, 50, TRUE)
	var/input = tgui_input_text(user, "What would you like the device to say?", , "", max_length = 500)
	if(!src.Adjacent(user) || QDELETED(src))
		return

	if(!input)
		visible_message("[user] stops typing on [src].", "You stop typing on [src].", "You hear the clicking noises stop.")
		playsound(src, SFX_TERMINAL_TYPE, 50, TRUE)
		return
	atom_say(input)
	add_say_logs(user, input, language = "TTS")

/obj/item/ttsdevice/click_alt(mob/living/user)
	var/noisechoice = tgui_input_list(user, "What noise would you like to make?", "Robot Noises", list("Beep", "Buzz", "Ping"))
	if(!noisechoice || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return CLICK_ACTION_BLOCKING
	switch(noisechoice)
		if("Beep")
			user.visible_message(span_notice("[user] has made their TTS beep!"), "You make your TTS beep!")
			playsound(user, 'sound/machines/twobeep.ogg', 50, TRUE, -1)
		if("Buzz")
			user.visible_message(span_notice("[user] has made their TTS buzz!"), "You make your TTS buzz!")
			playsound(user, 'sound/machines/buzz-sigh.ogg', 50, TRUE, -1)
		if("Ping")
			user.visible_message(span_notice("[user] has made their TTS ping!"), "You make your TTS ping!")
			playsound(user, 'sound/machines/ping.ogg', 50, TRUE, -1)
	return CLICK_ACTION_SUCCESS

/obj/item/ttsdevice/CtrlClick(mob/living/user)
	if(!Adjacent(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	var/new_name = tgui_input_text(user, "Name your Text-to-Speech device: \nThis matters for displaying it in the chat bar:", "TTS Device")
	if(!new_name || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	new_name = reject_bad_name(new_name)
	name = "[new_name]’s [initial(name)]"
	change_voice(user)
