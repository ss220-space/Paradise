//Procedures in this file: Generic surgery steps for robots
//////////////////////////////////////////////////////////////////
//						COMMON STEPS							//
//////////////////////////////////////////////////////////////////

/datum/surgery_step/proxy/robotics

/obj/item/organ/external/proc/can_start_panel_access(mob/living/user, notify = FALSE)
	var/obj/item/tool = user.get_active_hand()
	if(!owner || open || user == owner || !user.Adjacent(owner) || !is_robotic() || !on_operable_surface(owner) || owner.has_status_effect(STATUS_EFFECT_SUMMONEDGHOST))
		return
	if(tool?.tool_behaviour != TOOL_SCREWDRIVER && !istype(tool, /obj/item/coin) && !istype(tool, /obj/item/kitchen/knife))
		return
	if(!get_location_accessible(owner, limb_zone))
		if(notify)
			user.balloon_alert(user, "техпанель закрыта одеждой!")
		return
	for(var/datum/surgery/other in owner.surgeries)
		if(other.organ_to_manipulate == src || other.location == limb_zone)
			return
	return TRUE

/obj/item/organ/external/proc/start_panel_access(mob/living/user)
	if(!can_start_panel_access(user, notify = TRUE))
		return FALSE
	var/datum/surgery/open_access/mechanical/access = new(owner, limb_zone, src)
	access.next_step(user, owner, TRUE, "limb")
	if(!QDELETED(access) && !open && !access.step_in_progress)
		qdel(access)
	return TRUE

/obj/item/organ/external/proc/removable_prosthesis()
	return is_robotic() && !cannot_amputate && !(limb_body_flag & (UPPER_TORSO|LOWER_TORSO))

/obj/item/organ/external/proc/accepts_module(obj/item/organ/internal/module)
	if(!owner || !is_robotic() || open != ORGAN_SYNTHETIC_OPEN || !istype(module) || !module.is_robotic() || module.owner || module.is_dead())
		return FALSE
	if(owner.get_organ(module.parent_organ_zone) != src || owner.get_organ_slot(module.slot) || module.damage > module.max_damage * 0.75)
		return FALSE
	if(owner.uses_machine_trauma() && module.slot == INTERNAL_ORGAN_HEART && !istype(module, /obj/item/organ/internal/cell))
		return FALSE
	return module.can_insert(null, owner)

/datum/surgery/open_access/mechanical
	name = "Обслуживание техпанели"
	requires_organic_bodypart = FALSE
	steps = list(/datum/surgery_step/open_access_work/mechanical)

/datum/surgery_step/open_access_work/mechanical
	name = "работа через техпанель"

/datum/surgery/open_access/mechanical/available_steps(mob/living/user, focus)
	var/obj/item/organ/external/part = organ_to_manipulate
	if(!part?.is_robotic() || part.owner != target)
		return list()
	if(!part.open)
		return list(/datum/surgery_step/robotics/external/unscrew_hatch)
	if(part.open == ORGAN_SYNTHETIC_LOOSENED)
		return list(/datum/surgery_step/robotics/external/open_hatch)
	if(part.open != ORGAN_SYNTHETIC_OPEN)
		return list()
	var/list/options = list()
	if(!cavity_prepared)
		options += /datum/surgery_step/robotics/external/close_hatch
	add_special_actions(options, user, focus, TRUE, TRUE)
	if(part.brute_dam || part.is_disfigured())
		options += /datum/surgery_step/robotics/external/repair/brute
	if(part.burn_dam)
		options += /datum/surgery_step/robotics/external/repair/burn
	for(var/obj/item/organ/internal/module as anything in part.internal_organs)
		if(!module.unremovable)
			options |= /datum/surgery_step/robotics/manipulate_robotic_organs/extract
		if(module.is_robotic() && !module.is_dead() && module.field_repair_needed())
			options |= /datum/surgery_step/internal/manipulate_organs/mend/mechanical
	options += /datum/surgery_step/robotics/manipulate_robotic_organs/implant
	if(location == BODY_ZONE_CHEST && !target.get_organ_slot(INTERNAL_ORGAN_BRAIN))
		options += /datum/surgery_step/robotics/manipulate_robotic_organs/install_mmi
	if(part.removable_prosthesis())
		options += /datum/surgery_step/robotics/external/amputate
	options += /datum/surgery_step/robotics/external/customize_appearance
	return options

