// Unit test to ensure SS metrics are valid
/datum/unit_test/subsystem_metric_sanity/Run()
	for(var/datum/controller/subsystem/SS as anything in Master.subsystems)
		var/list/data = SS.get_metrics()
		if(length(data) != 4)
			TEST_FAIL("SS[SS.name] has invalid metrics data!")
			continue
		if(isnull(data["cost"]))
			TEST_FAIL("SS[SS.name] has invalid metrics data! No 'cost' found in [json_encode(data)]")
			continue
		if(isnull(data["tick_usage"]))
			TEST_FAIL("SS[SS.name] has invalid metrics data! No 'tick_usage' found in [json_encode(data)]")
			continue
		if(isnull(data["custom"]))
			TEST_FAIL("SS[SS.name] has invalid metrics data! No 'custom' found in [json_encode(data)]")
			continue
		if(!islist(data["custom"]))
			TEST_FAIL("SS[SS.name] has invalid metrics data! 'custom' is not a list in [json_encode(data)]")
			continue
		if(isnull(data["sleep_count"]))
			TEST_FAIL("SS[SS.name] has invalid metrics data! No 'sleep_count' found in [json_encode(data)]")
			continue

	// MILLA's tick runs on its own thread and may change the fallback count and the tick length while
	// get_metrics() runs, so the exported values are checked against reads taken just before and after.
	var/list/model_before = get_milla_air_model()
	var/list/air_metrics = SSair.get_metrics()
	var/list/model_after = get_milla_air_model()
	TEST_ASSERT_EQUAL(air_metrics["cost"], SSair.cost_per_second.ms_per_second, "SSair metrics report another cost than DM ms per game second")
	var/list/air_custom = air_metrics["custom"]
	TEST_ASSERT(isnum(air_custom["milla tick ms"]), "SSair metrics lack the MILLA tick time")
	TEST_ASSERT_EQUAL(air_custom["milla tick ms"], SSair.cost_milla_tick, "SSair metrics report another value as the MILLA tick time")
	TEST_ASSERT_EQUAL(air_custom["air breach speed"], model_after[MILLA_AIR_BREACH], "SSair metrics report another breach speed than MILLA uses")
	TEST_ASSERT_EQUAL(air_custom["air spread"], model_after[MILLA_AIR_SPREAD], "SSair metrics report another spread than MILLA uses")
	TEST_ASSERT_EQUAL(air_custom["air mixing scale"], model_after[MILLA_AIR_MIXING], "SSair metrics report another mixing scale than MILLA uses")
	TEST_ASSERT_EQUAL(air_custom["air pull"], SSair.air_pull, "SSair metrics report another pull than the wind push uses")
	TEST_ASSERT_EQUAL(air_custom["air cycle wait s"], SSair.self_wait / (1 SECONDS), "SSair metrics report another cycle wait than SSair uses")
	var/fallbacks = air_custom["milla flux fallbacks"]
	TEST_ASSERT(isnum(fallbacks) && fallbacks >= model_before[MILLA_AIR_FALLBACKS] && fallbacks <= model_after[MILLA_AIR_FALLBACKS], "SSair metrics report another flux fallback count than MILLA's ([fallbacks], MILLA [model_before[MILLA_AIR_FALLBACKS]]..[model_after[MILLA_AIR_FALLBACKS]])")
	var/tick_seconds = air_custom["milla tick game s"]
	TEST_ASSERT(isnum(tick_seconds) && (tick_seconds == model_before[MILLA_AIR_TICK_SECONDS] || tick_seconds == model_after[MILLA_AIR_TICK_SECONDS]), "SSair metrics report another tick length than MILLA's last tick ([tick_seconds], MILLA [model_before[MILLA_AIR_TICK_SECONDS]] / [model_after[MILLA_AIR_TICK_SECONDS]])")
