#define LOG_ERROR(list, error) if(list) { list.Add(error) }

// Determines if a port can have a predefined input value if it is of this type.
GLOBAL_LIST_INIT(circuit_dupe_whitelisted_types, list(
	PORT_TYPE_NUMBER,
	PORT_TYPE_STRING,
	PORT_TYPE_ANY,
	PORT_TYPE_OPTION,
))

/obj/item/integrated_circuit/proc/get_builtin_component_ids(list/general_data)
	var/list/builtin_ids = list()
	var/list/ext_objects = general_data["external_objects"]
	if(islist(ext_objects))
		for(var/ext_id in ext_objects)
			var/list/ext_data = ext_objects[ext_id]
			if(!islist(ext_data) || !islist(ext_data["connected_components"]))
				continue
			var/ext_type = text2path(ext_data["type"])
			if(!ispath(ext_type, /atom/movable) || ispath(ext_type, /obj/item/circuit_component))
				continue
			builtin_ids |= ext_data["connected_components"]
	return builtin_ids

/obj/item/integrated_circuit/proc/load_circuit_data(json_data, list/errors, mob/user, is_printer_template = FALSE)
	var/list/general_data
	try
		general_data = json_decode(json_data)
	catch()
		general_data = null

	if(!islist(general_data) || (!isnull(general_data["components"]) && !islist(general_data["components"])))
		LOG_ERROR(errors, "Invalid json format!")
		return

	if(user)
		if(locked)
			LOG_ERROR(errors, "Плата заблокирована!")
			return
		if(general_data["admin_only"])
			LOG_ERROR(errors, "Нельзя импортировать административную схему!")
			return
		var/obj/machinery/r_n_d/circuit_imprinter/printer = linked_circuit_imprinter?.resolve()
		if(!printer)
			LOG_ERROR(errors, "Привязанный принтер схем не найден!")
			return

	load_variables(general_data["variables"])

	if(!user && !is_printer_template)
		admin_only = general_data["admin_only"]

	if(general_data["display_name"])
		set_display_name(general_data["display_name"])

	var/list/builtin_ids = get_builtin_component_ids(general_data)
	var/list/circuit_data = general_data["components"]
	var/list/load_state = list("missing_builtin" = FALSE)
	var/list/identifiers_to_circuit = load_components(circuit_data, errors, user, builtin_ids, is_printer_template, load_state)
	var/has_missing_builtin = load_state["missing_builtin"]

	if(!user && !is_printer_template)
		load_external_objects(general_data["external_objects"], errors, identifiers_to_circuit)

	for(var/identifier in identifiers_to_circuit)
		var/obj/item/circuit_component/component = identifiers_to_circuit[identifier]
		var/list/component_data = circuit_data[identifier]
		var/list/connections = component_data["connections"]

		component.load_connections(connections, errors, identifiers_to_circuit, ignore_missing_targets = has_missing_builtin)

	if(has_missing_builtin)
		pending_shell_json = json_data
	else
		pending_shell_json = null

	SEND_SIGNAL(src, COMSIG_CIRCUIT_POST_LOAD)

