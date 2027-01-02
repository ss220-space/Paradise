GLOBAL_LIST_EMPTY(ai_list)
GLOBAL_LIST_INIT(ai_verbs_default, list(
	VERB_META(/mob/living/silicon/ai, announcement),
	VERB_META(/mob/living/silicon/ai, ai_announcement_text),
	VERB_META(/mob/living/silicon/ai, ai_call_shuttle),
	VERB_META(/mob/living/silicon/ai, ai_camera_track),
	VERB_META(/mob/living/silicon/ai, ai_camera_list),
	VERB_META(/mob/living/silicon/ai, ai_goto_location),
	VERB_META(/mob/living/silicon/ai, ai_remove_location),
	VERB_META(/mob/living/silicon/ai, ai_hologram_change),
	VERB_META(/mob/living/silicon/ai, ai_network_change),
	VERB_META(/mob/living/silicon/ai, ai_roster),
	VERB_META(/mob/living/silicon/ai, ai_statuschange),
	VERB_META(/mob/living/silicon/ai, ai_store_location),
	VERB_META(/mob/living/silicon/ai, control_integrated_radio),
	VERB_META(/mob/living/silicon/ai, core),
	VERB_META(/mob/living/silicon/ai, pick_icon),
	VERB_META(/mob/living/silicon/ai, sensor_mode),
	VERB_META(/mob/living/silicon/ai, show_laws_verb),
	VERB_META(/mob/living/silicon/ai, toggle_acceleration),
	VERB_META(/mob/living/silicon/ai, toggle_camera_light),
	VERB_META(/mob/living/silicon/ai, botcall),
	VERB_META(/mob/living/silicon/ai, change_arrival_message),
	VERB_META(/mob/living/silicon/ai, arrivals_announcement),
	VERB_META(/mob/living/silicon/ai, ai_change_voice),
))

//Not sure why this is necessary...
/proc/AutoUpdateAI(obj/subject)
	var/is_in_use = 0
	if(subject!=null)
		for(var/A in GLOB.ai_list)
			var/mob/living/silicon/ai/M = A
			if(M.client && M.machine == subject)
				is_in_use = 1
				subject.attack_ai(M)
	return is_in_use

/mob/living/silicon/ai
	name = "AI"
	icon = 'icons/mob/ai.dmi'
	icon_state = "ai-core"
	move_resist = MOVE_FORCE_NORMAL
	status_flags = CANSTUN|CANPARALYSE|CANPUSH
	mob_size = MOB_SIZE_LARGE
	sight = SEE_TURFS | SEE_MOBS | SEE_OBJS
	nightvision = 8
	can_buckle_to = FALSE
	hud_type = /datum/hud/ai
	/// UI for AI core display picker
	VAR_FINAL/datum/ai_core_display_picker/core_display_picker
	/// AI core icon_state selected by the AI through [verb/pick_icon]
	var/display_icon_override = "ai"
	var/mutable_appearance/portrait_appearance
	var/list/network = list("SS13","Telecomms","Research Outpost","Mining Outpost")
	var/obj/machinery/camera/current = null
	/// Associative list of weakrefs to cameras in range of the AI eye, used for the red indicator light
	var/list/datum/weakref/watched_cameras = list()
	/// TRUE while `watched_cameras` holds a full rebuild made while the AI could watch; FALSE once it is cleared
	var/watched_cameras_synced = FALSE
	var/list/connected_robots = list()
	var/aiRestorePowerRoutine = POWER_RESTORATION_OFF
	//var/list/laws = list()
	alarms_listend_for = list("Motion", "Fire", "Atmosphere", "Power", "Camera", "Burglar")
	var/viewalerts = 0
	var/icon/holo_icon // is assigned when AI is created.
	var/obj/mecha/controlled_mech //For controlled_mech a mech, to determine whether to relaymove or use the AI eye.
	var/obj/item/pda/silicon/ai/aiPDA = null
	var/obj/item/multitool/aiMulti = null
	var/custom_sprite = 0 //For our custom sprites
	var/custom_hologram = 0 //For our custom holograms
	var/on_the_card = FALSE //If our ai is on the Intelicard, or not
	// if FALSE AI will not suffer from not be powered
	var/require_power = TRUE

	var/obj/item/radio/headset/heads/ai_integrated/aiRadio = null

	//AI SHELL CONTROL
	var/mob/living/silicon/robot/deployed_shell = null

	//MALFUNCTION
	var/datum/module_picker/malf_picker
	var/datum/action/innate/ai/choose_modules/modules_action
	var/list/datum/AI_Module/current_modules = list()
	var/can_dominate_mechs = 0
	var/shunted = 0 //1 if the AI is currently shunted. Used to differentiate between shunted and ghosted/braindead

	var/control_disabled = FALSE // Set to TRUE to stop AI from interacting via Click() -- TLE
	var/malfhacking = 0 // More or less a copy of the above var, so that malf AIs can hack and still get new cyborgs -- NeoFite
	var/malf_cooldown = 0 //Cooldown var for malf modules, stores a worldtime + cooldown

	var/obj/machinery/power/apc/malfhack = null
	var/explosive = 0 //does the AI explode when it dies?

	var/mob/living/silicon/ai/parent = null
	var/camera_light_on = 0
	var/list/obj/machinery/camera/lit_cameras = list()

	var/datum/trackable/track = new()

	var/last_paper_seen = null
	var/last_paper_seen_title = null
	var/can_shunt = TRUE
	var/last_announcement = ""
	var/datum/announcer/announcer
	var/turf/waypoint //Holds the turf of the currently selected waypoint.
	var/apc_override = FALSE	//hack for letting the AI use its APC even when visionless
	var/nuking = 0
	var/obj/machinery/doomsday_device/doomsday_device

	var/obj/machinery/hologram/holopad/holo = null
	var/mob/camera/aiEye/eyeobj
	var/sprint = 10
	var/cooldown = 0
	var/acceleration = 1
	var/tracking = 0 //this is 1 if the AI is currently tracking somebody, but the track has not yet been completed.

	var/obj/machinery/camera/portable/builtInCamera

	var/obj/structure/AIcore/deactivated/linked_core //For exosuit control

	/// If our AI doesn't want to be the arrivals announcer, this gets set to FALSE.
	var/announce_arrivals = TRUE
	var/arrivalmsg = "$name, $rank, прибыл на станцию."

	var/list/all_eyes = list()

	silicon_subsystems = list(
		VERB_META(/mob/living/silicon, subsystem_open_gps),
		VERB_META(/mob/living/silicon, subsystem_atmos_control),
		VERB_META(/mob/living/silicon, subsystem_crew_monitor),
		VERB_META(/mob/living/silicon, subsystem_law_manager),
		VERB_META(/mob/living/silicon, subsystem_power_monitor),
	)

	hat_offset_y = 3
	isCentered = TRUE
	canBeHatted = TRUE

	var/max_locations = 10
	var/list/stored_locations = list()
	var/message_cooldown = 0
	var/current_camera = 0

	/// The cached AI annoucement help menu.
	var/ai_announcement_string_menu
	/// Cooldown for the AI's station text announcement
	COOLDOWN_DECLARE(next_text_announcement)

	/// Cooldown for the AI's status alarms
	COOLDOWN_DECLARE(ai_alarm_cooldown)
	/// Cooldown for the AI's recover status alarms
	COOLDOWN_DECLARE(ai_recover_alarm_cooldown)
	/// A variable that allows sending a recovery message
	var/ai_recover_alarm_enabled = TRUE

	/* ROBOT CONTROL */
	/// UI for robot controls
	VAR_FINAL/datum/robot_control/robot_control
	/// Weakref to the bot the AI is currently commanding
	VAR_FINAL/datum/weakref/bot_ref
	/// If TRUE, the AI will send it's [var/bot_ref][commanded bot] to the next clicked atom
	VAR_FINAL/setting_waypoint = FALSE

