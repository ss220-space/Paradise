/// Checks that a gas mixture makes no `reaction_results` list until it reacts, and that the gas analyzer's
/// parser lists no reactions for such a mixture and lists the recorded ones once there are some.
/// Every turf and pipe holds a mixture, so an empty list per mixture costs memory for nothing.
/datum/unit_test/gas_reaction_results_lazy

/datum/unit_test/gas_reaction_results_lazy/Run()
	var/datum/gas_mixture/air = new(CELL_VOLUME)
	air.set_gas(/datum/gas/oxygen, 21)
	air.set_gas(/datum/gas/nitrogen, 78)
	TEST_ASSERT_NULL(air.reaction_results, "a new gas mixture already holds a reaction_results list")

	var/list/parsed = gas_mixture_parser(air, "test")
	TEST_ASSERT_EQUAL(length(parsed["reactions"]), 0, "the parser lists reactions for a mixture that never reacted")

	air.reaction_results = list((/datum/gas_reaction/standard) = 5)
	parsed = gas_mixture_parser(air, "test")
	TEST_ASSERT_EQUAL(length(parsed["reactions"]), 1, "the parser drops a recorded reaction")
	var/list/row = parsed["reactions"][1]
	TEST_ASSERT_EQUAL(row[3], 5, "the parser reports the wrong amount for a recorded reaction")
	qdel(air)
