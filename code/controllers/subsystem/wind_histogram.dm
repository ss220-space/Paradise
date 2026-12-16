/// Lowest bin edge is 10 ** WINDHIST_MIN_EXP.
#define WINDHIST_MIN_EXP -3
/// Highest bin edge is 10 ** WINDHIST_MAX_EXP; values at or above it go to the overflow bin.
#define WINDHIST_MAX_EXP 5
/// Bins per factor of 10 between the lowest and the highest edge.
#define WINDHIST_BINS_PER_DECADE 4
/// Number of regular bin edges, from 10 ** WINDHIST_MIN_EXP to 10 ** WINDHIST_MAX_EXP.
#define WINDHIST_EDGE_COUNT ((WINDHIST_MAX_EXP - WINDHIST_MIN_EXP) * WINDHIST_BINS_PER_DECADE + 1)
/// Bin 1 holds values below the lowest edge (zero included), the last bin holds values at or above the highest edge.
#define WINDHIST_BIN_COUNT (WINDHIST_EDGE_COUNT + 1)
/// No direction (both components within the push threshold), then the 8 compass directions.
#define WINDHIST_DIR_COUNT 9

/// Bin edges, shared by both histograms.
GLOBAL_LIST_INIT(windhist_edges, windhist_make_edges())
/// Direction labels, in the order of the direction index.
GLOBAL_LIST_INIT(windhist_dir_labels, list("none", "N", "NE", "E", "SE", "S", "SW", "W", "NW"))
/// Direction index by `dir + 1`, for the dirs wind_direction() returns (0..10).
GLOBAL_LIST_INIT(windhist_dir_index, list(1, 2, 6, 1, 4, 3, 5, 1, 8, 9, 7))

/// Returns the WINDHIST_EDGE_COUNT bin edges in ascending order, log spaced from 10 ** WINDHIST_MIN_EXP to 10 ** WINDHIST_MAX_EXP, WINDHIST_BINS_PER_DECADE per decade.
/proc/windhist_make_edges()
	var/list/edges = new /list(WINDHIST_EDGE_COUNT)
	for(var/i in 1 to WINDHIST_EDGE_COUNT)
		edges[i] = 10 ** (WINDHIST_MIN_EXP + (i - 1) / WINDHIST_BINS_PER_DECADE)
	return edges

/// Returns the bin of a non-negative value: 1 below the lowest edge, k + 1 for edges[k] <= value < edges[k + 1], WINDHIST_BIN_COUNT at or above the highest edge.
/proc/windhist_bin(value)
	var/list/edges = GLOB.windhist_edges
	if(value < edges[1])
		return 1
	if(value >= edges[WINDHIST_EDGE_COUNT])
		return WINDHIST_BIN_COUNT
	// The log gives the edge below the value; the two checks absorb floating point error at the edges.
	var/edge = clamp(floor((log(10, value) - WINDHIST_MIN_EXP) * WINDHIST_BINS_PER_DECADE) + 1, 1, WINDHIST_EDGE_COUNT - 1)
	if(value < edges[edge])
		edge--
	else if(value >= edges[edge + 1])
		edge++
	return edge + 1

/// Returns the direction index (1 = none, then N, NE, E, SE, S, SW, W, NW) of a wind_direction() result.
/proc/windhist_dir(direction)
	return GLOB.windhist_dir_index[direction + 1]

/// Accumulates the wind histograms and writes them out. The subsystem holds one; tests make their own.
/datum/wind_histogram
	/// Where flush() appends its JSON line.
	var/output_path
	/// The most windy tiles read in one sample; the rest are skipped by a fixed stride from a random start.
	var/tile_cap = 40
	/// A sample stops reading once it has used this many ms; it always reads at least one tile.
	var/cost_budget_ms = 0.5
	/// Histogram of |flow|, indexed by (direction index - 1) * WINDHIST_BIN_COUNT + bin.
	var/list/flow_hist
	/// Histogram of |flow| * air, same layout. Air is total moles / MOLES_CELLSTANDARD, as in experience_pressure_difference().
	var/list/force_hist
	/// Tiles read, by direction index.
	var/list/tiles_by_dir
	/// Windy tile counts of the samples since the last flush; cleared by flush().
	var/list/windy_counts
	/// Samples asked for.
	var/samples = 0
	/// Samples skipped because SSair was consuming the windy list in place.
	var/samples_skipped = 0
	/// Samples that stopped early on cost_budget_ms.
	var/samples_cut = 0
	/// Tiles read across all samples.
	var/tiles_read = 0
	/// Windy tiles across all samples (read or not).
	var/windy_total = 0
	/// The most windy tiles seen in one sample.
	var/windy_max = 0
	/// Read tiles that were not simulated turfs.
	var/tiles_not_simulated = 0
	/// Read tiles whose wind was older than the last MILLA tick.
	var/tiles_stale_wind = 0
	/// Read tiles whose cached air was older than the last MILLA tick; they are in flow_hist but not in force_hist.
	var/tiles_stale_air = 0
	/// Read tiles with a living mob on them.
	var/tiles_with_mob = 0
	/// Read tiles with an unanchored object on them.
	var/tiles_with_loose_obj = 0
	/// Sum of the per-sample cost in ms.
	var/cost_ms_total = 0
	/// The most one sample cost, in ms.
	var/cost_ms_max = 0
	/// Lines written.
	var/flushes = 0
	/// Set while writes to output_path fail, so only the first failure in a row is logged.
	var/write_failing = FALSE

