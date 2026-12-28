/// Grid step, in tiles, between the map turfs `/datum/unit_test/atmos_setup_gate_loaded_tiles` looks at on each z-level
#define ATMOS_SETUP_GATE_SAMPLE_STEP 7
/// Turfs of each kind sampled per z-level
#define ATMOS_SETUP_GATE_SAMPLES_PER_KIND 10
/// Failures listed in one test message before the rest are only counted
#define ATMOS_SETUP_GATE_MAX_REPORTED 20
/// Moles a MILLA gas amount may differ from the expected one
#define ATMOS_SETUP_GATE_MOLES_TOLERANCE 0.01
/// Kelvin a MILLA temperature may differ from the expected one
#define ATMOS_SETUP_GATE_TEMPERATURE_TOLERANCE 0.5
/// How far a MILLA heat transfer coefficient may differ from the turf's, which MILLA stores as a 32-bit float
#define ATMOS_SETUP_GATE_COEFFICIENT_TOLERANCE 0.0001
/// A turf exposed to the lavaland environment
#define ATMOS_SETUP_GATE_EXPOSED_TURF /turf/simulated/floor/plating/asteroid/basalt/lava_land_surface

/// Turfs loaded with the map hold the MILLA tile that `SSair.setup_turfs()` builds for them, even though they skip their own MILLA setup before it runs; turfs changed after init still reach MILLA.
/datum/unit_test/atmos_setup_gate_loaded_tiles
	// Runs before other unit tests change map turfs. Run() waits for a MILLA tick on every level, so only what the ticks leave alone is compared.
	priority = TEST_PRE
	/// Reserved block that holds the turfs changed after init
	var/datum/turf_reservation/reservation

/datum/unit_test/atmos_setup_gate_loaded_tiles/Destroy()
	QDEL_NULL(reservation)
	return ..()

/datum/unit_test/atmos_setup_gate_loaded_tiles/Run()
	var/list/samples = list()
	for(var/z in 1 to world.maxz)
		if(is_reserved_level(z))
			continue
		var/list/per_kind = list()
		var/sampled_here = 0
		for(var/x in 1 to world.maxx step ATMOS_SETUP_GATE_SAMPLE_STEP)
			for(var/y in 1 to world.maxy step ATMOS_SETUP_GATE_SAMPLE_STEP)
				var/turf/tile = locate(x, y, z)
				var/kind = sample_kind(tile)
				if(per_kind[kind] >= ATMOS_SETUP_GATE_SAMPLES_PER_KIND)
					continue
				per_kind[kind]++
				sampled_here++
				samples += tile
		if(!sampled_here)
			TEST_FAIL("z-level [z] gave no turfs to sample")

	// A level with ruins stays frozen until its late setup has run. Until the tick after that, its exposed turfs hold their own initial temperature instead of the environment's.
	var/deadline = world.time + 30 SECONDS
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the late setup of the levels did not run")
	var/setup_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick > setup_tick || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick > setup_tick, "MILLA did not tick after the late setup of the levels")

	var/datum/milla_safe/atmos_setup_gate_reader/reader = new()
	reader.invoke_async(samples)
	deadline = world.time + 30 SECONDS
	UNTIL(reader.done || world.time > deadline)
	TEST_ASSERT(reader.done, "the MILLA read of the map turfs did not run")

	var/list/messages = list()
	for(var/turf/tile as anything in samples)
		check_layout(tile, reader.tiles[tile], reader.connectivity[tile], messages)
		if(tile.blocks_air)
			check_sealed_air(tile, reader.tiles[tile], messages)
	report(messages, "map turf")

	check_changed_after_init()

/// Which kind of turf a sample is, so the grid samples on each z-level spread over the kinds it meets
/datum/unit_test/atmos_setup_gate_loaded_tiles/proc/sample_kind(turf/tile)
	if(tile.blocks_air)
		return "blocks air"
	switch(tile.atmos_mode)
		if(ATMOS_MODE_SPACE)
			return "space"
		if(ATMOS_MODE_EXPOSED_TO_ENVIRONMENT)
			return "environment"
	return "sealed"

