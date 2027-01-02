/// Global list of all active gravity generators. Keyed by the Z level
GLOBAL_LIST_EMPTY(gravity_generators) // We will keep track of this by adding new gravity generators to the list, and keying it with the z level.

#define GRAV_POWER_IDLE 0
#define GRAV_POWER_UP 1
#define GRAV_POWER_DOWN 2

#define GRAV_NEEDS_SCREWDRIVER 0
#define GRAV_NEEDS_WELDING 1
#define GRAV_NEEDS_PLASTEEL 2
#define GRAV_NEEDS_WRENCH 3

/*
 * MARK: Abstract Generator
 */
/obj/machinery/gravity_generator
	abstract_type = /obj/machinery/gravity_generator
	name = "gravitational generator"
	desc = "Тяжелый гравитационный стабилизатор. Центральное ядро светится жутковатым зеленым светом, непрерывно проецируя локальное гравитонное поле."
	icon = 'icons/obj/machines/gravity_generator.dmi'
	anchored = TRUE
	density = TRUE
	use_power = NO_POWER_USE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | NO_MALF_EFFECT
	var/sprite_number = 0
	/// Number of successful blob hits
	var/blob_hits = 0

/obj/machinery/gravity_generator/get_ru_names()
	return alist(
		NOMINATIVE = "генератор гравитации",
		GENITIVE = "генератора гравитации",
		DATIVE = "генератору гравитации",
		ACCUSATIVE = "генератор гравитации",
		INSTRUMENTAL = "генератором гравитации",
		PREPOSITIONAL = "генераторе гравитации",
	)

/obj/machinery/gravity_generator/ex_act(severity, target)
	if(severity >= EXPLODE_DEVASTATE) // Very sturdy.
		set_broken()

#define BLOB_HITS_NEED 4

/obj/machinery/gravity_generator/blob_act(obj/structure/blob/B)
	blob_hits++
	if(blob_hits >= BLOB_HITS_NEED)
		set_broken()

#undef BLOB_HITS_NEED

/obj/machinery/gravity_generator/zap_act(power, zap_flags)
	. = ..()
	if(zap_flags & ZAP_MACHINE_EXPLOSIVE)
		qdel(src) // Like the singulo, tesla deletes it. Stops it from exploding over and over.

/obj/machinery/gravity_generator/update_icon_state()
	icon_state = "[get_status()]_[sprite_number]"

/obj/machinery/gravity_generator/proc/get_status()
	return "off"

// You aren't allowed to move.
/obj/machinery/gravity_generator/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	qdel(src)

/obj/machinery/gravity_generator/proc/set_broken()
	set_machine_stat(machine_stat | BROKEN)

/obj/machinery/gravity_generator/proc/set_fix()
	set_machine_stat(machine_stat & ~BROKEN)

/*
 * MARK: Part Generator
 * Part generator which is mostly there for looks
 */
/obj/machinery/gravity_generator/part
	var/obj/machinery/gravity_generator/main/main_part

/obj/machinery/gravity_generator/part/Destroy()
	UnregisterSignal(main_part, COMSIG_ATOM_UPDATED_ICON)
	if(!QDELETED(main_part))
		qdel(main_part)
	main_part = null
	return ..()

/obj/machinery/gravity_generator/part/attackby(obj/item/I, mob/user, params)
	if(!main_part)
		return ATTACK_CHAIN_BLOCKED_ALL
	return main_part.attackby(I, user, params)

/obj/machinery/gravity_generator/part/get_status()
	if(!main_part)
		return
	return main_part.get_status()

/obj/machinery/gravity_generator/part/attack_hand(mob/user)
	if(!main_part)
		return
	return main_part.attack_hand(user)

/obj/machinery/gravity_generator/part/set_broken()
	..()
	if(main_part && !(main_part.machine_stat & BROKEN))
		main_part.set_broken()

/obj/machinery/gravity_generator/part/proc/on_update_icon(obj/machinery/gravity_generator/source, updates, updated)
	SIGNAL_HANDLER
	return update_icon(updates)

/*
 * MARK: Main Generator
 * Main Generator with the main code
 */
