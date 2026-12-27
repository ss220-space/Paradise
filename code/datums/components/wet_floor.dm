/datum/component/wet_floor
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS
	can_transfer = TRUE
	var/highest_strength = TURF_DRY
	var/lube_flags = NONE //why do we have this?
	/// Time left of the lube and the permafrost, in deciseconds, by their TURF_WET_ flags as text
	var/list/time_left_list
	/// Water and ice on the floor, in litres of water
	var/water = 0
	var/ice = 0
	/// Whether cold air made the permafrost as slippery as ice. It melts into water then, instead of drying.
	var/permafrost_iced = FALSE
	/// The TURF_WET_ flags of the water, the ice and the iced permafrost as of the last check()
	var/water_flags = NONE
	/// Whether there was a puddle here as of the last check()
	var/puddle = FALSE
	/// Whether the next pass has to check() what is on the floor
	var/stale = FALSE
	/// world.time up to which the exchange with the air is done
	var/last_exchange = 0
	/// world.time from which the floor looks at its air again. Null for one that does so in the next pass.
	var/next_look
	/// Whether the floor is in SSwet_floors.due
	var/is_due = FALSE
	var/static/mutable_appearance/permafrost_overlay = mutable_appearance('icons/effects/water.dmi', "ice_floor")
	var/static/mutable_appearance/ice_overlay = mutable_appearance('icons/effects/water.dmi', "ice_floor")
	var/static/mutable_appearance/water_overlay = mutable_appearance('icons/effects/water.dmi', "wet_floor_static")
	var/static/mutable_appearance/puddle_overlay
	var/static/mutable_appearance/generic_turf_overlay = mutable_appearance('icons/effects/water.dmi', "wet_static")
	var/current_overlay
	var/permanent = FALSE
	var/last_process = 0
	/// Should we display an overlay for this component? Useful mainly for turfs
	/// that already look wets or just don't need the visuals for any other reason.
	var/should_display_overlay = TRUE

/datum/component/wet_floor/InheritComponent(datum/newcomp, orig, strength, duration_minimum, duration_add, duration_maximum, _permanent, _should_display_overlay)
	if(!newcomp) //We are getting passed the arguments of a would-be new component, but not a new component
		add_wet(arglist(args.Copy(3)))
	else //We are being passed in a full blown component
		var/datum/component/wet_floor/WF = newcomp //Lets make an assumption
		if(WF.gc()) //It dried since its last pass
			return
		for(var/i in WF.time_left_list)
			add_wet(text2num(i), WF.time_left_list[i])
		permafrost_iced ||= WF.permafrost_iced
		take_over_litres(WF)
		check(TRUE)

/datum/component/wet_floor/Initialize(strength, duration_minimum, duration_add, duration_maximum, _permanent = FALSE, _should_display_overlay = TRUE)
	if(!issimulatedturf(parent))
		return COMPONENT_INCOMPATIBLE
	should_display_overlay = _should_display_overlay
	add_wet(strength, duration_minimum, duration_add, duration_maximum, _permanent, _should_display_overlay)
	permanent = _permanent
	if(!permanent)
		START_PROCESSING(SSwet_floors, src)
	addtimer(CALLBACK(src, PROC_REF(gc), TRUE), 1) //GC after initialization.
	last_process = world.time

/datum/component/wet_floor/RegisterWithParent()
	RegisterSignal(parent, COMSIG_TURF_IS_WET, PROC_REF(is_wet))
	RegisterSignal(parent, COMSIG_TURF_MAKE_DRY, PROC_REF(dry))

/datum/component/wet_floor/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_TURF_IS_WET, COMSIG_TURF_MAKE_DRY))

/datum/component/wet_floor/Destroy()
	STOP_PROCESSING(SSwet_floors, src)
	if(is_due)
		SSwet_floors.due -= src
	var/turf/T = parent
	var/datum/component/wet_floor/heir = T.GetComponent(/datum/component/wet_floor)
	if(heir && heir != src)
		// This one was merged into the wet floor the turf had, and never joined the turf itself.
		parent = null
		return ..()
	qdel(T.GetComponent(/datum/component/slippery))
	if(istype(T)) //If this is false there is so many things wrong with it.
		T.cut_overlay(current_overlay)
	else
		stack_trace("Warning: Wet floor component wasn't on a turf when being destroyed! This is really bad!")
	return ..()

