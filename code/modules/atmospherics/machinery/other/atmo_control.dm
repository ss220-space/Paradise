/// Time the gas flows of a tank are averaged over
#define SUPPLY_RATE_WINDOW (10 SECONDS)
/// Shortest time a flow is worked out from, right after the window was opened
#define SUPPLY_MIN_WINDOW (5 SECONDS)
/// Most tiles a tank has; a bigger room has a hole or is no tank
#define SUPPLY_MAX_TANK_TILES 100
/// This many moles are taken off a device's count of moved moles whenever it holds them, because large numbers lose the small amounts added to them
#define SUPPLY_COUNTER_LIMIT 16384
/// Smallest change of the tank's gas, in mol/s, that counts as filling or losing
#define SUPPLY_MIN_CHANGE 0.1
/// Smallest change that counts, as a share of the larger of the flows in and out
#define SUPPLY_MIN_CHANGE_SHARE 0.05
/// A tank that would last longer than this many seconds does not start to count as losing gas; SUPPLY_STOP_SHARE lets one that already does reach twice this time
#define SUPPLY_LONGEST_TIME (24 * 60 * 60)
/// Share of the change it takes to start filling or losing at which the tank stops doing so
#define SUPPLY_STOP_SHARE 0.5
/// Shares of the pressure the inlet stops at from which a tank becomes full and under which it is no longer full
#define SUPPLY_FULL_SHARE 0.99
#define SUPPLY_NOT_FULL_SHARE 0.97

/// Entries of a sample of /datum/tank_supply_meter: `world.time`, moles moved in and out since the sample before, moles in the tank
#define SAMPLE_TIME 1
#define SAMPLE_IN 2
#define SAMPLE_OUT 3
#define SAMPLE_MOLES 4

/// The tank gains gas
#define SUPPLY_FILLING "filling"
/// The tank holds about as much gas as before
#define SUPPLY_STEADY "steady"
/// The tank holds as much gas as its inlet lets in
#define SUPPLY_FULL "full"
/// The tank loses gas
#define SUPPLY_LOSING "losing"

/// Measures the gas of a tank and how much goes in and out. It lives only while somebody looks at the tank's console.
/datum/tank_supply_meter
	/// A tile of the tank, or null
	var/turf/start
	/// Weakrefs of the devices to measure when the room is not closed
	var/list/datum/weakref/linked
	/// Tiles of the tank, or null while the room around it is not closed. A hole made later does not change them, so the console shows the gas it costs.
	var/list/turf/tiles
	/// Weakref of each vent and injector in the tank -> its `released_moles` at the last sample
	var/list/released_before = list()
	/// Weakref of each vent in the tank -> its `siphoned_moles` at the last sample
	var/list/siphoned_before = list()
	/// Samples of the last SUPPLY_RATE_WINDOW, oldest first
	var/list/samples = list()
	/// Mole flow into the tank in mol/s, or null before SUPPLY_MIN_WINDOW has passed
	var/gas_in
	/// Mole flow out of the tank in mol/s, or null like `gas_in`
	var/gas_out
	/// Change of the gas in the tank in mol/s, or null like `gas_in`; a hole or a fire counts too
	var/change
	/// SUPPLY_FILLING, SUPPLY_STEADY, SUPPLY_FULL or SUPPLY_LOSING, or null while it is not known
	var/state

/datum/tank_supply_meter/New(turf/start, list/datum/weakref/linked)
	src.start = start
	src.linked = linked
	take_sample()

/// Looks for the tank until its room is closed, and starts to measure the devices that are new in it
/datum/tank_supply_meter/proc/find_tank()
	if(!tiles)
		tiles = find_tiles(start)
		if(tiles)
			// What was measured so far says nothing about the gas in the tank, and a linked device may be outside it.
			samples.Cut()
			released_before.Cut()
			siphoned_before.Cut()
			gas_in = null
			gas_out = null
	if(!tiles)
		for(var/datum/weakref/ref as anything in linked)
			watch_device(ref?.resolve())
		return
	for(var/turf/tile as anything in tiles)
		for(var/obj/machinery/atmospherics/unary/device in tile)
			watch_device(device)