/obj/item/integrated_circuit/proc/apply_pending_shell_connections()
	if(!pending_shell_json)
		return
	var/list/general_data
	try
		general_data = json_decode(pending_shell_json)
	catch()
		general_data = null
	if(!islist(general_data) || !islist(general_data["components"]))
		pending_shell_json = null
		return

	var/list/builtin_ids = get_builtin_component_ids(general_data)
	var/list/circuit_data = general_data["components"]
	var/list/identifiers_to_circuit = list()
	var/list/matched_builtin = list()
	var/list/removable_pool = list()
	var/list/unmatched_removable_ids = list()

	for(var/obj/item/circuit_component/comp as anything in attached_components)
		if(comp.removable)
			removable_pool += comp

	for(var/identifier in circuit_data)
		var/list/component_data = circuit_data[identifier]
		var/type = text2path(component_data["type"])
		if(!ispath(type, /obj/item/circuit_component))
			continue
		var/obj/item/circuit_component/type_template = type
		var/obj/item/circuit_component/component

		var/is_builtin = (identifier in builtin_ids) || !initial(type_template.removable) || (("removable" in component_data) && !component_data["removable"])
		if(is_builtin)
			for(var/obj/item/circuit_component/existing as anything in attached_components)
				if(!existing.removable && existing.type == type && !(existing in matched_builtin))
					component = existing
					matched_builtin += existing
					break
			if(!component)
				return
			component.load_data_from_list(component_data)
			component.rel_x = clamp(text2num(component.rel_x) || 0, -COMPONENT_MAX_POS, COMPONENT_MAX_POS)
			component.rel_y = clamp(text2num(component.rel_y) || 0, -COMPONENT_MAX_POS, COMPONENT_MAX_POS)
			var/list/input_ports_data = component_data["input_ports_stored_data"]
			for(var/port_name in input_ports_data)
				var/list/port_data = input_ports_data[port_name]
				var/datum/port/input/port = component.find_input_port_by_name(port_name)
				if(port)
					var/val = port_data["stored_data"]
					if(istext(val) && port.datatype != PORT_TYPE_OPTION)
						val = copytext(sanitize(val), 1, MAX_MESSAGE_LEN)
					port.set_input(val)
			LAZYADDASSOC(identifiers_to_circuit, identifier, component)
		else
			for(var/obj/item/circuit_component/existing as anything in removable_pool)
				if(existing.type == type && existing.rel_x == component_data["rel_x"] && existing.rel_y == component_data["rel_y"])
					component = existing
					removable_pool -= existing
					break
			if(component)
				LAZYADDASSOC(identifiers_to_circuit, identifier, component)
			else
				unmatched_removable_ids += identifier

	for(var/identifier in unmatched_removable_ids)
		var/list/component_data = circuit_data[identifier]
		var/type = text2path(component_data["type"])
		for(var/obj/item/circuit_component/existing as anything in removable_pool)
			if(existing.type == type)
				removable_pool -= existing
				LAZYADDASSOC(identifiers_to_circuit, identifier, existing)
				break

	var/list/errors = list()
	for(var/identifier in identifiers_to_circuit)
		var/obj/item/circuit_component/component = identifiers_to_circuit[identifier]
		var/list/component_data = circuit_data[identifier]
		component.load_connections(component_data["connections"], errors, identifiers_to_circuit)

	pending_shell_json = null
	if(shell)
		shell.balloon_alert_to_viewers("схема подключена к оболочке")

/obj/item/integrated_circuit/proc/load_components(list/components, list/errors, mob/user, list/builtin_ids, is_printer_template = FALSE, list/load_state)
	var/list/identifiers_to_circuit = list()
	var/list/matched_builtin = list()
	var/obj/machinery/r_n_d/circuit_imprinter/printer = linked_circuit_imprinter?.resolve()
	var/is_admin_load = !user && !is_printer_template

	for(var/identifier in components)
		var/list/component_data = components[identifier]
		var/type = text2path(component_data["type"])
		if(!ispath(type, /obj/item/circuit_component))
			LOG_ERROR(errors, "Invalid path for circuit component, expected [/obj/item/circuit_component], got [type]")
			continue

		if(user && ispath(type, /obj/item/circuit_component/module))
			LOG_ERROR(errors, "Вложенные модули-схемы не поддерживаются при импорте!")
			continue

		var/obj/item/circuit_component/type_template = type
		var/obj/item/circuit_component/component

		var/is_builtin = (identifier in builtin_ids) || !initial(type_template.removable) || (("removable" in component_data) && !component_data["removable"])
		if(is_builtin && !is_admin_load)
			for(var/obj/item/circuit_component/existing in attached_components)
				if(!existing.removable && existing.type == type && !(existing in matched_builtin))
					component = existing
					matched_builtin += existing
					break
			if(!component)
				if(islist(load_state))
					load_state["missing_builtin"] = TRUE
				continue

		if(!component)
			if(is_admin_load || is_printer_template)
				component = load_component(type)
			else if(ispath(type, /obj/item/circuit_component/variable))
				if(setter_and_getter_count >= max_setters_and_getters)
					LOG_ERROR(errors, "Достигнут лимит компонентов получения/записи переменных")
					continue
				component = new type(src)
				if(!add_component_manually(component, user))
					qdel(component)
					LOG_ERROR(errors, "Не удалось установить компонент [initial(type_template.name)] (превышен лимит платы)")
					continue
				RegisterSignal(component, COMSIG_CIRCUIT_COMPONENT_REMOVED, PROC_REF(clear_setter_or_getter))
				setter_and_getter_count++
			else
				if(!printer)
					LOG_ERROR(errors, "Привязанный принтер схем потерян при печати [initial(type_template.name)]")
					break
				component = printer.print_component(type)
				if(!component)
					LOG_ERROR(errors, "Не удалось напечатать [initial(type_template.name)] (не изучено или не хватает материалов)")
					continue
				if((SEND_SIGNAL(src, COMSIG_CIRCUIT_ADD_COMPONENT_MANUALLY, component, user) & COMPONENT_CANCEL_ADD_COMPONENT) || !add_component(component))
					qdel(component)
					LOG_ERROR(errors, "Недостаточно места на плате или в оболочке для [initial(type_template.name)]")
					continue

		LAZYADDASSOC(identifiers_to_circuit, identifier, component)
		component.load_data_from_list(component_data)
		if(user || is_printer_template)
			component.rel_x = clamp(text2num(component.rel_x) || 0, -COMPONENT_MAX_POS, COMPONENT_MAX_POS)
			component.rel_y = clamp(text2num(component.rel_y) || 0, -COMPONENT_MAX_POS, COMPONENT_MAX_POS)
		if(islist(component_data) && ("port_count" in component_data))
			var/max_ports = isnum(component.vars["maximum_amount"]) ? component.vars["maximum_amount"] : MAX_BITFIELD_SIZE
			component_data["port_count"] = clamp(text2num(component_data["port_count"]), 0, max_ports)
		SEND_SIGNAL(component, COMSIG_CIRCUIT_COMPONENT_LOAD_DATA, component_data)

		var/list/input_ports_data = component_data["input_ports_stored_data"]
		for(var/port_name in input_ports_data)
			var/datum/port/input/port
			var/list/port_data = input_ports_data[port_name]
			for(var/datum/port/input/port_to_check as anything in component.input_ports)
				if(port_to_check.name == port_name)
					port = port_to_check
					break

			if(!port)
				LOG_ERROR(errors, "Port '[port_name]' not found on [component.type] when trying to set it to a value of [port_data["stored_data"]]!")
				continue

			var/val = port_data["stored_data"]
			if((user || is_printer_template) && istext(val) && port.datatype != PORT_TYPE_OPTION)
				val = copytext(sanitize(val), 1, MAX_MESSAGE_LEN)
			port.set_input(val)

	return identifiers_to_circuit

