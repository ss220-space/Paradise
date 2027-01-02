#define CIRCUIT_IMPORT_MAX_CHUNKS 150
#define CIRCUIT_IMPORT_MAX_CHUNK_LEN 1024

/*///////////////Circuit Imprinter////////////////////////

	Used to print new circuit boards (for computers and similar systems) and AI modules. Each circuit board pattern are stored in
	a /datum/desgin on the linked R&D console. You can then print them out in a fasion similar to a regular lathe. However, instead of
	using metal and glass, it uses glass and reagents (usually sulfuric acis).

*/
/obj/machinery/r_n_d/circuit_imprinter
	name = "circuit imprinter"
	desc = "Оборудование, предназначенное для создания печатных плат \
		на основе шаблонов для печати для последующей установки в различное оборудование. \
		Управление происходит с помощью подключаемой консоли."
	icon_state = "circuit_imprinter"
	base_icon_state = "circuit_imprinter"
	container_type = OPENCONTAINER

	/// Pending export payload keyed with sequence id and requester ckey.
	var/list/export_payload
	/// Monotonic counter for export requests.
	var/export_counter = 0
	/// Per-user chunked import buffers indexed by ckey.
	var/list/import_buffers_by_ckey
	///List of designs scanned and saved
	var/list/scanned_designs
	/// The current unlocked circuit component designs. Used by integrated circuits to print off circuit components remotely.
	var/list/current_unlocked_designs
	///Constant material cost per component
	var/cost_per_component = CIRCUIT_COMPONENT_COST

	categories = list(
		CIRCUIT_IMPRINTER_CATEGORY_AI,
		CIRCUIT_IMPRINTER_CATEGORY_COMPUTER,
		CIRCUIT_IMPRINTER_CATEGORY_ENGINEERING,
		CIRCUIT_IMPRINTER_CATEGORY_EXOSUIT,
		CIRCUIT_IMPRINTER_CATEGORY_HYDROPONICS,
		CIRCUIT_IMPRINTER_CATEGORY_MEDICAL,
		CIRCUIT_IMPRINTER_CATEGORY_MISC,
		CIRCUIT_IMPRINTER_CATEGORY_RESEARCH,
		CIRCUIT_IMPRINTER_CATEGORY_TELECOMS,
		CIRCUIT_IMPRINTER_CATEGORY_TELEPORTATION,
		CIRCUIT_IMPRINTER_CATEGORY_CIRCUIT,
	)

	reagents = new()

/obj/machinery/r_n_d/circuit_imprinter/get_ru_names()
	return alist(
		NOMINATIVE = "принтер плат",
		GENITIVE = "принтера плат",
		DATIVE = "принтеру плат",
		ACCUSATIVE = "принтер плат",
		INSTRUMENTAL = "принтером плат",
		PREPOSITIONAL = "принтере плат",
	)

/obj/machinery/r_n_d/circuit_imprinter/Initialize(mapload)
	. = ..()
	init_parts()
	create_reagents()
	RefreshParts()
	ADD_TRAIT(src, TRAIT_LOGISTICS_COMPATIBLE, INNATE_TRAIT)
	if(is_taipan(z))
		icon_state = "syndie_circuit_imprinter"
		base_icon_state = "syndie_circuit_imprinter"

/obj/machinery/r_n_d/circuit_imprinter/Destroy(force)
	if(linked_console)
		linked_console.linked_imprinter = null
	return ..()

/obj/machinery/r_n_d/circuit_imprinter/logistics

/obj/machinery/r_n_d/circuit_imprinter/logistics/Initialize(mapload)
	. = ..()
	install_logistics_interface(LOGISTICS_MODE_RECEIVE)

/obj/machinery/r_n_d/circuit_imprinter/proc/init_parts()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/circuit_imprinter(null)
	component_parts += new /obj/item/stock_parts/matter_bin(null)
	component_parts += new /obj/item/stock_parts/manipulator(null)
	component_parts += new /obj/item/reagent_containers/cup/beaker(null)
	component_parts += new /obj/item/reagent_containers/cup/beaker(null)

