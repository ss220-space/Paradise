
/obj/item/organ/internal/cyberimp/tail
	name = "Tail-mounted implant"
	desc = "You shoudn't see this! Immediately report to a coder."
	parent_organ_zone = BODY_ZONE_TAIL
	slot = INTERNAL_ORGAN_TAIL_DEVICE
	icon_state = "toolkit_generic"
	w_class = WEIGHT_CLASS_NORMAL
	actions_types = list(/datum/action/item_action/organ_action/toggle)
	var/sound_on = 'sound/mecha/mechmove03.ogg'
	var/sound_off = 'sound/mecha/mechmove03.ogg'
	var/implant_emp_downtime

// Syndi tail razorblade
/obj/item/organ/internal/cyberimp/tail/blade
	name = "tail razorblade implant"
	desc = "Razor sharp blade designed to be hidden inside the tail. Traditional design of House Eshie'Ssharahss, sold at every corner of the Empire."
	var/datum/action/innate/tail_cut/implant_ability = new
	var/biological = FALSE								// Used in examine
	var/activated = FALSE
	var/slash_strength = 35							// Implant damage
	var/stamina_damage = 0								// Stamina damage to others
	var/self_stamina_damage = 5							// Stamina damage to self
	var/damage_type = BRUTE								// BRUTE or BURN
	var/slash_sound = 'sound/weapons/bladeslice.ogg'	// A sound plays when you hit someone with tail_cut
	sound_on = 'sound/weapons/blade_dark_unsheath.ogg'	// Activation sound
	sound_off = 'sound/weapons/blade_dark_sheath.ogg'	// Deactivation sound
	icon_state = "tailimplant_blade"					// All tailblades sprites by @baldek
	origin_tech = "materials=6;combat=5;biotech=5;programming=3;syndicate=3;"

// NT tail laserblade
/obj/item/organ/internal/cyberimp/tail/blade/laser
	name = "tail laserblade implant"
	desc = "Лазерный клинок, скрытый в хвосте. Новейшая разработка дома Эши-Шарахс, выпущенная по эксклюзивному контракту с корпорацией Nanotrasen."

	slash_strength = 20
	stamina_damage = 10
	self_stamina_damage = 10
	damage_type = BURN
	slash_sound = 'sound/weapons/blade1.ogg'
	sound_on = 'sound/weapons/saberon.ogg'
	sound_off = 'sound/weapons/saberoff.ogg'
	icon_state = "tailimplant_laserblue"
	origin_tech = "materials=5;combat=5;biotech=5;powerstorage=4;"

/// Do not apply these fixed case forms to a subtype with a different initial name.
/obj/item/organ/internal/cyberimp/tail/blade/laser/get_ru_names()
	if(initial(name) != /obj/item/organ/internal/cyberimp/tail/blade/laser::name)
		return ..()
	return alist(
		NOMINATIVE = "имплант лазерного клинка хвоста",
		GENITIVE = "импланта лазерного клинка хвоста",
		DATIVE = "импланту лазерного клинка хвоста",
		ACCUSATIVE = "имплант лазерного клинка хвоста",
		INSTRUMENTAL = "имплантом лазерного клинка хвоста",
		PREPOSITIONAL = "импланте лазерного клинка хвоста",
	)

// Syndi tail laserblade
/obj/item/organ/internal/cyberimp/tail/blade/laser/syndi
	name = "overcharged laserblade implant"
	desc = "A laser blade designed to be hidden inside the tail. Design, stolen from House Eshie'Ssharahss and overcharged to be more powerful by the brightest minds of the Gorlex Marauders."

	slash_strength = 25
	stamina_damage = 20
	self_stamina_damage = 5
	icon_state = "tailimplant_laserred"
	origin_tech = "materials=6;combat=5;biotech=5;powerstorage=3;syndicate=2;"

/obj/item/organ/internal/cyberimp/tail/blade/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(activated)
		activated = FALSE
		playsound(owner.loc, sound_off, 50, TRUE)
		update_icon(UPDATE_ICON_STATE)

	if(owner)
		to_chat(owner, span_warning("Имплант лезвия отключился от воздействия ЭМИ!"))
		do_sparks(3, FALSE, owner)
		owner.update_action_buttons()

	implant_emp_downtime = TRUE
	addtimer(CALLBACK(src, PROC_REF(reset_cooldown)), 100 SECONDS) // 100 sec cooldown after EMP

