/// How much fizziness is added to the can of soda by throwing it, in percentage points
#define SODA_FIZZINESS_THROWN 15
/// How much fizziness is added to the can of soda by shaking it, in percentage points
#define SODA_FIZZINESS_SHAKE 5

// MARK: Base Can
/obj/item/reagent_containers/cup/soda_cans
	abstract_type = /obj/item/reagent_containers/cup/soda_cans
	name = "soda can"
	icon = 'icons/obj/drinks.dmi'
	icon_state = "cola"
	initial_reagent_flags = NONE
	// TODO: добавить obj_flags = CAN_BE_HIT после порта флага с ТГ
	possible_transfer_amounts = list(5, 10, 15, 25, 30)
	volume = 30
	throwforce = 12 // set to 0 upon being opened. Have you ever been domed by a soda can? Those things fucking hurt
	drink_type = SUGAR
	gender = FEMALE
	/// If the can hasn't been opened yet, this is the measure of how fizzed up it is from being shaken or thrown around. When opened, this is rolled as a percentage chance to burst
	var/fizziness = 0
	/// Have we been sealed with tape? And if so, what color is it?
	var/tape_color = null
	/// Color of our fuse, if any
	var/fuse_color = null
	/// Timer for our explosion
	var/fuse_timer = null
	/// Icon file the crushed can we leave behind uses.
	var/crushed_icon = 'icons/obj/trash.dmi'
	/// Icon state the crushed can we leave behind uses. Set from our own icon_state when left null.
	var/crushed_icon_state
	/// Material this container is made of (MAT_METAL, MAT_GLASS, MAT_PLASTIC), used for crushing and bottler recycling.
	var/container_material = MAT_METAL

/obj/item/reagent_containers/cup/soda_cans/Initialize(mapload, vol)
	. = ..()
	// TODO: AddElement(/datum/element/slapcrafting, string_list(list(/datum/crafting_recipe/improv_explosive)))
	if(isnull(crushed_icon_state))
		crushed_icon_state = icon_state

/obj/item/reagent_containers/cup/soda_cans/Destroy()
	if(!isnull(fuse_timer))
		deltimer(fuse_timer)
		fuse_timer = null
	return ..()

/obj/item/reagent_containers/cup/soda_cans/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	if(fuse_color && held_item?.tool_behaviour == TOOL_WIRECUTTER)
		context[SCREENTIP_CONTEXT_LMB] = "Перерезать фитиль"
		return CONTEXTUAL_SCREENTIP_SET

	if(isnull(held_item) || held_item == src)
		if(!is_drainable())
			context[SCREENTIP_CONTEXT_LMB] = tape_color ? "Сорвать изоленту" : "Открыть банку"
			if(!tape_color)
				context[SCREENTIP_CONTEXT_RMB] = "Встряхнуть"
			return CONTEXTUAL_SCREENTIP_SET
		return ..()

	if(is_drainable())
		if(!fuse_color && !tape_color && iscoil(held_item))
			context[SCREENTIP_CONTEXT_LMB] = "Прикрепить фитиль"
			return CONTEXTUAL_SCREENTIP_SET
		if(!tape_color && istype(held_item, /obj/item/stack/tape_roll))
			context[SCREENTIP_CONTEXT_LMB] = "Замотать изолентой"
			return CONTEXTUAL_SCREENTIP_SET

	if(fuse_color && !fuse_timer && held_item.get_temperature() >= FIRE_MINIMUM_TEMPERATURE_TO_EXIST)
		context[SCREENTIP_CONTEXT_LMB] = "Поджечь фитиль"
		return CONTEXTUAL_SCREENTIP_SET

	return ..()

/obj/item/reagent_containers/cup/soda_cans/examine(mob/user)
	. = ..()
	if(tape_color)
		. += span_notice("Отверстие замотано изолентой. Используйте [EXAMINE_HINT("ЛКМ")] в руке, чтобы сорвать её.")
	else if(!is_drainable())
		. += span_notice("<b>Закрыто</b>. Используйте [EXAMINE_HINT("ЛКМ")] в руке, чтобы открыть, или [EXAMINE_HINT("ПКМ")], чтобы встряхнуть.")
	else
		. += span_notice("<b>Открыто</b>.")
	if(fuse_color)
		. += span_warning("Из отверстия торчит [fuse_timer ? "горящий " : ""]фитиль!")

/obj/item/reagent_containers/cup/soda_cans/examine_more(mob/user)
	. = ..()
	if(!in_range(user, src))
		return
	if(fizziness > 30 && prob(fizziness * 2))
		. += span_notice("<i>Вы присматриваетесь к [declent_ru(DATIVE)] поближе и замечаете...</i>")
		. += "\t[span_warning("От [GEND_HIM_HER(src)] исходит зловещая аура газированности...")]"

