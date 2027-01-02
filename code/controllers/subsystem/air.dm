#define SSAIR_PIPENETS 2
#define SSAIR_ATMOSMACHINERY 3
#define SSAIR_INTERESTING_TILES 4
#define SSAIR_HOTSPOTS 5
#define SSAIR_WINDY_TILES 6
#define SSAIR_BOUND_MIXTURES 7
#define SSAIR_PRESSURE_OVERLAY 8
#define SSAIR_MILLA_TICK 9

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

	/// How long we actually wait between ticks. Will round up to the next server tick.
	var/self_wait = 0.15 SECONDS
	/// MC seems to not be good at tracking whether SSair pauses, so track that ourselves.
	var/was_paused = FALSE
	/// And that means we also nee a replacement for times_fired.
	var/milla_tick = 0

	/// When did we last finish running a complete tick?
	var/last_complete_tick = 0
	/// When did we last start a tick?
	var/last_tick_start = 0

	/// How long we took for a full pass through the subsystem. Custom-tracked version of `cost`.
	var/datum/resumable_cost_counter/cost_full = new()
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
	/// The cost of a pass through building pipenets, shown in SS Info's C block as DPN.
	var/datum/resumable_cost_counter/cost_pipenets_to_build = new()
	/// The cost of a pass through atmos machinery, shown in SS Info's C block as AM.
	var/datum/resumable_cost_counter/cost_atmos_machinery = new()
	/// The cost of a pass through loading pressure tiles, shown in SS Info's C block as PT.
	var/datum/resumable_cost_counter/cost_pressure_tiles = new()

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
	var/list/rebuild_queue = list()
	/// Subservient to rebuild queue
	var/list/expansion_queue = list()
	/// The set of active pipenets. Length shown in SS Info as PN.
	var/list/networks = list()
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

	/// A list of atmos machinery to set up in Initialize.
	var/list/machinery_to_construct = list()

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

	var/list/pipe_init_dirs_cache = list()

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

/datum/controller/subsystem/air/get_cost()
	return cost_full.to_string()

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
	msg += "PTB:[cost_pipenets_to_build.to_string()]|"
	msg += "AM:[cost_atmos_machinery.to_string()]|"
	msg += "PT:[cost_pressure_tiles.to_string()]"
	msg += "} "
	msg += "BM:[original_bound_mixtures]+[added_bound_mixtures]|"
	msg += "IT:[interesting_tile_count]|"
	msg += "HS:[hotspot_count]|"
	msg += "WT:[windy_tile_count]|"
	msg += "PN:[length(networks)]|"
	msg += "AM:[length(atmos_machinery)]|"
	return msg.Join("")

/datum/controller/subsystem/air/get_metrics()
	. = ..()
	var/list/cust = list()
	cust["interesting turfs"] = interesting_tile_count
	cust["hotspots"] = hotspot_count
	cust["windy turfs"] = windy_tile_count
	cust["milla tick ms"] = cost_milla_tick
	.["cost"] = cost_full.last_complete_ms
	.["custom"] = cust

/datum/controller/subsystem/air/Initialize()
	in_milla_safe_code = TRUE
	gas_reactions = init_gas_reactions()
	setup_turfs()
	turfs_loaded = TRUE
	setup_atmos_machinery(SSmachines.get_by_type(/obj/machinery/atmospherics))
	setup_pipenets(SSmachines.get_by_type(/obj/machinery/atmospherics))
	atmos_handbooks_init()

	in_milla_safe_code = FALSE
	return SS_INIT_SUCCESS

/datum/controller/subsystem/air/Recover()
	networks = SSair.networks
	rebuild_queue = SSair.rebuild_queue
	expansion_queue = SSair.expansion_queue
	atmos_machinery = SSair.atmos_machinery
	machinery_to_construct = SSair.machinery_to_construct
	currentrun = SSair.currentrun
	currentpart = SSair.currentpart
	milla_idle = SSair.milla_idle
	turfs_loaded = SSair.turfs_loaded
	hotspots = SSair.hotspots
	gas_reactions = SSair.gas_reactions
	atmos_gen = SSair.atmos_gen
	pipe_init_dirs_cache = SSair.pipe_init_dirs_cache

/datum/controller/subsystem/air/pause()
	was_paused = TRUE
	return ..()

/datum/controller/subsystem/air/Shutdown()
	while(!milla_idle)
		sleep(1)
	return ..()

