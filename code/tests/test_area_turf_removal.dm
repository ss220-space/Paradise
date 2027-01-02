/// Checks that an area clearing more pending turf removals than the one-pass threshold
/// ends with the same turf list as list subtraction would give: same turfs, same order, same duplicates,
/// in the same list object the area held before.
/datum/unit_test/area_turf_removal

/datum/unit_test/area_turf_removal/Run()
	var/zlevel = world.maxz
	var/list/turf/pool = block(locate(1, 1, zlevel), locate(world.maxx, world.maxy, zlevel))
	if(length(pool) < 5100)
		TEST_FAIL("Need at least 5100 turfs on z-level [zlevel], found [length(pool)]")
		return

	// Turfs 1-300 are held twice, as when a turf leaves the area and comes back before the next clean-up.
	var/list/turf/contained = pool.Copy(1, 5001) + pool.Copy(1, 301)
	var/list/turf/to_remove = list()
	// One removal of a doubled turf drops its later copy, which only order shows.
	to_remove += pool.Copy(1, 101)
	// Removing a turf as often as it is held, or more often, must leave the other turfs alone.
	to_remove += pool.Copy(101, 201) + pool.Copy(101, 201)
	to_remove += pool.Copy(201, 301) + pool.Copy(201, 301) + pool.Copy(201, 301)
	// Single copies, enough to pass the one-pass threshold, and turfs the area doesn't hold.
	to_remove += pool.Copy(2001, 4501)
	to_remove += pool.Copy(5001, 5101)
	var/failure = check_turf_removal(zlevel, contained, to_remove)
	if(failure)
		TEST_FAIL("Partial removal: [failure]")

	// Callers and shuttle docking can hold the area's list, so it must stay the same object even when it ends up empty.
	failure = check_turf_removal(zlevel, pool.Copy(1, 2501), pool.Copy(1, 2501))
	if(failure)
		TEST_FAIL("Full removal: [failure]")

/// Runs one removal of `to_remove` from `contained` on the space area's `zlevel`, using stand-in turf lists,
/// and restores the area's own lists right after the removal, even if it runtimes.
/// Nothing between the swap and the restore can sleep, so no other code sees the stand-in lists.
/// Returns a failure reason, or null when the result matches list subtraction.
/datum/unit_test/area_turf_removal/proc/check_turf_removal(zlevel, list/turf/contained, list/turf/to_remove)
	if(length(to_remove) <= CANNONIZE_ONE_PASS_MIN_REMOVALS)
		return "[length(to_remove)] removals don't pass the one-pass threshold of [CANNONIZE_ONE_PASS_MIN_REMOVALS]"
	var/area/test_area = GLOB.areas_by_type[world.area]
	if(!test_area)
		return "No [world.area] area to test with"

	var/list/turf/expected = contained.Copy()
	expected -= to_remove

	var/list/turfs_by_zlevel = list()
	var/list/turfs_to_uncontain_by_zlevel = list()
	for(var/i in 1 to zlevel)
		turfs_by_zlevel += list(list())
		turfs_to_uncontain_by_zlevel += list(list())
	turfs_by_zlevel[zlevel] = contained
	turfs_to_uncontain_by_zlevel[zlevel] = to_remove

	var/list/saved_turfs_by_zlevel = test_area.turfs_by_zlevel
	var/list/saved_turfs_to_uncontain_by_zlevel = test_area.turfs_to_uncontain_by_zlevel
	test_area.turfs_by_zlevel = turfs_by_zlevel
	test_area.turfs_to_uncontain_by_zlevel = turfs_to_uncontain_by_zlevel
	var/list/turf/result
	var/removal_error
	try
		result = test_area.get_turfs_by_zlevel(zlevel)
	catch(var/exception/error)
		removal_error = "[error.name] at [error.file]:[error.line]"
	var/list/held_by_zlevel = test_area.turfs_by_zlevel
	var/list/pending_by_zlevel = test_area.turfs_to_uncontain_by_zlevel
	test_area.turfs_by_zlevel = saved_turfs_by_zlevel
	test_area.turfs_to_uncontain_by_zlevel = saved_turfs_to_uncontain_by_zlevel

	if(removal_error)
		return "The clean-up runtimed: [removal_error]"
	if(result != contained || length(held_by_zlevel) < zlevel || held_by_zlevel[zlevel] != contained)
		return "The area's turf list was replaced instead of edited in place"
	if(pending_by_zlevel != turfs_to_uncontain_by_zlevel)
		return "The area's pending-removal list was replaced instead of edited in place"
	if(length(pending_by_zlevel) >= zlevel && length(pending_by_zlevel[zlevel]))
		return "[length(pending_by_zlevel[zlevel])] turfs are still pending removal after the clean-up"
	if(length(result) != length(expected))
		return "Expected [length(expected)] turfs after removal, got [length(result)]"
	for(var/i in 1 to length(expected))
		if(result[i] != expected[i])
			return "Turf [i] differs from list subtraction: expected [COORD(expected[i])], got [COORD(result[i])]"
	return null
