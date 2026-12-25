// The Lighting System
// Consists of light fixtures (/obj/machinery/light) and light tube/bulb items (/obj/item/light)

#define LIGHT_CONSTRUCT_EMPTY_FRAME 1
#define LIGHT_CONSTRUCT_WIRED 2
#define LIGHT_CONSTRUCT_COMPLETED 3
#define LIGHT_BULB_CHEW_TIME 8 SECONDS
#define LIGHT_BULB_RETRIEVE_TIME 5 SECONDS
#define LIGHT_BULB_RETRIEVE_CHANCE 20
#define LIGHT_BULB_CHEW_DAMAGE 20
#define LIGHT_BULB_ARTERIAL_CHANCE 20
#define LIGHT_BULB_DAMAGE_SHATTER_CHANCE 80
#define LIGHT_BULB_FORCE_INSERT_TIME 12 SECONDS

/**
 * # Light fixture frame
 *
 * Incomplete light tube fixture
 *
 * Becomes a [/obj/machinery/light/built] when completed.
 */
/obj/machinery/light_construct
	name = "light fixture frame"
	desc = "A light fixture under construction."
	icon = 'icons/obj/lighting.dmi'
	icon_state = "tube-construct-stage1"
	anchored = TRUE
	layer = FLY_LAYER
	max_integrity = 50
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	/// Construction stage
	var/stage = LIGHT_CONSTRUCT_EMPTY_FRAME
	/// Light bulb type
	var/fixture_type = "tube"
	/// How many metal sheets get given after deconstruction
	var/sheets_refunded = 2
	/// Holder for the completed fixture
	var/obj/machinery/light/construct_type = /obj/machinery/light/built

/obj/machinery/light_construct/Initialize(mapload, ndir, building)
	. = ..()
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/light_construct/examine(mob/user)
	. = ..()
	if(get_dist(user, src) <= 2)
		switch(stage)
			if(LIGHT_CONSTRUCT_EMPTY_FRAME)
				. += span_notice("It's an empty frame <b>bolted</b> to the wall. It needs to be <i>wired</i>.")
			if(LIGHT_CONSTRUCT_WIRED)
				. += span_notice("The frame is <b>wired</b>, but the casing's cover is <i>unscrewed</i>.")
			if(LIGHT_CONSTRUCT_COMPLETED)
				. += span_notice("The casing is <b>screwed</b> shut.")

/obj/machinery/light_construct/update_icon_state()
	icon_state = (stage == LIGHT_CONSTRUCT_WIRED) ? "[fixture_type]-construct-stage2" : "[fixture_type]-construct-stage1"

/obj/machinery/light_construct/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	switch(stage)
		if(LIGHT_CONSTRUCT_EMPTY_FRAME)
			to_chat(user, span_notice("You begin to dismantle [src]."))
			if(!I.use_tool(src, user, 30, volume = I.tool_volume))
				return
			new /obj/item/stack/sheet/metal(get_turf(loc), sheets_refunded)
			TOOL_DISMANTLE_SUCCESS_MESSAGE
			qdel(src)
		if(LIGHT_CONSTRUCT_WIRED)
			to_chat(user, span_warning("You have to remove the wires first."))
		if(LIGHT_CONSTRUCT_COMPLETED)
			to_chat(user, span_warning("You have to unscrew the case first."))

/obj/machinery/light_construct/wirecutter_act(mob/living/user, obj/item/I)
	if(stage != LIGHT_CONSTRUCT_WIRED)
		return
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	. = TRUE
	stage = LIGHT_CONSTRUCT_EMPTY_FRAME
	update_icon(UPDATE_ICON_STATE)
	new /obj/item/stack/cable_coil(get_turf(loc), 1, TRUE, COLOR_RED)
	WIRECUTTER_SNIP_MESSAGE

/obj/machinery/light_construct/screwdriver_act(mob/living/user, obj/item/I)
	if(stage != LIGHT_CONSTRUCT_WIRED)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	stage = LIGHT_CONSTRUCT_COMPLETED
	update_icon(UPDATE_ICON_STATE)
	user.visible_message(
		span_notice("[user] has closed [src]'s casing."),
		span_notice("You have closed [src]'s casing."),
		span_italics("You hear a screwdriver."),
	)
	var/obj/machinery/light/newlight = new construct_type(loc)
	newlight.setDir(dir)
	transfer_fingerprints_to(newlight)
	qdel(src)

/obj/machinery/light_construct/attackby(obj/item/I, mob/living/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(iscoil(I))
		add_fingerprint(user)
		var/obj/item/stack/cable_coil/coil = I
		if(stage != LIGHT_CONSTRUCT_EMPTY_FRAME)
			to_chat(user, span_warning("You cannot wire [src] right now."))
			return ATTACK_CHAIN_PROCEED
		var/cached_sound = coil.usesound
		if(!coil.use(1))
			to_chat(user, span_warning("You need at least one length of cable to wire [src]."))
			return ATTACK_CHAIN_PROCEED
		stage = LIGHT_CONSTRUCT_WIRED
		update_icon(UPDATE_ICON_STATE)
		playsound(loc, cached_sound, 50, TRUE)
		user.visible_message(
			span_notice("[user] has wired [src]."),
			span_notice("You have wired [src]."),
			span_hear("You hear a noise."),
		)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/light_construct/blob_act(obj/structure/blob/B)
	if(B && B.loc == loc && !QDELETED(src))
		qdel(src)

/obj/machinery/light_construct/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		new /obj/item/stack/sheet/metal(loc, sheets_refunded)
	qdel(src)

/obj/machinery/light_construct/update_icon_state()
	. = ..()
	if(stage == LIGHT_CONSTRUCT_COMPLETED)
		icon_state = "[fixture_type]-empty"
		return
	icon_state = "[fixture_type]-construct-stage[stage]"

/**
 * # Small light fixture frame
 *
 * Incomplete light bulb fixture
 *
 * Becomes a [/obj/machinery/light/small/built] when completed
 */
/obj/machinery/light_construct/small
	name = "small light fixture frame"
	desc = "A small light fixture under construction."
	icon_state = "bulb-construct-stage1"
	fixture_type = "bulb"
	sheets_refunded = 1
	construct_type = /obj/machinery/light/small/built

/obj/machinery/light_construct/floor
	name = "floor light fixture frame"
	desc = "A floor light fixture under construction."
	icon_state = "floor-construct-stage1"
	layer = ABOVE_OPEN_TURF_LAYER
	plane = FLOOR_PLANE
	fixture_type = "floor"
	sheets_refunded = 3
	construct_type = /obj/machinery/light/floor/built

#undef LIGHT_CONSTRUCT_EMPTY_FRAME
#undef LIGHT_CONSTRUCT_WIRED
#undef LIGHT_CONSTRUCT_COMPLETED

/**
 * # Light fixture
 *
 * The standard light tube fixture
 */
/obj/machinery/light
	name = "light fixture"
	icon = 'icons/obj/lighting.dmi'
	base_icon_state = "tube"
	icon_state = "tube1"
	desc = "A lighting fixture."
	anchored = TRUE
	layer = FLY_LAYER
	max_integrity = 10
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	use_power = ACTIVE_POWER_USE
	idle_power_usage = 2
	active_power_usage = 20
	power_channel = LIGHT //Lights are calc'd via area so they dont need to be in the machine list
	cares_about_temperature = TRUE
	/// Is the light on or off?
	var/on = FALSE
	/// If the light state has changed since the last 'update()', also update the power requirements
	var/light_state = FALSE
	/// How much power does it use?
	var/static_power_used = 0
	/// Light range (Also used in power calculation)
	var/brightness_range = 8
	/// Light intensity
	var/brightness_power = 1
	/// Light colour when on
	var/brightness_color = COLOR_WHITE
	/// Light fixture status (LIGHT_OK | LIGHT_EMPTY | LIGHT_BURNED | LIGHT_BROKEN)
	var/status = LIGHT_OK
	/// Is the light currently flickering?
	var/flickering = FALSE
	/// Was this light extinguished with an antag ability? Used to ovveride flicker events
	var/extinguished = FALSE

	/// Item type of the light bulb
	var/light_type = /obj/item/light/tube
	/// Type of light bulb that goes into the fixture
	var/fitting = "tube"
	/// What light construct type to turn into when we are deconstructed
	var/obj/machinery/light_construct/deconstruct_type = /obj/machinery/light_construct
	/// How many times has the light been switched on/off? (This is used to calc the probability the light burns out)
	var/switchcount = 0
	/// Is the light rigged to explode?
	var/rigged = FALSE
	/// Materials the light is made of
	var/lightmaterials = list(MAT_GLASS=100)

	/// Currently in night shift mode?
	var/nightshift_enabled = FALSE
	/// Allowed to be switched to night shift mode?
	var/nightshift_allowed = TRUE
	/// Light range when in night shift mode
	var/nightshift_light_range = 8
	/// Light intensity when in night shift mode
	var/nightshift_light_power = 0.45
	/// The colour of the light while it's in night shift mode
	var/nightshift_light_color = "#e0eeff"
	/// The colour of the light while it's in emergency mode
	var/bulb_emergency_colour = "#ff4e4e"

	/// If true, the light is in emergency mode
	var/emergency_mode = FALSE
	/// If true, the light swaps over to emergency colour
	var/fire_mode = FALSE
	/// If true, this light cannot ever have an emergency mode
	var/no_emergency = FALSE

MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/light, 0, 0)

