// Labels of the airtight readings: the probe records under them and Run() expects them, so a typo
// fails to compile instead of being skipped. List keys are written "[SEAL_X]" for the same reason:
// DM would take a bare misspelled name there as a text key.
#define SEAL_FORCEFIELD "forcefield"
#define SEAL_WALL_AQUARIUM "wall aquarium"
#define SEAL_DRAKE_WALL "drake wall"
#define SEAL_COMPRESSOR "compressor"
#define SEAL_CREATED(blocker) "[blocker] created"
#define SEAL_DELETED(blocker) "[blocker] deleted"
#define SEAL_WINDOW_BEFORE_POST_BUILD "crafted window before post_build"
#define SEAL_WINDOW_AFTER_POST_BUILD "crafted window after post_build"
#define SEAL_FIRELOCK_CLOSED "border firelock closed"
#define SEAL_FIRELOCK_OPENED "border firelock opened"
#define SEAL_FIRELOCK_TURNED "border firelock turned east while closed"
#define SEAL_WIDE_DOOR_BEFORE_TURN "wide door before turn, second tile"
#define SEAL_WIDE_DOOR_TURN_LEFT "wide door after turn, tile it left"
#define SEAL_WIDE_DOOR_TURN_COVERS "wide door after turn, tile it covers now"
#define SEAL_SHOVED_BLOCKER_LEFT "shoved anchored blocker, tile it left"
#define SEAL_SHOVED_BLOCKER_ENTERED "shoved anchored blocker, tile it entered"
#define SEAL_SHOVED_DOOR_LEFT "shoved wide door, far tile it left"
#define SEAL_SHOVED_DOOR_ENTERED "shoved wide door, tile it entered"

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
		SEAL_CREATED(SEAL_FORCEFIELD) = all_sides,
		SEAL_DELETED(SEAL_FORCEFIELD) = 0,
		SEAL_CREATED(SEAL_WALL_AQUARIUM) = all_sides,
		SEAL_DELETED(SEAL_WALL_AQUARIUM) = 0,
		SEAL_CREATED(SEAL_DRAKE_WALL) = all_sides,
		SEAL_DELETED(SEAL_DRAKE_WALL) = 0,
		SEAL_CREATED(SEAL_COMPRESSOR) = all_sides,
		SEAL_DELETED(SEAL_COMPRESSOR) = 0,
		"[SEAL_WINDOW_BEFORE_POST_BUILD]" = all_sides,
		"[SEAL_WINDOW_AFTER_POST_BUILD]" = 0,
		"[SEAL_FIRELOCK_CLOSED]" = MILLA_NORTH,
		"[SEAL_FIRELOCK_OPENED]" = 0,
		"[SEAL_FIRELOCK_TURNED]" = MILLA_EAST,
		"[SEAL_WIDE_DOOR_BEFORE_TURN]" = all_sides,
		"[SEAL_WIDE_DOOR_TURN_LEFT]" = 0,
		"[SEAL_WIDE_DOOR_TURN_COVERS]" = all_sides,
		"[SEAL_SHOVED_BLOCKER_LEFT]" = 0,
		"[SEAL_SHOVED_BLOCKER_ENTERED]" = all_sides,
		"[SEAL_SHOVED_DOOR_LEFT]" = 0,
		"[SEAL_SHOVED_DOOR_ENTERED]" = all_sides,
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
	/// TRUE once on_run() has finished, failed or not
	var/done = FALSE
	/// What failed in on_run(): a shove that missed its tile or a caught runtime; null when nothing failed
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
			"[SEAL_FORCEFIELD]" = /obj/effect/forcefield,
			"[SEAL_WALL_AQUARIUM]" = /obj/machinery/fishtank/wall,
			"[SEAL_DRAKE_WALL]" = /obj/effect/temp_visual/drakewall,
			"[SEAL_COMPRESSOR]" = /obj/machinery/power/compressor,
		)
		var/offset = 0
		for(var/label in created)
			var/turf/tile = locate(x + offset, y, z)
			offset++
			var/atom/blocker = test.allocate(created[label], tile)
			airtight[SEAL_CREATED(label)] = read_airtight(tile)
			qdel(blocker)
			airtight[SEAL_DELETED(label)] = read_airtight(tile)

		// A window built from sheets is loosened after it initialised anchored.
		var/turf/window_tile = locate(x + 4, y, z)
		var/obj/structure/window/window = test.allocate(/obj/structure/window/full/basic, window_tile)
		airtight[SEAL_WINDOW_BEFORE_POST_BUILD] = read_airtight(window_tile)
		var/datum/stack_recipe/window/recipe = new("unit test window", /obj/structure/window/full/basic)
		recipe.post_build(null, null, window)
		airtight[SEAL_WINDOW_AFTER_POST_BUILD] = read_airtight(window_tile)

		// A border firelock must stop holding air as it opens.
		var/turf/firelock_tile = locate(x + 5, y, z)
		var/obj/machinery/door/firedoor/border_only/firelock = test.allocate(/obj/machinery/door/firedoor/border_only, firelock_tile)
		firelock.setDir(NORTH)
		firelock.close()
		airtight[SEAL_FIRELOCK_CLOSED] = read_airtight(firelock_tile)
		firelock.open(FALSE)
		airtight[SEAL_FIRELOCK_OPENED] = read_airtight(firelock_tile)

		// A closed border firelock turned in place must seal the side it faces now, not the one it closed on.
		var/turf/turned_firelock_tile = locate(x + 5, y + 2, z)
		var/obj/machinery/door/firedoor/border_only/turned_firelock = test.allocate(/obj/machinery/door/firedoor/border_only, turned_firelock_tile)
		turned_firelock.setDir(NORTH)
		turned_firelock.close()
		turned_firelock.setDir(EAST)
		airtight[SEAL_FIRELOCK_TURNED] = read_airtight(turned_firelock_tile)

		// A two-tile door facing east covers its tile and the one east of it; facing north, its tile and the one north of it.
		var/turf/door_tile = locate(x + 3, y + 1, z)
		var/turf/door_east = locate(x + 4, y + 1, z)
		var/turf/door_north = locate(x + 3, y + 2, z)
		var/obj/machinery/door/wide_door = test.allocate(/obj/machinery/door/poddoor/multi_tile/two_tile_hor, door_tile)
		airtight[SEAL_WIDE_DOOR_BEFORE_TURN] = read_airtight(door_east)
		wide_door.setDir(NORTH)
		airtight[SEAL_WIDE_DOOR_TURN_LEFT] = read_airtight(door_east)
		airtight[SEAL_WIDE_DOOR_TURN_COVERS] = read_airtight(door_north)

		// A mob strong enough to force-push shoves an anchored wall aquarium one tile east.
		var/turf/shove_from = locate(x + 1, y + 1, z)
		var/turf/shove_to = locate(x + 2, y + 1, z)
		var/obj/machinery/fishtank/wall/shoved = test.allocate(/obj/machinery/fishtank/wall, shove_from)
		pusher.PushAM(shoved, shoved.move_resist * MOVE_FORCE_FORCEPUSH_RATIO)
		if(shoved.loc != shove_to)
			error = "the wall aquarium was not shoved: it is at [shoved.x],[shoved.y], expected [shove_to.x],[shove_to.y]"
		airtight[SEAL_SHOVED_BLOCKER_LEFT] = read_airtight(shove_from)
		airtight[SEAL_SHOVED_BLOCKER_ENTERED] = read_airtight(shove_to)

		// Shoved west, a two-tile door must free both tiles it covered, not only its own.
		var/turf/wide_from = locate(x + 1, y + 3, z)
		var/turf/wide_far = locate(x + 2, y + 3, z)
		var/turf/wide_to = locate(x, y + 3, z)
		var/obj/machinery/door/shoved_door = test.allocate(/obj/machinery/door/poddoor/multi_tile/two_tile_hor, wide_from)
		pusher.forceMove(locate(x + 3, y + 3, z))
		pusher.PushAM(shoved_door, shoved_door.move_resist * MOVE_FORCE_FORCEPUSH_RATIO)
		if(shoved_door.loc != wide_to)
			error = "the wide door was not shoved: it is at [shoved_door.x],[shoved_door.y], expected [wide_to.x],[wide_to.y]"
		airtight[SEAL_SHOVED_DOOR_LEFT] = read_airtight(wide_far)
		airtight[SEAL_SHOVED_DOOR_ENTERED] = read_airtight(wide_to)
	catch(var/exception/caught)
		error = "[caught] at [caught.file]:[caught.line]"
	done = TRUE

