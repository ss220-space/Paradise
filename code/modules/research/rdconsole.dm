/*
Research and Development (R&D) Console

This is the main work horse of the R&D system. It contains the menus/controls for the Destructive Analyzer, Protolathe, and Circuit
imprinter. It also contains the /datum/research holder with all the known/possible technology paths and device designs.

Basic use: When it first is created, it will attempt to link up to related devices within 3 squares. It'll only link up if they
aren't already linked to another console. Any consoles it cannot link up with (either because all of a certain type are already
linked or there aren't any in range), you'll just not have access to that menu. In the settings menu, there are menu options that
allow a player to attempt to re-sync with nearby consoles. You can also force it to disconnect from a specific console.

The imprinting and construction menus do NOT require toxins access to access but all the other menus do. However, if you leave it
on a menu, nothing is to stop the person from using the options on that menu (although they won't be able to change to a different
one). You can also lock the console on the settings menu if you're feeling paranoid and you don't want anyone messing with it who
doesn't have toxins access.

When a R&D console is destroyed or even partially disassembled, you lose all research data on it. However, there are two ways around
this dire fate:
- The easiest way is to go to the settings menu and select "Sync Database with Network." That causes it to upload (but not download)
it's data to every other device in the game. Each console has a "disconnect from network" option that'll will cause data base sync
operations to skip that console. This is useful if you want to make a "public" R&D console or, for example, give the engineers
a circuit imprinter with certain designs on it and don't want it accidentally updating. The downside of this method is that you have
to have physical access to the other console to send data back. Note: An R&D console is on Centcom so if a random griffan happens to
cause a ton of data to be lost, an admin can go send it back.
- The second method is with Technology Disks and Design Disks. Each of these disks can hold a single technology or design datum in
it's entirety. You can then take the disk to any R&D console and upload it's data to it. This method is a lot more secure (since it
won't update every console in existence) but it's more of a hassle to do. Also, the disks can be stolen.

*/

#define TECH_UPDATE_DELAY 50
#define DESIGN_UPDATE_DELAY 50
#define PROTOLATHE_CONSTRUCT_DELAY 32
#define SYNC_RESEARCH_DELAY 30
#define DECONSTRUCT_DELAY 24
#define SYNC_DEVICE_DELAY 20
#define RESET_RESEARCH_DELAY 20
#define IMPRINTER_DELAY 16

// SUBMENU_MAIN also used by other menus
// MENU_LEVELS is not accessible normally
#define MENU_MAIN 0
#define MENU_LEVELS 1
#define MENU_DISK 2
#define MENU_DESTROY 3
#define MENU_LATHE 4
#define MENU_IMPRINTER 5
#define MENU_SETTINGS 6
#define SUBMENU_MAIN 0
#define SUBMENU_DISK_COPY 1
#define SUBMENU_LATHE_CATEGORY 1
#define SUBMENU_LATHE_MAT_STORAGE 2
#define SUBMENU_LATHE_CHEM_STORAGE 3
#define SUBMENU_SETTINGS_DEVICES 1

#define BUILD_POWER 2000
#define DECONSTRUCT_POWER 250

/obj/machinery/computer/rdconsole
	name = "R&D console"
	icon_screen = "rdcomp"
	icon_keyboard = "rd_key"
	light_color = LIGHT_COLOR_LAVENDER
	circuit = /obj/item/circuitboard/rdconsole
	/// Stores all the collected research data.
	var/datum/research/files
	/// Stores the technology disk.
	var/obj/item/disk/tech_disk/t_disk = null
	/// Stores the design disk.
	var/obj/item/disk/design_disk/d_disk = null

	/// Linked Destructive Analyzer
	var/obj/machinery/r_n_d/destructive_analyzer/linked_destroy = null
	/// Linked Protolathe
	var/obj/machinery/r_n_d/protolathe/linked_lathe = null
	/// Linked Circuit Imprinter
	var/obj/machinery/r_n_d/circuit_imprinter/linked_imprinter = null

	/// Which screen is currently showing.
	var/screen = 1

	var/menu = MENU_MAIN
	var/submenu = SUBMENU_MAIN
	var/wait_message = 0
	var/wait_message_timer = 0

	/// Flag for Syndicate base
	var/syndicate = 0
	/// Flag for simplified console
	var/disk_only = FALSE

	/// ID of the computer (for server restrictions).
	var/id = 0
	/// If sync if FALSE, it doesn't show up on Server Control Console
	var/sync = TRUE
	/// Range to search for rnd devices in proximity to console
	var/range = 3

	req_access = list(ACCESS_TOX)	//Data and setting manipulation requires scientist access.

	var/selected_category
	/// for the search function
	var/list/datum/design/matching_designs = list()

	/// TGUI theme
	var/ui_theme = "Nanotrasen"
	/// List of connected servers
	var/list/connected_servers = list()

/// A simple helper proc to find the name of a tech with a given ID.
/proc/CallTechName(ID)
	for(var/T in subtypesof(/datum/tech))
		var/datum/tech/tt = T
		if(initial(tt.id) == ID)
			return initial(tt.name)

/proc/CallMaterialName(return_name)
	switch(return_name)
		if("metal")
			return_name = "Сталь"
		if("glass")
			return_name = "Стекло"
		if("silver")
			return_name = "Серебро"
		if("gold")
			return_name = "Золото"
		if("diamond")
			return_name = "Алмаз"
		if("uranium")
			return_name = "Уран"
		if("titanium")
			return_name = "Титан"
		if("plastic")
			return_name = "Пластик"
		if("bananium")
			return_name = "Бананиум"
		if("tranquillite")
			return_name = "Транквилит"
		if("plasma")
			return_name = "Твёрдая плазма"
		if("bluespace")
			return_name = "Блюспейс-пыль"
		if("rglass")
			return_name = "Армированное стекло"
		if("plasteel")
			return_name = "Пласталь"
		if("plastitanium")
			return_name = "Пластитан"
		if("plasmaglass")
			return_name = "Плазменное стекло"
		if("titaniumglass")
			return_name = "Титановое стекло"
		if("plastitaniumglass")
			return_name = "Пластитановое стекло"
		else
			var/datum/reagent/our_reagent = GLOB.chemical_reagents_list[return_name]
			if(our_reagent)
				return_name = our_reagent.name
	return capitalize(return_name)

/obj/machinery/computer/rdconsole/get_ru_names()
	return alist(
		NOMINATIVE = "консоль НИО",
		GENITIVE = "консоли НИО",
		DATIVE = "консоли НИО",
		ACCUSATIVE = "консоль НИО",
		INSTRUMENTAL = "консолью НИО",
		PREPOSITIONAL = "консоли НИО",
	)

/// Makes sure it is properly sync'ed up with the devices attached to it (if any).
/obj/machinery/computer/rdconsole/proc/SyncRDevices()
	for(var/obj/machinery/r_n_d/D in range(range, src))
		if(!isnull(D.linked_console) || D.panel_open)
			continue

		if(istype(D, /obj/machinery/r_n_d/destructive_analyzer))
			if(linked_destroy == null)
				linked_destroy = D
				D.linked_console = src
				SEND_SIGNAL(src, COMSIG_CIRCUIT_RND_DESTROYER_CHANGED)

		else if(istype(D, /obj/machinery/r_n_d/protolathe))
			if(linked_lathe == null)
				linked_lathe = D
				D.linked_console = src

		else if(istype(D, /obj/machinery/r_n_d/circuit_imprinter))
			if(linked_imprinter == null)
				linked_imprinter = D
				D.linked_console = src
				linked_imprinter.update_components_list()