/obj/item/integrated_circuit/proc/load_variables(list/variable_data)
	for(var/list/variable as anything in variable_data)
		var/variable_name = variable["name"]
		var/datatype = variable["datatype"]
		if(!istext(variable_name) || !(datatype in GLOB.wiremod_fundamental_types))
			continue
		if(variable_name in circuit_variables)
			var/datum/circuit_variable/old_variable = circuit_variables[variable_name]
			circuit_variables -= variable_name
			assoc_list_variables -= variable_name
			list_variables -= variable_name
			modifiable_circuit_variables -= variable_name
			qdel(old_variable)
		var/datum/circuit_variable/variable_datum = new(variable_name, datatype)
		circuit_variables[variable_name] = variable_datum

		if(variable["is_assoc_list"])
			assoc_list_variables[variable_name] = variable_datum
			variable_datum.set_value(list())
		else if(variable["is_list"])
			list_variables[variable_name] = variable_datum
			variable_datum.set_value(list())
		else
			modifiable_circuit_variables[variable_name] = variable_datum

/obj/item/integrated_circuit/proc/load_external_objects(list/external_objects, list/identifiers_to_circuit, list/errors)
	for(var/identifier in external_objects)
		var/list/object_data = external_objects[identifier]
		var/type = text2path(object_data["type"])

		if(!ispath(type))
			LOG_ERROR(errors, "Invalid path for external object, expected a path, got [type]")
			continue

		var/atom/movable/object = new type(drop_location())
		var/list/connected_components = list()
		for(var/component_id in object_data["connected_components"])
			var/obj/item/circuit_component/component = identifiers_to_circuit[component_id]
			if(!component)
				continue

			connected_components += component

		SEND_SIGNAL(object, COMSIG_MOVABLE_CIRCUIT_LOADED, src, connected_components)

/obj/item/circuit_component/proc/load_connections(list/connections, list/errors, list/identifiers_to_circuit, ignore_missing_targets = FALSE)
	for(var/port_name in connections)
		var/datum/port/input/port = find_input_port_by_name(port_name)

		if(!port)
			LOG_ERROR(errors, "Port '[port_name]' not found for [type].")
			continue

		var/list/connection_data = connections[port_name]

		// The || list(connected_data) is for backwards compatibility with when inputs could only be connected to up to one output.
		for(var/list/output_data in (connection_data["connected_ports"] || list(connection_data)))
			var/obj/item/circuit_component/connected_component = identifiers_to_circuit[output_data["component_id"]]
			if(!connected_component)
				if(ignore_missing_targets)
					continue
				LOG_ERROR(errors, "No connected component found for [type] for port [connection_data["port_name"]]. (Connected component identifier: [output_data["component_id"]])")
				continue

			var/datum/port/output/output_port = connected_component.find_output_port_by_name(output_data["port_name"])

			if(!output_port)
				LOG_ERROR(errors, "No output port found for [type] for port [output_data["port_name"]] on component [connected_component.type]")
				continue

			port.connect(output_port)

