/*
What are the archived variables for?
	Calculations are done using the archived variables with the results merged into the regular variables.
	This prevents race conditions that arise based on the order of tile processing.
*/
GLOBAL_LIST_INIT(meta_gas_info, meta_gas_list()) //see ATMOSPHERICS/gas_types.dm

/datum/gas_mixture
	/// The volume this gas mixture fills.
	var/volume = CELL_VOLUME
	/// Heat capacity intrinsic to the container of this gas mixture.
	var/innate_heat_capacity = 0

	/// Associative list of moles for each gas. List key is /datum/gas/<gas_name>, value is amount in moles
	var/list/moles

	/// Static list of gas meta data like heat capacity (initialized globally)
	var/static/list/gas_meta

	var/private_temperature = 0 //in Kelvin

	var/private_hotspot_temperature = 0
	var/private_hotspot_volume = 0
	var/private_fuel_burnt = 0

	/// Is this mixture currently synchronized with MILLA? Always true for non-bound mixtures.
	var/synchronized = TRUE
	/// Tells us what reactions have happened in our gasmix. Assoc list of reaction - moles reacted pair.
	/// Null until the first `react()` that runs a reaction: most mixtures never react, and an empty list per mixture costs memory.
	var/list/reaction_results
	/// Whether to call garbage_collect() on the sharer during shares, used for immutable mixtures
	var/gc_share = FALSE
	/// When this gas mixture was last touched by pipeline processing
	/// I am sorry
	var/pipeline_cycle = -1
	var/copy_type = /datum/gas_mixture

/datum/gas_mixture/New(volume)
	moles = list()
	if(!isnull(volume))
		src.volume = volume
	if(src.volume <= 0)
		stack_trace("Created a gas mixture with zero volume!")

//listmos procs
//use the macros in performance intensive areas. for their definitions, refer to code/__DEFINES/atmospherics.dm

///assert_gas(gas_id) - used to guarantee that the gas list for this id exists in gas_mixture.gases.
///Must be used before adding to a gas. May be used before reading from a gas.
/datum/gas_mixture/proc/assert_gas(gas_id)
	moles[gas_id] += 0

///assert_gases(args) - shorthand for calling assert_gas(gas_id) once for each gas type.
/datum/gas_mixture/proc/assert_gases(...)
	var/list/cached_moles = moles
	for(var/gas_id in args)
		cached_moles[gas_id] += 0

///add_gas(gas_id) - similar to assert_gas(), but does not check for an existing gas list for this id. This can clobber existing gases.
///Used instead of assert_gas() when you know the gas does not exist. Faster than assert_gas().
/datum/gas_mixture/proc/add_gas(gas_id)
	moles[gas_id] = 0

///add_gases(args) - shorthand for calling add_gas() once for each gas_type.
/datum/gas_mixture/proc/add_gases(...)
	var/list/cached_moles = moles
	for(var/gas_id in args)
		cached_moles[gas_id] = 0

///garbage_collect() - removes any gas list which is empty.
///If called with a list as an argument, only removes gas lists with IDs from that list.
///Must be used after subtracting from a gas. Must be used after assert_gas()
///if assert_gas() was called only to read from the gas.
///By removing empty gases, processing speed is increased.
/datum/gas_mixture/proc/garbage_collect()
	values_cut_under(moles, MOLAR_ACCURACY, TRUE)
	set_dirty()

/// Marks this gas mixture as changed from MILLA. Does nothing on non-bound mixtures.
/datum/gas_mixture/proc/set_dirty()
	return

/datum/gas_mixture/proc/temperature()
	return private_temperature

/datum/gas_mixture/proc/set_temperature(value)
	if(isnan(value) || !isnum(value))
		CRASH("Bad value: [value]")
	var/clamped = clamp(value, 0, 1e10)
	if(value != clamped)
		stack_trace("Out-of-bounds value [value] clamped to [clamped].")
	private_temperature = clamped
	set_dirty()

/datum/gas_mixture/proc/hotspot_temperature()
	return private_hotspot_temperature

/datum/gas_mixture/proc/hotspot_volume()
	return private_hotspot_volume

/datum/gas_mixture/proc/fuel_burnt()
	return private_fuel_burnt

/// PV=nRT - related procedures
///joules per kelvin
/datum/gas_mixture/proc/heat_capacity()
	return values_dot(moles, GAS_META[META_GAS_SPECIFIC_HEAT]) + innate_heat_capacity

/// Calculate moles
/// Calculate moles
/datum/gas_mixture/proc/total_moles()
	return values_sum(moles)

/// Checks to see if gas amount exists in mixture.
/// Do NOT use this in code where performance matters!
/// It's better to batch calls to garbage_collect(), especially in places where you're checking many gastypes
/datum/gas_mixture/proc/has_gas(gas_id, amount=0)
	return amount < moles[gas_id]

/// Calculate pressure in kilopascals
/datum/gas_mixture/proc/return_pressure()
	if(volume) // to prevent division by zero
		return values_sum(moles) * R_IDEAL_GAS_EQUATION * private_temperature / volume
	return 0

/datum/gas_mixture/proc/return_volume()
	return max(0, volume)

