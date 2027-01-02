#define AIR_COMPUTER_MULTITOOL_SENSOR "Сенсор"
#define AIR_COMPUTER_MULTITOOL_INPUT "Ввод"
#define AIR_COMPUTER_MULTITOOL_OUTPUT "Вывод"

/obj/machinery/computer/general_air_control
	name = "Computer"
	icon_screen = "tank"
	icon_keyboard = "atmos_key"
	circuit = /obj/item/circuitboard/air_management
	req_access = list(ACCESS_ENGINE, ACCESS_ATMOSPHERICS)

	var/show_sensors = TRUE
	var/list/sensors
	var/list/sensors_objects = list()
	var/static/list/sensor_types = typecacheof(list(
		/obj/machinery/air_sensor,
		/obj/machinery/meter,
	))

/obj/machinery/computer/general_air_control/Initialize(mapload)
	. = ..()
	if(!sensors)
		sensors = list()
	register_context()

/obj/machinery/computer/general_air_control/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(ismultitool(held_item))
		context[SCREENTIP_CONTEXT_RMB] = "Load from buffer"
		context[SCREENTIP_CONTEXT_LMB] = "Unlink machine"
	return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/computer/general_air_control/post_machine_initialize()
	initial_linkage()
	return ..()

/obj/machinery/computer/general_air_control/proc/initial_linkage()
	var/list/cached_sensors = GLOB.sensors_by_tag
	var/list/cached_sensors_objects = sensors_objects
	for(var/sensor_id in sensors)
		cached_sensors_objects[cached_sensors[sensor_id]] = TRUE

/obj/machinery/computer/general_air_control/Destroy()
	LAZYCLEARLIST(sensors)
	return ..()

/obj/machinery/computer/general_air_control/attack_hand(mob/user)
	ui_interact(user)

/obj/machinery/computer/general_air_control/proc/get_possible_slots(machinery_path)
	var/list/data = list()
	if(sensor_types[machinery_path])
		data += AIR_COMPUTER_MULTITOOL_SENSOR
	return data

/obj/machinery/computer/general_air_control/proc/link_device(datum/weakref/machine, slot)
	if(slot == AIR_COMPUTER_MULTITOOL_SENSOR)
		if(!(machine in sensors_objects))
			return
		sensors[machine] = TRUE

/obj/machinery/computer/general_air_control/proc/unlink(datum/weakref/machine)
	sensors -= machine

/obj/machinery/computer/general_air_control/proc/get_linked_machines()
	return sensors

/obj/machinery/computer/general_air_control/multitool_act(mob/living/user, obj/item/multitool/tool)
	if(!tool.buffer)
		return
	var/list/possible_variants = get_possible_slots(tool.buffer.type)
	var/slot = tgui_input_list(user, "Выберите слот для привязки", "Привязка", possible_variants)
	if(isnull(slot))
		return
	link_device(WEAKREF(tool.buffer), slot)

/obj/machinery/computer/general_air_control/multitool_act_secondary(mob/living/user, obj/item/tool)
	var/list/linked_machines = list()
	for(var/datum/weakref/link as anything in get_linked_machines())
		var/obj/machinery/result = link.resolve()
		if(!result)
			return
		linked_machines[result] = link
	var/machine = tgui_input_list(user, "Выберите слот для привязки", "Привязка", linked_machines)
	if(isnull(machine))
		return
	unlink(linked_machines[machine])

/obj/machinery/computer/general_air_control/ui_state(mob/user)
	return GLOB.default_state

/obj/machinery/computer/general_air_control/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		// We can use the same template here for sensors and for tanks with inlets/outlets with TGUI memes
		ui = new(user, src, "AtmosTankControl", name)
		ui.open()

/obj/machinery/computer/general_air_control/ui_data(mob/user)
	var/list/data = ..()
	var/list/sensors = list()
	for(var/id, ref in sensors_objects)
		var/datum/weakref/object_ref = ref
		var/obj/machinery/air_sensor/sensor = object_ref.resolve()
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
		if(machine && (machine.machine_stat & (NOPOWER|BROKEN)))
			return
		var/list/result = list()
		if(value)
			result[command] = value
		else
			result += command
		machine.update_params(result)
		return TRUE

/obj/machinery/computer/general_air_control/large_tank_control
	circuit = /obj/item/circuitboard/large_tank_control
	req_access = list(ACCESS_ENGINE, ACCESS_ATMOSPHERICS)

	var/input_tag
	var/output_tag

	var/datum/weakref/input_ref

	var/datum/weakref/output_ref

	var/static/list/input_linkable = typecacheof(list(
		/obj/machinery/atmospherics/components/unary/outlet_injector = TRUE,
		/obj/machinery/atmospherics/components/unary/vent_pump = TRUE,
	))
	var/static/list/output_linkable = typecacheof(list(
		/obj/machinery/atmospherics/components/unary/vent_pump = TRUE,
	))

	var/pressure_setting = ONE_ATMOSPHERE * 45

