// Labels of the readings: the probe records under them and Run() expects them, so a typo fails to compile.
#define FIRELOCK_SEAL_MID(door) "[door] solid, still closing"
#define FIRELOCK_SEAL_DONE(door) "[door] closed"
#define FIRELOCK_SEAL_FULL "firelock"
#define FIRELOCK_SEAL_BORDER "border firelock"
#define FIRELOCK_SEAL_BLAST "blast door"

/// A closing firelock holds air from the moment close() makes it solid, half a second before close() ends.
/// Other doors still hold air only once they have closed.
/datum/unit_test/room_test/air_firelock_seal

/datum/unit_test/room_test/air_firelock_seal/Run()
	var/turf/bottom_left = run_loc_floor_bottom_left
	TEST_ASSERT(run_loc_floor_top_right.x >= bottom_left.x + 2 && run_loc_floor_top_right.y >= bottom_left.y + 1, "the test room is too small")

	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New(), which would reset the seals.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/datum/milla_safe_must_sleep/air_firelock_seal_probe/probe = new()
	probe.invoke_async(src, bottom_left)
	UNTIL(probe.done || world.time > deadline)
	TEST_ASSERT(probe.done, "the probe never ran")
	if(!isnull(probe.error))
		TEST_FAIL("the probe failed: [probe.error]")

	var/all_sides = MILLA_NORTH | MILLA_EAST | MILLA_SOUTH | MILLA_WEST
	var/list/expected = list(
		FIRELOCK_SEAL_MID(FIRELOCK_SEAL_FULL) = all_sides,
		FIRELOCK_SEAL_DONE(FIRELOCK_SEAL_FULL) = all_sides,
		FIRELOCK_SEAL_MID(FIRELOCK_SEAL_BORDER) = MILLA_NORTH,
		FIRELOCK_SEAL_DONE(FIRELOCK_SEAL_BORDER) = MILLA_NORTH,
		FIRELOCK_SEAL_MID(FIRELOCK_SEAL_BLAST) = 0,
		FIRELOCK_SEAL_DONE(FIRELOCK_SEAL_BLAST) = all_sides,
	)
	for(var/label in expected)
		if(!(label in probe.airtight))
			TEST_FAIL("[label]: never read")
			continue
		if(probe.airtight[label] != expected[label])
			TEST_FAIL("[label]: MILLA airtight sides are [probe.airtight[label]], expected [expected[label]]")
	for(var/door_label in list(FIRELOCK_SEAL_FULL, FIRELOCK_SEAL_BORDER, FIRELOCK_SEAL_BLAST))
		var/label = FIRELOCK_SEAL_MID(door_label)
		if(probe.operating[label] != DOOR_CLOSING)
			TEST_FAIL("[label]: read after the door finished closing")

/// Closes each door and reads MILLA's seals once the door is solid and again once it has closed.
/// MILLA stays idle while a sleeping callback runs, so each recalculation reaches MILLA before the read.
/datum/milla_safe_must_sleep/air_firelock_seal_probe
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// What failed: a door that was not open and idle before its close, or a caught runtime; null when nothing failed
	var/error
	/// Label of the reading -> MILLA airtight direction bits
	var/list/airtight = list()
	/// Label of the reading -> the door's `operating` at that reading
	var/list/operating = list()

/datum/milla_safe_must_sleep/air_firelock_seal_probe/on_run(datum/unit_test/room_test/test, turf/bottom_left)
	try
		var/x = bottom_left.x
		var/y = bottom_left.y
		var/z = bottom_left.z

		var/obj/machinery/door/firedoor/full = test.allocate(/obj/machinery/door/firedoor, locate(x, y + 1, z))
		var/obj/machinery/door/firedoor/border_only/border = test.allocate(/obj/machinery/door/firedoor/border_only, locate(x + 1, y + 1, z))
		border.setDir(NORTH)
		var/obj/machinery/door/poddoor/blast = test.allocate(/obj/machinery/door/poddoor, locate(x + 2, y + 1, z))
		if(blast.density)
			blast.open()

		read_closing(full, FIRELOCK_SEAL_FULL)
		read_closing(border, FIRELOCK_SEAL_BORDER)
		read_closing(blast, FIRELOCK_SEAL_BLAST)
	catch(var/exception/caught)
		error = "[caught] at [caught.file]:[caught.line]"
	done = TRUE

/// Closes an open door and stores the tile's airtight directions from the moment it is dense and from the end of the close, under `label`. Sets `error` if the door is not open and idle.
/datum/milla_safe_must_sleep/air_firelock_seal_probe/proc/read_closing(obj/machinery/door/door, label)
	if(door.density || door.operating)
		error = "[label] is not open and idle before the close"
		return
	INVOKE_ASYNC(door, TYPE_PROC_REF(/obj/machinery/door, close))
	var/deadline = world.time + 5 SECONDS
	UNTIL(door.density || world.time > deadline)
	var/turf/tile = get_turf(door)
	airtight[FIRELOCK_SEAL_MID(label)] = read_airtight(tile)
	operating[FIRELOCK_SEAL_MID(label)] = door.operating
	UNTIL(!door.operating || world.time > deadline)
	airtight[FIRELOCK_SEAL_DONE(label)] = read_airtight(tile)

/// Returns the directions MILLA holds as airtight for a tile, as bits.
/datum/milla_safe_must_sleep/air_firelock_seal_probe/proc/read_airtight(turf/tile)
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	return milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]

#undef FIRELOCK_SEAL_MID
#undef FIRELOCK_SEAL_DONE
#undef FIRELOCK_SEAL_FULL
#undef FIRELOCK_SEAL_BORDER
#undef FIRELOCK_SEAL_BLAST