/// Measures a vent or an injector from now on, unless it is measured already
/datum/tank_supply_meter/proc/watch_device(obj/machinery/atmospherics/unary/device)
	if(!device)
		return
	var/datum/weakref/ref = WEAKREF(device)
	if(ref in released_before)
		return
	if(istype(device, /obj/machinery/atmospherics/unary/vent_pump))
		var/obj/machinery/atmospherics/unary/vent_pump/vent = device
		released_before[ref] = vent.released_moles
		siphoned_before[ref] = vent.siphoned_moles
	else if(istype(device, /obj/machinery/atmospherics/unary/outlet_injector))
		var/obj/machinery/atmospherics/unary/outlet_injector/injector = device
		released_before[ref] = injector.released_moles

/// All tiles of the closed room around `start`, or null when there is no such room of SUPPLY_MAX_TANK_TILES or fewer
/datum/tank_supply_meter/proc/find_tiles(turf/start)
	if(!start)
		return null
	var/list/turf/found = list(start)
	// The list grows while it is walked.
	for(var/i = 1, i <= length(found), i++)
		var/turf/tile = found[i]
		for(var/direction in GLOB.cardinal)
			var/turf/next = get_step(tile, direction)
			if(!next || !tile.CanAtmosPass(direction) || !next.CanAtmosPass(REVERSE_DIR(direction)))
				continue
			if(isspaceturf(next))
				return null
			found |= next
		if(length(found) > SUPPLY_MAX_TANK_TILES)
			return null
	return found

/// Reads the devices and the tank, forgets samples that are too old and works out the flows
/datum/tank_supply_meter/proc/take_sample()
	find_tank()
	var/moved_in = 0
	var/moved_out = 0
	for(var/datum/weakref/ref as anything in released_before)
		var/device = ref.resolve()
		if(istype(device, /obj/machinery/atmospherics/unary/vent_pump))
			var/obj/machinery/atmospherics/unary/vent_pump/vent = device
			moved_in += moved_since(released_before[ref], vent.released_moles)
			moved_out += moved_since(siphoned_before[ref], vent.siphoned_moles)
			vent.released_moles = shortened_count(vent.released_moles)
			vent.siphoned_moles = shortened_count(vent.siphoned_moles)
			released_before[ref] = vent.released_moles
			siphoned_before[ref] = vent.siphoned_moles
		else if(istype(device, /obj/machinery/atmospherics/unary/outlet_injector))
			var/obj/machinery/atmospherics/unary/outlet_injector/injector = device
			moved_in += moved_since(released_before[ref], injector.released_moles)
			injector.released_moles = shortened_count(injector.released_moles)
			released_before[ref] = injector.released_moles
	samples += list(list(world.time, moved_in, moved_out, tank_moles()))
	while(length(samples) > 2 && world.time - samples[2][SAMPLE_TIME] >= SUPPLY_RATE_WINDOW)
		samples.Cut(1, 2)
	update_rates()

/// A device's count without the full SUPPLY_COUNTER_LIMITs in it
/datum/tank_supply_meter/proc/shortened_count(count)
	return count - SUPPLY_COUNTER_LIMIT * round(count / SUPPLY_COUNTER_LIMIT)

/// Moles moved between two readings of a device's count. Another console may have taken a SUPPLY_COUNTER_LIMIT off the count in between.
/datum/tank_supply_meter/proc/moved_since(before, now)
	return now >= before ? now - before : now + SUPPLY_COUNTER_LIMIT - before

/// Moles in the tank, or null when its tiles are not known
/datum/tank_supply_meter/proc/tank_moles()
	if(!tiles)
		return null
	. = 0
	for(var/turf/tile as anything in tiles)
		var/datum/gas_mixture/air = tile.get_air()
		. += air.total_moles()

