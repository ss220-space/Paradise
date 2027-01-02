// MARK: Base Cup
/obj/item/reagent_containers/cup
	abstract_type = /obj/item/reagent_containers/cup
	name = " "
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(5, 10, 15, 20, 25, 30, 50)
	volume = 50
	initial_reagent_flags = OPENCONTAINER | DUNKABLE
	resistance_flags = ACID_PROOF
	reagent_container_liquid_sound = SFX_DEFAULT_LIQUID_SLOSH

	/// Like Edible's food type, what kind of drink is this?
	var/drink_type = NONE
	/// How much we drink at once, shot glasses drink more.
	var/gulp_size = 5
	/// Whether the 'bottle' is made of glass or not so that milk cartons dont shatter when someone gets hit by it.
	var/is_glass = FALSE
	/// What kind of chem transfer method does this cup use. Defaults to INGEST
	var/reagent_consumption_method = REAGENT_INGEST
	/// What sound does our consumption play on consuming from the container?
	var/consumption_sound = 'sound/items/drink.ogg'
	/// Whether to allow heating up the contents with a source of flame.
	var/heatable = TRUE
	/// Can we put a lid on this container?
	var/can_lid = FALSE
	/// Does this container have a lid on right now?
	var/has_lid = FALSE
	/// Assembly attached to our lid
	var/obj/item/assembly_holder/lid_assembly = null
	/// Power cell attached to the side of the container
	var/obj/item/stock_parts/cell/attached_cell = null
	/// Have we added wiring to the cell?
	var/cell_wired = FALSE
	/// Visual y-offset for the assembly on our lid
	var/assembly_pixel_y = 0
	/// The last time we have checked for taste.
	COOLDOWN_DECLARE(last_check_time)

/obj/item/reagent_containers/cup/Initialize(mapload, vol)
	. = ..()
	if(heatable)
		AddElement(/datum/element/reagents_item_heatable)
	register_context()
	register_item_context()

	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/item/reagent_containers/cup/Destroy(force)
	QDEL_NULL(lid_assembly)
	QDEL_NULL(attached_cell)
	return ..()

/obj/item/reagent_containers/cup/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()

	if(cell_wired && held_item?.tool_behaviour == TOOL_WIRECUTTER)
		context[SCREENTIP_CONTEXT_LMB] = "Перерезать провода"
		return CONTEXTUAL_SCREENTIP_SET

	if(isnull(held_item) || held_item == src)
		if(can_lid)
			if(attached_cell)
				context[SCREENTIP_CONTEXT_ALT_LMB] = "Отсоединить батарею"
			else if(lid_assembly)
				context[SCREENTIP_CONTEXT_ALT_LMB] = "Отсоединить заготовку"
			else
				context[SCREENTIP_CONTEXT_ALT_LMB] = "[has_lid ? "Снять" : "Надеть"] крышку"
			. = CONTEXTUAL_SCREENTIP_SET
		if(has_variable_transfer_amount)
			context[SCREENTIP_CONTEXT_LMB] = "Перемещать больше"
			context[SCREENTIP_CONTEXT_RMB] = "Перемещать меньше"
			. = CONTEXTUAL_SCREENTIP_SET
		return

	if(!can_lid)
		return
	if(has_lid && isnull(lid_assembly) && istype(held_item, /obj/item/assembly_holder))
		context[SCREENTIP_CONTEXT_LMB] = "Прикрепить заготовку"
		return CONTEXTUAL_SCREENTIP_SET
	if(isnull(attached_cell) && !isnull(lid_assembly) && iscell(held_item))
		context[SCREENTIP_CONTEXT_LMB] = "Прикрепить батарею"
		return CONTEXTUAL_SCREENTIP_SET
	if(attached_cell && !cell_wired && iscoil(held_item))
		context[SCREENTIP_CONTEXT_LMB] = "Подключить провода"
		return CONTEXTUAL_SCREENTIP_SET

/obj/item/reagent_containers/cup/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	. = ..()

	if(!is_open_container() || target == source)
		return

	if(user.a_intent == INTENT_HARM && reagents.total_volume)
		context[SCREENTIP_CONTEXT_RMB] = "Вылить содержимое на цель"
		. = CONTEXTUAL_SCREENTIP_SET

	if(target.is_refillable() && reagents.total_volume)
		context[SCREENTIP_CONTEXT_LMB] = "Вылить в [iscup(target) ? "эту ёмкость" : "этот объект"]"
		. = CONTEXTUAL_SCREENTIP_SET

	if(isliving(target) && reagents.total_volume)
		context[SCREENTIP_CONTEXT_LMB] = "[target == user ? "Сделать глоток" : "Напоить"] из ёмкости"
		context[SCREENTIP_CONTEXT_RMB] = "[target == user ? "Пить" : "Поить"] до опустошения"
		. = CONTEXTUAL_SCREENTIP_SET

	if(target.is_drainable() && !is_reagent_container(target))
		context[SCREENTIP_CONTEXT_RMB] = "Налить отсюда"
		. = CONTEXTUAL_SCREENTIP_SET

