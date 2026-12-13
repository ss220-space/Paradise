/// How much of the overall reagent gets applied before loop
#define APPLICATOR_PRE_LOOP_RATIO 0.2

/obj/item/reagent_containers/applicator
	name = "auto-mender"
	desc = "Небольшое электронное устройство, предназначенное для местного применения лекарственных препаратов."
	gender = MALE
	icon = 'icons/map_icons/items/_item.dmi'
	greyscale_config = /datum/greyscale_config/mender
	greyscale_config_inhand_left = /datum/greyscale_config/mender_inhand_left
	greyscale_config_inhand_right = /datum/greyscale_config/mender_inhand_right
	greyscale_config_belt = /datum/greyscale_config/mender_belt
	greyscale_colors = COLOR_WHITE
	post_init_icon_state = "mender"
	icon_state = "/obj/item/reagent_containers/applicator"
	item_state = "mender"
	belt_icon = "mender"
	volume = 200
	has_variable_transfer_amount = FALSE
	visible_transfer_rate = FALSE
	resistance_flags = ACID_PROOF
	container_type = REFILLABLE | AMOUNT_VISIBLE | NO_SPLASH
	temperature_min = 270
	temperature_max = 350
	pass_open_check = TRUE
	custom_premium_price = PAYCHECK_LOWER
	// used for emagged version
	var/ignore_flags = FALSE
	// How much reagents it applies per cycle.
	var/applied_amount = 8
	// to prevent from spamming
	var/applying = FALSE
	// list of sound to play when applying reagents
	var/apply_sounds = SFX_MENDER

/obj/item/reagent_containers/applicator/get_ru_names()
	return alist(
		NOMINATIVE = "авто-мендер",
		GENITIVE = "авто-мендера",
		DATIVE = "авто-мендеру",
		ACCUSATIVE = "авто-мендер",
		INSTRUMENTAL = "авто-мендером",
		PREPOSITIONAL = "авто-мендере",
	)

/obj/item/reagent_containers/applicator/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	ignore_flags = TRUE
	if(user)
		balloon_alert(user, "протоколы безопасности взломаны")
	return TRUE

/obj/item/reagent_containers/applicator/on_reagent_change()
	if(!(obj_flags & EMAGGED))
		var/found_forbidden_reagent = FALSE
		for(var/datum/reagent/chem in reagents.reagent_list)
			if(!GLOB.safe_chem_applicator_list.Find(chem.type))
				reagents.del_reagent(chem.type)
				found_forbidden_reagent = TRUE
		if(found_forbidden_reagent)
			if(ismob(loc))
				to_chat(loc, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] определяет и удаляет недопустимое вещество."))
			else
				visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] определяет и удаляет недопустимое вещество."))
	update_appearance(UPDATE_OVERLAYS)

/obj/item/reagent_containers/applicator/update_overlays()
	. = ..()
	var/overlay_icon = 'icons/obj/chemical.dmi'
	if(reagents.total_volume)
		var/mutable_appearance/liquid_overlay = mutable_appearance(overlay_icon, "mender_liquid_overlay")
		liquid_overlay.color = get_color_matrix_from_reagents(reagents.reagent_list)
		. += liquid_overlay

	if(applying)
		var/mutable_appearance/applying_overlay = mutable_appearance(overlay_icon, "mender_applying_overlay")
		applying_overlay.color = greyscale_colors
		flick_overlay_view(applying_overlay, 1 SECONDS)

	var/reag_pct = round((reagents.total_volume / volume) * 100)
	var/mutable_appearance/applicator_bar = mutable_appearance(overlay_icon, "app_e")
	switch(reag_pct)
		if(51 to 100)
			applicator_bar.icon_state = "mender_ind_full"
		if(1 to 50)
			applicator_bar.icon_state = "mender_ind_low"
		if(0)
			applicator_bar.icon_state = "mender_ind_empty"

	. += applicator_bar

/obj/item/reagent_containers/applicator/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return !applying && reagents?.total_volume && can_treat_wound(part.owner, helper, part, wound)

/obj/item/reagent_containers/applicator/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	start_application(part.owner, helper, part.limb_zone, wound)

