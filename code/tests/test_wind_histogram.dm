/// A wind histogram whose air amount is fixed, so the |flow| * air bins are known.
/datum/wind_histogram/fixed_air
	var/fixed_air = 2

/datum/wind_histogram/fixed_air/tile_air(turf/simulated/tile)
	return fixed_air

/// Bin edges are log spaced and each edge opens its own bin.
/datum/unit_test/wind_histogram_bins

/datum/unit_test/wind_histogram_bins/Run()
	var/list/edges = GLOB.windhist_edges
	var/bin_count = length(edges) + 1
	TEST_ASSERT_EQUAL(length(edges), 33, "edge count")
	TEST_ASSERT(abs(edges[1] - 0.001) < 1e-9, "the lowest edge is [edges[1]], expected 0.001")
	TEST_ASSERT(abs(edges[length(edges)] - 100000) < 1e-3, "the highest edge is [edges[length(edges)]], expected 100000")
	TEST_ASSERT_EQUAL(windhist_bin(0), 1, "zero goes to the underflow bin")
	TEST_ASSERT_EQUAL(windhist_bin(edges[1] * 0.999), 1, "below the lowest edge goes to the underflow bin")
	for(var/k in 1 to length(edges) - 1)
		TEST_ASSERT(edges[k] < edges[k + 1], "edges are not ascending at [k]")
		TEST_ASSERT_EQUAL(windhist_bin(edges[k]), k + 1, "edge [k] ([edges[k]]) opens bin [k + 1]")
		TEST_ASSERT_EQUAL(windhist_bin(edges[k + 1] * 0.9999), k + 1, "just below edge [k + 1] stays in bin [k + 1]")
	TEST_ASSERT_EQUAL(windhist_bin(edges[length(edges)]), bin_count, "the highest edge goes to the overflow bin")
	TEST_ASSERT_EQUAL(windhist_bin(1e12), bin_count, "a huge value goes to the overflow bin")
	TEST_ASSERT_EQUAL(windhist_bin(1), 14, "1 opens bin 14")
	TEST_ASSERT_EQUAL(windhist_bin(10), 18, "10 opens bin 18")
	// A few float steps under an edge, where log() can round up onto that edge.
	for(var/k in 1 to length(edges) - 1)
		for(var/j in 1 to 4)
			var/value = edges[k + 1] * (1 - j * 2 ** -24)
			if(value >= edges[k + 1])
				continue
			TEST_ASSERT_EQUAL(windhist_bin(value), k + 1, "[j] float steps below edge [k + 1] ([value]) stays in bin [k + 1]")

/// Each push direction from wind_direction() has its own bucket and label.
/datum/unit_test/wind_histogram_directions

/datum/unit_test/wind_histogram_directions/Run()
	var/list/expected = list(
		"[0]" = "none",
		"[NORTH]" = "N",
		"[NORTHEAST]" = "NE",
		"[EAST]" = "E",
		"[SOUTHEAST]" = "SE",
		"[SOUTH]" = "S",
		"[SOUTHWEST]" = "SW",
		"[WEST]" = "W",
		"[NORTHWEST]" = "NW",
	)
	var/list/seen = list()
	for(var/direction_text in expected)
		var/index = windhist_dir(text2num(direction_text))
		TEST_ASSERT_EQUAL(GLOB.windhist_dir_labels[index], expected[direction_text], "label of dir [direction_text]")
		TEST_ASSERT_NOT(seen["[index]"], "dir [direction_text] shares bucket [index]")
		seen["[index]"] = TRUE
	TEST_ASSERT_EQUAL(windhist_dir(wind_direction(3, 0)), windhist_dir(EAST), "east wind")
	TEST_ASSERT_EQUAL(windhist_dir(wind_direction(-2, -2)), windhist_dir(SOUTHWEST), "south-west wind")
	TEST_ASSERT_EQUAL(windhist_dir(wind_direction(0.2, -0.3)), 1, "weak wind has no direction")

