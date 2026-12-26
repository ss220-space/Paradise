#define AALARM_PRESET_HUMAN 1 // Default
#define AALARM_PRESET_VOX 2 // Support Vox
#define AALARM_PRESET_COLDROOM 3 // Kitchen coldroom
#define AALARM_PRESET_SERVER 4 // Server coldroom

#define AALARM_REPORT_TIMEOUT 100

#define RCON_NO 1
#define RCON_AUTO 2
#define RCON_YES 3

/// 1000 joules equates to about 1 degree every 2 seconds for a single tile of air.
#define MAX_ENERGY_CHANGE 1000

#define MAX_TEMPERATURE 363.15 // 90C
#define MIN_TEMPERATURE 233.15 // -40C

/// An automatic refill gains pressure when a reading is at least this many kPa over the highest one of its try.
#define AUTO_REFILL_MIN_GAIN 0.1
/// Under this pressure in kPa, a reading must also gain at least half of the try's largest gain: over a hole each gain is smaller than the last, in a sealed room they stay the same.
#define AUTO_REFILL_LOW_PRESSURE 20
/// How long an automatic refill waits after its first try that stopped gaining pressure. Each further one doubles the wait.
#define AUTO_REFILL_RETRY_DELAY (2 MINUTES)
/// The longest wait between two tries of an automatic refill.
#define AUTO_REFILL_RETRY_DELAY_MAX (10 MINUTES)
/// The least time between the starts of two tries of an automatic refill.
#define AUTO_REFILL_COOLDOWN (10 SECONDS)

/// Over this temperature on its own tile an air alarm fights a fire by itself. The same limit as a wall fire alarm's.
#define FIRE_MODE_TEMPERATURE (T0C + 200)
/// The Fire mode stops siphoning once the air around the alarm is at most this hot.
#define FIRE_MODE_COOLED_TEMPERATURE (T0C + 60)
/// The Fire mode stops siphoning at this pressure in kPa: a refill then brings even very hot leftovers under the heat limit.
#define FIRE_MODE_EMPTY_PRESSURE 10
/// The least moles of burning gases on a tile the Fire mode still scrubs for.
#define FIRE_MODE_MIN_FUEL 0.1
/// The longest the Fire mode scrubs before it goes on although fuel is left, unless somebody picked it.
#define FIRE_MODE_MAX_SCRUB (5 MINUTES)
/// The longest the Fire mode siphons.
#define FIRE_MODE_MAX_SIPHON (3 MINUTES)

GLOBAL_LIST_INIT(aalarm_modes, list(
	"[AALARM_MODE_FILTERING]" = "Filtering",
	"[AALARM_MODE_DRAUGHT]" = "Draught",
	"[AALARM_MODE_PANIC]" = "Panic",
	"[AALARM_MODE_CYCLE]" = "Cycle",
	"[AALARM_MODE_SIPHON]" = "Siphon",
	"[AALARM_MODE_CONTAMINATED]" = "Contaminated",
	"[AALARM_MODE_REFILL]" = "Refill",
	"[AALARM_MODE_CUSTOM]" = "Custom",
	"[AALARM_MODE_OFF]" = "Off",
	"[AALARM_MODE_FLOOD]" = "Flood",
	"[AALARM_MODE_FIRE]" = "Fire",
))

/// The gases an air alarm's Fire mode scrubs out, weighted 1 each for values_dot().
GLOBAL_LIST_INIT(fire_mode_gases, list(
	/datum/gas/plasma = 1,
	/datum/gas/hydrogen = 1,
	/datum/gas/tritium = 1,
))

/obj/machinery/alarm
	name = "air alarm"
	icon = 'icons/obj/machines/monitors.dmi'
	icon_state = "alarm0"
	anchored = TRUE
	idle_power_usage = 4
	active_power_usage = 8
	power_channel = ENVIRON
	req_access = list(ACCESS_ATMOSPHERICS, ACCESS_ENGINE_EQUIP)
	max_integrity = 250
	integrity_failure = 80
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 100, FIRE = 90, ACID = 30)
	resistance_flags = FIRE_PROOF
	siemens_strength = 1
	frequency = ATMOS_VENTSCRUB
	/// Which MILLA tick were we initialized at?
	var/init_tick
	/// The tile MILLA is watching for us, so SSair can trip us on its machinery cycles, see watched_pressure_trips()
	var/turf/watched_turf
	/// Where that tile's values start in SSair.watched_tiles, minus one
	var/watched_offset
	var/alarm_id = null
	//var/skipprocess = 0 //Experimenting
	var/alarm_frequency = ATMOS_FIRE_FREQ
	var/remote_control = TRUE
	var/rcon_setting = RCON_AUTO
	var/rcon_time = 0
	var/locked = 1
	var/datum/wires/alarm/wires = null
	var/wiresexposed = FALSE // If it's been screwdrivered open.
	var/aidisabled = 0
	var/AAlarmwires = 31
	var/shorted = 0

	var/mode = AALARM_MODE_FILTERING
	var/preset = AALARM_PRESET_HUMAN
	var/area/alarm_area
	var/danger_level = ATMOS_ALARM_NONE
	var/alarmActivated = 0 // Manually activated (independent from danger level)

	var/buildstage = AIR_ALARM_WIRED

	var/target_temperature = T20C
	var/regulating_temperature = 0
	var/thermostat_state = FALSE

	var/list/TLV = list()
	/// Each gas in `TLV` with a lower limit, mapped to its danger level when the air holds none of it.
	/// Built by `tlv_changed()`.
	var/list/gas_minimum_dangers = list()

	/// TRUE from a low-pressure trip until the pressure is back or somebody picks a mode. Meanwhile process_auto_refill() switches us between Refill and Off.
	var/auto_refill = FALSE
	/// When the automatic refill last started a try, in world.time.
	var/refill_started
	/// When the automatic refill may start its next try, in world.time. During a try: INFINITY, unless something near our area changed air connectivity.
	var/next_refill_try
	/// How many readings this try took.
	var/refill_readings = 0
	/// How many tries of this automatic refill stopped gaining pressure.
	var/refill_failures = 0
	/// The highest pressure this try read.
	var/refill_highest_pressure = 0
	/// The most pressure this try gained between two readings.
	var/refill_largest_gain = 0
	/// Which of this try's readings gained nothing, one bit each, the last reading in the lowest bit.
	var/refill_stalls = NONE
	/// TRUE when the automatic refill follows our Fire mode: heat then doesn't stop it while no burning gas is left.
	var/refill_after_fire = FALSE

	/// TRUE while we are in the Fire mode because we tripped, not because somebody picked it.
	var/auto_fire = FALSE
	/// When our own Fire mode started, in world.time.
	var/fire_started
	/// When the Fire mode went over from scrubbing to siphoning, in world.time. Null before that.
	var/fire_siphon_started

	var/report_danger_level = TRUE


/obj/machinery/alarm/monitor
	report_danger_level = FALSE

// general syndicate access
/obj/machinery/alarm/syndicate
	report_danger_level = FALSE
	remote_control = FALSE
	req_access = list(ACCESS_SYNDICATE)

// alarm for admin spawn map
/obj/machinery/alarm/syndicate/pirate
	req_access = list(ACCESS_TRADE_SOL)

/obj/machinery/alarm/monitor/server
	preset = AALARM_PRESET_SERVER

/obj/machinery/alarm/server
	preset = AALARM_PRESET_SERVER

/obj/machinery/alarm/vox
	preset = AALARM_PRESET_VOX

/obj/machinery/alarm/kitchen_cold_room
	preset = AALARM_PRESET_COLDROOM