/// Compares the MILLA mode, environment, airtight and open-up/down directions and, on tiles without a door, heat transfer coefficients of a tile with what the turf gives MILLA
/datum/unit_test/atmos_setup_gate_loaded_tiles/proc/check_layout(turf/tile, list/raw, list/connectivity, list/messages)
	var/where = "[tile.type] at [tile.x],[tile.y],[tile.z]"
	if(raw[MILLA_INDEX_ATMOS_MODE] != tile.atmos_mode)
		messages += "[where]: MILLA mode [raw[MILLA_INDEX_ATMOS_MODE]], the turf has [tile.atmos_mode]"
	var/expected_environment = 0
	if(tile.atmos_mode == ATMOS_MODE_EXPOSED_TO_ENVIRONMENT)
		expected_environment = SSmapping.environments[tile.atmos_environment]
	if(raw[MILLA_INDEX_ENVIRONMENT_ID] != expected_environment)
		messages += "[where]: MILLA environment [raw[MILLA_INDEX_ENVIRONMENT_ID]], the turf has [expected_environment]"
	var/list/airtight = connectivity[1]
	var/list/direction_bits = list(MILLA_NORTH, MILLA_EAST, MILLA_SOUTH, MILLA_WEST)
	var/expected_airtight = 0
	for(var/i in 1 to length(direction_bits))
		if(airtight[i])
			expected_airtight |= direction_bits[i]
	var/list/vertical = connectivity[3]
	if(vertical[1])
		expected_airtight |= MILLA_OPEN_UP
	if(vertical[2])
		expected_airtight |= MILLA_OPEN_DOWN
	if(raw[MILLA_INDEX_AIRTIGHT_DIRECTIONS] != expected_airtight)
		messages += "[where]: MILLA airtight directions [raw[MILLA_INDEX_AIRTIGHT_DIRECTIONS]], the turf has [expected_airtight]"
	// An opening door recalculates while still dense (door.dm open()), so MILLA keeps its closed coefficients.
	if(locate(/obj/machinery/door) in tile)
		return
	var/list/coefficients = connectivity[2]
	var/list/coefficient_indices = list(
		"north" = MILLA_INDEX_SUPERCONDUCTIVITY_NORTH,
		"east" = MILLA_INDEX_SUPERCONDUCTIVITY_EAST,
		"south" = MILLA_INDEX_SUPERCONDUCTIVITY_SOUTH,
		"west" = MILLA_INDEX_SUPERCONDUCTIVITY_WEST,
	)
	for(var/i in 1 to length(coefficient_indices))
		var/direction = coefficient_indices[i]
		var/stored = raw[coefficient_indices[direction]]
		if(abs(stored - coefficients[i]) > ATMOS_SETUP_GATE_COEFFICIENT_TOLERANCE)
			messages += "[where]: MILLA heat transfer [stored] towards the [direction], the turf has [coefficients[i]]"

/// Compares the gases and temperature of a tile that blocks air, which no neighbour can change, with the turf's environment or else its initial air
/datum/unit_test/atmos_setup_gate_loaded_tiles/proc/check_sealed_air(turf/tile, list/raw, list/messages)
	var/where = "[tile.type] at [tile.x],[tile.y],[tile.z]"
	var/exposed = tile.atmos_mode == ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	// MILLA copies the environment over an exposed tile's initial air, at load and every tick.
	var/datum/gas_mixture/expected = SSair.parse_gas_string(exposed ? tile.atmos_environment : tile.initial_gas_mix)
	for(var/datum/gas/gas_path as anything in subtypesof(/datum/gas))
		// MILLA condenses water vapour out of cold tiles.
		if(gas_path == /datum/gas/water_vapor)
			continue
		var/index = initial(gas_path.milla_index)
		if(!index)
			continue
		var/expected_moles = expected.moles[gas_path] || 0
		if(abs(raw[index] - expected_moles) > ATMOS_SETUP_GATE_MOLES_TOLERANCE)
			messages += "[where]: MILLA has [raw[index]] mol of [gas_path], expected [expected_moles]"
	if(!expected.total_moles())
		return
	var/expected_temperature = expected.temperature()
	if(!exposed)
		var/turf/parent = tile.parent_type
		if(tile.temperature != initial(tile.temperature) || tile.temperature != initial(parent.temperature))
			expected_temperature = tile.temperature
		// MILLA cools sealed tiles above room temperature every tick.
		if(expected_temperature > T20C)
			return
	if(abs(raw[MILLA_INDEX_TEMPERATURE] - expected_temperature) > ATMOS_SETUP_GATE_TEMPERATURE_TOLERANCE)
		messages += "[where]: MILLA temperature [raw[MILLA_INDEX_TEMPERATURE]] K, expected [expected_temperature] K"

