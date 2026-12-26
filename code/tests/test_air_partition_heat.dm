/// What stands between two rooms reaches MILLA with its own share of heat, and nothing that blocks air passes heat like open air.
/datum/unit_test/room_test/air_partition_heat

/datum/unit_test/room_test/air_partition_heat/Run()
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New(), which would reset the values.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/list/expected = list(
		/obj/machinery/door/airlock = 0.005,
		/obj/machinery/door/airlock/glass = 0.005,
		/obj/machinery/door/window = 0.005,
		/obj/structure/window/basic = 0.005,
		/obj/structure/window/full/basic = 0.005,
		/obj/structure/window/full/paperframe = 0.005,
		/obj/structure/window/reinforced = 0.002,
		/obj/structure/window/full/reinforced = 0.002,
		/obj/structure/window/full/reinforced/tinted = 0.002,
		/obj/structure/window/full/shuttle = 0.002,
		/obj/structure/window/abductor = 0.002,
		/obj/structure/window/full/abductor = 0.002,
		/obj/structure/window/shuttle/survival_pod = 0.002,
		/obj/structure/window/plasmabasic = 0,
		/obj/structure/window/plasmareinforced = 0,
		/obj/structure/window/full/plasmabasic = 0,
		/obj/structure/window/full/plasmareinforced = 0,
		/obj/structure/window/plastitanium = 0,
		/obj/machinery/door/poddoor = 0,
		/obj/machinery/power/compressor = 0,
		/obj/structure/holosign/barrier/atmos = 0,
		/obj/structure/fans/tiny = 0,
		/obj/structure/inflatable = 0.005,
		/obj/structure/inflatable/door = 0.005,
		/obj/structure/foamedmetal = 0.005,
		/obj/structure/falsewall = 0.005,
		/obj/structure/mineral_door/iron = 0.005,
		/obj/structure/spacepoddoor = 0.005,
		/obj/machinery/shield = 0.005,
		/obj/effect/forcefield = 0.005,
		/obj/machinery/fishtank/wall = 0.005,
	)
	var/datum/milla_safe_must_sleep/air_partition_heat_probe/probe = new()
	probe.invoke_async(src, run_loc_floor_bottom_left, expected)
	UNTIL(probe.done || world.time > deadline)
	TEST_ASSERT(probe.done, "the probe never ran")
	if(!isnull(probe.error))
		TEST_FAIL("the probe failed: [probe.error]")

	for(var/partition in expected)
		var/list/shares = probe.shares[partition]
		if(!shares)
			TEST_FAIL("[partition]: seals no side, or was never read")
			continue
		for(var/share in shares)
			if(abs(share - expected[partition]) > 0.00001)
				TEST_FAIL("[partition]: a side it seals passes [share] of the heat gap, expected [expected[partition]]")
	if(abs(probe.open_share - OPEN_HEAT_TRANSFER_COEFFICIENT) > 0.00001)
		TEST_FAIL("an empty tile passes [probe.open_share] of the heat gap, expected [OPEN_HEAT_TRANSFER_COEFFICIENT]")

/// Puts each partition on a tile in turn and reads what MILLA holds, for [/datum/unit_test/room_test/air_partition_heat].
/datum/milla_safe_must_sleep/air_partition_heat_probe
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// The runtime caught in on_run(), or null
	var/error
	/// Partition type -> list of MILLA's heat shares on the sides it seals
	var/list/shares = list()
	/// MILLA's heat share of the empty tile after the last partition is gone
	var/open_share

/datum/milla_safe_must_sleep/air_partition_heat_probe/on_run(datum/unit_test/room_test/test, turf/tile, list/partitions)
	try
		var/list/milla_tile = new/list(MILLA_TILE_SIZE)
		for(var/partition in partitions)
			var/obj/blocker = test.allocate(partition, tile)
			blocker.set_anchored(TRUE)
			blocker.recalculate_atmos_connectivity()
			get_tile_atmos(tile, milla_tile)
			var/airtight = milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]
			var/list/sealed_shares = list()
			if(airtight & MILLA_NORTH)
				sealed_shares += milla_tile[MILLA_INDEX_SUPERCONDUCTIVITY_NORTH]
			if(airtight & MILLA_EAST)
				sealed_shares += milla_tile[MILLA_INDEX_SUPERCONDUCTIVITY_EAST]
			if(airtight & MILLA_SOUTH)
				sealed_shares += milla_tile[MILLA_INDEX_SUPERCONDUCTIVITY_SOUTH]
			if(airtight & MILLA_WEST)
				sealed_shares += milla_tile[MILLA_INDEX_SUPERCONDUCTIVITY_WEST]
			if(length(sealed_shares))
				shares[partition] = sealed_shares
			qdel(blocker)
		tile.recalculate_atmos_connectivity()
		get_tile_atmos(tile, milla_tile)
		open_share = milla_tile[MILLA_INDEX_SUPERCONDUCTIVITY_NORTH]
	catch(var/exception/caught)
		error = "[caught] at [caught.file]:[caught.line]"
	done = TRUE
