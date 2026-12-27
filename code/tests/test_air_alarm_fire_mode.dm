// In a fire an air alarm scrubs out the fuel, siphons the hot air and refills the room. See process_fire().
// The burning room is in test_fire_fighting.dm.

/// When the Fire mode starts, what each stage does and what ends it, one process() at a time.
/datum/unit_test/room_test/air_alarm_refill/fire/mode
	var/list/room

/datum/unit_test/room_test/air_alarm_refill/fire/mode/Run()
	setup_room(1)
	setup_scrubbers(1)
	room = get_area_turfs(room_area.type)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left)
	check_trip(alarm)
	check_stages(alarm)
	check_refill(alarm)
	check_picked(alarm)
	check_neighbours(alarm)
	check_limits(alarm)
	check_two_alarms(alarm, make_alarm(run_loc_floor_top_right))
	check_lost(alarm)

/// One process() of `alarm` with this air in the room.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/run_alarm(obj/machinery/alarm/alarm, plasma, temperature, fraction = 1)
	write_gas(room, plasma, temperature, fraction)
	alarm.init_tick = SSair.milla_tick - 1
	alarm.process()

/// Back to Filtering, as if nothing happened.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/reset(obj/machinery/alarm/alarm)
	alarm.mode = AALARM_MODE_FILTERING
	alarm.apply_mode()
	room_area.firereset(alarm)

/// Checks at which heat the alarm turns Fire mode on, and what its vents, scrubbers and fire alarm do then.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_trip(obj/machinery/alarm/alarm)
	reset(alarm)
	run_alarm(alarm, 0, T0C + 180)
	check_mode(alarm, AALARM_MODE_FILTERING, "air at 180 C")
	if(room_area.fire)
		TEST_FAIL("air at 180 C raised the fire alarm")
	run_alarm(alarm, 5, 600)
	check_mode(alarm, AALARM_MODE_FIRE, "a fire")
	check_vents(FALSE, "a fire")
	check_scrubbers(TRUE, TRUE, "a fire")
	if(!room_area.fire)
		TEST_FAIL("a fire did not raise the fire alarm")
	var/obj/machinery/atmospherics/unary/vent_scrubber/scrubber = scrubbers[1]
	for(var/gas_id in list(/datum/gas/plasma, /datum/gas/hydrogen, /datum/gas/tritium))
		if(!(gas_id in scrubber.filter_types))
			TEST_FAIL("the scrubbers don't take [gas_id] in a fire")
	if(length(scrubber.filter_types) != 3)
		TEST_FAIL("the scrubbers take [length(scrubber.filter_types)] gases in a fire, not 3")

	reset(alarm)
	var/datum/tlv/temperature_tlv = alarm.TLV[TLV_TEMPERATURE]
	var/old_max2 = temperature_tlv.max2
	temperature_tlv.max2 = -1
	run_alarm(alarm, 5, 600)
	check_mode(alarm, AALARM_MODE_FILTERING, "a fire with the heat limit switched off")
	temperature_tlv.max2 = old_max2

	// A fire during an automatic refill
	write_gas(room, 0, T20C, 0.5)
	alarm.pressure_hazard()
	check_mode(alarm, AALARM_MODE_REFILL, "half an atmosphere")
	run_alarm(alarm, 5, 600)
	check_mode(alarm, AALARM_MODE_FIRE, "a fire during a refill")
	if(alarm.auto_refill || (alarm in SSair.auto_refill_alarms))
		TEST_FAIL("a fire did not end the automatic refill")

/// Walks the alarm through a fire: scrubbing while there is fuel, siphoning the hot air, then Filtering in cool air.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_stages(obj/machinery/alarm/alarm)
	reset(alarm)
	run_alarm(alarm, 5, 600)
	run_alarm(alarm, 5, 600)
	check_scrubbers(TRUE, TRUE, "a fire with fuel left")
	run_alarm(alarm, 0, 600)
	check_mode(alarm, AALARM_MODE_FIRE, "hot air without fuel")
	check_scrubbers(FALSE, TRUE, "hot air without fuel")
	check_vents(FALSE, "hot air without fuel")
	run_alarm(alarm, 0, T0C + 90)
	check_mode(alarm, AALARM_MODE_FIRE, "the siphon at 90 C")
	run_alarm(alarm, 0, T20C)
	check_mode(alarm, AALARM_MODE_FILTERING, "the siphon in cool air")
	check_scrubbers(TRUE, FALSE, "the siphon in cool air")
	check_vents(TRUE, "the siphon in cool air")

	// The fuel is gone and the air is cool already.
	run_alarm(alarm, 5, 600)
	run_alarm(alarm, 0, T20C)
	check_mode(alarm, AALARM_MODE_FILTERING, "a fire that went out by itself")

	run_alarm(alarm, 5, 600)
	run_alarm(alarm, 0, 600)
	alarm.fire_siphon_started = world.time - 2.5 MINUTES
	run_alarm(alarm, 0, 600)
	check_mode(alarm, AALARM_MODE_FIRE, "a siphon after two and a half minutes")
	alarm.fire_siphon_started = world.time - 3 MINUTES
	run_alarm(alarm, 0, 600)
	check_mode(alarm, AALARM_MODE_FILTERING, "a siphon after three minutes")

