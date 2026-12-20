/// Docks a two-turf shuttle inside the test room and checks the atmos state it leaves:
/// the shuttle keeps its own air, the vacated floor takes its air from the neighbours,
/// and the connectivity of every changed turf matches what stands on it after the move.
/datum/unit_test/room_test/shuttle_dock_air
	/// Turfs of the shuttle before the dock, bottom to top
	var/list/shuttle_turfs
	/// Turfs the shuttle docks onto, bottom to top
	var/list/destination_turfs

/datum/unit_test/room_test/shuttle_dock_air/Run()
	var/turf/bottom_left = run_loc_floor_bottom_left
	TEST_ASSERT(run_loc_floor_top_right.x >= bottom_left.x + 5 && run_loc_floor_top_right.y >= bottom_left.y + 3, "the test room is too small for the test shuttle")

	shuttle_turfs = list(locate(bottom_left.x + 1, bottom_left.y + 1, bottom_left.z), locate(bottom_left.x + 1, bottom_left.y + 2, bottom_left.z))
	destination_turfs = list(locate(bottom_left.x + 4, bottom_left.y + 1, bottom_left.z), locate(bottom_left.x + 4, bottom_left.y + 2, bottom_left.z))
	for(var/turf/shuttle_turf as anything in shuttle_turfs)
		shuttle_turf.ChangeTurf(/turf/simulated/floor/shuttle)
	// Blocks atmos on the upper shuttle turf, so the connectivity must follow it to the new turf
	allocate(/obj/structure/window/full/basic, shuttle_turfs[2])

	var/obj/docking_port/stationary/unit_test/old_dock = new(shuttle_turfs[1])
	var/obj/docking_port/stationary/unit_test/new_dock = new(destination_turfs[1])
	var/obj/docking_port/mobile/unit_test/shuttle = new(shuttle_turfs[1])

	// The whole room, also the floor around the corner landmarks, so no oxygen flows in before the dock
	var/list/room_turfs = list()
	for(var/turf/simulated/room_turf in block(bottom_left.x - 2, bottom_left.y - 2, bottom_left.z, run_loc_floor_top_right.x + 2, run_loc_floor_top_right.y + 2, bottom_left.z))
		if(!room_turf.blocks_air && (istype(room_turf.loc, /area/misc/testroom) || (room_turf in shuttle_turfs)))
			room_turfs += room_turf

	// The room's air can be reset after the setup (the test room was just loaded), so the probe docks only
	// when it still finds the setup's air, and the setup is retried otherwise
	var/datum/milla_safe/shuttle_dock_air_setup/setup
	var/datum/milla_safe_must_sleep/shuttle_dock_air_probe/probe
	for(var/attempt in 1 to 5)
		setup = new()
		setup.invoke_async(room_turfs, shuttle_turfs)
		var/deadline = world.time + 30 SECONDS
		UNTIL(setup.done || world.time > deadline)
		if(!setup.done)
			break
		probe = new()
		probe.invoke_async(shuttle, new_dock, shuttle_turfs, destination_turfs, locate(bottom_left.x + 2, bottom_left.y + 3, bottom_left.z))
		deadline = world.time + 30 SECONDS
		UNTIL(probe.done || world.time > deadline)
		if(!probe.room_not_ready)
			break

	var/area/test_room = locate(/area/misc/testroom)
	test_room.contents += destination_turfs
	qdel(shuttle, force = TRUE)
	qdel(old_dock, force = TRUE)
	qdel(new_dock, force = TRUE)

	TEST_ASSERT(setup.done, "the air setup never ran")
	TEST_ASSERT(probe.done, "the dock never ran")
	TEST_ASSERT(!probe.room_not_ready, "the room never kept the setup's oxygen-free air")
	TEST_ASSERT(isnull(probe.error), "the dock failed: [probe.error]")
	TEST_ASSERT(probe.docked, "the shuttle is not at the new dock")

	for(var/i in 1 to length(shuttle_turfs))
		var/list/before = probe.air_before[i]
		var/list/after = probe.air_after[i]
		for(var/gas in 1 to length(before))
			TEST_ASSERT(abs(after[gas] - before[gas]) < 0.01, "shuttle turf [i]: air value [gas] is [after[gas]] after the dock, [before[gas]] before")
		TEST_ASSERT(probe.vacated_oxygen[i] < 1, "vacated turf [i] has [probe.vacated_oxygen[i]] mol of oxygen: it kept the plating's own air instead of taking its neighbours' air, which has none (oxygen of the shuttle turfs before the dock: [probe.air_before[1][1]], [probe.air_before[2][1]]; of the vacated turf's neighbours: [probe.vacated_neighbours[i]])")

	var/all_sides = MILLA_NORTH | MILLA_EAST | MILLA_SOUTH | MILLA_WEST
	TEST_ASSERT_EQUAL(probe.destination_airtight[1], 0, "airtight sides of the open shuttle turf after the dock")
	TEST_ASSERT_EQUAL(probe.destination_airtight[2], all_sides, "airtight sides of the shuttle turf with the window after the dock")
	TEST_ASSERT_EQUAL(probe.vacated_airtight[1], 0, "airtight sides of the vacated open turf")
	TEST_ASSERT_EQUAL(probe.vacated_airtight[2], 0, "airtight sides of the vacated turf the window left")
	TEST_ASSERT_EQUAL(probe.wall_airtight, all_sides, "airtight sides of a floor changed into a wall without flags")
	TEST_ASSERT_EQUAL(probe.restored_airtight, 0, "airtight sides of that wall changed back into a floor without flags")