/obj/machinery/alarm/proc/apply_preset(no_cycle_after=0)
	// Propogate settings.
	for(var/obj/machinery/alarm/AA in alarm_area.machinery_cache)
		if(!(AA.stat & (NOPOWER|BROKEN)) && !AA.shorted && AA.preset != src.preset)
			AA.preset = preset
			apply_preset(AALARM_PRESET_HUMAN) // Only this air alarm should send a cycle.

	var/list/tlv_collection = calculate_tlv()

	switch(preset)
		if(AALARM_PRESET_VOX)
			tlv_collection[/datum/gas/oxygen] = new /datum/tlv/vox_oxygen()
			tlv_collection[/datum/gas/nitrogen] = new /datum/tlv/oxygen()
			tlv_collection[TLV_TEMPERATURE] = new /datum/tlv/vox_temperature()

		if(AALARM_PRESET_COLDROOM)
			tlv_collection[TLV_PRESSURE] = new /datum/tlv/cold_room_pressure()
			tlv_collection[TLV_TEMPERATURE] = new /datum/tlv/cold_room_temperature()

		if(AALARM_PRESET_SERVER)
			for(var/key in tlv_collection)
				tlv_collection[key] = new /datum/tlv/no_checks()
			tlv_collection[TLV_TEMPERATURE] = new /datum/tlv/server_temperature()

	TLV = tlv_collection
	tlv_changed()
	if(!no_cycle_after)
		mode = AALARM_MODE_CYCLE
		apply_mode()

/proc/calculate_tlv()
	var/list/tlv_collection = list()
	var/list/cached_gas_info = GLOB.meta_gas_info
	tlv_collection[TLV_PRESSURE] = new /datum/tlv/pressure
	tlv_collection[TLV_TEMPERATURE] = new /datum/tlv/temperature
	for(var/datum/gas/gas_path as anything in cached_gas_info[META_GAS_ID])
		if(ispath(gas_path, /datum/gas/oxygen))
			tlv_collection[gas_path] = new /datum/tlv/oxygen
		else if(ispath(gas_path, /datum/gas/carbon_dioxide))
			tlv_collection[gas_path] = new /datum/tlv/carbon_dioxide
		else if(cached_gas_info[META_GAS_DANGER][gas_path])
			tlv_collection[gas_path] = new /datum/tlv/dangerous
		else
			tlv_collection[gas_path] = new /datum/tlv/no_checks
	return tlv_collection

/obj/machinery/alarm/Initialize(mapload, direction, building = FALSE)
	. = ..()

	alarm_area = get_area(src)

	if(name == initial(name))
		name = "[get_area_name(src)] air alarm"

	if(building)
		if(direction)
			setDir(direction)
		buildstage = AIR_ALARM_BUILD_NO_CIRCUIT
		wiresexposed = TRUE
		set_pixel_offsets_from_dir(23, -23, 23, -23)

	GLOB.air_alarms += src
	alarm_area.air_alarms += src

	GLOB.air_alarms = sortAtom(GLOB.air_alarms)

	wires = new(src)

	if(!building)
		first_run()

	init_tick = SSair.milla_tick

	// the shit code block
	set_frequency(frequency)
	if(is_taipan(z)) // Синдидоступ при сборке на тайпане
		req_access = list(ACCESS_SYNDICATE)

/obj/machinery/alarm/Destroy()
	SStgui.close_uis(wires)
	abandon_automatic_mode()
	end_auto_refill()
	GLOB.air_alarms -= src
	alarm_area?.air_alarms -= src
	if(SSradio)
		SSradio.remove_object(src, frequency)
	radio_connection = null
	GLOB.air_alarm_repository.update_cache(src)
	QDEL_NULL(wires)
	alarm_area = null
	// MILLA reuses freed slots
	if(!isnull(watched_offset))
		SSair.unwatch_tile(watched_offset)
		watched_offset = null
	watched_turf = null
	SSair.update_alarm_trip_table(src)
	return ..()

/obj/machinery/alarm/proc/first_run()
	apply_preset(TRUE) // Don't cycle.
	GLOB.air_alarm_repository.update_cache(src)

/obj/machinery/alarm/process()
	if((stat & (NOPOWER|BROKEN)) || shorted || buildstage != AIR_ALARM_WIRED || init_tick == SSair.milla_tick)
		return

	var/turf/simulated/location = loc
	if(!istype(location))
		return 0

	watch_own_tile()

	if(thermostat_state)
		var/datum/milla_safe/airalarm_heat_cool/milla = new()
		milla.invoke_async(src)

	var/datum/gas_mixture/environment = location.get_air()
	var/datum/tlv/cur_tlv

	cur_tlv = TLV[TLV_PRESSURE]
	var/environment_pressure = environment.return_pressure()
	var/environment_temperature = environment.temperature()
	var/pressure_dangerlevel = cur_tlv.get_danger_level(environment_pressure)
	if(mode == AALARM_MODE_FIRE)
		process_fire()
	else if(fire_trips(environment_temperature))
		fire_hazard()
	// SSair checks the same between our runs, see watched_pressure_trips()
	else if(environment_pressure < cur_tlv.min2 && mode == AALARM_MODE_FILTERING)
		pressure_hazard()
	else if(auto_refill)
		process_auto_refill()
	else if(mode == AALARM_MODE_REFILL && environment_pressure >= cur_tlv.min1)
		mode = AALARM_MODE_FILTERING
		apply_mode()

	var/list/danger_levels = list()

	for(var/gas_key, gas_danger in gas_danger_levels(environment))
		danger_levels += gas_danger

	cur_tlv = TLV[TLV_TEMPERATURE]
	var/temperature_dangerlevel = cur_tlv.get_danger_level(environment_temperature)
	danger_levels += pressure_dangerlevel
	danger_levels += temperature_dangerlevel

	var/old_danger_level = danger_level
	danger_level = max(danger_levels)

	if(old_danger_level != danger_level)
		apply_danger_level()

	cur_tlv = TLV[TLV_PRESSURE]
	if(mode == AALARM_MODE_CYCLE && environment_pressure < cur_tlv.min2 * 0.05)
		mode = AALARM_MODE_REFILL
		apply_mode()

/// Our tile's pressure fell under the hazard minimum while filtering: start an automatic refill and close the area's firelocks.
/// Called by process() and, through INVOKE_ASYNC, by SSair when watched_pressure_trips() says so.
/obj/machinery/alarm/proc/pressure_hazard(after_fire = FALSE)
	auto_refill = TRUE
	refill_after_fire = after_fire
	refill_failures = 0
	SSair.auto_refill_alarms |= src
	start_refill_try()
	var/area/area = get_area(src)
	area.firealert(src)

/// Starts a try of the automatic refill, or puts it off when auto_refill_blocked().
/obj/machinery/alarm/proc/start_refill_try()
	refill_started = world.time
	next_refill_try = INFINITY
	refill_readings = 0
	if(auto_refill_blocked())
		stop_refill_try(refill_started + AUTO_REFILL_COOLDOWN)
		return
	mode = AALARM_MODE_REFILL
	apply_mode(automatic = TRUE)

/// Ends a try of the automatic refill and waits in Off until `retry_at`, or for a connectivity change that already allowed an earlier try.
/// The vents stay as they are while another alarm of the area still refills it, fights a fire, or is in a mode somebody picked.
/obj/machinery/alarm/proc/stop_refill_try(retry_at)
	mode = AALARM_MODE_OFF
	next_refill_try = min(next_refill_try, retry_at)
	for(var/obj/machinery/alarm/other as anything in alarm_area.air_alarms - src)
		if(other.has_picked_mode() || other.gains_from_refill() || other.fights_fire())
			return
	apply_mode(automatic = TRUE)

