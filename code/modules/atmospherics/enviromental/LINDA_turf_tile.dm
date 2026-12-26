/turf/simulated/Initialize(mapload)
	. = ..()
	if(!blocks_air)
		blind_set_air(get_initial_air())

/turf/simulated/proc/get_initial_air()
	if(blocks_air)
		return new /datum/gas_mixture()
	var/datum/gas_mixture/mix = SSair.parse_gas_string(initial_gas_mix, /datum/gas_mixture)

	//acounts for changes in temperature
	var/turf/parent = parent_type
	if(temperature != initial(temperature) || temperature != initial(parent.temperature))
		mix.private_temperature = temperature
	return mix

/turf/simulated/proc/update_visuals(use_initial_air = FALSE)
	var/datum/gas_mixture/air
	if(use_initial_air)
		air = get_initial_air()
	else
		air = get_air()

	var/list/atmos_overlay_types = src.atmos_overlay_types // Cache for free performance

	if(!air) // 2019-05-14: was not able to get this path to fire in testing. Consider removing/looking at callers -Naksu
		if(atmos_overlay_types)
			for(var/overlay in atmos_overlay_types)
				vis_contents -= overlay
			src.atmos_overlay_types = null
		SSturfs_visualization.turfs_visualisation -= src
		return

	var/list/moles = air.moles
	var/list/new_overlay_types
	GAS_OVERLAYS(moles, new_overlay_types, src)

	if(atmos_overlay_types)
		for(var/overlay in atmos_overlay_types - new_overlay_types) //doesn't remove overlays that would only be added
			vis_contents -= overlay

	if(length(new_overlay_types))
		if(atmos_overlay_types)
			vis_contents += new_overlay_types - atmos_overlay_types //don't add overlays that already exist
		else
			vis_contents += new_overlay_types
		SSturfs_visualization.turfs_visualisation[src] = TRUE
	else
		SSturfs_visualization.turfs_visualisation -= src

	UNSETEMPTY(new_overlay_types)
	src.atmos_overlay_types = new_overlay_types

/// Pushes what lies on this windy tile. `wind_strength` is the dynamic pressure q = |flow|^2 * MOLES_CELLSTANDARD / moles from MILLA's record for this tile.
/turf/proc/high_pressure_movements(flow_x, flow_y, wind_strength)
	var/direction = wind_direction(flow_x, flow_y)
	if(direction == NONE)
		return
	// One force per tile; each atom divides it by its own grip.
	var/force = SSair.air_push_force_scale * max(wind_strength, 0)
	// Strong enough to knock a standing human over: people nearby hear the hole.
	if(force > 0 && force >= SSair.air_push_r_slip * MOVE_RESIST_DEFAULT)
		wind_hole_sound()
	// Objects use the tile's gravity, looked up once and only if one is here; living mobs keep their own.
	var/gravity
	var/gravity_known = FALSE
	for(var/atom/movable/M in src)
		if(QDELETED(M))
			continue

		if(M.anchored)
			continue

		if(M.pulledby)
			continue

		if(!gravity_known && !ismob(M))
			gravity = has_gravity(src)
			gravity_known = TRUE

		M.experience_pressure_difference(force, direction, gravity)

/// Plays the wind at this tile when it borders space, at most once per AIR_PUSH_SOUND_COOLDOWN.
/turf/proc/wind_hole_sound()
	return

/turf/simulated/wind_hole_sound()
	if(world.time < next_wind_hole_sound)
		return
	// Also when no space is next to it, so a tile far from the hole does not look again every cycle.
	next_wind_hole_sound = world.time + AIR_PUSH_SOUND_COOLDOWN
	for(var/direction in GLOB.cardinal)
		if(isspaceturf(get_step(src, direction)))
			play_wind_hole_sound()
			return

/// Plays the wind sound of a hole into space on this tile.
/turf/simulated/proc/play_wind_hole_sound()
	playsound(src, 'sound/effects/space_wind.ogg', 60, TRUE)

/proc/wind_direction(flow_x, flow_y)
	var/direction = NONE
	if(flow_x > 0.5)
		direction |= EAST
	if(flow_x < -0.5)
		direction |= WEST
	if(flow_y > 0.5)
		direction |= NORTH
	if(flow_y < -0.5)
		direction |= SOUTH

	return direction