/// Changes reserved turfs after init and checks that the new mode, environment and airtight directions reach MILLA
/datum/unit_test/atmos_setup_gate_loaded_tiles/proc/check_changed_after_init()
	reservation = SSmapping.request_turf_block_reservation(2, 1)
	TEST_ASSERT(reservation, "no turf reservation for the changed turfs")
	var/turf/bottom_left = reservation.bottom_left_turfs[1]
	var/turf/exposed = locate(bottom_left.x, bottom_left.y, bottom_left.z)
	exposed = exposed.ChangeTurf(ATMOS_SETUP_GATE_EXPOSED_TURF)
	var/turf/wall = locate(bottom_left.x + 1, bottom_left.y, bottom_left.z)
	wall = wall.ChangeTurf(/turf/simulated/wall)

	var/datum/milla_safe/atmos_setup_gate_reader/reader = new()
	reader.invoke_async(list(exposed, wall))
	var/deadline = world.time + 30 SECONDS
	UNTIL(reader.done || world.time > deadline)
	TEST_ASSERT(reader.done, "the MILLA read of the changed turfs did not run")

	var/list/messages = list()
	check_layout(exposed, reader.tiles[exposed], reader.connectivity[exposed], messages)
	check_layout(wall, reader.tiles[wall], reader.connectivity[wall], messages)
	report(messages, "turf changed after init")

/// Fails the test with the first mismatches and a count of the rest
/datum/unit_test/atmos_setup_gate_loaded_tiles/proc/report(list/messages, label)
	if(!length(messages))
		return
	var/total = length(messages)
	if(total > ATMOS_SETUP_GATE_MAX_REPORTED)
		messages.Cut(ATMOS_SETUP_GATE_MAX_REPORTED + 1)
		messages += "...and [total - ATMOS_SETUP_GATE_MAX_REPORTED] more"
	TEST_FAIL("[total] [label] mismatches:\n[jointext(messages, "\n")]")

/// Reads MILLA tiles and the turfs' connectivity at one instant, between MILLA ticks
/datum/milla_safe/atmos_setup_gate_reader
	/// Set once on_run() has read every turf
	var/done = FALSE
	/// Turf -> its raw MILLA tile
	var/list/tiles = list()
	/// Turf -> `private_unsafe_recalculate_atmos_connectivity()` result
	var/list/connectivity = list()

/datum/milla_safe/atmos_setup_gate_reader/on_run(list/turfs)
	for(var/turf/tile as anything in turfs)
		var/list/raw = new /list(MILLA_TILE_SIZE)
		get_tile_atmos(tile, raw)
		tiles[tile] = raw
		connectivity[tile] = tile.private_unsafe_recalculate_atmos_connectivity()
	done = TRUE

/// A turf change with the gate closed leaves MILLA's tile alone, and a turf exposed to an environment that was bound to its air before `SSair.setup_turfs()` loaded it, and one changed after init, both read the environment's air once MILLA ticks.
/datum/unit_test/atmos_setup_gate_bound_env_air
	/// Reserved block that holds the test turfs
	var/datum/turf_reservation/reservation
	/// The callback that changes a reserved turf, cancelled when the test stops waiting for it
	var/datum/milla_safe/atmos_setup_gate_bind_before_setup/binder
	/// `SSair.turfs_loaded` before the binder could close it, restored in Destroy(); null until Run() reads it
	var/gate_was_open

/datum/unit_test/atmos_setup_gate_bound_env_air/Destroy()
	// The binder closes the gate for its callback; restore it even if the callback runtimed.
	if(!isnull(gate_was_open))
		SSair.turfs_loaded = gate_was_open
	// A late callback must not change a turf the released reservation may have handed out again.
	if(binder)
		binder.cancelled = TRUE
		binder = null
	QDEL_NULL(reservation)
	return ..()

/datum/unit_test/atmos_setup_gate_bound_env_air/Run()
	reservation = SSmapping.request_turf_block_reservation(2, 1)
	TEST_ASSERT(reservation, "no turf reservation for the test turfs")
	var/turf/bottom_left = reservation.bottom_left_turfs[1]
	var/turf/bound_before_setup = locate(bottom_left.x, bottom_left.y, bottom_left.z)
	var/turf/changed_after_init = locate(bottom_left.x + 1, bottom_left.y, bottom_left.z)

	gate_was_open = SSair.turfs_loaded
	TEST_ASSERT(gate_was_open, "SSair.turfs_loaded is FALSE before the test closes it")
	binder = new()
	binder.invoke_async(bound_before_setup)
	var/deadline = world.time + 30 SECONDS
	UNTIL(binder.done || world.time > deadline)
	TEST_ASSERT(binder.done, "the bind before setup did not run")
	bound_before_setup = binder.changed
	check_gate_held(binder.before, binder.after_closed_change)

	changed_after_init = changed_after_init.ChangeTurf(ATMOS_SETUP_GATE_EXPOSED_TURF)

	// The first fire writes queued turf air to MILLA; the tick after it resets exposed tiles to their environment.
	// milla_tick counts ticks started, so the second tick has published its air once MILLA is idle again or a third
	// tick has started: SSair spawns a tick only while MILLA is idle. Back-to-back ticks leave MILLA idle only between
	// two SSair fires, which this once-a-tick poll can miss.
	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 3 || (SSair.milla_tick >= start_tick + 2 && SSair.milla_idle) || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick >= start_tick + 3 || (SSair.milla_tick >= start_tick + 2 && SSair.milla_idle), "MILLA did not finish two ticks")

	var/datum/gas_mixture/environment = SSair.parse_gas_string(LAVALAND_DEFAULT_ATMOS)
	check_air(bound_before_setup, environment, "bound before setup")
	check_air(changed_after_init, environment, "changed after init")

