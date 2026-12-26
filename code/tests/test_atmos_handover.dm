/// The handover note skips faults whose machine is missing and does not list them.
/datum/unit_test/room_test/atmos_handover_missing_machine

/datum/unit_test/room_test/atmos_handover_missing_machine/Run()
	var/obj/item/paper/atmos_handover/note = allocate(/obj/item/paper/atmos_handover)
	var/list/obj/effect/landmark/atmos_fault/faults = list()
	for(var/fault_type in subtypesof(/obj/effect/landmark/atmos_fault))
		faults += allocate(fault_type)
	var/obj/machinery/atmospherics/binary/pump/on/second_line/pump = allocate(/obj/machinery/atmospherics/binary/pump/on/second_line)

	var/list/obj/effect/landmark/atmos_fault/applied = note.apply_faults(faults)
	TEST_ASSERT_EQUAL(length(applied), 1, "faults applied with one machine")
	TEST_ASSERT(pump.target_pressure != MAX_OUTPUT_PRESSURE, "the pump was left in order")
	note.write_note(applied)
	for(var/obj/effect/landmark/atmos_fault/fault as anything in faults)
		var/listed = !!findtext(note.info, fault.note)
		TEST_ASSERT_EQUAL(listed, istype(fault, /obj/effect/landmark/atmos_fault/wrong_pressure), "[fault.type] on the note")

/// The handover note takes only one fault of a kind.
/datum/unit_test/room_test/atmos_handover_one_of_a_kind

/datum/unit_test/room_test/atmos_handover_one_of_a_kind/Run()
	var/obj/item/paper/atmos_handover/note = allocate(/obj/item/paper/atmos_handover)
	var/list/obj/effect/landmark/atmos_fault/faults = list()
	for(var/turf/place as anything in list(run_loc_floor_bottom_left, run_loc_floor_top_right))
		faults += allocate(/obj/effect/landmark/atmos_fault/closed_valve, place)
		allocate(/obj/machinery/atmospherics/binary/valve/open/second_line, place)
	TEST_ASSERT_EQUAL(length(note.apply_faults(faults)), 1, "faults of one kind applied")

/// The handover note leaves two faults when more are possible.
/datum/unit_test/room_test/atmos_handover_two_faults

/datum/unit_test/room_test/atmos_handover_two_faults/Run()
	var/obj/item/paper/atmos_handover/note = allocate(/obj/item/paper/atmos_handover)
	var/list/obj/effect/landmark/atmos_fault/faults = list(
		allocate(/obj/effect/landmark/atmos_fault/closed_valve),
		allocate(/obj/effect/landmark/atmos_fault/wrong_pressure),
		allocate(/obj/effect/landmark/atmos_fault/wrong_filter),
	)
	allocate(/obj/machinery/atmospherics/binary/valve/open/second_line)
	allocate(/obj/machinery/atmospherics/binary/pump/on/second_line)
	allocate(/obj/machinery/atmospherics/trinary/filter/co2)
	TEST_ASSERT_EQUAL(length(note.apply_faults(faults)), 2, "faults applied with three possible")

/// A loose pipe of the second line is not the station's own pipe under the floor of the same tile.
/datum/unit_test/room_test/atmos_handover_pipe_under_floor

/datum/unit_test/room_test/atmos_handover_pipe_under_floor/Run()
	var/obj/machinery/atmospherics/pipe/simple/hidden/supply/station_pipe = allocate(/obj/machinery/atmospherics/pipe/simple/hidden/supply)
	var/obj/effect/landmark/atmos_fault/loose_pipe/fault = allocate(/obj/effect/landmark/atmos_fault/loose_pipe)
	TEST_ASSERT(!fault.apply(), "a pipe under the floor was unwrenched")
	TEST_ASSERT(!QDELETED(station_pipe), "the pipe under the floor is gone")

/// An empty reserve tank is not filled again from the pipes past an open valve.
/datum/unit_test/room_test/pipenet_split/atmos_handover_empty_tank

