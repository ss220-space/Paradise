
/**********************Asteroid**************************/

/turf/simulated/floor/plating/asteroid
	name = "asteroid sand"
	gender = PLURAL
	baseturf = /turf/simulated/floor/plating/asteroid
	icon_state = "asteroid"
	icon_plating = "asteroid"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND
	var/environment_type = "asteroid"
	var/turf_type = /turf/simulated/floor/plating/asteroid //Because caves do whacky shit to revert to normal
	var/floor_variance = 20 //probability floor has a different icon state
	var/obj/item/stack/digResult = /obj/item/stack/ore/glass/basalt
	var/dug
	///Chance to dig up a worm
	var/worm_chance = 30

/turf/simulated/floor/plating/asteroid/get_ru_names()
	return alist(
		NOMINATIVE = "астероидный песок",
		GENITIVE = "астероидного песка",
		DATIVE = "астероидному песку",
		ACCUSATIVE = "астероидный песок",
		INSTRUMENTAL = "астероидным песком",
		PREPOSITIONAL = "астероидном песке",
	)

/turf/simulated/floor/plating/asteroid/Initialize(mapload)
	var/proper_name = name
	. = ..()
	name = proper_name
	if(prob(floor_variance))
		icon_state = "[environment_type][rand(0,12)]"

/turf/simulated/floor/plating/asteroid/proc/getDug()
	new digResult(src, 5)
	dug = TRUE
	update_icon(UPDATE_ICON_STATE)

/turf/simulated/floor/plating/asteroid/proc/can_dig(mob/user)
	if(!dug)
		return TRUE
	if(user)
		to_chat(user, span_notice("Похоже, здесь уже копали."))

///Refills the previously dug tile
/turf/simulated/floor/plating/asteroid/proc/refill_dug()
	dug = FALSE
	update_icon(UPDATE_ICON_STATE)

/turf/simulated/floor/plating/asteroid/update_icon_state()
	if(dug)
		icon_plating = "[environment_type]_dug"
		icon_state = "[environment_type]_dug"
	else
		icon_plating = initial(icon_plating)
		if(prob(floor_variance))
			icon_state = "[environment_type][rand(0,12)]"
		else
			icon_state =  initial(icon_state)

/turf/simulated/floor/plating/asteroid/burn_tile()
	return

/turf/simulated/floor/plating/asteroid/MakeSlippery(wet_setting = TURF_WET_WATER, min_wet_time = 0, wet_time_to_add = 0, max_wet_time = MAXIMUM_WET_TIME, permanent = FALSE, should_display_overlay = TRUE)
	return

/turf/simulated/floor/plating/asteroid/MakeDry(wet_setting)
	return

/turf/simulated/floor/plating/asteroid/remove_plating()
	return

/turf/simulated/floor/plating/asteroid/ex_act(severity, target)
	if(!can_dig())
		return

	switch(severity)
		if(EXPLODE_LIGHT)
			return
		if(EXPLODE_HEAVY)
			if(prob(20))
				getDug()
		if(EXPLODE_DEVASTATE)
			getDug()

/turf/simulated/floor/plating/asteroid/can_have_cabling()
	return FALSE

/turf/simulated/floor/plating/asteroid/try_replace_tile(obj/item/stack/tile/tile, mob/user, params)
	if(!tile.use(1))
		return
	if(istype(tile, /obj/item/stack/tile/plasteel)) // Turn asteroid floors into plating by default
		ChangeTurf(/turf/simulated/floor/plating, keep_icon = FALSE)
	else
		ChangeTurf(tile.turf_type, keep_icon = FALSE)
	playsound(src, 'sound/weapons/Genhit.ogg', 50, TRUE)

/turf/simulated/floor/plating/asteroid/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if((istype(I, /obj/item/shovel) || I.tool_behaviour == TOOL_MINING))
		if(!can_dig(user))
			return .
		I.play_tool_sound()
		to_chat(user, span_notice("Вы начинаете копать..."))
		if(!do_after(user, 4 SECONDS * I.toolspeed, src, category = DA_CAT_TOOL) || !istype(src, /turf/simulated/floor/plating/asteroid) || !can_dig(user))
			return .
		I.play_tool_sound()
		to_chat(user, span_notice("Вы выкопали яму."))
		if(user.a_intent == INTENT_DISARM)
			new /obj/structure/pit(src)
			dug = TRUE
		else
			getDug()
		return .|ATTACK_CHAIN_SUCCESS

	if(istype(I, /obj/item/storage/bag/ore))
		var/obj/item/storage/bag/ore/bag = I
		if(!bag.use_to_pickup || !bag.atom_storage || bag.atom_storage.collection_mode == COLLECT_ONE)
			return .
		var/collected = FALSE
		for(var/obj/item/stack/ore/ore in contents.Copy())
			if(bag.atom_storage.attempt_insert(ore, user, override = TRUE, messages = FALSE))
				collected = TRUE
		if(collected)
			return .|ATTACK_CHAIN_SUCCESS
		return .

/turf/simulated/floor/plating/asteroid/welder_act(mob/user, obj/item/I)
	return

/turf/simulated/floor/plating/asteroid/cold
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS

/// Used by ashstorms to replenish basalt tiles that have been dug up without going through all of them.
GLOBAL_LIST_EMPTY(dug_up_basalt)

