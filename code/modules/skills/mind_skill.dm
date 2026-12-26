/datum/mind/proc/init_skills(mob/user)
	if(skills_initialized)
		return
	refresh_skills()
	skills_initialized = WEAKREF(user)

/datum/mind/proc/get_skill_level(skill_type)
	var/level = skills[skill_type]
	if(level == null)
		return SKILL_LEVEL_BASIC
	return level

/datum/mind/proc/set_skill_level(skill_type, level)
	skills[skill_type] = level

/datum/mind/proc/register_skill_signals_for_user(mob/user)
	if(!user)
		return

	var/datum/weakref/user_weakref = WEAKREF(user)
	if(user_weakref == skills_initialized) // skills are initialized for user and exists on this mind
		return

	if(skills_initialized) // skills initialized for mind but not on user
		unregister_skill_signals_for_user(skills_initialized.resolve())

	if(!length(selected_skills_levels))
		init_skills(user)
	else
		skills_initialized = user_weakref
	RegisterSignal(user, COMSIG_GET_SKILL_LEVEL, PROC_REF(get_skill_level_from_signal))
	RegisterSignal(user, COMSIG_SKILL_AVAILABLE, PROC_REF(get_skill_available_from_signal))
	for(var/skill_name, skill_datum in GLOB.skills)
		var/datum/skill/skill = skill_datum
		skill.apply_to_mob(user)

/datum/mind/proc/unregister_skill_signals_for_user(mob/user)
	if(!user)
		return
	UnregisterSignal(user, list(COMSIG_GET_SKILL_LEVEL, COMSIG_SKILL_AVAILABLE))
	for(var/skill_name, skill_datum in GLOB.skills)
		var/datum/skill/skill = skill_datum
		skill.remove_from_mob(user)
	skills_initialized = null

/datum/mind/proc/get_skill_level_from_signal(datum/source, skill_type, list/levels)
	SIGNAL_HANDLER
	levels.Add(get_skill_level(skill_type))

/datum/mind/proc/get_skill_available_from_signal(datum/source, skill_type)
	SIGNAL_HANDLER
	if(get_skill_level(skill_type) == SKILL_LEVEL_UNAVAILABLE)
		return SKILL_NOT_AVAILABLE_RESULT
	return SKILL_AVAILABLE_RESULT

/datum/mind/proc/give_basic_skills()
	for(var/skill_name, skill_datum in GLOB.skills)
		var/datum/skill/skill = skill_datum
		set_skill_level(skill.type, SKILL_LEVEL_BASIC)
		skills_without_manual_bonuses[skill.type] = SKILL_LEVEL_BASIC

/datum/mind/proc/refresh_skills(ref_job = current.job)
	skills = list()
	skills_without_manual_bonuses = list()

	if(!ishuman(current))
		give_basic_skills()
		return

	var/datum/job/current_job
	if(ref_job)
		current_job = SSjobs.GetJob(ref_job)
	var/is_antag = HAS_TRAIT(src, TRAIT_HAS_ANTAG_SKILLS)
	var/basic_skill = is_antag || !current_job? SKILL_LEVEL_BASIC : SKILL_LEVEL_NONE
	var/list/cached_mode_bonuses = null
	var/list/cached_mode_additive_bonuses = null
	if(SSticker?.mode)
		cached_mode_bonuses = SSticker.mode.get_mode_skill_bonuses_for(src)
		cached_mode_additive_bonuses = SSticker.mode.get_mode_additive_skill_bonuses_for(src)
	for(var/skill_name, skill_datum in GLOB.skills)
		var/datum/skill/skill = skill_datum
		var/level = calculate_skill_level(
			skill.type,
			basic_skill,
			is_antag,
			current_job,
			cached_mode_bonuses,
			cached_mode_additive_bonuses
		)
		set_skill_level(skill.type, level)
		skills_without_manual_bonuses[skill.type] = calculate_skill_level(
			skill.type,
			basic_skill,
			is_antag,
			current_job,
			cached_mode_bonuses,
			cached_mode_additive_bonuses,
			include_manual_bonuses = FALSE
		)

	// for unarmed combat technique
	var/mob/living/carbon/human/human_current = current
	human_current.refresh_uct()

