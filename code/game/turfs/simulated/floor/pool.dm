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
	else if(depth)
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

/// Changes the look, the steps and what the water does to things on the turf to those of a depth step
/turf/simulated/floor/pool/proc/set_depth(new_depth)
	if(depth == new_depth)
		return
	var/old_depth = depth
	depth = new_depth

	if(old_depth)
		RemoveElement(/datum/element/immerse, old_depth == POOL_DEPTH_DEEP ? "immerse_deep" : "immerse", POOL_WATER_ALPHA)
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
	if(new_depth)
		AddElement(/datum/element/immerse, new_depth == POOL_DEPTH_DEEP ? "immerse_deep" : "immerse", POOL_WATER_ALPHA)

	switch(new_depth)
		if(POOL_DEPTH_DRY)
			icon = 'icons/turf/floors.dmi'
			icon_state = /turf/simulated/floor/pool::icon_state
		if(POOL_DEPTH_SHALLOW)
			icon = 'icons/misc/beach.dmi'
			icon_state = "seashallow"
		if(POOL_DEPTH_DEEP)
			icon = 'icons/misc/beach.dmi'
			icon_state = "seadeep"
	footstep = new_depth ? FOOTSTEP_WATER : initial(footstep)
	barefootstep = new_depth ? FOOTSTEP_WATER : initial(barefootstep)
	clawfootstep = new_depth ? FOOTSTEP_WATER : initial(clawfootstep)
	heavyfootstep = new_depth ? FOOTSTEP_WATER : initial(heavyfootstep)

/turf/simulated/floor/pool/examine(mob/user)
	. = ..()
	switch(depth)
		if(POOL_DEPTH_DRY)
			. += span_notice(pool?.litres > POOL_FILM_LITRES ? "На дне осталось немного воды." : "Воды в нём нет.")
		if(POOL_DEPTH_SHALLOW)
			. += span_notice("Воды здесь по колено.")
		if(POOL_DEPTH_DEEP)
			. += span_notice("Здесь глубоко, придётся плыть.")
	. += span_notice("Открытой ёмкостью можно зачерпнуть воду <b>(ЛКМ)</b> или вылить её сюда <b>(ПКМ)</b>.")

// MARK: Containers

/turf/simulated/floor/pool/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!tool.reagents || !tool.is_open_container())
		return ..()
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

/// Fills the container from the pool, as far as there is room and water. Returns the litres moved.
/turf/simulated/floor/pool/proc/scoop(obj/item/container)
	var/datum/reagents/holder = container.reagents
	if(!pool)
		return 0
	var/water_temperature = pool.temperature
	var/units = min(holder.maximum_volume - holder.total_volume, pool.litres / POOL_LITRES_PER_UNIT)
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
	if(!pool)
		return 0
	. = pool.add_water(holder.get_reagent_amount(/datum/reagent/water) * POOL_LITRES_PER_UNIT, holder.chem_temp)
	holder.remove_reagent(/datum/reagent/water, . / POOL_LITRES_PER_UNIT)

// MARK: Under water

/turf/simulated/floor/pool/MakeSlippery(wet_setting = TURF_WET_WATER, min_wet_time = 0, wet_time_to_add = 0, max_wet_time = MAXIMUM_WET_TIME, permanent = FALSE, should_display_overlay = TRUE)
	if(depth)
		return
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
