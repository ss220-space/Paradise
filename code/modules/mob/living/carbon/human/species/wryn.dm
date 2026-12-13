/datum/species/wryn
	supports_field_trauma = TRUE
	name = SPECIES_WRYN
	name_plural = "Wryn"
	ru_genitive = "врина"
	icobase = 'icons/mob/human_races/r_wryn.dmi'
	deform = 'icons/mob/human_races/r_wryn.dmi'
	language = LANGUAGE_WRYN
	blacklisted = TRUE
	tail = "wryntail"
	eyes = "wryn_eyes_s"
	punchdamagehigh = 1
	warning_low_pressure = -300
	hazard_low_pressure = 1
	blurb = "The wryn (r-in, singular r-in) are a humanoid race that possess many bee-like features. Originating from Alveare they \
	have adapted extremely well to cold environments though have lost most of their muscles over generations.\
	In order to communicate and work with multi-species crew Wryn were forced to take on names. Wryn have tended towards using only \
	first names, these names are generally simplistic and easy to pronounce. Wryn have rarely had to communicate using their mouths, \
	so in order to integrate with the multi-species crew they have been taught broken sol?."

	cold_level_1 = 200 //Default 260 - Lower is better
	cold_level_2 = 150 //Default 200
	cold_level_3 = 115 //Default 120

	heat_level_1 = 300 //Default 360 - Higher is better
	heat_level_2 = 310 //Default 400
	heat_level_3 = 317 //Default 1000

	bodytemp_normal = 286

	has_organ = list(
		INTERNAL_ORGAN_HEART = /obj/item/organ/internal/heart/wryn,
		INTERNAL_ORGAN_BRAIN = /obj/item/organ/internal/brain/wryn,
		INTERNAL_ORGAN_EYES = /obj/item/organ/internal/eyes/wryn, //3 darksight.
		INTERNAL_ORGAN_EARS = /obj/item/organ/internal/ears/wryn,
		INTERNAL_ORGAN_APPENDIX = /obj/item/organ/internal/appendix,
		INTERNAL_ORGAN_HIVENODE = /obj/item/organ/internal/wryn/hivenode,
		INTERNAL_ORGAN_WAX_GLANDS = /obj/item/organ/internal/wryn/glands,
	)

	meat_type = /obj/item/reagent_containers/food/snacks/meat/humanoid/wryn

	has_limbs = list(
		BODY_ZONE_CHEST = list("path" = /obj/item/organ/external/chest/wryn),
		BODY_ZONE_PRECISE_GROIN =  list("path" = /obj/item/organ/external/groin/wryn),
		BODY_ZONE_HEAD = list("path" = /obj/item/organ/external/head/wryn),
		BODY_ZONE_L_ARM = list("path" = /obj/item/organ/external/arm),
		BODY_ZONE_R_ARM = list("path" = /obj/item/organ/external/arm/right),
		BODY_ZONE_L_LEG = list("path" = /obj/item/organ/external/leg),
		BODY_ZONE_R_LEG = list("path" = /obj/item/organ/external/leg/right),
		BODY_ZONE_PRECISE_L_HAND = list("path" = /obj/item/organ/external/hand),
		BODY_ZONE_PRECISE_R_HAND = list("path" = /obj/item/organ/external/hand/right),
		BODY_ZONE_PRECISE_L_FOOT = list("path" = /obj/item/organ/external/foot),
		BODY_ZONE_PRECISE_R_FOOT = list("path" = /obj/item/organ/external/foot/right),
		BODY_ZONE_TAIL = list("path" = /obj/item/organ/external/tail/wryn),
	)

	inherent_traits = list(
		TRAIT_HAS_LIPS,
		TRAIT_HAS_REGENERATION,
		TRAIT_NO_BREATH,
		TRAIT_NO_SCAN,
		TRAIT_TEMPERATURE_MOVEMENT,
		TRAIT_STRONG_PULLING,
		TRAIT_RESIST_COLD,
		TRAIT_LIVERLESS_METABOLISM,
	)
	clothing_flags = HAS_UNDERWEAR | HAS_UNDERSHIRT | HAS_SOCKS
	bodyflags = HAS_SKIN_COLOR | HAS_BODY_ACCESSORY

	dies_at_threshold = TRUE

	reagent_tag = ORGANIC
	base_color = "#704300"
	flesh_color = "#704300"
	blood_color = BLOOD_COLOR_WRYN
	blood_species = "Wryn"
	//Default styles for created mobs.
	default_hair = "Normal antennae"
	default_fhair = "Default mane"
	default_bodyacc = "Bee Tail"
	default_fhair_colour = "#704300"
	age_sheet = list(
		SPECIES_AGE_MIN = 15,
		SPECIES_AGE_MAX = 55,
		JOB_MIN_AGE_HIGH_ED = 22,
		JOB_MIN_AGE_COMMAND = 22,
	)

	max_select_skills = list(
		/datum/skill/general/carrying = 3,
		/datum/skill/combat/melee = 1,
		/datum/skill/combat/fists = 1,
		/datum/skill/engineering/building = 3,
		/datum/skill/engineering/construction = 3,
		/datum/skill/engineering/atmos = 1,
	)

