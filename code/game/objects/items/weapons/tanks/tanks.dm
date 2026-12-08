/obj/item/tank
	name = "tank"
	icon = 'icons/obj/tank.dmi'
	gender = MALE
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BACK
	hitsound = 'sound/weapons/smash.ogg'
	pressure_resistance = ONE_ATMOSPHERE * 5
	force = 5
	throwforce = 10
	throw_speed = 1
	throw_range = 4
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 10, bio = 0, fire = 80, acid = 30)
	actions_types = list(/datum/action/item_action/set_internals)
	var/datum/gas_mixture/air_contents = null
	var/distribute_pressure = ONE_ATMOSPHERE
	var/integrity = 3
	var/volume = 70
	var/fillable = TRUE
	/// Icon state when in a tank holder or a surgical table. Null makes it incompatible with tank holder.
	var/tank_holder_icon_state = "holder_generic"
	/// Progress bar showing how much volume is in the tank when equipped.
	var/datum/progressbar/volume_bar
	/// Mob that is currently breathing from the tank.
	var/mob/living/carbon/breathing_mob = null

/obj/item/tank/Initialize(mapload)
	. = ..()

	air_contents = new /datum/gas_mixture()
	air_contents.volume = volume //liters
	air_contents.set_temperature(T20C)

	populate_gas()

	START_PROCESSING(SSobj, src)

/obj/item/tank/Destroy()
	QDEL_NULL(air_contents)

	STOP_PROCESSING(SSobj, src)
	breathing_mob = null
	QDEL_NULL(volume_bar)
	return ..()

/obj/item/tank/proc/populate_gas()
	return

/obj/item/tank/dropped(mob/living/user, silent)
	. = ..()
	// Close open air tank if its current user got sent to the shadowrealm.
	if(QDELETED(breathing_mob))
		breathing_mob = null
		return
	// Close open air tank if it got dropped by its current user.
	if(loc != breathing_mob)
		breathing_mob.cutoff_internals()

/// Closes the tank if given to another mob while open.
/obj/item/tank/equipped(mob/living/user, slot, initial)
	. = ..()
	// Close open air tank if it was equipped by a mob other than the current user.
	if(breathing_mob && (user != breathing_mob))
		breathing_mob.cutoff_internals()

