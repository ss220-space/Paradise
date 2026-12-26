/// With real MILLA ticks: a 1-tile hull breach in the sealed test room pulls a standing human next to it toward the
/// hole within 3 s, slips one 3 tiles away toward it, never knocks down one 5 or more tiles away, and holds one in magboots.
/// The hole's wind sound plays on the tile next to it, not 2 or 3 tiles away, and not for a wind under the slip line.
/// Runs at breach speed, spread and pull 1, where the wind push was tuned.
/datum/unit_test/room_test/air_breach_pull
	/// The wall tile turned to space, and what it was.
	var/turf/hole
	/// The type `hole` had before it was turned to space; Destroy() turns it back.
	var/hole_type
	/// The floor next to the hole, turned into a sound counter, and what it was.
	var/turf/sound_tile
	/// The type `sound_tile` had before it became a sound counter; Destroy() turns it back.
	var/sound_tile_type
	/// Floors 2 and 3 tiles from the hole, turned into sound counters, and what they were.
	var/list/far_sound_tiles = list()
	/// The types `far_sound_tiles` had, in the same order; Destroy() turns them back.
	var/list/far_sound_tile_types = list()
	/// Holds the air settings of the test; Destroy() puts the old ones back.
	var/datum/air_config_hold/air_config

/datum/unit_test/room_test/air_breach_pull/Destroy()
	QDEL_NULL(air_config)
	// Every mutant run fails here on purpose; the room must still be sealed and full for the room tests after it.
	if(hole)
		hole.ChangeTurf(hole_type)
	if(sound_tile)
		sound_tile.ChangeTurf(sound_tile_type)
	for(var/i in 1 to length(far_sound_tiles))
		var/turf/far_tile = far_sound_tiles[i]
		far_tile.ChangeTurf(far_sound_tile_types[i])
	var/area/room_area = get_area(run_loc_floor_bottom_left)
	if(room_area)
		var/datum/milla_safe/air_alarm_trip_test_write/restore = new()
		restore.invoke_async(get_area_turfs(room_area.type), 1)
	hole = null
	sound_tile = null
	far_sound_tiles.Cut()
	return ..()