/obj/machinery/r_n_d/circuit_imprinter/upgraded/init_parts()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/circuit_imprinter(null)
	component_parts += new /obj/item/stock_parts/matter_bin/super(null)
	component_parts += new /obj/item/stock_parts/manipulator/pico(null)
	component_parts += new /obj/item/reagent_containers/cup/beaker/large(null)
	component_parts += new /obj/item/reagent_containers/cup/beaker/large(null)

/obj/machinery/r_n_d/circuit_imprinter/RefreshParts()
	reagents.maximum_volume = 0
	for(var/obj/item/reagent_containers/cup/G in component_parts)
		reagents.maximum_volume += G.volume
		G.reagents.trans_to(src, G.reagents.total_volume)

	materials.max_amount = 0
	for(var/obj/item/stock_parts/matter_bin/M in component_parts)
		materials.max_amount += M.rating * 75000

	var/T = 0
	for(var/obj/item/stock_parts/manipulator/M in component_parts)
		T += M.rating
	T = clamp(T, 1, 5)
	efficiency_coeff = 1 / (2 ** (T - 1))

/obj/machinery/r_n_d/circuit_imprinter/check_mat(datum/design/being_built, M)
	var/list/all_materials = being_built.reagents_list + being_built.materials

	var/A = materials.amount(M)
	if(!A)
		A = reagents.get_reagent_amount_by_id(M)

	return round(A / max(1, (all_materials[M] * efficiency_coeff)))

/obj/machinery/r_n_d/circuit_imprinter/proc/update_components_list()
	LAZYCLEARLIST(current_unlocked_designs)

	if(!linked_console)
		return

	var/datum/research/research_console = linked_console.files
	for(var/desing_id in research_console.known_designs)
		var/datum/design/design = research_console.known_designs[desing_id]
		if(!(design.build_type & IMPRINTER) || !ispath(design.build_path, /obj/item/circuit_component))
			continue

		LAZYADDASSOC(current_unlocked_designs, design.build_path, design.id)

/obj/machinery/r_n_d/circuit_imprinter/attack_hand(mob/user)
	if(..(user, 0))
		return
	interact(user)

/obj/machinery/r_n_d/circuit_imprinter/attack_ghost(mob/user)
	return interact(user)

/obj/machinery/r_n_d/circuit_imprinter/interact(mob/user)
	if(disabled)
		return

	ui_interact(user)

/obj/machinery/r_n_d/circuit_imprinter/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)

	if(ui)
		return

	ui = new(user, src, "ComponentPrinter", DECLENT_RU_CAP(src, NOMINATIVE))
	ui.open()

/obj/machinery/r_n_d/circuit_imprinter/attackby(obj/item/tool, mob/user, params)
	if(shocked && shock(user, 50))
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	var/is_open_container = tool.is_open_container()
	if(user.a_intent == INTENT_HARM)
		if(is_open_container)
			return ..() | ATTACK_CHAIN_NO_AFTERATTACK
		return ..()

	if(exchange_parts(user, tool))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(is_open_container)
		if(panel_open)
			balloon_alert(user, "панель открыта!")
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		return ..() // afterattack will handle this

	if(is_circuit(tool))
		circuit_iteract(user, tool)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/r_n_d/circuit_imprinter/proc/recycling_component(mob/living/user, obj/item/tool)
	//to allow quick recycling of circuits
	if(!is_circuit_component(tool))
		return

	var/amount_inserted = materials.insert_item(tool)
	if(!amount_inserted)
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] отклоняет переработку [tool.declent_ru(GENITIVE)]."))
		return

	qdel(tool)
	to_chat(user, span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] перерабатывает [tool.declent_ru(ACCUSATIVE)] в [amount_inserted / SHEET_VOLUME] ед. металла."))

