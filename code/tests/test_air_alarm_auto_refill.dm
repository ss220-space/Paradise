// After a low-pressure trip an air alarm refills its room by itself: Refill while the pressure rises, Off when it stops,
// and another try when something near the area seals or after two minutes. See process_auto_refill().

/// How long after its start an automatic refill over an open hole may run: six runs of the alarm's process(), two seconds apart, and some lag. It needs four or five.
#define TEST_REFILL_MAX_TRY (13 SECONDS)
/// The most a vent releases, in moles per second, rounded up.
#define TEST_REFILL_VENT_RATE 67

/// The test room, vents on a pipenet of their own, and the air alarms.
/datum/unit_test/room_test/air_alarm_refill
	abstract_type = /datum/unit_test/room_test/air_alarm_refill
	var/area/room_area
	var/datum/pipeline/net
	var/list/vents = list()
	var/list/alarms = list()
	/// Turfs the test replaced, mapped to the type to put back
	var/list/replaced = list()

/datum/unit_test/room_test/air_alarm_refill/Destroy()
	for(var/turf/changed as anything in replaced)
		changed.ChangeTurf(replaced[changed])
	replaced.Cut()
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in vents)
		vent.on = FALSE
		vent.node = null
		vent.parent = null
	vents.Cut()
	QDEL_NULL(net)
	. = ..()
	if(room_area)
		for(var/obj/machinery/alarm/alarm as anything in alarms)
			room_area.firereset(alarm)
		var/datum/milla_safe/air_alarm_trip_test_write/restore = new()
		restore.invoke_async(get_area_turfs(room_area.type), 1)
	alarms.Cut()
	room_area = null

/// Waits for the room's atmos setup and puts `vent_count` vents in it, all off, on a pipenet that stays at 303 kPa.
/datum/unit_test/room_test/air_alarm_refill/proc/setup_room(vent_count)
	var/deadline = world.time + 30 SECONDS
	// The room template re-runs setup_turfs as a sleepable MILLA callback after New().
	UNTIL(!length(SSair.sleepable_waiting_for_sync) || world.time > deadline)
	room_area = get_area(run_loc_floor_bottom_left)
	net = new
	net.air = new
	net.air.volume = 4000000
	var/moles = 303.325 * net.air.volume / (R_IDEAL_GAS_EQUATION * T20C)
	net.air.set_gas(/datum/gas/oxygen, moles * O2STANDARD)
	net.air.set_gas(/datum/gas/nitrogen, moles * N2STANDARD)
	net.air.set_temperature(T20C)
	for(var/i in 1 to vent_count)
		var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump, locate(run_loc_floor_bottom_left.x + (i - 1) * 3, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
		vent.on = FALSE
		vent.node = vent
		vent.parent = net
		net.other_airs |= vent.air_contents
		net.other_atmosmch |= vent
		vents += vent

/// An air alarm on `spot`. Unless `processing`, only the test runs it.
/datum/unit_test/room_test/air_alarm_refill/proc/make_alarm(turf/spot, processing = FALSE)
	var/obj/machinery/alarm/alarm = allocate(/obj/machinery/alarm, spot)
	if(!processing)
		STOP_PROCESSING(SSmachines, alarm)
	alarms += alarm
	return alarm

/// Sets the room's air and waits until it is written.
/datum/unit_test/room_test/air_alarm_refill/proc/write_air(fraction, temperature = T20C)
	var/datum/milla_safe/air_alarm_trip_test_write/writer = new()
	writer.invoke_async(get_area_turfs(room_area.type), fraction, temperature)
	var/deadline = world.time + 30 SECONDS
	UNTIL(writer.done || world.time > deadline)

/// Changes a turf and remembers its first type, so the test can put it back. Returns the new turf.
/datum/unit_test/room_test/air_alarm_refill/proc/replace_turf(turf/target, new_type)
	if(!(target in replaced))
		replaced[target] = target.type
	return target.ChangeTurf(new_type)

/// The wall tile next to the room's bottom left tile.
/datum/unit_test/room_test/air_alarm_refill/proc/outer_wall()
	RETURN_TYPE(/turf)
	return locate(run_loc_floor_bottom_left.x - 2, run_loc_floor_bottom_left.y - 1, run_loc_floor_bottom_left.z)

/// Returns all moles in the pipe network, its machines included.
/datum/unit_test/room_test/air_alarm_refill/proc/net_moles()
	. = net.air.total_moles()
	for(var/datum/gas_mixture/other as anything in net.other_airs)
		. += other.total_moles()

/// Fails the test, without stopping it, unless every vent's power is `expected`.
/datum/unit_test/room_test/air_alarm_refill/proc/check_vents(expected, what)
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in vents)
		if(!!vent.on != expected)
			TEST_FAIL("[what]: a vent is [vent.on ? "on" : "off"]")
			return

