GLOBAL_LIST_INIT(electrolyzer_reactions, electrolyzer_reactions_list())

/*
 * Global proc to build the electrolyzer reactions list
 */
/proc/electrolyzer_reactions_list()
	var/list/built_reaction_list = list()
	for(var/reaction_path in subtypesof(/datum/gas_reaction/electrolyzer))
		var/datum/gas_reaction/electrolyzer/reaction = new reaction_path()

		built_reaction_list[reaction.id] = reaction

	return built_reaction_list

/datum/gas_reaction/electrolyzer
	abstract_type = /datum/gas_reaction/electrolyzer

/datum/gas_reaction/electrolyzer/New()
	. = ..()
	factor ||= list()
	factor[GAS_REACTION_FACTOR_HOT_LOCATION] ||= "Может происходить только на тайлах с активным электролизёром, либо под ударами мощной электрической дуги."

/**
 * Electrolyzer reaction.
 * Args:
 * * air_mixture: The gas_mixture receiving the electrolysis.
 * * working_power: How much energy to put into the electrolysis, in electrolyzer units. A value of 1 is what a tier 1 electrolyzer would put in.
 * * electrolyzer_args: Additional arguments for alternative methods of electrolysis.
 */
/datum/gas_reaction/electrolyzer/proc/react(datum/gas_mixture/air_mixture, working_power, list/electrolyzer_args = list())
	return

/**
 * Checks whether the requirements are met for a reaction.
 * Args:
 * * air_mixture: The air mixture to check the requirements for.
 * * electrolyzer_args: Additional arguments for alternative methods of electrolysis.
 */
/datum/gas_reaction/electrolyzer/proc/reaction_check(datum/gas_mixture/air_mixture, list/electrolyzer_args = list())
	var/temp = air_mixture.private_temperature
	var/list/cached_moles = air_mixture.moles
	if((requirements["MIN_TEMP"] && temp < requirements["MIN_TEMP"]) || (requirements["MAX_TEMP"] && temp > requirements["MAX_TEMP"]))
		return FALSE
	for(var/id in requirements)
		if(id == "MIN_TEMP" || id == "MAX_TEMP")
			continue
		if(cached_moles[id] < requirements[id])
			return FALSE
	return TRUE

/datum/gas_reaction/electrolyzer/h2o_conversion
	name = "Разложение H2O"
	id = "h2o_conversion"
	desc = "Превращение H2O в H2 и O2."
	requirements = list(
		/datum/gas/water_vapor = MINIMUM_MOLE_COUNT,
	)
	factor = list(
		/datum/gas/water_vapor = "Потребляется 2 моль H2O.",
		/datum/gas/oxygen = "Производится 1 моль O2.",
		/datum/gas/hydrogen = "Производится 2 моль H2.",
	)

/datum/gas_reaction/electrolyzer/h2o_conversion/react(datum/gas_mixture/air_mixture, working_power, list/electrolyzer_args = list())

	var/old_heat_capacity = air_mixture.heat_capacity()

	var/proportion = min(air_mixture.moles[/datum/gas/water_vapor] * INVERSE(2), (2.5 * (working_power ** 2)))
	air_mixture.adjust_gas(/datum/gas/water_vapor, -proportion * 2)
	air_mixture.adjust_gas(/datum/gas/oxygen, proportion)
	air_mixture.adjust_gas(/datum/gas/hydrogen, proportion * 2)
	var/new_heat_capacity = air_mixture.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air_mixture.private_temperature = max(air_mixture.private_temperature * old_heat_capacity / new_heat_capacity, TCMB)

/datum/gas_reaction/electrolyzer/nob_conversion
	name = "Конверсия гипер-ноблия"
	id = "nob_conversion"
	desc = "Превращение гипер-ноблия в анти-ноблий."
	requirements = list(
		/datum/gas/hypernoblium = MINIMUM_MOLE_COUNT,
	)
	factor = list(
		/datum/gas/hypernoblium = "Потребляется 1 моль гипер-ноблия.",
		/datum/gas/antinoblium = "Производится 1 моль анти-ноблия.",
		GAS_REACTION_FACTOR_HOT_LOCATION = "Может происходить только на тайлах, поражённых молниями суперматерии с уровнем мощности выше 5 ГВт.",
	)

