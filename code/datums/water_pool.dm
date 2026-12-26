/// How closely an exchange has to find the water's end temperature, in kelvin
#define POOL_SOLVER_PRECISION 0.0001
/// The most halvings the search for the end temperature takes
#define POOL_SOLVER_STEPS 30
/// How often an exchange may lower the evaporation to what the pool still holds before it evaporates nothing
#define POOL_SOLVER_TRIES 5
/// Water splashed over a swimmer in each pass, in units of water_act()
#define POOL_SWIMMER_VOLUME 100
/// Swimmers are told that the water is warm above this and chilly below that, in kelvin
#define POOL_WARM_TEMPERATURE (T0C + 35)
#define POOL_CHILLY_TEMPERATURE (T0C + 18)

/**
 * The water of all the pool turfs that touch one another.
 *
 * Holds litres and one temperature, and trades heat and water vapor with the air above its tiles.
 * Pool turfs join and leave it by themselves, see /turf/simulated/floor/pool.
 */
/datum/water_pool
	/// The turfs that hold the water
	var/list/turf/simulated/floor/pool/tiles = list()
	/// Living mobs on the tiles
	var/list/mob/living/swimmers = list()
	/// Panels that control this pool
	var/list/obj/machinery/pool_panel/panels = list()
	/// Water in the pool, in litres
	var/litres = 0
	/// Temperature of the water, in kelvin
	var/temperature = T20C
	/// Litres and kelvins that are too small for `litres` and `temperature` to show, carried into the next change
	var/litres_rest = 0
	var/temperature_rest = 0
	/// One of the POOL_DEPTH_ steps
	var/depth = POOL_DEPTH_DRY
	/// world.time up to which the exchange with the air is done, null until the first pass after the pool got water
	var/last_exchange
	/// world.time before which a pool at rest doesn't look at its air
	var/rest_until = 0

/datum/water_pool/Destroy()
	STOP_PROCESSING(SSobj, src)
	for(var/turf/simulated/floor/pool/tile as anything in tiles)
		tile.pool = null
		tile.set_depth(POOL_DEPTH_DRY)
	for(var/obj/machinery/pool_panel/panel as anything in panels)
		panel.pool = null
	tiles.Cut()
	swimmers.Cut()
	panels.Cut()
	return ..()

/// Most water the pool can hold, in litres
/datum/water_pool/proc/capacity()
	return length(tiles) * POOL_TILE_LITRES

// MARK: Tiles

/// Takes in a turf that belongs to no pool, with `new_litres` of water in it
/datum/water_pool/proc/add_tile(turf/simulated/floor/pool/tile, new_litres = 0, new_temperature = T20C)
	tile.pool = src
	tiles += tile
	for(var/mob/living/swimmer in tile)
		swimmers |= swimmer
	if(new_litres)
		change_water(new_litres, POOL_SPECIFIC_HEAT * new_litres * new_temperature)
	update_depth()
	tile.set_depth(depth)

/// Lets a turf go. Its share of the water goes with it, and what is left falls apart into several pools if the turf held them together.
/datum/water_pool/proc/remove_tile(turf/simulated/floor/pool/tile)
	if(!(tile in tiles))
		return
	var/share = litres / length(tiles)
	tile.pool = null
	tiles -= tile
	for(var/mob/living/swimmer as anything in swimmers)
		if(swimmer.loc == tile)
			swimmers -= swimmer
	if(!length(tiles))
		qdel(src)
		return
	take_water(share)
	split()

/// Takes in all the tiles, water, swimmers and panels of another pool and deletes it
/datum/water_pool/proc/absorb(datum/water_pool/other)
	for(var/turf/simulated/floor/pool/tile as anything in other.tiles)
		tile.pool = src
	for(var/obj/machinery/pool_panel/panel as anything in other.panels)
		panel.pool = src
	tiles += other.tiles
	swimmers |= other.swimmers
	panels |= other.panels
	other.tiles.Cut()
	other.swimmers.Cut()
	other.panels.Cut()
	if(other.litres)
		change_water(other.litres, POOL_SPECIFIC_HEAT * other.litres * other.temperature)
		litres_rest += other.litres_rest
	qdel(other)
	depth = null
	update_depth()

