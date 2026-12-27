/// Transparency of the water over what stands in a pool
#define POOL_WATER_ALPHA 180
/// Stamina a swimmer loses on a move into deep water, and per tick in it
#define POOL_ENTRY_STAMINA 7
#define POOL_SWIM_STAMINA 5
/// Chance that a move into deep water costs stamina, in percent
#define POOL_EXHAUST_CHANCE 30

/// The basin of a pool. Turfs that touch share one /datum/water_pool, which holds the water; without water it is a tiled floor.
/turf/simulated/floor/pool
	name = "pool"
	desc = "Выложенная плиткой чаша бассейна."
	icon_state = "freezerfloor"
	baseturf = /turf/simulated/floor/plating
	/// Water of this turf and the ones it touches
	var/datum/water_pool/pool
	/// The depth step this turf shows, one of the POOL_DEPTH_ steps
	var/depth = POOL_DEPTH_DRY
	/// How deep things on this turf look immersed, one of the POOL_LOOK_ steps
	var/look = POOL_LOOK_DRY
	/// Whether a sheet of ice closes the water of this turf
	var/iced = FALSE
	/// world.time up to which this turf stays open under a sheet of ice, after someone broke it
	var/open_until = 0
	/// Water a mapped turf starts with, in litres
	var/starting_litres = 0
	/// Temperature of that water, in kelvin
	var/starting_temperature = T20C

/turf/simulated/floor/pool/get_ru_names()
	return alist(
		NOMINATIVE = "бассейн",
		GENITIVE = "бассейна",
		DATIVE = "бассейну",
		ACCUSATIVE = "бассейн",
		INSTRUMENTAL = "бассейном",
		PREPOSITIONAL = "бассейне",
	)

/// A mapped pool that is full when the round starts
/turf/simulated/floor/pool/filled
	icon = 'icons/misc/beach.dmi'
	icon_state = "seadeep"
	starting_litres = POOL_TILE_LITRES

/turf/simulated/floor/pool/Initialize(mapload)
	. = ..()
	icon = 'icons/turf/floors.dmi'
	icon_state = /turf/simulated/floor/pool::icon_state
	RegisterSignal(src, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON, TYPE_PROC_REF(/turf, on_atom_inited))
	join_pool(mapload ? starting_litres : 0)

/turf/simulated/floor/pool/Destroy()
	UnregisterSignal(src, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON)
	if(iced)
		set_depth(POOL_DEPTH_DRY)
	pool?.remove_tile(src)
	pool = null
	return ..()

/// Joins the pools of the neighbors into one and this turf to it, or starts a new pool
/turf/simulated/floor/pool/proc/join_pool(litres)
	var/datum/water_pool/joined
	for(var/direction in GLOB.cardinal)
		var/turf/simulated/floor/pool/neighbor = get_step(src, direction)
		if(!istype(neighbor) || !neighbor.pool || neighbor.pool == joined)
			continue
		if(joined)
			joined.absorb(neighbor.pool)
		else
			joined = neighbor.pool
	if(!joined)
		joined = new()
	joined.add_tile(src, litres, starting_temperature)

/turf/simulated/floor/pool/on_atom_inited(datum/source, atom/movable/movable)
	. = ..()
	if(isliving(movable))
		pool?.swimmers |= movable
	else if(depth && !iced)
		wash_away(movable)

/turf/simulated/floor/pool/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(isliving(arrived))
		pool?.swimmers |= arrived

/turf/simulated/floor/pool/Exited(atom/movable/gone, direction)
	. = ..()
	if(isliving(gone))
		pool?.swimmers -= gone

/// Dissolves blood, dirt and the like
/turf/simulated/floor/pool/proc/wash_away(atom/movable/stain)
	if(!istype(stain, /obj/effect/decal/cleanable) || QDELETED(stain))
		return
	animate(stain, alpha = 10, time = 2 SECONDS)
	QDEL_IN(stain, 2.5 SECONDS)

/// Whether the water touches someone on this turf. It doesn't on a bridge or a table over it, or in flight.
/turf/simulated/floor/pool/proc/touches(mob/living/swimmer)
	if(HAS_TRAIT(src, TRAIT_IMMERSE_STOPPED) || HAS_TRAIT(swimmer, TRAIT_MOB_ELEVATED))
		return FALSE
	var/atom/movable/carrier = swimmer.buckled || swimmer
	return !(carrier.movement_type & MOVETYPES_NOT_TOUCHING_GROUND)