/datum/component/wet_floor/proc/update_overlay()
	if(!should_display_overlay)
		if(!current_overlay)
			return

		var/turf/parent_turf = parent
		parent_turf.cut_overlay(current_overlay)
		current_overlay = null
		return

	var/intended
	if(!isfloorturf(parent))
		intended = generic_turf_overlay
	else
		switch(highest_strength)
			if(TURF_WET_PERMAFROST)
				intended = permafrost_overlay
			if(TURF_WET_ICE)
				intended = ice_overlay
			else
				if(puddle && !puddle_overlay)
					puddle_overlay = make_puddle_overlay()
				intended = puddle ? puddle_overlay : water_overlay
	if(current_overlay != intended)
		var/turf/parent_turf = parent
		parent_turf.cut_overlay(current_overlay)
		parent_turf.add_overlay(intended)
		current_overlay = intended

/// The shine of a damp floor under a sheet of water
/datum/component/wet_floor/proc/make_puddle_overlay()
	var/mutable_appearance/look = mutable_appearance('icons/effects/water.dmi', "wet_floor_static")
	var/mutable_appearance/sheet = mutable_appearance('icons/misc/beach.dmi', "water_shallow")
	sheet.alpha = 170
	look.overlays += sheet
	return look

/// What someone who examines the floor learns about it. Null if there is nothing to see.
/datum/component/wet_floor/proc/examine_text()
	if(!should_display_overlay || (!water && !ice && !length(time_left_list)))
		return null
	if(highest_strength == TURF_WET_ICE || highest_strength == TURF_WET_PERMAFROST)
		return span_notice("Пол покрыт льдом.")
	if(water >= WET_FLOOR_PUDDLE_LITRES)
		return span_notice("На полу лужа, в ней около [round(water, 1)] л воды.")
	return span_notice("Пол влажный.")

/datum/component/wet_floor/proc/AfterSlip(mob/living/slipped)
	if(highest_strength != TURF_WET_LUBE)
		return

	slipped.Confused(8 SECONDS)

/datum/component/wet_floor/proc/update_flags()
	var/intensity
	lube_flags = SLIPPERY_TURF
	switch(highest_strength)
		if(TURF_WET_WATER)
			intensity = SLIPPERY_TIME_WATER
			lube_flags |= NO_SLIP_WHEN_WALKING
		if(TURF_WET_LUBE)
			intensity = SLIPPERY_TIME_LUBE
			lube_flags |= (SLIDE|SLIP_IGNORE_NO_SLIP_WATER|SLIP_WHEN_LYING)
		if(TURF_WET_ICE)
			intensity = SLIPPERY_TIME_ICE
			lube_flags |= (SLIDE|SLIP_IGNORE_NO_SLIP_WATER|SLIP_WHEN_LYING)
		if(TURF_WET_PERMAFROST)
			intensity = SLIPPERY_TIME_ICE
			lube_flags |= (SLIDE_ICE|SLIP_IGNORE_NO_SLIP_WATER)
		else
			qdel(parent.GetComponent(/datum/component/slippery))
			return

	if(length(time_left_list)) //Lube and permafrost leave a floor that is slippery already as it is
		parent.LoadComponent(/datum/component/slippery, intensity, 0, lube_flags, CALLBACK(src, PROC_REF(AfterSlip)))
	else
		parent.AddComponent(/datum/component/slippery, intensity, 0, lube_flags, CALLBACK(src, PROC_REF(AfterSlip)))