#undef LOG_ERROR

/// Converts a circuit into json.
/obj/item/integrated_circuit/proc/convert_to_json()
	var/list/external_objects = list() // Objects that are connected to a component. These objects will be linked to the components.
	var/list/circuit_data
	for(var/obj/item/circuit_component/component as anything in attached_components)
		SEND_SIGNAL(component, COMSIG_CIRCUIT_COMPONENT_SAVE, external_objects)

		var/identifier = component.UID()
		var/list/connections = list()
		var/list/input_ports_stored_data = list()

		component.save_connections_to_list(connections)
		component.save_ports_values_to_list(input_ports_stored_data, TRUE)

		var/list/component_data = list()
		LAZYADDASSOC(component_data, "connections", connections)
		LAZYADDASSOC(component_data, "input_ports_stored_data", input_ports_stored_data)
		LAZYADDASSOC(component_data, "type", component.type)
		component_data["removable"] = component.removable

		SEND_SIGNAL(component, COMSIG_CIRCUIT_COMPONENT_SAVE_DATA, component_data)
		component.save_data_to_list(component_data)
		LAZYADDASSOC(circuit_data, identifier, component_data)

	var/list/general_data = list()
	general_data["components"] = circuit_data
	general_data["external_objects"] = external_objects
	general_data["display_name"] = display_name
	general_data["admin_only"] = admin_only

	general_data["variables"] = get_variables_data()

	SEND_SIGNAL(src, COMSIG_CIRCUIT_PRE_SAVE_TO_JSON, general_data)

	return json_encode(general_data)

/obj/item/integrated_circuit/proc/get_variables_data()
	var/list/variables
	for(var/variable_identifier in circuit_variables)
		var/list/new_data = list()
		var/datum/circuit_variable/variable = circuit_variables[variable_identifier]
		new_data["name"] = variable.name
		new_data["datatype"] = variable.datatype

		if(variable_identifier in assoc_list_variables)
			new_data["is_assoc_list"] = TRUE
		else if(variable_identifier in list_variables)
			new_data["is_list"] = TRUE

		LAZYADD(variables, list(new_data))

	return variables

/obj/item/integrated_circuit/proc/load_component(type)
	var/obj/item/circuit_component/component = new type(src)
	add_component(component)
	return component

/// Saves data to a list. Shouldn't be used unless you are quite literally saving the data of a component to a list. Input value is the list to save the data to
/obj/item/circuit_component/proc/save_data_to_list(list/component_data)
	component_data["rel_x"] = rel_x
	component_data["rel_y"] = rel_y

/// Loads data from a list
/obj/item/circuit_component/proc/load_data_from_list(list/component_data)
	rel_x = component_data["rel_x"]
	rel_y = component_data["rel_y"]

#define JSON_FROM_FILE "Файл"
#define JSON_FROM_STRING "Прямой ввод"
ADMIN_VERB(load_circuit, R_VAREDIT, "Load Circuit", "Loads a circuit from a file or direct input.", ADMIN_CATEGORY_FUN)
	var/list/errors = list()

	var/option = tgui_alert(user, "Загрузить из файла или напрямую?", "Загрузка схемы", list(JSON_FROM_FILE, JSON_FROM_STRING))
	var/txt
	switch(option)
		if(JSON_FROM_FILE)
			txt = file2text(input(user, "Укажите файл") as null|file)
		if(JSON_FROM_STRING)
			txt = input(user, "Введите JSON-строку", "Прямой ввод") as message|null

	if(!txt)
		return

	var/obj/item/integrated_circuit/loaded/circuit = new(user.mob.drop_location())
	circuit.load_circuit_data(txt, errors)

	if(!length(errors))
		return

	to_chat(user, span_warning("<b>При компиляции данных схемы были обнаружены следующие ошибки:</b>"), confidential = TRUE)
	for(var/error in errors)
		to_chat(user, span_warning(error), confidential = TRUE)

#undef JSON_FROM_FILE
#undef JSON_FROM_STRING