/// Gets the gas visuals for everything in this mixture
/datum/gas_mixture/proc/return_visuals(turf/z_context)
	var/list/output
	output = list()
	var/offset = GET_TURF_PLANE_OFFSET(z_context) + 1
	var/list/_META_MOLES_VISIBLE = GAS_META[META_GAS_MOLES_VISIBLE]
	var/list/_META_GAS_OVERLAY = GAS_META[META_GAS_OVERLAY]
	for(var/gas_id, amount in moles)
		if(GLOB.nonoverlaying_gases[gas_id])
			continue
		if(amount <= _META_MOLES_VISIBLE[gas_id])
			continue
		var/_GAS_OVERLAY = _META_GAS_OVERLAY[gas_id][offset]
		output += _GAS_OVERLAY[min(TOTAL_VISIBLE_STATES, CEILING(amount / MOLES_GAS_VISIBLE_STEP, 1))]

	return output

/// Calculate thermal energy in joules
/datum/gas_mixture/proc/thermal_energy()
	return THERMAL_ENERGY(src) //see code/__DEFINES/atmospherics.dm; use the define in performance critical areas

///Merges all air from giver into self. Deletes giver. Returns: 1 if we are mutable, 0 otherwise
/datum/gas_mixture/proc/merge(datum/gas_mixture/giver)
	if(!giver)
		return FALSE

	//heat transfer
	if(abs(private_temperature - giver.private_temperature) > MINIMUM_TEMPERATURE_DELTA_TO_CONSIDER)
		var/self_heat_capacity = heat_capacity()
		var/giver_heat_capacity = giver.heat_capacity()
		var/combined_heat_capacity = giver_heat_capacity + self_heat_capacity
		if(combined_heat_capacity)
			private_temperature = (giver.private_temperature * giver_heat_capacity + private_temperature * self_heat_capacity) / combined_heat_capacity

	var/list/cached_moles = moles //accessing datum vars is slower than proc vars
	var/list/cached_giver_moles = giver.moles
	//gas transfer
	for(var/gas_id, value in cached_giver_moles)
		cached_moles[gas_id] += value

	set_dirty()

	SEND_SIGNAL(src, COMSIG_GASMIX_MERGED)
	return TRUE

/datum/gas_mixture/proc/get_gas(gas_specie)
	return moles[gas_specie] || 0

// Set the gas specie within the gas mix to a set amount, if there is none it will be created at the target temp
/datum/gas_mixture/proc/set_gas(gas_specie, amount)
	if(isnan(amount) || !isnum(amount))
		CRASH("Bad value: [amount]")
	var/clamped = clamp(amount, 0, 1e10)
	if(amount != clamped)
		stack_trace("Out-of-bounds value [amount] clamped to [clamped].")
	moles[gas_specie] = clamped
	garbage_collect()

/// Adds `amount` moles of water vapor, 0 or more, and sets the temperature. Cheaper than set_gas() and set_temperature() for many tiles at once: only a tile with haze is drawn anew, and once.
/datum/gas_mixture/proc/add_vapor(amount, new_temperature)
	if(amount)
		moles[/datum/gas/water_vapor] += amount
	private_temperature = new_temperature

/// Add a specific amount of moles to specified gas or add a new gas to the mix
/// amount is added so make it negative to remove
/datum/gas_mixture/proc/adjust_gas(gas, amount)
	moles[gas] += QUANTIZE(amount)
	garbage_collect()

/// Add a specific amount of moles to all the gasses present or add a new gas to the mix
///gases_moles is an associative list of gas species to their amount to be added
/datum/gas_mixture/proc/adjust_multiple_gases(list/gases_moles)
	var/list/cached_moles = moles
	for(var/gas_id, value in gases_moles)
		cached_moles[gas_id] += value
	garbage_collect()


/// Modify the gas list as to convert moles of gas species A to gas species B
/// reactant and product are the gas species to convert and conversion_amount is the amount to be converted
/datum/gas_mixture/proc/convert_gas(datum/gas/reactant, datum/gas/product, conversion_amount)
	var/list/cached_moles = moles
	assert_gases(reactant, product)
	cached_moles[reactant] -= QUANTIZE(conversion_amount)
	cached_moles[product] += QUANTIZE(conversion_amount)
	garbage_collect()


///Proportionally removes amount of gas from the gas_mixture.
///Returns: gas_mixture with the gases removed
/datum/gas_mixture/proc/remove(amount)
	var/list/cached_moles = moles
	var/total_moles = values_sum(cached_moles)
	amount = min(amount, total_moles) //Can not take more air than tile has!
	if(amount <= 0)
		return null
	var/ratio = amount / total_moles

	var/datum/gas_mixture/removed = new type(volume)
	var/list/cached_removed_moles = removed.moles //accessing datum vars is slower than proc vars

	removed.private_temperature = private_temperature
	for(var/id, value in cached_moles)
		cached_removed_moles[id] = QUANTIZE(value * ratio)
		cached_moles[id] -= cached_removed_moles[id]

	garbage_collect()

	SEND_SIGNAL(src, COMSIG_GASMIX_REMOVED)
	return removed

///Proportionally removes amount of gas from the gas_mixture.
///Returns: gas_mixture with the gases removed
/datum/gas_mixture/proc/remove_ratio(ratio)
	if(ratio <= 0)
		var/datum/gas_mixture/removed = new(volume)
		return removed
	ratio = min(ratio, 1)

	var/list/cached_moles = moles
	var/datum/gas_mixture/removed = new type(volume)
	var/list/cached_removed_moles = removed.moles //accessing datum vars is slower than proc vars

	removed.private_temperature = private_temperature
	for(var/id, value in cached_moles)
		cached_removed_moles[id] = QUANTIZE(value * ratio)
		cached_moles[id] -= cached_removed_moles[id]

	garbage_collect()

	SEND_SIGNAL(src, COMSIG_GASMIX_REMOVED)
	return removed