/datum/controller/subsystem/air/fire(resumed = 0)
	// All atmos stuff assumes MILLA is synchronous. Ensure it actually is.
	var/now = world.timeofday + (world.tick_lag * world.tick_usage) / 100
	var/elapsed = now - last_complete_tick
	if(!milla_idle || length(sleepers) || (elapsed >= 0 && elapsed < self_wait))
		return

	if(last_tick_start <= last_complete_tick)
		last_tick_start = now
		time_slept.record_progress(max(0, elapsed) * 100, TRUE)

		// Run the sleepless callbacks again in case more showed up since on_milla_tick_finished()
		run_sleepless_callbacks()

	fire_sleepless(resumed || was_paused)

/datum/controller/subsystem/air/proc/fire_sleepless(resumed)
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)
	in_milla_safe_code = TRUE
	was_paused = FALSE

	var/timer = TICK_USAGE_REAL

	// Every time we fire, we want to make sure pipenets are rebuilt. The game state could have changed between each fire() proc call
	// and anything missing a pipenet can lead to unintended behaviour at worse and various runtimes at best.
	if(length(rebuild_queue) || length(expansion_queue))
		timer = TICK_USAGE_REAL
		process_rebuilds()
		//This does mean that the apperent rebuild costs fluctuate very quickly, this is just the cost of having them always process, no matter what
		cost_pipenets_to_build.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), state != SS_PAUSED && state != SS_PAUSING)
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0

	if(currentpart == SSAIR_PIPENETS || !resumed)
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

		process_atmos_machinery(resumed)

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
		timer = TICK_USAGE_REAL

		spawn_milla_tick_thread()
		milla_tick++
		milla_idle = FALSE

		cost_milla_tick = MC_AVERAGE(cost_milla_tick, get_milla_tick_time())
		cost_full.record_progress(TICK_DELTA_TO_MS(TICK_USAGE_REAL - timer), FALSE)
		if(state == SS_PAUSED || state == SS_PAUSING)
			in_milla_safe_code = FALSE
			return
		resumed = 0

	last_complete_tick = world.timeofday + (world.tick_lag * world.tick_usage) / 100
	cost_full.record_progress(0, TRUE)
	in_milla_safe_code = FALSE

/datum/controller/subsystem/air/proc/process_rebuilds()
	//Yes this does mean rebuilding pipenets can freeze up the subsystem forever, but if we're in that situation something else is very wrong
	var/list/currentrun = rebuild_queue
	while(currentrun.len || length(expansion_queue))
		while(currentrun.len && !length(expansion_queue)) //If we found anything, process that first
			var/obj/machinery/atmospherics/remake = currentrun[currentrun.len]
			currentrun.len--
			if(!remake)
				continue
			remake.rebuild_pipes()
			if(MC_TICK_CHECK)
				return

		var/list/queue = expansion_queue
		while(queue.len)
			var/list/pack = queue[queue.len]
			//We operate directly with the pipeline like this because we can trust any rebuilds to remake it properly
			var/datum/pipeline/linepipe = pack[SSAIR_REBUILD_PIPELINE]
			var/list/border = pack[SSAIR_REBUILD_QUEUE]
			expand_pipeline(linepipe, border)
			if(length(border)) //expand_pipeline failed a tick check before finishing, resume it next fire
				return

			linepipe.building = FALSE
			queue.len--
			// machinery was claimed by another pipeline before we could expand somehow, check if it has no pipes or machines left we can just delete it
			if(!length(linepipe.members) && !length(linepipe.other_atmos_machines))
				qdel(linepipe)
			if(MC_TICK_CHECK)
				return

