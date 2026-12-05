/// Checks that the map loader's model cache is empty once no map load runs, and that it is kept while
/// another load still runs. Init loads every map, so a kept cache holds a list per model for the whole round.
/datum/unit_test/maploader_model_cache
	/// The loader's running-load count before the test, put back in `Destroy()` because a failed assert returns early.
	var/saved_loads_running = 0

/datum/unit_test/maploader_model_cache/Destroy()
	var/datum/dmm_suite/loader = GLOB.maploader
	loader.loads_running = saved_loads_running
	if(!saved_loads_running)
		loader.modelCache.Cut()
	return ..()

/datum/unit_test/maploader_model_cache/Run()
	var/datum/dmm_suite/loader = GLOB.maploader
	saved_loads_running = loader.loads_running
	TEST_ASSERT_EQUAL(loader.loads_running, 0, "a map load is still counted as running after init")
	TEST_ASSERT_EQUAL(length(loader.modelCache), 0, "the model cache keeps the init maps' models")

	loader.loads_running = 2
	loader.modelCache["test model"] = list(list(), list())
	loader.end_load()
	TEST_ASSERT_EQUAL(length(loader.modelCache), 1, "the model cache was emptied while another load still runs")
	loader.end_load()
	TEST_ASSERT_EQUAL(length(loader.modelCache), 0, "the model cache was not emptied when the last load ended")
	TEST_ASSERT_EQUAL(loader.loads_running, 0, "the running load count did not return to zero")

	// A model whose last member is not an area makes `parse_grid()` CRASH before it changes the tile.
	var/bad_map = "data/unit_test_bad_model.dmm"
	fdel(bad_map)
	text2file("\"a\" = (/turf/template_noop,/turf/template_noop)\n\n(1,1,1) = {\"\na\n\"}\n", bad_map)
	loader.modelCache["test model"] = list(list(), list())
	var/load_failed = FALSE
	try
		loader.load_map(file(bad_map), 1, 1, 1)
	catch
		load_failed = TRUE
	fdel(bad_map)
	TEST_ASSERT(load_failed, "the broken map loaded without an error")
	TEST_ASSERT_EQUAL(loader.loads_running, 0, "a failed map load is still counted as running")
	TEST_ASSERT_EQUAL(length(loader.modelCache), 0, "the model cache was not emptied after a failed map load")
