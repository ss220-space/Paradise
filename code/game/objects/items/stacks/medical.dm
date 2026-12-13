/obj/item/stack/medical
	name = "medical pack"
	singular_name = "medical pack"
	icon = 'icons/obj/medicine/packs.dmi'
	amount = 6
	max_amount = 6
	w_class = WEIGHT_CLASS_TINY
	full_w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	resistance_flags = FLAMMABLE
	max_integrity = 40
	/// Wound-specific intervention for ordinary humans.
	var/field_care
	/// A sealed charge can dispense one dose. Cyborg tools draw the same dose from energy.
	var/topical_reagent
	var/topical_dose = FIELD_WOUND_DOSE
	var/heal_brute = 0
	var/heal_burn = 0
	var/self_delay = 2 SECONDS
	/// Some things give a special prompt, do we want to bypass some checks in parent?
	var/unique_handling = FALSE
	var/stop_bleeding = 0
	var/bleedsuppress = 0
	var/use_duration = 1 SECONDS
	var/use_flags = DA_IGNORE_USER_LOC_CHANGE | DA_IGNORE_LYING
	merge_type = null // do not merge if not defined in subtype

/// Keep sealed, single-ingredient charges in sync when stacks split, merge or are restored.
/obj/item/stack/proc/sync_sealed_doses(reagent_type, dose)
	if(is_cyborg)
		return
	if(!reagents)
		create_reagents(max_amount * dose)
	var/difference = amount * dose - reagents.get_reagent_amount(reagent_type)
	if(difference > 0)
		reagents.add_reagent(reagent_type, difference, no_react = TRUE)
	else if(difference < 0)
		reagents.remove_reagent(reagent_type, -difference, TRUE)

/obj/item/stack/medical/update_weight()
	. = ..()
	if(topical_reagent)
		sync_sealed_doses(topical_reagent, topical_dose)

/obj/item/stack/medical/examine(mob/user)
	. = ..()
	if(topical_reagent)
		var/datum/reagent/medicine/medicine = GLOB.chemical_reagents_list[topical_reagent]
		. += span_notice("[medicine.name] — [topical_dose] ед. на одно применение. Осталось применений — [get_amount()].")

/obj/item/stack/medical/can_merge(obj/item/stack/check, inhand = FALSE)
	var/obj/item/storage/box/field_kit/kit = loc
	if(istype(kit) && kit.restoring_stock)
		return FALSE
	return ..() && check.merge_type == merge_type

/obj/item/stack/medical/vars_to_save()
	return ..() + NAMEOF(src, amount)

/obj/item/stack/medical/deserialize(list/data)
	. = ..()
	update_weight()
	update_icon(UPDATE_ICON_STATE)

/obj/item/stack/medical/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	var/mob/living/carbon/human/patient = part.owner
	if(!field_care || !patient.uses_field_trauma() || !get_amount() || !helper.IsAdvancedToolUser() || isgolem(patient) || patient.covered_with_thick_material(part.limb_zone))
		return FALSE
	if(!wound && symbol != "bleed" && symbol != "dressing")
		return FALSE
	if(field_care == "emergency")
		return !part.is_robotic() && part.open == ORGAN_CLOSED && part.surface_bleeding() > part.bleedsuppress && (wound ? wound.bleeding() : symbol == "bleed")
	if(!wound && field_care == "suture" && !can_suture_vessel(part))
		return FALSE
	return can_treat_field_wound(part, wound || part)

/obj/item/stack/medical/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	apply_medical(part.owner, helper, part.limb_zone, part, wound || part)

/obj/item/stack/medical/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE, obj/item/organ/external/treatment_part)
	return apply_medical(target, user, def_zone, treatment_part)

/// Direct clicks can still use automatic targeting and the wound picker.
/obj/item/stack/medical/proc/apply_medical(mob/living/target, mob/living/user, def_zone, obj/item/organ/external/treatment_part, datum/requested)
	. = ATTACK_CHAIN_PROCEED

	if(!iscarbon(target) && !isanimal(target))
		target.balloon_alert(user, "неподходящая цель!")
		return .

	if(!user.IsAdvancedToolUser())
		target.balloon_alert(user, "вы слишком неуклюжи для этого!")
		return .

	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		var/selected_zone = treatment_part?.limb_zone || get_priority_targeting(target, user, def_zone)
		var/obj/item/organ/external/affecting = human_target.get_organ(selected_zone)

		if(isgolem(human_target))
			target.balloon_alert(user, "неподходящая цель!")
			return .

		if(human_target.covered_with_thick_material(selected_zone))
			target.balloon_alert(user, "часть тела чем-то перекрыта!")
			return .

		if(!affecting)
			target.balloon_alert(user, "часть тела отсутствует!")
			return .

		if(affecting.is_robotic())
			target.balloon_alert(user, "часть тела неорганическая!")
			return .

		var/targeted = !isnull(requested)
		var/datum/selected_wound
		var/field_treatment = field_care && human_target.uses_field_trauma()
		if(field_treatment)
			if(field_care == "emergency" || (requested && field_care == "wrap"))
				selected_wound = affecting
			else if(requested)
				selected_wound = requested
			else
				selected_wound = choose_field_wound(user, affecting)
			if(!selected_wound)
				target.balloon_alert(user, "нет выбранной раны!")
				return .
			if(QDELETED(src) || !user.Adjacent(target) || !user.Adjacent(src) || user.incapacitated || affecting.owner != target)
				return .
		CALCULATE_SKILL_MOD(user, HEAL_DURATION_MOD, skill_duration_mod)
		if(human_target == user && !unique_handling)
			user.visible_message(
				span_notice("[user] применя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [affecting.declent_ru(PREPOSITIONAL)]."),
				ignored_mobs = user,
			)
			target.balloon_alert(user, "применение на [GLOB.body_zone[affecting.limb_zone][PREPOSITIONAL]]...")
			if(!do_after(human_target, self_delay * skill_duration_mod, human_target, use_flags, max_interact_count = 1))
				return .

			var/obj/item/organ/external/affecting_rechecked = human_target.get_organ(selected_zone)
			if(!affecting_rechecked)
				target.balloon_alert(user, "часть тела отсутствует!")
				return .

			if(human_target.covered_with_thick_material(selected_zone))
				target.balloon_alert(user, "часть тела чем-то перекрыта!")
				return .

			if(affecting_rechecked.is_robotic())
				target.balloon_alert(user, "часть тела неорганическая!")
				return .
		else
			user.visible_message(
				span_notice("[user] применя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [affecting.declent_ru(PREPOSITIONAL)] [human_target.declent_ru(PREPOSITIONAL)]."),
				ignored_mobs = user,
			)
			target.balloon_alert(user, "применение на [GLOB.body_zone[affecting.limb_zone][PREPOSITIONAL]] цели...")

			if(use_duration && !do_after(user, use_duration * skill_duration_mod, human_target))
				return .
		if(QDELETED(affecting) || affecting.owner != target || affecting.is_robotic() || human_target.covered_with_thick_material(selected_zone))
			return .
		if(field_treatment)
			if(targeted && (QDELETED(src) || QDELETED(requested) || user.get_active_hand() != src || !human_target.can_use_doll_action(user, affecting) || !human_target.IsReachableBy(user)))
				return .
			if(requested && requested != affecting && !can_treat_field_wound(affecting, requested))
				return .
			if(QDELETED(src) || !human_target.uses_field_trauma() || affecting.open != ORGAN_CLOSED || !finish_field_care(user, human_target, affecting, selected_wound))
				return .
		return .|ATTACK_CHAIN_SUCCESS

	if(isanimal(target))
		var/mob/living/simple_animal/critter = target
		if(!(critter.healable))
			target.balloon_alert(user, "неподходящая цель!")
			return .
		if(critter.health == critter.maxHealth)
			target.balloon_alert(user, "цель не нуждается в лечении!")
			return .
		if(heal_brute < 1)
			target.balloon_alert(user, "применение бессмысленно!")
			return .
		if(!use(1))
			return .
		CALCULATE_SKILL_MOD(user, HEAL_AMOUNT_MOD, skill_amount_mod)
		critter.heal_organ_damage(heal_brute * skill_amount_mod, heal_burn)
		user.visible_message(
			span_notice("[user] применя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [critter.declent_ru(PREPOSITIONAL)]."),
			ignored_mobs = user,
		)
		target.balloon_alert(user, "применение на цели...")

		return .|ATTACK_CHAIN_SUCCESS

	if(!use(1))
		return .

	CALCULATE_SKILL_MOD(user, HEAL_AMOUNT_MOD, skill_amount_mod)
	target.heal_organ_damage(heal_brute * skill_amount_mod, heal_burn * skill_amount_mod)

	user.visible_message(
		span_notice("[user] применя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [target.declent_ru(PREPOSITIONAL)]."),
		ignored_mobs = user,
	)
	target.balloon_alert(user, "применено")

	return .|ATTACK_CHAIN_SUCCESS

