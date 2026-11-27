/// Tests that all subsystems that need to properly initialize.
/datum/unit_test/turf_atmos

/datum/unit_test/turf_atmos/Run()
	var/list/messages = list()
	for(var/turf/turf as anything in subtypesof(/turf))
		var/atmos_mode = turf.atmos_mode
		var/atmos_environment = turf.atmos_environment
		var/initial_gasmix = turf.initial_gas_mix
		if(atmos_mode != ATMOS_MODE_EXPOSED_TO_ENVIRONMENT && !isnull(atmos_environment))
			messages += "Turf [turf] has atmos_environment without atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT. Use initial_gas_mix instead."
			continue
		if(atmos_mode == ATMOS_MODE_EXPOSED_TO_ENVIRONMENT && !isnull(initial_gasmix))
			messages += "Turf [turf] has initial_gasmix with atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT. Use atmos_environment with atmosphere id instead."
			continue
		if(atmos_mode == ATMOS_MODE_SPACE && (!isnull(initial_gasmix) || !isnull(atmos_environment)))
			messages += "Turf [turf] has initial_gasmix or atmos_environment with atmos_mode = ATMOS_MODE_SPACE."
			continue

	if(length(messages))
		TEST_FAIL(jointext(messages, "\n"))