#define LINK_CIRCUIT "Привязать схему"
#define SAVE_CIRCUIT "Сохранить схему"

/obj/machinery/r_n_d/circuit_imprinter/proc/circuit_iteract(mob/user, obj/item/circuit)
	if(!is_circuit(circuit))
		return FALSE

	var/image/save_icon = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_save1")
	var/image/link_icon = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_link")
	var/choices = list(
		LINK_CIRCUIT = link_icon,
		SAVE_CIRCUIT = save_icon,
	)

	var/choice = show_radial_menu(user, src, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user, circuit), require_near = TRUE)

	if(!check_menu(user, circuit))
		return FALSE

	switch(choice)
		if(LINK_CIRCUIT)
			link_circuit(user, circuit)
			return TRUE

		if(SAVE_CIRCUIT)
			save_circuit(user, circuit)
			return TRUE

	return TRUE

#undef LINK_CIRCUIT
#undef SAVE_CIRCUIT

/obj/machinery/r_n_d/circuit_imprinter/proc/check_menu(mob/living/user, obj/item/circuit)
	if(!istype(user))
		return FALSE

	if(panel_open)
		return FALSE

	if(user.incapacitated || (user.get_active_hand() != circuit))
		return FALSE

	return TRUE

/obj/machinery/r_n_d/circuit_imprinter/proc/link_circuit(mob/living/user, obj/item/tool)
	if(!is_circuit(tool))
		return FALSE

	var/obj/item/integrated_circuit/circuit
	if(is_integrated_circuit(tool))
		circuit = tool

	if(is_module_circuit(tool))
		var/obj/item/circuit_component/module/module = tool
		circuit = module.internal_circuit

	circuit.linked_circuit_imprinter = WEAKREF(src)
	circuit.update_static_data_for_all_viewers()
	balloon_alert(user, "схема подключена")

/obj/machinery/r_n_d/circuit_imprinter/proc/can_save_circuit(mob/living/user, obj/item/circuit)
	if(!circuit)
		return FALSE

	if(!is_circuit(circuit))
		return FALSE

	if(!linked_console)
		balloon_alert(user, "не привязано к консоли!")
		return FALSE

	if(HAS_TRAIT(circuit, TRAIT_CIRCUIT_UNDUPABLE))
		balloon_alert(user, "не подлежит сохранению!")
		return FALSE

	return TRUE

/// Maximum number of characters in the description of the circuit
#define MAX_CHAR_IN_DESC 200

/obj/machinery/r_n_d/circuit_imprinter/proc/save_circuit(mob/living/user, obj/item/circuit)
	if(!can_save_circuit(user, circuit))
		return

	var/list/data = list()

	if(is_module_circuit(circuit))
		var/obj/item/circuit_component/module/module = circuit

		data["dupe_data"] = list()
		module.save_data_to_list(data["dupe_data"])

		data["name"] = module.display_name
		data["materials"] = list(MAT_GLASS = module.circuit_size * cost_per_component)

	else
		var/obj/item/integrated_circuit/integrated_circuit = circuit
		data["dupe_data"] = integrated_circuit.convert_to_json()

		data["name"] = integrated_circuit.display_name

		var/datum/design/integrated_circuit/circuit_design = new /datum/design/integrated_circuit
		var/list/materials = list(MAT_GLASS = integrated_circuit.current_size * cost_per_component)
		for(var/material_type in circuit_design.materials)
			materials[material_type] += circuit_design.materials[material_type]

		data["materials"] = materials
		data["integrated_circuit"] = TRUE

	data["Icon"] = circuit.icon
	data["IconState"] = circuit.icon_state

	if(!length(data))
		return

	if(!data["name"])
		balloon_alert(user, "требуется название!")
		return

	for(var/list/component_data as anything in scanned_designs)
		if(component_data["name"] == data["name"])
			balloon_alert(user, "название занято!")
			return

	var/circuit_desc = reject_bad_name(sanitize(tgui_input_text(user, "Введите описание схемы.", "Описание", "", max_length = MAX_CHAR_IN_DESC)), allow_numbers = TRUE)

	data["desc"] = circuit_desc ? circuit_desc : "Схема, сохранённая пользователем \"[user]\"."

	LAZYADD(scanned_designs, list(data))

	balloon_alert(user, "схема сохранена")
	playsound(src, 'sound/machines/ping.ogg', 50)

	update_static_data_for_all_viewers()