/obj/item/reagent_containers/cup/soda_cans/proc/crush(atom/drop_loc)
	var/obj/item/trash/can/crushed_can = new /obj/item/trash/can(drop_loc)
	crushed_can.icon = crushed_icon
	crushed_can.icon_state = crushed_icon_state
	crushed_can.container_material = container_material
	if(container_material == MAT_GLASS)
		crushed_can.name = "broken bottle"
		playsound(drop_loc, 'sound/effects/glassbr3.ogg', rand(10, 50), TRUE)
	else
		playsound(drop_loc, 'sound/weapons/pierce.ogg', rand(10, 50), TRUE)
	return crushed_can

/obj/item/reagent_containers/cup/soda_cans/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!iscarbon(target) || reagents.total_volume || user.a_intent != INTENT_HARM || user.zone_selected != BODY_ZONE_HEAD)
		return ..()

	if(target == user)
		user.visible_message(
			span_warning("[user] смина[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] о свой лоб!"),
			span_notice("Вы сминаете [declent_ru(ACCUSATIVE)] о свой лоб."),
		)
	else
		user.visible_message(
			span_warning("[user] смина[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] о лоб [target.declent_ru(GENITIVE)]!"),
			span_notice("Вы сминаете [declent_ru(ACCUSATIVE)] о лоб [target.declent_ru(GENITIVE)]."),
		)
	crush(target.drop_location())
	qdel(src)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/soda_cans/bullet_act(obj/projectile/proj)
	. = ..()
	if(QDELETED(src))
		return
	if(!proj.damage || proj.damage_type != BRUTE)
		return
	var/obj/item/trash/can/crushed_can = crush(loc)
	var/atom/throw_target = get_edge_target_turf(crushed_can, pick(GLOB.alldirs))
	crushed_can.throw_at(throw_target, rand(1, 2), 7)
	qdel(src)

/obj/item/reagent_containers/cup/soda_cans/proc/open_soda(mob/user)
	if(tape_color)
		to_chat(user, span_notice("Вы срываете изоленту с отверстия [declent_ru(GENITIVE)]."))
		playsound(user, 'sound/items/duct_tape/duct_tape_rip.ogg', 50, TRUE)
		tape_color = null
		add_container_flags(OPENCONTAINER)
		update_appearance()
		return

	if(prob(fizziness))
		user.visible_message(
			span_danger("[user] открыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)], и на [GEND_HIS_HER(user)] внезапно вырывается струя шипящего содержимого!"),
			span_danger("Вы дёргаете за язычок [declent_ru(GENITIVE)], после чего вас внезапно окатывает потоком жидкости!"),
		)
		burst_soda(user, user, hide_message = TRUE)
		return

	to_chat(user, span_notice("Вы открываете [declent_ru(ACCUSATIVE)] со звучным хлопком."))
	add_container_flags(OPENCONTAINER)
	playsound(src, SFX_CAN_OPEN, 50, TRUE)
	throwforce = 0

/**
 * Burst the soda open on someone. Fun! Opens and empties the soda can, but does not crush it.
 *
 * Arguments:
 * * target - Who's getting covered in soda
 * * splasher - Mob responsible for splashing, if any (for logging)
 * * was_thrown - Whether the burst happened due to a throw impact
 * * hide_message - Stops the generic fizzing message, so you can do your own
 */
/obj/item/reagent_containers/cup/soda_cans/proc/burst_soda(atom/target, mob/splasher, was_thrown = FALSE, hide_message = FALSE)
	if(!target)
		return

	// TODO: раскомментировать после порта системы mood_event с ТГ
	/*
	if(ismob(target))
		var/mob/living/target_mob = target
		target_mob.add_mood_event("soda_spill", /datum/mood_event/soda_spill, src)
		for(var/mob/living/iter_mob in view(src, 7))
			if(iter_mob != target)
				iter_mob.add_mood_event("observed_soda_spill", /datum/mood_event/observed_soda_spill, target, src)
	*/

	playsound(src, 'sound/items/can/can_pop.ogg', 80, TRUE)
	if(!hide_message)
		visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] лопается, обливая шипящим содержимым [target.declent_ru(ACCUSATIVE)]!"))
	add_container_flags(OPENCONTAINER)
	throwforce = 0
	splash_reagents(target, splasher, was_thrown = was_thrown)