/// Ends the automatic refill and leaves the mode as it is.
/obj/machinery/alarm/proc/end_auto_refill()
	if(!auto_refill)
		return
	auto_refill = FALSE
	SSair.auto_refill_alarms -= src

/// Ends the automatic refill or Fire mode and leaves the mode as it is.
/obj/machinery/alarm/proc/end_automatic_mode()
	end_auto_refill()
	auto_fire = FALSE
	fire_siphon_started = null

/// Somebody picked a mode for the area on this alarm: our automatics end, and so does the Fire mode of the area's other alarms.
/obj/machinery/alarm/proc/mode_picked()
	end_automatic_mode()
	for(var/obj/machinery/alarm/other as anything in alarm_area.air_alarms - src)
		if(other.mode == AALARM_MODE_FIRE)
			other.end_automatic_mode()
			other.mode = AALARM_MODE_FILTERING

/// One pass of the automatic refill, from process(). Switches the mode at most once.
/obj/machinery/alarm/proc/process_auto_refill()
	if(mode == AALARM_MODE_OFF)
		if(world.time >= next_refill_try && !auto_refill_blocked())
			start_refill_try()
		return

	if(auto_refill_blocked())
		stop_refill_try(refill_started + AUTO_REFILL_COOLDOWN)
		return

	var/pressure = lowest_pressure_around()
	var/stalled = refill_stalled(pressure)
	var/datum/tlv/pressure_tlv = TLV[TLV_PRESSURE]
	// The first reading can be from the moment of the trip.
	if(refill_readings > 1 && pressure >= max(pressure_tlv.min1, pressure_tlv.min2))
		finish_auto_refill()
	else if(stalled)
		stop_refill_try(world.time + min(AUTO_REFILL_RETRY_DELAY * 2 ** refill_failures, AUTO_REFILL_RETRY_DELAY_MAX))
		refill_failures++

/// The pressure is back: filter again. The vents go off again when another alarm of the area gave up its own refill and no third one still gains.
/obj/machinery/alarm/proc/finish_auto_refill()
	end_auto_refill()
	mode = AALARM_MODE_FILTERING
	apply_mode(automatic = TRUE)
	var/obj/machinery/alarm/gave_up
	for(var/obj/machinery/alarm/other as anything in alarm_area.air_alarms - src)
		if(other.gains_from_refill())
			return
		if(other.auto_refill && other.mode == AALARM_MODE_OFF && other.can_process_refill())
			gave_up = other
	gave_up?.apply_mode(automatic = TRUE)

/// Takes a reading of this try. TRUE when it and one of the two readings before it gained too little over the highest reading.
/// The first reading never counts as a stall. When the second is lower, the room was still losing air at the first, and the try is measured from the second.
/obj/machinery/alarm/proc/refill_stalled(pressure)
	refill_readings++
	if(refill_readings == 1)
		refill_highest_pressure = pressure
		refill_largest_gain = 0
		refill_stalls = NONE
		return FALSE
	var/gain = pressure - refill_highest_pressure
	var/stalled = gain < AUTO_REFILL_MIN_GAIN || (pressure < AUTO_REFILL_LOW_PRESSURE && gain < refill_largest_gain / 2)
	refill_largest_gain = max(refill_largest_gain, gain)
	refill_highest_pressure = refill_readings == 2 ? pressure : max(refill_highest_pressure, pressure)
	. = stalled && (refill_stalls & 3)
	refill_stalls = (refill_stalls << 1 | stalled) & 7

/// The lowest pressure of our tile and the tiles that share air with it. A vent on our own tile makes it read far over the room right after each release.
/obj/machinery/alarm/proc/lowest_pressure_around()
	var/turf/location = loc
	var/datum/gas_mixture/environment = location.get_air()
	. = environment.return_pressure()
	for(var/turf/neighbor as anything in location.GetAtmosAdjacentTurfs())
		environment = neighbor.get_air()
		. = min(., environment.return_pressure())

/// TRUE while our automatic refill must not run: our tile's air is dangerously hot, or another alarm of the area fights a fire or is in a mode somebody picked.
/// Cold doesn't count: what is left of a room's air after a breach can be cold, and a refill warms it.
/obj/machinery/alarm/proc/auto_refill_blocked()
	var/turf/location = loc
	var/datum/gas_mixture/environment = location.get_air()
	var/datum/tlv/temperature_tlv = TLV[TLV_TEMPERATURE]
	if(temperature_tlv.max2 >= 0 && environment.temperature() > temperature_tlv.max2 && !(refill_after_fire && !has_fuel_around()))
		return TRUE
	for(var/obj/machinery/alarm/other as anything in alarm_area.air_alarms - src)
		if(other.has_picked_mode() || other.fights_fire())
			return TRUE
	return FALSE

/// TRUE in every mode but Filtering that we didn't set by ourselves.
/obj/machinery/alarm/proc/has_picked_mode()
	return !auto_refill && !auto_fire && mode != AALARM_MODE_FILTERING && buildstage == AIR_ALARM_WIRED && !(stat & BROKEN)

/// TRUE while our automatic refill runs and its last reading was no stall.
/obj/machinery/alarm/proc/gains_from_refill()
	return auto_refill && mode == AALARM_MODE_REFILL && !(refill_readings > 1 && (refill_stalls & 1)) && can_process_refill()

/// TRUE when the heat on our tile must start the Fire mode: we filter or refill by ourselves, and no other alarm of the area
/// fights the fire already or is in a mode somebody picked.
/obj/machinery/alarm/proc/fire_trips(temperature)
	if(temperature <= FIRE_MODE_TEMPERATURE || (mode != AALARM_MODE_FILTERING && !auto_refill))
		return FALSE
	var/datum/tlv/temperature_tlv = TLV[TLV_TEMPERATURE]
	if(temperature_tlv.max2 < 0)
		return FALSE
	if(((auto_refill && refill_after_fire) || !can_refill()) && !has_fuel_around())
		return FALSE
	for(var/obj/machinery/alarm/other as anything in alarm_area.air_alarms - src)
		if(other.has_picked_mode() || other.fights_fire())
			return FALSE
	return TRUE

/// Fire on our tile: start the Fire mode and close the area's firelocks.
/obj/machinery/alarm/proc/fire_hazard()
	end_auto_refill()
	auto_fire = TRUE
	fire_started = world.time
	fire_siphon_started = null
	mode = AALARM_MODE_FIRE
	apply_mode(automatic = TRUE)
	alarm_area.firealert(src)

/// One pass of the Fire mode, from process(): scrub while there is fuel, then siphon the hot air, then refill or filter.
/obj/machinery/alarm/proc/process_fire()
	if(isnull(fire_siphon_started))
		if(has_fuel_around() && !(auto_fire && world.time >= fire_started + FIRE_MODE_MAX_SCRUB))
			return
		if(highest_temperature_around() <= FIRE_MODE_COOLED_TEMPERATURE || !can_refill())
			finish_fire()
			return
		fire_siphon_started = world.time
		apply_mode(automatic = TRUE)
		return
	if(highest_temperature_around() <= FIRE_MODE_COOLED_TEMPERATURE || lowest_pressure_around() <= FIRE_MODE_EMPTY_PRESSURE || world.time >= fire_siphon_started + FIRE_MODE_MAX_SIPHON)
		finish_fire()

/// The fire is out: refill the room when it lost air, else filter again.
/obj/machinery/alarm/proc/finish_fire()
	auto_fire = FALSE
	fire_siphon_started = null
	var/datum/tlv/pressure_tlv = TLV[TLV_PRESSURE]
	if(lowest_pressure_around() < max(pressure_tlv.min1, pressure_tlv.min2))
		pressure_hazard(after_fire = TRUE)
	else
		finish_auto_refill()