/// Have it automatically push research to the centcom server so wild griffins can't fuck up R&D's work --NEO
/obj/machinery/computer/rdconsole/proc/griefProtection()
	for(var/obj/machinery/r_n_d/server/centcom/C in SSmachines.get_by_type(/obj/machinery/r_n_d/server/centcom))
		files.push_data(C.files)

/obj/machinery/computer/rdconsole/proc/Maximize()
	for(var/datum/tech/T in files.possible_tech)
		files.known_tech[T.id] = T
	for(var/v in files.known_tech)
		var/datum/tech/KT = files.known_tech[v]
		if(KT.level < KT.max_level)
			KT.level=KT.max_level
	files.RefreshResearch()

/obj/machinery/computer/rdconsole/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/usb_port, list(
		/obj/item/circuit_component/rd_search,
		/obj/item/circuit_component/rd_lathe,
		/obj/item/circuit_component/rd_destructor,
	))
	files = new /datum/research(src) //Setup the research data holder.
	matching_designs = list()
	if(is_taipan(z))
		syndicate = 1
		ui_theme = "syndicate"
		icon_screen = "syndie_rdcomp"
		icon_keyboard = "syndie_key"
		req_access = list(ACCESS_SYNDICATE_SCIENTIST)
		id = 0027
		update_icon()

	SyncRDevices()

/obj/machinery/computer/rdconsole/Destroy()
	QDEL_NULL(files)
	QDEL_NULL(t_disk)
	QDEL_NULL(d_disk)
	LAZYCLEARLIST(matching_designs)
	if(linked_destroy)
		linked_destroy.linked_console = null
		linked_destroy = null
	if(linked_lathe)
		linked_lathe.linked_console = null
		linked_lathe = null
	if(linked_imprinter)
		linked_imprinter.linked_console = null
		linked_imprinter = null

	if(wait_message_timer)
		deltimer(wait_message_timer)
		wait_message_timer = 0
	return ..()

/*	Instead of calling this every tick, it is only being called when needed
/obj/machinery/computer/rdconsole/process()
	griefProtection()
*/

/obj/machinery/computer/rdconsole/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	//Loading a disk into it.
	if(istype(I, /obj/item/disk))
		add_fingerprint(user)
		if(t_disk || d_disk)
			balloon_alert(user, "слот для дискеты занят!")
			return ATTACK_CHAIN_PROCEED
		var/tech_disk = istype(I, /obj/item/disk/tech_disk)
		if(!tech_disk && !istype(I, /obj/item/disk/design_disk))
			balloon_alert(user, "неподходящий формат!")
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		if(tech_disk)
			t_disk = I
			if(istype(src, /obj/machinery/computer/rdconsole/cargo))
				flick_overlay_view("cargocomp_screen_disk", TECH_UPDATE_DELAY)
		else
			d_disk = I
		SStgui.update_uis(src)
		balloon_alert(user, "дискета вставлена")
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/machinery/computer/rdconsole/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	playsound(loc, 'sound/effects/sparks4.ogg', 75, TRUE)
	req_access = list()
	if(user)
		balloon_alert_to_viewers("искрит и жужжит!", "протоколы безопасности взломаны")
	return TRUE

/obj/machinery/computer/rdconsole/proc/valid_nav(next_menu, next_submenu)
	switch(next_menu)
		if(MENU_MAIN, MENU_LEVELS, MENU_DESTROY)
			return next_submenu in list(SUBMENU_MAIN)
		if(MENU_DISK)
			return next_submenu in list(SUBMENU_MAIN, SUBMENU_DISK_COPY)
		if(MENU_LATHE, MENU_IMPRINTER)
			return next_submenu in list(SUBMENU_MAIN, SUBMENU_LATHE_CATEGORY, SUBMENU_LATHE_MAT_STORAGE, SUBMENU_LATHE_CHEM_STORAGE)
		if(MENU_SETTINGS)
			return next_submenu in list(SUBMENU_MAIN, SUBMENU_SETTINGS_DEVICES)
	return FALSE

/obj/machinery/computer/rdconsole/proc/prompt_eject_sheets(obj/machinery/r_n_d/machine, material_id, amount)
	if(!machine)
		return
	if(!(material_id in machine.materials.materials))
		return

	var/desired_num_sheets = 0
	if(amount == "custom")
		desired_num_sheets = tgui_input_number(usr, "Сколько единиц материала вы хотите достать из машины?", "Извлечение материала", 1)
		if(isnull(desired_num_sheets))
			desired_num_sheets = 0
	else
		desired_num_sheets = text2num(amount)

	desired_num_sheets = max(0, round(desired_num_sheets)) // If you input too high of a number, the mineral datum will take care of it either way
	if(desired_num_sheets)
		machine.materials.retrieve_sheets(desired_num_sheets, material_id)

/obj/machinery/computer/rdconsole/proc/update_from_disk()
	clear_wait_message()
	if(d_disk?.blueprint)
		files.AddDesign2Known(d_disk.blueprint)
	else if(t_disk?.stored)
		var/datum/tech/tech_copy = t_disk.stored.copyTech()
		files.AddTech2Known(tech_copy)
		files.RefreshResearch()
	SStgui.update_uis(src)
	griefProtection() //Update centcom too

/obj/machinery/computer/rdconsole/proc/sync_research()
	if(!sync)
		return
	clear_wait_message()
	connected_servers = SSmachines.get_by_type(/obj/machinery/r_n_d/server)
	for(var/obj/machinery/r_n_d/server/serv as anything in connected_servers)
		var/server_processed = FALSE
		if(serv.disabled)
			continue
		if(syndicate != serv.syndicate) // То самое злосчастное место куда я не добавила проверку сразу!
			log_debug("[name] ([COORD(src)]) and [serv.name]([COORD(serv)]) don't have the same\"Syndicate\" flag. Skipped synchronizing data.")	//На всякий
			continue	//По идее должно блочить скачивание и загрузку на синди/не синди серверы в зависимости от того синди или не синди эта консоль @_@
		if((id in serv.id_with_upload) || istype(serv, /obj/machinery/r_n_d/server/centcom))
			files.push_data(serv.files)
			server_processed = TRUE
		if(((id in serv.id_with_download) && !istype(serv, /obj/machinery/r_n_d/server/centcom)) || serv.hacked)
			serv.files.push_data(files)
			server_processed = TRUE
		if(!istype(serv, /obj/machinery/r_n_d/server/centcom) && server_processed)
			serv.produce_heat(100)

	if(linked_imprinter)
		linked_imprinter.update_components_list()

	SStgui.update_uis(src)

/obj/machinery/computer/rdconsole/proc/reset_research()
	qdel(files)
	files = new /datum/research(src)
	clear_wait_message()
	if(linked_imprinter)
		linked_imprinter.update_components_list()
	SStgui.update_uis(src)

/// Sets every tech in the console's own research to level 1 and forgets its designs, then refreshes, which brings back the designs level 1 allows.
/obj/machinery/computer/rdconsole/proc/wipe_research()
	for(var/tech_id, tech in files.known_tech)
		var/datum/tech/known = tech
		known.level = 1
	files.known_designs.Cut()
	files.RefreshResearch()

/obj/machinery/computer/rdconsole/proc/find_devices()
	SyncRDevices()
	clear_wait_message()
	SStgui.update_uis(src)