#undef MAX_CHAR_IN_DESC

/obj/machinery/r_n_d/circuit_imprinter/proc/print_module(list/design, mob/user)
	flick("[base_icon_state]_ani", src)
	CALCULATE_SKILL_MOD(user, PROTOLATHE_DURATION_MOD, skill_duration_mod)
	addtimer(CALLBACK(src, PROC_REF(finish_module_print), design, user), 1.6 SECONDS * skill_duration_mod)

/obj/machinery/r_n_d/circuit_imprinter/proc/finish_module_print(list/design, mob/user)
	var/atom/movable/created_atom
	if(design["integrated_circuit"])
		var/obj/item/integrated_circuit/circuit = new(drop_location())
		var/list/errors = list()
		circuit.load_circuit_data(design["dupe_data"], errors, is_printer_template = TRUE)
		created_atom = circuit
	else
		var/obj/item/circuit_component/module/module = new(drop_location())
		module.load_data_from_list(design["dupe_data"])
		created_atom = module

	balloon_alert_to_viewers("напечатано: [design["name"]]")
	created_atom.pixel_x = created_atom.base_pixel_x + rand(-5, 5)
	created_atom.pixel_y = created_atom.base_pixel_y + rand(-5, 5)

/obj/machinery/r_n_d/circuit_imprinter/proc/print_component(typepath)
	var/design_id = LAZYACCESS(current_unlocked_designs, typepath)
	var/datum/design/design = linked_console.files.known_designs[design_id]

	if(!(design?.build_type & IMPRINTER))
		return

	if(!try_use_materials(design.materials))
		return

	flick("[base_icon_state]_ani", src)
	return new design.build_path(drop_location())

/obj/machinery/r_n_d/circuit_imprinter/proc/try_use_materials(list/design_materials)
	CALCULATE_SKILL_MOD(usr, PROTOLATHE_RESOURCE_MOD, skill_mod)
	return materials.use_amount(design_materials, efficiency_coeff * skill_mod)

