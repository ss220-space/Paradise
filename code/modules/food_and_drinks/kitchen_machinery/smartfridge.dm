/**
 * # Smart Fridge
 *
 * Stores items of a specified type.
 */
/obj/machinery/smartfridge
	name = "SmartFridge"
	desc = "Это холодильник. Он умный. Просто удивительно, да?"
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "smartfridge"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 5
	active_power_usage = 100
	/// The maximum number of items the fridge can hold. Multiplicated by the matter bin component's rating.
	var/max_n_of_items = 1500
	/// Associative list (/text => /number) tracking the amounts of a specific item held by the fridge.
	var/list/item_quants
	/// How long in ticks the fridge is electrified for. Decrements every process.
	var/seconds_electrified = 0
	/// Whether the fridge should randomly shoot held items at a nearby living target or not.
	var/shoot_inventory = FALSE
	/// Whether the fridge requires ID scanning. Used for the secure variant of the fridge.
	var/scan_id = TRUE
	/// Whether the fridge is considered secure. Used for wiring and display.
	var/is_secure = FALSE
	/// Whether the fridge can dry its' contents. Used for display.
	var/can_dry = FALSE
	/// Whether the fridge is currently drying. Used by [drying racks][/obj/machinery/smartfridge/drying_rack].
	var/drying = FALSE
	/// Whether the fridge's contents are visible on the world icon.
	var/visible_contents = TRUE
	/// The wires controlling the fridge.
	var/datum/wires/smartfridge/wires
	/// Typecache of accepted item types, init it in [/obj/machinery/smartfridge/Initialize].
	var/list/accepted_items_typecache
	/// Associative list (/obj/item => /number) representing the items the fridge should initially contain.
	var/list/starting_items
	/// Default circuit type inserted on mapload Initialize.
	var/obj/item/circuitboard/fridge_circuit = /obj/item/circuitboard/smartfridge
	/// How many matter bins to spawn with on mapload Initialize.
	var/starting_matter_bins = 1
	/// Overlay used to visualize contents for default smartfringe.
	var/contents_overlay = "smartfridge"
	/// Overlay used to visualize broken status.
	var/broken_overlay = "smartfridge_broken"
	/// Icon state prefix for the overlays. Null = icon_state, which lets a subtype keep its own base spritr.
	var/status_overlay
	/// Additional overlay on top, like hazard symbol for smartfringe in virology.
	var/icon_addon
	/// Used to calculate smartfridge fullness while updating overlays.
	var/fill_level
	/// Lightmask used for emissive appearance if smartfringe has a light source.
	var/icon_lightmask = "smartfridge"
	/// Default light range, when on.
	var/light_range_on = 1
	/// Default light power, when on.
	var/light_power_on = 0.5

/obj/machinery/smartfridge/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник SmartFridge",
		GENITIVE = "холодильника SmartFridge",
		DATIVE = "холодильнику SmartFridge",
		ACCUSATIVE = "холодильник SmartFridge",
		INSTRUMENTAL = "холодильником SmartFridge",
		PREPOSITIONAL = "холодильнике SmartFridge",
	)

/obj/machinery/smartfridge/Initialize(mapload)
	. = ..()
	item_quants = list()
	// Reagents
	create_reagents()
	reagents.set_reacting(FALSE)
	// Components
	component_parts = list()
	var/obj/item/circuitboard/board = new fridge_circuit(null)
	if(istype(board, /obj/item/circuitboard/smartfridge))
		var/obj/item/circuitboard/smartfridge/fridge_board = board
		fridge_board.set_type(null, type)
	component_parts += board
	for(var/i in 1 to starting_matter_bins)
		component_parts += new /obj/item/stock_parts/matter_bin(null)
	RefreshParts()
	// Wires
	if(is_secure)
		wires = new/datum/wires/smartfridge/secure(src)
	else
		wires = new/datum/wires/smartfridge(src)
	//Add starting items
	if(mapload && starting_items)
		for(var/typekey in starting_items)
			var/amount = starting_items[typekey] || 1
			while(amount--)
				var/obj/item/newitem = new typekey(src)
				item_quants[newitem.declent_ru(NOMINATIVE)] += 1
	update_icon(UPDATE_OVERLAYS)
	ADD_TRAIT(src, TRAIT_LOGISTICS_COMPATIBLE, INNATE_TRAIT)
	// Accepted items
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/food/snacks/grown,
		/obj/item/seeds,
		/obj/item/grown,
		/obj/item/slimepotion,
	))
	register_context()

/obj/machinery/smartfridge/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(istype(held_item, /obj/item/storage/bag) || istype(held_item, /obj/item/storage/box))
		context[SCREENTIP_CONTEXT_RMB] = "Загрузить из контейнера"
	if(accept_check(held_item))
		context[SCREENTIP_CONTEXT_LMB] = "Загрузить"
	return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/smartfridge/RefreshParts()
	max_n_of_items = 0
	for(var/obj/item/stock_parts/matter_bin/B in component_parts)
		max_n_of_items += 1500 * B.rating