///Removes an amount of a specific gas from the gas_mixture.
///Returns: gas_mixture with the gas removed
/datum/gas_mixture/proc/remove_specific(gas_id, amount)
	var/list/cached_moles = moles
	amount = min(amount, cached_moles[gas_id])
	if(amount <= 0)
		return null
	var/datum/gas_mixture/removed = new type
	removed.private_temperature = private_temperature
	removed.moles[gas_id] = amount
	cached_moles[gas_id] -= amount

	// TODO(antropod): maybe use if(cached_moles[gas_id] < MOLAR_ACCURACY) cached_moles -= gas_id?
	garbage_collect()
	return removed

/datum/gas_mixture/proc/remove_specific_ratio(gas_id, ratio)
	if(ratio <= 0)
		return null
	ratio = min(ratio, 1)

	var/list/cached_moles = moles
	var/datum/gas_mixture/removed = new type
	var/list/cached_removed_moles = removed.moles //accessing datum vars is slower than proc vars

	removed.private_temperature = private_temperature
	cached_removed_moles[gas_id] = QUANTIZE(cached_moles[gas_id] * ratio)
	cached_moles[gas_id] -= cached_removed_moles[gas_id]

	garbage_collect()

	return removed

///Distributes the contents of two mixes equally between themselves
//Returns: bool indicating whether gases moved between the two mixes
/datum/gas_mixture/proc/equalize(datum/gas_mixture/other)
	. = FALSE
	if(abs(private_temperature - other.private_temperature) > MINIMUM_TEMPERATURE_DELTA_TO_SUSPEND)
		. = TRUE
		var/self_heat_cap = heat_capacity()
		var/other_heat_cap = other.heat_capacity()
		var/new_temp = (private_temperature * self_heat_cap + other.private_temperature * other_heat_cap) / (self_heat_cap + other_heat_cap)
		private_temperature = new_temp
		other.private_temperature = new_temp

	var/min_p_delta = 0.1
	var/total_volume = volume + other.volume
	var/list/cached_moles = moles
	var/list/cached_other_moles = other.moles
	var/list/gas_list = cached_moles | cached_other_moles
	var/current_temperature = private_temperature
	for(var/gas_id in gas_list)
		assert_gas(gas_id)
		other.assert_gas(gas_id)
		//math is under the assumption temperatures are equal
		if(abs(cached_moles[gas_id] / volume - cached_other_moles[gas_id] / other.volume) > min_p_delta / (R_IDEAL_GAS_EQUATION * current_temperature))
			. = TRUE
			var/total_moles = cached_moles[gas_id] + cached_other_moles[gas_id]
			cached_moles[gas_id] = total_moles * (volume / total_volume)
			cached_other_moles[gas_id] = total_moles * (other.volume / total_volume)
	garbage_collect()
	other.garbage_collect()

///Creates new, identical gas mixture
///Returns: duplicate gas mixture
/datum/gas_mixture/proc/copy()
	var/list/cached_moles = moles
	var/datum/gas_mixture/copy = new copy_type
	var/list/copy_cached_moles = copy.moles

	copy.private_temperature = private_temperature
	copy.volume = volume
	for(var/gas_id, value in cached_moles)
		copy_cached_moles[gas_id] = value

	return copy


///Copies variables from sample
///Returns: TRUE if we are mutable, FALSE otherwise
/datum/gas_mixture/proc/copy_from(datum/gas_mixture/sample)
	var/list/cached_moles = moles //accessing datum vars is slower than proc vars
	var/list/sample_cached_moles = sample.moles

	//remove all gases
	cached_moles.Cut()

	private_temperature = sample.private_temperature
	for(var/gas_id, value in sample_cached_moles)
		cached_moles[gas_id] = value
	set_dirty()
	return TRUE

///Copies variables from sample, moles multiplicated by partial
///Returns: TRUE if we are mutable, FALSE otherwise
/datum/gas_mixture/proc/copy_from_ratio(datum/gas_mixture/sample, partial = 1)
	var/list/cached_moles = moles //accessing datum vars is slower than proc vars
	var/list/sample_cached_moles = sample.moles
	// Remove all gases (sample overrides our values anyways)
	cached_moles.Cut()
	private_temperature = sample.private_temperature
	for(var/gas_id, amount in sample_cached_moles)
		cached_moles[gas_id] = amount * partial
	set_dirty()
	return TRUE

