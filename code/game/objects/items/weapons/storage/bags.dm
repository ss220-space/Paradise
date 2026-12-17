/*
 *	These absorb the functionality of the plant bag, ore satchel, etc.
 *	They use the use_to_pickup, quick_gather, and quick_empty functions
 *	that were already defined in weapon/storage, but which had been
 *	re-implemented in other classes.
 *
 *	CONTENTS:
 *		Trash bag
 *		Plastic bag
 *		Mining satchel
 *		Bombs bag
 *		Plant bag
 *		Cash bag
 *		Book bag
 *		Construction bag
 *		Tray
 *		Antag tray
 *		Chemistry bag
 *		Bio bag
 *		Pouch
 */

//  Generic non-item
/obj/item/storage/bag
	abstract_type = /obj/item/storage/bag
	allow_quick_gather = TRUE
	allow_quick_empty = TRUE
	display_contents_with_number = TRUE
	use_to_pickup = TRUE
	slot_flags = ITEM_SLOT_BELT
	slot_flags_2 = ITEM_FLAG_POCKET_LARGE
	max_w_class = WEIGHT_CLASS_NORMAL
	w_class = WEIGHT_CLASS_SMALL
	pickup_sound = 'sound/items/handling/pickup/backpack_pickup.ogg'
	equip_sound = 'sound/items/handling/equip/backpack_equip.ogg'
	drop_sound = 'sound/items/handling/drop/backpack_drop.ogg'
	dynamic_storage_size = TRUE

/obj/item/storage/bag/ComponentInitialize()
	. = ..()
	if(dynamic_storage_size)
		AddComponent(/datum/component/differentiate_storage_size, storage_with_item_size)

////////////////////////////////////////
// MARK:	Trash bag
////////////////////////////////////////

/obj/item/storage/bag/trash
	name = "trash bag"
	desc = "It's the heavy-duty black polymer kind. Time to take out the trash!"
	icon = 'icons/obj/janitor.dmi'
	icon_state = "trashbag"
	item_state = "trashbag"
	gender = MALE
	slot_flags_2 = NONE
	storage_slots = 30
	max_combined_w_class = 30
	cant_hold = list(/obj/item/disk/nuclear)

/obj/item/storage/bag/trash/get_ru_names()
	return alist(
		NOMINATIVE = "мусорный пакет",
		GENITIVE = "мусорного пакета",
		DATIVE = "мусорному пакету",
		ACCUSATIVE = "мусорный пакет",
		INSTRUMENTAL = "мусорным пакетом",
		PREPOSITIONAL = "мусорном пакете",
	)

/obj/item/storage/bag/trash/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] надева[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] на голову и начина[PLUR_ET_YUT(user)] вгрызаться во внутренности! Отвратительно!"))
	playsound(loc, 'sound/items/eatfood.ogg', 50, TRUE, -1)
	return TOXLOSS

/obj/item/storage/bag/trash/update_icon_state()
	switch(length(contents))
		if(21 to INFINITY)
			icon_state = "[initial(icon_state)]3"
		if(11 to 20)
			icon_state = "[initial(icon_state)]2"
		if(1 to 10)
			icon_state = "[initial(icon_state)]1"
		else
			icon_state = "[initial(icon_state)]"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/storage/bag/trash/cyborg

/obj/item/storage/bag/trash/bluespace
	name = "trash bag of holding"
	desc = "The latest and greatest in custodial convenience, a trashbag that is capable of holding vast quantities of garbage."
	icon_state = "bluetrashbag"
	origin_tech = "materials=4;bluespace=4;engineering=4;plasmatech=3"
	max_combined_w_class = 60
	storage_slots = 60
	item_flags = NO_MAT_REDEMPTION

/obj/item/storage/bag/trash/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс мусорный пакет",
		GENITIVE = "блюспейс мусорного пакета",
		DATIVE = "блюспейс мусорному пакету",
		ACCUSATIVE = "блюспейс мусорный пакет",
		INSTRUMENTAL = "блюспейс мусорным пакетом",
		PREPOSITIONAL = "блюспейс мусорном пакете",
	)

/obj/item/storage/bag/trash/bluespace/cyborg

