/obj/item/twohanded/rcl
	name = "rapid cable layer (RCL)"
	desc = "Устройство для быстрой прокладки кабеля. По бокам у него есть винты — их можно открутить, чтобы снять катушку."
	icon = 'icons/obj/tools.dmi'
	icon_state = "rcl-0"
	item_state = "rcl-0"
	force = 5 //Plastic is soft
	throwforce = 5
	throw_speed = 1
	origin_tech = "engineering=4;materials=2"
	var/max_amount = 90
	var/active = FALSE
	var/obj/item/stack/cable_coil/loaded = null

/obj/item/twohanded/rcl/get_ru_names()
	 return alist(
		NOMINATIVE = "катушка для кабеля",
		GENITIVE = "катушки для кабеля",
		DATIVE = "катушке для кабеля",
		ACCUSATIVE = "катушку для кабеля",
		INSTRUMENTAL = "катушкой для кабеля",
		PREPOSITIONAL = "катушке для кабеля",
	)

/obj/item/twohanded/rcl/attackby(obj/item/I, mob/user, params)
	if(iscoil(I))
		add_fingerprint(user)
		var/obj/item/stack/cable_coil/coil = I
		if(!loaded)
			if(!user.drop_transfer_item_to_loc(coil, src))
				return ..()
			loaded = coil
			loaded.max_amount = max_amount //We store a lot.
			update_icon(UPDATE_ICON_STATE)
			to_chat(user, span_notice("You add the cables to the [src]. It now contains [loaded.amount]."))
			return ATTACK_CHAIN_BLOCKED_ALL
		if(loaded.amount >= max_amount)
			to_chat(user, span_warning("The [name]'s cable storage is full."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("You load some cable into [src]."))
		var/amount = min(loaded.amount + coil.amount, max_amount)
		coil.use(amount - loaded.amount)
		loaded.amount = amount
		update_icon(UPDATE_ICON_STATE)
		to_chat(user, span_notice("You add the cables to the [src]. It now contains [loaded.amount]."))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/twohanded/rcl/screwdriver_act(mob/user, obj/item/I)
	if(!loaded)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	to_chat(user, span_notice("You loosen the securing screws on the side, allowing you to lower the guiding edge and retrieve the wires."))
	while(loaded.amount > 30) //There are only two kinds of situations: "nodiff" (60,90), or "diff" (31-59, 61-89)
		var/diff = loaded.amount % 30
		if(diff)
			loaded.use(diff)
			new /obj/item/stack/cable_coil(user.loc, diff)
		else
			loaded.use(30)
			new /obj/item/stack/cable_coil(user.loc, 30)
	loaded.max_amount = initial(loaded.max_amount)
	loaded.forceMove(user.loc)
	user.put_in_hands(loaded)
	loaded = null
	update_icon(UPDATE_ICON_STATE)

/obj/item/twohanded/rcl/examine(mob/user)
	. = ..()
	if(loaded)
		. += span_notice("It contains [loaded.amount]/[max_amount] cables.")

/obj/item/twohanded/rcl/Destroy()
	QDEL_NULL(loaded)
	active = 0
	return ..()

/obj/item/twohanded/rcl/update_icon_state()
	if(!loaded)
		icon_state = "rcl-0"
		item_state = "rcl-0"
		return
	switch(loaded.amount)
		if(61 to INFINITY)
			icon_state = "rcl-30"
			item_state = "rcl"
		if(31 to 60)
			icon_state = "rcl-20"
			item_state = "rcl"
		if(1 to 30)
			icon_state = "rcl-10"
			item_state = "rcl"
		else
			icon_state = "rcl-0"
			item_state = "rcl-0"

/obj/item/twohanded/rcl/proc/is_empty(mob/user, loud = TRUE)
	update_icon(UPDATE_ICON_STATE)
	if(!loaded || !loaded.amount)
		if(loud)
			to_chat(user, span_notice("The last of the cables unreel from [src]."))
		if(loaded)
			qdel(loaded)
			loaded = null
		user.mode()
		active = wielded
		return TRUE
	return FALSE

/obj/item/twohanded/rcl/equipped(mob/user, slot, initial)
	. = ..()
	RegisterSignal(user, COMSIG_MOB_CLIENT_MOVED, PROC_REF(on_mob_move), override = TRUE)

/obj/item/twohanded/rcl/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	active = FALSE
	UnregisterSignal(user, COMSIG_MOB_CLIENT_MOVED)

/obj/item/twohanded/rcl/attack_self(mob/user)
	..()
	active = wielded

/obj/item/twohanded/rcl/on_mob_move(mob/user, dir)
	if(active)
		trigger(user)

/obj/item/twohanded/rcl/proc/trigger(mob/user)
	if(is_empty(user, FALSE))
		to_chat(user, span_warning("\The [src] is empty!"))
		return
	loaded.place_turf(get_turf(loc), user)
	is_empty(user) //If we've run out, display message

/obj/item/twohanded/rcl/pre_loaded/Initialize(mapload)
	. = ..()
	loaded = new()
	loaded.max_amount = max_amount
	loaded.amount = max_amount
	update_icon(UPDATE_ICON_STATE)