/// Fails unless MILLA kept the wall's tile through a turf change made while the gate was closed
/datum/unit_test/atmos_setup_gate_bound_env_air/proc/check_gate_held(list/before, list/after_closed_change)
	// Without a difference from the exposed turf's values the comparison below would prove nothing.
	TEST_ASSERT_NOTEQUAL(before[MILLA_INDEX_ATMOS_MODE], ATMOS_MODE_EXPOSED_TO_ENVIRONMENT, "the wall's MILLA mode")
	TEST_ASSERT(before[MILLA_INDEX_AIRTIGHT_DIRECTIONS], "the wall has no airtight directions in MILLA")
	var/list/fields = list(
		"mode" = MILLA_INDEX_ATMOS_MODE,
		"airtight directions" = MILLA_INDEX_AIRTIGHT_DIRECTIONS,
	)
	for(var/field in fields)
		var/index = fields[field]
		if(after_closed_change[index] != before[index])
			TEST_FAIL("a turf change with the gate closed wrote MILLA [field] [after_closed_change[index]] over the wall's [before[index]]")

/// Fails unless the turf's air holds the environment's gases and temperature; `label` names the turf in the failure
/datum/unit_test/atmos_setup_gate_bound_env_air/proc/check_air(turf/tile, datum/gas_mixture/environment, label)
	var/datum/gas_mixture/air = tile.get_air()
	var/list/messages = list()
	for(var/gas_path in subtypesof(/datum/gas))
		var/expected_moles = environment.moles[gas_path] || 0
		var/actual_moles = air.moles[gas_path] || 0
		if(abs(actual_moles - expected_moles) > ATMOS_SETUP_GATE_MOLES_TOLERANCE)
			messages += "[gas_path]: [actual_moles] mol, the environment has [expected_moles]"
	if(abs(air.temperature() - environment.temperature()) > ATMOS_SETUP_GATE_TEMPERATURE_TOLERANCE)
		messages += "temperature [air.temperature()] K, the environment has [environment.temperature()] K"
	if(length(messages))
		TEST_FAIL("[label] ([tile.type]): get_air() does not read the environment:\n[jointext(messages, "\n")]")

/// Turns a turf into a wall, then into a turf exposed to an environment, and binds its air the way map loading does before SSair loads the turfs, then loads it
/datum/milla_safe/atmos_setup_gate_bind_before_setup
	/// Set once on_run() has finished
	var/done = FALSE
	/// Set when the test is deleted, so a late run leaves the turf alone
	var/cancelled = FALSE
	/// The turf after the change
	var/turf/changed
	/// Raw MILLA tile of the wall, written with the gate open
	var/list/before
	/// Raw MILLA tile right after the change to the exposed turf, with the gate closed
	var/list/after_closed_change

/datum/milla_safe/atmos_setup_gate_bind_before_setup/on_run(turf/tile)
	if(cancelled)
		return
	// Inside this callback MILLA calls run at once, so the wall's tile is written before the next line.
	var/turf/wall = tile.ChangeTurf(/turf/simulated/wall)
	before = new /list(MILLA_TILE_SIZE)
	get_tile_atmos(wall, before)
	var/was_loaded = SSair.turfs_loaded
	// Nothing else runs while this callback holds MILLA, so no other turf change misses its setup.
	SSair.turfs_loaded = FALSE
	changed = wall.ChangeTurf(ATMOS_SETUP_GATE_EXPOSED_TURF)
	changed.get_air()
	after_closed_change = new /list(MILLA_TILE_SIZE)
	get_tile_atmos(changed, after_closed_change)
	SSair.setup_turfs(changed, changed)
	SSair.turfs_loaded = was_loaded
	done = TRUE

#undef ATMOS_SETUP_GATE_SAMPLE_STEP
#undef ATMOS_SETUP_GATE_SAMPLES_PER_KIND
#undef ATMOS_SETUP_GATE_MAX_REPORTED
#undef ATMOS_SETUP_GATE_MOLES_TOLERANCE
#undef ATMOS_SETUP_GATE_TEMPERATURE_TOLERANCE
#undef ATMOS_SETUP_GATE_COEFFICIENT_TOLERANCE
#undef ATMOS_SETUP_GATE_EXPOSED_TURF