///Performs various reactions such as combustion and fabrication
///Returns: 1 if any reaction took place; 0 otherwise
/datum/gas_mixture/proc/react(datum/holder)
	. = NO_REACTION
	var/list/cached_moles = moles
	if(!length(cached_moles))
		return

	// Reaction sets of the gases present now, in mix order. Gases a reaction adds later in this call don't get their reactions run.
	var/list/reaction_sets
	var/list/gas_reactions = SSair.gas_reactions
	for(var/gas_id in cached_moles)
		var/list/reaction_set = gas_reactions[gas_id]
		if(!reaction_set)
			continue
		if(reaction_sets)
			reaction_sets[++reaction_sets.len] = reaction_set
		else
			reaction_sets = list(reaction_set)

	if(!reaction_sets)
		return

	//Fuck you
	if(cached_moles[/datum/gas/hypernoblium] >= REACTION_OPPRESSION_THRESHOLD && private_temperature > REACTION_OPPRESSION_MIN_TEMP)
		return STOP_REACTIONS

	reaction_results = new
	//It might be worth looking into updating these after each reaction, but that makes us care more about order of operations, so be careful
	var/temp = private_temperature
	var/set_count = length(reaction_sets)
	// Every priority group runs before the next one; inside a group, reactions go in the order of the gases they are filed under.
	for(var/priority in PRIORITY_PRE_FORMATION to PRIORITY_FIRE)
		for(var/set_index in 1 to set_count)
			var/list/reactions = reaction_sets[set_index][priority]
			reaction_loop:
				for(var/reaction_index in 1 to length(reactions))
					var/datum/gas_reaction/standard/reaction = reactions[reaction_index]
					var/min_temp = reaction.min_temp
					var/max_temp = reaction.max_temp
					if((min_temp && temp < min_temp) || (max_temp && temp > max_temp))
						continue

					for(var/id, value in reaction.requirements)
						if(id == "MIN_TEMP" || id == "MAX_TEMP")
							continue
						if(cached_moles[id] < value)
							continue reaction_loop

					//at this point, all requirements for the reaction are satisfied. we can now react()
					. |= reaction.react(src, holder)


	if(.) //If we changed the mix to any degree
		garbage_collect()
		SEND_SIGNAL(src, COMSIG_GASMIX_REACTED)

/**
 * Returns the partial pressure of the gas in the breath based on BREATH_VOLUME
 * eg:
 * Plas_PP = get_breath_partial_pressure(gas_mixture.moles[/datum/gas/plasma])
 * O2_PP = get_breath_partial_pressure(gas_mixture.moles[/datum/gas/oxygen])
 * get_breath_partial_pressure(gas_mole_count) --> PV = nRT, P = nRT/V
 *
 * 10/20*5 = 2.5
 * 10 = 2.5/5*20
 */

/datum/gas_mixture/proc/get_breath_partial_pressure(gas_mole_count)
	return (gas_mole_count * R_IDEAL_GAS_EQUATION * private_temperature) / BREATH_VOLUME

/**
 * Counts how much pressure will there be if we impart MOLAR_ACCURACY amounts of our gas to the output gasmix.
 * We do all of this without actually transferring it so don't worry about it changing the gasmix.
 * Returns: Resulting pressure (number).
 * Args:
 * - output_air (gasmix).
 */
/datum/gas_mixture/proc/gas_pressure_minimum_transfer(datum/gas_mixture/output_air)
	var/resulting_energy = output_air.thermal_energy() + (MOLAR_ACCURACY / total_moles() * thermal_energy())
	var/resulting_capacity = output_air.heat_capacity() + (MOLAR_ACCURACY / total_moles() * heat_capacity())
	return (output_air.total_moles() + MOLAR_ACCURACY) * R_IDEAL_GAS_EQUATION * (resulting_energy / resulting_capacity) / output_air.volume


/** Returns the amount of gas to be pumped to a specific container.
 * Args:
 * - output_air. The gas mix we want to pump to.
 * - target_pressure. The target pressure we want.
 * - ignore_temperature. Returns a cheaper form of gas calculation, useful if the temperature difference between the two gasmixes is low or nonexistent.
 */
/datum/gas_mixture/proc/gas_pressure_calculate(datum/gas_mixture/output_air, target_pressure, ignore_temperature = FALSE)
	// So we don't need to iterate the gaslist multiple times.
	var/our_moles = total_moles()
	var/output_moles = output_air.total_moles()
	var/output_pressure = output_air.return_pressure()

	if(our_moles <= 0 || private_temperature <= 0)
		return FALSE

	var/pressure_delta = 0
	if(output_air.private_temperature <= 0 || output_moles <= 0)
		ignore_temperature = TRUE
		pressure_delta = target_pressure
	else
		pressure_delta = target_pressure - output_pressure

	if(pressure_delta < 0.01 || gas_pressure_minimum_transfer(output_air) > target_pressure)
		return FALSE

	if(ignore_temperature)
		return (pressure_delta * output_air.volume) / (private_temperature * R_IDEAL_GAS_EQUATION)

	// Lower and upper bound for the moles we must transfer to reach the pressure. The answer is bound to be here somewhere.
	var/pv = target_pressure * output_air.volume
	/// The PV/R part in the equation we will use later. Counted early because pv/(r*t) might not be equal to pv/r/t, messing our lower and upper limit.
	var/pvr = pv / R_IDEAL_GAS_EQUATION
	// These works by assuming our gas has extremely high heat capacity
	// and the resultant gasmix will hit either the highest or lowest temperature possible.

	/// This is the true lower limit, but numbers still can get lower than this due to floats.
	var/lower_limit = max((pvr / max(private_temperature, output_air.private_temperature)) - output_moles, 0)
	var/upper_limit = (pvr / min(private_temperature, output_air.private_temperature)) - output_moles // In theory this should never go below zero, the pressure_delta check above should account for this.

	lower_limit = max(lower_limit - ATMOS_PRESSURE_ERROR_TOLERANCE, 0)
	upper_limit += ATMOS_PRESSURE_ERROR_TOLERANCE

	/*
	 * We have PV=nRT as a nice formula, we can rearrange it into nT = PV/R
	 * But now both n and T can change, since any incoming moles also change our temperature.
	 * So we need to unify both our n and T, somehow.
	 *
	 * We can rewrite T as (our old thermal energy + incoming thermal energy) divided by (our old heat capacity + incoming heat capacity)
	 * T = (W1 + n/N2 * W2) / (C1 + n/N2 * C2). C being heat capacity, W being work, N being total moles.
	 *
	 * In total we now have our equation be: (N1 + n) * (W1 + n/N2 * W2) / (C1 + n/N2 * C2) = PV/R
	 * Now you can rearrange this and find out that it's a quadratic equation and pretty much solvable with the formula. Will be a bit messy though.
	 *
	 * W2/N2n^2 +
	 * (N1*W2/N2)n + W1n - ((PV/R)*C2/N2)n +
	 * (-(PV/R)*C1) + N1W1 = 0
	 *
	 * We will represent each of these terms with A, B, and C. A for the n^2 part, B for the n^1 part, and C for the n^0 part.
	 * We then put this into the famous (-b +/- sqrt(b^2-4ac)) / 2a formula.
	 *
	 * Oh, and one more thing. By "our" we mean the gasmix in the argument. We are the incoming one here. We are number 2, target is number 1.
	 * If all this counting fucks up, we revert first to Newton's approximation, then the old simple formula.
	 */

	// Our thermal energy and moles
	var/w2 = thermal_energy()
	var/n2 = our_moles
	var/c2 = heat_capacity()

	// Target thermal energy and moles
	var/w1 = output_air.thermal_energy()
	var/n1 = output_moles
	var/c1 = output_air.heat_capacity()

	/// x^2 in the quadratic
	var/a_value = w2 / n2
	/// x^1 in the quadratic
	var/b_value = ((n1 * w2) / n2) + w1 - (pvr * c2 / n2)
	/// x^0 in the quadratic
	var/c_value = (-1 * pvr * c1) + n1 * w1

	. = gas_pressure_quadratic(a_value, b_value, c_value, lower_limit, upper_limit)
	if(.)
		return
	. = gas_pressure_approximate(a_value, b_value, c_value, lower_limit, upper_limit)
	if(.)
		return
	// Inaccurate and will probably explode but whatever.
	return (pressure_delta * output_air.volume) / (private_temperature * R_IDEAL_GAS_EQUATION)