/// Validates decoded circuit JSON data and adds it as a printable design to scanned_designs.
/obj/machinery/r_n_d/circuit_imprinter/proc/import_json_design(mob/user, json_text)
	if(!linked_console)
		to_chat(user, span_warning("Не привязано к консоли!"))
		return FALSE

	if(length(scanned_designs) >= 30)
		to_chat(user, span_warning("В памяти принтера достигнут лимит сохранённых схем (30)!"))
		return FALSE

	var/list/general_data
	try
		general_data = json_decode(json_text)
	catch()
		general_data = null

	if(!islist(general_data) || !islist(general_data["components"]))
		to_chat(user, span_warning("Неверный формат JSON!"))
		return FALSE

	if(general_data["admin_only"])
		to_chat(user, span_warning("Нельзя импортировать админ-схему!"))
		return FALSE

	var/list/vars_data = general_data["variables"]
	if(islist(vars_data))
		for(var/var_entry in vars_data)
			var/var_type = islist(var_entry) ? var_entry["datatype"] : null
			if(var_type && !(var_type in GLOB.wiremod_fundamental_types))
				to_chat(user, span_warning("Неизвестный тип переменной в схеме!"))
				return FALSE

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

	var/total_size = 0
	var/list/components = general_data["components"]
	for(var/identifier in components)
		var/list/component_data = components[identifier]
		if(!islist(component_data))
			to_chat(user, span_warning("ошибка в структуре компонентов!"))
			return FALSE
		var/type = text2path(component_data["type"])
		if(!ispath(type, /obj/item/circuit_component))
			to_chat(user, span_warning("неизвестный компонент в схеме!"))
			return FALSE
		if(ispath(type, /obj/item/circuit_component/module))
			to_chat(user, span_warning("Вложенные модули-схемы не поддерживаются!"))
			return FALSE
		var/obj/item/circuit_component/template = type
		if((identifier in builtin_ids) || !initial(template.removable) || (("removable" in component_data) && !component_data["removable"]))
			continue
		if(!ispath(type, /obj/item/circuit_component/variable) && !LAZYACCESS(current_unlocked_designs, type))
			var/comp_name = html_encode(component_data["display_name"] || initial(template.display_name) || initial(template.name))
			to_chat(user, span_warning("модуль «[comp_name]» не изучен в РнД!"))
			return FALSE
		total_size += initial(template.circuit_size)

	var/base_name = trim(copytext(sanitize(general_data["display_name"]), 1, 32))
	if(!base_name)
		base_name = "Импортированная схема"

	var/design_name = base_name
	var/suffix = 2
	var/name_taken = TRUE
	while(name_taken)
		name_taken = FALSE
		for(var/list/existing as anything in scanned_designs)
			if(existing["name"] == design_name)
				design_name = "[base_name] ([suffix])"
				suffix++
				name_taken = TRUE
				break

	var/datum/design/integrated_circuit/circuit_design = new /datum/design/integrated_circuit
	var/list/materials = list(MAT_GLASS = total_size * cost_per_component)
	for(var/material_type in circuit_design.materials)
		materials[material_type] += circuit_design.materials[material_type]

	var/obj/item/integrated_circuit/circuit_proto = /obj/item/integrated_circuit
	var/list/data = list(
		"dupe_data" = json_text,
		"name" = design_name,
		"desc" = "Импортированная схема пользователем \"[user]\".",
		"materials" = materials,
		"integrated_circuit" = TRUE,
		"Icon" = initial(circuit_proto.icon),
		"IconState" = initial(circuit_proto.icon_state),
	)

	LAZYADD(scanned_designs, list(data))
	balloon_alert(user, "схема импортирована")
	playsound(src, 'sound/machines/ping.ogg', 50)
	update_static_data_for_all_viewers()
	return TRUE

/obj/machinery/r_n_d/circuit_imprinter/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	switch(action)
		if("print")
			var/design_id = text2num(params["designId"])

			if(design_id < 1 || design_id > length(scanned_designs))
				return TRUE

			var/list/design = LAZYACCESS(scanned_designs, design_id)
			var/list/design_materials = design["materials"]

			try_use_materials(design_materials) ? print_module(design, usr) : atom_say("Недостаточно материала для печати!")

		if("del_design")
			var/design_id = text2num(params["designId"])

			if(design_id < 1 || design_id > length(scanned_designs))
				return TRUE

			scanned_designs.Cut(design_id, design_id + 1)
			if(!length(scanned_designs))
				scanned_designs = null

			update_static_data_for_all_viewers()

		if("export")
			var/design_id = text2num(params["designId"])
			if(design_id < 1 || design_id > length(scanned_designs))
				return TRUE
			var/list/design = LAZYACCESS(scanned_designs, design_id)
			if(istext(params["designName"]) && design["name"] != params["designName"])
				to_chat(usr, span_warning("Список схем изменился, попробуйте снова!"))
				return TRUE
			if(!design["integrated_circuit"])
				to_chat(usr, span_warning("Экспорт доступен только для схем!"))
				return TRUE
			export_counter++
			export_payload = list(
				"id" = export_counter,
				"ckey" = usr.ckey,
				"name" = design["name"],
				"json" = design["dupe_data"],
			)
			return TRUE

		if("export_clipboard_status")
			if(text2num(params["ok"]))
				balloon_alert(usr, "схема скопирована в буфер обмена")
			else
				balloon_alert(usr, "не удалось сохранить файл схемы!")
			return TRUE

		if("import_part")
			var/idx = text2num(params["index"])
			var/total = text2num(params["total"])
			var/part = params["part"]
			if(!isnum(idx) || !isnum(total) || idx != round(idx) || total != round(total))
				return TRUE
			if(total < 1 || total > CIRCUIT_IMPORT_MAX_CHUNKS || idx < 1 || idx > total || !istext(part) || length(part) > CIRCUIT_IMPORT_MAX_CHUNK_LEN)
				LAZYREMOVE(import_buffers_by_ckey, usr.ckey)
				return TRUE
			var/list/user_parts = LAZYACCESS(import_buffers_by_ckey, usr.ckey)
			if(idx == 1 || !islist(user_parts) || length(user_parts) != total)
				user_parts = new /list(total)
				LAZYSET(import_buffers_by_ckey, usr.ckey, user_parts)
			user_parts[idx] = part
			for(var/i in 1 to total)
				if(!istext(user_parts[i]))
					return TRUE
			var/txt = user_parts.Join("")
			LAZYREMOVE(import_buffers_by_ckey, usr.ckey)
			import_json_design(usr, txt)
			return TRUE

	return TRUE