/// We can't go on with the Fire mode, picked or our own, or with our automatic refill: filter again, unless another alarm of the area is in a mode somebody picked or fights a fire.
/obj/machinery/alarm/proc/abandon_automatic_mode()
	if(mode != AALARM_MODE_FIRE && !auto_refill)
		return
	end_automatic_mode()
	mode = AALARM_MODE_FILTERING
	for(var/obj/machinery/alarm/other as anything in alarm_area.air_alarms - src)
		if(other.has_picked_mode() || other.fights_fire())
			return
	finish_auto_refill()

/// FALSE when our pressure limits are off, as in a server room: nothing would refill the room after a siphon.
/obj/machinery/alarm/proc/can_refill()
	var/datum/tlv/pressure_tlv = TLV[TLV_PRESSURE]
	return pressure_tlv.min1 > 0

/// TRUE while we fight a fire by ourselves.
/obj/machinery/alarm/proc/fights_fire()
	return auto_fire && can_process_refill()

/// TRUE when our tile or one that shares air with it holds gases that burn hot.
/obj/machinery/alarm/proc/has_fuel_around()
	var/turf/location = loc
	for(var/turf/tile as anything in location.GetAtmosAdjacentTurfs() + location)
		var/datum/gas_mixture/air = tile.get_air()
		if(values_dot(air.moles, GLOB.fire_mode_gases) >= FIRE_MODE_MIN_FUEL)
			return TRUE
	return FALSE

/// The highest temperature of our tile and the tiles that share air with it.
/obj/machinery/alarm/proc/highest_temperature_around()
	var/turf/location = loc
	. = 0
	for(var/turf/tile as anything in location.GetAtmosAdjacentTurfs() + location)
		var/datum/gas_mixture/air = tile.get_air()
		. = max(., air.temperature())

/// FALSE when process() does nothing for us.
/obj/machinery/alarm/proc/can_process_refill()
	return !(stat & (NOPOWER|BROKEN)) && !shorted && buildstage == AIR_ALARM_WIRED

/// Air may pass `changed` in another way than before: the automatic refills of its area and of the areas next to it may try again, once their cooldown is over.
/proc/notify_auto_refill_alarms(turf/changed)
	var/list/areas = list(changed.loc)
	for(var/direction in GLOB.cardinal)
		var/turf/neighbor = get_step(changed, direction)
		if(neighbor)
			areas |= neighbor.loc
	for(var/obj/machinery/alarm/alarm as anything in SSair.auto_refill_alarms)
		if(alarm.alarm_area in areas)
			alarm.next_refill_try = min(alarm.next_refill_try, max(world.time, alarm.refill_started + AUTO_REFILL_COOLDOWN))

/// Has MILLA watch our tile, for watched_pressure_trips(). Called from process(), never from SSair's machinery pass:
/// watch_tile() and unwatch_tile() drop the list SSair fetched for it.
/obj/machinery/alarm/proc/watch_own_tile()
	if(loc == watched_turf)
		return
	// First run, or we got moved (shuttles, z-level moves)
	if(!isnull(watched_offset))
		SSair.unwatch_tile(watched_offset)
		watched_offset = null
	watched_turf = null
	// The readings of an automatic refill were the old tile's.
	refill_readings = 0
	// Space keeps its own air, it isn't in MILLA.
	if(issimulatedturf(loc))
		watched_turf = loc
		watched_offset = SSair.watch_tile(loc)
	SSair.update_alarm_trip_table(src)

/// TRUE when MILLA's summary of our tile shows the pressure hazard process() trips on, with the same mode, power and
/// wiring rules. SSair asks on every machinery cycle, right after it fetched `watched_tiles` (never null here), so this
/// neither sleeps nor reads air.
/obj/machinery/alarm/proc/watched_pressure_trips(list/watched_tiles)
	if(mode != AALARM_MODE_FILTERING || isnull(watched_offset))
		return FALSE
	var/pressure = watched_tiles[watched_offset + MILLA_WATCHED_PRESSURE]
	// Negative when MILLA doesn't have the tile
	if(pressure < 0)
		return FALSE
	var/datum/tlv/pressure_tlv = TLV[TLV_PRESSURE]
	if(pressure >= pressure_tlv.min2)
		return FALSE
	if((stat & (NOPOWER|BROKEN)) || shorted || buildstage != AIR_ALARM_WIRED || init_tick == SSair.milla_tick)
		return FALSE
	// Moved since process() last watched our tile
	if(loc != watched_turf || !issimulatedturf(loc))
		return FALSE
	// Something already read or changed the tile's air since the last MILLA tick finished, so the summary is out of date.
	var/turf/location = loc
	var/datum/gas_mixture/bound_to_turf/air = location.bound_air
	if(air && air.lastread >= SSair.milla_tick)
		return FALSE
	return TRUE

/datum/milla_safe/airalarm_heat_cool

/datum/milla_safe/airalarm_heat_cool/on_run(obj/machinery/alarm/alarm)
	var/turf/location = get_turf(alarm)
	var/datum/gas_mixture/environment = get_turf_air(location)

	var/datum/tlv/cur_tlv = alarm.TLV[TLV_TEMPERATURE]
	//Handle temperature adjustment here.
	if(environment.temperature() < alarm.target_temperature - 2 || environment.temperature() > alarm.target_temperature + 2 || alarm.regulating_temperature)
		//If it goes too far, we should adjust ourselves back before stopping.
		if(!cur_tlv.get_danger_level(alarm.target_temperature))
			var/datum/gas_mixture/gas = environment.remove(0.25 * environment.total_moles())
			if(!gas)
				return
			if(!alarm.regulating_temperature && alarm.thermostat_state)
				alarm.regulating_temperature = TRUE
				alarm.visible_message("\The [alarm] clicks as it starts [environment.temperature() > alarm.target_temperature ? "cooling" : "heating"] the room.", "You hear a click and a faint electronic hum.")

			if(alarm.target_temperature > MAX_TEMPERATURE)
				alarm.target_temperature = MAX_TEMPERATURE

			if(alarm.target_temperature < MIN_TEMPERATURE)
				alarm.target_temperature = MIN_TEMPERATURE

			var/heat_capacity = gas.heat_capacity()
			var/energy_used = max(abs(heat_capacity * (gas.temperature() - alarm.target_temperature) ), MAX_ENERGY_CHANGE)

			//Use power.  Assuming that each power unit represents 1000 watts....
			alarm.use_power(energy_used / 1000, ENVIRON)

			//We need to cool ourselves.
			if(heat_capacity)
				if(environment.temperature() > alarm.target_temperature)
					gas.set_temperature(gas.temperature() - energy_used / heat_capacity)
				else
					gas.set_temperature(gas.temperature() + energy_used / heat_capacity)

			if(abs(environment.temperature() - alarm.target_temperature) <= 0.5)
				alarm.regulating_temperature = FALSE
				alarm.visible_message("[alarm] clicks quietly as it stops [environment.temperature() > alarm.target_temperature ? "cooling" : "heating"] the room.", "You hear a click as a faint electronic humming stops.")

			environment.merge(gas)