/// Actually tries to solve the quadratic equation.
/// Do mind that the numbers can get very big and might hit BYOND's single point float limit.
/datum/gas_mixture/proc/gas_pressure_quadratic(a, b, c, lower_limit, upper_limit)
	var/solution
	if(IS_FINITE(a) && IS_FINITE(b) && IS_FINITE(c))
		solution = max(SolveQuadratic(a, b, c))
		if(solution > lower_limit && solution < upper_limit) //SolveQuadratic can return empty lists so be careful here
			return solution
	stack_trace("Failed to solve pressure quadratic equation. A: [a]. B: [b]. C:[c]. Current value = [solution]. Expected lower limit: [lower_limit]. Expected upper limit: [upper_limit].")
	return FALSE

/// Approximation of the quadratic equation using Newton-Raphson's Method.
/// We use the slope of an approximate value to get closer to the root of a given equation.
/datum/gas_mixture/proc/gas_pressure_approximate(a, b, c, lower_limit, upper_limit)
	var/solution
	if(IS_FINITE(a) && IS_FINITE(b) && IS_FINITE(c))
		// We start at the extrema of the equation, added by a number.
		// This way we will hopefully always converge on the positive root, while starting at a reasonable number.
		solution = (-b / (2 * a)) + 200
		for(var/iteration in 1 to ATMOS_PRESSURE_APPROXIMATION_ITERATIONS)
			var/diff = (a * POW2(solution) + b * solution + c) / (2 * a * solution + b) // f(sol) / f'(sol)
			solution -= diff // xn+1 = xn - f(sol) / f'(sol)
			if(abs(diff) < MOLAR_ACCURACY && (solution > lower_limit) && (solution < upper_limit))
				return solution
	stack_trace("Newton's Approximation for pressure failed after [ATMOS_PRESSURE_APPROXIMATION_ITERATIONS] iterations. A: [a]. B: [b]. C:[c]. Current value: [solution]. Expected lower limit: [lower_limit]. Expected upper limit: [upper_limit].")
	return FALSE

/// Pumps gas from src to output_air. Amount depends on target_pressure
/datum/gas_mixture/proc/pump_gas_to(datum/gas_mixture/output_air, target_pressure, specific_gas = null, datum/gas_mixture/output_pipenet_air = null)
	var/datum/gas_mixture/input_air = specific_gas ? remove_specific_ratio(specific_gas, 1) : src
	var/temperature_delta = abs(input_air.private_temperature - output_air.private_temperature)
	var/datum/gas_mixture/removed

	var/transfer_moles_output = input_air.gas_pressure_calculate(output_air, target_pressure, temperature_delta <= 5)
	var/transfer_moles_pipenet = output_pipenet_air?.volume ? input_air.gas_pressure_calculate(output_pipenet_air, target_pressure, temperature_delta <= 5) : 0
	var/transfer_moles = max(transfer_moles_output, transfer_moles_pipenet)

	if(specific_gas)
		removed = input_air.remove_specific(specific_gas, transfer_moles)
		merge(input_air) // Merge the remaining gas back to the input node
	else
		removed = input_air.remove(transfer_moles)

	if(!removed)
		return FALSE

	output_air.merge(removed)
	return removed