/// Makes empty histograms; flush() appends to `output_path`, or does nothing when it is null.
/datum/wind_histogram/New(output_path)
	src.output_path = output_path
	flow_hist = new /list(WINDHIST_DIR_COUNT * WINDHIST_BIN_COUNT)
	force_hist = new /list(WINDHIST_DIR_COUNT * WINDHIST_BIN_COUNT)
	tiles_by_dir = new /list(WINDHIST_DIR_COUNT)
	for(var/i in 1 to length(flow_hist))
		flow_hist[i] = 0
		force_hist[i] = 0
	for(var/i in 1 to WINDHIST_DIR_COUNT)
		tiles_by_dir[i] = 0
	windy_counts = list()

/// Returns the tile's air amount (total moles / MOLES_CELLSTANDARD) from its cached air, or null when that cache is older than the tile's wind.
/// Reads the cache only, so it never calls into MILLA; SSair refreshes it for every windy tile each wind stage.
/datum/wind_histogram/proc/tile_air(turf/simulated/tile)
	var/datum/gas_mixture/bound_to_turf/air = tile.bound_air
	// Air newer than the wind is kept: any get_air() caller, a mob on the tile for one, moves lastread past wind_tick.
	if(isnull(air) || air.lastread < tile.wind_tick)
		return null
	return air.total_moles() / MOLES_CELLSTANDARD

/// Reads up to tile_cap tiles of `tiles` into the histograms, stopping early once cost_budget_ms is used. `consuming` is true while SSair pops that list in place.
/datum/wind_histogram/proc/sample(list/tiles, milla_tick, consuming)
	var/start = TICK_USAGE_REAL
	samples++
	if(consuming)
		samples_skipped++
		return

	var/total = length(tiles)
	windy_counts += total
	windy_total += total
	windy_max = max(windy_max, total)
	if(!total)
		record_cost(start)
		return

	var/to_read = min(total, tile_cap)
	var/stride = total / to_read
	// A random start in [0, stride), so a list that stays the same is not read on the same subset every sample.
	var/phase = rand() * stride
	// rand() may return 1, which would shift a list under the cap off its first tile.
	if(phase >= stride)
		phase = 0
	var/last_index = total - 1
	var/list/flow_hist = src.flow_hist
	var/list/force_hist = src.force_hist
	var/budget_ms = cost_budget_ms
	for(var/i in 0 to to_read - 1)
		if(i && TICK_DELTA_TO_MS(TICK_USAGE_REAL - start) >= budget_ms)
			samples_cut++
			break
		// The min() keeps float rounding from stepping past the last tile.
		var/turf/simulated/tile = tiles[min(floor(phase + i * stride), last_index) + 1]
		tiles_read++
		if(!istype(tile))
			tiles_not_simulated++
			continue
		if(isnull(tile.wind_tick) || tile.wind_tick < milla_tick - 1)
			tiles_stale_wind++
			continue

		var/flow_x = tile.wind_x
		var/flow_y = tile.wind_y
		var/flow = MAGNITUDE(flow_x, flow_y)
		var/dir_index = windhist_dir(wind_direction(flow_x, flow_y))
		var/offset = (dir_index - 1) * WINDHIST_BIN_COUNT
		tiles_by_dir[dir_index]++
		flow_hist[offset + windhist_bin(flow)]++

		var/air = tile_air(tile)
		if(isnull(air))
			tiles_stale_air++
		else
			force_hist[offset + windhist_bin(flow * air)]++

		if(locate(/mob/living) in tile)
			tiles_with_mob++
		for(var/obj/thing in tile)
			if(!thing.anchored)
				tiles_with_loose_obj++
				break

	record_cost(start)

/**
 * Adds the cost of one sample to cost_ms_total and cost_ms_max.
 *
 * Arguments:
 * * start - the TICK_USAGE_REAL value taken when the sample began, not a time in ms
 */
/datum/wind_histogram/proc/record_cost(start)
	var/cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - start)
	cost_ms_total += cost
	cost_ms_max = max(cost_ms_max, cost)

/// Splits a flat histogram into one list per direction label.
/datum/wind_histogram/proc/by_dir(list/hist)
	var/list/result = list()
	for(var/i in 1 to WINDHIST_DIR_COUNT)
		var/offset = (i - 1) * WINDHIST_BIN_COUNT
		result[GLOB.windhist_dir_labels[i]] = hist.Copy(offset + 1, offset + WINDHIST_BIN_COUNT + 1)
	return result

