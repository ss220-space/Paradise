//Most other defines used in reactions are located in ..\__DEFINES\reactions.dm
#define SET_REACTION_RESULTS(amount) air.reaction_results[type] = amount

/proc/init_gas_reactions()
	var/list/priority_reactions = list()

	//Builds a list of gas id to reaction group
	for(var/gas_id in GLOB.meta_gas_info[META_GAS_ID])
		priority_reactions[gas_id] = list(
			/* PRIORITY_PRE_FORMATION = */ list(),
			/* PRIORITY_FORMATION = */ list(),
			/* PRIORITY_POST_FORMATION = */ list(),
			/* PRIORITY_FIRE = */ list()
		)

	for(var/datum/gas_reaction/standard/reaction as anything in subtypesof(/datum/gas_reaction/standard))
		if(initial(reaction.exclude))
			continue
		reaction = new reaction
		var/datum/gas/reaction_key
		for(var/req in reaction.requirements)
			if(ispath(req))
				var/datum/gas/req_gas = req
				if(!reaction_key || initial(reaction_key.rarity) > initial(req_gas.rarity))
					reaction_key = req_gas
		reaction.major_gas = reaction_key
		priority_reactions[reaction_key][reaction.priority_group] += reaction

	//Culls empty gases
	for(var/gas_id in GLOB.meta_gas_info[META_GAS_ID])
		var/passed = FALSE
		for(var/list/priority_grouping in priority_reactions[gas_id])
			if(length(priority_grouping))
				passed = TRUE
				break
		if(passed)
			continue
		priority_reactions[gas_id] = null

	return priority_reactions

/datum/gas_reaction
	abstract_type = /datum/gas_reaction
	/// Name of the reaction
	var/name = "reaction"
	/// A short string describing this reaction.
	var/desc
	/// ID of the reaction
	var/id = "r"
	/**
	 * Regarding the requirements list: the minimum or maximum requirements must be non-zero.
	 * When in doubt, use MINIMUM_MOLE_COUNT.
	 * Another thing to note is that reactions will not fire if we have any requirements outside of gas id path or MIN_TEMP or MAX_TEMP.
	 * More complex implementations will require modifications to gas_mixture.react()
	 */
	var/list/requirements
	/** REACTION FACTORS
	 *
	 * Describe (to a human) factors influencing this reaction in an assoc list format.
	 * Also include gases formed by the reaction
	 * Implement various interaction for different keys under subsystem/air/proc/atmos_handbook_init()
	 *
	 * E.G.
	 * factor["Temperature"] = "Minimum temperature of 20 kelvins, maximum temperature of 100 kelvins"
	 * factor[GAS_O2] = "Minimum oxygen amount of 20 moles, more oxygen increases reaction rate up to 150 moles"
	 */
	var/list/factor

/datum/gas_reaction/standard
	abstract_type = /datum/gas_reaction/standard
	var/major_gas //the highest rarity gas used in the reaction.
	var/exclude = FALSE //do it this way to allow for addition/removal of reactions midmatch in the future
	///The priority group this reaction is a part of. You can think of these as processing in batches, put your reaction into the one that's most fitting
	var/priority_group
	/// The reaction's minimum temperature, `requirements["MIN_TEMP"]`. Null or 0 means no minimum.
	var/min_temp
	/// The reaction's maximum temperature, `requirements["MAX_TEMP"]`. Null or 0 means no maximum.
	var/max_temp

/datum/gas_reaction/standard/New()
	. = ..()
	init_reqs()
	min_temp = requirements?["MIN_TEMP"]
	max_temp = requirements?["MAX_TEMP"]
	init_factors()

/datum/gas_reaction/standard/proc/init_reqs() // Override this
	CRASH("Reaction [type] made without specifying requirements.")

/datum/gas_reaction/standard/proc/init_factors()
	return

/datum/gas_reaction/standard/proc/react(datum/gas_mixture/air, atom/location)
	return NO_REACTION


/**
 * Steam Condensation/Deposition:
 *
 * Makes turfs slippery.
 * Can frost things if the gas is cold enough.
 */
/datum/gas_reaction/standard/water_vapor
	priority_group = PRIORITY_POST_FORMATION
	name = "Конденсация водяного пара"
	id = "vapor"
	desc = "Делает поверхности скользкими. Может превращаться в лёд, если достаточно холодно."

/datum/gas_reaction/standard/water_vapor/init_reqs()
	requirements = list(
		/datum/gas/water_vapor = MOLES_GAS_VISIBLE,
		"MAX_TEMP" = WATER_VAPOR_CONDENSATION_POINT,
	)

/datum/gas_reaction/standard/water_vapor/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION

/**
 * Dry Heat Sterilization:
 *
 * Clears out pathogens in the air.
 */
/datum/gas_reaction/standard/miaster
	priority_group = PRIORITY_POST_FORMATION
	name = "Сухая термическая стерилизация "
	id = "sterilization"
	desc = "Патогены не выживают в горячей среде. Миазмы разлагаются при высокой температуре."

/datum/gas_reaction/standard/miaster/init_reqs()
	requirements = list(
		/datum/gas/miasma = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = MIASTER_STERILIZATION_TEMP,
	)

/datum/gas_reaction/standard/miaster/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles
	var/water_vapor_moles = cached_moles[/datum/gas/water_vapor]
	var/miasma_moles = cached_moles[/datum/gas/miasma]
	// As the name says it, it needs to be dry
	if(water_vapor_moles && water_vapor_moles / air.total_moles() > MIASTER_STERILIZATION_MAX_HUMIDITY)
		return NO_REACTION

	//Replace miasma with oxygen
	var/cleaned_air = min(miasma_moles, MIASTER_STERILIZATION_RATE_BASE + (air.private_temperature - MIASTER_STERILIZATION_TEMP) / MIASTER_STERILIZATION_RATE_SCALE)
	cached_moles[/datum/gas/miasma] -= cleaned_air
	cached_moles[/datum/gas/oxygen] += cleaned_air

	//Possibly burning a bit of organic matter through maillard reaction, so a *tiny* bit more heat would be understandable
	air.private_temperature += cleaned_air * MIASTER_STERILIZATION_ENERGY
	SET_REACTION_RESULTS(cleaned_air)

	return REACTING


// Fire:

/**
 * Plasma combustion:
 *
 * Combustion of oxygen and plasma (mostly treated as hydrocarbons).
 * The reaction rate is dependent on the temperature of the gasmix.
 * May produce either tritium or carbon dioxide and water vapor depending on the fuel/oxydizer ratio of the gasmix.
 */
/datum/gas_reaction/standard/plasmafire
	priority_group = PRIORITY_FIRE
	name = "Окисление плазмы"
	id = "plasmafire"
	desc = "Реакция между кислородом и плазмой. Скорость реакции зависит от температуры газовой смеси. \
	Может производить либо тритий, либо углекислый газ и водяной пар в зависимости от соотношения топлива и окислителя в смеси."