/obj/item/stack/medical/proc/can_suture_vessel(obj/item/organ/external/part)
	var/mob/living/carbon/human/patient = part.owner
	return !part.has_arterial_bleeding() || part.tourniquet || part.bleedsuppress || part.has_assisted_pressure() || patient.left_hand_bleed_suppress_lib == part || patient.right_hand_bleed_suppress_lib == part

/obj/item/stack/medical/proc/can_treat_field_wound(obj/item/organ/external/part, datum/choice)
	if(part.is_robotic() || part.open != ORGAN_CLOSED || !choice || QDELETED(choice))
		return FALSE
	if(choice == part)
		if(field_care == "suture")
			return part.bleeding_amount > 0
		return field_care != "burn" && stop_bleeding && part.bleeding_amount > 0 && !part.bleedsuppress
	var/datum/field_wound/wound = choice
	if(!(wound in part.field_wounds))
		return FALSE
	if(field_care == "suture")
		return wound.can_suture()
	if(wound.operating)
		return FALSE
	if(topical_reagent)
		// Ointment supplies half a course. Permit a second application once the first is spent.
		if(field_care == "burn" && wound.covered && wound.reagents)
			return FALSE
		return wound.topical_capacity(GLOB.chemical_reagents_list[topical_reagent]) > 0
	if(wound.covered)
		return FALSE
	if(field_care == "wrap" && wound.reagents)
		return TRUE
	if(wound.closed)
		return FALSE
	if(istype(wound, /datum/field_wound/burn))
		return field_care == "burn" || field_care == "both"
	return field_care != "burn" && (wound.open_rate || heal_brute)

/obj/item/stack/medical/proc/field_care_options(obj/item/organ/external/part)
	var/list/options = list()
	if(can_treat_field_wound(part, part))
		options[part.has_arterial_bleeding() ? "Повреждённый крупный сосуд" : "Наружное кровотечение"] = part
	for(var/i in 1 to length(part.field_wounds))
		var/datum/field_wound/wound = part.field_wounds[i]
		if(can_treat_field_wound(part, wound))
			options["[i]. [wound.describe(part)]"] = wound
	return options

/obj/item/stack/medical/proc/wrap_targets(obj/item/organ/external/part)
	var/list/sources = list()
	if(can_treat_field_wound(part, part))
		sources += part
	for(var/datum/field_wound/wound as anything in part.field_wounds)
		if(can_treat_field_wound(part, wound))
			sources += wound
	return sources

/obj/item/stack/medical/proc/choose_field_wound(mob/living/user, obj/item/organ/external/part)
	if(field_care == "wrap")
		return length(wrap_targets(part)) ? part : null
	var/list/options = field_care_options(part)
	if(!length(options))
		return null
	if(length(options) == 1 || !user.client)
		return options[options[1]]
	var/choice = tgui_input_list(user, "Какую травму обработать?", part.declent_ru_base(NOMINATIVE), options)
	return options[choice]

/obj/item/stack/medical/proc/finish_field_care(mob/living/user, mob/living/carbon/human/patient, obj/item/organ/external/part, datum/choice)
	if(field_care == "emergency")
		var/list/sources = list()
		for(var/obj/item/organ/external/limb as anything in patient.bodyparts)
			if(limb.open == ORGAN_CLOSED && !limb.is_robotic() && limb.surface_bleeding() > limb.bleedsuppress)
				sources += limb
		if(!length(sources) || !use(1))
			return FALSE
		for(var/obj/item/organ/external/limb as anything in sources)
			limb.suppress_bloodloss(user, patient, bleedsuppress, stop_bleeding)
			for(var/datum/field_wound/wound as anything in limb.field_wounds)
				if(wound.bleeding())
					wound.covered = TRUE
	else if(field_care == "wrap")
		// Recheck the actual sources after do_after; another medic may already have dressed them.
		var/list/sources = wrap_targets(part)
		if(choice != part || !length(sources) || !use(1))
			return FALSE
		for(var/datum/source as anything in sources)
			if(source == part)
				part.suppress_bloodloss(user, patient, bleedsuppress, stop_bleeding)
			else
				var/datum/field_wound/wound = source
				wound.covered = TRUE
	else
		if(!can_treat_field_wound(part, choice))
			return FALSE
		if(choice == part && field_care == "suture" && !can_suture_vessel(part))
			patient.balloon_alert(user, "сначала прижмите или перевяжите рану!")
			return FALSE
		// The last use can delete the stack. Read the dose before consuming it.
		var/datum/reagent/medicine/medicine = GLOB.chemical_reagents_list[topical_reagent]
		var/dose = topical_dose
		if(medicine && !is_cyborg && reagents.get_reagent_amount(topical_reagent) < dose)
			return FALSE
		if(!use(1))
			return FALSE
		if(choice == part)
			if(field_care == "suture")
				part.bleeding_amount = 0
				part.bleedsuppress = 0
			else
				part.suppress_bloodloss(user, patient, bleedsuppress, stop_bleeding)
		else
			var/datum/field_wound/wound = choice
			if(medicine)
				wound.apply_topical(medicine, dose)
			if(field_care == "spray")
				playsound(user, 'sound/effects/spray.ogg', 35, TRUE)
				patient.balloon_alert(user, "мембрана распылена")
				SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
				return TRUE
			if(field_care == "suture")
				wound.suture()
			else
				wound.covered = TRUE
	patient.balloon_alert(user, field_care == "suture" ? "наложены швы" : "повязка наложена")
	playsound(user, field_care == "burn" ? 'sound/items/ointment_spreading.ogg' : 'sound/items/bandage.ogg', 30, TRUE)
	patient.UpdateDamageIcon()
	if(field_care == "wrap")
		if(patient.healthdoll)
			patient.update_pain_doll()
		if(SSblood.external_bleed_rate(part, TRUE))
			to_chat(user, span_warning("Кровь продолжает проступать сквозь повязку."))
	return TRUE