/mob/living/silicon/ai/proc/add_ai_verbs()
	for(var/verb in (silicon_subsystems + GLOB.ai_verbs_default))
		ASSIGN_GAME_VERB_DIRECT(src, verb)

/mob/living/silicon/ai/can_strip()
	return FALSE

/mob/living/silicon/ai/proc/remove_ai_verbs()
	for(var/verb in (silicon_subsystems + GLOB.ai_verbs_default))
		UNASSIGN_GAME_VERB_DIRECT(src, verb)

/mob/living/silicon/ai/Initialize(mapload, datum/ai_laws/L, obj/item/mmi/B, safety = 0)
	. = ..()
	if(!safety)//Only used by AIize() to successfully spawn an AI.
		if(!B)//If there is no player/brain inside.
			new/obj/structure/AIcore/deactivated(loc)//New empty terminal.
			return INITIALIZE_HINT_QDEL

	announcer = new(config_type = /datum/announcement_configuration/ai)
	announcer.author = name

	RegisterSignals(GLOB.cameranet, list(COMSIG_CAMERANET_CAMERA_ADDED, COMSIG_CAMERANET_CAMERA_REMOVED, COMSIG_CAMERANET_CAMERA_UPDATED), PROC_REF(on_cameranet_camera_update))

	var/list/possibleNames = GLOB.ai_names

	var/pickedName = null
	while(!pickedName)
		pickedName = pick(GLOB.ai_names)
		for(var/mob/living/silicon/ai/A in GLOB.mob_list)
			if(A.real_name == pickedName && length(possibleNames) > 1) //fixing the theoretically possible infinite loop
				possibleNames -= pickedName
				pickedName = null

	aiPDA = new/obj/item/pda/silicon/ai(src)
	rename_character(null, pickedName)
	set_anchored(TRUE)
	set_density(TRUE)

	holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo1"))

	if(B?.clock)
		INVOKE_ASYNC(src, TYPE_PROC_REF(/atom, ratvar_act))
	else if(HAS_TRAIT(SSstation, STATION_TRAIT_UNIQUE_AI))
		make_special_laws()
	else if(L)
		if(istype(L, /datum/ai_laws))
			laws = L
	else
		make_laws()

	ASSIGN_GAME_VERB(src, /mob/living/silicon/ai, show_laws_verb)

	aiMulti = new(src)
	aiRadio = new(src)
	aiRadio.myAi = src
	additional_law_channels["Binary"] = get_language_prefix(LANGUAGE_BINARY)
	additional_law_channels["Holopad"] = ":h"

	aiCamera = new/obj/item/camera/siliconcam/ai_camera(src)

	if(isturf(loc))
		add_ai_verbs(src)

	//Languages
	add_language(LANGUAGE_BINARY, 1)
	add_language(LANGUAGE_GALACTIC_COMMON, 1)
	add_language(LANGUAGE_SOL_COMMON, 1)
	add_language(LANGUAGE_TRADER, 1)
	add_language(LANGUAGE_NEO_RUSSIAN, 1)
	add_language(LANGUAGE_GUTTER, 1)
	add_language(LANGUAGE_UNATHI, 1)
	add_language(LANGUAGE_TAJARAN, 1)
	add_language(LANGUAGE_VULPKANIN, 1)
	add_language(LANGUAGE_SKRELL, 1)
	add_language(LANGUAGE_VOX, 1)
	add_language(LANGUAGE_DRASK, 1)
	add_language(LANGUAGE_DIONA, 1)
	add_language(LANGUAGE_TRINARY, 1)
	add_language(LANGUAGE_KIDAN, 1)
	add_language(LANGUAGE_SLIME, 1)
	add_language(LANGUAGE_CLOWN, 1)
	add_language(LANGUAGE_MOTH, 1)

	if(!safety)
		if(B?.brainmob?.mind)
			B?.brainmob?.mind?.transfer_to(src)

		on_mob_init()

	spawn(5)
		new /obj/machinery/ai_powersupply(src, src)

	create_eye()

	builtInCamera = new(src, list("SS13"), name)

	GLOB.ai_list += src
	GLOB.shuttle_caller_list += src

	AddElement(/datum/element/high_value_item)
	update_appearance()

/mob/living/silicon/ai/Destroy()
	clear_watched_cameras()
	UnregisterSignal(GLOB.cameranet, list(COMSIG_CAMERANET_CAMERA_ADDED, COMSIG_CAMERANET_CAMERA_REMOVED, COMSIG_CAMERANET_CAMERA_UPDATED))
	GLOB.ai_list -= src
	GLOB.shuttle_caller_list -= src
	SSshuttle.autoEvac()
	if(malfhacking)
		deltimer(malfhacking)
		malfhacking = null
	malfhack = null
	bot_ref = null
	linked_core = null
	controlled_mech = null
	current = null
	parent = null
	deployed_shell = null
	holo = null
	waypoint = null
	LAZYCLEARLIST(connected_robots)
	LAZYCLEARLIST(lit_cameras)
	LAZYCLEARLIST(all_eyes)
	LAZYCLEARLIST(stored_locations)
	QDEL_LIST(current_modules)
	QDEL_NULL(malf_picker)
	QDEL_NULL(modules_action)
	QDEL_NULL(eyeobj) // No AI, no Eye
	QDEL_NULL(aiPDA)
	QDEL_NULL(aiMulti)
	QDEL_NULL(aiRadio)
	QDEL_NULL(builtInCamera)
	QDEL_NULL(core_display_picker)
	QDEL_NULL(doomsday_device)
	QDEL_NULL(track)
	QDEL_NULL(announcer)
	QDEL_NULL(robot_control)
	return ..()

/mob/living/silicon/ai/get_radio()
	return aiRadio

/mob/living/silicon/ai/proc/on_mob_init()
	var/list/announcement = list()
	announcement += "<b>You are playing the station's AI. The AI cannot move, but can interact with many objects while viewing them (through cameras).</b>"
	announcement += "<b>To look at other parts of the station, click on yourself to get a camera menu.</b>"
	announcement += "<b>While observing through a camera, you can use most (networked) devices which you can see, such as computers, APCs, intercoms, doors, etc.</b>"
	announcement += "To use something, simply click on it."
	announcement += "Use say '[get_language_prefix(LANGUAGE_BINARY)]' to speak to your cyborgs through binary. Use say ':h ' to speak from an active holopad."
	announcement += "For department channels, use the following say commands:"

	var/list/radio_channels = aiRadio.channels

	for(var/i in 1 to length(radio_channels))
		var/channel = radio_channels[i]
		var/key = get_radio_key_from_channel(channel)
		announcement += "[key] - [channel]"
		if(i != length(radio_channels))
			announcement += ", "

	to_chat(src, announcement.Join(""))

	show_laws()
	to_chat(src, "<b>These laws may be changed by other players, or by you being the traitor.</b>")

	job = JOB_TITLE_AI

/mob/living/silicon/ai/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	if(stat)
		status_tab_data[++status_tab_data.len] = list("System status:", "Nonfunctional")
		return
	status_tab_data = show_borg_info(status_tab_data)

