/datum/antagonist/blob_infected
	name = "Blob"
	roundend_category = "blobs"
	job_rank = ROLE_BLOB
	special_role = SPECIAL_ROLE_BLOB
	antag_hud_name = BLOB_AHUD_NAME
	antag_hud_type = ANTAG_HUD_BLOB
	wiki_page_name = "Blob"
	russian_wiki_name = "Блоб"
	clown_gain_text = "Вы были заражены и подчинены блобу, что помогло вам преодолеть свою клоунскую натуру, позволяя вам владеть оружием, не нанося себе вреда."
	clown_removal_text = "Избавившись от заражения блобом ты возвращаешься к своему неуклюжему, клоунскому \"я\"."
	show_in_roundend = FALSE
	show_in_orbit = FALSE
	antag_menu_name = "Заражённый блобом"
	/// Variable responsible for the need to add a mind to blob_infected list in game mode.
	var/add_to_mode = TRUE
	/// Countdown to burst start.
	var/start_process = TRUE
	/// Warnings about soon burst start.
	var/start_messages = FALSE
	/// Is a new blob needed from the station crew if this one dies when trying to burst outside the station.
	var/need_new_blob = FALSE
	/// Blob in the countdown to burst.
	var/is_processing = FALSE
	/// Сountdown to burst process is interrupted.
	var/stop_process = FALSE
	/// Need to warn about an attempt to burst outside the station.
	var/warn_blob = TRUE
	/// Time elapsed from the start of the countdown to the bursting.
	var/burst_waited_time = 0
	/// Time elapsed from last burst warning message.
	var/message_time = 0
	/// Was there a transformation into a blob when bursting.
	var/is_tranformed = FALSE
	/// Maximum time to burst.
	var/time_to_burst_hight = TIME_TO_BURST_ADDED_HIGHT
	/// Minimum time to burst.
	var/time_to_burst_low = TIME_TO_BURST_ADDED_LOW
	/// Blob infected hud screen.
	var/atom/movable/screen/time_to_burst_display
	/// Blob talk ability
	var/datum/action/innate/blob/comm/blob_talk_action
	/// Blob burst ability
	var/datum/action/innate/blob/self_burst/blob_burst_action
	/// Final time to burst.
	var/burst_wait_time
	/// Total burst warning text
	var/player_message
	/// valid mob type
	var/mob_type

/datum/antagonist/blob_infected/on_gain()
	if(!is_type_suitable(owner.current))
		stack_trace("This antag datum cannot be attached to a mob of this type.")
	add_game_logs("has been blobized", owner)
	var/return_value = ..()
	burst_wait_time = rand(time_to_burst_low, time_to_burst_hight)
	burst_waited_time = 0
	if(start_process)
		process_blob_player()
	return return_value

/datum/antagonist/blob_infected/Destroy(force, ...)
	if(!is_tranformed)
		add_game_logs("has been deblobized", owner.current)
	stop_process = TRUE
	. = ..()
	QDEL_NULL(time_to_burst_display)
	QDEL_NULL(blob_talk_action)
	QDEL_NULL(blob_burst_action)
	return .

/datum/antagonist/blob_infected/add_owner_to_gamemode()
	var/datum/game_mode/mode = SSticker.mode
	if(add_to_mode && mode && !(owner in mode.blobs[BLOB_GROUP_INFECTED]))
		mode.blob_win_count += BLOB_TARGET_POINT_PER_CORE
		mode.blobs[BLOB_GROUP_INFECTED] |= owner
		mode.update_blob_objective()

/datum/antagonist/blob_infected/remove_owner_from_gamemode()
	var/datum/game_mode/mode = SSticker.mode
	if(add_to_mode && mode && (owner in mode.blobs[BLOB_GROUP_INFECTED]))
		if(!is_tranformed)
			mode.blob_win_count -= BLOB_TARGET_POINT_PER_CORE
		mode.blobs[BLOB_GROUP_INFECTED] -= owner
		mode.update_blob_objective()

/datum/antagonist/blob_infected/give_objectives()
	add_objective(/datum/objective/blob_find_place_to_burst)
	if(SSticker)
		add_objective(SSticker.mode.get_blob_objective())

