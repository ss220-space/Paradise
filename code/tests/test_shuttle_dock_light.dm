/// Docks a two-turf shuttle from space onto `destination_type` inside the test room and checks what the dock leaves behind:
/// the starlight of every space turf around both places, a lighting object on every shuttle turf and no ripples.
/datum/unit_test/room_test/shuttle_dock_light
	/// The turf type the shuttle lands on
	var/destination_type = /turf/space
	/// The part of the room turned into space for the test
	var/list/pocket_turfs
	/// The type of every pocket turf before the test, in the order of pocket_turfs
	var/list/original_types

/datum/unit_test/room_test/shuttle_dock_light/Run()
	var/turf/bottom_left = run_loc_floor_bottom_left
	TEST_ASSERT(run_loc_floor_top_right.x >= bottom_left.x + 5 && run_loc_floor_top_right.y >= bottom_left.y + 3, "the test room is too small for the test shuttle")

	pocket_turfs = block(bottom_left.x, bottom_left.y, bottom_left.z, bottom_left.x + 5, bottom_left.y + 3, bottom_left.z)
	original_types = list()
	for(var/turf/pocket_turf as anything in pocket_turfs)
		original_types += pocket_turf.type

	var/list/shuttle_turfs = list(locate(bottom_left.x + 1, bottom_left.y + 1, bottom_left.z), locate(bottom_left.x + 1, bottom_left.y + 2, bottom_left.z))
	var/list/destination_turfs = list(locate(bottom_left.x + 4, bottom_left.y + 1, bottom_left.z), locate(bottom_left.x + 4, bottom_left.y + 2, bottom_left.z))
	for(var/turf/pocket_turf as anything in pocket_turfs)
		if(pocket_turf in shuttle_turfs)
			pocket_turf.ChangeTurf(/turf/simulated/floor/shuttle)
		else
			pocket_turf.ChangeTurf((pocket_turf in destination_turfs) ? destination_type : /turf/space)
	// The lighting object of each landing turf before the dock
	var/list/lighting_before = list()
	for(var/turf/landing_turf as anything in destination_turfs)
		lighting_before += landing_turf.lighting_object

	var/obj/docking_port/stationary/unit_test/space/old_dock = new(shuttle_turfs[1])
	var/obj/docking_port/stationary/unit_test/space/new_dock = new(destination_turfs[1])
	var/obj/docking_port/mobile/unit_test/shuttle = new(shuttle_turfs[1])

	var/list/starlight_before = wrong_starlight()
	shuttle.create_ripples(new_dock)
	var/ripples_made = length(shuttle.ripples)

	var/datum/milla_safe_must_sleep/shuttle_dock_light_probe/probe = new()
	probe.invoke_async(shuttle, new_dock)
	var/deadline = world.time + 30 SECONDS
	UNTIL(probe.done || world.time > deadline)

	var/docked = (shuttle.loc == new_dock.loc)
	var/ripples_left = length(shuttle.ripples)
	var/list/problems = list()
	for(var/turf/destination_turf as anything in destination_turfs)
		if(locate(/obj/effect/temp_visual/ripple) in destination_turf)
			problems += "a ripple is left on the shuttle turf [destination_turf.x],[destination_turf.y]"
		var/atom/movable/lighting_object/lighting = destination_turf.lighting_object
		if(isspaceturf(destination_turf))
			problems += "the destination turf [destination_turf.x],[destination_turf.y] is still space"
		else if(!lighting)
			problems += "the shuttle turf [destination_turf.x],[destination_turf.y] has no lighting object"
		else if(lighting.affected_turf != destination_turf || !(lighting in destination_turf.vis_contents) || QDELETED(lighting))
			problems += "the lighting object of the shuttle turf [destination_turf.x],[destination_turf.y] is not bound to it"
		var/atom/movable/lighting_object/lighting_kept = lighting_before[destination_turfs.Find(destination_turf)]
		if(!ispath(destination_type, /turf/space) && (!lighting_kept || lighting != lighting_kept))
			problems += "the shuttle turf [destination_turf.x],[destination_turf.y] did not keep the lighting object it had before the dock"
	for(var/turf/vacated_turf as anything in shuttle_turfs)
		if(!isspaceturf(vacated_turf))
			problems += "the vacated turf [vacated_turf.x],[vacated_turf.y] is [vacated_turf.type], not space"
			continue
		if(vacated_turf.lighting_object)
			problems += "the vacated space turf [vacated_turf.x],[vacated_turf.y] kept a lighting object"
		// Every turf around it is space now
		if(vacated_turf.light_on)
			problems += "the vacated turf [vacated_turf.x],[vacated_turf.y] kept its starlight with only space around"
	var/turf/beside_shuttle = locate(bottom_left.x + 3, bottom_left.y + 1, bottom_left.z)
	if(!beside_shuttle.light_on)
		problems += "the space turf beside the docked shuttle has no starlight"
	var/list/starlight_after = wrong_starlight()

	var/area/test_room = locate(/area/misc/testroom)
	test_room.contents += destination_turfs
	qdel(shuttle, force = TRUE)
	qdel(old_dock, force = TRUE)
	qdel(new_dock, force = TRUE)
	for(var/i in 1 to length(pocket_turfs))
		var/turf/pocket_turf = pocket_turfs[i]
		pocket_turf.ChangeTurf(original_types[i])

	TEST_ASSERT(!length(starlight_before), "the setup left wrong starlight before the dock: [jointext(starlight_before, "; ")]")
	TEST_ASSERT_EQUAL(ripples_made, 2, "ripples made for a two-turf shuttle")
	TEST_ASSERT(probe.done, "the dock never ran")
	TEST_ASSERT(isnull(probe.error), "the dock failed: [probe.error]")
	TEST_ASSERT(docked, "the shuttle is not at the new dock")
	TEST_ASSERT_EQUAL(ripples_left, 0, "ripples the shuttle still lists after the dock")
	TEST_ASSERT(!length(problems), jointext(problems, "; "))
	TEST_ASSERT(!length(starlight_after), "wrong starlight after the dock: [jointext(starlight_after, "; ")]")