/mob/living/silicon/ai/proc/ai_alerts()
	var/list/dat = list()
	dat += "<a href='byond://?src=[UID()];mach_close=aialerts'>Close</a><br><br>"
	var/list/list/temp_alarm_list = GLOB.alarm_manager.alarms.Copy()
	for(var/cat in temp_alarm_list)
		if(!(cat in alarms_listend_for))
			continue
		dat += "<b>[cat]</b><br>"
		var/list/list/L = temp_alarm_list[cat].Copy()
		for(var/alarm in L)
			var/list/list/alm = L[alarm].Copy()
			var/area_name = alm[1]
			var/C = alm[2]
			var/list/list/sources = alm[3].Copy()
			for(var/thing in sources)
				var/atom/A = locateUID(thing)
				if(A && A.z != z)
					L -= alarm
					continue
				dat += "<nobr>"
				if(C && islist(C))
					var/dat2 = ""
					for(var/cam in C)
						var/obj/machinery/camera/I = locateUID(cam)
						if(!QDELETED(I))
							dat2 += "[(dat2 == "") ? "" : " | "]<a href='byond://?src=[UID()];switchcamera=[cam]'>[I.c_tag]</a>"
					dat += "-- [area_name] ([(dat2 != "") ? dat2 : "No Camera"])"
				else
					dat += "-- [area_name] (No Camera)"
				if(length(sources) > 1)
					dat += "- [length(sources)] sources"
				dat += "</nobr><br>\n"
		if(!length(L))
			dat += "-- All Systems Nominal<br>\n"
		dat += "<br>\n"

	viewalerts = TRUE
	var/dat_text = dat.Join("")
	var/datum/browser/popup = new(src, "aialerts", "Current Station Alerts")
	popup.set_content(dat_text)
	popup.set_window_options("can_close=0;")
	popup.open(FALSE)

/mob/living/silicon/ai/proc/show_borg_info(list/status_tab_data)
	var/list/robot_list = list()
	var/list/aishell_list = list()
	for(var/mob/living/silicon/robot/robot as anything in GLOB.available_ai_shells)
		if(robot.connected_ai == src || !robot.connected_ai)
			aishell_list += robot
	for(var/mob/living/silicon/robot/robot as anything in connected_robots)
		if(!robot.shell)
			robot_list += robot

	status_tab_data[++status_tab_data.len] = list("Connected cyborg count:", "[length(robot_list)]")
	// Name, Health, Battery, Module, Area, and Status! Everything an AI wants to know about its borgies!
	for(var/mob/living/silicon/robot/robot as anything in robot_list)
		var/robot_status
		var/obj/item/stock_parts/cell/cell = robot.cell
		if(robot.stat || !robot.client)
			robot_status = "OFFLINE"
		else if(!robot.cell || robot.cell.charge <= 0)
			robot_status = "DEPOWERED"
		else
			robot_status = "Nominal"
		var/area/robots_area = get_area(robot)
		var/area_name = robots_area ? sanitize(robots_area.name) : UNKNOWN_STATUS_RUS
		status_tab_data[++status_tab_data.len] = list("[robot.name]:", "S.Integrity: [robot.health]% | Cell: [cell ? "[cell.charge] / [cell.maxcharge]" : "Empty"] | \
		Module: [robot.designation] | Loc: [area_name] | Status: [robot_status]")

	status_tab_data[++status_tab_data.len] = list("Detected AI shell beacons:", "[length(aishell_list)]")
	for(var/mob/living/silicon/robot/robot as anything in aishell_list)
		var/shell_status
		var/obj/item/stock_parts/cell/cell = robot.cell
		if(!can_connect_to(robot))
			shell_status = "UNABLE TO CONNECT"
		else
			shell_status = "Ready to connect"
		var/area/robots_area = get_area(robot)
		var/area_name = robots_area ? sanitize(robots_area.name) : UNKNOWN_STATUS_RUS
		status_tab_data[++status_tab_data.len] = list("Shell-[num2text(robot.ident)]:", "S.Integrity: [robot.health]% | Cell: [cell ? "[cell.charge] / [cell.maxcharge]" : "Empty"] | \
		Module: [robot.designation] | Loc: [area_name] | Status: [shell_status] [(robot.connected_ai == src? null : "| Occupier: [robot.mainframe? "[robot.mainframe.name]" : "NONE"]")]")
	return status_tab_data

/mob/living/silicon/ai/rename_character(oldname, newname)
	if(!..(oldname, newname))
		return FALSE

	if(oldname != real_name)
		announcer.author = name

		eyeobj?.name = "[newname] (AI Eye)"

		// Set ai pda name
		aiPDA?.set_name_and_job(newname, JOB_TITLE_AI)

		gps?.gpstag = "[newname] (AI)"

	return TRUE

/*
	The AI Power supply is a dummy object used for powering the AI since only machinery should be using power.
	The alternative was to rewrite a bunch of AI code instead here we are.
*/
/obj/machinery/ai_powersupply
	name="AI power supply"
	active_power_usage=1000
	use_power = ACTIVE_POWER_USE
	var/mob/living/silicon/ai/powered_ai = null
	invisibility = INVISIBILITY_ABSTRACT

/obj/machinery/ai_powersupply/Initialize(mapload, mob/living/silicon/ai/ai)
	. = ..()
	powered_ai = ai
	if(isnull(powered_ai))
		return INITIALIZE_HINT_QDEL

	forceMove(powered_ai.loc)
	use_power(1) // Just incase we need to wake up the power system.

/obj/machinery/ai_powersupply/process()
	if(!powered_ai || powered_ai.stat & DEAD)
		qdel(src)
		return
	if(!powered_ai.anchored)
		loc = powered_ai.loc
		use_power = NO_POWER_USE
	if(powered_ai.anchored)
		use_power = ACTIVE_POWER_USE

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, pick_icon, "Поменять дисплей", "Choose what appears on your AI core display", VERB_CATEGORY_AICOMMANDS)

	if(stat || aiRestorePowerRoutine)
		return

	if(incapacitated)
		to_chat(src, span_warning("You cannot access the core display controls in your current state."))
		return

	if(!core_display_picker)
		core_display_picker = new(src)
	core_display_picker.ui_interact(src)

// this verb lets the ai see the stations manifest
GAME_VERB_PROC(/mob/living/silicon/ai, ai_roster, "Манифест экипажа", VERB_CATEGORY_AICOMMANDS)
	show_station_manifest()

#define TEXT_ANNOUNCEMENT_COOLDOWN (1 MINUTES)

GAME_VERB_PROC(/mob/living/silicon/ai, ai_announcement_text, "Станционное объявление", VERB_CATEGORY_AICOMMANDS)
	if(check_unable(AI_CHECK_WIRELESS | AI_CHECK_RADIO))
		return

	if(!COOLDOWN_FINISHED(src, next_text_announcement))
		to_chat(src, span_warning("Пожалуйста, подождите [COOLDOWN_TIMELEFT(src, next_text_announcement) / 10] секунд[DECL_U_Y_0(COOLDOWN_TIMELEFT(src, next_text_announcement) / 10)] между объявлениями."))
		return

	var/input = tgui_input_text(usr, "Пожалуйста, напишите сообщение, которое вы хотите объявить экипажу станции.", "Объявление ИИ", multiline = TRUE)
	if(!input)
		return

	announcer.announce(input)
	COOLDOWN_START(src, next_text_announcement, TEXT_ANNOUNCEMENT_COOLDOWN)

#undef TEXT_ANNOUNCEMENT_COOLDOWN

GAME_VERB_PROC(/mob/living/silicon/ai, ai_call_shuttle, "Вызвать эвакуационный шаттл", VERB_CATEGORY_AICOMMANDS)
	if(check_unable(AI_CHECK_WIRELESS))
		return

	var/input = tgui_input_text(src, "Please enter the reason for calling the shuttle.", "Shuttle Call Reason", multiline = TRUE)
	if(!input || stat)
		return

	if(check_unable(AI_CHECK_WIRELESS))
		return

	call_shuttle_proc(src, input)

	return