/obj/item/storage/bag/trash/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(isstorage(interacting_with) || istable(interacting_with))
		return .

	trashbag_interact(interacting_with, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/storage/bag/trash/interact_with_atom_secondary(atom/interacting_with, mob/living/user, list/modifiers)
	return NONE // So you can easily place trashbag on table or something else

/obj/item/storage/bag/trash/proc/trashbag_interact(atom/target, mob/user)
	var/turf/target_turf = get_turf(target)
	var/success = FALSE
	var/failure = FALSE
	for(var/obj/item/item in target_turf)
		if(item == src || item.anchored)
			continue

		if(!can_be_inserted(item, stop_messages = TRUE))
			failure = TRUE
			continue

		success = TRUE
		item.do_pickup_animation(user)
		handle_item_insertion(item, prevent_warning = TRUE)

	if(!success)
		user.balloon_alert(user, "не удалось собрать!")
		return

	playsound(src, SFX_PICK_UP, 50, TRUE)
	if(failure)
		user.balloon_alert(user, "почти всё собрано!")
		return
	user.balloon_alert(user, "успешно собрано!")

////////////////////////////////////////
// MARK:	Plastic bag
////////////////////////////////////////

/obj/item/storage/bag/plasticbag
	name = "plastic bag"
	desc = "It's a very flimsy, very noisy alternative to a bag."
	gender = MALE
	icon = 'icons/obj/trash.dmi'
	icon_state = "plasticbag"
	item_state = "plasticbag"
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_BELT
	slot_flags_2 = NONE
	display_contents_with_number = FALSE //or else this will lead to stupid behavior.
	cant_hold = list(/obj/item/disk/nuclear)

/obj/item/storage/bag/plasticbag/get_ru_names()
	return alist(
		NOMINATIVE = "полиэтиленовый пакет",
		GENITIVE = "полиэтиленового пакета",
		DATIVE = "полиэтиленовому пакету",
		ACCUSATIVE = "полиэтиленовый пакет",
		INSTRUMENTAL = "полиэтиленовым пакетом",
		PREPOSITIONAL = "полиэтиленовом пакете",
	)

/obj/item/storage/bag/plasticbag/mob_can_equip(mob/M, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	if(slot == ITEM_SLOT_HEAD && length(contents))
		if(!disable_warning)
			to_chat(M, span_warning("Сначала нужно опустошить пакет!"))
		return FALSE
	return ..()

/obj/item/storage/bag/plasticbag/equipped(mob/user, slot, initial)
	. = ..()

	if(slot==ITEM_SLOT_HEAD)
		storage_slots = 0
		START_PROCESSING(SSobj, src)
	return

/obj/item/storage/bag/plasticbag/process()
	if(is_equipped())
		if(ishuman(loc))
			var/mob/living/carbon/human/H = loc
			if(H.get_item_by_slot(ITEM_SLOT_HEAD) == src)
				if(H.internal)
					return
				H.AdjustLoseBreath(2 SECONDS)
	else
		storage_slots = 7
		STOP_PROCESSING(SSobj, src)
	return

////////////////////////////////////////
// MARK:	Mining satchel
////////////////////////////////////////

/obj/item/storage/bag/ore
	name = "mining satchel"
	desc = "Эта малютка может хранить и переносить руду."
	icon = 'icons/obj/mining.dmi'
	icon_state = "satchel"
	origin_tech = "engineering=2"
	storage_slots = 10
	max_combined_w_class = 200 //Doesn't matter what this is, so long as it's more or equal to storage_slots * ore.w_class
	max_w_class = WEIGHT_CLASS_BULKY
	can_hold = list(/obj/item/stack/ore)
	var/aoe = FALSE
	var/mob/listening_to

/obj/item/storage/bag/ore/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрская сумка",
		GENITIVE = "шахтёрской сумки",
		DATIVE = "шахтёрской сумке",
		ACCUSATIVE = "шахтёрскую сумку",
		INSTRUMENTAL = "шахтёрской сумкой",
		PREPOSITIONAL = "шахтёрской сумке",
	)

/obj/item/storage/bag/ore/Destroy()
	if(!listening_to)
		return ..()

	UnregisterSignal(listening_to, COMSIG_MOVABLE_MOVED)
	listening_to = null
	return ..()

/obj/item/storage/bag/ore/equipped(mob/user, slot)
	. = ..()
	if(listening_to == user)
		return

	if(listening_to)
		UnregisterSignal(listening_to, COMSIG_MOVABLE_MOVED)

	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_user_moved))
	listening_to = user

/obj/item/storage/bag/ore/dropped(mob/user)
	. = ..()
	if(!listening_to)
		return

	UnregisterSignal(listening_to, COMSIG_MOVABLE_MOVED)
	listening_to = null

/obj/item/storage/bag/ore/proc/on_user_moved(mob/living/user, atom/old_loc, dir, forced)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(handle_move), user)

/obj/item/storage/bag/ore/proc/handle_move(mob/living/user)
	if(user.stat != CONSCIOUS)
		return

	var/turf/tile = get_turf(user)
	if(!tile)
		return

	var/obj/structure/ore_box/box = (istype(user.pulling, /obj/structure/ore_box)) ? user.pulling : null
	var/list/target_turfs = aoe ? RANGE_TURFS(1, tile) : list(tile)

	for(var/turf/turf as anything in target_turfs)
		if(!istype(turf, /turf/simulated/floor/plating/asteroid))
			continue

		for(var/obj/item/stack/ore/ore in turf)
			if(QDELETED(ore))
				continue

			if(pickup_ore(ore, user, box))
				continue