/obj/item/reagent_containers/cup/examine(mob/user)
	. = ..()
	if(can_lid)
		if(has_lid)
			. += span_notice("Закрыто крышкой[lid_assembly ? " с прикреплённой заготовкой" : ""]. Используйте [EXAMINE_HINT("ALT+ЛКМ")], чтобы [attached_cell ? "отсоединить батарею" : (lid_assembly ? "отсоединить заготовку" : "снять крышку")].")
		else
			. += span_notice("Может быть закрыто крышкой. Используйте [EXAMINE_HINT("ALT+ЛКМ")], чтобы надеть её.")

// TODO: заменить после порта `edible` компонента с ТГ
/obj/item/reagent_containers/cup/proc/checkLiked(fraction, mob/eater)
	if(!COOLDOWN_FINISHED(src, last_check_time))
		return FALSE
	if(!ishuman(eater))
		return FALSE
	var/mob/living/carbon/human/gourmand = eater

	var/drink_taste_reaction

	if(drink_type & gourmand.dna.species.toxic_food)
		drink_taste_reaction = FOOD_TOXIC
	else if(drink_type & gourmand.dna.species.disliked_food)
		drink_taste_reaction = FOOD_DISLIKED
	else if(drink_type & gourmand.dna.species.liked_food)
		drink_taste_reaction = FOOD_LIKED

	switch(drink_taste_reaction)
		if(FOOD_TOXIC)
			to_chat(gourmand, span_danger("Это было отвратительно! Мерзость!"))
			gourmand.AdjustDisgust((25 + 30 * fraction) STATUS_EFFECT_CONSTANT)
		if(FOOD_DISLIKED)
			to_chat(gourmand, span_warning("Это было очень невкусно. Фу."))
			gourmand.AdjustDisgust((15 + 16 * fraction) STATUS_EFFECT_CONSTANT)
		if(FOOD_LIKED)
			to_chat(gourmand, span_notice("Какой замечательный вкус!"))
			gourmand.AdjustDisgust((-12 + -8 * fraction) STATUS_EFFECT_CONSTANT)

	COOLDOWN_START(src, last_check_time, 5 SECONDS)

/obj/item/reagent_containers/cup/proc/try_drink(mob/living/target_mob, mob/living/user, repeat_drinking = FALSE)
	if(!can_consume(target_mob, user))
		return ITEM_INTERACT_BLOCKING

	user.changeNext_move(CLICK_CD_MELEE)
	if(target_mob != user)
		if(DOING_INTERACTION_WITH_TARGET(user, target_mob))
			return ITEM_INTERACT_BLOCKING
		target_mob.visible_message(
			span_danger("[user] пыта[PLUR_ET_YUT(user)]ся напоить содержимым [declent_ru(GENITIVE)] [target_mob]!"),
			span_userdanger("[user] пыта[PLUR_ET_YUT(user)]ся напоить вас содержимым [declent_ru(GENITIVE)]!"),
		)
		if(target_mob.is_blind())
			to_chat(target_mob, span_userdanger("Кто-то пытается вас чем-то напоить!"))
		if(!do_after(user, 3 SECONDS, target_mob))
			return ITEM_INTERACT_BLOCKING
		if(!reagents || !reagents.total_volume)
			return ITEM_INTERACT_BLOCKING // The drink might be empty after the delay, such as by spam-feeding
		target_mob.visible_message(
			span_danger("[user] напоил[GEND_A_O_I(user)] [target_mob] содержимым [declent_ru(GENITIVE)]!"),
			span_userdanger("[user] напоил[GEND_A_O_I(user)] вас содержимым [declent_ru(GENITIVE)]!"),
		)
		if(target_mob.is_blind())
			to_chat(target_mob, span_userdanger("Вас чем-то напоили!"))
		add_attack_logs(user, target_mob, "Fed with [name] containing [reagents.log_list()]")

	else
		if(repeat_drinking)
			if(DOING_INTERACTION_WITH_TARGET(user, user))
				return ITEM_INTERACT_BLOCKING
			user.visible_message(
				span_notice("[user] пыта[PLUR_ET_YUT(user)]ся попить из [declent_ru(GENITIVE)]."),
				ignored_mobs = list(user),
			)
			to_chat(user, span_notice("Вы пытаетесь попить из [declent_ru(GENITIVE)]."))
			if(!do_after(user, 1.25 SECONDS, user, DA_IGNORE_USER_LOC_CHANGE))
				return ITEM_INTERACT_BLOCKING
			if(!reagents || !reagents.total_volume)
				return ITEM_INTERACT_BLOCKING
			user.visible_message(
				span_notice("[user] пь[PLUR_ET_YUT(user)] из [declent_ru(GENITIVE)]."),
				ignored_mobs = list(user),
			)
		to_chat(user, span_notice("Вы делаете глоток из [declent_ru(GENITIVE)]."))

	SEND_SIGNAL(src, COMSIG_GLASS_DRANK, target_mob, user)
	var/fraction = min(gulp_size / reagents.total_volume, 1)
	reagents.trans_to(target_mob, gulp_size)
	reagents.reaction(target_mob, reagent_consumption_method, fraction)
	checkLiked(fraction, target_mob)
	playsound(target_mob, consumption_sound, rand(10, 50), TRUE)

	if(repeat_drinking)
		return try_drink(target_mob, user, TRUE) | ITEM_INTERACT_SUCCESS

	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	. = ..()

	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!is_open_container())
		return NONE

	if(target.is_refillable()) //Something like a glass. Player probably wants to transfer TO it.
		return try_refill(target, user)

	if(isliving(target))
		return try_drink(target, user)

	return NONE

