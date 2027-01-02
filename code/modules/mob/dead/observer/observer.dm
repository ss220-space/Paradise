GLOBAL_LIST_EMPTY(ghost_images)

GLOBAL_VAR_INIT(observer_default_invisibility, INVISIBILITY_OBSERVER)

// Ghost orbit types
#define GHOST_ORBIT_CIRCLE "circle"
#define GHOST_ORBIT_TRIANGLE "triangle"
#define GHOST_ORBIT_HEXAGON "hexagon"
#define GHOST_ORBIT_SQUARE "square"
#define GHOST_ORBIT_PENTAGON "pentagon"

#define GHOST_SELF_APPEARANCE "ghost_selfvision"

/mob/dead/observer
	name = "ghost"
	desc = "Это п-п-п-п-призраааак!" //jinkies!
	icon = 'icons/mob/mob.dmi'
	icon_state = "ghost"
	layer = GHOST_LAYER
	plane = GHOST_PLANE
	stat = DEAD
	movement_type = GROUND|FLYING
	density = FALSE
	alpha = 127
	light_system = NO_LIGHT_SUPPORT
	invisibility = INVISIBILITY_OBSERVER
	pass_flags = PASSEVERYTHING
	hud_type = /datum/hud/ghost
	looting_icon_mode = LOOT_ICON_FLAT_ICON
	shift_to_open_context_menu = FALSE
	can_strip = FALSE
	var/can_reenter_corpse
	var/bootime = FALSE
	var/started_as_observer //This variable is set to 1 when you enter the game as an observer.
							//If you died in the game and are a ghsot - this will remain as null.
							//Note that this is not a reliable way to determine if admins started as observers, since they change mobs a lot.
	universal_speak = TRUE
	var/image/ghostimage = null //this mobs ghost image, for deleting and stuff
	var/ghostvision = TRUE //is the ghost able to see things humans can't?
	var/selfvision = TRUE
	var/seedarkness = TRUE
	var/sightchanged = FALSE
	/// Defines from __DEFINES/hud.dm go here based on which huds the ghost has activated.
	var/list/data_hud_seen = list()
	var/ghost_orbit = GHOST_ORBIT_CIRCLE
	///does the ghost have health scanner mode on? by default it should be off
	var/health_scan = FALSE
	///does the ghost have gas scanner mode on? by default it should be off
	var/gas_scan = FALSE
	///does the ghost have plant scanner mode on? by default it should be off
	var/plant_analyzer = FALSE
	var/datum/orbit_menu/orbit_menu
	var/datum/spawners_menu/spawners_menu
	/// The mini-games window, created on first open; deletes itself with the ghost
	var/datum/minigames_explorer/minigames_explorer
	var/mob/living/do_observe_target = null

/mob/dead/observer/Initialize(mapload, flags = 1)
	set_invisibility(GLOB.observer_default_invisibility)

	add_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS|SEE_SELF)
	set_invis_see(SEE_INVISIBLE_OBSERVER_AI_EYE)
	ADD_TRAIT(src, TRAIT_CULT_VEIL_SIGHT, INNATE_TRAIT)

	ASSIGN_GAME_VERB(src, /mob/dead/observer, dead_tele)
	ASSIGN_GAME_VERB(src, /mob/dead/observer, open_spawners_menu)
	ASSIGN_GAME_VERB(src, /mob/dead/observer, open_minigames_menu)

	// Our new boo spell.
	AddSpell(new /datum/action/cooldown/spell/pointed/Boo)

	can_reenter_corpse = flags & GHOST_CAN_REENTER
	started_as_observer = flags & GHOST_IS_OBSERVER

	set_stat(DEAD)

	var/turf/location
	var/mob/body = loc
	if(ismob(body))
		location = get_turf(body)				//Where is the body located?

		var/mutable_appearance/MA = copy_appearance(body)
		if(body.mind && body.mind.name)
			MA.name = body.mind.name
		else if(body.real_name)
			MA.name = body.real_name
		else
			if(gender == MALE)
				MA.name = capitalize(pick(GLOB.first_names_male)) + " " + capitalize(pick(GLOB.last_names_male))
			else
				MA.name = capitalize(pick(GLOB.first_names_female)) + " " + capitalize(pick(GLOB.last_names_female))

		mind = body.mind	//we don't transfer the mind but we keep a reference to it.
		appearance = MA

	ghostimage = image(icon = icon, loc = src, icon_state = icon_state)
	ghostimage.overlays = overlays
	ghostimage.dir = dir
	ghostimage.appearance_flags |= KEEP_TOGETHER
	ghostimage.alpha = alpha
	underlays.Cut() //Save no underlay lighting on mob
	appearance_flags |= KEEP_TOGETHER
	GLOB.ghost_images |= ghostimage
	updateallghostimages()
	if(!location)
		location = pick(GLOB.latejoin)			//Safety in case we cannot find the body's position

	if(!name)							//To prevent nameless ghosts
		name = capitalize(pick(GLOB.first_names_male)) + " " + capitalize(pick(GLOB.last_names_male))
	real_name = name

	//starts ghosts off with all HUDs.
	toggle_all_huds_on(ismob(body) ? body : usr)
	RegisterSignal(src, COMSIG_MOB_HUD_CREATED, PROC_REF(set_ghost_darkness_level)) //something something don't call this until we have a HUD
	ADD_TRAIT(src, TRAIT_HEAR_THROUGH_DARKNESS, UNIQUE_TRAIT_SOURCE(src))

	for(var/datum/atom_hud/alternate_appearance/alt_hud as anything in GLOB.active_alternate_appearances)
		alt_hud.apply_to_new_mob(src)

	loc = location
	. = ..()
	abstract_move(location) //let ghost initialize properly, then off to spawn point