/obj/item/reagent_containers/cup/soda_cans/wirecutter_act(mob/living/user, obj/item/tool)
	if(!fuse_color)
		return NONE
	balloon_alert(user, "фитиль перерезан")
	tool.play_tool_sound(src, 50)
	add_fingerprint(user)
	fuse_color = null
	if(!isnull(fuse_timer))
		deltimer(fuse_timer)
		fuse_timer = null
		add_attack_logs(user, src, "disarmed rigged [src]")
	if(heatable)
		AddElement(/datum/element/reagents_item_heatable)
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/soda_cans/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/storage/bag/trash/cyborg))
		user.visible_message(
			span_notice("[user] засовыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] в свой уплотнитель мусора."),
			span_notice("Вы засовываете [declent_ru(ACCUSATIVE)] в свой уплотнитель мусора."),
		)
		var/obj/item/trash/can/crushed_can = crush(user.drop_location())
		qdel(src)
		crushed_can.attackby(tool, user, modifiers)
		return ITEM_INTERACT_SUCCESS

	if(iscoil(tool))
		if(fuse_color)
			balloon_alert(user, "фитиль уже прикреплён!")
			return ITEM_INTERACT_BLOCKING

		if(tape_color)
			balloon_alert(user, "отверстие замотано изолентой!")
			return ITEM_INTERACT_BLOCKING

		if(!is_drainable())
			balloon_alert(user, "сначала откройте банку!")
			return ITEM_INTERACT_BLOCKING

		var/obj/item/stack/cable_coil/coil = tool
		// var/coil_color = GLOB.cable_colors[coil.cable_color]
		var/coil_color = coil.color
		add_fingerprint(user)
		if(!coil.use(1))
			return ITEM_INTERACT_BLOCKING

		fuse_color = coil_color
		// Heating replaced with lighting the fuse
		RemoveElement(/datum/element/reagents_item_heatable)
		balloon_alert(user, "фитиль прикреплён")
		add_attack_logs(user, src, "attached a fuse to [src]")
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	// TODO: заменить на /obj/item/stack/medical/wrap/sticky_tape с greyscale_colors после порта с ТГ
	if(istype(tool, /obj/item/stack/tape_roll))
		if(tape_color)
			balloon_alert(user, "уже замотано изолентой!")
			return ITEM_INTERACT_BLOCKING

		if(!is_drainable())
			balloon_alert(user, "сначала откройте банку!")
			return ITEM_INTERACT_BLOCKING

		var/obj/item/stack/tape_roll/tape = tool
		add_fingerprint(user)
		if(!tape.use(1))
			return ITEM_INTERACT_BLOCKING

		tape_color = istype(tape, /obj/item/stack/tape_roll/thick) ? "#333333" : "#b8b8b8"
		balloon_alert(user, "замотано изолентой")
		reset_container_flags()
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(!fuse_color || tool.get_temperature() < FIRE_MINIMUM_TEMPERATURE_TO_EXIST)
		return ..()

	if(fuse_timer)
		balloon_alert(user, "фитиль уже горит!")
		return ITEM_INTERACT_BLOCKING

	add_fingerprint(user)
	add_attack_logs(user, src, "primed a rigged [src]")
	balloon_alert(user, "фитиль подожжён!")
	fuse_timer = addtimer(CALLBACK(src, PROC_REF(try_detonate)), rand(2 SECONDS, 4 SECONDS), TIMER_STOPPABLE)
	update_appearance()
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/soda_cans/proc/try_detonate()
	fuse_timer = null
	var/spark_flags = SPARK_ACT_WEAKEN_COMMON
	if(tape_color)
		spark_flags |= SPARK_ACT_ENCLOSED

	playsound(src, SFX_SPARKS, 50, TRUE)
	if(reagents.spark_act(0, spark_flags) & SPARK_ACT_DESTRUCTIVE)
		qdel(src)
		return

	// Was a dud
	fuse_color = null
	tape_color = null
	add_container_flags(OPENCONTAINER)
	if(heatable)
		AddElement(/datum/element/reagents_item_heatable)
	update_appearance()

/obj/item/reagent_containers/cup/soda_cans/update_overlays()
	. = ..()
	if(fuse_color)
		var/mutable_appearance/fuse_overlay = mutable_appearance('icons/obj/weapons/grenade.dmi', "improvised_grenade_fuse")
		fuse_overlay.color = fuse_color
		. += fuse_overlay

	if(tape_color)
		var/mutable_appearance/tape_overlay = mutable_appearance('icons/obj/weapons/grenade.dmi', "improvised_grenade_tape")
		tape_overlay.color = tape_color
		. += tape_overlay

	if(fuse_timer)
		. += mutable_appearance('icons/obj/weapons/grenade.dmi', "improvised_grenade_fuse_active")