/obj/item/reagent_containers/cup/interact_with_atom_secondary(atom/target, mob/living/user, list/modifiers)
	. = ..()

	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!is_open_container())
		return NONE

	if(target.is_drainable() && !is_reagent_container(target)) //A dispenser. Transfer FROM it.
		return try_drain(target, user)

	if(isliving(target))
		return try_drink(target, user, TRUE)

	return NONE

/obj/item/reagent_containers/cup/proc/try_attach_assembly(mob/living/user, obj/item/assembly_holder/assembly)
	if(!can_lid)
		balloon_alert(user, "несовместимо!")
		return ITEM_INTERACT_BLOCKING
	if(!has_lid)
		balloon_alert(user, "сначала наденьте крышку!")
		return ITEM_INTERACT_BLOCKING
	if(lid_assembly)
		balloon_alert(user, "заготовка уже прикреплена!")
		return ITEM_INTERACT_BLOCKING
	if(!attach_assembly(assembly, user))
		return ITEM_INTERACT_BLOCKING

	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/proc/try_attach_cell(mob/living/user, obj/item/tool)
	if(attached_cell)
		balloon_alert(user, "батарея уже прикреплена!")
		return ITEM_INTERACT_BLOCKING

	if(isnull(locate(/obj/item/assembly/igniter) in lid_assembly))
		balloon_alert(user, "отсутствует поджигатель!")
		return ITEM_INTERACT_BLOCKING

	if(!user.drop_transfer_item_to_loc(tool, src))
		return ITEM_INTERACT_BLOCKING

	balloon_alert(user, "батарея прикреплена")
	add_fingerprint(user)
	add_attack_logs(user, src, "attached [tool.name] to [src]")
	attached_cell = tool
	attached_cell.pixel_x = 0
	attached_cell.pixel_y = 0
	attached_cell.pixel_z = -4
	update_appearance()
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/proc/try_wire_attached_cell(mob/living/user, obj/item/stack/cable_coil/cable)
	if(cell_wired)
		balloon_alert(user, "провода уже подключены!")
		return ITEM_INTERACT_BLOCKING

	if(!cable.use(5))
		balloon_alert(user, "недостаточно кабеля!")
		return ITEM_INTERACT_BLOCKING

	balloon_alert(user, "провода подключены")
	add_fingerprint(user)
	cell_wired = TRUE
	update_appearance()
	add_attack_logs(user, src, "wired [attached_cell] to [lid_assembly] on [src]")
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/proc/try_break_egg(mob/living/user, obj/item/reagent_containers/food/snacks/egg/egg)
	if(reagents.holder_full())
		balloon_alert(user, "нет места!")
		return ITEM_INTERACT_BLOCKING

	to_chat(user, span_notice("Вы разбиваете [egg.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."))
	egg.reagents.trans_to(src, egg.reagents.total_volume)
	qdel(egg)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/assembly_holder))
		return try_attach_assembly(user, tool)

	if(lid_assembly && iscell(tool))
		return try_attach_cell(user, tool)

	if(attached_cell && iscoil(tool))
		return try_wire_attached_cell(user, tool)

	if(!is_open_container())
		return NONE

	if(istype(tool, /obj/item/reagent_containers/food/snacks/egg))
		return try_break_egg(user, tool)

	return NONE

/obj/item/reagent_containers/cup/update_overlays()
	. = ..()
	if(has_lid)
		. += mutable_appearance(icon, "[icon_state]_lid")
	if(lid_assembly)
		var/mutable_appearance/assembly_overlay = new(lid_assembly)
		assembly_overlay.plane = FLOAT_PLANE
		assembly_overlay.layer = FLOAT_LAYER
		assembly_overlay.pixel_x = 0
		assembly_overlay.pixel_y = 0
		. += assembly_overlay
	if(attached_cell)
		var/mutable_appearance/cell_overlay = new(attached_cell)
		cell_overlay.plane = FLOAT_PLANE
		cell_overlay.layer = FLOAT_LAYER
		cell_overlay.pixel_x = 0
		cell_overlay.pixel_y = 0
		. += cell_overlay
		if(cell_wired)
			. += mutable_appearance('icons/obj/engines_and_power/power.dmi', "grown_wires")

