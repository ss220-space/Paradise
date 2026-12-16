/mob/living/silicon/ai/proc/InvalidTurf(turf/T as turf)
	if(!T)
		return 1
	if(!is_level_reachable(T.z))
		return 1
	return 0

/mob/living/silicon/ai/proc/get_camera_list()

	track.cameras.Cut()

	if(src.stat == 2)
		return

	var/list/L = list()
	for(var/obj/machinery/camera/C in GLOB.cameranet.cameras)
		L.Add(C)

	camera_sort(L)

	var/list/T = list()

	for(var/obj/machinery/camera/C in L)
		if(!C.can_AI_see(src))
			continue

		T[text("[][]", C.c_tag, (C.can_use() ? null : " (Deactivated)"))] = C

	track.cameras = T
	return T

GAME_VERB_PROC(/mob/living/silicon/ai, ai_camera_list, "Список камер", VERB_CATEGORY_AICOMMANDS)

	var/camera = tgui_input_list(src, "Выберите камеру", "Выбор камеры", get_camera_list())

	if(src.stat == 2)
		to_chat(src, "You can't list the cameras because you are dead!")
		return

	if(!camera || camera == "Cancel")
		return 0

	var/obj/machinery/camera/C = track.cameras[camera]
	src.eyeobj.setLoc(C)

	return

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_store_location, "Сохранить позицию", "Stores your current camera location by the given name", VERB_CATEGORY_AICOMMANDS)

	VERB_ARG(loc, VERB_ARG_TYPE_TEXT, VERB_ARG_SOURCE_INPUT)

	loc = sanitize(copytext_char(loc, 1, MAX_MESSAGE_LEN))
	if(!loc)
		to_chat(src, span_warning("Must supply a location name"))
		return

	if(length(stored_locations) >= max_locations)
		to_chat(src, span_warning("Cannot store additional locations. Remove one first"))
		return

	if(loc in stored_locations)
		to_chat(src, span_warning("There is already a stored location by this name"))
		return

	var/L = get_turf(eyeobj)
	if(InvalidTurf(get_turf(L)))
		to_chat(src, span_warning("Unable to store this location"))
		return

	stored_locations[loc] = L
	to_chat(src, "Location '[loc]' stored")

/mob/living/silicon/ai/proc/sorted_stored_locations()
	return sortList(stored_locations)

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_goto_location, "К сохранненной позиции", "Returns to the selected camera location", VERB_CATEGORY_AICOMMANDS)
	var/loc = tgui_input_list(src, "Выберите позицию", "Выбор позиции", sorted_stored_locations())

	if(!(loc in stored_locations))
		to_chat(src, span_warning("Location [loc] not found"))
		return

	var/L = stored_locations[loc]
	src.eyeobj.setLoc(L)

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_remove_location, "Удалить сохраненную позицию", "Deletes the selected camera location", VERB_CATEGORY_AICOMMANDS)
	var/loc = tgui_input_list(src, "Выберите позицию", "Выбор позиции", sorted_stored_locations())

	if(!(loc in stored_locations))
		to_chat(src, span_warning("Location [loc] not found"))
		return

	stored_locations.Remove(loc)
	to_chat(src, "Location [loc] removed")

// Used to allow the AI is write in mob names/camera name from the CMD line.
/datum/trackable
	/// Camera tags (" (Deactivated)" added for cameras out of use) mapped to cameras, from the AI's last `get_camera_list()`; the camera list verb looks the pick up here
	var/list/cameras = list()

/// Returns a new list of every living mob `user` can track, each mob under its own unique name: the humans first, then the others, each sorted by name.
/// Yields when the tick runs over: the camera checks can build many camera chunks at once.
/datum/trackable/proc/collect_mobs(mob/user)
	// Every call builds its own lists: calls can overlap during a yield, and each caller resolves its choice against the names it showed.
	var/list/namecounts = list()
	var/list/humans = list()
	var/list/others = list()
	for(var/mob/living/target in GLOB.mob_list)
		CHECK_TICK
		if(!target.can_track(user))
			continue
		var/name = avoid_assoc_duplicate_keys(target.name, namecounts)
		if(!name)
			continue
		if(ishuman(target))
			humans[name] = target
		else
			others[name] = target

	var/list/targets = list()
	for(var/name in sortList(humans))
		targets[name] = humans[name]
	for(var/name in sortList(others))
		targets[name] = others[name]
	return targets

