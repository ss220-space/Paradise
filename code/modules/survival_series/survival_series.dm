/proc/get_survival_skill_points(survival_series)
	return floor(survival_series / SURVIVAL_SERIES_PER_SKILL_POINT)

/proc/get_survival_loadout_points(survival_series)
	return floor(survival_series / SURVIVAL_SERIES_PER_LOADOUT_POINT)

/proc/reset_survival_series(datum/mind/mind)
	if(!mind?.survival_series_slot)
		return
	mind.survival_series_client?.set_survival_series(mind.survival_series_slot, 0)

/// Called at the end of the round, updates the survival series of every living crew member
/proc/process_survival_series_round_end()
	for(var/datum/mind/mind as anything in SSticker.minds)
		var/datum/persistent_client/client = mind.survival_series_client
		if(!client || !mind.survival_series_slot)
			continue
		var/mob/living/living = mind.current
		if(!isliving(living) || living.stat == DEAD)
			continue
		if(!is_survival_series_eligible(mind, living))
			continue
		increase_survival_series(client, mind, living)

/proc/is_survival_series_eligible(datum/mind/mind, mob/living/living)
	if(istype(living.loc, /obj/machinery/cryopod))
		return FALSE
	var/turf/location = get_turf(living)
	if(!location || !(location.onCentcom() || location.onSyndieBase()))
		return FALSE
	if(mind.special_role)
		return survival_series_objectives_completed(mind)
	return survival_series_station_goal_completed()

/proc/survival_series_station_goal_completed()
	for(var/datum/station_goal/goal in SSticker.mode?.station_goals)
		if(goal.check_completion())
			return TRUE
	return FALSE

/proc/survival_series_objectives_completed(datum/mind/mind)
	for(var/datum/objective/objective as anything in mind.get_all_objectives())
		if(!objective.check_completion())
			return FALSE
	return TRUE

/proc/increase_survival_series(datum/persistent_client/client, datum/mind/mind, mob/living/living)
	var/survival_series = client.get_survival_series(mind.survival_series_slot) + 1
	client.set_survival_series(mind.survival_series_slot, survival_series)
	update_survival_series_record(client, survival_series)
	to_chat(living, span_notice("Серия выживаний: [survival_series]."))
	if(!living.client)
		return
	for(var/milestone in GLOB.survival_series_milestones)
		if(survival_series < milestone)
			continue
		client.give_award(GLOB.survival_series_milestones[milestone], living)

/proc/update_survival_series_record(datum/persistent_client/client, survival_series)
	if(survival_series <= (client.achievements.data[SURVIVAL_SERIES_AWARD] || 0))
		return
	client.achievements.data[SURVIVAL_SERIES_AWARD] = survival_series

/datum/mind/proc/register_survival_series_signals_for_user(mob/living/user)
	unregister_survival_series_signals(user)
	if(!user || user.stat == DEAD)
		return
	RegisterSignal(user, COMSIG_GET_SURVIVAL_SERIES, PROC_REF(get_survival_series_from_signal))
	RegisterSignal(user, COMSIG_MOB_DEATH, PROC_REF(on_survival_series_death))

/datum/mind/proc/unregister_survival_series_signals(mob/living/user)
	if(!user)
		return
	UnregisterSignal(user, list(COMSIG_GET_SURVIVAL_SERIES, COMSIG_MOB_DEATH))

/datum/mind/proc/get_survival_series_from_signal(mob/living/source, list/survival_series_values)
	SIGNAL_HANDLER
	survival_series_values += survival_series_client ? survival_series_client.get_survival_series(survival_series_slot) : 0

/datum/mind/proc/on_survival_series_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	unregister_survival_series_signals(source)
	if(special_role)
		return
	reset_survival_series(src)