/obj/item/stack/medical/proc/human_heal(mob/living/carbon/human/target, mob/user, obj/item/organ/external/affecting)
	if(!affecting)
		affecting = target.get_organ(get_priority_targeting(target, user))

	target.balloon_alert(user, "применено")
	CALCULATE_SKILL_MOD(user, HEAL_AMOUNT_MOD, skill_amount_mod)
	var/rembrute = max(0, heal_brute * skill_amount_mod - affecting.brute_dam) // Maxed with 0 since heal_damage let you pass in a negative value
	var/remburn = max(0, heal_burn * skill_amount_mod - affecting.burn_dam) // And deduct it from their health (aka deal damage)
	var/nrembrute = rembrute
	var/nremburn = remburn
	var/should_update_health = FALSE
	var/update_damage_icon = NONE
	var/affecting_brute_was = affecting.brute_dam
	var/affecting_burn_was = affecting.burn_dam
	update_damage_icon |= affecting.heal_damage(heal_brute * skill_amount_mod, heal_burn * skill_amount_mod, updating_health = FALSE)
	if(affecting.brute_dam != affecting_brute_was || affecting.burn_dam != affecting_burn_was)
		should_update_health = TRUE
	var/list/achildlist
	if(LAZYLEN(affecting.children))
		achildlist = affecting.children.Copy()
	var/parenthealed = FALSE
	while(!target.uses_field_trauma() && rembrute + remburn > 0) // Don't bother if there's not enough leftover heal
		var/obj/item/organ/external/organ
		if(LAZYLEN(achildlist))
			organ = pick_n_take(achildlist) // Pick a random children and then remove it from the list
		else if(affecting.parent && !parenthealed) // If there's a parent and no healing attempt was made on it
			organ = affecting.parent
			parenthealed = TRUE
		else
			break // If the organ have no child left and no parent / parent healed, break
		if(organ.is_robotic() || organ.open) // Ignore robotic or open limb
			continue
		else if(!organ.brute_dam && !organ.burn_dam) // Ignore undamaged limb
			continue
		nrembrute = max(0, rembrute - organ.brute_dam) // Deduct the healed damage from the remain
		nremburn = max(0, remburn - organ.burn_dam)
		var/brute_was = organ.brute_dam
		var/burn_was = organ.burn_dam
		update_damage_icon |= organ.heal_damage(rembrute, remburn, updating_health = FALSE)
		if(organ.brute_dam != brute_was || organ.burn_dam != burn_was)
			should_update_health = TRUE
		rembrute = nrembrute
		remburn = nremburn
		user.visible_message(
			span_notice("[user] применя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [affecting.declent_ru(PREPOSITIONAL)] [target.declent_ru(GENITIVE)]."),
			ignored_mobs = user,
		)
		target.balloon_alert(user, "применение на [GLOB.body_zone[affecting.limb_zone][PREPOSITIONAL]] цели")
	if(should_update_health)
		target.updatehealth("[name] heal")
	if(update_damage_icon)
		target.UpdateDamageIcon()

/obj/item/stack/medical/can_merge(obj/item/stack/check, inhand)
	if(check.type != merge_type)
		return FALSE
	. = ..()

/obj/item/stack/medical/attack_self(mob/user)
	attack(user, user, null, user.zone_selected)

// MARK: Targeting filter

/obj/item/stack/medical/proc/get_priority_targeting(mob/living/target, mob/living/user, def_zone)
	return def_zone || user.zone_selected

/obj/item/stack/medical/proc/get_priority_targeting_by_filter(mob/living/target, mob/living/user, filter_proc)
	. = user.zone_selected
	if(!ishuman(target))
		return

	if(user.client && !(user.client.prefs.toggles2 & PREFTOGGLE_2_AUTO_AIM_MEDICINE))
		return //disabled from preferences

	var/mob/living/carbon/human/human_target = target
	var/obj/item/organ/external/target_bodypart = target.get_organ(user.zone_selected)
	if(field_care && human_target.uses_field_trauma())
		if(length(target_bodypart?.field_wounds) || target_bodypart?.bleeding_amount || field_care == "emergency")
			return
		for(var/obj/item/organ/external/part as anything in human_target.bodyparts)
			if(!part.is_robotic() && length(field_care_options(part)))
				return part.limb_zone
		return
	var/accept = call(src, filter_proc)(arglist(list(current = target_bodypart, max = null)))
	if(accept) //selected zone are accepted, no auto priority
		return

	for(var/obj/item/organ/external/affecting as anything in human_target.bodyparts)
		accept = call(src, filter_proc)(arglist(list(current = affecting, max = target_bodypart)))
		if(accept)
			target_bodypart = affecting

	if(!target_bodypart)
		return

	return target_bodypart.limb_zone

/obj/item/stack/medical/proc/filter_max_bleeding_bodypart(obj/item/organ/external/current, obj/item/organ/external/max)
	if(!current)
		return FALSE
	if(current.is_robotic() || current.bleeding_amount <= 0 || current.bleeding_amount <= current.bleedsuppress)
		return FALSE
	if(!max)
		return TRUE
	if(current.bleeding_amount > max.bleeding_amount)
		return TRUE
	return FALSE

/obj/item/stack/medical/proc/filter_max_brute_damage_bodypart(obj/item/organ/external/current, obj/item/organ/external/max)
	if(!current)
		return FALSE
	if(current.is_robotic() || current.brute_dam <= 0)
		return FALSE
	if(!max)
		return TRUE
	if(current.brute_dam > max.brute_dam)
		return TRUE
	return FALSE

/obj/item/stack/medical/proc/filter_max_burn_damage_bodypart(obj/item/organ/external/current, obj/item/organ/external/max)
	if(!current)
		return FALSE
	if(current.is_robotic() || current.burn_dam <= 0)
		return FALSE
	if(!max)
		return TRUE
	if(current.burn_dam > max.burn_dam)
		return TRUE
	return FALSE

/obj/item/stack/medical/proc/filter_max_damage_bodypart(obj/item/organ/external/current, obj/item/organ/external/max)
	if(!current)
		return FALSE
	if(current.is_robotic() || current.burn_dam <= 0 && current.brute_dam <= 0)
		return FALSE
	if(!max)
		return TRUE
	if(current.burn_dam + current.brute_dam > max.burn_dam + max.brute_dam)
		return TRUE
	return FALSE