GAME_VERB_PROC(/mob/living/silicon/ai, ai_cancel_call, "Отозвать эвакуационный шаттл", VERB_CATEGORY_AICOMMANDS)
	if(check_unable(AI_CHECK_WIRELESS))
		return

	var/confirm = tgui_alert(src, "Are you sure you want to recall the shuttle?", "Confirm Shuttle Recall", list("Yes", "No"))

	if(check_unable(AI_CHECK_WIRELESS))
		return

	if(confirm == "Yes")
		cancel_call_proc(src)

/mob/living/silicon/ai/cancel_camera()
	view_core()

GAME_VERB(/mob/living/silicon/ai, toggle_anchor, "Болтирование к полу", VERB_CATEGORY_AICOMMANDS)

	if(!isturf(loc)) // if their location isn't a turf
		return // stop

	if(anchored)
		set_anchored(FALSE)
	else
		set_anchored(TRUE)

	to_chat(src, "[anchored ? "<b>You are now anchored.</b>" : "<b>You are now unanchored.</b>"]")

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, announcement, "Звуковое оповещение", "Create a vocal announcement by typing in the available words to create a sentence.", VERB_CATEGORY_AICOMMANDS)

	if(check_unable(AI_CHECK_WIRELESS | AI_CHECK_RADIO))
		return

	ai_announcement()

/mob/living/silicon/ai/check_eye(mob/user)
	if(!current)
		return null
	user.reset_perspective(current)
	return TRUE

/mob/living/silicon/ai/blob_act(obj/structure/blob/B)
	if(stat != DEAD)
		adjustBruteLoss(60)
		return TRUE
	return TRUE

/mob/living/silicon/ai/emp_act(severity)
	..()
	if(prob(30))
		switch(pick(1,2))
			if(1)
				view_core()
			if(2)
				ai_call_shuttle()

/mob/living/silicon/ai/ex_act(severity, target)
	. = ..()

	switch(severity)
		if(EXPLODE_DEVASTATE)
			gib()
		if(EXPLODE_HEAVY)
			if(stat != 2)
				apply_damages(60, 60)
		if(EXPLODE_LIGHT)
			if(stat != 2)
				apply_damage(30)

/mob/living/silicon/ai/ratvar_act()
	if(isclocker(src))
		return
	SSticker.mode.add_clocker(mind)
	laws = new /datum/ai_laws/ratvar
	add_overlay("clockwork_frame")
	for(var/mob/living/silicon/robot/R in connected_robots)
		to_chat(R, span_danger("ERROR: Master AI has be&# &#@)!-"))
		to_chat(R, span_clocklarge("\"Your master is under my control, so do you\""))
		R.ratvar_act(TRUE, TRUE)
		SSticker?.score?.save_silicon_laws(R, additional_info = "Ratvar act via master AI conversion", log_all_laws = TRUE)

/mob/living/silicon/ai/Topic(href, href_list)
	if(usr != src)
		return
	..()
	if(href_list["mach_close"])
		if(href_list["mach_close"] == "aialerts")
			viewalerts = 0
		unset_machine()
		close_window(src, href_list["mach_close"])
	if(href_list["switchcamera"])
		switchCamera(locateUID(href_list["switchcamera"]))
	if(href_list["showalerts"])
		ai_alerts()
	if(href_list["show_paper"])
		if(last_paper_seen)
			var/datum/browser/popup = new(src, "show_paper", last_paper_seen_title)
			popup.include_default_stylesheet = FALSE
			popup.set_content(last_paper_seen)
			popup.open(FALSE)
	//Carn: holopad requests
	if(href_list["jumptoholopad"])
		var/obj/machinery/hologram/holopad/H = locateUID(href_list["jumptoholopad"])
		if(stat == CONSCIOUS)
			if(H)
				H.attack_ai(src) //may as well recycle
			else
				to_chat(src, span_notice("Unable to locate the holopad."))

	if(href_list["say_word"])
		play_vox_word(href_list["say_word"], null, src)
		return

	if(href_list["track"])
		var/mob/living/target = locateUID(href_list["track"])
		if(istype(target) && target.can_track())
			ai_actual_track(target)
		else
			to_chat(src, span_warning("Target is not on or near any active cameras on the station."))
		return

	if(href_list["trackbot"])
		var/mob/living/simple_animal/bot/target = locateUID(href_list["trackbot"])
		if(target)
			ai_actual_track(target)
		else
			to_chat(src, span_warning("Target is not on or near any active cameras on the station."))
		return

	if(href_list["ai_take_control"]) //Mech domination

		var/obj/mecha/M = locateUID(href_list["ai_take_control"])

		if(!M)
			return

		var/mech_has_controlbeacon = FALSE
		for(var/obj/item/mecha_parts/mecha_tracking/ai_control/A in M.trackers)
			mech_has_controlbeacon = TRUE
			break
		if(!can_dominate_mechs && !mech_has_controlbeacon)
			message_admins("Warning: possible href exploit by [ADMIN_LOOKUPFLW(usr)] - attempted control of a mecha without can_dominate_mechs or a control beacon in the mech.")
			log_debug("Warning: possible href exploit by [key_name_log(usr)] - attempted control of a mecha without can_dominate_mechs or a control beacon in the mech.")
			return

		if(controlled_mech)
			to_chat(src, span_warning("You are already loaded into an onboard computer!"))
			return
		if(!GLOB.cameranet.checkCameraVis(M))
			to_chat(src, span_warning("Exosuit is no longer near active cameras."))
			return
		if(lacks_power())
			to_chat(src, span_warning("You're depowered!"))
			return
		if(!isturf(loc))
			to_chat(src, span_warning("You aren't in your core!"))
			return
		if(M)
			M.transfer_ai(AI_MECH_HACK, src, usr) //Called om the mech itself.

	else if(href_list["open"])
		var/mob/target = locateUID(href_list["open"])
		if(target)
			open_nearest_door(target)

	if(href_list["show_paper_note"])
		var/obj/item/paper/paper_note = locateUID(href_list["show_paper_note"])
		if(!paper_note)
			return

		paper_note.show_through_camera(usr)

/mob/living/silicon/ai/bullet_act(obj/projectile/Proj)
	..(Proj)
	return 2

/mob/living/silicon/ai/reset_perspective(atom/new_eye)
	SHOULD_CALL_PARENT(FALSE) // I hate you all
	if(camera_light_on)
		light_cameras()
	if(istype(new_eye, /obj/machinery/camera))
		current = new_eye
	if(!client)
		return

	if(ismovable(new_eye))
		client.perspective = EYE_PERSPECTIVE
		client.set_eye(new_eye)
	else
		if(isturf(loc))
			if(eyeobj)
				client.set_eye(eyeobj)
				client.perspective = EYE_PERSPECTIVE
			else
				client.set_eye(client.mob)
				client.perspective = MOB_PERSPECTIVE
		else
			client.perspective = EYE_PERSPECTIVE
			client.set_eye(loc)
	update_sight()
	update_fullscreen()

	// I am so sorry
	SEND_SIGNAL(src, COMSIG_MOB_RESET_PERSPECTIVE)

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, botcall, "Диспетчер роботов", "Wirelessly control various automatic robots.", VERB_CATEGORY_AICOMMANDS)

	if(!robot_control)
		robot_control = new(src)

	robot_control.ui_interact(src)