/obj/item/storage/bag/ore/proc/pickup_ore(obj/item/stack/ore/ore, mob/user, obj/structure/ore_box/box)
	if(box)
		ore.forceMove(box)
		return TRUE

	if(can_be_inserted(ore, stop_messages = TRUE))
		handle_item_insertion(ore, prevent_warning = TRUE)
		return TRUE
	return FALSE

/obj/item/storage/bag/ore/examine(mob/user)
	. = ..()
	if(aoe)
		. += span_notice("Сумка улучшена рудным магнитом.")

/obj/item/storage/bag/ore/cyborg
	name = "cyborg mining satchel"

/obj/item/storage/bag/ore/cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

/obj/item/storage/bag/ore/bigger
	name = "industrial mining satchel"
	desc = "Усовершенствованная версия с дополнительными карманами для руды."
	icon_state = "satchel_better"
	storage_slots = 16 //little better
	max_combined_w_class = 320

/obj/item/storage/bag/ore/bigger/get_ru_names()
	return alist(
		NOMINATIVE = "промышленная шахтёрская сумка",
		GENITIVE = "промышленной шахтёрской сумки",
		DATIVE = "промышленной шахтёрской сумке",
		ACCUSATIVE = "промышленную шахтёрскую сумку",
		INSTRUMENTAL = "промышленной шахтёрской сумкой",
		PREPOSITIONAL = "промышленной шахтёрской сумке",
	)

/obj/item/storage/bag/ore/holding //miners, your messiah has arrived
	name = "mining satchel of holding"
	desc = "Революционное решение — бесконечное хранилище для руды с защитой от сбоев."
	storage_slots = INFINITY
	max_combined_w_class = INFINITY
	origin_tech = "bluespace=4;materials=3;engineering=3"
	icon_state = "satchel_bspace"

/obj/item/storage/bag/ore/holding/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрская сумка хранения",
		GENITIVE = "шахтёрской сумки хранения",
		DATIVE = "шахтёрской сумке хранения",
		ACCUSATIVE = "шахтёрскую сумку хранения",
		INSTRUMENTAL = "шахтёрской сумкой хранения",
		PREPOSITIONAL = "шахтёрской сумке хранения",
	)

/obj/item/storage/bag/ore/holding/cyborg
	name = "cyborg mining satchel of holding"

/obj/item/storage/bag/ore/holding/cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

/obj/item/storage/bag/gem
	name = "gem satchel"
	desc = "Вы ожидали чего-то более стильного, как в мультфильмах про грабителей."
	icon = 'icons/obj/mining.dmi'
	icon_state = "gem_satchel"
	storage_slots = 48
	max_combined_w_class = 48
	can_hold = list(/obj/item/gem)
	storage_with_item_size = WEIGHT_CLASS_NORMAL

/obj/item/storage/bag/gem/get_ru_names()
	return alist(
		NOMINATIVE = "сумка для самоцветов",
		GENITIVE = "сумки для самоцветов",
		DATIVE = "сумке для самоцветов",
		ACCUSATIVE = "сумку для самоцветов",
		INSTRUMENTAL = "сумкой для самоцветов",
		PREPOSITIONAL = "сумке для самоцветов",
	)

/obj/item/storage/bag/gem/cyborg
	name = "cyborg gem satchel"

/obj/item/storage/bag/gem/cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

////////////////////////////////////////
// MARK:	Bombs bag
////////////////////////////////////////

/obj/item/storage/bag/kaboom // bag that can hold plastic explosions(used only for emagged mining borg)
	name = "Charge Deployment System"
	desc = "Система Размещения Зарядов. Способна автоматически устанавливать выбранную взрывчатку."
	icon = 'icons/obj/mining.dmi'
	icon_state = "bomb_satchel"
	origin_tech = "engineering=2"
	storage_slots = 5
	max_combined_w_class = 200
	max_w_class = WEIGHT_CLASS_BULKY
	can_hold = list(/obj/item/grenade/plastic)
	var/obj/item/grenade/plastic/nextbomb = null
	var/obj/item/grenade/plastic/miningcharge/nextbombbutmining = null
	var/obj/item/grenade/plastic/nextchosen = null
	var/bombs_left = 0