/// Shared setup for the tests that put wind on real turfs; restores the turfs' wind afterwards.
/datum/unit_test/room_test/wind_histogram
	var/list/wind_turfs
	var/list/saved_wind

/datum/unit_test/room_test/wind_histogram/Run()
	return

/datum/unit_test/room_test/wind_histogram/proc/take_turfs(count)
	wind_turfs = list()
	saved_wind = list()
	for(var/turf/simulated/tile in available_turfs)
		wind_turfs += tile
		saved_wind += list(list(tile.wind_tick, tile.wind_x, tile.wind_y))
		if(length(wind_turfs) >= count)
			break
	return length(wind_turfs) >= count

/datum/unit_test/room_test/wind_histogram/proc/set_wind(turf/simulated/tile, wind_tick, wind_x, wind_y)
	tile.wind_tick = wind_tick
	tile.wind_x = wind_x
	tile.wind_y = wind_y

/datum/unit_test/room_test/wind_histogram/Destroy()
	for(var/i in 1 to length(wind_turfs))
		var/turf/simulated/tile = wind_turfs[i]
		var/list/saved = saved_wind[i]
		set_wind(tile, saved[1], saved[2], saved[3])
	wind_turfs = null
	saved_wind = null
	return ..()

/// Sampled tiles land in the right direction and bins; stale, non-simulated and in-place-consumed input is counted, not binned.
/datum/unit_test/room_test/wind_histogram/sample

/datum/unit_test/room_test/wind_histogram/sample/Run()
	TEST_ASSERT(take_turfs(4), "not enough simulated turfs in the test room")
	var/tick = SSair.milla_tick
	var/turf/simulated/east = wind_turfs[1]
	var/turf/simulated/south_west = wind_turfs[2]
	var/turf/simulated/calm = wind_turfs[3]
	var/turf/simulated/stale = wind_turfs[4]
	set_wind(east, tick, 3, 0)
	set_wind(south_west, tick - 1, -2, -2)
	set_wind(calm, tick, 0.2, 0.1)
	// Two ticks old is the first stale age: after a full SSair cycle the windy tiles are one tick old.
	set_wind(stale, tick - 2, 10, 0)
	allocate(/obj/item/crowbar, east)
	allocate(/mob/living/simple_animal/mouse, south_west)

	var/datum/wind_histogram/fixed_air/histogram = new(null)
	histogram.cost_budget_ms = INFINITY
	var/bin_count = length(GLOB.windhist_edges) + 1
	histogram.sample(list(east, south_west, calm, stale, null), tick, FALSE)

	TEST_ASSERT_EQUAL(histogram.samples, 1, "samples")
	TEST_ASSERT_EQUAL(histogram.tiles_read, 5, "tiles read")
	TEST_ASSERT_EQUAL(histogram.windy_total, 5, "windy total")
	TEST_ASSERT_EQUAL(histogram.tiles_stale_wind, 1, "stale wind")
	TEST_ASSERT_EQUAL(histogram.tiles_not_simulated, 1, "non-simulated entries")
	TEST_ASSERT_EQUAL(histogram.tiles_with_loose_obj, 1, "tiles with a loose object")
	TEST_ASSERT_EQUAL(histogram.tiles_with_mob, 1, "tiles with a mob")
	var/east_index = windhist_dir(EAST)
	var/south_west_index = windhist_dir(SOUTHWEST)
	TEST_ASSERT_EQUAL(histogram.tiles_by_dir[east_index], 1, "east tiles")
	TEST_ASSERT_EQUAL(histogram.tiles_by_dir[south_west_index], 1, "south-west tiles")
	TEST_ASSERT_EQUAL(histogram.tiles_by_dir[1], 1, "tiles without direction")
	var/east_offset = (east_index - 1) * bin_count
	var/south_west_offset = (south_west_index - 1) * bin_count
	TEST_ASSERT_EQUAL(histogram.flow_hist[east_offset + windhist_bin(3)], 1, "east |flow| bin")
	TEST_ASSERT_EQUAL(histogram.force_hist[east_offset + windhist_bin(6)], 1, "east |flow| * air bin")
	TEST_ASSERT_EQUAL(histogram.flow_hist[south_west_offset + windhist_bin(sqrt(8))], 1, "south-west |flow| bin")
	TEST_ASSERT_EQUAL(histogram.force_hist[windhist_bin(sqrt(0.05) * 2)], 1, "calm |flow| * air bin")
	var/flow_sum = 0
	var/force_sum = 0
	for(var/i in 1 to length(histogram.flow_hist))
		flow_sum += histogram.flow_hist[i]
		force_sum += histogram.force_hist[i]
	TEST_ASSERT_EQUAL(flow_sum, 3, "binned |flow| tiles")
	TEST_ASSERT_EQUAL(force_sum, 3, "binned |flow| * air tiles")

	histogram.sample(list(east), tick, TRUE)
	TEST_ASSERT_EQUAL(histogram.samples, 2, "samples after a consumed list")
	TEST_ASSERT_EQUAL(histogram.samples_skipped, 1, "a list SSair is consuming is skipped")
	TEST_ASSERT_EQUAL(histogram.tiles_read, 5, "a skipped sample reads no tiles")
	qdel(histogram)