/datum/gas_reaction/standard/plasmafire/init_reqs()
	requirements = list(
		/datum/gas/plasma = MINIMUM_MOLE_COUNT,
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = PLASMA_MINIMUM_BURN_TEMPERATURE,
	)

/datum/gas_reaction/standard/plasmafire/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/plasma_moles = cached_moles[/datum/gas/plasma]
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	var/temperature = air.private_temperature

	var/is_super_saturated = (oxygen_moles / plasma_moles) >= SUPER_SATURATION_THRESHOLD

	// Linear scaling from 0 at minimum burn temperature to 1 at optimal temperature.
	var/efficiency = clamp((temperature - PLASMA_MINIMUM_BURN_TEMPERATURE) \
		/ (PLASMA_BURN_OPTIMAL_TEMPERATURE - PLASMA_MINIMUM_BURN_TEMPERATURE), 0.0, 1.0)

	var/plasma_burnt = efficiency * PLASMA_BURN_MAX_RATIO * plasma_moles
	if(plasma_burnt < PLASMA_BURN_MIN_MOLES)
		plasma_burnt = min(PLASMA_BURN_MIN_MOLES, plasma_moles)

	// Oxygen ratio: constant unless super-saturated, in which case it scales with temperature.
	var/oxygen_burn_ratio = is_super_saturated \
		? (OXYGEN_BURN_RATIO_BASE - efficiency) \
		: PLASMA_BURN_OXYGEN_PER_PLASMA

	if(plasma_burnt * oxygen_burn_ratio > oxygen_moles)
		plasma_burnt = oxygen_moles / PLASMA_BURN_OXYGEN_PER_PLASMA

	if(plasma_burnt <= 0)
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/plasma] = QUANTIZE(plasma_moles - plasma_burnt)
	cached_moles[/datum/gas/oxygen] = QUANTIZE(oxygen_moles - (plasma_burnt * oxygen_burn_ratio))

	if(is_super_saturated)
		cached_moles[/datum/gas/tritium] += plasma_burnt
	else
		cached_moles[/datum/gas/carbon_dioxide] += plasma_burnt * 0.75
		cached_moles[/datum/gas/water_vapor] += plasma_burnt * 0.25

	SET_REACTION_RESULTS(plasma_burnt * (1 + oxygen_burn_ratio))
	var/energy_released = FIRE_PLASMA_ENERGY_RELEASED * plasma_burnt
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = (temperature * old_heat_capacity + energy_released) / new_heat_capacity
	. |= REACTING | VOLATILE_REACTION


/**
 * Hydrogen combustion:
 *
 * Combustion of oxygen and hydrogen.
 * Highly exothermic.
 * Creates hotspots.
 */
/datum/gas_reaction/standard/h2fire
	priority_group = PRIORITY_FIRE
	name = "Окисление водорода"
	id = "h2fire"
	desc = "Реакция между кислородом и водородом. Может быть чрезвычайно быстрым и выделять много тепла при выполнении условий."

/datum/gas_reaction/standard/h2fire/init_reqs()
	requirements = list(
		/datum/gas/hydrogen = MINIMUM_MOLE_COUNT,
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = HYDROGEN_MINIMUM_BURN_TEMPERATURE,
	)

/datum/gas_reaction/standard/h2fire/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/hydrogen_moles = cached_moles[/datum/gas/hydrogen]
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	var/temperature = air.private_temperature

	// Linear scaling from 0.5 at ignition temperature to 1.0 at optimal temperature.
	var/efficiency = clamp((temperature - HYDROGEN_MINIMUM_BURN_TEMPERATURE) \
		/ (HYDROGEN_OPTIMAL_BURN_TEMPERATURE - HYDROGEN_MINIMUM_BURN_TEMPERATURE), 0.5, 1.0)

	var/hydrogen_burnt = efficiency * 2 * HYDROGEN_BURN_MAX_RATIO * hydrogen_moles
	if(hydrogen_burnt < PLASMA_BURN_MIN_MOLES)
		hydrogen_burnt = min(PLASMA_BURN_MIN_MOLES, hydrogen_moles)
	if(hydrogen_burnt * HYDROGEN_BURN_OXYGEN_PER_HYDROGEN > oxygen_moles)
		hydrogen_burnt = oxygen_moles / HYDROGEN_BURN_OXYGEN_PER_HYDROGEN
	if(hydrogen_burnt <= 0)
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/hydrogen] -= hydrogen_burnt
	cached_moles[/datum/gas/oxygen] -= hydrogen_burnt * HYDROGEN_BURN_OXYGEN_PER_HYDROGEN
	cached_moles[/datum/gas/water_vapor] += hydrogen_burnt

	SET_REACTION_RESULTS(hydrogen_burnt)
	var/energy_released = FIRE_HYDROGEN_ENERGY_RELEASED * hydrogen_burnt
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = (temperature * old_heat_capacity + energy_released) / new_heat_capacity

	. |= REACTING | VOLATILE_REACTION


/**
 * Tritium combustion:
 *
 * Combustion of oxygen and tritium (treated as hydrogen).
 * Highly exothermic.
 * Creates hotspots.
 * Creates radiation.
 */
/datum/gas_reaction/standard/tritfire
	priority_group = PRIORITY_FIRE
	name = "Окисление трития"
	id = "tritfire"
	desc = "Реакция между кислородом и тритием. Может быть чрезвычайно быстрым и выделять много тепла при выполнении условий."

/datum/gas_reaction/standard/tritfire/init_reqs()
	requirements = list(
		/datum/gas/tritium = MINIMUM_MOLE_COUNT,
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = TRITIUM_MINIMUM_BURN_TEMPERATURE,
	)

/datum/gas_reaction/standard/tritfire/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles //this speeds things up because accessing datum vars is slow
	var/tritium_moles = cached_moles[/datum/gas/tritium]
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	var/old_heat_capacity = air.heat_capacity()
	var/temperature = air.private_temperature

	var/burned_fuel = min(tritium_moles / FIRE_TRITIUM_BURN_RATE_DELTA, oxygen_moles / (FIRE_TRITIUM_BURN_RATE_DELTA * TRITIUM_OXYGEN_FULLBURN), tritium_moles, oxygen_moles * INVERSE(0.5))
	if(burned_fuel <= 0 || tritium_moles - burned_fuel < 0 || oxygen_moles - burned_fuel * 0.5 < 0) //Shouldn't produce gas from nothing.
		return

	cached_moles[/datum/gas/tritium] -= burned_fuel
	cached_moles[/datum/gas/oxygen] -= burned_fuel * 0.5
	cached_moles[/datum/gas/water_vapor] += burned_fuel

	SET_REACTION_RESULTS(burned_fuel)

	var/atom/location
	if(istype(holder, /datum/pipeline)) //Find the tile the reaction is occurring on, or a random part of the network if it's a pipenet.
		var/datum/pipeline/pipenet = holder
		location = pick(pipenet.members)
	else if(isatom(holder))
		location = holder

	var/energy_released = FIRE_TRITIUM_ENERGY_RELEASED * burned_fuel
	if(location && burned_fuel > TRITIUM_RADIATION_MINIMUM_MOLES && energy_released > TRITIUM_RADIATION_RELEASE_THRESHOLD * (air.volume / CELL_VOLUME) ** ATMOS_RADIATION_VOLUME_EXP && prob(10))
		radiation_pulse(location, max_range = min(sqrt(burned_fuel) / TRITIUM_RADIATION_RANGE_DIVISOR, GAS_REACTION_MAXIMUM_RADIATION_PULSE_RANGE), threshold = TRITIUM_RADIATION_THRESHOLD)

	if(energy_released > 0)
		var/new_heat_capacity = air.heat_capacity()
		if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
			air.private_temperature = (temperature * old_heat_capacity + energy_released) / new_heat_capacity

	. |= REACTING | VOLATILE_REACTION