/obj/machinery/alarm/update_icon_state()
	if(wiresexposed)
		switch(buildstage)
			if(AIR_ALARM_BUILD_NO_CIRCUIT)
				icon_state = "alarm_b1"
			if(AIR_ALARM_BUILD_CIRCUIT)
				icon_state = "alarm_b2"
			if(AIR_ALARM_WIRED)
				icon_state = "alarmx"
		return

	if((stat & (NOPOWER|BROKEN)) || shorted)
		icon_state = "alarmp"
		return

	if(!alarm_area) // We wont have our alarm_area if we aint initialised
		return

	switch(max(danger_level, alarm_area.atmosalm - 1))
		if(ATMOS_ALARM_NONE)
			icon_state = "alarm0"
		if(ATMOS_ALARM_WARNING)
			icon_state = "alarm2" //yes, alarm2 is yellow alarm
		if(ATMOS_ALARM_DANGER)
			icon_state = "alarm1"

/obj/machinery/alarm/update_overlays()
	. = ..()
	underlays.Cut()

	if(stat & NOPOWER || buildstage != AIR_ALARM_WIRED || wiresexposed || shorted)
		return

	underlays += emissive_appearance(icon, "alarm_lightmask", src)


/obj/machinery/alarm/set_frequency(new_frequency)
	SSradio.remove_object(src, frequency)
	frequency = new_frequency
	radio_connection = SSradio.add_object(src, frequency, RADIO_TO_AIRALARM)

/obj/machinery/alarm/proc/send_signal(target, list/command)//sends signal 'command' to 'target'. Returns 0 if no radio connection, 1 otherwise
	if(!radio_connection)
		return 0

	var/datum/signal/signal = new
	signal.transmission_method = 1 //radio signal
	signal.source = src

	signal.data = command
	signal.data["tag"] = target
	signal.data["sigtype"] = "command"

	radio_connection.post_signal(src, signal, RADIO_FROM_AIRALARM)
	return TRUE

// TODO refactor radio signals
/// Sends the current mode to the area's vents and scrubbers. Unless `automatic`, somebody picked the mode, and that ends our automatic refill and Fire mode.
/obj/machinery/alarm/proc/apply_mode(automatic = FALSE)
	if(!automatic)
		mode_picked()
	var/datum/tlv/pressure_tlv = TLV[TLV_PRESSURE]
	switch(mode)
		if(AALARM_MODE_FILTERING)
			var/list/scurb_list = list(/datum/gas/carbon_dioxide = TRUE)
			if(preset == AALARM_PRESET_VOX)
				scurb_list[/datum/gas/oxygen] = TRUE
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"scrub_list" = scurb_list.Copy(),
					"scrubbing" = TRUE,
					"widenet" = FALSE,
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = TRUE,
					"checks" = ONLY_CHECK_EXT_PRESSURE,
					"set_external_pressure" = (pressure_tlv.min1 + pressure_tlv.max1) / 2
				))

		if(AALARM_MODE_CONTAMINATED)
			var/list/scurb_all = typecacheof(/datum/gas, TRUE)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"scrub_list" = scurb_all.Copy(),
					"scrubbing" = TRUE,
					"widenet" = TRUE,
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = TRUE,
					"checks" = ONLY_CHECK_EXT_PRESSURE,
					"set_external_pressure" = (pressure_tlv.min1 + pressure_tlv.max1) / 2
				))

		if(AALARM_MODE_DRAUGHT)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params( list(
					"power" = TRUE,
					"widenet" = FALSE,
					"scrubbing" = FALSE
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power"= TRUE,
					"checks"= ONLY_CHECK_EXT_PRESSURE,
					"set_external_pressure" = pressure_tlv.max1
				))

		if(AALARM_MODE_REFILL)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"scrub_list" = list(/datum/gas/carbon_dioxide = TRUE),
					"scrubbing" = TRUE,
					"widenet" = FALSE,
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = TRUE,
					"checks" = ONLY_CHECK_EXT_PRESSURE,
					"set_external_pressure" = (pressure_tlv.min1 + pressure_tlv.max1) / 2
				))

		if(AALARM_MODE_PANIC, AALARM_MODE_CYCLE)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"widenet" = TRUE,
					"scrubbing" = FALSE
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = FALSE
				))

		if(AALARM_MODE_SIPHON)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"widenet" = FALSE,
					"scrubbing" = FALSE
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = FALSE
				))

		if(AALARM_MODE_FIRE)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"scrub_list" = GLOB.fire_mode_gases.Copy(),
					"scrubbing" = isnull(fire_siphon_started),
					"widenet" = TRUE,
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = FALSE
				))

		if(AALARM_MODE_OFF)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = TRUE,
					"scrubbing" = TRUE,
					"widenet" = FALSE
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = FALSE
				))

		if(AALARM_MODE_FLOOD)
			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
				machine.update_params(list(
					"power" = FALSE
				))

			for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
				machine.update_params(list(
					"power" = TRUE,
					"checks" = 0,
				))


/obj/machinery/alarm/proc/apply_danger_level()
	var/new_area_danger_level = ATMOS_ALARM_NONE
	for(var/obj/machinery/alarm/AA in alarm_area.machinery_cache)
		if(!(AA.stat & (NOPOWER|BROKEN)) && !AA.shorted)
			new_area_danger_level = max(new_area_danger_level, AA.danger_level)
	if(alarm_area.atmosalert(new_area_danger_level, src)) //if area was in normal state or if area was in alert state
		post_alert(new_area_danger_level)

	update_icon()

/obj/machinery/alarm/proc/post_alert(alert_level)
	if(!report_danger_level)
		return
	var/datum/radio_frequency/frequency = SSradio.return_frequency(alarm_frequency)

	if(!frequency)
		return

	var/datum/signal/alert_signal = new
	alert_signal.source = src
	alert_signal.transmission_method = 1
	alert_signal.data["zone"] = get_area_name(src, TRUE)
	alert_signal.data["type"] = "Atmospheric"

	if(alert_level == ATMOS_ALARM_DANGER)
		alert_signal.data["alert"] = "severe"
	else if(alert_level == ATMOS_ALARM_WARNING)
		alert_signal.data["alert"] = "minor"
	else if(alert_level == ATMOS_ALARM_NONE)
		alert_signal.data["alert"] = "clear"

	frequency.post_signal(src, alert_signal)

/obj/machinery/alarm/proc/post_mode(mode)
	if(!mode)
		return
	var/datum/radio_frequency/frequency = SSradio.return_frequency(alarm_frequency)

	if(!frequency)
		return

	var/datum/signal/mode_signal = new
	mode_signal.source = src
	mode_signal.transmission_method = 1
	mode_signal.data["zone"] = get_area_name(src, TRUE)
	mode_signal.data["mode"] = mode

	frequency.post_signal(src, mode_signal)

///////////////
//END HACKING//
///////////////

/obj/machinery/alarm/attack_ai(mob/user)
	if(buildstage != AIR_ALARM_WIRED)
		return

	add_hiddenprint(user)
	return ui_interact(user)

/obj/machinery/alarm/attack_ghost(mob/user)
	return interact(user)

/obj/machinery/alarm/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	return interact(user)

/obj/machinery/alarm/interact(mob/user)
	if(buildstage != AIR_ALARM_WIRED)
		return

	if(wiresexposed)
		wires.Interact(user)

	if(!shorted)
		ui_interact(user)