/// Returns the directions MILLA holds as airtight for a tile, as bits.
/datum/milla_safe_must_sleep/air_blocker_seals_probe/proc/read_airtight(turf/tile)
	var/list/milla_tile = new/list(MILLA_TILE_SIZE)
	get_tile_atmos(tile, milla_tile)
	return milla_tile[MILLA_INDEX_AIRTIGHT_DIRECTIONS]

#undef SEAL_FORCEFIELD
#undef SEAL_WALL_AQUARIUM
#undef SEAL_DRAKE_WALL
#undef SEAL_COMPRESSOR
#undef SEAL_CREATED
#undef SEAL_DELETED
#undef SEAL_WINDOW_BEFORE_POST_BUILD
#undef SEAL_WINDOW_AFTER_POST_BUILD
#undef SEAL_FIRELOCK_CLOSED
#undef SEAL_FIRELOCK_OPENED
#undef SEAL_FIRELOCK_TURNED
#undef SEAL_WIDE_DOOR_BEFORE_TURN
#undef SEAL_WIDE_DOOR_TURN_LEFT
#undef SEAL_WIDE_DOOR_TURN_COVERS
#undef SEAL_SHOVED_BLOCKER_LEFT
#undef SEAL_SHOVED_BLOCKER_ENTERED
#undef SEAL_SHOVED_DOOR_LEFT
#undef SEAL_SHOVED_DOOR_ENTERED