/// Makes the alarm's next pass its second stall in a row.
/datum/unit_test/room_test/air_alarm_refill/proc/give_up(obj/machinery/alarm/alarm)
	alarm.refill_readings = 3
	alarm.refill_stalls = 1
	alarm.refill_highest_pressure = 1000
	alarm.process_auto_refill()

/// Fails unless the alarm is in the expected mode; `what` names the case.
/datum/unit_test/room_test/air_alarm_refill/proc/check_mode(obj/machinery/alarm/alarm, expected, what)
	if(alarm.mode != expected)
		TEST_FAIL("[what]: the alarm is in mode [alarm.mode], not [expected]")

/// refill_stalled() on hand-written readings, one per pass.
/datum/unit_test/room_test/air_alarm_refill/readings

/datum/unit_test/room_test/air_alarm_refill/readings/Run()
	setup_room(0)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left)
	check_readings(alarm, list(40, 0.5, 0.5), 3, "a room emptying through a hole")
	check_readings(alarm, list(0.42, 0.436, 0.437), 3, "a try over a hole, from vacuum")
	check_readings(alarm, list(0.5, 1, 2, 0.5, 1, 2, 0.5, 1), 5, "readings that swing over a hole")
	check_readings(alarm, list(78, 20, 21.3, 22.6, 23.9), 0, "a room that lost air until its firelocks closed")
	check_readings(alarm, list(10, 12, 11, 14, 16), 0, "one low reading in a room that fills")
	check_readings(alarm, list(50, 50.4, 50.8, 51.2, 51.6), 0, "a hall that fills slowly")
	check_readings(alarm, list(0.3, 1.9, 2.6, 2.9, 3), 4, "a hall over a hole, from vacuum")
	check_readings(alarm, list(0.1, 1.4, 2.7, 4, 5.3, 6.6), 0, "a hall that fills from vacuum")
	check_readings(alarm, list(30, 40, 42, 44, 46), 0, "a room that fills slower after air from next door")
	check_waits(alarm)

/// Each try that gives up doubles the wait, up to ten minutes, and a new trip starts at two minutes again.
/datum/unit_test/room_test/air_alarm_refill/readings/proc/check_waits(obj/machinery/alarm/alarm)
	write_air(0.5)
	for(var/trip in 1 to 2)
		alarm.mode = AALARM_MODE_FILTERING
		alarm.pressure_hazard()
		for(var/minutes in list(2, 4, 8, 10, 10))
			alarm.next_refill_try = world.time
			alarm.start_refill_try()
			give_up(alarm)
			if(alarm.next_refill_try != world.time + minutes MINUTES)
				TEST_FAIL("trip [trip]: a wait of [(alarm.next_refill_try - world.time) / (1 MINUTES)] minutes, not [minutes]")

/// Fails the test unless the try gives up at reading number `expected`, 0 for never.
/datum/unit_test/room_test/air_alarm_refill/readings/proc/check_readings(obj/machinery/alarm/alarm, list/readings, expected, what)
	alarm.refill_readings = 0
	var/gave_up = 0
	for(var/i in 1 to length(readings))
		if(alarm.refill_stalled(readings[i]))
			gave_up = i
			break
	if(gave_up != expected)
		TEST_FAIL("[what]: gave up at reading [gave_up], not [expected]")

/// With real ticks: a sealed room at half an atmosphere fills up without a break, with the alarm on a vent's tile.
/datum/unit_test/room_test/air_alarm_refill/sealed