/**
 * Freon combustion:
 *
 * Combustion of oxygen and freon.
 * Endothermic.
 */
/datum/gas_reaction/standard/freonfire
	priority_group = PRIORITY_FIRE
	name = "Freon Combustion"
	id = "freonfire"
	desc = "Реакция между кислородом и фреоном, потребляющая огромное количество энергии и значительно охлаждающая атмосферу. Может производить \"горячий лёд\"."

/datum/gas_reaction/standard/freonfire/init_reqs()
	requirements = list(
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		/datum/gas/freon = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = FREON_TERMINAL_TEMPERATURE,
		"MAX_TEMP" = FREON_MAXIMUM_BURN_TEMPERATURE,
	)

/datum/gas_reaction/standard/freonfire/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/temperature = air.private_temperature
	var/temperature_scale
	if(temperature < FREON_TERMINAL_TEMPERATURE) //stop the reaction when too cold
		temperature_scale = 0
	else if(temperature < FREON_LOWER_TEMPERATURE)
		temperature_scale = 0.5
	else
		temperature_scale = (FREON_MAXIMUM_BURN_TEMPERATURE - temperature) / (FREON_MAXIMUM_BURN_TEMPERATURE - FREON_TERMINAL_TEMPERATURE) //calculate the scale based on the temperature
	if(temperature_scale <= 0)
		return

	var/oxygen_burn_ratio = OXYGEN_BURN_RATIO_BASE - temperature_scale
	var/freon_burn_rate
	var/list/cached_moles = air.moles
	var/freon_moles = cached_moles[/datum/gas/freon]
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	if(oxygen_moles < freon_moles * FREON_OXYGEN_FULLBURN)
		freon_burn_rate = ((oxygen_moles / FREON_OXYGEN_FULLBURN) / FREON_BURN_RATE_DELTA) * temperature_scale
	else
		freon_burn_rate = (freon_moles / FREON_BURN_RATE_DELTA) * temperature_scale

	if(freon_burn_rate < MINIMUM_HEAT_CAPACITY)
		return

	var/old_heat_capacity = air.heat_capacity()
	freon_burn_rate = min(freon_burn_rate, freon_moles, oxygen_moles * INVERSE(oxygen_burn_ratio)) //Ensures matter is conserved properly
	cached_moles[/datum/gas/freon] = QUANTIZE(freon_moles - freon_burn_rate)
	cached_moles[/datum/gas/oxygen] = QUANTIZE(oxygen_moles - (freon_burn_rate * oxygen_burn_ratio))
	cached_moles[/datum/gas/carbon_dioxide] += freon_burn_rate

	if(temperature < HOT_ICE_FORMATION_MAXIMUM_TEMPERATURE && temperature > HOT_ICE_FORMATION_MINIMUM_TEMPERATURE && prob(HOT_ICE_FORMATION_PROB) && isturf(holder))
		new /obj/item/stack/sheet/hot_ice(holder)

	SET_REACTION_RESULTS(freon_burn_rate * (1 + oxygen_burn_ratio))
	var/energy_consumed = FIRE_FREON_ENERGY_CONSUMED * freon_burn_rate
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max((temperature * old_heat_capacity - energy_consumed) / new_heat_capacity, TCMB)

	. |= REACTING | VOLATILE_REACTION


// N2O

/**
 * Nitrous oxide Formation:
 *
 * Formation of N2O.
 * Endothermic.
 * Requires BZ as a catalyst.
 */
/datum/gas_reaction/standard/nitrousformation //formation of n2o, exothermic, requires bz as catalyst
	priority_group = PRIORITY_FORMATION
	name = "Образование закиси азота"
	id = "nitrousformation"
	desc = "Образование закиси азота с BZ в качестве катализатора."

/datum/gas_reaction/standard/nitrousformation/init_reqs()
	requirements = list(
		/datum/gas/oxygen = 10,
		/datum/gas/nitrogen = 20,
		/datum/gas/bz = 5,
		"MIN_TEMP" = N2O_FORMATION_MIN_TEMPERATURE,
		"MAX_TEMP" = N2O_FORMATION_MAX_TEMPERATURE,
	)

/datum/gas_reaction/standard/nitrousformation/react(datum/gas_mixture/air)
	var/list/cached_moles = air.moles
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	var/nitrogen_moles = cached_moles[/datum/gas/nitrogen]
	var/heat_efficiency = min(oxygen_moles * INVERSE(0.5), nitrogen_moles)
	if((oxygen_moles - heat_efficiency * 0.5 < 0) || (nitrogen_moles - heat_efficiency < 0))
		return NO_REACTION // Shouldn't produce gas from nothing.

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/oxygen] -= heat_efficiency * 0.5
	cached_moles[/datum/gas/nitrogen] -= heat_efficiency
	cached_moles[/datum/gas/nitrous_oxide] += heat_efficiency

	SET_REACTION_RESULTS(heat_efficiency)
	var/energy_released = heat_efficiency * N2O_FORMATION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((air.private_temperature * old_heat_capacity + energy_released) / new_heat_capacity), TCMB) // The air cools down when reacting.
	return REACTING


/**
 * Nitrous Oxide Decomposition
 *
 * Decomposition of N2O.
 * Exothermic.
 */
/datum/gas_reaction/standard/nitrous_decomp
	priority_group = PRIORITY_POST_FORMATION
	name = "Разложение закиси азота"
	id = "nitrous_decomp"
	desc = "Разложение закиси азота при высокой температуре."

/datum/gas_reaction/standard/nitrous_decomp/init_reqs()
	requirements = list(
		/datum/gas/nitrous_oxide = MINIMUM_MOLE_COUNT * 2,
		"MIN_TEMP" = N2O_DECOMPOSITION_MIN_TEMPERATURE,
	)

/datum/gas_reaction/standard/nitrous_decomp/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/nitrous_oxide_moles = cached_moles[/datum/gas/nitrous_oxide]
	var/temperature = air.private_temperature

	var/reaction_percent = clamp(0.00002 * (temperature - 0.00001 * temperature ** 2), 0.0, 1.0)
	var/nitrous_decomposed = reaction_percent * nitrous_oxide_moles
	if(nitrous_decomposed <= 0)
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/nitrous_oxide] -= nitrous_decomposed
	cached_moles[/datum/gas/nitrogen] += nitrous_decomposed
	cached_moles[/datum/gas/oxygen] += nitrous_decomposed / 2

	SET_REACTION_RESULTS(nitrous_decomposed)
	var/energy_released = N2O_DECOMPOSITION_ENERGY * nitrous_decomposed
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = (temperature * old_heat_capacity + energy_released) / new_heat_capacity

	. |= REACTING