/datum/unit_test/room_test/air_breach_pull/Run()
	air_config = new(list(
		/datum/config_entry/number/air_breach_speed = 1,
		/datum/config_entry/number/air_spread = 1,
		/datum/config_entry/number/air_pull = 1,
	))
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New().
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	// The east wall, at the middle of the room's height.
	var/turf/east = run_loc_floor_bottom_left
	var/turf/low = run_loc_floor_bottom_left
	var/turf/high = run_loc_floor_bottom_left
	for(var/i in 1 to 30)
		if(!iswallturf(get_step(east, EAST)))
			east = get_step(east, EAST)
		if(!iswallturf(get_step(low, SOUTH)))
			low = get_step(low, SOUTH)
		if(!iswallturf(get_step(high, NORTH)))
			high = get_step(high, NORTH)
	var/hole_y = round((low.y + high.y) / 2)
	var/turf/wall = locate(east.x + 1, hole_y, east.z)
	TEST_ASSERT(iswallturf(wall), "no east wall found at [east.x + 1], [hole_y]")
	TEST_ASSERT(isspaceturf(get_step(wall, EAST)), "the test room's east wall does not face space")
	TEST_ASSERT(!iswallturf(locate(wall.x - 7, hole_y, east.z)), "the test room is too short")

	var/turf/near_tile = locate(east.x, hole_y, east.z)
	sound_tile_type = near_tile.type
	sound_tile = near_tile.ChangeTurf(/turf/simulated/floor/plasteel/air_breach_sound_counter)
	var/turf/simulated/floor/plasteel/air_breach_sound_counter/counter = sound_tile
	TEST_ASSERT(istype(counter), "the tile next to the wall did not become a sound counter")
	// The wind passes the slip line 2 and 3 tiles from the hole too, but no space is next to them.
	for(var/distance in 2 to 3)
		var/turf/far_tile = locate(wall.x - distance, hole_y, east.z)
		far_sound_tile_types += far_tile.type
		far_tile = far_tile.ChangeTurf(/turf/simulated/floor/plasteel/air_breach_sound_counter)
		TEST_ASSERT(istype(far_tile, /turf/simulated/floor/plasteel/air_breach_sound_counter), "the tile [distance] from the wall did not become a sound counter")
		far_sound_tiles += far_tile
	// A fresh MILLA tick with the room full.
	var/start_tick = SSair.milla_tick
	UNTIL(SSair.milla_tick >= start_tick + 2 || world.time > deadline)
	var/datum/gas_mixture/air = counter.get_air()
	TEST_ASSERT(air.return_pressure() > 95, "the test room is at [air.return_pressure()] kPa before the breach")

	var/mob/living/carbon/human/air_breach_probe/near = make_probe(near_tile, wall.x)
	var/mob/living/carbon/human/air_breach_probe/booted = make_probe(near_tile, wall.x)
	var/obj/item/clothing/shoes/magboots/boots = allocate(/obj/item/clothing/shoes/magboots)
	TEST_ASSERT(booted.equip_to_slot_if_possible(boots, ITEM_SLOT_FEET), "the probe could not wear magboots")
	boots.toggle_magpulse(booted, silent = TRUE)
	TEST_ASSERT(booted.mob_negates_gravity(), "magboots on did not negate gravity in the test room")
	var/mob/living/carbon/human/air_breach_probe/mid = make_probe(locate(wall.x - 3, hole_y, east.z), wall.x)
	var/mob/living/carbon/human/air_breach_probe/far = make_probe(locate(wall.x - 5, hole_y, east.z), wall.x)
	var/mob/living/carbon/human/air_breach_probe/farther = make_probe(locate(wall.x - 7, hole_y, east.z), wall.x)
	var/mid_start_x = mid.x
	var/booted_start = get_turf(booted)

	hole_type = wall.type
	hole = wall.ChangeTurf(/turf/space)
	var/breach_time = world.time
	UNTIL(world.time - breach_time >= 3 SECONDS)
	var/sounds = counter.sounds
	var/list/far_sounds = list()
	for(var/turf/simulated/floor/plasteel/air_breach_sound_counter/far_counter as anything in far_sound_tiles)
		far_sounds += far_counter.sounds

	log_world("air_breach_pull: scale [SSair.air_push_force_scale], r stagger/slip/throw [SSair.air_push_r_stagger]/[SSair.air_push_r_slip]/[SSair.air_push_r_throw], breach [get_milla_air_model()[MILLA_AIR_BREACH]], pull [SSair.air_pull], self_wait [SSair.self_wait], hole sounds [sounds], 2 and 3 tiles away [jointext(far_sounds, "/")]")
	for(var/mob/living/carbon/human/air_breach_probe/probe as anything in list(near, booted, mid, far, farther))
		log_world("air_breach_pull: probe from d[probe.start_distance]: [jointext(probe.pushes, " ")]")

	var/near_strongest = near.strongest
	var/booted_strongest = booted.strongest
	var/booted_moved = get_turf(booted) != booted_start
	var/mid_x = mid.x
	// A probe thrown into space keeps flying; one still flying when the test deletes it can't be garbage collected.
	for(var/mob/living/carbon/human/air_breach_probe/probe as anything in list(near, booted, mid, far, farther))
		bring_back(probe)

	// Straight after one another, so no air cycle comes between: a wind just under the slip line on the tile next to
	// the hole plays nothing, one just over it plays the hole.
	var/slip_q = SSair.air_push_r_slip * MOVE_RESIST_DEFAULT / SSair.air_push_force_scale
	counter.next_wind_hole_sound = 0
	var/before_weak = counter.sounds
	counter.high_pressure_movements(1, 0, slip_q * 0.9)
	var/weak_sounds = counter.sounds - before_weak
	counter.next_wind_hole_sound = 0
	var/before_strong = counter.sounds
	counter.high_pressure_movements(1, 0, slip_q * 1.1)
	var/strong_sounds = counter.sounds - before_strong

	if(near_strongest < AIR_PUSH_SLIP)
		TEST_FAIL("a standing human next to the breach was not slipped or thrown in 3 s (strongest outcome [near_strongest])")
	if(booted_strongest != AIR_PUSH_NONE || booted_moved)
		TEST_FAIL("a human in magboots next to the breach was pushed (strongest outcome [booted_strongest]) or moved")
	if(mid_x <= mid_start_x)
		TEST_FAIL("a standing human 3 tiles from the breach was not moved toward it in 3 s")
	if(far.strongest_far > AIR_PUSH_STAGGER)
		TEST_FAIL("a standing human 5 tiles from the breach was knocked down or thrown there (outcome [far.strongest_far])")
	if(farther.strongest_far > AIR_PUSH_STAGGER)
		TEST_FAIL("a standing human 7 tiles from the breach was knocked down or thrown there (outcome [farther.strongest_far])")
	if(sounds < 1 || sounds > 2)
		TEST_FAIL("the tile next to the breach played the hole's wind [sounds] times in 3 s, expected 1 or 2")
	for(var/i in 1 to length(far_sounds))
		if(far_sounds[i])
			TEST_FAIL("the tile [i + 1] tiles from the breach played the hole's wind [far_sounds[i]] times in 3 s, expected none")
	if(weak_sounds)
		TEST_FAIL("a wind under the slip line next to the breach played the hole's wind [weak_sounds] times, expected none")
	if(strong_sounds != 1)
		TEST_FAIL("a wind over the slip line next to the breach played the hole's wind [strong_sounds] times, expected once")