/**
 * # Small light fixture
 *
 * The smaller light bulb fixture
 */
/obj/machinery/light/small
	icon_state = "bulb1"
	desc = "A compact and cheap light fixture, perfect for keeping maintenance tunnels appropriately spooky."
	base_icon_state = "bulb"
	fitting = "bulb"
	brightness_range = 4
	brightness_color = "#ffebb0"
	nightshift_light_range = 4
	nightshift_light_color = "#ffefa0"
	light_type = /obj/item/light/bulb
	deconstruct_type = /obj/machinery/light_construct/small

MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/light/small, 0, 0)

/obj/machinery/light/spot
	name = "spotlight"
	light_type = /obj/item/light/tube/large
	brightness_range = 12
	brightness_power = 4

/obj/machinery/light/floor
	name = "floor light"
	desc = "A lightbulb you can walk on without breaking it, amazing."
	icon_state = "floor1"
	base_icon_state = "floor"
	fitting = "bulb"
	light_type = /obj/item/light/bulb
	deconstruct_type = /obj/machinery/light_construct/floor
	brightness_range = 6
	nightshift_light_range = 6
	layer = ABOVE_OPEN_TURF_LAYER
	plane = FLOOR_PLANE

/obj/machinery/light/built
	status = LIGHT_EMPTY

/obj/machinery/light/small/built
	status = LIGHT_EMPTY

/obj/machinery/light/floor/built
	status = LIGHT_EMPTY

// create a new lighting fixture
/obj/machinery/light/Initialize(mapload)
	. = ..()

	if(is_station_level(z))
		RegisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGE_PLANNED, PROC_REF(on_security_level_change_planned))
		RegisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED, PROC_REF(on_security_level_update))

	var/area/A = get_area(src)
	if(A && !A.requires_power)
		on = TRUE

	LAZYADD(A.lights_cache, src)

	switch(base_icon_state)
		if("tube")
			brightness_range = 8
			if(prob(2))
				break_light_tube(TRUE)
		if("bulb")
			brightness_range = 4
			if(prob(5))
				break_light_tube(TRUE)
		if("floor")
			brightness_range = 6
			if(prob(3))
				break_light_tube(TRUE)
	update(FALSE, mapload ? FALSE : TRUE)

/obj/machinery/light/proc/on_security_level_change_planned(datum/source, previous_level_number, new_level_number)
	SIGNAL_HANDLER

	if(status != LIGHT_OK)
		return

	if(new_level_number != SEC_LEVEL_EPSILON)
		return

	fire_mode = FALSE
	emergency_mode = TRUE
	on = FALSE
	INVOKE_ASYNC(src, PROC_REF(update), FALSE)

/obj/machinery/light/proc/on_security_level_update(datum/source, previous_level_number, new_level_number)
	SIGNAL_HANDLER

	if(status != LIGHT_OK || !has_power())
		return

	if(new_level_number >= SEC_LEVEL_EPSILON)
		fire_mode = TRUE
		emergency_mode = TRUE
		on = FALSE
	else
		fire_mode = FALSE
		emergency_mode = FALSE
		on = TRUE

	INVOKE_ASYNC(src, PROC_REF(update), FALSE)

/obj/machinery/light/Destroy()
	var/area/A = get_area(src)
	if(A)
		on = FALSE
		LAZYREMOVE(A.lights_cache, src)
	UnregisterSignal(SSsecurity_level, list(COMSIG_SECURITY_LEVEL_CHANGE_PLANNED, COMSIG_SECURITY_LEVEL_CHANGED))
	return ..()

/obj/machinery/light/update_icon_state()
	switch(status)
		if(LIGHT_OK)
			if(emergency_mode || fire_mode)
				icon_state = "[base_icon_state]_emergency"
			else
				icon_state = "[base_icon_state][light_range == 0 ? FALSE : on]"
		if(LIGHT_EMPTY)
			icon_state = "[base_icon_state]-empty"
			on = FALSE
		if(LIGHT_BURNED)
			icon_state = "[base_icon_state]-burned"
			on = FALSE
		if(LIGHT_BROKEN)
			icon_state = "[base_icon_state]-broken"
			on = FALSE

/obj/machinery/light/update_overlays()
	. = ..()
	underlays.Cut()

	if(status != LIGHT_OK || !on)
		return
	if(nightshift_enabled || emergency_mode || fire_mode)
		underlays += emissive_appearance(icon, "[base_icon_state]_emergency_lightmask", src)
	else
		underlays += emissive_appearance(icon, "[base_icon_state]_lightmask", src)

/**
 * Updates the light's properties
 *
 * Updates the icon_state, luminosity, colour, and power usage of the light.
 * Also handles rigged light bulbs exploding.
 * Arguments:
 * * trigger - Should this update make the light explode/burn out? (Defaults to TRUE)
 * * play_sound - Will the lightbulb play a sound when it's turned on.
 */
