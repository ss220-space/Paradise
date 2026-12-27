//Cleanbot
/mob/living/simple_animal/bot/cleanbot
	name = "Cleanbot"
	desc = "Маленький робот-уборщик. Он выглядит таким увлечённым!"
	icon_state = "cleanbot"
	density = FALSE
	health = 25
	maxHealth = 25
	radio_channel = SRV_FREQ_NAME //Service
	bot_filter = RADIO_CLEANBOT
	bot_type = CLEAN_BOT
	model = "Cleanbot"
	bot_purpose = "найти грязь и мусор и избавиться от них"
	bot_core_type = /obj/machinery/bot_core/cleanbot
	window_id = "autoclean"
	window_name = "Автоматическая Уборочная Единица v1.1"
	pass_flags = PASSMOB|PASSFLAPS
	path_image_color = "#993299"

	///Mask color defines what color cleanbot's chassis will be. Format: "#RRGGBB"
	var/mask_color = null
	var/blood = TRUE
	var/list/target_types = list()
	/// The dirt, or the turf with a puddle, the bot goes to
	var/atom/target
	var/max_targets = 50 //Maximum number of targets a cleanbot can ignore.
	var/oldloc = null
	var/closest_dist
	var/closest_loc
	var/failed_steps
	var/next_dest
	var/next_dest_loc

/mob/living/simple_animal/bot/cleanbot/get_ru_names()
	return alist(
		NOMINATIVE = "чистобот",
		GENITIVE = "чистобота",
		DATIVE = "чистоботу",
		ACCUSATIVE = "чистобота",
		INSTRUMENTAL = "чистоботом",
		PREPOSITIONAL = "чистоботе",
	)

/mob/living/simple_animal/bot/cleanbot/Initialize(mapload)
	. = ..()

	get_targets()

	var/datum/job/service/janitor/J = new/datum/job/service/janitor
	access_card.access += J.get_access()
	prev_access = access_card.access
	update_icon(UPDATE_OVERLAYS)

/mob/living/simple_animal/bot/cleanbot/update_icon_state()
	return

/mob/living/simple_animal/bot/cleanbot/update_overlays()
	. = ..()

	var/overlay_state
	switch(mode)
		if(BOT_CLEANING)
			overlay_state = "-c"
		if(BOT_IDLE)
			overlay_state = "[on]"

	. += mutable_appearance(icon, "[icon_state][overlay_state]", appearance_flags = RESET_COLOR)

	if(mask_color)
		var/mutable_appearance/mask_overlay = mutable_appearance(icon, "cleanbot_mask", appearance_flags = RESET_COLOR)
		mask_overlay.color = mask_color
		. += mask_overlay

/mob/living/simple_animal/bot/cleanbot/bot_reset()
	..()
	ignore_list.Cut() //Allows the bot to clean targets it previously ignored due to being unreachable.
	target = null
	oldloc = null

/mob/living/simple_animal/bot/cleanbot/set_custom_texts()
	text_hack = "Вы взломали протоколы уборки [declent_ru(GENITIVE)]."
	text_dehack = "Вы восстановили протоколы уборки [declent_ru(GENITIVE)]."
	text_dehack_fail = "[DECLENT_RU_CAP(src, NOMINATIVE)] не отвечает на ваши команды!"

/mob/living/simple_animal/bot/cleanbot/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/toy/crayon/spraycan))
		add_fingerprint(user)
		var/obj/item/toy/crayon/spraycan/can = I
		if(can.capped)
			balloon_alert(user, "баллончик закрыт!")
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		playsound(loc, 'sound/effects/spray.ogg', 20, TRUE)
		balloon_alert(user, "краска нанесена")
		mask_color = can.colour
		update_icon()
		return ATTACK_CHAIN_PROCEED_SUCCESS|ATTACK_CHAIN_NO_AFTERATTACK

	return ..()

/mob/living/simple_animal/bot/cleanbot/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(!. || emagged != 2)
		return .
	if(user)
		to_chat(user, span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] странно жужжит!"))
	return TRUE

/mob/living/simple_animal/bot/cleanbot/process_scan(obj/effect/decal/cleanable/D)
	for(var/T in target_types)
		if(istype(D, T))
			if(locate(src.type) in D.loc)
				return FALSE
			return D