/// A sample reads at most tile_cap tiles, spread by a fixed stride from a random start over the whole list.
/datum/unit_test/room_test/wind_histogram/cap

/datum/unit_test/room_test/wind_histogram/cap/Run()
	TEST_ASSERT(take_turfs(1), "no simulated turf in the test room")
	var/tick = SSair.milla_tick
	var/turf/simulated/tile = wind_turfs[1]
	set_wind(tile, tick, 3, 0)

	var/datum/wind_histogram/fixed_air/histogram = new(null)
	histogram.cost_budget_ms = INFINITY
	histogram.tile_cap = 100
	var/list/many = list()
	for(var/i in 1 to 1000)
		many += tile
	histogram.sample(many, tick, FALSE)
	TEST_ASSERT_EQUAL(histogram.tiles_read, 100, "a capped sample reads tile_cap tiles")
	TEST_ASSERT_EQUAL(histogram.windy_total, 1000, "a capped sample still counts every windy tile")
	TEST_ASSERT_EQUAL(histogram.windy_max, 1000, "windy max")
	TEST_ASSERT_EQUAL(length(histogram.windy_counts), 1, "one count per sample")
	TEST_ASSERT_EQUAL(histogram.windy_counts[1], 1000, "the sample's count")

	// Every other entry is null: a stride of 2 reads either only the tiles or only the nulls, whatever the start.
	var/list/alternating = list()
	for(var/i in 1 to 10)
		alternating += list(i % 2 ? tile : null)
	histogram.tile_cap = 5
	histogram.sample(alternating, tick, FALSE)
	TEST_ASSERT_EQUAL(histogram.tiles_read, 105, "the strided sample reads tile_cap tiles")
	TEST_ASSERT(histogram.tiles_not_simulated == 0 || histogram.tiles_not_simulated == 5, "the stride read [histogram.tiles_not_simulated] of 5 nulls, not every other entry")
	var/not_simulated_before = histogram.tiles_not_simulated
	histogram.tile_cap = 300
	histogram.sample(alternating, tick, FALSE)
	TEST_ASSERT_EQUAL(histogram.tiles_read, 115, "a list under the cap is read whole")
	TEST_ASSERT_EQUAL(histogram.tiles_not_simulated - not_simulated_before, 5, "the whole list includes the nulls")
	TEST_ASSERT_EQUAL(histogram.samples_cut, 0, "no sample is cut without a budget")
	qdel(histogram)