/obj/machinery/gravity_generator/main
	icon_state = "on_8"
	active_power_usage = 3000
	power_channel = AREA_USAGE_ENVIRON
	sprite_number = 8
	use_power = IDLE_POWER_USE
	interact_offline = TRUE
	/// Whether the gravity generator is currently active.
	var/on = TRUE
	/// If the main breaker is on/off, to enable/disable gravity.
	var/breaker = TRUE
	/// List of all gravity generator parts
	var/list/generator_parts = list()
	/// The gravity generator part in the very center, the fifth one, where we place the overlays.
	var/obj/machinery/gravity_generator/part/center_part
	/// If the generatir os idle, charging, or down.
	var/charging_state = GRAV_POWER_IDLE
	/// How much charge the gravity generator has, goes down when breaker is shut, and shuts down at 0.
	var/charge_count = 100
	/// The gravity overlay currently used.
	var/current_overlay
	/// When broken, what stage it is at (GRAV_NEEDS_SCREWDRIVER:0) (GRAV_NEEDS_WELDING:1) (GRAV_NEEDS_PLASTEEL:2) (GRAV_NEEDS_WRENCH:3)
	var/broken_state = GRAV_NEEDS_SCREWDRIVER

	/// The gravity field created by the generator.
	var/datum/proximity_monitor/advanced/gravity/gravity_field
	/// Audio for when the gravgen is on
	var/datum/looping_sound/gravgen/soundloop

/obj/machinery/gravity_generator/main/station/Initialize(mapload)
	. = ..()
	soundloop = new(src, start_immediately = FALSE)
	setup_parts()
	if(on)
		enable()
		center_part.add_overlay("activated")

/obj/machinery/gravity_generator/main/Destroy() // If we somehow get deleted, remove all of our other parts.
	investigate_log("was destroyed!", INVESTIGATE_GRAVITY)
	disable()
	QDEL_NULL(soundloop)
	QDEL_NULL(center_part)
	QDEL_LIST(generator_parts)
	return ..()

/obj/machinery/gravity_generator/main/proc/setup_parts()
	var/turf/our_turf = get_turf(src)
	// 9x9 block obtained from the bottom middle of the block
	var/list/spawn_turfs = block(our_turf.x - 1, our_turf.y + 2, our_turf.z, our_turf.x + 1, our_turf.y, our_turf.z)
	var/count = 10
	for(var/turf/part_turf as anything in spawn_turfs)
		count--
		if(part_turf == our_turf) // Skip our turf.
			continue
		var/obj/machinery/gravity_generator/part/part = new(part_turf)
		if(count == 5) // Middle
			center_part = part
		if(count <= 3) // Their sprite is the top part of the generator
			part.set_density(FALSE)
			part.layer = WALL_OBJ_LAYER
		part.sprite_number = count
		part.main_part = src
		generator_parts += part
		part.update_icon(UPDATE_ICON_STATE)
		part.RegisterSignal(src, COMSIG_ATOM_UPDATED_ICON, TYPE_PROC_REF(/obj/machinery/gravity_generator/part, on_update_icon))

/obj/machinery/gravity_generator/main/set_broken()
	. = ..()
	for(var/obj/machinery/gravity_generator/internal_part as anything in generator_parts)
		if(!(internal_part.machine_stat & BROKEN))
			internal_part.set_broken()
	center_part.cut_overlays()
	charge_count = 0
	breaker = FALSE
	set_power()
	disable()
	investigate_log("has broken down.", INVESTIGATE_GRAVITY)

/obj/machinery/gravity_generator/main/set_fix()
	. = ..()
	for(var/obj/machinery/gravity_generator/internal_part as anything in generator_parts)
		if(internal_part.machine_stat & BROKEN)
			internal_part.set_fix()
	broken_state = FALSE
	update_icon(UPDATE_ICON_STATE)
	set_power()

// Interaction

/obj/machinery/gravity_generator/main/examine(mob/user)
	. = ..()
	if(!(machine_stat & BROKEN))
		return
	switch(broken_state)
		if(GRAV_NEEDS_SCREWDRIVER)
			. += span_notice("Весь каркас едва держится, <b>болты</b> нужно закрутить заново.")
		if(GRAV_NEEDS_WELDING)
			. += span_notice("На каркасе полно поврежденных уплотнений, его не помешало бы <b>заварить</b>.")
		if(GRAV_NEEDS_PLASTEEL)
			. += span_notice("Часть этой поврежденной обшивки требует полной замены. <b>10 пластали</b> должно хватить.")
		if(GRAV_NEEDS_WRENCH)
			. += span_notice("Новую обшивку теперь остается только <b>прикрутить</b> на место.")

