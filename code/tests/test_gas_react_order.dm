/// Checks that `/datum/gas_mixture/proc/react` gives the same air as the list-building algorithm kept below in `reference_react`, reaction order included.
/datum/unit_test/gas_react_order

/datum/unit_test/gas_react_order/Run()
	// Each case: temperature, then the gases in the order they are added to the mix.
	var/list/cases = list(
		"empty" = list(T20C, list()),
		"nitrogen only" = list(T20C, list(/datum/gas/nitrogen = 100)),
		"air" = list(T20C, list(/datum/gas/oxygen = 22, /datum/gas/nitrogen = 82)),
		"cold fuel" = list(300, list(/datum/gas/oxygen = 50, /datum/gas/plasma = 50, /datum/gas/hydrogen = 50, /datum/gas/tritium = 50)),
		"plasma fire" = list(1000, list(/datum/gas/oxygen = 50, /datum/gas/plasma = 50)),
		"hydrogen and tritium fire" = list(1200, list(/datum/gas/oxygen = 100, /datum/gas/hydrogen = 30, /datum/gas/tritium = 30)),
		"hot nitrous oxide" = list(1500, list(/datum/gas/nitrous_oxide = 100)),
		"hypernoblium" = list(1000, list(/datum/gas/oxygen = 50, /datum/gas/plasma = 50, /datum/gas/hypernoblium = 10)),
		"oxygen made mid-call" = list(1500, list(/datum/gas/nitrous_oxide = 100, /datum/gas/plasma = 100)),
		"bz before tritium" = list(1600, list(/datum/gas/bz = 10, /datum/gas/tritium = 50, /datum/gas/nitrogen = 50, /datum/gas/plasma = 50, /datum/gas/carbon_dioxide = 50)),
		"tritium before bz" = list(1600, list(/datum/gas/tritium = 50, /datum/gas/bz = 10, /datum/gas/nitrogen = 50, /datum/gas/plasma = 50, /datum/gas/carbon_dioxide = 50)),
		"later group of an earlier gas" = list(1600, list(/datum/gas/nitrous_oxide = 100, /datum/gas/tritium = 50, /datum/gas/nitrogen = 50, /datum/gas/bz = 10)),
		"halon before the fire" = list(1000, list(/datum/gas/oxygen = 50, /datum/gas/plasma = 50, /datum/gas/halon = 10)),
	)

	var/list/results = list()
	var/list/mismatches = list()
	for(var/name, case_data in cases)
		var/datum/gas_mixture/expected = make_mix(case_data[1], case_data[2])
		var/list/expected_results = expected.reaction_results
		var/expected_text = describe_mix(expected, reference_react(expected), expected.reaction_results != expected_results)

		var/datum/gas_mixture/actual = make_mix(case_data[1], case_data[2])
		var/list/actual_results = actual.reaction_results
		var/actual_text = describe_mix(actual, actual.react(), actual.reaction_results != actual_results)

		if(actual_text != expected_text)
			mismatches += "[name] mix: expected [expected_text]; got [actual_text]"
		results[name] = actual
	if(length(mismatches))
		TEST_FAIL("air after react() differs from the reference:\n[jointext(mismatches, "\n")]")
		return

	// The cases below only count if they exercise what they are named after.
	var/datum/gas_mixture/fire = results["plasma fire"]
	TEST_ASSERT(fire.reaction_results[/datum/gas_reaction/standard/plasmafire], "plasma burned in the plasma fire mix")
	var/datum/gas_mixture/halon_fire = results["halon before the fire"]
	TEST_ASSERT(halon_fire.reaction_results[/datum/gas_reaction/standard/halon_o2removal], "halon removed oxygen in the halon mix")
	var/datum/gas_mixture/made_oxygen = results["oxygen made mid-call"]
	TEST_ASSERT(made_oxygen.moles[/datum/gas/oxygen] > 0, "nitrous oxide decomposed into oxygen")
	TEST_ASSERT_NULL(made_oxygen.reaction_results[/datum/gas_reaction/standard/plasmafire], "plasma fire on oxygen that appeared during the call")
	var/datum/gas_mixture/bz_first = results["bz before tritium"]
	var/datum/gas_mixture/tritium_first = results["tritium before bz"]
	TEST_ASSERT(bz_first.reaction_results[/datum/gas_reaction/standard/freonformation] && bz_first.reaction_results[/datum/gas_reaction/standard/nitrium_formation], "freon and nitrium formed in the same priority group")
	TEST_ASSERT_NOTEQUAL(describe_gases(bz_first), describe_gases(tritium_first), "the order of the gases in the mix changes the result")

