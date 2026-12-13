/datum/surgery/limb_augmentation
	name = "Аугментация части тела"
	steps = list(
		/datum/surgery_step/generic/cut_open,
		/datum/surgery_step/generic/clamp_bleeders,
		/datum/surgery_step/generic/retract_skin,
		/datum/surgery_step/proxy/open_organ,
		/datum/surgery_step/augment,
	)
	possible_locs = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
		BODY_ZONE_TAIL,
		BODY_ZONE_WING,
	)

/datum/surgery/limb_augmentation/can_start(mob/user, mob/living/carbon/target)
	. = ..()
	if(!.)
		return FALSE
	if(HAS_TRAIT(target, TRAIT_NO_ROBOPARTS))
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(user.zone_selected)
	if(affected.has_fracture()) //The arm has to be in prime condition to augment it.
		return FALSE

/datum/surgery_step/augment
	name = "установка синтетической части тела"
	begin_sound = 'sound/surgery/organ1.ogg'
	fail_sound = 'sound/effects/meatslap.ogg'
	allowed_tools = list(/obj/item/robot_parts = 100)
	time = 3.2 SECONDS

/datum/surgery_step/augment/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/robot_parts/p = tool
	if(!LAZYIN(p.part, target_zone) || HAS_TRAIT(target, TRAIT_NO_ROBOPARTS))
		user.balloon_alert(user, "несовместимая часть тела!")
		return SURGERY_BEGINSTEP_ABORT

	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] аугментировать [affected.declent_ru(ACCUSATIVE)] [target] с помощью [tool.declent_ru(GENITIVE)]."),
		span_notice("Вы начинаете аугментировать [affected.declent_ru(ACCUSATIVE)] [target] с помощью [tool.declent_ru(GENITIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/augment/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/datum/surgery/open_access/access = surgery
	if(istype(access) && !access.can_augment())
		return SURGERY_STEP_INCOMPLETE
	var/obj/item/robot_parts/L = tool
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] заверша[PLUR_ET_YUT(user)] аугментацию [affected.declent_ru(GENITIVE)] [target]."),
		span_notice("Вы завершаете аугментацию [affected.declent_ru(GENITIVE)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)

	affected.mend_fracture()
	affected.robotize(make_tough = TRUE, company = L.model_info, convert_all = FALSE)
	if(L.obj_flags & EMAGGED)
		affected.obj_flags |= EMAGGED
	target.update_body()
	target.updatehealth()
	target.UpdateDamageIcon()

	qdel(tool)

	affected.open = ORGAN_CLOSED
	affected.germ_level = 0
	return SURGERY_STEP_CONTINUE
