/datum/computer_file/program/request_console
	filename = "requestconsole"
	filedesc = "Консоль запросов"
	program_icon = "archive"
	tgui_id = "NtosRequestConsole"
	can_run_on_flags = PROGRAM_PDA
	program_flags = PROGRAM_REQUIRES_NTNET | PROGRAM_ON_NTNET_STORE
	extended_desc = "Запросы отдела по должности на вставленной ID-карте."
	alert_able = TRUE
	/// Departments granted by the inserted ID.
	var/list/department_list = list()
	/// Department that receives ore notifications.
	var/ore_department
	/// First station console per department, indexed by UID.
	var/list/consoles = list()
	/// Muted console UIDs.
	var/list/muted = list()
	/// UID of the open console.
	var/selected_uid

/datum/computer_file/program/request_console/on_install(datum/computer_file/source, obj/item/modular_computer/computer_installing, mob/user)
	SIGNAL_HANDLER
	. = ..()
	RegisterSignal(computer, COMSIG_MODULAR_COMPUTER_INSERTED_ID, PROC_REF(refresh_profile))
	RegisterSignal(computer, COMSIG_MODULAR_COMPUTER_REMOVED_ID, PROC_REF(refresh_profile))
	RegisterSignal(computer, COMSIG_ATOM_ATTACKBY, PROC_REF(on_stamp))
	refresh_profile()

/// Resolve the same request profile the job's original PDA would have received.
/datum/computer_file/program/request_console/proc/profile_for_card(obj/item/card/id/card)
	if(QDELETED(card) || !card.rank)
		return null
	var/datum/job/job = SSjobs.GetJob(card.rank)
	var/datum/outfit/outfit = job?.outfit
	if(!ispath(outfit, /datum/outfit))
		return null
	var/obj/item/pda/device = initial(outfit.pda)
	if(!ispath(device, /obj/item/pda))
		return null
	var/static/list/profiles = list(
		/obj/item/cartridge/request_console/cargo = /datum/data/pda/app/request_console/cargo,
		/obj/item/cartridge/request_console/shaftminer = /datum/data/pda/app/request_console/shaftminer,
		/obj/item/cartridge/request_console/botanist = /datum/data/pda/app/request_console/botanist,
		/obj/item/cartridge/request_console/chef = /datum/data/pda/app/request_console/chef,
		/obj/item/cartridge/request_console/bar = /datum/data/pda/app/request_console/bar,
		/obj/item/cartridge/request_console/janitor = /datum/data/pda/app/request_console/janitor,
		/obj/item/cartridge/request_console/chaplain = /datum/data/pda/app/request_console/chaplain,
		/obj/item/cartridge/request_console/security = /datum/data/pda/app/request_console/security,
		/obj/item/cartridge/request_console/clown_security = /datum/data/pda/app/request_console/clown_security,
		/obj/item/cartridge/request_console/lawyer = /datum/data/pda/app/request_console/lawyer,
		/obj/item/cartridge/request_console/medical = /datum/data/pda/app/request_console/medical,
		/obj/item/cartridge/request_console/viro = /datum/data/pda/app/request_console/viro,
		/obj/item/cartridge/request_console/engineering = /datum/data/pda/app/request_console/engineering,
		/obj/item/cartridge/request_console/detective = /datum/data/pda/app/request_console/detective,
		/obj/item/cartridge/request_console/warden = /datum/data/pda/app/request_console/warden,
		/obj/item/cartridge/request_console/toxins = /datum/data/pda/app/request_console/toxins,
		/obj/item/cartridge/request_console/hop = /datum/data/pda/app/request_console/hop,
		/obj/item/cartridge/request_console/hos = /datum/data/pda/app/request_console/hos,
		/obj/item/cartridge/request_console/ce = /datum/data/pda/app/request_console/ce,
		/obj/item/cartridge/request_console/cmo = /datum/data/pda/app/request_console/cmo,
		/obj/item/cartridge/request_console/rd = /datum/data/pda/app/request_console/rd,
		/obj/item/cartridge/request_console/captain = /datum/data/pda/app/request_console/captain,
		/obj/item/cartridge/request_console/ntrep = /datum/data/pda/app/request_console/ntrep,
		/obj/item/cartridge/request_console/magistrate = /datum/data/pda/app/request_console/magistrate,
		/obj/item/cartridge/request_console/blueshield = /datum/data/pda/app/request_console/blueshield,
		/obj/item/cartridge/request_console/quartermaster = /datum/data/pda/app/request_console/quartermaster,
		/obj/item/cartridge/request_console/roboticist = /datum/data/pda/app/request_console/roboticist,
		/obj/item/cartridge/request_console/atmos = /datum/data/pda/app/request_console/atmos,
		/obj/item/cartridge/request_console/chemist = /datum/data/pda/app/request_console/chemist,
		/obj/item/cartridge/request_console/geneticist = /datum/data/pda/app/request_console/geneticist,
		/obj/item/cartridge/request_console/centcom = /datum/data/pda/app/request_console/centcom,
	)
	return profiles[initial(device.default_request_console_cartridge)]