/obj/machinery/alarm/proc/ui_air_status()
	var/turf/location = get_turf(src)
	if(!istype(location))
		return

	var/datum/gas_mixture/environment = location.get_air()
	var/list/gas_data = environment.moles
	var/temperature = environment.temperature()

	var/total = environment.total_moles() || 1

	var/list/percentages = list()
	var/list/danger = list()
	var/list/danger_levels = list()

	var/environment_pressure = environment.return_pressure()
	var/datum/tlv/pressure_tlv = TLV[TLV_PRESSURE]
	var/pressure_danger = pressure_tlv.get_danger_level(environment_pressure)
	danger_levels += pressure_danger

	for(var/gas_key, moles in gas_data)
		percentages[gas_key] = moles / total * 100
	for(var/gas_key, gas_danger in gas_danger_levels(environment))
		danger[gas_key] = gas_danger
		danger_levels += gas_danger

	var/datum/tlv/temp_tlv = TLV[TLV_TEMPERATURE]
	var/temperature_danger = temp_tlv.get_danger_level(temperature)
	danger_levels += temperature_danger
	danger[TLV_TEMPERATURE] = temperature_danger

	var/list/data = list()
	data[TLV_PRESSURE] = environment_pressure
	data[TLV_TEMPERATURE] = temperature

	danger["overall"] = max(danger_levels)

	data["temperature_c"] = round(temperature - T0C, 0.1)
	data["thermostat_state"] = thermostat_state
	data["contents"] = percentages
	data["danger"] = danger

	return data

/// Danger level of every gas in the air the alarm has a limit for, and of every gas with a lower limit
/// the air has none of: a room without oxygen must raise the alarm.
/obj/machinery/alarm/proc/gas_danger_levels(datum/gas_mixture/environment)
	var/list/gas_data = environment.moles
	var/GET_PP = R_IDEAL_GAS_EQUATION * environment.temperature() / environment.return_volume()
	// Gases the air holds overwrite their entry; the ones it lacks keep the level for no gas.
	. = gas_minimum_dangers.Copy()
	for(var/gas_key, moles in gas_data)
		var/datum/tlv/gas_limit = TLV[gas_key]
		if(gas_limit)
			.[gas_key] = gas_limit.get_danger_level(moles * GET_PP)

/// Call after `TLV` or any of its limits changes: rebuilds `gas_minimum_dangers` and our pressure minimum in SSair's trip table.
/obj/machinery/alarm/proc/tlv_changed()
	SSair.update_alarm_trip_table(src)
	gas_minimum_dangers = list()
	for(var/gas_key, gas_tlv in TLV)
		var/datum/tlv/gas_limit = gas_tlv
		if(ispath(gas_key, /datum/gas) && (gas_limit.min1 > 0 || gas_limit.min2 > 0))
			gas_minimum_dangers[gas_key] = gas_limit.get_danger_level(0)

/obj/machinery/alarm/proc/has_rcon_access(mob/user)
	return user && (isAI(user) || allowed(user) || (obj_flags & EMAGGED) || rcon_setting == RCON_YES)

// Intentional nulls here
/obj/machinery/alarm/ui_data(mob/user)
	var/list/data = list()

	data["name"] = sanitize(name)
	data["air"] = ui_air_status()
	data["alarmActivated"] = alarmActivated || danger_level == ATMOS_ALARM_DANGER
	data["thresholds"] = generate_thresholds_menu()

	// Locked when:
	//   Not sent from atmos console AND
	//   Not silicon AND locked.
	var/datum/tgui/active_ui = SStgui.get_open_ui(user, src, "main")
	data["locked"] = !is_authenticated(user, active_ui)
	data["rcon"] = rcon_setting
	data["target_temp"] = target_temperature - T0C
	data["atmos_alarm"] = alarm_area.atmosalm
	data["emagged"] = (obj_flags & EMAGGED)
	data["modes"] = list(
		"mode[AALARM_MODE_FILTERING]"		= list("name" = GLOB.aalarm_modes["[AALARM_MODE_FILTERING]"],	"desc" = "Scrubs out contaminants. Will drop firelocks and refill the room if pressure drops too low.", "id" = AALARM_MODE_FILTERING),
		"mode[AALARM_MODE_DRAUGHT]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_DRAUGHT]"],			"desc" = "Siphons out air while replacing", "id" = AALARM_MODE_DRAUGHT),
		"mode[AALARM_MODE_PANIC]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_PANIC]"],				"desc" = "Siphons air out of the room quickly", "id" = AALARM_MODE_PANIC),
		"mode[AALARM_MODE_CYCLE]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_CYCLE]"],				"desc" = "Siphons air before replacing", "id" = AALARM_MODE_CYCLE),
		"mode[AALARM_MODE_SIPHON]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_SIPHON]"],			"desc" = "Siphons air out of the room", "id" = AALARM_MODE_SIPHON),
		"mode[AALARM_MODE_CONTAMINATED]"	= list("name" = GLOB.aalarm_modes["[AALARM_MODE_CONTAMINATED]"],		"desc" = "Scrubs out all contaminants quickly", "id" = AALARM_MODE_CONTAMINATED),
		"mode[AALARM_MODE_REFILL]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_REFILL]"],			"desc" = "Refills a room to normal pressure, then switches to Filtering.", "id" = AALARM_MODE_REFILL),
		"mode[AALARM_MODE_FIRE]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_FIRE]"],				"desc" = "Shuts off vents and scrubs out burning gases, then siphons the hot air and refills the room. Starts by itself in a fire.", "id" = AALARM_MODE_FIRE),
		"mode[AALARM_MODE_CUSTOM]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_CUSTOM]"],			"desc" = "Custom settings with no automatic mode switching.", "id" = AALARM_MODE_CUSTOM),
		"mode[AALARM_MODE_OFF]"				= list("name" = GLOB.aalarm_modes["[AALARM_MODE_OFF]"],				"desc" = "Shuts off vents and scrubbers", "id" = AALARM_MODE_OFF),
		"mode[AALARM_MODE_FLOOD]"			= list("name" = GLOB.aalarm_modes["[AALARM_MODE_FLOOD]"],				"desc" = "Shuts off scrubbers and opens vents", 	"emagonly" = TRUE, "id" = AALARM_MODE_FLOOD)
	)
	data["mode"] = mode
	data["presets"] = list(
		list("name" = "Human", "desc" = "Checks for oxygen and nitrogen", "id" = AALARM_PRESET_HUMAN),
		list("name" = "Vox", "desc" = "Checks for nitrogen only", "id" = AALARM_PRESET_VOX),
		list("name" = "Coldroom", "desc" = "For freezers", "id" = AALARM_PRESET_COLDROOM),
		list("name" = "Server Room", "desc" = "For server rooms", "id" = AALARM_PRESET_SERVER),
	)
	data["preset"] = preset

	var/list/vents = list()
	for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_vents)
		vents += list(machine.get_data())

	data["vents"] = vents

	var/list/scrubbers = list()
	for(var/obj/machinery/atmospherics/machine as anything in alarm_area.air_scrubs)
		scrubbers += list(machine.get_data())
	data["scrubbers"] = scrubbers
	return data

/obj/machinery/alarm/proc/get_console_data(mob/user)
	var/list/data = list()
	data["name"] = readd_quote(sanitize(name))
	data["ref"] = UID()
	data["danger"] = max(danger_level, alarm_area.atmosalm)
	var/area/A = get_area(src)
	data["area"] = readd_quote(sanitize(A.name))
	var/turf/T = get_turf(src)
	data["x"] = T.x
	data["y"] = T.y
	data["z"] = T.z
	return data