/obj/machinery/smartfridge/proc/get_stored_item_count()
	var/stored_count = 0
	for(var/obj/item/item in contents)
		if(item in component_parts)
			continue
		stored_count++
	return stored_count

/obj/machinery/smartfridge/proc/is_storage_item(obj/item/item)
	return item && !(item in component_parts)

/obj/machinery/smartfridge/proc/get_display_quantity(item_name)
	var/quantity = 0
	for(var/obj/item/item in contents)
		if(!is_storage_item(item))
			continue
		if(item.declent_ru(NOMINATIVE) != item_name)
			continue
		quantity += logistics_item_units(item)
	return quantity

/obj/machinery/smartfridge/proc/vend_units(item_name, amount, mob/user)
	if(amount <= 0 || !item_name)
		return FALSE
	var/remaining = amount
	var/try_hands = amount == 1 && user && Adjacent(user) && !issilicon(user)
	var/turf/drop_loc = get_turf(src)
	for(var/obj/item/item in contents)
		if(remaining <= 0)
			break
		if(!is_storage_item(item))
			continue
		if(item.declent_ru(NOMINATIVE) != item_name)
			continue
		var/units = logistics_item_units(item)
		var/take = min(units, remaining)
		if(take <= 0)
			continue
		var/obj/item/given = item
		if(isstack(item) && take < units)
			var/obj/item/stack/stack = item
			given = stack.split(null, take)
		else
			item_quants[item_name] = max((item_quants[item_name] || 0) - 1, 0)
		if(!given)
			continue
		given.forceMove(drop_loc)
		adjust_item_drop_location(given)
		if(try_hands)
			user.put_in_hands(given, ignore_anim = FALSE)
			try_hands = FALSE
		remaining -= take
	if(remaining < amount)
		update_icon(UPDATE_OVERLAYS)
		return TRUE
	return FALSE

/obj/machinery/smartfridge/Destroy()
	SStgui.close_uis(wires)
	QDEL_NULL(wires)
	for(var/atom/movable/A in contents)
		A.forceMove(loc)
	return ..()

/obj/machinery/smartfridge/process()
	if(!is_operational)
		return
	if(seconds_electrified > 0)
		seconds_electrified--
	if(shoot_inventory && prob(2))
		throw_item()

/obj/machinery/smartfridge/extinguish_light(force = FALSE)
	set_light_on(FALSE)
	underlays.Cut()

/obj/machinery/smartfridge/obj_break(damage_flag)
	..()
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/smartfridge/power_change()
	. = ..()
	if(!is_operational)
		set_light_on(FALSE)
	else
		set_light(light_range_on, light_power_on, l_on = TRUE)
	if(.)
		update_icon(UPDATE_OVERLAYS)

/obj/machinery/smartfridge/update_overlays()
	. = ..()
	underlays.Cut()
	var/status_state = status_overlay || icon_state
	if(panel_open)
		. += "[status_state]_panel"
	if(!is_operational)
		. += "[status_state]_off"
		if(icon_addon)
			. += "[icon_addon]"
		if(machine_stat & BROKEN)
			. += "[broken_overlay]"
		return
	if(visible_contents)
		update_fridge_contents()
		if(fill_level)
			. += "[contents_overlay][fill_level]"
	if(icon_addon)
		. += "[icon_addon]"
	if(icon_lightmask && light)
		underlays += emissive_appearance(icon, "[icon_lightmask]_lightmask", src)

/obj/machinery/smartfridge/proc/update_fridge_contents()
	switch(length(contents))
		if(0)
			fill_level = null
		if(1 to 25)
			fill_level = 1
		if(26 to 75)
			fill_level = 2
		if(76 to INFINITY)
			fill_level = 3

/obj/machinery/smartfridge/logistics

/obj/machinery/smartfridge/logistics/Initialize(mapload)
	. = ..()
	install_logistics_interface(LOGISTICS_MODE_RECEIVE)

//// broken smartfridge for decorations
/obj/machinery/smartfridge/broken

/obj/machinery/smartfridge/broken/Initialize(mapload)
	. = ..()
	set_machine_stat(machine_stat | BROKEN)
	update_icon(UPDATE_OVERLAYS)

// Interactions
/obj/machinery/smartfridge/screwdriver_act(mob/living/user, obj/item/I)
	. = default_deconstruction_screwdriver(user, I)
	if(!.)
		return
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/smartfridge/wrench_act(mob/living/user, obj/item/I)
	. = default_unfasten_wrench(user, I)
	if(.)
		power_change()

/obj/machinery/smartfridge/crowbar_act(mob/living/user, obj/item/I)
	. = default_deconstruction_crowbar(user, I)

/obj/machinery/smartfridge/wirecutter_act(mob/living/user, obj/item/I)
	if(panel_open)
		attack_hand(user)
		return TRUE
	return ..()

/obj/machinery/smartfridge/multitool_act(mob/living/user, obj/item/I)
	if(panel_open)
		attack_hand(user)
		return TRUE
	return ..()