/datum/antagonist/blob_infected/apply_innate_effects(mob/living/mob_override)
	var/mob/living/user = ..(mob_override)
	add_blob_actions(user)
	add_burst_display(user)
	add_atmos_immunity(user)
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_movable_moved))
	RegisterSignal(user, COMSIG_MOB_DEATH, PROC_REF(on_death))
	is_processing = TRUE
	return user

/datum/antagonist/blob_infected/remove_innate_effects(mob/living/mob_override)
	var/mob/living/user = ..(mob_override)
	remove_blob_actions(user)
	remove_burst_display(user)
	remove_atmos_immunity(user)
	UnregisterSignal(user, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_DEATH))
	is_processing = FALSE
	return user

/datum/antagonist/blob_infected/roundend_report_header()
	return

/datum/antagonist/blob_infected/farewell()
	if(issilicon(owner.current))
		to_chat(owner.current, span_userdanger("Вы превратились в робота! Споры блоба внутри вас были уничтожены…"))
	else
		to_chat(owner.current, span_userdanger("Вы очищены! Вы больше не заражены блобом."))

/datum/antagonist/blob_infected/greet()
	var/list/messages = list()
	messages.Add(span_danger("Вы заражены блобом!"))
	messages.Add("<b>Ваше тело готово породить новое ядро блоба, которое поглотит эту станцию.</b>")
	messages.Add("<b>Найдите подходящее место для создания ядра, а затем возьмите станцию под свой контроль и сокрушите ее!</b>")
	messages.Add("<b>Когда вы найдете нужное место, подождите, пока не превратитесь; это произойдет автоматически. Ваша смерть вызовет преждевременное превращение.</b>")
	messages.Add("<b>Если вы выйдете за пределы уровня станции или окажетесь в космосе во время превращения, то умрете; убедитесь, что в вашем местоположении есть достаточно просторно для вашего будущего ядра.</b>")
	SEND_SOUND(owner.current, sound('sound/magic/mutate.ogg'))
	return messages

/datum/antagonist/blob_infected/proc/on_movable_moved(mob/living/source, atom/oldloc, dir, forced)
	SIGNAL_HANDLER
	if(!ismob(source.loc) || source.dusted)
		return
	INVOKE_ASYNC(src, PROC_REF(burst_blob))

/datum/antagonist/blob_infected/proc/on_death(mob/living/source)
	SIGNAL_HANDLER
	if(source.dusted)
		return
	INVOKE_ASYNC(src, PROC_REF(burst_blob))

/datum/antagonist/blob_infected/proc/is_type_suitable(mob/living/affected)
	return mob_type && istype(affected, mob_type)

/datum/antagonist/blob_infected/proc/process_blob_player()
	if(stop_process)
		return
	addtimer(CALLBACK(src, PROC_REF(process_blob_player)), BURST_BLOB_TICK)
	if(!is_processing)
		return
	burst_waited_time += BURST_BLOB_TICK
	var/time = (burst_wait_time - burst_waited_time) / (1 SECONDS)
	time_to_burst_display?.maptext = "<div align='center' valign='middle' style='position:relative; top:0px; left:6px'><font color='#cb0d0d'>[round(time)]</font></div>"
	if(message_time > BURST_MESSAGE_TICK && start_messages)
		to_chat(owner.current, player_message)
		message_time = 0
	message_time += BURST_BLOB_TICK
	if(burst_waited_time >= burst_wait_time)
		burst_blob()
		return
	if(burst_waited_time >= burst_wait_time * BURST_SECOND_STAGE_COEF)
		player_message = SECOND_STAGE_WARN
		return
	if(burst_waited_time >= burst_wait_time * BURST_FIRST_STAGE_COEF)
		player_message = FIRST_STAGE_WARN
		start_messages = TRUE
		return

/datum/antagonist/blob_infected/proc/add_blob_actions(mob/living/antag_mob)
	if(!antag_mob)
		return
	if(!blob_talk_action)
		blob_talk_action = new
	blob_talk_action.Grant(antag_mob)
	GLOB.blob_telepathy_mobs |= antag_mob
	if(!blob_burst_action)
		blob_burst_action = new
	blob_burst_action.Grant(antag_mob)

/datum/antagonist/blob_infected/proc/remove_blob_actions(mob/living/antag_mob)
	if(!antag_mob)
		return
	blob_talk_action?.Remove(antag_mob)
	GLOB.blob_telepathy_mobs -= antag_mob
	blob_burst_action?.Remove(antag_mob)