/obj/machinery/light/proc/update(trigger = TRUE, play_sound = TRUE)
	var/area/current_area = get_area(src)
	UnregisterSignal(current_area, COMSIG_AREA_POWER_CHANGE)
	switch(status)
		if(LIGHT_BROKEN, LIGHT_BURNED, LIGHT_EMPTY)
			on = FALSE

	emergency_mode = FALSE
	if(fire_mode)
		set_emergency_lights()

	var/BR = nightshift_enabled ? nightshift_light_range : brightness_range
	var/PO = nightshift_enabled ? nightshift_light_power : brightness_power
	if(on)

		extinguished = FALSE
		var/CO = nightshift_enabled ? nightshift_light_color : brightness_color
		if(color)
			CO = color
		if(emergency_mode)
			BR = brightness_range
			PO = brightness_power
			CO = bulb_emergency_colour

		var/matching = light && BR == light.light_range && PO == light.light_power && CO == light.light_color
		if(!matching)
			switchcount++
			if(rigged)
				if(status == LIGHT_OK && trigger)
					log_admin("LOG: Rigged light explosion, last touched by [fingerprintslast]")
					message_admins("LOG: Rigged light explosion, last touched by [fingerprintslast]")
					explode()
					return
			// Whichever number is smallest gets set as the prob
			// Each spook adds a 0.5% to 1% chance of burnout
			else if(prob(min(40, switchcount / 10)))
				if(status == LIGHT_OK && trigger)
					burnout()

			else
				use_power = ACTIVE_POWER_USE
				set_light(BR, PO, CO, l_on = on)

	else if(!turned_off())
		set_emergency_lights()
	else
		use_power = IDLE_POWER_USE
		set_light(0)

	update_icon()

	active_power_usage = (BR * PO * 10)
	if(on != light_state) // Light was turned on/off, so update the power usage
		light_state = on
		if(on)
			static_power_used = active_power_usage * 2 //20W per unit luminosity
			addStaticPower(static_power_used, CHANNEL_STATIC_LIGHT)
		else
			removeStaticPower(static_power_used, CHANNEL_STATIC_LIGHT)
	else
		if(on && (static_power_used != active_power_usage * 2))
			removeStaticPower(static_power_used, CHANNEL_STATIC_LIGHT)
			static_power_used = active_power_usage * 2
			addStaticPower(static_power_used, CHANNEL_STATIC_LIGHT)

	if(play_sound)
		playsound(src, 'sound/machines/light_on.ogg', 60, TRUE)

/obj/machinery/light/proc/burnout()
	status = LIGHT_BURNED

	visible_message(span_boldwarning("[declent_ru(NOMINATIVE)] сгорел[GEND_A_O_I(src)]!"))
	do_sparks(2, TRUE, src)

	on = FALSE
	set_light(0)
	update_icon()

// attempt to set the light's on/off status
// will not switch on if broken/burned/empty
/obj/machinery/light/proc/seton(S)
	on = (S && status == LIGHT_OK)
	update()

// examine verb
/obj/machinery/light/examine(mob/user)
	. = ..()
	if(in_range(user, src))
		switch(status)
			if(LIGHT_OK)
				. += span_notice("It is turned [on ? "on" : "off"].")
			if(LIGHT_EMPTY)
				. += span_notice("The [fitting] has been removed.")
				. += span_notice("The casing can be <b>unscrewed</b>.")
			if(LIGHT_BURNED)
				. += span_notice("The [fitting] is burnt out.")
			if(LIGHT_BROKEN)
				. += span_notice("The [fitting] has been smashed.")

// attack with item - insert light (if right type), otherwise try to break the light

/obj/machinery/light/attackby(obj/item/I, mob/living/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	//Light replacer code
	if(istype(I, /obj/item/lightreplacer))
		add_fingerprint(user)
		var/obj/item/lightreplacer/lightreplacer = I
		lightreplacer.ReplaceLight(src, user)
		return ATTACK_CHAIN_BLOCKED_ALL

	// attempt to insert a light
	if(istype(I, /obj/item/light))
		add_fingerprint(user)
		var/obj/item/light/new_light = I
		if(status != LIGHT_EMPTY)
			to_chat(user, span_warning("There is a [fitting] already inserted."))
			return ATTACK_CHAIN_PROCEED
		if(!istype(I, light_type))
			to_chat(user, span_warning("This type of light requires a [fitting]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(new_light, src))
			return ..()
		to_chat(user, span_notice("You have inserted [new_light] into [src]."))
		status = new_light.status
		switchcount = new_light.switchcount
		rigged = new_light.rigged
		if(new_light.brightness_range)
			brightness_range = new_light.brightness_range
		if(new_light.brightness_power)
			new_light.brightness_power = new_light.brightness_power
		if(new_light.brightness_color)
			brightness_color = new_light.brightness_color
		lightmaterials = new_light.materials
		on = has_power()
		update()
		qdel(new_light)
		if(on && rigged)
			log_admin("LOG: Rigged light explosion, last touched by [fingerprintslast]")
			message_admins("LOG: Rigged light explosion, last touched by [fingerprintslast]")
			explode()
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/toy/crayon/spraycan))
		add_fingerprint(user)
		var/obj/item/toy/crayon/spraycan/spraycan = I
		if(spraycan.colour == light_color)
			return ATTACK_CHAIN_BLOCKED_ALL
		/* Реализация проверки цвета, который был выбран в распылителе
		Если цвет слишком тёмный, то return */
		var/r = hex2num(copytext(spraycan.colour, 2, 4))
		var/g = hex2num(copytext(spraycan.colour, 4, 6))
		var/b = hex2num(copytext(spraycan.colour, 6, 8))

		var/brightness = (0.299 * r + 0.587 * g + 0.114 * b) // Формула для определения яркости цвета(Да, магические числа)
		if(brightness < 100) // Порог яркости
			to_chat(user, span_warning("Выбранный цвет слишком тёмный для того чтоб он мог пропускать свет!"))
			return ATTACK_CHAIN_BLOCKED_ALL
		var/min_rgb = min(r, g, b)
		var/max_rgb = max(r, g, b)
		var/saturation = (max_rgb - min_rgb) / max_rgb
		if(saturation > 0.8) // Максимально допустимая насыщенность
			to_chat(user, span_warning("Цвет слишком насыщенный для освещения!"))
			return ATTACK_CHAIN_BLOCKED_ALL
		/* Конец проверки цвета */
		to_chat(user, span_warning("Вы покрасили [src] при помощи [spraycan.name]!"))
		spraycan.uses--
		color = spraycan.colour
		light_color = spraycan.colour
		playsound(src, 'sound/effects/spray.ogg', 50, TRUE)
		update()
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/machinery/light/screwdriver_act(mob/living/user, obj/item/I)
	if(status != LIGHT_EMPTY)
		return TRUE

	I.play_tool_sound(src)
	user.visible_message(span_notice("[user] opens [src]'s casing."), \
		span_notice("You open [src]'s casing."), span_notice("You hear a screwdriver."))
	deconstruct()
	return TRUE

/obj/machinery/light/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		var/cur_stage = 2
		if(!disassembled)
			cur_stage = 1
		var/obj/machinery/light_construct/newlight = new deconstruct_type(loc)
		newlight.setDir(dir)
		newlight.stage = cur_stage
		if(!disassembled)
			newlight.update_integrity(newlight.max_integrity * 0.5)
			if(status != LIGHT_BROKEN)
				break_light_tube()
			if(status != LIGHT_EMPTY)
				drop_light_tube()
			new /obj/item/stack/cable_coil(loc, 1, "red")
		newlight.update_icon(UPDATE_ICON_STATE)
		transfer_fingerprints_to(newlight)
	qdel(src)

/obj/machinery/light/proceed_attack_results(obj/item/I, mob/living/user, params, def_zone)
	var/initial_status = status

	. = ..()

	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !(I.flags & CONDUCT) || !has_power())
		return

	CALCULATE_SKILL_MOD(user, ELECTRICITY_NEGATIVE_CHANCE_MOD, prob_mod)
	if(status != initial_status && prob(12 * prob_mod))	// Proceed only if changed `state` during `take_damage`.
		electrocute_mob(user, get_area(src), src, 0.3, TRUE)

	else if(status == LIGHT_EMPTY && prob(75 * prob_mod))
		to_chat(user, span_userdanger("You aimed right into the light socket."))
		electrocute_mob(user, get_area(src), src, randfloat(0.7, 1), TRUE)
		do_sparks(3, TRUE, src)

	add_fingerprint(user)