/obj/machinery/smartfridge/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/card/emag))
		balloon_alert(user, "невозможно!")
		return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK

	if(user.a_intent == INTENT_HARM)
		return ..()

	if(exchange_parts(user, I))
		SStgui.update_uis(src)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	add_fingerprint(user)
	if(!is_operational)
		balloon_alert(user, "не работает!")
		return ATTACK_CHAIN_PROCEED

	if(load(I, user))
		user.visible_message(
			span_notice("[user] загрузил[GEND_A_O_I(user)] [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы загрузили [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
		)
		balloon_alert(user, "загружено внутрь")
		SStgui.update_uis(src)
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	balloon_alert(user, "не подходит!")
	return ATTACK_CHAIN_PROCEED

/obj/machinery/smartfridge/item_interaction_secondary(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/storage/bag) || istype(tool, /obj/item/storage/box))
		var/obj/item/storage/storage = tool
		var/items_loaded = 0
		for(var/obj/item/thing as anything in storage.contents)
			if(load(thing, user))
				thing.add_fingerprint(user)
				items_loaded++
		if(items_loaded)
			user.visible_message(
				span_notice("[user] загрузил[GEND_A_O_I(user)] содержимое [storage.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]."),
				span_notice("Вы загрузили содержимое [storage.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]."),
			)
			balloon_alert(user, "содержимое загружено")
			SStgui.update_uis(src)
			update_icon(UPDATE_OVERLAYS)
		var/failed = length(storage.contents)
		if(failed)
			to_chat(user, span_notice("[failed] предмет[DECL_0_A_OV(failed)] не был[DECL_0_I_I(failed)] загружен[DECL_0_Y_Y(failed)]."))
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/machinery/smartfridge/attack_ghost(mob/user)
	return attack_hand(user)

/obj/machinery/smartfridge/attack_hand(mob/user)
	if(!is_operational)
		balloon_alert(user, "не работает!")
		return
	wires.Interact(user)
	ui_interact(user)
	return ..()