/datum/antagonist/blob_infected/proc/add_burst_display(mob/living/antag_mob)
	if(!antag_mob)
		return

	if(!time_to_burst_display)
		time_to_burst_display = new /atom/movable/screen()
		time_to_burst_display.name = "time to burst"
		time_to_burst_display.icon_state = "block"
		time_to_burst_display.screen_loc = ui_internal

	var/datum/hud/hud = antag_mob.hud_used

	if(!hud)
		addtimer(CALLBACK(src, PROC_REF(add_burst_display), antag_mob), 1 SECONDS)
		return

	hud.static_inventory += time_to_burst_display
	hud.show_hud(hud.hud_version)

/datum/antagonist/blob_infected/proc/remove_burst_display(mob/living/antag_mob)
	if(!antag_mob)
		return
	if(!time_to_burst_display)
		return
	var/datum/hud/hud = antag_mob.hud_used
	hud.static_inventory -= time_to_burst_display
	hud.show_hud(hud.hud_version)

/datum/antagonist/blob_infected/proc/add_atmos_immunity(mob/living/affected)
	if(is_type_suitable(affected))
		return TRUE
	return FALSE

/datum/antagonist/blob_infected/proc/remove_atmos_immunity(mob/living/affected)
	if(is_type_suitable(affected))
		return TRUE
	return FALSE

/datum/antagonist/blob_infected/proc/burst_blob_in_space(warned = FALSE)
	if(!owner || !owner.current)
		return
	var/mob/living/current_mob = owner.current
	if(!warned || warn_blob)
		to_chat(current_mob, AWAY_STATION_WARN)
		message_admins("[key_name_admin(current_mob)] was in space when the blobs burst, and will die if [current_mob.p_they()] [current_mob.p_do()] not return to the station.")
		addtimer(CALLBACK(src, PROC_REF(burst_blob_in_space), TRUE), AWAY_AFTER_WARN_TIME)
		return
	log_admin("[key_name(current_mob)] was in space when attempting to burst as a blob.")
	message_admins("[key_name_admin(current_mob)] was in space when attempting to burst as a blob.")
	ADD_TRAIT(current_mob, TRAIT_BLOB_WAS_BURSTED, BLOB_INFECTED_TRAIT)
	kill_borer_inside()
	current_mob.gib()
	if(need_new_blob)
		SSticker?.mode?.make_blobs(1, TRUE)

/datum/antagonist/blob_infected/proc/burst_blob()
	var/client/blob_client = null
	var/turf/location = null
	var/mob/living/current_mob = owner?.current

	if(!istype(current_mob))
		return

	if(!GLOB.directory[ckey(owner.key)] || HAS_TRAIT(current_mob, TRAIT_BLOB_WAS_BURSTED))
		return

	blob_client = GLOB.directory[ckey(owner.key)]
	location = get_turf(current_mob)
	var/datum/game_mode/mode = SSticker.mode
	if(ismob(current_mob.loc))
		var/mob/absorber = current_mob.loc
		absorber.gib()

	if(!location)
		return

	if(!is_station_level(location.z) || isspaceturf(location))
		burst_blob_in_space(!warn_blob)
		return

	if(!blob_client)
		return

	ADD_TRAIT(current_mob, TRAIT_BLOB_WAS_BURSTED, BLOB_INFECTED_TRAIT)
	kill_borer_inside()
	var/datum/antagonist/blob_overmind/overmind = transform_to_overmind()
	owner.remove_antag_datum(/datum/antagonist/blob_infected)
	current_mob.gib()
	var/obj/structure/blob/special/core/core = new(location, blob_client)
	if(!(core.overmind && core.overmind.mind))
		return
	core.overmind.mind.add_antag_datum(overmind)
	core.lateblobtimer()
	notify_ghosts(
		"A Blob host has burst in [get_area_name(core)]",
		source = core,
		title = "Blob Awakening!"
	)

	if(!mode)
		return

	mode.process_blob_stages()
	mode.update_blob_objective()

/datum/antagonist/blob_infected/proc/transform_to_overmind()
	var/datum/antagonist/blob_overmind/overmind = new
	overmind.add_to_mode = add_to_mode
	is_tranformed = TRUE
	overmind.is_tranformed = TRUE
	return overmind

/datum/antagonist/blob_infected/proc/kill_borer_inside()
	var/mob/living/simple_animal/borer/borer = owner?.current?.has_brain_worms()
	if(!borer)
		return
	borer.leave_host()
	borer.death()

