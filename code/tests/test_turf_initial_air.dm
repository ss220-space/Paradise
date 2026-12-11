#define TURF_INITIAL_AIR_TEST_GAS (GAS_O2 + "=22;" + GAS_N2 + "=82;TEMP=150")
/// Offset of the air temperature from the end of milla_data, before the four superconductivity values
#define TURF_INITIAL_AIR_TEMPERATURE_FROM_END 4

/// Inherits its temperature, while its gas string sets another one
/turf/simulated/floor/plasteel/unit_test_initial_air
	initial_gas_mix = TURF_INITIAL_AIR_TEST_GAS

/// A parent whose temperature differs from the default
/turf/simulated/floor/plasteel/unit_test_initial_air_warm
	temperature = 400

/// Same gas string and temperature as `/turf/simulated/floor/plasteel/unit_test_initial_air`, but its parent's temperature differs, so its own temperature overrides the gas string's
/turf/simulated/floor/plasteel/unit_test_initial_air_warm/cooled
	initial_gas_mix = TURF_INITIAL_AIR_TEST_GAS
	temperature = T20C

/// The air row `/turf/proc/Initialize_Atmos` hands to MILLA matches one built from scratch without `SSair.initial_air_rows`, for each kind of temperature override.
/datum/unit_test/turf_initial_air
	/// Reserved block that holds the test turfs
	var/datum/turf_reservation/reservation

/datum/unit_test/turf_initial_air/Destroy()
	QDEL_NULL(reservation)
	SSair.initial_air_rows -= TURF_INITIAL_AIR_TEST_GAS
	SSair.strings_to_mix -= "[TURF_INITIAL_AIR_TEST_GAS]-[/datum/gas_mixture]"
	return ..()

/datum/unit_test/turf_initial_air/Run()
	// Name, turf type, var-edited temperature or null, whether to change the turf's milla_data after the check, var-edited gas string or null
	var/list/cases = list(
		list("space", /turf/space, null, FALSE, null),
		list("station floor", /turf/simulated/floor/plasteel, null, FALSE, null),
		list("lavaland", /turf/simulated/floor/plating/asteroid/basalt/lava_land_surface, null, FALSE, null),
		list("type with its own temperature", /turf/simulated/floor/plating/asteroid/snow/temperature, null, FALSE, null),
		list("inherited temperature, gas string temperature", /turf/simulated/floor/plasteel/unit_test_initial_air, null, TRUE, null),
		list("same gas string and temperature, parent temperature differs", /turf/simulated/floor/plasteel/unit_test_initial_air_warm/cooled, null, FALSE, null),
		list("var-edited temperature", /turf/simulated/floor/plasteel, 400, FALSE, null),
		list("var-edited gas string on the station floor type", /turf/simulated/floor/plasteel, null, FALSE, TURF_INITIAL_AIR_TEST_GAS),
		list("inherited temperature after another turf's milla_data changed", /turf/simulated/floor/plasteel/unit_test_initial_air, null, FALSE, null),
	)
	reservation = SSmapping.request_turf_block_reservation(length(cases), 1)
	TEST_ASSERT(reservation, "no turf reservation for the test turfs")
	var/turf/bottom_left = reservation.bottom_left_turfs[1]
	var/list/tiles = list()
	var/list/tiles_by_name = list()
	for(var/i in 1 to length(cases))
		var/list/test_case = cases[i]
		var/turf/tile = locate(bottom_left.x + i - 1, bottom_left.y, bottom_left.z)
		tile = tile.ChangeTurf(test_case[2])
		if(!isnull(test_case[3]))
			tile.temperature = test_case[3]
		if(!isnull(test_case[5]))
			tile.initial_gas_mix = test_case[5]
		tiles += tile
		tiles_by_name[test_case[1]] = tile

	for(var/i in 1 to length(cases))
		var/list/test_case = cases[i]
		var/turf/tile = tiles[i]
		var/list/expected = old_milla_data(tile)
		tile.Initialize_Atmos(SSair.milla_tick)
		var/list/actual = tile.milla_data
		if(!islist(actual) || actual ~! expected)
			TEST_FAIL("[test_case[1]] ([tile.type]): milla_data [json_encode(actual)], the old path gives [json_encode(expected)]")
		if(test_case[4] && islist(actual))
			actual[length(actual) - TURF_INITIAL_AIR_TEMPERATURE_FROM_END] = -1
		tile.milla_data = null

	// The two cases share a gas string and a temperature, so only the override rule tells their rows apart.
	var/list/inherited = old_milla_data(tiles_by_name["inherited temperature, gas string temperature"])
	var/list/overridden = old_milla_data(tiles_by_name["same gas string and temperature, parent temperature differs"])
	TEST_ASSERT_EQUAL(inherited[length(inherited) - TURF_INITIAL_AIR_TEMPERATURE_FROM_END], 150, "temperature of the inherited-temperature case")
	TEST_ASSERT_EQUAL(overridden[length(overridden) - TURF_INITIAL_AIR_TEMPERATURE_FROM_END], T20C, "temperature of the parent-temperature case")

/// Builds a turf's milla_data from scratch, parsing its gas string without `SSair.initial_air_rows`
/datum/unit_test/turf_initial_air/proc/old_milla_data(turf/tile)
	var/list/connectivity = tile.private_unsafe_recalculate_atmos_connectivity()
	var/datum/gas_mixture/mix = SSair.parse_gas_string(tile.initial_gas_mix)
	mix.assert_gases(arglist(subtypesof(/datum/gas)))
	var/air_temperature = mix.temperature()
	var/turf/parent = tile.parent_type
	if(tile.temperature != initial(tile.temperature) || tile.temperature != initial(parent.temperature))
		air_temperature = tile.temperature
	var/list/cached_moles = mix.moles
	var/list/air = list(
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
		air_temperature
	)
	return connectivity[1] + list(tile.atmos_mode, SSmapping.environments[tile.atmos_environment]) + air + connectivity[2]

#undef TURF_INITIAL_AIR_TEST_GAS
#undef TURF_INITIAL_AIR_TEMPERATURE_FROM_END