/// Repeated samples of a list that stays the same read every entry, not the same subset each time.
/datum/unit_test/room_test/wind_histogram/coverage

/datum/unit_test/room_test/wind_histogram/coverage/Run()
	TEST_ASSERT(take_turfs(1), "no simulated turf in the test room")
	var/tick = SSair.milla_tick
	var/turf/simulated/tile = wind_turfs[1]
	set_wind(tile, tick, 3, 0)

	var/datum/wind_histogram/fixed_air/histogram = new(null)
	histogram.cost_budget_ms = INFINITY
	histogram.tile_cap = 40
	// Odd entries are the tile, even ones null; a stride of 2 reads one of the two in each sample, each with odds 1/2.
	var/list/alternating = list()
	for(var/i in 1 to 80)
		alternating += list(i % 2 ? tile : null)
	var/sample_count = 100
	var/null_samples = 0
	for(var/i in 1 to sample_count)
		var/not_simulated_before = histogram.tiles_not_simulated
		histogram.sample(alternating, tick, FALSE)
		var/nulls_read = histogram.tiles_not_simulated - not_simulated_before
		TEST_ASSERT(nulls_read == 0 || nulls_read == 40, "sample [i] read [nulls_read] of 40 nulls, not every other entry")
		if(nulls_read)
			null_samples++
	TEST_ASSERT_EQUAL(histogram.tiles_read, sample_count * 40, "every sample reads tile_cap tiles")
	// With a random start, all 100 samples land on one parity with odds of 2 ** -99.
	TEST_ASSERT(null_samples > 0, "[sample_count] samples never read the even entries")
	TEST_ASSERT(null_samples < sample_count, "[sample_count] samples never read the odd entries")
	qdel(histogram)

/// A sample stops once it has used cost_budget_ms, after reading at least one tile.
/datum/unit_test/room_test/wind_histogram/budget

/datum/unit_test/room_test/wind_histogram/budget/Run()
	TEST_ASSERT(take_turfs(1), "no simulated turf in the test room")
	var/tick = SSair.milla_tick
	var/turf/simulated/tile = wind_turfs[1]
	set_wind(tile, tick, 3, 0)
	var/list/many = list()
	for(var/i in 1 to 50)
		many += tile

	var/datum/wind_histogram/fixed_air/histogram = new(null)
	TEST_ASSERT(histogram.tile_cap <= 40, "the default cap is [histogram.tile_cap] tiles")
	TEST_ASSERT(histogram.cost_budget_ms <= 0.5, "the default budget is [histogram.cost_budget_ms] ms")
	histogram.cost_budget_ms = 0
	histogram.sample(many, tick, FALSE)
	TEST_ASSERT_EQUAL(histogram.tiles_read, 1, "a spent budget still reads one tile")
	TEST_ASSERT_EQUAL(histogram.samples_cut, 1, "the cut sample is counted")
	TEST_ASSERT_EQUAL(histogram.tiles_by_dir[windhist_dir(EAST)], 1, "the one tile is binned")
	histogram.cost_budget_ms = INFINITY
	histogram.sample(many, tick, FALSE)
	TEST_ASSERT_EQUAL(histogram.tiles_read, 1 + histogram.tile_cap, "without a budget the sample reads tile_cap tiles")
	TEST_ASSERT_EQUAL(histogram.samples_cut, 1, "an uncut sample is not counted")
	qdel(histogram)

/// The air amount comes from the tile's cached air only while that cache is no older than the tile's wind.
/datum/unit_test/room_test/wind_histogram/air

