// An air alarm in filtering mode closes its area's firelocks when its tile falls under the pressure hazard minimum.
// SSair trips it from MILLA's watched-tile summary on every machinery cycle; its own process() on SSmachines
// stays as the fallback. These tests guard watched_pressure_trips(), the SSair loop with its cheap skips, and the slot
// bookkeeping.

/// The share of standard air the trip test leaves in the room: 0.5 atm, under the alarm's 0.8 atm hazard minimum.
#define TEST_TRIP_AIR_FRACTION 0.5

/// A stand-in for SSair.watched_tiles in which every slot up to the one at `offset`, and one after it, reports `pressure`.
/proc/air_alarm_trip_test_list(offset, pressure)
	var/list/watched = new /list(offset + MILLA_WATCHED_TILE_SIZE * 2)
	for(var/slot_start = 0; slot_start < length(watched); slot_start += MILLA_WATCHED_TILE_SIZE)
		watched[slot_start + MILLA_WATCHED_PRESSURE] = pressure
		watched[slot_start + MILLA_WATCHED_GASES] = 0
		watched[slot_start + MILLA_WATCHED_SCRUB_MOLES] = 0
	return watched

/// watched_pressure_trips() on hand-built lists: the threshold, each rule that keeps process() from tripping, and the
/// slot bookkeeping. Nothing sleeps after the setup, so SSair can't run in between.
/datum/unit_test/room_test/air_alarm_pressure_trip_rules