/// Called by carbons after they connect the tank to their breathing apparatus.
/obj/item/tank/proc/after_internals_opened(mob/living/carbon/carbon_target)
	breathing_mob = carbon_target
	playsound(loc, 'sound/items/internals/internals_on.ogg', 15, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	var/pressure_on_open = air_contents.return_pressure() //we start off "full" when we toggle, and count down from there.
	volume_bar = new(carbon_target, pressure_on_open, src, pressure_on_open)

/// Called by carbons after they disconnect the tank from their breathing apparatus.
/obj/item/tank/proc/after_internals_closed(mob/living/carbon/carbon_target)
	breathing_mob = null
	playsound(loc, 'sound/items/internals/internals_off.ogg', 15, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	QDEL_NULL(volume_bar)

/// Attempts to toggle the mob's internals on or off using this tank. Returns TRUE if successful.
/obj/item/tank/proc/toggle_internals(mob/living/carbon/mob_target)
	return mob_target.toggle_internals(src)

/obj/item/tank/ui_action_click(mob/user)
	toggle_internals(user)

/obj/item/tank/examine(mob/user, show_contents_info = TRUE)
	. = ..()

	if(!show_contents_info)
		return

	var/obj/icon = src
	if(isassembly(loc))
		icon = loc

	if(!in_range(src, user))
		if(icon == src)
			. += span_boldnotice("Для получения дополнительной информации нужно подойти ближе.")
		return

	var/celsius_temperature = air_contents.temperature() - T0C
	var/descriptive

	if(celsius_temperature < 20)
		descriptive = "холодн[GEND_YI_AYA_OE_YE(src)]"
	else if(celsius_temperature < 40)
		descriptive = "комнатной температуры"
	else if(celsius_temperature < 80)
		descriptive = "слегка тёпл[GEND_IM_EI_IM_IMI(src)]"
	else if(celsius_temperature < 100)
		descriptive = "тёпл[GEND_YI_AYA_OE_YE(src)]"
	else if(celsius_temperature < 300)
		descriptive = "горяч[GEND_II_AYA_II_IE(src)]"
	else
		descriptive = "обжигающе горяч[GEND_II_AYA_II_IE(src)]"

	. += span_notice("На ощупь <b>[descriptive]</b>.")
	. += span_notice("Манометр показывает <b>[round(air_contents.return_pressure())]</b> кПа.")

/obj/item/tank/blob_act(obj/structure/blob/B)
	if(B && B.loc == loc && !QDELETED(src))
		var/turf/location = get_turf(src)
		if(!location)
			qdel(src)

		if(air_contents)
			location.blind_release_air(air_contents)

		qdel(src)

/obj/item/tank/deconstruct(disassembled = TRUE)
	if(!disassembled)
		var/turf/T = get_turf(src)
		if(T)
			T.blind_release_air(air_contents)
		playsound(src.loc, 'sound/effects/spray.ogg', 10, TRUE, -3)
	qdel(src)

/obj/item/tank/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(isassembly(loc))
		icon = loc

	if(istype(I, /obj/item/assembly_holder) && bomb_assemble(I, user))
		. |= ATTACK_CHAIN_SUCCESS


/obj/item/tank/attack_self(mob/user as mob)
	if(!(air_contents))
		return

	ui_interact(user)

/obj/item/tank/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/tank/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Tank", name)
		ui.open()

/obj/item/tank/ui_data(mob/user)
	var/list/data = list()
	data["tankPressure"] = round(air_contents.return_pressure())
	data["releasePressure"] = round(distribute_pressure)
	data["defaultReleasePressure"] = round(TANK_DEFAULT_RELEASE_PRESSURE)
	data["minReleasePressure"] = round(TANK_MIN_RELEASE_PRESSURE)
	data["maxReleasePressure"] = round(TANK_MAX_RELEASE_PRESSURE)
	var/mob/living/carbon/C = user
	if(!istype(C))
		C = loc.loc
	if(!istype(C))
		return data
	data["has_mask"] = C.wear_mask ? TRUE : FALSE
	data["connected"] = (C.internal && C.internal == src) ? TRUE : FALSE
	return data

/obj/item/tank/ui_act(action, params)
	if(..())
		return
	. = TRUE
	switch(action)
		if("pressure")
			var/pressure = params["pressure"]
			if(pressure == "reset")
				pressure = initial(distribute_pressure)
			else if(pressure == "min")
				pressure = TANK_MIN_RELEASE_PRESSURE
			else if(pressure == "max")
				pressure = TANK_MAX_RELEASE_PRESSURE
			else if(text2num(pressure) != null)
				pressure = text2num(pressure)
			else
				. = FALSE
			if(.)
				distribute_pressure = clamp(round(pressure), TANK_MIN_RELEASE_PRESSURE, TANK_MAX_RELEASE_PRESSURE)
		if("internals")
			toggle_internals(usr)
		else
			. = FALSE
	if(.)
		add_fingerprint(usr)

/obj/item/tank/return_obj_air()
	RETURN_TYPE(/datum/gas_mixture)
	return air_contents

/obj/item/tank/return_analyzable_air()
	return air_contents

/obj/item/tank/proc/remove_air_volume(volume_to_return)
	if(!air_contents)
		return null

	var/tank_pressure = air_contents.return_pressure()
	var/actual_distribute_pressure = clamp(tank_pressure, 0, distribute_pressure)

	var/moles_needed = actual_distribute_pressure * volume_to_return / (R_IDEAL_GAS_EQUATION * air_contents.temperature())

	return air_contents.remove(moles_needed)

/obj/item/tank/process()
	//Allow for reactions
	air_contents.react()
	check_status()

/obj/item/tank/proc/check_status()
	//Handle exploding, leaking, and rupturing of the tank

	if(!air_contents)
		return 0

	var/pressure = air_contents.return_pressure()
	if(pressure > TANK_FRAGMENT_PRESSURE)
		if(!istype(loc,/obj/item/transfer_valve))
			message_admins("Explosive tank rupture! last key to touch the tank was [fingerprintslast] at [ADMIN_COORDJMP(src)]")
			add_game_logs("Explosive tank rupture! last key to touch the tank was [fingerprintslast] at [COORD(src)]")
		//Give the gas a chance to build up more pressure through reacting
		air_contents.react()
		air_contents.react()
		air_contents.react()
		pressure = air_contents.return_pressure()
		var/range = (pressure-TANK_FRAGMENT_PRESSURE)/TANK_FRAGMENT_SCALE
		var/turf/epicenter = get_turf(loc)

		explosion(epicenter, devastation_range = round(range*0.25), heavy_impact_range = round(range*0.5), light_impact_range = round(range), flash_range = round(range*1.5), cause = src)
		if(istype(loc,/obj/item/transfer_valve))
			qdel(loc)
		else
			qdel(src)

	else if(pressure > TANK_RUPTURE_PRESSURE)
		if(integrity <= 0)
			var/turf/simulated/T = get_turf(src)
			if(!T)
				return
			T.blind_release_air(air_contents)
			playsound(loc, 'sound/effects/spray.ogg', 10, TRUE, -3)
			qdel(src)
		else
			integrity--

	else if(pressure > TANK_LEAK_PRESSURE)
		if(integrity <= 0)
			var/turf/simulated/T = get_turf(src)
			if(!T)
				return
			var/datum/gas_mixture/leaked_gas = air_contents.remove_ratio(0.25)
			T.blind_release_air(leaked_gas)
		else
			integrity--

	else if(integrity < 3)
		integrity++
