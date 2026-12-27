#define DEFAULT_MAP_SIZE 15

/obj/machinery/computer/security
	name = "security camera console"
	desc = "Используется для доступа к сетям камер на станции."

	icon_keyboard = "security_key"
	icon_screen = "cameras"
	light_color = COLOR_SOFT_RED
	circuit = /obj/item/circuitboard/camera

	var/mapping = 0 // For the overview file (overview.dm), not used on this page

	var/list/network = list("SS13","Research Outpost","Mining Outpost", "Labor Camp")
	var/obj/machinery/camera/active_camera
	var/list/concurrent_users = list()

	// Stuff needed to render the map
	var/atom/movable/screen/map_view/camera/cam_screen

	/// The turf where the camera was last updated.
	var/turf/last_camera_turf

	// Parent object this camera is assigned to. Used for camera bugs
	var/atom/movable/parent
	/// If this TRUE, cameras are disabled when comms blackout
	var/affected_by_blackout = FALSE

/obj/machinery/computer/security/ui_host()
	return parent ? parent : src

/obj/machinery/computer/security/Initialize(mapload)
	. = ..()
	// Map name has to start and end with an A-Z character,
	// and definitely NOT with a square bracket or even a number.
	// I wasted 6 hours on this. :agony:
	var/map_name = "camera_console_[src.UID()]_map"
	// Initialize map objects
	cam_screen = new
	cam_screen.generate_view(map_name)

/obj/machinery/computer/security/Destroy()
	QDEL_NULL(cam_screen)
	active_camera?.remove_watcher(src)
	active_camera?.computers_watched_by -= src
	active_camera = null
	return ..()

/obj/machinery/computer/security/ui_interact(mob/user, datum/tgui/ui = null)
	if(!user.client) //prevents errors by trying to pass clients that don't exist.
		return
	// Update UI
	ui = SStgui.try_update_ui(user, src, ui)

	if(GLOB.communications_blackout && affected_by_blackout)
		to_chat(user, span_warning("Монитор показывает странные символы. Разобрать в них что-то невозможно."))
		if(ui)
			ui.close()
		return

	// Update the camera, showing static if necessary and updating data if the location has moved.
	update_active_camera_screen()

	if(!ui)
		var/user_uid = user.UID()
		var/is_living = isliving(user)
		// Ghosts shouldn't count towards concurrent users, which produces
		// an audible terminal_on click.
		if(is_living)
			concurrent_users += user_uid
		// Turn on the console
		if(length(concurrent_users) == 1 && is_living)
			playsound(src, 'sound/machines/terminal_on.ogg', 25, FALSE)
			use_power(active_power_usage)
		// Open UI
		ui = new(user, src, "CameraConsole", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()
		// Register map objects
		cam_screen.display_to(user, ui.window)

/obj/machinery/computer/security/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	if(. == UI_DISABLED)
		return UI_CLOSE
	return .

/obj/machinery/computer/security/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/nanomaps)
	)

/obj/machinery/computer/security/ui_data()
	var/list/data = list()

	var/list/cameras
	if(is_away_level(z))
		cameras = GLOB.cameranet.get_available_cameras_data(network, list(z))
	else
		cameras = GLOB.cameranet.get_available_cameras_data(network)

	data["cameras"] = cameras

	data["activeCamera"] = null
	if(active_camera)
		data["activeCamera"] = list(
			name = active_camera.c_tag,
			ref = active_camera.UID(),
			status = active_camera.status,
		)
	return data

/obj/machinery/computer/security/ui_static_data()
	var/list/data = list()
	data["network"] = network
	data["mapRef"] = cam_screen.assigned_map
	var/list/station_level_numbers = list()
	var/list/station_level_names = list()
	for(var/z_level in levels_by_trait(STATION_LEVEL))
		station_level_numbers += z_level
		var/datum/space_level/level = GLOB.space_manager.get_zlev(z_level)
		station_level_names += level.name
	data["stationLevelNum"] = station_level_numbers
	data["stationLevelName"] = station_level_names
	return data

