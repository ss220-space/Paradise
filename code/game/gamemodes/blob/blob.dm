/datum/game_mode/blob
	name = "blob"
	config_tag = "blob"

	required_players = 30
	required_enemies = 1
	recommended_enemies = 1
	restricted_jobs = BLOB_RESTRICTED_JOBS
	protected_species = BLOB_RESTRICTED_SPECIES

	/// Base count of roundstart blobs
	var/cores_to_spawn = 1
	/// The number of players for which 1 more roundstart blob will be added.
	var/players_per_core = BLOB_PLAYERS_PER_CORE

/datum/game_mode/blob/pre_setup()
	restricted_jobs |= list(JOB_TITLE_ASH_WALKER, JOB_TITLE_ASH_WALKER_SHAMAN)
	var/list/possible_blobs = get_players_for_role(ROLE_BLOB)

	// stop setup if no possible traitors
	if(!length(possible_blobs))
		return FALSE

	cores_to_spawn = max(round(num_players() / players_per_core, 1), 1)

	for(var/j in 1 to cores_to_spawn)
		if(!length(possible_blobs))
			break

		var/datum/mind/blob = pick(possible_blobs)
		blobs[BLOB_GROUP_INFECTED] += blob
		blob.restricted_roles = restricted_jobs
		add_game_logs("has been selected as a Blob", blob)
		possible_blobs -= blob
	var/list/blob_infected = blobs[BLOB_GROUP_INFECTED]
	if(!length(blob_infected))
		return FALSE
	blob_win_count += BLOB_TARGET_POINT_PER_CORE * cores_to_spawn
	..()
	return TRUE

/datum/game_mode/blob/post_setup()
	for(var/datum/mind/blob in blobs[BLOB_GROUP_INFECTED])
		var/datum_type = blob.get_blob_infected_type()
		var/datum/antagonist/blob_infected/blob_datum = new datum_type()
		blob_datum.need_new_blob = TRUE
		blob_datum.time_to_burst_hight = TIME_TO_BURST_HIGHT
		blob_datum.time_to_burst_low = TIME_TO_BURST_LOW
		blob.add_antag_datum(blob_datum)

	return ..()

/datum/game_mode/blob/announce()
	to_chat(world, "<b>Текущий режим игры - <font color='green'>Блоб</font>!</b>")
	to_chat(world, "<b>Опасный инопланетный организм стремительно распространяется по всей станции!</b>")
	to_chat(world, "Вы должны уничтожить его, сведя к минимуму ущерб, нанесенный станции.")

/datum/game_mode/proc/get_blob_candidates()
	var/list/candidates = list()
	for(var/mob/living/carbon/human/player in GLOB.player_list)
		if(!player.stat && player.mind && !player.mind.special_role)
			if(jobban_isbanned(player, ROLE_SYNDICATE) || jobban_isbanned(player, ROLE_BLOB))
				continue
			if(player.client.prefs?.skip_antag || !(ROLE_BLOB in player.client.prefs.be_special))
				continue
			if(!player.can_be_blob())
				continue
			var/blob_restricted_jobs = /datum/game_mode/blob::restricted_jobs
			if(length(blob_restricted_jobs) && (player.mind.assigned_role in blob_restricted_jobs))
				continue
			var/turf/location = get_turf(player)
			if(!location || !is_station_level(location.z) || isspaceturf(location))
				continue
			candidates += player
	return candidates

/datum/game_mode/proc/get_blob_objective()
	if(!blob_objective)
		blob_objective = new()
		update_blob_objective()
	return blob_objective

/datum/game_mode/proc/add_blob_tile(obj/structure/blob/blob_tile)
	legit_blobs |= blob_tile
	update_blob_objective()

/datum/game_mode/proc/remove_blob_tile(obj/structure/blob/blob_tile)
	legit_blobs -= blob_tile
	update_blob_objective()

/datum/game_mode/proc/update_blob_objective()
	if(blob_objective && !blob_objective.completed)
		blob_objective.critical_mass = length(legit_blobs)
		blob_objective.needed_critical_mass = blob_win_count
		blob_objective.set_target()
		blob_objective.owner = src

/datum/game_mode/proc/blob_died()
	if(!length(GLOB.blob_cores) && blob_stage >= BLOB_STAGE_FIRST && blob_stage < BLOB_STAGE_STORM)
		addtimer(CALLBACK(src, PROC_REF(report_blob_death), BLOB_DEATH_REPORT_FIRST), TIME_TO_ANNOUNCE_BLOBS_DIE)

/datum/game_mode/proc/get_blobs_minds()
	var/list/blob_list = list()
	for(var/value in blobs[BLOB_GROUP_INFECTED])
		blob_list.Add(value)
	for(var/value in blobs[BLOB_GROUP_OFFSPRINGS])
		blob_list.Add(value)
	for(var/value in blobs[BLOB_GROUP_MINIONS])
		blob_list.Add(value)
	return blob_list

/datum/game_mode/proc/report_blob_death(report_number)
	switch(report_number)
		if(BLOB_DEATH_REPORT_FIRST)
			send_intercept(BLOB_THIRD_REPORT)
		if(BLOB_DEATH_REPORT_THIRD)
			if(!off_auto_gamma && SSsecurity_level.get_current_level_as_number() == SEC_LEVEL_GAMMA)
				SSsecurity_level.set_level(SEC_LEVEL_RED)
		if(BLOB_DEATH_REPORT_FOURTH)
			blob_stage = BLOB_STAGE_ZERO
			SSvote.initiate_vote(/datum/vote/crew_transfer, "Autotransfer", forced = TRUE)
			return
		else
			return
	addtimer(CALLBACK(src, PROC_REF(report_blob_death), report_number + 1), TIME_TO_SWITCH_CODE)