/datum/mind/proc/calculate_skill_level(skill_type, basic_skill, is_antag, datum/job/current_job, list/mode_bonuses, list/mode_additive_bonuses, include_manual_bonuses = TRUE)
	var/antag_skill_level = basic_skill
	if(is_antag)
		antag_skill_level = GLOB.antag_skills[skill_type] || basic_skill
	var/job_skill = basic_skill
	if(current_job)
		job_skill = current_job.get_skill_level(skill_type, role_alt_title)
		if(!(skill_type in job_alt_skills))
			LAZYSET(job_alt_skills, skill_type, job_skill)
	if(job_alt_skills && (skill_type in job_alt_skills))
		job_skill = job_alt_skills[skill_type]
	var/level = max(job_skill, antag_skill_level)
	if(mode_bonuses && (skill_type in mode_bonuses))
		level = max(level, mode_bonuses[skill_type])
	var/antag_bonus_level = get_antag_skill_bonus(skill_type)
	if(antag_bonus_level)
		level = max(level, antag_bonus_level)
	var/form_skill_level = get_form_skill_level(skill_type)
	if(form_skill_level)
		level = max(level, form_skill_level)
	if(mode_additive_bonuses && (skill_type in mode_additive_bonuses))
		level = min(level + mode_additive_bonuses[skill_type], SKILL_LEVEL_LEGEND)
	if(skill_type in selected_skills_levels)
		level = clamp(level + selected_skills_levels[skill_type], level, SKILL_LEVEL_LEGEND)
	if(include_manual_bonuses)
		if(skill_type in active_skill_bonuses)
			level = max(min(level + active_skill_bonuses[skill_type], SKILL_LEVEL_PROFESSIONAL), level)
		if(skill_type in manual_skill_bonuses)
			level = max(min(level + manual_skill_bonuses[skill_type], SKILL_LEVEL_PROFESSIONAL), level)
	if(skill_type in active_neurotrainer_bonuses)
		level = min(level + active_neurotrainer_bonuses[skill_type], SKILL_LEVEL_LEGEND)
	return min(level, SKILL_LEVEL_LEGEND)

/datum/mind/proc/get_skill_level_without_manual_bonuses(skill_type)
	if(!(skill_type in skills_without_manual_bonuses))
		return get_skill_level(skill_type)
	return skills_without_manual_bonuses[skill_type]

/datum/mind/proc/get_antag_skill_bonus(datum/skill/skill_type)
	var/bonus_level = 0
	for(var/datum/antagonist/antag as anything in antag_datums)
		bonus_level = max(bonus_level, antag.skill_bonuses?[skill_type] || 0)
	return bonus_level

/datum/mind/proc/get_form_skill_level(datum/skill/skill_type)
	var/level = 0
	for(var/datum/antagonist/antag as anything in antag_datums)
		level = max(level, antag.get_form_skill_level(skill_type))
	return level

/datum/mind/proc/get_skills_for_skills_select()
	var/skills = list()
	var/list/antag_skills = GLOB.antag_skills
	var/datum/job/current_job
	if(current.job)
		current_job = SSjobs.GetJob(current.job)
	var/is_antag = HAS_TRAIT(src, TRAIT_HAS_ANTAG_SKILLS)
	var/basic_skill = is_antag || !current_job? SKILL_LEVEL_BASIC : SKILL_LEVEL_NONE
	var/list/cached_neurotrainer_bonuses = active_neurotrainer_bonuses
	var/list/cached_selected_skills_levels = selected_skills_levels
	for(var/skill_name, skill_datum in GLOB.skills)
		var/datum/skill/skill = skill_datum
		var/datum/skill/skill_type = skill.type
		var/antag_skill_level = basic_skill
		if(is_antag)
			antag_skill_level = antag_skills[skill_type] || basic_skill
		var/job_skill = basic_skill
		if(current_job)
			job_skill = current_job.get_skill_level(skill_type, role_alt_title)
		if(job_alt_skills && (skill_type in job_alt_skills))
			job_skill = job_alt_skills[skill_type]
		var/level = max(job_skill, antag_skill_level)
		var/antag_bonus_level = get_antag_skill_bonus(skill_type)
		if(antag_bonus_level)
			level = max(level, antag_bonus_level)
		if(skill_type in cached_selected_skills_levels)
			level += cached_selected_skills_levels[skill_type]
		if(skill_type in cached_neurotrainer_bonuses)
			level = min(level + cached_neurotrainer_bonuses[skill_type], SKILL_LEVEL_LEGEND)
		skills[skill_type] = level

	return skills


