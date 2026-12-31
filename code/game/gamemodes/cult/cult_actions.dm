/datum/action/innate/cult
	button_icon = 'icons/mob/actions/actions_cult.dmi'
	background_icon_state = "bg_cult"
	check_flags = AB_CHECK_HANDS_BLOCKED|AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED|AB_TRANSFER_MIND
	buttontooltipstyle = "cult"

/datum/action/innate/cult/IsAvailable(feedback = FALSE)
	if(!iscultist(owner))
		return FALSE
	return ..()

//Comms
/datum/action/innate/cult/comm
	name = "Communion"
	desc = "Whispered words that all cultists can hear.<br><b>Warning:</b>Nearby non-cultists can still hear you."
	button_icon_state = "cult_comms"
	check_flags = AB_CHECK_CONSCIOUS|AB_TRANSFER_MIND

/datum/action/innate/cult/comm/Activate()
	var/input = tgui_input_text(usr, "Please choose a message to tell to the other acolytes.", "Voice of Blood")
	if(!input || !IsAvailable())
		return
	cultist_commune(usr, input)
	return

/datum/action/innate/cult/comm/proc/cultist_commune(mob/living/user, message)
	if(!user || !message)
		return
	var/confidential = user.is_staff_speech()
	if(!user.can_speak())
		to_chat(user, span_warning("You can't speak!"))
		return

	if(HAS_TRAIT(user, TRAIT_MUTE) ||HAS_MIND_TRAIT(user, TRAIT_MIMING)) //Under vow of silence/mute?
		user.visible_message(
			span_notice("[user] appears to whisper to themselves."),
			span_notice("You begin to whisper to yourself.")
		) //Make them do *something* abnormal.
		sleep(10)
	else
		user.whisper("O bidai nabora se[pick("'","`")]sma!") // Otherwise book club sayings.
		sleep(10)
		user.whisper(message) // And whisper the actual message

	var/my_message
	if(istype(user, /mob/living/simple_animal/demon/slaughter/cult)) //Harbringers of the Slaughter
		my_message = span_cultlarge("<b>Harbringer of the Slaughter:</b> [message]")
	else
		my_message = span_cultspeech("<b>[(isconstruct(user) ? "Construct" : isshade(user) ? "" : "Acolyte")] [user.real_name]:</b> [message]")
	for(var/mob/M in GLOB.player_list)
		if(iscultist(M))
			to_chat(M, my_message, confidential = confidential)
		else if((M in GLOB.dead_mob_list) && !isnewplayer(M))
			to_chat(M, span_cultspeech(" <a href='byond://?src=[M.UID()];follow=[user.UID()]'>(F)</a> [my_message] "), confidential = confidential)

	add_say_logs(user, message, language = "CULT")

/datum/action/innate/cult/comm/spirit
	name = "Spiritual Communion"
	desc = "Conveys a message from the spirit realm that all cultists can hear."
	allow_observer_click = TRUE

/datum/action/innate/cult/comm/spirit/IsAvailable(feedback = FALSE)
	return TRUE

/datum/action/innate/cult/comm/spirit/cultist_commune(mob/living/user, message)
	var/my_message
	if(!message)
		return
	var/confidential = user.is_staff_speech()
	my_message = span_cultlarge("The [user.name]: [message]")
	for(var/mob/M in GLOB.player_list)
		if(iscultist(M))
			to_chat(M, my_message, confidential = confidential)
		else if((M in GLOB.dead_mob_list) && !isnewplayer(M))
			to_chat(M, span_cultspeech(" <a href='byond://?src=[M.UID()];follow=[user.UID()]'>(F)</a> [my_message] "), confidential = confidential)

//Objectives
/datum/action/innate/cult/check_progress
	name = "Study the Veil"
	button_icon_state = "tome"
	desc = "Check your cult's current progress and objective."
	check_flags = AB_CHECK_CONSCIOUS|AB_TRANSFER_MIND
	allow_observer_click = TRUE

/datum/action/innate/cult/check_progress/New()
	if(SSticker.mode)
		button_icon_state = SSticker.cultdat.tome_icon
	..()

/datum/action/innate/cult/check_progress/IsAvailable(feedback = FALSE)
	if(iscultist(owner) || isobserver(owner))
		return TRUE
	return FALSE

/datum/action/innate/cult/check_progress/Activate()
	if(!IsAvailable())
		return
	if(SSticker?.mode)
		SSticker.mode.cult_objs.study(usr, TRUE)
	else
		to_chat(usr, span_cultitalic("You fail to study the Veil. (This should never happen, adminhelp and/or yell at a coder)"))

//Draw rune
/datum/action/innate/cult/use_dagger
	name = "Draw Blood Rune"
	desc = "Use the ritual dagger to create a powerful blood rune"
	button_icon_state = "blood_dagger"

/datum/action/innate/cult/use_dagger/Grant()
	if(SSticker.mode)
		button_icon_state = SSticker.cultdat.dagger_icon
	..()

//TODO vakons actions: later
// /datum/action/innate/cult/use_dagger/override_location()
// 	button.ordered = FALSE
// 	button.screen_loc = "6:157,4:-2"
// 	button.moved = "6:157,4:-2"

/datum/action/innate/cult/use_dagger/Activate()
	var/obj/item/melee/cultblade/dagger/dagger
	for(var/obj/item/I in owner.contents)
		if(isstorage(I))
			for(var/obj/item/SI in I.contents)
				if(istype(SI, /obj/item/melee/cultblade/dagger))
					dagger = SI
					break
		else if(istype(I, /obj/item/melee/cultblade/dagger))
			dagger = I
			break

	if(dagger)
		if(!dagger.remove_item_from_storage(owner))
			owner.drop_item_ground(dagger)
		owner.put_in_hands(dagger)
		dagger.attack_self(owner)
	else
		to_chat(usr, span_cultitalic("You do not seem to carry a ritual dagger to draw a rune with. If you need a new one, prepare and use the Summon Dagger spell."))