/datum/surgery/open_access/mechanical/matches_site(step, focus, obj/item/tool)
	if(step == /datum/surgery_step/robotics/manipulate_robotic_organs/implant)
		return (!focus || (focus in list("limb", "incision", "mouth", "eyes"))) && organ_to_manipulate.accepts_module(tool)
	if(focus == "eyes")
		return step in list(/datum/surgery_step/robotics/external/open_hatch, /datum/surgery_step/robotics/external/close_hatch, /datum/surgery_step/robotics/manipulate_robotic_organs/extract)
	if(focus == "mouth")
		return step in list(/datum/surgery_step/robotics/external/open_hatch, /datum/surgery_step/robotics/external/close_hatch, /datum/surgery_step/tune_vocal_cords/ipc, /datum/surgery_step/screwdriver_use, /datum/surgery_step/internal/manipulate_translator/install, /datum/surgery_step/internal/manipulate_translator/uninstall)
	if(step == /datum/surgery_step/cavity/place_item && !organ_to_manipulate.can_hide_item(tool))
		return FALSE
	if(focus == "organ")
		return step == /datum/surgery_step/internal/manipulate_organs/mend/mechanical || step == /datum/surgery_step/robotics/manipulate_robotic_organs/extract
	if(focus == "plating" || focus == "implant")
		return ispath(step, /datum/surgery_step/robotics/external/repair) || step == /datum/surgery_step/robotics/external/open_hatch
	if(focus && focus != "limb" && focus != "incision")
		return FALSE
	return TRUE

/datum/surgery/open_access/mechanical/advance_step(datum/surgery_step/step, skipped = FALSE)
	if(skipped || QDELETED(src))
		return
	if(istype(step, /datum/surgery_step/robotics/external/close_hatch))
		complete(target)
		return
	if(istype(step, /datum/surgery_step/cavity))
		return ..()
	target.UpdateDamageIcon()

/datum/surgery/open_access/mechanical/Destroy()
	if(organ_to_manipulate?.is_robotic())
		organ_to_manipulate.open = ORGAN_CLOSED
	return ..()

/datum/surgery/open_access/mechanical/field_findings(include_advice = TRUE)
	var/list/findings = list()
	if(organ_to_manipulate.open == ORGAN_SYNTHETIC_OPEN)
		for(var/obj/item/organ/internal/module as anything in organ_to_manipulate.internal_organs)
			if(module.is_robotic())
				findings += module.field_repair_description()
	return findings

/datum/surgery/robotics
	requires_organic_bodypart = FALSE

/datum/surgery/robotics/cybernetic_repair
	name = "Ремонт части тела"
	steps = list(
		/datum/surgery_step/robotics/external/unscrew_hatch,
		/datum/surgery_step/robotics/external/open_hatch,
		/datum/surgery_step/proxy/robotics/repair_limb,
		/datum/surgery_step/robotics/external/close_hatch,
	)
	possible_locs = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_L_ARM,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_R_ARM,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_R_FOOT,
		BODY_ZONE_L_LEG,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_TAIL,
		BODY_ZONE_WING,
	)

/datum/surgery/robotics/cybernetic_repair/internal
	name = "Манипуляция с внутренними компонентами"
	steps = list(
		/datum/surgery_step/robotics/external/unscrew_hatch,
		/datum/surgery_step/robotics/external/open_hatch,
		// burn/brute are squished into here as well
		/datum/surgery_step/proxy/robotics/manipulate_organs,
		/datum/surgery_step/robotics/external/close_hatch,
	)
	possible_locs = list(
		BODY_ZONE_PRECISE_EYES,
		BODY_ZONE_PRECISE_MOUTH,
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
	)

/datum/surgery/robotics/cybernetic_amputation
	name = "Ампутация робо-конечности"
	steps = list(/datum/surgery_step/robotics/external/amputate)
	possible_locs = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_L_ARM,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_R_ARM,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_R_FOOT,
		BODY_ZONE_L_LEG,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_TAIL,
		BODY_ZONE_WING,
	)

/datum/surgery/robotics/cybernetic_amputation/can_start(mob/user, mob/living/carbon/target)
	. = ..()
	if(.)
		var/obj/item/organ/external/affected = target.get_organ(user.zone_selected)
		return affected?.removable_prosthesis()