//Drag pill bottle to fridge to empty it into the fridge
/obj/machinery/smartfridge/mouse_drop_receive(obj/over_object, mob/user, params)
	if(!ishuman(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(!istype(over_object, /obj/item/storage/pill_bottle)) //Only pill bottles, please
		return
	if(!is_operational)
		balloon_alert(user, "не работает!")
		return

	var/obj/item/storage/box/pillbottles/P = over_object
	if(!length(P.contents))
		balloon_alert(user, "нечего выгружать!")
		return

	add_fingerprint(user)
	var/items_loaded = 0
	for(var/obj/G in P.contents)
		if(load(G, user))
			G.add_fingerprint(user)
			items_loaded++
	if(items_loaded)
		user.visible_message(
			span_notice("[user] загрузил[GEND_A_O_I(user)] содержимое [P.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы загрузили содержимое [P.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]."))
		balloon_alert(user, "содержимое загружено")
		update_icon(UPDATE_OVERLAYS)
	var/failed = length(P.contents)
	if(failed)
		to_chat(user, span_notice("[failed] предмет[DECL_0_A_OV(failed)] не был[DECL_0_I_I(failed)] загружен[DECL_0_Y_Y(failed)]."))

/obj/machinery/smartfridge/ui_interact(mob/user, datum/tgui/ui = null)
	user.set_machine(src)

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Smartfridge", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

/obj/machinery/smartfridge/ui_data(mob/user)
	var/list/data = list()

	data["contents"] = null
	data["secure"] = is_secure
	data["can_dry"] = can_dry
	data["drying"] = drying
	data["logistics_enabled"] = logistics_board_installed()

	var/list/samples = list()
	for(var/obj/item/stored in contents)
		if(stored in component_parts)
			continue
		var/item_key = stored.declent_ru(NOMINATIVE)
		if(!samples[item_key])
			samples[item_key] = stored

	var/list/items = list()
	for(var/i in 1 to length(item_quants))
		var/K = item_quants[i]
		var/count = item_quants[K]
		if(count <= 0)
			continue
		var/obj/item/sample = samples[K]
		items.Add(list(list(
			"display_name" = html_encode(capitalize(K)),
			"vend" = i,
			"quantity" = get_display_quantity(K),
			"icon" = sample?.icon,
			"icon_state" = sample?.icon_state,
		)))

	if(length(items))
		data["contents"] = items

	return data

/obj/machinery/smartfridge/ui_act(action, params)
	if(..())
		return

	. = TRUE

	var/mob/user = usr

	add_fingerprint(user)

	if(try_logistics_ui_act(action, user))
		return

	switch(action)
		if("vend")
			if(is_secure && !(obj_flags & EMAGGED) && scan_id && !allowed(usr)) //secure fridge check
				to_chat(usr, span_warning("Отказано в доступе."))
				return FALSE

			var/index = text2num(params["index"])
			var/amount = text2num(params["amount"])
			if(isnull(index) || !ISINDEXSAFE(item_quants, index) || isnull(amount))
				return FALSE
			var/K = item_quants[index]
			var/count = item_quants[K]
			if(count == 0) // Sanity check, there are probably ways to press the button when it shouldn't be possible.
				return FALSE
			if(amount <= 0)
				return
			vend_units(K, amount, user)

/**
 * Tries to load an item if it is accepted by [/obj/machinery/smartfridge/proc/accept_check].
 *
 * Arguments:
 * * I - The item to load.
 * * user - The user trying to load the item.
 */
/obj/machinery/smartfridge/proc/load(obj/item/I, mob/user)
	if(!accept_check(I))
		return FALSE

	if(get_stored_item_count() >= max_n_of_items)
		balloon_alert(user, "хранилище переполнено!")
		return FALSE

	if(isstorage(I.loc))
		var/obj/item/storage/storage = I.loc
		if(user)
			storage.remove_from_storage(I, user.drop_location())
			I.do_pickup_animation(src)
			I.forceMove(src)
		else
			storage.remove_from_storage(I, src)

	else if(ismob(I.loc))
		var/mob/holder = I.loc
		if(!holder.drop_transfer_item_to_loc(I, src))
			return FALSE

	else
		I.forceMove(src)

	item_quants[I.declent_ru(NOMINATIVE)] += 1
	return TRUE

/**
 * Tries to shoot a random at a nearby living mob.
 */
/obj/machinery/smartfridge/proc/throw_item()
	var/obj/item/throw_item = null
	var/mob/living/target = locate() in view(7, src)
	if(!target)
		return FALSE

	for(var/O in item_quants)
		if(item_quants[O] <= 0) //Try to use a record that actually has something to dump.
			continue
		item_quants[O]--
		for(var/obj/I in contents)
			if(I.declent_ru(NOMINATIVE) == O)
				I.forceMove(loc)
				throw_item = I
				update_icon(UPDATE_OVERLAYS)
				break
	if(!throw_item)
		return FALSE

	INVOKE_ASYNC(throw_item, TYPE_PROC_REF(/atom/movable, throw_at), target, 16, 3, src)
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] кидает [throw_item.declent_ru(ACCUSATIVE)] в [target]!"))
	return TRUE

/**
 * Returns whether the smart fridge can accept the given item.
 *
 * By default checks if the item is in [the typecache][/obj/machinery/smartfridge/var/accepted_items_typecache].
 * Arguments:
 * * O - The item to check.
 */
/obj/machinery/smartfridge/proc/accept_check(obj/item/I)
	return is_type_in_typecache(I, accepted_items_typecache)

/**
 * # Syndie Fridge
 */
/obj/machinery/smartfridge/syndie
	name = "Suspicious SmartFridge"
	desc = "Это холодильник. Он умный. Подозрительно умный."
	icon_state = "smartfridge-syndie"
	contents_overlay = "smartfridge-syndie"

/obj/machinery/smartfridge/syndie/get_ru_names()
	return alist(
		NOMINATIVE = "подозрительный холодильник SmartFridge",
		GENITIVE = "подозрительного холодильника SmartFridge",
		DATIVE = "подозрительному холодильнику SmartFridge",
		ACCUSATIVE = "подозрительный холодильник SmartFridge",
		INSTRUMENTAL = "подозрительным холодильником SmartFridge",
		PREPOSITIONAL = "подозрительном холодильнике SmartFridge",
	)

/**
 * # Secure Fridge
 *
 * Secure variant of the [Smart Fridge][/obj/machinery/smartfridge].
 * Can be emagged and EMP'd to short the lock.
 */
/obj/machinery/smartfridge/secure
	is_secure = TRUE

/obj/machinery/smartfridge/secure/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	if(user)
		balloon_alert(user, "механизм блокировки взломан!")
	return TRUE

/obj/machinery/smartfridge/secure/emp_act(severity)
	. = ..()
	if(!(obj_flags & EMAGGED) && prob(40 / severity))
		playsound(loc, 'sound/effects/sparks4.ogg', 60, TRUE)
		obj_flags |= EMAGGED

/**
 * # Seed Storage
 *
 * Seeds variant of the [Smart Fridge][/obj/machinery/smartfridge].
 * Formerly known as MegaSeed Servitor, but renamed to avoid confusion with the [vending machine][/obj/machinery/vending/hydroseeds].
 */
/obj/machinery/smartfridge/seeds
	name = "Seed Storage"
	desc = "Это холодильник, предназначенный для растений и их плодов."
	icon_state = "seeds_off"
	base_icon_state = "seeds"

/obj/machinery/smartfridge/seeds/get_ru_names()
	return alist(
		NOMINATIVE = "ботанический холодильник",
		GENITIVE = "ботанического холодильника",
		DATIVE = "ботаническому холодильнику",
		ACCUSATIVE = "ботанический холодильник",
		INSTRUMENTAL = "ботаническим холодильником",
		PREPOSITIONAL = "ботаническом холодильнике",
	)

/obj/machinery/smartfridge/seeds/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/seeds
	))

/obj/machinery/smartfridge/seeds/update_overlays()
	. = list()

	underlays.Cut()

	if(panel_open)
		. += "[base_icon_state]_panel"

	if(machine_stat & NOPOWER)
		if(machine_stat & BROKEN)
			. += "[base_icon_state]_broken"
		return

	if(machine_stat & BROKEN)
		. += "[base_icon_state]_broken"
		underlays += emissive_appearance(icon, "[base_icon_state]_broken_lightmask", src)
	else
		. += base_icon_state
		underlays += emissive_appearance(icon, "[base_icon_state]_lightmask", src)

