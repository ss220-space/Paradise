/// Checks that `has_scrubbable_gas` agrees with the scrub flags in GLOB.gas_meta for every gas, above and below MINIMUM_MOLE_COUNT.
/datum/unit_test/has_scrubbable_gas

/datum/unit_test/has_scrubbable_gas/Run()
	for(var/gas_id in GLOB.gas_meta)
		var/gas_flag = GLOB.gas_meta[gas_id][META_GAS_SCRUB_FLAG]
		for(var/amount in list(1, MINIMUM_MOLE_COUNT / 2))
			var/datum/gas_mixture/mix = new()
			mix.adjust_gas(gas_id, amount)
			var/expected = (gas_flag && amount > MINIMUM_MOLE_COUNT) ? TRUE : FALSE
			TEST_ASSERT_EQUAL(mix.has_scrubbable_gas(SCRUB_ALL_GASES), expected, "[gas_id] at [amount] mol with every scrub flag")
			if(gas_flag)
				TEST_ASSERT_EQUAL(mix.has_scrubbable_gas(gas_flag), expected, "[gas_id] at [amount] mol with its own scrub flag")
				TEST_ASSERT_EQUAL(mix.has_scrubbable_gas(SCRUB_ALL_GASES & ~gas_flag), FALSE, "[gas_id] at [amount] mol without its scrub flag")
