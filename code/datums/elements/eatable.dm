/// If our item has material type and this type included in special_diet (species) it can be eaten.
/datum/element/eatable
	element_flags = ELEMENT_BESPOKE|ELEMENT_DETACH_ON_HOST_DESTROY
	argument_hash_start_idx = 2
	/// our item material type
	var/material_type
	/// The maximum amount of bites before item is depleted
	var/max_bites
	/// integrity spend after bite
	var/integrity_bite // integrity spend after bite
	/// How much nutrition add
	var/nutritional_value
	/// Grab if help_intent was used
	var/is_only_grab_intent
	/// If true - your item can be eaten without special diet check.
	var/is_always_eatable
	/// Amount of stack which will be spend on bite.
	var/stack_use

	var/static/alist/bites_count = alist()

/datum/element/eatable/New(
	current_bites = 0,
	material_type = MATERIAL_CLASS_NONE,
	max_bites = 1,
	integrity_bite = 10,
	nutritional_value = 20,
	is_only_grab_intent = FALSE,
	is_always_eatable = FALSE,
	stack_use = 1
)
	src.material_type = material_type
	src.max_bites = max_bites
	src.integrity_bite = integrity_bite
	src.nutritional_value = nutritional_value
	src.is_only_grab_intent = is_only_grab_intent
	src.is_always_eatable = is_always_eatable
	src.stack_use = stack_use