/datum/unit_test/room_test/air_alarm_pressure_trip_rules/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New().
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")

	var/obj/machinery/alarm/alarm = allocate(/obj/machinery/alarm, T)
	// process() skips the tick the alarm was made in.
	UNTIL(SSair.milla_tick > alarm.init_tick || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick > alarm.init_tick, "MILLA did not tick")

	alarm.process()
	TEST_ASSERT_EQUAL(alarm.watched_turf, T, "process() did not watch the alarm's tile")
	TEST_ASSERT(isnum(alarm.watched_offset) && alarm.watched_offset >= 0, "bad offset [alarm.watched_offset]")
	var/position = SSair.alarm_trip_alarms.Find(alarm)
	TEST_ASSERT(position, "process() did not put the alarm in SSair's trip table")
	TEST_ASSERT_EQUAL(SSair.alarm_trip_pressure_indexes[position], alarm.watched_offset + MILLA_WATCHED_PRESSURE, "the trip table's pressure index")
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_FILTERING, "the alarm tripped in station air")
	// process() read the tile's air this tick.
	T.bound_air.lastread = SSair.milla_tick - 1

	var/datum/tlv/pressure_tlv = alarm.TLV[TLV_PRESSURE]
	var/hazard = pressure_tlv.min2
	TEST_ASSERT(hazard > 1, "the alarm's pressure hazard minimum is [hazard] kPa")
	var/under = hazard - 1

	check_trip(alarm, under, TRUE, "a filtering alarm under its minimum")
	check_trip(alarm, hazard, FALSE, "an alarm at its minimum")
	check_trip(alarm, -1, FALSE, "an alarm on a tile MILLA doesn't have")

	// An alarm's limits can be changed in game: the UI's set_threshold writes the limit and calls tlv_changed(), which
	// SSair's loop reads its copy of the minimum from.
	pressure_tlv.min2 = 30
	alarm.tlv_changed()
	check_trip(alarm, 50, FALSE, "an alarm over a lowered minimum")
	check_trip(alarm, 29, TRUE, "an alarm under a lowered minimum")
	pressure_tlv.min2 = hazard + 20
	alarm.tlv_changed()
	check_trip(alarm, hazard + 10, TRUE, "an alarm under a raised minimum")
	pressure_tlv.min2 = hazard
	alarm.tlv_changed()
	check_trip(alarm, hazard + 10, FALSE, "an alarm over a minimum put back")

	// A preset swaps the whole TLV list: the server preset has no pressure minimum, the default one has it back.
	var/obj/machinery/alarm/server/server_type = /obj/machinery/alarm/server
	alarm.preset = initial(server_type.preset)
	alarm.apply_preset(TRUE)
	check_trip(alarm, 0, FALSE, "an alarm with the server preset")
	alarm.preset = initial(alarm.preset)
	alarm.apply_preset(TRUE)
	pressure_tlv = alarm.TLV[TLV_PRESSURE]
	TEST_ASSERT_EQUAL(pressure_tlv.min2, hazard, "the default preset's pressure minimum")
	check_trip(alarm, under, TRUE, "an alarm put back to the default preset")

	for(var/other_mode in list(AALARM_MODE_OFF, AALARM_MODE_PANIC, AALARM_MODE_CYCLE, AALARM_MODE_REFILL))
		alarm.mode = other_mode
		check_trip(alarm, under, FALSE, "an alarm in mode [other_mode]")
	alarm.mode = AALARM_MODE_FILTERING

	alarm.stat |= NOPOWER
	check_trip(alarm, under, FALSE, "an unpowered alarm")
	alarm.stat &= ~NOPOWER
	alarm.stat |= BROKEN
	check_trip(alarm, under, FALSE, "a broken alarm")
	alarm.stat &= ~BROKEN

	alarm.shorted = TRUE
	check_trip(alarm, under, FALSE, "a shorted alarm")
	alarm.shorted = FALSE

	alarm.buildstage = AIR_ALARM_BUILD_CIRCUIT
	check_trip(alarm, under, FALSE, "an unwired alarm")
	alarm.buildstage = AIR_ALARM_WIRED

	var/init_tick = alarm.init_tick
	alarm.init_tick = SSair.milla_tick
	check_trip(alarm, under, FALSE, "an alarm made this tick")
	alarm.init_tick = init_tick

	T.bound_air.lastread = SSair.milla_tick
	check_trip(alarm, under, FALSE, "an alarm on a tile DM read this tick")
	T.bound_air.lastread = SSair.milla_tick - 1

	// Moved, and process() has not watched the new tile yet: the slot still holds the old one.
	alarm.forceMove(run_loc_floor_top_right)
	check_trip(alarm, under, FALSE, "a moved alarm")
	alarm.forceMove(T)

	// A tile that turned to space in place keeps its slot, but process() never trips on space.
	var/turf/space/space_tile
	for(var/turf/space/S in Z_TURFS(T.z))
		// Edge tiles send what enters them to another level (/turf/space/Entered())
		if(!S.destination_z)
			space_tile = S
			break
	TEST_ASSERT(!isnull(space_tile), "no space tile on the test level")
	alarm.forceMove(space_tile)
	TEST_ASSERT(alarm.loc == space_tile, "the alarm left the space tile")
	alarm.watched_turf = space_tile
	// Space has no power, which would hide the check under test.
	alarm.stat &= ~NOPOWER
	check_trip(alarm, 0, FALSE, "an alarm on space")
	alarm.watched_turf = T
	alarm.forceMove(T)
	alarm.stat &= ~NOPOWER

	// Every slot of this list is under the minimum, so only the offset check keeps it from tripping.
	var/obj/machinery/alarm/unwatched = allocate(/obj/machinery/alarm, run_loc_floor_top_right)
	unwatched.init_tick = SSair.milla_tick - 1
	TEST_ASSERT(isnull(unwatched.watched_offset), "a new alarm watches a tile before process()")
	var/list/all_under = air_alarm_trip_test_list(alarm.watched_offset, under)
	if(unwatched.watched_pressure_trips(all_under))
		TEST_FAIL("an alarm that never watched its tile tripped")
	if(unwatched in SSair.alarm_trip_alarms)
		TEST_FAIL("an alarm that never watched its tile is in SSair's trip table")

	// After all the changes above are put back, it trips again.
	check_trip(alarm, under, TRUE, "a filtering alarm under its minimum, after the rule checks")

	// Destroy() frees the slot, MILLA reuses it.
	var/offset = alarm.watched_offset
	var/list/real = get_watched_atmos_tiles()
	TEST_ASSERT(real[offset + MILLA_WATCHED_PRESSURE] >= 0, "the alarm's slot is not watched")
	qdel(alarm)
	TEST_ASSERT(isnull(alarm.watched_offset) && isnull(alarm.watched_turf), "Destroy() kept the watch")
	if(alarm in SSair.alarm_trip_alarms)
		TEST_FAIL("Destroy() left the alarm in SSair's trip table")
	var/table_length = length(SSair.alarm_trip_alarms)
	if(length(SSair.alarm_trip_pressure_indexes) != table_length || length(SSair.alarm_trip_minimums) != table_length)
		TEST_FAIL("SSair's trip table lists are out of step: [table_length], [length(SSair.alarm_trip_pressure_indexes)], [length(SSair.alarm_trip_minimums)]")
	real = get_watched_atmos_tiles()
	TEST_ASSERT(real[offset + MILLA_WATCHED_PRESSURE] < 0, "the slot is still watched after Destroy(): [real[offset + MILLA_WATCHED_PRESSURE]] kPa")

