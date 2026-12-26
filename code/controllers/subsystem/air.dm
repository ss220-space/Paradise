#define SSAIR_PIPENETS 1
#define SSAIR_ATMOSMACHINERY 2
#define SSAIR_INTERESTING_TILES 3
#define SSAIR_HOTSPOTS 4
#define SSAIR_WINDY_TILES 5
#define SSAIR_BOUND_MIXTURES 6
#define SSAIR_PRESSURE_OVERLAY 7
#define SSAIR_MILLA_TICK 8
#define SSAIR_EFFECTS 9
/// How many phases a hot tile's fire effects are spread over within one machinery_wait, by the tile's place.
#define AIR_EFFECT_PHASES 5
/// The machinery window, shifted by the tile's phase, that the time `now` falls in.
#define AIR_EFFECT_WINDOW(tile, now, wait) floor(((now) + (((tile).x * 7 + (tile).y * 13) % AIR_EFFECT_PHASES) * (wait) / AIR_EFFECT_PHASES) / (wait))
/// Is a tile whose last effects ran at effect_clock `last` due at `now`? Both windows come from the current wait, so a wait change neither freezes nor bursts a tile.
#define AIR_EFFECT_DUE(tile, last, now, wait) (isnull(last) || AIR_EFFECT_WINDOW(tile, now, wait) > AIR_EFFECT_WINDOW(tile, last, wait))

SUBSYSTEM_DEF(air)
	name = "Atmospherics"
	dependencies = list(
		/datum/controller/subsystem/mapping,
		/datum/controller/subsystem/atoms,
	)
	priority = FIRE_PRIORITY_AIR
	// The MC really doesn't like it if we sleep (even though it's supposed to), and ends up running us continuously. Instead, we ask it to run us every tick, and "sleep" by skipping the current tick.
	wait = 1
	ss_flags = SS_BACKGROUND | SS_TICKER
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME

	/// How long we actually wait between ticks, counted in game time from the start of the previous cycle. Will round up to the next server tick.
	var/self_wait = 0.1 SECONDS
	/// How often the pipenet and atmos machinery phases run, in game time. Most process_atmos() procs ignore their seconds argument, so this keeps machines at the same speed per game second however fast the air cycle runs.
	var/machinery_wait = 0.25 SECONDS
	/// When the pipenet and atmos machinery phases are next due, in world.time.
	var/next_machinery_run = 0
	/// Does the current cycle run the pipenet and atmos machinery phases and take every kind of interesting-tile report? Other cycles take only the display, wind, resin, hot and condensation reports.
	/// The hotspot phase runs every cycle; fire, heat and condensation effects keep their own windows on effect_clock. Decided once at the start of the cycle.
	var/machinery_this_cycle = TRUE
	/// The game time this cycle's per-tile fire effects count as, set once at the start of the cycle. It keeps up with world.time,
	/// but after a stall it moves at most one machinery_wait per cycle and owes at most one window, as next_machinery_run does.
	var/effect_clock = 0
	/// How many cycles have run machinery, one per machinery_wait of game time. Hotspot timers count in these.
	var/machinery_tick = 0
	/// Are we inside a cycle, from its start until the fire effects it put off past its MILLA spawn are done?
	var/in_cycle = FALSE
	/// HOT tile exposures put off until this cycle's MILLA tick runs, as turf, temperature pairs. See process_deferred_effects().
	var/list/deferred_hot = list()
	/// Hotspots whose fire exposure is put off until this cycle's MILLA tick runs.
	var/list/deferred_exposures = list()
	/// Hotspots whose visual update is put off until this cycle's MILLA tick runs.
	var/list/deferred_visuals = list()
	/// TRUE while process_hotspots() runs, so update_hotspot() puts the exposure and visual update off instead of running them.
	var/deferring_effects = FALSE
	/// How many effects the last cycle put off past its MILLA spawn, shown in SS Info as FX.
	var/deferred_effect_count = 0
	/// MC seems to not be good at tracking whether SSair pauses, so track that ourselves.
	var/was_paused = FALSE
	/// And that means we also nee a replacement for times_fired.
	var/milla_tick = 0

	/// When did we last finish running a complete tick?
	var/last_complete_tick = 0
	/// When did we last start a tick? In world.time.
	var/last_tick_start = 0
	/// When the last MILLA tick was spawned, in world.time; null before the first.
	var/last_milla_spawn
	/// The most game time one MILLA tick may cover. After a pause or a lag spike the air takes one step of this length; MILLA clamps to the same bound.
	var/milla_max_tick_time = 0.25 SECONDS
	/// The game time, in seconds, the last spawned MILLA tick covers.
	var/last_milla_tick_seconds = 0

	/// How long we took for a full pass through the subsystem. Custom-tracked version of `cost`, shown in the SS cost as CY.
	var/datum/resumable_cost_counter/cost_full = new()
	/// DM cost in ms per game second (per real second while the server keeps up), summed over one machinery_wait window. Exported by get_metrics() and shown first in the SS cost.
	var/datum/windowed_cost_counter/cost_per_second = new()
	/// How long we spent sleeping while waiting for MILLA to finish the last tick, shown in SS Info's C block as ZZZ.
	var/datum/resumable_cost_counter/time_slept = new()
	/// The cost of a pass through bound gas mixtures, shown in SS Info's C block as BM.
	var/datum/resumable_cost_counter/cost_bound_mixtures = new()
	/// The cost of a MILLA tick in ms, shown in SS Info's C block as MT.
	var/cost_milla_tick = 0
	/// The cost of a pass through interesting tiles, shown in SS Info's C block as IT.
	var/datum/resumable_cost_counter/cost_interesting_tiles = new()
	/// The cost of a pass through hotspots, shown in SS Info's C block as HS.
	var/datum/resumable_cost_counter/cost_hotspots = new()
	/// The cost of a pass through windy tiles, shown in SS Info's C block as WT.
	var/datum/resumable_cost_counter/cost_windy_tiles = new()
	/// The cost of a pass through pipenets, shown in SS Info's C block as PN.
	var/datum/resumable_cost_counter/cost_pipenets = new()
	/// The cost of a pass through atmos machinery, shown in SS Info's C block as AM.
	var/datum/resumable_cost_counter/cost_atmos_machinery = new()
	/// The cost of a pass through loading pressure tiles, shown in SS Info's C block as PT.
	var/datum/resumable_cost_counter/cost_pressure_tiles = new()
	/// The cost of the fire effects run while the MILLA tick runs, shown in SS Info's C block as FX.
	var/datum/resumable_cost_counter/cost_deferred_effects = new()

	/// The set of current bound mixtures. Shown in SS Info as BM:x+y, where x is the length at the start of the most recent processing, and y is the number of mixtures that have been added during processing.
	var/list/bound_mixtures = list()
	/// The original length of bound_mixtures.
	var/original_bound_mixtures = 0
	/// The number of bound mixtures we saw when we last stopped processing them.
	var/last_bound_mixtures = 0
	/// The number of bound mixtures that were added during this processing cycle.
	var/added_bound_mixtures = 0
	/// The length of the most recent interesting tiles list, shown in SS Info as IT.
	var/interesting_tile_count = 0
	/// The length of the most recent hotspot list, shown in SS Info as HS.
	var/hotspot_count = 0
	/// The length of the most recent windy tiles list, shown in SS Info as WT.
	var/windy_tile_count = 0
	/// How many times an air alarm tripped from its watched tile on a machinery cycle, shown in SS Info as AT. See check_alarm_pressures().
	var/alarm_pressure_trips = 0
	/// The trip table alarms_to_trip() walks, kept by update_alarm_trip_table(): three lists in step, one entry per air alarm with a watched tile, so the walk reads an alarm only when its tile's pressure is under the minimum.
	/// The trip table's alarms.
	var/list/alarm_trip_alarms = list()
	/// The trip table's index of each alarm's tile pressure in `watched_tiles`.
	var/list/alarm_trip_pressure_indexes = list()
	/// The trip table's pressure hazard minimum of each alarm, `TLV[TLV_PRESSURE].min2`, or -1 for an alarm with no pressure limit, which never trips.
	var/list/alarm_trip_minimums = list()
	/// The air alarms with an automatic refill, running or waiting for its next try. A change of air connectivity brings the next try of the alarms near it forward, see notify_auto_refill_alarms().
	var/list/auto_refill_alarms = list()
	/// The set of active pipenets. Length shown in SS Info as PN.
	var/list/pipenets = list()
	/// The set of active atmos machinery. Length shown in SS Info as AM.
	var/list/atmos_machinery = list()
	/// The set of tiles that are currently on fire.
	var/list/hotspots
	/// The set of tiles that are still on fire after this tick.
	var/list/new_hotspots
	/// The set of tiles that are currently experiencing wind.
	var/list/windy_tiles
	/// The set of tiles that are still experiencing wind after this tick.
	var/list/new_windy_tiles

	var/list/gas_reactions = list()

	var/list/atmos_gen

	/**
	 * The pressure and gases of every watched tile, straight from MILLA. Only set while atmos machinery is processing.
	 *
	 * Watched tiles let DM code check a tile's air without reading it. Reading a tile with get_air() copies all of its
	 * gases out of MILLA, one call per tile. Instead, MILLA keeps a list of watched tiles and returns a short summary
	 * of every one of them in a single call: MILLA_WATCHED_TILE_SIZE numbers per tile, at the MILLA_WATCHED_* indexes.
	 * Today that is the pressure, a bitmask of the gases present (MILLA_WATCHED_GAS_BIT()) and the summed moles of
	 * the gases a mapped scrubber filters (MILLA_WATCHED_SCRUB_MOLES).
	 *
	 * How to use it, as /obj/machinery/atmospherics/unary/proc/watched_tile_value() does for vents and scrubbers:
	 * 1. Call watch_tile(T) once and keep the offset it returns. Call unwatch_tile(offset) when you stop caring
	 *    about the tile: in Destroy(), and before watching another tile when you move.
	 * 2. Read `watched_tiles[offset + MILLA_WATCHED_PRESSURE]` and the like, only while this list is set.
	 *
	 * What the summary can't tell you, so fall back to a normal read:
	 * - The list is null outside SSAIR_ATMOSMACHINERY, and becomes null again on any watch_tile() or unwatch_tile(),
	 *   because MILLA reuses freed slots. A tile watched now shows up in the next fetch.
	 * - A pressure below 0 means MILLA doesn't have the tile. Its gas bitmask then has every bit set, and its
	 *   scrubbed moles are the largest number MILLA can send.
	 * - The summary is MILLA's air from the end of its last tick. If DM code already read or changed the tile this tick
	 *   (`T.bound_air.lastread >= milla_tick`), the DM copy is newer and the summary is out of date. A read made while
	 *   the tick ran is stamped `milla_tick - 0.5`: it holds the air from before the tick, so it doesn't count.
	 * - Space turfs keep their own air and are never in MILLA.
	 *
	 * To add a value: add it to summarize_watched_tile() and WATCHED_TILE_SIZE in rust/src/milla,
	 * then a MILLA_WATCHED_* index and MILLA_WATCHED_TILE_SIZE in code/__DEFINES/atmospherics.dm, in the same order.
	 */
	var/list/watched_tiles

	/// A list of atmos machinery to set up in Initialize.
	var/list/machinery_to_construct = list()

	/// Pipe overlay/underlay icon manager
	var/datum/pipe_icon_manager/icon_manager

	/// An arbitrary list of stuff currently being processed.
	var/list/currentrun = list()

	/// Which step we're currently on, used to let us resume if our time budget elapses.
	var/currentpart = SSAIR_PIPENETS

	/// Is MILLA currently idle? TRUE if the MILLA tick has finished, meaning data is fresh and changes can be made. FALSE if MILLA is currently running a tick, meaning data is from last tick and changes cannot be made.
	var/milla_idle = TRUE

	/// Are we currently running in a MILLA-safe context, i.e. is milla_idle *guaranteed* to be TRUE. Nothing outside of this file should change this.
	VAR_PRIVATE/in_milla_safe_code = FALSE

	/// What sleeping callbacks are currently running?
	VAR_PRIVATE/list/sleepers = list()

	/// A list of callbacks waiting for MILLA to finish its tick and enter synchronous mode.
	var/list/waiting_for_sync = list()

	var/list/sleepable_waiting_for_sync = list()

	/// The coordinates of the pressure image we're currently loading.
	var/pressure_x = 0
	var/pressure_y = 0
	var/pressure_z = 0

	/// The people who were using the pressure HUD last tick.
	var/list/pressure_hud_users = list()

	/// What alpha to use for the pressure overlay. Applies to everyone using the overlay.
	var/pressure_overlay_alpha = 50

	/// List of gas string -> canonical gas mixture
	var/list/strings_to_mix = list()

	/// The AIR_BREACH_SPEED of the config load_air_speed_config() last applied; null before the first time.
	var/air_breach_speed
	/// The AIR_SPREAD it last applied
	var/air_spread
	/// The AIR_MIXING_SCALE it last applied
	var/air_mixing_scale
	/// The AIR_CYCLE_WAIT it last applied. The cycle's length follows it.
	var/air_cycle_wait

	/// What get_air_settings() returned when SSair initialized. Static, so an SSair the MC recreates mid-round keeps it.
	var/static/list/round_start_air_settings

	// Wind push settings, copied from the config at the start of each air cycle.
	/// AIR_PULL, already multiplied into air_push_force_scale.
	var/air_pull = 1
	var/air_push_force_scale = AIR_PUSH_FORCE_SCALE_DEFAULT
	var/air_push_r_sound = AIR_PUSH_R_SOUND_DEFAULT
	var/air_push_r_stagger = AIR_PUSH_R_STAGGER_DEFAULT
	var/air_push_r_slip = AIR_PUSH_R_SLIP_DEFAULT
	var/air_push_r_throw = AIR_PUSH_R_THROW_DEFAULT
	/// Wind throws per game second.
	var/air_push_throw_cap = AIR_PUSH_THROW_CAP_DEFAULT
	/// Wind throws still allowed; refilled at air_push_throw_cap per game second when a cycle's interesting-tiles stage starts, not when a paused stage resumes.
	var/air_push_throw_budget = 0
	/// The world.time of the last refill of air_push_throw_budget.
	var/air_push_throw_refill_time = 0

	/// The records of interesting tiles from MILLA that this cycle hasn't gone through yet, in MILLA's flat layout.
	var/list/interesting_run = list()