/datum/element/eatable/Attach(datum/target,
	material_type = MATERIAL_CLASS_NONE,
	max_bites = 1,
	integrity_bite = 10,
	nutritional_value = 20,
	is_only_grab_intent = FALSE,
	is_always_eatable = FALSE,
	stack_use = 1
)
	. = ..()
	if(!isitem(target))
		return ELEMENT_INCOMPATIBLE

	src.material_type = material_type
	src.max_bites = max_bites
	src.integrity_bite = integrity_bite
	src.nutritional_value = nutritional_value
	src.is_only_grab_intent = is_only_grab_intent
	src.is_always_eatable = is_always_eatable
	src.stack_use = stack_use

	RegisterSignal(target, COMSIG_ITEM_PRE_ATTACKBY, PROC_REF(pre_try_eat_item))
	RegisterSignal(target, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/element/eatable/Detach(datum/source, ...)
	UnregisterSignal(source, list(COMSIG_ITEM_PRE_ATTACKBY, COMSIG_ATOM_EXAMINE))
	bites_count -= source.UID()
	return ..()

/datum/element/eatable/proc/on_examine(datum/source, mob/living/carbon/human/human, list/examine_list)
	SIGNAL_HANDLER

	examine_list += item_string_material()

	if(!istype(human))
		return

	if(material_type & human.dna.species.special_diet)
		examine_list += "Вкуснятина! [is_only_grab_intent ? "\nНужно аккуратно есть." : ""]"

	if(!isstack(source))
		examine_list += get_bite_info(source)

/datum/element/eatable/proc/get_bite_info(datum/source)
	var/text
	var/bites_split = max_bites > 3 ? round(max_bites / 4) : 1
	var/current_bites = bites_count[source.UID()] || 0

	if(current_bites >= 1 && current_bites <= bites_split)
		text = "Выглядит покусанным..."

	else if(current_bites >= bites_split && current_bites <= (bites_split * 2))
		text = "Видны оторванные части..."

	else if((current_bites >= bites_split * 2) && current_bites <= (bites_split * 3))
		text = "Видна внутренняя часть..."

	else if(current_bites >= bites_split * 3)
		text = "Осталась одна труха..."

	return text

/datum/element/eatable/proc/item_string_material()
	var/material_string
	switch(material_type)
		if(MATERIAL_CLASS_NONE)
			return
		if(MATERIAL_CLASS_CLOTH)
			material_string = "\nТканевый предмет."
		if(MATERIAL_CLASS_TECH)
			material_string = "\nТехнологичный предмет."
		if(MATERIAL_CLASS_SOAP)
			material_string = "\nМыльный предмет."
	return material_string

/datum/element/eatable/proc/pre_try_eat_item(datum/source, mob/living/carbon/human/target, mob/user)
	SIGNAL_HANDLER

	if(!istype(target))
		return FALSE

	if(!(material_type & target.dna.species.special_diet) && !is_always_eatable)
		return FALSE

	if(is_only_grab_intent && user.a_intent != INTENT_GRAB)
		return FALSE

	user.changeNext_move(CLICK_CD_MELEE)
	INVOKE_ASYNC(src, PROC_REF(try_eat_item), source, target, user)

	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/element/eatable/proc/try_eat_item(datum/source, mob/living/carbon/human/target, mob/user)
	var/obj/item/item = source
	if(QDELETED(item) || QDELETED(target) || QDELETED(user))
		return FALSE
	var/feeding_intent = user.a_intent
	var/chat_message_to_user = "Вы кормите [target] [item.name]."
	var/chat_message_to_target = "[user] покормил[GEND_A_O_I(user)] вас [item.declent_ru(INSTRUMENTAL)]."

	switch(feeding_intent)
		if(INTENT_HELP, INTENT_GRAB)
			if(target.nutrition >= NUTRITION_LEVEL_FULL)
				chat_message_to_user = "В [target == user ? "вас" : target] больше не лезет [item.declent_ru(NOMINATIVE)]. [target == user ? "Вы" : target] наел[target == user ? "ись" : GEND_SYA_AS_OS_IS(target)]!"
				return FALSE
			else if(target == user)
				chat_message_to_user = "Вы откусили от [item.declent_ru(ACCUSATIVE)]. Вкуснятина!"
		if(INTENT_HARM)
			chat_message_to_user = "В [target == user ? "вас" : target] больше не лезет. Но [target == user ? "вы" : user] насильно запихива[target == user ? "ете" : PLUR_ET_YUT(user)] [item.declent_ru(ACCUSATIVE)] в рот!"
			if(target != user)
				chat_message_to_target = "В ваш рот насильно запихивают [item.declent_ru(ACCUSATIVE)]!"

	if(target != user)
		if(!forceFed(source, target, user, FALSE) || QDELETED(item) || QDELETED(target) || QDELETED(user))
			return FALSE
		if((feeding_intent == INTENT_HELP || feeding_intent == INTENT_GRAB) && target.nutrition >= NUTRITION_LEVEL_FULL)
			return FALSE

	if(feeding_intent == INTENT_HARM && target.nutrition >= NUTRITION_LEVEL_FULL)
		target.vomit(lost_nutrition = nutritional_value + 20)
		target.adjustStaminaLoss(15)

	if(target != user)
		to_chat(target, span_notice("[chat_message_to_target]"))
		add_attack_logs(user, item, "Force Fed [target], item [item]")

	if(!isstack(item))
		to_chat(user, span_notice("[chat_message_to_user]"))

	eat(source, target, user)
	return

/datum/element/eatable/proc/eat(datum/source, mob/target, mob/user)
	var/obj/item/item = source
	var/uid = source.UID()

	var/current_bites = bites_count[uid] || 0

	playsound(target.loc, 'sound/items/eatfood.ogg', 50, FALSE)
	if(!isvampire(target)) //Dont give nutrition to vampires
		target.adjust_nutrition(nutritional_value)

	SSticker.score.score_food_eaten++

	if(isstack(item))
		var/obj/item/stack/stack = item
		target.visible_message(span_notice("[target] съел[GEND_A_O_I(target)] [stack.declent_ru(ACCUSATIVE)]."))
		stack.use(stack_use)
	else
		current_bites++
		item.update_integrity(item.obj_integrity - integrity_bite)
		item.add_atom_colour(get_colour(current_bites), FIXED_COLOUR_PRIORITY)
		bites_count[uid] = current_bites
		if(current_bites >= max_bites)
			target.visible_message(span_notice("[target] доел[GEND_A_O_I(target)] [item.declent_ru(ACCUSATIVE)]."))
			qdel(item)
	return

/datum/element/eatable/proc/forceFed(datum/source, mob/target, mob/user, instant_application = FALSE)
	var/obj/item/item = source

	if(!instant_application)
		item.visible_message(span_warning("[user] пыта[PLUR_ET_YUT(user)]ся накормить [target], запихивая в рот [item.declent_ru(ACCUSATIVE)]."))
		if(!do_after(user, 2 SECONDS, target, NONE, interaction_key = source, max_interact_count = 1))
			return FALSE

	return TRUE

/datum/element/eatable/proc/get_colour(current_bites)
	var/bites_split = max_bites > 3 ? round(max_bites / 4) : 1
	var/colour

	if(current_bites >= 1 && current_bites <= bites_split)
		colour = "#d9e0e7ff"

	else if(current_bites >= bites_split && current_bites <= (bites_split * 2))
		colour = "#b7c3ccff"

	else if((current_bites >= bites_split * 2) && current_bites <= (bites_split * 3))
		colour = "#929eabff"

	else if(current_bites >= bites_split * 3)
		colour = "#697581ff"

	return colour
