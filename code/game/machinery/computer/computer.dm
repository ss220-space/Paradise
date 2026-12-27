/obj/machinery/computer
	name = "computer"
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "computer"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 300
	active_power_usage = 300
	integrity_failure = 100
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 40, ACID = 20)
	interaction_flags_mouse_drop = NEED_HANDS | ALLOW_RESTING
	var/obj/item/circuitboard/circuit = null //if circuit==null, computer can't disassembly
	var/obj/structure/computerframe/frame = /obj/structure/computerframe
	var/icon_keyboard = "generic_key"
	var/icon_screen = "generic"
	var/light_range_on = 2
	var/light_power_on = 0.9
	var/abductor = FALSE
	/// Are we in the middle of a flicker event?
	var/flickering = FALSE
	/// Are we forcing the icon to be represented in a no-power state?
	var/force_no_power_icon_state = FALSE
	var/obj/effect/temp_visual/computer_download/active_download_effect

/obj/machinery/computer/Initialize(mapload, obj/structure/computerframe/frame)
	. = ..()

	if(frame)
		src.frame = frame

	else
		var/frame_type = abductor ? /obj/structure/computerframe/abductor : src.frame
		src.frame = new frame_type(src, circuit)

	src.frame.on_construction(src)
	power_change()
	update_icon()

/obj/machinery/computer/Destroy()
	if(active_download_effect)
		QDEL_NULL(active_download_effect)

	if(istype(frame))
		qdel(frame)

	for(var/obj/item/wall_bug/computer_bug/bug in src)
		qdel(bug)

	frame = null

	return ..()

/obj/machinery/computer/process()
	if(stat & (NOPOWER|BROKEN))
		return FALSE
	return TRUE

/obj/machinery/computer/extinguish_light(force = FALSE)
	if(light_on)
		set_light_on(FALSE)
		underlays.Cut()
		visible_message(span_danger("Экран [declent_ru(GENITIVE)] тускнеет, изображение становится едва видимым."))

/obj/machinery/computer/mouse_drop_receive(atom/dropping, mob/user, params)
	. = ..()
	//Adds the component only once. We do it here & not in Initialize() because there are tons of windows & we don't want to add to their init times
	LoadComponent(/datum/component/leanable, dropping)

/*
 * Reimp, flash the screen on and off repeatedly.
 */
/obj/machinery/computer/flicker()
	if(flickering)
		return FALSE

	if(stat & (BROKEN|NOPOWER))
		return FALSE

	flickering = TRUE
	INVOKE_ASYNC(src, TYPE_PROC_REF(/obj/machinery/computer, flicker_event))

	return TRUE

/*
 * Proc to be called by invoke_async in the above flicker() proc.
 */
/obj/machinery/computer/proc/flicker_event()
	var/amount = rand(5, 15)

	for(var/i in 1 to amount)
		force_no_power_icon_state = TRUE
		update_icon()
		sleep(rand(1, 3))

		force_no_power_icon_state = FALSE
		update_icon()
		sleep(rand(1, 10))
	update_icon()
	flickering = FALSE

/obj/machinery/computer/update_icon_state()
	icon_state = abductor ? "aliencomputer" : initial(icon_state)

/obj/machinery/computer/update_overlays()
	. = ..()
	underlays.Cut()

	if((stat & NOPOWER) || force_no_power_icon_state)
		if(icon_keyboard && abductor)
			. += "alien_key_off"
		else if(icon_keyboard)
			. += "[icon_keyboard]_off"
		return

	if(stat & BROKEN)
		. += "[icon_state]_broken"
	else
		if(icon_screen)
			. += "[icon_screen]"
		if(light_on)
			underlays += emissive_appearance(icon, "[icon_state]_lightmask", src)

	if(icon_keyboard && abductor)
		. += "alien_key"
		underlays += emissive_appearance(icon, "alien_key_lightmask", src)
	else if(icon_keyboard)
		. += "[icon_keyboard]"
		underlays += emissive_appearance(icon, "[icon_keyboard]_lightmask", src)