/// Observers cannot use the strip menu.
/mob/dead/observer/can_strip()
	return FALSE

/mob/dead/observer/Destroy()
	handle_when_autoobserve_move()
	toggle_all_huds_off()
	remove_the_hud(THOUGHTS_HUD)
	UnregisterSignal(src, COMSIG_MOB_HUD_CREATED)
	UNASSIGN_GAME_VERB(src, /mob/dead/observer, dead_tele)
	UNASSIGN_GAME_VERB(src, /mob/dead/observer, open_spawners_menu)
	UNASSIGN_GAME_VERB(src, /mob/dead/observer, open_minigames_menu)
	if(ghostimage)
		GLOB.ghost_images -= ghostimage
		ghostimage.loc = null
		QDEL_NULL(ghostimage)
		updateallghostimages()
	if(orbit_menu)
		SStgui.close_uis(orbit_menu)
		QDEL_NULL(orbit_menu)
	remove_from_respawnable_list()
	return ..()

/mob/dead/observer/examine(mob/user)
	. = ..()
	if(!invisibility)
		. += span_notice("Это кажется крайне очевидным.")

/mob/dead/observer/proc/set_ghost_darkness_level()
	if(!client)
		return
	UnregisterSignal(src, COMSIG_MOB_HUD_CREATED)
	lighting_alpha = client.prefs.ghost_darkness_level //Remembers ghost lighting pref
	update_sight()

/mob/dead/observer/proc/cleanup_observe()
	client?.perspective = initial(client.perspective)
	set_sight(SEE_TURFS | SEE_MOBS | SEE_OBJS | SEE_SELF)
	if(do_observe_target)
		hide_other_mob_action_buttons(do_observe_target)

// This seems stupid, but it's the easiest way to avoid absolutely ridiculous shit from happening
// Copying an appearance directly from a mob includes it's verb list, it's invisibility, it's alpha, and it's density
// You might recognize these things as "fucking ridiculous to put in an appearance"
// You'd be right, but that's fucking BYOND for you.
/mob/dead/observer/proc/copy_appearance(mutable_appearance/COPY)
	var/mutable_appearance/MA = new(src)

	MA.appearance_flags = COPY.appearance_flags
	MA.blend_mode = COPY.blend_mode
	MA.color = COPY.color
	MA.dir = COPY.dir
	MA.icon = COPY.icon
	MA.icon_state = COPY.icon_state
	MA.layer = COPY.layer
	MA.maptext = COPY.maptext
	MA.maptext_width = COPY.maptext_width
	MA.maptext_height = COPY.maptext_height
	MA.maptext_x = COPY.maptext_x
	MA.maptext_y = COPY.maptext_y
	MA.mouse_opacity = COPY.mouse_opacity
	MA.overlays = COPY.overlays
	if(!isicon(MA.icon) && !LAZYLEN(MA.overlays)) // Gibbing/dusting/melting removes the icon before ghostize()ing the mob, so we need to account for that
		MA.icon = initial(icon)
		MA.icon_state = initial(icon_state)
	MA.underlays = COPY.underlays
	MA.layer = GHOST_LAYER
	MA.plane = GAME_PLANE
	. = MA

/*
Transfer_mind is there to check if mob is being deleted/not going to have a body.
Works together with spawning an observer, noted above.
*/
/mob/dead/proc/assess_targets(list/target_list, mob/dead/observer/U)
	var/client/C = U.client
	for(var/mob/living/carbon/human/target in target_list)
		C.images += target.hud_list[SPECIALROLE_HUD]
	for(var/mob/living/silicon/target in target_list)
		C.images += target.hud_list[SPECIALROLE_HUD]
	return 1

/// Offers mob a choice to ghostize.
/mob/proc/offer_ghostize()
	if(QDELETED(src))
		return
	var/choice = tgui_alert(src, "Хотите ли вы выйти в режим наблюдателя? Вы сможете вернуться в тело в любой момент.", "Выход в призраки", list("Да", "Нет"))
	if(choice == "Да")
		ghostize()