/obj/machinery/light/take_damage(damage_amount, damage_type = BRUTE, damage_flag = "", sound_effect = TRUE, attack_dir, armour_penetration = 0)
	. = ..()

	if(!. || QDELETED(src))
		return

	if(!prob(1 + . * 5))
		return

	break_light_tube()

/obj/machinery/light/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	switch(damage_type)
		if(BRUTE)
			switch(status)
				if(LIGHT_EMPTY)
					playsound(loc, 'sound/weapons/smash.ogg', 50, TRUE)
				if(LIGHT_BROKEN)
					playsound(loc, 'sound/effects/hit_on_shattered_glass.ogg', 90, TRUE)
				else
					playsound(loc, 'sound/effects/glasshit.ogg', 90, TRUE)
		if(BURN)
			playsound(loc, 'sound/items/welder.ogg', 100, TRUE)

// returns if the light has power /but/ is manually turned off
// if a light is turned off, it won't activate emergency power
/obj/machinery/light/proc/turned_off()
	var/area/A = get_area(src)
	return !A.lightswitch && A.power_light

// returns whether this light has power
// true if area has power and lightswitch is on
/obj/machinery/light/proc/has_power()
	var/area/A = get_area(src)
	return A.lightswitch && A.power_light

// attempts to set emergency lights
/obj/machinery/light/proc/set_emergency_lights()
	var/area/current_area = get_area(src)
	var/obj/machinery/power/apc/current_apc = current_area.get_apc()
	if(status != LIGHT_OK || !current_apc || flickering || no_emergency)
		emergency_lights_off(current_area, current_apc)
		return
	if(current_apc.emergency_lights || !current_apc.emergency_power)
		emergency_lights_off(current_area, current_apc)
		return
	if(fire_mode)
		set_light(nightshift_light_range, nightshift_light_power, bulb_emergency_colour, l_on = TRUE)
		update_icon()
		return
	emergency_mode = TRUE
	set_light((fitting == "tube" ? 3 : 2), 1, bulb_emergency_colour, l_on = TRUE)
	update_icon()
	RegisterSignal(current_area, COMSIG_AREA_POWER_CHANGE, PROC_REF(update), override = TRUE)

/obj/machinery/light/proc/emergency_lights_off(area/current_area, obj/machinery/power/apc/current_apc)
	set_light(0, 0, 0) //you, sir, are off!
	if(current_apc)
		RegisterSignal(current_area, COMSIG_AREA_POWER_CHANGE, PROC_REF(update), override = TRUE)

/obj/machinery/light/flicker(amount = rand(20, 30))
	if(flickering)
		return FALSE

	if(!on || status != LIGHT_OK || emergency_mode)
		return FALSE

	flickering = TRUE
	INVOKE_ASYNC(src, TYPE_PROC_REF(/obj/machinery/light, flicker_event), amount)

	return TRUE

/**
 * Flicker routine for the light.
 * Called by invoke_async so the parent proc can return immediately.
 */
/obj/machinery/light/proc/flicker_event(amount)
	if(on && status == LIGHT_OK)
		for(var/i = 0; i < amount; i++)
			if(status != LIGHT_OK || extinguished)
				break
			on = FALSE
			update(FALSE, FALSE)
			sleep(rand(1, 3))
			on = (status == LIGHT_OK)
			update(FALSE, FALSE)
			sleep(rand(1, 10))
		on = (status == LIGHT_OK && !extinguished)
		update(FALSE, FALSE)
	flickering = FALSE

// ai attack - toggle emergency lighting
/obj/machinery/light/attack_ai(mob/user)
	no_emergency = !no_emergency
	to_chat(user, span_notice("Emergency lights for this fixture have been [no_emergency ? "disabled" : "enabled"]."))
	update(FALSE)

// attack with hand - remove tube/bulb
// if hands aren't protected and the light is on, burn the player