/datum/component/wet_floor/proc/dry(datum/source, strength = TURF_WET_WATER, immediate = FALSE, duration_decrease = INFINITY)
	SIGNAL_HANDLER

	for(var/i in time_left_list)
		if(text2num(i) <= strength)
			time_left_list[i] = max(0, time_left_list[i] - duration_decrease)
	if(strength >= TURF_WET_WATER)
		water = max(0, water - duration_decrease * WET_FLOOR_LITRES_PER_TIME)
	if(strength >= TURF_WET_ICE)
		ice = max(0, ice - duration_decrease * WET_FLOOR_LITRES_PER_TIME)
	stale = TRUE
	if(immediate)
		check()

/datum/component/wet_floor/process()
	if(length(time_left_list))
		process_timers()
	last_process = world.time
	if(stale)
		check()
	if((water || ice) && !is_due && !QDELETED(src) && world.time >= next_look)
		is_due = TRUE
		SSwet_floors.due += src

/// Dries the lube and the permafrost by the temperature of the air
/datum/component/wet_floor/proc/process_timers()
	var/turf/simulated/T = parent
	var/diff = world.time - last_process
	var/datum/gas_mixture/air = T.get_air()
	var/t = air ? air.temperature() : T.temperature
	stale = TRUE
	if(t <= T0C)
		permafrost_iced = !!time_left_list["[TURF_WET_PERMAFROST]"]
		return
	if(permafrost_iced) //Ice melts into water!
		permafrost_iced = FALSE
		var/time_left = time_left_list["[TURF_WET_PERMAFROST]"]
		time_left_list -= "[TURF_WET_PERMAFROST]"
		add_wet(TURF_WET_WATER, time_left)
	var/decrease = t >= T100C ? INFINITY : ((t - T0C) / SSwet_floors.temperature_coeff) * (diff / SSwet_floors.time_ratio)
	for(var/i in time_left_list)
		time_left_list[i] = max(0, time_left_list[i] - decrease)

/datum/component/wet_floor/proc/update_strength()
	highest_strength = 0 //Not bitflag.
	for(var/i in time_left_list)
		highest_strength = max(highest_strength, text2num(i))
	water_flags = (water ? TURF_WET_WATER : NONE) | (ice ? TURF_WET_ICE : NONE)
	if(permafrost_iced && LAZYACCESS(time_left_list, "[TURF_WET_PERMAFROST]"))
		water_flags |= TURF_WET_ICE
		highest_strength = max(highest_strength, TURF_WET_ICE)
	if(water || ice)
		highest_strength = max(highest_strength, ice >= water ? TURF_WET_ICE : TURF_WET_WATER)

/datum/component/wet_floor/proc/is_wet()
	SIGNAL_HANDLER

	. = water_flags
	for(var/i in time_left_list)
		. |= text2num(i)

/datum/component/wet_floor/PreTransfer()
	var/turf/O = parent
	O.cut_overlay(current_overlay)
	//That turf is no longer slippery, we're out of here
	//Slippery components don't transfer due to callbacks
	qdel(O.GetComponent(/datum/component/slippery))

/datum/component/wet_floor/PostTransfer()
	if(!issimulatedturf(parent))
		return COMPONENT_INCOMPATIBLE
	var/turf/T = parent
	if(T.GetComponent(/datum/component/wet_floor))
		return //That one inherits this one and shows it
	T.add_overlay(current_overlay)
	//Make sure to add/update any slippery component on the new turf (update_flags calls LoadComponent)
	update_flags()

	//NB it's possible we get deleted after this, due to inherit

/datum/component/wet_floor/proc/add_wet(type, duration_minimum = 0, duration_add = 0, duration_maximum = MAXIMUM_WET_TIME, _permanent = FALSE, _should_display_overlay = TRUE)
	var/static/list/allowed_types = list(TURF_WET_WATER, TURF_WET_LUBE, TURF_WET_ICE, TURF_WET_PERMAFROST)
	if(duration_minimum <= 0 || !type)
		return FALSE
	if(type in allowed_types)
		return _do_add_wet(type, duration_minimum, duration_add, duration_maximum)
	else
		. = NONE
		for(var/i in allowed_types)
			if(!(type & i))
				continue
			. |= _do_add_wet(i, duration_minimum, duration_add, duration_maximum)
	if(_permanent)
		permanent = TRUE
		STOP_PROCESSING(SSwet_floors, src)

	should_display_overlay = _should_display_overlay