/datum/unit_test/room_test/air_alarm_refill/sealed/Run()
	setup_room(4)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left, processing = TRUE)
	var/deadline = world.time + 10 SECONDS
	UNTIL(!isnull(alarm.watched_offset) || world.time > deadline)
	TEST_ASSERT(!isnull(alarm.watched_offset), "process() did not watch the alarm's tile")
	write_air(0.5)
	deadline = world.time + 5 SECONDS
	UNTIL(alarm.mode != AALARM_MODE_FILTERING || world.time > deadline)
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_REFILL, "the mode after the trip")
	check_vents(TRUE, "after the trip")
	TEST_ASSERT(room_area.fire, "the trip did not raise the room's fire alarm")
	deadline = world.time + 60 SECONDS
	UNTIL(alarm.mode != AALARM_MODE_REFILL || world.time > deadline)
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_FILTERING, "the mode after the refill")
	var/datum/tlv/pressure_tlv = alarm.TLV[TLV_PRESSURE]
	var/turf/far = run_loc_floor_top_right
	var/datum/gas_mixture/far_air = far.get_air()
	if(far_air.return_pressure() < pressure_tlv.min1 - 2)
		TEST_FAIL("the alarm went back to Filtering with [far_air.return_pressure()] kPa at the other end of the room")
	check_vents(TRUE, "after the refill")
	if(alarm.auto_refill || (alarm in SSair.auto_refill_alarms))
		TEST_FAIL("the automatic refill did not end at normal pressure")

/// With real ticks: a hole to space, a try from vacuum over it, then the hole is closed.
/datum/unit_test/room_test/air_alarm_refill/hole

/datum/unit_test/room_test/air_alarm_refill/hole/Run()
	setup_room(4)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left, processing = TRUE)
	var/deadline = world.time + 10 SECONDS
	UNTIL(!isnull(alarm.watched_offset) || world.time > deadline)
	TEST_ASSERT(!isnull(alarm.watched_offset), "process() did not watch the alarm's tile")

	var/turf/hole = outer_wall()
	TEST_ASSERT(iswallturf(hole), "no wall next to the room's corner")
	var/moles = net_moles()
	hole = replace_turf(hole, /turf/space)
	deadline = world.time + 10 SECONDS
	UNTIL(alarm.auto_refill || world.time > deadline)
	TEST_ASSERT(alarm.auto_refill, "the breach did not trip the alarm")
	check_try(alarm, moles, "the try after the trip")

	// Nothing seals: it waits out the two minutes.
	var/wait_until = world.time + 11 SECONDS
	UNTIL(alarm.mode != AALARM_MODE_OFF || world.time > wait_until)
	check_mode(alarm, AALARM_MODE_OFF, "11 s after it gave up, over the hole")
	var/left = alarm.next_refill_try - world.time
	if(left < 100 SECONDS || left > 2 MINUTES)
		TEST_FAIL("11 s after it gave up, the next try is in [left] ds")

	// Those two minutes are over.
	moles = net_moles()
	alarm.next_refill_try = world.time
	deadline = world.time + 5 SECONDS
	UNTIL(alarm.mode == AALARM_MODE_REFILL || world.time > deadline)
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_REFILL, "the mode after two minutes")
	check_try(alarm, moles, "the try after two minutes")

	hole.ChangeTurf(replaced[hole])
	deadline = world.time + 15 SECONDS
	UNTIL(alarm.mode == AALARM_MODE_REFILL || world.time > deadline)
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_REFILL, "the mode after the hole was closed")
	check_vents(TRUE, "after the hole was closed")
	wait_until = world.time + 11 SECONDS
	UNTIL(alarm.mode != AALARM_MODE_REFILL || world.time > wait_until)
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_REFILL, "the mode 11 s into refilling the closed room")
	var/turf/far = run_loc_floor_top_right
	var/datum/gas_mixture/far_air = far.get_air()
	if(far_air.return_pressure() < 20)
		TEST_FAIL("the closed room is at [far_air.return_pressure()] kPa after 11 s")
	write_air(0.95)
	deadline = world.time + 10 SECONDS
	UNTIL(alarm.mode != AALARM_MODE_REFILL || world.time > deadline)
	check_mode(alarm, AALARM_MODE_FILTERING, "with the closed room full again")