/// Gives every group of tiles that no longer touches the first one a pool of its own, with its share of the water
/datum/water_pool/proc/split()
	var/list/unseen = list()
	for(var/tile in tiles)
		unseen[tile] = TRUE
	var/litres_per_tile = litres / length(tiles)
	var/first = TRUE
	while(length(unseen))
		var/list/group = list(unseen[1])
		unseen -= group[1]
		for(var/i = 1, i <= length(group), i++)
			for(var/direction in GLOB.cardinal)
				var/turf/neighbor = get_step(group[i], direction)
				if(neighbor && unseen[neighbor])
					unseen -= neighbor
					group += neighbor
		if(first)
			first = FALSE
			continue
		var/datum/water_pool/part = new()
		part.tiles += group
		tiles -= group
		for(var/turf/simulated/floor/pool/tile as anything in group)
			tile.pool = part
			for(var/mob/living/swimmer in tile)
				swimmers -= swimmer
				part.swimmers += swimmer
		var/share = take_water(litres_per_tile * length(group))
		part.depth = null
		part.change_water(share, POOL_SPECIFIC_HEAT * share * temperature)
		part.update_depth()
	update_depth()

/// Sets the depth step from the water per tile and passes a change on to the tiles
/datum/water_pool/proc/update_depth()
	var/litres_per_tile = length(tiles) ? litres / length(tiles) : 0
	var/new_depth = POOL_DEPTH_DRY
	if(litres_per_tile >= POOL_DEEP_LITRES)
		new_depth = POOL_DEPTH_DEEP
	else if(litres_per_tile >= POOL_SHALLOW_LITRES)
		new_depth = POOL_DEPTH_SHALLOW
	if(new_depth == depth)
		return
	depth = new_depth
	for(var/turf/simulated/floor/pool/tile as anything in tiles)
		tile.set_depth(depth)

// MARK: Water and heat

/**
 * Changes the amount of water and the heat it holds, counted from 0 K, together.
 *
 * What rounding cuts off is kept for the next change: a full pool is so large a number that the vapor of one pass would vanish in it.
 * Leaves the depth alone, so that it is safe to call while the air is being changed: update_depth() does what mobs notice.
 */
/datum/water_pool/proc/change_water(litres_change, heat_change)
	var/wanted = litres_change + litres_rest
	var/new_litres = max(litres + wanted, 0)
	litres_rest = new_litres ? wanted - (new_litres - litres) : 0
	litres = new_litres
	if(litres)
		wanted = (heat_change - POOL_SPECIFIC_HEAT * litres_change * temperature) / (POOL_SPECIFIC_HEAT * litres) + temperature_rest
		var/new_temperature = max(temperature + wanted, TCMB)
		temperature_rest = wanted - (new_temperature - temperature)
		temperature = new_temperature
	else
		temperature_rest = 0
	if(litres > POOL_FILM_LITRES && !(datum_flags & DF_ISPROCESSING))
		last_exchange = null
		START_PROCESSING(SSobj, src)

/// Pours in water of a given temperature, as much as fits. Returns the litres that went in.
/datum/water_pool/proc/add_water(amount, water_temperature)
	amount = min(amount, capacity() - litres)
	if(amount <= 0)
		return 0
	change_water(amount, POOL_SPECIFIC_HEAT * amount * water_temperature)
	update_depth()
	rest_until = 0
	return amount

/// Takes out water, as much as there is. Returns the litres that came out, at the pool's temperature.
/datum/water_pool/proc/take_water(amount)
	amount = min(amount, litres)
	if(amount <= 0)
		return 0
	change_water(-amount, -POOL_SPECIFIC_HEAT * amount * temperature)
	update_depth()
	return amount

/// Warms the water by `joules`, or cools it if they are negative. Everything that heats a pool other than its air goes through here.
/datum/water_pool/proc/add_heat(joules)
	if(litres <= 0)
		return
	change_water(0, joules)
	rest_until = 0

/// Moles of water vapor the pool aims at in a tile of air above water of `water_temperature` kelvin
/datum/water_pool/proc/vapor_aim(water_temperature)
	// Past the boiling point the saturation pressure says nothing about air at normal pressure.
	water_temperature = min(water_temperature, T100C)
	var/celsius = water_temperature - T0C
	// The Arden Buck equation, over water and over ice, as MILLA condenses by.
	var/exponent = celsius > 0 ? (18.678 - celsius / 234.5) * (celsius / (257.14 + celsius)) : (23.036 - celsius / 333.7) * (celsius / (279.82 + celsius))
	return POOL_VAPOR_SHARE * 0.61121 * (NUM_E ** exponent) * CELL_VOLUME / (R_IDEAL_GAS_EQUATION * water_temperature)

/datum/water_pool/process()
	update_depth()
	if(litres <= POOL_FILM_LITRES)
		return PROCESS_KILL
	if(depth != POOL_DEPTH_DRY && length(swimmers))
		affect_swimmers()
	if(world.time < rest_until)
		return
	var/datum/milla_safe/water_pool_pass/milla = new()
	milla.invoke_async(src)

/// One exchange of a pool with the air above it
/datum/milla_safe/water_pool_pass