/obj/machinery/computer/rdconsole/proc/start_destroyer(mob/user)
	if(!linked_destroy)
		return

	if(linked_destroy.busy)
		to_chat(user, span_danger("[DECLENT_RU_CAP(linked_destroy, NOMINATIVE)] в работе!"))
		return

	if(!linked_destroy.loaded_item)
		to_chat(user, span_danger("[DECLENT_RU_CAP(linked_destroy, NOMINATIVE)] пуст!"))
		return

	var/list/temp_tech = linked_destroy.ConvertReqString2List(linked_destroy.loaded_item.origin_tech)
	var/pointless = FALSE

	for(var/T in temp_tech)
		if(files.IsTechHigher(T, temp_tech[T]))
			pointless = TRUE
			break

	if(!pointless)
		var/choice = tgui_alert(usr, "Этот объект обладает нулевым технологическим потенциалом. Вы точно хотите его разобрать?", , list("Разобрать", "Отмена"))
		if(choice == "Отмена" || !linked_destroy)
			return

	linked_destroy.busy = TRUE
	CALCULATE_SKILL_MOD(user, RESEARCH_DURATION_MOD, skill_duration_mod)
	var/deconstruct_delay = DECONSTRUCT_DELAY * skill_duration_mod
	flick("[linked_destroy.base_icon_state]_process", linked_destroy)
	add_wait_message("Разборка объекта и обновление базы данных...", deconstruct_delay)
	playsound(loc, 'sound/machines/rnd_machines/destructor_scanning.ogg', HALFWAY_SOUND_VOLUME, TRUE, -1, use_reverb = TRUE)
	addtimer(CALLBACK(src, PROC_REF(finish_destroyer), temp_tech, user), deconstruct_delay)

// Sends salvaged materials to a linked protolathe, if any.
/obj/machinery/computer/rdconsole/proc/send_mats()
	if(!linked_lathe || !linked_destroy || !linked_destroy.loaded_item)
		return

	for(var/material in linked_destroy.loaded_item.materials)
		var/space = linked_lathe.materials.max_amount - linked_lathe.materials.total_amount
		/// As item rating increases, amount salvageable increases
		var/salvageable = linked_destroy.loaded_item.materials[material] * (linked_destroy.decon_mod / 10)
		/// But you shouldn't salvage more than the raw materials amount
		var/available = linked_destroy.loaded_item.materials[material]
		var/can_insert = min(space, salvageable, available)
		linked_lathe.materials.insert_amount(can_insert, material)

/obj/machinery/computer/rdconsole/proc/finish_destroyer(list/temp_tech, mob/user)
	clear_wait_message()
	if(!linked_destroy || !temp_tech)
		return FALSE

	var/success = TRUE
	if(user)
		CALCULATE_SKILL_MOD(user, RESEARCH_SUCCESS_MOD, skill_chance_mod)
		success = prob(100 * skill_chance_mod)

	var/actually_increased = FALSE

	if(!linked_destroy.hacked)
		if(!linked_destroy.loaded_item)
			if(user)
				to_chat(user, span_danger("[DECLENT_RU_CAP(linked_destroy, NOMINATIVE)] пуст!"))
		else if(success)
			var/tech_log
			for(var/T in temp_tech)
				var/new_level = files.UpdateTech(T, temp_tech[T])
				if(new_level)
					tech_log += "[T] [new_level], "
					actually_increased = TRUE
			if(actually_increased)
				files.RefreshResearch()
			if(tech_log && user)
				investigate_log("[user] increased tech deconstructing [linked_destroy.loaded_item]: [tech_log]. ", INVESTIGATE_RESEARCH)

			linked_destroy.loaded_item = null
			for(var/obj/contained_object in linked_destroy.contents)
				for(var/mob/contained_mob in contained_object.contents)
					contained_mob.death()
				if(istype(contained_object, /obj/item/stack/sheet))
					var/obj/item/stack/sheet/S = contained_object
					if(S.amount > 1)
						S.amount--
						linked_destroy.loaded_item = S
					else
						qdel(S)
				else if(!(contained_object in linked_destroy.component_parts))
					qdel(contained_object)

			linked_destroy.busy = FALSE
			linked_destroy.update_icon(UPDATE_ICON_STATE)
			use_power(DECONSTRUCT_POWER)
			if(user)
				menu = MENU_MAIN
				submenu = SUBMENU_MAIN
				SStgui.update_uis(src)
		else
			linked_destroy.busy = FALSE
			linked_destroy.update_icon(UPDATE_ICON_STATE)
			if(user)
				to_chat(user, span_warning("Не удалось завершить разбор объекта!"))
				SStgui.update_uis(src)

	return actually_increased

/obj/machinery/computer/rdconsole/proc/start_machine(obj/machinery/r_n_d/machine, design_id, amount, mob/user)
	if(!machine)
		to_chat(user, span_danger("Выбранное оборудование не подключено!"))
		return FALSE

	var/is_lathe = istype(machine, /obj/machinery/r_n_d/protolathe)
	var/is_imprinter = istype(machine, /obj/machinery/r_n_d/circuit_imprinter)

	if(!is_lathe && !is_imprinter)
		to_chat(user, span_danger("Неподходящий тип подключённого оборудования!"))
		return FALSE

	if(machine.busy)
		to_chat(user, span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] занят!"))
		return FALSE

	var/datum/design/being_built = files.known_designs[design_id]
	if(!being_built)
		to_chat(user, span_danger("Выбран неизвестный шаблон печати!"))
		return FALSE

	var/skill_rand_prob = 1
	if(usr)
		CALCULATE_SKILL_MOD(user, PROTOLATHE_RAND_BUILD_PROB, calculated_prob)
		skill_rand_prob = calculated_prob
	skill_rand_prob *= 100
	if(user && prob(skill_rand_prob))
		being_built = pick(matching_designs)

	for(var/obj/machinery/r_n_d/server/rnd_server as anything in connected_servers)
		if(!rnd_server || QDELETED(rnd_server))
			continue

		var/console_has_access = (id in rnd_server.id_with_download) || (id in rnd_server.id_with_upload)
		if(being_built && console_has_access && (rnd_server.is_design_blacklisted(being_built.id)))
			add_wait_message("Шаблон печати находится в чёрном списке!", SYNC_RESEARCH_DELAY)
			playsound(src, 'sound/machines/buzz-sigh.ogg', 50, TRUE, -1)
			to_chat(user, span_danger("Шаблон \"[being_built.build_object_name]\" находится в чёрном списке печати!"))
			return FALSE
	connected_servers -= null

	if(!(being_built.build_type & (is_lathe ? PROTOLATHE : IMPRINTER)))
		message_admins("[machine] exploit attempted by [key_name_log(user)]!")
		return FALSE

	if(length(being_built.make_reagents))
		return FALSE

	var/max_amount = is_lathe ? 10 : 1
	amount = max(1, min(max_amount, amount))

	var/protolathe_skill_level
	GET_SKILL_LEVEL(user, /datum/skill/research/protolathe, calculated_level)
	protolathe_skill_level = calculated_level ||= SKILL_LEVEL_BASIC
	if(protolathe_skill_level < SKILL_LEVEL_BASIC)
		amount += rand(0, 3)

	var/power = BUILD_POWER
	for(var/M in being_built.materials)
		power += round(being_built.materials[M] * amount / 5)
	power = max(BUILD_POWER, power)

	var/skill_duration_mod = 1
	if(user)
		CALCULATE_SKILL_MOD(user, PROTOLATHE_DURATION_MOD, calculated_duration)
		skill_duration_mod = calculated_duration
	var/coeff = machine.efficiency_coeff

	var/time_to_construct = 0
	if(is_imprinter)
		time_to_construct = IMPRINTER_DELAY * amount * skill_duration_mod
	else
		time_to_construct = PROTOLATHE_CONSTRUCT_DELAY * coeff * skill_duration_mod * being_built.lathe_time_factor * (amount ** 0.8)

	if(is_lathe)
		if(user)
			add_wait_message("Печать объекта. Ожидайте...", time_to_construct)
		flick("[machine.base_icon_state]_work", machine)
	else
		if(user)
			add_wait_message("Печать платы. Ожидайте...", time_to_construct)
		flick("[machine.base_icon_state]_work", machine)
		playsound(machine.loc, 'sound/machines/rnd_machines/circuitprinter_print.ogg', HALFWAY_SOUND_VOLUME, TRUE, -1)

	machine.busy = TRUE
	use_power(power)

	var/skill_resource_mod = 1
	if(user)
		CALCULATE_SKILL_MOD(user, PROTOLATHE_RESOURCE_MOD, calculated_resource)
		skill_resource_mod = calculated_resource
	coeff *= skill_resource_mod
	var/list/efficient_mats = list()
	for(var/MAT in being_built.materials)
		efficient_mats[MAT] = being_built.materials[MAT] * coeff

	var/enough_materials = TRUE
	if(!machine.materials.has_materials(efficient_mats, amount))
		balloon_alert_to_viewers("недостаточно материала для печати!")
		enough_materials = FALSE
	else
		for(var/R in being_built.reagents_list)
			if(!machine.reagents.has_reagent(R, being_built.reagents_list[R] * coeff))
				balloon_alert_to_viewers("недостаточно реагентов для печати!")
				enough_materials = FALSE

	if(!enough_materials)
		machine.busy = FALSE
		return FALSE

	machine.materials.use_amount(efficient_mats, amount)
	for(var/R in being_built.reagents_list)
		machine.reagents.remove_reagent(R, being_built.reagents_list[R] * coeff)

	addtimer(CALLBACK(src, PROC_REF(finish_machine), user, amount, enough_materials, machine, being_built, coeff), time_to_construct)

	for(var/obj/machinery/r_n_d/server/S in SSmachines.get_by_type(/obj/machinery/r_n_d/server))
		if(S.disabled)
			continue
		if(syndicate != S.syndicate)
			continue
		if(istype(S, /obj/machinery/r_n_d/server/core) || istype(S, /obj/machinery/r_n_d/server/centcom))
			if(user)
				S.add_usage_log(user, being_built, machine)
	return TRUE