/**
 * # Refrigerated Medicine Storage
 *
 * Medical variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/medbay
	name = "Refrigerated Medicine Storage"
	desc = "Это холодильник, предназначенный для хранения медикаментов и химикатов."

/obj/machinery/smartfridge/medbay/get_ru_names()
	return alist(
		NOMINATIVE = "медицинский холодильник",
		GENITIVE = "медицинского холодильника",
		DATIVE = "медицинскому холодильнику",
		ACCUSATIVE = "медицинский холодильник",
		INSTRUMENTAL = "медицинским холодильником",
		PREPOSITIONAL = "медицинском холодильнике",
	)

/obj/machinery/smartfridge/medbay/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/cup,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/applicator,
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers/food/pill,
	))

/obj/machinery/smartfridge/medbay/syndie
	icon_state = "smartfridge-syndie"
	contents_overlay = "smartfridge-syndie"

/obj/machinery/smartfridge/medbay/logistics

/obj/machinery/smartfridge/medbay/logistics/Initialize(mapload)
	. = ..()
	install_logistics_interface(LOGISTICS_MODE_RECEIVE)

/**
 * # Slime Extract Storage
 *
 * Secure, Xenobiology variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/secure/extract
	name = "Slime Extract Storage"
	desc = "Это холодильник, предназначенный для хранения слаймовых экстрактов."
	req_access = list(ACCESS_RESEARCH)

/obj/machinery/smartfridge/secure/extract/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник для слаймовых экстрактов",
		GENITIVE = "холодильника для слаймовых экстрактов",
		DATIVE = "холодильнику для слаймовых экстрактов",
		ACCUSATIVE = "холодильник для слаймовых экстрактов",
		INSTRUMENTAL = "холодильником для слаймовых экстрактов",
		PREPOSITIONAL = "холодильнике для слаймовых экстрактов",
	)

/obj/machinery/smartfridge/secure/extract/syndie
	icon_state = "smartfridge-syndie"
	contents_overlay = "smartfridge-syndie"

/obj/machinery/smartfridge/secure/extract/Initialize(mapload)
	. = ..()
	if(is_taipan(z)) // Синдидоступ при сборке на тайпане
		req_access = list(ACCESS_SYNDICATE)
	accepted_items_typecache = typecacheof(list(
		/obj/item/slime_extract
	))

/**
 * # Secure Refrigerated Medicine Storage
 *
 * Secure, Medical variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/secure/medbay
	req_access = list(ACCESS_MEDICAL, ACCESS_CHEMISTRY)

/obj/machinery/smartfridge/secure/medbay/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/cup,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/applicator,
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers/food/pill,
	))

/obj/machinery/smartfridge/secure/medbay/syndie
	icon_state = "smartfridge-syndie"
	contents_overlay = "smartfridge-syndie"
	req_access = list(ACCESS_SYNDICATE)


/**
 * # Secure Refrigerated Bloods Storage
 *
 * Secure, Medical refrigerator for blood iv bags
 */
/obj/machinery/smartfridge/secure/medbay_blood
	req_access = list(ACCESS_MEDICAL, ACCESS_CHEMISTRY)

/obj/machinery/smartfridge/secure/medbay_blood/Initialize(mapload)
	starting_items = list(
		/obj/item/reagent_containers/iv_bag/blood/ABPlus = 2,
		/obj/item/reagent_containers/iv_bag/blood/ABMinus = 2,
		/obj/item/reagent_containers/iv_bag/blood/APlus = 2,
		/obj/item/reagent_containers/iv_bag/blood/AMinus = 2,
		/obj/item/reagent_containers/iv_bag/blood/BPlus = 2,
		/obj/item/reagent_containers/iv_bag/blood/BMinus = 2,
		/obj/item/reagent_containers/iv_bag/blood/OPlus = 4,
		/obj/item/reagent_containers/iv_bag/blood/OMinus = 4,
		/obj/item/reagent_containers/iv_bag/blood/skrell = 4,
		/obj/item/reagent_containers/iv_bag/blood/tajaran = 4,
		/obj/item/reagent_containers/iv_bag/blood/vulpkanin = 4,
		/obj/item/reagent_containers/iv_bag/blood/unathi = 4,
		/obj/item/reagent_containers/iv_bag/blood/kidan = 4,
		/obj/item/reagent_containers/iv_bag/blood/grey = 4,
		/obj/item/reagent_containers/iv_bag/blood/diona = 4,
		/obj/item/reagent_containers/iv_bag/blood/wryn = 4,
		/obj/item/reagent_containers/iv_bag/blood/nian = 4,
		/obj/item/reagent_containers/iv_bag/bloodsynthetic/nitrogenis = 4,
	)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/cup,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/reagent_containers/applicator,
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers/food/pill,
	))