#ifdef UNIT_TESTS
	/// Interesting-tile entries that unit tests add to every cycle's list from MILLA, in its flat layout.
	var/list/test_interesting_tiles = list()
#endif

	/// List of gas string -> initial MILLA air row of `/turf/proc/Initialize_Atmos`: the 21 gas amounts, then the string's temperature. Read-only once built.
	var/list/initial_air_rows = list()

	/// TRUE once the world pass of `setup_turfs()` has loaded every turf into MILLA. Until then, turfs skip their own MILLA setup, because that pass overwrites it.
	var/turfs_loaded = FALSE

/// A cost counter for resumable, repeating processes.
/datum/resumable_cost_counter
	var/last_complete_ms = 0
	var/ongoing_ms = 0

/// Updates the counter based on the time spent making progress and whether we finished the task.
/datum/resumable_cost_counter/proc/record_progress(cost_ms, finished)
	if(finished)
		last_complete_ms = ongoing_ms + cost_ms
		ongoing_ms = 0
	else
		ongoing_ms += cost_ms

/// Gets a display string for this cost counter.
/datum/resumable_cost_counter/proc/to_string()
	if(ongoing_ms > last_complete_ms)
		// We're in the middle of a task that's already longer than the prior one took in total, report the in-progress time instead, but mark that it's still incomplete with a +
		return "[round(ongoing_ms, 1)]+"
	return "[round(last_complete_ms, 1)]"

/// A cost counter that sums costs over a window of game time and reports them per game second.
/datum/windowed_cost_counter
	/// Cost added since the current window opened, in ms.
	var/window_ms = 0
	/// Game time the current window opened at; null until the first mark().
	var/window_start = null
	/// A window closes at the first mark() at least this long after it opened, in deciseconds.
	var/min_window = 1 SECONDS
	/// Cost of the last closed window, in ms per game second.
	var/ms_per_second = 0

/// Adds `cost_ms` to the current window.
/datum/windowed_cost_counter/proc/add(cost_ms)
	window_ms += cost_ms

/// Call at the start of each cycle with world.time. Closes the window once it has lasted min_window, dividing by the game time it actually spanned.
/datum/windowed_cost_counter/proc/mark(now)
	if(isnull(window_start))
		window_start = now
		window_ms = 0
		return
	var/window_length = now - window_start
	if(window_length < min_window)
		return
	ms_per_second = window_ms * (1 SECONDS / window_length)
	window_ms = 0
	window_start = now

/// Callers append "ms", so this reads as "<ms per game second>ms/s, CY <ms of the last cycle>ms".
/datum/controller/subsystem/air/get_cost()
	return "[round(cost_per_second.ms_per_second, 1)]ms/s, CY [cost_full.to_string()]"

/datum/controller/subsystem/air/get_stat_details()
	var/list/msg = list()
	msg += "C:{"
	msg += "ZZZ:[time_slept.to_string()]|"
	msg += "BM:[cost_bound_mixtures.to_string()]|"
	msg += "MT:[round(cost_milla_tick,1)]|"
	msg += "IT:[cost_interesting_tiles.to_string()]|"
	msg += "HS:[cost_hotspots.to_string()]|"
	msg += "WT:[cost_windy_tiles.to_string()]|"
	msg += "PN:[cost_pipenets.to_string()]|"
	msg += "AM:[cost_atmos_machinery.to_string()]|"
	msg += "PT:[cost_pressure_tiles.to_string()]|"
	msg += "FX:[cost_deferred_effects.to_string()]"
	msg += "} "
	msg += "BM:[original_bound_mixtures]+[added_bound_mixtures]|"
	msg += "IT:[interesting_tile_count]|"
	msg += "HS:[hotspot_count]|"
	msg += "WT:[windy_tile_count]|"
	msg += "PN:[length(pipenets)]|"
	msg += "AM:[length(atmos_machinery)]|"
	msg += "AT:[alarm_pressure_trips]|"
	msg += "FX:[deferred_effect_count]|"
	return msg.Join("")

