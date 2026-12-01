/// Air blockers that appear, go, move, turn or open must update MILLA's seals on every tile they touch.
/// Each check names the site it guards, so one run with several of them broken still tells them apart.
/datum/unit_test/room_test/air_blocker_seals

/datum/unit_test/room_test/air_blocker_seals/Run()
	var/turf/bottom_left = run_loc_floor_bottom_left
	TEST_ASSERT(run_loc_floor_top_right.x >= bottom_left.x + 5 && run_loc_floor_top_right.y >= bottom_left.y + 3, "the test room is too small for the air blocker checks")

	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New(), which would reset the seals.
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/mob/living/carbon/human/pusher = allocate(/mob/living/carbon/human, locate(bottom_left.x, bottom_left.y + 1, bottom_left.z))
	var/datum/milla_safe_must_sleep/air_blocker_seals_probe/probe = new()
	probe.invoke_async(src, bottom_left, pusher)
	UNTIL(probe.done || world.time > deadline)
	TEST_ASSERT(probe.done, "the probe never ran")
	if(!isnull(probe.error))
		TEST_FAIL("the probe failed: [probe.error]")

	var/all_sides = MILLA_NORTH | MILLA_EAST | MILLA_SOUTH | MILLA_WEST
	var/list/expected = list(
		"forcefield created" = all_sides,
		"forcefield deleted" = 0,
		"wall aquarium created" = all_sides,
		"wall aquarium deleted" = 0,
		"drake wall created" = all_sides,
		"drake wall deleted" = 0,
		"compressor created" = all_sides,
		"compressor deleted" = 0,
		"crafted window before post_build" = all_sides,
		"crafted window after post_build" = 0,
		"border firelock closed" = MILLA_NORTH,
		"border firelock opened" = 0,
		"wide door before turn, second tile" = all_sides,
		"wide door after turn, tile it left" = 0,
		"wide door after turn, tile it covers now" = all_sides,
		"shoved anchored blocker, tile it left" = 0,
		"shoved anchored blocker, tile it entered" = all_sides,
		"shoved wide door, far tile it left" = 0,
		"shoved wide door, tile it entered" = all_sides,
	)
	for(var/label in expected)
		if(!(label in probe.airtight))
			TEST_FAIL("[label]: never read")
			continue
		if(probe.airtight[label] != expected[label])
			TEST_FAIL("[label]: MILLA airtight sides are [probe.airtight[label]], expected [expected[label]]")

/// Changes each air blocker and reads MILLA's seals right after, for [/datum/unit_test/room_test/air_blocker_seals].
/// MILLA stays idle while a sleeping callback runs, so each recalculation reaches MILLA before the read.
/datum/milla_safe_must_sleep/air_blocker_seals_probe
	var/done = FALSE
	var/error
	/// Label of the check -> MILLA airtight direction bits read at that point
	var/list/airtight = list()

/datum/milla_safe_must_sleep/air_blocker_seals_probe/on_run(datum/unit_test/room_test/test, turf/bottom_left, mob/living/carbon/human/pusher)
	try
		var/z = bottom_left.z
		var/x = bottom_left.x
		var/y = bottom_left.y

		// Created and deleted blockers: forcefield, wall aquarium, drake wall, compressor.
		var/list/created = list(
			"forcefield" = /obj/effect/forcefield,
			"wall aquarium" = /obj/machinery/fishtank/wall,
			"drake wall" = /obj/effect/temp_visual/drakewall,
			"compressor" = /obj/machinery/power/compressor,
		)
		var/offset = 0
		for(var/label in created)
			var/turf/tile = locate(x + offset, y, z)
			offset++
			var/atom/blocker = test.allocate(created[label], tile)
			airtight["[label] created"] = read_airtight(tile)
			qdel(blocker)
			airtight["[label] deleted"] = read_airtight(tile)

		// A window built from sheets is loosened after it initialised anchored.
		var/turf/window_tile = locate(x + 4, y, z)
		var/obj/structure/window/window = test.allocate(/obj/structure/window/full/basic, window_tile)
		airtight["crafted window before post_build"] = read_airtight(window_tile)
		var/datum/stack_recipe/window/recipe = new("unit test window", /obj/structure/window/full/basic)
		recipe.post_build(null, null, window)
		airtight["crafted window after post_build"] = read_airtight(window_tile)

		// A border firelock must stop holding air as it opens.
		var/turf/firelock_tile = locate(x + 5, y, z)
		var/obj/machinery/door/firedoor/border_only/firelock = test.allocate(/obj/machinery/door/firedoor/border_only, firelock_tile)
		firelock.setDir(NORTH)
		firelock.close()
		airtight["border firelock closed"] = read_airtight(firelock_tile)
		firelock.open(FALSE)
		airtight["border firelock opened"] = read_airtight(firelock_tile)

		// A two-tile door facing east covers its tile and the one east of it; facing north, its tile and the one north of it.
		var/turf/door_tile = locate(x + 3, y + 1, z)
		var/turf/door_east = locate(x + 4, y + 1, z)
		var/turf/door_north = locate(x + 3, y + 2, z)
		var/obj/machinery/door/wide_door = test.allocate(/obj/machinery/door/poddoor/multi_tile/two_tile_hor, door_tile)
		airtight["wide door before turn, second tile"] = read_airtight(door_east)
		wide_door.setDir(NORTH)
		airtight["wide door after turn, tile it left"] = read_airtight(door_east)
		airtight["wide door after turn, tile it covers now"] = read_airtight(door_north)

		// A mob strong enough to force-push shoves an anchored wall aquarium one tile east.
		var/turf/shove_from = locate(x + 1, y + 1, z)
		var/turf/shove_to = locate(x + 2, y + 1, z)
		var/obj/machinery/fishtank/wall/shoved = test.allocate(/obj/machinery/fishtank/wall, shove_from)
		pusher.PushAM(shoved, shoved.move_resist * MOVE_FORCE_FORCEPUSH_RATIO)
		if(shoved.loc != shove_to)
			error = "the wall aquarium was not shoved: it is at [shoved.x],[shoved.y], expected [shove_to.x],[shove_to.y]"
		airtight["shoved anchored blocker, tile it left"] = read_airtight(shove_from)
		airtight["shoved anchored blocker, tile it entered"] = read_airtight(shove_to)

		// Shoved west, a two-tile door must free both tiles it covered, not only its own.
		var/turf/wide_from = locate(x + 1, y + 3, z)
		var/turf/wide_far = locate(x + 2, y + 3, z)
		var/turf/wide_to = locate(x, y + 3, z)
		var/obj/machinery/door/shoved_door = test.allocate(/obj/machinery/door/poddoor/multi_tile/two_tile_hor, wide_from)
		pusher.forceMove(locate(x + 3, y + 3, z))
		pusher.PushAM(shoved_door, shoved_door.move_resist * MOVE_FORCE_FORCEPUSH_RATIO)
		if(shoved_door.loc != wide_to)
			error = "the wide door was not shoved: it is at [shoved_door.x],[shoved_door.y], expected [wide_to.x],[wide_to.y]"
		airtight["shoved wide door, far tile it left"] = read_airtight(wide_far)
		airtight["shoved wide door, tile it entered"] = read_airtight(wide_to)
	catch(var/exception/caught)
		error = "[caught] at [caught.file]:[caught.line]"
	done = TRUE

/datum/milla_safe_must_sleep/air_blocker_seals_probe/proc/read_airtight(turf/tile)
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	return milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]