/mob/living/silicon/ai/proc/set_waypoint(atom/A)
	var/turf/turf_check = get_turf(A)
		//The target must be in view of a camera or near the core.
	if(turf_check in range(get_turf(src)))
		call_bot(turf_check)
	else if(GLOB.cameranet && GLOB.cameranet.checkTurfVis(turf_check))
		call_bot(turf_check)
	else
		to_chat(src, span_danger("Selected location is not visible."))

/mob/living/silicon/ai/proc/call_bot(turf/waypoint)
	var/mob/living/bot = bot_ref?.resolve()
	if(!bot)
		return

	var/summon_success
	//if(isbasicbot(bot))
	//	var/mob/living/basic/bot/basic_bot = bot
	//	summon_success = basic_bot.summon_bot(src, waypoint, grant_all_access = TRUE)
	//else
	var/mob/living/simple_animal/bot/simple_bot = bot
	summon_success = simple_bot.call_bot(src, waypoint)

	var/chat_message = summon_success ? "Sending command to bot..." : "Interface error. Unit is already in use."
	to_chat(src, span_notice("[chat_message]"))

/mob/living/silicon/ai/alarm_triggered(source, class, area/A, list/O, obj/alarmsource)
	if(!(class in alarms_listend_for))
		return
	if(alarmsource.z != z)
		return
	if(stat == DEAD)
		return TRUE
	if(O)
		var/obj/machinery/camera/C = locateUID(O[1])
		if(length(O) == 1 && !QDELETED(C) && C.can_use())
			queueAlarm("--- [class] alarm detected in [A.name]! (<a href='byond://?src=[UID()];switchcamera=[O[1]]'>[C.c_tag]</a>)", class)
		else if(O && length(O))
			var/foo = 0
			var/dat2 = ""
			for(var/thing in O)
				var/obj/machinery/camera/I = locateUID(thing)
				if(!QDELETED(I))
					dat2 += "[(!foo) ? "" : " | "]<a href='byond://?src=[UID()];switchcamera=[thing]'>[I.c_tag]</a>"
					foo = 1
			queueAlarm("--- [class] alarm detected in [A.name]! ([dat2])", class)
		else
			queueAlarm("--- [class] alarm detected in [A.name]! (No Camera)", class)
	else
		queueAlarm("--- [class] alarm detected in [A.name]! (No Camera)", class)
	if(viewalerts)
		ai_alerts()

/mob/living/silicon/ai/alarm_cancelled(source, class, area/A, obj/origin, cleared)
	if(cleared)
		if(!(class in alarms_listend_for))
			return
		if(origin.z != z)
			return
		queueAlarm("--- [class] alarm in [A.name] has been cleared.", class, 0)
		if(viewalerts)
			ai_alerts()

/mob/living/silicon/ai/proc/switchCamera(obj/machinery/camera/C)

	if(!tracking)
		cameraFollow = null

	if(QDELETED(C) || stat == DEAD) //C.can_use())
		return FALSE

	if(!eyeobj)
		view_core()
		return
	// ok, we're alive, camera is good and in our network...
	eyeobj.setLoc(get_turf(C))
	//machine = src

	return TRUE

/// Returns TRUE if the AI looks through its eye, so the cameras supplying that view count as watched.
/mob/living/silicon/ai/proc/can_watch_cameras()
	return stat != DEAD && looks_through_eye()

/// Returns TRUE if the AI's client views through its eye rather than a camera or another object.
/mob/living/silicon/ai/proc/looks_through_eye()
	return client && client.eye == eyeobj

/mob/living/silicon/ai/proc/update_watched_cameras()
	if(!can_watch_cameras())
		clear_watched_cameras()
		return

	sync_camera_watchers(src, watched_cameras, GLOB.cameranet.get_cameras_in_view(eyeobj, AI_CAMERA_WATCH_RANGE))
	watched_cameras_synced = TRUE

/mob/living/silicon/ai/proc/clear_watched_cameras()
	sync_camera_watchers(src, watched_cameras, list())
	watched_cameras_synced = FALSE

/// Refreshes the watched cameras when a camera near the eye, or one already watched, is added to, removed from or moved within the cameranet.
/mob/living/silicon/ai/proc/on_cameranet_camera_update(datum/source, obj/machinery/camera/camera)
	SIGNAL_HANDLER

	if(!can_watch_cameras())
		if(watched_cameras_synced)
			clear_watched_cameras()
		return
	// Logging in or getting the view back moves no eye, so the first camera change after it rebuilds the list.
	if(watched_cameras_synced && !GLOB.cameranet.camera_change_reaches_eye(camera, eyeobj, watched_cameras))
		return
	update_watched_cameras()

//Replaces /mob/living/silicon/ai/verb/change_network() in ai.dm & camera.dm
//Adds in /mob/living/silicon/ai/proc/ai_network_change() instead
//Addition by Mord_Sith to define AI's network change ability
GAME_VERB_PROC(/mob/living/silicon/ai, ai_network_change, "Сменить сеть камер", VERB_CATEGORY_AICOMMANDS)
	unset_machine()
	var/list/cameralist = list()

	if(check_unable())
		return

	if(usr.stat == 2)
		to_chat(usr, "You can't change your camera network because you are dead!")
		return

	var/mob/living/silicon/ai/U = usr

	for(var/obj/machinery/camera/C in GLOB.cameranet.cameras)
		if(!C.can_use())
			continue

		var/list/tempnetwork = difflist(C.network,GLOB.restricted_camera_networks,1)
		if(length(tempnetwork))
			for(var/i in tempnetwork)
				cameralist[i] = i
	var/old_network = network
	network = tgui_input_list(U, "Which network would you like to view?", "Jump To Network", cameralist)

	if(check_unable())
		return

	if(!U.eyeobj)
		U.view_core()
		return

	if(isnull(network))
		network = old_network // If nothing is selected
	else
		for(var/obj/machinery/camera/C in GLOB.cameranet.cameras)
			if(!C.can_use())
				continue
			if(network in C.network)
				U.eyeobj.setLoc(get_turf(C))
				break
	to_chat(src, span_notice("Switched to [network] camera network."))
//End of code by Mord_Sith

GAME_VERB_PROC(/mob/living/silicon/ai, ai_statuschange, "Статус ИИ", VERB_CATEGORY_AICOMMANDS)

	if(usr.stat == 2)
		to_chat(usr, "You cannot change your emotional status because you are dead!")
		return

	if(check_unable())
		return

	var/list/ai_emotions = list("Very Happy", "Happy", "Neutral", "Unsure", "Confused", "Sad", "Surprised", "BSOD", "Blank", "Problems?", "Awesome", "Dorfy", "Facepalm", "Friend Computer", "Beer", "Dwarf", "Fish Tank", "Plump", "Tribunal")
	var/emote = tgui_input_list(usr, "Please, select a status!", "AI Status", ai_emotions, null)

	if(check_unable())
		return

	set_ai_status_displays(emote)

/**
 * Shows an emotion on every AI status display, and the Friend Computer face on every status display when chosen.
 *
 * Arguments:
 * * emote - the emotion name from the AI status verb's list.
 */
/proc/set_ai_status_displays(emote)
	for(var/obj/machinery/ai_status_display/display as anything in GLOB.ai_displays)
		display.emotion = emote
		display.update_icon()

	for(var/obj/machinery/status_display/display as anything in SSmachines.get_by_type(/obj/machinery/status_display))
		display.friendc = (emote == "Friend Computer")