/datum/surgery/robotics/cybernetic_customization
	name = "Изменение внешнего вида части тела"
	steps = list(
		/datum/surgery_step/robotics/external/unscrew_hatch,
		/datum/surgery_step/robotics/external/open_hatch,
		/datum/surgery_step/robotics/external/customize_appearance,
		/datum/surgery_step/robotics/external/close_hatch,
	)
	possible_locs = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_L_ARM,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_R_ARM,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_R_FOOT,
		BODY_ZONE_L_LEG,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_TAIL,
		BODY_ZONE_WING,
	)

// Intermediate repair surgeries, for fixing up internal maladies mid-surgery.

/datum/surgery/intermediate/robotics
	requires_organic_bodypart = FALSE

/datum/surgery/intermediate/robotics/repair
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT, BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_GROIN)

/datum/surgery/intermediate/robotics/repair/burn
	steps = list(/datum/surgery_step/robotics/external/repair/burn)

/datum/surgery/intermediate/robotics/repair/brute
	steps = list(/datum/surgery_step/robotics/external/repair/brute)

// Manipulate organs sub-surgeries

/datum/surgery/intermediate/robotics/manipulate_organs
	possible_locs = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_PRECISE_EYES,
		BODY_ZONE_PRECISE_MOUTH,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_TAIL,
	)

/datum/surgery/intermediate/robotics/manipulate_organs/extract
	steps = list(/datum/surgery_step/robotics/manipulate_robotic_organs/extract)

/datum/surgery/intermediate/robotics/manipulate_organs/implant
	steps = list(/datum/surgery_step/robotics/manipulate_robotic_organs/implant)

/datum/surgery/intermediate/robotics/manipulate_organs/mend
	steps = list(/datum/surgery_step/internal/manipulate_organs/mend/mechanical)

/datum/surgery/intermediate/robotics/manipulate_organs/install_mmi
	steps = list(/datum/surgery_step/robotics/manipulate_robotic_organs/install_mmi)
	possible_locs = list(BODY_ZONE_CHEST)

/datum/surgery_step/robotics

/datum/surgery_step/robotics/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	if(tool?.tool_behaviour)
		tool.play_tool_sound(user, 30)

/datum/surgery_step/robotics/external
	name = "внешняя робо-хирургия"

/datum/surgery_step/robotics/external/unscrew_hatch
	name = "развинчивание крышки техпанели"
	allowed_tools = list(
		TOOL_SCREWDRIVER = 100,
		/obj/item/coin = 50,
		/obj/item/kitchen/knife = 50,
	)

	time = 1.6 SECONDS