/// Works out the flows and the state from the samples
/datum/tank_supply_meter/proc/update_rates()
	var/list/first = samples[1]
	var/list/last = samples[length(samples)]
	var/elapsed = last[SAMPLE_TIME] - first[SAMPLE_TIME]
	if(elapsed < SUPPLY_MIN_WINDOW)
		return
	elapsed /= 1 SECONDS
	var/moved_in = 0
	var/moved_out = 0
	for(var/i in 2 to length(samples))
		moved_in += samples[i][SAMPLE_IN]
		moved_out += samples[i][SAMPLE_OUT]
	gas_in = moved_in / elapsed
	gas_out = moved_out / elapsed
	if(!tiles)
		return

	change = (last[SAMPLE_MOLES] - first[SAMPLE_MOLES]) / elapsed
	var/start_change = max(SUPPLY_MIN_CHANGE, SUPPLY_MIN_CHANGE_SHARE * max(gas_in, gas_out), last[SAMPLE_MOLES] / SUPPLY_LONGEST_TIME)
	var/stop_change = start_change * SUPPLY_STOP_SHARE
	// An inlet that opens and closes around its limit makes the gas of a full tank swing, so the change says nothing there.
	if(is_full())
		state = SUPPLY_FULL
	else if(change < -(state == SUPPLY_LOSING ? stop_change : start_change))
		state = SUPPLY_LOSING
	else if(change > (state == SUPPLY_FILLING ? stop_change : start_change))
		state = SUPPLY_FILLING
	else
		state = SUPPLY_STEADY

/// Whether a working inlet that stops at a set pressure keeps the tank filled up to it
/datum/tank_supply_meter/proc/is_full()
	var/full_share = state == SUPPLY_FULL ? SUPPLY_NOT_FULL_SHARE : SUPPLY_FULL_SHARE
	for(var/datum/weakref/ref as anything in released_before)
		var/obj/machinery/atmospherics/unary/outlet_injector/injector = ref.resolve()
		if(!istype(injector) || !injector.external_pressure_bound || !injector.on || (injector.stat & NOPOWER))
			continue
		var/turf/tile = get_turf(injector)
		var/datum/gas_mixture/air = tile.get_air()
		if(air.return_pressure() >= full_share * injector.external_pressure_bound)
			return TRUE
	return FALSE

/**
 * The measured values for the window. A part the tank does not have has no entry.
 *
 * `gas_in` and `gas_out` are null until they are measured, `lasts` is in seconds and only there while the tank loses gas.
 */
/datum/tank_supply_meter/proc/get_data()
	. = list()
	var/has_inlet = FALSE
	var/has_outlet = FALSE
	for(var/datum/weakref/ref as anything in released_before)
		var/obj/machinery/atmospherics/device = ref.resolve()
		if(!device)
			continue
		var/obj/machinery/atmospherics/unary/vent_pump/vent = device
		if(istype(vent) && !vent.releasing)
			has_outlet = TRUE
		else
			has_inlet = TRUE
	if(has_inlet)
		.["gas_in"] = isnull(gas_in) ? null : round(gas_in, 0.1)
	if(has_outlet)
		.["gas_out"] = isnull(gas_out) ? null : round(gas_out, 0.1)
	if(!tiles)
		return
	var/moles = samples[length(samples)][SAMPLE_MOLES]
	.["moles"] = round(moles)
	.["state"] = state
	if(state == SUPPLY_LOSING)
		.["lasts"] = round(moles / -change)

/obj/machinery/atmospherics/air_sensor
	icon_state = "gsensor1"
	name = "gas sensor"

	//multitool_menu_type = /datum/multitool_menu/idtag/freq/air_sensor
	frequency = ATMOS_TANKS_FREQ
	on = TRUE

	var/bolts = TRUE
	var/id_tag

	var/list/sensor_data = list()

	var/output = SENSOR_SCAN_PRESSURE|SENSOR_SCAN_TEMPERATURE
	var/list/output_gasses = list()