//I am the icon meister. Bow fefore me.	//>fefore
GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_hologram_change, "Сменить голограмму", "Change the default hologram available to AI to something else.", VERB_CATEGORY_AICOMMANDS)

	if(check_unable())
		return
	if(!custom_hologram) //Check to see if custom sprite time, checking the appopriate file to change a var
		var/file = file2text(config_file_path("custom_sprites.txt"))
		var/lines = splittext(file, "\n")

		for(var/line in lines)
		// split & clean up
			var/list/Entry = splittext(line, ":")
			for(var/i = 1 to length(Entry))
				Entry[i] = trim(Entry[i])

			if(length(Entry) < 2 || Entry[1] != "hologram")
				continue

			if(Entry[2] == ckey) //Custom holograms
				custom_hologram = 1  // option is given in hologram menu

	var/input
	switch(tgui_alert(usr, "Would you like to select a hologram based on a crew member, an animal, or switch to a unique avatar?", "Change Hologram", list("Crew Member", "Unique", "Animal")))
		if("Crew Member")
			var/personnel_list[] = list()

			for(var/datum/data/record/t in GLOB.data_core.general)//Look in data core general.
				personnel_list["[t.fields["name"]]: [t.fields["rank"]]"] = t.fields["photo"]//Pull names, rank, and id photo.

			if(length(personnel_list))
				input = tgui_input_list(usr, "Select a crew member", "Change Hologram", personnel_list)
				var/icon/character_icon = personnel_list[input]
				if(character_icon)
					qdel(holo_icon)//Clear old icon so we're not storing it in memory.
					holo_icon = getHologramIcon(icon(character_icon))
			else
				alert("No suitable records found. Aborting.")

		if("Animal")
			var/icon_list[] = list(
			"Bear",
			"Carp",
			"Chicken",
			"Corgi",
			"Cow",
			"Crab",
			"Deer",
			"Fox",
			"Goat",
			"Goose",
			"Kitten",
			"Kitten2",
			"Pig",
			"Poly",
			"Pug",
			"Seal",
			"Spider",
			"Turkey"
			)

			input = tgui_input_list(usr, "Please select a hologram", "Change Hologram", icon_list)
			if(input)
				qdel(holo_icon)
				switch(input)
					if("Bear")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"bear"))
					if("Carp")
						holo_icon = getHologramIcon(icon('icons/mob/carp.dmi',"carp"))
					if("Chicken")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"chicken_brown"))
					if("Corgi")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"corgi"))
					if("Cow")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"cow"))
					if("Crab")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"crab"))
					if("Deer")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"deer"))
					if("Fox")
						holo_icon = getHologramIcon(icon('icons/mob/pets.dmi',"fox"))
					if("Goat")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"goat"))
					if("Goose")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"goose"))
					if("Kitten")
						holo_icon = getHologramIcon(icon('icons/mob/pets.dmi',"cat"))
					if("Kitten2")
						holo_icon = getHologramIcon(icon('icons/mob/pets.dmi',"cat2"))
					if("Pig")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"pig"))
					if("Poly")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"parrot_fly"))
					if("Pug")
						holo_icon = getHologramIcon(icon('icons/mob/pets.dmi',"pug"))
					if("Seal")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"seal"))
					if("Spider")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"guard"))
					if("Turkey")
						holo_icon = getHologramIcon(icon('icons/mob/animal.dmi',"turkey"))

		else
			var/icon_list[] = list(
			"default",
			"floating face",
			"xeno queen",
			"eldritch",
			"ancient machine",
			"AUTO",
			"beach ball",
			"pair of bees"
			)
			if(custom_hologram) //insert custom hologram
				icon_list.Add("custom")

			input = tgui_input_list(usr, "Please select a hologram", "Change Hologram", icon_list)
			if(input)
				qdel(holo_icon)
				switch(input)
					if("default")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo1"))
					if("floating face")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo2"))
					if("xeno queen")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo3"))
					if("eldritch")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo4"))
					if("AUTO")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo5"))
					if("beach ball")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo6"))
					if("pair of bees")
						holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo7"))
					if("ancient machine")
						holo_icon = getHologramIcon(icon('icons/mob/ancient_machine.dmi', "ancient_machine"))
					if("custom")
						if(icon_exists('icons/mob/custom_synthetic/custom-synthetic.dmi', "[ckey]-ai-holo"))
							holo_icon = getHologramIcon(icon('icons/mob/custom_synthetic/custom-synthetic.dmi', "[ckey]-ai-holo"))
						else if(icon_exists('icons/mob/custom_synthetic/custom-synthetic64.dmi', "[ckey]-ai-holo"))
							holo_icon = getHologramIcon(icon('icons/mob/custom_synthetic/custom-synthetic64.dmi', "[ckey]-ai-holo"))
						else
							holo_icon = getHologramIcon(icon('icons/mob/ai.dmi',"holo1"))

	return

//Toggles the luminosity and applies it by re-entereing the camera.
GAME_VERB_PROC_DESC(/mob/living/silicon/ai, toggle_camera_light, "Подсветка камер", "Toggles the lights on the cameras throughout the station.", VERB_CATEGORY_AICOMMANDS)

	if(stat != CONSCIOUS)
		return

	camera_light_on = !camera_light_on

	if(!camera_light_on)
		to_chat(src, "Camera lights deactivated.")

		for(var/obj/machinery/camera/C in lit_cameras)
			C.set_light(l_on = FALSE)
			lit_cameras = list()

		return

	light_cameras()

	to_chat(src, "Camera lights activated.")

/mob/living/silicon/ai/proc/set_syndie_radio()
	if(aiRadio)
		aiRadio.make_syndie()

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, sensor_mode, "Сенсоры камеры", "Augment visual feed with internal sensor overlays.", VERB_CATEGORY_AICOMMANDS)
	toggle_sensor_mode()

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_change_voice, "Сменить голос", "Express yourself!", VERB_CATEGORY_AICOMMANDS)
	change_voice()

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, arrivals_announcement, "Авто-оповещения о прибытии", "Change whether or not you wish to announce arrivals.", VERB_CATEGORY_AICOMMANDS)
	announce_arrivals = !announce_arrivals
	to_chat(usr, "Arrivals announcement system [announce_arrivals ? "enabled" : "disabled"]")

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, change_arrival_message, "Сообщение о прибытии", "Change the message that's transmitted when a new crew member arrives on station.", VERB_CATEGORY_AICOMMANDS)

	var/newmsg = tgui_input_text(usr, "What would you like the arrival message to be? List of options: $name, $rank, $species, $gender, $age", "Change Arrival Message", arrivalmsg)
	if(isnull(newmsg) || newmsg == arrivalmsg)
		to_chat(usr, "Arrival message changing aborted.")
	else if(newmsg != arrivalmsg)
		arrivalmsg = newmsg
		to_chat(usr, "The arrival message has been successfully changed.")

// Handled camera lighting, when toggled.
// It will get the nearest camera from the eyeobj, lighting it.

/mob/living/silicon/ai/proc/light_cameras()
	var/list/obj/machinery/camera/add = list()
	var/list/obj/machinery/camera/remove = list()
	var/list/obj/machinery/camera/visible = list()
	for(var/datum/camerachunk/chunk as anything in eyeobj.visibleCameraChunks)
		for(var/z_key in chunk.cameras)
			for(var/obj/machinery/camera/camera as anything in chunk.cameras[z_key])
				if(!camera.can_use() || get_dist(camera, eyeobj) > AI_CAMERA_WATCH_RANGE || !camera.internal_light)
					continue
				visible |= camera

	add = visible - lit_cameras
	remove = lit_cameras - visible

	for(var/obj/machinery/camera/C in remove)
		lit_cameras -= C //Removed from list before turning off the light so that it doesn't check the AI looking away.
		C.Togglelight(FALSE)
	for(var/obj/machinery/camera/C in add)
		C.Togglelight(TRUE)
		lit_cameras |= C