/**
 * # Smart Chemical Storage
 *
 * Secure, Chemistry variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/secure/chemistry
	name = "Smart Chemical Storage"
	desc = "Это холодильник, предназначенный для хранения медикаментов и химикатов."
	req_access = list(ACCESS_CHEMISTRY)

/obj/machinery/smartfridge/secure/chemistry/get_ru_names()
	return alist(
		NOMINATIVE = "химический холодильник",
		GENITIVE = "химического холодильника",
		DATIVE = "химическому холодильнику",
		ACCUSATIVE = "химический холодильник",
		INSTRUMENTAL = "химическим холодильником",
		PREPOSITIONAL = "химическом холодильнике",
	)

/obj/machinery/smartfridge/secure/chemistry/Initialize(mapload)
	. = ..()
	// Accepted items
	accepted_items_typecache = typecacheof(list(
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers,
	))

/**
 * # Smart Chemical Storage (Preloaded)
 *
 * A [Smart Chemical Storage][/obj/machinery/smartfridge/secure/chemistry] but with some items already in.
 */
/obj/machinery/smartfridge/secure/chemistry/preloaded
	// I exist!

/obj/machinery/smartfridge/secure/chemistry/preloaded/Initialize(mapload)
	starting_items = list(
		/obj/item/reagent_containers/food/pill/epinephrine = 12,
		/obj/item/reagent_containers/food/pill/charcoal = 5,
		/obj/item/reagent_containers/cup/bottle/epinephrine = 1,
		/obj/item/reagent_containers/cup/bottle/charcoal = 1,
	)
	. = ..()

/**
 * # Smart Chemical Storage (Preloaded, Syndicate)
 *
 * A [Smart Chemical Storage (Preloaded)][/obj/machinery/smartfridge/secure/chemistry/preloaded] but with exclusive access to Syndicate.
 */
/obj/machinery/smartfridge/secure/chemistry/preloaded/syndicate
	req_access = list(ACCESS_SYNDICATE)
	icon_state = "smartfridge-syndie"
	contents_overlay = "smartfridge-syndie"

/obj/machinery/smartfridge/secure/medbay/organ

	name = "Secure Refrigerated Organ Storage"
	desc = "Это холодильник, предназначенный для хранения органов, конечностей, имплантов и капельниц."
	req_access = list(ACCESS_SURGERY)
	opacity = TRUE
	contents_overlay = "smartfridge-organ"

/obj/machinery/smartfridge/secure/medbay/organ/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник для органов",
		GENITIVE = "холодильника для органов",
		DATIVE = "холодильнику для органов",
		ACCUSATIVE = "холодильник для органов",
		INSTRUMENTAL = "холодильником для органов",
		PREPOSITIONAL = "холодильнике для органов",
	)

/obj/machinery/smartfridge/secure/medbay/organ/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/organ,
		/obj/item/reagent_containers/iv_bag,
		/obj/item/robot_parts/l_arm,
		/obj/item/robot_parts/r_arm,
		/obj/item/robot_parts/l_leg,
		/obj/item/robot_parts/r_leg,
	))

/**
 * # Disk Compartmentalizer
 *
 * Disk variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/disks
	name = "disk compartmentalizer"
	desc = "Машина, предназначенная для хранения различного рода дискет."
	icon_state = "disktoaster_off"
	base_icon_state = "disktoaster"
	pass_flags = PASSTABLE
	visible_contents = FALSE
	icon_lightmask = "disktoaster"

/obj/machinery/smartfridge/disks/get_ru_names()
	return alist(
		NOMINATIVE = "хранилище для дискет",
		GENITIVE = "хранилища для дискет",
		DATIVE = "хранилищу для дискет",
		ACCUSATIVE = "хранилище для дискет",
		INSTRUMENTAL = "хранилищем для дискет",
		PREPOSITIONAL = "хранилище для дискет",
	)

/obj/machinery/smartfridge/disks/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/disk,
	))

/obj/machinery/smartfridge/disks/update_overlays()
	. = list()
	underlays.Cut()
	if(panel_open)
		. += "[base_icon_state]_panel"
	if(machine_stat & (BROKEN|NOPOWER))
		if(machine_stat & BROKEN)
			. += "[icon_state]_broken"
		return
	. += "[base_icon_state]"
	if(icon_lightmask && light)
		underlays += emissive_appearance(icon, "[icon_lightmask]_lightmask", src)

/**
 * # Smart Virus Storage
 *
 * Secure, Virology variant of the [Smart Chemical Storage][/obj/machinery/smartfridge/secure/chemistry].
 * Comes with some items.
 */
/obj/machinery/smartfridge/secure/chemistry/virology
	name = "Smart Virus Storage"
	desc = "Это холодильник, предназначенный для хранения образцов вирусов."
	req_access = list(ACCESS_VIROLOGY)
	icon_addon = "smartfridge-viro-overlay"

/obj/machinery/smartfridge/secure/chemistry/virology/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник для вирусных образцов",
		GENITIVE = "холодильника для вирусных образцов",
		DATIVE = "холодильнику для вирусных образцов",
		ACCUSATIVE = "холодильник для вирусных образцов",
		INSTRUMENTAL = "холодильником для вирусных образцов",
		PREPOSITIONAL = "холодильнике для вирусных образцов",
	)