/// Returns a gas mixture with the given temperature and gases, a list of gas -> moles.
/datum/unit_test/gas_react_order/proc/make_mix(temperature, list/gases)
	var/datum/gas_mixture/mix = new
	for(var/gas_id, amount in gases)
		mix.moles[gas_id] = amount
	mix.private_temperature = temperature
	return mix

/// Returns the return value, temperature, moles and reaction results of `mix` as text, in the mix's own order.
/datum/unit_test/gas_react_order/proc/describe_mix(datum/gas_mixture/mix, return_value, results_replaced)
	var/list/parts = list("return [return_value]", "temperature [num2text(mix.private_temperature, 12)]")
	for(var/gas_id, amount in mix.moles)
		parts += "[gas_id] [num2text(amount, 12)]"
	parts += "results replaced [results_replaced ? "yes" : "no"]"
	for(var/reaction_type, amount in mix.reaction_results)
		parts += "[reaction_type] [num2text(amount, 12)]"
	return jointext(parts, ", ")

/// Returns the temperature and moles of `mix` as text, gases in a fixed order.
/datum/unit_test/gas_react_order/proc/describe_gases(datum/gas_mixture/mix)
	var/list/parts = list("temperature [num2text(mix.private_temperature, 12)]")
	for(var/gas_id in GLOB.meta_gas_info[META_GAS_ID])
		parts += "[gas_id] [num2text(mix.moles[gas_id], 12)]"
	return jointext(parts, ", ")

/// The reaction algorithm `/datum/gas_mixture/proc/react` must match: build one list of every reaction of the present gases, priority group by priority group.
/datum/unit_test/gas_react_order/proc/reference_react(datum/gas_mixture/air, datum/holder)
	. = NO_REACTION
	var/list/cached_moles = air.moles
	if(!length(cached_moles))
		return

	var/list/pre_formation = list()
	var/list/mid_formation = list()
	var/list/post_formation = list()
	var/list/fires = list()
	var/list/gas_reactions = SSair.gas_reactions
	for(var/gas_id in cached_moles)
		var/list/reaction_set = gas_reactions[gas_id]
		if(!reaction_set)
			continue
		pre_formation += reaction_set[1]
		mid_formation += reaction_set[2]
		post_formation += reaction_set[3]
		fires += reaction_set[4]

	var/list/reactions = pre_formation + mid_formation + post_formation + fires

	if(!length(reactions))
		return

	if(cached_moles[/datum/gas/hypernoblium] >= REACTION_OPPRESSION_THRESHOLD && air.private_temperature > REACTION_OPPRESSION_MIN_TEMP)
		return STOP_REACTIONS

	air.reaction_results = new
	var/temp = air.private_temperature
	reaction_loop:
		for(var/datum/gas_reaction/standard/reaction as anything in reactions)
			var/list/reqs = reaction.requirements
			if((reqs["MIN_TEMP"] && temp < reqs["MIN_TEMP"]) || (reqs["MAX_TEMP"] && temp > reqs["MAX_TEMP"]))
				continue

			for(var/id, value in reqs)
				if(id == "MIN_TEMP" || id == "MAX_TEMP")
					continue
				if(cached_moles[id] < value)
					continue reaction_loop

			. |= reaction.react(air, holder)

	if(.)
		air.garbage_collect()
		SEND_SIGNAL(air, COMSIG_GASMIX_REACTED)