/// Replace subscriptions and discard the previous holder's navigation and mute state.
/datum/computer_file/program/request_console/proc/refresh_profile()
	SIGNAL_HANDLER
	clear_profile()
	var/profile_type = profile_for_card(computer.stored_id)
	if(!profile_type)
		return
	var/datum/data/pda/app/request_console/profile = new profile_type(TRUE)
	department_list = profile.department_list.Copy()
	ore_department = profile.ore_message_reciver_dep
	qdel(profile)
	var/list/remaining = department_list.Copy()
	for(var/obj/machinery/requests_console/console as anything in GLOB.allRequestConsoles)
		if(QDELETED(console) || !remaining.Remove(console.department))
			continue
		consoles[console.UID()] = WEAKREF(console)
		RegisterSignal(console, COMSIG_QDELETING, PROC_REF(on_console_deleted))
		RegisterSignal(console, COMSIG_REQUEST_CONSOLE_MESSAGE, PROC_REF(on_message))

/datum/computer_file/program/request_console/Destroy()
	if(computer)
		UnregisterSignal(computer, list(COMSIG_MODULAR_COMPUTER_INSERTED_ID, COMSIG_MODULAR_COMPUTER_REMOVED_ID, COMSIG_ATOM_ATTACKBY))
	clear_profile()
	return ..()

/// Stop receiving messages for the previous ID before registering another profile.
/datum/computer_file/program/request_console/proc/clear_profile()
	for(var/key, value in consoles)
		var/datum/weakref/link = value
		var/obj/machinery/requests_console/console = link.resolve()
		if(console)
			UnregisterSignal(console, list(COMSIG_QDELETING, COMSIG_REQUEST_CONSOLE_MESSAGE))
	consoles.Cut()
	muted.Cut()
	department_list.Cut()
	ore_department = null
	selected_uid = null
	alert_pending = FALSE

/// Resolve only registered consoles still covered by this profile.
/datum/computer_file/program/request_console/proc/get_console(key)
	if(!istext(key))
		return
	var/datum/weakref/link = consoles[key]
	var/obj/machinery/requests_console/console = link?.resolve()
	if(console && (console.department in department_list))
		return console

/// Drop the destroyed console and its notification settings.
/datum/computer_file/program/request_console/proc/on_console_deleted(datum/source)
	SIGNAL_HANDLER
	var/key = source.UID()
	consoles -= key
	muted -= key
	if(selected_uid == key)
		selected_uid = null
	SStgui.update_uis(computer)

/// Notify the holder even when the program is minimized.
/datum/computer_file/program/request_console/proc/on_message(obj/machinery/requests_console/source, message, ore_message)
	SIGNAL_HANDLER
	if(!computer?.enabled || !computer.get_ntnet_status() || (ore_message && source.department != ore_department))
		return
	if(!get_console(source.UID()))
		return
	if(!muted[source.UID()])
		alert_pending = TRUE
		var/mob/living/holder = isliving(computer.loc) ? computer.loc : get(computer, /mob/living/silicon)
		if(!alert_silenced && holder && holder.stat != UNCONSCIOUS)
			to_chat(holder, "[icon2html(computer, holder)] [source.name] — [message]")
	SStgui.update_uis(computer)

/// Pass physical stamps to the station console while composing a request.
/datum/computer_file/program/request_console/proc/on_stamp(obj/item/modular_computer/source, obj/item/tool, mob/user)
	SIGNAL_HANDLER
	if(!istype(tool, /obj/item/stamp) || source.active_program != src || !source.get_ntnet_status())
		return
	var/obj/machinery/requests_console/console = get_console(selected_uid)
	if(!console)
		return
	var/result = console.stamp_messauth(console.screen, tool, source, user)
	if(ATTACK_CHAIN_SUCCESS_CHECK(result))
		return COMPONENT_CANCEL_ATTACK_CHAIN | COMPONENT_NO_AFTERATTACK