/obj/machinery/computer/rdconsole/proc/finish_machine(mob/user, amount, enough_materials, obj/machinery/r_n_d/machine, datum/design/being_built, coeff)
	if(!machine || !enough_materials || !being_built)
		if(machine)
			machine.busy = FALSE
		return

	if(user)
		investigate_log("[key_name_log(user)] built [amount] of [being_built.build_path] via [machine].", INVESTIGATE_RESEARCH)

	var/locked = being_built.locked && !is_taipan(z)

	for(var/print_index in 1 to amount)
		var/obj/new_item = new being_built.build_path(!user ? src : machine.loc)
		if(QDELETED(new_item))
			continue

		new_item.scatter_atom()
		if(istype(new_item, /obj/item/storage/backpack/holding) && user)
			new_item.investigate_log("built by [key_name_log(user)]", INVESTIGATE_ENGINE)

		if(isitem(new_item) && !istype(new_item, /obj/item/stack/sheet))
			var/obj/item/new_item_item = new_item
			new_item_item.update_materials_coeff(coeff)

		if(locked && isitem(new_item))
			var/obj/item/real_item = new_item
			var/obj/item/storage/lockbox/research/lockbox = new /obj/item/storage/lockbox/research(!user ? src : machine.loc)
			real_item.forceMove(lockbox)
			lockbox.name += " ([real_item.name])"
			var/real_item_ru_name = DECLENT_RU_CAP(real_item, NOMINATIVE)
			lockbox.ru_names = alist(
				NOMINATIVE = "защищённый кейс ([real_item_ru_name])",
				GENITIVE = "защищённого кейса ([real_item_ru_name])",
				DATIVE = "защищённому кейсу ([real_item_ru_name])",
				ACCUSATIVE = "защищённый кейс ([real_item_ru_name])",
				INSTRUMENTAL = "защищённым кейсом ([real_item_ru_name])",
				PREPOSITIONAL = "защищённом кейсе ([real_item_ru_name])"
			)
			lockbox.origin_tech = real_item.origin_tech
			var/list/design_access = being_built.access_requirement
			lockbox.req_access = design_access?.Copy()
			lockbox.w_class = real_item.w_class > lockbox.w_class ? real_item.w_class : lockbox.w_class
			var/list/lockbox_access
			for(var/access_id in lockbox.req_access)
				lockbox_access += "[get_access_desc(access_id)] "
			lockbox.desc = "Металлический контейнер с электронным замком. Требуемый уровень доступа — \[[lockbox_access]\]."

			if(!user)
				SEND_SIGNAL(src, COMSIG_CIRCUIT_RND_PRINT_COMPLETE, lockbox)
		else
			if(user)
				new_item.forceMove(machine.loc)
			else
				SEND_SIGNAL(src, COMSIG_CIRCUIT_RND_PRINT_COMPLETE, new_item)

	machine.busy = FALSE
	if(istype(machine, /obj/machinery/r_n_d/protolathe))
		playsound(machine.loc, 'sound/machines/rnd_machines/lathe_print.ogg', HALFWAY_SOUND_VOLUME, TRUE, -1, use_reverb = TRUE)

	clear_wait_message()
	SStgui.update_uis(src)