/obj/item/reagent_containers/cup/soda_cans/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(. || is_open_container() || !reagents.total_volume || tape_color) // if it was caught, already opened, or has nothing in it
		return

	fizziness += SODA_FIZZINESS_THROWN
	if(!prob(fizziness))
		return

	visible_message(span_danger("От удара о [hit_atom.declent_ru(ACCUSATIVE)] [declent_ru(NOMINATIVE)] лопается, разливая содержимое вокруг!"))
	var/thrower = throwingdatum?.get_thrower()
	burst_soda(hit_atom, ismob(thrower) ? thrower : null, was_thrown = TRUE, hide_message = TRUE)
	if(QDELETED(src))
		return
	crush(loc)
	moveToNullspace()
	QDEL_IN(src, 1 SECONDS) // give it a second so it can still be logged for the throw impact

/obj/item/reagent_containers/cup/soda_cans/attack_self(mob/user)
	if(fuse_timer)
		balloon_alert(user, "фитиль горит!")
		return

	if(!is_drainable())
		open_soda(user)
		return

	return ..()

/obj/item/reagent_containers/cup/soda_cans/attack_self_secondary(mob/user)
	if(!is_drainable())
		playsound(src, 'sound/items/can/can_shake.ogg', 50, TRUE)
		user.visible_message(
			span_warning("[user] встряхива[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]!"),
			span_warning("Вы встряхиваете [declent_ru(ACCUSATIVE)]!"),
		)
		fizziness += SODA_FIZZINESS_SHAKE
		return
	return ..()

#undef SODA_FIZZINESS_THROWN
#undef SODA_FIZZINESS_SHAKE


// MARK: Can Types
/obj/item/reagent_containers/cup/soda_cans/cola
	name = "space cola"
	desc = "Это кола. Нестареющая классика."
	list_reagents = list(/datum/reagent/consumable/drink/cold/space_cola = 30)

/obj/item/reagent_containers/cup/soda_cans/cola/get_ru_names()
	return alist(
		NOMINATIVE = "банка колы",
		GENITIVE = "банки колы",
		DATIVE = "банке колы",
		ACCUSATIVE = "банку колы",
		INSTRUMENTAL = "банкой колы",
		PREPOSITIONAL = "банке колы",
	)

/obj/item/reagent_containers/cup/soda_cans/energy
	name = "heart attack"
	desc = "Пока сердце вам не скажет - \"Моя остановка\"."
	icon_state = "heart_attack"
	item_state = "heart_attack"
	list_reagents = list(/datum/reagent/consumable/drink/cold/energy = 30)

/obj/item/reagent_containers/cup/soda_cans/energy/get_ru_names()
	return alist(
		NOMINATIVE = "банка энергетика \"Сердечный Приступ\"",
		GENITIVE = "банки энергетика \"Сердечный Приступ\"",
		DATIVE = "банке энергетика \"Сердечный Приступ\"",
		ACCUSATIVE = "банку энергетика \"Сердечный Приступ\"",
		INSTRUMENTAL = "банкой энергетика \"Сердечный Приступ\"",
		PREPOSITIONAL = "банке энергетика \"Сердечный Приступ\"",
	)

/obj/item/reagent_containers/cup/soda_cans/energy/trop
	name = "tropical spasm"
	desc = "Почувствуйте бодрящий вкус тропических фруктов!"
	icon_state = "tropical_spasm"
	item_state = "tropical_spasm"
	list_reagents = list(/datum/reagent/consumable/drink/cold/energy/trop = 30)

/obj/item/reagent_containers/cup/soda_cans/energy/trop/get_ru_names()
	return alist(
		NOMINATIVE = "банка энергетика \"Тропический Спазм\"",
		GENITIVE = "банки энергетика \"Тропический Спазм\"",
		DATIVE = "банке энергетика \"Тропический Спазм\"",
		ACCUSATIVE = "банку энергетика \"Тропический Спазм\"",
		INSTRUMENTAL = "банкой энергетика \"Тропический Спазм\"",
		PREPOSITIONAL = "банке энергетика \"Тропический Спазм\"",
	)

/obj/item/reagent_containers/cup/soda_cans/energy/milk
	name = "milk flow"
	desc = "Для самых профессиональных геймеров."
	icon_state = "milk_flow"
	item_state = "milk_flow"
	list_reagents = list(/datum/reagent/consumable/drink/cold/energy/milk = 30)

/obj/item/reagent_containers/cup/soda_cans/energy/milk/get_ru_names()
	return alist(
		NOMINATIVE = "банка энергетика \"Молочный Удар\"",
		GENITIVE = "банки энергетика \"Молочный Удар\"",
		DATIVE = "банке энергетика \"Молочный Удар\"",
		ACCUSATIVE = "банку энергетика \"Молочный Удар\"",
		INSTRUMENTAL = "банкой энергетика \"Молочный Удар\"",
		PREPOSITIONAL = "банке энергетика \"Молочный Удар\"",
	)

/obj/item/reagent_containers/cup/soda_cans/energy/grey
	name = "GreyPower"
	desc = "Ваши руки будут гореть от \"Грей Энерджи\"."
	icon_state = "GreyPower"
	item_state = "GreyPower"
	list_reagents = list(/datum/reagent/consumable/drink/cold/energy/grey = 30)