/datum/game_mode/proc/make_blobs(count, need_new_blob = FALSE)
	var/list/candidates = get_blob_candidates()
	var/mob/living/carbon/human/blob = null
	count = min(count, length(candidates))
	for(var/i in 1 to count)
		blob = pick(candidates)
		var/datum_type = blob.mind.get_blob_infected_type()
		var/datum/antagonist/blob_infected/blob_datum = new datum_type()
		blob_datum.need_new_blob = need_new_blob
		blob.mind.add_antag_datum(blob_datum)
		candidates -= blob
	return count

/datum/game_mode/proc/make_blobized_mouses(count)
	var/list/candidates = SSghost_spawns.poll_candidates("Вы хотите сыграть за мышь, зараженную Блобом?", ROLE_BLOB, TRUE, source = /mob/living/simple_animal/mouse/blobinfected)

	if(!length(candidates))
		return FALSE

	var/list/vents = get_valid_vent_spawns(exclude_mobs_nearby = TRUE, exclude_visible_by_mobs = TRUE)
	if(!length(vents))
		return FALSE

	for(var/i in 1 to count)
		if(!length(candidates))
			continue
		var/obj/vent = pick(vents)
		var/mob/living/simple_animal/mouse/blob = new(vent.loc)
		var/mob/ghost = pick_n_take(candidates)
		blob.possess_by_player(ghost.key)
		var/datum_type = blob.mind.get_blob_infected_type()
		var/datum/antagonist/blob_infected/blob_datum = new datum_type()
		blob_datum.time_to_burst_hight = TIME_TO_BURST_MOUSE_HIGHT
		blob_datum.time_to_burst_low = TIME_TO_BURST_MOUSE_LOW
		blob.mind.add_antag_datum(blob_datum)
		blob.move_into_vent(vent, FALSE)
		to_chat(blob, span_userdanger("Теперь вы мышь, заражённая спорами Блоба. Найдите какое-нибудь укромное место до того, как вы взорветесь и станете Блобом! Вы можете перемещаться по вентиляции, нажав Alt+ЛКМ на вентиляционном отверстии."))
		log_game("[blob.key] has become blob infested mouse.")
		notify_ghosts("Заражённая мышь появилась в [get_area(blob)].", source = blob, action = NOTIFY_FOLLOW)

	return TRUE

/datum/game_mode/proc/process_blob_stages()
	if(!length(GLOB.blob_cores))
		return
	if(blob_stage == BLOB_STAGE_NONE)
		blob_stage = BLOB_STAGE_ZERO

	if(blob_stage == BLOB_STAGE_ZERO && length(legit_blobs) >= min(FIRST_STAGE_COEF * blob_win_count, FIRST_STAGE_THRESHOLD))
		blob_stage = BLOB_STAGE_FIRST
		send_intercept(BLOB_FIRST_REPORT)
		SSshuttle?.emergency?.cancel()
		SSshuttle?.add_hostile_environment(GLOB.blob_cores)

	if(blob_stage == BLOB_STAGE_FIRST && length(legit_blobs) >= min(SECOND_STAGE_COEF * blob_win_count, SECOND_STAGE_THRESHOLD))
		blob_stage = BLOB_STAGE_SECOND
		GLOB.major_announcement.announce(
			message = "Подтверждена вспышка биологической угрозы 5-го уровня на борту [station_name()]. Весь персонал обязан локализовать угрозу.",
			new_title = ANNOUNCE_BIOHAZARD_RU,
			new_sound = ANNOUNCER_OUTBREAK5,
		)
		if(!off_auto_gamma)
			addtimer(CALLBACK(SSsecurity_level, TYPE_PROC_REF(/datum/controller/subsystem/security_level, set_level), SEC_LEVEL_GAMMA), TIME_TO_SWITCH_CODE)

	if(blob_stage == BLOB_STAGE_SECOND && length(legit_blobs) >= THIRD_STAGE_COEF * blob_win_count && (blob_win_count - length(legit_blobs)) <= THIRD_STAGE_DELTA_THRESHOLD)
		blob_stage = BLOB_STAGE_THIRD
		send_intercept(BLOB_SECOND_REPORT)

	if(length(legit_blobs) >= blob_win_count && blob_stage < BLOB_STAGE_STORM)
		if(SSweather)
			blob_stage = BLOB_STAGE_STORM
			SSweather.run_weather(/datum/weather/blob_storm)
		show_warning("Вы набрали критическую массу и ощущаете практически бесконечный приток ресурсов.")
		is_blob_infinity_points = TRUE

	addtimer(CALLBACK(src, PROC_REF(process_blob_stages)), STAGES_CALLBACK_TIME)

/**
 * Sends a warning to every living blob.
 *
 * Arguments:
 * * message - The text of the warning
 * * confidential - TRUE if a staff member wrote the text
 */
/datum/game_mode/proc/show_warning(message, confidential = FALSE)
	for(var/datum/mind/blob as anything in (blobs[BLOB_GROUP_INFECTED] + blobs[BLOB_GROUP_OFFSPRINGS]))
		var/mob/living/blob_mob = blob.current
		if(blob_mob && blob_mob.stat != DEAD)
			to_chat(blob_mob, span_warning("[message]"), confidential = confidential)

/datum/game_mode/proc/burst_blobs()
	for(var/datum/mind/blob as anything in get_blobs_minds())
		var/datum/antagonist/blob_infected/blob_datum = blob.has_antag_datum(/datum/antagonist/blob_infected)
		blob_datum.burst_blob()