/obj/machinery/light/attack_hand(mob/user)
	user.changeNext_move(CLICK_CD_MELEE)
	add_fingerprint(user)

	if(status == LIGHT_EMPTY)
		to_chat(user, span_warning("There is no [fitting] in this light."))
		return

	if(!astype(user, /mob/living)?.check_brain_for_complex_interactions())
		to_chat(user, span_warning("Вы слишком глупы, чтобы достать лампочку."))
		return

	// make it burn hands if not wearing fire-insulated gloves
	if(on)
		var/prot = 0
		var/mob/living/carbon/human/H = user

		if(istype(H))
			if(H.gloves)
				var/obj/item/clothing/gloves/G = H.gloves
				if(G.max_heat_protection_temperature)
					prot = (G.max_heat_protection_temperature > 360)
		else
			prot = 1

		if(prot > 0 || HAS_TRAIT(user, TRAIT_RESIST_HEAT))
			to_chat(user, span_notice("You remove the light [fitting]"))
		else if(HAS_TRAIT(user, TRAIT_TELEKINESIS))
			to_chat(user, span_notice("You telekinetically remove the light [fitting]."))
		else
			if(user.a_intent == INTENT_DISARM || user.a_intent == INTENT_GRAB)
				to_chat(user, span_warning("You try to remove the light [fitting], but you burn your hand on it!"))
				H.apply_damage(5, BURN, def_zone = H.hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
				return
			else
				to_chat(user, span_notice("You try to remove the light [fitting], but it's too hot to touch!"))
				return
	else
		to_chat(user, span_notice("You remove the light [fitting]"))
	// create a light tube/bulb item and put it in the user's hand
	drop_light_tube(user)

/obj/machinery/light/proc/set_major_emergency_light()
	emergency_mode = TRUE //major_emergency = TRUE
	update()

/obj/machinery/light/proc/unset_major_emergency_light()
	emergency_mode = TRUE //major_emergency = FALSE
	update()

/obj/machinery/light/proc/drop_light_tube(mob/user)
	if(status == LIGHT_EMPTY)
		return

	var/obj/item/light/L = new light_type()
	L.status = status
	L.rigged = rigged
	L.brightness_range = brightness_range
	L.brightness_power = brightness_power
	L.brightness_color = brightness_color
	L.materials = lightmaterials

	// light item inherits the switchcount, then zero it
	L.switchcount = switchcount
	switchcount = 0

	L.update_appearance(UPDATE_ICON_STATE|UPDATE_DESC)
	L.forceMove(loc)

	if(user) //puts it in our active hand
		L.add_fingerprint(user)
		user.put_in_active_hand(L, ignore_anim = FALSE)

	status = LIGHT_EMPTY
	update(FALSE, FALSE)
	return L

/obj/machinery/light/attack_tk(mob/user)
	if(status == LIGHT_EMPTY)
		to_chat(user, "There is no [fitting] in this light.")
		return

	to_chat(user, "You telekinetically remove the light [fitting].")
	// create a light tube/bulb item and put it in the user's hand
	var/obj/item/light/L = drop_light_tube()
	L.attack_tk(user)

/obj/machinery/light/proc/break_light_tube(skip_sound_and_sparks = FALSE, overloaded = FALSE)
	if(status == LIGHT_EMPTY || status == LIGHT_BROKEN)
		return

	if(!skip_sound_and_sparks)
		if(on || overloaded)
			do_sparks(3, TRUE, src)

		playsound(loc, 'sound/effects/glasshit.ogg', 75, TRUE)

	visible_message(span_danger("[src] was just smashed!"), null, span_italics("You hear the tinkle of breaking glass."))
	status = LIGHT_BROKEN
	update()

/obj/machinery/light/proc/fix()
	if(status == LIGHT_OK)
		return
	status = LIGHT_OK
	extinguished = FALSE
	on = TRUE
	update()

/obj/machinery/light/zap_act(power, zap_flags)
	var/explosive = zap_flags & ZAP_MACHINE_EXPLOSIVE
	zap_flags &= ~(ZAP_MACHINE_EXPLOSIVE | ZAP_OBJ_DAMAGE)
	. = ..()
	if(explosive)
		explosion(src, flame_range = 3, adminlog = FALSE)
		qdel(src)

// timed process
// use power

// called when area power state changes
/obj/machinery/light/power_change(forced = FALSE)
	var/area/A = get_area(src)
	if(A)
		seton(A.lightswitch && A.power_light)

// called when on fire

/obj/machinery/light/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(prob(max(0, exposed_temperature - 673)))   //0% at <400C, 100% at >500C
		break_light_tube()

// explode the light

/obj/machinery/light/proc/explode()
	break_light_tube()	// break it first to give a warning
	addtimer(CALLBACK(src, PROC_REF(actually_explode)), 2)

/obj/machinery/light/proc/actually_explode()
	var/turf/light_turf = get_turf(loc)
	explosion(light_turf, devastation_range = 0, heavy_impact_range = 0, light_impact_range = 2, flash_range = 2, cause = src)
	qdel(src)

/obj/machinery/light/extinguish_light(force = FALSE)
	on = FALSE
	extinguished = TRUE
	emergency_mode = FALSE
	no_emergency = TRUE
	addtimer(CALLBACK(src, PROC_REF(enable_emergency_lighting)), 5 MINUTES, TIMER_UNIQUE|TIMER_OVERRIDE)
	visible_message(span_danger("[src] flickers and falls dark."))
	update(FALSE)

/obj/machinery/light/proc/enable_emergency_lighting()
	visible_message(span_notice("[src]'s emergency lighting flickers back to life."))
	extinguished = FALSE
	no_emergency = FALSE
	update(FALSE)

/**
 * # Light item
 *
 * Parent type of light fittings (Light bulbs, light tubes)
 *
 * Will fit into empty [/obj/machinery/light] of the corresponding type
 */
/obj/item/light
	icon = 'icons/obj/lighting.dmi'
	force = 2
	throwforce = 5
	w_class = WEIGHT_CLASS_TINY
	/// Light status (LIGHT_OK | LIGHT_BURNED | LIGHT_BROKEN)
	var/status = LIGHT_OK
	/// How many times has the light been switched on/off?
	var/switchcount = 0
	/// Materials the light is made of
	materials = list(MAT_GLASS=100)
	/// Is the light rigged to explode?
	var/rigged = FALSE
	/// Light range
	var/brightness_range = 2
	/// Light intensity
	var/brightness_power = 1
	/// Light colour
	var/brightness_color = null

/obj/item/light/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/caltrop, force)
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/item/light/proc/on_entered(datum/source, mob/living/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	if(!isliving(arrived) || arrived.incorporeal_move || (arrived.movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		return

	playsound(loc, 'sound/effects/glass_step.ogg', 50, TRUE)
	if(status == LIGHT_BURNED || status == LIGHT_OK)
		shatter()

/obj/item/light/decompile_act(obj/item/matter_decompiler/C, mob/user)
	C.stored_comms["glass"] += 1
	C.stored_comms["metal"] += 1
	qdel(src)
	return TRUE

/**
 * # Light Tube
 *
 * For use in an empty [/obj/machinery/light]
 */
/obj/item/light/tube
	name = "light tube"
	desc = "A replacement light tube."
	icon_state = "ltube"
	base_icon_state = "ltube"
	item_state = "c_tube"
	brightness_range = 8

/obj/item/light/tube/large
	w_class = WEIGHT_CLASS_SMALL
	name = "large light tube"
	brightness_range = 15
	brightness_power = 2

/**
 * # Light Bulb
 *
 * For use in an empty [/obj/machinery/light/small]
 */
/obj/item/light/bulb
	name = "light bulb"
	desc = "A replacement light bulb."
	icon_state = "lbulb"
	base_icon_state = "lbulb"
	item_state = "contvapour"
	brightness_range = 5
	equip_delay_self = 3 SECONDS

/obj/item/light/bulb/mob_can_equip(mob/M, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	if(slot == ITEM_SLOT_MASK)
		return FALSE
	return ..()

/obj/item/light/bulb/get_ru_names()
	return alist(
		NOMINATIVE = "лампочка",
		GENITIVE = "лампочки",
		DATIVE = "лампочке",
		ACCUSATIVE = "лампочку",
		INSTRUMENTAL = "лампочкой",
		PREPOSITIONAL = "лампочке",
	)

/obj/item/light/bulb/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!ishuman(interacting_with) || user.zone_selected != BODY_ZONE_PRECISE_MOUTH)
		return NONE
	return try_insert_into_mouth(interacting_with, user)

/**
 * Checks whether a light bulb can be inserted into the target's mouth.
 * Used for a HUD prompt and prior to the actual insertion.
 *
 * Arguments:
 * * target - the humanoid whose mouth is checked.
 * * user - the mob inserting the light bulb, used for feedback.
 * * disable_warning - if TRUE, no balloon alert is shown on failure.
 *
 * Returns:
 * * TRUE if the light bulb can be inserted.
 */
/obj/item/light/bulb/proc/can_insert_into_mouth(mob/living/carbon/human/target, mob/living/user, disable_warning = FALSE)
	if(!ishuman(target))
		return FALSE
	if(target == user && (user.stat || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED)))
		return FALSE

	var/failed_reason
	if(status != LIGHT_OK)
		failed_reason = "лампочка повреждена!"
	else if(!target.check_has_mouth() && !ismachineperson(target))
		failed_reason = "нет рта!"
	else if(ITEM_SLOT_MASK in target.dna.species.no_equip)
		failed_reason = "невозможно!"
	else if(target.wear_mask)
		failed_reason = "слот занят!"
	else if(target.check_obscured_slots() & ITEM_SLOT_MASK)
		failed_reason = "слот маски закрыт!"

	if(!failed_reason)
		return TRUE
	if(!disable_warning && user)
		balloon_alert(user, failed_reason)
	return FALSE

/**
 * Inserts a light bulb into the target's mouth.
 * Called when a light bulb held in the active hand is clicked on a humanoid with the mouth zone selected,
 * or when it is clicked on the mask slot in the HUD.
 *
 * Arguments:
 * * target - the humanoid receiving the light bulb.
 * * user - the living mob inserting the light bulb.
 *
 * Returns:
 * * ITEM_INTERACT_SUCCESS if the light bulb was successfully inserted, ITEM_INTERACT_BLOCKING otherwise.
 */
/obj/item/light/bulb/proc/try_insert_into_mouth(mob/living/carbon/human/target, mob/living/user)
	if(item_flags & ABSTRACT)
		return ITEM_INTERACT_BLOCKING
	if(HAS_TRAIT(src, TRAIT_NODROP))
		return ITEM_INTERACT_BLOCKING
	if(!can_insert_into_mouth(target, user))
		return ITEM_INTERACT_BLOCKING

	user.changeNext_move(CLICK_CD_MELEE)
	if(target == user)
		return insert_into_own_mouth(target) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_BLOCKING
	return force_insert_into_mouth(target, user)

/**
 * Inserts a light bulb into the user's own mouth with the species self-equip delay.
 *
 * Arguments:
 * * user - the humanoid inserting the light bulb into their own mouth.
 *
 * Returns:
 * * TRUE if the light bulb was successfully inserted.
 */
/obj/item/light/bulb/proc/insert_into_own_mouth(mob/living/carbon/human/user)
	if(!user.dna.species.equip_delay_self_check(src, ITEM_SLOT_MASK, user))
		return FALSE
	if(!can_insert_into_mouth(user, user) || loc != user || user.get_active_hand() != src)
		return FALSE
	if(!user.temporarily_remove_item_from_inventory(src, silent = TRUE))
		return FALSE
	if(!equip_as_mouth_mask(user, user))
		return FALSE
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] вставля[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] себе в рот."),
		span_notice("Вы вставляете [declent_ru(ACCUSATIVE)] себе в рот."),
	)
	return TRUE