/// Releases gas from src to output air. This means that it can not transfer air to gas mixture with higher pressure.
/datum/gas_mixture/proc/release_gas_to(datum/gas_mixture/output_air, target_pressure, rate=1, datum/gas_mixture/output_pipenet_air = null)
	var/output_starting_pressure = output_air.return_pressure()
	var/input_starting_pressure = return_pressure()

	//Need at least 10 KPa difference to overcome friction in the mechanism
	if(output_starting_pressure >= min(target_pressure, input_starting_pressure-10))
		return FALSE
	//Can not have a pressure delta that would cause output_pressure > input_pressure
	target_pressure = output_starting_pressure + min(target_pressure - output_starting_pressure, (input_starting_pressure - output_starting_pressure)/2)
	var/temperature_delta = abs(private_temperature - output_air.private_temperature)

	var/transfer_moles_output = gas_pressure_calculate(output_air, target_pressure, temperature_delta <= 5)
	var/transfer_moles_pipenet = output_pipenet_air?.volume ? gas_pressure_calculate(output_pipenet_air, target_pressure, temperature_delta <= 5) : 0
	var/transfer_moles = max(transfer_moles_output, transfer_moles_pipenet)

	//Actually transfer the gas
	var/datum/gas_mixture/removed = remove(transfer_moles * rate)

	if(!removed)
		return FALSE

	output_air.merge(removed)
	return TRUE

/**
 * Adds a number of moles of a specific gas to this gas mixture
 * If adding the gas would exceed a target pressure, the difference will be removed from the mixture
 * The excess gas that would cause the pressure to exceed the target will be removed and returned
 *
 * * gas_type - the typepath of gas to add.
 * * mol_count - the number of moles of the gas to add.
 * * target_pressure - the maximum pressure allowed in the mixture.
 */
/datum/gas_mixture/proc/add_gas_up_to_pressure(gas_type, mol_count, max_pressure = ONE_ATMOSPHERE)
	assert_gas(gas_type)
	adjust_gas(gas_type, mol_count)
	return remove_moles_beyond_excess_pressure(max_pressure)

/**
 * Adds multiple gases to the mixture, ensuring the total pressure does not exceed the specified maximum pressure.
 *
 * * gas_list - a list of gases to add, where each entry is a pair of gas type and mole count.
 * * max_pressure - the maximum pressure allowed in the mixture.
 */
/datum/gas_mixture/proc/add_gases_up_to_pressure(gas_list, max_pressure = ONE_ATMOSPHERE)
	assert_gases(arglist(gas_list))
	adjust_multiple_gases(gas_list)
	return remove_moles_beyond_excess_pressure(max_pressure)

/**
 * When given a target pressure, removes an amount of moles from the gas mixture to return to that pressure.
 *
 * * max_pressure - the target pressure to return to.
 *
 * Returns a gas mixture containing the excess moles that were removed to achieve the target pressure.
 * Returns null if the current pressure is already less than or equal to the target pressure.
 */
/datum/gas_mixture/proc/remove_moles_beyond_excess_pressure(max_pressure = ONE_ATMOSPHERE)
	if(return_pressure() <= max_pressure)
		return null

	var/expected_mols = (max_pressure * return_volume()) / (R_IDEAL_GAS_EQUATION  * private_temperature)
	var/datum/gas_mixture/excess_air = remove(total_moles() - expected_mols)
	garbage_collect()
	return excess_air

/**
 * Calls for electrolyzer_reaction reactions on the gas_mixture.
 * Arguments:
 * * working_power - working_power to use for the electrolyzer_reaction reactions.
 * * electrolyzer_args - electrolysis arguments to use for the electrolyzer_reaction reactions.
 */
/datum/gas_mixture/proc/electrolyze(working_power = 0, electrolyzer_args = list())
	for(var/reaction in GLOB.electrolyzer_reactions)
		var/datum/gas_reaction/electrolyzer/current_reaction = GLOB.electrolyzer_reactions[reaction]

		if(!current_reaction.reaction_check(air_mixture = src, electrolyzer_args = electrolyzer_args))
			continue

		current_reaction.react(air_mixture = src, working_power = working_power, electrolyzer_args = electrolyzer_args)

	garbage_collect()

/// Convert a gas mixture to a string (ie. "o2=22;n2=82;TEMP=180")
/// Rounds all temperature and gases to 0.01 and skips any gases less than that amount
/datum/gas_mixture/proc/to_string()
	var/list/cached_moles = moles
	var/rounded_temp = round(private_temperature, 0.01)

	var/list/atmos_contents = list()
	var/temperature_str = "TEMP=[num2text(rounded_temp)]"

	if(!length(cached_moles) || total_moles() < 0.01)
		return temperature_str

	var/list/cached_gas_id = GAS_META[META_GAS_ID]
	for(var/gas_id, gas_moles in cached_moles)
		gas_moles = round(gas_moles, 0.01)
		if(gas_moles >= 0.01)
			atmos_contents += "[cached_gas_id[gas_id]]=[num2text(gas_moles)]"

	atmos_contents += temperature_str
	return atmos_contents.Join(";")

/**
 * A simple helper proc that checks if the contents of a list of gases are within acceptable terms.
 *
 * Arguments:
 * * acceptable_gas_bounds: An associated list of gas types and acceptable boundaries in moles. e.g. /datum/gas/oxygen = list(16, 30)
 * * * if the assoc list is null, then it'll be considered a safe gas and won't return FALSE.
 * * extraneous_gas_limit: If a gas not in gases is found, this is the limit above which the proc will return FALSE.
 *
 * Returns TRUE if the list of gases is acceptable, FALSE otherwise.
 */