/datum/antagonist/blob_infected/human
	mob_type = /mob/living/carbon/human

/datum/antagonist/blob_infected/human/add_atmos_immunity(mob/living/carbon/human/affected)
	if(..())
		var/datum/species/affected_species = affected.dna.species
		if(!HAS_TRAIT_FROM(affected, TRAIT_NO_BREATH, BLOB_INFECTED_TRAIT))
			ADD_TRAIT(affected, TRAIT_NO_BREATH, BLOB_INFECTED_TRAIT)
		affected_species.cold_level_1 = BLOB_INFECTED_MIN_BODY_TEMP
		affected_species.cold_level_2 = BLOB_INFECTED_MIN_BODY_TEMP
		affected_species.cold_level_3 = BLOB_INFECTED_MIN_BODY_TEMP
		affected_species.warning_low_pressure = BLOB_INFECTED_MIN_PRESSURE
		affected_species.hazard_low_pressure =  BLOB_INFECTED_MIN_PRESSURE
		return TRUE
	return FALSE

/datum/antagonist/blob_infected/human/remove_atmos_immunity(mob/living/carbon/human/affected)
	if(..())
		var/datum/species/affected_species = affected.dna.species
		if(HAS_TRAIT_FROM(affected, TRAIT_NO_BREATH, BLOB_INFECTED_TRAIT))
			REMOVE_TRAIT(affected, TRAIT_NO_BREATH, BLOB_INFECTED_TRAIT)
		affected_species.cold_level_1 = initial(affected_species.cold_level_1)
		affected_species.cold_level_2 = initial(affected_species.cold_level_2)
		affected_species.cold_level_3 = initial(affected_species.cold_level_3)
		affected_species.warning_low_pressure = initial(affected_species.warning_low_pressure)
		affected_species.hazard_low_pressure = initial(affected_species.hazard_low_pressure)
		return TRUE
	return FALSE

/datum/antagonist/blob_infected/simple_animal
	mob_type = /mob/living/simple_animal
	/// Contains mob atmos that existed before the change
	var/list/old_atmos_requirements

/datum/antagonist/blob_infected/simple_animal/add_atmos_immunity(mob/living/simple_animal/affected)
	if(..())
		if(HAS_TRAIT_FROM(affected, TRAIT_RESIST_COLD, BLOB_INFECTED_TRAIT))
			return TRUE
		old_atmos_requirements = affected.atmos_requirements
		if(old_atmos_requirements && affected.unsuitable_atmos_damage)
			affected.RemoveElement(/datum/element/atmos_requirements, old_atmos_requirements, affected.unsuitable_atmos_damage)
			affected.clear_alert(ALERT_NOT_ENOUGH_OXYGEN)
		affected.atmos_requirements = BLOB_INFECTED_ATMOS_REC
		ADD_TRAIT(affected, TRAIT_RESIST_COLD, BLOB_INFECTED_TRAIT)

		return TRUE

	return FALSE

/datum/antagonist/blob_infected/simple_animal/remove_atmos_immunity(mob/living/simple_animal/affected)
	if(..())
		if(!HAS_TRAIT_FROM(affected, TRAIT_RESIST_COLD, BLOB_INFECTED_TRAIT))
			return TRUE
		affected.atmos_requirements = old_atmos_requirements
		old_atmos_requirements = null
		if(!QDELETED(affected) && affected.atmos_requirements && affected.unsuitable_atmos_damage)
			affected.AddElement(/datum/element/atmos_requirements, affected.atmos_requirements, affected.unsuitable_atmos_damage)
		REMOVE_TRAIT(affected, TRAIT_RESIST_COLD, BLOB_INFECTED_TRAIT)
		return TRUE

	return FALSE

/**
 * Takes any datum `source` and checks it for blob_infected datum.
 */
/proc/isblobinfected(datum/source)
	if(!source)
		return FALSE

	if(istype(source, /datum/mind))
		var/datum/mind/our_mind = source
		return our_mind.has_antag_datum(/datum/antagonist/blob_infected)

	if(!ismob(source))
		return FALSE

	var/mob/mind_holder = source
	if(!mind_holder.mind)
		return FALSE

	return mind_holder.mind.has_antag_datum(/datum/antagonist/blob_infected)