/datum/species/wryn/on_species_gain(mob/living/carbon/human/H)
	. = ..()
	var/datum/action/innate/wryn/wryn_sting/wryn_sting = locate() in H.actions
	if(!wryn_sting)
		wryn_sting = new
		wryn_sting.Grant(H)

/datum/species/wryn/gain_muscles(mob/living/target, default, max_level, can_become_stronger)
	..(target, STRENGTH_LEVEL_WEAK, max_level, can_become_stronger)

/datum/species/wryn/on_species_loss(mob/living/carbon/human/H)
	. = ..()
	var/datum/action/innate/wryn/wryn_sting/wryn_sting = locate() in H.actions
	wryn_sting?.Remove(H)

/datum/species/wryn/after_equip_job(datum/job/J, mob/living/carbon/human/H)
	var/comb_deafness = H.client.prefs.speciesprefs

	if(comb_deafness)
		var/obj/item/organ/internal/wryn/hivenode/node = H.get_int_organ(/obj/item/organ/internal/wryn/hivenode)
		qdel(node)

/* Wryn Sting Action Begin */

/datum/action/innate/wryn
	name = "wryn action"
	button_icon = 'icons/mob/actions/actions_wryn.dmi'
	background_icon_state = "bg_wryn"
	button_icon = 'icons/mob/actions/actions_wryn.dmi'

//Define the Sting Action
/datum/action/innate/wryn/wryn_sting
	name = "Жало врина"
	desc = "Подготовка жала к ужаливанию."
	button_icon_state = "sting_off"		//Default Button State
	check_flags = AB_CHECK_LYING|AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED
	var/button_on = FALSE

//What happens when you click the Button?
/datum/action/innate/wryn/wryn_sting/Trigger(mob/clicker, trigger_flags)
	if(!..())
		return
	var/mob/living/carbon/user = owner
	if((HAS_TRAIT(user, TRAIT_RESTRAINED) && user.pulledby) || user.buckled) //Is your Wryn restrained, pulled, or buckled? No stinging!
		user.balloon_alert(user, "слишком мало места!")
		return
	if(user.wear_suit)	//Is your Wryn wearing a Hardsuit or a Laboat that's blocking their Stinger?
		user.balloon_alert(user, "снимите верхнюю одежду!")
		return
	if(user.getStaminaLoss() >= 50)	//Does your Wryn have enough Stamina to sting?
		user.balloon_alert(user, "вы устали!")

		return
	else
		button_on = TRUE
		UpdateButtonIcon()
		select_target(user)

//Update the Button Icon
/datum/action/innate/wryn/wryn_sting/UpdateButtonIcon()
	if(button_on)
		button_icon_state = "sting_on"
		name = "Жало врина \[ГОТОВО\]"
	else
		button_icon_state = "sting_off"
		name = "Жало врина"
	..()

//Select a Target from a List
/datum/action/innate/wryn/wryn_sting/proc/select_target(mob/living/carbon/human/user)
	var/list/names = list()
	for(var/mob/living/carbon/human/M in orange(1))
		names += M
	if(!LAZYLEN(names)) //No one's around!
		user.balloon_alert(user, "вокруг некого ужалить!")
		return
	var/target = tgui_input_list(user, "Выберите цель: ", "Цель укуса", names)
	if(!target) // user didn't chose target
		user.balloon_alert(user, "вокруг некого ужалить!")
		user.visible_message(span_warning("[user] втягивает своё жало."))
		button_on = FALSE
		UpdateButtonIcon()
		return
	else			//Get ready, aim, fire!
		user.visible_message(span_warning(" [user] собирается применить жало!"))
		sting_target(user, target)
	return