/datum/controller/subsystem/air/get_metrics()
	. = ..()
	var/list/cust = list()
	cust["interesting turfs"] = interesting_tile_count
	cust["hotspots"] = hotspot_count
	cust["windy turfs"] = windy_tile_count
	cust["milla tick ms"] = cost_milla_tick
	// Reading them does not wait for a running tick. Vent times on live are judged from these.
	var/list/air_model = get_milla_air_model()
	cust["air breach speed"] = air_model[MILLA_AIR_BREACH]
	cust["air spread"] = air_model[MILLA_AIR_SPREAD]
	cust["air mixing scale"] = air_model[MILLA_AIR_MIXING]
	cust["air pull"] = air_pull
	cust["air cycle wait s"] = self_wait / (1 SECONDS)
	cust["milla flux fallbacks"] = air_model[MILLA_AIR_FALLBACKS]
	cust["milla tick game s"] = air_model[MILLA_AIR_TICK_SECONDS]
	cust["alarm trips"] = alarm_pressure_trips
	.["cost"] = cost_per_second.ms_per_second
	.["custom"] = cust

/datum/controller/subsystem/air/Initialize()
	in_milla_safe_code = TRUE
	icon_manager = new() // Sets up icon manager for pipes
	gas_reactions = init_gas_reactions()
	setup_turfs()
	turfs_loaded = TRUE
	setup_atmos_machinery(SSmachines.get_by_type(/obj/machinery/atmospherics))
	setup_pipenets(SSmachines.get_by_type(/obj/machinery/atmospherics))
	atmos_handbooks_init()
	for(var/obj/machinery/atmospherics/atmos_machine in machinery_to_construct)
		atmos_machine.initialize_atmos_network()
	load_air_speed_config()
	round_start_air_settings = get_air_settings()

	in_milla_safe_code = FALSE
	return SS_INIT_SUCCESS

/datum/controller/subsystem/air/Recover()
	pipenets = SSair.pipenets
	atmos_machinery = SSair.atmos_machinery
	machinery_to_construct = SSair.machinery_to_construct
	icon_manager = SSair.icon_manager
	currentrun = SSair.currentrun
	interesting_run = SSair.interesting_run
	currentpart = SSair.currentpart
	milla_idle = SSair.milla_idle
	last_milla_spawn = SSair.last_milla_spawn
	turfs_loaded = SSair.turfs_loaded
	hotspots = SSair.hotspots
	// Cut off in its hotspot stage, the old SSair holds the tiles it already went through in new_hotspots, not in hotspots.
	if(SSair.currentpart == SSAIR_HOTSPOTS && length(SSair.new_hotspots))
		hotspots = (hotspots || list()) | SSair.new_hotspots
	gas_reactions = SSair.gas_reactions
	atmos_gen = SSair.atmos_gen
	alarm_trip_alarms = SSair.alarm_trip_alarms
	alarm_trip_pressure_indexes = SSair.alarm_trip_pressure_indexes
	alarm_trip_minimums = SSair.alarm_trip_minimums
	alarm_pressure_trips = SSair.alarm_pressure_trips
	auto_refill_alarms = SSair.auto_refill_alarms
	deferred_hot = SSair.deferred_hot
	deferred_exposures = SSair.deferred_exposures
	deferred_visuals = SSair.deferred_visuals
	effect_clock = SSair.effect_clock
	next_machinery_run = SSair.next_machinery_run
	machinery_tick = SSair.machinery_tick
	milla_tick = SSair.milla_tick
	// A cycle cut off in its effects stage finishes them before the next cycle starts; any other cycle starts afresh.
	in_cycle = SSair.in_cycle && SSair.currentpart == SSAIR_EFFECTS

/datum/controller/subsystem/air/pause()
	was_paused = TRUE
	return ..()

/datum/controller/subsystem/air/Shutdown()
	stop_milla()
	return ..()

/// Stops atmos and waits for the running MILLA tick to call back. BYOND unloads rustlibs when the world stops or reboots,
/// and a MILLA thread still in its tick then crashes the server. Gives up after `give_up_after` of real time.
/datum/controller/subsystem/air/proc/stop_milla(give_up_after = 10 SECONDS)
	can_fire = FALSE
	var/give_up_at = REALTIMEOFDAY + give_up_after
	// SS_NO_FIRE means MILLA crashed: milla_tick_error() never sets milla_idle, and that tick is already over.
	while(!milla_idle && !(ss_flags & SS_NO_FIRE) && REALTIMEOFDAY < give_up_at)
		stoplag()
	// The tick thread still has to get back out of milla_tick_finished().
	stoplag()

/datum/controller/subsystem/air/fire(resumed = 0)
	// The effects a cycle put off past its MILLA spawn need no MILLA access, so they run while the tick does. The next cycle waits for them.
	if(in_cycle && currentpart == SSAIR_EFFECTS)
		process_deferred_effects()
		return
	// All atmos stuff assumes MILLA is synchronous. Ensure it actually is.
	var/now = world.timeofday + (world.tick_lag * world.tick_usage) / 100
	var/elapsed = now - last_complete_tick
	if(!milla_idle || length(sleepers) || (!in_cycle && world.time - last_tick_start < self_wait))
		return

	if(!in_cycle)
		in_cycle = TRUE
		load_air_speed_config()
		last_tick_start = world.time
		time_slept.record_progress(max(0, elapsed) * 100, TRUE)
		var/game_now = world.time
		cost_per_second.mark(game_now)
		machinery_this_cycle = game_now >= next_machinery_run
		if(machinery_this_cycle)
			// Carry the remainder so the average is one pass per machinery_wait; after a stall, at most one pass is owed.
			next_machinery_run = max(next_machinery_run + machinery_wait, game_now)
			machinery_tick++
		// The same rule for the hot tiles, each in its own phase: a stalled cycle takes the oldest window still owed, the next one the current window.
		effect_clock = max(game_now - machinery_wait, min(game_now, effect_clock + machinery_wait))

		// Run the sleepless callbacks again in case more showed up since on_milla_tick_finished()
		run_sleepless_callbacks()

	fire_sleepless(resumed || was_paused)
	if(currentpart == SSAIR_EFFECTS && state != SS_PAUSED && state != SS_PAUSING)
		process_deferred_effects()

/datum/controller/subsystem/air/proc/fire_sleepless(resumed)
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)
	in_milla_safe_code = TRUE
	was_paused = FALSE

	var/timer = TICK_USAGE_REAL

	if(currentpart == SSAIR_PIPENETS || !resumed)
		// A fresh fire, or a cycle not yet past its first stage, starts at the first stage this cycle runs
		currentpart = machinery_this_cycle ? SSAIR_PIPENETS : SSAIR_INTERESTING_TILES

	if(machinery_this_cycle && (currentpart == SSAIR_PIPENETS || !resumed))
		timer = TICK_USAGE_REAL

		process_pipenets(resumed)

		cost_pipenets.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_ATMOSMACHINERY

	if(currentpart == SSAIR_ATMOSMACHINERY)
		timer = TICK_USAGE_REAL

		// Fetched again every time we come back here, other things may have changed tiles while we were paused.
		watched_tiles = get_watched_atmos_tiles()
		if(!islist(watched_tiles))
			watched_tiles = null
		// Once per machinery cycle: a resumed stage fetched again, but its alarms were checked on the first try.
		if(!resumed && watched_tiles)
			check_alarm_pressures(watched_tiles)
		process_atmos_machinery(resumed)
		watched_tiles = null

		cost_atmos_machinery.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_INTERESTING_TILES

	if(currentpart == SSAIR_INTERESTING_TILES)
		timer = TICK_USAGE_REAL

		process_interesting_tiles(resumed)

		cost_interesting_tiles.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_HOTSPOTS

	if(currentpart == SSAIR_HOTSPOTS)
		timer = TICK_USAGE_REAL

		process_hotspots(resumed)

		cost_hotspots.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_WINDY_TILES

	if(currentpart == SSAIR_WINDY_TILES)
		timer = TICK_USAGE_REAL

		process_windy_tiles(resumed)

		cost_windy_tiles.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_BOUND_MIXTURES

	if(currentpart == SSAIR_BOUND_MIXTURES)
		timer = TICK_USAGE_REAL

		process_bound_mixtures(resumed)

		cost_bound_mixtures.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_PRESSURE_OVERLAY

	if(currentpart == SSAIR_PRESSURE_OVERLAY)
		timer = TICK_USAGE_REAL

		process_pressure_overlay(resumed)

		cost_pressure_tiles.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0
		currentpart = SSAIR_MILLA_TICK

	if(currentpart == SSAIR_MILLA_TICK)
		// The MC resumes a paused fire without checking can_fire, so a stopped SSair could spawn the tick stop_milla() is waiting out.
		if(!can_fire)
			// A re-enabled SSair goes straight to the spawn on its next fire, not back to the first stage.
			was_paused = TRUE
			in_milla_safe_code = FALSE
			return
		timer = TICK_USAGE_REAL

		var/tick_seconds = milla_tick_seconds(world.time)
		last_milla_spawn = world.time
		last_milla_tick_seconds = tick_seconds
		spawn_milla_tick_thread(tick_seconds)
		milla_tick++
		milla_idle = FALSE

		cost_milla_tick = MC_AVERAGE(cost_milla_tick, get_milla_tick_time())
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		// Set before any pause check: a cycle resumed after its spawn goes on with its effects and never spawns twice.
		currentpart = SSAIR_EFFECTS
		deferred_effect_count = length(deferred_hot) / 2 + length(deferred_exposures) + length(deferred_visuals)

	in_milla_safe_code = FALSE