/obj/item/reagent_containers/applicator/attack(mob/living/carbon/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	return start_application(target, user, def_zone)

/obj/item/reagent_containers/applicator/proc/start_application(mob/living/carbon/target, mob/living/user, def_zone, datum/field_wound/requested)
	. = ATTACK_CHAIN_PROCEED

	if(!iscarbon(target) || !target.reagents)
		return .

	if(!reagents || !reagents.total_volume)
		balloon_alert(user, "пусто!")
		return .

	if(applying)
		balloon_alert(user, "уже используется!")
		return .

	def_zone ||= user.zone_selected
	var/mob/living/carbon/human/patient = target
	var/field_treatment = istype(patient) && patient.uses_field_trauma()
	var/local_only = field_treatment
	for(var/datum/reagent/medicine/ingredient as anything in reagents.reagent_list)
		if(!istype(ingredient) || !ingredient.wound_duration)
			local_only = FALSE
			break
	var/list/sites
	if(local_only)
		sites = treatment_queue(patient, user, def_zone, requested)
		if(!length(sites))
			balloon_alert(user, "нет доступных ран для обработки!")
			return .
	else if(!ignore_flags && !target.can_inject(user, TRUE, def_zone))
		return .

	if(target == user)
		target.visible_message(
			span_notice("[user] начина[PLUR_ET_YUT(user)] применять [declent_ru(ACCUSATIVE)] на себе."),
			span_notice("Вы начинаете применять [declent_ru(ACCUSATIVE)] на себе."),
		)
	else
		user.visible_message(
			span_notice("[user] начина[PLUR_ET_YUT(user)] применять [declent_ru(ACCUSATIVE)] на [target]."),
			span_notice("Вы начинаете применять [declent_ru(ACCUSATIVE)] на [target]."),
		)

	. |= ATTACK_CHAIN_SUCCESS

	applying = TRUE
	update_appearance(UPDATE_OVERLAYS)
	add_attack_logs(user, target, "Started mending with [src] containing ([reagents.log_list()])", ((obj_flags & EMAGGED) && !(reagents.harmless_helper())) ? null : ATKLOG_ALMOSTALL)
	var/cycle_count = 0
	CALCULATE_SKILL_MOD(user, HEAL_DURATION_MOD, skill_duration_mod)
	var/base_delay = (1 SECONDS) * skill_duration_mod
	if(local_only)
		for(var/datum/field_wound/wound as anything in sites)
			var/obj/item/organ/external/part = sites[wound]
			if(!can_treat_wound(patient, user, part, wound))
				continue
			var/ratio = application_ratio(patient, part)
			if(!do_after(user, (2 - ratio) * base_delay, patient) || QDELETED(src) || QDELETED(patient) || QDELETED(user) || !reagents?.total_volume)
				break
			if(user.get_active_hand() != src || !user.Adjacent(patient) || !patient.IsReachableBy(user))
				break
			if(can_treat_wound(patient, user, part, wound) && dose_wound(wound))
				cycle_count++
				SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
			if(QDELETED(src) || !reagents?.total_volume)
				break
		if(!cycle_count && !QDELETED(src) && !QDELETED(user))
			balloon_alert(user, "лекарство не нанесено")
	else
		var/ratio = application_ratio(target, istype(patient) ? patient.get_organ(def_zone) : null)
		apply_to(target, user, APPLICATOR_PRE_LOOP_RATIO * ratio, TRUE, def_zone)
		while(do_after(user, (2 - ratio) * base_delay, target))
			var/before = target.health
			apply_to(target, user, 1, FALSE, def_zone)
			cycle_count++
			if(field_treatment || before == target.health || !reagents.total_volume)
				break
	if(QDELETED(src))
		return .
	add_attack_logs(user, target, "Stopped mending after [cycle_count] cycles with [src] containing ([reagents.log_list()])", ((obj_flags & EMAGGED) && !(reagents.harmless_helper())) ? null : ATKLOG_ALMOSTALL)
	applying = FALSE
	update_appearance(UPDATE_OVERLAYS)
	if(local_only && !QDELETED(patient))
		SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)

/obj/item/reagent_containers/applicator/proc/application_ratio(mob/living/carbon/target, obj/item/organ/external/part)
	var/permeability = 1
	if(!ignore_flags)
		var/mob/living/carbon/human/patient = target
		permeability = istype(patient) ? patient.get_permeability_protection_organ(part) : 1 - target.get_permeability_protection()
	return clamp(permeability + reagents.get_average_clothing_pen(), 0, 1)

/obj/item/reagent_containers/applicator/proc/can_treat_wound(mob/living/carbon/human/patient, mob/living/user, obj/item/organ/external/part, datum/field_wound/wound)
	if(QDELETED(part) || part.owner != patient || !part.can_apply_topical(wound) || !has_topical_for(wound))
		return FALSE
	return ignore_flags || patient.can_inject(user, FALSE, part.limb_zone)

/// Keep the original wound references. New injuries during treatment need a new click.
/obj/item/reagent_containers/applicator/proc/treatment_queue(mob/living/carbon/human/patient, mob/living/user, def_zone, datum/field_wound/requested)
	var/list/sites = list()
	var/list/parts = patient.bodyparts.Copy()
	var/priority = parts.Find(patient.get_organ(def_zone))
	if(priority > 1)
		parts.Swap(1, priority)
	for(var/obj/item/organ/external/part as anything in parts)
		for(var/datum/field_wound/wound as anything in part.field_wounds)
			if(!can_treat_wound(patient, user, part, wound))
				continue
			if(wound == requested)
				sites.Insert(1, wound)
			sites[wound] = part
	return sites

