//Radiation storms occur when the station passes through an irradiated area, and irradiate anyone not standing in protected areas (maintenance, emergency storage, etc.)
/datum/weather/rad_storm
	name = "radiation storm"
	desc = "A cloud of intense radiation passes through the area dealing rad damage to those who are unprotected."

	telegraph_duration = 400
	telegraph_message = span_danger_alt("The air begins to grow warm.")

	weather_message = span_userdanger_alt("<i>You feel waves of heat wash over you! Find shelter!</i>")
	weather_overlay = "ash_storm"
	weather_duration_lower = 600
	weather_color = "green"
	weather_sound = 'sound/announcer/bloblarm.ogg'
	use_glow = FALSE

	end_duration = 100
	end_message = span_notice_alt("The air seems to be cooling off again.")
	var/pre_maint_all_access
	/// TRUE while a deferred revoke is pending, so a repeated end() cannot arm a second timer.
	var/revoke_scheduled = FALSE
	/// Id of the pending deferred revoke, so Destroy() can cancel it when the storm is deleted early.
	var/revoke_timer
	/// TRUE if this storm opened maintenance access and therefore owes the world a revoke.
	/// Kept apart from [pre_maint_all_access] so a later normal finish cannot revoke access that was
	/// already open before the storm started.
	var/opened_maint_access = FALSE
	area_type = /area
	protected_areas = list(
		/area/station/maintenance,
		/area/station/ai/upload/chamber,
		/area/station/ai/satellite/chamber,
		/area/station/commons/sleep,
		/area/station/security/brig,
		/area/shuttle,
		/area/coldcolony/malta/maintenance,
		/area/coldcolony/malta/turret_protected,
		/area/coldcolony/malta/outer/roadblock,
		/area/coldcolony/malta/resid_serv/crew_quarters/sleep,
		/area/coldcolony/malta/security/brig,
		/area/coldcolony/malta/security/securehallway,
		/area/coldcolony/malta/hallway/cargo_escape/exit,
		/area/planetoid/caves,
	)

	immunity_type = TRAIT_RADSTORM_IMMUNE

	weather_flags = (WEATHER_MOBS | WEATHER_INDOORS)

	/// Chance we get a negative mutation, if we fail we get a positive one
	var/negative_mutation_chance = 90
	/// Chance we mutate
	var/mutate_chance = 40
	var/radiation_treshhold = RAD_MEDIUM_INSULATION

/datum/weather/rad_storm/endless
	weather_duration_upper = 10 HOURS

/datum/weather/rad_storm/telegraph(list/weather_data)
	. = ..(weather_data)
	// Aborted telegraph: do not raise the alarm or open maintenance access for a storm that never starts.
	if(!.)
		return FALSE
	status_alarm(TRUE)
	pre_maint_all_access = SSmapping.maint_all_access
	if(SSmapping.maint_all_access)
		return TRUE

	opened_maint_access = TRUE
	SSmapping.make_maint_all_access()
	return TRUE

/datum/weather/rad_storm/can_weather_act_mob(mob/living/mob_to_check)
	if(!prob(40))
		return FALSE
	return ..()

/datum/weather/rad_storm/weather_act_mob(mob/living/living)
	if(!prob(mutate_chance))
		return

	if(!ishuman(living) || HAS_TRAIT(living, TRAIT_GODMODE))
		return

	var/mob/living/carbon/human/human = living
	if(HAS_TRAIT(human, TRAIT_RADIMMUNE) || HAS_TRAIT(human, TRAIT_NO_RADIATION_EFFECTS))
		return

	if(SSradiation.wearing_rad_protected_clothing(human))
		return

	radiation_pulse(get_turf(human), 1, radiation_treshhold, chance = 30)

	randmuti(human)

	if(prob(50))
		do_mutate(human)

/datum/weather/rad_storm/proc/do_mutate(mob/living/carbon/human/mutant)
	if(prob(negative_mutation_chance))
		randmutb(mutant)
	else
		randmutg(mutant)
	mutant.check_genes(MUTCHK_FORCED)

/datum/weather/rad_storm/end()
	. = ..()
	if(!.)
		return

	if(pre_maint_all_access)
		GLOB.minor_announcement.announce(
			message = "Радиационная угроза миновала. Пожалуйста, вернитесь на свои рабочие места. Доступ к дверям будет немедленно восстановлен.",
			new_title = ANNOUNCE_ANOMALY_RU
		)
		// Nothing to hand back: the access was already open before this storm, so it is not ours to close.
		opened_maint_access = FALSE
		return

	GLOB.minor_announcement.announce(
		message = "Радиационная угроза миновала. Пожалуйста, вернитесь на свои рабочие места.",
		new_title = ANNOUNCE_ANOMALY_RU
	)
	// Bit of time to get out / break into somewhere. An early deletion skips this grace period and
	// closes the access in Destroy() immediately.
	schedule_revoke()

/// A storm removed early still owes the revoke, but unlike a normal finish it cannot wait out the
/// grace period, so close the access before the base cleanup runs.
/datum/weather/rad_storm/Destroy()
	if(revoke_timer)
		deltimer(revoke_timer)
		revoke_timer = null
	revoke_maint_access()
	return ..()

/// Defers the access revoke once. The timer is kept apart from [revert_effects], which the base
/// end() and Destroy() call for immediate cleanup.
/datum/weather/rad_storm/proc/schedule_revoke()
	if(revoke_scheduled || !opened_maint_access)
		return
	revoke_scheduled = TRUE
	revoke_timer = addtimer(CALLBACK(src, PROC_REF(revoke_maint_access)), 10 SECONDS, TIMER_UNIQUE|TIMER_STOPPABLE)

/// Restores maintenance access, and only if this storm is the one that opened it. Access that was
/// already open when the storm started stays open, as someone else requested it.
/datum/weather/rad_storm/proc/revoke_maint_access()
	revoke_timer = null
	revoke_scheduled = FALSE
	if(!opened_maint_access)
		return
	opened_maint_access = FALSE
	SSmapping.revoke_maint_all_access()

/// Only clears the alarm. The base end() and Destroy() both call this, but the access is handed
/// back by [schedule_revoke] after a normal finish and immediately by [Destroy] on early deletion.
/datum/weather/rad_storm/revert_effects()
	status_alarm(FALSE)

/datum/weather/rad_storm/proc/status_alarm(active)	//Makes the status displays show the radiation warning for those who missed the announcement.
	if(active)
		post_status(STATUS_DISPLAY_ALERT, "radiation")
	else
		post_status(STATUS_DISPLAY_TRANSFER_SHUTTLE_TIME)
