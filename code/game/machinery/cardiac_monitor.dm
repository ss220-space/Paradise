/// A bedside speaker with its own phase and alarm channel. Only occupied stations are processed.
/datum/cardiac_monitor
	var/atom/movable/speaker
	var/mob/living/carbon/human/patient
	var/clock_factor
	var/next_beat
	var/datum/sound_token/flatline

/datum/cardiac_monitor/New(atom/movable/source, mob/living/carbon/human/occupant, slowdown = 1)
	..()
	speaker = source
	patient = occupant
	clock_factor = slowdown
	START_PROCESSING(SSfastprocess, src)
	process()

/datum/cardiac_monitor/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	QDEL_NULL(flatline)
	patient = null
	speaker = null
	return ..()

/// Null means the anatomy has no measurable cardiac system. Zero means a monitored heart has stopped.
/datum/cardiac_monitor/proc/pulse_rate()
	var/obj/item/organ/internal/heart/heart = patient.get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!istype(heart))
		return ispath(patient.dna?.species.has_organ[INTERNAL_ORGAN_HEART], /obj/item/organ/internal/heart) ? 0 : null
	if(patient.stat == DEAD || !heart.beating || heart.is_dead())
		return 0
	if(patient.uses_field_trauma() || heart.is_robotic() || HAS_TRAIT(patient, TRAIT_NO_BLOOD))
		return patient.field_heart_rate()
	var/reading = patient.get_pulse(GETPULSE_TOOL)
	return reading == ">250" ? 250 : text2num(reading)

/datum/cardiac_monitor/process()
	if(QDELETED(patient) || QDELETED(speaker))
		qdel(src)
		return PROCESS_KILL
	// A stopped or removed heart must interrupt the interval immediately. There is
	// no need to rescan reagents between scheduled beats of a running heart.
	if(!isnull(next_beat) && world.time < next_beat && patient.stat != DEAD)
		var/obj/item/organ/internal/heart/heart = patient.get_organ_slot(INTERNAL_ORGAN_HEART)
		if(istype(heart) && heart.beating && !heart.is_dead())
			return
	var/rate = pulse_rate()
	if(isnull(rate) || !rate)
		next_beat = null
		if(isnull(rate))
			QDEL_NULL(flatline)
		else if(!flatline)
			flatline = new(speaker, 'sound/machines/cardiac_flatline.wav', range = 6, volume = 28, loop_playback = TRUE)
		return
	QDEL_NULL(flatline)
	playsound(speaker, 'sound/machines/cardiac_pulse.wav', 30, FALSE, extrarange = 6 - SOUND_RANGE, use_reverb = FALSE)
	var/interval = (1 MINUTES) * clock_factor / rate
	// Preserve fractional beats across ticks. After lag, do not replay a backlog.
	next_beat = max(world.time, (isnull(next_beat) ? world.time : next_beat) + interval)