// For player convinience, assume that the lids are rubber and can be pierced with a syringe
/obj/item/reagent_containers/cup/is_refillable()
	return ..() && !has_lid

/obj/item/reagent_containers/cup/is_drainable()
	return ..() && !has_lid

/obj/item/reagent_containers/cup/is_dunkable()
	return ..() && !has_lid

/obj/item/reagent_containers/cup/attack_self(mob/user)
	if(lid_assembly)
		lid_assembly.attack_self(user)
		update_appearance()
		return TRUE
	return ..()

/obj/item/reagent_containers/cup/click_alt(mob/user)
	if(!can_lid)
		return NONE

	if(cell_wired)
		balloon_alert(user, "сначала перережьте провода!")
		return CLICK_ACTION_BLOCKING

	if(attached_cell)
		var/obj/item/stock_parts/cell/our_cell = attached_cell
		// Exited() automatically clears it
		our_cell.forceMove(drop_location())
		user.put_in_hands(our_cell)
		balloon_alert(user, "батарея отсоединена")
		update_appearance()
		return CLICK_ACTION_SUCCESS

	if(lid_assembly)
		var/obj/item/our_assembly = lid_assembly
		our_assembly.forceMove(drop_location())
		user.put_in_hands(our_assembly)
		balloon_alert(user, "заготовка отсоединена")
		update_appearance()
		return CLICK_ACTION_SUCCESS

	has_lid = !has_lid
	update_appearance()
	balloon_alert(user, "крышка [has_lid ? "надета" : "снята"]")
	if(has_lid)
		add_container_flags(SEALED_CONTAINER)
	else
		reset_container_flags()
	return CLICK_ACTION_SUCCESS

/obj/item/reagent_containers/cup/wirecutter_act(mob/living/user, obj/item/tool)
	if(user.a_intent == INTENT_HARM || !cell_wired)
		return NONE

	new /obj/item/stack/cable_coil(drop_location(), 5)
	cell_wired = FALSE
	update_appearance()
	balloon_alert(user, "провода перерезаны")
	tool.play_tool_sound(src, 50)
	return ITEM_INTERACT_SUCCESS

/obj/item/reagent_containers/cup/proc/attach_assembly(obj/item/assembly_holder/assembly, mob/user)
	if(!assembly.secured)
		balloon_alert(user, "заготовка не закреплена!")
		return FALSE

	if(!user.drop_transfer_item_to_loc(assembly, src))
		return FALSE

	balloon_alert(user, "заготовка прикреплена")
	add_fingerprint(user)
	lid_assembly = assembly
	lid_assembly.master = src
	lid_assembly.pixel_x = 0
	lid_assembly.pixel_y = 0
	lid_assembly.pixel_z = assembly_pixel_y
	// lid_assembly.on_attach()
	RegisterSignal(src, COMSIG_IGNITER_ACTIVATE, PROC_REF(on_igniter_activate))
	add_attack_logs(user, src, "attached [assembly] to [src]")
	update_appearance()
	return TRUE

/obj/item/reagent_containers/cup/HasProximity(atom/movable/AM)
	if(lid_assembly)
		lid_assembly.HasProximity(AM)

/obj/item/reagent_containers/cup/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	if(lid_assembly)
		lid_assembly.assembly_crossed(arrived, old_loc)

/obj/item/reagent_containers/cup/on_found(mob/finder) //for mousetraps
	if(lid_assembly)
		lid_assembly.on_found(finder)

/obj/item/reagent_containers/cup/hear_talk(mob/living/M, list/message_pieces)
	. = ..()
	if(lid_assembly)
		lid_assembly.hear_talk(M, message_pieces)

/obj/item/reagent_containers/cup/hear_message(mob/living/M, msg)
	if(lid_assembly)
		lid_assembly.hear_message(M, msg)

/obj/item/reagent_containers/cup/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == lid_assembly)
		lid_assembly.master = null
		lid_assembly.pixel_z = initial(lid_assembly.pixel_z)
		lid_assembly = null
		UnregisterSignal(src, COMSIG_IGNITER_ACTIVATE)
		update_appearance()
	else if(gone == attached_cell)
		attached_cell.pixel_z = initial(attached_cell.pixel_z)
		attached_cell = null
		cell_wired = FALSE
		update_appearance()

/// TODO: Временный костыльный множитель для соответствия силы взрыва батареи с TG аналогами (у них макс. заряды батарей в 10 раз выше)
#define SPARK_ACT_CELL_CHARGE_MULTIPLIER 10