/// Whether someone broke the ice here and it hasn't closed yet
/turf/simulated/floor/pool/proc/has_hole()
	return world.time < open_until

/// Breaks the sheet of ice on this turf for POOL_HOLE_TIME
/turf/simulated/floor/pool/proc/break_ice()
	if(!iced)
		return
	open_until = world.time + POOL_HOLE_TIME
	pool?.rest_until = 0
	playsound(src, 'sound/effects/glassbr1.ogg', 50, TRUE)
	set_depth(depth, FALSE, pool?.look)

/// Changes the look, the steps and what the water does to things on the turf to those of a depth step and one of the POOL_LOOK_ steps, or to those of the ice over it
/turf/simulated/floor/pool/proc/set_depth(new_depth, new_iced = FALSE, new_look = POOL_LOOK_DRY)
	if(new_iced)
		new_look = POOL_LOOK_DRY
	if(depth == new_depth && iced == new_iced && look == new_look)
		return
	if(new_depth && !depth)
		absorb_puddle()
	var/old_water = iced ? POOL_DEPTH_DRY : depth
	if(new_iced && old_water == POOL_DEPTH_DEEP && new_depth == POOL_DEPTH_DEEP)
		trap_swimmers()
	if(iced != new_iced)
		iced = FALSE
		MakeDry(TURF_WET_ALL, TRUE)
	if(new_iced && !iced)
		// The ice of the pool melts by the pool's own heat, so this floor never dries by itself.
		AddComponent(/datum/component/wet_floor, TURF_WET_PERMAFROST, INFINITY, 0, INFINITY, TRUE, FALSE)
	depth = new_depth
	iced = new_iced
	set_water(old_water, iced ? POOL_DEPTH_DRY : depth)
	set_look(new_look)
	update_look()
	if(!iced || depth != POOL_DEPTH_DEEP)
		for(var/mob/living/trapped in src)
			trapped.remove_status_effect(/datum/status_effect/under_ice)

/// Leaves everyone who lies in the water under the ice that closes over it
/turf/simulated/floor/pool/proc/trap_swimmers()
	for(var/mob/living/swimmer in src)
		if(swimmer.stat == DEAD || swimmer.body_position != LYING_DOWN || swimmer.buckled || !touches(swimmer))
			continue
		swimmer.apply_status_effect(/datum/status_effect/under_ice)

/// Changes what the water does to things on the turf from one depth step to another. Leaves them out of the water, for set_look() to put them back.
/turf/simulated/floor/pool/proc/set_water(old_depth, new_depth)
	if(old_depth == new_depth)
		return
	set_look(POOL_LOOK_DRY)
	// Drowning is up to the pool, as in shallow water, so the element takes no breath.
	if(old_depth == POOL_DEPTH_DEEP)
		RemoveElement(/datum/element/swimming_tile, POOL_ENTRY_STAMINA, POOL_SWIM_STAMINA, 0, POOL_EXHAUST_CHANCE)
	else if(new_depth == POOL_DEPTH_DEEP)
		AddElement(/datum/element/swimming_tile, POOL_ENTRY_STAMINA, POOL_SWIM_STAMINA, 0, POOL_EXHAUST_CHANCE)
	if(!old_depth)
		AddElement(/datum/element/watery_tile)
		MakeDry(TURF_WET_LUBE, TRUE)
		for(var/obj/effect/decal/cleanable/stain in src)
			wash_away(stain)
	else if(!new_depth)
		RemoveElement(/datum/element/watery_tile)

/// Changes how deep things on the turf look immersed. Things that go from one mask to another stay in the water, so it doesn't wet or tire them once more.
/turf/simulated/floor/pool/proc/set_look(new_look)
	if(look == new_look)
		return
	var/static/list/masks = list("immerse_shallow", "immerse", "immerse_deep")
	var/list/immersed = list()
	if(look && new_look)
		for(var/atom/movable/thing as anything in src)
			if(HAS_TRAIT(thing, TRAIT_IMMERSED))
				ADD_TRAIT(thing, TRAIT_IMMERSED, POOL_LOOK_TRAIT)
				immersed += thing
	if(look)
		RemoveElement(/datum/element/immerse, masks[look], POOL_WATER_ALPHA)
	look = new_look
	if(look)
		AddElement(/datum/element/immerse, masks[look], POOL_WATER_ALPHA)
	for(var/atom/movable/thing as anything in immersed)
		REMOVE_TRAIT(thing, TRAIT_IMMERSED, POOL_LOOK_TRAIT)