/datum/surgery_step/robotics/external/unscrew_hatch/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] развинчивать крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете развинчивать крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/unscrew_hatch/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] развинчива[PLUR_ET_YUT(user)] крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы развинчиваете крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	affected.open = ORGAN_SYNTHETIC_LOOSENED
	return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/unscrew_hatch/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, безуспешно пытаясь развинтить крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]!"),
		span_warning("Вы дёргаете рукой, безуспешно пытаясь развинтить крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/external/open_hatch
	name = "открытие крышки техпанели"
	allowed_tools = list(
		TOOL_RETRACTOR = 100,
		TOOL_CROWBAR = 100,
		/obj/item/kitchen/utensil = 50,
	)

	time = 2.4 SECONDS

/datum/surgery_step/robotics/external/open_hatch/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] открывать крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете открывать крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/open_hatch/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] открыва[PLUR_ET_YUT(user)] крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы открываете крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	affected.open = ORGAN_SYNTHETIC_OPEN
	return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/open_hatch/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, безуспешно пытаясь открыть крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]!"),
		span_warning("Вы дёргаете рукой, безуспешно пытаясь открыть крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/external/close_hatch
	name = "закрытие крышки техпанели"
	allowed_tools = list(
		TOOL_RETRACTOR = 100,
		TOOL_CROWBAR = 100,
		/obj/item/kitchen/utensil = 50,
	)

	time = 2.4 SECONDS

/datum/surgery_step/robotics/external/close_hatch/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] закрывать техпанель на [affected.declent_ru(PREPOSITIONAL)] [target]."),
		span_notice("Вы начинаете закрывать техпанель на [affected.declent_ru(PREPOSITIONAL)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/close_hatch/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] закрыва[PLUR_ET_YUT(user)] и закрепля[PLUR_ET_YUT(user)] крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы закрываете и закрепляете крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	tool.play_tool_sound(target)
	affected.open = ORGAN_CLOSED
	return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/close_hatch/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, безуспешно пытаясь закрыть и закрепить крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]!"),
		span_warning("Вы дёргаете рукой, безуспешно пытаясь закрыть и закрепить крышку технической панели на [affected.declent_ru(PREPOSITIONAL)] [target], используя [tool.declent_ru(ACCUSATIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/external/close_hatch/premature
	name = "close hatch prematurely"

/datum/surgery_step/robotics/external/close_hatch/premature/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] отключать и отсоединять [affected.declent_ru(ACCUSATIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		// give a little heads up to the surgeon that they're stopping the surgery prematurely in case that wasn't the intention.
		span_notice("Вы прерываете текущую операцию, начиная отключать и отсоединять [affected.declent_ru(ACCUSATIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/repair
	name = "устранение повреждений"
	time = 3.2 SECONDS

/datum/surgery_step/robotics/external/repair/burn
	name = "замена сгоревших проводов"
	allowed_tools = list(
		/obj/item/stack/cable_coil = 100,
	)

/datum/surgery_step/robotics/external/repair/burn/tool_check(mob/user, obj/item/stack/cable_coil/tool)
	return istype(tool) && tool.get_amount() >= 3

/datum/surgery_step/robotics/external/repair/burn/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/obj/item/stack/cable_coil/C = tool
	if(!(affected.burn_dam > 0))
		user.balloon_alert(user, "провода [affected.declent_ru(GENITIVE)] в норме!")
		return SURGERY_BEGINSTEP_SKIP
	if(!istype(C))
		return SURGERY_BEGINSTEP_SKIP
	if(C.get_amount() < 3)
		user.balloon_alert(user, "недостаточно проводов!")
		return SURGERY_BEGINSTEP_SKIP
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] заменять сгоревшие провода на новые в [affected.declent_ru(PREPOSITIONAL)] [target]."),
		span_notice("Вы начинаете заменять сгоревшие провода на новые в [affected.declent_ru(PREPOSITIONAL)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/repair/burn/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/obj/item/stack/cable_coil/cable = tool
	if(!affected.burn_dam || !cable.use(3))
		return SURGERY_STEP_INCOMPLETE
	user.visible_message(
		span_notice("[user] заменя[PLUR_ET_YUT(user)] сгоревшие провода на новые в [affected.declent_ru(PREPOSITIONAL)] [target]."),
		span_notice("Вы заменяете сгоревшие провода на новые в [affected.declent_ru(PREPOSITIONAL)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	affected.heal_damage(0, rand(30, 50), 1, 1)
	if(affected.burn_dam && !QDELETED(cable) && cable.get_amount() >= 3)
		return SURGERY_STEP_RETRY_ALWAYS
	else
		return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/repair/burn/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, вызывая короткое замыкание проводки в [affected.declent_ru(PREPOSITIONAL)] [target]!"),
		span_warning("Вы дёргаете рукой, вызывая короткое замыкание проводки в [affected.declent_ru(PREPOSITIONAL)] [target]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	target.apply_damage(rand(5, 10), BURN, affected)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/external/repair/brute
	name = "устранение механических повреждений корпуса"
	allowed_tools = list(
		TOOL_WELDER = 100,
		/obj/item/gun/energy/plasmacutter = 50,
	)

/datum/surgery_step/robotics/external/repair/brute/tool_check(mob/user, obj/item/tool)
	return tool.tool_behaviour != TOOL_WELDER || tool.tool_use_check(user, 1, silent = TRUE)

/datum/surgery_step/robotics/external/repair/brute/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(!(affected.brute_dam > 0 || affected.is_disfigured()))
		user.balloon_alert(user, "повреждения отсутствуют!")
		return SURGERY_BEGINSTEP_SKIP
	if(tool.tool_behaviour == TOOL_WELDER && !tool.tool_use_check(user, 1))
		return SURGERY_BEGINSTEP_SKIP
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] ремонтировать повреждённый корпус [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете ремонтировать повреждённый корпус [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/repair/brute/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(!affected.brute_dam && !affected.is_disfigured())
		return SURGERY_STEP_INCOMPLETE
	if(tool.tool_behaviour == TOOL_WELDER && (!tool.tool_use_check(user, 1) || !tool.use(1)))
		return SURGERY_STEP_INCOMPLETE
	user.visible_message(
		span_notice("[user] устраня[PLUR_ET_YUT(user)] повреждения корпуса [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы устраняете повреждения корпуса [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	affected.heal_damage(rand(30, 50), 0, 1, 1)
	affected.undisfigure()
	if(affected.brute_dam)
		// Keep trying until there's nothing left to patch up.
		return SURGERY_STEP_RETRY_ALWAYS
	else
		return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/repair/brute/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, повреждая [tool.declent_ru(INSTRUMENTAL)] внутренние компоненты [affected.declent_ru(GENITIVE)] [target]!"),
		span_warning("Вы дёргаете рукой, повреждая [tool.declent_ru(INSTRUMENTAL)] внутренние компоненты [affected.declent_ru(GENITIVE)] [target]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	target.apply_damage(rand(5, 10), BURN, affected)
	return SURGERY_STEP_RETRY

/datum/surgery_step/proxy/robotics/manipulate_organs
	name = "манипуляция с внутренними компонентами — прокси"

	branches = list(
		/datum/surgery/intermediate/robotics/manipulate_organs/extract,
		/datum/surgery/intermediate/robotics/manipulate_organs/implant,
		/datum/surgery/intermediate/robotics/manipulate_organs/install_mmi,
		/datum/surgery/intermediate/robotics/manipulate_organs/mend,
		/datum/surgery/intermediate/robotics/repair/brute,
		/datum/surgery/intermediate/robotics/repair/burn,
	)

/datum/surgery_step/robotics/manipulate_robotic_organs
	time = 3.2 SECONDS

/datum/surgery_step/internal/manipulate_organs/mend/mechanical
	name = "ремонт модуля нанопастой"
	allowed_tools = list(/obj/item/stack/nanopaste = 100)
	time = 3.2 SECONDS
	begin_sound = null
	end_sound = null
	fail_sound = null

/datum/surgery_step/robotics/manipulate_robotic_organs/implant
	name = "установка кибернетического органа"
	allowed_tools = list(
		/obj/item/organ/internal = 100,
	)

/datum/surgery_step/robotics/manipulate_robotic_organs/implant/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/internal/organ = tool
	var/obj/item/organ/external/affected = target.get_organ(target_zone)

	if(!affected?.accepts_module(organ))
		user.balloon_alert(user, "модуль несовместим, повреждён или разъём занят!")
		return SURGERY_BEGINSTEP_SKIP

	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] устанавливать [tool.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		span_notice("Вы начинаете устанавливать [tool.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/manipulate_robotic_organs/implant/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/internal/I = tool
	var/obj/item/organ/external/affected = target.get_organ(target_zone)

	if(!user.can_unEquip(I) || !affected?.accepts_module(I))
		user.balloon_alert(user, "не получается выпустить!")
		return SURGERY_STEP_INCOMPLETE

	user.drop_from_active_hand()
	I.insert(target, ORGAN_MANIPULATION_TRANSPLANTATE)
	user.visible_message(
		span_notice("[user] устанавлива[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		span_notice("Вы устанавливаете [I.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/manipulate_robotic_organs/implant/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, прерывая установку [tool.declent_ru(GENITIVE)]!"),
		span_warning("Вы дёргаете рукой, прерывая установку [tool.declent_ru(GENITIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/manipulate_robotic_organs/extract
	name = "извлечение кибернетического органа"
	allowed_tools = list(TOOL_MULTITOOL = 100)
	var/obj/item/organ/internal/I

/datum/surgery_step/robotics/manipulate_robotic_organs/extract/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(!affected?.is_robotic() || affected.open != ORGAN_SYNTHETIC_OPEN)
		return SURGERY_BEGINSTEP_SKIP
	if(!I)
		var/list/options = list()
		for(var/obj/item/organ/internal/module as anything in affected.internal_organs)
			if(!module.unremovable)
				options["[length(options) + 1]. [DECLENT_RU_CAP(module, NOMINATIVE)]"] = module
		if(!length(options))
			user.balloon_alert(user, "нечего извлекать!")
			return SURGERY_BEGINSTEP_SKIP
		var/choice = length(options) == 1 ? options[1] : tgui_input_list(user, "Выберите компонент для извлечения", "Техпанель", options)
		if(!choice)
			return SURGERY_BEGINSTEP_SKIP
		I = options[choice]
	if(QDELETED(I) || QDELETED(surgery) || I.unremovable || I.owner != target || !(I in affected.internal_organs) || !user.Adjacent(target) || user.get_active_hand() != tool)
		return SURGERY_BEGINSTEP_SKIP
	I.on_find(user)
	user.visible_message(span_notice("[user] начинает извлекать [I.declent_ru(ACCUSATIVE)] из [affected.declent_ru(GENITIVE)] [target]."))
	return ..()

/datum/surgery_step/robotics/manipulate_robotic_organs/extract/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(QDELETED(I) || I.unremovable || I.owner != target || affected?.open != ORGAN_SYNTHETIC_OPEN || !(I in affected.internal_organs))
		user.visible_message(
			span_notice("[user] доста[PLUR_YOT_YUT(user)] [tool.declent_ru(ACCUSATIVE)] из [affected.declent_ru(GENITIVE)] [target], ничего не извлекая."),
			span_notice("Вы достаёте [tool.declent_ru(ACCUSATIVE)] из [affected.declent_ru(GENITIVE)] [target], ничего не извлекая."),,
			chat_message_type = MESSAGE_TYPE_COMBAT
		)
		return SURGERY_STEP_CONTINUE

	user.visible_message(
		span_notice("[user] отсоединя[PLUR_ET_YUT(user)] и извлека[PLUR_ET_YUT(user)] [I.declent_ru(ACCUSATIVE)] из [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы отсоединяете и извлекаете [I.declent_ru(ACCUSATIVE)] из [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)

	add_attack_logs(user, target, "Surgically removed [I.name]. INTENT: [uppertext(user.a_intent)]")
	spread_germs_to_organ(I, user)
	var/obj/item/thing = I.remove(target)
	if(QDELETED(thing))
		return ..()
	thing.forceMove(get_turf(target))
	user.put_in_hands(thing, ignore_anim = FALSE)
	return ..()

/datum/surgery_step/robotics/manipulate_robotic_organs/extract/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, прерывая извлечение [tool.declent_ru(GENITIVE)]!"),
		span_warning("Вы дёргаете рукой, прерывая извлечение [tool.declent_ru(GENITIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)

	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/manipulate_robotic_organs/install_mmi
	name = "установка НКИ"
	allowed_tools = list(/obj/item/mmi = 100)

/datum/surgery_step/robotics/manipulate_robotic_organs/install_mmi/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(target_zone != BODY_ZONE_CHEST)
		user.balloon_alert(user, "устанавливается в грудь!")

		return SURGERY_BEGINSTEP_SKIP

	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/obj/item/mmi/M = tool

	if(!affected)
		return SURGERY_BEGINSTEP_SKIP

	if(!istype(M))
		return SURGERY_BEGINSTEP_SKIP

	if(!M.brainmob || !M.brainmob.client || !M.brainmob.ckey || M.brainmob.stat >= DEAD)
		user.balloon_alert(user, "мозг неактивен!")
		return SURGERY_BEGINSTEP_SKIP

	if(!affected.is_robotic())
		user.balloon_alert(user, "часть тела не кибернетическая!")
		return SURGERY_BEGINSTEP_SKIP

	if(!target.dna.species)
		user.balloon_alert(user, "неподходящая раса!")
		return SURGERY_BEGINSTEP_SKIP

	if(!target.dna.species.has_organ[INTERNAL_ORGAN_BRAIN])
		user.balloon_alert(user, "неподходящая раса!")
		return SURGERY_BEGINSTEP_SKIP

	if(target.get_int_organ(/obj/item/organ/internal/brain))
		user.balloon_alert(user, "цель уже имеет мозг!")
		return SURGERY_BEGINSTEP_SKIP

	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] устанавливать [tool.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		span_notice("Вы начинаете устанавливать [tool.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/manipulate_robotic_organs/install_mmi/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(affected?.open != ORGAN_SYNTHETIC_OPEN || target.get_organ_slot(INTERNAL_ORGAN_BRAIN) || !user.can_unEquip(tool))
		return SURGERY_STEP_INCOMPLETE
	user.visible_message(
			span_notice("[user] устанавлива[PLUR_ET_YUT(user)] [tool.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
			span_notice("Вы устанавливаете [tool.declent_ru(ACCUSATIVE)] в [affected.declent_ru(ACCUSATIVE)] [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)

	var/obj/item/mmi/M = tool

	user.drop_item_ground(tool)
	M.attempt_become_organ(affected, target)
	return ..()

/datum/surgery_step/robotics/manipulate_robotic_organs/install_mmi/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, прерывая установку [tool.declent_ru(GENITIVE)]!"),
		span_warning("Вы дёргаете рукой, прерывая установку [tool.declent_ru(GENITIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/external/amputate
	name = "удаление кибернетической конечности"

	allowed_tools = list(
		TOOL_MULTITOOL = 100,
	)

	time = 10 SECONDS

/datum/surgery_step/robotics/external/amputate/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] отключать и отсоединять [affected.declent_ru(ACCUSATIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете отключать и отсоединять [affected.declent_ru(ACCUSATIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)

	return ..()

/datum/surgery_step/robotics/external/amputate/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(!affected?.removable_prosthesis())
		return SURGERY_STEP_INCOMPLETE
	user.visible_message(
		span_notice("[user] отключа[PLUR_ET_YUT(user)] и отсоединя[PLUR_ET_YUT(user)] [affected.declent_ru(ACCUSATIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы отключаете и отсоединяете [affected.declent_ru(ACCUSATIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)

	add_attack_logs(user, target, "Surgically removed [affected.name] from. INTENT: [uppertext(user.a_intent)]")//log it

	var/atom/movable/thing = affected.droplimb(1, DROPLIMB_SHARP)
	if(isitem(thing))
		thing.forceMove(get_turf(target))
		user.put_in_hands(thing, ignore_anim = FALSE)

	return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/amputate/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, прерывая отсоединение [affected.declent_ru(GENITIVE)]!"),
		span_warning("Вы дёргаете рукой, прерывая отсоединение [affected.declent_ru(GENITIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY

/datum/surgery_step/robotics/external/customize_appearance
	name = "кастомизация части тела"
	allowed_tools = list(TOOL_MULTITOOL = 100)
	time = 4.8 SECONDS

/datum/surgery_step/robotics/external/customize_appearance/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] кастомизировать внешний вид [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы начинаете кастомизировать внешний вид [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/robotics/external/customize_appearance/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool,datum/surgery/surgery)
	var/chosen_appearance = tgui_input_list(user, "Выберите компанию-производителя для части тела", "Внешний вид части тела", GLOB.selectable_robolimbs)
	var/datum/surgery/open_access/access = surgery
	if(!chosen_appearance || QDELETED(surgery) || (istype(access) && !access.can_finish_access(user, tool)))
		return SURGERY_STEP_INCOMPLETE
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	affected.robotize(company = chosen_appearance, convert_all = FALSE)
	if(ishead(affected))
		var/obj/item/organ/external/head/head = affected
		head.h_style = "Bald" // nearly all the appearance changes for heads are non-monitors; we want to get rid of a floating screen
		target.update_hair()
	target.update_body()
	target.updatehealth()
	target.UpdateDamageIcon()
	user.visible_message(
		span_notice("[user] изменя[PLUR_ET_YUT(user)] внешний вид [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы изменяете внешний вид [affected.declent_ru(GENITIVE)] [target], используя [tool.declent_ru(ACCUSATIVE)]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	if(!istype(surgery, /datum/surgery/open_access/mechanical))
		affected.open = ORGAN_CLOSED
	return SURGERY_STEP_CONTINUE

/datum/surgery_step/robotics/external/customize_appearance/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		span_warning("[user] дёрга[PLUR_ET_YUT(user)] рукой, прерывая кастомизацию [affected.declent_ru(GENITIVE)]!"),
		span_warning("Вы дёргаете рукой, прерывая кастомизацию [affected.declent_ru(GENITIVE)]!"),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_RETRY
