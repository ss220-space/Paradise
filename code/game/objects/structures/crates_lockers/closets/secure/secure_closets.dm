#define CLOSET_BREAKOUT_TIME 2 MINUTES

/obj/structure/closet/secure_closet
	name = "secure locker"
	desc = "Стационарный шкафчик с замком, который открывается по ID-карте."
	icon_state = "secure"
	locked = TRUE
	secure = TRUE
	max_integrity = 250
	armor = list(MELEE = 30, BULLET = 50, LASER = 50, ENERGY = 100, BOMB = 0, BIO = 0, FIRE = 80, ACID = 80)
	damage_deflection = 20

/obj/structure/closet/secure_closet/get_ru_names()
	if(initial(name) != /obj/structure/closet/secure_closet::name)
		return alist()
	return alist(
		NOMINATIVE = "защищённый шкафчик",
		GENITIVE = "защищённого шкафчика",
		DATIVE = "защищённому шкафчику",
		ACCUSATIVE = "защищённый шкафчик",
		INSTRUMENTAL = "защищённым шкафчиком",
		PREPOSITIONAL = "защищённом шкафчике",
	)

/obj/structure/closet/secure_closet/can_open()
	if(locked)
		return FALSE
	return ..()

/obj/structure/closet/secure_closet/close()
	. = ..()
	if(. && broken)
		update_icon()

/obj/structure/closet/secure_closet/emp_act(severity)
	. = ..()
	for(var/obj/object in src)
		object.emp_act(severity)

	if(broken || opened)
		return

	if(prob(50 / severity))
		locked = !locked
		playsound(loc, SFX_SPARKS, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		flick_overlay_view(mutable_appearance(icon, overlay_sparking), sparking_duration)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_icon)), sparking_duration)

	if(prob(20 / severity))
		if(locked)
			req_access = list()
			req_access += pick(get_all_accesses())
			return
		open()

/obj/structure/closet/secure_closet/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(broken)
		return FALSE
	broken = TRUE
	locked = FALSE
	playsound(loc, SFX_SPARKS, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	flick_overlay_view(mutable_appearance(icon, overlay_sparking), sparking_duration)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_appearance), UPDATE_ICON|UPDATE_DESC), sparking_duration)
	if(user)
		to_chat(user, span_notice("Вы ломаете замок [declent_ru(GENITIVE)]."))
	return TRUE

/obj/structure/closet/secure_closet/click_alt(mob/user)
	togglelock(user)
	return CLICK_ACTION_SUCCESS

/obj/structure/closet/secure_closet/update_overlays()
	. = ..()

	if(opened)
		return .

	if(overlay_locker)
		. += mutable_appearance(icon, overlay_locker, CLOSET_OLAY_LAYER_LOCK_FRAME)

	if(broken)
		return .

	if(locked)
		. += mutable_appearance(icon, overlay_locked, CLOSET_OLAY_LAYER_LOCK_INDICATOR)
	else
		. += mutable_appearance(icon, overlay_unlocked, CLOSET_OLAY_LAYER_LOCK_INDICATOR)

/obj/structure/closet/secure_closet/update_desc(updates = ALL)
	. = ..()
	if(broken)
		desc = "Похоже, замок сломан."
	else
		desc = initial(desc)

/obj/structure/closet/secure_closet/screwdriver_act(mob/living/user, obj/item/I)
	. = ..()
	if(locked && broken == 0 && user.a_intent != INTENT_HARM) // Stage one
		to_chat(user, span_notice("Вы начинаете откручивать панель замка [declent_ru(GENITIVE)]..."))
		CALCULATE_SKILL_MOD(user, LOCKPICK_SPEED_MOD, lockpick_mod)
		if(I.use_tool(src, user, 16 SECONDS * lockpick_mod, volume = I.tool_volume))
			if(prob(95)) // EZ
				to_chat(user, span_notice("Вы успешно открутили и сняли панель с замка [declent_ru(GENITIVE)]!"))
				desc += " Панель управления снята."
				broken = 3
				update_icon()
			else // Bad day)
				var/mob/living/carbon/human/H = user
				var/obj/item/organ/external/affecting = H.get_organ(user.r_hand == I ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
				user.apply_damage(5, BRUTE , affecting)
				user.emote("scream")
				to_chat(user, span_warning("Проклятье! [I] сорвалась и повредила [affecting.name]!"))
		return TRUE

/obj/structure/closet/secure_closet/wirecutter_act(mob/living/user, obj/item/I)
	. = ..()
	if(locked && broken == 3 && user.a_intent != INTENT_HARM) // Stage two
		to_chat(user, span_notice("Вы начинаете подготавливать провода панели [declent_ru(GENITIVE)]..."))
		CALCULATE_SKILL_MOD(user, LOCKPICK_SPEED_MOD, lockpick_mod)
		if(I.use_tool(src, user, 16 SECONDS * lockpick_mod, volume = I.tool_volume))
			CALCULATE_SKILL_MOD(user, LOCKPICK_POSITIVE_CHANCE_MOD, prob_mod)
			if(prob(80 * prob_mod)) // Good hacker!
				to_chat(user, span_notice("Вы успешно подготовили провода панели замка [declent_ru(GENITIVE)]!"))
				desc += " Провода отключены и торчат наружу."
				broken = 2
			else // woopsy
				to_chat(user, span_warning("Черт! Не тот провод!"))
				do_sparks(5, TRUE, src)
				electrocute_mob(user, get_area(src), src, 0.5, TRUE)
		return TRUE

/obj/structure/closet/secure_closet/multitool_act(mob/living/user, obj/item/I)
	. = ..()
	if(locked && broken == 2 && user.a_intent != INTENT_HARM) // Stage three
		to_chat(user, span_notice("Вы начинаете подключать провода панели замка [declent_ru(GENITIVE)] к [I.declent_ru(DATIVE)]..."))
		CALCULATE_SKILL_MOD(user, LOCKPICK_SPEED_MOD, lockpick_mod)
		if(I.use_tool(src, user, 16 SECONDS * lockpick_mod, volume = I.tool_volume))
			CALCULATE_SKILL_MOD(user, LOCKPICK_POSITIVE_CHANCE_MOD, prob_mod)
			if(prob(80 * prob_mod)) // Good hacker!
				desc += " Замок отключен."
				broken = 0 // Can be emagged
				emag_act(user)
			else // woopsy
				to_chat(user, span_warning("Черт! Не тот провод!"))
				do_sparks(5, TRUE, src)
				electrocute_mob(user, get_area(src), src, 0.5, TRUE)
		return TRUE

#undef CLOSET_BREAKOUT_TIME