/obj/item/reagent_containers/cup/proc/on_igniter_activate(datum/source, obj/item/assembly/igniter/igniter)
	SIGNAL_HANDLER
	// We've got an attached cell wired up, so we'll try to spend all of its current first
	if(attached_cell && cell_wired)
		// TODO: заменить на строку ниже после порта батареек с TG
		// var/power_spent = attached_cell.use(attached_cell.charge)
		var/power_spent = attached_cell.charge * SPARK_ACT_CELL_CHARGE_MULTIPLIER
		if(!attached_cell.use(attached_cell.charge))
			power_spent = 0
		// Power cell was rigged
		if(QDELETED(src))
			return

		// We'll be nerfing plasma and welding fuel as they're very easy to get and make for boring bombs
		if(power_spent > 0 && (reagents.spark_act(power_spent, SPARK_ACT_ENCLOSED | SPARK_ACT_WEAKEN_COMMON) & SPARK_ACT_DESTRUCTIVE))
			qdel(src)
			return

	// Igniters heat, condensers chill
	var/igniter_temp = igniter.get_temperature()
	if(igniter_temp > 0)
		reagents.temperature_reagents(igniter_temp)

#undef SPARK_ACT_CELL_CHARGE_MULTIPLIER

// MARK: Beaker
/obj/item/reagent_containers/cup/beaker
	name = "beaker"
	desc = "Простой стеклянный стакан. На его стенках обозначены деления для измерения объёма содержимого."
	icon_state = "beaker"
	item_state = "beaker"
	belt_icon = "beaker"
	materials = list(MAT_GLASS=500)
	custom_price = PAYCHECK_MIN / 5
	fill_icon_thresholds = list(1, 10, 25, 50, 75, 80, 100)
	pickup_sound = 'sound/items/handling/beaker_pickup.ogg'
	drop_sound = 'sound/items/handling/beaker_place.ogg'
	can_lid = TRUE
	assembly_pixel_y = 4

/obj/item/reagent_containers/cup/beaker/get_ru_names()
	return alist(
		NOMINATIVE = "мерный стакан",
		GENITIVE = "мерного стакана",
		DATIVE = "мерному стакану",
		ACCUSATIVE = "мерный стакан",
		INSTRUMENTAL = "мерным стаканом",
		PREPOSITIONAL = "мерном стакане",
	)

/obj/item/reagent_containers/cup/beaker/Initialize(mapload)
	. = ..()
	update_appearance()

/obj/item/reagent_containers/cup/beaker/update_overlays()
	. = ..()

	if(has_lid && blocks_emissive == EMISSIVE_BLOCK_NONE)
		. += emissive_blocker(icon, "[icon_state]_lid", src)

/obj/item/reagent_containers/cup/beaker/large
	name = "large beaker"
	desc = "Как обычный мерный стакан, только в два раза больше объёмом."
	icon_state = "beakerlarge"
	belt_icon = "large_beaker"
	materials = list(MAT_GLASS=2500)
	custom_price = PAYCHECK_MIN / 2
	volume = 100
	possible_transfer_amounts = list(5, 10, 15, 25, 30, 50, 100)
	assembly_pixel_y = 8

/obj/item/reagent_containers/cup/beaker/large/get_ru_names()
	return alist(
		NOMINATIVE = "большой мерный стакан",
		GENITIVE = "большого мерного стакана",
		DATIVE = "большому мерному стакану",
		ACCUSATIVE = "большой мерный стакан",
		INSTRUMENTAL = "большим мерным стаканом",
		PREPOSITIONAL = "большом мерном стакане",
	)

// MARK: Vial
/obj/item/reagent_containers/cup/beaker/vial
	name = "vial"
	desc = "Небольшая стеклянная колбочка, часто используемая вирусологами в работе."
	icon_state = "vial"
	belt_icon = "vial"
	materials = list(MAT_GLASS = 250)
	volume = 25
	possible_transfer_amounts = list(5, 10, 15, 25)

/obj/item/reagent_containers/cup/beaker/vial/get_ru_names()
	return alist(
		NOMINATIVE = "пробирка",
		GENITIVE = "пробирки",
		DATIVE = "пробирке",
		ACCUSATIVE = "пробирку",
		INSTRUMENTAL = "пробиркой",
		PREPOSITIONAL = "пробирке",
	)

/obj/item/reagent_containers/cup/beaker/vial/attach_assembly(obj/item/assembly_holder/assembly, mob/user)
	balloon_alert(user, "крышка слишком мала!")
	return FALSE

/obj/item/reagent_containers/cup/beaker/plastic_baggie
	icon_state = "baggie"
	can_lid = FALSE
	volume = 25
	pickup_sound = null
	drop_sound = null
	reagent_container_liquid_sound = null

/obj/item/reagent_containers/cup/beaker/plastic_baggie/drugs
	name = "baggie"
	desc = "Небольшой пластиковый пакет, часто используемый фармацевтическими \"предпринимателями\"."
	amount_per_transfer_from_this = 2
	has_variable_transfer_amount = FALSE