/obj/machinery/alarm/proc/generate_thresholds_menu()
	var/datum/tlv/selected
	var/list/thresholds = list()

	for(var/gas_path, name in GAS_META[META_GAS_NAME])
		thresholds += list(list("name" = name, "settings" = list()))
		selected = TLV[gas_path]
		thresholds[length(thresholds)]["settings"] += list(list("env" = gas_path, "val" = "min2", "selected" = selected.min2))
		thresholds[length(thresholds)]["settings"] += list(list("env" = gas_path, "val" = "min1", "selected" = selected.min1))
		thresholds[length(thresholds)]["settings"] += list(list("env" = gas_path, "val" = "max1", "selected" = selected.max1))
		thresholds[length(thresholds)]["settings"] += list(list("env" = gas_path, "val" = "max2", "selected" = selected.max2))

	selected = TLV[TLV_PRESSURE]
	thresholds += list(list("name" = "Pressure", "settings" = list()))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "pressure", "val" = "min2", "selected" = selected.min2))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "pressure", "val" = "min1", "selected" = selected.min1))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "pressure", "val" = "max1", "selected" = selected.max1))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "pressure", "val" = "max2", "selected" = selected.max2))

	selected = TLV[TLV_TEMPERATURE]
	thresholds += list(list("name" = "Temperature", "settings" = list()))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "temperature", "val" = "min2", "selected" = selected.min2))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "temperature", "val" = "min1", "selected" = selected.min1))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "temperature", "val" = "max1", "selected" = selected.max1))
	thresholds[length(thresholds)]["settings"] += list(list("env" = "temperature", "val" = "max2", "selected" = selected.max2))

	return thresholds

/obj/machinery/alarm/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AirAlarm", name)
		ui.open()

/obj/machinery/alarm/proc/is_authenticated(mob/user, datum/tgui/ui=null)
	// Return true if they are connecting with a remote console
	// lol this is a wank hack, please don't shoot me
	for(var/obj/machinery/computer/atmoscontrol/control in orange(1, user))
		return TRUE
	if(user.can_admin_interact())
		return TRUE
	else if(isAI(user) || (isrobot(user) || (obj_flags & EMAGGED) || user.has_unlimited_silicon_privilege) && !iscogscarab(user))
		return TRUE
	else
		return !locked

/obj/machinery/alarm/ui_status(mob/user, datum/ui_state/state)
	if(buildstage != AIR_ALARM_WIRED)
		return UI_CLOSE

	if(aidisabled && (isAI(user) || isrobot(user)))
		to_chat(user, span_warning("AI control for \the [src] interface has been disabled."))
		return UI_CLOSE

	. = shorted ? UI_DISABLED : UI_INTERACTIVE
	// With remote control off, only users at the alarm, silicons and admins may change it; an atmos console only shows it.
	if(rcon_setting == RCON_NO && !Adjacent(user) && !issilicon(user) && !user.can_admin_interact())
		. = UI_DISABLED

	return min(..(), .)

// TODO: Refactor these utter pieces of garbage
/obj/machinery/alarm/ui_act(action, list/params)
	if(..())
		return

	add_fingerprint(usr)

	. = TRUE

	// Used for rcon auth
	var/datum/tgui/active_ui = SStgui.get_open_ui(usr, src, "main")
	switch(action)
		if("set_rcon")
			var/attempted_rcon_setting = params["rcon"]
			switch(attempted_rcon_setting)
				if(RCON_NO)
					rcon_setting = RCON_NO
				if(RCON_AUTO)
					rcon_setting = RCON_AUTO
				if(RCON_YES)
					rcon_setting = RCON_YES
		if("command")
			if(!is_authenticated(usr, active_ui))
				return

			var/device_uid = params["uid"]
			var/command = params["cmd"]
			var/value = params["val"]
			mode_picked()
			mode = AALARM_MODE_CUSTOM
			var/obj/machinery/atmospherics/machine = locateUID(device_uid)

			if(machine && (machine.stat & (NOPOWER|BROKEN)))
				return

			var/list/result = list()
			if(value)
				result[command] = value
			else
				result += command

			machine.update_params(result)
			return TRUE

		if("set_threshold")
			var/env = text2path(params["env"]) || params["env"]
			if(!env)
				return
			var/varname = params["var"]
			var/datum/tlv/tlv = TLV[env]
			if(!tlv || !(varname in list("min2", "min1", "max1", "max2")))
				return
			var/newval = tgui_input_number(usr, "Enter [varname] for [env]", "Alarm triggers", tlv.vars[varname], round_value = FALSE)

			if(isnull(newval) || ..()) // No setting if you walked away
				return
			if(newval < 0)
				tlv.vars[varname] = -1.0
			else if(env == "temperature" && newval > 5000)
				tlv.vars[varname] = 5000
			else if(env == "pressure" && newval > 50 * ONE_ATMOSPHERE)
				tlv.vars[varname] = 50 * ONE_ATMOSPHERE
			else if(env != "temperature" && env != "pressure" && newval > 200)
				tlv.vars[varname] = 200
			else
				newval = round(newval, 0.01)
				tlv.vars[varname] = newval
			tlv_changed()

		if("atmos_alarm")
			if(alarm_area.atmosalert(ATMOS_ALARM_DANGER, src))
				post_alert(ATMOS_ALARM_DANGER)
			alarmActivated = TRUE
			update_icon()

		if("atmos_reset")
			if(alarm_area.atmosalert(ATMOS_ALARM_NONE, src, TRUE))
				post_alert(ATMOS_ALARM_NONE)
			alarmActivated = FALSE
			update_icon()

		if("mode")
			if(!is_authenticated(usr, active_ui))
				return

			mode = params["mode"]
			apply_mode()

		if("preset")
			if(!is_authenticated(usr, active_ui))
				return

			preset = params["preset"]
			apply_preset()

		if("temperature")
			var/datum/tlv/selected = TLV[TLV_TEMPERATURE]
			var/max_temperature = selected.max1 >= 0 ? min(selected.max1, MAX_TEMPERATURE) : max(selected.max1, MAX_TEMPERATURE)
			var/min_temperature = max(selected.min1, MIN_TEMPERATURE)
			var/max_temperature_c = max_temperature - T0C
			var/min_temperature_c = min_temperature - T0C
			var/input_temperature = tgui_input_number(usr, "What temperature would you like the system to maintain? (Capped between [min_temperature_c]C and [max_temperature_c]C)", "Thermostat Controls", target_temperature - T0C, max_temperature_c, min_temperature_c)
			if(isnull(input_temperature) || ..()) // No temp setting if you walked away
				return
			input_temperature = input_temperature + T0C
			if(input_temperature > max_temperature || input_temperature < min_temperature)
				to_chat(usr, span_warning("Temperature must be between [min_temperature_c]C and [max_temperature_c]C"))
			else
				target_temperature = input_temperature

		if("thermostat_state")
			thermostat_state = !thermostat_state

/obj/machinery/alarm/ui_state(mob/user)
	if(issilicon(user))
		if(isAI(user))
			var/mob/living/silicon/ai/AI = user
			if(!AI.lacks_power() || AI.apc_override)
				return GLOB.always_state
		if(isrobot(user))
			return GLOB.always_state

	else if(ishuman(user))
		for(var/obj/machinery/computer/atmoscontrol/AC in range(1, user))
			if(!AC.stat)
				return GLOB.always_state

	return GLOB.default_state

/obj/machinery/airalarm/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	user.visible_message(span_warning("Sparks fly out of the [src]!"), span_notice("You emag the [src], disabling its safeties."))
	balloon_alert(user, "authentication sensors scrambled")
	playsound(src.loc, SFX_SPARKS, 50, TRUE)
	return TRUE