/**
 * Runs the fire effects process_interesting_tiles() and process_hotspots() put off, while the MILLA tick this cycle spawned runs,
 * then ends the cycle. They take their data from the cycle's MILLA records and hotspot vars, set before the spawn.
 *
 * This is not MILLA-safe code. Every tile air write in DM goes through a /datum/milla_safe, which SSair.synchronize() holds
 * until MILLA is idle, or through a bound mixture, whose set_dirty() asserts MILLA-safe code. So these effects cannot write
 * tile air while MILLA ticks: their writes wait for the tick, as writes from any other code outside SSair do.
 */
/datum/controller/subsystem/air/proc/process_deferred_effects()
	var/timer = TICK_USAGE_REAL
	var/finished = run_deferred_effects()
	cost_deferred_effects.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), finished)
	cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), finished)
	if(!finished)
		return
	cost_per_second.add(cost_full.last_complete_ms)
	was_paused = FALSE
	currentpart = SSAIR_PIPENETS
	in_cycle = FALSE
	last_complete_tick = world.timeofday + (world.tick_lag * world.tick_usage) / 100

/// Pops and runs the put-off effects. Returns FALSE when the MC pauses it before all are done, TRUE when none are left.
/datum/controller/subsystem/air/proc/run_deferred_effects()
	var/list/hot = deferred_hot
	while(length(hot))
		var/temperature = hot[length(hot)]
		var/turf/turf = hot[length(hot) - 1]
		hot.len -= 2
		turf.temperature_expose(temperature)
		var/radiated_temperature = temperature * FIRE_SPREAD_RADIOSITY_SCALE
		for(var/direction in GLOB.cardinal)
			var/turf/simulated/wall/wall = get_step(turf, direction)
			if(istype(wall))
				wall.adjacent_fire_act(radiated_temperature)

		for(var/atom/movable/item in turf)
			if(item.cares_about_temperature || !isnull(item.reagents))
				item.temperature_expose(temperature, CELL_VOLUME)
		if(MC_TICK_CHECK)
			return FALSE

	var/list/exposures = deferred_exposures
	while(length(exposures))
		var/obj/effect/hotspot/hotspot = exposures[length(exposures)]
		exposures.len--
		if(!QDELETED(hotspot))
			hotspot.perform_exposure()
		if(MC_TICK_CHECK)
			return FALSE

	var/list/visuals = deferred_visuals
	while(length(visuals))
		var/obj/effect/hotspot/hotspot = visuals[length(visuals)]
		visuals.len--
		if(!QDELETED(hotspot))
			hotspot.update_visuals(hotspot.fuel_burnt)
		if(MC_TICK_CHECK)
			return FALSE
	return TRUE

/// The game time, in seconds, a MILLA tick spawned at `now` covers: the game time since the last spawn (world.time, not wall-clock time, so air keeps pace with the rest of the game while the server lags), at least one server tick and at most milla_max_tick_time. The first tick covers one self_wait.
/datum/controller/subsystem/air/proc/milla_tick_seconds(now)
	if(isnull(last_milla_spawn))
		return self_wait / (1 SECONDS)
	return clamp(now - last_milla_spawn, world.tick_lag, milla_max_tick_time) / (1 SECONDS)

/// Applies the air speed settings from the config. Runs at the start of each air cycle, so it only compares numbers unless one changed. A self_wait set by hand stays until AIR_CYCLE_WAIT changes.
/datum/controller/subsystem/air/proc/load_air_speed_config()
	var/breach = CONFIG_GET(number/air_breach_speed)
	var/spread = CONFIG_GET(number/air_spread)
	var/mixing = CONFIG_GET(number/air_mixing_scale)
	if(breach != air_breach_speed || spread != air_spread || mixing != air_mixing_scale)
		air_breach_speed = breach
		air_spread = spread
		air_mixing_scale = mixing
		set_milla_air_scales(breach, spread, mixing)
	var/cycle_wait = CONFIG_GET(number/air_cycle_wait)
	if(cycle_wait != air_cycle_wait)
		air_cycle_wait = cycle_wait
		self_wait = clamp(cycle_wait SECONDS, world.tick_lag, milla_max_tick_time)

/// The config entries an admin can change in a running round, see set_air_setting(). A new list each time, not a var: VV can edit a var, and the panel would then show and change any entry added to it.
/datum/controller/subsystem/air/proc/get_air_setting_entries()
	return list(
		/datum/config_entry/number/air_breach_speed,
		/datum/config_entry/number/air_spread,
		/datum/config_entry/number/air_pull,
		/datum/config_entry/number/air_mixing_scale,
		/datum/config_entry/number/air_cycle_wait,
	)

/// The values the config holds for the entries of get_air_setting_entries(), by entry name.
/datum/controller/subsystem/air/proc/get_air_settings()
	. = list()
	for(var/entry_type in get_air_setting_entries())
		var/datum/config_entry/number/entry = global.config.entries_by_type[entry_type]
		.[entry.name] = entry.config_entry_value

/**
 * Changes one of the entries of get_air_setting_entries() on behalf of `usr`, until the round ends or the config is reloaded, and tells the admins.
 *
 * SSair applies the change at the start of its next air cycle.
 *
 * Arguments:
 * * setting - The config entry's name
 * * value - The new value; the entry clamps it to its range and refuses one that is not finite
 *
 * Returns TRUE if the stored value changed.
 */
/datum/controller/subsystem/air/proc/set_air_setting(setting, value)
	if(!check_rights(R_SERVER|R_EVENT, FALSE))
		return FALSE
	if(!istext(setting) || !isnum(value))
		return FALSE
	var/datum/config_entry/number/entry = global.config.entries[setting]
	if(!(entry?.type in get_air_setting_entries()))
		return FALSE
	var/old_value = entry.config_entry_value
	entry.ValidateAndSet("[value]")
	if(entry.config_entry_value == old_value)
		return FALSE
	log_and_message_admins("changed the air setting [entry.name] from [old_value] to [entry.config_entry_value].")
	SSblackbox.record_feedback("tally", "air_setting_changed", 1, entry.name)
	return TRUE

/datum/controller/subsystem/air/proc/process_pipenets(resumed = 0)
	if(!resumed)
		src.currentrun = pipenets.Copy()
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/datum/pipeline/thing = currentrun[length(currentrun)]
		currentrun.len--
		if(thing)
			thing.process()
		else
			pipenets.Remove(thing)
		if(MC_TICK_CHECK)
			return

/// Trips each air alarm whose watched tile is under its pressure hazard minimum, as its own process() would on SSmachines
/// up to 2 seconds later. Runs before the machines, so no watch_tile() has dropped the list yet. Stops when the tick's budget
/// is spent: the alarms left untripped are checked again on the next machinery cycle, and their own process() still trips them.
/datum/controller/subsystem/air/proc/check_alarm_pressures(list/watched)
	for(var/obj/machinery/alarm/alarm as anything in alarms_to_trip(watched, alarm_trip_alarms, alarm_trip_pressure_indexes, alarm_trip_minimums))
		alarm_pressure_trips++
		// apply_mode() and firealert() send signals and start the firelocks, which may sleep.
		INVOKE_ASYNC(alarm, TYPE_PROC_REF(/obj/machinery/alarm, pressure_hazard))
		// Not MC_TICK_CHECK: a pause would resume the stage with `resumed` set, which skips this check.
		if(TICK_CHECK)
			break

/// The alarms in a trip table (see `alarm_trip_alarms`) that watched_pressure_trips() says to trip on `watched`, or null
/// for none. Runs every machinery cycle over every watched alarm, so the common case (pressure fine) is rejected from
/// the table's lists alone, without reading the alarm. The proc still checks everything with the live limits: these
/// checks only skip alarms it would refuse.
/datum/controller/subsystem/air/proc/alarms_to_trip(list/watched, list/alarms, list/pressure_indexes, list/minimums)
	for(var/i in 1 to length(alarms))
		var/pressure = watched[pressure_indexes[i]]
		if(pressure < 0 || pressure >= minimums[i])
			continue
		var/obj/machinery/alarm/alarm = alarms[i]
		if(alarm.mode == AALARM_MODE_FILTERING && alarm.watched_pressure_trips(watched))
			LAZYADD(., alarm)