/// The wind on this atom's tile pushes with `force` towards `direction`; `gravity` is the tile's gravity for non-mob atoms.
/atom/movable/proc/experience_pressure_difference(force, direction, gravity)
	if(move_resist == INFINITY)
		return AIR_PUSH_NONE

	var/resistance = max(move_resist, 1) * max(gravity, AIR_PUSH_MIN_GRAVITY)
	if(anchored)
		resistance *= MOVE_FORCE_FORCEPUSH_RATIO
	else
		resistance *= MOVE_FORCE_PUSH_RATIO

	return apply_air_push(force / resistance, direction)

/// Applies the outcome of a wind push with force ratio `r` = F / R. Returns the AIR_PUSH_* outcome.
/// Rates are in game time: a stagger at most once per AIR_PUSH_COOLDOWN, a slip or throw at most once per half of it.
/atom/movable/proc/apply_air_push(r, direction)
	// A step mid-flight would bump the thrown atom into whatever is beside its path and end the throw there.
	// No force never pushes, even with a stagger line of 0.
	if(r <= 0 || r < SSair.air_push_r_stagger || throwing)
		return AIR_PUSH_NONE
	var/since_last = world.time - last_high_pressure_movement_time
	// A movable carrying a buckled mob (chair, wheelchair, roller bed) only staggers, at most once per AIR_PUSH_COOLDOWN.
	if(r < SSair.air_push_r_slip || has_buckled_mobs())
		if(since_last < AIR_PUSH_COOLDOWN)
			return AIR_PUSH_NONE
		last_high_pressure_movement_time = world.time
		air_push(direction, r - 1)
		return AIR_PUSH_STAGGER

	if(since_last < AIR_PUSH_COOLDOWN / 2)
		return AIR_PUSH_NONE
	last_high_pressure_movement_time = world.time
	if(r >= SSair.air_push_r_throw && SSair.air_push_throw_budget >= 1)
		SSair.air_push_throw_budget--
		air_throw(direction, r)
		return AIR_PUSH_THROW
	air_slip(direction, r)
	return AIR_PUSH_SLIP

/// Stagger: one step with the wind. `strength` is r - 1, below 0 for a stagger under r = 1.
/atom/movable/proc/air_push(direction, strength)
	step(src, direction)

/// Slip: one step with the wind.
/atom/movable/proc/air_slip(direction, r)
	air_push(direction, r - 1)

/// Throw along the wind, farther and faster as r grows: a push just over the throw line goes a short way.
/atom/movable/proc/air_throw(direction, r)
	var/over_line = (r - SSair.air_push_r_throw) / max(SSair.air_push_r_throw * (AIR_PUSH_THROW_RANGE_FULL - 1), 0.001)
	var/range = clamp(round(AIR_PUSH_THROW_RANGE_MIN + (AIR_PUSH_THROW_RANGE_MAX - AIR_PUSH_THROW_RANGE_MIN) * over_line, 1), AIR_PUSH_THROW_RANGE_MIN, AIR_PUSH_THROW_RANGE_MAX)
	var/speed = clamp(round(r / AIR_PUSH_THROW_SPEED_DIVISOR, 1), 1, AIR_PUSH_THROW_SPEED_MAX)
	throw_at(get_ranged_target_turf(src, direction, range), range, speed)

/mob/living/air_push(direction, strength)
	apply_status_effect(STATUS_EFFECT_UNBALANCED)
	// A negative slowdown would speed the mob up against the wind.
	if(strength > 0)
		apply_status_effect(STATUS_EFFECT_DIRECTIONAL_SLOW, AIR_PUSH_SLOW_DURATION, REVERSE_DIR(direction), min(AIR_PUSH_SLOW_MAX, strength * AIR_PUSH_SLOW_PER_STRENGTH))

	// A player holding a movement key is slowed, not stepped.
	if(air_push_move_key_held())
		return

	if(!pulling)
		return ..()

	// Make sure we don't let go of something just because the wind pushed us into it.
	var/atom/movable/was_pulling = pulling
	. = ..()
	// We were just pulling it, so we can skip all the other stuff in start_pulling and just re-establish the pull.
	pulling = was_pulling
	was_pulling.pulledby = src