/// Waits for the end of a running try and checks how long it took and what it cost.
/datum/unit_test/room_test/air_alarm_refill/hole/proc/check_try(obj/machinery/alarm/alarm, moles_before, what)
	var/started = alarm.refill_started
	UNTIL(alarm.mode == AALARM_MODE_OFF || world.time > started + 20 SECONDS)
	var/took = world.time - started
	check_mode(alarm, AALARM_MODE_OFF, what)
	if(took > TEST_REFILL_MAX_TRY)
		TEST_FAIL("[what] took [took] ds, more than [TEST_REFILL_MAX_TRY]")
	check_vents(FALSE, what)
	var/lost = moles_before - net_moles()
	var/most = length(vents) * TEST_REFILL_VENT_RATE * TEST_REFILL_MAX_TRY / (1 SECONDS)
	if(lost > most)
		TEST_FAIL("[what] took [lost] mol out of the pipenet, more than [most]")

/// What seals a room brings the next try forward, in the area and next to it, and no sooner than the cooldown allows.
/datum/unit_test/room_test/air_alarm_refill/connectivity
	var/obj/machinery/alarm/alarm

/datum/unit_test/room_test/air_alarm_refill/connectivity/Destroy()
	. = ..()
	alarm = null

/datum/unit_test/room_test/air_alarm_refill/connectivity/Run()
	setup_room(0)
	alarm = make_alarm(run_loc_floor_bottom_left)
	write_air(0.5)
	alarm.pressure_hazard()
	TEST_ASSERT(alarm in SSair.auto_refill_alarms, "the tripped alarm is not on SSair's list")
	alarm.stop_refill_try(world.time + 2 MINUTES)

	var/turf/spot = run_loc_floor_top_right
	var/turf/outside = locate(outer_wall().x - 1, outer_wall().y, outer_wall().z)
	TEST_ASSERT(isspaceturf(outside), "the tile outside the room's wall is [outside.type]")
	TEST_ASSERT(outside.loc != room_area, "the tile outside the room's wall is in the room's area")

	set_waiting()
	replace_turf(spot, /turf/simulated/wall)
	check_brought_forward("a wall")
	spot.ChangeTurf(replaced[spot])

	set_waiting()
	replace_turf(outside, /turf/simulated/floor/plating)
	check_brought_forward("plating over space next to the area")

	set_waiting()
	allocate(/obj/structure/foamedmetal, spot)
	check_brought_forward("metal foam")

	set_waiting()
	allocate(/obj/structure/inflatable, spot)
	check_brought_forward("an inflatable")

	var/list/door_types = list(/obj/machinery/door/firedoor, /obj/machinery/door/airlock)
	for(var/i in 1 to length(door_types))
		var/door_type = door_types[i]
		var/obj/machinery/door/door = allocate(door_type, locate(spot.x - 2 * i, spot.y, spot.z))
		if(door.density)
			door.open(TRUE)
			var/deadline = world.time + 5 SECONDS
			UNTIL((!door.density && !door.operating) || world.time > deadline)
		TEST_ASSERT(!door.density, "[door_type] did not open")
		set_waiting()
		INVOKE_ASYNC(door, TYPE_PROC_REF(/obj/machinery/door, close), TRUE)
		var/close_deadline = world.time + 5 SECONDS
		UNTIL((door.density && !door.operating) || world.time > close_deadline)
		TEST_ASSERT(door.density, "[door_type] did not close")
		check_brought_forward("a closing [door_type]")

	set_waiting()
	var/turf/away = locate(outside.x - 2, outside.y, outside.z)
	away.recalculate_atmos_connectivity()
	if(alarm.next_refill_try != INFINITY)
		TEST_FAIL("a change two tiles outside the area brought the next try forward")

	// During the cooldown
	set_waiting()
	alarm.refill_started = world.time
	spot.recalculate_atmos_connectivity()
	TEST_ASSERT_EQUAL(alarm.next_refill_try, alarm.refill_started + 10 SECONDS, "the next try after a change during the cooldown")

	// A change during a try counts for the wait after it.
	alarm.mode = AALARM_MODE_REFILL
	alarm.stop_refill_try(world.time + 2 MINUTES)
	TEST_ASSERT_EQUAL(alarm.next_refill_try, alarm.refill_started + 10 SECONDS, "the next try after a change during the last one")

