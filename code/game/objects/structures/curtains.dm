#define SHOWER_OPEN_LAYER OBJ_LAYER + 0.4
#define SHOWER_CLOSED_LAYER MOB_LAYER + 0.1

/obj/structure/curtain
	icon = 'icons/obj/curtain.dmi'
	name = "curtain"
	icon_state = "closed"
	layer = SHOWER_CLOSED_LAYER
	opacity = TRUE

/obj/structure/curtain/open
	icon_state = "open"
	layer = SHOWER_OPEN_LAYER
	opacity = FALSE

/obj/structure/curtain/attack_hand(mob/user)
	playsound(get_turf(loc), SFX_RUSTLE, 15, TRUE, -5)
	toggle()
	..()

/obj/structure/curtain/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			if(damage_amount)
				playsound(src.loc, 'sound/weapons/slash.ogg', 80, TRUE)
			else
				playsound(loc, 'sound/weapons/tap.ogg', 50, TRUE)
		if(BURN)
			playsound(loc, 'sound/items/welder.ogg', 80, TRUE)

/obj/structure/curtain/proc/toggle()
	set_opacity(!opacity)
	layer = opacity ? SHOWER_CLOSED_LAYER : SHOWER_OPEN_LAYER
	update_icon(UPDATE_ICON_STATE)

/obj/structure/curtain/update_icon_state()
	icon_state = opacity ? "closed" : "open"

/obj/structure/curtain/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(iscrayon(I))
		add_fingerprint(user)
		var/new_color = tgui_input_color(user, "Выберите цвет")
		if(isnull(new_color))
			return ATTACK_CHAIN_PROCEED
		color = new_color
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/structure/curtain/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_start_check(src, user, 0))
		return
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(anchored)
		user.visible_message(span_warning("[user] откручива[PLUR_ET_YUT(user)] крепления занавески."), span_notice("Вы начинаете откручивать крепления занавески..."), "Слышен шелест.")
		if(I.use_tool(src, user, 5 SECONDS * construction_mod, volume = I.tool_volume) && anchored)
			set_anchored(FALSE)
			to_chat(user, span_notice("Вы откручиваете крепления занавески."))
	else
		user.visible_message(span_warning("[user] прикручива[PLUR_ET_YUT(user)] крепления занавески к полу."), span_notice("Вы начинаете прикручивать крепления занавески к полу..."), "Слышен шелест.")
		if(I.use_tool(src, user, 5 SECONDS * construction_mod, volume = I.tool_volume) && !anchored)
			set_anchored(TRUE)
			to_chat(user, span_notice("Вы прикручиваете крепления занавески к полу."))

/obj/structure/curtain/wirecutter_act(mob/user, obj/item/I)
	if(anchored)
		return
	. = TRUE
	if(!I.tool_start_check(src, user, 0))
		return
	WIRECUTTER_ATTEMPT_DISMANTLE_MESSAGE
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(I.use_tool(src, user, 5 SECONDS * construction_mod, volume = I.tool_volume))
		WIRECUTTER_DISMANTLE_SUCCESS_MESSAGE
		deconstruct()

/obj/structure/curtain/deconstruct(disassembled = TRUE)
	new /obj/item/stack/sheet/cloth(loc, 2)
	new /obj/item/stack/sheet/plastic(loc, 1)
	new /obj/item/stack/rods(loc, 1)
	qdel(src)

/obj/structure/curtain/black
	name = "black curtain"
	color = "#222222"

/obj/structure/curtain/medical
	name = "plastic curtain"
	color = "#B8F5E3"
	alpha = 200

/obj/structure/curtain/open/shower
	name = "shower curtain"
	gender = FEMALE
	color = "#ACD1E9"
	alpha = 200

/obj/structure/curtain/open/shower/get_ru_names()
	return alist(
		NOMINATIVE = "занавеска для душа",
		GENITIVE = "занавески для душа",
		DATIVE = "занавеске для душа",
		ACCUSATIVE = "занавеску для душа",
		INSTRUMENTAL = "занавеской для душа",
		PREPOSITIONAL = "занавеске для душа",
	)

/obj/structure/curtain/open/shower/anchored
	anchored = TRUE

/obj/structure/curtain/open/shower/engineering
	color = "#FFA500"

/obj/structure/curtain/open/shower/security
	color = "#AA0000"

/obj/structure/curtain/open/shower/centcom
	color = "#000066"

#undef SHOWER_OPEN_LAYER
#undef SHOWER_CLOSED_LAYER