/datum/gas_reaction/electrolyzer/nob_conversion/reaction_check(datum/gas_mixture/air_mixture, list/electrolyzer_args = list())
	if(!electrolyzer_args[ELECTROLYSIS_ARGUMENT_SUPERMATTER_POWER] || electrolyzer_args[ELECTROLYSIS_ARGUMENT_SUPERMATTER_POWER] <= POWER_PENALTY_THRESHOLD)
		return FALSE
	return ..()

/datum/gas_reaction/electrolyzer/nob_conversion/react(datum/gas_mixture/air_mixture, working_power, list/electrolyzer_args = list())
	/// The supermatter zap power_level.
	var/supermatter_power = electrolyzer_args[ELECTROLYSIS_ARGUMENT_SUPERMATTER_POWER]
	var/list/cached_moles = air_mixture.moles
	var/old_heat_capacity = air_mixture.heat_capacity()
	air_mixture.assert_gases(/datum/gas/hypernoblium, /datum/gas/antinoblium)
	var/electrolysed = cached_moles[/datum/gas/hypernoblium] * clamp(supermatter_power - POWER_PENALTY_THRESHOLD, 0, CRITICAL_POWER_PENALTY_THRESHOLD - POWER_PENALTY_THRESHOLD) / (CRITICAL_POWER_PENALTY_THRESHOLD - POWER_PENALTY_THRESHOLD)

	air_mixture.adjust_gas(/datum/gas/hypernoblium, -electrolysed)
	air_mixture.adjust_gas(/datum/gas/antinoblium, electrolysed)

	var/list/cached_specific_heat = GAS_META[META_GAS_SPECIFIC_HEAT]
	var/new_heat_capacity = old_heat_capacity + electrolysed * (cached_specific_heat[/datum/gas/antinoblium] - cached_specific_heat[/datum/gas/hypernoblium])
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air_mixture.private_temperature = max(air_mixture.private_temperature * old_heat_capacity / new_heat_capacity, TCMB)

/datum/gas_reaction/electrolyzer/halon_generation
	name = "Генерация галона"
	id = "halon_generation"
	desc = "Производство галона путём электролиза BZ."
	requirements = list(
		/datum/gas/bz = MINIMUM_MOLE_COUNT,
	)
	factor = list(
		/datum/gas/bz = "Потребляются весь BZ.",
		/datum/gas/oxygen = "Производится 0.2 моль кислорода на каждый потреблённый моль BZ.",
		/datum/gas/halon = "Производится 2 моль галона на каждый потреблённый моль BZ.",
		GAS_REACTION_FACTOR_ENERGY = "На каждый потреблённый моль BZ высвобождается 91.2321 кДж тепловой энергии.",
		GAS_REACTION_FACTOR_TEMPERATURE = "Эффективность реакции пропорциональна температуре.",
	)

/datum/gas_reaction/electrolyzer/halon_generation/react(datum/gas_mixture/air_mixture, working_power, list/electrolyzer_args = list())
	var/old_heat_capacity = air_mixture.heat_capacity()
	air_mixture.assert_gases(/datum/gas/bz, /datum/gas/oxygen, /datum/gas/halon)
	var/bz_moles = air_mixture.moles[/datum/gas/bz]
	var/reaction_efficency = min(bz_moles * (1 - NUM_E ** (-0.5 * air_mixture.private_temperature * working_power / FIRE_MINIMUM_TEMPERATURE_TO_EXIST)), bz_moles)

	air_mixture.adjust_gas(/datum/gas/bz, -reaction_efficency)
	air_mixture.adjust_gas(/datum/gas/oxygen, reaction_efficency * 0.2)
	air_mixture.adjust_gas(/datum/gas/halon, reaction_efficency * 2)

	var/energy_used = reaction_efficency * HALON_FORMATION_ENERGY
	var/new_heat_capacity = air_mixture.heat_capacity()
	if(new_heat_capacity > MINIMUM_HEAT_CAPACITY)
		air_mixture.private_temperature = max(((air_mixture.private_temperature * old_heat_capacity + energy_used) / new_heat_capacity), TCMB)