/obj/item/reagent_containers/cup/beaker/plastic_baggie/drugs/get_ru_names()
	return alist(
		NOMINATIVE = "пластиковый пакетик",
		GENITIVE = "пластикового пакетика",
		DATIVE = "пластиковому пакетику",
		ACCUSATIVE = "пластиковый пакетик",
		INSTRUMENTAL = "пластиковым пакетиком",
		PREPOSITIONAL = "пластиковом пакетике",
	)

/obj/item/reagent_containers/cup/beaker/plastic_baggie/thermite
	name = "Thermite load"
	desc = "Пластиковый пакетик, надпись на этикетке – \"Термит\"."
	amount_per_transfer_from_this = 25
	has_variable_transfer_amount = FALSE
	list_reagents = list(/datum/reagent/thermite = 25)

/obj/item/reagent_containers/cup/beaker/plastic_baggie/thermite/get_ru_names()
	return alist(
		NOMINATIVE = "пластиковый пакетик (Термит)",
		GENITIVE = "пластикового пакетика (Термит)",
		DATIVE = "пластиковому пакетику (Термит)",
		ACCUSATIVE = "пластиковый пакетик (Термит)",
		INSTRUMENTAL = "пластиковым пакетиком (Термит)",
		PREPOSITIONAL = "пластиковом пакетике (Термит)",
	)

/obj/item/reagent_containers/cup/beaker/noreact
	name = "cryostasis beaker"
	desc = "Криостазисная мензурка, позволяющий хранить химические вещества в таком состоянии, при котором они не вступают в реакцию друг с другом."
	icon_state = "beakernoreact"
	materials = list(MAT_METAL=3000)
	origin_tech = "materials=2;engineering=3;plasmatech=3"
	initial_reagent_flags = OPENCONTAINER | NO_REACT
	can_lid = FALSE

/obj/item/reagent_containers/cup/beaker/noreact/get_ru_names()
	return alist(
		NOMINATIVE = "криостазиный мерный стакан",
		GENITIVE = "криостазиного мерного стакана",
		DATIVE = "криостазиному мерному стакану",
		ACCUSATIVE = "криостазиный мерный стакан",
		INSTRUMENTAL = "криостазиным мерным стаканом",
		PREPOSITIONAL = "криостазином мерном стакане",
	)

/obj/item/reagent_containers/cup/beaker/noreact/Initialize(mapload)
	. = ..()
	reagents.set_reacting(FALSE)

/obj/item/reagent_containers/cup/beaker/bluespace
	name = "bluespace beaker"
	desc = "Мензурка, работающая на экспериментальной блюспейс технологии и элементе \"Кубаний\" в сочетании с соединением \"Питий\"."
	icon_state = "beakerbluespace"
	materials = list(MAT_GLASS=3000)
	volume = 300
	possible_transfer_amounts = list(5, 10, 15, 25, 30, 50, 100, 300)
	origin_tech = "bluespace=5;materials=4;plasmatech=4"
	can_lid = FALSE

/obj/item/reagent_containers/cup/beaker/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс мерный стакан",
		GENITIVE = "блюспейс мерного стакана",
		DATIVE = "блюспейс мерному стакану",
		ACCUSATIVE = "блюспейс мерный стакан",
		INSTRUMENTAL = "блюспейс мерным стаканом",
		PREPOSITIONAL = "блюспейс мерном стакане",
	)

/obj/item/reagent_containers/cup/beaker/cryoxadone
	list_reagents = list(/datum/reagent/medicine/cryoxadone = 30)

/obj/item/reagent_containers/cup/beaker/sacid
	list_reagents = list(/datum/reagent/acid = 50)

/obj/item/reagent_containers/cup/beaker/slimejelly
	list_reagents = list(/datum/reagent/slimejelly = 50)

/obj/item/reagent_containers/cup/beaker/plastic_baggie/drugs/meth
	list_reagents = list(/datum/reagent/methamphetamine = 10)

/obj/item/reagent_containers/cup/beaker/laughter
	list_reagents = list(/datum/reagent/consumable/laughter = 50)

// MARK: Bucket
/obj/item/reagent_containers/cup/bucket
	name = "bucket"
	desc = "Ёмкость для удобной транспортировки жидкостей. Крышка не предусмотрена."
	icon = 'icons/obj/janitor.dmi'
	icon_state = "bucket"
	item_state = "bucket"
	fill_icon_state = "bucket"
	fill_icon_thresholds = list(50, 90)
	materials = list(MAT_METAL = 200)
	w_class = WEIGHT_CLASS_NORMAL
	amount_per_transfer_from_this = 20
	possible_transfer_amounts = list(5, 10, 15, 20, 25, 30, 50, 80, 100, 120)
	volume = 120
	armor = list(MELEE = 10, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 75, ACID = 50) //Weak melee protection, because you can wear it on your head
	slot_flags = ITEM_SLOT_HEAD
	resistance_flags = NONE
	can_lid = TRUE
	var/paintable = TRUE