/mob/proc/ghostize(flags = GHOST_CAN_REENTER)
	if(!key)
		return

	if(GLOB.non_respawnable_keys[ckey])
		flags &= ~GHOST_CAN_REENTER

	var/mob/dead/observer/ghost = new(src, flags)	//Transfer safety to observer spawning proc.
	if(client)
		client.mouse_override_icon = initial(client.mouse_pointer_icon)
		update_mouse_pointer()

	var/recordable_time = world.time
	var/mob/living/former_mob = ghost.mind?.current
	if(isliving(former_mob))
		recordable_time = former_mob.timeofdeath

	ghost.timeofdeath = recordable_time
	ghost.persistent_client?.time_of_death = recordable_time
	remove_from_respawnable_list()

	if(ghost.can_reenter_corpse)
		ghost.add_to_respawnable_list()
	else
		GLOB.non_respawnable_keys[ckey] = 1

	ghost.possess_by_player(key)
	ghost.client?.init_verbs()
	SEND_SIGNAL(src, COMSIG_MOB_GHOSTIZE, ghost)
	return ghost

/mob/proc/ManualFollow(atom/movable/target)
	if(!target)
		return FALSE

	if(!isobserver(src)) // parent calls
		var/mob/dead/observer/observer = ghostize()

		if(!observer)
			return FALSE

		observer.ManualFollow(target)

	return TRUE

/*
This is the proc mobs get to turn into a ghost. Forked from ghostize due to compatibility issues.
*/
GAME_VERB_DESC(/mob/living, ghost, "Призрак", "Relinquish your life and enter the land of the dead.", VERB_CATEGORY_OOC)

	var/warningmsg = null
	var/obj/machinery/cryopod/P = istype(loc, /obj/machinery/cryopod) && loc

	if(frozen)
		to_chat(src, span_warning("Вы не можете сделать этого, пока находитесь под действием админфриза."))
		message_admins("[key_name_admin(src)] tried to ghost while admin frozen")
		return

	if(P)
		if(TOO_EARLY_TO_GHOST)
			warningmsg = "Слишком рано для вхождения в криокамеру."
	else if(suiciding && TOO_EARLY_TO_GHOST)
		warningmsg = "Вы совершили самоубийство в раунде слишком рано."
	else if(stat != DEAD)
		warningmsg = "Вы живы."
		if(isrobot(src))
			var/mob/living/silicon/robot/robot = src
			if(robot.mainframe)
				var/mob/living/silicon/ai/AI = robot.mainframe
				robot.evacuate_ai(DANGER_LVL_NONE)
				AI.view_core()
				to_chat(AI, span_warningbig("Для выгрузки вам нужно находиться в своем ядре."))
				to_chat(AI, span_warningbig("Используйте команду \"Выгрузить ядро ИИ\" в категории \"OOC\" для этого."))
		if(isAI(src))
			warningmsg = "Вы живой ИИ! Вам, вероятно, следует использовать \"OOC\" -> \"Выгрузить ядро ИИ\"."
	else if(GLOB.non_respawnable_keys[ckey])
		warningmsg = "Вы потеряли право на возрождение."

	if(warningmsg)
		var/response
		var/alertmsg = "Вы уверены, что хотите стать призраком?\n([warningmsg]. Если вы станете призраком сейчас, вы, вероятно, не сможете вернуться в раунд! Вы не сможете передумать, так что выбирайте с умом!)"
		response = tgui_alert(src, alertmsg, "Призрак", list("Остаться в теле", "Стать призраком"))
		if(response != "Стать призраком")
			return

	if(stat == CONSCIOUS)
		if(!is_admin_level(z))
			player_ghosted = 1
		if(mind?.special_role)
			message_admins("[key_name_admin(src)] has ghosted while alive, with special_role: [mind.special_role]")

	if(warningmsg)
		// Not respawnable
		var/mob/dead/observer/ghost = ghostize(0)	// 0 parameter stops them re-entering their body
		ghost?.timeofdeath = world.time	// Because the living mob won't have a time of death and we want the respawn timer to work properly.
	else
		// Respawnable
		ghostize(1)

	// If mob in cryopod, despawn mob
	if(P)
		if(!P.control_computer)
			P.find_control_computer(urgent=1)
		if(P.control_computer)
			P.despawn_occupant()
	return

// Ghosts have no momentum, being massless ectoplasm
/mob/dead/observer/Process_Spacemove(movement_dir = NONE, continuous_move = FALSE)
	return TRUE

/// Moves the ghost to `newloc`, or one tile towards `direct` without one, through anything on the way.
/// A ghost can step every tick, so by default it glides the whole tile within one tick.
/mob/dead/observer/Move(atom/newloc, direct = NONE, glide_size_override = MAX_GLIDE_SIZE, update_dir = TRUE)
	// only update dir if we actually need it, so overlays won't spin on base sprites that don't have directions of their own
	if(update_dir)
		setDir(direct)
		ghostimage.setDir(dir)

	if(glide_size_override && glide_size_override != glide_size)
		set_glide_size(glide_size_override)

	if(newloc)
		abstract_move(newloc)
	else
		var/turf/destination = get_turf(src)

		if((direct & NORTH) && y < world.maxy)
			destination = get_step(destination, NORTH)

		else if((direct & SOUTH) && y > 1)
			destination = get_step(destination, SOUTH)

		if((direct & EAST) && x < world.maxx)
			destination = get_step(destination, EAST)

		else if((direct & WEST) && x > 1)
			destination = get_step(destination, WEST)

		abstract_move(destination)//Get out of closets and such as a ghost