/// An emptied room is refilled although what is left in it is hot, as long as nothing burns again.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_refill(obj/machinery/alarm/alarm)
	reset(alarm)
	run_alarm(alarm, 5, 600)
	run_alarm(alarm, 0, 600)
	run_alarm(alarm, 0, 2000, 0.03)
	check_mode(alarm, AALARM_MODE_FIRE, "the siphon at 20 kPa")
	run_alarm(alarm, 0, 2000, 0.01)
	check_mode(alarm, AALARM_MODE_REFILL, "the siphon at 7 kPa")
	check_vents(TRUE, "the siphon at 7 kPa")
	run_alarm(alarm, 0, 600, 0.2)
	check_mode(alarm, AALARM_MODE_REFILL, "the refill after a fire in hot air")
	run_alarm(alarm, 5, 600, 0.3)
	check_mode(alarm, AALARM_MODE_FIRE, "a new fire during the refill")

	// Heat still blocks a refill that doesn't follow a fire.
	reset(alarm)
	write_gas(room, 0, 450, 0.3)
	alarm.pressure_hazard()
	check_mode(alarm, AALARM_MODE_OFF, "a trip in hot air")

/// Checks that a mode somebody picks, before or during a fire, stays.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_picked(obj/machinery/alarm/alarm)
	reset(alarm)
	alarm.mode = AALARM_MODE_OFF
	alarm.apply_mode()
	run_alarm(alarm, 5, 600)
	check_mode(alarm, AALARM_MODE_OFF, "a fire with Off picked")

	// Somebody picks a mode during a fire.
	reset(alarm)
	run_alarm(alarm, 5, 600)
	alarm.mode = AALARM_MODE_OFF
	alarm.apply_mode()
	run_alarm(alarm, 5, 600)
	check_mode(alarm, AALARM_MODE_OFF, "Off picked during a fire")
	if(!alarm.has_picked_mode() || alarm.fights_fire())
		TEST_FAIL("Off picked during a fire doesn't count as picked")

	// Somebody picks Fire while we siphon.
	reset(alarm)
	run_alarm(alarm, 5, 600)
	run_alarm(alarm, 0, 600)
	alarm.mode = AALARM_MODE_FIRE
	alarm.apply_mode()
	check_scrubbers(TRUE, TRUE, "Fire picked during the siphon")

	// Somebody picks Fire over a cold leak.
	alarm.mode = AALARM_MODE_FIRE
	alarm.apply_mode()
	if(!alarm.has_picked_mode())
		TEST_FAIL("Fire picked by hand doesn't count as picked")
	run_alarm(alarm, 5, T20C)
	check_mode(alarm, AALARM_MODE_FIRE, "Fire picked over a cold leak")
	check_scrubbers(TRUE, TRUE, "Fire picked over a cold leak")
	run_alarm(alarm, 0, T20C)
	check_mode(alarm, AALARM_MODE_FILTERING, "Fire picked over a leak that is gone")

/// The alarm reads the tiles next to its own too.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_neighbours(obj/machinery/alarm/alarm)
	var/list/neighbour = list(get_step(alarm, EAST))
	write_gas(room, 0, T20C)
	if(alarm.has_fuel_around() || alarm.highest_temperature_around() > T0C + 30)
		TEST_FAIL("the alarm reads a fire in station air")
	write_gas(neighbour, 0.3, T20C)
	if(!alarm.has_fuel_around())
		TEST_FAIL("the alarm doesn't see fuel on the next tile")
	write_gas(room, 0, T20C)
	write_gas(neighbour, 0, 1000)
	if(alarm.highest_temperature_around() < 600)
		TEST_FAIL("the alarm reads [alarm.highest_temperature_around()] K next to a tile at 1000 K")

