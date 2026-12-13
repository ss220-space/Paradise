/obj/item/reagent_containers/food/pill/patch
	name = "chemical patch"
	desc = "Химический пластырь, предназначенный для медленного ввода веществ в кровоток пациента через контакт с кожей."
	icon_state = "bandaid"
	item_state = "bandaid"
	volume = 20
	container_type = 0 //nooo my insta-kill patch!!!
	apply_type = REAGENT_TOUCH
	apply_method = "налепи"
	transfer_efficiency = 0.5 //patches aren't as effective at getting chemicals into the bloodstream.
	temperature_min = 270
	temperature_max = 350
	var/needs_to_apply_reagents = TRUE
	var/application_zone = null

/obj/item/reagent_containers/food/pill/patch/get_ru_names()
	return alist(
		NOMINATIVE = "пластырь",
		GENITIVE = "пластыря",
		DATIVE = "пластырю",
		ACCUSATIVE = "пластырь",
		INSTRUMENTAL = "пластырем",
		PREPOSITIONAL = "пластыре",
	)

/obj/item/reagent_containers/food/pill/patch/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return wound && part.owner.uses_field_trauma() && can_dress(part, wound) && part.owner.can_inject(helper, FALSE, part.limb_zone) && !HAS_TRAIT(src, TRAIT_NODROP)

/obj/item/reagent_containers/food/pill/patch/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	apply_patch(part.owner, helper, part.limb_zone, wound)