/datum/mind/proc/recalculate_skills(ref_job = current.job)
	selected_skills_levels = list()
	var/datum/job/current_job
	if(ref_job)
		current_job = SSjobs.GetJob(ref_job)
	var/is_antag = HAS_TRAIT(src, TRAIT_HAS_ANTAG_SKILLS)
	refresh_skills(ref_job)
	var/job_free_skill_points = current_job?.base_free_skill_point || DEFAULT_FREE_POINTS
	var/survival_series = get_survival_series_for_mind(src)
	var/survival_skill_points = get_survival_skill_points(survival_series)
	free_skill_points = job_free_skill_points + (is_antag ? BASIC_ANTAG_SKILL_POINTS_BONUS : 0) + survival_skill_points
	applied_survival_skill_points = survival_skill_points
	actual_free_skill_points = ACTUAL_FREE_SKILL_POINTS_NOT_SET
	if(!current_job)
		return
	discount_skill_category = current_job.discount_skill_category
	if(!is_antag)
		return
	discount_skill_category = list()
	discount_skill_category += current_job.discount_skill_category
	discount_skill_category |= GLOB.discount_categories_antag

/// Applies only the delta of survival series skill points, keeping chosen and spent points intact
/datum/mind/proc/refresh_survival_skill_points()
	if(isnull(applied_survival_skill_points))
		return
	var/new_skill_points = get_survival_skill_points(get_survival_series_for_mind(src))
	var/delta = new_skill_points - applied_survival_skill_points
	if(!delta)
		return
	applied_survival_skill_points = new_skill_points
	if(delta > 0)
		free_skill_points = max(free_skill_points + delta, 0)
		if(actual_free_skill_points != ACTUAL_FREE_SKILL_POINTS_NOT_SET)
			actual_free_skill_points = max(actual_free_skill_points + delta, 0)
		return
	var/remove = -delta
	if(remove > 0 && free_skill_points > 0)
		var/from_free = min(free_skill_points, remove)
		free_skill_points -= from_free
		remove -= from_free
	if(remove > 0 && actual_free_skill_points != ACTUAL_FREE_SKILL_POINTS_NOT_SET && actual_free_skill_points > 0)
		var/from_actual = min(actual_free_skill_points, remove)
		actual_free_skill_points -= from_actual
		remove -= from_actual

	if(remove <= 0 || !length(selected_skills_levels))
		return

	for(var/skill_type in selected_skills_levels)
		var/skill_level = selected_skills_levels[skill_type]
		var/reduction = min(skill_level, remove)
		if(reduction <= 0)
			continue
		selected_skills_levels[skill_type] = skill_level - reduction
		remove -= reduction
		if(remove <= 0)
			break

	if(current)
		refresh_skills()

/**
 * Returns the typepath of the highest-level skill on this mind.
 * Ties are resolved randomly. Returns null if the mind has no skills.
 */
/datum/mind/proc/get_highest_skill()
	var/highest_level = -1
	var/list/highest_skills = list()
	for(var/skill_type in skills)
		var/level = skills[skill_type]
		if(level > highest_level)
			highest_level = level
			highest_skills = list(skill_type)
		else if(level == highest_level)
			highest_skills += skill_type
	if(!length(highest_skills))
		return null
	return pick(highest_skills)