/datum/gas_mixture/proc/check_gases(list/acceptable_gas_bounds, extraneous_gas_limit = 0.1)
	SHOULD_BE_PURE(TRUE)

	var/list/gases_to_check = acceptable_gas_bounds.Copy() // thank you spaceman
	var/list/cached_moles = moles
	for(var/id, gas_moles in cached_moles)
		if(!(id in gases_to_check))
			if(gas_moles > extraneous_gas_limit)
				return FALSE
			continue
		var/list/boundaries = gases_to_check[id]
		if(boundaries && !ISINRANGE(gas_moles, boundaries[1], boundaries[2]))
			return FALSE
		gases_to_check -= id
	///Check that gases absent from the turf have a lower boundary of zero or none at all, otherwise return FALSE
	for(var/id in gases_to_check)
		var/list/boundaries = gases_to_check[id]
		if(boundaries && boundaries[1] > 0)
			return FALSE
	return TRUE


/// Only removes the gas if we have more than the amount
/datum/gas_mixture/proc/boolean_remove(amount)
	if(amount > total_moles())
		return FALSE
	return remove(amount)

/datum/gas_mixture/proc/clear()
	moles.Cut()
	set_dirty()

//Takes the amount of the gas you want to PP as an argument
//So I don't have to do some hacky switches/defines/magic strings

//eg:
//Tox_PP = get_partial_pressure(gas_mixture.toxins)
//O2_PP = get_partial_pressure(gas_mixture.oxygen)

//Does handle trace gases!


/// Writes only the gases MILLA reports, so a tile's usual two or three gases don't add and then cut eighteen zero keys on every read.
#define COPY_MILLA_GAS(gas_path, index) amount = milla[index]; if(amount) cached_milla[gas_path] = amount

/datum/gas_mixture/proc/copy_from_milla(list/milla)
	var/list/cached_milla = moles
	cached_milla.Cut()
	var/amount
	COPY_MILLA_GAS(/datum/gas/oxygen, MILLA_INDEX_OXYGEN)
	COPY_MILLA_GAS(/datum/gas/nitrogen, MILLA_INDEX_NITROGEN)
	COPY_MILLA_GAS(/datum/gas/carbon_dioxide, MILLA_INDEX_CARBON_DIOXIDE)
	COPY_MILLA_GAS(/datum/gas/plasma, MILLA_INDEX_PLASMA)
	COPY_MILLA_GAS(/datum/gas/water_vapor, MILLA_INDEX_WATER_VAPOR)
	COPY_MILLA_GAS(/datum/gas/hypernoblium, MILLA_INDEX_HYPER_NOBLIUM)
	COPY_MILLA_GAS(/datum/gas/nitrous_oxide, MILLA_INDEX_NITROUS_OXIDE)
	COPY_MILLA_GAS(/datum/gas/nitrium, MILLA_INDEX_NITRIUM)
	COPY_MILLA_GAS(/datum/gas/tritium, MILLA_INDEX_TRITIUM)
	COPY_MILLA_GAS(/datum/gas/bz, MILLA_INDEX_BZ)
	COPY_MILLA_GAS(/datum/gas/pluoxium, MILLA_INDEX_PLUOXIUM)
	COPY_MILLA_GAS(/datum/gas/miasma, MILLA_INDEX_MIASMA)
	COPY_MILLA_GAS(/datum/gas/freon, MILLA_INDEX_FREON)
	COPY_MILLA_GAS(/datum/gas/hydrogen, MILLA_INDEX_HYDROGEN)
	COPY_MILLA_GAS(/datum/gas/healium, MILLA_INDEX_HEALIUM)
	COPY_MILLA_GAS(/datum/gas/proto_nitrate, MILLA_INDEX_PROTO_NITRATE)
	COPY_MILLA_GAS(/datum/gas/zauker, MILLA_INDEX_ZAUKER)
	COPY_MILLA_GAS(/datum/gas/halon, MILLA_INDEX_HALON)
	COPY_MILLA_GAS(/datum/gas/helium, MILLA_INDEX_HELIUM)
	COPY_MILLA_GAS(/datum/gas/antinoblium, MILLA_INDEX_ANTINOBLIUM)
	COPY_MILLA_GAS(/datum/gas/agent_b, MILLA_INDEX_AGENT_B)

	innate_heat_capacity = milla[MILLA_INDEX_INNATE_HEAT_CAPACITY]
	private_temperature = milla[MILLA_INDEX_TEMPERATURE]
	private_hotspot_temperature = milla[MILLA_INDEX_HOTSPOT_TEMPERATURE]
	private_hotspot_volume = milla[MILLA_INDEX_HOTSPOT_VOLUME]
	private_fuel_burnt = milla[MILLA_INDEX_FUEL_BURNT]
	values_cut_under(cached_milla, MOLAR_ACCURACY, TRUE)

#undef COPY_MILLA_GAS