/obj/machinery/atmospherics/air_sensor/Initialize(mapload)
	. = ..()
	GLOB.gas_sensors += src
	SSair.atmos_machinery += src
	if(output_gasses)
		output_gasses = string_assoc_list(output_gasses)
	if(id_tag)
		register_id(id_tag, src, GLOB.sensors_by_tag)

/obj/machinery/atmospherics/air_sensor/Destroy()
	GLOB.gas_sensors -= src
	SSair.atmos_machinery -= src
	if(id_tag && weak_reference == GLOB.sensors_by_tag[id_tag])
		GLOB.sensors_by_tag -= id_tag
	return ..()

/obj/machinery/atmospherics/air_sensor/get_data()
	var/list/data = sensor_data.Copy()
	data["name"] = name
	return sensor_data

/obj/machinery/atmospherics/air_sensor/update_icon_state()
	icon_state = "gsensor[on]"

/obj/machinery/atmospherics/air_sensor/proc/toggle_out_flag(bitflag_value)
	if(!isnum(bitflag_value))
		return
	if(output & bitflag_value)
		output &= ~bitflag_value
	else
		output |= bitflag_value

/obj/machinery/atmospherics/air_sensor/proc/toggle_bolts()
	bolts = !bolts
	if(bolts)
		visible_message("You hear a quite click as the [src] bolts to the floor", "You hear a quite click")
	else
		visible_message("You hear a quite click as the [src]'s floor bolts raise", "You hear a quite click")
/*
/obj/machinery/atmospherics/air_sensor/multitool_act(mob/user, obj/item/I)
	. = TRUE
	multitool_menu_interact(user, I)
*/
/obj/machinery/atmospherics/air_sensor/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(bolts)
		to_chat(user, "[src] is bolted to the floor! You can't detach it like this.")
		return .
	to_chat(user, span_notice("You begin to unfasten [src]..."))
	if(!I.use_tool(src, user, 4 SECONDS, volume = I.tool_volume) || bolts)
		return .
	user.visible_message("[user] unfastens [src].", span_notice("You have unfastened [src]."), "You hear ratchet.")
	new /obj/item/pipe_gsensor(loc)
	qdel(src)

/obj/machinery/atmospherics/air_sensor/process_atmos()
	if(!on)
		return

	var/turf/location = get_turf(src)
	var/datum/gas_mixture/air_sample = location.get_air()

	if(output & SENSOR_SCAN_PRESSURE)
		sensor_data[TLV_PRESSURE] = round(air_sample.return_pressure(), 0.1)

	if(output & SENSOR_SCAN_TEMPERATURE)
		sensor_data[TLV_TEMPERATURE] = round(air_sample.temperature(), 0.1)

	if(!length(output_gasses))
		return

	var/total_moles = air_sample.total_moles()
	sensor_data[TLV_TOTAL_MOLES] = total_moles

	if(total_moles <= 0)
		return

	var/list/cached_moles = air_sample.moles
	for(var/gas_key in output_gasses & cached_moles)
		sensor_data[gas_key] = round(100 * cached_moles[gas_key] / total_moles, 0.1)

/obj/machinery/atmospherics/air_sensor/o2
	output_gasses = list(/datum/gas/oxygen = TRUE)

/obj/machinery/atmospherics/air_sensor/n2
	output_gasses = list(/datum/gas/nitrogen = TRUE)

/obj/machinery/atmospherics/air_sensor/pl
	output_gasses = list(/datum/gas/plasma = TRUE)

/obj/machinery/atmospherics/air_sensor/n2o
	output_gasses = list(/datum/gas/nitrous_oxide = TRUE)

/obj/machinery/atmospherics/air_sensor/co2
	output_gasses = list(/datum/gas/carbon_dioxide = TRUE)

/obj/machinery/atmospherics/air_sensor/all
	output = ALL

/obj/machinery/atmospherics/air_sensor/all/Initialize(mapload)
	output_gasses = typecacheof(/datum/gas, TRUE)
	return ..()

