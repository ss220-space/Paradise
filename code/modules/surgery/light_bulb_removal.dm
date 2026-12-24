/**
 * Хирургическое извлечение лампочки, вставленной в рот.
 * Доступно только для органических голов; КПБ достаёт лампочку самостоятельно.
 */
/datum/surgery/light_bulb_removal
	name = "Извлечение лампочки изо рта"
	steps = list(
		/datum/surgery_step/generic/cut_open,
		/datum/surgery_step/generic/clamp_bleeders,
		/datum/surgery_step/generic/retract_skin,
		/datum/surgery_step/extract_light_bulb,
		/datum/surgery_step/generic/cauterize,
	)
	possible_locs = list(BODY_ZONE_PRECISE_MOUTH)

/datum/surgery/light_bulb_removal/can_start(mob/user, mob/living/carbon/human/target)
	. = ..()
	if(!.)
		return FALSE
	return istype(target.wear_mask, /obj/item/clothing/mask/muzzle/light_bulb)

/datum/surgery_step/extract_light_bulb
	name = "извлечение лампочки изо рта"
	begin_sound = 'sound/surgery/hemostat1.ogg'
	end_sound = 'sound/surgery/hemostat2.ogg'
	fail_sound = 'sound/effects/meatslap.ogg'
	allowed_tools = list(
		TOOL_HEMOSTAT = 100,
		TOOL_CROWBAR = 65,
		/obj/item/kitchen/knife = 30,
	)
	time = 4 SECONDS

/datum/surgery_step/extract_light_bulb/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] извлекать лампочку изо рта [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете извлекать лампочку изо рта [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	target.custom_pain("Боль в ваш[GEND_EM_EI_EM_IH(affected)] [affected.declent_ru(PREPOSITIONAL)] просто невыносима!")
	return ..()

/datum/surgery_step/extract_light_bulb/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/clothing/mask/muzzle/light_bulb/mask = target.wear_mask
	if(!istype(mask))
		user.visible_message(
			span_notice("[user] не наход[PLUR_IT_YAT(user)] лампочки во рту [target]."),
			span_notice("Вы не находите лампочки во рту [target]."),
			chat_message_type = MESSAGE_TYPE_COMBAT
		)
		return SURGERY_STEP_CONTINUE

	var/obj/item/light/bulb/released = mask.bulb
	if(!QDELETED(released))
		// Убираем лампочку из содержимого маски до её qdel, иначе Destroy() удалит её вместе с содержимым.
		released.forceMove(get_turf(target))
	mask.bulb = null
	REMOVE_TRAIT(mask, TRAIT_NODROP, LIGHT_BULB_TRAIT)
	target.drop_item_ground(mask, force = TRUE, silent = TRUE)
	if(QDELETED(released))
		return SURGERY_STEP_CONTINUE

	user.visible_message(
		span_notice("[user] извлека[PLUR_ET_YUT(user)] [released.declent_ru(ACCUSATIVE)] изо рта [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы извлекаете [released.declent_ru(ACCUSATIVE)] изо рта [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	add_attack_logs(user, target, "Surgically removed [released] from mouth")
	spread_germs_to_organ(target.get_organ(target_zone), user, tool)
	if(!user.put_in_hands(released, ignore_anim = FALSE))
		released.forceMove(get_turf(target))
	return SURGERY_STEP_CONTINUE

/datum/surgery_step/extract_light_bulb/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, повреждая [tool.declent_ru(INSTRUMENTAL)] внутренние ткани во рту [target]!"),
		span_warning("Вы дёргаете рукой, повреждая [tool.declent_ru(INSTRUMENTAL)] внутренние ткани во рту [target]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	target.apply_damage(10, def_zone = affected)
	return SURGERY_STEP_RETRY