/mob/living/silicon/ai/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	var/prev_state = anchored
	user.visible_message(
		span_notice("[user] starts to [prev_state ? "unbolt" : "bolt"] [src]."),
		span_notice("You start to [prev_state ? "unbolt" : "bolt"] [src]..."),
	)
	if(!I.use_tool(src, user, 4 SECONDS, volume = I.tool_volume) || anchored != prev_state)
		return .
	set_anchored(!anchored)
	user.visible_message(
		span_notice("[user] has finished to [prev_state ? "unbolt" : "bolt"] [src]."),
		span_notice("You have finished to [prev_state ? "unbolt" : "bolt"] [src]."),
	)

/mob/living/silicon/ai/welder_act()
	return

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, control_integrated_radio, "Настройки радио", "Allows you to change settings of your radio.", VERB_CATEGORY_AICOMMANDS)

	if(check_unable(AI_CHECK_RADIO))
		return

	to_chat(src, "Accessing Subspace Transceiver control...")
	if(aiRadio)
		aiRadio.interact(src)

/mob/living/silicon/ai/proc/check_unable(flags = 0)
	if(stat == DEAD)
		to_chat(src, span_warning("You are dead!"))
		return TRUE

	if(lacks_power())
		to_chat(src, span_warning("Power systems failure!"))
		return TRUE

	if((flags & AI_CHECK_WIRELESS) && control_disabled)
		to_chat(src, span_warning("Wireless control is disabled!"))
		return TRUE
	if((flags & AI_CHECK_RADIO) && aiRadio.disabledAi)
		to_chat(src, span_warning("System Error - Transceiver Disabled!"))
		return TRUE
	return FALSE

/mob/living/silicon/ai/proc/is_in_chassis()
	return isturf(loc)

/mob/living/silicon/ai/transfer_ai(interaction, mob/user, mob/living/silicon/ai/AI, obj/item/aicard/card)
	if(!..())
		return
	if(interaction == AI_TRANS_TO_CARD)//The only possible interaction. Upload AI mob to a card.
		if(!mind)
			to_chat(user, span_warning("No intelligence patterns detected."))//No more magical carding of empty cores, AI RETURN TO BODY!!!11
			return
		drop_hat()
		new /obj/structure/AIcore/deactivated(loc)//Spawns a deactivated terminal at AI location.
		on_the_card = TRUE
		aiRestorePowerRoutine = POWER_RESTORATION_OFF // So the AI initially has power.
		update_blind_effects()
		update_sight()
		control_disabled = TRUE//Can't control things remotely if you're stuck in a card!
		aiRadio.disabledAi = TRUE	//No talking on the built-in radio for you either!
		if(deployed_shell)
			disconnect_shell()
		forceMove(card) //Throw AI into the card.
		to_chat(src, "You have been downloaded to a mobile storage device. Remote device connection severed.")
		to_chat(user, "[span_boldnotice("Transfer successful")]: [name] ([rand(1000,9999)].exe) removed from host terminal and stored within local memory.")

/mob/living/silicon/ai/can_perform_action(atom/target, action_bitflags)
	if(control_disabled)
		to_chat(src, span_warning("You can't do that right now!"))
		return FALSE
	action_bitflags &= ~NEED_HANDS
	return can_see(target) && ..() //stop AIs from leaving windows open and using then after they lose vision

/mob/living/silicon/ai/switch_to_camera(obj/machinery/camera/C)
	if(!C.can_use() || !is_in_chassis())
		return FALSE

	eyeobj.setLoc(get_turf(C))
	client.set_eye(eyeobj)
	return TRUE

/mob/living/silicon/ai/can_see(atom/A, length)
	if(isturf(loc)) //AI in core, check if on cameras
		//get_turf_pixel() is because APCs in maint aren't actually in view of the inner camera
		//apc_override is needed here because AIs use their own APC when depowered
		var/turf/T = isturf(A) ? A : get_turf_pixel(A)
		return (GLOB.cameranet && GLOB.cameranet.checkTurfVis(T)) || apc_override
	//AI is carded/shunted
	//view(src) returns nothing for carded/shunted AIs and they have x-ray vision so just use get_dist
	var/list/viewscale = getviewsize(client.view)
	return get_dist(src, A) <= max(viewscale[1]*0.5,viewscale[2]*0.5)

/mob/living/silicon/ai/try_get_ai()
	return src

/mob/living/silicon/ai/proc/relay_speech(mob/living/M, list/message_pieces, verb)
	var/confidential = has_staff_text(message_pieces)
	var/message_clean = combine_message(message_pieces, M, by_staff = &confidential)
	message_clean = replace_characters(message_clean, list("+"))

	var/message = verb_message(message_pieces, message_clean, M, genderize_decode(M, verb))

	var/name_used = M.GetVoice()
	//This communication is imperfect because the holopad "filters" voices and is only designed to connect to the master only.
	var/rendered = span_gamesay("<i>Relayed Speech: [span_name("[name_used]")] [message]</i>")
	if(client?.prefs.toggles2 & PREFTOGGLE_2_RUNECHAT)
		create_chat_message(M, message_clean, list("radio"))
	show_message(rendered, 2, confidential = confidential)

/mob/living/silicon/ai/proc/malfhacked(obj/machinery/power/apc/apc)
	malfhack = null
	malfhacking = 0
	clear_alert("hackingapc")

	if(!istype(apc) || QDELETED(apc) || apc.stat & BROKEN)
		to_chat(src, span_danger("Hack aborted. The designated APC no longer exists on the power network."))
		playsound(get_turf(src), 'sound/machines/buzz-two.ogg', 50, TRUE)
	else if(apc.aidisabled)
		to_chat(src, span_danger("Hack aborted. [apc] is no longer responding to our systems."))
		playsound(get_turf(src), 'sound/machines/buzz-sigh.ogg', 50, TRUE)
	else
		malf_picker.processing_time += 10

		apc.malfai = parent || src
		apc.malfhack = TRUE
		apc.locked = TRUE

		playsound(get_turf(src), 'sound/machines/ding.ogg', 50, TRUE)
		to_chat(src, "Hack complete. [apc] is now under your exclusive control.")
		apc.update_icon()

/mob/living/silicon/ai/proc/add_malf_picker()
	to_chat(src, "In the top right corner of the screen you will find the Malfunctions tab, where you can purchase various abilities, from upgraded surveillance to station ending doomsday devices.")
	to_chat(src, "You are also capable of hacking APCs, which grants you more points to spend on your Malfunction powers. The drawback is that a hacked APC will give you away if spotted by the crew. Hacking an APC takes 60 seconds.")
	view_core() //A BYOND bug requires you to be viewing your core before your verbs update
	malf_picker = new /datum/module_picker
	modules_action = new(malf_picker)
	modules_action.Grant(src)

///Removes all malfunction-related /datum/action's from the target AI.
/mob/living/silicon/ai/proc/remove_malf_abilities()
	QDEL_NULL(modules_action)
	for(var/datum/AI_Module/AM in current_modules)
		for(var/datum/action/A in actions)
			if(istype(A, initial(AM.power_type)))
				qdel(A)