/obj/machinery/computer/general_air_control/large_tank_control/initial_linkage()
	. = ..()
	input_ref = GLOB.injectors_by_tag[input_tag]
	if(!input_ref)
		input_ref = GLOB.pumps_by_tag[input_tag]
	output_ref = GLOB.pumps_by_tag[output_tag]

/obj/machinery/computer/general_air_control/large_tank_control/get_possible_slots(machinery_path)
	var/list/data = ..()
	if(can_link_to_input(machinery_path))
		data += AIR_COMPUTER_MULTITOOL_INPUT
	if(can_link_to_output(machinery_path))
		data += AIR_COMPUTER_MULTITOOL_OUTPUT
	return data

/obj/machinery/computer/general_air_control/large_tank_control/link_device(datum/weakref/machine, slot)
	if(slot == AIR_COMPUTER_MULTITOOL_OUTPUT)
		if(output_ref)
			return
		output_ref = machine
		return
	if(slot == AIR_COMPUTER_MULTITOOL_INPUT)
		if(input_ref)
			return
		input_ref = machine
		return
	return ..()

/obj/machinery/computer/general_air_control/large_tank_control/get_linked_machines()
	var/list/data = ..()
	if(input_ref)
		if(!input_ref.resolve())
			input_ref = null
		else
			data[input_ref] = TRUE
	if(output_ref)
		if(!output_ref.resolve())
			output_ref = null
		else
			data[output_ref] = TRUE
	return data

/obj/machinery/computer/general_air_control/large_tank_control/unlink(datum/weakref/machine)
	. = ..()
	if(input_ref == machine)
		input_ref = null
	if(output_ref == machine)
		output_ref = null

/obj/machinery/computer/general_air_control/large_tank_control/proc/can_link_to_input(obj/device_to_link)
	if(is_type_in_list(device_to_link, input_linkable))
		return TRUE
	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/can_link_to_output(obj/device_to_link)
	if(is_type_in_list(device_to_link, output_linkable))
		return TRUE
	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/link_input(obj/device_to_link)
	if(istype(device_to_link, /obj/machinery/atmospherics/components/unary/vent_pump))
		var/obj/machinery/atmospherics/components/unary/vent_pump/input_vent_pump = device_to_link
		input_ref = WEAKREF(input_vent_pump)
		input_vent_pump.update_params(list(
			"direction" = TRUE,
			"checks" = NONE,
		))
		return TRUE
	else if(istype(device_to_link, /obj/machinery/atmospherics/components/unary/outlet_injector))
		var/obj/machinery/atmospherics/components/unary/vent_pump/input_outlet_injector = device_to_link
		input_ref = WEAKREF(input_outlet_injector)
		return TRUE

	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/link_output(obj/device_to_link)
	if(istype(device_to_link, /obj/machinery/atmospherics/components/unary/vent_pump))
		var/obj/machinery/atmospherics/components/unary/vent_pump/output_vent_pump = device_to_link
		output_ref = WEAKREF(output_vent_pump)
		output_vent_pump.update_params(list(
			"direction" = FALSE,
			"checks" = ATMOS_INTERNAL_BOUND
		))
		return TRUE
	return FALSE

/obj/machinery/computer/general_air_control/large_tank_control/proc/unlink_input()
	input_ref = null

/obj/machinery/computer/general_air_control/large_tank_control/proc/unlink_output()
	output_ref = null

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

	data["inlets"] = inlets
	data["outlets"] = outlets
	return data

/obj/machinery/computer/general_air_control/fuel_injection
	icon_screen = "atmos"
	circuit = /obj/item/circuitboard/injector_control

	var/device_tag
	var/datum/weakref/device_ref

/obj/machinery/computer/general_air_control/fuel_injection/initial_linkage()
	device_ref = GLOB.injectors_by_tag[device_tag]

/obj/machinery/computer/general_air_control/fuel_injection/get_possible_slots(machinery_path)
	var/list/data = ..()
	if(ispath(machinery_path, /obj/machinery/atmospherics/components/unary/outlet_injector))
		data += AIR_COMPUTER_MULTITOOL_OUTPUT
	return data

/obj/machinery/computer/general_air_control/fuel_injection/link_device(datum/weakref/machine, slot)
	if(slot == AIR_COMPUTER_MULTITOOL_OUTPUT)
		if(device_ref)
			return
		device_ref = machine
		return
	return ..()

/obj/machinery/computer/general_air_control/fuel_injection/get_linked_machines()
	var/list/data = ..()
	if(device_ref)
		if(!device_ref.resolve())
			device_ref = null
		else
			data[device_ref] = TRUE
	return data

/obj/machinery/computer/general_air_control/fuel_injection/unlink(datum/weakref/machine)
	. = ..()
	if(device_ref == machine)
		device_ref = null

/obj/machinery/computer/general_air_control/fuel_injection/ui_data(mob/user)
	var/list/data = ..()
	var/list/inlets = list()

	var/obj/machinery/atmospherics/inlet = device_ref?.resolve()
	if(inlet)
		inlets += list(inlet.get_data())

	data["inlets"] = inlets
	return data