/obj/machinery/smartfridge/secure/chemistry/virology/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/cup/beaker,
	))

/**
 * # Smart Virus Storage (Preloaded)
 *
 * A [Smart Virus Storage][/obj/machinery/smartfridge/secure/chemistry/virology] but with some additional items.
 */
/obj/machinery/smartfridge/secure/chemistry/virology/preloaded
	// I exist!

/obj/machinery/smartfridge/secure/chemistry/virology/preloaded/Initialize(mapload)
	starting_items = list(
		/obj/item/reagent_containers/syringe/antiviral = 4,
		/obj/item/reagent_containers/cup/bottle/cold = 1,
		/obj/item/reagent_containers/cup/bottle/flu = 1,
		/obj/item/reagent_containers/cup/bottle/sneezing = 1,
		/obj/item/reagent_containers/cup/bottle/cough = 1,
		/obj/item/reagent_containers/cup/bottle/mutagen = 1,
		/obj/item/reagent_containers/cup/bottle/plasma = 1,
		/obj/item/reagent_containers/cup/bottle/diphenhydramine = 1,
	)
	. = ..()

/**
 * # Smart Virus Storage (Preloaded, Syndicate)
 *
 * A [Smart Virus Storage (Preloaded)][/obj/machinery/smartfridge/secure/chemistry/virology/preloaded] but with exclusive access to Syndicate.
 */
/obj/machinery/smartfridge/secure/chemistry/virology/preloaded/syndicate
	icon_state = "smartfridge-syndie"
	contents_overlay = "smartfridge-syndie"
	req_access = list(ACCESS_SYNDICATE)

/**
 * # Drink Showcase
 *
 * Drink variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/drinks
	name = "Drink Showcase"
	desc = "Это холодильник, предназначенный для хранения напитков."

/obj/machinery/smartfridge/drinks/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник для напитков",
		GENITIVE = "холодильника для напитков",
		DATIVE = "холодильнику для напитков",
		ACCUSATIVE = "холодильник для напитков",
		INSTRUMENTAL = "холодильником для напитков",
		PREPOSITIONAL = "холодильнике для напитков",
	)

/obj/machinery/smartfridge/drinks/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/cup,
		/obj/item/reagent_containers/cup/glass,
		/obj/item/reagent_containers/condiment,
	))

/**
 * # Dish Showcase
 *
 * Dish variant of the [Smart Fridge][/obj/machinery/smartfridge].
 */
/obj/machinery/smartfridge/dish
	name = "Dish Showcase"
	desc = "Это холодильник, предназначенный для хранения органов, конечностей, имплантов и капельниц."

/obj/machinery/smartfridge/dish/get_ru_names()
	return alist(
		NOMINATIVE = "холодильник для еды",
		GENITIVE = "холодильника для еды",
		DATIVE = "холодильнику для еды",
		ACCUSATIVE = "холодильник для еды",
		INSTRUMENTAL = "холодильником для еды",
		PREPOSITIONAL = "холодильнике для еды",
	)

/obj/machinery/smartfridge/dish/Initialize(mapload)
	. = ..()
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/condiment,
		/obj/item/kitchen,
		/obj/item/reagent_containers/cup,
		/obj/item/reagent_containers/food,
	))

/obj/machinery/smartfridge/dish/logistics

/obj/machinery/smartfridge/dish/logistics/Initialize(mapload)
	. = ..()
	install_logistics_interface(LOGISTICS_MODE_RECEIVE)

/**
 * # Drying Rack
 *
 * Variant of the [Smart Fridge][/obj/machinery/smartfridge] for drying stuff.
 * Doesn't have components.
 */
/obj/machinery/smartfridge/drying_rack
	name = "drying rack"
	desc = "A wooden contraption, used to dry plant products, food and leather."
	desc = "Деревянная стойка, предназначенная для просушки растительных продуктов, еды и кожи."
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "drying-rack_off"
	active_power_usage = 200
	can_dry = TRUE
	visible_contents = FALSE
	var/primitive = FALSE //used for energy consuming stuff
	var/drying_timer = 0
	icon_lightmask = null

/obj/machinery/smartfridge/drying_rack/get_ru_names()
	return alist(
		NOMINATIVE = "сушильная стойка",
		GENITIVE = "сушильной стойки",
		DATIVE = "сушильной стойке",
		ACCUSATIVE = "сушильную стойку",
		INSTRUMENTAL = "сушильной стойкой",
		PREPOSITIONAL = "сушильной стойке",
	)

/obj/machinery/smartfridge/drying_rack/Initialize(mapload)
	. = ..()
	// Remove components, this is wood duh
	QDEL_LIST(component_parts)
	component_parts = null
	// Accepted items
	accepted_items_typecache = typecacheof(list(
		/obj/item/reagent_containers/food/snacks,
		/obj/item/stack/sheet/wetleather,
	))