/obj/machinery/alarm/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	switch(buildstage)
		if(AIR_ALARM_WIRED)
			if(I.GetID() || is_pda(I)) // trying to unlock the interface
				togglelock(user)
				return ATTACK_CHAIN_PROCEED

		if(AIR_ALARM_BUILD_CIRCUIT)
			if(iscoil(I))
				add_fingerprint(user)
				var/obj/item/stack/cable_coil/coil = I
				if(!coil.use(5))
					to_chat(user, span_notice("Недостаточно проводов!"))
					return ATTACK_CHAIN_PROCEED
				to_chat(user, "Проводка установлена")
				playsound(get_turf(src), coil.usesound, 50, TRUE)
				buildstage = AIR_ALARM_WIRED
				wiresexposed = TRUE
				update_icon()
				first_run()
				return ATTACK_CHAIN_PROCEED_SUCCESS

		if(AIR_ALARM_BUILD_NO_CIRCUIT)
			if(istype(I, /obj/item/airalarm_electronics))
				add_fingerprint(user)
				if(!user.drop_transfer_item_to_loc(I, src))
					return ..()
				to_chat(user, span_notice("Плата установлена"))
				playsound(get_turf(src), I.usesound, 50, TRUE)
				qdel(I)
				buildstage = AIR_ALARM_BUILD_CIRCUIT
				update_icon(UPDATE_ICON_STATE)
				return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/machinery/alarm/crowbar_act(mob/user, obj/item/I)
	if(buildstage != AIR_ALARM_BUILD_CIRCUIT)
		return
	. = TRUE
	if(!I.tool_start_check(src, user, 0))
		return
	CROWBAR_ATTEMPT_PRY_CIRCUIT_MESSAGE
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(!I.use_tool(src, user, 2 SECONDS * construction_mod, volume = I.tool_volume))
		return
	if(buildstage != AIR_ALARM_BUILD_CIRCUIT)
		return
	CROWBAR_PRY_CIRCUIT_SUCCESS_MESSAGE
	new /obj/item/airalarm_electronics(user.drop_location())
	buildstage = AIR_ALARM_BUILD_NO_CIRCUIT
	update_icon(UPDATE_ICON_STATE)

/obj/machinery/alarm/multitool_act(mob/user, obj/item/I)
	if(buildstage != AIR_ALARM_WIRED)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	if(wiresexposed)
		attack_hand(user)

/obj/machinery/alarm/screwdriver_act(mob/user, obj/item/I)
	if(buildstage != AIR_ALARM_WIRED)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	wiresexposed = !wiresexposed
	update_icon()
	if(wiresexposed)
		SCREWDRIVER_OPEN_PANEL_MESSAGE
	else
		SCREWDRIVER_CLOSE_PANEL_MESSAGE

/obj/machinery/alarm/wirecutter_act(mob/user, obj/item/I)
	if(buildstage != AIR_ALARM_WIRED)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	if(wires.is_all_cut()) // all wires cut
		new /obj/item/stack/cable_coil(user.drop_location(), 5)
		buildstage = AIR_ALARM_BUILD_CIRCUIT
		update_icon(UPDATE_ICON_STATE)
	if(wiresexposed)
		wires.Interact(user)

/obj/machinery/alarm/wrench_act(mob/user, obj/item/item)
	if(buildstage != AIR_ALARM_BUILD_NO_CIRCUIT)
		return
	. = TRUE
	if(!item.use_tool(src, user, 0, volume = item.tool_volume))
		return
	new /obj/item/mounted/frame/alarm_frame(user.drop_location())
	WRENCH_UNANCHOR_WALL_MESSAGE
	qdel(src)

/obj/machinery/alarm/power_change(forced = FALSE)
	. = ..()
	if(.)
		update_icon()

/obj/machinery/alarm/obj_break(damage_flag)
	..()
	abandon_automatic_mode()
	update_icon()

/obj/machinery/alarm/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		new /obj/item/stack/sheet/metal(loc, 2)
		var/obj/item/I = new /obj/item/airalarm_electronics(loc)
		if(!disassembled)
			I.update_integrity(I.max_integrity * 0.5)
		new /obj/item/stack/cable_coil(loc, 3)
	qdel(src)

/obj/machinery/alarm/examine(mob/user)
	. = ..()
	switch(buildstage)
		if(AIR_ALARM_BUILD_NO_CIRCUIT)
			. += span_notice("Каркас <b>прикручен</b> к стене, но в нём отсутствует <i>электронная плата</i>.")
		if(AIR_ALARM_BUILD_CIRCUIT)
			. += span_notice("Систему контроля необходимо <i>подключить</i>, а плату можно <b>вытащить</b>.")
		if(AIR_ALARM_WIRED)
			if(wiresexposed)
				. += span_notice("Система контроля <b>подключёна</b>, а сервисная панель <i>открыта</i>.")

/obj/machinery/alarm/proc/togglelock(mob/living/user)
	add_fingerprint(user)
	if(stat & (NOPOWER|BROKEN))
		to_chat(user, span_warning("It does nothing!"))
		return
	if(allowed(user) && !wires.is_cut(WIRE_IDSCAN))
		locked = !locked
		to_chat(user, span_notice("You [ locked ? "lock" : "unlock"] the Air Alarm interface."))
		SStgui.update_uis(src)
		return
	to_chat(user, span_warning("Access denied."))

/obj/machinery/alarm/click_alt(mob/living/carbon/human/user)
	if(!istype(user))
		return NONE
	var/obj/item/card/id/card = user.get_id_card()
	if(!istype(card))
		return NONE
	togglelock(user)
	return CLICK_ACTION_SUCCESS

/obj/machinery/alarm/proc/unshort_callback()
	if(shorted)
		shorted = FALSE
		update_icon()

/obj/machinery/alarm/proc/enable_ai_control_callback()
	if(aidisabled)
		aidisabled = FALSE

/obj/machinery/alarm/all_access
	name = "all-access air alarm"
	desc = "This particular atmos control unit appears to have no access restrictions."
	locked = FALSE
	req_access = null

/obj/machinery/alarm/all_access/monitor
	report_danger_level = FALSE

/*
AIR ALARM CIRCUIT
Just an object used in constructing air alarms
*/
/obj/item/airalarm_electronics
	name = "air alarm electronics"
	icon = 'icons/obj/doors/door_assembly.dmi'
	icon_state = "door_electronics"
	desc = "Looks like a circuit. Probably is."
	w_class = WEIGHT_CLASS_SMALL
	materials = list(MAT_METAL=50, MAT_GLASS=50)
	origin_tech = "engineering=2;programming=1"
	usesound = 'sound/items/deconstruct.ogg'

//for oldstation

/obj/machinery/alarm/old
	name = "old air alarm"
	desc = "This atmos control unit is too old, that it no longer requires access."
	report_danger_level = FALSE
	remote_control = FALSE
	req_access = null

#undef AALARM_PRESET_HUMAN
#undef AALARM_PRESET_VOX
#undef AALARM_PRESET_COLDROOM
#undef AALARM_PRESET_SERVER
#undef AALARM_REPORT_TIMEOUT
#undef RCON_NO
#undef RCON_AUTO
#undef RCON_YES
#undef MAX_ENERGY_CHANGE
#undef MAX_TEMPERATURE
#undef MIN_TEMPERATURE
#undef AUTO_REFILL_MIN_GAIN
#undef AUTO_REFILL_LOW_PRESSURE
#undef AUTO_REFILL_RETRY_DELAY
#undef AUTO_REFILL_RETRY_DELAY_MAX
#undef AUTO_REFILL_COOLDOWN
#undef FIRE_MODE_TEMPERATURE
#undef FIRE_MODE_COOLED_TEMPERATURE
#undef FIRE_MODE_EMPTY_PRESSURE
#undef FIRE_MODE_MIN_FUEL
#undef FIRE_MODE_MAX_SCRUB
#undef FIRE_MODE_MAX_SIPHON

// MARK: Mapping Dir Helpers
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/all_access, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/all_access/monitor, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/kitchen_cold_room, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/monitor, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/monitor/server, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/old, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/server, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/syndicate, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/syndicate/pirate, 23, 23)
MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/alarm/vox, 23, 23)
