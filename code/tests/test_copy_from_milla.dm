/// copy_from_milla() must leave exactly the gases MILLA reports: a gas that is gone from the tile is gone from DM too.
/datum/unit_test/copy_from_milla_replaces_gases

/datum/unit_test/copy_from_milla_replaces_gases/Run()
	var/datum/gas_mixture/air = new()
	air.copy_from_milla(milla_tile(list(/datum/gas/oxygen = 21, /datum/gas/nitrogen = 79, /datum/gas/carbon_dioxide = 2, /datum/gas/plasma = MOLAR_ACCURACY / 2)))
	TEST_ASSERT_EQUAL(air.moles[/datum/gas/carbon_dioxide], 2, "CO2 was not copied")
	TEST_ASSERT(!(/datum/gas/plasma in air.moles), "a gas under MOLAR_ACCURACY was kept")

	air.copy_from_milla(milla_tile(list(/datum/gas/oxygen = 20, /datum/gas/nitrogen = 79)))
	TEST_ASSERT(!(/datum/gas/carbon_dioxide in air.moles), "CO2 stayed after MILLA stopped reporting it")
	TEST_ASSERT_EQUAL(air.moles[/datum/gas/oxygen], 20, "oxygen was not updated")
	TEST_ASSERT_EQUAL(length(air.moles), 2, "copy_from_milla left extra gases: [json_encode(air.moles)]")

/datum/unit_test/copy_from_milla_replaces_gases/proc/milla_tile(list/gases)
	var/list/milla = new /list(MILLA_TILE_SIZE)
	for(var/i in 1 to MILLA_TILE_SIZE)
		milla[i] = 0
	milla[MILLA_INDEX_TEMPERATURE] = T20C
	for(var/gas_path in gases)
		var/datum/gas/gas = gas_path
		milla[initial(gas.milla_index)] = gases[gas_path]
	return milla