/// Puts the alarm into the wait after a refill try, with no next try planned.
/datum/unit_test/room_test/air_alarm_refill/connectivity/proc/set_waiting()
	alarm.next_refill_try = INFINITY
	alarm.refill_started = world.time - 1 MINUTES

/// Fails unless the next refill try is due now; `what` names the change that should have caused it.
/datum/unit_test/room_test/air_alarm_refill/connectivity/proc/check_brought_forward(what)
	if(alarm.next_refill_try > world.time)
		TEST_FAIL("[what] did not bring the next try forward")

/// Everyone who can pick a mode ends the automatic refill, and an Off they picked stays.
/datum/unit_test/room_test/air_alarm_refill/picked_mode

/// Stands in for the tgui window ui_act() checks.
/datum/air_alarm_refill_test_ui
	var/status = UI_INTERACTIVE

/datum/unit_test/room_test/air_alarm_refill/picked_mode/Run()
	setup_room(1)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left)
	alarm.locked = FALSE
	write_air(0.5)
	var/datum/air_alarm_refill_test_ui/ui = new
	var/obj/machinery/atmospherics/vent = vents[1]
	usr = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)

	for(var/during_try in list(TRUE, FALSE))
		var/state = during_try ? "during a try" : "between tries"
		trip(alarm, during_try)
		alarm.ui_act("mode", list("mode" = AALARM_MODE_OFF), ui, null)
		check_ended(alarm, AALARM_MODE_OFF, "Off picked [state]")
		alarm.next_refill_try = 0
		for(var/i in 1 to 4)
			alarm.init_tick = SSair.milla_tick - 1
			alarm.process()
		check_mode(alarm, AALARM_MODE_OFF, "after Off was picked [state] and the next try's time passed")
		check_vents(FALSE, "after Off was picked [state] and the next try's time passed")

		trip(alarm, during_try)
		alarm.ui_act("command", list("uid" = vent.UID(), "cmd" = "power_toggle"), ui, null)
		check_ended(alarm, AALARM_MODE_CUSTOM, "a vent switched by hand [state]")

		trip(alarm, during_try)
		alarm.ui_act("preset", list("preset" = alarm.preset), ui, null)
		check_ended(alarm, AALARM_MODE_CYCLE, "a preset picked [state]")

		trip(alarm, during_try)
		alarm.wires.pulse(WIRE_SIPHON)
		check_ended(alarm, AALARM_MODE_FILTERING, "the siphon wire pulsed [state]")

		trip(alarm, during_try)
		alarm.wires.cut(WIRE_SIPHON)
		check_ended(alarm, AALARM_MODE_PANIC, "the siphon wire cut [state]")
		alarm.wires.cut(WIRE_SIPHON)

/// Trips the alarm on low pressure. Leaves it in the middle of a refill try, or in the wait after one when `during_try` is FALSE.
/datum/unit_test/room_test/air_alarm_refill/picked_mode/proc/trip(obj/machinery/alarm/alarm, during_try)
	alarm.pressure_hazard()
	if(!during_try)
		alarm.stop_refill_try(world.time + 2 MINUTES)
	if(!alarm.auto_refill)
		TEST_FAIL("the trip did not start an automatic refill")

/// Fails unless the alarm is in the expected mode and its automatic refill is over; `what` names the cause.
/datum/unit_test/room_test/air_alarm_refill/picked_mode/proc/check_ended(obj/machinery/alarm/alarm, expected_mode, what)
	check_mode(alarm, expected_mode, what)
	if(alarm.auto_refill || (alarm in SSair.auto_refill_alarms))
		TEST_FAIL("[what] did not end the automatic refill")

/// Two alarms of one area share its vents.
/datum/unit_test/room_test/air_alarm_refill/two_alarms

