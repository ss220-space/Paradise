/// A scrubber only queues a MILLA callback for filtered gas above MINIMUM_MOLE_COUNT, as on master220.
/// Without the threshold, trace CO2 from breathing sent most station scrubbers into MILLA every tick.
/datum/unit_test/vent_scrubber_threshold

/datum/unit_test/vent_scrubber_threshold/Run()
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/vent = allocate(/obj/machinery/atmospherics/components/unary/vent_scrubber)
	vent.scrubbing = TRUE
	vent.filter_types = list(/datum/gas/carbon_dioxide = TRUE)

	var/datum/gas_mixture/air = new()
	air.set_gas(/datum/gas/oxygen, 21)
	air.set_gas(/datum/gas/nitrogen, 79)
	TEST_ASSERT(!vent.should_scrub(air), "scrubs air with no filtered gas")

	air.set_gas(/datum/gas/carbon_dioxide, MINIMUM_MOLE_COUNT / 2)
	TEST_ASSERT(!vent.should_scrub(air), "scrubs filtered gas below MINIMUM_MOLE_COUNT")

	air.set_gas(/datum/gas/carbon_dioxide, MINIMUM_MOLE_COUNT)
	TEST_ASSERT(!vent.should_scrub(air), "scrubs filtered gas at exactly MINIMUM_MOLE_COUNT")

	air.set_gas(/datum/gas/carbon_dioxide, MINIMUM_MOLE_COUNT * 2)
	TEST_ASSERT(vent.should_scrub(air), "does not scrub filtered gas above MINIMUM_MOLE_COUNT")

	vent.scrubbing = FALSE
	TEST_ASSERT(!vent.should_scrub(air), "scrubs while set to siphon")