/datum/unit_test/room_test/wind_histogram/air/Run()
	TEST_ASSERT(take_turfs(1), "no simulated turf in the test room")
	var/turf/simulated/tile = wind_turfs[1]
	var/tick = SSair.milla_tick
	var/datum/gas_mixture/bound_to_turf/air = tile.private_unsafe_get_air()
	var/old_lastread = air.lastread
	var/datum/wind_histogram/histogram = new(null)
	set_wind(tile, tick, 3, 0)
	air.lastread = tick - 1
	var/older_air = histogram.tile_air(tile)
	air.lastread = tick
	var/same_air = histogram.tile_air(tile)
	air.lastread = tick + 1
	var/newer_air = histogram.tile_air(tile)
	set_wind(tile, tick - 1, 3, 0)
	air.lastread = tick - 1
	var/between_cycles_air = histogram.tile_air(tile)
	air.lastread = old_lastread
	qdel(histogram)
	var/expected = air.total_moles() / MOLES_CELLSTANDARD
	TEST_ASSERT_NULL(older_air, "air older than the tile's wind is used")
	TEST_ASSERT_EQUAL(same_air, expected, "air from the tick of the tile's wind")
	TEST_ASSERT_EQUAL(newer_air, expected, "air newer than the tile's wind")
	TEST_ASSERT_EQUAL(between_cycles_air, expected, "air and wind both from the last MILLA tick")

/// flush() appends one JSON line with the totals, and starts a new list of windy counts.
/datum/unit_test/wind_histogram_file

/datum/unit_test/wind_histogram_file/Run()
	var/path = "data/wind_histogram_test.jsonl"
	fdel(path)
	var/datum/wind_histogram/histogram = new(path)
	histogram.sample(list(), SSair.milla_tick, FALSE)
	histogram.flush("first")
	histogram.flush("second")
	var/text = file2text(path)
	fdel(path)
	qdel(histogram)
	var/list/lines = splittext(trim(text), "\n")
	TEST_ASSERT_EQUAL(length(lines), 2, "lines written")
	var/list/first = json_decode(lines[1])
	var/list/second = json_decode(lines[2])
	TEST_ASSERT_EQUAL(first["reason"], "first", "first reason")
	TEST_ASSERT_EQUAL(second["reason"], "second", "second reason")
	TEST_ASSERT_EQUAL(second["samples"], 1, "samples are cumulative")
	TEST_ASSERT_EQUAL(length(first["windy_counts_since_last"]), 1, "the first line has the sample's count")
	TEST_ASSERT_EQUAL(length(second["windy_counts_since_last"]), 0, "flush starts a new list of counts")
	var/list/flow = second["flow"]
	TEST_ASSERT_EQUAL(length(flow), length(GLOB.windhist_dir_labels), "one |flow| histogram per direction")
	TEST_ASSERT_EQUAL(length(flow["E"]), length(GLOB.windhist_edges) + 1, "bins per histogram")
	TEST_ASSERT_EQUAL(length(second["flow_x_air"]), length(GLOB.windhist_dir_labels), "one |flow| * air histogram per direction")
	TEST_ASSERT_EQUAL(length(second["bin_edges"]), length(GLOB.windhist_edges), "bin edges")

/// The subsystem samples SSair's windy list and writes to the round's log folder.
/datum/unit_test/wind_histogram_subsystem