// BZ

/**
 * BZ Formation
 *
 * Formation of BZ by combining plasma and nitrous oxide at low pressures.
 * Exothermic.
 */
/datum/gas_reaction/standard/bzformation
	priority_group = PRIORITY_FORMATION
	name = "Образование BZ "
	id = "bzformation"
	desc = "Образование BZ с использованием плазмы и закиси азота."

/datum/gas_reaction/standard/bzformation/init_reqs()
	requirements = list(
		/datum/gas/nitrous_oxide = 10,
		/datum/gas/plasma = 10,
		"MAX_TEMP" = BZ_FORMATION_MAX_TEMPERATURE,
	)

/datum/gas_reaction/standard/bzformation/react(datum/gas_mixture/air)
	var/list/cached_moles = air.moles
	var/nitrous_oxide_moles = cached_moles[/datum/gas/nitrous_oxide]
	var/plasma_moles = cached_moles[/datum/gas/plasma]
	var/pressure = air.return_pressure()
	var/volume = air.return_volume()
	var/environment_effciency = volume/pressure		//More volume and less pressure gives better rates
	var/ratio_efficency = min(nitrous_oxide_moles/plasma_moles, 1)  //Less n2o than plasma give lower rates
	var/nitrous_oxide_decomposed_factor = max(4 * (plasma_moles / (nitrous_oxide_moles + plasma_moles) - 0.75), 0) // Nitrous oxide decomposes when there are more than 3 parts plasma per n2o.
	var/bz_formed = min(0.01 * ratio_efficency * environment_effciency, nitrous_oxide_moles * INVERSE(0.4), plasma_moles * INVERSE(0.8 * (1 - nitrous_oxide_decomposed_factor)))

	if(nitrous_oxide_moles - bz_formed * 0.4 < 0  || plasma_moles - 0.8 * bz_formed * (1 - nitrous_oxide_decomposed_factor) < 0 || bz_formed <= 0)
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()

	/**
	*If n2o-plasma ratio is less than 1:3 start decomposing n2o.
	*Rate of decomposition vs BZ production increases as n2o concentration gets lower
	*Plasma acts as a catalyst on decomposition, so it doesn't get consumed in the process.
	*N2O decomposes with its normal decomposition energy
	*/
	if(nitrous_oxide_decomposed_factor>0)
		var/amount_decomposed = 0.4 * bz_formed * nitrous_oxide_decomposed_factor
		cached_moles[/datum/gas/nitrogen] += amount_decomposed
		cached_moles[/datum/gas/oxygen] += 0.5 * amount_decomposed

	cached_moles[/datum/gas/bz] += bz_formed * (1-nitrous_oxide_decomposed_factor)
	cached_moles[/datum/gas/nitrous_oxide] -= 0.4 * bz_formed
	cached_moles[/datum/gas/plasma] -= 0.8 * bz_formed * (1-nitrous_oxide_decomposed_factor)

	SET_REACTION_RESULTS(bz_formed)
	var/energy_released = bz_formed * (BZ_FORMATION_ENERGY + nitrous_oxide_decomposed_factor * (N2O_DECOMPOSITION_ENERGY - BZ_FORMATION_ENERGY))
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((air.private_temperature * old_heat_capacity + energy_released) / new_heat_capacity), TCMB)
	return REACTING


// Pluoxium

/**
 * Pluoxium Formation:
 *
 * Consumes a tiny amount of tritium to convert CO2 and oxygen to pluoxium.
 * Exothermic.
 */
/datum/gas_reaction/standard/pluox_formation
	priority_group = PRIORITY_FORMATION
	name = "Образование плюоксия"
	id = "pluox_formation"
	desc = "Альтернативный метод производства плюоксия, использующий тритий."

/datum/gas_reaction/standard/pluox_formation/init_reqs()
	requirements = list(
		/datum/gas/carbon_dioxide = MINIMUM_MOLE_COUNT,
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		/datum/gas/tritium = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = PLUOXIUM_FORMATION_MIN_TEMP,
		"MAX_TEMP" = PLUOXIUM_FORMATION_MAX_TEMP,
	)

/datum/gas_reaction/standard/pluox_formation/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles
	var/carbon_dioxide_moles = cached_moles[/datum/gas/carbon_dioxide]
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	var/tritium_moles = cached_moles[/datum/gas/tritium]
	var/produced_amount = min(PLUOXIUM_FORMATION_MAX_RATE, carbon_dioxide_moles, oxygen_moles * INVERSE(0.5), tritium_moles * INVERSE(0.01))
	if(produced_amount <= 0 || carbon_dioxide_moles - produced_amount < 0 || oxygen_moles - produced_amount * 0.5 < 0 || tritium_moles - produced_amount * 0.01 < 0)
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/carbon_dioxide] -= produced_amount
	cached_moles[/datum/gas/oxygen] -= produced_amount * 0.5
	cached_moles[/datum/gas/tritium] -= produced_amount * 0.01
	cached_moles[/datum/gas/pluoxium] += produced_amount
	cached_moles[/datum/gas/hydrogen] += produced_amount * 0.01

	SET_REACTION_RESULTS(produced_amount)
	var/energy_released = produced_amount * PLUOXIUM_FORMATION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max((air.private_temperature * old_heat_capacity + energy_released) / new_heat_capacity, TCMB)
	return REACTING


// Nitrium

/**
 * Nitrium Formation:
 *
 * The formation of nitrium.
 * Endothermic.
 * Requires BZ.
 */
/datum/gas_reaction/standard/nitrium_formation
	priority_group = PRIORITY_FORMATION
	name = "Образование нитрия"
	id = "nitrium_formation"
	desc = "Образование нитрия из BZ, трития и азота."

/datum/gas_reaction/standard/nitrium_formation/init_reqs()
	requirements = list(
		/datum/gas/tritium = 20,
		/datum/gas/nitrogen = 10,
		/datum/gas/bz = 5,
		"MIN_TEMP" = NITRIUM_FORMATION_MIN_TEMP,
	)

/datum/gas_reaction/standard/nitrium_formation/react(datum/gas_mixture/air)
	var/list/cached_moles = air.moles
	var/tritium_moles = cached_moles[/datum/gas/tritium]
	var/nitrogen_moles = cached_moles[/datum/gas/nitrogen]
	var/bz_moles = cached_moles[/datum/gas/bz]
	var/temperature = air.private_temperature
	var/heat_efficiency = min(temperature / NITRIUM_FORMATION_TEMP_DIVISOR, tritium_moles, nitrogen_moles, bz_moles * INVERSE(0.05))

	if(heat_efficiency <= 0 || (tritium_moles - heat_efficiency < 0) || (nitrogen_moles - heat_efficiency < 0) || (bz_moles - heat_efficiency * 0.05 < 0)) //Shouldn't produce gas from nothing.
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/tritium] -= heat_efficiency
	cached_moles[/datum/gas/nitrogen] -= heat_efficiency
	cached_moles[/datum/gas/bz] -= heat_efficiency * 0.05 //bz gets consumed to balance the nitrium production and not make it too common and/or easy
	cached_moles[/datum/gas/nitrium] += heat_efficiency


	SET_REACTION_RESULTS(heat_efficiency)
	var/energy_used = heat_efficiency * NITRIUM_FORMATION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity - energy_used) / new_heat_capacity), TCMB) //the air cools down when reacting
	return REACTING


