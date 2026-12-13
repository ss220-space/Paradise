/obj/item/stack/nanopaste
	name = "nanopaste"
	singular_name = "nanite swarm"
	desc = "Наносит ремонтных нанитов на повреждённый участок обшивки. На одну обработку уходит один заряд. Ремонт занимает 10 секунд. Для ремонта отказавшего привода или отдельного модуля откройте техпанель."
	icon = 'icons/obj/nanopaste.dmi'
	icon_state = "tube"
	w_class = WEIGHT_CLASS_TINY
	full_w_class = WEIGHT_CLASS_TINY
	origin_tech = "materials=2;engineering=3"
	amount = 6
	max_amount = 6
	energy_type = /datum/robot_energy_storage/nanopaste

/obj/item/stack/nanopaste/update_weight()
	. = ..()
	sync_sealed_doses(/datum/reagent/medicine/repair_nanites, FIELD_WOUND_DOSE)

/obj/item/stack/nanopaste/vars_to_save()
	return ..() + NAMEOF(src, amount)

/obj/item/stack/nanopaste/deserialize(list/data)
	. = ..()
	update_weight()

/obj/item/stack/nanopaste/proc/coat(atom/target, mob/living/user)
	if(SEND_SIGNAL(target, COMSIG_CHECK_NANITE_COATING) & COMPONENT_NANITES_ACTIVE)
		target.balloon_alert(user, "наниты уже работают!")
		return FALSE
	if(!is_cyborg && reagents.get_reagent_amount(/datum/reagent/medicine/repair_nanites) < FIELD_WOUND_DOSE)
		return FALSE
	if(!use(1))
		return FALSE
	target.AddComponent(/datum/component/nanite_coating)
	user.balloon_alert(user, "наниты нанесены")
	return TRUE

/obj/item/stack/nanopaste/cyborg/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	if(!get_amount())
		to_chat(user, span_danger("Not enough nanopaste!"))
		return ATTACK_CHAIN_PROCEED
	return ..()

/obj/item/stack/nanopaste/can_use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound, symbol, preview = FALSE)
	return symbol == "plating" && part.is_robotic() && part.get_damage() && (!part.needs_panel_repair() || part.open == ORGAN_SYNTHETIC_OPEN) && get_amount() && !(SEND_SIGNAL(part, COMSIG_CHECK_NANITE_COATING) & COMPONENT_NANITES_ACTIVE)

/obj/item/stack/nanopaste/use_on_doll(mob/living/carbon/human/helper, obj/item/organ/external/part, datum/field_wound/wound)
	repair_bodypart(part.owner, helper, part)

/obj/item/stack/nanopaste/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	. = ATTACK_CHAIN_PROCEED

	if(isrobot(target))	//Repairing cyborgs
		var/mob/living/silicon/robot/robot = target
		if(!robot.getBruteLoss() && !robot.getFireLoss() && !LAZYLEN(robot.diseases))
			to_chat(user, span_notice("All [robot]'s systems are nominal."))
			return .
		if(coat(robot, user))
			. |= ATTACK_CHAIN_SUCCESS
		return .

	if(!ishuman(target)) //Repairing robotic limbs and IPCs
		return .

	var/mob/living/carbon/human/human_target = target
	return repair_bodypart(human_target, user, human_target.get_organ(def_zone || user.zone_selected))

/obj/item/stack/nanopaste/proc/repair_bodypart(mob/living/carbon/human/human_target, mob/living/user, obj/item/organ/external/bodypart)
	. = ATTACK_CHAIN_PROCEED
	if(!bodypart || !bodypart.is_robotic())
		to_chat(user, span_notice("The [name] won't work on that."))
		return .

	if(bodypart.needs_panel_repair() && bodypart.open != ORGAN_SYNTHETIC_OPEN)
		to_chat(user, span_warning("Серьёзное повреждение. Отвинтите крепления техпанели и откройте её ломом или ретрактором."))
		return .
	if(!bodypart.get_damage() && !(ismachineperson(human_target) && LAZYLEN(human_target.diseases)))
		to_chat(user, span_notice("Здесь нечего ремонтировать."))
		return .
	if(coat(bodypart, user))
		SEND_SIGNAL(human_target, COMSIG_HUMAN_SURFACE_CHANGED)
		. |= ATTACK_CHAIN_SUCCESS

/datum/component/nanite_coating
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/datum/reagents/wound/coating
	var/brute_left
	var/burn_left

/datum/component/nanite_coating/Initialize()
	if(isrobot(parent))
		// Cyborg damage is global, so retain the existing per-application repair limit.
		var/mob/living/silicon/robot/robot = parent
		brute_left = min(15, robot.getBruteLoss())
		burn_left = min(15, robot.getFireLoss())
	else if(isexternalorgan(parent))
		var/obj/item/organ/external/part = parent
		brute_left = part.brute_dam
		burn_left = part.burn_dam
	else
		return COMPONENT_INCOMPATIBLE
	coating = new(FIELD_WOUND_DOSE)
	coating.add_reagent(/datum/reagent/medicine/repair_nanites, FIELD_WOUND_DOSE, no_react = TRUE)
	START_PROCESSING(SSdcs, src)

/datum/component/nanite_coating/RegisterWithParent()
	RegisterSignal(parent, COMSIG_CHECK_NANITE_COATING, PROC_REF(on_coating_check))

/datum/component/nanite_coating/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_CHECK_NANITE_COATING)

/datum/component/nanite_coating/proc/on_coating_check(datum/source)
	SIGNAL_HANDLER
	return COMPONENT_NANITES_ACTIVE

/datum/component/nanite_coating/Destroy(force)
	STOP_PROCESSING(SSdcs, src)
	QDEL_NULL(coating)
	return ..()

/datum/component/nanite_coating/process(seconds_per_tick)
	var/obj/item/organ/external/part = parent
	var/mob/living/patient
	if(istype(part))
		if(!part.is_robotic() || !part.owner)
			qdel(src)
			return
		patient = part.owner
	else
		patient = parent
	if(HAS_TRAIT(patient, TRAIT_STASIS))
		return
	if(istype(patient.buckled, /obj/structure/bed/medical_stasis))
		seconds_per_tick /= MEDICAL_STASIS_FACTOR
	var/used = min(coating.total_volume, FIELD_WOUND_DOSE * seconds_per_tick / 10)
	var/fraction = used / coating.total_volume
	var/brute = round(brute_left * fraction, DAMAGE_PRECISION)
	var/burn = round(burn_left * fraction, DAMAGE_PRECISION)
	brute_left -= brute
	burn_left -= burn
	coating.remove_reagent(/datum/reagent/medicine/repair_nanites, used, TRUE)
	if(istype(part))
		if(part.heal_damage(brute, burn, robo_repair = TRUE))
			patient.UpdateDamageIcon()
	else
		patient.heal_overall_damage(brute, burn)
	if(!coating.total_volume)
		if(isrobot(patient) || ismachineperson(patient))
			patient.CureAllDiseases(FALSE)
		qdel(src)
		SEND_SIGNAL(patient, COMSIG_HUMAN_SURFACE_CHANGED)