/mob/living/simple_animal/bot/cleanbot/handle_automated_action()
	if(!..())
		return

	if(mode == BOT_CLEANING)
		return

	if(emagged == 2) //Emag functions
		if(issimulatedturf(loc))
			if(prob(10)) //Wets floors randomly
				var/turf/simulated/T = loc
				T.MakeSlippery(TURF_WET_WATER, 80 SECONDS)

			if(prob(5)) //Spawns foam!
				visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] издаёт громкие булькающие звуки, прежде чем выпустить шлейф пены!"))
				var/datum/effect_system/fluid_spread/foam/s = new()
				s.set_up(range = 3, location = loc)
				s.start()

	else if(prob(5))
		custom_emote(EMOTE_VISIBLE, "бипает и бупает!")

	if(isturf(target) && (target == loc || !wants_puddle(target)))
		target = null
		path = list()
		mode = BOT_IDLE

	if(soak_up() && !target)
		return

	if(!target) //Search for cleanables and puddles it can see.
		target = find_work()

	var/mob/living/simple_animal/bot/cleanbot/otherbot
	if(target)
		otherbot = locate(src.type) in get_turf(target)

	if(otherbot && (src != otherbot) && otherbot.mode == BOT_CLEANING)
		target = null
		path = list()

	if(!target && auto_patrol) //Search for cleanables it can see.
		if(mode == BOT_IDLE || mode == BOT_START_PATROL)
			start_patrol()

		if(mode == BOT_PATROL)
			bot_patrol()

	if(target && loc == get_turf(target))
		start_clean(target)
		path = list()
		target = null

	if(target)
		if(!path || !length(path)) //No path, need a new one
			//Try to produce a path to the target, and ignore airlocks to which it has access.
			path = get_path_to(src, target, max_distance = 30, access = access_card.GetAccess())
			if(!target) //It was dropped while the path was being found.
				path = list()
				return
			if(!bot_move(target))
				add_to_ignore(target)
				target = null
				path = list()
				return
			mode = BOT_MOVING

		else if(!bot_move(target))
			target = null
			mode = BOT_IDLE
			return

	oldloc = loc

/// Dirt the bot can see, or else a turf with a puddle
/mob/living/simple_animal/bot/cleanbot/proc/find_work()
	RETURN_TYPE(/atom)
	var/turf/puddle
	for(var/atom/thing as anything in shuffle(view(DEFAULT_SCAN_RANGE, src)))
		if(istype(thing, /obj/effect/decal/cleanable))
			if(!(thing.UID() in ignore_list) && process_scan(thing))
				return thing
		else if(!puddle && wants_puddle(thing) && !(thing.UID() in ignore_list) && !(locate(type) in thing))
			puddle = thing
	return puddle

/// Whether a turf has a puddle for the bot to take up. An emagged bot leaves them alone.
/mob/living/simple_animal/bot/cleanbot/proc/wants_puddle(turf/simulated/place)
	return emagged != 2 && istype(place) && place.get_floor_water() >= WET_FLOOR_PUDDLE_LITRES

/mob/living/simple_animal/bot/cleanbot/stays_ignored(atom/subject)
	return ..() && (!isturf(subject) || wants_puddle(subject))

/// Takes water off the floor under the bot, for good. Returns whether there is more than a damp floor left to do here.
/mob/living/simple_animal/bot/cleanbot/proc/soak_up()
	var/turf/simulated/place = loc
	if(emagged == 2 || !istype(place) || place.get_floor_water() <= WET_FLOOR_DAMP_LITRES)
		return FALSE
	place.take_floor_water(WET_FLOOR_STEP_LITRES)
	playsound(src, 'sound/effects/slosh.ogg', 10, TRUE)
	return place.get_floor_water() > WET_FLOOR_DAMP_LITRES