/mob/dead/observer/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	status_tab_data[++status_tab_data.len] = list("Возрождение:", "[(src in GLOB.respawnable_list) ? "Возможно" : "Невозможно"]")

/mob/dead/observer/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	var/area/new_area = get_area(src)
	if(new_area != ambience_tracked_area)
		update_ambience_area(new_area)

GAME_VERB(/mob/dead/observer, reenter_corpse, "Вернуться в тело", VERB_CATEGORY_GHOST)
	if(!client)
		return FALSE
	if(!mind || QDELETED(mind.current))
		to_chat(src, span_warning("У вас нет тела."))
		return FALSE
	if(!can_reenter_corpse)
		to_chat(src, span_warning("Вы не можете вернуться в своё тело."))
		return FALSE
	if(mind.current.key && copytext(mind.current.key,1,2)!="@")	//makes sure we don't accidentally kick any clients
		to_chat(usr, span_warning("Другое сознание находится в вашем теле... Оно сопротивляется вам."))
		return FALSE

	client.view_size.resetToDefault()//Let's reset so people can't become allseeing gods

	mind.current.possess_by_player(key)

	SEND_SIGNAL(mind.current, COMSIG_LIVING_REENTERED_BODY)

	return TRUE

/mob/dead/observer/proc/notify_cloning(message, sound, atom/source)
	if(message)
		to_chat(src, span_ghostalert("[message]"))
		if(source)
			var/atom/movable/screen/alert/A = throw_alert("[source.UID()]_notify_cloning", /atom/movable/screen/alert/notify_cloning)
			if(A)
				if(client?.prefs && client.prefs.UI_style)
					A.icon = ui_style2icon(client.prefs.UI_style)
				A.desc = message
				var/old_layer = source.layer
				var/old_plane = source.plane
				source.layer = FLOAT_LAYER
				source.plane = FLOAT_PLANE
				A.add_overlay(source)
				source.layer = old_layer
				source.plane = old_plane
	to_chat(src, span_ghostalert("<a href='byond://?src=[UID()];reenter=1>(Нажмите, чтобы вернуться)</a>"))
	if(sound)
		SEND_SOUND(src, sound(sound))

/mob/dead/observer/proc/show_me_the_hud(hud_index)
	var/datum/atom_hud/H = GLOB.huds[hud_index]
	H.show_to(src)
	data_hud_seen |= hud_index

/mob/dead/observer/proc/remove_the_hud(hud_index) //remove old huds
	var/datum/atom_hud/H = GLOB.huds[hud_index]
	data_hud_seen -= hud_index
	H.hide_from(src)

GAME_VERB(/mob/dead/observer, open_hud_panel, "HUD призраков", VERB_CATEGORY_GHOST)
	if(!client)
		return
	GLOB.ghost_hud_panel.ui_interact(src)

/mob/dead/observer/proc/toggle_all_huds_on(mob/user)
	show_me_the_hud(THOUGHTS_HUD)
	show_me_the_hud(DATA_HUD_DIAGNOSTIC)
	show_me_the_hud(DATA_HUD_DIAGNOSTIC_ADVANCED)
	show_me_the_hud(DATA_HUD_SECURITY_ADVANCED)
	show_me_the_hud(DATA_HUD_MEDICAL_ADVANCED)
	if(!check_rights((R_ADMIN | R_MOD), FALSE, user))
		return
	antagHUD = TRUE
	for(var/hud_key, hud_type in GLOB.huds)
		astype(hud_type, /datum/atom_hud/antag)?.show_to(src)

/**
 * Toggles off all HUDs for the ghost player.
 */
/mob/dead/observer/proc/toggle_all_huds_off()
	remove_the_hud(THOUGHTS_HUD)
	remove_the_hud(DATA_HUD_DIAGNOSTIC)
	remove_the_hud(DATA_HUD_DIAGNOSTIC_ADVANCED)
	remove_the_hud(DATA_HUD_SECURITY_ADVANCED)
	remove_the_hud(DATA_HUD_MEDICAL_ADVANCED)
	antagHUD = FALSE
	for(var/hud_key, hud_type in GLOB.huds)
		astype(hud_type, /datum/atom_hud/antag)?.hide_from(src)

GAME_VERB_DESC(/mob/dead/observer, set_dnr, "Запретить реанимацию", "Предотвращает возрождение вашего персонажа.", VERB_CATEGORY_GHOST)

	if(!isobserver(src)) // Somehow
		return

	if(!can_reenter_corpse)
		to_chat(src, span_warning("У вас уже стоит DNR!"))
		return

	if(!mind || QDELETED(mind.current))
		to_chat(src, span_warning("У вас нету тела."))
		return

	if(mind.current.stat != DEAD)
		to_chat(src, span_warning("Твое тело все ещё живо!"))
		return

	if(tgui_alert(src, "Если вы включите это, ваше тело не смогут больше возродить до конца раунда.", "Вы уверены?", list("Да", "Нет")) != "Да")
		return

	apply_dnr()
	to_chat(src, span_boldnotice("Do Not Revive статус включён."))