/obj/item/reagent_containers/cup/soda_cans/energy/grey/get_ru_names()
	return alist(
		NOMINATIVE = "банка энергетика \"Грей Энерджи\"",
		GENITIVE = "банки энергетика \"Грей Энерджи\"",
		DATIVE = "банке энергетика \"Грей Энерджи\"",
		ACCUSATIVE = "банку энергетика \"Грей Энерджи\"",
		INSTRUMENTAL = "банкой энергетика \"Грей Энерджи\"",
		PREPOSITIONAL = "банке энергетика \"Грей Энерджи\"",
	)

/obj/item/reagent_containers/cup/soda_cans/beer
	name = "space beer"
	desc = "Вода, солод и хмель — а больше и не требуется."
	icon_state = "beer"
	container_material = MAT_GLASS
	list_reagents = list(/datum/reagent/consumable/ethanol/beer = 30)

/obj/item/reagent_containers/cup/soda_cans/beer/almost_empty
	list_reagents = list(/datum/reagent/consumable/ethanol/beer = 1)

/obj/item/reagent_containers/cup/soda_cans/beer/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка пива",
		GENITIVE = "бутылки пива",
		DATIVE = "бутылке пива",
		ACCUSATIVE = "бутылку пива",
		INSTRUMENTAL = "бутылкой пива",
		PREPOSITIONAL = "бутылке пива",
	)

/obj/item/reagent_containers/cup/soda_cans/non_alcoholic_beer
	name = "non-alcoholic beer"
	desc = "Любимое пойло студентов и тех, кто за рулём."
	icon_state = "alcoholfreebeercan"
	list_reagents = list(/datum/reagent/consumable/drink/non_alcoholic_beer = 30)

/obj/item/reagent_containers/cup/soda_cans/non_alcoholic_beer/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка безалкогольного пива",
		GENITIVE = "бутылки безалкогольного пива",
		DATIVE = "бутылке безалкогольного пива",
		ACCUSATIVE = "бутылку безалкогольного пива",
		INSTRUMENTAL = "бутылкой безалкогольного пива",
		PREPOSITIONAL = "бутылке безалкогольного пива",
	)

/obj/item/reagent_containers/cup/soda_cans/adminbooze
	name = "admin booze"
	desc = "Бутылированные слёзы Гриффона. Пить со всей осторожностью."
	icon_state = "adminbooze"
	volume = 50
	container_material = MAT_GLASS
	list_reagents = list(
		/datum/reagent/medicine/adminordrazine = 5,
		/datum/reagent/consumable/capsaicin = 5,
		/datum/reagent/methamphetamine= 20,
		/datum/reagent/consumable/ethanol/thirteenloko = 20,
	)

/obj/item/reagent_containers/cup/soda_cans/adminbooze/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка настойки \"Админово Пойло\"",
		GENITIVE = "бутылки настойки \"Админово Пойло\"",
		DATIVE = "бутылке настойки \"Админово Пойло\"",
		ACCUSATIVE = "бутылку настойки \"Админово Пойло\"",
		INSTRUMENTAL = "бутылкой настойки \"Админово Пойло\"",
		PREPOSITIONAL = "бутылке настойки \"Админово Пойло\"",
	)

/obj/item/reagent_containers/cup/soda_cans/madminmalt
	name = "madmin malt"
	desc = "Бутылированная эссенция ярости администрации. Пить с <i>ПРЕДЕЛЬНОЙ</i> осторожностью."
	icon_state = "madminmalt"
	volume = 50
	container_material = MAT_GLASS
	list_reagents = list(
		/datum/reagent/hellwater = 20,
		/datum/reagent/consumable/ethanol/neurotoxin = 15,
		/datum/reagent/consumable/ethanol/thirteenloko = 15,
	)

/obj/item/reagent_containers/cup/soda_cans/madminmalt/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка настойки \"Ярость Админа\"",
		GENITIVE = "бутылки настойки \"Ярость Админа\"",
		DATIVE = "бутылке настойки \"Ярость Админа\"",
		ACCUSATIVE = "бутылку настойки \"Ярость Админа\"",
		INSTRUMENTAL = "бутылкой настойки \"Ярость Админа\"",
		PREPOSITIONAL = "бутылке настойки \"Ярость Админа\"",
	)

/obj/item/reagent_containers/cup/soda_cans/badminbrew
	name = "badmin brew"
	desc = "Бутылированная эссенция со вкусом щитспавна и ужасных ивентов. Наверное, это вам пить не стоит."
	icon_state = "badminbrew"
	volume = 50
	container_material = MAT_GLASS
	list_reagents = list(
		/datum/reagent/mutagen = 25,
		/datum/reagent/medicine/charcoal = 10,
		/datum/reagent/consumable/ethanol/thirteenloko = 15,
	)