/datum/component/wet_floor/proc/_do_add_wet(type, duration_minimum, duration_add, duration_maximum)
	if(type == TURF_WET_WATER || type == TURF_WET_ICE)
		var/held = type == TURF_WET_ICE ? ice : water
		var/least = duration_minimum * WET_FLOOR_LITRES_PER_TIME
		var/most = duration_maximum * WET_FLOOR_LITRES_PER_TIME
		// More than `most` can be here already: a time never takes water away.
		var/missing = max((held ? clamp(held + duration_add * WET_FLOOR_LITRES_PER_TIME, least, most) : min(least, most)) - held, 0)
		if(type == TURF_WET_ICE)
			add_litres(0, missing)
		else
			add_litres(missing)
		check(TRUE)
		return TRUE
	var/time = 0
	if(LAZYACCESS(time_left_list, "[type]"))
		time = clamp(LAZYACCESS(time_left_list, "[type]") + duration_add, duration_minimum, duration_maximum)
	else
		time = min(duration_minimum, duration_maximum)
	LAZYSET(time_left_list, "[type]", time)
	check(TRUE)
	return TRUE

/datum/component/wet_floor/proc/gc(on_init = FALSE)
	if(!LAZYLEN(time_left_list) && !water && !ice)
		if(on_init && !stale) //One that was dried since is stale
			var/turf/T = parent
			stack_trace("Warning: Wet floor component gc'd right after initialization! What a waste of time and CPU! Type = [T? T.type : "ERROR - NO PARENT"], Location = [istype(T)? AREACOORD(T) : "ERROR - INVALID PARENT"].")
		qdel(src)
		return TRUE
	return FALSE

/datum/component/wet_floor/proc/check(force_update = FALSE)
	stale = FALSE
	for(var/i in time_left_list)
		if(time_left_list[i] <= 0)
			time_left_list -= i
	if(water <= WET_FLOOR_TRACE_LITRES)
		water = 0
	if(ice <= WET_FLOOR_TRACE_LITRES)
		ice = 0
	var/old_strength = highest_strength
	var/was_puddle = puddle
	update_strength()
	puddle = water >= WET_FLOOR_PUDDLE_LITRES
	if(highest_strength != old_strength || force_update)
		update_overlay()
		update_flags()
	else if(puddle != was_puddle)
		update_overlay()
	gc()

// MARK: Water and ice

/// Puts water and ice on the floor, as much as fits. Returns the litres that did.
/datum/component/wet_floor/proc/add_litres(new_water, new_ice = 0)
	var/offered = new_water + new_ice
	if(offered <= 0)
		return 0
	. = min(offered, WET_FLOOR_LITRES - water - ice)
	if(. <= 0)
		return 0
	if(!water && !ice)
		last_exchange = world.time
		next_look = null
	water += new_water * . / offered
	ice += new_ice * . / offered
	check()

/// Takes water off the floor, as much as isn't frozen. Returns the litres taken.
/datum/component/wet_floor/proc/take_litres(litres)
	. = clamp(litres, 0, water)
	water -= .
	check()

/// Moves the water and the ice of another wet floor here, as much as fits. The rest is lost.
/datum/component/wet_floor/proc/take_over_litres(datum/component/wet_floor/other)
	var/moved_water = other.water
	var/moved_ice = other.ice
	other.water = 0
	other.ice = 0
	other.stale = TRUE
	add_litres(moved_water, moved_ice)

/// Trades with the air of the tile, `air`, for the game time since the last exchange. A floor inside a closed turf has no air: null.
/datum/component/wet_floor/proc/exchange_until_now(datum/gas_mixture/air)
	var/elapsed = (world.time - last_exchange) / (1 SECONDS)
	last_exchange = world.time
	if(isnull(next_look))
		// Floors that got wet together take turns from here on.
		var/turf/tile = parent
		next_look = world.time + (1 + (tile.x + 2 * tile.y) % (WET_FLOOR_LOOK_TIME / (1 SECONDS))) SECONDS
	else
		next_look = world.time + WET_FLOOR_LOOK_TIME
	if(air)
		exchange(air, elapsed)