/// Whether the player is pressing a movement key right now.
/mob/living/proc/air_push_move_key_held()
	return client?.intended_direction

/mob/living/air_slip(direction, r)
	// A standing mob without no-slip shoes falls and lets go, like slipping on a wet floor.
	if(body_position != LYING_DOWN && !air_push_has_no_slip())
		stop_pulling()
		Knockdown(clamp(r * AIR_PUSH_SLIP_KNOCKDOWN_PER_R, AIR_PUSH_SLIP_KNOCKDOWN_MIN, AIR_PUSH_SLIP_KNOCKDOWN_MAX))
	// The fall does not stop the slide.
	step(src, direction)

/mob/living/air_throw(direction, r)
	stop_pulling()
	Knockdown(AIR_PUSH_THROW_KNOCKDOWN)
	return ..()

/// Whether the mob's shoes or traits keep it from falling when the wind makes it slip.
/mob/living/proc/air_push_has_no_slip()
	return HAS_TRAIT(src, TRAIT_NO_SLIP_WATER) || HAS_TRAIT(src, TRAIT_NO_SLIP_ICE) || HAS_TRAIT(src, TRAIT_NO_SLIP_ALL)

/obj/effect/wind
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'icons/effects/tile_effects.dmi'
	icon_state = "wind"
	layer = MASSIVE_OBJ_LAYER
	blend_mode = BLEND_OVERLAY
	// See comment on attempt_init.
	flags = /obj/effect::flags | INITIALIZED

// Wind has nothing it needs to initialize, and it's not surprising if it gets both created and qdeleted during an init freeze. Prevent that from causing an init sanity error.
/obj/effect/wind/attempt_init(...)
	flags |= INITIALIZED
	return

/// Draws a wind of `flow_x` and `flow_y` that pushes with `force`.
/obj/effect/wind/proc/show_wind(flow_x, flow_y, force)
	var/drawn_direction = wind_drawn_direction(flow_x, flow_y)
	if(drawn_direction != dir)
		dir = drawn_direction
	var/wanted_alpha = wind_alpha(force)
	if(abs(alpha - wanted_alpha) >= WIND_ALPHA_STEP)
		alpha = wanted_alpha

/// Vanishes over WIND_FADE_TIME.
/obj/effect/wind/proc/fade_out()
	animate(src, alpha = 0, time = WIND_FADE_TIME)
	QDEL_IN(src, WIND_FADE_TIME)

/// The one of the 8 directions closest to the flow. Unlike wind_direction(), a slight cross flow does not make it diagonal.
/proc/wind_drawn_direction(flow_x, flow_y)
	. = NONE
	// tan(22.5 degrees): halfway between straight and diagonal.
	if(abs(flow_x) > 0.414 * abs(flow_y))
		. |= flow_x > 0 ? EAST : WEST
	if(abs(flow_y) > 0.414 * abs(flow_x))
		. |= flow_y > 0 ? NORTH : SOUTH

/// How opaque a wind of this force is drawn, by what it does to a standing human: rises evenly from WIND_ALPHA_DRIFT through WIND_ALPHA_STAGGER and WIND_ALPHA_SLIP to 255 at a throw.
/proc/wind_alpha(force)
	var/ratio = force / MOVE_RESIST_DEFAULT
	if(ratio >= SSair.air_push_r_throw)
		return 255
	if(ratio >= SSair.air_push_r_slip)
		return round(LERP(WIND_ALPHA_SLIP, 255, (ratio - SSair.air_push_r_slip) / (SSair.air_push_r_throw - SSair.air_push_r_slip)), 1)
	if(ratio >= SSair.air_push_r_stagger)
		return round(LERP(WIND_ALPHA_STAGGER, WIND_ALPHA_SLIP, (ratio - SSair.air_push_r_stagger) / (SSair.air_push_r_slip - SSair.air_push_r_stagger)), 1)
	return round(LERP(WIND_ALPHA_DRIFT, WIND_ALPHA_STAGGER, ratio / SSair.air_push_r_stagger), 1)