/// Shows the water, the ice or the bottom, and sets the sound of steps to it
/turf/simulated/floor/pool/proc/update_look()
	var/water = iced ? POOL_DEPTH_DRY : depth
	switch(look ? max(water, POOL_DEPTH_SHALLOW) : water)
		if(POOL_DEPTH_DRY)
			icon = 'icons/turf/floors.dmi'
			icon_state = /turf/simulated/floor/pool::icon_state
		if(POOL_DEPTH_SHALLOW)
			icon = 'icons/misc/beach.dmi'
			icon_state = "seashallow"
		if(POOL_DEPTH_DEEP)
			icon = 'icons/misc/beach.dmi'
			icon_state = "seadeep"
	if(iced)
		icon = 'icons/turf/floors/ice_turfs.dmi'
		icon_state = "smooth"
	var/step_sound
	if(water)
		step_sound = water == POOL_DEPTH_DEEP ? FOOTSTEP_DEEP_WATER : FOOTSTEP_WATER
	footstep = step_sound || initial(footstep)
	barefootstep = step_sound || initial(barefootstep)
	clawfootstep = step_sound || initial(clawfootstep)
	heavyfootstep = step_sound || initial(heavyfootstep)

/turf/simulated/floor/pool/examine(mob/user)
	. = ..()
	var/ice_text = pool?.ice_text()
	if(ice_text)
		. += ice_text
	if(iced)
		. += span_notice("Лёд держит людей. Его можно разбить <b>тяжёлым или острым предметом</b>.")
		return
	switch(depth)
		if(POOL_DEPTH_DRY)
			. += span_notice(pool?.litres > POOL_FILM_LITRES ? "На дне осталось немного воды." : "Воды в нём нет.")
		if(POOL_DEPTH_SHALLOW)
			. += span_notice(look >= POOL_LOOK_WAIST ? "Воды здесь по пояс." : "Воды здесь по щиколотку.")
		if(POOL_DEPTH_DEEP)
			. += span_notice("Здесь глубоко, придётся плыть.")
	. += span_notice("Открытой ёмкостью можно зачерпнуть воду <b>(ЛКМ)</b> или вылить её сюда <b>(ПКМ)</b>.")

// MARK: Containers

/turf/simulated/floor/pool/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(iced && tool.force >= POOL_ICE_BREAKING_FORCE)
		return try_break_ice(user, tool)
	if(!tool.reagents || !tool.is_open_container())
		return ..()
	if(iced)
		balloon_alert(user, "мешает лёд!")
		return ITEM_INTERACT_BLOCKING
	var/moved = scoop(tool)
	if(!moved)
		balloon_alert(user, tool.reagents.total_volume >= tool.reagents.maximum_volume ? "нет места!" : "нет воды!")
		return ITEM_INTERACT_BLOCKING
	playsound(src, 'sound/effects/slosh.ogg', 25, TRUE)
	balloon_alert(user, "зачерпнуто [round(moved, 0.1)] л")
	return ITEM_INTERACT_SUCCESS

/turf/simulated/floor/pool/item_interaction_secondary(mob/living/user, obj/item/tool, list/modifiers)
	if(!tool.reagents || !tool.is_open_container())
		return ..()
	if(iced)
		balloon_alert(user, "мешает лёд!")
		return ITEM_INTERACT_BLOCKING
	if(!tool.reagents.total_volume)
		balloon_alert(user, "пусто!")
		return ITEM_INTERACT_BLOCKING
	if(tool.reagents.get_reagent_amount(/datum/reagent/water) != tool.reagents.total_volume)
		balloon_alert(user, "нужна чистая вода!")
		return ITEM_INTERACT_BLOCKING
	var/moved = pour(tool)
	if(!moved)
		balloon_alert(user, "бассейн полон!")
		return ITEM_INTERACT_BLOCKING
	playsound(src, 'sound/effects/slosh.ogg', 25, TRUE)
	balloon_alert(user, "вылито [round(moved, 0.1)] л")
	return ITEM_INTERACT_SUCCESS