/turf/simulated/floor/plating/asteroid/basalt
	name = "volcanic floor"
	desc = "Выглядит горячим."
	baseturf = /turf/simulated/floor/plating/asteroid/basalt
	icon_state = "basalt"
	icon_plating = "basalt"
	environment_type = "basalt"
	floor_variance = 15
	smoothing_groups = SMOOTH_GROUP_FLOOR_BASALT

/turf/simulated/floor/plating/asteroid/basalt/get_ru_names()
	return alist(
		NOMINATIVE = "вулканический пол",
		GENITIVE = "вулканического пола",
		DATIVE = "вулканическому полу",
		ACCUSATIVE = "вулканический пол",
		INSTRUMENTAL = "вулканическим полом",
		PREPOSITIONAL = "вулканическом поле",
	)

/turf/simulated/floor/plating/asteroid/basalt/refill_dug()
	. = ..()
	GLOB.dug_up_basalt -= src
	set_basalt_light(src)

/turf/simulated/floor/plating/asteroid/basalt/Destroy()
	GLOB.dug_up_basalt -= src
	return ..()


/turf/simulated/floor/plating/asteroid/basalt/lava //lava underneath
	baseturf = /turf/simulated/floor/lava

/turf/simulated/floor/plating/asteroid/basalt/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/simulated/floor/plating/asteroid/basalt/Initialize(mapload)
	. = ..()
	set_basalt_light(src)

/turf/simulated/floor/plating/asteroid/basalt/getDug()
	set_light_on(FALSE)
	if(prob(worm_chance))
		spawn_random_worm()
	GLOB.dug_up_basalt |= src
	return ..()

/turf/simulated/floor/plating/asteroid/basalt/proc/spawn_random_worm()
	switch(rand(0, 100))
		if(0 to 41)
			new /obj/item/reagent_containers/food/snacks/bait/ash_eater(src)
		if(42 to 74)
			new /obj/item/reagent_containers/food/snacks/bait/bloody_leach(src)
		if(75 to 98)
			new /obj/item/reagent_containers/food/snacks/bait/goldgrub_larva(src)
		if(99 to 100)
			new /obj/item/reagent_containers/food/snacks/charred_krill(src)

/proc/set_basalt_light(turf/simulated/floor/B)
	switch(B.icon_state)
		if("basalt1", "basalt2", "basalt3")
			B.set_light(2, 0.6, LIGHT_COLOR_LAVA) //more light
		if("basalt5", "basalt9")
			B.set_light(1.4, 0.6, LIGHT_COLOR_LAVA) //barely anything!

/turf/simulated/floor/plating/asteroid/ancient
	baseturf = /turf/simulated/floor/plating/asteroid/ancient/airless

/turf/simulated/floor/plating/asteroid/ancient/airless
	initial_gas_mix = AIRLESS_ATMOS

///////Surface. The surface is warm, but survivable without a suit. Internals are required. The floors break to chasms, which drop you into the underground.

/turf/simulated/floor/plating/asteroid/basalt/lava_land_surface
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null
	baseturf = /turf/simulated/floor/lava/mapping_lava

/turf/simulated/floor/plating/asteroid/basalt/lava_land_surface_hard
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null
	baseturf = /turf/simulated/floor/lava/lava_land_surface

/turf/simulated/floor/plating/asteroid/airless
	initial_gas_mix = AIRLESS_ATMOS
	turf_type = /turf/simulated/floor/plating/asteroid/airless

/turf/simulated/floor/plating/asteroid/snow
	name = "snow"
	desc = "Выглядит холодным."
	icon = 'icons/turf/snow.dmi'
	baseturf = /turf/simulated/floor/plating/asteroid/snow
	icon_state = "snow"
	icon_plating = "snow"
	slowdown = 2
	environment_type = "snow"
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = ICEMOON_DEFAULT_ATMOS
	initial_gas_mix = null
	digResult = /obj/item/stack/sheet/mineral/snow

/turf/simulated/floor/plating/asteroid/snow/get_ru_names()
	return alist(
		NOMINATIVE = "снег",
		GENITIVE = "снега",
		DATIVE = "снегу",
		ACCUSATIVE = "снег",
		INSTRUMENTAL = "снегом",
		PREPOSITIONAL = "снеге",
	)

/turf/simulated/floor/plating/asteroid/snow/broken_states()
	return list("snow_dug")

/turf/simulated/floor/plating/asteroid/snow/burn_tile()
	if(!burnt)
		visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] расплавляется!"))
		slowdown = 0
		burnt = TRUE
		icon_state = "snow_dug"
		return TRUE
	return FALSE

/turf/simulated/floor/plating/asteroid/snow/airless
	initial_gas_mix = AIRLESS_ATMOS
	atmos_mode = ATMOS_MODE_SEALED
	atmos_environment = null

/turf/simulated/floor/plating/asteroid/snow/atmosphere
	atmos_mode = ATMOS_MODE_SEALED
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS
	atmos_environment = null

/turf/simulated/floor/plating/asteroid/snow/atmosphere/temperature
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS

/turf/simulated/floor/plating/asteroid/snow/temperature
	temperature = 255.37

/turf/simulated/floor/plating/planetoid_surface
	name = "planet surface"
	desc = "Поверхность обитаемой планеты."
	icon_state = "asteroid0"
	baseturf = /turf/simulated/floor/plating/asteroid
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = PLANETOID_DEFAULT_ATMOS
	initial_gas_mix = null