/obj/machinery/r_n_d/circuit_imprinter/ui_close(mob/user)
	. = ..()
	if(user?.ckey)
		LAZYREMOVE(import_buffers_by_ckey, user.ckey)

/obj/machinery/r_n_d/circuit_imprinter/ui_data(mob/user)
	var/list/data = list()
	data["materials"] = materials.ui_data()
	if(islist(export_payload) && export_payload["ckey"] == user?.ckey)
		data["export_data"] = list(
			"id" = export_payload["id"],
			"name" = export_payload["name"],
			"json" = export_payload["json"],
		)
		export_payload = null
	return data

/obj/machinery/r_n_d/circuit_imprinter/ui_static_data(mob/user)
	var/list/data = materials.ui_static_data()

	var/list/designs = list()

	var/index = 1
	for(var/list/design as anything in scanned_designs)

		var/list/cost = list()
		var/list/materials = design["materials"]
		for(var/MAT in materials)
			cost[MAT] = max(1, round(materials[MAT] * efficiency_coeff))

		designs["[index]"] = list(
			"name" = design["name"],
			"desc" = design["desc"],
			"cost" = cost,
			"id" = "[index]",
			"icon" = design["Icon"],
			"IconState" = design["IconState"],
			"categories" = list("/Saved Circuits"),
		)
		index++

	data["designs"] = designs

	return data

/obj/machinery/r_n_d/circuit_imprinter/screwdriver_act_secondary(mob/living/user, obj/item/tool)
	if(shocked && shock(user, 50))
		add_fingerprint(user)
		return TRUE

	. = default_deconstruction_screwdriver(user, "[base_icon_state]_unscrewed", base_icon_state, tool)

	if(. && linked_console)
		linked_console.linked_imprinter = null
		linked_console = null

/obj/machinery/r_n_d/circuit_imprinter/crowbar_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(shocked && shock(user, 50))
		add_fingerprint(user)
		return .

	if(!panel_open)
		add_fingerprint(user)
		balloon_alert(user, "техпанель закрыта!")
		return .

	var/atom/drop_loc = drop_location()
	for(var/obj/component as anything in component_parts)
		if(istype(component, /obj/item/reagent_containers/cup/beaker))
			reagents.trans_to(component, reagents.total_volume)

		component.forceMove(drop_loc)

	materials.retrieve_all()
	default_deconstruction_crowbar(user, tool)

#undef CIRCUIT_IMPORT_MAX_CHUNKS
#undef CIRCUIT_IMPORT_MAX_CHUNK_LEN