/mob/living/silicon/ai/proc/open_nearest_door(mob/living/target)
	if(!istype(target))
		return

	if(target && target.can_track())
		var/obj/machinery/door/airlock/A = null

		var/dist = -1
		for(var/obj/machinery/door/airlock/D in range(3, target))
			if(!D.density)
				continue

			var/curr_dist = get_dist(D, target)

			if(dist < 0)
				dist = curr_dist
				A = D
			else if(dist > curr_dist)
				dist = curr_dist
				A = D

		if(istype(A))
			switch(tgui_alert(src, "Do you want to open \the [A] for [target]?", "Doorknob_v2a.exe", list("Yes", "No")))
				if("Yes")
					if(!A.density)
						to_chat(src, span_notice("[A] was already opened."))
					else if(A.open_close(src))
						to_chat(src, span_notice("You open \the [A] for [target]."))
				else
					to_chat(src, span_warning("You deny the request."))
		else
			to_chat(src, span_warning("Unable to locate an airlock near [target]."))

	else
		to_chat(src, span_warning("Target is not on or near any active cameras on the station."))

/mob/living/silicon/ai/proc/camera_visibility(mob/camera/aiEye/moved_eye)
	GLOB.cameranet.visibility(moved_eye, client, all_eyes)

/mob/living/silicon/ai/proc/set_camera_by_index(client/user, camnum)
	var/camnum_length = length(stored_locations)
	if(camnum > camnum_length || (camnum == 0 && camnum_length < 10))
		to_chat(user, span_warning("You have no stored camera on [camnum] position"))
		return FALSE
	if(camnum == 0)
		camnum = 10
	current_camera = camnum
	return TRUE

/mob/living/silicon/ai/proc/check_for_binded_cameras(client/user)
	if(!length(stored_locations))
		to_chat(user, span_warning("You have no stored camera positions"))
		return FALSE
	return TRUE

/mob/living/silicon/ai/proc/update_binded_camera(client/user)
	var/camname
	camname = stored_locations[current_camera]
	ai_goto_location(camname)
	to_chat(user, span_notice("Now you on camera position: [camname]"))

/mob/living/silicon/ai/proc/current_camera_next(client/user)
	if(current_camera >= length(stored_locations))
		current_camera = 1
	else
		current_camera += 1

/mob/living/silicon/ai/proc/current_camera_back(client/user)
	if(current_camera <= 1)
		current_camera = length(stored_locations)
	else
		current_camera -= 1

/mob/living/silicon/ai/handle_fire()
	return

/mob/living/silicon/ai/update_fire()
	return

/mob/living/silicon/ai/IgniteMob()
	return FALSE

/mob/living/silicon/ai/ExtinguishMob()
	return

/mob/living/silicon/ai/update_sight()
	if(!client)
		return

	if(stat == DEAD)
		grant_death_vision()
		return

	set_invis_see(initial(see_invisible))
	nightvision = initial(nightvision)
	set_sight(initial(sight))
	lighting_alpha = initial(lighting_alpha)

	if(aiRestorePowerRoutine)
		clear_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)
		nightvision = 0

	SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
	sync_lighting_plane_alpha()

	return ..()

/mob/living/silicon/ai/ghostize(can_reenter_corpse)
	var/old_turf = get_turf(eyeobj)
	. = ..()
	if(isobserver(.))
		var/mob/dead/observer/ghost = .
		ghost.forceMove(old_turf)

//Notifies controlled shell about law change
/mob/living/silicon/ai/proc/notify_shell()
	if(deployed_shell)
		deployed_shell.show_laws()

/mob/living/silicon/ai/proc/can_connect_to(mob/living/silicon/robot/target)
	if(isclocker(target) && !isclocker(src))
		return FALSE
	if(target.key)
		return FALSE
	if(!target.shell || target.deployed)
		return FALSE
	if((target.stat == DEAD) || (target.stat == UNCONSCIOUS))
		return FALSE
	if(target.connected_ai)
		if(target.connected_ai != src)
			return FALSE
	if(!target.cell)
		return FALSE
	if(target.cell.charge <= 0)
		return FALSE

	return TRUE

/mob/living/silicon/ai/proc/deploy_to_shell(mob/living/silicon/robot/target)
	if(control_disabled || lacks_power())
		to_chat(src, span_warning("Подсистема беcпроводного подключения не отвечает."))
		return

	var/list/possible = list()

	for(var/mob/living/silicon/robot/robot as anything in GLOB.available_ai_shells)
		if(can_connect_to(robot))
			possible += robot

	if(!LAZYLEN(possible))
		to_chat(src, "Активных передатчиков сигнала не обнаружено.")
		return

	if(!target || !(target in possible))
		target = tgui_input_list(src, "К какой оболочке подключиться?", "Подключиться", sort_names(possible))

	if(QDELETED(target))
		return
	if(QDELETED(src))
		return
	if(!can_connect_to(target))
		to_chat(src, span_warning("Во время установки cоеденения с оболочкой произошла ошибка."))
		return

	if(!mind)
		return
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(disconnect_shell))
	deployed_shell = target
	target.deploy_init(src)
	if(isclocker(src))
		target.ratvar_act(TRUE, TRUE)
	mind.transfer_to(target)
	var/area/area = get_area(target)
	log_game("[ckey] has entered AI shell \"[target.name]\" in [sanitize(area.name)]([COORD(target)])")

/mob/living/silicon/ai/proc/disconnect_shell()
	SIGNAL_HANDLER
	if(deployed_shell)
		var/area/area = get_area(deployed_shell)
		log_game("[ckey] has left AI shell \"[deployed_shell.name]\" in [sanitize(area.name)]([COORD(deployed_shell)])")
		deployed_shell.undeploy()

/mob/living/silicon/ai/vv_edit_var(var_name, var_value)
	if(!..())
		return FALSE
	if(var_name == "ai_announcement_string_menu") // This single var has over 80 thousand characters in it. Not something you really want when VVing the AI
		return FALSE
	return TRUE

/mob/living/silicon/ai/update_icon_state()
	icon_state = "ai-core"
	return ..()

/mob/living/silicon/ai/update_overlays()
	. = ..()

	var/screen_state // Display
	var/lights_state // Lights

	if(!client && !mind)
		screen_state = "ai-empty"

		lights_state = "lights_active"

		set_light(0.2, 0.2, LIGHT_COLOR_FAINT_CYAN, l_on = TRUE)

	else if(stat == DEAD)
		var/base = display_icon_override || "ai"
		var/dead_state = "[base]_dead"

		if(icon_exists(icon, dead_state))
			screen_state = dead_state
		else
			screen_state = "ai_dead"

		var/mutable_appearance/screen_overlay = mutable_appearance(icon, screen_state)
		screen_overlay.appearance_flags = RESET_COLOR | KEEP_APART
		. += screen_overlay

		lights_state = "lights_dead"
		set_light(0.2, 0.2, LIGHT_COLOR_FAINT_CYAN, l_on = TRUE)

	else
		lights_state = "lights_active"
		set_light(0.3, 0.3, LIGHT_COLOR_CYAN, l_on = TRUE)

		if(portrait_appearance)
			. += portrait_appearance
		else
			screen_state = display_icon_override || "ai"
			var/mutable_appearance/screen_overlay = mutable_appearance(icon, screen_state)
			screen_overlay.layer = FLOAT_LAYER + 0.1
			screen_overlay.appearance_flags = RESET_COLOR | KEEP_APART
			. += screen_overlay
			. += emissive_appearance(icon, screen_state, src)


	// Lights
	var/mutable_appearance/lights_overlay = mutable_appearance(icon, lights_state)
	lights_overlay.layer = FLOAT_LAYER
	lights_overlay.appearance_flags = RESET_COLOR | KEEP_APART
	. += lights_overlay

	. += emissive_appearance(icon, lights_state, src)

/mob/living/silicon/ai/get_lootpanel_cache_key()
	return "[display_icon_override] [portrait_appearance?.icon] [portrait_appearance?.icon_state]"