/obj/item/reagent_containers/cup/bucket/get_ru_names()
	return alist(
		NOMINATIVE = "металлическое ведро",
		GENITIVE = "металлического ведра",
		DATIVE = "металлическому ведру",
		ACCUSATIVE = "металлическое ведро",
		INSTRUMENTAL = "металлическим ведром",
		PREPOSITIONAL = "металлическом ведре",
	)

/obj/item/reagent_containers/cup/bucket/Initialize(mapload)
	. = ..()
	if(!color && paintable)
		color = "#0085E5"
	update_icon(UPDATE_OVERLAYS) //in case bucket's color has been changed in editor or by some deriving buckets

/obj/item/reagent_containers/cup/bucket/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/toy/crayon/spraycan))
		add_fingerprint(user)
		var/obj/item/toy/crayon/spraycan/can = tool
		if(!paintable)
			balloon_alert(user, "нельзя покрасить!")
			return ITEM_INTERACT_BLOCKING
		if(can.capped)
			balloon_alert(user, "закрыто крышкой!")
			return ITEM_INTERACT_BLOCKING
		balloon_alert(user, "перекрашено!")
		playsound(user.loc, 'sound/effects/spray.ogg', 20, TRUE)
		color = can.colour
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/mop))
		if(reagents.total_volume < 1)
			balloon_alert(user, "пусто!")
			return ITEM_INTERACT_BLOCKING
		reagents.trans_to(tool, 5)
		balloon_alert(user, "швабра смочена")
		playsound(src, 'sound/effects/slosh.ogg', 25, TRUE)
		return ITEM_INTERACT_SUCCESS

	if(isprox(tool))
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ..()
		add_fingerprint(user)
		to_chat(user, span_notice("Вы прикрепили [tool.declent_ru(ACCUSATIVE)] к [declent_ru(DATIVE)]."))
		var/obj/item/bot_assembly/bucket_sensor/bucket_sensor = new(drop_location())
		transfer_fingerprints_to(bucket_sensor)
		tool.transfer_fingerprints_to(bucket_sensor)
		bucket_sensor.add_fingerprint(user)
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
			user.put_in_hands(bucket_sensor)
		qdel(tool)
		qdel(src)
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/item/reagent_containers/cup/bucket/update_overlays()
	. = list()
	if(color)
		var/mutable_appearance/bucket_mask = mutable_appearance(icon = 'icons/obj/janitor.dmi', icon_state = "bucket_mask")
		. += bucket_mask

		var/mutable_appearance/bucket_hand = mutable_appearance(icon = 'icons/obj/janitor.dmi', icon_state = "bucket_hand", appearance_flags = RESET_COLOR)
		. += bucket_hand
	. += ..() // we add reagent overlays in the end so they won't be hidden by mask and hand

/obj/item/reagent_containers/cup/bucket/equipped(mob/user, slot, initial)
	. = ..()
	if(slot & ITEM_SLOT_HEAD)
		if(reagents.total_volume)
			to_chat(user, span_userdanger("Вы надеваете [declent_ru(ACCUSATIVE)] себе на голову и его содержимое выливается прямо на вас!"))
			reagents.reaction(user, REAGENT_TOUCH)
			reagents.clear_reagents()
		update_container_flags(NONE)

/obj/item/reagent_containers/cup/bucket/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	reset_container_flags()

/obj/item/reagent_containers/cup/bucket/equip_to_best_slot(mob/user, force = FALSE, drop_on_fail = FALSE, qdel_on_fail = FALSE, silent = FALSE)
	if(reagents.total_volume) // If there is water in a bucket, don't quick equip it to the head
		var/old_slot_flags = slot_flags
		slot_flags = NONE
		. = ..()
		slot_flags = old_slot_flags
		return
	return ..()

/obj/item/reagent_containers/cup/bucket/wooden
	name = "wooden bucket"
	desc = "Деревянное ведро. Можете налить туда что-то или надеть себе на голову, никто не запрещает."
	icon_state = "woodbucket"
	item_state = "woodbucket"
	materials = null
	armor = list(MELEE = 10, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 50)
	resistance_flags = FLAMMABLE
	paintable = FALSE

/obj/item/reagent_containers/cup/bucket/wooden/get_ru_names()
	return alist(
		NOMINATIVE = "деревянное ведро",
		GENITIVE = "деревянного ведра",
		DATIVE = "деревянному ведру",
		ACCUSATIVE = "деревянное ведро",
		INSTRUMENTAL = "деревянным ведром",
		PREPOSITIONAL = "деревянном ведре",
	)

/obj/item/reagent_containers/cup/bucket/wooden/shit
	name = "shit bucket"
	desc = "Омерзительно. Им кто-то недавно пользовался?!"

/obj/item/reagent_containers/cup/bucket/wooden/shit/get_ru_names()
	return alist(
		NOMINATIVE = "сральное ведро",
		GENITIVE = "срального ведра",
		DATIVE = "сральному ведру",
		ACCUSATIVE = "сральное ведро",
		INSTRUMENTAL = "сральным ведром",
		PREPOSITIONAL = "сральном ведре",
	)

