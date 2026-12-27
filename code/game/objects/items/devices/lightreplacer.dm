
// Light Replacer (LR)
//
// ABOUT THE DEVICE
//
// This is a device supposedly to be used by Janitors and Janitor Cyborgs which will
// allow them to easily replace lights. This was mostly designed for Janitor Cyborgs since
// they don't have hands or a way to replace lightbulbs.
//
// HOW IT WORKS
//
// You attack a light fixture with it, if the light fixture is broken it will replace the
// light fixture with a working light; the broken light is then placed on the floor for the
// user to then pickup with a trash bag. If it's empty then it will just place a light in the fixture.
//
// HOW TO REFILL THE DEVICE
//
// It will need to be manually refilled with lights.
// If it's part of a robot module, it will charge when the Robot is inside a Recharge Station.
//
// EMAGGED FEATURES
//
// NOTICE: The Cyborg cannot use the emagged Light Replacer and the light's explosion was nerfed. It cannot create holes in the station anymore.
//
// I'm not sure everyone will react the emag's features so please say what your opinions are of it.
//
// When emagged it will rig every light it replaces, which will explode when the light is on.
// This is VERY noticable, even the device's name changes when you emag it so if anyone
// examines you when you're holding it in your hand, you will be discovered.
// It will also be very obvious who is setting all these lights off, since only Janitor Borgs and Janitors have easy
// access to them, and only one of them can emag their device.
//
// The explosion cannot insta-kill anyone with 30% or more health.

/obj/item/lightreplacer

	name = "light replacer"
	gender = MALE
	desc = "Автоматически меняет лампы в светильниках. Для пополнения запаса подойдут целые и разбитые лампы, осколки и листы стекла."

	icon = 'icons/obj/janitor.dmi'
	icon_state = "lightreplacer0"
	item_state = "lightreplacer"
	belt_icon = "light_replacer"
	w_class = WEIGHT_CLASS_SMALL
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	origin_tech = "magnets=3;engineering=4"
	force = 8
	toolbox_radial_menu_compatibility = TRUE

	var/max_uses = 20
	var/uses = 10
	// How much to increase per each glass?
	var/increment = 5
	// How much to take from the glass?
	var/decrement = 1
	var/charge = 1

	// Eating used bulbs gives us bulb shards
	var/bulb_shards = 0
	// when we get this many shards, we get a free bulb.
	var/shards_required = 4

	// It can replace lights at a distance?
	var/bluespace_toggle = FALSE

/obj/item/lightreplacer/get_ru_names()
	return alist(
		NOMINATIVE = "заменитель ламп",
		GENITIVE = "заменителя ламп",
		DATIVE = "заменителю ламп",
		ACCUSATIVE = "заменитель ламп",
		INSTRUMENTAL = "заменителем ламп",
		PREPOSITIONAL = "заменителе ламп",
	)

/obj/item/lightreplacer/examine(mob/user)
	. = ..()
	. += span_notice("[status_string()]")