///Rebuilds a pipeline by expanding outwards, while yielding when sane
/datum/controller/subsystem/air/proc/expand_pipeline(datum/pipeline/net, list/border)
	while(border.len)
		var/obj/machinery/atmospherics/borderline = border[border.len]
		border.len--

		var/list/result = borderline.pipeline_expansion(net)
		if(!length(result))
			continue
		for(var/obj/machinery/atmospherics/considered_device in result)
			if(!istype(considered_device, /obj/machinery/atmospherics/pipe))
				considered_device.set_pipenet(net, borderline)
				net.add_machinery_member(considered_device)
				continue
			var/obj/machinery/atmospherics/pipe/item = considered_device
			if(net.members.Find(item))
				continue
			if(item.parent)
				var/static/pipenetwarnings = 10
				if(pipenetwarnings > 0)
					//log_mapping("build_pipeline(): [item.type] added to a pipenet while still having one. (pipes leading to the same spot stacking in one turf) around [AREACOORD(item)].")
					pipenetwarnings--
					//if(pipenetwarnings == 0)
						//log_mapping("build_pipeline(): further messages about pipenets will be suppressed")

			net.members += item
			border += item

			net.air.volume += item.volume
			net.alert_pressure = min(net.alert_pressure, item.alert_pressure)
			item.replace_pipenet(item.parent, net)

			if(item.air_temporary)
				net.air.merge(item.air_temporary)
				item.air_temporary = null

		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/air/proc/process_pipenets(resumed = 0)
	if(!resumed)
		src.currentrun = networks.Copy()
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/datum/pipeline/thing = currentrun[length(currentrun)]
		currentrun.len--
		if(thing)
			thing.process()
		else
			networks.Remove(thing)
		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/air/proc/process_atmos_machinery(resumed = 0)
	var/seconds = wait * 0.1

	if(!resumed)
		src.currentrun = atmos_machinery.Copy()

	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	//var/list/supermatters = list()

	while(length(currentrun))
		var/obj/machinery/atmospherics/atmos_machine = currentrun[length(currentrun)]
		currentrun.len--

		if(!atmos_machine || (atmos_machine.process_atmos(seconds) == PROCESS_KILL))
			atmos_machinery.Remove(atmos_machine)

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
		// Fetch the list of interesting tiles from MILLA.
		src.currentrun = get_interesting_atmos_tiles()
		interesting_tile_count = length(src.currentrun) / MILLA_INTERESTING_TILE_SIZE
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	while(length(currentrun))
		// Pop a tile off the list.
		var/offset = length(currentrun) - MILLA_INTERESTING_TILE_SIZE
		var/turf/turf = currentrun[offset + MILLA_INDEX_TURF]
		if(!istype(turf))
			currentrun.len -= MILLA_INTERESTING_TILE_SIZE
			if(MC_TICK_CHECK)
				return
			continue

		var/reasons = currentrun[offset + MILLA_INDEX_INTERESTING_REASONS]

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
			if(temperature < WATER_VAPOR_CONDENSATION_POINT && istype(simulated_turf))
				simulated_turf.MakeSlippery(temperature > WATER_VAPOR_DEPOSITION_POINT ? TURF_WET_WATER : TURF_WET_ICE, 7.9 SECONDS, randfloat(7.9 SECONDS, 8.2 SECONDS))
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
			if(istype(simulated_turf))
				if(isnull(simulated_turf.active_hotspot))
					// Wasn't an active hotspot before, add it.
					hotspots += simulated_turf
				else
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

				turf.temperature_expose(temperature)
				var/radiated_temperature = temperature * FIRE_SPREAD_RADIOSITY_SCALE
				for(var/direction in GLOB.cardinal)
					var/turf/simulated/wall/wall = get_step(turf, direction)
					if(istype(wall))
						wall.adjacent_fire_act(radiated_temperature)

				for(var/atom/movable/item in turf)
					if(item.cares_about_temperature || !isnull(item.reagents))
						item.temperature_expose(temperature, CELL_VOLUME)

		if(reasons & MILLA_INTERESTING_REASON_WIND)
			var/x_flow = currentrun[offset + MILLA_INDEX_AIRFLOW_X]
			var/y_flow = currentrun[offset + MILLA_INDEX_AIRFLOW_Y]

			var/turf/simulated/simulated_turf = turf
			if(istype(simulated_turf))
				if(isnull(simulated_turf.wind_tick))
					// Didn't have wind before, add it.
					windy_tiles += simulated_turf
				simulated_turf.wind_tick = milla_tick
				simulated_turf.wind_x = x_flow
				simulated_turf.wind_y = y_flow
			turf.high_pressure_movements(x_flow, y_flow)

		currentrun.len -= MILLA_INTERESTING_TILE_SIZE
		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/air/proc/process_hotspots(resumed = 0)
	if(!resumed)
		src.currentrun = hotspots
		src.new_hotspots = list()
		hotspot_count = length(src.currentrun)

	var/update_interval = max(1, floor(hotspot_count / 1000))
	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	var/list/new_hotspots = src.new_hotspots
	while(length(currentrun))
		var/turf/simulated/simulated_turf = currentrun[length(currentrun)]

		if(!istype(simulated_turf))
			currentrun.len--
			continue

		if(simulated_turf.update_hotspot(update_interval))
			// Is still a hotspot, keep it.
			new_hotspots += simulated_turf

		currentrun.len--

		if(MC_TICK_CHECK)
			return

	hotspots = new_hotspots

/datum/controller/subsystem/air/proc/process_windy_tiles(resumed = 0)
	if(!resumed)
		src.currentrun = windy_tiles
		new_windy_tiles = list()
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
	for(var/obj/machinery/atmospherics/AM in pipes)
		var/datum/pipeline/build_target = AM.get_rebuild_target()
		while(build_target)
			build_target.build_pipeline_blocking(AM)
			build_target = AM.get_rebuild_target()
		count++
		CHECK_TICK
	return count


