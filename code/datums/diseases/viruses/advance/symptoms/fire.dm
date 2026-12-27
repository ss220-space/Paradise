/*
//////////////////////////////////////

Spontaneous Combustion

	Slightly hidden.
	Lowers resistance tremendously.
	Decreases stage tremendously.
	Decreases transmittablity tremendously.
	Fatal Level.

Bonus
	Ignites infected mob.

//////////////////////////////////////
*/

/datum/symptom/fire

	name = "Самовозгорание"
	id = "fire"
	stealth = 1
	resistance = -4
	stage_speed = -4
	transmittable = -4
	level = 6
	severity = 5

/datum/symptom/fire/Activate(datum/disease/virus/advance/A)
	..()
	if(prob(SYMPTOM_ACTIVATION_PROB))
		var/mob/living/M = A.affected_mob
		switch(A.stage)
			if(3)
				warn_mob(M)
			if(4)
				Firestacks_stage_4(M, A)
				M.IgniteMob()
				to_chat(M, span_userdanger("Ваша кожа вспыхивает пламенем!"))
				M.emote("scream")
			if(5)
				Firestacks_stage_5(M, A)
				M.IgniteMob()
				to_chat(M, span_userdanger("Ваша кожа превращается в адское пламя!"))
				M.emote("scream")
	return

/datum/symptom/fire/proc/warn_mob(mob/living/living_mob)
	if(prob(33.33))
		living_mob.show_message(span_hear("Вы слышите треск."), type = EMOTE_AUDIBLE)
	else
		if(HAS_TRAIT(living_mob, TRAIT_ANOSMIA)) //Anosmia quirk holder can't smell anything.
			to_chat(living_mob, span_warning("Вам стало жарко."))
		else
			to_chat(living_mob, span_warning("[pick("Вам стало жарко.", "Вы чувствуете запах дыма.")]"))

/datum/symptom/fire/proc/Firestacks_stage_4(mob/living/M, datum/disease/virus/advance/A)
	var/get_stacks = max((sqrtor0(20 + A.totalStageSpeed() * 2)) - (sqrtor0(16 + A.totalStealth())), 1)
	M.adjust_fire_stacks(get_stacks)
	M.adjustFireLoss(get_stacks * 0.5)
	return 1

/datum/symptom/fire/proc/Firestacks_stage_5(mob/living/M, datum/disease/virus/advance/A)
	var/get_stacks = max((sqrtor0(20 + A.totalStageSpeed() * 3))-(sqrtor0(16 + A.totalStealth())), 1)
	M.adjust_fire_stacks(get_stacks)
	M.adjustFireLoss(get_stacks)
	return 1