/obj/machinery/computer/general_air_control
	name = "Computer"
	icon_screen = "tank"
	icon_keyboard = "atmos_key"
	circuit = /obj/item/circuitboard/air_management
	req_access = list(ACCESS_ENGINE, ACCESS_ATMOSPHERICS)

	//multitool_menu_type = /datum/multitool_menu/idtag/freq/general_air_control

	var/show_sensors = TRUE
	var/list/sensors
	var/list/sensors_objects = list()

/obj/machinery/computer/general_air_control/Initialize(mapload)
	..()
	if(!sensors)
		sensors = list()
	initial_linkage()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/general_air_control/LateInitialize()
	initial_linkage()
	return ..()

/obj/machinery/computer/general_air_control/proc/initial_linkage()
	var/list/cached_sensors = GLOB.sensors_by_tag
	var/list/cached_sensors_objects = sensors_objects
	for(var/sensor_id in sensors)
		cached_sensors_objects[sensor_id] = cached_sensors[sensor_id]

/obj/machinery/computer/general_air_control/Destroy()
	LAZYCLEARLIST(sensors)
	return ..()

/obj/machinery/computer/general_air_control/attack_hand(mob/user)
	ui_interact(user)

/obj/machinery/computer/general_air_control/ui_state(mob/user)
	return GLOB.default_state

/obj/machinery/computer/general_air_control/ui_interact(mob/user, datum/tgui/ui = null)
	if(!(datum_flags & DF_ISPROCESSING))
		START_PROCESSING(SSmachines, src)

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		// We can use the same template here for sensors and for tanks with inlets/outlets with TGUI memes
		ui = new(user, src, "AtmosTankControl", name)
		ui.open()

/obj/machinery/computer/general_air_control/process()
	if(SStgui.update_uis(src))
		return

	return PROCESS_KILL

/obj/machinery/computer/general_air_control/ui_data(mob/user)
	var/list/data = ..()
	var/list/sensors = list()
	for(var/id, ref in sensors_objects)
		var/datum/weakref/object_ref = ref
		var/obj/machinery/atmospherics/air_sensor/sensor = object_ref?.resolve()
		if(!sensor)
			continue
		var/list/sensor_data = sensor.get_data()
		sensor_data["name"] = src.sensors[id] || sensor_data["name"]
		sensors += list(sensor.get_data())
	data["sensors"] = sensors
	return data

/obj/machinery/computer/general_air_control/ui_static_data(mob/user)
	return return_atmos_handbooks()

/obj/machinery/computer/general_air_control/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return


	if(action == "command")
		var/device_id = params["uid"]
		var/command = params["cmd"]
		var/value = params["val"]
		var/obj/machinery/atmospherics/machine = locateUID(device_id)
		if(machine && (machine.stat & (NOPOWER|BROKEN)))
			return
		var/list/result = list()
		if(value)
			result[command] = value
		else
			result += command
		machine.update_params(result)
		return TRUE

/*
/obj/machinery/computer/general_air_control/multitool_act(mob/user, obj/item/I)
	. = TRUE
	multitool_menu_interact(user, I)
*/

/obj/machinery/computer/general_air_control/large_tank_control
	circuit = /obj/item/circuitboard/large_tank_control
	req_access = list(ACCESS_ENGINE, ACCESS_ATMOSPHERICS)
	//multitool_menu_type = /datum/multitool_menu/idtag/freq/general_air_control/large_tank_control

	var/input_tag
	var/output_tag
	/// `id_tag` of the tank's outlet on the second supply line, if the tank has one
	var/second_output_tag

	var/datum/weakref/input_ref

	var/datum/weakref/output_ref
	/// The outlet with `second_output_tag`
	var/datum/weakref/second_output_ref
	/// `id_tag` of the pump that feeds the station from this tank, if there is one
	var/feed_pump_tag
	/// The pump with `feed_pump_tag`
	var/datum/weakref/feed_pump_ref
	/// Measures the tank's gas while somebody has the window open
	var/datum/tank_supply_meter/supply_meter

	var/static/list/input_linkable = list(
		/obj/machinery/atmospherics/unary/outlet_injector,
		/obj/machinery/atmospherics/unary/vent_pump,
	)
	var/static/list/output_linkable = list(
		/obj/machinery/atmospherics/unary/vent_pump,
	)

	var/pressure_setting = ONE_ATMOSPHERE * 45