/// Stops `probe`'s throw and drift and puts it back on the room's floor.
/datum/unit_test/room_test/air_breach_pull/proc/bring_back(mob/living/probe)
	probe.throwing?.finalize()
	qdel(probe.GetComponent(/datum/component/drift))
	probe.forceMove(run_loc_floor_bottom_left)

/// A standing human at `loc`, `hole_x` the x of the breach east of it.
/datum/unit_test/room_test/air_breach_pull/proc/make_probe(turf/loc, hole_x)
	var/mob/living/carbon/human/air_breach_probe/probe = allocate(/mob/living/carbon/human/air_breach_probe, loc)
	probe.hole_x = hole_x
	probe.start_distance = hole_x - probe.x
	probe.refresh_gravity()
	return probe

/// A human that logs every wind push with its distance from the breach.
/mob/living/carbon/human/air_breach_probe
	/// The x of the breach, east of this probe; set by make_probe().
	var/hole_x
	/// Tiles between this probe and the breach when make_probe() placed it.
	var/start_distance
	/// "time:distance:r:outcome" per push
	var/list/pushes = list()
	/// The strongest outcome anywhere, and while 5 or more tiles from the breach.
	var/strongest = AIR_PUSH_NONE
	/// The strongest outcome while 5 or more tiles from the breach.
	var/strongest_far = AIR_PUSH_NONE

/mob/living/carbon/human/air_breach_probe/apply_air_push(r, direction)
	var/distance = hole_x - x
	. = ..()
	pushes += "[world.time]:[distance]:[round(r, 0.01)]:[.]"
	strongest = max(strongest, .)
	if(distance >= 5)
		strongest_far = max(strongest_far, .)

/// Records a throw without flying: a human still flying through space when the test deletes it is never garbage collected. real_throw tests the flight.
/mob/living/carbon/human/air_breach_probe/air_throw(direction, r)
	return

/// Counts the hole's wind sounds played on this tile.
/turf/simulated/floor/plasteel/air_breach_sound_counter
	/// How many times play_wind_hole_sound() ran on this tile.
	var/sounds = 0

/turf/simulated/floor/plasteel/air_breach_sound_counter/play_wind_hole_sound()
	sounds++
	return ..()