//What does the Wryn Sting do?
/datum/action/innate/wryn/wryn_sting/proc/sting_target(mob/living/carbon/human/user, mob/living/carbon/human/target)
	button_on = FALSE					//For when we Update the Button Icon
	if(!(target in orange(1, user)))	//Dang, did they get away?
		user.balloon_alert(user, "слишком далеко от цели!")
		user.visible_message(span_warning("[user] втягивает своё жало."))

		UpdateButtonIcon()
		return
	else								//Nah, that chump is still here! Sting 'em! Sting 'em good!
		var/obj/item/organ/external/organ = target.get_organ(pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT, BODY_ZONE_PRECISE_GROIN))
		to_chat(user, span_danger("Вы жалите [target] в [organ]!"))
		user.visible_message(span_danger("[user] жалит [target] в [organ]! "))
		user.adjustStaminaLoss(20)		//You can't sting infinitely, Wryn - take some Stamina loss
		var/dam = rand(3, 7)
		target.apply_damage(dam, BRUTE, organ)
		playsound(user.loc, 'sound/weapons/bladeslice.ogg', 50, FALSE)
		add_attack_logs(user, target, "Stung by Wryn Stinger - [dam] Brute damage to [organ].")
		if(HAS_TRAIT(target, TRAIT_RESTRAINED))			//Apply tiny BURN damage if target is restrained
			if(prob(50))
				user.apply_damage(2, BURN, target)
				to_chat(target, span_danger("Вы ощущаете небольшое жжение! Ауч!"))
				user.visible_message(span_danger("[user] выглядит ужаленным!"))
		UpdateButtonIcon()
		return

/* Wryn Sting Action End */

/datum/species/wryn/handle_death(gibbed, mob/living/carbon/human/H)
	if(!(H.get_int_organ(/obj/item/organ/internal/wryn/hivenode)))
		return

	for(var/mob/living/carbon/C in GLOB.alive_mob_list)
		if(C.get_int_organ(/obj/item/organ/internal/wryn/hivenode))
			to_chat(C, span_danger("<b>Ваши усики дрожат, когда вас одолевает боль...</b>"))
			to_chat(C, span_danger("Такое ощущение, что частичка вас умерла.")) // This is bullshit

/datum/species/wryn/harm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	var/obj/item/organ/internal/wryn/hivenode/node = target.get_int_organ(/obj/item/organ/internal/wryn/hivenode)
	if(target.handcuffed && node && user.zone_selected == BODY_ZONE_HEAD)
		switch(alert(user, "Вы хотите вырвать усики этому существу?", "OH SHIT", "Да", "Нет"))
			if("Да")
				user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] яростно отрывать усики [target]."))
				to_chat(target, span_danger("<b>[user] схватил[GEND_A_O_I(user)] ваши усики и яростно тян[PLUR_ET_UT(user)] их!<b>"))
				if(do_after(user, 25 SECONDS, target, NONE))
					node.remove(target)
					node.forceMove(get_turf(target))
					to_chat(user, span_notice("Вы слышите громкий хруст, когда безжалостно отрываете усики [target]."))
					to_chat(target, span_danger("Вы слышите невыносимый хруст, когда [user] вырыва[PLUR_ET_YUT(user)] усики из вашей головы."))
					to_chat(target, span_danger("<b>Стало так тихо...</b>"))

					add_attack_logs(user, target, "Antennae removed")
				return 0
			if("Нет")
				..()
	else
		..()

/mob/living/carbon/human/proc/adjustWax(amount)
	var/obj/item/organ/internal/wryn/glands/glands = get_int_organ(/obj/item/organ/internal/wryn/glands)
	if(!glands) return
	glands.wax = clamp(glands.wax + amount, 0, 75)
	return 1

/mob/living/carbon/human/proc/getWax()
	var/obj/item/organ/internal/wryn/glands/glands = get_int_organ(/obj/item/organ/internal/wryn/glands)
	if(!glands) return 0
	return glands.wax

/mob/living/carbon/human/proc/toggle_producing()
	var/obj/item/organ/internal/wryn/glands/glands = get_int_organ(/obj/item/organ/internal/wryn/glands)
	if(glands)
		to_chat(usr, span_notice("Вы [glands.producing ? "расслабляете" : "напрягаете"] восковые железы"))
		glands.producing = !glands.producing

/mob/living/carbon/human/proc/get_producing()
	var/obj/item/organ/internal/wryn/glands/glands = get_int_organ(/obj/item/organ/internal/wryn/glands)
	return glands ? glands.producing : FALSE

/datum/species/wryn/compressor_grind(location)
	new /obj/item/reagent_containers/honeycomb(location)