/mob/dead/observer/proc/apply_dnr()
	can_reenter_corpse = FALSE

	if(!QDELETED(mind.current)) // Could change while they're choosing
		mind.current.med_hud_set_status()

	SEND_SIGNAL(mind.current, COMSIG_LIVING_SET_DNR)

GAME_VERB_PROC_DESC(/mob/dead/observer, dead_tele, "Телепорт к зоне", "Teleport to a location", VERB_CATEGORY_GHOST)

	if(!isobserver(usr))
		to_chat(usr, "Не сейчас, вы же не мертвы!")
		return
	var/target = tgui_input_list(usr, "Зона для телепортации", "Телепортироваться в локацию", SSmapping.ghostteleportlocs)
	if(!target)
		return
	var/area/A = SSmapping.ghostteleportlocs[target]
	teleport(A)

/mob/dead/observer/proc/teleport(area/A)
	if(!A || !isobserver(usr))
		return

	var/list/turfs = list()
	for(var/turf/T in get_area_turfs(A.type))
		turfs += T

	if(!length(turfs))
		to_chat(src, span_warning("Некуда прыгать!"))
		return
	forceMove(pick(turfs))
	update_parallax_contents()

GAME_VERB_DESC(/mob/dead/observer, follow, "Следовать за", "Follow and orbit a mob.", VERB_CATEGORY_GHOST)

	if(!orbit_menu)
		orbit_menu = new(src)

	orbit_menu.ui_interact(src)

// TODO: Remove this verb when "True-Observing" be merged.
GAME_VERB_DESC(/mob/dead/observer, toggle_sight_view, "Видимость стен", "Переключает вашу возможность видеть сквозь стены.", VERB_CATEGORY_GHOST)

	sightchanged = !sightchanged

	if(sightchanged)
		if(orbiting && ismob(orbiting))
			var/mob/living/new_sight = orbiting
			set_sight(new_sight.client? new_sight.sight : set_sight(NONE))
		else
			set_sight(null)
	else
		set_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS|SEE_SELF)

// This is the ghost's follow verb with an argument
/mob/dead/observer/ManualFollow(atom/movable/target)
	. = ..()

	if(!.)
		return

	if(!get_turf(target))
		return

	if(target != src)
		if(orbiting && orbiting == target)
			return

		var/orbitsize = (target.get_cached_width() + target.get_cached_height()) * 0.5

		if(orbitsize == 0)
			orbitsize = 40

		orbitsize -= (orbitsize / ICON_SIZE_ALL) * (ICON_SIZE_ALL * 0.25)

		var/rot_seg

		switch(ghost_orbit)
			if(GHOST_ORBIT_TRIANGLE)
				rot_seg = 3
			if(GHOST_ORBIT_SQUARE)
				rot_seg = 4
			if(GHOST_ORBIT_PENTAGON)
				rot_seg = 5
			if(GHOST_ORBIT_HEXAGON)
				rot_seg = 6
			else //Circular
				rot_seg = 36 //360/10 bby, smooth enough aproximation of a circle

		to_chat(src, span_notice("Вы следуете за [target.declent_ru(INSTRUMENTAL)]"))
		orbit(target, orbitsize, FALSE, 20, rot_seg)

/mob/dead/observer/orbit(atom/A, radius, clockwise, rotation_speed, rotation_segments, pre_rotation, lockinorbit, forceMove)
	setDir(SOUTH)//reset dir so the right directional sprites show up
	return ..()

GAME_VERB_DESC(/mob/dead/observer, jumptomob, "Телепорт к существу", "Teleport to a mob", VERB_CATEGORY_GHOST) //Moves the ghost instead of just changing the ghosts's eye -Nodrak
	if(!isobserver(usr)) //Make sure they're an observer!
		return

	var/target = tgui_input_list(src, "Существо для телепортации", "Телепортироваться к существу", GLOB.mob_living_list)
	if(isnull(target) || !isobserver(usr))
		return

	var/turf/destination_turf = get_turf(target) // Turf of the destination mob
	if(isturf(destination_turf))
		abstract_move(destination_turf)
	else
		to_chat(src, "Это существо не находится в игровом мире.")

/mob/dead/observer/memory()
	to_chat(src, span_warning("Вы мертвы! У вас нет разума для хранения воспоминаний!"))

/mob/dead/observer/add_memory()
	to_chat(src, span_warning("Вы мертвы! У вас нет разума для хранения воспоминаний!"))