/obj/machinery/computer/security/ui_act(action, params)
	. = ..()
	if(.)
		return

	if(action == "switch_camera")
		var/obj/machinery/camera/selected_camera = locateUID(params["camera"])

		if(isnull(selected_camera))
			to_chat(usr, span_warning("ОШИБКА. Камера не найдена."))
			return

		var/obj/machinery/camera/old_camera = active_camera
		old_camera?.remove_watcher(src)
		old_camera?.computers_watched_by -= src
		active_camera = selected_camera
		active_camera.add_watcher(src)
		active_camera.computers_watched_by += src
		playsound(src, SFX_TERMINAL_TYPE, 25, FALSE)

		SEND_SIGNAL(src, COMSIG_MONITOR_CAMERA_SWITCHED, old_camera)
		update_active_camera_screen()
		return TRUE

/obj/machinery/computer/security/proc/update_active_camera_screen()
	// Show static if can't use the camera
	if(!active_camera?.can_use())
		cam_screen.show_camera_static()
		return

	var/list/visible_turfs = list()

	// Get the camera's turf to correctly gather what's visible from its turf, in case it's located in a moving object (borgs / mechs)
	var/new_cam_turf = get_turf(active_camera)

	// If we're not forcing an update for some reason and the cameras are in the same location,
	// we don't need to update anything.
	// Most security cameras will end here as they're not moving.
	if(last_camera_turf == new_cam_turf)
		return

	// Cameras that get here are moving, and are likely attached to some moving atom such as cyborgs.
	last_camera_turf = new_cam_turf

	//Here we gather what's visible from the camera's POV based on its view_range and xray modifier if present
	var/list/visible_things = active_camera.isXRay() ? range(active_camera.view_range, new_cam_turf) : view(active_camera.view_range, new_cam_turf)

	for(var/turf/visible_turf in visible_things)
		visible_turfs += visible_turf

	//Get coordinates for a rectangle area that contains the turfs we see so we can then clear away the static in the resulting rectangle area
	var/list/bbox = get_bbox_of_atoms(visible_turfs)
	var/size_x = bbox[3] - bbox[1] + 1
	var/size_y = bbox[4] - bbox[2] + 1

	cam_screen.show_camera(visible_turfs, size_x, size_y)

/obj/machinery/computer/security/ui_close(mob/user)
	. = ..()
	var/user_ref = user.UID()
	var/is_living = isliving(user)
	// Living creature or not, we remove you anyway.
	concurrent_users -= user_ref
	// Unregister map objects
	cam_screen?.hide_from(user)
	// Turn off the console
	if(length(concurrent_users) != 0)
		return
	active_camera?.remove_watcher(src)
	active_camera?.computers_watched_by -= src
	active_camera = null
	last_camera_turf = null
	if(is_living)
		playsound(src, 'sound/machines/terminal_off.ogg', 25, FALSE)

/obj/machinery/computer/security/attack_hand(mob/user)
	if(stat || ..())
		user.unset_machine()
		return

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/computer/security/attack_ai(mob/user)
	if(isAI(user))
		to_chat(user, span_notice("You realise its kind of stupid to access a camera console when you have the entire camera network at your metaphorical fingertips"))
		return

	ui_interact(user)

/atom/movable/screen/map_view/camera
	/// All the plane masters that need to be applied.
	var/atom/movable/screen/background/cam_background

/atom/movable/screen/map_view/camera/Destroy()
	QDEL_NULL(cam_background)
	return ..()

/atom/movable/screen/map_view/camera/generate_view(map_key)
	. = ..()
	cam_background = new
	cam_background.del_on_map_removal = FALSE
	cam_background.assigned_map = assigned_map

/atom/movable/screen/map_view/camera/display_to_client(client/show_to)
	show_to.register_map_obj(cam_background)
	. = ..()

/atom/movable/screen/map_view/camera/proc/show_camera(list/visible_turfs, size_x, size_y)
	vis_contents = visible_turfs
	cam_background.icon_state = "clear"
	cam_background.fill_rect(1, 1, size_x, size_y)

/atom/movable/screen/map_view/camera/proc/show_camera_static()
	vis_contents.Cut()
	cam_background.icon_state = "scanline2"
	cam_background.fill_rect(1, 1, DEFAULT_MAP_SIZE, DEFAULT_MAP_SIZE)

// Other computer monitors.
/obj/machinery/computer/security/telescreen
	name = "telescreen"
	desc = "Используется для просмотра сети камер."
	icon_state = "telescreen_console"
	icon_screen = "telescreen"
	icon_keyboard = null
	density = FALSE
	circuit = /obj/item/circuitboard/camera/telescreen