#define INDEX_NORTH	1
#define INDEX_EAST	2
#define INDEX_SOUTH	3
#define INDEX_WEST	4

/// Initializes our adjacent turfs. If you want to avoid this, do not override it, instead set init_air to FALSE
/turf/proc/Initialize_Atmos(milla_tick)
	// This is one of two places expected to call this otherwise-unsafe method.
	var/list/connectivity = private_unsafe_recalculate_atmos_connectivity()
	var/gas_key = "[initial_gas_mix]"
	var/list/air = SSair.initial_air_rows[gas_key]
	if(!air)
		air = build_initial_air_row()
		SSair.initial_air_rows[gas_key] = air
	milla_data = connectivity[1] + list(milla_atmos_mode(), SSmapping.environments[atmos_environment]) + air + connectivity[2] + connectivity[3]
	var/turf/parent = parent_type
	if(temperature != initial(temperature) || temperature != initial(parent.temperature))
		// milla_data is a new list, so this never writes into the shared row.
		milla_data[length(connectivity[1]) + 2 + length(air)] = temperature

/// Builds the initial MILLA air row for `initial_gas_mix`, before any temperature override: the 21 gas amounts, then the temperature.
/turf/proc/build_initial_air_row()
	PRIVATE_PROC(TRUE)
	var/datum/gas_mixture/mix = SSair.parse_gas_string(initial_gas_mix)
	var/static/list/gas_cache
	if(!gas_cache)
		gas_cache = subtypesof(/datum/gas)
	mix.assert_gases(arglist(gas_cache))
	var/list/cached_moles = mix.moles
	return list(
		cached_moles[/datum/gas/oxygen],
		cached_moles[/datum/gas/carbon_dioxide],
		cached_moles[/datum/gas/nitrogen],
		cached_moles[/datum/gas/plasma],
		cached_moles[/datum/gas/nitrous_oxide],
		cached_moles[/datum/gas/agent_b],
		cached_moles[/datum/gas/hydrogen],
		cached_moles[/datum/gas/water_vapor],
		cached_moles[/datum/gas/tritium],
		cached_moles[/datum/gas/bz],
		cached_moles[/datum/gas/pluoxium],
		cached_moles[/datum/gas/miasma],
		cached_moles[/datum/gas/freon],
		cached_moles[/datum/gas/nitrium],
		cached_moles[/datum/gas/healium],
		cached_moles[/datum/gas/proto_nitrate],
		cached_moles[/datum/gas/zauker],
		cached_moles[/datum/gas/halon],
		cached_moles[/datum/gas/helium],
		cached_moles[/datum/gas/antinoblium],
		cached_moles[/datum/gas/hypernoblium],
		mix.private_temperature
	)

/turf/simulated/Initialize_Atmos(milla_tick)
	..()
	update_visuals(TRUE)

/turf/proc/recalculate_atmos_connectivity()
	if(!SSair.turfs_loaded)
		return
	var/datum/milla_safe/recalculate_atmos_connectivity/milla = new()
	milla.invoke_async(src)
	if(length(SSair.auto_refill_alarms))
		notify_auto_refill_alarms(src)

/datum/milla_safe/recalculate_atmos_connectivity

/datum/milla_safe/recalculate_atmos_connectivity/on_run(turf/T)
	if(!istype(T))
		return

	// This is one of two places expected to call this otherwise-unsafe method.
	var/list/connectivity = T.private_unsafe_recalculate_atmos_connectivity()

	var/list/airtight = connectivity[1]
	var/list/vertical = connectivity[3]
	RUSTLIB_CALL(milla_set_tile_airtight, T, airtight[1], airtight[2], airtight[3], airtight[4], vertical[1], vertical[2])
	reset_superconductivity(T)
	reduce_superconductivity(T, connectivity[2])

/// The turf above (UP) or below (DOWN) that MILLA could join with this one, or null. MILLA joins only the tiles at the
/// same x and y on linked levels; a reservation's turf above or below can be elsewhere on its level, and is left out
/// so the open bits never claim a pair MILLA would not open.
/turf/proc/milla_vertical_turf(dir)
	var/turf/other = dir == UP ? GET_TURF_ABOVE(src) : GET_TURF_BELOW(src)
	if(other && other != get_step(src, dir))
		return null
	return other

