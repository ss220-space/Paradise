/// An outlet injector with a pressure bound injects only under it.
/datum/unit_test/room_test/outlet_injector_bound

/datum/unit_test/room_test/outlet_injector_bound/Run()
	var/obj/machinery/atmospherics/unary/outlet_injector/injector = allocate(/obj/machinery/atmospherics/unary/outlet_injector, run_loc_floor_bottom_left)
	var/datum/pipeline/net = new
	injector.parent = net
	injector.on = TRUE
	injector.air_contents.set_gas(/datum/gas/nitrogen, 100)
	injector.air_contents.set_temperature(T20C)
	var/datum/gas_mixture/room_air = run_loc_floor_bottom_left.get_air()
	var/room_pressure = room_air.return_pressure()

	injector.external_pressure_bound = room_pressure - 1
	injector.process_atmos()
	var/kept = injector.air_contents.total_moles()
	injector.external_pressure_bound = room_pressure + 1
	injector.process_atmos()
	var/kept_under = injector.air_contents.total_moles()
	injector.on = FALSE
	injector.parent = null
	qdel(net)

	TEST_ASSERT(room_pressure > 1, "the test room has no air")
	TEST_ASSERT_EQUAL(kept, 100, "Moles left in an injector whose tile is over its bound")
	TEST_ASSERT(kept_under < 100, "an injector whose tile is under its bound kept its gas")