/**
 * Forces a light bulb into the target's mouth.
 *
 * Arguments:
 * * target - the humanoid receiving the light bulb.
 * * user - the living mob inserting the light bulb.
 *
 * Returns:
 * * ITEM_INTERACT_SUCCESS if the light bulb was successfully inserted, ITEM_INTERACT_BLOCKING otherwise.
 */
/obj/item/light/bulb/proc/force_insert_into_mouth(mob/living/carbon/human/target, mob/living/user)
	target.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся вставить [declent_ru(ACCUSATIVE)] в рот [target.declent_ru(DATIVE)]."),
		span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся вставить [declent_ru(ACCUSATIVE)] вам в рот!"),
	)
	if(!target.has_vision())
		to_chat(target, span_userdanger("Вы ощущаете, как кто-то пытается вставить что-то вам в рот."))
	if(!do_after(user, LIGHT_BULB_FORCE_INSERT_TIME, target))
		return ITEM_INTERACT_BLOCKING
	if(QDELETED(src) || QDELETED(target) || QDELETED(user) || !user.Adjacent(target) || HAS_TRAIT(src, TRAIT_NODROP))
		return ITEM_INTERACT_BLOCKING
	if(!can_insert_into_mouth(target, user))
		return ITEM_INTERACT_BLOCKING
	if(!user.temporarily_remove_item_from_inventory(src, silent = TRUE))
		return ITEM_INTERACT_BLOCKING
	if(!equip_as_mouth_mask(target, user))
		return ITEM_INTERACT_BLOCKING
	target.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] вставля[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] в рот [target.declent_ru(DATIVE)]."),
		span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] вставля[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] вам в рот!"),
	)
	add_attack_logs(user, target, "Inserted [src] into mouth")
	return ITEM_INTERACT_SUCCESS

/**
 * Wraps the light bulb into a mask and equips it into the target's mask slot.
 *
 * Arguments:
 * * target - the humanoid receiving the light bulb.
 * * user - the living mob inserting the light bulb, used to return the bulb on failure.
 *
 * Returns:
 * * TRUE if the mask was equipped.
 */
/obj/item/light/bulb/proc/equip_as_mouth_mask(mob/living/carbon/human/target, mob/living/user)
	var/obj/item/clothing/mask/muzzle/light_bulb/mask = new(null)
	mask.bulb = src
	forceMove(mask)
	if(!target.equip_to_slot_if_possible(mask, ITEM_SLOT_MASK, bypass_equip_delay_self = TRUE, bypass_incapacitated = TRUE, disable_warning = TRUE))
		mask.bulb = null
		forceMove(get_turf(target))
		user?.put_in_hands(src, ignore_anim = FALSE)
		qdel(mask)
		return FALSE
	return TRUE

/**
* # Light bulb mask
*
* A light bulb inserted into the mouth. It prevents speech and cannot be removed
* by the wearer, unless they are a machine person. A mashine person can remove the bulb themselves;
* while in the mouth, the bulb emits a faint glow.
* Created via [/obj/item/light/bulb/proc/try_insert_into_mouth];
* returns the original light bulb upon removal.
*/
/obj/item/clothing/mask/muzzle/light_bulb
	name = "light bulb"
	desc = "Ой-ой-ой, как же она туда попала?"
	icon = 'icons/obj/lighting.dmi'
	icon_state = "lbulb"
	base_icon_state = "lbulb"
	item_state = "contvapour"
	w_class = WEIGHT_CLASS_TINY
	mute = MUZZLE_MUTE_MUFFLE
	light_system = OVERLAY_LIGHT
	light_on = FALSE
	light_range = 2
	light_power = 0.3
	light_color = "#ffd6aa"
	var/chewing = FALSE
	var/chew_token = 0
	var/retrieving = FALSE
	var/obj/item/light/bulb/bulb