/// Fails the test, without stopping it, when watched_pressure_trips() or SSair's loop, which skips most alarms before
/// calling it, at `pressure` is not `expected`.
/datum/unit_test/room_test/air_alarm_pressure_trip_rules/proc/check_trip(obj/machinery/alarm/alarm, pressure, expected, what)
	var/list/watched = air_alarm_trip_test_list(alarm.watched_offset, pressure)
	var/tripped = alarm.watched_pressure_trips(watched)
	if(!!tripped != expected)
		TEST_FAIL("[what] at [pressure] kPa: [tripped ? "tripped" : "did not trip"]")
	// SSair's loop over this alarm's entry in its trip table
	var/position = SSair.alarm_trip_alarms.Find(alarm)
	var/loop_tripped = position && LAZYIN(SSair.alarms_to_trip(watched, list(alarm), list(SSair.alarm_trip_pressure_indexes[position]), list(SSair.alarm_trip_minimums[position])), alarm)
	if(!!loop_tripped != expected)
		TEST_FAIL("[what] at [pressure] kPa, through SSair's loop: [loop_tripped ? "tripped" : "did not trip"]")

/// With real MILLA ticks: the room's air falls under the alarm's minimum and SSair trips the alarm within one
/// machinery cycle of MILLA reporting it, with SSmachines' run of that alarm turned off.
/datum/unit_test/room_test/air_alarm_pressure_trip
	/// The test room's area; Destroy() resets its fire alarm and refills its air. Null until Run() finds it.
	var/area/test_area
	/// The alarm only SSair can trip: SSmachines does not process it, and Run() calls its process() once to watch its tile.
	var/obj/machinery/alarm/alarm
	/// The alarm whose tile is never watched and that SSmachines does not process, so only the test's own process() call trips it.
	var/obj/machinery/alarm/fallback

/datum/unit_test/room_test/air_alarm_pressure_trip/Destroy()
	// The firelock goes first, so the reset below doesn't start opening a deleted door.
	. = ..()
	if(test_area)
		// The alarm manager keeps its sources by UID, so deleted alarms still cancel theirs.
		if(alarm)
			test_area.firereset(alarm)
		if(fallback)
			test_area.firereset(fallback)
		var/datum/milla_safe/air_alarm_trip_test_write/restore = new()
		restore.invoke_async(get_area_turfs(test_area.type), 1)
	alarm = null
	fallback = null
	test_area = null

