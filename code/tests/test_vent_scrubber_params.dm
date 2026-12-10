/// Checks that `update_params()` of a vent scrubber keeps only gas typepaths in `filter_types`.
/// Guards the filtering of `scrub_list` (junk keys and false values dropped, values set to TRUE)
/// and the `/datum/gas` check of `scrub`.
/datum/unit_test/room_test/vent_scrubber_params_filter

/datum/unit_test/room_test/vent_scrubber_params_filter/Run()
	check_scrub_list()
	check_scrub_list_not_a_list()
	check_scrub_not_a_gas()

/datum/unit_test/room_test/vent_scrubber_params_filter/proc/make_vent()
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/vent = allocate(/obj/machinery/atmospherics/components/unary/vent_scrubber)
	// update_params() does nothing on an unpowered or broken vent.
	vent.stat &= ~(NOPOWER|BROKEN)
	return vent

/datum/unit_test/room_test/vent_scrubber_params_filter/proc/check_scrub_list()
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/vent = make_vent()
	var/list/junk = list(
		"/datum/gas/oxygen" = TRUE,
		"/datum/gas/plasma" = 5,
		/datum/gas/carbon_dioxide = TRUE,
		"not_a_path" = TRUE,
		"/obj/item" = TRUE,
		/obj/item/tank = TRUE,
		/datum/gas/nitrogen = FALSE,
		"/datum/gas/nitrous_oxide" = 0,
		"/datum/gas/hydrogen",
	)
	vent.update_params(list("scrub_list" = junk))

	var/list/expected = list(/datum/gas/oxygen, /datum/gas/plasma, /datum/gas/carbon_dioxide)
	for(var/key in vent.filter_types)
		if(!ispath(key, /datum/gas))
			TEST_FAIL("scrub_list left a key that is not a gas typepath in filter_types: [key]")
			continue
		if(vent.filter_types[key] != TRUE)
			TEST_FAIL("scrub_list left [key] with the value [vent.filter_types[key]] instead of TRUE")
		if(!(key in expected))
			TEST_FAIL("scrub_list added [key], which had a false value")
	for(var/gas_path in expected)
		if(!(gas_path in vent.filter_types))
			TEST_FAIL("scrub_list dropped the valid gas [gas_path]")

/datum/unit_test/room_test/vent_scrubber_params_filter/proc/check_scrub_list_not_a_list()
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/vent = make_vent()
	var/list/before = vent.filter_types.Copy()
	vent.update_params(list("scrub_list" = "/datum/gas/oxygen"))
	TEST_ASSERT(islist(vent.filter_types), "a text scrub_list replaced filter_types with [vent.filter_types]")
	TEST_ASSERT_EQUAL(length(vent.filter_types), length(before), "a text scrub_list changed filter_types")
	for(var/gas_path in before)
		TEST_ASSERT(gas_path in vent.filter_types, "a text scrub_list removed [gas_path] from filter_types")

/datum/unit_test/room_test/vent_scrubber_params_filter/proc/check_scrub_not_a_gas()
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/vent = make_vent()
	var/list/before = vent.filter_types.Copy()
	vent.update_params(list("scrub" = "/obj/item"))
	TEST_ASSERT(!(/obj/item in vent.filter_types), "scrub with a non-gas path added it to filter_types")
	TEST_ASSERT_EQUAL(length(vent.filter_types), length(before), "scrub with a non-gas path changed filter_types")
