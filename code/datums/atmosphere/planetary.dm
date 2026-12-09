// Atmos types used for planetary airs
/datum/atmosphere/lavaland
	id = LAVALAND_DEFAULT_ATMOS

	base_gases = list(
		/datum/gas/oxygen = 9,
		/datum/gas/nitrogen = 18,
	)
	normal_gases = list(
		/datum/gas/oxygen = 10,
		/datum/gas/nitrogen = 10,
		/datum/gas/carbon_dioxide = 10,
	)
	restricted_gases = list(
		/datum/gas/plasma = 0.1,
		/datum/gas/bz = 1.2,
		/datum/gas/miasma = 1.2,
		/datum/gas/water_vapor = 0.1,
	)
	restricted_chance = 30


	minimum_temp = LAVALAND_TEMPERATURE
	maximum_temp = LAVALAND_MAX_TEMPERATURE

	minimum_pressure = HAZARD_LOW_PRESSURE + 10
	maximum_pressure = LAVALAND_EQUIPMENT_EFFECT_PRESSURE - 1

/datum/atmosphere/cold
	id = ICEMOON_DEFAULT_ATMOS

	base_gases = list(
		/datum/gas/oxygen = 5,
		/datum/gas/nitrogen = 10,
	)
	normal_gases = list(
		/datum/gas/oxygen = 10,
		/datum/gas/nitrogen = 10,
		/datum/gas/carbon_dioxide = 10,
	)
	restricted_gases = list(
		/datum/gas/plasma = 0.1,
		/datum/gas/water_vapor = 0.1,
		/datum/gas/miasma = 1.2,
	)
	restricted_chance = 20

	minimum_temp = ICEBOX_MIN_TEMPERATURE
	maximum_temp = ICEBOX_MIN_TEMPERATURE

	minimum_pressure = HAZARD_LOW_PRESSURE + 10
	maximum_pressure = LAVALAND_EQUIPMENT_EFFECT_PRESSURE - 1

/datum/atmosphere/temperate
	id = TEMPERATE_DEFAULT_ATMOS

	base_gases = list(
		/datum/gas/oxygen = MOLES_O2STANDARD,
		/datum/gas/nitrogen = MOLES_N2STANDARD,
	)
	normal_gases = list()
	restricted_gases = list()
	restricted_chance = 0

	minimum_temp = T20C
	maximum_temp = T20C

	minimum_pressure = ONE_ATMOSPHERE
	maximum_pressure = ONE_ATMOSPHERE

/datum/atmosphere/planetoid
	id = PLANETOID_DEFAULT_ATMOS

	base_gases = list(
		/datum/gas/oxygen = MOLES_O2STANDARD,
		/datum/gas/nitrogen = MOLES_N2STANDARD,
	)
	normal_gases = list(
		/datum/gas/carbon_dioxide = 5,
	)
	restricted_gases = list()
	restricted_chance = 0

	minimum_temp = T20C
	maximum_temp = T20C

	minimum_pressure = ONE_ATMOSPHERE
	maximum_pressure = ONE_ATMOSPHERE
