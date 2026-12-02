/// SSair's windy-tile count (status panel, debug view, stat metrics) follows the tiles its wind stage runs over.
/datum/unit_test/air_windy_tile_count

/datum/unit_test/air_windy_tile_count/Run()
	var/list/old_windy = SSair.windy_tiles
	var/list/old_new_windy = SSair.new_windy_tiles
	var/list/old_currentrun = SSair.currentrun
	var/old_count = SSair.windy_tile_count
	// Entries that aren't turfs are skipped by the stage, so nothing else in the round is touched.
	SSair.windy_tiles = list("a", "b", "c")
	SSair.windy_tile_count = -1
	SSair.process_windy_tiles(FALSE)
	var/counted = SSair.windy_tile_count
	SSair.windy_tiles = old_windy
	SSair.new_windy_tiles = old_new_windy
	SSair.currentrun = old_currentrun
	SSair.windy_tile_count = old_count
	TEST_ASSERT_EQUAL(counted, 3, "SSair.windy_tile_count after a wind stage over three entries")

/// A wind stage resumed after a pause keeps the count taken when it started.
/datum/unit_test/air_windy_tile_count_resumed

/datum/unit_test/air_windy_tile_count_resumed/Run()
	var/list/old_windy = SSair.windy_tiles
	var/list/old_new_windy = SSair.new_windy_tiles
	var/list/old_currentrun = SSair.currentrun
	var/old_count = SSair.windy_tile_count
	SSair.windy_tiles = list("a", "b")
	SSair.currentrun = SSair.windy_tiles
	SSair.new_windy_tiles = list()
	SSair.windy_tile_count = 7
	SSair.process_windy_tiles(TRUE)
	var/counted = SSair.windy_tile_count
	SSair.windy_tiles = old_windy
	SSair.new_windy_tiles = old_new_windy
	SSair.currentrun = old_currentrun
	SSair.windy_tile_count = old_count
	TEST_ASSERT_EQUAL(counted, 7, "SSair.windy_tile_count after a resumed wind stage")