/obj/item/storage/bag/kaboom/get_ru_names()
	return alist(
		NOMINATIVE = "Система Размещения Зарядов",
		GENITIVE = "Системы Размещения Зарядов",
		DATIVE = "Системе Размещения Зарядов",
		ACCUSATIVE = "Систему Размещения Зарядов",
		INSTRUMENTAL = "Системой Размещения Зарядов",
		PREPOSITIONAL = "Системе Размещения Зарядов",
	)

/obj/item/storage/bag/kaboom/proc/bombradialmenu(mob/user)
	if(!LAZYLEN(contents))
		balloon_alert(user, "сумка пустая!")
		return
	else
		var/list/bombs = list()
		var/list/bombs_inside = list()
		for(var/atom/explos as anything in contents)
			bombs[explos.name] = image(icon = explos.icon, icon_state = explos.icon_state)
			bombs_inside[explos.name] = explos
		nextbomb = show_radial_menu(user = user, anchor = src, choices = bombs, require_near = TRUE)
		nextbomb = bombs_inside[nextbomb]

/obj/item/storage/bag/kaboom/attack_self(mob/user)
	bombradialmenu(user)

/obj/item/storage/bag/kaboom/click_alt(mob/user)
	bombradialmenu(user)

/obj/item/storage/bag/kaboom/examine(mob/user)
	. = ..()
	. += span_notice("Внутри [LAZYLEN(contents)] заряд[DECL_0_A_OV(LAZYLEN(contents))].")

/obj/item/storage/bag/kaboom/proc/set_next_bomb()
	for(var/obj/item/grenade/plastic/I in contents)
		if(istype(I, nextbomb.type))
			if(isnull(nextchosen))
				nextchosen = I
			bombs_left += 1
	if(isnull(nextchosen))
		nextchosen = pick(contents)
		return FALSE
	return TRUE

/obj/item/storage/bag/kaboom/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(istype(target, /obj/item/grenade/plastic))
		if(!..())
			return

	if(!LAZYLEN(contents))
		balloon_alert(user, "сумка пустая!")
		return

	if(isnull(nextbomb))
		nextbomb = pick(contents)

	if(!proximity_flag)
		return

	if(iscarbon(target))
		balloon_alert(user, "нельзя прикрепить!")
		return

	if(isobserver(target))
		to_chat(user, span_warning("Ваша рука проходит сквозь [target]!"))
		return
	balloon_alert(user, "устанавливаем...")
	if(do_after(user, 5 SECONDS, target))
		if(istype(nextbomb, /obj/item/grenade/plastic/miningcharge))
			nextbombbutmining = nextbomb
			nextbombbutmining.override_safety()
		nextbomb.attach(target, user, TRUE)
		if(!LAZYLEN(contents))
			to_chat(user, span_notice("Заряд установлен с таймером [nextbomb.det_time / 10], сумка пуста."))
		else
			if(set_next_bomb())
				to_chat(user, span_notice("Заряд установлен с таймером [nextbomb.det_time/10], выбранный тип взрывчатки: [nextchosen], осталось взрывчатки этого типа: [bombs_left]."))
			else
				to_chat(user, span_notice("Заряд установлен с таймером [nextbomb.det_time/10], выбранный тип взрывчатки отсутствует, автоматически выбран: [nextchosen]."))

	bombs_left = 0
	nextbomb = nextchosen
	nextchosen = null

/obj/item/storage/bag/kaboom/cyborg // borg version
	name = "cyborg Charge Deployment System"
	var/upgraded = FALSE

/obj/item/storage/bag/kaboom/cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

/obj/item/storage/bag/kaboom/cyborg/update_icon_state()
	. = ..()
	if(upgraded)
		icon_state = "bomb_satchell_adv"
	else
		icon_state = "bomb_satchel"

/obj/item/storage/bag/kaboom/cyborg/saboteur

/obj/item/storage/bag/kaboom/cyborg/saboteur/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/grenade/plastic/x4(src)

////////////////////////////////////////
// MARK:	Plant bag
////////////////////////////////////////

/obj/item/storage/bag/plants
	name = "plant bag"
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "plantbag"
	storage_slots = 100 //the number of plant pieces it can carry.
	max_combined_w_class = 100 //Doesn't matter what this is, so long as it's more or equal to storage_slots * plants.w_class
	can_hold = list(
		/obj/item/seeds,
		/obj/item/grown,
		/obj/item/reagent_containers/food/snacks/grown,
	)
	resistance_flags = FLAMMABLE

/obj/item/storage/bag/plants/portaseeder
	name = "portable seed extractor"
	desc = "For the enterprising botanist on the go. Less efficient than the stationary model, it creates one seed per plant."
	icon_state = "portaseeder"
	origin_tech = "biotech=3;engineering=2"