/datum/unit_test/room_test/air_alarm_refill/two_alarms/Run()
	setup_room(2)
	var/obj/machinery/alarm/first = make_alarm(run_loc_floor_bottom_left)
	var/obj/machinery/alarm/second = make_alarm(run_loc_floor_top_right)
	write_air(0.5)

	first.pressure_hazard()
	second.pressure_hazard()
	check_mode(first, AALARM_MODE_REFILL, "the first alarm's trip")
	check_mode(second, AALARM_MODE_REFILL, "the second alarm's trip")
	give_up(first)
	check_mode(first, AALARM_MODE_OFF, "the first alarm gave up")
	check_vents(TRUE, "the first alarm gave up while the second still refills")
	give_up(second)
	check_mode(second, AALARM_MODE_OFF, "the second alarm gave up")
	check_vents(FALSE, "both alarms gave up")

	// An unpowered alarm can't stop the vents, so it doesn't keep them either.
	first.start_refill_try()
	second.start_refill_try()
	second.stat |= NOPOWER
	give_up(first)
	check_vents(FALSE, "the first alarm gave up while the second has no power")
	second.stat &= ~NOPOWER

	// One finishes while the other waits behind its hole.
	first.start_refill_try()
	second.start_refill_try()
	give_up(first)
	write_air(1)
	second.process_auto_refill()
	check_mode(second, AALARM_MODE_REFILL, "the second alarm's first reading")
	second.process_auto_refill()
	check_mode(second, AALARM_MODE_FILTERING, "the second alarm at normal pressure")
	check_vents(FALSE, "the second alarm finished while the first waits")
	first.next_refill_try = world.time
	for(var/i in 1 to 3)
		var/mode_before = first.mode
		first.process_auto_refill()
		if(i == 1)
			check_mode(first, AALARM_MODE_REFILL, "the first alarm's next try")
		if(mode_before == AALARM_MODE_OFF && first.mode == AALARM_MODE_FILTERING)
			TEST_FAIL("one pass switched the mode twice")
	check_mode(first, AALARM_MODE_FILTERING, "the first alarm at normal pressure")
	check_vents(TRUE, "both alarms finished")

	// Somebody turns the first one off while the second refills.
	write_air(0.5)
	second.pressure_hazard()
	first.mode = AALARM_MODE_OFF
	first.apply_mode()
	for(var/i in 1 to 4)
		second.next_refill_try = 0
		second.process_auto_refill()
		check_mode(second, AALARM_MODE_OFF, "the second alarm after the first was turned off")
	check_vents(FALSE, "the first alarm was turned off by hand")

	// A smashed alarm no longer counts as somebody's pick.
	first.stat |= BROKEN
	second.next_refill_try = 0
	second.process_auto_refill()
	check_mode(second, AALARM_MODE_REFILL, "the second alarm after the first was smashed")
	first.stat &= ~BROKEN

	// The vents somebody's Refill keeps on stay on when the other alarm trips.
	first.mode = AALARM_MODE_REFILL
	first.apply_mode()
	second.end_auto_refill()
	second.pressure_hazard()
	check_mode(second, AALARM_MODE_OFF, "the second alarm's trip during a refill somebody started")
	check_vents(TRUE, "the second alarm tripped during a refill somebody started")

/// Of three alarms one gives up and one finishes: the vents stay on for the third until it gives up too.
/datum/unit_test/room_test/air_alarm_refill/three_alarms

/datum/unit_test/room_test/air_alarm_refill/three_alarms/Run()
	setup_room(2)
	var/obj/machinery/alarm/first = make_alarm(run_loc_floor_bottom_left)
	var/obj/machinery/alarm/second = make_alarm(run_loc_floor_top_right)
	var/obj/machinery/alarm/third = make_alarm(locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y + 3, run_loc_floor_bottom_left.z))
	write_air(0.5)
	first.pressure_hazard()
	second.pressure_hazard()
	third.pressure_hazard()
	give_up(first)
	third.process_auto_refill()
	write_air(1)
	second.process_auto_refill()
	second.process_auto_refill()
	check_mode(first, AALARM_MODE_OFF, "the alarm that gave up")
	check_mode(second, AALARM_MODE_FILTERING, "the alarm at normal pressure")
	check_mode(third, AALARM_MODE_REFILL, "the third alarm")
	check_vents(TRUE, "one alarm gave up and one finished while the third still refills")
	give_up(third)
	check_vents(FALSE, "the third alarm gave up")