GAME_VERB_DESC(/mob/dead/observer, toggle_health_scan, "Анализ здоровья", "Toggles whether you health-scan living beings on click", VERB_CATEGORY_GHOST)

	if(health_scan) //remove old huds
		to_chat(src, span_notice("Сканирование здоровья отключено."))
		health_scan = FALSE
	else
		to_chat(src, span_notice("Сканирование здоровья включено. Кликните на существо для анализа."))
		health_scan = TRUE

GAME_VERB_DESC(/mob/dead/observer, toggle_gas_scan, "Анализ атмосферы", "Toggles whether you analyze gas contents on click", VERB_CATEGORY_GHOST)

	if(gas_scan)
		to_chat(src, span_notice("Сканирование газов отключено."))
		gas_scan = FALSE
	else
		to_chat(src, span_notice("Сканирование газов включено. Кликните на тайл для анализа."))
		gas_scan = TRUE

GAME_VERB_DESC(/mob/dead/observer, toggle_plant_anaylzer, "Анализ растений", "Toggles wether you can anaylze plants and seeds on click", VERB_CATEGORY_GHOST)

	if(plant_analyzer)
		to_chat(src, span_notice("Анализатор растений отключён."))
		plant_analyzer = FALSE
	else
		to_chat(src, span_notice("Анализатор растений включён. Кликните на растение или семя для анализа."))
		plant_analyzer = TRUE

GAME_VERB(/mob/dead/observer, view_manifest, "Манифест экипажа", VERB_CATEGORY_GHOST)
	GLOB.generic_crew_manifest.ui_interact(usr)

//this is called when a ghost is drag clicked to something.
/mob/dead/observer/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(!isobserver(user) || !user?.client?.holder || !over_object)
		return

	user.client.holder.cmd_ghost_drag(src, over_object)

/**
 * Generates follow links for ghosts to track specific atoms, with special handling for AIs and observer mobs
 *
 * Arguments:
 * * target - The atom to create a follow link for
 * * ghost - The ghost mob that will use the follow link
 */
/proc/ghost_follow_link(atom/target, atom/ghost)
	if(!istype(target) || !istype(ghost))
		return

	if(isAI(target)) // AI core/eye follow links
		var/mob/living/silicon/ai/ai = target
		. = FOLLOW_LINK_WITH_DISPLAY(ghost, ai, "ЯДРО")
		if(ai.client && ai.eyeobj) // No point following clientless AI eyes
			. += "|[FOLLOW_LINK_WITH_DISPLAY(ghost, ai.eyeobj, "ОКО")]"
		return

	else if(isobserver(target))
		var/mob/dead/observer/observer = target
		. = FOLLOW_LINK_WITH_DISPLAY(ghost, target, "СЛЕД")
		if(observer.mind && observer.mind.current)
			. += "|[FOLLOW_LINK_WITH_DISPLAY(ghost, observer.mind.current, "ТЕЛО")]"
		return
	else
		return FOLLOW_LINK_WITH_DISPLAY(ghost, target, "СЛЕД")

//BEGIN TELEPORT HREF CODE
/mob/dead/observer/Topic(href, href_list)
	if(usr != src)
		return

	if(href_list["track"])
		var/atom/target = locateUID(href_list["track"])
		if(target)
			ManualFollow(target)

	if(href_list["follow"])
		var/atom/target = locateUID(href_list["follow"])
		if(target)
			ManualFollow(target)

	if(href_list["jump"])
		var/mob/target = locateUID(href_list["jump"])
		var/mob/A = usr
		to_chat(A, "Телепорт к [target]...")
		//var/mob/living/silicon/ai/A = locateUID(href_list["track2"])
		if(target && target != usr)
			spawn(0)
				var/turf/pos = get_turf(A)
				var/turf/T = get_turf(target)
				if(T != pos)
					if(!T)
						return
					if(!client)
						return
					forceMove(T)

	if(href_list["reenter"])
		reenter_corpse()

	..()
//END TELEPORT HREF CODE

/mob/dead/observer/proc/do_observe(mob/mob_eye)
	if(isnewplayer(mob_eye))
		stack_trace("/mob/dead/new_player: [mob_eye] is being observed by [key_name(src)]. This should never happen and has been blocked.")
		message_admins("[ADMIN_LOOKUPFLW(src)] attempted to observe someone in the lobby: [ADMIN_LOOKUPFLW(mob_eye)]. This should not be possible and has been blocked.")
		return

	// Проверка типа и существования моба для наблюдения
	if(!client || !mob_eye || !istype(mob_eye) || isobserver(mob_eye))
		cleanup_observe()
		return

	// Ограничение видимости для админских зон
	if(is_admin_level(mob_eye.z) && !client?.holder)
		set_sight(NONE)

	// Проверка наличия HUD у моба
	if(!mob_eye.hud_used)
		return

	// Регистрация сигналов и установка параметров наблюдения
	RegisterSignal(src, COMSIG_ORBITER_ORBIT_STOP, PROC_REF(handle_when_autoobserve_move), TRUE)
	RegisterSignal(mob_eye, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(handle_when_autoobserve_sight_updated), TRUE)

	client.set_eye(mob_eye)
	sight = mob_eye.sight
	lighting_alpha = mob_eye.lighting_alpha
	update_sight()

	client.clear_screen()
	LAZYOR(mob_eye.inventory_observers, src)
	mob_eye.hud_used.show_hud(mob_eye.hud_used.hud_version, src)

	do_observe_target = mob_eye
	ADD_TRAIT(src, TRAIT_OBSERVING_INVENTORY, UNIQUE_TRAIT_SOURCE(src))