/datum/milla_safe/water_pool_pass/on_run(datum/water_pool/pool)
	if(QDELETED(pool))
		return
	var/list/airs = list()
	for(var/turf/simulated/floor/pool/tile as anything in pool.tiles)
		if(!tile.blocks_air)
			airs += get_turf_air(tile)
	pool.exchange_until_now(airs)

/**
 * Works off the game time since the last exchange.
 *
 * The first pass only starts the clock, so the time a pool stood dry or waited for the round to start doesn't count.
 */
/datum/water_pool/proc/exchange_until_now(list/datum/gas_mixture/airs)
	if(isnull(last_exchange))
		last_exchange = world.time
		return
	var/elapsed = (world.time - last_exchange) / (1 SECONDS)
	if(elapsed <= 0)
		return
	last_exchange = world.time
	if(!exchange(airs, elapsed))
		rest_until = world.time + POOL_REST_TIME
		return
	if(rest_until)
		rest_until = 0

/**
 * Trades heat and water vapor with the air of the tiles, `airs`, for `seconds`. Returns FALSE, with no air changed, if all of it is at rest.
 *
 * Every tile moves towards the temperature and the vapor aim of the water as it is at the end of the step.
 * That end temperature is searched for, so a step of any length stops short of the balance point.
 * Vapor leaves the water as warm as the water and comes back as warm as its air.
 */
/datum/water_pool/proc/exchange(list/datum/gas_mixture/airs, seconds)
	if(seconds <= 0 || litres <= POOL_FILM_LITRES)
		return FALSE

	var/aim = vapor_aim(temperature)
	var/aim_margin = max(aim * POOL_REST_VAPOR, MOLAR_ACCURACY * 10)
	/// Share of the way to the aim that condensing and evaporating cover
	var/condensing_share = 1 - NUM_E ** (-seconds / POOL_VAPOR_TIME)
	var/evaporating_share = condensing_share
	/// Watts per kelvin times the time for each tile, 0 for one whose heat rests
	var/list/conductances = list()
	/// 1 for a tile that takes up vapor, -1 for one that gives it back, 0 for one whose vapor rests
	var/list/vapor_directions = list()
	// Sums over the tiles that trade: with them the search doesn't have to go through the tiles again.
	var/total_conductance = 0
	var/heat_offered = 0
	var/drier_tiles = 0
	var/drier_vapor = 0
	var/damper_tiles = 0
	var/damper_vapor = 0
	var/damper_temperature = 0
	var/damper_vapor_temperature = 0
	for(var/datum/gas_mixture/air as anything in airs)
		var/air_temperature = air.temperature()
		var/gap = air_temperature - temperature
		var/capacity = air.heat_capacity()
		var/vapor = air.get_gas(/datum/gas/water_vapor)
		var/vapor_direction = 0
		if(vapor < aim - aim_margin)
			vapor_direction = 1
			drier_tiles++
			drier_vapor += vapor
		else if(vapor > aim + aim_margin)
			vapor_direction = -1
			damper_tiles++
			damper_vapor += vapor
			damper_temperature += air_temperature
			damper_vapor_temperature += vapor * air_temperature
			// Vapor that condenses takes its own heat along: only what stays in the air gives heat to the water.
			capacity -= SPECIFIC_HEAT_WATER_VAPOR * vapor * condensing_share
		vapor_directions += vapor_direction

		var/conductance = 0
		if(capacity > 0 && abs(gap) > POOL_REST_TEMPERATURE)
			conductance = capacity * (1 - NUM_E ** (-POOL_HEAT_TRANSFER * seconds / capacity))
			total_conductance += conductance
			heat_offered += conductance * gap
		conductances += conductance
	if(!total_conductance && !drier_tiles && !damper_tiles)
		return FALSE

	/// Kelvins the water warms by
	var/warming
	for(var/attempt in 1 to POOL_SOLVER_TRIES + 1)
		var/evaporated
		var/condensed
		var/low
		var/high
		warming = 0
		for(var/step in 1 to POOL_SOLVER_STEPS)
			aim = vapor_aim(temperature + warming)
			evaporated = evaporating_share * (aim * drier_tiles - drier_vapor)
			condensed = condensing_share * (damper_vapor - aim * damper_tiles)
			var/heat = heat_offered - total_conductance * warming \
				+ POOL_EVAPORATION_HEAT * (condensed - evaporated) \
				+ SPECIFIC_HEAT_WATER_VAPOR * condensing_share * (damper_vapor_temperature - aim * damper_temperature) \
				- SPECIFIC_HEAT_WATER_VAPOR * evaporated * (temperature + warming)
			var/gained = (condensed - evaporated) / POOL_MOLES_PER_LITRE
			// Heat that comes in beyond what warms the water by `warming`; falls as `warming` grows.
			var/excess = heat - POOL_SPECIFIC_HEAT * (gained * temperature + (litres + gained) * warming)
			if(step == 1)
				var/farthest = excess / (POOL_SPECIFIC_HEAT * litres)
				low = max(min(farthest, 0), TCMB - temperature)
				high = max(farthest, 0)
			else if(excess > 0)
				low = warming
			else
				high = warming
			if(high - low <= POOL_SOLVER_PRECISION)
				break
			warming = (low + high) / 2
		var/most_evaporated = (litres - POOL_FILM_LITRES) * POOL_MOLES_PER_LITRE + condensed
		if(evaporated <= most_evaporated)
			break
		evaporating_share = attempt < POOL_SOLVER_TRIES ? evaporating_share * 0.9 * most_evaporated / evaporated : 0

	var/end_temperature = temperature + warming
	aim = vapor_aim(end_temperature)
	var/heat_gained = 0
	var/moles_lost = 0
	for(var/i in 1 to length(airs))
		var/vapor_direction = vapor_directions[i]
		if(!conductances[i] && !vapor_direction)
			continue
		var/datum/gas_mixture/air = airs[i]
		var/air_temperature = air.temperature()
		var/heat = conductances[i] * (air_temperature - end_temperature)
		var/moles = 0
		var/vapor_temperature = vapor_direction > 0 ? end_temperature : air_temperature
		if(vapor_direction)
			var/vapor = air.get_gas(/datum/gas/water_vapor)
			air.set_gas(/datum/gas/water_vapor, vapor + (aim - vapor) * (vapor_direction > 0 ? evaporating_share : condensing_share))
			// What the mixture really took: it rounds.
			moles = air.get_gas(/datum/gas/water_vapor) - vapor
		var/capacity = air.heat_capacity()
		if(capacity > 0)
			air.set_temperature(air_temperature + (SPECIFIC_HEAT_WATER_VAPOR * moles * (vapor_temperature - air_temperature) - heat) / capacity)
		heat_gained += heat - moles * (POOL_EVAPORATION_HEAT + SPECIFIC_HEAT_WATER_VAPOR * vapor_temperature)
		moles_lost += moles
	change_water(-moles_lost / POOL_MOLES_PER_LITRE, heat_gained)
	return TRUE