/// This method is unsafe to use because it only updates milla_* properties, but does not write them to MILLA. Use recalculate_atmos_connectivity() instead.
/// Returns list(airtight N/E/S/W, superconductivity N/E/S/W, open up/down).
/turf/proc/private_unsafe_recalculate_atmos_connectivity()
	if(blocks_air)
		var/milla_atmos_airtight = list(TRUE, TRUE, TRUE, TRUE)
		var/milla_superconductivity = list(0, 0, 0, 0)
		return list(milla_atmos_airtight, milla_superconductivity, list(FALSE, FALSE))

	// Open to the turf above or below as tgstation's can_atmos_pass decides it: air leaves us that way, enters the other
	// turf that way, and neither blocks air. Objects never block vertical air.
	var/turf/above = milla_vertical_turf(UP)
	var/turf/below = milla_vertical_turf(DOWN)
	var/list/milla_vertical = list(
		!!(above && !above.blocks_air && zAirOut(UP, above) && above.zAirIn(UP, src)),
		!!(below && !below.blocks_air && zAirOut(DOWN, below) && below.zAirIn(DOWN, src)))

	// The loop below does what CanAtmosPass() does for the objects here; both skip the ones being deleted.
	var/milla_atmos_airtight = list(FALSE, FALSE, FALSE, FALSE)

	var/milla_superconductivity = list(
		OPEN_HEAT_TRANSFER_COEFFICIENT,
		OPEN_HEAT_TRANSFER_COEFFICIENT,
		OPEN_HEAT_TRANSFER_COEFFICIENT,
		OPEN_HEAT_TRANSFER_COEFFICIENT)

	for(var/obj/O in src)
		if(isitem(O))
			// Items can't block atmos.
			continue
		if(QDELING(O))
			// It's on its way out, so it's not blocking anything.
			continue
		if(!O.CanAtmosPass(NORTH))
			milla_atmos_airtight[INDEX_NORTH] = TRUE
			milla_superconductivity[INDEX_NORTH] = min(milla_superconductivity[INDEX_NORTH], SEALED_HEAT_TRANSFER_COEFFICIENT)
		if(!O.CanAtmosPass(EAST))
			milla_atmos_airtight[INDEX_EAST] = TRUE
			milla_superconductivity[INDEX_EAST] = min(milla_superconductivity[INDEX_EAST], SEALED_HEAT_TRANSFER_COEFFICIENT)
		if(!O.CanAtmosPass(SOUTH))
			milla_atmos_airtight[INDEX_SOUTH] = TRUE
			milla_superconductivity[INDEX_SOUTH] = min(milla_superconductivity[INDEX_SOUTH], SEALED_HEAT_TRANSFER_COEFFICIENT)
		if(!O.CanAtmosPass(WEST))
			milla_atmos_airtight[INDEX_WEST] = TRUE
			milla_superconductivity[INDEX_WEST] = min(milla_superconductivity[INDEX_WEST], SEALED_HEAT_TRANSFER_COEFFICIENT)
		milla_superconductivity[INDEX_NORTH] = min(milla_superconductivity[INDEX_NORTH], O.get_superconductivity(NORTH))
		milla_superconductivity[INDEX_EAST] = min(milla_superconductivity[INDEX_EAST], O.get_superconductivity(EAST))
		milla_superconductivity[INDEX_SOUTH] = min(milla_superconductivity[INDEX_SOUTH], O.get_superconductivity(SOUTH))
		milla_superconductivity[INDEX_WEST] = min(milla_superconductivity[INDEX_WEST], O.get_superconductivity(WEST))

	return list(milla_atmos_airtight, milla_superconductivity, milla_vertical)

#undef INDEX_NORTH
#undef INDEX_EAST
#undef INDEX_SOUTH
#undef INDEX_WEST

/proc/typecache_of_gases_with_no_overlays()
	. = list()
	for(var/gastype in subtypesof(/datum/gas))
		var/datum/gas/gasvar = gastype
		if(!initial(gasvar.gas_overlay))
			.[gastype] = TRUE