/obj/item/lightreplacer/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/glass))
		add_fingerprint(user)
		var/obj/item/stack/sheet/glass/glass = I
		if(uses >= max_uses)
			to_chat(user, span_warning("Устройство уже заполнено."))
			return ATTACK_CHAIN_PROCEED
		if(!glass.use(decrement))
			to_chat(user, span_warning("Для пополнения не хватает листового стекла. Требуется: [decrement]."))
			return ATTACK_CHAIN_PROCEED
		AddUses(increment)
		to_chat(user, span_notice("Вы вставляете листовое стекло в устройство. Запас ламп: [uses]."))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/shard))
		add_fingerprint(user)
		if(uses >= max_uses)
			to_chat(user, span_warning("Устройство уже заполнено."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		AddUses(round(increment * 0.75))
		to_chat(user, span_notice("Вы вставляете осколок в устройство. Запас ламп: [uses]."))
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/light))
		add_fingerprint(user)
		var/obj/item/light/light = I
		if(uses >= max_uses)
			to_chat(user, span_warning("Устройство уже заполнено."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(light, src))
			return ..()
		to_chat(user, span_notice("Вы вставляете [light.declent_ru(ACCUSATIVE)] в устройство."))
		if(light.status == LIGHT_OK)
			AddUses(1)
		else
			AddShards(1, user)
		qdel(light)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(isstorage(I))
		add_fingerprint(user)
		var/obj/item/storage/storage = I
		var/found_lightbulbs = FALSE
		var/replaced_something = TRUE
		var/atom/user_drop_loc = user.drop_location()

		for(var/obj/item/light/light in storage.contents)
			found_lightbulbs = TRUE
			if(uses >= max_uses)
				break
			if(light.status == LIGHT_OK)
				light.remove_item_from_storage(user_drop_loc)
				light.do_pickup_animation(src)
				replaced_something = TRUE
				AddUses(1)
				qdel(light)
				continue
			if(light.status == LIGHT_BROKEN || light.status == LIGHT_BURNED)
				light.remove_item_from_storage(user_drop_loc)
				light.do_pickup_animation(src)
				replaced_something = TRUE
				AddShards(1, user)
				qdel(light)

		if(!found_lightbulbs)
			to_chat(user, span_warning("Внутри нет ламп."))
			return ATTACK_CHAIN_PROCEED

		if(!replaced_something && uses == max_uses)
			to_chat(user, span_warning("Устройство уже заполнено."))
			return ATTACK_CHAIN_PROCEED

		to_chat(user, span_notice("Вы перекладываете лампы из [storage.declent_ru(GENITIVE)] в устройство. [status_string()]"))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/lightreplacer/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	playsound(loc, SFX_SPARKS, 100, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	update_appearance(UPDATE_NAME|UPDATE_ICON_STATE)
	return TRUE

/obj/item/lightreplacer/update_name(updates = ALL)
	. = ..()
	if(obj_flags & EMAGGED)
		name = "shortcircuited [initial(name)]"
		set_ru_names_suffix(" (короткое замыкание)")
	else
		name = initial(name)
		ru_names = null

/obj/item/lightreplacer/update_icon_state()
	icon_state = "lightreplacer[obj_flags & EMAGGED]"

/obj/item/lightreplacer/attack_self(mob/user)
	for(var/obj/machinery/light/target in user.loc)
		ReplaceLight(target, user)
	to_chat(user, status_string())

/obj/item/lightreplacer/proc/status_string()
	return "Запас ламп: [uses]. Осколков стекла: [bulb_shards]."

/obj/item/lightreplacer/proc/Use(mob/user)
	playsound(loc, 'sound/machines/click.ogg', 50, TRUE)
	AddUses(-1)
	return 1

// Negative numbers will subtract
/obj/item/lightreplacer/proc/AddUses(amount = 1)
	uses = clamp(uses + amount, 0, max_uses)

/obj/item/lightreplacer/proc/AddShards(amount = 1, user)
	bulb_shards += amount
	var/new_bulbs = round(bulb_shards / shards_required)
	if(new_bulbs > 0)
		AddUses(new_bulbs)
	bulb_shards = bulb_shards % shards_required
	if(new_bulbs != 0)
		to_chat(user, span_notice("Устройство собирает из осколков новую лампу. Запас ламп: [uses]."))
		playsound(loc, 'sound/machines/ding.ogg', 50, TRUE)
	return new_bulbs

/obj/item/lightreplacer/proc/Charge(mob/user)
	charge += 1
	if(charge > 3)
		AddUses(1)
		charge = 1

/obj/item/lightreplacer/proc/ReplaceLight(obj/machinery/light/target, mob/living/U)
	if(target.status != LIGHT_OK)
		if(CanUse(U))
			if(!Use(U))
				return
			to_chat(U, span_notice("Вы заменяете лампу с помощью [declent_ru(GENITIVE)]."))

			if(target.status != LIGHT_EMPTY)
				AddShards(1, U)
				target.status = LIGHT_EMPTY
				target.update()

			var/obj/item/light/L2 = new target.light_type()

			target.status = L2.status
			target.switchcount = L2.switchcount
			target.rigged = obj_flags & EMAGGED
			target.brightness_range = L2.brightness_range
			target.brightness_power = L2.brightness_power
			target.brightness_color = L2.brightness_color
			target.on = target.has_power()
			target.update()
			qdel(L2)

			if(target.on && target.rigged)
				target.explode()
			return

		else
			to_chat(U, "Индикатор запаса ламп мигает красным.")
			return
	else
		to_chat(U, span_warning("В светильнике уже стоит исправная лампа!"))
		return

/obj/item/lightreplacer/proc/CanUse(mob/living/user)
	add_fingerprint(user)
	if(uses > 0)
		return 1
	else
		return 0

/obj/item/lightreplacer/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()
	if(!proximity_flag && !bluespace_toggle)
		return
	if(!isturf(target))
		return
	if(get_dist(src, target) >= (user.client.maxview() + 2)) // To prevent people from using it over cameras
		return

	var/used = FALSE
	for(var/atom/A in target)
		if(!CanUse(user))
			break
		used = TRUE
		if(istype(A, /obj/machinery/light))
			if(!proximity_flag)  // only beams if at a distance
				user.Beam(A, icon_state = "rped_upgrade", icon = 'icons/effects/effects.dmi', time = 5)
				playsound(src, 'sound/items/pshoom.ogg', 40, TRUE)
			ReplaceLight(A, user)

	if(!used)
		to_chat(user, "Индикатор запаса ламп мигает красным.")

/obj/item/lightreplacer/cyborg

/obj/item/lightreplacer/bluespace
	name = "bluespace light replacer"
	desc = "Модифицированный заменитель устанавливает лампы на расстоянии. Для пополнения запаса подойдут целые и разбитые лампы, осколки и листы стекла."
	icon_state = "lightreplacer_blue0"
	bluespace_toggle = TRUE
	obj_flags = parent_type::obj_flags|NO_EMAG

/obj/item/lightreplacer/bluespace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс-заменитель ламп",
		GENITIVE = "блюспейс-заменителя ламп",
		DATIVE = "блюспейс-заменителю ламп",
		ACCUSATIVE = "блюспейс-заменитель ламп",
		INSTRUMENTAL = "блюспейс-заменителем ламп",
		PREPOSITIONAL = "блюспейс-заменителе ламп",
	)

/obj/item/lightreplacer/bluespace/update_icon_state()
	return