/// Lets a player break the sheet of ice with an object. Whether it still can is checked again after the delay.
/turf/simulated/floor/pool/proc/try_break_ice(mob/living/user, obj/item/tool)
	if(user.has_status_effect(/datum/status_effect/under_ice))
		balloon_alert(user, "под водой не размахнуться!")
		return ITEM_INTERACT_BLOCKING
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] разбивать лёд [tool.declent_ru(INSTRUMENTAL)]."),
		span_notice("Вы начинаете разбивать лёд [tool.declent_ru(INSTRUMENTAL)]."),
	)
	playsound(src, 'sound/effects/glasshit.ogg', 50, TRUE)
	if(!do_after(user, POOL_ICE_BREAKING_TIME, src, max_interact_count = 1))
		return ITEM_INTERACT_BLOCKING
	if(!iced || QDELETED(tool) || tool.force < POOL_ICE_BREAKING_FORCE)
		return ITEM_INTERACT_BLOCKING
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] разбива[PLUR_ET_YUT(user)] лёд!"),
		span_notice("Вы разбиваете лёд."),
	)
	add_attack_logs(user, src, "broke the ice of a pool")
	break_ice()
	return ITEM_INTERACT_SUCCESS

/// Fills the container from the pool, as far as there is room and water that isn't frozen. Returns the litres moved.
/turf/simulated/floor/pool/proc/scoop(obj/item/container)
	var/datum/reagents/holder = container.reagents
	if(!pool || iced)
		return 0
	var/water_temperature = pool.temperature
	var/units = min(holder.maximum_volume - holder.total_volume, (pool.litres - pool.ice()) / POOL_LITRES_PER_UNIT)
	if(units <= 0)
		return 0
	var/before = holder.total_volume
	holder.add_reagent(/datum/reagent/water, units, reagtemp = water_temperature, no_react = TRUE)
	. = pool.take_water((holder.total_volume - before) * POOL_LITRES_PER_UNIT)
	holder.temperature_react()
	holder.handle_reactions()

/// Empties the container's water into the pool, as far as it fits. Returns the litres moved.
/turf/simulated/floor/pool/proc/pour(obj/item/container)
	var/datum/reagents/holder = container.reagents
	if(!pool || iced)
		return 0
	. = pool.add_water(holder.get_reagent_amount(/datum/reagent/water) * POOL_LITRES_PER_UNIT, holder.chem_temp)
	holder.remove_reagent(/datum/reagent/water, . / POOL_LITRES_PER_UNIT)

// MARK: Under water

/turf/simulated/floor/pool/MakeDry(wet_setting = TURF_WET_WATER, immediate = FALSE, amount = INFINITY)
	if(iced)
		return
	return ..()

/turf/simulated/floor/pool/MakeSlippery(wet_setting = TURF_WET_WATER, min_wet_time = 0, wet_time_to_add = 0, max_wet_time = MAXIMUM_WET_TIME, permanent = FALSE, should_display_overlay = TRUE)
	if(depth)
		return
	return ..()

/turf/simulated/floor/pool/add_floor_water(litres, temperature = T20C)
	if(pool?.litres > POOL_FILM_LITRES)
		return pool.add_water(litres, temperature)
	return ..()

/// Lets the puddle on the bottom go into the pool that rises over it
/turf/simulated/floor/pool/proc/absorb_puddle()
	var/datum/component/wet_floor/puddle = GetComponent(/datum/component/wet_floor)
	if(!pool || !puddle)
		return
	var/litres = min(puddle.water + puddle.ice, pool.capacity() - pool.litres)
	if(litres <= 0)
		return
	var/ice = min(puddle.ice, litres)
	// Only the amounts: the depth is being updated right now.
	pool.change_water(litres, POOL_SPECIFIC_HEAT * ((litres - ice) * pool.temperature + ice * T0C) - POOL_FREEZING_HEAT * ice)
	puddle.water = 0
	puddle.ice = 0
	puddle.check()

/turf/simulated/floor/pool/crowbar_act(mob/user, obj/item/tool)
	if(iced && tool.force >= POOL_ICE_BREAKING_FORCE)
		return try_break_ice(user, tool)
	return ..()

/turf/simulated/floor/pool/pry_tile(obj/item/tool, mob/user, silent = FALSE)
	if(depth)
		if(user)
			balloon_alert(user, "сначала слейте воду!")
		return
	return ..()

/turf/simulated/floor/pool/break_tile()
	return

/turf/simulated/floor/pool/burn_tile()
	return

#undef POOL_WATER_ALPHA
#undef POOL_ENTRY_STAMINA
#undef POOL_SWIM_STAMINA
#undef POOL_EXHAUST_CHANCE