/datum/unit_test/room_test/pipenet_split/atmos_handover_empty_tank/Run()
	var/obj/machinery/atmospherics/unary/tank/nitrogen/tank = place(/obj/machinery/atmospherics/unary/tank/nitrogen, 2, 1, NORTH)
	place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 2)
	place(/obj/machinery/atmospherics/binary/valve/open/second_line, 2, 3, NORTH)
	var/obj/machinery/atmospherics/pipe/far_pipe = place(/obj/machinery/atmospherics/pipe/simple/visible, 2, 4)
	link_placed()
	build_placed()
	tank.parent.reconcile_air()
	var/datum/pipeline/far_net = net(far_pipe)
	TEST_ASSERT(far_net.air.total_moles() > 1, "the tank does not reach the pipe past the valve")

	var/obj/effect/landmark/atmos_fault/empty_tank/fault = allocate(/obj/effect/landmark/atmos_fault/empty_tank, get_turf(tank))
	TEST_ASSERT(fault.apply(), "the tank was not emptied")
	tank.parent.reconcile_air()
	TEST_ASSERT_EQUAL(tank.air_contents.total_moles(), 0, "gas that came back into the tank")

/// No mode of the room's air alarm changes the vents of a gas tank with a console, and unlinking one gives it back to the alarm.
/datum/unit_test/room_test/atmos_tank_vents_ignore_alarm

/datum/unit_test/room_test/atmos_tank_vents_ignore_alarm/Run()
	var/list/obj/machinery/atmospherics/unary/vent_pump/vents = list()
	var/obj/machinery/computer/general_air_control/large_tank_control/console = allocate(/obj/machinery/computer/general_air_control/large_tank_control)
	console.input_tag = "atmos_tank_test_in"
	console.output_tag = "atmos_tank_test_out"
	console.second_output_tag = "atmos_tank_test_second_out"
	for(var/tag in list(console.input_tag, console.output_tag, console.second_output_tag))
		var/obj/machinery/atmospherics/unary/vent_pump/vent = allocate(/obj/machinery/atmospherics/unary/vent_pump)
		vent.id_tag = tag
		register_id(tag, vent, GLOB.pumps_by_tag)
		vent.pressure_checks = ONLY_CHECK_INT_PRESSURE
		vents += vent
	var/obj/machinery/atmospherics/unary/vent_pump/room_vent = allocate(/obj/machinery/atmospherics/unary/vent_pump)
	console.initial_linkage()

	var/obj/machinery/alarm/alarm = allocate(/obj/machinery/alarm)
	for(var/mode in AALARM_MODE_FILTERING to AALARM_MODE_FIRE)
		alarm.mode = mode
		for(var/on_before in list(FALSE, TRUE))
			for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in vents)
				vent.on = on_before
			alarm.apply_mode()
			for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in vents)
				if(vent.on != on_before || vent.pressure_checks != ONLY_CHECK_INT_PRESSURE)
					TEST_FAIL("alarm mode [mode] changed the tank vent [vent.id_tag]")

	alarm.mode = AALARM_MODE_REFILL
	alarm.apply_mode()
	TEST_ASSERT(room_vent.on, "the alarm did not turn on the room's own vent")
	console.unlink_output()
	var/obj/machinery/atmospherics/unary/vent_pump/unlinked = vents[2]
	unlinked.on = FALSE
	alarm.apply_mode()
	TEST_ASSERT(unlinked.on, "the alarm did not get an unlinked vent back")
	for(var/obj/machinery/atmospherics/unary/vent_pump/vent as anything in list(unlinked, room_vent))
		console.link_output(vent)
	TEST_ASSERT(!unlinked.serves_tank && room_vent.serves_tank, "a replaced outlet still serves the tank instead of the new one")
	var/obj/machinery/atmospherics/unary/vent_pump/first_inlet = vents[1]
	console.link_input(unlinked)
	TEST_ASSERT(!first_inlet.serves_tank && unlinked.serves_tank, "a replaced inlet still serves the tank instead of the new one")
	console.link_input(allocate(/obj/machinery/atmospherics/unary/outlet_injector))
	if(unlinked.serves_tank)
		TEST_FAIL("an inlet replaced by an injector still serves the tank")
	var/obj/machinery/atmospherics/unary/vent_pump/second_outlet = vents[3]
	console.link_output(second_outlet)
	console.unlink_output()
	if(!second_outlet.serves_tank)
		TEST_FAIL("the second outlet stopped serving the tank when its other link was removed")
	console.link_input(second_outlet)
	console.unlink_input()
	if(!second_outlet.serves_tank)
		TEST_FAIL("the second outlet stopped serving the tank when its link as the inlet was removed")