/// Fuel the scrubbers can't take, and a room nothing would refill.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_limits(obj/machinery/alarm/alarm)
	reset(alarm)
	alarm.fire_started = world.time - 10 MINUTES
	run_alarm(alarm, 5, 600)
	run_alarm(alarm, 5, T20C)
	check_mode(alarm, AALARM_MODE_FIRE, "fuel left right after the trip, with an older fire")
	alarm.fire_started = world.time - 4.5 MINUTES
	run_alarm(alarm, 5, T20C)
	check_mode(alarm, AALARM_MODE_FIRE, "fuel left after four and a half minutes")
	alarm.fire_started = world.time - 5 MINUTES
	run_alarm(alarm, 5, T20C)
	check_mode(alarm, AALARM_MODE_FILTERING, "fuel left after five minutes")

	alarm.mode = AALARM_MODE_FIRE
	alarm.apply_mode()
	alarm.fire_started = world.time - 5 MINUTES
	run_alarm(alarm, 5, T20C)
	check_mode(alarm, AALARM_MODE_FIRE, "Fire picked by hand after five minutes")

	reset(alarm)
	var/datum/tlv/pressure_tlv = alarm.TLV[TLV_PRESSURE]
	var/list/old_limits = list(pressure_tlv.min1, pressure_tlv.min2)
	pressure_tlv.min1 = -1
	pressure_tlv.min2 = -1
	run_alarm(alarm, 0, 600)
	check_mode(alarm, AALARM_MODE_FILTERING, "hot air with the pressure limits off")
	run_alarm(alarm, 5, 600)
	check_mode(alarm, AALARM_MODE_FIRE, "a fire with the pressure limits off")
	run_alarm(alarm, 0, 600)
	check_mode(alarm, AALARM_MODE_FILTERING, "a fire without fuel with the pressure limits off")
	pressure_tlv.min1 = old_limits[1]
	pressure_tlv.min2 = old_limits[2]

/// An alarm that stops working while it fights a fire leaves the area filtering.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_lost(obj/machinery/alarm/alarm)
	// A refill that waits in Off over a hole.
	reset(alarm)
	alarm.pressure_hazard()
	alarm.stop_refill_try(INFINITY)
	check_vents(FALSE, "before the alarm is lost while its refill waits")
	alarm.wires.pulse(WIRE_MAIN_POWER1)
	check_mode(alarm, AALARM_MODE_FILTERING, "after the alarm was lost while its refill waited")
	check_vents(TRUE, "after the alarm was lost while its refill waited")
	alarm.shorted = FALSE

	// Fire picked by hand siphons too.
	reset(alarm)
	alarm.mode = AALARM_MODE_FIRE
	alarm.apply_mode()
	run_alarm(alarm, 0, 600)
	check_scrubbers(FALSE, TRUE, "before the alarm is lost in a picked Fire mode")
	alarm.wires.pulse(WIRE_MAIN_POWER1)
	check_mode(alarm, AALARM_MODE_FILTERING, "after the alarm was lost in a picked Fire mode")
	check_scrubbers(TRUE, FALSE, "after the alarm was lost in a picked Fire mode")
	check_vents(TRUE, "after the alarm was lost in a picked Fire mode")
	alarm.shorted = FALSE

	for(var/how in list("shorted by a pulse", "shorted by a cut", "smashed", "removed"))
		reset(alarm)
		run_alarm(alarm, 5, 600)
		run_alarm(alarm, 0, 600)
		check_scrubbers(FALSE, TRUE, "before the alarm is [how]")
		switch(how)
			if("shorted by a pulse")
				alarm.wires.pulse(WIRE_MAIN_POWER1)
			if("shorted by a cut")
				alarm.wires.cut(WIRE_MAIN_POWER1)
			if("smashed")
				alarm.obj_break()
			if("removed")
				alarms -= alarm
				room_area.firereset(alarm)
				qdel(alarm)
		check_scrubbers(TRUE, FALSE, "after the alarm was [how]")
		check_vents(TRUE, "after the alarm was [how]")
		if(how == "smashed")
			alarm.stat &= ~BROKEN
		else if(how == "shorted by a cut")
			alarm.wires.cut(WIRE_MAIN_POWER1)
		if(how != "removed")
			alarm.shorted = FALSE