/obj/item/clothing/mask/muzzle/light_bulb/get_ru_names()
	return alist(
		NOMINATIVE = "лампочка",
		GENITIVE = "лампочки",
		DATIVE = "лампочке",
		ACCUSATIVE = "лампочку",
		INSTRUMENTAL = "лампочкой",
		PREPOSITIONAL = "лампочке",
	)

/obj/item/clothing/mask/muzzle/light_bulb/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot != ITEM_SLOT_MASK)
		return FALSE
	if(ismachineperson(src.loc))
		return FALSE
	return TRUE

/obj/item/clothing/mask/muzzle/light_bulb/mob_can_equip(mob/M, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	if(!bypass_equip_delay_self)
		return FALSE
	return ..()

/obj/item/clothing/mask/muzzle/light_bulb/canStrip(mob/stripper, mob/owner)
	if(!..())
		return FALSE
	return FALSE

/obj/item/clothing/mask/muzzle/light_bulb/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(slot != ITEM_SLOT_MASK || !ishuman(user))
		return
	update_owner_state(user)
	RegisterSignal(user, COMSIG_HUMAN_SPECIES_CHANGED, PROC_REF(on_owner_species_changed))

/obj/item/clothing/mask/muzzle/light_bulb/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(slot != ITEM_SLOT_MASK)
		return .
	if(ishuman(user))
		UnregisterSignal(user, COMSIG_HUMAN_SPECIES_CHANGED)
	set_light_on(FALSE)
	REMOVE_TRAIT(src, TRAIT_NODROP, LIGHT_BULB_TRAIT)
	release_bulb(get_turf(src), user)
	if(!QDELETED(src))
		qdel(src)

/obj/item/clothing/mask/muzzle/light_bulb/Destroy(force)
	set_light_on(FALSE)
	if(ishuman(loc))
		UnregisterSignal(loc, COMSIG_HUMAN_SPECIES_CHANGED)
	if(!QDELETED(bulb))
		var/turf/bulb_turf = get_turf(src)
		if(bulb_turf)
			bulb.forceMove(bulb_turf)
		else
			bulb.move_to_null_space()
	bulb = null
	return ..()

/obj/item/clothing/mask/muzzle/light_bulb/attack_hand(mob/user)
	if(user.wear_mask != src)
		return ..()
	if(ismachineperson(user))
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] откручива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] изо рта."),
			span_notice("Вы откручиваете [declent_ru(ACCUSATIVE)] изо рта."),
		)
		user.drop_item_ground(src)
		return TRUE
	if(chewing)
		return TRUE
	if(!ishuman(user))
		to_chat(user, span_warning("Лампочка плотно сидит во рту, вы не можете достать её самостоятельно."))
		return TRUE
	var/mob/living/carbon/human/human_user = user
	if(!human_user.shock_reduction())
		to_chat(human_user, span_warning("Лампочка плотно сидит во рту, вы не можете достать её самостоятельно. Боль мешает вам сосредоточиться."))
		return TRUE
	if(retrieving)
		return TRUE
	retrieving = TRUE
	human_user.visible_message(
		span_notice("[DECLENT_RU_CAP(human_user, NOMINATIVE)] пыта[PLUR_ET_YUT(human_user)]ся достать [declent_ru(ACCUSATIVE)] изо рта..."),
		span_notice("Вы пытаетесь достать [declent_ru(ACCUSATIVE)] изо рта..."),
	)
	var/retrieved = do_after(human_user, LIGHT_BULB_RETRIEVE_TIME, human_user, extra_checks = CALLBACK(src, PROC_REF(can_retrieve), human_user))
	retrieving = FALSE
	if(!retrieved || QDELETED(src) || human_user.wear_mask != src)
		return TRUE
	if(prob(LIGHT_BULB_RETRIEVE_CHANCE))
		human_user.visible_message(
			span_notice("[DECLENT_RU_CAP(human_user, NOMINATIVE)] доста[PLUR_YOT_YUT(human_user)] [declent_ru(ACCUSATIVE)] изо рта."),
			span_notice("Вы достаёте [declent_ru(ACCUSATIVE)] изо рта."),
		)
		human_user.drop_item_ground(src, force = TRUE)
	else
		human_user.visible_message(
			span_notice("[DECLENT_RU_CAP(human_user, NOMINATIVE)] прекраща[PLUR_ET_YUT(human_user)] попытку достать [declent_ru(ACCUSATIVE)] изо рта..."),
			span_notice("Резкая боль в уголках рта заставляет вас отпустить лампочку."),
		)
	return TRUE