/obj/machinery/smartfridge/drying_rack/on_deconstruction()
	new /obj/item/stack/sheet/wood(loc, 10)
	..()

/obj/machinery/smartfridge/drying_rack/RefreshParts()
	return

/obj/machinery/smartfridge/drying_rack/power_change(forced = FALSE)
	if(primitive)
		return

	. = ..()

	if(powered() && anchored)
		set_machine_stat(machine_stat & ~NOPOWER)
	else
		set_machine_stat(machine_stat | NOPOWER)
		toggle_drying(forceoff =TRUE)
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/smartfridge/drying_rack/screwdriver_act(mob/living/user, obj/item/I)
	return

/obj/machinery/smartfridge/drying_rack/exchange_parts()
	return

/obj/machinery/smartfridge/drying_rack/spawn_frame()
	return

/obj/machinery/smartfridge/drying_rack/crowbar_act(mob/living/user, obj/item/I)
	. = default_deconstruction_crowbar(user, I, TRUE)

/obj/machinery/smartfridge/drying_rack/emp_act(severity)
	..()
	atmos_spawn_air(TURF_TEMPERATURE(PLASMA_HEAT_TEMP))

/obj/machinery/smartfridge/drying_rack/ui_act(action, params)
	. = ..()

	switch(action)
		if("drying")
			drying = !drying
			if(!primitive)
				update_use_power(drying ? ACTIVE_POWER_USE : IDLE_POWER_USE)
			update_icon(UPDATE_OVERLAYS)

/obj/machinery/smartfridge/drying_rack/update_overlays()
	. = list()
	if(drying)
		. += "drying-rack_drying"
	if(length(contents))
		. += "drying-rack_filled"

/obj/machinery/smartfridge/drying_rack/process()
	if(!drying)//no need to update if we don't dry
		return
	if(drying_timer)
		drying_timer--
		if(!drying_timer) //if it went to zero, dry and reset
			drying_timer = initial(drying_timer)
			if(rack_dry())
				update_icon(UPDATE_OVERLAYS)
	else // no timer
		if(rack_dry())
			update_icon(UPDATE_OVERLAYS)

/obj/machinery/smartfridge/drying_rack/accept_check(obj/item/O)
	. = ..()
	// If it's a food, reject non driable ones
	if(istype(O, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/S = O
		if(!S.dried_type)
			return FALSE

/**
 * Toggles the drying process.
 *
 * Arguments:
 * * forceoff - Whether to force turn off the drying rack.
 */
/obj/machinery/smartfridge/drying_rack/proc/toggle_drying(forceoff = FALSE)
	if(drying || forceoff)
		drying = FALSE
		update_use_power(IDLE_POWER_USE)
	else
		drying = TRUE
		update_use_power(ACTIVE_POWER_USE)
	update_icon(UPDATE_OVERLAYS)

/**
 * Called in [/obj/machinery/smartfridge/drying_rack/process] to dry the contents.
 */
/obj/machinery/smartfridge/drying_rack/proc/rack_dry()
	for(var/obj/item/reagent_containers/food/snacks/S in contents)
		if(S.dried_type == S.type)//if the dried type is the same as the object's type, don't bother creating a whole new item...
			S.color = "#ad7257"
			S.dry = TRUE
			item_quants[S.name]--
			S.forceMove(get_turf(src))
		else
			var/dried = S.dried_type
			new dried(loc)
			item_quants[S.name]--
			qdel(S)
			SStgui.update_uis(src)
		return TRUE
	for(var/obj/item/stack/sheet/wetleather/WL in contents)
		new /obj/item/stack/sheet/leather(loc, WL.amount)
		item_quants[WL.name]--
		qdel(WL)
		SStgui.update_uis(src)
		return TRUE
	return FALSE

/obj/machinery/smartfridge/drying_rack/ash
	name = "primitive drying rack"
	desc = "Примитивная самодельная сушилка, предназначенная для просушки растительных продуктов, еды и кожи."
	gender = FEMALE
	icon_state = "primitive-drying-rack"
	use_power = NO_POWER_USE
	can_dry = FALSE //trust me
	drying = TRUE
	idle_power_usage = 0
	active_power_usage = 0
	drying_timer = 8
	primitive = TRUE

/obj/machinery/smartfridge/drying_rack/ash/get_ru_names()
	return alist(
		NOMINATIVE = "примитивная сушилка",
		GENITIVE = "примитивной сушилки",
		DATIVE = "примитивной сушилке",
		ACCUSATIVE = "примитивную сушилку",
		INSTRUMENTAL = "примитивной сушилкой",
		PREPOSITIONAL = "примитивной сушилке",
	)

/obj/machinery/smartfridge/drying_rack/ash/update_overlays()
	overlays.Cut()
	if(length(contents))
		overlays += "primitive-drying-rack_leather"

/obj/machinery/smartfridge/drying_rack/ash/on_deconstruction()
	new /obj/item/stack/sheet/wood(loc, 2)
	new /obj/item/stack/sheet/sinew(loc, 1)
	..()

/obj/machinery/smartfridge/create_logistics_adapter()
	return new /datum/logistics_adapter/smartfridge(src)