/// Heat, a vent on the alarm's tile, a moved alarm and a deleted one.
/datum/unit_test/room_test/air_alarm_refill/conditions

/datum/unit_test/room_test/air_alarm_refill/conditions/Run()
	setup_room(1)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left)

	write_air(0.4, 500)
	alarm.pressure_hazard()
	check_mode(alarm, AALARM_MODE_OFF, "a trip in hot air")
	check_vents(FALSE, "a trip in hot air")
	alarm.next_refill_try = 0
	alarm.process_auto_refill()
	check_mode(alarm, AALARM_MODE_OFF, "a due try in hot air")
	write_air(0.5)
	alarm.process_auto_refill()
	check_mode(alarm, AALARM_MODE_REFILL, "a due try after the air cooled down")
	check_vents(TRUE, "a due try after the air cooled down")
	write_air(0.4, 500)
	alarm.process_auto_refill()
	check_mode(alarm, AALARM_MODE_OFF, "a try whose air got hot")
	check_vents(FALSE, "a try whose air got hot")
	var/datum/tlv/temperature_tlv = alarm.TLV[TLV_TEMPERATURE]
	var/old_max2 = temperature_tlv.max2
	temperature_tlv.max2 = -1
	alarm.next_refill_try = 0
	alarm.process_auto_refill()
	check_mode(alarm, AALARM_MODE_REFILL, "a due try in hot air with the heat limit switched off")
	temperature_tlv.max2 = old_max2
	alarm.process_auto_refill()
	check_mode(alarm, AALARM_MODE_OFF, "a try in hot air with the heat limit back")
	write_air(0.5, 100)
	alarm.next_refill_try = 0
	alarm.process_auto_refill()
	check_mode(alarm, AALARM_MODE_REFILL, "a due try in cold air")

	write_air(0.5)
	var/datum/milla_safe/air_alarm_refill_test_spike/spike = new()
	spike.invoke_async(alarm)
	var/deadline = world.time + 30 SECONDS
	UNTIL(spike.done || world.time > deadline)
	TEST_ASSERT(spike.done, "the spike did not run")
	if(spike.own_pressure < 90 || spike.reading > 60)
		TEST_FAIL("with [spike.own_pressure] kPa on its own tile and half an atmosphere around, the alarm reads [spike.reading] kPa")

	// The old tile's readings don't count on the new one.
	alarm.init_tick = SSair.milla_tick - 1
	alarm.process()
	alarm.refill_readings = 3
	alarm.refill_stalls = 1
	alarm.refill_highest_pressure = 1000
	alarm.forceMove(run_loc_floor_top_right)
	alarm.stat &= ~NOPOWER
	alarm.process()
	check_mode(alarm, AALARM_MODE_REFILL, "a moved alarm")
	TEST_ASSERT_EQUAL(alarm.refill_readings, 1, "a moved alarm's readings")

	TEST_ASSERT(alarm in SSair.auto_refill_alarms, "the refilling alarm is not on SSair's list")
	qdel(alarm)
	if(alarm.auto_refill || (alarm in SSair.auto_refill_alarms))
		TEST_FAIL("Destroy() left the alarm on SSair's list")

/// Puts one atmosphere on the alarm's tile and takes the alarm's reading before the air spreads.
/datum/milla_safe/air_alarm_refill_test_spike
	var/done = FALSE
	var/own_pressure
	var/reading

/datum/milla_safe/air_alarm_refill_test_spike/on_run(obj/machinery/alarm/alarm)
	var/turf/location = get_turf(alarm)
	var/datum/gas_mixture/air = get_turf_air(location)
	air.set_gas(/datum/gas/oxygen, MOLES_O2STANDARD)
	air.set_gas(/datum/gas/nitrogen, MOLES_N2STANDARD)
	own_pressure = air.return_pressure()
	reading = alarm.lowest_pressure_around()
	done = TRUE

#undef TEST_REFILL_MAX_TRY
#undef TEST_REFILL_VENT_RATE