/**
 * Nitrium Decomposition:
 *
 * The decomposition of nitrium.
 * Exothermic.
 * Requires oxygen as catalyst.
 */
/datum/gas_reaction/standard/nitrium_decomposition
	priority_group = PRIORITY_POST_FORMATION
	name = "Разложение нитрия"
	id = "nitrium_decomp"
	desc = "Разложение нитрия при контакте с кислородом при нормальной температуре."

/datum/gas_reaction/standard/nitrium_decomposition/init_reqs()
	requirements = list(
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		/datum/gas/nitrium = MINIMUM_MOLE_COUNT,
		"MAX_TEMP" = NITRIUM_DECOMPOSITION_MAX_TEMP,
	)

/datum/gas_reaction/standard/nitrium_decomposition/react(datum/gas_mixture/air)
	var/list/cached_moles = air.moles
	var/nitrium_moles = cached_moles[/datum/gas/nitrium]
	var/temperature = air.private_temperature

	//This reaction is aggressively slow. like, a tenth of a mole per fire slow. Keep that in mind
	var/heat_efficiency = min(temperature / NITRIUM_DECOMPOSITION_TEMP_DIVISOR, nitrium_moles)

	if(heat_efficiency <= 0 || (nitrium_moles - heat_efficiency < 0)) //Shouldn't produce gas from nothing.
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	air.assert_gases(/datum/gas/nitrogen, /datum/gas/hydrogen)
	cached_moles[/datum/gas/nitrium] -= heat_efficiency
	cached_moles[/datum/gas/hydrogen] += heat_efficiency
	cached_moles[/datum/gas/nitrogen] += heat_efficiency

	SET_REACTION_RESULTS(heat_efficiency)
	var/energy_released = heat_efficiency * NITRIUM_DECOMPOSITION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity + energy_released) / new_heat_capacity), TCMB) //the air heats up when reacting
	return REACTING


/**
 * Freon formation:
 *
 * The formation of freon.
 * Endothermic.
 */
/datum/gas_reaction/standard/freonformation
	priority_group = PRIORITY_FORMATION
	name = "Образование фреона"
	id = "freonformation"
	desc = "Образование фреона с использованием плазмы, углекислого газа и BZ при высокой температуре."

/datum/gas_reaction/standard/freonformation/init_reqs() //minimum requirements for freon formation
	requirements = list(
		/datum/gas/plasma = MINIMUM_MOLE_COUNT * 6,
		/datum/gas/carbon_dioxide = MINIMUM_MOLE_COUNT * 3,
		/datum/gas/bz = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = FREON_FORMATION_MIN_TEMPERATURE,
	)

/datum/gas_reaction/standard/freonformation/react(datum/gas_mixture/air)
	var/list/cached_moles = air.moles
	var/plasma_moles = cached_moles[/datum/gas/plasma]
	var/carbon_dioxide_moles = cached_moles[/datum/gas/carbon_dioxide]
	var/bz_moles = cached_moles[/datum/gas/bz]
	var/temperature = air.private_temperature
	var/minimal_mole_factor = min(plasma_moles *  INVERSE(0.6), bz_moles *  INVERSE(0.1), carbon_dioxide_moles *  INVERSE(0.3))

	var/equation_first_part = NUM_E ** (-(((temperature - 800) / 200) ** 2))
	var/equation_second_part = 3 / (1 + NUM_E ** (-0.001 * (temperature - 6000)))
	var/heat_factor = equation_first_part + equation_second_part

	var/freon_formed = min(heat_factor * minimal_mole_factor * 0.05, plasma_moles * INVERSE(0.6), carbon_dioxide_moles * INVERSE(0.3), bz_moles * INVERSE(0.1))
	if(freon_formed <= 0 || (plasma_moles - freon_formed * 0.6 < 0) || (carbon_dioxide_moles - freon_formed * 0.3 < 0) || (bz_moles - freon_formed * 0.1 < 0)) //Shouldn't produce gas from nothing.
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/plasma] -= freon_formed * 0.6
	cached_moles[/datum/gas/carbon_dioxide] -= freon_formed * 0.3
	cached_moles[/datum/gas/bz] -= freon_formed * 0.1
	cached_moles[/datum/gas/freon] += freon_formed

	SET_REACTION_RESULTS(freon_formed)

	var/energy_consumed = (7000 / (1 + NUM_E ** (-0.0015 * (temperature - 6000))) + 1000) * freon_formed * 0.1
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity - energy_consumed)/new_heat_capacity), TCMB)
	return REACTING


/**
 * Hyper-Noblium Formation:
 *
 * Extremely exothermic.
 * Requires very low temperatures.
 * Due to its high mass, hyper-noblium uses large amounts of nitrogen and tritium.
 * BZ can be used as a catalyst to make it less exothermic.
 */
/datum/gas_reaction/standard/nobliumformation
	priority_group = PRIORITY_FORMATION
	name = "Конденсация гипер-ноблия"
	id = "nobformation"
	desc = "Производство гипер-ноблия из азота и трития при очень низких температурах."

/datum/gas_reaction/standard/nobliumformation/init_reqs()
	requirements = list(
		/datum/gas/nitrogen = 10,
		/datum/gas/tritium = 5,
		"MIN_TEMP" = NOBLIUM_FORMATION_MIN_TEMP,
		"MAX_TEMP" = NOBLIUM_FORMATION_MAX_TEMP,
	)

/datum/gas_reaction/standard/nobliumformation/react(datum/gas_mixture/air)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/nitrogen_moles = cached_moles[/datum/gas/nitrogen]
	var/tritium_moles = cached_moles[/datum/gas/tritium]
	/// List of gases we will assert, and possibly garbage collect.
	var/list/asserted_gases = list(/datum/gas/hypernoblium, /datum/gas/bz)
	air.assert_gases(arglist(asserted_gases))
	var/bz_moles = cached_moles[/datum/gas/bz]
	var/reduction_factor = clamp(tritium_moles / (tritium_moles + bz_moles), 0.001 , 1) //reduces trit consumption in presence of bz upward to 0.1% reduction
	var/nob_formed = min((nitrogen_moles + tritium_moles) * 0.01, tritium_moles * INVERSE(5 * reduction_factor), nitrogen_moles * INVERSE(10))

	//calling QUANTIZE on results to round very small floating point values.
	if(QUANTIZE(nob_formed) <= 0 || (QUANTIZE(tritium_moles - 5 * nob_formed * reduction_factor) < 0) || (QUANTIZE(nitrogen_moles - 10 * nob_formed) < 0))
		air.garbage_collect()
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/tritium] -= 5 * nob_formed * reduction_factor
	cached_moles[/datum/gas/nitrogen] -= 10 * nob_formed
	cached_moles[/datum/gas/hypernoblium] += nob_formed // I'm not going to nitpick, but N20H10 feels like it should be an explosive more than anything.

	SET_REACTION_RESULTS(nob_formed)
	var/energy_released = nob_formed * NOBLIUM_FORMATION_ENERGY / max(bz_moles, 1)
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((air.private_temperature * old_heat_capacity + energy_released) / new_heat_capacity), TCMB)
	. |= REACTING | VOLATILE_REACTION