/// Lists the pocket's space turfs whose starlight is not what their surroundings ask for:
/// on next to a turf that is neither space nor a cordon, off otherwise, and in GLOB.starlight only when on.
/datum/unit_test/room_test/shuttle_dock_light/proc/wrong_starlight()
	. = list()
	for(var/turf/space/space_tile in pocket_turfs)
		var/expected = FALSE
		for(var/turf/near_turf as anything in RANGE_TURFS(1, space_tile))
			if(!isspaceturf(near_turf) && !iscordon(near_turf))
				expected = TRUE
				break
		if(!!space_tile.light_on != expected)
			. += "[space_tile.x],[space_tile.y] is [space_tile.light_on ? "lit" : "dark"], expected [expected ? "lit" : "dark"]"
		if(!!(space_tile in GLOB.starlight) != expected)
			. += "[space_tile.x],[space_tile.y] is [(space_tile in GLOB.starlight) ? "in" : "not in"] GLOB.starlight, expected [expected ? "in" : "out"]"

/datum/unit_test/room_test/shuttle_dock_light/Destroy()
	pocket_turfs = null
	original_types = null
	return ..()

/// The same dock onto plating: the destination turfs keep their own lighting objects.
/datum/unit_test/room_test/shuttle_dock_light/onto_floor
	destination_type = /turf/simulated/floor/plating

/// Leaves space in the test room behind the shuttle.
/obj/docking_port/stationary/unit_test/space
	turf_type = /turf/space

/// Docks the shuttle from a callback that holds MILLA, so the dock runs at once, for [/datum/unit_test/room_test/shuttle_dock_light].
/datum/milla_safe_must_sleep/shuttle_dock_light_probe
	var/done = FALSE
	var/error

/datum/milla_safe_must_sleep/shuttle_dock_light_probe/on_run(obj/docking_port/mobile/shuttle, obj/docking_port/stationary/new_dock)
	try
		shuttle.dock(new_dock, force = TRUE)
	catch(var/exception/caught)
		error = "[caught]"
	done = TRUE