GAME_VERB_SRC(/obj/item/storage/bag/plants/portaseeder, dissolve_contents, usr, "Конвертация в семена", VERB_CATEGORY_HIDDEN)

	if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED))
		return
	for(var/obj/item/O in contents)
		seedify(O, 1)
	for(var/mob/M in range(1))
		if(M.s_active == src)
			close(M)

////////////////////////////////////////
// MARK:	Sheet snatcher
////////////////////////////////////////

// Because it stacks stacks, this doesn't operate normally.
// However, making it a storage/bag allows us to reuse existing code in some places. -Sayu
/obj/item/storage/bag/sheetsnatcher
	name = "sheet snatcher"
	desc = "A patented Nanotrasen storage system designed for any kind of mineral sheet."
	icon = 'icons/obj/mining.dmi'
	icon_state = "sheetsnatcher"
	gender = MALE
	/// Maximum number of sheets it can hold.
	var/capacity = 300

/obj/item/storage/bag/sheetsnatcher/get_ru_names()
	return alist(
		NOMINATIVE = "сборщик листов",
		GENITIVE = "сборщика листов",
		DATIVE = "сборщику листов",
		ACCUSATIVE = "сборщик листов",
		INSTRUMENTAL = "сборщиком листов",
		PREPOSITIONAL = "сборщике листов",
	)

// Helper to calculate total sheets currently stored.
/obj/item/storage/bag/sheetsnatcher/proc/get_total_sheets()
	. = 0
	for(var/obj/item/stack/sheet/sheet_stack in contents)
		. += sheet_stack.amount

/obj/item/storage/bag/sheetsnatcher/can_be_inserted(obj/item/inserted_item, stop_messages = FALSE)
	if(!istype(inserted_item, /obj/item/stack/sheet) || istype(inserted_item, /obj/item/stack/sheet/mineral/sandstone) || istype(inserted_item, /obj/item/stack/sheet/wood))
		if(!stop_messages)
			to_chat(usr, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] не принимает [inserted_item.declent_ru(ACCUSATIVE)]."))
		return FALSE

	var/total_sheets = get_total_sheets()
	if(total_sheets >= capacity)
		if(!stop_messages)
			to_chat(usr, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] полон[GEND_A_O_Y(src)]."))
		return FALSE
	return TRUE

/obj/item/storage/bag/sheetsnatcher/handle_item_insertion(obj/item/inserted_item, prevent_warning = FALSE)
	var/obj/item/stack/sheet/sheet_stack = inserted_item
	if(!istype(sheet_stack))
		return FALSE

	// Preliminary check with proper warnings if not prevented.
	if(!can_be_inserted(sheet_stack, prevent_warning))
		return FALSE

	var/total_sheets = get_total_sheets()
	var/free_space = capacity - total_sheets
	var/amount_to_insert = min(sheet_stack.amount, free_space)

	if(amount_to_insert <= 0)
		if(!prevent_warning)
			to_chat(usr, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] полон[GEND_A_O_Y(src)]."))
		return FALSE

	// Try to merge with an existing stack of the same type.
	var/merged_with_existing = FALSE
	for(var/obj/item/stack/sheet/stored_stack in contents)
		if(stored_stack.type == sheet_stack.type)
			stored_stack.amount += amount_to_insert
			sheet_stack.amount -= amount_to_insert
			merged_with_existing = TRUE
			break

	if(!merged_with_existing)
		// No matching stack — create a new one inside the bag.
		var/obj/item/stack/sheet/new_stack = new sheet_stack.type(src)
		new_stack.amount = amount_to_insert
		sheet_stack.amount -= amount_to_insert

	// If the original stack is now empty, delete it.
	if(sheet_stack.amount <= 0)
		qdel(sheet_stack)
	// else it remains where it was, partially used.

	// Update UI if open.
	if(usr.s_active)
		usr.s_active.show_to(usr)
	update_icon()
	return TRUE

/obj/item/storage/bag/sheetsnatcher/remove_from_storage(obj/item/removed_item, atom/new_location)
	var/obj/item/stack/sheet/sheet_stack = removed_item
	if(!istype(sheet_stack))
		return ..() // Let parent handle non-sheets (shouldn't happen).

	// Normal removal — let parent handle moving the whole stack.
	if(sheet_stack.amount <= sheet_stack.max_amount)
		return ..(sheet_stack, new_location)

	// If the stack is larger than max_amount, we split it.
	// Create a new stack with max_amount to be moved.
	var/obj/item/stack/sheet/new_stack = new sheet_stack.type(new_location)
	new_stack.amount = sheet_stack.max_amount
	sheet_stack.amount -= sheet_stack.max_amount
	// The original stack stays in the bag.
	// Move the new stack to the target location.
	if(ismob(new_location))
		var/mob/mob = new_location
		mob.put_in_hands(new_stack)
	else if(isturf(new_location))
		new_stack.forceMove(new_location)
	// Update UI.
	if(usr.s_active)
		usr.s_active.show_to(usr)
	update_icon()
	return TRUE