// MARK: Bruise Packs

/obj/item/stack/medical/bruise_pack
	field_care = "wrap"
	name = "roll of gauze"
	singular_name = "gauze length"
	desc = "Отрезок марли, скатанный в аккуратный рулон с фиксаторами на конце. \
			Одним отрезком можно перевязать наружные раны на выбранной части тела."
	icon_state = "gauze_3"
	item_state = "gauze"
	origin_tech = "biotech=2"
	heal_brute = 10
	bleedsuppress = 2
	stop_bleeding = 180 SECONDS
	energy_type = /datum/robot_energy_storage/medical
	merge_type = /obj/item/stack/medical/bruise_pack
	custom_price = PAYCHECK_MIN * 0.4

/obj/item/stack/medical/bruise_pack/get_ru_names()
	return alist(
		NOMINATIVE = "рулон марли",
		GENITIVE = "рулона марли",
		DATIVE = "рулону марли",
		ACCUSATIVE = "рулон марли",
		INSTRUMENTAL = "рулоном марли",
		PREPOSITIONAL = "рулоне марли"
	)

/obj/item/stack/medical/bruise_pack/syndicate
	energy_type = /datum/robot_energy_storage/medical/syndicate

/obj/item/stack/medical/bruise_pack/attackby(obj/item/item, mob/user, params)
	if(item.sharp)
		add_fingerprint(user)
		var/atom/drop_loc = drop_location()
		if(!use(2))
			balloon_alert(user, "слишком мало для разрезания!")
			return ATTACK_CHAIN_PROCEED
		var/obj/item/stack/sheet/cloth/cloth = new(drop_loc)
		cloth.add_fingerprint(user)
		user.visible_message(
			span_notice("[user] разреза[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на куски ткани, используя [item.declent_ru(ACCUSATIVE)]."),
			blind_message = span_hear("Вы слышите звук рвущейся ткани."),
			ignored_mobs = user,
		)
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/item/stack/medical/bruise_pack/update_icon_state()
	icon_state = "gauze_[amount >= 5 ? 3 : (amount >= 3 ? 2 : 1)]"

/obj/item/stack/medical/bruise_pack/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target))
		return ..()
	var/obj/item/organ/external/affecting = target.get_organ(get_priority_targeting(target, user, def_zone))
	. = ..(target, user, params, def_zone, skip_attack_anim, affecting)
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || QDELETED(affecting))
		return ATTACK_CHAIN_PROCEED
	if(target.uses_field_trauma())
		return .
	if(affecting.open != ORGAN_CLOSED)
		target.balloon_alert(user, "неэффективно для такой раны!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .
	if(!use(1))
		. &= ~ATTACK_CHAIN_SUCCESS
		return .
	playsound(user, 'sound/items/bandage.ogg', 30, TRUE)
	affecting.germ_level = 0
	if(stop_bleeding && affecting.bleeding_amount > affecting.bleedsuppress)	//so you can't stack bleed suppression
		affecting.suppress_bloodloss(user, target, bleedsuppress, stop_bleeding)
		var/obj/item/organ/external/addition_affecting = target.get_affecting_limb_bodypart(affecting)
		if(addition_affecting && !target.uses_field_trauma())
			addition_affecting.suppress_bloodloss(user, target, bleedsuppress, stop_bleeding)
	human_heal(target, user, affecting)
	target.UpdateDamageIcon()
	update_icon()

/obj/item/stack/medical/bruise_pack/get_priority_targeting(mob/living/target, mob/living/user, def_zone)
	var/mob/living/carbon/human/patient = target
	if(field_care == "wrap" && istype(patient) && patient.uses_field_trauma())
		return def_zone || user.zone_selected
	return get_priority_targeting_by_filter(target, user, PROC_REF(filter_max_bleeding_bodypart))

/obj/item/stack/medical/bruise_pack/improvised
	name = "improvised gauze"
	singular_name = "improvised gauze"
	desc = "Отрезок ткани, скатанный в некое подобие бинта. \
			Способен остановить кровотечение, но не более того."
	stop_bleeding = 90 SECONDS
	icon_state = "gauze_imp_3"
	merge_type = /obj/item/stack/medical/bruise_pack/improvised

/obj/item/stack/medical/bruise_pack/improvised/get_ru_names()
	return alist(
		NOMINATIVE = "импровизированный бинт",
		GENITIVE = "импровизированного бинта",
		DATIVE = "импровизированному бинту",
		ACCUSATIVE = "импровизированный бинт",
		INSTRUMENTAL = "импровизированным бинтом",
		PREPOSITIONAL = "импровизированном бинте"
	)

/obj/item/stack/medical/bruise_pack/improvised/update_icon_state()
	icon_state = "gauze_imp_[amount >= 5 ? 3 : (amount >= 3 ? 2 : 1)]"

/obj/item/stack/medical/bruise_pack/military
	field_care = "emergency"
	name = "military emergency bandage"
	singular_name = "emergency bandage"
	desc = "Специальный комплект для быстрой остановки кровотечения по всему телу. \
			Используется сотрудниками силовых и охранных структур."
	icon_state = "bandage"
	origin_tech = "biotech=2;combat=1"
	amount = 1
	max_amount = 1
	heal_brute = 0
	stop_bleeding = 300 SECONDS
	merge_type = /obj/item/stack/medical/bruise_pack/military
	custom_premium_price = PAYCHECK_CREW

/obj/item/stack/medical/bruise_pack/military/get_ru_names()
	return alist(
		NOMINATIVE = "военный перевязочный пакет",
		GENITIVE = "военного перевязочного пакета",
		DATIVE = "военному перевязочному пакету",
		ACCUSATIVE = "военный перевязочный пакет",
		INSTRUMENTAL = "военным перевязочным пакетом",
		PREPOSITIONAL = "военном перевязочном пакете",
	)

/obj/item/stack/medical/bruise_pack/military/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		return ATTACK_CHAIN_PROCEED
	return ..()

/obj/item/stack/medical/bruise_pack/military/update_icon_state()
	return

/obj/item/stack/medical/bruise_pack/military/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ..()
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || !ishuman(target))
		return .
	var/mob/living/carbon/human/patient = target
	if(patient.uses_field_trauma())
		return .
	var/list/all_zones = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
	for(var/select_def_zone in all_zones)
		var/obj/item/organ/external/affecting = target.get_organ(select_def_zone)
		if(affecting.open != ORGAN_CLOSED)
			continue
		if(affecting.bleeding_amount <= affecting.bleedsuppress)
			continue
		affecting.germ_level = 0
		if(affecting.bleeding_amount > affecting.bleedsuppress)
			affecting.suppress_bloodloss(user, target, bleedsuppress, stop_bleeding)
	use(1)
	if(!QDELETED(src))
		update_icon()
	return ATTACK_CHAIN_PROCEED

