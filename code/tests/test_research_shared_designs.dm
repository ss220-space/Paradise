/// A copy of every design per research datum held about 240 thousand lists a round, so the designs are shared;
/// what each machine has researched (`known_designs`) must stay its own.
/datum/unit_test/research_shared_designs

/datum/unit_test/research_shared_designs/Run()
	var/datum/research/first = allocate(/datum/research)
	var/datum/research/smelter/second = allocate(/datum/research/smelter)
	TEST_ASSERT_EQUAL(length(first.possible_designs), length(subtypesof(/datum/design)), "a research datum lacks some designs")
	TEST_ASSERT(first.possible_designs == second.possible_designs, "two research datums hold separate design lists")
	TEST_ASSERT(first.known_designs != second.known_designs, "two research datums share their known designs")
	TEST_ASSERT_NOTEQUAL(length(first.known_designs), length(second.known_designs), "a smelter knows the same designs as a plain research datum")