/datum/unit_test/room_test/air_alarm_pressure_trip/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New().
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	TEST_ASSERT(!length(SSair.sleepable_waiting_for_sync), "the test room's atmos setup did not run")
	TEST_ASSERT(run_loc_floor_top_right.x >= T.x + 2 && run_loc_floor_top_right.y >= T.y + 1, "the test room is too small")

	var/area/room_area = get_area(T)
	TEST_ASSERT(!room_area.fire, "the test room starts with its fire alarm on")
	test_area = room_area

	alarm = allocate(/obj/machinery/alarm, T)
	// Only SSair can trip this one.
	STOP_PROCESSING(SSmachines, alarm)
	// Never watched, so only its own process() can trip it.
	fallback = allocate(/obj/machinery/alarm, locate(T.x + 1, T.y, T.z))
	STOP_PROCESSING(SSmachines, fallback)
	var/obj/machinery/door/firedoor/firelock = allocate(/obj/machinery/door/firedoor, locate(T.x + 2, T.y + 1, T.z))
	TEST_ASSERT(firelock in room_area.firedoors, "the firelock is not one of the room's")
	TEST_ASSERT(!firelock.density, "the firelock starts closed")
	// Without a pipenet it moves no air; the alarm only switches it.
	var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump/on, locate(T.x, T.y + 1, T.z))
	TEST_ASSERT(vent in room_area.air_vents, "the vent is not one of the room's")
	TEST_ASSERT(vent.on, "the vent starts off")
	// The trip's refill switches it on.
	vent.on = FALSE

	UNTIL(SSair.milla_tick > alarm.init_tick || world.time > deadline)
	TEST_ASSERT(SSair.milla_tick > alarm.init_tick, "MILLA did not tick")
	// Its first run watches the tile, as SSmachines would.
	alarm.process()
	TEST_ASSERT(!isnull(alarm.watched_offset), "process() did not watch the alarm's tile")
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_FILTERING, "the alarm tripped in station air")

	var/trips_before = SSair.alarm_pressure_trips
	var/datum/milla_safe/air_alarm_trip_test_write/writer = new()
	writer.invoke_async(get_area_turfs(room_area.type), TEST_TRIP_AIR_FRACTION)
	UNTIL(writer.done || world.time > deadline)
	TEST_ASSERT(writer.done, "the air write did not run")

	// MILLA takes the write in its next tick, the summary shows it after that tick, and the alarms are checked on
	// the first machinery cycle after that.
	var/bound = SSair.machinery_wait + 2 * SSair.self_wait + 2 * world.tick_lag
	var/trip_deadline = writer.ran_at + 3 SECONDS
	UNTIL(alarm.mode == AALARM_MODE_REFILL || world.time > trip_deadline)
	var/elapsed = world.time - writer.ran_at
	if(alarm.mode != AALARM_MODE_REFILL)
		TEST_FAIL("SSair did not trip the alarm within 3 s of the room's air falling to half an atmosphere")
	else if(elapsed > bound)
		TEST_FAIL("SSair tripped the alarm [elapsed] ds after the air fell, more than [bound] ds")
	if(!room_area.fire)
		TEST_FAIL("the trip did not raise the room's fire alarm")
	if(!firelock.density && firelock.operating != DOOR_CLOSING)
		TEST_FAIL("the trip did not start closing the room's firelock")
	if(!vent.on)
		TEST_FAIL("the trip did not turn on the room's vent")
	if(SSair.alarm_pressure_trips <= trips_before)
		TEST_FAIL("SSair did not count the trip")

	// The SSmachines run still trips by itself.
	if(fallback.mode != AALARM_MODE_FILTERING)
		TEST_FAIL("an alarm that never watched its tile tripped without process()")
	fallback.process()
	if(fallback.mode != AALARM_MODE_REFILL)
		TEST_FAIL("process() did not trip an alarm at half an atmosphere")

/// Sets every tile of the room to `fraction` of standard air, at `temperature`.
/datum/milla_safe/air_alarm_trip_test_write
	/// TRUE once on_run() has written the air
	var/done = FALSE
	/// world.time when the write ran
	var/ran_at

/datum/milla_safe/air_alarm_trip_test_write/on_run(list/turfs, fraction, temperature = T20C)
	for(var/turf/simulated/tile in turfs)
		if(tile.blocks_air)
			continue
		var/datum/gas_mixture/air = get_turf_air(tile)
		air.set_gas(/datum/gas/oxygen, MOLES_O2STANDARD * fraction)
		air.set_gas(/datum/gas/nitrogen, MOLES_N2STANDARD * fraction)
		air.set_temperature(temperature)
	ran_at = world.time
	done = TRUE

#undef TEST_TRIP_AIR_FRACTION