/obj/machinery/computer/security/telescreen/multitool_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	var/direction = tgui_input_list(user, "Which direction?", "Select direction!", list("North", "East", "South", "West", "Centre"))
	if(!direction || !Adjacent(user))
		return
	pixel_x = 0
	pixel_y = 0
	switch(direction)
		if("North")
			pixel_y = 32
		if("East")
			pixel_x = 32
		if("South")
			pixel_y = -32
		if("West")
			pixel_x = -32

/obj/machinery/computer/security/telescreen/entertainment
	name = "entertainment monitor"
	desc = "Чёрт возьми, лучше бы они показывали Paradise TV."
	icon_state = "entertainment_console"
	icon_screen = "entertainment_off"
	light_color = "#FFEEDB"
	light_power_on = LIGHTING_MINIMUM_POWER
	network = list("news")
	layer = 4 //becouse of plasma glass with layer = 3
	circuit = /obj/item/circuitboard/camera/telescreen/entertainment
	interaction_flags_atom = INTERACT_ATOM_UI_INTERACT | INTERACT_ATOM_NO_FINGERPRINT_INTERACT | INTERACT_ATOM_NO_FINGERPRINT_ATTACK_HAND | INTERACT_MACHINE_REQUIRES_SIGHT
	/// Icon utilised when `GLOB.active_entertainment_cameras` list have anything inside.
	var/icon_screen_on = "entertainment"

/obj/machinery/computer/security/telescreen/entertainment/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOB_ATTACKED_RANGED, PROC_REF(on_ranged_attack))
	RegisterSignal(src, COMSIG_MONITOR_CAMERA_SWITCHED, PROC_REF(on_camera_switch))
	RegisterSignals(GLOB.cameranet, list(COMSIG_CAMERANET_CAMERA_ADDED, COMSIG_CAMERANET_CAMERA_REMOVED), PROC_REF(on_cameranet_camera_update))

/obj/machinery/computer/security/telescreen/entertainment/Destroy()
	. = ..()
	UnregisterSignal(src, COMSIG_MOB_ATTACKED_RANGED)
	UnregisterSignal(src, COMSIG_MONITOR_CAMERA_SWITCHED)
	UnregisterSignal(GLOB.cameranet, list(COMSIG_CAMERANET_CAMERA_ADDED, COMSIG_CAMERANET_CAMERA_REMOVED))
	if(active_camera)
		UnregisterSignal(active_camera, COMSIG_MOVABLE_HEAR)

/obj/machinery/computer/security/telescreen/entertainment/proc/on_ranged_attack(datum/source, mob/user, params)
	SIGNAL_HANDLER

	if(stat)
		user.unset_machine()
		return

	INVOKE_ASYNC(src, TYPE_PROC_REF(/datum, ui_interact), user)

/// Signal proc called on camera switch. Used for registering signals to broadcast speech as well
/obj/machinery/computer/security/telescreen/entertainment/proc/on_camera_switch(datum/source, obj/machinery/camera/old_camera)
	SIGNAL_HANDLER

	if(old_camera)
		if(old_camera == active_camera)
			return
		UnregisterSignal(old_camera, COMSIG_MOVABLE_HEAR)

	// Override is true to not over complicate things, since the camera switches on open, while closing sets active_camera to null.
	// Modifying ui_close() to also unregister this signal seems not worth the effort.
	RegisterSignal(active_camera, COMSIG_MOVABLE_HEAR, PROC_REF(on_camera_hear), override = TRUE)

/// Signal proc called on chosen camera hear. Broadcasts heard speech to src
/obj/machinery/computer/security/telescreen/entertainment/proc/on_camera_hear(datum/source, mob/speaker, list/message_pieces)
	SIGNAL_HANDLER

	if(!length(concurrent_users) || !active_camera) // Active camera is null if the ui got closed, most likely.
		UnregisterSignal(source, COMSIG_MOVABLE_HEAR)
		return

	var/msg = "[speaker.name] говор[PLUR_IT_YAT(speaker)]: \"[multilingual_to_message(message_pieces)]\""
	atom_say(msg)

/// Signal proc called of cameranet camera updates
/obj/machinery/computer/security/telescreen/entertainment/proc/on_cameranet_camera_update(datum/source, obj/machinery/camera/cam)
	SIGNAL_HANDLER
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/computer/security/telescreen/entertainment/update_overlays()
	icon_screen = length(GLOB.active_entertainment_cameras) ? icon_screen_on : initial(icon_screen)
	return ..()