/obj/machinery/computer/power_change(forced = FALSE)
	. = ..() //we don't check parent return due to this also being contigent on the BROKEN stat flag
	if((stat & (BROKEN|NOPOWER)))
		set_light_on(FALSE)
	else
		// Get the average color of the computer screen so it can be used as a tinted glow
		// Shamelessly stolen from /tg/'s /datum/component/customizable_reagent_holder.
		var/icon/emissive_avg_screen_color = new(icon, icon_screen)
		emissive_avg_screen_color.Scale(1, 1)
		var/screen_emissive_color = copytext(emissive_avg_screen_color.GetPixel(1, 1), 1, 8) // remove opacity
		set_light(l_range = light_range_on, l_power = light_power_on, l_color = screen_emissive_color, l_on = TRUE)
	if(.)
		update_icon()

/obj/machinery/computer/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			if(stat & BROKEN)
				playsound(src.loc, 'sound/effects/hit_on_shattered_glass.ogg', 70, TRUE)
			else
				playsound(src.loc, 'sound/effects/glasshit.ogg', 75, TRUE)
		if(BURN)
			playsound(src.loc, 'sound/items/welder.ogg', 100, TRUE)

/obj/machinery/computer/obj_break(damage_flag)
	if(circuit && !(obj_flags & NODECONSTRUCT)) //no circuit, no breaking
		if(!(stat & BROKEN))
			playsound(loc, 'sound/effects/glassbr3.ogg', 100, TRUE)
			stat |= BROKEN
			update_icon()
			set_light_on(FALSE)

/obj/machinery/computer/emp_act(severity)
	..()
	switch(severity)
		if(1)
			if(prob(50))
				obj_break("energy")
		if(2)
			if(prob(10))
				obj_break("energy")

/obj/machinery/computer/deconstruct(disassembled = TRUE, mob/user)
	on_deconstruction()
	if(active_download_effect)
		QDEL_NULL(active_download_effect)
	if(!(obj_flags & NODECONSTRUCT))
		if(circuit) //no circuit, no computer frame
			if(stat & BROKEN)
				if(user)
					to_chat(user, span_notice("Из рамки дисплея выпадает разбитое стекло."))
				else
					playsound(src, 'sound/effects/hit_on_shattered_glass.ogg', 70, TRUE)
				new /obj/item/shard(drop_location())
				new /obj/item/shard(drop_location())
				frame.state = 4
			else
				if(user)
					loc.balloon_alert(user, "монитор отключён")
			frame.update_icon()

		for(var/obj/item/wall_bug/computer_bug/bug in src)
			qdel(bug)

		for(var/obj/C in src)
			C.forceMove(get_turf(src))

	frame = null
	qdel(src)

/obj/machinery/computer/proc/set_broken()
	if(!(resistance_flags & INDESTRUCTIBLE))
		stat |= BROKEN
		update_icon()

/obj/machinery/computer/proc/decode(text)
	// Adds line breaks
	text = replacetext(text, "\n", "<br>")
	return text

/obj/machinery/computer/attack_ghost(mob/user)
	return attack_hand(user)

/obj/machinery/computer/attack_hand(mob/user)
	/* Observers can view computers, but not actually use them via Topic*/
	if(isobserver(user)) return 0
	return ..()