/// Puts `alarm` in the trip table with its current watched tile and pressure minimum, or takes it out when it watches
/// no tile. Call after the alarm's `watched_offset` or `TLV` changes, and from its Destroy().
/datum/controller/subsystem/air/proc/update_alarm_trip_table(obj/machinery/alarm/alarm)
	var/position = alarm_trip_alarms.Find(alarm)
	if(isnull(alarm.watched_offset))
		if(position)
			alarm_trip_alarms.Cut(position, position + 1)
			alarm_trip_pressure_indexes.Cut(position, position + 1)
			alarm_trip_minimums.Cut(position, position + 1)
		return
	if(!position)
		alarm_trip_alarms += alarm
		alarm_trip_pressure_indexes += 0
		alarm_trip_minimums += 0
		position = length(alarm_trip_alarms)
	alarm_trip_pressure_indexes[position] = alarm.watched_offset + MILLA_WATCHED_PRESSURE
	var/datum/tlv/pressure_tlv = alarm.TLV[TLV_PRESSURE]
	// -1 never trips
	alarm_trip_minimums[position] = pressure_tlv ? pressure_tlv.min2 : -1

/datum/controller/subsystem/air/proc/process_atmos_machinery(resumed = 0)
	var/seconds = wait * 0.1

	if(!resumed)
		src.currentrun = atmos_machinery.Copy()

	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	//var/list/supermatters = list()

	// Runs from the last machine to the first and checks the tick every 8 machines.
	// A pause drops the machines already run, so a resumed run starts at the next one.
	for(var/i = length(currentrun); i > 0; i--)
		var/obj/machinery/atmospherics/atmos_machine = currentrun[i]

		if(!atmos_machine || (atmos_machine.process_atmos(seconds) == PROCESS_KILL))
			atmos_machinery.Remove(atmos_machine)

		if(!(i & 7) && MC_TICK_CHECK)
			currentrun.len = i - 1
			return
	if(length(currentrun))
		// Later stages reuse currentrun.
		currentrun.len = 0
		if(MC_TICK_CHECK)
			return
	//TODO refactor with two lists
	/*
	while(length(currentrun))
		var/obj/machinery/atmospherics/atmos_machine = currentrun[length(currentrun)]
		currentrun.len--

		if(istype(atmos_machine, /obj/machinery/power/supermatter_crystal))
			supermatters += atmos_machine

		else if(isnull(atmos_machine) || (atmos_machine.process_atmos(seconds) == PROCESS_KILL))
			atmos_machinery -= atmos_machine

		if(MC_TICK_CHECK)
			for(var/supermatter in supermatters)
				currentrun += supermatter
			return

	while(length(supermatters))
		var/obj/machinery/power/supermatter_crystal/supermatter = supermatters[length(supermatters)]
		supermatters.len--

		if(isnull(supermatter) || (supermatter.process_atmos(seconds) == PROCESS_KILL))
			atmos_machinery -= supermatter

		if(MC_TICK_CHECK)
			for(var/other_sm in supermatters)
				currentrun += other_sm
			return*/

/datum/controller/subsystem/air/proc/process_interesting_tiles(resumed = 0)
	if(!resumed)
		load_air_push_config()
		refill_air_push_throws(world.time)
		// A pass that was cut short leaves records whose water MILLA doesn't hand out again.
		land_condensation(interesting_run)
		// Fetch the list of interesting tiles from MILLA.
		interesting_run = take_interesting_atmos_tiles()
#ifdef UNIT_TESTS
		interesting_run += test_interesting_tiles
#endif
		interesting_tile_count = length(interesting_run) / MILLA_INTERESTING_TILE_SIZE
	// Air spread, wind and display updates follow the cycle; the other per-tile effects keep the machinery timer's rate per game second.
	// Halon resin is the exception: MILLA keeps its flag for one tick only, and resin spawns only where no foam is yet.
	// HOT effects and condensation run every cycle, but each tile takes them once per machinery_wait, in the cycles its phase falls in; see AIR_EFFECT_WINDOW.
	// Condensation, like resin, is flagged for a single tick: MILLA reports a tile when it starts condensing, then about once a second while it goes on.
	var/kept_reasons = machinery_this_cycle ? ALL : (MILLA_INTERESTING_REASON_DISPLAY | MILLA_INTERESTING_REASON_WIND | MILLA_INTERESTING_REASON_CREATE_RESIN | MILLA_INTERESTING_REASON_HOT | MILLA_INTERESTING_REASON_CONDENSATION)
	var/effect_now = effect_clock
	var/effect_wait = machinery_wait
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = interesting_run
	while(length(currentrun))
		// Pop a tile off the list.
		var/offset = length(currentrun) - MILLA_INTERESTING_TILE_SIZE
		var/turf/turf = currentrun[offset + MILLA_INDEX_TURF]
		if(!istype(turf))
			currentrun.len -= MILLA_INTERESTING_TILE_SIZE
			if(MC_TICK_CHECK)
				return
			continue

		var/reasons = currentrun[offset + MILLA_INDEX_INTERESTING_REASONS] & kept_reasons

		// Bind the MILLA tile we got, if needed.
		if(reasons & MILLA_INTERESTING_REASON_DISPLAY)
			var/milla_tile = currentrun.Copy(offset + 1, offset + 1 + MILLA_TILE_SIZE + 1)
			if(isnull(turf.bound_air))
				bind_turf(turf, milla_tile)
			else if(turf.bound_air.lastread < milla_tick)
				turf.bound_air.copy_from_milla(milla_tile)
				turf.bound_air.lastread = milla_tick
				turf.bound_air.dirty = FALSE
				turf.bound_air.synchronized = FALSE

			var/turf/simulated/simulated_turf = turf
			if(istype(simulated_turf))
				simulated_turf.update_visuals()

		if(reasons & MILLA_INTERESTING_REASON_CONDENSATION)
			var/turf/simulated/simulated_turf = turf
			var/temperature = currentrun[offset + MILLA_INDEX_TEMPERATURE]
			// Every mole lands, while the washing keeps its pace.
			land_condensed_moles(currentrun, offset)
			if(temperature < WATER_VAPOR_CONDENSATION_POINT && istype(simulated_turf) && AIR_EFFECT_DUE(simulated_turf, simulated_turf.condensation_effect_time, effect_now, effect_wait))
				simulated_turf.condensation_effect_time = effect_now
				simulated_turf.wash_tg(CLEAN_WASH | CLEAN_RAD, TRUE)

		if(reasons & MILLA_INTERESTING_REASON_CREATE_HOT_ICE)
			new /obj/item/stack/sheet/hot_ice(turf)

		if(reasons & MILLA_INTERESTING_REASON_CREATE_RESIN)
			var/obj/effect/particle_effect/fluid/foam/foam = locate() in turf
			var/obj/structure/foamedmetal/resin = locate() in turf
			if(!foam && !resin)
				do_foam(amount = HALON_COMBUSTION_RESIN_VOLUME, holder = turf, location = turf, foam_type = /datum/effect_system/fluid_spread/foam/metal/resin/halon)

		if(reasons & MILLA_INTERESTING_REASON_RADIATION_PULSE)
			var/pulse_range = min(currentrun[offset + MILLA_INDEX_RADIATION_ENERGY], GAS_REACTION_MAXIMUM_RADIATION_PULSE_RANGE)
			radiation_pulse(turf, max_range = pulse_range, threshold = ATMOS_RADIATION_THRESHOLD)

		if(reasons & MILLA_INTERESTING_REASON_NUCLEAR_PARTICLES)
			var/nuclear_particle_amount = currentrun[offset + MILLA_INDEX_NUCLEAR_PARTICLES]
			for(var/i in 1 to nuclear_particle_amount)
				INVOKE_ASYNC(turf, TYPE_PROC_REF(/atom, fire_nuclear_particle))

		if(reasons & MILLA_INTERESTING_REASON_HALLUCINATION)
			visible_hallucination_pulse(turf, 1, currentrun[offset + MILLA_INDEX_HALLUCINATION_STRENGTH])

		if(reasons & MILLA_INTERESTING_REASON_HOT)
			var/temperature = currentrun[offset + MILLA_INDEX_TEMPERATURE]
			var/fuel_burnt = currentrun[offset + MILLA_INDEX_FUEL_BURNT]
			var/hotspot_temperature = currentrun[offset + MILLA_INDEX_HOTSPOT_TEMPERATURE]
			var/hotspot_volume = currentrun[offset + MILLA_INDEX_HOTSPOT_VOLUME]

			var/turf/simulated/simulated_turf = turf
			// Wasn't an active hotspot before, add it if something burnt here.
			// MILLA also reports tiles that are only hot, and update_hotspot() would drop those again without making a hotspot.
			// Gated on the hotspot's own window, not the tile's HOT pass: a tile that was only hot earlier in this window still gets its hotspot when it starts burning.
			// process_hotspots() runs this window's update for an added tile in the same cycle, which keeps a second add out of the window.
			if(istype(simulated_turf) && isnull(simulated_turf.active_hotspot) && fuel_burnt >= 0.001 && AIR_EFFECT_DUE(simulated_turf, simulated_turf.hotspot_effect_time, effect_now, effect_wait))
				hotspots += simulated_turf
			if(istype(simulated_turf) && AIR_EFFECT_DUE(simulated_turf, simulated_turf.air_effect_time, effect_now, effect_wait))
				simulated_turf.air_effect_time = effect_now
				if(!isnull(simulated_turf.active_hotspot))
					var/obj/effect/hotspot/active_hotspot = simulated_turf.active_hotspot
					active_hotspot.temperature = temperature
					active_hotspot.fuel_burnt = fuel_burnt
					active_hotspot.data_tick = milla_tick
					if(hotspot_volume > 0)
						active_hotspot.temperature = hotspot_temperature
						active_hotspot.volume = hotspot_volume * CELL_VOLUME
					else
						active_hotspot.temperature = temperature
						active_hotspot.volume = CELL_VOLUME
					active_hotspot.coldfire_possible = !!currentrun[offset + MILLA_INDEX_FREON]

				// The exposure of the tile, its walls and its contents runs while the MILLA tick runs; see process_deferred_effects().
				deferred_hot.Add(turf, temperature)

		if(reasons & MILLA_INTERESTING_REASON_WIND)
			var/x_flow = currentrun[offset + MILLA_INDEX_AIRFLOW_X]
			var/y_flow = currentrun[offset + MILLA_INDEX_AIRFLOW_Y]
			// The gas amount comes with the record, so neither the push nor the wind effect reads the tile's air again.
			var/wind_strength = (x_flow * x_flow + y_flow * y_flow) * MOLES_CELLSTANDARD / max(MILLA_RECORD_TOTAL_MOLES(currentrun, offset), AIR_PUSH_MOLES_MIN)

			var/turf/simulated/simulated_turf = turf
			if(istype(simulated_turf))
				if(isnull(simulated_turf.wind_tick))
					// Didn't have wind before, add it.
					windy_tiles += simulated_turf
				simulated_turf.wind_tick = milla_tick
				simulated_turf.wind_x = x_flow
				simulated_turf.wind_y = y_flow
				simulated_turf.wind_strength = wind_strength
			if(wind_strength >= AIR_PUSH_MIN_STRENGTH)
				turf.high_pressure_movements(x_flow, y_flow, wind_strength)

		currentrun.len -= MILLA_INTERESTING_TILE_SIZE
		if(MC_TICK_CHECK)
			return