// Halon

/**
 * Halon Combustion:
 *
 * Consumes a large amount of oxygen relative to the amount of halon consumed.
 * Produces carbon dioxide.
 * Endothermic.
 */
/datum/gas_reaction/standard/halon_o2removal
	priority_group = PRIORITY_PRE_FORMATION
	name = "Поглощение кислорода галоном"
	id = "halon_o2removal"
	desc = "Взаимодействие галона с кислородом, которое можно использовать для тушения пожаров."

/datum/gas_reaction/standard/halon_o2removal/init_reqs()
	requirements = list(
		/datum/gas/halon = MINIMUM_MOLE_COUNT,
		/datum/gas/oxygen = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = HALON_COMBUSTION_MIN_TEMPERATURE,
	)

/datum/gas_reaction/standard/halon_o2removal/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/halon_moles = cached_moles[/datum/gas/halon]
	var/oxygen_moles = cached_moles[/datum/gas/oxygen]
	var/temperature = air.private_temperature

	var/heat_efficiency = min(temperature / HALON_COMBUSTION_TEMPERATURE_SCALE, halon_moles, oxygen_moles * INVERSE(20))
	if(heat_efficiency <= 0 || (halon_moles - heat_efficiency < 0) || (oxygen_moles - heat_efficiency * 20 < 0)) //Shouldn't produce gas from nothing.
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/halon] -= heat_efficiency
	cached_moles[/datum/gas/oxygen] -= heat_efficiency * 20
	cached_moles[/datum/gas/pluoxium] += heat_efficiency * 2.5

	SET_REACTION_RESULTS(heat_efficiency * 5)
	var/energy_used = heat_efficiency * HALON_COMBUSTION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity - energy_used) / new_heat_capacity), TCMB)

	. |= REACTING


// Healium

/**
 * Healium Formation:
 *
 * Exothermic
 */
/datum/gas_reaction/standard/healium_formation
	priority_group = PRIORITY_FORMATION
	name = "Образование хилиума"
	id = "healium_formation"
	desc = "Образование хилиума с использованием BZ и фреона."

/datum/gas_reaction/standard/healium_formation/init_reqs()
	requirements = list(
		/datum/gas/bz = MINIMUM_MOLE_COUNT,
		/datum/gas/freon = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = HEALIUM_FORMATION_MIN_TEMP,
		"MAX_TEMP" = HEALIUM_FORMATION_MAX_TEMP,
	)

/datum/gas_reaction/standard/healium_formation/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles
	var/bz_moles = cached_moles[/datum/gas/bz]
	var/freon_moles = cached_moles[/datum/gas/freon]
	var/temperature = air.private_temperature
	var/heat_efficiency = min(temperature * 0.3, freon_moles * INVERSE(2.75), bz_moles * INVERSE(0.25))
	if(heat_efficiency <= 0 || (freon_moles - heat_efficiency * 2.75 < 0) || (bz_moles - heat_efficiency * 0.25 < 0)) //Shouldn't produce gas from nothing.
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/freon] -= heat_efficiency * 2.75
	cached_moles[/datum/gas/bz] -= heat_efficiency * 0.25
	cached_moles[/datum/gas/healium] += heat_efficiency * 3

	SET_REACTION_RESULTS(heat_efficiency * 3)
	var/energy_released = heat_efficiency * HEALIUM_FORMATION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity + energy_released) / new_heat_capacity), TCMB)
	return REACTING

/**
 * Zauker Formation:
 *
 * Exothermic.
 * Requires Hypernoblium.
 */
/datum/gas_reaction/standard/zauker_formation
	priority_group = PRIORITY_FORMATION
	name = "Образование заукера"
	id = "zauker_formation"
	desc = "Образование заукера с использованием гипер-ноблия и нитрия при очень высоких температурах."

/datum/gas_reaction/standard/zauker_formation/init_reqs()
	requirements = list(
		/datum/gas/hypernoblium = MINIMUM_MOLE_COUNT,
		/datum/gas/nitrium = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = ZAUKER_FORMATION_MIN_TEMPERATURE,
		"MAX_TEMP" = ZAUKER_FORMATION_MAX_TEMPERATURE,
	)

/datum/gas_reaction/standard/zauker_formation/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles
	var/hypernoblium_moles = cached_moles[/datum/gas/hypernoblium]
	var/nitrium_moles = cached_moles[/datum/gas/nitrium]
	var/temperature = air.private_temperature

	var/heat_efficiency = min(temperature * ZAUKER_FORMATION_TEMPERATURE_SCALE, hypernoblium_moles * INVERSE(0.01), nitrium_moles * INVERSE(0.5))
	if(heat_efficiency <= 0 || (hypernoblium_moles - heat_efficiency * 0.01 < 0) || (nitrium_moles - heat_efficiency * 0.5 < 0)) //Shouldn't produce gas from nothing.
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/hypernoblium] -= heat_efficiency * 0.01
	cached_moles[/datum/gas/nitrium] -= heat_efficiency * 0.5
	cached_moles[/datum/gas/zauker] += heat_efficiency * 0.5

	SET_REACTION_RESULTS(heat_efficiency * 0.5)
	var/energy_used = heat_efficiency * ZAUKER_FORMATION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity - energy_used) / new_heat_capacity), TCMB)
	return REACTING


/**
 * Zauker Decomposition:
 *
 * Occurs in the presence of nitrogen to prevent zauker floods.
 * Exothermic.
 */
/datum/gas_reaction/standard/zauker_decomp
	priority_group = PRIORITY_POST_FORMATION
	name = "Разложение заукера"
	id = "zauker_decomp"
	desc = "Разложение заукера при контакте с азотом."

/datum/gas_reaction/standard/zauker_decomp/init_reqs()
	requirements = list(
		/datum/gas/nitrogen = MINIMUM_MOLE_COUNT,
		/datum/gas/zauker = MINIMUM_MOLE_COUNT,
	)