/**
 * Freezes, melts and dries what is on the floor for `seconds`, with the heat of the air over it, `air`. Returns FALSE, with the air unchanged, if all of it is at rest.
 *
 * Freezing and melting move the air towards 0 C and stop short of it.
 * Drying moves the vapor towards a share of what the air can hold at the temperature it ends at. That amount falls slower than along its tangent,
 * so a step that follows the tangent stops short of the balance too, however long it is.
 * Leaves the look of the floor to the next pass, and asks for a look at the air in it while there is more to freeze or melt.
 */
/datum/component/wet_floor/proc/exchange(datum/gas_mixture/air, seconds)
	if(seconds <= 0)
		return FALSE
	if(air.total_moles() < WET_FLOOR_LEAST_MOLES)
		if(water)
			ice += water
			water = 0
			stale = TRUE
		return FALSE
	. = FALSE
	var/capacity = air.heat_capacity()
	var/temperature = air.temperature()

	var/warmth = temperature - T0C
	if(warmth > WET_FLOOR_REST_TEMPERATURE ? ice : (warmth < -WET_FLOOR_REST_TEMPERATURE && water))
		// Litres that melt, or that freeze if negative.
		var/melted = capacity * (1 - NUM_E ** (-POOL_HEAT_TRANSFER * seconds / capacity)) * warmth / POOL_FREEZING_HEAT
		melted = clamp(melted, -water, ice)
		water += melted
		ice -= melted
		temperature -= melted * POOL_FREEZING_HEAT / capacity
		stale = TRUE
		. = TRUE
		warmth = temperature - T0C
		if(warmth > WET_FLOOR_REST_TEMPERATURE ? ice : (warmth < -WET_FLOOR_REST_TEMPERATURE && water))
			next_look = null
	var/moles = water ? moles_to_dry(air, temperature, capacity, seconds) : 0
	if(moles)
		temperature -= moles * POOL_EVAPORATION_HEAT / (capacity + moles * SPECIFIC_HEAT_WATER_VAPOR)
		water = max(water - moles / POOL_MOLES_PER_LITRE, 0)
		if(water <= WET_FLOOR_TRACE_LITRES)
			water = 0
			stale = TRUE
		else if((ice >= water) != (highest_strength == TURF_WET_ICE) || puddle != (water >= WET_FLOOR_PUDDLE_LITRES))
			stale = TRUE
		. = TRUE
	if(.)
		air.add_vapor(moles, temperature)

/// How many moles of the water dry in `seconds` into air of `temperature` kelvin and `capacity` joules per kelvin. 0 at rest.
/datum/component/wet_floor/proc/moles_to_dry(datum/gas_mixture/air, temperature, capacity, seconds)
	// Past the boiling point the saturation pressure says nothing about air at normal pressure.
	var/aim_temperature = min(temperature, POOL_BOILING_TEMPERATURE)
	var/aim = (water + ice < WET_FLOOR_DAMP_LITRES ? WET_FLOOR_DAMP_VAPOR_SHARE : POOL_VAPOR_SHARE) * WATER_SATURATION_MOLES(aim_temperature)
	var/vapor = air.moles[/datum/gas/water_vapor] || 0
	if(vapor >= aim * (1 - POOL_REST_VAPOR))
		return 0
	var/way = 1 - NUM_E ** (-seconds * clamp(water / WET_FLOOR_COVER_LITRES, WET_FLOOR_LEAST_COVER, 1) / WET_FLOOR_VAPOR_TIME)
	. = min(way * (aim - vapor) / (1 + way * aim * WET_FLOOR_VAPOR_SLOPE * POOL_EVAPORATION_HEAT / capacity), water * POOL_MOLES_PER_LITRE)
	if(. < MOLAR_ACCURACY * 2)
		return 0