/obj/item/storage/bag/sheetsnatcher/orient2hud(mob/user)
	var/adjusted_contents = length(contents)
	var/list/datum/numbered_display/numbered_displays
	if(display_contents_with_number)
		numbered_displays = list()
		adjusted_contents = 0
		for(var/obj/item/stack/sheet/sheet_stack in contents)
			adjusted_contents++
			var/datum/numbered_display/display = new/datum/numbered_display(sheet_stack)
			display.number = sheet_stack.amount
			numbered_displays.Add(display)

	var/row_num = 0
	var/col_count = min(7, storage_slots) - 1
	if(adjusted_contents > 7)
		row_num = round((adjusted_contents - 1) / 7)

	if(!display_contents_with_number)
		space_orient_objs(numbered_displays)
	else
		standard_orient_objs(row_num, col_count, numbered_displays)

// Sheet Snatcher (Cyborg)
/obj/item/storage/bag/sheetsnatcher/borg
	name = "Sheet Snatcher 9000"
	desc = ""
	capacity = 500 // Borgs get more because > specialization

/obj/item/storage/bag/sheetsnatcher/borg/get_ru_names()
	return alist(
		NOMINATIVE = "сборщик листов 9000",
		GENITIVE = "сборщика листов 9000",
		DATIVE = "сборщику листов 9000",
		ACCUSATIVE = "сборщик листов 9000",
		INSTRUMENTAL = "сборщиком листов 9000",
		PREPOSITIONAL = "сборщике листов 9000",
	)

////////////////////////////////////////
// MARK:	Cash bag
////////////////////////////////////////

/obj/item/storage/bag/cash
	icon_state = "cashbag"
	name = "Cash bag"
	desc = "A bag for carrying lots of cash. It's got a big dollar sign printed on the front."
	storage_slots = 50; //the number of cash pieces it can carry.
	max_combined_w_class = 200 //Doesn't matter what this is, so long as it's more or equal to storage_slots * cash.w_class
	can_hold = list(
		/obj/item/coin,
		/obj/item/stack/spacecash,
	)
	storage_with_item_size = WEIGHT_CLASS_NORMAL

////////////////////////////////////////
// MARK:	Book bag
////////////////////////////////////////

/obj/item/storage/bag/books
	name = "book bag"
	desc = "Красная сумка, предназначенная для удобной транспортировки и хранения книг."
	gender = FEMALE
	icon = 'icons/obj/library.dmi'
	lefthand_file = 'icons/mob/inhands/equipment/library_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/library_righthand.dmi'
	icon_state = "bookbag"
	item_state = "bookbag"
	display_contents_with_number = FALSE //This would look really stupid otherwise
	max_combined_w_class = 21
	can_hold = list(
		/obj/item/book,
		/obj/item/storage/bible,
		/obj/item/tome,
		/obj/item/spellbook,
	)
	resistance_flags = FLAMMABLE
	storage_with_item_size = WEIGHT_CLASS_NORMAL

/obj/item/storage/bag/books/get_ru_names()
	return alist(
		NOMINATIVE = "книжная сумка",
		GENITIVE = "книжной сумки",
		DATIVE = "книжной сумке",
		ACCUSATIVE = "книжную сумку",
		INSTRUMENTAL = "книжной сумкой",
		PREPOSITIONAL = "книжной сумке",
	)

////////////////////////////////////////
// MARK:	Construction bag
////////////////////////////////////////

/obj/item/storage/bag/construction
	name = "construction bag"
	desc = "Вместительная сумка, оснащённая множеством карманов и отделений для систематизации и переноски деталей."
	icon = 'icons/obj/tools.dmi'
	icon_state = "construction_bag"
	storage_slots = 50
	max_combined_w_class = 100
	can_hold = list(
		/obj/item/assembly,
		/obj/item/circuitboard,
		/obj/item/intercom_electronics,
		/obj/item/airlock_electronics,
		/obj/item/firelock_electronics,
		/obj/item/tracker_electronics,
		/obj/item/firealarm_electronics,
		/obj/item/airalarm_electronics,
		/obj/item/apc_electronics,
		/obj/item/stock_parts/cell,
		/obj/item/stock_parts,
		/obj/item/camera_assembly,
		/obj/item/access_control,
	)
	resistance_flags = FLAMMABLE
	storage_with_item_size = WEIGHT_CLASS_NORMAL