/obj/machinery/computer/rdconsole/ui_act(action, list/params, datum/tgui/ui)
	if(..())
		return

	if(!allowed(usr) && !isobserver(usr))
		return

	add_fingerprint(usr)

	switch(action)
		if("open_logistics")
			if(menu == MENU_LATHE)
				linked_lathe?.try_open_logistics(usr)
			else if(menu == MENU_IMPRINTER)
				linked_imprinter?.try_open_logistics(usr)

		if("nav") //Switches menu screens. Converts a sent text string into a number. Saves a LOT of code.
			var/next_menu = text2num(params["menu"])
			var/next_submenu = text2num(params["submenu"])
			if(valid_nav(next_menu, next_submenu))
				menu = next_menu
				submenu = next_submenu

		if("setCategory")
			var/next_category = params["category"]
			var/compare

			if(submenu != SUBMENU_MAIN)
				return FALSE

			if(menu == MENU_LATHE)
				compare = PROTOLATHE
				if(!linked_lathe || !(next_category in linked_lathe.categories))
					return FALSE
			else if(menu == MENU_IMPRINTER)
				compare = IMPRINTER
				if(!linked_imprinter || !(next_category in linked_imprinter.categories))
					return FALSE
			else
				return FALSE

			matching_designs.Cut()

			for(var/v in files.known_designs)
				var/datum/design/D = files.known_designs[v]
				if(!(D.build_type & compare))
					continue
				if(next_category in D.category)
					matching_designs.Add(D)
			submenu = SUBMENU_LATHE_CATEGORY

			selected_category = "Выбранная категория — \"[next_category]\""

		if("updt_tech") //Update the research holder with information from the technology disk.
			add_wait_message("Обновление базы данных...", TECH_UPDATE_DELAY)
			if(istype(src, /obj/machinery/computer/rdconsole/cargo))
				flick_overlay_view("cargocomp_screen_loading", TECH_UPDATE_DELAY)
			addtimer(CALLBACK(src, PROC_REF(update_from_disk)), TECH_UPDATE_DELAY)

		if("clear_tech") //Erase data on the technology disk.
			if(t_disk)
				t_disk.wipe_tech()

		if("eject_tech") //Eject the technology disk.
			if(t_disk)
				t_disk.forceMove(loc)
				if(Adjacent(usr) && !issilicon(usr))
					usr.put_in_hands(t_disk, ignore_anim = FALSE)
				t_disk = null
			menu = MENU_MAIN
			submenu = SUBMENU_MAIN

		if("copy_tech") //Copy some technology data from the research holder to the disk.
			// Now with COPYING data actually
			var/datum/tech/known = files.known_tech[params["id"]]
			if(t_disk && known)
				var/datum/tech/new_known = known.copyTech()
				t_disk.name = "[t_disk.default_name] ([new_known])"
				t_disk.ru_names = alist(
					NOMINATIVE = "дискета технологий ([new_known])",
					GENITIVE = "дискеты технологий ([new_known])",
					DATIVE = "дискете технологий ([new_known])",
					ACCUSATIVE = "дискету технологий ([new_known])",
					INSTRUMENTAL = "дискетой технологий ([new_known])",
					PREPOSITIONAL = "дискете технологий ([new_known])"
				)
				t_disk.desc = new_known.desc + " <b>Уровень: \"[new_known.level]\"</b>."
				t_disk.stored = new_known
			menu = MENU_DISK
			submenu = SUBMENU_MAIN

		if("updt_design") //Updates the research holder with design data from the design disk.
			add_wait_message("Обновление базы данных...", DESIGN_UPDATE_DELAY)
			if(istype(src, /obj/machinery/computer/rdconsole/cargo))
				flick_overlay_view("cargocomp_screen_loading", DESIGN_UPDATE_DELAY)
			addtimer(CALLBACK(src, PROC_REF(update_from_disk)), DESIGN_UPDATE_DELAY)

		if("clear_design") //Erases data on the design disk.
			if(d_disk)
				d_disk.wipe_blueprint()

		if("eject_design") //Eject the design disk.
			if(d_disk)
				d_disk.forceMove(loc)
				if(Adjacent(usr) && !issilicon(usr))
					usr.put_in_hands(d_disk, ignore_anim = FALSE)
				d_disk = null
			menu = MENU_MAIN
			submenu = SUBMENU_MAIN

		if("copy_design") //Copy design data from the research holder to the design disk.
			// This href ALSO makes me very nervous
			add_wait_message("Загрузка данных...", DESIGN_UPDATE_DELAY)
			if(istype(src, /obj/machinery/computer/rdconsole/cargo))
				flick_overlay_view("cargocomp_screen_loading", DESIGN_UPDATE_DELAY)
			var/datum/design/design = files.known_designs[params["id"]]
			if(design && d_disk && can_copy_design(design))
				d_disk.blueprint = design
			menu = MENU_DISK
			submenu = SUBMENU_MAIN

		if("eject_item") //Eject the item inside the destructive analyzer.
			if(linked_destroy)
				if(linked_destroy.busy)
					to_chat(usr, span_danger("[DECLENT_RU_CAP(linked_destroy, NOMINATIVE)] занят!"), confidential = FALSE)

				else if(linked_destroy.loaded_item)
					linked_destroy.loaded_item.forceMove(linked_destroy.loc)
					linked_destroy.loaded_item = null
					linked_destroy.update_icon(UPDATE_ICON_STATE)
					menu = MENU_DESTROY

		if("maxresearch")
			if(!check_rights(R_ADMIN))
				return
			if(tgui_alert(usr, "Вы точно хотите повысить технологические уровни до максимума?", "Повышение тех. уровней", list("Да", "Нет"))=="Нет")
				return
			log_admin("[key_name(usr)] has maximized the research levels.")
			message_admins("[key_name_admin(usr)] has maximized the research levels.")
			Maximize()
			griefProtection() //Update centcomm too

		if("deconstruct") //Deconstruct the item in the destructive analyzer and update the research holder.
			start_destroyer(usr)

		if("sync") //Sync the research holder with all the R&D consoles in the game that aren't sync protected.
			if(!sync)
				to_chat(usr, span_danger("Консоль не подключена к сети НИО!"), confidential = FALSE)
			else
				add_wait_message("Синхронизация базы данных...", SYNC_RESEARCH_DELAY)
				if(istype(src, /obj/machinery/computer/rdconsole/cargo))
					flick_overlay_view("cargocomp_screen_loading", DESIGN_UPDATE_DELAY)
				griefProtection() //Putting this here because I dont trust the sync process
				addtimer(CALLBACK(src, PROC_REF(sync_research)), SYNC_RESEARCH_DELAY)

		if("togglesync") //Prevents the console from being synced by other consoles. Can still send data.
			sync = !sync

		if("build") //Causes the Protolathe to build something.
			start_machine(linked_lathe, params["id"], text2num(params["amount"]), ui.user)
		if("imprint") //Causes the Circuit Imprinter to build something.
			start_machine(linked_imprinter, params["id"], text2num(params["amount"]), ui.user)

		if("disposeI")  //Causes the circuit imprinter to dispose of a single reagent (all of it)
			if(linked_imprinter)
				var/reagent_type = text2path(params["id"])
				linked_imprinter.reagents.del_reagent(reagent_type)

		if("disposeallI") //Causes the circuit imprinter to dispose of all it's reagents.
			if(linked_imprinter)
				linked_imprinter.reagents.clear_reagents()

		if("disposeP")  //Causes the protolathe to dispose of a single reagent (all of it)
			if(linked_lathe)
				var/reagent_type = text2path(params["id"])
				linked_lathe.reagents.del_reagent(reagent_type)

		if("disposeallP") //Causes the protolathe to dispose of all it's reagents.
			if(linked_lathe)
				linked_lathe.reagents.clear_reagents()

		if("lathe_ejectsheet") //Causes the protolathe to eject a sheet of material
			prompt_eject_sheets(linked_lathe, params["id"], params["amount"])

		if("imprinter_ejectsheet") //Causes the protolathe to eject a sheet of material
			prompt_eject_sheets(linked_imprinter, params["id"], params["amount"])

		if("find_device") //The R&D console looks for devices nearby to link up with.
			add_wait_message("Syncing with nearby devices...", SYNC_DEVICE_DELAY)
			addtimer(CALLBACK(src, PROC_REF(find_devices)), SYNC_DEVICE_DELAY)

		if("disconnect")//The R&D console disconnects with a specific device.
			switch(params["item"])
				if("destroy")
					if(linked_destroy)
						linked_destroy.linked_console = null
						linked_destroy = null
						SEND_SIGNAL(src, COMSIG_CIRCUIT_RND_DESTROYER_CHANGED)
				if("lathe")
					if(linked_lathe)
						linked_lathe.linked_console = null
						linked_lathe = null
				if("imprinter")
					if(linked_imprinter)
						linked_imprinter.linked_console = null
						linked_imprinter = null

		if("reset") //Reset the R&D console's database.
			griefProtection()
			var/choice = tgui_alert(usr, "Вы точно хотите очистить локальную базу данных консоли? Восстановить утерянные данные без внешного источника будет невозможно.", "Очистка локальной БД", list("Очистить", "Отмена"))
			if(choice == "Очистить")
				add_wait_message("Очистка локальной базы данных...", RESET_RESEARCH_DELAY)
				addtimer(CALLBACK(src, PROC_REF(reset_research)), RESET_RESEARCH_DELAY)

		if("search") //Search for designs with name matching pattern
			var/query = params["to_search"]
			var/compare

			if(menu == MENU_LATHE)
				compare = PROTOLATHE
			else if(menu == MENU_IMPRINTER)
				compare = IMPRINTER
			else
				return FALSE

			matching_designs.Cut()

			for(var/v in files.known_designs)
				var/datum/design/D = files.known_designs[v]
				if(!(D.build_type & compare))
					continue
				var/obj/item/created_object = D.build_path
				if(findtext(D.build_object_name, query) || findtext(created_object.name, query))
					matching_designs.Add(D)
			submenu = SUBMENU_LATHE_CATEGORY

			selected_category = "Результаты поиска по запросу \"[query]\""

	return TRUE // update uis

