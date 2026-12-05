/// Checks that research datums share one set of designs instead of making their own, and still keep their own known designs.
/datum/unit_test/research_shared_designs

/datum/unit_test/research_shared_designs/Run()
	var/datum/research/first = new
	var/datum/research/smelter/second = new
	TEST_ASSERT_EQUAL(length(first.possible_designs), length(subtypesof(/datum/design)), "a research datum lacks some designs")
	TEST_ASSERT(first.possible_designs == second.possible_designs, "two research datums hold separate design lists")
	TEST_ASSERT(first.known_designs != second.known_designs, "two research datums share their known designs")
	TEST_ASSERT_NOTEQUAL(length(first.known_designs), length(second.known_designs), "a smelter knows the same designs as a plain research datum")
	qdel(first)
	qdel(second)