/obj/item/storage/bag/construction/get_ru_names()
	return alist(
		NOMINATIVE = "строительная сумка",
		GENITIVE = "строительной сумки",
		DATIVE = "строительной сумке",
		ACCUSATIVE = "строительную сумку",
		INSTRUMENTAL = "строительной сумкой",
		PREPOSITIONAL = "строительной сумке"
	)

////////////////////////////////////////
// MARK:	Tray
////////////////////////////////////////

/obj/item/storage/bag/tray
	name = "serving tray"
	desc = "Металлический поднос, на который можно выкладывать еду и напитки."
	icon = 'icons/obj/food/containers.dmi'
	icon_state = "tray"
	force = 5
	throwforce = 10
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags_2 = NONE
	flags = CONDUCT
	materials = list(MAT_METAL=3000)
	cant_hold = list(/obj/item/disk/nuclear) // Prevents some cheesing
	pickup_sound = SFX_TRAY_PICKUP
	drop_sound = SFX_TRAY_DROP

/obj/item/storage/bag/tray/get_ru_names()
	return alist(
		NOMINATIVE = "поднос",
		GENITIVE = "подноса",
		DATIVE = "подносу",
		ACCUSATIVE = "поднос",
		INSTRUMENTAL = "подносом",
		PREPOSITIONAL = "подносе",
	)

/obj/item/storage/bag/tray/attack(mob/living/target, mob/living/user, list/modifiers, def_zone, skip_attack_anim)
	. = ..()

	if(!ATTACK_CHAIN_SUCCESS_CHECK(.))
		return .

	// Drop all the things. All of them.
	var/list/obj/item/old_contents = contents.Copy()
	drop_inventory(user)
	// Make each item scatter a bit
	for(var/obj/item/tray_item in old_contents)
		do_scatter(tray_item)

	if(prob(50))
		playsound(target, 'sound/items/trayhit1.ogg', 50, TRUE)
	else
		playsound(target, 'sound/items/trayhit2.ogg', 50, TRUE)

	if(ishuman(target) && prob(10))
		target.Knockdown(4 SECONDS)
	update_appearance()
	. |= ATTACK_CHAIN_BLOCKED_ALL

/obj/item/storage/bag/tray/proc/do_scatter(obj/item/tray_item)
	var/delay = rand(2, 4)
	var/datum/move_loop/loop = GLOB.move_manager.move_rand(tray_item, list(NORTH, SOUTH, EAST, WEST), delay, timeout = rand(1, 2) * delay, flags = MOVEMENT_LOOP_START_FAST)
	//This does mean scattering is tied to the tray. Not sure how better to handle it
	RegisterSignal(loop, COMSIG_MOVELOOP_POSTPROCESS, PROC_REF(change_speed))

/obj/item/storage/bag/tray/proc/change_speed(datum/move_loop/source)
	SIGNAL_HANDLER
	var/new_delay = rand(2, 4)
	var/count = source.lifetime / source.delay
	source.lifetime = count * new_delay
	source.delay = new_delay

/obj/item/storage/bag/tray/update_overlays()
	. = ..()
	for(var/obj/item/item in contents)
		var/mutable_appearance/item_copy = new(item)
		item_copy.plane = FLOAT_PLANE
		item_copy.layer = FLOAT_LAYER + 0.1
		item_copy.pixel_x = 0
		item_copy.pixel_y = 0
		item_copy.pixel_w = rand(-3, 3)
		item_copy.pixel_z = rand(-3, 3)
		. += item_copy

/obj/item/storage/bag/tray/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	update_appearance()

/obj/item/storage/bag/tray/Exited(atom/movable/gone, direction)
	. = ..()
	update_appearance()

/obj/item/storage/bag/tray/cookies_tray
	var/cookie_type = /obj/item/reagent_containers/food/snacks/cookie

/obj/item/storage/bag/tray/cookies_tray/populate_contents()
	for(var/i in 1 to 6)
		var/obj/item/cookie = new cookie_type(src)
		handle_item_insertion(cookie) // Done this way so the tray actually has the cookies visible when spawned

/obj/item/storage/bag/tray/cookies_tray/sugarcookie
	cookie_type = /obj/item/reagent_containers/food/snacks/sugarcookie

////////////////////////////////////////
// MARK:	Antag tray
////////////////////////////////////////

/obj/item/storage/bag/tray/danger
	name = "tray"
	desc = "Металлический поднос для еды с острыми как бритва краями."
	icon_state = "dangertray"
	throwforce = 25
	armour_penetration = 15
	sharp = TRUE
	materials = list(MAT_METAL=3000)

/obj/item/storage/bag/tray/danger/get_ru_names()
	return alist(
		NOMINATIVE = "поднос",
		GENITIVE = "подноса",
		DATIVE = "подносу",
		ACCUSATIVE = "поднос",
		INSTRUMENTAL = "подносом",
		PREPOSITIONAL = "подносе",
	)

