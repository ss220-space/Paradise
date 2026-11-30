/// Checks that `has_scrubbable_gas` agrees with the scrub flags in GLOB.gas_meta for every gas, above and below MINIMUM_MOLE_COUNT.
/datum/unit_test/has_scrubbable_gas

/datum/unit_test/has_scrubbable_gas/Run()
	for(var/gas_id in GLOB.gas_meta)
		var/gas_flag = GLOB.gas_meta[gas_id][META_GAS_SCRUB_FLAG]
		for(var/amount in list(1, MINIMUM_MOLE_COUNT / 2))
			var/datum/gas_mixture/mix = new()
			mix.adjust_gas(gas_id, amount)
			var/expected = (gas_flag && amount > MINIMUM_MOLE_COUNT) ? TRUE : FALSE
			TEST_ASSERT_EQUAL(mix.has_scrubbable_gas(SCRUB_ALL_GASES), expected, "[gas_id] at [amount] mol with every scrub flag")
			if(gas_flag)
				TEST_ASSERT_EQUAL(mix.has_scrubbable_gas(gas_flag), expected, "[gas_id] at [amount] mol with its own scrub flag")
				TEST_ASSERT_EQUAL(mix.has_scrubbable_gas(SCRUB_ALL_GASES & ~gas_flag), FALSE, "[gas_id] at [amount] mol without its scrub flag")

/// Checks that the readonly air matches MILLA after MILLA ticks, that each refresh path updates an existing readonly copy, and that changing a turf's air updates its readonly copy.
/datum/unit_test/room_test/readonly_air_refresh

/datum/unit_test/room_test/readonly_air_refresh/Run()
	var/turf/first = run_loc_floor_bottom_left
	var/turf/second = run_loc_floor_top_right
	// The room was just loaded: let MILLA take its tiles before comparing.
	var/load_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= load_tick + 2)
	var/datum/milla_safe/readonly_air_probe/check = new()
	check.invoke_async(first, second)
	UNTIL(check.done)
	TEST_ASSERT(isnull(check.error), "before the release: [check.error]")

	var/datum/gas_mixture/extra = new()
	extra.set_oxygen(500)
	extra.set_toxins(50)
	extra.set_temperature(T20C + 200)
	first.blind_release_air(extra)
	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2)

	check = new()
	check.invoke_async(first, second)
	UNTIL(check.done)
	TEST_ASSERT(isnull(check.error), "after the release: [check.error]")
	TEST_ASSERT(first.get_readonly_air().toxins() > 0, "the released plasma never reached the readonly air")

	// Each refresh path, starting from a readonly copy that holds wrong values and a stale read tick.
	for(var/path in list(/datum/milla_safe/readonly_air_probe/stale, /datum/milla_safe/readonly_air_probe/stale/via_get_turf_air))
		check = new path()
		check.invoke_async(first)
		UNTIL(check.done)
		TEST_ASSERT(isnull(check.error), "[path]: [check.error]")
	check = new /datum/milla_safe/readonly_air_probe/set_dirty()
	check.invoke_async(first)
	UNTIL(check.done)
	TEST_ASSERT(isnull(check.error), "set_dirty: [check.error]")
	var/datum/milla_safe_must_sleep/readonly_air_probe/sleeper = new()
	sleeper.invoke_async(first)
	UNTIL(sleeper.done)
	TEST_ASSERT(isnull(sleeper.error), "milla_safe_must_sleep get_turf_air: [sleeper.error]")

/// Returns how the tile's readonly air differs from MILLA, or null. Call only from a safe context.
/proc/readonly_air_mismatch(turf/tile)
	var/datum/gas_mixture/readonly = tile.get_readonly_air()
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	var/datum/gas_mixture/expected = new()
	expected.copy_from_milla(milla_tile)
	var/list/got_gases = readonly.get_interesting()
	var/list/expected_gases = expected.get_interesting()
	if(json_encode(got_gases) == json_encode(expected_gases) && readonly.temperature() == expected.temperature())
		return null
	return "[tile.x],[tile.y]: readonly [json_encode(got_gases)] at [readonly.temperature()] K, MILLA [json_encode(expected_gases)] at [expected.temperature()] K"

/// Gives the tile a readonly copy with wrong values and marks its air as not read this MILLA tick.
/proc/make_readonly_air_stale(turf/tile)
	tile.get_readonly_air()
	var/datum/gas_mixture/bound_to_turf/air = tile.private_unsafe_get_air()
	air.readonly.private_oxygen = 12345
	air.readonly.private_temperature = 1
	air.lastread = 0

/// Compares tiles with MILLA while MILLA is paused, for [/datum/unit_test/room_test/readonly_air_refresh].
/datum/milla_safe/readonly_air_probe
	var/done = FALSE
	var/error

/datum/milla_safe/readonly_air_probe/on_run(...)
	for(var/turf/tile as anything in args)
		error = readonly_air_mismatch(tile)
		if(error)
			break
	done = TRUE

/// Refresh through `get_readonly_air`.
/datum/milla_safe/readonly_air_probe/stale/on_run(turf/tile)
	make_readonly_air_stale(tile)
	refresh(tile)
	error = readonly_air_mismatch(tile)
	done = TRUE

/datum/milla_safe/readonly_air_probe/stale/proc/refresh(turf/tile)
	tile.get_readonly_air()

/// Refresh through `/datum/milla_safe/proc/get_turf_air`.
/datum/milla_safe/readonly_air_probe/stale/via_get_turf_air/refresh(turf/tile)
	get_turf_air(tile)

/// Refresh through `/datum/milla_safe_must_sleep/proc/get_turf_air`.
/datum/milla_safe_must_sleep/readonly_air_probe
	var/done = FALSE
	var/error

/datum/milla_safe_must_sleep/readonly_air_probe/on_run(turf/tile)
	make_readonly_air_stale(tile)
	get_turf_air(tile)
	error = readonly_air_mismatch(tile)
	done = TRUE

/// Changing a turf's air through a setter updates its readonly copy at once.
/datum/milla_safe/readonly_air_probe/set_dirty/on_run(turf/tile)
	var/datum/gas_mixture/bound_to_turf/air = get_turf_air(tile)
	tile.get_readonly_air()
	air.readonly.private_oxygen = 12345
	air.readonly.private_temperature = 1
	air.set_nitrogen(air.nitrogen() + 1)
	var/datum/gas_mixture/readonly = air.readonly
	if(json_encode(readonly.get_interesting()) != json_encode(air.get_interesting()) || readonly.temperature() != air.temperature())
		error = "[tile.x],[tile.y]: readonly [json_encode(readonly.get_interesting())] at [readonly.temperature()] K, air [json_encode(air.get_interesting())] at [air.temperature()] K"
	air.set_nitrogen(air.nitrogen() - 1)
	done = TRUE
