/// Checks that the air intake a disposal unit queues for MILLA is skipped when the unit is gone by the time it runs.
/datum/unit_test/room_test/disposal_suck_air_gone

/datum/unit_test/room_test/disposal_suck_air_gone/Run()
	var/obj/machinery/disposal/moved = allocate(/obj/machinery/disposal)
	moved.moveToNullspace()
	var/error = run_suck_air(moved)
	// Back on the floor, so its deletion at cleanup has a turf to eject onto
	moved.forceMove(run_loc_floor_bottom_left)
	TEST_ASSERT(isnull(error), "air intake on a disposal unit in nullspace: [error]")

	var/obj/machinery/disposal/deleted = allocate(/obj/machinery/disposal)
	qdel(deleted)
	error = run_suck_air(deleted)
	TEST_ASSERT(isnull(error), "air intake on a deleted disposal unit: [error]")

/// Queues the air intake for the unit the way the unit does and waits for MILLA to run it. Returns the exception text if it failed.
/datum/unit_test/room_test/disposal_suck_air_gone/proc/run_suck_air(obj/machinery/disposal/unit)
	var/datum/milla_safe/disposal_suck_air/test_probe/intake = new()
	intake.invoke_async(unit)
	UNTIL(intake.done)
	return intake.error

/// Air intake that records how it ended, for [/datum/unit_test/room_test/disposal_suck_air_gone].
/datum/milla_safe/disposal_suck_air/test_probe
	var/done = FALSE
	var/error

/datum/milla_safe/disposal_suck_air/test_probe/on_run(obj/machinery/disposal/disposal)
	try
		..()
	catch(var/exception/caught)
		error = "[caught]"
	done = TRUE
