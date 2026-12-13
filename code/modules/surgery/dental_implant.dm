/obj/item/organ/external/head
	var/dental_slot_ready = FALSE

/datum/surgery/dental_implant
	name = "Зубное имплантирование"
	steps = list(/datum/surgery_step/generic/drill, /datum/surgery_step/insert_pill)
	possible_locs = list(BODY_ZONE_PRECISE_MOUTH)

/datum/surgery/dental_implant/can_start(mob/user, mob/living/carbon/human/target)
	. = ..()
	if(!.)
		return FALSE
	if(!target.check_has_mouth())
		return FALSE

/datum/surgery_step/insert_pill
	name = "вставить таблетку"
	allowed_tools = list(/obj/item/reagent_containers/food/pill = 100)
	time = 1.6 SECONDS

/datum/surgery_step/insert_pill/begin_step(mob/living/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] вставлять [tool.declent_ru(ACCUSATIVE)] в ротовую полость [target]."),
		span_notice("Вы начинаете вставлять [tool.declent_ru(ACCUSATIVE)] в ротовую полость [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return ..()

/datum/surgery_step/insert_pill/end_step(mob/living/user, mob/living/carbon/target, target_zone, obj/item/reagent_containers/food/pill/tool, datum/surgery/surgery)
	if(!istype(tool))
		return SURGERY_STEP_INCOMPLETE

	var/dental_implants = 0
	for(var/obj/item/reagent_containers/food/pill in target.contents) // Can't give them more than 4 dental implants.
		dental_implants++
	if(dental_implants >= 4)
		user.visible_message(
			span_notice("[user] доста[PLUR_YOT_YUT(user)] [tool.declent_ru(ACCUSATIVE)] обратно из ротовой полости [target]."),
			span_notice("Вы достаёте [tool.declent_ru(ACCUSATIVE)] обратно из ротовой полости [target] — некуда вставлять.")
		)
		return SURGERY_STEP_INCOMPLETE

	user.drop_transfer_item_to_loc(tool, target)

	var/datum/action/item_action/hands_free/activate_pill/P = new(tool, tool.icon, tool.icon_state)
	P.name = "Раскусить [tool.declent_ru(ACCUSATIVE)]"
	P.Grant(target)

	user.visible_message(
		span_notice("[user] вставля[PLUR_ET_YUT(user)] [tool.declent_ru(ACCUSATIVE)] в ротовую полость [target]."),
		span_notice("Вы вставляете [tool.declent_ru(ACCUSATIVE)] в ротовую полость [target]."),
		chat_message_type = MESSAGE_TYPE_COMBAT
	)
	return SURGERY_STEP_CONTINUE

/datum/action/item_action/hands_free/activate_pill
	name = "Раскусить таблетку"

/datum/action/item_action/hands_free/activate_pill/Trigger(mob/clicker, trigger_flags)
	if(!..())
		return

	var/obj/item/reagent_containers/food/pill/pill = target
	if(!istype(pill))
		return

	to_chat(owner, span_warning("Вы сжимаете зубы и раскусываете [pill]!"))
	add_attack_logs(owner, owner, "Swallowed implanted [owner]")

	if(pill.reagents && pill.reagents.total_volume)
		pill.reagents.trans_to(owner, pill.reagents.total_volume)
		owner.reagents.reaction(owner, REAGENT_INGEST)

	Remove(owner)
	qdel(pill)
	return 1