/obj/item/stack/medical/bruise_pack/membrane
	field_care = "spray"
	topical_reagent = /datum/reagent/medicine/healing_membrane
	name = "healing membrane spray"
	singular_name = "spray dose"
	desc = "Нажмите на себя или пациента и выберите рану на кукле состояния. Повязка ускоряет заживление. Во время операции одной дозой можно восстановить один открытый для обработки орган."
	icon_state = "brutegel"
	item_state = "traumakit"
	belt_icon = "advanced_trauma_kit"
	heal_brute = 20
	amount = 8
	max_amount = 8
	stop_bleeding = 0
	merge_type = /obj/item/stack/medical/bruise_pack/membrane
	use_flags = DA_IGNORE_LYING
	custom_price = PAYCHECK_MIN * 1.5

/obj/item/stack/medical/bruise_pack/membrane/get_ru_names()
	return alist(
		NOMINATIVE = "спрей с заживляющей мембраной",
		GENITIVE = "спрея с заживляющей мембраной",
		DATIVE = "спрею с заживляющей мембраной",
		ACCUSATIVE = "спрей с заживляющей мембраной",
		INSTRUMENTAL = "спреем с заживляющей мембраной",
		PREPOSITIONAL = "спрее с заживляющей мембраной",
	)

/obj/item/stack/medical/bruise_pack/membrane/update_icon_state()
	icon_state = initial(icon_state)

/obj/item/stack/medical/bruise_pack/membrane/syndicate
	energy_type = /datum/robot_energy_storage/medical/syndicate

/// Pick an exposed wound on the live doll. Only use_on_doll spends the dose.
/obj/item/stack/medical/bruise_pack/membrane/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target) || !target.uses_field_trauma() || !ishuman(user) || !user.IsAdvancedToolUser() || isgolem(target))
		return ..()
	if(!target.IsReachableBy(user) || (user != target && user.is_blind()))
		return ATTACK_CHAIN_PROCEED
	target.external_trauma_doll(user, window_only = TRUE)
	return ATTACK_CHAIN_PROCEED_SUCCESS

/obj/item/stack/medical/bruise_pack/membrane/get_priority_targeting(mob/living/target, mob/living/user)
	return get_priority_targeting_by_filter(target, user, PROC_REF(filter_max_brute_damage_bodypart))

// MARK: Ointment

/obj/item/stack/medical/ointment
	field_care = "burn"
	topical_reagent = /datum/reagent/medicine/silver_sulfadiazine
	topical_dose = FIELD_WOUND_DOSE / 2
	name = "ointment"
	desc = "Тюбик медицинской мази, предназначенной для местного применения при лечении ожогов различного характера. \
			Одна порция покрывает половину курса. При глубоком ожоге повторите нанесение после впитывания первой порции."
	gender = FEMALE
	singular_name = "ointment"
	icon_state = "ointment_3"
	origin_tech = "biotech=2"
	heal_burn = 10
	energy_type = /datum/robot_energy_storage/medical
	use_flags = DA_IGNORE_LYING
	merge_type = /obj/item/stack/medical/ointment
	custom_price = PAYCHECK_MIN * 0.4

/obj/item/stack/medical/ointment/get_ru_names()
	return alist(
		NOMINATIVE = "мазь от ожогов",
		GENITIVE = "мази от ожогов",
		DATIVE = "мази от ожогов",
		ACCUSATIVE = "мазь от ожогов",
		INSTRUMENTAL = "мазью от ожогов",
		PREPOSITIONAL = "мази от ожогов"
	)

/obj/item/stack/medical/ointment/get_priority_targeting(mob/living/target, mob/living/user)
	return get_priority_targeting_by_filter(target, user, PROC_REF(filter_max_burn_damage_bodypart))

/obj/item/stack/medical/ointment/syndicate
	energy_type = /datum/robot_energy_storage/medical/syndicate