/obj/machinery/computer/rdconsole/attack_hand(mob/user)
	if(..())
		return 1
	if(!allowed(user) && !isobserver(user))
		balloon_alert(user, "отказано в доступе!")
		playsound(src, SFX_BUTTON_DENIED, 20)
		return TRUE
	ui_interact(user)

/obj/machinery/computer/rdconsole/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RndConsole", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/computer/rdconsole/proc/ui_machine_data(obj/machinery/r_n_d/machine, list/data)
	if(!machine)
		return

	data["total_materials"] = machine.materials.total_amount
	data["max_materials"] = machine.materials.max_amount
	data["total_chemicals"] = machine.reagents.total_volume
	data["max_chemicals"] = machine.reagents.maximum_volume
	data["categories"] = machine.categories

	var/list/designs_list = list()
	var/list/materials_list = list()
	var/list/loaded_chemicals = list()
	data["matching_designs"] = designs_list
	data["loaded_materials"] = materials_list
	data["loaded_chemicals"] = loaded_chemicals

	var/is_lathe = istype(machine, /obj/machinery/r_n_d/protolathe)
	var/is_imprinter = istype(machine, /obj/machinery/r_n_d/circuit_imprinter)

	if(!is_lathe && !is_imprinter)
		return

	var/coeff = machine.efficiency_coeff

	if(submenu == SUBMENU_LATHE_CATEGORY)
		for(var/datum/design/D in matching_designs)
			var/list/design_list = list()
			designs_list[++designs_list.len] = design_list
			var/list/design_materials_list = list()
			var/obj/item/created_object = D.build_path
			design_list["materials"] = design_materials_list
			design_list["id"] = D.id
			design_list["name"] = D.build_object_name
			design_list["desc"] = D.build_object_desc
			design_list["icon"] = created_object.icon
			design_list["icon_state"] = created_object.icon_state
			var/can_build = is_imprinter ? 1 : 50

			for(var/M in D.materials)
				var/list/material_list = list()
				design_materials_list[++design_materials_list.len] = material_list
				material_list["name"] = CallMaterialName(M)
				material_list["amount"] = D.materials[M] * coeff
				var/t = machine.check_mat(D, M)
				material_list["is_red"] = t < 1
				can_build = min(can_build, t)

			for(var/R in D.reagents_list)
				var/list/material_list = list()
				design_materials_list[++design_materials_list.len] = material_list
				material_list["name"] = CallMaterialName(R)
				material_list["amount"] = D.reagents_list[R] * coeff
				var/t = machine.check_mat(D, R)
				material_list["is_red"] = t < 1
				can_build = min(can_build, t)

			design_list["can_build"] = can_build

	else if(submenu == SUBMENU_LATHE_MAT_STORAGE)
		materials_list[++materials_list.len] = list("name" = "Сталь", "id" = MAT_METAL, "amount" = machine.materials.amount(MAT_METAL))
		materials_list[++materials_list.len] = list("name" = "Стекло", "id" = MAT_GLASS, "amount" = machine.materials.amount(MAT_GLASS))
		materials_list[++materials_list.len] = list("name" = "Золото", "id" = MAT_GOLD, "amount" = machine.materials.amount(MAT_GOLD))
		materials_list[++materials_list.len] = list("name" = "Серебро", "id" = MAT_SILVER, "amount" = machine.materials.amount(MAT_SILVER))
		materials_list[++materials_list.len] = list("name" = "Твёрдая плазма", "id" = MAT_PLASMA, "amount" = machine.materials.amount(MAT_PLASMA))
		materials_list[++materials_list.len] = list("name" = "Уран", "id" = MAT_URANIUM, "amount" = machine.materials.amount(MAT_URANIUM))
		materials_list[++materials_list.len] = list("name" = "Алмаз", "id" = MAT_DIAMOND, "amount" = machine.materials.amount(MAT_DIAMOND))
		materials_list[++materials_list.len] = list("name" = "Бананиум", "id" = MAT_BANANIUM, "amount" = machine.materials.amount(MAT_BANANIUM))
		materials_list[++materials_list.len] = list("name" = "Транквилит", "id" = MAT_TRANQUILLITE, "amount" = machine.materials.amount(MAT_TRANQUILLITE))
		materials_list[++materials_list.len] = list("name" = "Титан", "id" = MAT_TITANIUM, "amount" = machine.materials.amount(MAT_TITANIUM))
		materials_list[++materials_list.len] = list("name" = "Пластик", "id" = MAT_PLASTIC, "amount" = machine.materials.amount(MAT_PLASTIC))
		materials_list[++materials_list.len] = list("name" = "Блюспейс-пыль", "id" = MAT_BLUESPACE, "amount" = machine.materials.amount(MAT_BLUESPACE))
	else if(submenu == SUBMENU_LATHE_CHEM_STORAGE)
		for(var/datum/reagent/R in machine.reagents.reagent_list)
			var/list/loaded_chemical = list()
			loaded_chemicals[++loaded_chemicals.len] = loaded_chemical
			loaded_chemical["name"] = R.name
			loaded_chemical["volume"] = R.volume
			loaded_chemical["id"] = R.type

/obj/machinery/computer/rdconsole/proc/can_copy_design(datum/design/D)
	if(D)
		if(D.build_type & PROTOLATHE)
			return TRUE

		if(D.build_type & AUTOLATHE)
			for(var/M in D.materials)
				if(M != MAT_METAL && M != MAT_GLASS)
					return FALSE
			return TRUE

	return FALSE
/obj/machinery/computer/rdconsole/proc/is_usb_printable_design(datum/design/design_data)
	if(!design_data || !design_data.id)
		return FALSE
	return !!(design_data.build_type & (PROTOLATHE | IMPRINTER))

/obj/machinery/computer/rdconsole/proc/usb_find_design(search_query)
	if(!files || !search_query)
		return null

	search_query = lowertext(trim("[search_query]"))
	var/datum/design/design_data
	for(var/cached_design_id in files.known_designs)
		design_data = files.known_designs[cached_design_id]
		if(!is_usb_printable_design(design_data))
			continue
		var/valid_name = (design_data.name && design_data.name != "Name") ? lowertext(design_data.name) : null
		if(lowertext(design_data.id) == search_query || lowertext(design_data.build_object_name) == search_query || valid_name == search_query)
			return design_data

	return null

/obj/machinery/computer/rdconsole/proc/usb_get_all_designs()
	if(!files)
		return list()

	var/list/all_designs = list()
	var/datum/design/design_info
	for(var/cached_design_id in files.known_designs)
		design_info = files.known_designs[cached_design_id]
		if(!is_usb_printable_design(design_info))
			continue
		var/valid_name = (design_info.name && design_info.name != "Name") ? design_info.name : null
		var/design_title = design_info.build_object_name || valid_name || design_info.id
		all_designs += design_title

	return all_designs

/obj/machinery/computer/rdconsole/proc/usb_get_missing_resources(obj/machinery/r_n_d/machine, datum/design/target_design)
	var/list/missing = list()
	if(QDELETED(machine) || !istype(target_design))
		return ""

	var/coeff = machine.efficiency_coeff
	for(var/mat_id in target_design.materials)
		var/needed = target_design.materials[mat_id] * coeff
		var/available = machine.materials ? machine.materials.amount(mat_id) : 0
		if(available < needed)
			var/deficit = CEILING(needed - available, 1)
			missing += "[CallMaterialName(mat_id)]: [deficit]"

	for(var/reagent_id in target_design.reagents_list)
		var/needed_reagent = target_design.reagents_list[reagent_id] * coeff
		var/available_reagent = machine.reagents ? machine.reagents.get_reagent_amount(reagent_id) : 0
		if(available_reagent < needed_reagent)
			var/datum/reagent/reagent_proto = GLOB.chemical_reagents_list[reagent_id]
			var/reagent_name = reagent_proto ? reagent_proto.name : "[reagent_id]"
			var/reagent_deficit = CEILING(needed_reagent - available_reagent, 0.1)
			missing += "[reagent_name]: [reagent_deficit]"

	return jointext(missing, ", ")