/mob/living/silicon/ai/proc/trackable_mobs()
	if(usr.stat == DEAD)
		return list()
	return track.collect_mobs(usr)

GAME_VERB_PROC_DESC(/mob/living/silicon/ai, ai_camera_track, "Режим слежения", "Select who you would like to track.", VERB_CATEGORY_AICOMMANDS) //Don't display it on the verb lists. This verb exists purely so you can type "track Oldman Robustin" and follow his ass
	var/list/targets = trackable_mobs()
	var/target_name = tgui_input_list(src, "Выберите цель для отслеживания", "Объекты слежения", targets)

	if(src.stat == DEAD)
		to_chat(src, "You can't track with camera because you are dead!")
		return
	if(!target_name)
		return

	var/mob/target = targets[target_name]

	ai_actual_track(target)

/mob/living/silicon/ai/proc/ai_cancel_tracking(forced = 0)
	if(!cameraFollow)
		return

	to_chat(src, "Follow camera mode [forced ? "terminated" : "ended"].")
	cameraFollow = null

/mob/living/silicon/ai/proc/ai_actual_track(mob/living/target)
	if(!istype(target))
		return
	var/mob/living/silicon/ai/U = usr

	U.cameraFollow = target
	U.tracking = 1

	to_chat(U, span_notice("Attempting to track [target.get_visible_name(add_id_name = FALSE)]..."))
	sleep(min(30, get_dist(target, U.eyeobj) / 4))
	spawn(15) //give the AI a grace period to stop moving.
		U.tracking = 0

	if(!target || !target.can_track(usr))
		to_chat(U, span_warning("Target is not near any active cameras."))
		U.cameraFollow = null
		return

	to_chat(U, span_notice("Now tracking [target.get_visible_name(add_id_name = FALSE)] on camera."))

	var/cameraticks = 0
	spawn(0)
		while(U.cameraFollow == target)
			if(U.cameraFollow == null)
				return

			if(!target.can_track(usr))
				U.tracking = 1
				if(!cameraticks)
					to_chat(U, span_warning("Target is not near any active cameras. Attempting to reacquire..."))
				cameraticks++
				if(cameraticks > 9)
					U.cameraFollow = null
					to_chat(U, span_warning("Unable to reacquire, cancelling track..."))
					U.tracking = 0
					return
				else
					sleep(10)
					continue

			else
				cameraticks = 0
				U.tracking = 0

			if(U.eyeobj)
				U.eyeobj.setLoc(get_turf(target))

			else
				view_core()
				U.cameraFollow = null
				return

			sleep(10)

/proc/near_camera(mob/living/M)
	if(!isturf(M.loc))
		return 0
	if(isrobot(M))
		var/mob/living/silicon/robot/R = M
		if(!(R.camera && R.camera.can_use()) && !GLOB.cameranet.checkCameraVis(M))
			return 0
	else if(!GLOB.cameranet.checkCameraVis(M))
		return 0
	return 1

/obj/machinery/camera/attack_ai(mob/living/silicon/ai/user)
	if(!istype(user))
		return
	if(!src.can_use())
		return
	user.eyeobj.setLoc(get_turf(src))

/mob/living/silicon/ai/attack_ai(mob/user)
	ai_camera_list()

/proc/camera_sort(list/L)
	var/obj/machinery/camera/a
	var/obj/machinery/camera/b

	for(var/i = length(L), i > 0, i--)
		for(var/j = 1 to i - 1)
			a = L[j]
			b = L[j + 1]
			if(a.c_tag_order != b.c_tag_order)
				if(a.c_tag_order > b.c_tag_order)
					L.Swap(j, j + 1)
			else
				if(sorttext(a.c_tag, b.c_tag) < 0)
					L.Swap(j, j + 1)
	return L