/datum/controller/subsystem/air/proc/setup_template_machinery(list/atmos_machines)
	var/obj/machinery/atmospherics/AM
	for(var/A in 1 to atmos_machines.len)
		AM = atmos_machines[A]
		AM.atmos_init()
		CHECK_TICK

	for(var/A in 1 to atmos_machines.len)
		AM = atmos_machines[A]
		var/datum/pipeline/build_target = AM.get_rebuild_target()
		while(build_target)
			build_target.build_pipeline_blocking(AM)
			build_target = AM.get_rebuild_target()
		CHECK_TICK

/datum/controller/subsystem/air/proc/bind_turf(turf/tile, list/milla_tile = null)
	var/datum/gas_mixture/bound_to_turf/turf_air = new()
	tile.bound_air = turf_air
	turf_air.bound_turf = tile
	if(isnull(milla_tile))
		milla_tile = new/list(MILLA_TILE_SIZE)
		get_tile_atmos(tile, milla_tile)
	turf_air.copy_from_milla(milla_tile)
	turf_air.lastread = src.milla_tick
	turf_air.dirty = FALSE
	turf_air.synchronized = FALSE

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

/**
 * Adds a given machine to the processing system for SSAIR_ATMOSMACHINERY processing.
 *
 * Arguments:
 * * machine - The machine to start processing. Can be any /obj/machinery.
 */
/datum/controller/subsystem/air/proc/start_processing_machine(obj/machinery/machine)
	if(machine.atmos_processing)
		return
	if(QDELETED(machine))
		stack_trace("We tried to add a garbage collecting machine to SSair. Don't")
		return
	machine.atmos_processing = TRUE
	atmos_machinery += machine

/**
 * Removes a given machine to the processing system for SSAIR_ATMOSMACHINERY processing.
 *
 * Arguments:
 * * machine - The machine to stop processing.
 */
/datum/controller/subsystem/air/proc/stop_processing_machine(obj/machinery/machine)
	if(!machine.atmos_processing)
		return
	machine.atmos_processing = FALSE
	atmos_machinery -= machine

	// If we're currently processing atmos machines, there's a chance this machine is in
	// the currentrun list, which is a cache of atmos_machinery. Remove it from that list
	// as well to prevent processing qdeleted objects in the cache.
	if(currentpart == SSAIR_ATMOSMACHINERY)
		currentrun -= machine

/datum/controller/subsystem/air/proc/add_to_rebuild_queue(obj/machinery/atmospherics/atmos_machine)
	if(istype(atmos_machine, /obj/machinery/atmospherics) && !atmos_machine.rebuilding)
		rebuild_queue += atmos_machine
		atmos_machine.rebuilding = TRUE

/datum/controller/subsystem/air/proc/add_to_expansion(datum/pipeline/line, starting_point)
	var/list/new_packet = new(SSAIR_REBUILD_QUEUE)
	new_packet[SSAIR_REBUILD_PIPELINE] = line
	new_packet[SSAIR_REBUILD_QUEUE] = list(starting_point)
	expansion_queue += list(new_packet)

/datum/controller/subsystem/air/proc/remove_from_expansion(datum/pipeline/line)
	for(var/list/packet in expansion_queue)
		if(packet[SSAIR_REBUILD_PIPELINE] == line)
			expansion_queue -= packet
			return

/datum/controller/subsystem/air/proc/get_init_dirs(type, dir, init_dir)

	if(!pipe_init_dirs_cache[type])
		pipe_init_dirs_cache[type] = list()

	if(!pipe_init_dirs_cache[type]["[init_dir]"])
		pipe_init_dirs_cache[type]["[init_dir]"] = list()

	if(!pipe_init_dirs_cache[type]["[init_dir]"]["[dir]"])
		var/obj/machinery/atmospherics/temp = new type(null, FALSE, dir, init_dir)
		pipe_init_dirs_cache[type]["[init_dir]"]["[dir]"] = temp.get_init_directions()
		qdel(temp)

	return pipe_init_dirs_cache[type]["[init_dir]"]["[dir]"]

/proc/milla_tick_finished()
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)

	SSair.on_milla_tick_finished()

/proc/milla_tick_error(err)
	// Any proc that wants MILLA to be synchronous should not sleep.
	SHOULD_NOT_SLEEP(TRUE)

	log_debug(err)
	var/msg = "MILLA has crashed. SSair will stop running, and all atmospherics will stop functioning. Every turf will report as full of breathable air, and all fires will be extinguished. Shuttle call highly recommended."
	to_chat(GLOB.admins, span_boldannounceooc("[msg]"), confidential = TRUE)
	log_world(msg)

	// Disable firing.
	SSair.ss_flags |= SS_NO_FIRE
	// Disable fire, too.
	for(var/turf/simulated/simuleated_turf in SSair.hotspots)
		QDEL_NULL(simuleated_turf.active_hotspot)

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