/proc/share_many_airs(list/mixtures, atom/root)
	var/total_volume = 0
	var/alist/total = alist()

	var/must_share = FALSE

	// Collect all the cheap data and check if there's a significant temperature difference.
	var/temperature = null
	var/list/alife_mixtures = list()
	for(var/datum/gas_mixture/gas as anything in mixtures)
		if(QDELETED(gas))
			continue
		alife_mixtures += gas

		total_volume += gas.volume

		if(isnull(temperature))
			temperature = gas.private_temperature
		else if(abs(temperature - gas.private_temperature) >= 1)
			must_share = TRUE

		for(var/gas_id, gas_value in gas.moles)
			total[gas_id] += gas_value

	if(total_volume == 0)
		return

	if(total_volume < 0 || isnan(total_volume) || !isnum(total_volume))
		CRASH("A pipenet with [length(mixtures)] connected airs is corrupt and cannot flow safely. Pipenet root is [root] at ([root.x], [root.y], [root.z]).")

	// If we don't have a significant temperature difference, check for a significant gas amount difference.
	if(!must_share)
		for(var/datum/gas_mixture/gas as anything in alife_mixtures)
			var/temp_volume = gas.volume
			for(var/gas_id, gas_value in gas.moles)
				if(abs(gas_value - total[gas_id] * temp_volume / total_volume) > MINIMUM_MOLE_COUNT)
					must_share = TRUE
					break
			if(must_share)
				break

	if(!must_share)
		// Nothing significant, don't do any more work.
		return
	values_cut_under(total, MOLAR_ACCURACY, TRUE)

	// Collect the more expensive data.
	var/total_thermal_energy = 0
	var/total_heat_capacity = 0
	var/list/cached_specific_heat = GAS_META[META_GAS_SPECIFIC_HEAT]
	for(var/datum/gas_mixture/gas as anything in alife_mixtures)
		var/heat_capacity = values_dot(gas.moles, cached_specific_heat)
		total_heat_capacity += heat_capacity
		total_thermal_energy += gas.private_temperature * heat_capacity

	// Calculate shared temperature.
	temperature = TCMB
	if(total_heat_capacity > 0)
		temperature = total_thermal_energy / total_heat_capacity

	if(temperature <= 0 || isnan(temperature) || !isnum(temperature))
		CRASH("A pipenet with [length(mixtures)] connected airs is corrupt and cannot flow safely. Pipenet root is [root] at ([root.x], [root.y], [root.z]).")

	// Update individual gas_mixtures by volume ratio.
	for(var/datum/gas_mixture/gas as anything in alife_mixtures)
		var/temp_volume = gas.volume
		var/ratio = temp_volume / total_volume
		var/list/moles = gas.moles
		for(var/gas_id, gas_value in total)
			moles[gas_id] = gas_value * ratio
		gas.private_temperature = temperature
		gas.garbage_collect()
		// In theory, we should gas.set_dirty() here, but that's only useful for bound mixtures, and these can't be.

/datum/gas_mixture/proc/hotspot_expose(temperature, volume)
	return

/datum/gas_mixture/bound_to_turf
	synchronized = FALSE
	var/dirty = FALSE
	var/lastread = 0
	var/turf/bound_turf = null

/datum/gas_mixture/bound_to_turf/Destroy()
	bound_turf = null
	return ..()

/datum/gas_mixture/bound_to_turf/set_dirty()
	dirty = TRUE

	if(issimulatedturf(bound_turf))
		var/turf/simulated/S = bound_turf
		S.update_visuals()
	ASSERT(SSair.is_in_milla_safe_code())

/datum/gas_mixture/bound_to_turf/set_gas(gas_specie, amount)
	moles[gas_specie] = amount
	set_dirty()

/datum/gas_mixture/bound_to_turf/add_vapor(amount, new_temperature)
	..()
	dirty = TRUE
	if(moles[/datum/gas/water_vapor] <= /datum/gas/water_vapor::moles_visible || !issimulatedturf(bound_turf))
		return
	var/turf/simulated/tile = bound_turf
	tile.update_visuals()

/datum/gas_mixture/bound_to_turf/hotspot_expose(temperature, volume)
	if(temperature > private_temperature)
		set_dirty()
		private_hotspot_temperature = max(private_hotspot_temperature, temperature)
		private_hotspot_volume = max(private_hotspot_volume, (volume / CELL_VOLUME))

/datum/gas_mixture/bound_to_turf/proc/private_unsafe_write()
	var/list/cached_moles = moles
	set_tile_atmos(
		bound_turf,
		o2 = cached_moles[/datum/gas/oxygen] || 0,
		co2 = cached_moles[/datum/gas/carbon_dioxide] || 0,
		n2 = cached_moles[/datum/gas/nitrogen] || 0,
		plasma = cached_moles[/datum/gas/plasma] || 0,
		n2o = cached_moles[/datum/gas/nitrous_oxide] || 0,
		agent_b = cached_moles[/datum/gas/agent_b] || 0,
		hydrogen = cached_moles[/datum/gas/hydrogen] || 0,
		water_vapor = cached_moles[/datum/gas/water_vapor] || 0,
		hypernoblium = cached_moles[/datum/gas/hypernoblium] || 0,
		nitrium = cached_moles[/datum/gas/nitrium] || 0,
		tritium = cached_moles[/datum/gas/tritium] || 0,
		bz = cached_moles[/datum/gas/bz] || 0,
		pluoxium = cached_moles[/datum/gas/pluoxium] || 0,
		miasma = cached_moles[/datum/gas/miasma] || 0,
		freon = cached_moles[/datum/gas/freon] || 0,
		healium = cached_moles[/datum/gas/healium] || 0,
		proto_nitrate = cached_moles[/datum/gas/proto_nitrate] || 0,
		zauker = cached_moles[/datum/gas/zauker] || 0,
		halon = cached_moles[/datum/gas/halon] || 0,
		helium = cached_moles[/datum/gas/helium] || 0,
		antinoblium = cached_moles[/datum/gas/antinoblium] || 0,
		temperature = private_temperature
	)