/**
* Checks whether it is possible to continue attempting to retrieve the light bulb by hand.
*
* Arguments:
* * user - the owner of the light bulb.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/can_retrieve(mob/living/carbon/human/user)
	return retrieving && !QDELETED(src) && !QDELETED(bulb) && user.wear_mask == src && user.shock_reduction() > 0

/**
* Starts or interrupts the act of crunching a light bulb inside the mouth.
* Pressing the action button again interrupts the process.
*
* Arguments:
* * user - the person with the light bulb in their mouth.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/toggle_chewing(mob/living/carbon/human/user)
	if(!ishuman(user) || user.wear_mask != src || QDELETED(bulb))
		return
	if(chewing)
		chewing = FALSE
		chew_token++
		to_chat(user, span_notice("Вы расслабляете челюсть."))
		return
	if(retrieving)
		return
	chewing = TRUE
	chew_token++
	var/current_token = chew_token
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] готов[PLUR_IT_YAT(user)]ся лопнуть [declent_ru(ACCUSATIVE)]!"),
		span_warning("Вы готовитесь лопнуть [declent_ru(ACCUSATIVE)] во рту..."),
	)
	var/completed = do_after(user, LIGHT_BULB_CHEW_TIME, user, extra_checks = CALLBACK(src, PROC_REF(can_chew), user, current_token))
	if(!chewing || chew_token != current_token)
		return
	chewing = FALSE
	if(!completed || QDELETED(src) || user.wear_mask != src || QDELETED(bulb))
		return
	finish_chewing(user)

/**
* Checks whether the process of crunching the light bulb can continue.
*
* Arguments:
* * user - the owner of the light bulb.
* * token - the token used to initiate the crunching process.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/can_chew(mob/living/carbon/human/user, token)
	return chewing && chew_token == token && !QDELETED(src) && !QDELETED(bulb) && user.wear_mask == src

/**
* Completes the act of biting through a light bulb: it shatters the bulb,
* injures the owner's head, and carries a 20% chance of causing arterial bleeding.
*
* Arguments:
* * user - the owner of the light bulb.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/finish_chewing(mob/living/carbon/human/user)
	user.visible_message(
		span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] лопа[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]! Осколки стекла разлетаются в стороны!"),
		span_userdanger("Вы лопаете [declent_ru(ACCUSATIVE)] прямо во рту!"),
	)
	shatter_bulb(user)
	add_attack_logs(user, user, "Bit and shattered light bulb in their mouth", ATKLOG_FEW)

/**
* Shatters the light bulb when the owner takes damage to the head, mouth or eyes.
* The shattering has [LIGHT_BULB_DAMAGE_SHATTER_CHANCE]% chance to happen and cancels
* any ongoing chewing or retrieval attempt.
*
* Arguments:
* * user - the owner of the light bulb.
* * silent - if TRUE, no visible message is shown.
*
* Returns:
* * TRUE if the light bulb was shattered.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/break_from_damage(mob/living/carbon/human/user, silent = FALSE)
	if(QDELETED(src) || QDELETED(bulb) || user.wear_mask != src)
		return FALSE
	if(!prob(LIGHT_BULB_DAMAGE_SHATTER_CHANCE))
		return FALSE
	chewing = FALSE
	chew_token++
	retrieving = FALSE
	if(!silent)
		user.visible_message(
			span_danger("Удар по голове [user.declent_ru(GENITIVE)] разбивает [declent_ru(ACCUSATIVE)] во рту! Осколки стекла разлетаются в стороны!"),
			span_userdanger("Удар по голове разбивает [declent_ru(ACCUSATIVE)] у вас во рту! Осколки стекла разлетаются в стороны!"),
			span_hear("Вы слышите звон разбитого стекла."),
		)
	shatter_bulb(user)
	add_attack_logs(user, user, "Light bulb in mouth shattered from head damage")
	return TRUE

/**
* Shatters the light bulb inside the owner's mouth: drops the mask, applies glass
* damage to the head, and may cause arterial bleeding.
*
* Arguments:
* * user - the owner of the light bulb.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/shatter_bulb(mob/living/carbon/human/user)
	var/obj/item/light/bulb/broken = bulb
	bulb = null
	if(!QDELETED(broken))
		broken.forceMove(get_turf(user))
		broken.shatter()
	REMOVE_TRAIT(src, TRAIT_NODROP, LIGHT_BULB_TRAIT)
	user.drop_item_ground(src, force = TRUE)
	user.apply_damage(LIGHT_BULB_CHEW_DAMAGE, BRUTE, BODY_ZONE_HEAD)
	var/obj/item/organ/external/head/head_organ = user.get_organ(BODY_ZONE_HEAD)
	if(head_organ && prob(LIGHT_BULB_ARTERIAL_CHANCE))
		head_organ.arterial_bleeding()

/obj/item/clothing/mask/muzzle/light_bulb/proc/on_owner_species_changed(datum/source, datum/species/old_species)
	SIGNAL_HANDLER

	update_owner_state(source)

/**
* Updates the state of the light bulb in the mouth based on the type of wearer.
* A machine person (Containment/Security Personnel) member can remove the bulb themselves, in which case it glows dimly; others are prohibited from removing it.
*
* Arguments:
* * owner - the wearer of the mask.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/update_owner_state(mob/living/carbon/human/owner)
	if(ismachineperson(owner))
		REMOVE_TRAIT(src, TRAIT_NODROP, LIGHT_BULB_TRAIT)
		set_light_on(TRUE)
	else
		ADD_TRAIT(src, TRAIT_NODROP, LIGHT_BULB_TRAIT)
		set_light_on(FALSE)

/**
* Removes the original light bulb from the mask and places it at the specified location and/or into the hands of the holder.
*
* Arguments:
* * location - the destination for the light bulb.
* * holder - the entity into whose hands the light bulb should be placed (can be null).
*
* Returns:
* * The extracted light bulb, or null.
*/
/obj/item/clothing/mask/muzzle/light_bulb/proc/release_bulb(atom/location, mob/living/holder)
	if(QDELETED(bulb))
		bulb = null
		return null
	var/obj/item/light/bulb/released = bulb
	bulb = null
	released.forceMove(location)
	if(holder && !holder.put_in_hands(released, ignore_anim = FALSE))
		released.forceMove(location)
	return released

/obj/item/light/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..()
	shatter()

/obj/item/light/update_icon_state()
	switch(status)
		if(LIGHT_OK)
			icon_state = base_icon_state
		if(LIGHT_BURNED)
			icon_state = "[base_icon_state]-burned"
		if(LIGHT_BROKEN)
			icon_state = "[base_icon_state]-broken"

/obj/item/light/update_desc(updates = ALL)
	. = ..()
	switch(status)
		if(LIGHT_OK)
			desc = "A replacement [name]."
		if(LIGHT_BURNED)
			desc = "A burnt-out [name]."
		if(LIGHT_BROKEN)
			desc = "A broken [name]."

/obj/item/light/attackby(obj/item/I, mob/user, params)
	if(issyringe(I))
		add_fingerprint(user)
		var/obj/item/reagent_containers/syringe/syringe = I
		if(syringe.mode != 1)	// injecting
			to_chat(user, span_warning("The [syringe.name] should be in inject mode."))
			return ATTACK_CHAIN_PROCEED
		if(!syringe.reagents.total_volume)
			to_chat(user, span_warning("The [syringe.name] is empty."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("You have injected the solution into [src]."))
		if(syringe.reagents.has_reagent(/datum/reagent/plasma, 5) || syringe.reagents.has_reagent(/datum/reagent/plasma_dust, 5))
			rigged = TRUE
			log_admin("LOG: [key_name(user)] injected [src] with plasma, rigging it to explode.")
			message_admins("LOG: [key_name_admin(user)] injected [src] with plasma, rigging it to explode.")
		syringe.reagents.clear_reagents()
		syringe.update_icon()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/light/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(ATTACK_CHAIN_SUCCESS_CHECK(.))
		shatter()

/obj/item/light/attack_obj(obj/object, mob/living/user, params)
	. = ..()
	if(ATTACK_CHAIN_SUCCESS_CHECK(.))
		shatter()

/obj/item/light/proc/shatter()
	. = FALSE
	if(status == LIGHT_OK || status == LIGHT_BURNED)
		visible_message(span_warning("[src] shatters."), span_warning("You hear a small glass object shatter."))
		status = LIGHT_BROKEN
		force = 5
		sharp = TRUE
		playsound(loc, 'sound/effects/glasshit.ogg', 75, TRUE)
		update_appearance(UPDATE_ICON_STATE|UPDATE_DESC)
		return TRUE

/obj/item/light/suicide_act(mob/living/carbon/human/user)
	user.visible_message("<span class=suicide>[user] touches [src], burning [user.p_their()] hands off!</span>", "<span class=suicide>You touch [src], burning your hands off!</span>")

	for(var/oname in list(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND))
		var/obj/item/organ/external/limb = user.get_organ(oname)
		if(limb)
			limb.droplimb(0, DROPLIMB_BURN)
	return FIRELOSS

#undef LIGHT_CONSTRUCT_EMPTY_FRAME
#undef LIGHT_CONSTRUCT_WIRED
#undef LIGHT_CONSTRUCT_COMPLETED
#undef LIGHT_BULB_CHEW_TIME
#undef LIGHT_BULB_RETRIEVE_TIME
#undef LIGHT_BULB_RETRIEVE_CHANCE
#undef LIGHT_BULB_CHEW_DAMAGE
#undef LIGHT_BULB_ARTERIAL_CHANCE
#undef LIGHT_BULB_DAMAGE_SHATTER_CHANCE
#undef LIGHT_BULB_FORCE_INSERT_TIME