/obj/machinery/gravity_generator/main/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM || !(machine_stat & BROKEN) || broken_state != GRAV_NEEDS_PLASTEEL || !istype(I, /obj/item/stack/sheet/plasteel))
		return ..()

	add_fingerprint(user)
	var/obj/item/stack/sheet/plasteel/plasteel = I
	var/cached_sound = plasteel.usesound
	if(!plasteel.use(10))
		to_chat(user, span_warning("Вам нужно как минимум 10 листов пластали, чтобы починить каркас."))
		return ATTACK_CHAIN_PROCEED

	. = ATTACK_CHAIN_PROCEED_SUCCESS
	to_chat(user, span_notice("Вы починили обшивку каркаса."))
	playsound(loc, cached_sound, 75, TRUE)
	broken_state++
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/gravity_generator/main/screwdriver_act(mob/user, obj/item/I)
	if(broken_state != GRAV_NEEDS_SCREWDRIVER)
		return FALSE
	. = TRUE
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	add_fingerprint(user)
	to_chat(user, span_notice("Вы закручиваете винты каркаса."))
	broken_state++
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/gravity_generator/main/welder_act(mob/user, obj/item/I)
	if(broken_state != GRAV_NEEDS_WELDING)
		return FALSE
	. = TRUE
	if(!I.use_tool(src, user, amount = 1, volume = I.tool_volume))
		return .
	to_chat(user, span_notice("Вы ремонтируете поврежденный каркас."))
	broken_state++
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/gravity_generator/main/wrench_act(mob/user, obj/item/I)
	if(broken_state != GRAV_NEEDS_WRENCH)
		return FALSE
	. = TRUE
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	add_fingerprint(user)
	to_chat(user, span_notice("Вы закрепляете обшивку на каркасе."))
	set_fix()

/obj/machinery/gravity_generator/main/attack_hand(mob/user)
	if(!..())
		return ui_interact(user)

/obj/machinery/gravity_generator/main/attack_ai(mob/user)
	return TRUE

/obj/machinery/gravity_generator/main/attack_ghost(mob/user)
	return ui_interact(user)

/obj/machinery/gravity_generator/main/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GravityGenerator", name)
		ui.open()

/obj/machinery/gravity_generator/main/ui_data(mob/user)
	var/list/data = list()

	data["breaker"] = breaker
	data["charge_count"] = charge_count
	data["charging_state"] = charging_state
	data["on"] = on
	data["operational"] = is_operational

	return data

/obj/machinery/gravity_generator/main/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("gentoggle")
			breaker = !breaker
			investigate_log("was toggled [breaker ? "<font color='green'>ON</font>" : "<font color='red'>OFF</font>"] by [key_name(usr)].", INVESTIGATE_GRAVITY)
			set_power()
			. = TRUE

// Power and Icon States

/obj/machinery/gravity_generator/main/power_change(forced = FALSE)
	. = ..()
	if(SSticker.current_state == GAME_STATE_PLAYING)
		investigate_log("has [machine_stat & NOPOWER ? "lost" : "regained"] power.", INVESTIGATE_GRAVITY)
	set_power()

/obj/machinery/gravity_generator/main/get_status()
	if(machine_stat & BROKEN)
		return "fix[min(broken_state, 3)]"
	return on || charging_state != GRAV_POWER_IDLE ? "on" : "off"

// Set the charging state based on power/breaker.
/obj/machinery/gravity_generator/main/proc/set_power()
	var/new_state = FALSE
	if(!is_operational || !breaker)
		new_state = FALSE
	else if(breaker)
		new_state = TRUE

	charging_state = new_state ? GRAV_POWER_UP : GRAV_POWER_DOWN // Startup sequence animation.
	investigate_log("is now [charging_state == GRAV_POWER_UP ? "charging" : "discharging"].", INVESTIGATE_GRAVITY)
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/gravity_generator/main/proc/enable()
	charging_state = GRAV_POWER_IDLE
	on = TRUE
	update_use_power(ACTIVE_POWER_USE)

	soundloop.start()
	var/old_gravity = gravity_in_level()
	complete_state_update()
	gravity_field = new(src, 2, TRUE, 6)

	if(!old_gravity)
		shake_everyone()
		if(SSticker.current_state != GAME_STATE_PLAYING)
			return
		investigate_log("was brought online and is now producing gravity for this level.", INVESTIGATE_GRAVITY)
		message_admins("The gravity generator was brought online [ADMIN_VERBOSEJMP(src)]")

/obj/machinery/gravity_generator/main/proc/disable()
	charging_state = GRAV_POWER_IDLE
	on = FALSE
	update_use_power(IDLE_POWER_USE)

	soundloop?.stop()
	QDEL_NULL(gravity_field)
	var/old_gravity = gravity_in_level()
	complete_state_update()

	if(old_gravity)
		if(SSticker.current_state == GAME_STATE_PLAYING)
			investigate_log("was brought offline and there is now no gravity for this level.", INVESTIGATE_GRAVITY)
			message_admins("The gravity generator was brought offline with no backup generator. [ADMIN_VERBOSEJMP(src)]")
		shake_everyone()

/obj/machinery/gravity_generator/main/proc/complete_state_update()
	update_icon(UPDATE_ICON_STATE)
	update_list()