/// Returns the cumulative totals plus the windy counts since the last flush, as one JSON object.
/datum/wind_histogram/proc/to_json(reason)
	var/samples_read = samples - samples_skipped
	var/list/tile_dirs = list()
	for(var/i in 1 to WINDHIST_DIR_COUNT)
		tile_dirs[GLOB.windhist_dir_labels[i]] = tiles_by_dir[i]
	var/list/data = list(
		"reason" = reason,
		"round_id" = GLOB.round_id,
		"world_time_s" = world.time / 10,
		"milla_tick" = SSair.milla_tick,
		"tile_cap" = tile_cap,
		"cost_budget_ms" = cost_budget_ms,
		"samples" = samples,
		"samples_skipped" = samples_skipped,
		"samples_cut" = samples_cut,
		"windy_total" = windy_total,
		"windy_max" = windy_max,
		"windy_counts_since_last" = windy_counts,
		"tiles_read" = tiles_read,
		"tiles_not_simulated" = tiles_not_simulated,
		"tiles_stale_wind" = tiles_stale_wind,
		"tiles_stale_air" = tiles_stale_air,
		"tiles_with_mob" = tiles_with_mob,
		"tiles_with_loose_obj" = tiles_with_loose_obj,
		"tiles_by_dir" = tile_dirs,
		"cost_ms_avg" = samples_read ? cost_ms_total / samples_read : 0,
		"cost_ms_max" = cost_ms_max,
		"bin_edges" = GLOB.windhist_edges,
		"flow" = by_dir(flow_hist),
		"flow_x_air" = by_dir(force_hist),
	)
	return json_encode(data)

/// Appends one JSON line with the totals so far, then starts a new list of windy counts. A failed write keeps the counts for the next flush.
/datum/wind_histogram/proc/flush(reason)
	if(!output_path)
		return
	var/error = rustg_file_append("[to_json(reason)]\n", output_path)
	if(length(error))
		if(!write_failing)
			log_game("Wind histogram could not write [output_path]: [error]")
		write_failing = TRUE
		return
	write_failing = FALSE
	flushes++
	windy_counts.Cut()

/**
 * Samples SSair's windy tiles every few seconds and writes histograms of wind strength to the round's log folder.
 * Reads only; it never changes air, wind or push. Counts and aggregates only, no per-player data.
 */
SUBSYSTEM_DEF(wind_histogram)
	name = "Wind Histogram"
	ss_flags = SS_BACKGROUND
	wait = 5 SECONDS
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	/// How often the totals are written, so a crash loses little.
	var/flush_interval = 2 MINUTES
	/// world.time of the next interval flush.
	var/next_flush = 0
	/// The round's histogram.
	var/datum/wind_histogram/histogram
	/// Set once the round end is flushed: the ticker reports the finished state twice per round.
	var/round_end_written = FALSE

/datum/controller/subsystem/wind_histogram/Initialize()
	if(!histogram)
		histogram = new("[GLOB.log_directory]/wind_histogram.jsonl")
		next_flush = world.time + flush_interval
	// Recover() has already registered when this instance replaced a broken one.
	RegisterSignal(SSticker, COMSIG_TICKER_GAME_STATE_CHANGED, PROC_REF(on_game_state_changed), override = TRUE)
	return SS_INIT_SUCCESS

/datum/controller/subsystem/wind_histogram/Recover()
	histogram = SSwind_histogram.histogram
	next_flush = SSwind_histogram.next_flush
	round_end_written = SSwind_histogram.round_end_written
	if(histogram)
		RegisterSignal(SSticker, COMSIG_TICKER_GAME_STATE_CHANGED, PROC_REF(on_game_state_changed))

/datum/controller/subsystem/wind_histogram/fire(resumed)
	// The windy list is popped in place while SSair's wind stage is between its start and its end.
	histogram.sample(SSair.windy_tiles, SSair.milla_tick, SSair.currentrun == SSair.windy_tiles)
	if(world.time >= next_flush)
		next_flush = world.time + flush_interval
		histogram.flush("interval")

/// Flushes the histogram once when the round ends.
/datum/controller/subsystem/wind_histogram/proc/on_game_state_changed(datum/source, new_state)
	SIGNAL_HANDLER
	if(new_state != GAME_STATE_FINISHED || round_end_written)
		return
	round_end_written = TRUE
	histogram?.flush("round_end")

/datum/controller/subsystem/wind_histogram/Shutdown()
	histogram?.flush("shutdown")

/datum/controller/subsystem/wind_histogram/stat_entry(msg)
	var/datum/wind_histogram/current = histogram
	if(current)
		msg = "S:[current.samples]|W:[current.windy_max]|R:[current.tiles_read]"
	return ..()

#undef WINDHIST_MIN_EXP
#undef WINDHIST_MAX_EXP
#undef WINDHIST_BINS_PER_DECADE
#undef WINDHIST_EDGE_COUNT
#undef WINDHIST_BIN_COUNT
#undef WINDHIST_DIR_COUNT
