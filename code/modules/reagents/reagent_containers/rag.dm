/obj/item/rag
	name = "damp rag"
	gender = FEMALE
	desc = "Ею можно оттереть грязь."
	w_class = WEIGHT_CLASS_TINY
	icon = 'icons/obj/toy.dmi'
	icon_state = "rag"
	item_flags = NOBLUDGEON
	resistance_flags = FLAMMABLE
	/// How bloody is this rag?
	var/blood_level = 0
	/// How many times has this rag been wrung out since last clean?
	var/wrings = 0

/obj/item/rag/get_ru_names()
	return alist(
		NOMINATIVE = "влажная тряпка",
		GENITIVE = "влажной тряпки",
		DATIVE = "влажной тряпке",
		ACCUSATIVE = "влажную тряпку",
		INSTRUMENTAL = "влажной тряпкой",
		PREPOSITIONAL = "влажной тряпке",
	)

/obj/item/rag/Initialize(mapload)
	. = ..()
	create_reagents(5, OPENCONTAINER)
	AddComponent(/datum/component/cleaner, 3 SECONDS, \
		pre_clean_callback = CALLBACK(src, PROC_REF(should_clean)), \
		on_cleaned_callback = CALLBACK(src, PROC_REF(on_cleaned)), \
	)
	AddElement(/datum/element/reagents_exposed_on_fire)
	AddElement(/datum/element/reagents_item_heatable)

/obj/item/rag/examine(mob/user)
	. = ..()
	. += span_notice("Смочите тряпку водой или космочистом, и грязь будет оттираться легче.")
	switch(blood_level)
		if(1 to 4)
			. += span_notice("Тряпка слегка запачкана, но ещё годится для уборки.")
		if(5 to 9)
			. += span_warning("Тряпка грязная! Ею ещё можно пару раз что-нибудь протереть.")
		if(10 to INFINITY)
			. += span_warning("Тряпка настолько грязная, что больше ничего не отмоет.")

/obj/item/rag/interact(mob/user)
	. = ..()
	if(loc != user || blood_level <= 4)
		return

	balloon_alert(user, "отжимаете тряпку...")
	if(!do_after(user, (wrings + 2) * 1 SECONDS, src))
		return

	wrings += 1
	blood_level *= 0.75

/obj/item/rag/pickup(mob/user)
	. = ..()
	if(prob(5 * blood_level))
		bloody_holder(user)

/obj/item/rag/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/reagent_containers/spray))
		if(tool.reagents.total_volume <= 0)
			balloon_alert(user, "распылитель пуст!")
			return ITEM_INTERACT_BLOCKING

		if(reagents.holder_full())
			balloon_alert(user, "тряпка уже пропитана!")
			return ITEM_INTERACT_BLOCKING

		tool.reagents.trans_to(reagents, tool.reagents.total_volume)
		balloon_alert(user, "тряпка смочена")
		var/obj/item/reagent_containers/spray/spray = tool
		playsound(src, spray.spray_sound, 33, TRUE, -6)
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/item/rag/proc/bloody_holder(mob/living/holder)
	/*
	if(ishuman(holder))
		var/mob/living/carbon/human/human_holder = holder
		human_holder.add_blood_DNA_to_items(GET_ATOM_BLOOD_DNA(src), ITEM_SLOT_GLOVES)
	else
		holder.add_blood_DNA(GET_ATOM_BLOOD_DNA(src))
	*/
	holder.transfer_blood_dna(blood_DNA)

/obj/item/rag/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] прижима[PLUR_ET_YUT(user)] тряпку к своему лицу и пыта[PLUR_ET_YUT(user)]ся задохнуться!"))
	return OXYLOSS

/obj/item/rag/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!iscarbon(interacting_with) || !reagents?.total_volume)
		return ..()
	var/mob/living/carbon/carbon_target = interacting_with
	carbon_target.transfer_blood_dna(blood_DNA)
	var/reagentlist = pretty_string_from_reagent_list(reagents.reagent_list)
	var/log_object = "containing [reagentlist]"
	if(!carbon_target.is_mouth_covered())
		reagents.reaction(carbon_target, REAGENT_INGEST)
		carbon_target.visible_message(span_danger("[user] прижима[PLUR_ET_YUT(user)] тряпку к лицу [carbon_target.declent_ru(GENITIVE)]!"), span_userdanger("[user] прижима[PLUR_ET_YUT(user)] тряпку к вашему лицу!"), span_hear("Вы слышите звуки борьбы и сдавленные крики."))
		add_attack_logs(user, carbon_target, "smothered [log_object]")
	else
		reagents.reaction(carbon_target, REAGENT_TOUCH)
		reagents.clear_reagents()
		carbon_target.visible_message(span_notice("[user] каса[PLUR_ET_YUT(user)]ся [carbon_target.declent_ru(GENITIVE)] тряпкой."))
		add_attack_logs(user, carbon_target, "touched [log_object]")
	return ITEM_INTERACT_SUCCESS

/obj/item/rag/wash_tg(clean_types)
	. = ..()
	if(!(clean_types & CLEAN_TYPE_BLOOD))
		return
	wrings = 0
	if(blood_level)
		blood_level = 0
		update_appearance()
		. |= COMPONENT_CLEANED|COMPONENT_CLEANED_GAIN_XP