/obj/item/organ/internal/cyberimp/tail/blade/proc/reset_cooldown()
	implant_emp_downtime = FALSE
	if(owner)
		owner.update_action_buttons()
		to_chat(owner, span_notice("Имплант лезвия вернулся в рабочее состояние."))

/obj/item/organ/internal/cyberimp/tail/blade/insert(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	. = ..()
	if(isunathi(M))
		return
	implant_ability.Grant(M)

/obj/item/organ/internal/cyberimp/tail/blade/remove(mob/living/carbon/M, special = ORGAN_MANIPULATION_DEFAULT)
	if(activated)
		owner.apply_damage(slash_strength, damage_type, BODY_ZONE_TAIL, sharp = TRUE)
		playsound(owner.loc, slash_sound, 40, TRUE)
		playsound(owner.loc, 'sound/effects/bone_break_5.ogg', 40, TRUE)
	implant_ability.Remove(owner)
	. = ..()

/obj/item/organ/internal/cyberimp/tail/blade/ui_action_click(mob/user, datum/action/action, leftclick)

	if(implant_emp_downtime) // 100 sec cooldown after EMP
		to_chat(owner, span_warning("Ваш имплант всё ещё перегружен после ЭМИ!"))
		return

	activated = !activated

	if(activated)
		playsound(owner.loc, sound_on, 50, TRUE)
		to_chat(owner, span_notice("Вы выдвинули лезвия из хвоста."))

	else
		playsound(owner.loc, sound_off, 50, TRUE)
		to_chat(owner, span_notice("Вы убрали лезвия."))

	update_icon(UPDATE_ICON_STATE)
	owner.update_action_buttons()

/obj/item/organ/internal/cyberimp/tail/blade/update_icon_state()
	if(activated)
		icon_state = "[initial(icon_state)]_active"
	else
		icon_state = "[initial(icon_state)]"

//organic buff
/obj/item/organ/internal/cyberimp/tail/blade/organic_upgrade
	name = "tail tumour"
	desc = "Небольшая странноватая опухоль, находящаяся в хвосте. На удивление, не делает ничего страшного, но значительно увеличивает мощность удара хвостом."
	icon_state = "roro core"
	slash_strength = 0
	stamina_damage = 24
	activated = TRUE
	actions_types = null
	emp_proof = TRUE
	slash_sound = 'sound/weapons/slash.ogg'
	biological = TRUE

/obj/item/organ/internal/cyberimp/tail/blade/organic_upgrade/get_ru_names()
	return alist(
		NOMINATIVE = "хвостовая опухоль",
		GENITIVE = "хвостовой опухоли",
		DATIVE = "хвостовой опухоли",
		ACCUSATIVE = "хвостовую опухоль",
		INSTRUMENTAL = "хвостовой опухолью",
		PREPOSITIONAL = "хвостовом сгустке",
	)

/obj/item/organ/internal/cyberimp/tail/blade/organic_upgrade/update_icon_state()
	return

/datum/action/innate/tail_cut
	name = "Взмах хвостом"
	button_icon_state = "tail_cut"
	check_flags = AB_CHECK_LYING|AB_CHECK_CONSCIOUS|AB_CHECK_INCAPACITATED|AB_CHECK_HANDS_BLOCKED|AB_CHECK_IMMOBILE

/datum/action/innate/tail_cut/Trigger(mob/clicker, trigger_flags)
	if(IsAvailable(feedback = TRUE))
		. = ..()

/datum/action/innate/tail_cut/Activate()
	var/mob/living/carbon/human/user = owner
	var/obj/item/organ/internal/cyberimp/tail/blade/implant = user.get_organ_slot(INTERNAL_ORGAN_TAIL_DEVICE)
	var/active_implant = FALSE
	var/type_of_damage = BRUTE // I did it only because I need attacklogs without exception
	var/damage_deal = 5 * user.physiology.tail_strength_mod

	if(user.next_click > world.time)
		return

	if(implant?.activated) // Prevents exception if you dont have the implant, but unathi
		active_implant = TRUE

	if(active_implant)
		type_of_damage = implant.damage_type
		damage_deal = implant.slash_strength

	if(user.getStaminaLoss() >= 50) // I want to move this to IsAvailable(), but haven't figured out how to synchronise stamina regen with update_action_buttons yet
		to_chat(user, span_warning("Вы слишком устали!"))
		return

	user.changeNext_click(CLICK_CD_MELEE)
	user.spin(10,1)

	// If the user has an implant, we take its values, if not, we take the values from the old unathi's tail_lash (unathi special)
	for(var/mob/living/C in orange(1))

		if(ishuman(C)) // Dealing damage to humans
			var/obj/item/organ/external/E = C.get_organ(pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT, BODY_ZONE_PRECISE_GROIN))

			if(E)
				var/target_armor = C.run_armor_check(E, MELEE)
				C.apply_damage(damage_deal, type_of_damage, E, target_armor, TRUE)
				C.apply_damage(active_implant ? implant.stamina_damage : 0, STAMINA)
				user.visible_message(
					span_danger("[user.declent_ru(NOMINATIVE)] бьёт хвостом [C.declent_ru(ACCUSATIVE)] по [E.declent_ru(DATIVE)]!"), \
					span_danger("Вы хлещете хвостом [C.declent_ru(ACCUSATIVE)] по [E.declent_ru(DATIVE)]!")
				)

				var/all_objectives = user?.mind?.get_all_objectives()
				if(C.mind && all_objectives)
					for(var/datum/objective/pain_hunter/objective in all_objectives)
						if(C.mind == objective.target)
							objective.take_damage(damage_deal, type_of_damage)

		else  // Dealing damage to simplemobs, silicons
			C.apply_damage(damage_deal, type_of_damage)

		user.adjustStaminaLoss(active_implant ? implant.self_stamina_damage : 15)
		playsound(user.loc, active_implant ? implant.slash_sound : 'sound/weapons/slash.ogg', 50, FALSE)
		add_attack_logs(user, C, "whips tail, dealing [damage_deal] [type_of_damage] damage!")

		if(HAS_TRAIT(user, TRAIT_RESTRAINED) && prob(50))
			user.Weaken(4 SECONDS)
			user.visible_message(
				span_danger("[user.declent_ru(NOMINATIVE)] теря[PLUR_ET_YUT(user)] равновесие!"),
				span_danger("Вы теряете равновесие!")
			)
			return

		if(user.getStaminaLoss() >= 60)
			to_chat(user, span_warning("Вы выбились из сил!"))
			return

