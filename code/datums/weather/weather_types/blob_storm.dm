//Spore storms of a blob occur when it reaches a critical mass. They infect everyone on the station with the blob.
/datum/weather/blob_storm
	name = "blob storm"
	desc = "Плотное облако из мельчайших спор блоба, проникающих через любую одежду."

	telegraph_duration = 2 SECONDS
	telegraph_message = span_danger_alt("Вы замечаете мелкие частицы в воздухе")

	weather_message = span_userdanger_alt("<i>Вы ощущаете поток неизвестных мелких частиц, которые проникают сквозь любую одежду. Спасти вас может только чудо.</i>")
	weather_overlay = "blob_storm"
	weather_duration_lower = 30 SECONDS
	weather_duration_upper = 1 MINUTES
	weather_color = COLOR_PALE_GREEN_GRAY
	overlay_layer = MOB_LAYER
	overlay_planes = list(GAME_PLANE)
	weather_sound = 'sound/magic/mutate.ogg'
	use_glow = FALSE

	end_duration = 10 SECONDS
	end_message = span_notice_alt("Поток частиц осел.")

	area_type = /area
	protected_areas = list(/area/space, /area/station/commons/sleep)

	immunity_type = TRAIT_BLOBSTORM_IMMUNE

	weather_flags = (WEATHER_MOBS | WEATHER_INDOORS)

/datum/weather/blob_storm/telegraph(list/weather_data)
	var/list/blobs = SSticker?.mode?.blobs[BLOB_GROUP_INFECTED] + SSticker?.mode?.blobs[BLOB_GROUP_OFFSPRINGS]
	var/color
	var/mass = 0
	for(var/datum/mind/blob in blobs)
		var/mob/camera/blob/overmind = blob.current
		if(QDELETED(overmind) || !istype(overmind) || overmind.stat == DEAD)
			continue
		if(length(overmind.blobs_legit) > mass)
			mass = overmind.blobs_legit.len
			color = overmind.blobstrain.color

	// The colour is picked before the telegraph so it is in place for update_areas() if it goes through.
	if(color)
		weather_color = color

	. = ..(weather_data)
	// Aborted telegraph: no biohazard alarm or announcement for a storm that never starts.
	if(!.)
		return FALSE
	status_alarm(TRUE)
	GLOB.major_announcement.announce(
		message = "Биологической угроза 5-го уровня достигла критической массы на борту [station_name()]. Выброс спор и массовое заражение неизбежно.",
		new_title = ANNOUNCE_BIOHAZARD_RU,
		new_sound = SSstation.announcer.get_rand_report_sound()
	)
	return TRUE

/datum/weather/blob_storm/can_weather_act_mob(mob/living/mob_to_check)
	if(prob(50))
		return FALSE
	if(QDELETED(mob_to_check) || mob_to_check.stat == DEAD)
		return FALSE
	if(!mob_to_check.mind || mob_to_check.mind.special_role == SPECIAL_ROLE_BLOB)
		return FALSE
	if(!mob_to_check.can_be_blob())
		return FALSE
	var/resist = mob_to_check.getarmor(attack_flag = BIO)
	if(!prob(max(0, min(100, 110 - resist))))
		return FALSE
	return ..()

/datum/weather/blob_storm/weather_act_mob(mob/living/target)
	var/datum_type = target.mind.get_blob_infected_type()
	var/datum/antagonist/blob_infected/blob_datum = new datum_type()
	blob_datum.add_to_mode = FALSE
	blob_datum.time_to_burst_hight = TIME_TO_BURST_MOUSE_HIGHT
	blob_datum.time_to_burst_low = TIME_TO_BURST_MOUSE_LOW
	target.mind.add_antag_datum(blob_datum)

/datum/weather/blob_storm/end()
	. = ..()
	if(!.)
		return
	if(!SSticker || !SSticker.mode)
		return
	status_alarm(FALSE)
	if(SSsecurity_level.get_current_level_as_number() != SEC_LEVEL_DELTA && SSticker.mode.blob_stage < BLOB_STAGE_END)
		SSticker.mode.start_blob_win()

/datum/weather/blob_storm/proc/status_alarm(active)
	if(active)
		post_status(STATUS_DISPLAY_ALERT, "bio")
	else
		post_status(STATUS_DISPLAY_TRANSFER_SHUTTLE_TIME)

/datum/weather/blob_storm/start()
	if(stage >= MAIN_STAGE)
		return
	stage = MAIN_STAGE
	if(SSsecurity_level.get_current_level_as_number() == SEC_LEVEL_DELTA)
		for(var/obj/machinery/nuclearbomb/bomb in SSmachines.get_by_type(/obj/machinery/nuclearbomb))
			if(bomb?.timing && is_station_level(bomb.z))
				INVOKE_ASYNC(bomb, TYPE_PROC_REF(/obj/machinery/nuclearbomb/,explode))
	update_areas()
	for(var/M in GLOB.player_list)
		var/turf/mob_turf = get_turf(M)
		if(mob_turf && (mob_turf.z in impacted_z_levels))
			if(weather_message && can_weather_act_mob(M))
				to_chat(M, weather_message)
			if(weather_sound)
				SEND_SOUND(M, sound(weather_sound))
	// Stored on the datum so Destroy() can cancel it: a deleted blob storm must not be called back.
	wind_down_timer = addtimer(CALLBACK(src, PROC_REF(wind_down)), weather_duration, TIMER_UNIQUE|TIMER_STOPPABLE|TIMER_OVERRIDE)