/obj/machinery/computer/rdconsole/proc/usb_recycle_item(obj/item/item_to_recycle)
	if(!files || !linked_destroy || linked_destroy.busy || linked_destroy.hacked)
		return FALSE

	if(!isnull(item_to_recycle))
		if(!isitem(item_to_recycle) || QDELETED(item_to_recycle))
			return FALSE

		var/is_inside_destroyer = (item_to_recycle.loc == linked_destroy)
		var/is_inside_console = (item_to_recycle.loc == src)
		var/is_nearby_floor = (isturf(item_to_recycle.loc) && !item_to_recycle.anchored && (item_to_recycle.Adjacent(linked_destroy) || item_to_recycle.Adjacent(src)))
		if(!is_inside_destroyer && !is_inside_console && !is_nearby_floor)
			return FALSE

		var/list/check_tech = linked_destroy.ConvertReqString2List(item_to_recycle.origin_tech)
		if(!length(check_tech))
			return FALSE

		if(!is_inside_destroyer)
			if(linked_destroy.loaded_item && linked_destroy.loaded_item != item_to_recycle)
				linked_destroy.loaded_item.forceMove(linked_destroy.loc)
				linked_destroy.loaded_item = null
			item_to_recycle.forceMove(linked_destroy)
			linked_destroy.loaded_item = item_to_recycle

	if(!linked_destroy.loaded_item)
		return FALSE

	var/list/temp_tech = linked_destroy.ConvertReqString2List(linked_destroy.loaded_item.origin_tech)
	if(!length(temp_tech))
		linked_destroy.loaded_item.forceMove(linked_destroy.loc)
		linked_destroy.loaded_item = null
		return FALSE

	linked_destroy.busy = TRUE
	flick("[linked_destroy.base_icon_state]_insert", linked_destroy)
	var/tech_upgraded = finish_destroyer(temp_tech, user = null)
	linked_destroy.busy = FALSE
	return tech_upgraded

/obj/machinery/computer/rdconsole/ui_data(mob/user)
	var/list/data = list()

	data["menu"] = menu
	data["submenu"] = submenu
	data["wait_message"] = wait_message
	data["src_ref"] = UID()
	data["ui_theme"] = ui_theme

	data["disk_only"] = disk_only
	data["linked_destroy"] = linked_destroy ? 1 : 0
	data["linked_lathe"] = linked_lathe ? 1 : 0
	data["linked_imprinter"] = linked_imprinter ? 1 : 0
	data["logistics_enabled"] = FALSE
	if(menu == MENU_LATHE && linked_lathe)
		data["logistics_enabled"] = linked_lathe.logistics_board_installed()
	else if(menu == MENU_IMPRINTER && linked_imprinter)
		data["logistics_enabled"] = linked_imprinter.logistics_board_installed()
	data["sync"] = sync
	data["admin"] = check_rights(R_ADMIN, FALSE, user)
	data["disk_type"] = d_disk ? "design" : (t_disk ? "tech" : null)
	data["disk_data"] = null
	data["loaded_item"] = null
	data["category"] = selected_category

	if(menu == MENU_MAIN || menu == MENU_LEVELS)
		var/list/tech_levels = list()
		data["tech_levels"] = tech_levels
		for(var/v in files.known_tech)
			var/datum/tech/T = files.known_tech[v]
			if(T.level <= 0)
				continue
			var/list/this_tech_list = list()
			this_tech_list["name"] = T.name
			this_tech_list["level"] = T.level
			this_tech_list["desc"] = T.desc
			tech_levels[++tech_levels.len] = this_tech_list

	else if(menu == MENU_DISK)

		if(t_disk != null && t_disk.stored != null && submenu == SUBMENU_MAIN)
			var/list/disk_data = list()
			data["disk_data"] = disk_data
			disk_data["name"] = t_disk.stored.name
			disk_data["level"] = t_disk.stored.level
			disk_data["desc"] = t_disk.stored.desc

		else if(t_disk != null && submenu == SUBMENU_DISK_COPY)
			var/list/to_copy = list()
			data["to_copy"] = to_copy
			for(var/v in files.known_tech)
				var/datum/tech/T = files.known_tech[v]
				if(T.level <= 0)
					continue
				var/list/item = list()
				to_copy[++to_copy.len] = item
				item["name"] = T.name
				item["id"] = T.id

		else if(d_disk != null && d_disk.blueprint != null && submenu == SUBMENU_MAIN)
			var/list/disk_data = list()
			var/display_name = d_disk.blueprint.build_object_name || d_disk.blueprint.name || "Неизвестный шаблон"
			data["disk_data"] = disk_data
			disk_data["name"] = display_name
			var/b_type = d_disk.blueprint.build_type
			var/list/lathe_types = list()
			disk_data["lathe_types"] = lathe_types
			if(b_type)
				if(b_type & IMPRINTER) lathe_types += "Принтер плат"
				if(b_type & PROTOLATHE) lathe_types += "Протолат"
				if(b_type & AUTOLATHE) lathe_types += "Автолат"
				if(b_type & MECHFAB) lathe_types += "Фабрикатор экзоскелетов"
				if(b_type & PODFAB) lathe_types += "Фабрикатор челноков"
				if(b_type & BIOGENERATOR) lathe_types += "Биогенератор"
				if(b_type & SMELTER) lathe_types += "Плавильная печь"
			var/list/materials = list()
			disk_data["materials"] = materials
			for(var/M in d_disk.blueprint.materials)
				var/list/material = list()
				materials[++materials.len] = material
				material["name"] = CallMaterialName(M)
				material["amount"] = d_disk.blueprint.materials[M]

		else if(d_disk != null && submenu == SUBMENU_DISK_COPY)
			var/list/to_copy = list()
			data["to_copy"] = to_copy
			for(var/v in files.known_designs)
				var/datum/design/D = files.known_designs[v]
				if(!can_copy_design(D))
					continue
				var/list/item = list()
				to_copy[++to_copy.len] = item
				item["name"] = D.build_object_name
				item["id"] = D.id
	else if(menu == MENU_DESTROY && linked_destroy?.loaded_item)
		var/list/loaded_item_list = list()
		data["loaded_item"] = loaded_item_list
		loaded_item_list["name"] = capitalize(linked_destroy.loaded_item.declent_ru(NOMINATIVE))
		loaded_item_list["icon"] = initial(linked_destroy.loaded_item.icon)
		loaded_item_list["icon_state"] = initial(linked_destroy.loaded_item.icon_state)
		var/list/temp_tech = linked_destroy.ConvertReqString2List(linked_destroy.loaded_item.origin_tech)
		var/list/tech_list = list()
		loaded_item_list["origin_tech"] = tech_list
		for(var/T in temp_tech)
			var/list/tech_item = list()
			tech_list[++tech_list.len] = tech_item
			tech_item["name"] = CallTechName(T)
			tech_item["object_level"] = temp_tech[T]
			for(var/v in files.known_tech)
				var/datum/tech/F = files.known_tech[v]
				if(F.name == CallTechName(T))
					tech_item["current_level"] = F.level
					break

	else if(menu == MENU_LATHE && linked_lathe)
		ui_machine_data(linked_lathe, data)
	else if(menu == MENU_IMPRINTER && linked_imprinter)
		ui_machine_data(linked_imprinter, data)

	return data