/// Of two alarms of one area, one fights the fire.
/datum/unit_test/room_test/air_alarm_refill/fire/mode/proc/check_two_alarms(obj/machinery/alarm/first, obj/machinery/alarm/second)
	reset(second)
	reset(first)
	run_alarm(first, 5, 600)
	run_alarm(second, 5, 600)
	check_mode(second, AALARM_MODE_FILTERING, "the second alarm while the first fights the fire")
	write_gas(room, 0, T20C, 0.5)
	second.pressure_hazard()
	check_mode(second, AALARM_MODE_OFF, "the second alarm's trip while the first fights the fire")
	check_vents(FALSE, "the second alarm's trip while the first fights the fire")
	check_scrubbers(TRUE, TRUE, "the second alarm's trip while the first fights the fire")

	reset(second)
	reset(first)
	run_alarm(first, 5, 600)
	check_mode(first, AALARM_MODE_FIRE, "the first alarm before it loses power")
	first.stat |= NOPOWER
	run_alarm(second, 5, 600)
	check_mode(second, AALARM_MODE_FIRE, "the second alarm after the first lost power")
	first.obj_break()
	check_scrubbers(TRUE, TRUE, "the first alarm smashed while the second fights the fire")
	check_vents(FALSE, "the first alarm smashed while the second fights the fire")
	first.stat &= ~(NOPOWER|BROKEN)

	reset(first)
	reset(second)
	first.mode = AALARM_MODE_OFF
	first.apply_mode()
	run_alarm(second, 5, 600)
	check_mode(second, AALARM_MODE_FILTERING, "the second alarm with Off picked on the first")

	// Somebody picks Off on the first alarm while the second siphons.
	reset(first)
	reset(second)
	run_alarm(second, 5, 600)
	run_alarm(second, 0, 600)
	first.mode = AALARM_MODE_OFF
	first.apply_mode()
	for(var/i in 1 to 2)
		run_alarm(second, 0, i == 1 ? 600 : T20C)
		check_vents(FALSE, "Off picked on the first alarm while the second siphons")
		check_scrubbers(TRUE, FALSE, "Off picked on the first alarm while the second siphons")
	if(second.fights_fire())
		TEST_FAIL("the second alarm still fights the fire after Off was picked on the first")

	// The same after somebody picked Fire on the second alarm.
	reset(first)
	second.mode = AALARM_MODE_FIRE
	second.apply_mode()
	run_alarm(second, 0, 600)
	check_scrubbers(FALSE, TRUE, "Fire picked on the second alarm")
	first.mode = AALARM_MODE_OFF
	first.apply_mode()
	run_alarm(second, 0, T20C)
	check_vents(FALSE, "Off picked on the first alarm after Fire on the second")
	check_scrubbers(TRUE, FALSE, "Off picked on the first alarm after Fire on the second")

	// Somebody switches a vent on by hand while the second alarm fights the fire.
	reset(first)
	reset(second)
	run_alarm(second, 5, 600)
	second.locked = FALSE
	usr = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/obj/machinery/atmospherics/vent = vents[1]
	var/datum/air_alarm_refill_test_ui/ui = new
	second.ui_act("command", list("uid" = vent.UID(), "cmd" = "power_toggle"), ui, null)
	check_mode(second, AALARM_MODE_CUSTOM, "a vent switched by hand in a fire")
	if(!second.has_picked_mode() || second.fights_fire())
		TEST_FAIL("a vent switched by hand in a fire doesn't count as picked")
	reset(second)
	second.stat |= BROKEN

/// A burning room, left to its air alarm: scrubbed, siphoned, refilled and filtered again.
/datum/unit_test/room_test/air_alarm_refill/fire/room

/datum/unit_test/room_test/air_alarm_refill/fire/room/Run()
	setup_room(4)
	setup_scrubbers(4)
	var/obj/machinery/alarm/alarm = make_alarm(run_loc_floor_bottom_left, processing = TRUE)
	var/list/room = get_area_turfs(room_area.type)
	write_gas(room, 2, 700)
	var/started = world.time
	var/list/modes = list()
	while(world.time < started + 3 MINUTES)
		sleep(5)
		var/state = alarm.fire_siphon_started ? "siphon" : "[alarm.mode]"
		modes |= state
		if(alarm.mode == AALARM_MODE_FILTERING && length(modes) > 1)
			break
	var/datum/milla_safe/fire_test_read/after = read_gas(room)
	TEST_ASSERT_EQUAL(alarm.mode, AALARM_MODE_FILTERING, "the mode three minutes after the fire started")
	for(var/state in list("[AALARM_MODE_FIRE]", "siphon", "[AALARM_MODE_REFILL]"))
		if(!(state in modes))
			TEST_FAIL("the alarm went through [english_list(modes)], not through [state]")
	if(after.burning || after.hottest > T0C + 60 || after.pressure < 85)
		TEST_FAIL("the room is left with [after.burning] burning tiles, [after.hottest] K and [after.pressure] kPa")