/obj/machinery/computer/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/apc_powercord) || !ishuman(user))
		return ..()

	var/mob/living/carbon/human/H = user
	var/datum/antagonist/mindflayer/flayer_datum = H.mind?.has_antag_datum(/datum/antagonist/mindflayer)

	if(flayer_datum)
		for(var/datum/objective/flayer_download/download_objective in H.mind.get_all_objectives())
			if(download_objective.target_console != src)
				continue

			to_chat(user, span_boldnotice("Вы вставляете силовой кабель в порт данных консоли и начинаете передачу..."))
			active_download_effect = new /obj/effect/temp_visual/computer_download(get_turf(src), src)

			if(do_after(user, 18 SECONDS, target = src))
				// The objective may have moved to another console (or been completed by a parallel transfer) while we waited.
				if(QDELETED(download_objective) || QDELETED(src) || download_objective.completed || download_objective.target_console != src)
					to_chat(user, span_warning("Передача прервана: консоль больше не является целью."))
				else
					download_objective.complete_objective(src)
			else
				to_chat(user, span_warning("Кабель выдернут, передача прервана."))

			QDEL_NULL(active_download_effect)
			return ATTACK_CHAIN_BLOCKED_ALL
	to_chat(user, span_boldnotice("Вы вставляете силовой кабель в порт данных консоли в надежде найти что-нибудь интересное."))
	if(do_after(user, 18 SECONDS, target = src))
		to_chat(user, span_notice("На экране мелькает сообщение: $0ШБК$!А41.%%!!(%$^^__+ @#Ш0E4"))
	else
		to_chat(user, span_warning("Кабель выдернут, передача прервана."))

	return ATTACK_CHAIN_BLOCKED_ALL

/obj/effect/temp_visual/computer_download
	name = "downloading data"
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "computer"
	alpha = 160
	color = COLOR_BLUE_LIGHT
	layer = OBJ_LAYER - 0.1
	randomdir = FALSE
	duration = 18 SECONDS
	var/obj/machinery/computer/target_computer

/obj/effect/temp_visual/computer_download/Initialize(mapload, obj/machinery/computer/computer)
	if(computer)
		target_computer = computer
		setDir(target_computer.dir)
		pixel_x = target_computer.pixel_x
		pixel_y = target_computer.pixel_y
	. = ..()

/obj/effect/temp_visual/computer_download/Destroy()
	if(target_computer)
		target_computer.active_download_effect = null
		target_computer = null
	return ..()

/obj/machinery/computer/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_start_check(src, user, 0))
		return
	if(circuit && !(obj_flags & NODECONSTRUCT))
		CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
		if(I.use_tool(src, user, 2 SECONDS * construction_mod, volume = I.tool_volume))
			deconstruct(TRUE, user)

/obj/machinery/computer/hit_by_thrown_mob(mob/living/hit_by_thrown_mob, datum/thrownthing/throwingdatum, damage, mob_hurt, self_hurt)
	if(!self_hurt && prob(50 * (damage / 15)))
		obj_break(MELEE)
		take_damage(damage, BRUTE)
		self_hurt = TRUE
	return ..()

///////// Decorative frames

/obj/machinery/computer/old_frame
	icon = 'icons/obj/machines/computer3.dmi'
	icon_screen = "common_computerframe"

/obj/machinery/computer/old_frame/engineering
	icon_screen = "common2_oldframe"
	icon_state = "frame-eng"
	icon_keyboard = "kb14"

/obj/machinery/computer/old_frame/medical
	icon_screen = "common2_oldframe"
	icon_state = "frame-med"
	icon_keyboard = "kb4"

/obj/machinery/computer/old_frame/big
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "left"
	icon_keyboard = null

/obj/machinery/computer/old_frame/big/alert
	icon_state = "leftb"

/obj/machinery/computer/old_frame/big/right
	icon_state = "right-closed"

/obj/machinery/computer/old_frame/macintosh
	icon_screen = "stock_computer"
	icon_state = "oldcomp"

/obj/machinery/computer/old_frame/server
	icon_screen = "command"
	icon_state = "serverframe"

/obj/machinery/computer/old_frame/server/rackframe
	name = "rackframe"
	icon_state = "rackframe"
	icon_screen = null
	icon_keyboard = null

/obj/machinery/computer/old_frame/locator
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "tdoppler"

/obj/machinery/computer/old_frame/thick
	icon_state = "thick"