/mob/dead/observer/proc/handle_when_autoobserve_move()
	SIGNAL_HANDLER

	reset_perspective()
	cleanup_observe()

	if(active_storage && LAZYIN(active_storage.inventory_observer_viewers, src))
		active_storage.hide_contents(src, TRUE)

	hud_used?.plane_master_controllers[PLANE_MASTERS_GAME].remove_filter("eye_blur")
	lighting_alpha = client?.prefs.ghost_darkness_level
	update_sight()

	if(do_observe_target)
		LAZYREMOVE(do_observe_target.inventory_observers, src)

	clear_fullscreens()

	if(client)
		UnregisterSignal(src, COMSIG_ORBITER_ORBIT_STOP)
		if(do_observe_target)
			UnregisterSignal(do_observe_target, COMSIG_MOB_UPDATE_SIGHT)

	do_observe_target = null
	REMOVE_TRAIT(src, TRAIT_OBSERVING_INVENTORY, UNIQUE_TRAIT_SOURCE(src))
	hud_used?.show_hud(hud_used?.hud_version, src)

/mob/dead/observer/proc/handle_when_autoobserve_sight_updated()
	SIGNAL_HANDLER

	if(!orbiting || !client)
		return

	// idk why, but we need to hold '?' here, else this runtimes sometimes
	sight = do_observe_target?.sight
	lighting_alpha = do_observe_target?.lighting_alpha
	update_sight()

GAME_VERB_DESC(/mob/dead/observer, toggle_ghostsee, "Видимость призраков", "Toggles your ability to see things only ghosts can see, like other ghosts", VERB_CATEGORY_GHOST)

	ghostvision = !(ghostvision)
	update_sight()
	to_chat(usr, span_notice("Видимость призраков [(ghostvision?"включена":"отключена")]."))

GAME_VERB_DESC(/mob/dead/observer, toggle_selfsee, "Видимость себя", "Toggles your ability to see your own ghost. Other ghosts still see you", VERB_CATEGORY_GHOST)

	selfvision = !selfvision
	update_selfvision()
	to_chat(usr, span_notice("Видимость себя [(selfvision ? "включена" : "отключена")]."))

/mob/dead/observer/proc/update_selfvision()
	if(selfvision)
		remove_alt_appearance(GHOST_SELF_APPEARANCE)
		return

	var/image/hidden_self = image(icon = icon, loc = src)
	hidden_self.override = TRUE
	hidden_self.alpha = 0
	add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/one_person, GHOST_SELF_APPEARANCE, hidden_self, AA_TARGET_SEE_APPEARANCE, src)

GAME_VERB_DESC(/mob/dead/observer, pick_darkness, "Освещённость", "Choose how much darkness you want to see.", VERB_CATEGORY_GHOST)

	var/list/ghost_darkness_levels = list(
		"Стандартное освещение" = LIGHTING_PLANE_ALPHA_VISIBLE,
		"Темнее" = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE,
		"Ярче" = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE,
		"Полное освещение" = LIGHTING_PLANE_ALPHA_INVISIBLE,
	)
	var/desired_dark = tgui_input_list(usr, "Выберите, на сколько хорошо вы хотите видеть", "Выбор освещения", ghost_darkness_levels)
	if(isnull(desired_dark))
		return
	if(!client)
		return
	client.prefs.ghost_darkness_level = ghost_darkness_levels[desired_dark]
	client.prefs.save_preferences(src)
	lighting_alpha = client.prefs.ghost_darkness_level
	update_sight()

/mob/dead/observer/update_sight()
	if(!ghostvision)
		set_invis_see(SEE_INVISIBLE_LIVING)
	else
		set_invis_see(SEE_INVISIBLE_OBSERVER)

	updateghostimages()
	. = ..()

/mob/dead/observer/proc/updateghostsight()
	if(!seedarkness)
		set_invis_see(SEE_INVISIBLE_OBSERVER_NOLIGHTING)
	else
		set_invis_see(SEE_INVISIBLE_OBSERVER)
		if(!ghostvision)
			set_invis_see(SEE_INVISIBLE_LIVING)

	updateghostimages()

/proc/updateallghostimages()
	for(var/mob/dead/observer/O in GLOB.player_list)
		O.updateghostimages()

/mob/dead/observer/proc/updateghostimages()
	if(!client)
		return
	if(seedarkness || !ghostvision)
		client.images -= GLOB.ghost_images
	else
		//add images for the 60inv things ghosts can normally see when darkness is enabled so they can see them now
		client.images |= GLOB.ghost_images
		if(ghostimage)
			client.images -= ghostimage //remove ourself