/mob/living/simple_animal/bot/cleanbot/proc/get_targets()
	target_types = new/list()

	target_types += /obj/effect/decal/cleanable/blood/oil
	target_types += /obj/effect/decal/cleanable/vomit
	target_types += /obj/effect/decal/cleanable/blood/gibs/robot
	target_types += /obj/effect/decal/cleanable/crayon
	target_types += /obj/effect/decal/cleanable/liquid_fuel
	target_types += /obj/effect/decal/cleanable/molten_object
	target_types += /obj/effect/decal/cleanable/tomato_smudge
	target_types += /obj/effect/decal/cleanable/egg_smudge
	target_types += /obj/effect/decal/cleanable/pie_smudge
	target_types += /obj/effect/decal/cleanable/flour
	target_types += /obj/effect/decal/cleanable/ash
	target_types += /obj/effect/decal/cleanable/greenglow
	target_types += /obj/effect/decal/cleanable/dirt
	target_types += /obj/effect/decal/cleanable/blood/paint

	if(blood)
		target_types += /obj/effect/decal/cleanable/blood/xeno/
		target_types += /obj/effect/decal/cleanable/blood/gibs/xeno
		target_types += /obj/effect/decal/cleanable/blood/
		target_types += /obj/effect/decal/cleanable/blood/gibs/
		target_types += /obj/effect/decal/cleanable/blood/tracks
		target_types += /obj/effect/decal/cleanable/dirt
		target_types += /obj/effect/decal/cleanable/trail_holder

/mob/living/simple_animal/bot/cleanbot/proc/start_clean(obj/effect/decal/cleanable/target)
	set_anchored(TRUE)
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] начинает очищать [target]."))
	mode = BOT_CLEANING
	update_icon()
	addtimer(CALLBACK(src, PROC_REF(do_clean), target), 5 SECONDS)

/mob/living/simple_animal/bot/cleanbot/proc/do_clean(obj/effect/decal/cleanable/target)
	if(QDELETED(src))
		return
	if(mode == BOT_CLEANING)
		QDEL_NULL(target)
		set_anchored(FALSE)
	mode = BOT_IDLE
	update_icon()

/mob/living/simple_animal/bot/cleanbot/explode()
	on = FALSE
	visible_message(span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] разлетается на части!"))
	var/turf/Tsec = get_turf(src)
	new /obj/item/reagent_containers/cup/bucket(Tsec)
	new /obj/item/assembly/prox_sensor(Tsec)
	if(prob(50))
		drop_part(robot_arm, Tsec)
	do_sparks(3, TRUE, src)
	return ..()

/mob/living/simple_animal/bot/cleanbot/show_controls(mob/M)
	ui_interact(M)

/mob/living/simple_animal/bot/cleanbot/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BotClean", name)
		ui.open()

/mob/living/simple_animal/bot/cleanbot/ui_data(mob/user)
	var/list/data = list(
		"locked" = locked, // controls, locked or not
		"noaccess" = topic_denied(user), // does the current user have access? admins, silicons etc can still access bots with locked controls
		"maintpanel" = open,
		"on" = on,
		"autopatrol" = auto_patrol,
		"painame" = paicard ? paicard.pai.name : null,
		"canhack" = canhack(user),
		"emagged" = emagged, // this is an int, NOT a boolean
		"remote_disabled" = remote_disabled, // -- STUFF BELOW HERE IS SPECIFIC TO THIS BOT
		"cleanblood" = blood
	)
	return data

/mob/living/simple_animal/bot/cleanbot/ui_act(action, params)
	if(..())
		return
	if(topic_denied(usr))
		to_chat(usr, span_danger("Интерфейс [declent_ru(GENITIVE)] не отвечает!"))
		return
	add_fingerprint(usr)
	. = TRUE
	switch(action)
		if("power")
			if(on)
				turn_off()
			else
				turn_on()
		if("autopatrol")
			auto_patrol = !auto_patrol
			bot_reset()
		if("hack")
			handle_hacking(usr)
		if("disableremote")
			remote_disabled = !remote_disabled
		if("blood")
			blood =!blood
			get_targets()
		if("ejectpai")
			ejectpai()

/mob/living/simple_animal/bot/cleanbot/OnUnarmedAttack(atom/A, proximity_flag, list/modifiers)
	if(istype(A,/obj/effect/decal/cleanable))
		start_clean(A)
	else
		..()

/obj/machinery/bot_core/cleanbot
	req_access = list(ACCESS_JANITOR, ACCESS_ROBOTICS)