/obj/item/reagent_containers/cup/soda_cans/badminbrew/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка настойки \"Плохой Админ\"",
		GENITIVE = "бутылки настойки \"Плохой Админ\"",
		DATIVE = "бутылке настойки \"Плохой Админ\"",
		ACCUSATIVE = "бутылку настойки \"Плохой Админ\"",
		INSTRUMENTAL = "бутылкой настойки \"Плохой Админ\"",
		PREPOSITIONAL = "бутылке настойки \"Плохой Админ\"",
	)

/obj/item/reagent_containers/cup/soda_cans/ale
	name = "Tail Tells Tales Ale"
	desc = "К этикетке прикреплён хвостик, который тянется по всей длине банки. Если вы его оторвете, то сможете прочитать короткую легенду на его обратной стороне."
	icon_state = "alebottle"
	item_state = "beer"
	container_material = MAT_GLASS
	list_reagents = list(/datum/reagent/consumable/ethanol/ale = 30)

/obj/item/reagent_containers/cup/soda_cans/ale/get_ru_names()
	return alist(
		NOMINATIVE = "бутылка эля \"Хвостатые Истории\"",
		GENITIVE = "бутылки эля \"Хвостатые Истории\"",
		DATIVE = "бутылке эля \"Хвостатые Истории\"",
		ACCUSATIVE = "бутылку эля \"Хвостатые Истории\"",
		INSTRUMENTAL = "бутылкой эля \"Хвостатые Истории\"",
		PREPOSITIONAL = "бутылке эля \"Хвостатые Истории\"",
	)

/obj/item/reagent_containers/cup/soda_cans/space_mountain_wind
	name = "Space Mountain Wind"
	desc = "Проходит насквозь, словно космический ветер."
	icon_state = "space_mountain_wind"
	list_reagents = list(/datum/reagent/consumable/drink/cold/spacemountainwind = 30)

/obj/item/reagent_containers/cup/soda_cans/space_mountain_wind/get_ru_names()
	return alist(
		NOMINATIVE = "банка газировки \"Космический Маунтин Винд\"",
		GENITIVE = "банки газировки \"Космический Маунтин Винд\"",
		DATIVE = "банке газировки \"Космический Маунтин Винд\"",
		ACCUSATIVE = "банку газировки \"Космический Маунтин Винд\"",
		INSTRUMENTAL = "банкой газировки \"Космический Маунтин Винд\"",
		PREPOSITIONAL = "банке газировки \"Космический Маунтин Винд\"",
	)

/obj/item/reagent_containers/cup/soda_cans/thirteenloko
	name = "Thirteen Loko"
	desc = "Главный Врач предупредил, что употребление этого напитка может привести к судорогам, слепоте, опьянению или даже смерти. Пожалуйста, пейте осторожно."
	icon_state = "thirteen_loko"
	list_reagents = list(
		/datum/reagent/consumable/ethanol/thirteenloko = 25,
		/datum/reagent/psilocybin = 5,
	)

/obj/item/reagent_containers/cup/soda_cans/thirteenloko/get_ru_names()
	return alist(
		NOMINATIVE = "банка алкогольной газировки \"Тринадцатый Локо\"",
		GENITIVE = "банки алкогольной газировки \"Тринадцатый Локо\"",
		DATIVE = "банке алкогольной газировки \"Тринадцатый Локо\"",
		ACCUSATIVE = "банку алкогольной газировки \"Тринадцатый Локо\"",
		INSTRUMENTAL = "банкой алкогольной газировки \"Тринадцатый Локо\"",
		PREPOSITIONAL = "банке алкогольной газировки \"Тринадцатый Локо\"",
	)

/obj/item/reagent_containers/cup/soda_cans/dr_gibb
	name = "Dr. Gibb"
	desc = "Освежающая смесь из 42 различных вкусов!"
	icon_state = "dr_gibb"
	list_reagents = list(/datum/reagent/consumable/drink/cold/dr_gibb = 30)

/obj/item/reagent_containers/cup/soda_cans/dr_gibb/get_ru_names()
	return alist(
		NOMINATIVE = "банка газировки \"Доктор Гибб\"",
		GENITIVE = "банки газировки \"Доктор Гибб\"",
		DATIVE = "банке газировки \"Доктор Гибб\"",
		ACCUSATIVE = "банку газировки \"Доктор Гибб\"",
		INSTRUMENTAL = "банкой газировки \"Доктор Гибб\"",
		PREPOSITIONAL = "банке газировки \"Доктор Гибб\"",
	)