/datum/unit_test/room_test/shuttle_dock_air/Destroy()
	shuttle_turfs = null
	destination_turfs = null
	return ..()

/// Two turfs high, one wide, docked facing north. Not registered with SSshuttle.
/obj/docking_port/mobile/unit_test
	name = "unit test shuttle"
	id = "unit_test_shuttle"
	dir = NORTH
	width = 1
	height = 2
	timid = TRUE

/// Leaves plating in the test room behind the shuttle.
/obj/docking_port/stationary/unit_test
	name = "unit test dock"
	dir = NORTH
	width = 1
	height = 2
	turf_type = /turf/simulated/floor/plating
	area_type = /area/misc/testroom

/// Fills the test room with oxygen-free air and the shuttle with air of its own, for [/datum/unit_test/room_test/shuttle_dock_air].
/datum/milla_safe/shuttle_dock_air_setup
	var/done = FALSE

/datum/milla_safe/shuttle_dock_air_setup/on_run(list/room_turfs, list/shuttle_turfs)
	var/datum/gas_mixture/room_air = new()
	room_air.set_gas(/datum/gas/nitrogen, 100)
	room_air.set_temperature(T20C)
	var/datum/gas_mixture/shuttle_air = new()
	shuttle_air.set_gas(/datum/gas/nitrogen, 50)
	shuttle_air.set_gas(/datum/gas/plasma, 20)
	shuttle_air.set_temperature(350)
	for(var/turf/simulated/room_turf as anything in room_turfs)
		set_turf_air(room_turf, (room_turf in shuttle_turfs) ? shuttle_air : room_air)
	done = TRUE

/// Docks the shuttle and reads the atmos state before MILLA ticks again, for [/datum/unit_test/room_test/shuttle_dock_air].
/datum/milla_safe_must_sleep/shuttle_dock_air_probe
	var/done = FALSE
	var/error
	/// The room still had oxygen when the probe ran, so it did not dock
	var/room_not_ready = FALSE
	var/docked = FALSE
	/// Per shuttle turf: oxygen, nitrogen, toxins, carbon dioxide and temperature right before the dock
	var/list/air_before = list()
	/// The same, for the turf it docked onto
	var/list/air_after = list()
	var/list/vacated_oxygen = list()
	/// Per vacated turf: the oxygen of the turfs it shares air with, for the failure message
	var/list/vacated_neighbours = list()
	var/list/destination_airtight = list()
	var/list/vacated_airtight = list()
	/// Airtight sides of a room floor after a ChangeTurf into a wall with default flags, and after changing it back
	var/wall_airtight
	var/restored_airtight

/datum/milla_safe_must_sleep/shuttle_dock_air_probe/on_run(obj/docking_port/mobile/shuttle, obj/docking_port/stationary/new_dock, list/shuttle_turfs, list/destination_turfs, turf/other_floor)
	try
		var/turf/lower_shuttle_turf = shuttle_turfs[1]
		var/turf/room_neighbour = get_step(lower_shuttle_turf, WEST)
		if(get_turf_air(lower_shuttle_turf).moles[/datum/gas/oxygen] >= 0.1 || get_turf_air(room_neighbour).moles[/datum/gas/oxygen] >= 0.1)
			room_not_ready = TRUE
			done = TRUE
			return
		for(var/turf/shuttle_turf as anything in shuttle_turfs)
			air_before += list(read_air(shuttle_turf))
		// Runs the dock at once: this callback already holds MILLA
		shuttle.dock(new_dock, force = TRUE)
		docked = (shuttle.loc == new_dock.loc)
		for(var/turf/destination_turf as anything in destination_turfs)
			air_after += list(read_air(destination_turf))
			destination_airtight += read_airtight(destination_turf)
		for(var/turf/vacated_turf as anything in shuttle_turfs)
			vacated_oxygen += get_turf_air(vacated_turf).moles[/datum/gas/oxygen]
			var/list/neighbours = list()
			for(var/turf/neighbour as anything in vacated_turf.GetAtmosAdjacentTurfs())
				neighbours += "[neighbour.x],[neighbour.y] [neighbour.type]: [get_turf_air(neighbour).moles[/datum/gas/oxygen]]"
			vacated_neighbours += jointext(neighbours, "; ")
			vacated_airtight += read_airtight(vacated_turf)
		// Other ChangeTurf callers don't pass the dock's flags and must still recalculate the connectivity
		var/floor_type = other_floor.type
		var/turf/changed = other_floor.ChangeTurf(/turf/simulated/wall)
		wall_airtight = read_airtight(changed)
		changed = changed.ChangeTurf(floor_type)
		restored_airtight = read_airtight(changed)
	catch(var/exception/caught)
		error = "[caught]"
	done = TRUE

/datum/milla_safe_must_sleep/shuttle_dock_air_probe/proc/read_air(turf/tile)
	var/datum/gas_mixture/air = get_turf_air(tile)
	return list(air.moles[/datum/gas/oxygen], air.moles[/datum/gas/nitrogen], air.moles[/datum/gas/plasma], air.moles[/datum/gas/carbon_dioxide], air.temperature())

/datum/milla_safe_must_sleep/shuttle_dock_air_probe/proc/read_airtight(turf/tile)
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	return milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]