// MARK: Swimmers

/// What the water does to everyone in it, once per pass
/datum/water_pool/proc/affect_swimmers()
	for(var/mob/living/swimmer as anything in swimmers)
		var/turf/simulated/floor/pool/tile = swimmer.loc
		if(QDELETED(swimmer) || !istype(tile) || tile.pool != src)
			swimmers -= swimmer
			continue
		swimmer.ExtinguishMob()
		if(issilicon(swimmer) || swimmer.stat == DEAD)
			continue
		swimmer.water_act(POOL_SWIMMER_VOLUME, temperature, tile)
		if(prob(5))
			if(temperature > POOL_WARM_TEMPERATURE)
				to_chat(swimmer, span_notice("Вода приятно тёплая."))
			else if(temperature < POOL_CHILLY_TEMPERATURE)
				to_chat(swimmer, span_warning("Вода прохладная."))
		if(ishuman(swimmer))
			drown(swimmer, tile)

/// Takes the breath of a human who lies in the water and can't breathe there
/datum/water_pool/proc/drown(mob/living/carbon/human/drownee, turf/tile)
	if(drownee.body_position != LYING_DOWN || !isnull(drownee.player_logged) || drownee.stat == DEAD)
		return
	if(drownee.internal || HAS_TRAIT(drownee, TRAIT_NO_BREATH) || HAS_TRAIT(drownee, TRAIT_WATERBREATH))
		return
	if(drownee.AmountLoseBreath() > 40 SECONDS)
		return
	add_attack_logs(tile, drownee, "Drowned")
	if(drownee.stat)
		drownee.AdjustLoseBreath(6 SECONDS, bound_lower = 0, bound_upper = 40 SECONDS)
		drownee.visible_message(
			span_danger("[DECLENT_RU_CAP(drownee, NOMINATIVE)] тон[PLUR_ET_UT(drownee)]!"),
			span_userdanger("Вы быстро тонете!"),
		)
		return
	drownee.AdjustLoseBreath(4 SECONDS, bound_lower = 0, bound_upper = 40 SECONDS)
	if(prob(35))
		drownee.visible_message(
			span_danger("[DECLENT_RU_CAP(drownee, NOMINATIVE)] барахта[PLUR_ET_YUT(drownee)]ся в воде, захлёбываясь!"),
			span_userdanger("Вам не хватает воздуха!"),
		)

#undef POOL_SOLVER_PRECISION
#undef POOL_SOLVER_STEPS
#undef POOL_SOLVER_TRIES
#undef POOL_SWIMMER_VOLUME
#undef POOL_WARM_TEMPERATURE
#undef POOL_CHILLY_TEMPERATURE