/// Puts the condensed water of the record at `offset` of a flat list from MILLA on its turf and takes it out of the record.
/datum/controller/subsystem/air/proc/land_condensed_moles(list/records, offset)
	var/moles = records[offset + MILLA_INDEX_CONDENSED_MOLES]
	if(!moles)
		return
	records[offset + MILLA_INDEX_CONDENSED_MOLES] = 0
	var/turf/simulated/tile = records[offset + MILLA_INDEX_TURF]
	if(istype(tile))
		tile.add_floor_water(moles / POOL_MOLES_PER_LITRE, records[offset + MILLA_INDEX_TEMPERATURE])

/// Puts the condensed water of all the records of a flat list from MILLA on their turfs.
/datum/controller/subsystem/air/proc/land_condensation(list/records)
	for(var/offset in 0 to length(records) - MILLA_INTERESTING_TILE_SIZE step MILLA_INTERESTING_TILE_SIZE)
		land_condensed_moles(records, offset)

/datum/controller/subsystem/air/proc/process_hotspots(resumed = 0)
	if(!resumed)
		src.currentrun = hotspots
		src.new_hotspots = list()
		hotspot_count = length(src.currentrun)

	var/update_interval = max(1, floor(hotspot_count / 1000))
	var/effect_now = effect_clock
	var/effect_wait = machinery_wait
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	var/list/new_hotspots = src.new_hotspots
	// update_hotspot() puts each hotspot's exposure and visual update off until the MILLA tick runs.
	deferring_effects = TRUE
	while(length(currentrun))
		var/turf/simulated/simulated_turf = currentrun[length(currentrun)]

		if(!istype(simulated_turf))
			currentrun.len--
			continue

		// Each hotspot updates once per machinery_wait, in the cycles its tile's phase falls in, as its HOT effects do.
		if(!AIR_EFFECT_DUE(simulated_turf, simulated_turf.hotspot_effect_time, effect_now, effect_wait))
			new_hotspots += simulated_turf
		else
			simulated_turf.hotspot_effect_time = effect_now
			if(simulated_turf.update_hotspot(update_interval))
				// Is still a hotspot, keep it.
				new_hotspots += simulated_turf

		currentrun.len--

		if(MC_TICK_CHECK)
			deferring_effects = FALSE
			return

	deferring_effects = FALSE
	hotspots = new_hotspots

/// Adds the wind throws allowed since the last refill at `now`, air_push_throw_cap per game second, keeping at most AIR_PUSH_THROW_CARRY worth and never less than one throw.
/datum/controller/subsystem/air/proc/refill_air_push_throws(now)
	var/carry = air_push_throw_cap > 0 ? max(1, air_push_throw_cap * AIR_PUSH_THROW_CARRY / (1 SECONDS)) : 0
	air_push_throw_budget = min(air_push_throw_budget + air_push_throw_cap * (now - air_push_throw_refill_time) / (1 SECONDS), carry)
	air_push_throw_refill_time = now

/// Copies the wind push settings from the config, so the push does not look them up per atom.
/datum/controller/subsystem/air/proc/load_air_push_config()
	air_pull = CONFIG_GET(number/air_pull)
	air_push_force_scale = CONFIG_GET(number/air_push_force_scale) * air_pull
	air_push_r_sound = CONFIG_GET(number/air_push_r_sound)
	air_push_r_stagger = CONFIG_GET(number/air_push_r_stagger)
	air_push_r_slip = CONFIG_GET(number/air_push_r_slip)
	air_push_r_throw = CONFIG_GET(number/air_push_r_throw)
	air_push_throw_cap = CONFIG_GET(number/air_push_throw_cap)

#ifdef UNIT_TESTS
/// Whether SSair is in a stage that reads windy tiles' air for the wind (interesting tiles or windy tiles); the stage defines are undefined outside this file.
/datum/controller/subsystem/air/proc/in_wind_stage()
	return state == SS_RUNNING && (currentpart == SSAIR_INTERESTING_TILES || currentpart == SSAIR_WINDY_TILES)

/// Puts SSair in a cycle at its MILLA spawn part, so the next `fire(TRUE)` goes straight to the spawn. Returns FALSE if a sleeping callback would make that fire return before the spawn.
/datum/controller/subsystem/air/proc/enter_milla_spawn_part()
	in_cycle = TRUE
	currentpart = SSAIR_MILLA_TICK
	return !length(sleepers)
#endif

/datum/controller/subsystem/air/proc/process_windy_tiles(resumed = 0)
	if(!resumed)
		src.currentrun = windy_tiles
		new_windy_tiles = list()
		windy_tile_count = length(windy_tiles)
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/turf/simulated/simulated_turf = currentrun[length(currentrun)]
		currentrun.len--

		if(!istype(simulated_turf))
			continue

		if(simulated_turf.update_wind())
			// Still has wind, keep it.
			new_windy_tiles += simulated_turf

		if(MC_TICK_CHECK)
			return

	windy_tiles = new_windy_tiles

/datum/controller/subsystem/air/proc/process_pressure_overlay(resumed = 0)
	if(!resumed)
		currentrun = list(get_tracked_pressure_tiles(), pressure_hud_users)
		pressure_hud_users = list()

	//cache for sanic speed (lists are references anyways)
	var/list/tracked_tiles = currentrun[1]
	while(length(tracked_tiles))
		var/x = tracked_tiles[length(tracked_tiles) - 3]
		var/y = tracked_tiles[length(tracked_tiles) - 2]
		var/z = tracked_tiles[length(tracked_tiles) - 1]
		var/pressure = tracked_tiles[length(tracked_tiles) - 0]
		tracked_tiles.len -= 4

		var/turf/tile = locate(x, y, z)
		if(istype(tile))
			var/obj/effect/abstract/pressure_overlay/pressure_overlay = tile.ensure_pressure_overlay()
			var/ratio = pressure / ONE_ATMOSPHERE
			pressure_overlay.overlay.color = rgb((1 - ratio) * 255, 0, ratio * 255)
			pressure_overlay.overlay.alpha = pressure_overlay_alpha

		if(MC_TICK_CHECK)
			return

	var/datum/atom_hud/data/pressure/hud = GLOB.huds[DATA_HUD_PRESSURE]
	//cache for sanic speed (lists are references anyways)
	var/list/users = currentrun[2]
	while(length(users))
		var/mob/user = users[length(users)]
		var/turf/oldloc = users[user]
		users.len--

		if(!istype(user) || QDELETED(user) || isnull(user.client) || !istype(oldloc))
			continue

		if(user in hud.hud_users_all_z_levels)
			var/turf/newloc = get_turf(user)
			if(oldloc == newloc)
				// Ya ain't moved, son. Ya get the same tiles ya already had.
				continue
			clear_pressure_hud(user, oldloc, FALSE)
			add_pressure_hud(user, oldloc, FALSE)
			pressure_hud_users[user] = newloc
		else
			clear_pressure_hud(user, oldloc, TRUE)

		if(MC_TICK_CHECK)
			return

	for(var/mob/user in hud.hud_users_all_z_levels)
		if(isnull(user.client))
			continue

		track_pressure_tiles(user, PRESSURE_HUD_LOAD_RADIUS)
		if(!(user in pressure_hud_users))
			pressure_hud_users[user] = get_turf(user)

	// Clean up currentrun so we don't confuse the next step.
	currentrun = list()