/obj/item/reagent_containers/food/pill/patch/attack(mob/living/carbon/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	return apply_patch(target, user, def_zone)

/obj/item/reagent_containers/food/pill/patch/proc/apply_patch(mob/living/carbon/target, mob/living/user, def_zone, datum/field_wound/requested)
	. = ATTACK_CHAIN_PROCEED
	if(!iscarbon(target))
		return .
	if(!user.can_unEquip(src))
		return .
	var/zone = def_zone || user.zone_selected
	if(!target.can_inject(user, FALSE, zone))
		return .
	var/targeted = !isnull(requested)
	bitesize = 0
	if(!target.eat(src, user) || !user.can_unEquip(src))
		return .
	if(targeted)
		var/mob/living/carbon/human/patient = target
		var/obj/item/organ/external/part = patient.get_organ(zone)
		if(user.get_active_hand() != src || !patient.can_use_doll_action(user, part) || !patient.IsReachableBy(user) || !can_use_on_doll(user, part, requested))
			return .
	if(!user.drop_transfer_item_to_loc(src, target))
		return .
	application_zone = zone
	if(ishuman(target))
		var/mob/living/carbon/human/patient = target
		if(patient.uses_field_trauma())
			var/obj/item/organ/external/part = patient.get_organ(zone)
			dress_wound(part, requested)
			// Deposit local drugs once. Only non-topical ingredients use the slow bloodstream path.
			for(var/datum/reagent/medicine/medicine in reagents.reagent_list.Copy())
				if(!medicine.wound_duration)
					continue
				if(part)
					patient.distribute_topical(medicine, medicine.volume, part)
				reagents.del_reagent(medicine.type)
	LAZYADD(target.processing_patches, src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/reagent_containers/food/pill/patch/proc/can_dress(obj/item/organ/external/part, datum/field_wound/wound)
	return part?.can_apply_topical(wound) && has_topical_for(wound)

/obj/item/reagent_containers/proc/has_topical_for(datum/field_wound/wound)
	for(var/datum/reagent/medicine/medicine in reagents.reagent_list)
		if(wound.topical_capacity(medicine))
			return TRUE
	return FALSE

/// Without an explicit site, dress the most severe compatible exposed injury.
/obj/item/reagent_containers/food/pill/patch/proc/dress_wound(obj/item/organ/external/part, datum/field_wound/requested)
	var/datum/field_wound/selected = requested
	if(!requested)
		for(var/datum/field_wound/wound as anything in part?.field_wounds)
			if(!wound.covered && can_dress(part, wound) && (!selected || wound.remaining_impact() > selected.remaining_impact()))
				selected = wound
	if(selected && !selected.covered && can_dress(part, selected))
		selected.covered = TRUE
		part.owner.UpdateDamageIcon()

/obj/item/reagent_containers/food/pill/patch/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	return // thanks inheritance again

/obj/item/reagent_containers/food/pill/patch/styptic
	name = "healing patch"
	desc = "Помогает при порезах и ушибах."
	icon_state = "bandaid2"
	instant_application = 1
	list_reagents = list(/datum/reagent/medicine/styptic_powder = 20)

/obj/item/reagent_containers/food/pill/patch/styptic/get_ru_names()
	return alist(
		NOMINATIVE = "пластырь (Мех. Повреждения)",
		GENITIVE = "пластыря (Мех. Повреждения)",
		DATIVE = "пластырю (Мех. Повреждения)",
		ACCUSATIVE = "пластырь (Мех. Повреждения)",
		INSTRUMENTAL = "пластырем (Мех. Повреждения)",
		PREPOSITIONAL = "пластыре (Мех. Повреждения)",
	)

/obj/item/reagent_containers/food/pill/patch/styptic/small
	name = "healing mini-patch"
	icon_state = "bandaid1"
	list_reagents = list(/datum/reagent/medicine/styptic_powder = 10)

/obj/item/reagent_containers/food/pill/patch/styptic/small/get_ru_names()
	return alist(
		NOMINATIVE = "мини-пластырь (Мех. Повреждения)",
		GENITIVE = "мини-пластыря (Мех. Повреждения)",
		DATIVE = "мини-пластырю (Мех. Повреждения)",
		ACCUSATIVE = "мини-пластырь (Мех. Повреждения)",
		INSTRUMENTAL = "мини-пластырем (Мех. Повреждения)",
		PREPOSITIONAL = "мини-пластыре (Мех. Повреждения)",
	)

/obj/item/reagent_containers/food/pill/patch/silver_sulf
	name = "burn patch"
	desc = "Помогает при ожогах."
	icon_state = "bandaid4"
	instant_application = 1
	list_reagents = list(/datum/reagent/medicine/silver_sulfadiazine = 20)

/obj/item/reagent_containers/food/pill/patch/silver_sulf/get_ru_names()
	return alist(
		NOMINATIVE = "пластырь (Терм. Повреждения)",
		GENITIVE = "пластыря (Терм. Повреждения)",
		DATIVE = "пластырю (Терм. Повреждения)",
		ACCUSATIVE = "пластырь (Терм. Повреждения)",
		INSTRUMENTAL = "пластырем (Терм. Повреждения)",
		PREPOSITIONAL = "пластыре (Терм. Повреждения)",
	)

/obj/item/reagent_containers/food/pill/patch/silver_sulf/small
	name = "burn mini-patch"
	icon_state = "bandaid3"
	list_reagents = list(/datum/reagent/medicine/silver_sulfadiazine = 10)

/obj/item/reagent_containers/food/pill/patch/silver_sulf/small/get_ru_names()
	return alist(
		NOMINATIVE = "мини-пластырь (Терм. Повреждения)",
		GENITIVE = "мини-пластыря (Терм. Повреждения)",
		DATIVE = "мини-пластырю (Терм. Повреждения)",
		ACCUSATIVE = "мини-пластырь (Терм. Повреждения)",
		INSTRUMENTAL = "мини-пластырем (Терм. Повреждения)",
		PREPOSITIONAL = "мини-пластыре (Терм. Повреждения)",
	)

/obj/item/reagent_containers/food/pill/patch/synthflesh
	name = "synthflesh patch"
	desc = "Помогает лечить как механические, так и термические повреждения."
	icon_state = "bandaid8"
	instant_application = 1
	list_reagents = list(/datum/reagent/medicine/synthflesh = 10)

/obj/item/reagent_containers/food/pill/patch/synthflesh/get_ru_names()
	return alist(
		NOMINATIVE = "пластырь (Синт-плоть)",
		GENITIVE = "пластыря (Синт-плоть)",
		DATIVE = "пластырю (Синт-плоть)",
		ACCUSATIVE = "пластырь (Синт-плоть)",
		INSTRUMENTAL = "пластырем (Синт-плоть)",
		PREPOSITIONAL = "пластыре (Синт-плоть)",
	)

/obj/item/reagent_containers/food/pill/patch/nicotine
	name = "nicotine patch"
	desc = "Помогает облегчить никотиновую зависимость."
	list_reagents = list(/datum/reagent/nicotine = 10)

/obj/item/reagent_containers/food/pill/patch/nicotine/get_ru_names()
	return alist(
		NOMINATIVE = "пластырь (Никотин)",
		GENITIVE = "пластыря (Никотин)",
		DATIVE = "пластырю (Никотин)",
		ACCUSATIVE = "пластырь (Никотин)",
		INSTRUMENTAL = "пластырем (Никотин)",
		PREPOSITIONAL = "пластыре (Никотин)",
	)

/obj/item/reagent_containers/food/pill/patch/jestosterone
	name = "jestosterone patch"
	desc = "Вводит необходимую дозу хи-хи и ха-ха прямо в кровь."
	icon_state = "bandaid20"
	list_reagents = list(/datum/reagent/jestosterone = 20)

/obj/item/reagent_containers/food/pill/patch/jestosterone/get_ru_names()
	return alist(
		NOMINATIVE = "пластырь (Шутостерон)",
		GENITIVE = "пластыря (Шутостерон)",
		DATIVE = "пластырю (Шутостерон)",
		ACCUSATIVE = "пластырь (Шутостерон)",
		INSTRUMENTAL = "пластырем (Шутостерон)",
		PREPOSITIONAL = "пластыре (Шутостерон)",
	)