/obj/machinery/computer/general_air_control/large_tank_control/initial_linkage()
	. = ..()
	input_ref = GLOB.injectors_by_tag[input_tag]
	if(!input_ref)
		input_ref = GLOB.pumps_by_tag[input_tag]
	output_ref = GLOB.pumps_by_tag[output_tag]
	second_output_ref = GLOB.pumps_by_tag[second_output_tag]
	feed_pump_ref = GLOB.pumps_by_tag[feed_pump_tag]
	for(var/datum/weakref/vent_ref as anything in list(input_ref, output_ref, second_output_ref))
		set_vent_serves_tank(vent_ref, TRUE)

/obj/machinery/computer/general_air_control/large_tank_control/Destroy()
	QDEL_NULL(supply_meter)
	return ..()

/obj/machinery/computer/general_air_control/large_tank_control/ui_interact(mob/user, datum/tgui/ui = null)
	if(!supply_meter)
		supply_meter = new(tank_start(), list(input_ref, output_ref, second_output_ref))
	return ..()

/obj/machinery/computer/general_air_control/large_tank_control/process()
	supply_meter?.take_sample()
	. = ..()
	if(. == PROCESS_KILL)
		QDEL_NULL(supply_meter)

/// A tile of the tank, or null when nothing linked to the console is left in it
/obj/machinery/computer/general_air_control/large_tank_control/proc/tank_start()
	// The sensor goes first: an outlet of another tank can have the same tag.
	for(var/sensor_id, sensor_ref in sensors_objects)
		var/datum/weakref/ref = sensor_ref
		var/obj/machinery/atmospherics/air_sensor/sensor = ref?.resolve()
		if(istype(sensor))
			return get_turf(sensor)
	for(var/datum/weakref/ref as anything in list(output_ref, second_output_ref, input_ref))
		var/obj/machinery/atmospherics/device = ref?.resolve()
		if(device)
			return get_turf(device)

/// What the window shows about the tank's supply, or null when there is nothing to show. A part that is missing has no entry.
/obj/machinery/computer/general_air_control/large_tank_control/proc/supply_data()
	. = supply_meter?.get_data() || list()
	var/obj/machinery/atmospherics/binary/pump/feed_pump = feed_pump_ref?.resolve()
	if(istype(feed_pump) && feed_pump.parent2)
		.["feed_pressure"] = round(feed_pump.parent2.air.return_pressure(), 0.1)
	if(!length(.))
		return null

/// Tells a linked vent whether it serves this console's tank; other linked machines never obey an air alarm.
/// The vents of a deleted console go on serving the tank, so that no alarm cuts the station's supply off.
/obj/machinery/computer/general_air_control/large_tank_control/proc/set_vent_serves_tank(datum/weakref/vent_ref, serves_tank)
	var/obj/machinery/atmospherics/unary/vent_pump/vent = vent_ref?.resolve()
	if(istype(vent))
		vent.set_serves_tank(serves_tank)

/*
/obj/machinery/computer/general_air_control/large_tank_control/multitool_act(mob/user, obj/item/I)
	. = TRUE
	multitool_menu_interact(user, I)
*/