/// Meter only what this site can absorb. No second dose is sent to the bloodstream.
/obj/item/reagent_containers/applicator/proc/dose_wound(datum/field_wound/wound)
	var/remaining = applied_amount
	for(var/datum/reagent/medicine/medicine in reagents.reagent_list.Copy())
		var/used = wound.apply_topical(medicine, min(medicine.volume, remaining))
		if(used)
			remaining -= used
			reagents.remove_reagent(medicine.type, used, TRUE)
		if(remaining <= 0)
			break
	if(remaining == applied_amount)
		return FALSE
	playsound(get_turf(src), pick(apply_sounds), 50, TRUE)
	return TRUE

/obj/item/reagent_containers/applicator/proc/apply_to(mob/living/carbon/target, mob/user, multiplier = 1, show_message = TRUE, def_zone)
	var/total_applied_amount = applied_amount * multiplier

	if(reagents?.total_volume)
		// An unlocked applicator can contain a mixture of local and systemic drugs.
		var/datum/reagents/portion = new(total_applied_amount)
		reagents.trans_to(portion, total_applied_amount, no_react = TRUE)
		portion.reaction(target, REAGENT_TOUCH, 1, show_message, TRUE, def_zone)
		var/mob/living/carbon/human/patient = target
		if(istype(patient) && patient.uses_field_trauma())
			for(var/datum/reagent/medicine/medicine in portion.reagent_list.Copy())
				if(medicine.wound_duration)
					portion.del_reagent(medicine.type)
		portion.trans_to(target, portion.total_volume * 0.5)
		qdel(portion)
		playsound(get_turf(src), pick(apply_sounds), 50, TRUE)

/obj/item/reagent_containers/applicator/brute
	name = "brute auto-mender"
	desc = "Небольшое электронное устройство, предназначенное для местного применения лекарственных препаратов. Эта версия — для заживления механических повреждений."
	icon_state = "/obj/item/reagent_containers/applicator/brute"
	greyscale_colors = COLOR_MENDER_BRUTE
	list_reagents = list(/datum/reagent/medicine/styptic_powder = 200)

/obj/item/reagent_containers/applicator/brute/get_ru_names()
	return alist(
		NOMINATIVE = "авто-мендер (Мех. Повреждения)",
		GENITIVE = "авто-мендера (Мех. Повреждения)",
		DATIVE = "авто-мендеру (Мех. Повреждения)",
		ACCUSATIVE = "авто-мендер (Мех. Повреждения)",
		INSTRUMENTAL = "авто-мендером (Мех. Повреждения)",
		PREPOSITIONAL = "авто-мендере (Мех. Повреждения)",
	)

/obj/item/reagent_containers/applicator/burn
	name = "burn auto-mender"
	desc = "Небольшое электронное устройство, предназначенное для местного применения лекарственных препаратов. Эта версия — для заживления термических повреждений."
	greyscale_colors = COLOR_MENDER_BURN
	icon_state = "/obj/item/reagent_containers/applicator/burn"
	list_reagents = list(/datum/reagent/medicine/silver_sulfadiazine = 200)

/obj/item/reagent_containers/applicator/burn/get_ru_names()
	return alist(
		NOMINATIVE = "авто-мендер (Терм. Повреждения)",
		GENITIVE = "авто-мендера (Терм. Повреждения)",
		DATIVE = "авто-мендеру (Терм. Повреждения)",
		ACCUSATIVE = "авто-мендер (Терм. Повреждения)",
		INSTRUMENTAL = "авто-мендером (Терм. Повреждения)",
		PREPOSITIONAL = "авто-мендере (Терм. Повреждения)",
	)

/obj/item/reagent_containers/applicator/dual
	name = "dual auto-mender"
	desc = "Небольшое электронное устройство, предназначенное для местного применения лекарственных препаратов. Эта версия — для заживления как механических, так и термических повреждений."
	greyscale_colors = COLOR_MENDER_DUAL
	icon_state = "/obj/item/reagent_containers/applicator/dual"
	list_reagents = list(/datum/reagent/medicine/synthflesh = 200)

/obj/item/reagent_containers/applicator/dual/get_ru_names()
	return alist(
		NOMINATIVE = "авто-мендер (Синт-плоть)",
		GENITIVE = "авто-мендера (Синт-плоть)",
		DATIVE = "авто-мендеру (Синт-плоть)",
		ACCUSATIVE = "авто-мендер (Синт-плоть)",
		INSTRUMENTAL = "авто-мендером (Синт-плоть)",
		PREPOSITIONAL = "авто-мендере (Синт-плоть)",
	)

/obj/item/reagent_containers/applicator/dual/syndi // It magically goes through hardsuits. Don't ask how.
	ignore_flags = TRUE

#undef APPLICATOR_PRE_LOOP_RATIO