/obj/item/reagent_containers/cup/soda_cans/starkist
	name = "Star-kist"
	desc = "Вкус звёзд в жидком виде. И тунца..?"
	icon_state = "starkist"
	list_reagents = list(/datum/reagent/consumable/drink/cold/brownstar = 30)

/obj/item/reagent_containers/cup/soda_cans/starkist/get_ru_names()
	return alist(
		NOMINATIVE = "банка газировки \"Стар-Кист\"",
		GENITIVE = "банки газировки \"Стар-Кист\"",
		DATIVE = "банке газировки \"Стар-Кист\"",
		ACCUSATIVE = "банку газировки \"Стар-Кист\"",
		INSTRUMENTAL = "банкой газировки \"Стар-Кист\"",
		PREPOSITIONAL = "банке газировки \"Стар-Кист\"",
	)

/obj/item/reagent_containers/cup/soda_cans/space_up
	name = "Space-Up"
	desc = "На вкус как дыра в обшивке у вас во рту. Да, звучит странно."
	icon_state = "space-up"
	list_reagents = list(/datum/reagent/consumable/drink/cold/space_up = 30)

/obj/item/reagent_containers/cup/soda_cans/space_up/get_ru_names()
	return alist(
		NOMINATIVE = "банка газировки \"Спейс-Ап\"",
		GENITIVE = "банки газировки \"Спейс-Ап\"",
		DATIVE = "банке газировки \"Спейс-Ап\"",
		ACCUSATIVE = "банку газировки \"Спейс-Ап\"",
		INSTRUMENTAL = "банкой газировки \"Спейс-Ап\"",
		PREPOSITIONAL = "банке газировки \"Спейс-Ап\"",
	)

/obj/item/reagent_containers/cup/soda_cans/lemon_lime
	name = "Lemon-Lime"
	desc = "Терпкая газировка, состоящяя на 0,5% из натуральных цитрусовых!"
	icon_state = "lemon-lime"
	list_reagents = list(/datum/reagent/consumable/drink/cold/lemon_lime = 30)

/obj/item/reagent_containers/cup/soda_cans/lemon_lime/get_ru_names()
	return alist(
		NOMINATIVE = "банка газировки \"Лимон-Лайм\"",
		GENITIVE = "банки газировки \"Лимон-Лайм\"",
		DATIVE = "банке газировки \"Лимон-Лайм\"",
		ACCUSATIVE = "банку газировки \"Лимон-Лайм\"",
		INSTRUMENTAL = "банкой газировки \"Лимон-Лайм\"",
		PREPOSITIONAL = "банке газировки \"Лимон-Лайм\"",
	)

/obj/item/reagent_containers/cup/soda_cans/iced_tea
	name = "Vrisk Serket Iced Tea"
	desc = "Этот сладкий, освежающий вкус южной земли. Так вот откуда он, да? Южная Земля, верно?"
	icon_state = "ice_tea_can"
	list_reagents = list(/datum/reagent/consumable/drink/tea/icetea = 30)

/obj/item/reagent_containers/cup/soda_cans/iced_tea/get_ru_names()
	return alist(
		NOMINATIVE = "банка чая со льдом \"Вриск Секретный\"",
		GENITIVE = "банки чая со льдом \"Вриск Секретный\"",
		DATIVE = "банке чая со льдом \"Вриск Секретный\"",
		ACCUSATIVE = "банку чая со льдом \"Вриск Секретный\"",
		INSTRUMENTAL = "банкой чая со льдом \"Вриск Секретный\"",
		PREPOSITIONAL = "банке чая со льдом \"Вриск Секретный\"",
	)

/obj/item/reagent_containers/cup/soda_cans/grape_juice
	name = "Refreshing Purple Grapel Juice"
	desc = "500 страниц правил о том, как начать драку с этим соком!"
	icon_state = "purple_can"
	list_reagents = list(/datum/reagent/consumable/drink/grapejuice = 30)

/obj/item/reagent_containers/cup/soda_cans/grape_juice/get_ru_names()
	return alist(
		NOMINATIVE = "банка виноградного сока \"Освежающе-Фиолетовый\"",
		GENITIVE = "банки виноградного сока \"Освежающе-Фиолетовый\"",
		DATIVE = "банке виноградного сока \"Освежающе-Фиолетовый\"",
		ACCUSATIVE = "банку виноградного сока \"Освежающе-Фиолетовый\"",
		INSTRUMENTAL = "банкой виноградного сока \"Освежающе-Фиолетовый\"",
		PREPOSITIONAL = "банке виноградного сока \"Освежающе-Фиолетовый\"",
	)

/obj/item/reagent_containers/cup/soda_cans/tonic
	name = "T-Borg's Tonic Water"
	desc = "Вкус странный, но, по крайней мере, хинин держит Космическую Малярию на расстоянии."
	icon_state = "tonic"
	list_reagents = list(/datum/reagent/consumable/drink/cold/tonic = 30)

