/obj/machinery/atmospherics/meter
	name = "gas flow meter"
	desc = "It measures something."
	icon = 'icons/map_icons/objects.dmi'
	icon_state = "/obj/machinery/atmospherics/meter"
	post_init_icon_state = "meter"
	can_unwrench = TRUE
	layer = GAS_PIPE_VISIBLE_LAYER + GAS_PUMP_OFFSET
	layer_offset = GAS_PUMP_OFFSET
	greyscale_config = /datum/greyscale_config/meter
	greyscale_colors = COLOR_GRAY
	max_integrity = 150
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 100, FIRE = 40, ACID = 0)
	idle_power_usage = 2
	active_power_usage = 5

	var/obj/machinery/atmospherics/pipe/target = null
	var/id
	/// The display_key() the icon was last drawn from
	var/drawn_display_key

/obj/machinery/atmospherics/meter/Initialize(mapload)
	. = ..(mapload)

	AddComponent(/datum/component/usb_port, list(
		/obj/item/circuit_component/atmos_meter,
	))

	SSair.atmos_machinery += src
	target = locate(/obj/machinery/atmospherics/pipe) in loc
	if(id)
		register_id(id, src, GLOB.sensors_by_tag)

/obj/machinery/atmospherics/meter/Destroy()
	SSair.atmos_machinery -= src
	target = null
	if(id && weak_reference == GLOB.sensors_by_tag[id])
		GLOB.sensors_by_tag -= id
	return ..()

/// display_key() packs `reading * METER_KEY_TINTS + tint`: every tint is below this
#define METER_KEY_TINTS 16
/// The reading of a meter with nothing to show, drawn as "meter"
#define METER_READING_OFF 0
/// The reading of a meter at or near vacuum, drawn as "meter0"
#define METER_READING_EMPTY 1
/// The reading of a meter over the last band, drawn as "meter4"
#define METER_READING_FULL 40
/// Band readings are band * METER_READING_BAND + value, drawn as "meter[band]_[value]"
#define METER_READING_BAND 10

/// What the meter shows now as one number, `reading * METER_KEY_TINTS + tint`, so a pass can tell a change without building a string or list.
/// `reading` is one of the METER_READING_* values; `tint` indexes meter_colors(), 0 keeps the current colors.
/obj/machinery/atmospherics/meter/proc/display_key()
	if(!target)
		return 0

	if(stat & (BROKEN|NOPOWER))
		return 0

	var/datum/gas_mixture/environment = target.return_obj_air()
	if(!environment)
		return METER_READING_EMPTY * METER_KEY_TINTS

	var/reading
	var/env_pressure = environment.return_pressure()
	if(env_pressure <= 0.15 * ONE_ATMOSPHERE)
		reading = METER_READING_EMPTY
	else if(env_pressure <= 1.8 * ONE_ATMOSPHERE)
		reading = METER_READING_BAND + round(env_pressure / (ONE_ATMOSPHERE * 0.3) + 0.5)
	else if(env_pressure <= 30*ONE_ATMOSPHERE)
		reading = 2 * METER_READING_BAND + round(env_pressure/(ONE_ATMOSPHERE*5)-0.35) + 1
	else if(env_pressure <= 59*ONE_ATMOSPHERE)
		reading = 3 * METER_READING_BAND + round(env_pressure / (ONE_ATMOSPHERE*5) - 6) + 1
	else
		reading = METER_READING_FULL

	var/env_temperature = environment.temperature()
	var/tint
	if(env_pressure == 0 || env_temperature == 0)
		tint = 1
	else
		switch(env_temperature)
			if(HEAT_WARNING_3 to INFINITY)
				tint = 2
			if(HEAT_WARNING_2 to HEAT_WARNING_3)
				tint = 3
			if(HEAT_WARNING_1 to HEAT_WARNING_2)
				tint = 4
			if(COLD_WARNING_1 to HEAT_WARNING_1)
				tint = 5
			if(COLD_WARNING_2 to COLD_WARNING_1)
				tint = 6
			if(COLD_WARNING_3 to COLD_WARNING_2)
				tint = 7
			else
				tint = 8

	return reading * METER_KEY_TINTS + tint

/// The greyscale colors display_key() indexes
/obj/machinery/atmospherics/meter/proc/meter_colors()
	var/static/list/colors = list(COLOR_GRAY, COLOR_RED, COLOR_ORANGE, COLOR_YELLOW, COLOR_VIBRANT_LIME, COLOR_CYAN, COLOR_BLUE, COLOR_VIOLET)
	return colors