/datum/unit_test/wind_histogram_subsystem/Run()
	var/datum/wind_histogram/histogram = SSwind_histogram.histogram
	TEST_ASSERT_NOTNULL(histogram, "the subsystem made no histogram")
	TEST_ASSERT_EQUAL(histogram.output_path, "[GLOB.log_directory]/wind_histogram.jsonl", "output path")
	var/samples = histogram.samples
	SSwind_histogram.fire()
	TEST_ASSERT_EQUAL(histogram.samples, samples + 1, "fire() takes a sample")

	// A scratch histogram stands in for the round's one, so the round's file is not touched.
	// Nothing below sleeps, so SSair cannot run while its lists are swapped.
	var/path = "data/wind_histogram_subsystem_test.jsonl"
	fdel(path)
	var/datum/wind_histogram/scratch = new(path)
	var/old_next_flush = SSwind_histogram.next_flush
	var/old_round_end_written = SSwind_histogram.round_end_written
	SSwind_histogram.round_end_written = FALSE
	var/list/old_currentrun = SSair.currentrun
	var/list/old_windy_tiles = SSair.windy_tiles
	SSwind_histogram.histogram = scratch
	SSwind_histogram.next_flush = world.time + 1 MINUTES
	SSair.windy_tiles = list()
	SSair.currentrun = list()
	SSwind_histogram.fire()
	var/skipped_idle = scratch.samples_skipped
	var/flushes_not_due = scratch.flushes
	SSair.currentrun = SSair.windy_tiles
	SSwind_histogram.fire()
	var/skipped_consuming = scratch.samples_skipped
	SSair.currentrun = old_currentrun
	SSair.windy_tiles = old_windy_tiles
	SSwind_histogram.next_flush = world.time
	SSwind_histogram.fire()
	var/flushes_due = scratch.flushes
	var/next_flush_after = SSwind_histogram.next_flush
	SSwind_histogram.on_game_state_changed(SSticker, GAME_STATE_PLAYING)
	var/flushes_playing = scratch.flushes
	SSwind_histogram.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	var/flushes_round_end = scratch.flushes
	SSwind_histogram.on_game_state_changed(SSticker, GAME_STATE_FINISHED)
	var/flushes_second_round_end = scratch.flushes
	SSwind_histogram.Shutdown()
	var/flushes_shutdown = scratch.flushes
	SSwind_histogram.histogram = histogram
	SSwind_histogram.next_flush = old_next_flush
	SSwind_histogram.round_end_written = old_round_end_written
	var/text = file2text(path)
	fdel(path)
	qdel(scratch)

	TEST_ASSERT_EQUAL(skipped_idle, 0, "fire() skipped a sample while SSair was not popping the windy list")
	TEST_ASSERT_EQUAL(skipped_consuming, 1, "fire() read the windy list while SSair was popping it")
	TEST_ASSERT_EQUAL(flushes_not_due, 0, "fire() flushed before next_flush")
	TEST_ASSERT_EQUAL(flushes_due, 1, "fire() did not flush at next_flush")
	TEST_ASSERT(next_flush_after > world.time, "the flush did not move next_flush forward")
	TEST_ASSERT_EQUAL(flushes_playing, 1, "a state other than finished flushed")
	TEST_ASSERT_EQUAL(flushes_round_end, 2, "the round end did not flush")
	TEST_ASSERT_EQUAL(flushes_second_round_end, 2, "the second finished state of one round end flushed again")
	TEST_ASSERT_EQUAL(flushes_shutdown, 3, "Shutdown() did not flush")
	var/list/reasons = list()
	for(var/line in splittext(trim(text), "\n"))
		var/list/data = json_decode(line)
		reasons += data["reason"]
	TEST_ASSERT_EQUAL(jointext(reasons, ","), "interval,round_end,shutdown", "flush reasons in the file")

/// A failed write keeps the windy counts, and the next flush writes them. Only the first failure in a row is logged.
/datum/unit_test/wind_histogram_write_error