/datum/action/innate/tail_cut/IsAvailable(feedback = FALSE)

	if(!..())
		return FALSE

	var/mob/living/carbon/human/user = owner
	var/obj/item/organ/internal/cyberimp/tail/blade/implant = user.get_organ_slot(INTERNAL_ORGAN_TAIL_DEVICE)
	if(!user.bodyparts_by_name[BODY_ZONE_TAIL])
		if(feedback)
			to_chat(user, span_warning("У вас НЕТ ХВОСТА!"))
		return FALSE

	var/active_implant = FALSE
	if(implant?.activated)
		active_implant = TRUE

	if(!istype(user.bodyparts_by_name[BODY_ZONE_TAIL], /obj/item/organ/external/tail/unathi) && !active_implant)
		if(feedback)
			to_chat(user, span_warning("У вас слабый хвост!"))
		return FALSE

	if((HAS_TRAIT(user, TRAIT_RESTRAINED) && user.pulledby) || user.buckled)
		if(feedback)
			to_chat(user, span_warning("Вам нужно больше свободы движений для взмаха хвостом!"))
		return FALSE

	if(user.next_click > world.time)
		if(feedback)
			to_chat(user, span_warning("Вы ещё не восстановились для следующего взмаха!"))
		return FALSE

	if(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		if(feedback)
			to_chat(user, span_warning("Вы не хотите никому навредить.."))
		return FALSE

	return TRUE
