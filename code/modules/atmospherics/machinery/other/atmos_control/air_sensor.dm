/obj/machinery/air_sensor
	icon_state = "gsensor1"
	name = "gas sensor"
	multitool_menu_type = /datum/multitool_menu/air_sensor
	anchored = TRUE

	///Is this sensor on
	var/on = TRUE

	var/bolts = TRUE
	var/id_tag

	var/list/sensor_data = list()

	var/output = SENSOR_SCAN_PRESSURE|SENSOR_SCAN_TEMPERATURE
	var/list/output_gasses = list()

/obj/machinery/air_sensor/Initialize(mapload)
	. = ..()
	GLOB.gas_sensors += src
	SSair.start_processing_machine(src)
	if(id_tag)
		register_id(id_tag, src, GLOB.sensors_by_tag)

/obj/machinery/air_sensor/Destroy()
	GLOB.gas_sensors -= src
	SSair.stop_processing_machine(src)
	if(id_tag && weak_reference == GLOB.sensors_by_tag[id_tag])
		GLOB.sensors_by_tag -= id_tag
	return ..()

/obj/machinery/air_sensor/proc/get_data()
	var/list/data = sensor_data.Copy()
	data["name"] = name
	return sensor_data

/obj/machinery/air_sensor/update_icon_state()
	icon_state = "gsensor[on]"

/obj/machinery/air_sensor/proc/toggle_out_flag(bitflag_value)
	if(!isnum(bitflag_value))
		return
	if(output & bitflag_value)
		output &= ~bitflag_value
	else
		output |= bitflag_value

/obj/machinery/air_sensor/proc/toggle_out_gas(gas_value)
	if(!ispath(gas_value))
		return
	if(gas_value in output_gasses)
		output_gasses -= gas_value
	else
		output_gasses[gas_value] = TRUE

/obj/machinery/air_sensor/proc/toggle_bolts()
	bolts = !bolts
	if(bolts)
		visible_message("You hear a quite click as the [src] bolts to the floor", "You hear a quite click")
	else
		visible_message("You hear a quite click as the [src]'s floor bolts raise", "You hear a quite click")

/obj/machinery/air_sensor/multitool_act(mob/user, obj/item/I)
	. = TRUE
	multitool_menu_interact(user, I)

/obj/machinery/air_sensor/wrench_act(mob/user, obj/item/I)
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

/obj/machinery/air_sensor/process_atmos()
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

/obj/machinery/air_sensor/o2
	output_gasses = list(/datum/gas/oxygen = TRUE)

/obj/machinery/air_sensor/n2
	output_gasses = list(/datum/gas/nitrogen = TRUE)

/obj/machinery/air_sensor/pl
	output_gasses = list(/datum/gas/plasma = TRUE)

/obj/machinery/air_sensor/n2o
	output_gasses = list(/datum/gas/nitrous_oxide = TRUE)

/obj/machinery/air_sensor/co2
	output_gasses = list(/datum/gas/carbon_dioxide = TRUE)

/obj/machinery/air_sensor/all
	output = ALL

/obj/machinery/air_sensor/all/Initialize(mapload)
	output_gasses = typecacheof(/datum/gas, TRUE)
	return ..()