/// Helper proc that guarantees the wait message will not freeze the UI
/obj/machinery/computer/rdconsole/proc/add_wait_message(message, delay)
	wait_message = message
	wait_message_timer = addtimer(CALLBACK(src, PROC_REF(clear_wait_message)), delay, TIMER_UNIQUE | TIMER_STOPPABLE)

/**
 * This is here to guarantee that we never lock the console, so long as the timer
 * process is running
 * So long as the spawns never runtime, though, the timer should be stopped
 * before it gets the chance to fire
 * Since the timer process can have significant delays, you should call this
 * in the operations that take time, once they complete
 */
/obj/machinery/computer/rdconsole/proc/clear_wait_message()
	wait_message = ""
	if(wait_message_timer)
		// This could be expensive, and will still be called
		// if the timer calls this function
		deltimer(wait_message_timer)
		wait_message_timer = null
	SStgui.update_uis(src)

/obj/machinery/computer/rdconsole/core
	name = "core R&D console"
	desc = "Компьютер, обеспечивающий доступ к базе данных технологий и \
			управлению подключённым исследовательским оборудованием. \
			Является основным узлом НИО."
	id = 1

/obj/machinery/computer/rdconsole/core/get_ru_names()
	return alist(
		NOMINATIVE = "главная консоль НИО",
		GENITIVE = "главной консоли НИО",
		DATIVE = "главной консоли НИО",
		ACCUSATIVE = "главную консоль НИО",
		INSTRUMENTAL = "главной консолью НИО",
		PREPOSITIONAL = "главной консоли НИО",
	)

/obj/machinery/computer/rdconsole/core/old_frame
	icon = 'icons/obj/machines/computer3.dmi'
	icon_screen = "rnd_oldframe"
	icon_state = "frame-rnd"
	icon_keyboard = "kb9"

/obj/machinery/computer/rdconsole/robotics
	name = "robotics R&D console"
	desc = "Компьютер, обеспечивающий доступ к базе данных технологий и \
			управлению подключённым исследовательским оборудованием. \
			Специализированная версия, используемая в отделах робототехники."
	id = 2
	req_access = list(ACCESS_ROBOTICS)
	circuit = /obj/item/circuitboard/rdconsole/robotics

/obj/machinery/computer/rdconsole/robotics/get_ru_names()
	return alist(
		NOMINATIVE = "робототехническая консоль НИО",
		GENITIVE = "робототехнической консоли НИО",
		DATIVE = "робототехнической консоли НИО",
		ACCUSATIVE = "робототехническую консоль НИО",
		INSTRUMENTAL = "робототехнической консолью НИО",
		PREPOSITIONAL = "робототехнической консоли НИО",
	)

/obj/machinery/computer/rdconsole/experiment
	name = "E.X.P.E.R.I-MENTOR R&D console"
	desc = "Компьютер, обеспечивающий доступ к базе данных технологий и \
			управлению подключённым исследовательским оборудованием. \
			Специализированная версия, используемая для работы с \"Э.К.С.П.Е.Р.И-МЕНТОР\"."
	id = 3
	range = 5
	circuit = /obj/item/circuitboard/rdconsole/experiment

/obj/machinery/computer/rdconsole/experiment/get_ru_names()
	return alist(
		NOMINATIVE = "консоль НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
		GENITIVE = "консоли НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
		DATIVE = "консоли НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
		ACCUSATIVE = "консоль НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
		INSTRUMENTAL = "консолью НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
		PREPOSITIONAL = "консоли НИО (Э.К.С.П.Е.Р.И-МЕНТОР)",
	)

/obj/machinery/computer/rdconsole/mechanics
	name = "mechanics R&D console"
	desc = "Компьютер, обеспечивающий доступ к базе данных технологий и \
			управлению подключённым исследовательским оборудованием. \
			Специализированная версия, используемая в мастерской для челноков."
	id = 4
	req_access = list(ACCESS_MECHANIC)
	circuit = /obj/item/circuitboard/rdconsole/mechanics

/obj/machinery/computer/rdconsole/mechanics/get_ru_names()
	return alist(
		NOMINATIVE = "консоль НИО (Мастерская челноков)",
		GENITIVE = "консоли НИО (Мастерская челноков)",
		DATIVE = "консоли НИО (Мастерская челноков)",
		ACCUSATIVE = "консоль НИО (Мастерская челноков)",
		INSTRUMENTAL = "консолью НИО (Мастерская челноков)",
		PREPOSITIONAL = "консоли НИО (Мастерская челноков)",
	)

/obj/machinery/computer/rdconsole/mechanics/old_frame
	icon = 'icons/obj/machines/computer3.dmi'
	icon_state = "frame-eng"
	icon_keyboard = "kb12"

/obj/machinery/computer/rdconsole/public
	name = "public R&D console"
	desc = "Компьютер, обеспечивающий доступ к базе данных технологий и \
			управлению подключённым исследовательским оборудованием. \
			Специализированная версия без ограничений по уровню доступа пользователя."
	id = 5
	req_access = list()
	circuit = /obj/item/circuitboard/rdconsole/public

/obj/machinery/computer/rdconsole/public/get_ru_names()
	return alist(
		NOMINATIVE = "публичная консоль НИО",
		GENITIVE = "публичной консоли НИО",
		DATIVE = "публичной консоли НИО",
		ACCUSATIVE = "публичную консоль НИО",
		INSTRUMENTAL = "публичной консолью НИО",
		PREPOSITIONAL = "публичной консоли НИО",
	)

/obj/machinery/computer/rdconsole/cargo
	name = "cargo R&D console"
	desc = "Компьютер, обеспечивающий доступ к базе данных технологий. Специализированная версия, используемая в отделе Снабжения."
	id = 6
	req_access = list(ACCESS_CARGO)
	circuit = /obj/item/circuitboard/rdconsole/cargo
	frame = /obj/structure/computerframe/cargo
	disk_only = TRUE
	ui_theme = "cargo"
	icon_state = "cargocomp"
	icon_screen = "cargocomp_screen_passive"
	icon_keyboard = null

/obj/machinery/computer/rdconsole/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "консоль НИО отдела Снабжения",
		GENITIVE = "консоли НИО отдела Снабжения",
		DATIVE = "консоли НИО отдела Снабжения",
		ACCUSATIVE = "консоль НИО отдела Снабжения",
		INSTRUMENTAL = "консолью НИО отдела Снабжения",
		PREPOSITIONAL = "консоли НИО отдела Снабжения"
	)

#undef TECH_UPDATE_DELAY
#undef DESIGN_UPDATE_DELAY
#undef PROTOLATHE_CONSTRUCT_DELAY
#undef SYNC_RESEARCH_DELAY
#undef DECONSTRUCT_DELAY
#undef SYNC_DEVICE_DELAY
#undef RESET_RESEARCH_DELAY
#undef IMPRINTER_DELAY
#undef MENU_MAIN
#undef MENU_LEVELS
#undef MENU_DISK
#undef MENU_DESTROY
#undef MENU_LATHE
#undef MENU_IMPRINTER
#undef MENU_SETTINGS
#undef SUBMENU_MAIN
#undef SUBMENU_DISK_COPY
#undef SUBMENU_LATHE_CATEGORY
#undef SUBMENU_LATHE_MAT_STORAGE
#undef SUBMENU_LATHE_CHEM_STORAGE
#undef SUBMENU_SETTINGS_DEVICES
#undef BUILD_POWER
#undef DECONSTRUCT_POWER
