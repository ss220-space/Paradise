/// Returns the skill points granted by the survival series
/proc/get_survival_skill_points(survival_series)
	return floor(survival_series / SURVIVAL_SERIES_PER_SKILL_POINT)

/// Returns the loadout points granted by the survival series
/proc/get_survival_loadout_points(survival_series)
	return floor(survival_series / SURVIVAL_SERIES_PER_LOADOUT_POINT)

/// Returns the survival series stored in the persistent client's achievements
/proc/get_survival_series(datum/persistent_client/persistent_client)
	return persistent_client?.achievements?.get_award_value(SURVIVAL_SERIES_AWARD) || 0

/// Writes the survival series into the persistent client's achievements
/proc/set_survival_series(datum/persistent_client/persistent_client, value)
	var/datum/achievement_data/achievements = persistent_client?.achievements
	if(!achievements)
		return
	achievements.set_award_value(SURVIVAL_SERIES_AWARD, value)

/// Checks if the survival series has been loaded from the database
/proc/is_survival_series_loaded(datum/persistent_client/persistent_client)
	var/datum/achievement_data/achievements = persistent_client?.achievements
	if(!achievements)
		return FALSE
	return !isnull(achievements.data[SURVIVAL_SERIES_AWARD])

/// Returns the persistent client that owns the mind's player
/proc/get_persistent_client_for_mind(datum/mind/mind)
	if(!mind)
		return
	var/datum/persistent_client/persistent_client = mind.current?.persistent_client
	if(persistent_client)
		return persistent_client
	if(!mind.key)
		return
	return GLOB.persistent_clients_by_ckey[ckey(mind.key)]

/// Returns the survival series of the mind's player
/proc/get_survival_series_for_mind(datum/mind/mind)
	return get_survival_series(get_persistent_client_for_mind(mind))

/// Checks if the mind belongs to an antagonist
/proc/is_survival_series_antagonist(datum/mind/mind)
	if(!mind)
		return FALSE
	return !!mind.special_role || LAZYLEN(mind.antag_datums) > 0

/// Checks if the mind has at least one objective and all of them are completed
/proc/survival_series_objectives_completed(datum/mind/mind)
	var/list/objectives = mind.get_all_objectives()
	if(!length(objectives))
		return FALSE
	for(var/datum/objective/objective as anything in objectives)
		if(!objective.check_completion())
			return FALSE
	return TRUE

/// Checks if the survival series must not be reset on death or cryo for the mind
/proc/is_survival_series_protected(datum/mind/mind)
	if(is_survival_series_antagonist(mind))
		return TRUE
	return SSsecurity_level?.gamma_or_delta_declared || FALSE

/// Resets the survival series of the mind's player unless it is protected
/proc/reset_survival_series(datum/mind/mind)
	if(!mind || is_survival_series_protected(mind))
		return
	set_survival_series(get_persistent_client_for_mind(mind), 0)
	mind.refresh_survival_skill_points()

/// Called at the end of the round, increases the survival series of every eligible mind once per ckey
/proc/process_survival_series_round_end()
	var/list/counted_ckeys = list()
	for(var/datum/mind/mind as anything in SSticker.minds)
		var/mob/living/living = mind.current
		if(!isliving(living) || QDELETED(living))
			continue
		if(!is_survival_series_eligible(mind, living))
			continue
		var/player_ckey = ckey(mind.key || living.ckey)
		if(!player_ckey || counted_ckeys[player_ckey])
			continue
		var/datum/persistent_client/persistent_client = get_persistent_client_for_mind(mind)
		if(!persistent_client)
			continue
		counted_ckeys[player_ckey] = TRUE
		increase_survival_series(persistent_client, living)

/// Checks if the mind deserves to extend the survival series at the end of the round
/proc/is_survival_series_eligible(datum/mind/mind, mob/living/living)
	if(is_survival_series_antagonist(mind))
		return survival_series_objectives_completed(mind)
	if(living.stat == DEAD)
		return FALSE
	if(istype(living.loc, /obj/machinery/cryopod))
		return FALSE
	var/turf/location = get_turf(living)
	if(!location || !(location.onCentcom() || location.onSyndieBase()))
		return FALSE
	return survival_series_station_goal_completed()

/// Checks if at least one station goal of the round was completed
/proc/survival_series_station_goal_completed()
	for(var/datum/station_goal/goal in SSticker.mode?.station_goals)
		if(goal.check_completion())
			return TRUE
	return FALSE

/// Grants a survival series milestone achievement, including to a player without an active client
/proc/give_survival_series_milestone(datum/persistent_client/persistent_client, award_type, mob/living/living)
	if(!SSachievements.achievements_enabled)
		return
	if(living?.client)
		persistent_client.give_award(award_type, living)
		return
	persistent_client.achievements?.set_award_value(award_type, TRUE)

/// Increments the survival series, notifies the player and grants milestone medals
/proc/increase_survival_series(datum/persistent_client/persistent_client, mob/living/living)
	if(!is_survival_series_loaded(persistent_client))
		return
	var/series = get_survival_series(persistent_client) + 1
	set_survival_series(persistent_client, series)
	to_chat(living, span_notice("Серия выживаний: [series]."))
	for(var/milestone in GLOB.survival_series_milestones)
		if(series < milestone)
			continue
		give_survival_series_milestone(persistent_client, GLOB.survival_series_milestones[milestone], living)

/// Registers the survival series signals on the mob controlled by the mind
/datum/mind/proc/register_survival_series_signals_for_user(mob/living/user)
	unregister_survival_series_signals(user)
	if(!user || user.stat == DEAD)
		return
	RegisterSignal(user, COMSIG_MOB_DEATH, PROC_REF(on_survival_series_death))

/// Unregisters the survival series signals from the mob
/datum/mind/proc/unregister_survival_series_signals(mob/living/user)
	if(!user)
		return
	UnregisterSignal(user, COMSIG_MOB_DEATH)

/// Resets the survival series when the mob dies unless it is protected
/datum/mind/proc/on_survival_series_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	reset_survival_series(src)
