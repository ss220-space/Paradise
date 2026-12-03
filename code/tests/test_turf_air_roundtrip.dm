/// Every gas written to tile air from DM must reach MILLA and come back to DM.
/// Guards the hand-written gas lists in `private_unsafe_write()` and `copy_from_milla()`.
/datum/unit_test/room_test/turf_air_roundtrip

/datum/unit_test/room_test/turf_air_roundtrip/Run()
	var/turf/with_halon = run_loc_floor_bottom_left
	// Halon makes resin with some gases; the second tile checks everything else without it.
	var/turf/without_halon = run_loc_floor_top_right
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New(), which would overwrite our write.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/datum/milla_safe/turf_air_roundtrip_write/writer = new()
	writer.invoke_async(with_halon, without_halon)
	UNTIL(writer.done || world.time > deadline)
	TEST_ASSERT(writer.done, "the gas write did not run")

	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)
	var/datum/milla_safe/turf_air_roundtrip_read/reader = new()
	reader.invoke_async(with_halon, without_halon)
	UNTIL(reader.done || world.time > deadline)
	TEST_ASSERT(reader.done, "the gas read did not run")

	for(var/gas_path in subtypesof(/datum/gas))
		check_gas(reader.read_first, gas_path, "every gas")
		if(gas_path != /datum/gas/halon)
			check_gas(reader.read_second, gas_path, "no halon")

/datum/unit_test/room_test/turf_air_roundtrip/proc/check_gas(list/read, gas_path, tile_label)
	var/list/values = read[gas_path]
	if(!(values["milla"] > 0))
		TEST_FAIL("[gas_path] ([tile_label] tile) did not reach MILLA: [values["milla"]] mol")
	if(!(values["dm"] > 0))
		TEST_FAIL("[gas_path] ([tile_label] tile) did not come back to DM: [values["dm"]] mol")
	if(!(values["copied"] > 0))
		TEST_FAIL("[gas_path] ([tile_label] tile) was dropped by copy_from_milla(): [values["copied"]] mol")

/datum/milla_safe/turf_air_roundtrip_write
	var/done = FALSE

/datum/milla_safe/turf_air_roundtrip_write/on_run(turf/with_halon, turf/without_halon)
	var/datum/gas_mixture/first_air = get_turf_air(with_halon)
	var/datum/gas_mixture/second_air = get_turf_air(without_halon)
	for(var/gas_path in subtypesof(/datum/gas))
		// Enough hyper-noblium to stay above the reaction oppression threshold after diffusion, so no gas reacts away.
		var/amount = gas_path == /datum/gas/hypernoblium ? 100 : 10
		first_air.set_gas(gas_path, amount)
		if(gas_path != /datum/gas/halon)
			second_air.set_gas(gas_path, amount)
	done = TRUE

/datum/milla_safe/turf_air_roundtrip_read
	var/done = FALSE
	var/list/read_first
	var/list/read_second

/datum/milla_safe/turf_air_roundtrip_read/on_run(turf/with_halon, turf/without_halon)
	read_first = read_turf(with_halon)
	read_second = read_turf(without_halon)
	done = TRUE

/datum/milla_safe/turf_air_roundtrip_read/proc/read_turf(turf/tile)
	var/list/raw = new /list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, raw)
	var/datum/gas_mixture/air = get_turf_air(tile)
	// The turf's mixture keeps the values written earlier, so a gas copy_from_milla() skips would still read back; an empty mixture shows it.
	var/datum/gas_mixture/copied = new()
	copied.copy_from_milla(raw)
	var/list/result = list()
	for(var/gas_path in subtypesof(/datum/gas))
		var/datum/gas/gas = gas_path
		var/index = initial(gas.milla_index)
		result[gas_path] = list("milla" = index ? raw[index] : null, "dm" = air.moles[gas_path], "copied" = copied.moles[gas_path])
	return result