/obj/item/stack/medical/ointment/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!ishuman(target))
		return ..()
	var/obj/item/organ/external/affecting = target.get_organ(get_priority_targeting(target, user, def_zone))
	. = ..(target, user, params, def_zone, skip_attack_anim, affecting)
	if(!ATTACK_CHAIN_SUCCESS_CHECK(.) || QDELETED(affecting))
		return ATTACK_CHAIN_PROCEED
	if(target.uses_field_trauma())
		return .
	if(affecting.open != ORGAN_CLOSED)
		target.balloon_alert(user, "неэффективно для такой раны!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	if(!use(1))
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	playsound(user, 'sound/items/ointment_spreading.ogg', 30, TRUE)

	affecting.germ_level = 0
	human_heal(target, user, affecting)
	target.UpdateDamageIcon()
	update_icon()

/obj/item/stack/medical/ointment/update_icon_state()
	icon_state = "ointment_[amount >= 5 ? 3 : (amount >= 3 ? 2 : 1)]"

/obj/item/stack/medical/ointment/burn_dressing
	topical_dose = FIELD_WOUND_DOSE
	name = "burn dressing"
	desc = "Защищает ожог и наносит полную дозу сульфадиазина серебра."
	singular_name = "burn dressing"
	gender = MALE
	icon_state = "regen_mesh_3"
	item_state = "burnkit"
	belt_icon = "advanced_burn_kit"
	heal_burn = 20
	amount = 8
	max_amount = 8
	merge_type = /obj/item/stack/medical/ointment/burn_dressing
	custom_price = PAYCHECK_MIN * 1.5

/obj/item/stack/medical/ointment/burn_dressing/get_ru_names()
	return alist(
		NOMINATIVE = "противоожоговая повязка",
		GENITIVE = "противоожоговой повязки",
		DATIVE = "противоожоговой повязке",
		ACCUSATIVE = "противоожоговую повязку",
		INSTRUMENTAL = "противоожоговой повязкой",
		PREPOSITIONAL = "противоожоговой повязке",
	)

/obj/item/stack/medical/ointment/burn_dressing/update_icon_state()
	icon_state = "regen_mesh_[amount > 5 ? 3 : (amount > 2 ? 2 : 1)]"

/obj/item/stack/medical/ointment/burn_dressing/syndicate
	energy_type = /datum/robot_energy_storage/medical/syndicate

// MARK: Medical Herbs

/obj/item/stack/medical/bruise_pack/comfrey
	field_care = "dress"
	name = "Comfrey leaf"
	singular_name = "Comfrey leaf"
	desc = "Крупный зелёный лист, покрытый шершавыми волосками. \
			Обладает противовоспалительным и обезболивающим эффектом при локальном применении, \
			ускоряет заживление тканей при механических повреждениях."
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "tea_aspera_leaves"
	color = "#378C61"
	stop_bleeding = 0
	heal_brute = 12
	drop_sound = 'sound/misc/moist_impact.ogg'
	mob_throw_hit_sound = 'sound/misc/moist_impact.ogg'
	hitsound = 'sound/misc/moist_impact.ogg'
	use_flags = DA_IGNORE_LYING
	merge_type = /obj/item/stack/medical/bruise_pack/comfrey
	var/max_heal = 30

/obj/item/stack/medical/bruise_pack/comfrey/get_ru_names()
	return alist(
		NOMINATIVE = "лист окопника",
		GENITIVE = "листа окопника",
		DATIVE = "листу окопника",
		ACCUSATIVE = "лист окопника",
		INSTRUMENTAL = "листом окопника",
		PREPOSITIONAL = "листе окопника"
	)

/obj/item/stack/medical/bruise_pack/comfrey/update_icon_state()
	return

/obj/item/stack/medical/bruise_pack/comfrey/get_priority_targeting(mob/living/target, mob/living/user)
	return get_priority_targeting_by_filter(target, user, PROC_REF(filter_max_brute_damage_bodypart))

/obj/item/stack/medical/ointment/aloe
	topical_reagent = null
	name = "Aloe Vera leaf"
	singular_name = "Aloe Vera leaf"
	desc = "Вытянутый лист зелёного цвета с маленькими колючками на краях. \
			Обладает увлажняющим и противовоспалительным эффектом при локальном применении, \
			ускоряет заживление тканей при термических повреждениях."
	gender = MALE
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "aloe"
	color = "#4CC5C7"
	heal_burn = 12
	merge_type = /obj/item/stack/medical/ointment/aloe
	var/max_heal = 30

/obj/item/stack/medical/ointment/aloe/get_ru_names()
	return alist(
		NOMINATIVE = "лист алоэ-вера",
		GENITIVE = "листа алоэ-вера",
		DATIVE = "листу алоэ-вера",
		ACCUSATIVE = "лист алоэ-вера",
		INSTRUMENTAL = "листом алоэ-вера",
		PREPOSITIONAL = "листе алоэ-вера"
	)

/obj/item/stack/medical/ointment/aloe/update_icon_state()
	return

// MARK: Splints

/obj/item/stack/medical/splint
	name = "medical splints"
	singular_name = "medical splint"
	desc = "Стандартная медицинская шина, предназначенная для \
			иммобилизации сломанных конечностей до получения полноценной медицинской помощи."
	gender = FEMALE
	icon_state = "splint"
	item_state = "splint"
	unique_handling = TRUE
	self_delay = 5 SECONDS
	use_duration = 3 SECONDS
	energy_type = /datum/robot_energy_storage/splint
	var/static/list/available_splint_zones = list(
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_R_FOOT,
	)
	use_flags = DA_IGNORE_LYING
	merge_type = /obj/item/stack/medical/splint
	custom_price = PAYCHECK_MIN

/obj/item/stack/medical/splint/get_ru_names()
	return alist(
		NOMINATIVE = "медицинская шина",
		GENITIVE = "медицинской шины",
		DATIVE = "медицинской шине",
		ACCUSATIVE = "медицинскую шину",
		INSTRUMENTAL = "медицинской шиной",
		PREPOSITIONAL = "медицинской шине"
	)

/obj/item/stack/medical/splint/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	if(!get_amount() || !helper.IsAdvancedToolUser() || isgolem(part.owner) || part.is_robotic() || part.owner.covered_with_thick_material(part.limb_zone))
		return FALSE
	// Do not diagnose concealed fractures when rendering a surface inspection.
	if(preview && symbol != "openbone" && symbol != "splint")
		return FALSE
	return (part.limb_zone in available_splint_zones) && part.has_fracture() && part.fracture.can_splint && (!part.is_splinted() || symbol == "splint")

/obj/item/stack/medical/splint/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	attack(part.owner, helper, def_zone = part.limb_zone)

/obj/item/stack/medical/splint/attack(mob/living/carbon/human/target, mob/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED

	if(!ishuman(target))
		return .

	var/selected_zone = get_priority_targeting(target, user, def_zone)
	var/obj/item/organ/external/affecting = target.get_organ(selected_zone)

	if(!affecting?.has_fracture())
		target.balloon_alert(user, "нечего фиксировать!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	. = ..(target, user, params, def_zone, skip_attack_anim, affecting)

	if(!ATTACK_CHAIN_SUCCESS_CHECK(.))
		return .

	if(!get_amount())
		target.balloon_alert(user, "недостаточно!")
		return ATTACK_CHAIN_PROCEED

	if(QDELETED(affecting) || affecting.owner != target || !affecting.has_fracture())
		return ATTACK_CHAIN_PROCEED
	if(!affecting.fracture.can_splint)
		target.balloon_alert(user, "сначала вправьте перелом!")
		return ATTACK_CHAIN_PROCEED
	if(!(affecting.limb_zone in available_splint_zones))
		target.balloon_alert(user, "не является конечностью!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	if(affecting.is_splinted())
		target.balloon_alert(user, "здесь уже есть шина!")
		if(tgui_alert(user, "Вы хотите снять шину с [affecting.declent_ru(GENITIVE)] [target.declent_ru(GENITIVE)]?", "Снятие шины", list("Да", "Нет")) != "Да" || !target.Adjacent(user) || affecting.owner != target)
			return ATTACK_CHAIN_BLOCKED_ALL
		affecting.remove_splint()
		target.balloon_alert(user, "шина снята")
		return .

	if(!use(1))
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	user.visible_message(
		span_notice("[user] накладыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [affecting.declent_ru(ACCUSATIVE)][target == user ? "" : " [target.declent_ru(GENITIVE)]"]."),
		ignored_mobs = user,
	)
	target.balloon_alert(user, "шина наложена")

	affecting.apply_splint()

/obj/item/stack/medical/splint/tribal
	name = "tribal splints"
	desc = "Примитивная медицинская шина, созданная из пары костей, перевязанных связками Наблюдателя. \
			Предназначена для иммобилизации сломанных конечностей до получения полноценной медицинской помощи, \
			если таковая вообще возможна в суровых условиях Лазиса."
	icon_state = "tribal_splint"
	self_delay = 10 SECONDS
	use_duration = 5 SECONDS
	merge_type = /obj/item/stack/medical/splint/tribal

/obj/item/stack/medical/splint/tribal/get_ru_names()
	return alist(
		NOMINATIVE = "костяная шина",
		GENITIVE = "костяной шины",
		DATIVE = "костяной шине",
		ACCUSATIVE = "костяную шину",
		INSTRUMENTAL = "костяной шиной",
		PREPOSITIONAL = "костяной шине",
	)

/obj/item/stack/medical/splint/makeshift
	name = "makeshift splints"
	desc = "Самодельная медицинская шина, созданная из пары деревянных палок, перевязанных кусками ткани. \
			Предназначена для иммобилизации сломанных конечностей до получения полноценной медицинской помощи. \
			Сильно уступает стандартным аналогам в плане качества."
	icon_state = "makeshift_splint"
	self_delay = 10 SECONDS
	use_duration = 5 SECONDS
	merge_type = /obj/item/stack/medical/splint/makeshift

/obj/item/stack/medical/splint/makeshift/get_ru_names()
	return alist(
		NOMINATIVE = "импровизированная шина",
		GENITIVE = "импровизированной шины",
		DATIVE = "импровизированной шине",
		ACCUSATIVE = "импровизированную шину",
		INSTRUMENTAL = "импровизированной шиной",
		PREPOSITIONAL = "импровизированной шине"
	)

// MARK: Suture

/obj/item/stack/medical/suture_thread
	field_care = "suture"
	name = "suture thread"
	singular_name = "suture thread"
	icon_state = "suture_3"
	item_state = "suture"
	origin_tech = "biotech=3"
	var/bleeding_heal = 5
	var/damage = 5
	use_flags = DA_IGNORE_LYING
	energy_type = /datum/robot_energy_storage/medical
	merge_type = /obj/item/stack/medical/suture_thread
	custom_price = PAYCHECK_MIN

/obj/item/stack/medical/suture_thread/get_ru_names()
	return alist(
		NOMINATIVE = "игла с шовной нитью",
		GENITIVE = "иглы с шовной нитью",
		DATIVE = "игле с шовной нитью",
		ACCUSATIVE = "иглу с шовной нитью",
		INSTRUMENTAL = "иглой с шовной нитью",
		PREPOSITIONAL = "игле с шовной нитью",
	)

/obj/item/stack/medical/suture_thread/update_icon_state()
	icon_state = "suture_[round_down((amount+1) / 2, 1)]"

/obj/item/stack/medical/suture_thread/attack(mob/living/carbon/human/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED

	if(!ishuman(target))
		return .

	var/selected_zone = get_priority_targeting(target, user, def_zone)
	var/obj/item/organ/external/affecting = target.get_organ(selected_zone)

	if(!affecting)
		target.balloon_alert(user, "нет конечности!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	if(target.uses_field_trauma())
		return ..(target, user, params, def_zone, skip_attack_anim, affecting)

	if(affecting.bleeding_amount <= 0)
		target.balloon_alert(user, "нечего зашивать!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	. = ..(target, user, params, def_zone, skip_attack_anim, affecting)

	if(!ATTACK_CHAIN_SUCCESS_CHECK(.))
		return .

	if(QDELETED(affecting) || affecting.owner != target || !affecting.bleeding_amount || !get_amount())
		return ATTACK_CHAIN_PROCEED
	if(affecting.open != ORGAN_CLOSED)
		target.balloon_alert(user, "неэффективно для такой раны!")
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	if(!use(1))
		. &= ~ATTACK_CHAIN_SUCCESS
		return .

	affecting.germ_level = 0
	if(affecting.bleeding_amount > 0)	//so you can't stack bleed suppression
		CALCULATE_SKILL_MOD(user, HEAL_AMOUNT_MOD, skill_amount_mod)
		affecting.heal_bleeding(user, target, bleeding_heal * skill_amount_mod, damage)
		var/obj/item/organ/external/addition_affecting = target.get_affecting_limb_bodypart(affecting)
		if(addition_affecting && !target.uses_field_trauma())
			addition_affecting.heal_bleeding(user, target, bleeding_heal * skill_amount_mod, 0)
		target.updatehealth("[name] heal")
	target.balloon_alert(user, "рана зашита")
	target.UpdateDamageIcon()
	update_icon()

/obj/item/stack/medical/suture_thread/get_priority_targeting(mob/living/target, mob/living/user, def_zone)
	var/mob/living/carbon/human/patient = target
	if(istype(patient) && patient.uses_field_trauma())
		return def_zone || user.zone_selected
	return get_priority_targeting_by_filter(target, user, PROC_REF(filter_max_bleeding_bodypart))

/obj/item/stack/medical/suture_thread/advanced
	name = "surgical suture thread"
	singular_name = "advanced suture thread"
	icon_state = "advanced_suture"
	item_state = "advanced_suture"
	origin_tech = "biotech=5"
	amount = 10
	max_amount = 10
	heal_brute = 10
	bleeding_heal = 10
	damage = 0
	merge_type = /obj/item/stack/medical/suture_thread/advanced
	custom_premium_price = PAYCHECK_LOWER

/obj/item/stack/medical/suture_thread/advanced/get_ru_names()
	return alist(
		NOMINATIVE = "хирургическая игла с шовной нитью",
		GENITIVE = "хирургической иглы с шовной нитью",
		DATIVE = "хирургической игле с шовной нитью",
		ACCUSATIVE = "хирургическую иглу с шовной нитью",
		INSTRUMENTAL = "хирургической иглой с шовной нитью",
		PREPOSITIONAL = "хирургической игле с шовной нитью",
	)

/obj/item/stack/medical/suture_thread/advanced/update_icon_state()
	icon_state = "advanced_suture[amount < max_amount ? "_open" : ""]"

// MARK: Tourniquet
/obj/item/tourniquet
	name = "tourniquet"
	desc = "Медицинский турникет для экстренной остановки артериального и венозного кровотечения на конечностях. \
			Не предназначен для наложения на другие части тела. \
			Длительное использование без последующей медицинской помощи ведёт к некрозу тканей."
	icon = 'icons/obj/medicine/packs.dmi'
	icon_state = "tourniquet"
	item_state = "tourniquet"
	origin_tech = "biotech=3"
	w_class = WEIGHT_CLASS_TINY
	custom_price = PAYCHECK_MIN * 0.6
	/// Duration to apply self
	var/self_duration = 3 SECONDS
	/// Duration to apply other mobs
	var/other_duration = 1 SECONDS
	/// Removing duration
	var/remove_duration = 1 SECONDS
	/// Bodypart where applied tourniquet
	var/obj/item/organ/external/applied_bodypart = null
	/// Addition bodypart on which tourniquet is applied  (hand for arm, foot for leg)
	var/obj/item/organ/external/applied_addition_bodypart = null
	/// Relative restriction for the pressure-regulated model.
	var/ischemia_rate = 1

/obj/item/tourniquet/Destroy()
	detach()
	return ..()

/obj/item/tourniquet/proc/detach()
	if(applied_bodypart?.tourniquet == src)
		applied_bodypart.tourniquet = null
	if(applied_addition_bodypart?.tourniquet == src)
		applied_addition_bodypart.tourniquet = null
	applied_bodypart = null
	applied_addition_bodypart = null

/obj/item/tourniquet/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(applied_bodypart && loc != applied_bodypart)
		detach()

/obj/item/tourniquet/get_ru_names()
	return alist(
		NOMINATIVE = "турникет",
		GENITIVE = "турникета",
		DATIVE = "турникету",
		ACCUSATIVE = "турникет",
		INSTRUMENTAL = "турникетом",
		PREPOSITIONAL = "турникете"
	)

/obj/item/tourniquet/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return !applied_bodypart && !part.tourniquet && !part.is_robotic() && acceptable_zone(part.limb_zone) && (wound ? wound.bleeding() : symbol == "bleed")

/obj/item/tourniquet/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED
	if(!ishuman(target))
		return .

	var/zone = def_zone || user.zone_selected
	if(!acceptable_zone(zone))
		target.balloon_alert(user, "не является конечностью!")
		return .

	var/mob/living/carbon/human/human_target = target
	var/obj/item/organ/external/affecting = human_target.get_organ(zone)
	if(!affecting || affecting.is_robotic())
		return .
	var/obj/item/organ/external/addition_affecting = human_target.get_affecting_limb_bodypart(affecting)
	if(affecting.tourniquet)
		target.balloon_alert(user, "уже наложено!")
		return .

	if(human_target == user)
		if(!apply_to_self(human_target, affecting, addition_affecting))
			return .
	else if(!apply_to_other(user, human_target, affecting, addition_affecting))
		return .

	if(human_target.get_organ(affecting.limb_zone) != affecting || !user.transfer_item_to_loc(src, affecting))
		return .
	addition_affecting = human_target.get_affecting_limb_bodypart(affecting)
	affecting.tourniquet = src
	applied_bodypart = affecting
	if(addition_affecting)
		addition_affecting.tourniquet = src
		applied_addition_bodypart = addition_affecting

	target.balloon_alert_to_viewers("турникет наложен", "вы наложили турникет")
	target.UpdateDamageIcon()
	update_icon()

/obj/item/tourniquet/attack_self(mob/user)
	attack(user, user, null, user.zone_selected)

/obj/item/tourniquet/proc/apply_to_self(mob/living/carbon/human/user, obj/item/organ/external/affecting, obj/item/organ/external/addition_affecting)
	var/selected_zone = affecting.limb_zone

	user.visible_message(
		span_notice("[user] накладыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [affecting.declent_ru(ACCUSATIVE)]."),
		blind_message = span_hear("Вы слышите звук стягивания чего-то."),
		ignored_mobs = user,
	)
	balloon_alert(user, "наложение на [GLOB.body_zone[affecting.limb_zone][ACCUSATIVE]]...")

	CALCULATE_SKILL_MOD(user, HEAL_DURATION_MOD, skill_duration_mod)
	if(!do_after(user, self_duration * skill_duration_mod, user, DA_IGNORE_USER_LOC_CHANGE | DA_IGNORE_LYING) || applied_bodypart)
		return

	var/obj/item/organ/external/affecting_rechecked = user.get_organ(selected_zone)
	if(!affecting_rechecked)
		balloon_alert(user, "конечность отсутствует!")
		return

	if(affecting_rechecked.tourniquet)
		balloon_alert(user, "турникет уже наложен!")
		return

	if(affecting_rechecked.is_robotic())
		balloon_alert(user, "неорганическая конечность!")
		return

	return TRUE

/obj/item/tourniquet/proc/apply_to_other(mob/living/user, mob/living/carbon/human/human_target, obj/item/organ/external/affecting, obj/item/organ/external/addition_affecting)
	var/selected_zone = affecting.limb_zone

	user.visible_message(
		span_notice("[user] накладыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на [affecting.declent_ru(ACCUSATIVE)] [human_target.declent_ru(GENITIVE)]."),
		blind_message = span_hear("Вы слышите звук стягивания чего-то."),
		ignored_mobs = user,
	)
	human_target.balloon_alert(user, "наложение на [GLOB.body_zone[affecting.limb_zone][ACCUSATIVE]]...")

	CALCULATE_SKILL_MOD(user, HEAL_DURATION_MOD, skill_duration_mod)
	if(!do_after(user, other_duration * skill_duration_mod, human_target) || applied_bodypart)
		return

	var/obj/item/organ/external/affecting_rechecked = human_target.get_organ(selected_zone)
	if(!affecting_rechecked)
		human_target.balloon_alert(user, "конечность отсутствует!")
		return

	if(affecting_rechecked.tourniquet)
		human_target.balloon_alert(user, "турникет уже наложен!")
		return

	if(affecting_rechecked.is_robotic())
		human_target.balloon_alert(user, "неорганическая конечность!")
		return

	return TRUE

/obj/item/tourniquet/proc/remove_from_bodypart(mob/living/user)
	if(!applied_bodypart)
		return FALSE

	applied_bodypart.owner.balloon_alert(user, "снятие турникета...")
	CALCULATE_SKILL_MOD(user, HEAL_DURATION_MOD, skill_duration_mod)
	if(!do_after(user, remove_duration * skill_duration_mod, applied_bodypart.owner) || !applied_bodypart)
		return FALSE

	var/obj/item/organ/external/part = applied_bodypart
	part.owner?.balloon_alert(user, "турникет снят")
	detach()
	forceMove(part.drop_location())
	user.put_in_any_hand_if_possible(src)
	return TRUE

/obj/item/tourniquet/proc/acceptable_zone(zone_selected)
	// allow arms
	if(zone_selected == BODY_ZONE_L_ARM || zone_selected == BODY_ZONE_R_ARM)
		return TRUE
	// allow legs
	if(zone_selected == BODY_ZONE_L_LEG || zone_selected == BODY_ZONE_R_LEG)
		return TRUE
	// not accept for chest, groin, head
	return FALSE

/mob/living/carbon/human/proc/exists_tourniquet()
	for(var/obj/item/organ/external/affecting as anything in bodyparts)
		if(affecting.tourniquet)
			return TRUE

	return FALSE

/mob/living/carbon/human/proc/cut_all_tourniquets(mob/living/user)
	for(var/obj/item/organ/external/affecting as anything in bodyparts)
		if(!affecting.tourniquet)
			continue
		var/obj/item/tourniquet/tourniquet = affecting.tourniquet

		qdel(tourniquet)

/obj/item/tourniquet/makeshift
	name = "makeshift tourniquet"
	desc = "Импровизированный турникет для временной остановки кровотечения на конечностях. \
			Жутко неудобный, но со своей задачей справится. Не предназначен для длительного использования."
	icon_state = "makeshift_tourniquet"
	item_state = "makeshift_tourniquet"
	self_duration = 5 SECONDS
	other_duration = 3 SECONDS

/obj/item/tourniquet/makeshift/remove_from_bodypart(mob/living/user)
	if(..())
		QDEL_NULL(src)

/obj/item/tourniquet/makeshift/get_ru_names()
	return alist(
		NOMINATIVE = "самодельный турникет",
		GENITIVE = "самодельного турникета",
		DATIVE = "самодельному турникету",
		ACCUSATIVE = "самодельный турникет",
		INSTRUMENTAL = "самодельным турникетом",
		PREPOSITIONAL = "самодельном турникете"
	)

/obj/item/tourniquet/advanced
	name = "advanced tourniquet"
	desc = "Медицинский турникет нового поколения для экстренной остановки артериального и венозного кровотечения на конечностях. \
			Оснащён механизмом контроля давления, что повышает удобство применения и его эффективность по сравнению с аналогами. \
			Длительное использование без последующей медицинской помощи ведёт к некрозу тканей."
	icon_state = "advanced_tourniquet"
	item_state = "advanced_tourniquet"
	ischemia_rate = 0.6
	self_duration = 1 SECONDS
	custom_price = PAYCHECK_MIN * 1.2

/obj/item/tourniquet/advanced/get_ru_names()
	return alist(
		NOMINATIVE = "продвинутый турникет",
		GENITIVE = "продвинутого турникета",
		DATIVE = "продвинутому турникету",
		ACCUSATIVE = "продвинутый турникет",
		INSTRUMENTAL = "продвинутым турникетом",
		PREPOSITIONAL = "продвинутом турникете"
	)