// Charge/Discharge and turn on/off gravity when you reach 0/100 percent.
/obj/machinery/gravity_generator/main/process()
	if(!is_operational || charging_state == GRAV_POWER_IDLE)
		return
	if(charging_state == GRAV_POWER_UP && charge_count >= 100)
		enable()
		return
	if(charging_state == GRAV_POWER_DOWN && charge_count <= 0)
		disable()
		return

	switch(charging_state)
		if(GRAV_POWER_UP)
			charge_count += 2
		if(GRAV_POWER_DOWN)
			charge_count -= 2

	if(!(charge_count % 4) && prob(75)) // Let them know it is charging/discharging.
		playsound(loc, 'sound/effects/empulse.ogg', 100, TRUE)

	updateDialog()

	var/overlay_state = null
	switch(charge_count)
		if(21 to 40)
			overlay_state = "startup"
		if(41 to 60)
			overlay_state = "idle"
		if(61 to 80)
			overlay_state = "activating"
		if(81 to 100)
			overlay_state = "activated"

	if(center_part && overlay_state != current_overlay)
		center_part.cut_overlays()
		if(overlay_state)
			center_part.add_overlay(overlay_state)
		current_overlay = overlay_state

// Shake everyone on the z level to let them know that gravity was enagaged/disenagaged.
/obj/machinery/gravity_generator/main/proc/shake_everyone()
	var/turf/our_turf = get_turf(src)
	new /obj/effect/warp_effect/gravity_generator(our_turf)
	var/sound/alert_sound = sound('sound/effects/alert.ogg')
	for(var/mob/shaked as anything in GLOB.mob_list)
		var/turf/mob_turf = get_turf(shaked)

		if(!istype(mob_turf))
			continue

		if(!are_zs_connected(our_turf, mob_turf))
			continue

		if(isliving(shaked))
			var/mob/living/living_shaked = shaked
			living_shaked.refresh_gravity()

		if(shaked.client)
			shake_camera(shaked, 15, 1)
			shaked.playsound_local(our_turf, null, 100, TRUE, 0.5, sound_to_use = alert_sound)

// TODO: Make the gravity generator cooperate with the space manager
/obj/machinery/gravity_generator/main/proc/gravity_in_level()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return FALSE
	if(GLOB.gravity_generators["[our_turf.z]"])
		return length(GLOB.gravity_generators["[our_turf.z]"])
	return FALSE

/obj/machinery/gravity_generator/main/proc/update_list()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return
	var/list/z_list = list()
	// Multi-Z, station gravity generator generates gravity on all STATION_LEVEL z-levels.
	for(var/z in SSmapping.get_connected_levels(our_turf))
		z_list += z
	for(var/z in z_list)
		if(!GLOB.gravity_generators["[z]"])
			GLOB.gravity_generators["[z]"] = list()
		if(on)
			GLOB.gravity_generators["[z]"] |= src
		else
			GLOB.gravity_generators["[z]"] -= src

// MARK: Misc
/obj/item/paper/gravity_gen
	name = "paper - 'Generate your own gravity!'"
	info = {"<h1>Генерация гравитации для чайников</h1>
		<p>Как ни странно, создать гравитацию не так уж сложно! Все, что вам нужно сделать, это впрыснуть смертельно опасные радиоактивные минералы в шар энергии, и у вас есть гравитация! Вы можете включать или выключать генератор по мере необходимости, но вы должны помнить, что генератор будет ИЗЛУЧАТЬ РАДИАЦИЮ при зарядке или разрядке. Вы можете определить, заряжается он или разряжается, по издаваемому шуму, поэтому, пожалуйста, <b>НАДЕВАЙТЕ ЗАЩИТНУЮ ЭКИПИРОВКУ!</b></p>
		<br>
		<h3>Оно взорвалось!</h3>
		<p>Не паникуйте! Генератор гравитации был спроектирован так, чтобы его можно было легко починить. Если каким-то образом прочный каркас не выжил, тогда, пожалуйста, переходите к панике; в противном случае выполните следующие шаги.</p><ol>
		<li>Почините поврежденный каркас с помощью сварочного инструмента.</li>
		<li>Добавьте дополнительную обшивку из пластали.</li>
		<li>Закрепите дополнительную обшивку с помощью гаечного ключа.</li>
		<li>Закрутите винты крышки с помощью отвёртки.</li></ol>"}

#undef GRAV_POWER_IDLE
#undef GRAV_POWER_UP
#undef GRAV_POWER_DOWN

#undef GRAV_NEEDS_WELDING
#undef GRAV_NEEDS_PLASTEEL
#undef GRAV_NEEDS_WRENCH
#undef GRAV_NEEDS_SCREWDRIVER