/datum/controller/subsystem/air/proc/clear_pressure_hud(mob/user, turf/oldloc, full_clear)
	if(!istype(oldloc) || isnull(user.client))
		return
	var/turf/newloc = get_turf(user)
	if(!istype(newloc))
		full_clear = TRUE
	else if(oldloc.z != newloc.z)
		full_clear = TRUE

	for(var/x in oldloc.x - PRESSURE_HUD_RADIUS to oldloc.x + PRESSURE_HUD_RADIUS)
		if(x < 1 || x > world.maxx)
			continue
		for(var/y in oldloc.y - PRESSURE_HUD_RADIUS to oldloc.y + PRESSURE_HUD_RADIUS)
			if(y < 1 || y > world.maxy)
				continue
			if(!full_clear && abs(newloc.x - x) <= PRESSURE_HUD_RADIUS && abs(newloc.y - y) <= PRESSURE_HUD_RADIUS)
				continue

			var/turf/tile = locate(x, y, oldloc.z)
			var/obj/effect/abstract/pressure_overlay/pressure_overlay = tile.ensure_pressure_overlay()
			user.client.images -= pressure_overlay.overlay

/datum/controller/subsystem/air/proc/add_pressure_hud(mob/user, turf/oldloc, full_send)
	var/turf/newloc = get_turf(user)
	if(!istype(newloc) || isnull(user.client))
		return
	if(!istype(oldloc))
		full_send = TRUE
	else if(oldloc.z != newloc.z)
		full_send = TRUE
	for(var/x in newloc.x - PRESSURE_HUD_RADIUS to newloc.x + PRESSURE_HUD_RADIUS)
		if(x < 1 || x > world.maxx)
			continue
		for(var/y in newloc.y - PRESSURE_HUD_RADIUS to newloc.y + PRESSURE_HUD_RADIUS)
			if(y < 1 || y > world.maxy)
				continue
			if(!full_send && abs(oldloc.x - x) <= PRESSURE_HUD_RADIUS && abs(oldloc.y - y) <= PRESSURE_HUD_RADIUS)
				continue

			var/turf/tile = locate(x, y, newloc.z)
			var/obj/effect/abstract/pressure_overlay/pressure_overlay = tile.ensure_pressure_overlay()
			user.client.images += pressure_overlay.overlay

/datum/controller/subsystem/air/proc/process_bound_mixtures(resumed = 0)
	if(!resumed)
		original_bound_mixtures = length(bound_mixtures)
		last_bound_mixtures = length(bound_mixtures)
	// Note that we do NOT copy this list to src.currentrun. We're fine with things being added to it as we work, because it all needs to get written before the next MILLA tick.
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = bound_mixtures
	added_bound_mixtures = length(currentrun) - last_bound_mixtures
	while(length(currentrun))
		var/datum/gas_mixture/bound_to_turf/mixture = currentrun[length(currentrun)]
		currentrun.len--
		mixture.synchronized = FALSE
		if(mixture.dirty)
			// This is one of two places expected to call this otherwise-unsafe method.
			mixture.private_unsafe_write()
			mixture.dirty = FALSE
		if(MC_TICK_CHECK)
			last_bound_mixtures = length(bound_mixtures)
			return

/datum/controller/subsystem/air/proc/setup_turfs(turf/low_corner = locate(1, 1, 1), turf/high_corner = locate(world.maxx, world.maxy, world.maxz))
	for(var/turf/turf as anything in block(low_corner, high_corner))
		turf.Initialize_Atmos(milla_tick)
	milla_load_turfs(low_corner, high_corner)
	for(var/turf/turf as anything in block(low_corner, high_corner))
		turf.milla_data.len = 0
		turf.milla_data = null

/datum/controller/subsystem/air/proc/setup_atmos_machinery(list/machines_to_init)
	var/watch = start_watch()
	log_startup_progress("Initializing atmospherics machinery...")
	var/count = _setup_atmos_machinery(machines_to_init)
	log_startup_progress("Initialized [count] atmospherics machines in [stop_watch(watch)]s.")

// this underscored variant is so that we can have a means of late initing
// atmos machinery without a loud announcement to the world
/datum/controller/subsystem/air/proc/_setup_atmos_machinery(list/machines_to_init)
	var/count = 0
	for(var/obj/machinery/atmospherics/atmos_machine in machines_to_init)
		atmos_machine.atmos_init()
		count++
		CHECK_TICK
	return count

//this can't be done with setup_atmos_machinery() because
//	all atmos machinery has to initalize before the first
//	pipenet can be built.
/datum/controller/subsystem/air/proc/setup_pipenets(list/pipes)
	var/watch = start_watch()
	log_startup_progress("Initializing pipe pipenets...")
	var/count = _setup_pipenets(pipes)
	log_startup_progress("Initialized [count] pipenets in [stop_watch(watch)]s.")

// An underscored wrapper that exists for the same reason
// the machine init wrapper does
/datum/controller/subsystem/air/proc/_setup_pipenets(list/pipes)
	var/count = 0
	for(var/obj/machinery/atmospherics/machine in pipes)
		machine.build_network()
		count++
	return count


/datum/controller/subsystem/air/proc/setup_template_machinery(list/atmos_machines)
	for(var/obj/machinery/atmospherics/AM as anything in atmos_machines)
		AM.atmos_init()
		CHECK_TICK

	for(var/obj/machinery/atmospherics/AM as anything in atmos_machines)
		AM.build_network()
		CHECK_TICK

/datum/controller/subsystem/air/proc/bind_turf(turf/tile, list/milla_tile = null)
	var/datum/gas_mixture/bound_to_turf/turf_air = new()
	tile.bound_air = turf_air
	turf_air.bound_turf = tile
	if(isnull(milla_tile))
		milla_tile = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(tile, milla_tile)
	turf_air.copy_from_milla(milla_tile)
	// A bind while a MILLA tick runs holds air from before the tick, so it is stamped half a tick back, as in /turf/proc/get_air().
	turf_air.lastread = milla_idle ? milla_tick : milla_tick - 0.5
	turf_air.dirty = FALSE
	turf_air.synchronized = FALSE

/// Asks MILLA to put this tile in watched_tiles. Returns where its values start in that list, minus one.
/datum/controller/subsystem/air/proc/watch_tile(turf/T)
	// MILLA reuses slots, so what we fetched for this run can't be trusted any more.
	watched_tiles = null
	return (milla_watch_tile(T) - 1) * MILLA_WATCHED_TILE_SIZE

/// Stops watching a tile, takes what watch_tile() returned.
/datum/controller/subsystem/air/proc/unwatch_tile(offset)
	watched_tiles = null
	milla_unwatch_tile(offset / MILLA_WATCHED_TILE_SIZE + 1)

/// Similar to addtimer, but triggers once MILLA enters synchronous mode.
/datum/controller/subsystem/air/proc/synchronize(datum/milla_safe/callback)
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)

	// Just in case someone is naughty and decides to sleep, make sure that this method runs fully anyway.
	set waitfor = FALSE

	if(milla_idle)
		var/was_safe = SSair.in_milla_safe_code
		SSair.in_milla_safe_code = TRUE
		// This is one of four intended places to call this otherwise-unsafe proc.
		callback.private_unsafe_invoke()
		SSair.in_milla_safe_code = was_safe
		return

	waiting_for_sync += callback

/// Similar to addtimer, but triggers once MILLA enters synchronous mode. This version allows for sleeping if it's absolutely necessary.
/datum/controller/subsystem/air/proc/sleepable_synchronize(datum/milla_safe_must_sleep/callback)
	if(length(sleepers))
		sleepers += callback
		// This is one of four intended places to call this otherwise-unsafe proc.
		callback.private_unsafe_invoke()
		sleepers -= callback
		return
	sleepable_waiting_for_sync += callback

/datum/controller/subsystem/air/proc/is_in_milla_safe_code()
	return in_milla_safe_code || length(sleepers) > 0

/datum/controller/subsystem/air/proc/on_milla_tick_finished()
	milla_idle = TRUE
	run_sleepless_callbacks()
	run_sleeping_callbacks()

/datum/controller/subsystem/air/proc/run_sleepless_callbacks()
	// Just in case someone is naughty and decides to sleep, make sure that this method runs fully anyway.
	set waitfor = FALSE
	in_milla_safe_code = TRUE
	for(var/datum/milla_safe/callback as anything in waiting_for_sync)
		// This is one of four intended places to call this otherwise-unsafe proc.
		callback.private_unsafe_invoke()
	waiting_for_sync.Cut()
	in_milla_safe_code = FALSE