/mob/proc/can_admin_interact()
	return FALSE

/mob/proc/can_advanced_admin_interact()
	return FALSE

/mob/dead/observer/can_admin_interact()
	return check_rights(R_ADMIN, FALSE, src)

/mob/dead/observer/can_advanced_admin_interact()
	if(!can_admin_interact())
		return FALSE

	if(client?.advanced_admin_interaction)
		return TRUE

	return FALSE

/**
 * Handles the pointing action for observer mobs, notifying nearby mobs and adding a follow link for invisible ghosts
 *
 * This is a mob verb instead of atom for performance reasons.
 * See /mob/verb/examinate() in mob.dm for more info.
 * Overriden here and in /mob/living for different point span classes and sanity checks.
 *
 * Arguments:
 * * target - The atom that the observer is pointing at
 */
/mob/dead/observer/run_pointed(atom/target)
	if(!..())
		return FALSE

	for(var/mob/current_mob in range(7, src))
		if(current_mob.see_invisible < invisibility)
			continue // can't view the invisible

		var/follow_button
		if(invisibility) // Only show the button if the ghost is not visible to the living
			follow_button = "([ghost_follow_link(target, current_mob)])" // Ghost needs to be link clicker, otherwise it breaks
		var/follow_text = follow_button ? "[follow_button] " : ""
		current_mob.show_message(span_deadsay("<b>[src]</b> указыва[PLUR_ET_YUT(src)] на [follow_text][target.declent_ru(ACCUSATIVE)]."), EMOTE_VISIBLE)
		add_deadchat_logs(src, "point to [key_name(target)] [COORD(target)]")

	return TRUE

/mob/dead/observer/proc/incarnate_ghost(use_old_mind = FALSE)
	if(!client)
		return

	var/mob/living/carbon/human/new_char = new(get_turf(src))
	client.prefs.copy_to(new_char)
	if(mind && use_old_mind)
		mind.active = TRUE
		mind.transfer_to(new_char)
	else
		new_char.possess_by_player(key)

	return new_char

/mob/dead/observer/can_perform_action(atom/movable/target, action_bitflags)
	return can_advanced_admin_interact()

/mob/dead/observer/is_literate()
	return TRUE

/mob/dead/observer/proc/set_invisibility(value)
	invisibility = value
	if(!value)
		set_light_range(1)
		set_light_power(2)
	else
		set_light_on(FALSE)

/mob/dead/observer/vv_edit_var(var_name, var_value)
	switch(var_name)
		if(NAMEOF(src, invisibility))
			set_invisibility(var_value)	// updates light
			. = TRUE

	if(!isnull(.))
		datum_flags |= DF_VAR_EDITED
		return .

	return ..()

/proc/set_observer_default_invisibility(amount, message=null)
	for(var/mob/dead/observer/G in GLOB.player_list)
		G.set_invisibility(amount)
		if(message)
			to_chat(G, message)
	GLOB.observer_default_invisibility = amount

GAME_VERB_PROC_DESC(/mob/dead/observer, open_spawners_menu, "Роли призраков", "See all currently available ghost spawners", VERB_CATEGORY_GHOST)

	if(!spawners_menu)
		spawners_menu = new(src)
	spawners_menu.ui_interact(src)

GAME_VERB_PROC_DESC(/mob/dead/observer, open_minigames_menu, "Мини-игры", "See all currently available mini games", VERB_CATEGORY_GHOST)

	if(!minigames_explorer)
		minigames_explorer = new(src)
	minigames_explorer.ui_interact(src)

/mob/dead/observer/AltClickSecondaryOn(atom/target)
	if(client && check_rights_for(client, R_DEBUG))
		client.toggle_tag_datum(src)

/mob/dead/observer/can_see_reagents()
	return TRUE

#undef GHOST_ORBIT_CIRCLE
#undef GHOST_ORBIT_TRIANGLE
#undef GHOST_ORBIT_HEXAGON
#undef GHOST_ORBIT_SQUARE
#undef GHOST_ORBIT_PENTAGON
#undef GHOST_SELF_APPEARANCE

GAME_VERB_HIDDEN(/mob/dead/observer, add_view_range, "Add View Range")
	VERB_ARG(input, VERB_ARG_TYPE_NUM, VERB_ARG_SOURCE_INPUT)
	/*
	if(SSlag_switch.measures[DISABLE_GHOST_ZOOM_TRAY] && !client?.holder)
		to_chat(usr, span_notice("That verb is currently globally disabled."))
		return
	*/
	var/max_view = client.prefs.unlock_content ? GHOST_MAX_VIEW_RANGE_MEMBER : GHOST_MAX_VIEW_RANGE_DEFAULT
	if(input)
		client.rescale_view(input, 0, ((max_view * 2) + 1) - 15)

/mob/dead/observer/can_read(atom/viewed_atom, reading_check_flags, silent)
	return TRUE // we want to bypass all the checks