/obj/machinery/computer/general_air_control/large_tank_control/proc/can_link_to_input(obj/device_to_link)
	if(is_type_in_list(device_to_link, input_linkable))
		return TRUE
	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/can_link_to_output(obj/device_to_link)
	if(is_type_in_list(device_to_link, output_linkable))
		return TRUE
	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/link_input(obj/device_to_link)
	if(istype(device_to_link, /obj/machinery/atmospherics/unary/vent_pump))
		var/obj/machinery/atmospherics/unary/vent_pump/input_vent_pump = device_to_link
		unlink_input()
		input_ref = WEAKREF(input_vent_pump)
		set_vent_serves_tank(input_ref, TRUE)
		input_vent_pump.update_params(list(
			"direction" = TRUE,
			"checks" = 0,
		))
		return TRUE
	else if(istype(device_to_link, /obj/machinery/atmospherics/unary/outlet_injector))
		var/obj/machinery/atmospherics/unary/vent_pump/input_outlet_injector = device_to_link
		unlink_input()
		input_ref = WEAKREF(input_outlet_injector)
		return TRUE

	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/link_output(obj/device_to_link)
	if(istype(device_to_link, /obj/machinery/atmospherics/unary/vent_pump))
		var/obj/machinery/atmospherics/unary/vent_pump/output_vent_pump = device_to_link
		unlink_output()
		output_ref = WEAKREF(output_vent_pump)
		set_vent_serves_tank(output_ref, TRUE)
		output_vent_pump.update_params(list(
			"direction" = FALSE,
			"checks" = ONLY_CHECK_INT_PRESSURE
		))
		return TRUE
	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/unlink_input()
	var/datum/weakref/old_ref = input_ref
	input_ref = null
	// The same vent can be linked twice.
	set_vent_serves_tank(old_ref, old_ref in list(output_ref, second_output_ref))

/obj/machinery/computer/general_air_control/large_tank_control/proc/unlink_output()
	var/datum/weakref/old_ref = output_ref
	output_ref = null
	set_vent_serves_tank(old_ref, old_ref in list(input_ref, second_output_ref))

/obj/machinery/computer/general_air_control/large_tank_control/ui_data(mob/user)
	var/list/data = ..()
	var/list/inlets = list()
	var/list/outlets = list()

	var/obj/machinery/atmospherics/inlet = input_ref?.resolve()
	if(inlet)
		inlets += list(inlet.get_data())

	var/obj/machinery/atmospherics/outlet = output_ref?.resolve()
	if(outlet)
		outlets += list(outlet.get_data())

	var/obj/machinery/atmospherics/second_outlet = second_output_ref?.resolve()
	if(second_outlet)
		outlets += list(second_outlet.get_data())

	data["inlets"] = inlets
	data["outlets"] = outlets
	data["supply"] = supply_data()
	return data

/obj/machinery/computer/general_air_control/fuel_injection
	icon_screen = "atmos"
	circuit = /obj/item/circuitboard/injector_control

	var/device_tag
	var/datum/weakref/device_ref

/obj/machinery/computer/general_air_control/fuel_injection/initial_linkage()
	device_ref = GLOB.injectors_by_tag[device_tag]

/obj/machinery/computer/general_air_control/fuel_injection/ui_data(mob/user)
	var/list/data = ..()
	var/list/inlets = list()

	var/obj/machinery/atmospherics/inlet = device_ref?.resolve()
	if(inlet)
		inlets += list(inlet.get_data())

	data["inlets"] = inlets
	return data

#undef SUPPLY_RATE_WINDOW
#undef SUPPLY_MIN_WINDOW
#undef SUPPLY_MAX_TANK_TILES
#undef SUPPLY_COUNTER_LIMIT
#undef SUPPLY_MIN_CHANGE
#undef SUPPLY_MIN_CHANGE_SHARE
#undef SUPPLY_LONGEST_TIME
#undef SUPPLY_STOP_SHARE
#undef SUPPLY_FULL_SHARE
#undef SUPPLY_NOT_FULL_SHARE
#undef SAMPLE_TIME
#undef SAMPLE_IN
#undef SAMPLE_OUT
#undef SAMPLE_MOLES
#undef SUPPLY_FILLING
#undef SUPPLY_STEADY
#undef SUPPLY_FULL
#undef SUPPLY_LOSING