/datum/computer_file/program/request_console/ui_data(mob/user)
	var/obj/machinery/requests_console/selected = get_console(selected_uid)
	if(selected)
		var/list/data = selected.ui_data(user)
		data["selected_console"] = selected.name
		return data
	var/list/choices = list()
	for(var/key in consoles)
		var/obj/machinery/requests_console/console = get_console(key)
		if(console)
			choices += list(list("id" = key, "name" = console.name, "priority" = console.newmessagepriority, "muted" = !!muted[key]))
	return list("consoles_data" = choices, "has_profile" = !!length(department_list))

/datum/computer_file/program/request_console/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	if(!islist(params) || ui.src_object != computer || computer.active_program != src || !isliving(ui.user) || !can_run(ui.user) || !computer.get_ntnet_status())
		return FALSE
	var/obj/machinery/requests_console/console = get_console(selected_uid)
	if(action == "back")
		selected_uid = null
		return TRUE
	if(!console)
		var/key = params["id"]
		if(!get_console(key))
			return FALSE
		switch(action)
			if("select")
				selected_uid = key
				alert_pending = FALSE
			if("mute")
				muted[key] = !muted[key]
			else
				return FALSE
		return TRUE

	var/obj/item/card/id/card = computer.stored_id
	if(QDELETED(card) || card.loc != computer)
		card = null
	var/screen = console.screen
	switch(action)
		if("setScreen")
			var/page = params["setScreen"]
			if(page != RCS_MAINMENU && (screen != RCS_MAINMENU || !(page in list(RCS_RQSUPPLY, RCS_RQASSIST, RCS_SENDINFO, RCS_VIEWMSGS, RCS_ANNOUNCE, RCS_SHIPPING, RCS_SHIP_LOG))))
				return FALSE
			if(!isnum(page) || (page == RCS_ANNOUNCE && !console.announcementConsole))
				return FALSE
		if("writeInput")
			// The shared UI displays assistance first and supplies second.
			var/list/targets
			switch(screen)
				if(RCS_RQSUPPLY)
					targets = GLOB.req_console_assistance
				if(RCS_RQASSIST)
					targets = GLOB.req_console_supplies
				if(RCS_SENDINFO)
					targets = GLOB.req_console_information
				else
					return FALSE
			var/target = params["write"]
			if(!istext(target) || target == console.department || !(target in targets) || !(params["priority"] in list(1, 2)))
				return FALSE
		if("department")
			if(screen != RCS_MESSAUTH || !console.recipient || params["department"] != console.recipient || console.recipient == console.department)
				return FALSE
			if(!(console.recipient in GLOB.req_console_assistance) && !(console.recipient in GLOB.req_console_supplies) && !(console.recipient in GLOB.req_console_information))
				return FALSE
		if("writeAnnouncement", "sendAnnouncement")
			if(screen != RCS_ANNOUNCE || !console.announcementConsole)
				return FALSE
			if(action == "sendAnnouncement")
				if(!card || !(ACCESS_RC_ANNOUNCE in card.GetAccess()) || !console.message)
					return FALSE
				console.login_console(screen, card, computer, ui.user)
		if("shipSelect")
			if(screen != RCS_SHIPPING || !istext(params["shipSelect"]) || !(params["shipSelect"] in GLOB.TAGGERLOCATIONS))
				return FALSE
		if("printLabel")
			if(screen != RCS_SHIPPING || !card || !(console.ship_tag_name in GLOB.TAGGERLOCATIONS))
				return FALSE
			console.login_console(screen, card, computer, ui.user)
		if("toggleSilent")
			if(screen != RCS_MAINMENU)
				return FALSE
		else
			return FALSE

	console.ui_act(action, params, ui, state)
	if(!QDELETED(src) && !QDELETED(computer) && computer.active_program == src && get_console(selected_uid) == console)
		card = computer.stored_id
		if(!QDELETED(card) && card.loc == computer && computer.get_ntnet_status())
			console.login_console(console.screen, card, computer, ui.user)
	return TRUE