// Sprites from CM13
/obj/item/storage/bag/tray/surgical_tray
	name = "surgical tray"
	desc = "A small metallic tray covered in sterile tarp. Intended to store surgical tools in a neat and clean fashion."
	icon = 'icons/obj/storage.dmi'
	icon_state = "surgical_tray"
	storage_slots = 22 // 11 Items, x2 to be sure
	max_combined_w_class = 38 // Items listed add up to 19, x2 to be sure
	can_hold = list(
		/obj/item/scalpel,
		/obj/item/cautery,
		/obj/item/hemostat,
		/obj/item/retractor,
		/obj/item/FixOVein,
		/obj/item/surgicaldrill,
		/obj/item/circular_saw,
		/obj/item/bonegel,
		/obj/item/bonesetter,
		/obj/item/stack/medical/bruise_pack,
		/obj/item/stack/medical/ointment,
		/obj/item/surgical_drapes,
	)

/obj/item/storage/surgical_tray/populate_contents()
	new /obj/item/scalpel(src)
	new /obj/item/cautery(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/FixOVein(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/circular_saw(src)
	new /obj/item/bonegel(src)
	new /obj/item/bonesetter(src)
	new /obj/item/stack/medical/bruise_pack/advanced(src)
	new /obj/item/stack/medical/ointment/advanced(src)
	new /obj/item/surgical_drapes(src)

/obj/item/storage/surgical_tray/update_icon_state()
	if(!length(contents))
		icon_state = "surgical_tray_e"
	else
		icon_state = "surgical_tray"

////////////////////////////////////////
// MARK:	Chemistry bag
////////////////////////////////////////

/obj/item/storage/bag/chemistry
	name = "chemistry bag"
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bag"
	item_state = "chembag"
	desc = "A bag for storing pills, patches, and bottles."
	storage_slots = 50
	max_combined_w_class = 200
	can_hold = list(
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
	)
	resistance_flags = FLAMMABLE

////////////////////////////////////////
// MARK:	Bio bag
////////////////////////////////////////

/obj/item/storage/bag/bio
	name = "bio bag"
	icon = 'icons/obj/chemical.dmi'
	icon_state = "biobag"
	desc = "A bag for the safe transportation and disposal of biowaste and other biological materials."
	storage_slots = 25
	max_combined_w_class = 200
	can_hold = list(
		/obj/item/slime_extract,
		/obj/item/reagent_containers/food/snacks/monkeycube,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/hypospray/autoinjector,
	)
	resistance_flags = FLAMMABLE

////////////////////////////////////////
// MARK:	Pouch
//			(mostly for ashwalkers)
////////////////////////////////////////

/obj/item/storage/bag/medpouch
	name = "medicinal pouch"
	desc = "Небольшой мешочек для хранения трав, припарок, наживки и мелких предметов."
	icon_state = "pouch_ash"
	storage_slots = 40
	max_combined_w_class = 200
	can_hold = list(
		/obj/item/reagent_containers/food/snacks/grown,
		/obj/item/stack/medical,
		/obj/item/reagent_containers/food/snacks/bait,
		/obj/item/reagent_containers/food/snacks/charred_krill,
		/obj/item/stack/sheet/cartilage_plate,
		/obj/item/stack/sheet/razor_sharp_teeth,
	)
	storage_with_item_size = WEIGHT_CLASS_NORMAL

/obj/item/storage/bag/medpouch/get_ru_names()
	return alist(
		NOMINATIVE = "лекарственный мешочек",
		GENITIVE = "лекарственного мешочка",
		DATIVE = "лекарственному мешочку",
		ACCUSATIVE = "лекарственный мешочек",
		INSTRUMENTAL = "лекарственным мешочком",
		PREPOSITIONAL = "лекарственном мешочке",
	)

/obj/item/storage/bag/medpouch/fishing
	name = "fishing pouch"
	desc = "Небольшой мешочек для хранения различной наживки и частей рыб."
	icon_state = "fishpouch_ash"
	can_hold = list(
		/obj/item/reagent_containers/food/snacks/bait,
		/obj/item/reagent_containers/food/snacks/charred_krill,
		/obj/item/stack/sheet/cartilage_plate,
		/obj/item/stack/sheet/razor_sharp_teeth,
	)

/obj/item/storage/bag/medpouch/fishing/get_ru_names()
	return alist(
		NOMINATIVE = "рыболовный мешочек",
		GENITIVE = "рыболовного мешочка",
		DATIVE = "рыболовному мешочку",
		ACCUSATIVE = "рыболовный мешочек",
		INSTRUMENTAL = "рыболовным мешочком",
		PREPOSITIONAL = "рыболовном мешочке",
	)