///Checks whether or not we should clean.
/obj/item/rag/proc/should_clean(datum/cleaning_source, atom/atom_to_clean, mob/living/cleaner)
	if(cleaner.a_intent == INTENT_HARM && ismob(atom_to_clean))
		return CLEAN_BLOCKED|CLEAN_DONT_BLOCK_INTERACTION
	if(blood_level >= 10)
		// snowflakeeeee check to make it a bit more intuitive when cleaning the rag.
		if(istype(atom_to_clean, /obj/structure/sink))
			return CLEAN_BLOCKED|CLEAN_DONT_BLOCK_INTERACTION
		atom_to_clean.balloon_alert(cleaner, "тряпка слишком грязная!")
		return CLEAN_BLOCKED
	if(loc == cleaner)
		return CLEAN_ALLOWED
	return CLEAN_ALLOWED|CLEAN_NO_XP

///On cleaning, get the rag dirty
/obj/item/rag/proc/on_cleaned(datum/cleaning_source, atom/clean_target, mob/living/cleaner, was_successful, list/all_cleaned)
	if(!was_successful)
		return

	var/list/all_blood_dna = list()
	for(var/atom/movable/cleaned in all_cleaned)
		if(isturf(clean_target) && !HAS_TRAIT(cleaned, TRAIT_MOPABLE))
			continue
		// collect dna FIRST
		if(!isnull(all_cleaned[cleaned])) // Check if there was any blood on it, we don't want nulls in our list
			all_blood_dna |= all_cleaned[cleaned]
		// THEN pass on dna (though in some cases the cleaned item is being deleted)
		if(blood_level > 0 && !QDELING(cleaned))
			cleaned.transfer_blood_dna(blood_DNA)
		// THEN increment blood level
		if(length(all_cleaned[cleaned]))
			var/how_dirty = get_blood_level_of_movable(cleaned)
			if(!remove_cleanable_reagents(how_dirty))
				blood_level += how_dirty
		// you didn't think you could "clean" a burning person and escape scot-free did you?
		var/mob/living/living_cleaned = cleaned
		if((cleaned.resistance_flags & ON_FIRE) || (istype(living_cleaned) && living_cleaned.on_fire))
			fire_act(500, 100)

	// FINALLY add the dna to us
	if(length(all_blood_dna))
		transfer_blood_dna(all_blood_dna)
	update_appearance()
	if(blood_level >= 10)
		to_chat(cleaner, span_warning("Этой тряпкой уже ничего не отмыть. Сначала прополощите её!"))
	if(prob(10 * blood_level))
		bloody_holder(cleaner)

/// Checks an atom and returns how "dirty" it is scaled to our rag
/obj/item/rag/proc/get_blood_level_of_movable(atom/movable/what)
	PRIVATE_PROC(TRUE)
	if(istype(what, /obj/item/rag))
		var/obj/item/rag/friend_rag = what
		return friend_rag.blood_level
	if(istype(what, /obj/effect/decal/cleanable/blood))
		var/obj/effect/decal/cleanable/blood/mess = what
		return round(mess.bloodiness / 20, 1)
	return 1

/// Takes in a "dirty" amount and tries to "counteract" it with reagents, returning TRUE if successful
/obj/item/rag/proc/remove_cleanable_reagents(how_dirty = 1)
	PRIVATE_PROC(TRUE)
	var/amount_to_remove = how_dirty * 0.2
	// cleaner is the best at scrubbing blood
	if(reagents.has_reagent(/datum/reagent/space_cleaner, amount_to_remove))
		reagents.remove_reagent(/datum/reagent/space_cleaner, amount_to_remove)
		return TRUE

	// rest of the stuff is generically worse
	amount_to_remove = how_dirty * 1.2
	if(reagents.has_reagent(/datum/reagent/water, amount_to_remove))
		reagents.remove_reagent(/datum/reagent/water, amount_to_remove)
		return TRUE
	/*
	for(var/datum/reagent/other_reagent as anything in reagents.reagent_list)
		if((other_reagent.chemical_flags & REAGENT_CLEANS) && other_reagent.volume >= amount_to_remove)
			reagents.remove_reagent(other_reagent.type, amount_to_remove)
			return TRUE
	*/

	return FALSE

/obj/item/rag/update_appearance(updates)
	. = ..()
	// Gets closer to the mixed blood color as we get dirtier
	var/blood_color = src.blood_color || COLOR_RED
	var/list/color_breakdown = rgb2num(blood_color)
	var/v = max(1 - (0.1 * blood_level), 0)
	var/list/colormatrix = list(
		color_breakdown[1] / 255 + v * (1 - color_breakdown[1] / 255), 0, 0, 0,
		0, color_breakdown[2] / 255 + v * (1 - color_breakdown[2] / 255), 0, 0,
		0, 0, color_breakdown[3] / 255 + v * (1 - color_breakdown[3] / 255), 0,
		0, 0, 0, 1,
	)

	add_atom_colour(colormatrix, FIXED_COLOUR_PRIORITY)
