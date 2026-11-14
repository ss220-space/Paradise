/**
 * Base class for spell targeting systems.
 */
/datum/spell_targeting
	/// The range of the spell; outer radius for aoe spells
	var/range = 7
	/// Can be SPELL_SELECTION_RANGE or SPELL_SELECTION_VIEW
	var/selection_type = SPELL_SELECTION_VIEW
	/// How many targets are allowed. INFINITY is used to target unlimited targets
	var/max_targets = 1
	/// Which type the targets have to be
	var/allowed_type = /mob/living/carbon/human
	/// If it includes user. Not always used in all spell_targeting objects
	var/include_user = FALSE
	/// Whether or not the targeting is done by intercepting a click or not
	var/use_intercept_click = FALSE
	/// Whether or not the spell will try to auto target first before setting up the intercept click
	var/try_auto_target = FALSE
	/// Whether or not the spell should use the turf of the user as starting point
	var/use_turf_of_user = FALSE
	/// If the spell should do an obstacle check from the user to the target.
	var/use_obstacle_check = FALSE

/datum/spell_targeting/proc/choose_targets(mob/user, datum/action/cooldown/spell/spell, params, atom/clicked_atom)
	return list()

/datum/spell_targeting/proc/valid_target(target, user, datum/action/cooldown/spell/spell, check_if_in_range = TRUE)
	return istype(target, allowed_type) && (include_user || target != user)

/datum/spell_targeting/proc/InterceptClickOn(mob/user, params, atom/A, datum/action/cooldown/spell/spell)
	var/list/targets = choose_targets(user, spell, params, A)
	if(length(targets))
		spell.try_perform(targets, user)
	return length(targets) > 0

/datum/spell_targeting/click
	use_intercept_click = TRUE
	try_auto_target = TRUE
	/// How big the radius around the clicked atom is to find suitable target. -1 is only the selected atom is considered
	var/click_radius = 1

/datum/spell_targeting/click/choose_targets(mob/user, datum/action/cooldown/spell/spell, params, atom/clicked_atom)
	var/list/targets = list()
	if(valid_target(clicked_atom, user, spell))
		targets.Add(clicked_atom)

	if(length(targets) >= max_targets || click_radius < 0)
		return targets

	for(var/atom/target in range(click_radius, clicked_atom) - clicked_atom)
		if(valid_target(target, user, spell))
			targets += target

	return targets