/obj/item/reagent_containers/cup/soda_cans/tonic/get_ru_names()
	return alist(
		NOMINATIVE = "банка тоника \"Т-Борг\"",
		GENITIVE = "банки тоника \"Т-Борг\"",
		DATIVE = "банке тоника \"Т-Борг\"",
		ACCUSATIVE = "банку тоника \"Т-Борг\"",
		INSTRUMENTAL = "банкой тоника \"Т-Борг\"",
		PREPOSITIONAL = "банке тоника \"Т-Борг\"",
	)

/obj/item/reagent_containers/cup/soda_cans/sodawater
	name = "soda water"
	desc = "Вода с газами. Освежает и приятно щекочет во рту."
	icon_state = "sodawater"
	list_reagents = list(/datum/reagent/consumable/drink/cold/sodawater = 30)

/obj/item/reagent_containers/cup/soda_cans/sodawater/get_ru_names()
	return alist(
		NOMINATIVE = "банка содовой",
		GENITIVE = "банки содовой",
		DATIVE = "банке содовой",
		ACCUSATIVE = "банку содовой",
		INSTRUMENTAL = "банкой содовой",
		PREPOSITIONAL = "банке содовой",
	)

/obj/item/reagent_containers/cup/soda_cans/synthanol
	name = "Beep's Classic Synthanol"
	desc = "Бухло для КПБ. Что бы там не находилось внутри, им нравится."
	icon_state = "synthanolcan"
	list_reagents = list(/datum/reagent/consumable/ethanol/synthanol = 30)

/obj/item/reagent_containers/cup/soda_cans/synthanol/get_ru_names()
	return alist(
		NOMINATIVE = "банка синтанола \"Биб Классический\"",
		GENITIVE = "банки синтанола \"Биб Классический\"",
		DATIVE = "банке синтанола \"Биб Классический\"",
		ACCUSATIVE = "банку синтанола \"Биб Классический\"",
		INSTRUMENTAL = "банкой синтанола \"Биб Классический\"",
		PREPOSITIONAL = "банке синтанола \"Биб Классический\"",
	)

// MARK: Bottler Stuff
/obj/item/reagent_containers/cup/soda_cans/bottler
	abstract_type = /obj/item/reagent_containers/cup/soda_cans/bottler
	name = "generic beverage container"
	desc = "Это даже не должно быть заспавненным. Позор тебе, педаль."
	icon_state = "glass_bottle"
	volume = 50
	possible_transfer_amounts = list(5, 10, 15, 20, 25, 30, 50)
	fill_icon_thresholds = list(1, 10, 20, 30, 40, 50)

/obj/item/reagent_containers/cup/soda_cans/bottler/glass_bottle
	name = "glass bottle"
	desc = "Стеклянная бутылка, подходящая для напитков."
	container_material = MAT_GLASS

/obj/item/reagent_containers/cup/soda_cans/bottler/glass_bottle/get_ru_names()
	return alist(
		NOMINATIVE = "стеклянная бутылка",
		GENITIVE = "стеклянной бутылки",
		DATIVE = "стеклянной бутылке",
		ACCUSATIVE = "стеклянную бутылку",
		INSTRUMENTAL = "стеклянной бутылкой",
		PREPOSITIONAL = "стеклянной бутылке",
	)

/obj/item/reagent_containers/cup/soda_cans/bottler/plastic_bottle
	name = "plastic bottle"
	desc = "Пластиковая бутылка, подходящая для напитков."
	icon_state = "plastic_bottle"
	container_material = MAT_PLASTIC

/obj/item/reagent_containers/cup/soda_cans/bottler/plastic_bottle/get_ru_names()
	return alist(
		NOMINATIVE = "пластиковая бутылка",
		GENITIVE = "пластиковой бутылки",
		DATIVE = "пластиковой бутылке",
		ACCUSATIVE = "пластиковую бутылку",
		INSTRUMENTAL = "пластиковой бутылкой",
		PREPOSITIONAL = "пластиковой бутылке",
	)

/obj/item/reagent_containers/cup/soda_cans/bottler/metal_can
	name = "metal can"
	desc = "Металлическая банка, подходящая для напитков."
	icon_state = "metal_can"
	fill_icon_thresholds = null

/obj/item/reagent_containers/cup/soda_cans/bottler/metal_can/get_ru_names()
	return alist(
		NOMINATIVE = "металлическая банка",
		GENITIVE = "металлической банки",
		DATIVE = "металлической банке",
		ACCUSATIVE = "металлическую банку",
		INSTRUMENTAL = "металлической банкой",
		PREPOSITIONAL = "металлической банке",
	)