/datum/unit_test/wind_histogram_write_error/Run()
	var/old_log_game = CONFIG_GET(flag/log_game)
	CONFIG_SET(flag/log_game, TRUE)
	var/failure_line = "Wind histogram could not write data:"
	var/failures_logged_before = count_lines(failure_line)
	// A folder cannot be appended to.
	var/datum/wind_histogram/histogram = new("data")
	histogram.sample(list(), SSair.milla_tick, FALSE)
	histogram.flush("failed")
	histogram.flush("failed again")
	var/flushes_failed = histogram.flushes
	var/counts_failed = length(histogram.windy_counts)
	var/failures_logged_in_row = count_lines(failure_line) - failures_logged_before
	var/path = "data/wind_histogram_retry_test.jsonl"
	fdel(path)
	histogram.output_path = path
	histogram.flush("retried")
	var/text = file2text(path)
	fdel(path)
	var/flushes_retried = histogram.flushes
	var/counts_retried = length(histogram.windy_counts)
	histogram.output_path = "data"
	histogram.flush("failed after a write")
	var/failures_logged_after_write = count_lines(failure_line) - failures_logged_before
	CONFIG_SET(flag/log_game, old_log_game)
	qdel(histogram)

	TEST_ASSERT_EQUAL(failures_logged_in_row, 1, "failures logged for two failed writes in a row")
	TEST_ASSERT_EQUAL(failures_logged_after_write, 2, "failures logged once a write between them succeeded")
	TEST_ASSERT_EQUAL(flushes_failed, 0, "a failed write was counted as a line")
	TEST_ASSERT_EQUAL(counts_failed, 1, "a failed write dropped the windy counts")
	TEST_ASSERT_EQUAL(flushes_retried, 1, "the flush after a failed write wrote no line")
	TEST_ASSERT_EQUAL(counts_retried, 0, "the written flush kept its windy counts")
	var/list/line = json_decode(trim(text))
	TEST_ASSERT_EQUAL(length(line["windy_counts_since_last"]), 1, "the written line lost the count kept from the failed write")

/// Returns how many times `text` is in the game log.
/datum/unit_test/wind_histogram_write_error/proc/count_lines(text)
	. = 0
	var/game_log = file2text(GLOB.world_game_log)
	var/at = findtext(game_log, text)
	while(at)
		.++
		at = findtext(game_log, text, at + length(text))

/// A subsystem that replaces a broken one keeps its histogram and round state, and its fire() samples into that histogram.
/datum/unit_test/wind_histogram_recover

/datum/unit_test/wind_histogram_recover/Run()
	var/datum/controller/subsystem/wind_histogram/real = SSwind_histogram
	// With the global cleared, making the stand-in for the broken instance neither recovers nor deletes the real one.
	SSwind_histogram = null
	var/datum/controller/subsystem/wind_histogram/broken = new
	var/datum/wind_histogram/kept = new(null)
	broken.histogram = kept
	broken.next_flush = world.time + 10 MINUTES
	broken.round_end_written = TRUE
	var/datum/controller/subsystem/wind_histogram/replacement = new
	var/replaced_global = (SSwind_histogram == replacement)
	var/broken_deleted = QDELETED(broken)
	var/same_histogram = (replacement.histogram == kept)
	var/same_next_flush = (replacement.next_flush == broken.next_flush)
	var/same_round_end_written = replacement.round_end_written
	var/registered = !isnull(replacement._signal_procs?[SSticker]?[COMSIG_TICKER_GAME_STATE_CHANGED])
	var/fire_error
	try
		replacement.fire()
	catch(var/exception/error)
		fire_error = "[error]"
	var/samples = kept.samples
	// The MC that re-initializes every subsystem calls Initialize() after Recover().
	replacement.Initialize()
	var/kept_after_initialize = (replacement.histogram == kept)
	SSwind_histogram = real
	qdel(replacement)
	qdel(kept)

	TEST_ASSERT(replaced_global, "the replacement did not become SSwind_histogram")
	TEST_ASSERT(broken_deleted, "the broken instance was not deleted")
	TEST_ASSERT(same_histogram, "the replacement did not keep the broken instance's histogram")
	TEST_ASSERT(same_next_flush, "the replacement did not keep next_flush")
	TEST_ASSERT(same_round_end_written, "the replacement did not keep round_end_written")
	TEST_ASSERT(registered, "the replacement does not listen for the round end")
	TEST_ASSERT_NULL(fire_error, "fire() on the replacement failed")
	TEST_ASSERT_EQUAL(samples, 1, "fire() on the replacement did not sample into the kept histogram")
	TEST_ASSERT(kept_after_initialize, "Initialize() on the replacement dropped the kept histogram")