/// The icon state and greyscale colors for a display_key(). Null colors keep the current ones.
/obj/machinery/atmospherics/meter/proc/display_state(key = display_key())
	var/reading = round(key / METER_KEY_TINTS)
	var/tint = key % METER_KEY_TINTS
	var/new_icon_state
	switch(reading)
		if(METER_READING_OFF)
			new_icon_state = "meter"
		if(METER_READING_EMPTY)
			new_icon_state = "meter0"
		if(METER_READING_FULL)
			new_icon_state = "meter4"
		else
			new_icon_state = "meter[round(reading / METER_READING_BAND)]_[reading % METER_READING_BAND]"
	return list(new_icon_state, tint ? meter_colors()[tint] : null)

/obj/machinery/atmospherics/meter/update_icon_state()
	drawn_display_key = display_key()
	var/list/display = display_state(drawn_display_key)
	icon_state = display[1]
	if(display[2])
		set_greyscale_colors(colors = display[2])

/obj/machinery/atmospherics/meter/process_atmos()
	if(display_key() != drawn_display_key)
		update_appearance(UPDATE_ICON_STATE)

/obj/machinery/atmospherics/meter/get_data()
	var/datum/gas_mixture/environment = target.return_obj_air()
	var/list/data = list()
	data[TLV_TEMPERATURE] = environment.temperature()
	data[TLV_PRESSURE] = environment.return_pressure()
	data["name"] = name
	return data

/obj/machinery/atmospherics/meter/proc/status()
	var/t = ""
	if(target)
		var/datum/gas_mixture/environment = target.return_obj_air()
		if(environment)
			t += "The pressure gauge reads [round(environment.return_pressure(), 0.01)] kPa; [round(environment.temperature(), 0.01)]&deg;K ([round(environment.temperature() - T0C, 0.01)]&deg;C)"
		else
			t += "The sensor error light is blinking."
	else
		t += "The connect error light is blinking."
	return t

/obj/machinery/atmospherics/meter/examine(mob/user)
	. = ..()
	if(get_dist(user, src) > 3 && !(isAI(user) || isdead(user)))
		. += span_boldnotice("You are too far away to read it.")

	else if(stat & (NOPOWER|BROKEN))
		. += span_danger("The display is off.")

	else if(target)
		var/datum/gas_mixture/environment = target.return_obj_air()
		if(environment)
			. += span_notice("The pressure gauge reads [round(environment.return_pressure(), 0.01)] kPa; [round(environment.temperature(), 0.01)]K ([round(environment.temperature() - T0C, 0.01)]&deg;C).")
		else
			. += span_warning("The sensor error light is blinking.")
	else
		. += span_warning("The connect error light is blinking.")

/obj/machinery/atmospherics/meter/Click()
	if(isAI(usr)) // ghosts can call ..() for examine
		usr.examinate(src)
		return 1

	return ..()

/obj/machinery/atmospherics/meter/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		new /obj/item/pipe_meter(loc)
	qdel(src)

/obj/machinery/atmospherics/meter/singularity_pull(atom/singularity, current_size)
	..()
	if(current_size >= STAGE_FIVE)
		deconstruct()

/obj/item/circuit_component/atmos_meter
	display_name = "Атмосферный измеритель"
	desc = "Позволяет считывать давление и температуру в трубопроводе."

	///Signals the circuit to retrieve the pipenet's current pressure and temperature
	var/datum/port/input/request_data

	///Pressure of the pipenet
	var/datum/port/output/pressure
	///Temperature of the pipenet
	var/datum/port/output/temperature

	///The component parent object
	var/obj/machinery/atmospherics/meter/connected_meter

/obj/item/circuit_component/atmos_meter/Destroy()
	if(connected_meter)
		unregister_usb_parent(connected_meter)
	request_data = null
	pressure = null
	temperature = null
	. = ..()

/obj/item/circuit_component/atmos_meter/populate_ports()
	request_data = add_input_port("Запрос данных счётчика", PORT_TYPE_SIGNAL, trigger = PROC_REF(request_meter_data))

	pressure = add_output_port("Давление", PORT_TYPE_NUMBER)
	temperature = add_output_port("Температура", PORT_TYPE_NUMBER)

/obj/item/circuit_component/atmos_meter/register_usb_parent(atom/movable/shell)
	. = ..()
	if(!istype(shell, /obj/machinery/atmospherics/meter))
		return

	connected_meter = shell

/obj/item/circuit_component/atmos_meter/unregister_usb_parent(atom/movable/shell)
	connected_meter = null
	return ..()

/obj/item/circuit_component/atmos_meter/proc/request_meter_data()
	CIRCUIT_TRIGGER
	if(!connected_meter)
		return

	var/datum/gas_mixture/environment = connected_meter.target.return_obj_air()
	pressure.set_output(environment.return_pressure())
	temperature.set_output(environment.temperature())

#undef METER_KEY_TINTS
#undef METER_READING_OFF
#undef METER_READING_EMPTY
#undef METER_READING_FULL
#undef METER_READING_BAND