/obj/machinery/computer/security/telescreen/entertainment/ui_state(mob/user)
	if(issilicon(user))
		if(isAI(user))
			var/mob/living/silicon/ai/AI = user
			if(!AI.lacks_power() || AI.apc_override)
				return GLOB.always_state

		if(isrobot(user))
			return GLOB.always_state

	else if(ishuman(user))
		if(get_dist(src, user) > 6)
			return GLOB.default_state

		if(!stat)
			return GLOB.range_state

	return GLOB.default_state

/obj/machinery/computer/security/telescreen/singularity
	name = "Singularity Engine Telescreen"
	desc = "Используется для наблюдения за зоной содержания сингулярности."
	network = list("Singularity")
	circuit = /obj/item/circuitboard/camera/telescreen/singularity

/obj/machinery/computer/security/telescreen/nfr
	name = "NFR Engine Telescreen"
	desc = "Используется для наблюдения за активной зоной ядерного реактора."
	network = list("NFR")
	circuit = /obj/item/circuitboard/camera/telescreen/nfr

/obj/machinery/computer/security/telescreen/toxin_chamber
	name = "Toxins Telescreen"
	desc = "Используется для наблюдения за полигоном."
	network = list("Toxins")

/obj/machinery/computer/security/telescreen/test_chamber
	name = "Test Chamber Telescreen"
	desc = "Используется для наблюдения за полигоном."
	network = list("TestChamber")

/obj/machinery/computer/security/telescreen/research
	name = "Research Monitor"
	desc = "С помощью этого монитора Директор Исследований может наблюдать за своими подхалимами из безопасного места."
	network = list("Research","Research Outpost","RD")

/obj/machinery/computer/security/telescreen/prison
	name = "Prison Monitor"
	desc = "Используется для мониторинга помещений тюремного блока."
	network = list("Prison")

/obj/machinery/computer/security/wooden_tv
	name = "security camera monitor"
	desc = "Старый телевизор, подключенный к сети камер станции."
	icon_state = "television"
	icon_keyboard = null
	icon_screen = "detective_tv"
	light_color = "#3848B3"
	light_power_on = 0.5
	network = list("SS13")
	circuit = /obj/item/circuitboard/camera/wooden_tv

/obj/machinery/computer/security/mining
	name = "outpost camera monitor"
	desc = "Используется для доступа к различным камерам на аванпосте."
	icon_keyboard = "mining_key"
	icon_screen = "mining"
	light_color = "#F9BBFC"
	network = list("Mining Outpost")
	circuit = /obj/item/circuitboard/camera/mining

/obj/machinery/computer/security/mining/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/machinery/computer/security/mining/get_ru_names()
	return alist(
		NOMINATIVE = "монитор камер аванпоста",
		GENITIVE = "монитора камер аванпоста",
		DATIVE = "монитору камер аванпоста",
		ACCUSATIVE = "монитор камер аванпоста",
		INSTRUMENTAL = "монитором камер аванпоста",
		PREPOSITIONAL = "мониторе камер аванпоста",
	)

/obj/machinery/computer/security/engineering
	name = "engineering camera monitor"
	desc = "Используется для отслеживания возникающих пожаров и аварий."
	icon_keyboard = "power_key"
	icon_screen = "engie_cams"
	light_color = "#FAC54B"
	network = list("Power Alarms","Atmosphere Alarms","Fire Alarms")
	circuit = /obj/item/circuitboard/camera/engineering

/obj/machinery/computer/security/old_frame
	icon = 'icons/obj/machines/computer3.dmi'
	icon_screen = "sec_oldframe"
	icon_state = "frame-sec"
	icon_keyboard = "kb15"

/obj/machinery/computer/security/old_frame/macintosh
	icon_screen = "sec_oldcomp"
	icon_state = "oldcomp"
	icon_keyboard = null

/obj/machinery/computer/security/mortar
	name = "Mortar Camera Interface"
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	density = FALSE
	idle_power_usage = 0
	active_power_usage = 0
	network = list("mortar")

/obj/machinery/computer/security/mortar/set_broken()
	return

/obj/machinery/computer/security/labor_camp
	name = "labor camp camera console"
	desc = "Используется для слежки за каторжными заключенными."
	network = list("Labor Camp")

/obj/machinery/camera/labor_camp
	network = list("Labor Camp")

#undef DEFAULT_MAP_SIZE