/datum/gas_reaction/standard/zauker_decomp/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles //this speeds things up because accessing datum vars is slow
	var/nitrogen_moles = cached_moles[/datum/gas/nitrogen]
	var/zauker_moles = cached_moles[/datum/gas/zauker]
	var/burned_fuel = min(ZAUKER_DECOMPOSITION_MAX_RATE, nitrogen_moles, zauker_moles)
	if(burned_fuel <= 0 || zauker_moles - burned_fuel < 0)
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/zauker] -= burned_fuel
	cached_moles[/datum/gas/oxygen] += burned_fuel * 0.3
	cached_moles[/datum/gas/nitrogen] += burned_fuel * 0.7

	SET_REACTION_RESULTS(burned_fuel)
	var/energy_released = ZAUKER_DECOMPOSITION_ENERGY * burned_fuel
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max((air.private_temperature * old_heat_capacity + energy_released) / new_heat_capacity, TCMB)
	return REACTING


// Proto-Nitrate

/**
 * Proto-Nitrate formation:
 *
 * Exothermic.
 */
/datum/gas_reaction/standard/proto_nitrate_formation
	priority_group = PRIORITY_FORMATION
	name = "Образование прото-нитрата"
	id = "proto_nitrate_formation"
	desc = "Образование прото-нитрата из плюоксия и водорода при высоких температурах."

/datum/gas_reaction/standard/proto_nitrate_formation/init_reqs()
	requirements = list(
		/datum/gas/pluoxium = MINIMUM_MOLE_COUNT,
		/datum/gas/hydrogen = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = PN_FORMATION_MIN_TEMPERATURE,
		"MAX_TEMP" = PN_FORMATION_MAX_TEMPERATURE,
	)

/datum/gas_reaction/standard/proto_nitrate_formation/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles
	var/pluoxium_moles = cached_moles[/datum/gas/pluoxium]
	var/hydrogen_moles = cached_moles[/datum/gas/hydrogen]
	var/temperature = air.private_temperature

	var/heat_efficiency = min(temperature * 0.005, pluoxium_moles * INVERSE(0.2), hydrogen_moles * INVERSE(2))
	if(heat_efficiency <= 0 || (pluoxium_moles - heat_efficiency * 0.2 < 0) || (hydrogen_moles - heat_efficiency * 2 < 0)) //Shouldn't produce gas from nothing.
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/hydrogen] -= heat_efficiency * 2
	cached_moles[/datum/gas/pluoxium] -= heat_efficiency * 0.2
	cached_moles[/datum/gas/proto_nitrate] += heat_efficiency * 2.2

	SET_REACTION_RESULTS(heat_efficiency * 2.2)
	var/energy_released = heat_efficiency * PN_FORMATION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(((temperature * old_heat_capacity + energy_released) / new_heat_capacity), TCMB)
	return REACTING

/**
 * Proto-Nitrate Hydrogen Conversion
 *
 * Converts hydrogen into proto-nitrate.
 * Endothermic.
 */
/datum/gas_reaction/standard/proto_nitrate_hydrogen_response
	priority_group = PRIORITY_PRE_FORMATION
	name = "Реакция водорода с прото-нитратом"
	id = "proto_nitrate_hydrogen_response"
	desc = "Превращение водорода в прото-нитрат, под воздействием прото-нитрата."

/datum/gas_reaction/standard/proto_nitrate_hydrogen_response/init_reqs()
	requirements = list(
		/datum/gas/proto_nitrate = MINIMUM_MOLE_COUNT,
		/datum/gas/hydrogen = PN_HYDROGEN_CONVERSION_THRESHOLD,
	)

/datum/gas_reaction/standard/proto_nitrate_hydrogen_response/react(datum/gas_mixture/air, datum/holder)
	var/list/cached_moles = air.moles
	var/proto_nitrate_moles = cached_moles[/datum/gas/proto_nitrate]
	var/hydrogen_moles = cached_moles[/datum/gas/hydrogen]
	var/produced_amount = min(PN_HYDROGEN_CONVERSION_MAX_RATE, hydrogen_moles, proto_nitrate_moles)
	if(produced_amount <= 0 || hydrogen_moles - produced_amount < 0)
		return NO_REACTION

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/hydrogen] -= produced_amount
	cached_moles[/datum/gas/proto_nitrate] += produced_amount * 0.5

	SET_REACTION_RESULTS(produced_amount * 0.5)
	var/energy_used = produced_amount * PN_HYDROGEN_CONVERSION_ENERGY
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max((air.private_temperature * old_heat_capacity - energy_used) / new_heat_capacity, TCMB)
	return REACTING

/**
 * Proto-Nitrate Tritium De-irradiation
 *
 * Converts tritium to hydrogen.
 * Releases radiation.
 * Exothermic.
 */
/datum/gas_reaction/standard/proto_nitrate_tritium_response
	priority_group = PRIORITY_PRE_FORMATION
	name = "Реакция трития с прото-нитратом"
	id = "proto_nitrate_tritium_response"
	desc = "Превращение трития в водород, потребляющее небольшое количество прото-нитрата."

/datum/gas_reaction/standard/proto_nitrate_tritium_response/init_reqs()
	requirements = list(
		/datum/gas/proto_nitrate = MINIMUM_MOLE_COUNT,
		/datum/gas/tritium = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = PN_TRITIUM_CONVERSION_MIN_TEMP,
		"MAX_TEMP" = PN_TRITIUM_CONVERSION_MAX_TEMP,
	)

/datum/gas_reaction/standard/proto_nitrate_tritium_response/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/proto_nitrate_moles = cached_moles[/datum/gas/proto_nitrate]
	var/tritium_moles = cached_moles[/datum/gas/tritium]
	var/temperature = air.private_temperature
	var/produced_amount = min(temperature / 34 * (tritium_moles * proto_nitrate_moles) / (tritium_moles + 10 * proto_nitrate_moles), tritium_moles, proto_nitrate_moles * INVERSE(0.01))
	if(tritium_moles - produced_amount < 0 || proto_nitrate_moles - produced_amount * 0.01 < 0)
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/proto_nitrate] -= produced_amount * 0.01
	cached_moles[/datum/gas/tritium] -= produced_amount
	cached_moles[/datum/gas/hydrogen] += produced_amount

	SET_REACTION_RESULTS(produced_amount)
	var/atom/location
	var/energy_released = produced_amount * PN_TRITIUM_CONVERSION_ENERGY
	if(istype(holder,/datum/pipeline)) //Find the tile the reaction is occurring on, or a random part of the network if it's a pipenet.
		var/datum/pipeline/pipenet = holder
		location = pick(pipenet.members)
	else if(isatom(holder))
		location = holder
	if(location && energy_released > PN_TRITIUM_CONVERSION_RAD_RELEASE_THRESHOLD * (air.volume / CELL_VOLUME) ** ATMOS_RADIATION_VOLUME_EXP)
		. |= VOLATILE_REACTION
		radiation_pulse(location, max_range = min(sqrt(produced_amount) / PN_TRITIUM_RAD_RANGE_DIVISOR, GAS_REACTION_MAXIMUM_RADIATION_PULSE_RANGE), threshold = PN_TRITIUM_RAD_THRESHOLD)

	if(energy_released)
		var/new_heat_capacity = air.heat_capacity()
		if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
			air.private_temperature = max((temperature * old_heat_capacity + energy_released) / new_heat_capacity, TCMB)

		. |= REACTING