// MARK: Pet bowl
/obj/item/reagent_containers/cup/pet_bowl
	name = "pet bowl"
	desc = "Миска под еду для любимых домашних животных!"
	gender = FEMALE
	icon = 'icons/obj/pet_bowl.dmi'
	icon_state = "petbowl"
	item_state = "petbowl"
	materials = list(MAT_METAL = 100, MAT_GLASS = 100)
	w_class = WEIGHT_CLASS_NORMAL
	amount_per_transfer_from_this = 15
	has_variable_transfer_amount = FALSE
	volume = 15
	resistance_flags = FLAMMABLE
	color = "#0085E5"

/obj/item/reagent_containers/cup/pet_bowl/get_ru_names()
	return alist(
		NOMINATIVE = "миска для животных",
		GENITIVE = "миски для животных",
		DATIVE = "миске для животных",
		ACCUSATIVE = "миску для животных",
		INSTRUMENTAL = "миской для животных",
		PREPOSITIONAL = "миске для животных",
	)

/obj/item/reagent_containers/cup/pet_bowl/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/toy/crayon/spraycan))
		add_fingerprint(user)
		var/obj/item/toy/crayon/spraycan/can = I
		if(can.capped)
			balloon_alert(user, "закрыто крышкой!")
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		balloon_alert(user, "перекрашено")
		playsound(user.loc, 'sound/effects/spray.ogg', 20, TRUE)
		color = can.colour
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_PROCEED_SUCCESS|ATTACK_CHAIN_NO_AFTERATTACK

	return ..()

/obj/item/reagent_containers/cup/pet_bowl/update_overlays()
	. = ..()
	var/mutable_appearance/bowl_mask = mutable_appearance(icon = 'icons/obj/pet_bowl.dmi', icon_state = "colorable_overlay")
	. += bowl_mask
	var/mutable_appearance/bowl_nc_mask = mutable_appearance(icon = 'icons/obj/pet_bowl.dmi', icon_state = "nc_petbowl", appearance_flags = RESET_COLOR)
	. += bowl_nc_mask
	if(reagents.total_volume)
		var/datum/reagent/feed = reagents.has_reagent(/datum/reagent/consumable/animal_feed)
		if(feed && (feed.volume >= (reagents.total_volume - feed.volume)))
			var/image/feed_overlay = image(icon = 'icons/obj/pet_bowl.dmi', icon_state = "petfood_5", layer = FLOAT_LAYER)
			feed_overlay.appearance_flags = RESET_COLOR
			switch(feed.volume)
				if(6 to 10)
					feed_overlay.icon_state = "petfood_10"
				if(11 to 15)
					feed_overlay.icon_state = "petfood_15"
			. += feed_overlay
		else
			var/mutable_appearance/liquid_overlay = mutable_appearance(icon, "liquid_overlay", appearance_flags = RESET_COLOR)
			liquid_overlay.color = mix_color_from_reagents(reagents.reagent_list)
			. += liquid_overlay

/obj/item/reagent_containers/cup/pet_bowl/attack_animal(mob/living/simple_animal/pet)
	if(!pet.client || !pet.safe_respawn(pet, check_station_level = FALSE) || !reagents.total_volume)
		return ..()
	if(reagents.has_reagent(/datum/reagent/consumable/animal_feed, 1))
		pet.heal_organ_damage(5, 5)
		reagents.remove_reagent(/datum/reagent/consumable/animal_feed, 1)
		playsound(pet.loc, 'sound/items/eatfood.ogg', rand(10, 30), TRUE)
	else
		reagents.remove_any(1)
		playsound(pet.loc, 'sound/items/drink.ogg', rand(10, 30), TRUE)

// MARK: Coffeepot
//Coffeepot: for reference, a standard cup is 30u, to allow 20u for sugar/sweetener/milk/creamer
/obj/item/reagent_containers/cup/coffeepot
	name = "coffeepot"
	desc = "Термостойкий контейнер, предназначенный для приготовления и разлива кофе. \
			Такие поставляются в комплекте с кофемашинами. Достаточно хрупкий."
	gender = MALE
	w_class = WEIGHT_CLASS_NORMAL
	volume = 120
	icon = 'icons/obj/drinks.dmi'
	icon_state = "coffeepot"
	materials = list(MAT_METAL = 1000, MAT_GLASS = 3500)
	is_glass = TRUE
	fill_icon_thresholds = list(30, 60, 100)

/obj/item/reagent_containers/cup/coffeepot/get_ru_names()
	return alist(
		NOMINATIVE = "кофейник",
		GENITIVE = "кофейника",
		DATIVE = "кофейнику",
		ACCUSATIVE = "кофейник",
		INSTRUMENTAL = "кофейником",
		PREPOSITIONAL = "кофейнике"
	)