/datum/controller/subsystem/air/proc/run_sleeping_callbacks()
	in_milla_safe_code = TRUE
	for(var/datum/milla_safe_must_sleep/callback as anything in sleepable_waiting_for_sync)
		sleepers += callback
		// This is one of four intended places to call this otherwise-unsafe proc.
		callback.private_unsafe_invoke()
		sleepers -= callback
	sleepable_waiting_for_sync.Cut()
	in_milla_safe_code = FALSE

/datum/controller/subsystem/air/proc/has_sleeper(datum/milla_safe_must_sleep/sleeper)
	return sleeper in sleepers

/datum/controller/subsystem/air/proc/generate_atmos()
	atmos_gen = list()
	var/list/environments = list()
	for(var/datum/atmosphere/atmostype as anything in subtypesof(/datum/atmosphere))
		var/datum/atmosphere/atmosphere = new atmostype()
		atmos_gen[atmosphere.id] = atmosphere
		environments[atmosphere.id] = atmosphere.env_id

	SSmapping.environments = environments

/// Takes a gas string, returns the matching mutable gas_mixture
/datum/controller/subsystem/air/proc/parse_gas_string(gas_string, gastype = /datum/gas_mixture)
	var/datum/gas_mixture/cached = strings_to_mix["[gas_string]-[gastype]"]

	if(cached)
		if(istype(cached, /datum/gas_mixture/immutable))
			return cached
		return cached.copy()

	var/datum/gas_mixture/canonical_mix = new gastype()
	// We set here so any future key changes don't fuck us
	strings_to_mix["[gas_string]-[gastype]"] = canonical_mix
	gas_string = preprocess_gas_string(gas_string)

	var/list/gas = params2list(gas_string)
	if(gas["TEMP"])
		canonical_mix.set_temperature(text2num(gas["TEMP"]))
		gas -= "TEMP"
	else // if we do not have a temp in the new gas mix lets assume room temp.
		canonical_mix.set_temperature(T20C)
	var/list/cached_moles = canonical_mix.moles
	for(var/id in gas)
		var/path = id
		if(!ispath(path))
			path = gas_id2path(path) //a lot of these strings can't have embedded expressions (especially for mappers), so support for IDs needs to stick around
		cached_moles[path] = text2num(gas[id])

	if(istype(canonical_mix, /datum/gas_mixture/immutable))
		return canonical_mix
	return canonical_mix.copy()

/datum/controller/subsystem/air/proc/preprocess_gas_string(gas_string)
	if(!atmos_gen)
		generate_atmos()
	if(!atmos_gen[gas_string])
		return gas_string
	var/datum/atmosphere/mix = atmos_gen[gas_string]
	return mix.gas_string

/proc/milla_tick_finished()
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)

	SSair.on_milla_tick_finished()

/proc/milla_tick_error(err)
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)

	log_debug(err)
	var/msg = "MILLA has crashed. SSair will stop running, and all atmospherics will stop functioning. Every turf will report as full of breathable air, and all fires will be extinguished. Shuttle call highly recommended."
	to_chat(GLOB.admins, span_boldannounceooc("[msg]"))
	log_world(msg)

	// Disable firing.
	SSair.ss_flags |= SS_NO_FIRE
	// Disable fire, too.
	for(var/turf/simulated/simuleated_turf in SSair.hotspots)
		QDEL_NULL(simuleated_turf.active_hotspot)

/// MILLA couldn't read `tile`, so it read as breathable air. Called by name from MILLA at most once a minute, with the `count` of failed reads since the last call.
/proc/milla_read_failed(turf/tile, error, count)
	// SSair is off, and the admins already know.
	if(SSair.ss_flags & SS_NO_FIRE)
		return
	// Not stack_trace(): a runtime raised inside a library call reaches world/Error() without its text.
	log_runtime(EXCEPTION("MILLA couldn't read [tile] [COORD(tile)], it read as breathable air: [error]. Failed reads since the last report: [count]."))

/// Create a subclass of this and implement `on_run` to manipulate tile air safely.
/datum/milla_safe
	var/run_args = list()

/// All subclasses should implement this.
/datum/milla_safe/proc/on_run(...)
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)

	CRASH("[src.type] does not implement on_run")

/// Call this to make the subclass run when it's safe to do so. Args will be passed to on_run.
/datum/milla_safe/proc/invoke_async(...)
	run_args = args.Copy()
	SSair.synchronize(src)

/// Do not call this yourself. This is what is called to run your code from a safe context.
/datum/milla_safe/proc/private_unsafe_invoke()
	soft_assert_safe()
	on_run(arglist(run_args))

/// Used internally to check that we're running safely, but without breaking things worse if we aren't.
/datum/milla_safe/proc/soft_assert_safe()
	ASSERT(SSair.is_in_milla_safe_code())

/// Fetch the air for a turf. Only use from `on_run`.
/datum/milla_safe/proc/get_turf_air(turf/T)
	RETURN_TYPE(/datum/gas_mixture)
	soft_assert_safe()
	// This is one of two intended places to call this otherwise-unsafe proc.
	var/datum/gas_mixture/bound_to_turf/air = T.private_unsafe_get_air()
	if(T.atmos_mode == ATMOS_MODE_SPACE)
		return air
	if(air.lastread < SSair.milla_tick)
		var/list/milla_tile = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(T, milla_tile)
		air.copy_from_milla(milla_tile)
		air.lastread = SSair.milla_tick
		air.dirty = FALSE
	if(!air.synchronized)
		air.synchronized = TRUE
		SSair.bound_mixtures += air
	return air

/// Add air to a turf. Only use from `on_run`.
/datum/milla_safe/proc/add_turf_air(turf/T, datum/gas_mixture/air)
	var/datum/gas_mixture/turf_air = get_turf_air(T)
	turf_air.merge(air)

/// Completely replace the air for a turf. Only use from `on_run`.
/datum/milla_safe/proc/set_turf_air(turf/T, datum/gas_mixture/air)
	var/datum/gas_mixture/turf_air = get_turf_air(T)
	turf_air.copy_from(air)

/// Create a subclass of this and implement `on_run` to manipulate tile air safely. ONLY USE THIS VERSION IF YOU CAN'T AVOID SLEEPING; it will delay atmos ticks!
/datum/milla_safe_must_sleep
	var/run_args = list()

/// All subclasses should implement this.
/datum/milla_safe_must_sleep/proc/on_run(...)
	CRASH("[src.type] does not implement on_run")

/// Call this to make the subclass run when it's safe to do so. Args will be passed to on_run.
/datum/milla_safe_must_sleep/proc/invoke_async(...)
	run_args = args.Copy()
	SSair.sleepable_synchronize(src)

/// Do not call this yourself. This is what is called to run your code from a safe context.
/datum/milla_safe_must_sleep/proc/private_unsafe_invoke()
	soft_assert_safe()
	on_run(arglist(run_args))

/// Used internally to check that we're running safely, but without breaking things worse if we aren't.
/datum/milla_safe_must_sleep/proc/soft_assert_safe()
	ASSERT(SSair.has_sleeper(src))

/// Fetch the air for a turf. Only use from `on_run`.
/datum/milla_safe_must_sleep/proc/get_turf_air(turf/T)
	RETURN_TYPE(/datum/gas_mixture)
	soft_assert_safe()
	// This is one of two intended places to call this otherwise-unsafe proc.
	var/datum/gas_mixture/bound_to_turf/air = T.private_unsafe_get_air()
	if(T.atmos_mode == ATMOS_MODE_SPACE)
		return air
	if(air.lastread < SSair.milla_tick)
		var/list/milla_tile = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(T, milla_tile)
		air.copy_from_milla(milla_tile)
		air.lastread = SSair.milla_tick
		air.dirty = FALSE
	if(!air.synchronized)
		air.synchronized = TRUE
		SSair.bound_mixtures += air
	return air

/// Add air to a turf. Only use from `on_run`.
/datum/milla_safe_must_sleep/proc/add_turf_air(turf/T, datum/gas_mixture/air)
	var/datum/gas_mixture/turf_air = get_turf_air(T)
	turf_air.merge(air)

/// Completely replace the air for a turf. Only use from `on_run`.
/datum/milla_safe_must_sleep/proc/set_turf_air(turf/T, datum/gas_mixture/air)
	var/datum/gas_mixture/turf_air = get_turf_air(T)
	turf_air.copy_from(air)

#undef SSAIR_PIPENETS
#undef SSAIR_ATMOSMACHINERY
#undef SSAIR_INTERESTING_TILES
#undef SSAIR_HOTSPOTS
#undef SSAIR_WINDY_TILES
#undef SSAIR_BOUND_MIXTURES
#undef SSAIR_PRESSURE_OVERLAY
#undef SSAIR_MILLA_TICK
#undef SSAIR_EFFECTS
#undef AIR_EFFECT_PHASES
#undef AIR_EFFECT_WINDOW
#undef AIR_EFFECT_DUE