/**
 * Proto-Nitrate BZase Action
 *
 * Breaks BZ down into nitrogen, helium, and plasma in the presence of proto-nitrate.
 */
/datum/gas_reaction/standard/proto_nitrate_bz_response
	priority_group = PRIORITY_PRE_FORMATION
	name = "Реакция прото-нитрата с BZ "
	id = "proto_nitrate_bz_response"
	desc = "Разложение BZ на азот, гелий и плазму под действием прото-нитрата при низких температурах."

/datum/gas_reaction/standard/proto_nitrate_bz_response/init_reqs()
	requirements = list(
		/datum/gas/proto_nitrate = MINIMUM_MOLE_COUNT,
		/datum/gas/bz = MINIMUM_MOLE_COUNT,
		"MIN_TEMP" = PN_BZASE_MIN_TEMP,
		"MAX_TEMP" = PN_BZASE_MAX_TEMP,
	)

/datum/gas_reaction/standard/proto_nitrate_bz_response/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/proto_nitrate_moles = cached_moles[/datum/gas/proto_nitrate]
	var/bz_moles = cached_moles[/datum/gas/bz]
	var/temperature = air.private_temperature
	var/consumed_amount = min(temperature / 2240 * bz_moles * proto_nitrate_moles / (bz_moles + proto_nitrate_moles), bz_moles, proto_nitrate_moles)
	if(consumed_amount <= 0 || bz_moles - consumed_amount < 0)
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/bz] -= consumed_amount
	cached_moles[/datum/gas/nitrogen] += consumed_amount * 0.4
	cached_moles[/datum/gas/helium] += consumed_amount * 1.6
	cached_moles[/datum/gas/plasma] += consumed_amount * 0.8

	SET_REACTION_RESULTS(consumed_amount)
	var/atom/location
	var/energy_released = consumed_amount * PN_BZASE_ENERGY
	if(istype(holder,/datum/pipeline)) //Find the tile the reaction is occurring on, or a random part of the network if it's a pipenet.
		var/datum/pipeline/pipenet = holder
		location = pick(pipenet.members)
	else if(isatom(holder))
		location = holder
	if(location && energy_released > PN_BZASE_RAD_RELEASE_THRESHOLD * (air.volume / CELL_VOLUME) ** ATMOS_RADIATION_VOLUME_EXP)
		. |= VOLATILE_REACTION
		///How many nuclear particles will fire in this reaction.
		var/nuclear_particle_amount = min(round(consumed_amount / PN_BZASE_NUCLEAR_PARTICLE_DIVISOR), PN_BZASE_NUCLEAR_PARTICLE_MAXIMUM)
		for(var/i in 1 to nuclear_particle_amount)
			location.fire_nuclear_particle()
		radiation_pulse(location, max_range = min(sqrt(consumed_amount - nuclear_particle_amount * PN_BZASE_NUCLEAR_PARTICLE_RADIATION_ENERGY_CONVERSION) / PN_BZASE_RAD_RANGE_DIVISOR, GAS_REACTION_MAXIMUM_RADIATION_PULSE_RANGE), threshold = PN_BZASE_RAD_THRESHOLD)
		visible_hallucination_pulse(location, 1, consumed_amount * 2 SECONDS)

	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max((temperature * old_heat_capacity + energy_released) / new_heat_capacity, TCMB)
	. |= REACTING

/datum/gas_reaction/standard/antinoblium_replication
	priority_group = PRIORITY_FORMATION
	name = "Репликация анти-ноблия"
	id = "antinoblium_replication"
	desc = "Анти-ноблий разлагает все газы в большее количество самого себя."

/datum/gas_reaction/standard/antinoblium_replication/init_reqs()
	requirements = list(
		/datum/gas/antinoblium = MOLES_GAS_VISIBLE,
		"MIN_TEMP" = REACTION_OPPRESSION_MIN_TEMP,
	)

/**
 * Anti-Noblium Replication
 *
 * Converts all gases into antinoblium.
 */
/datum/gas_reaction/standard/antinoblium_replication/react(datum/gas_mixture/air, datum/holder)
	. = REACTING | VOLATILE_REACTION
	var/list/cached_moles = air.moles
	var/heat_capacity = air.heat_capacity()
	var/total_moles = air.total_moles()
	var/antinoblium_moles = cached_moles[/datum/gas/antinoblium]
	var/total_not_antinoblium_moles = total_moles - antinoblium_moles
	var/reaction_rate = min(antinoblium_moles / ANTINOBLIUM_CONVERSION_DIVISOR, total_not_antinoblium_moles)
	if(total_not_antinoblium_moles < MINIMUM_MOLE_COUNT) // Clear up the remaining gases if this condition is met.
		. = NO_REACTION
		reaction_rate = total_not_antinoblium_moles
	for(var/gas_id, value in cached_moles)
		if(gas_id == /datum/gas/antinoblium)
			continue
		if(. == NO_REACTION) // Let the gases get properly cleared while avoiding potential division by 0.
			cached_moles[gas_id] = 0
			continue
		cached_moles[gas_id] -= reaction_rate * value / total_not_antinoblium_moles
	cached_moles[/datum/gas/antinoblium] += reaction_rate

	SET_REACTION_RESULTS(reaction_rate)
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = max(air.private_temperature * heat_capacity / new_heat_capacity, TCMB)


/datum/gas_reaction/standard/agent_b_conversion
	priority_group = PRIORITY_PRE_FORMATION
	name = "Конверсия агента B"
	id = "agent_b_conversion"
	desc = "Агент B превращает углекислый газ в кислород в присутствии плазмы."

/datum/gas_reaction/standard/agent_b_conversion/init_reqs()
	requirements = list(
		/datum/gas/agent_b = MINIMUM_MOLE_COUNT,
		/datum/gas/carbon_dioxide = MINIMUM_HEAT_CAPACITY,
		/datum/gas/plasma = MINIMUM_HEAT_CAPACITY,
		"MIN_TEMP" = AGENT_B_CONVERSION_TEMPERATURE,
	)

/datum/gas_reaction/standard/agent_b_conversion/react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	var/agent_b_moles = cached_moles[/datum/gas/agent_b]
	var/carbon_dioxide_moles = cached_moles[/datum/gas/carbon_dioxide]
	var/plasma_moles = cached_moles[/datum/gas/plasma]

	var/co2_converted = min(carbon_dioxide_moles * 0.75, plasma_moles * 0.25, agent_b_moles * 0.05)
	if(co2_converted <= 0)
		return

	var/old_heat_capacity = air.heat_capacity()
	cached_moles[/datum/gas/carbon_dioxide] -= co2_converted
	cached_moles[/datum/gas/oxygen] += co2_converted
	cached_moles[/datum/gas/agent_b] -= co2_converted * 0.05

	SET_REACTION_RESULTS(co2_converted)
	var/energy_released = AGENT_B_CONVERSION_ENERGY * co2_converted
	var/new_heat_capacity = air.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air.private_temperature = (air.private_temperature * old_heat_capacity + energy_released) / new_heat_capacity

	. |= REACTING

#undef SET_REACTION_RESULTS
