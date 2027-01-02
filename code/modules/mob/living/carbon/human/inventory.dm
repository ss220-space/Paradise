/**
 * Determines if mob has and can use his hands like a human
 */
/mob/living/carbon/human/real_human_being()
	return TRUE

/mob/living/carbon/human/has_organ_for_slot(slot)
	switch(slot)
		if(ITEM_SLOT_BACKPACK, ITEM_SLOT_PDA, ITEM_SLOT_ID, ITEM_SLOT_ACCESSORY)
			return TRUE
		if(ITEM_SLOT_BACK, ITEM_SLOT_BELT, ITEM_SLOT_CLOTH_OUTER, ITEM_SLOT_CLOTH_INNER, ITEM_SLOT_POCKET_LEFT, ITEM_SLOT_POCKET_RIGHT, ITEM_SLOT_POCKETS, ITEM_SLOT_SUITSTORE, ITEM_SLOT_NECK)
			return get_organ(BODY_ZONE_CHEST)
		if(ITEM_SLOT_HEAD, ITEM_SLOT_MASK, ITEM_SLOT_EAR_LEFT, ITEM_SLOT_EAR_RIGHT, ITEM_SLOT_EARS, ITEM_SLOT_EYES)
			return get_organ(BODY_ZONE_HEAD)
		if(ITEM_SLOT_HANDS, ITEM_SLOT_GLOVES, ITEM_SLOT_HANDCUFFED)
			return num_hands >= 2
		if(ITEM_SLOT_FEET, ITEM_SLOT_LEGCUFFED)
			return num_legs >= 2
		if(ITEM_SLOT_HAND_LEFT)
			return get_organ(BODY_ZONE_PRECISE_L_HAND)
		if(ITEM_SLOT_HAND_RIGHT)
			return get_organ(BODY_ZONE_PRECISE_R_HAND)

/**
 * Handle stuff to update when a mob equips/unequips a glasses.
 */
/mob/living/carbon/human/wear_glasses_update(obj/item/clothing/glasses/our_glasses)
	if(!istype(our_glasses))
		update_worn_glasses()
		return
	if(our_glasses.tint || initial(our_glasses.tint))
		update_tint()
	if(our_glasses.prescription)
		update_nearsighted_effects()
	if(our_glasses.vision_flags || our_glasses.see_in_dark || our_glasses.invis_view || !isnull(our_glasses.lighting_alpha))
		update_sight()
		update_client_colour()
	if(our_glasses.flags_cover & GLASSESCOVERSEYES)
		update_misc_effects()
	update_worn_glasses()

/**
 * Handle stuff to update when a mob equips/unequips a mask.
 */
/mob/living/carbon/human/wear_mask_update(obj/item/clothing/mask, toggle_off)
	mask = mask || wear_mask
	if(!mask)
		return

	if(istype(mask) && mask.tint || initial(mask.tint))
		update_tint()

	if((mask.flags_inv & HIDE_ALL_HAIR) || \
		(initial(mask.flags_inv) & HIDE_ALL_HAIR))
		update_hair()	//rebuild hair
		update_fhair()
		update_head_accessory()

	if((mask.flags_inv & HIDEGLASSES) || \
		(mask.flags_inv_transparent & HIDEGLASSES) || \
		(initial(mask.flags_inv) & HIDEGLASSES) || \
		(initial(mask.flags_inv_transparent) & HIDEGLASSES))
		update_worn_glasses()

	if((mask.flags_inv & HIDEHEADSETS) || \
		(mask.flags_inv_transparent & HIDEHEADSETS) || \
		(initial(mask.flags_inv) & HIDEHEADSETS) || \
		(initial(mask.flags_inv_transparent) & HIDEHEADSETS))
		update_worn_ears()

	// Handle eyes shine
	if(mask.flags_cover & MASKCOVERSEYES)
		update_misc_effects()

	update_hud_set()
	update_worn_mask()

/**
 * Handles stuff to update when a mob equips/unequips a headgear.
 */
/mob/living/carbon/human/update_head(obj/item/clothing/head/check_item, forced = FALSE, toggle_off = FALSE)
	check_item = check_item || head
	if(!check_item)
		return

	if(forced || \
		(check_item.flags_inv & HIDE_ALL_HAIR) || \
		(initial(check_item.flags_inv) & HIDE_ALL_HAIR) || \
		(check_item.visor_flags_inv & HIDE_ALL_HAIR) || \
		(initial(check_item.visor_flags_inv) & HIDE_ALL_HAIR))
		update_hair()	//rebuild hair
		update_fhair()
		update_head_accessory()

	// Bandanas and paper hats go on the head but are not head clothing
	if(istype(check_item, /obj/item/clothing/head))
		var/obj/item/clothing/head/hat = check_item
		if(forced || hat.tint || initial(hat.tint))
			update_tint()

		if(forced || hat.vision_flags || hat.see_in_dark || !isnull(hat.lighting_alpha))
			update_sight()

	if(forced || \
		(check_item.flags_inv & HIDEHEADSETS) || \
		(check_item.flags_inv_transparent & HIDEHEADSETS) || \
		(check_item.visor_flags_inv & HIDEHEADSETS) || \
		(check_item.visor_flags_inv_transparent & HIDEHEADSETS) || \
		(initial(check_item.visor_flags_inv) & HIDEHEADSETS) || \
		(initial(check_item.visor_flags_inv_transparent) & HIDEHEADSETS) || \
		(initial(check_item.flags_inv) & HIDEHEADSETS) || \
		(initial(check_item.flags_inv_transparent) & HIDEHEADSETS))
		update_worn_ears()
	if(forced || \
		(check_item.flags_inv & HIDEMASK) || \
		(check_item.flags_inv_transparent & HIDEMASK) || \
		(check_item.visor_flags_inv & HIDEMASK) || \
		(check_item.visor_flags_inv_transparent & HIDEMASK) || \
		(initial(check_item.visor_flags_inv) & HIDEMASK) || \
		(initial(check_item.visor_flags_inv_transparent) & HIDEMASK) || \
		(initial(check_item.flags_inv) & HIDEMASK) || \
		(initial(check_item.flags_inv_transparent) & HIDEMASK))
		update_worn_mask()
	if(forced || \
		(check_item.flags_inv & HIDEGLASSES) || \
		(check_item.flags_inv_transparent & HIDEGLASSES) || \
		(check_item.visor_flags_inv & HIDEGLASSES) || \
		(check_item.visor_flags_inv_transparent & HIDEGLASSES) || \
		(initial(check_item.visor_flags_inv) & HIDEGLASSES) || \
		(initial(check_item.visor_flags_inv_transparent) & HIDEGLASSES) || \
		(initial(check_item.flags_inv) & HIDEGLASSES) || \
		(initial(check_item.flags_inv_transparent) & HIDEGLASSES) || \
		(istype(check_item, /obj/item/clothing/head) && check_item.glasses_under_hat))
		update_worn_glasses()

	// Handle eyes shine
	if(forced || \
		(check_item.flags_cover & HEADCOVERSEYES) || \
		(initial(check_item.flags_cover) & HEADCOVERSEYES) || \
		(isclothing(check_item) && ((check_item.visor_flags_cover & HEADCOVERSEYES) || (initial(check_item.visor_flags_cover) & HEADCOVERSEYES))))
		update_misc_effects()

	update_hud_set()
	update_worn_head()

/**
 * Handles stuff to update when a mob equips/unequips a suit.
 */
/mob/living/carbon/human/wear_suit_update(obj/item/clothing/suit)
	suit = suit || wear_suit
	if(!suit)
		return

	if((suit.flags_inv & HIDEJUMPSUIT) || \
		(suit.flags_inv_transparent & HIDEJUMPSUIT) || \
		(suit.visor_flags_inv & HIDEJUMPSUIT) || \
		(suit.visor_flags_inv_transparent & HIDEJUMPSUIT) || \
		(initial(suit.visor_flags_inv) & HIDEJUMPSUIT) || \
		(initial(suit.visor_flags_inv_transparent) & HIDEJUMPSUIT) || \
		(initial(suit.flags_inv) & HIDEJUMPSUIT) || \
		(initial(suit.flags_inv_transparent) & HIDEJUMPSUIT))
		update_worn_undersuit()

	if((suit.flags_inv & HIDESHOES) || \
		(suit.flags_inv_transparent & HIDESHOES) || \
		(suit.visor_flags_inv & HIDESHOES) || \
		(suit.visor_flags_inv_transparent & HIDESHOES) || \
		(initial(suit.visor_flags_inv) & HIDESHOES) || \
		(initial(suit.visor_flags_inv_transparent) & HIDESHOES) || \
		(initial(suit.flags_inv) & HIDESHOES) || \
		(initial(suit.flags_inv_transparent) & HIDESHOES))
		update_worn_shoes()

	if((suit.flags_inv & HIDEGLOVES) || \
		(suit.flags_inv_transparent & HIDEGLOVES) || \
		(suit.visor_flags_inv & HIDEGLOVES) || \
		(suit.visor_flags_inv_transparent & HIDEGLOVES) || \
		(initial(suit.visor_flags_inv) & HIDEGLOVES) || \
		(initial(suit.visor_flags_inv_transparent) & HIDEGLOVES) || \
		(initial(suit.flags_inv) & HIDEGLOVES) || \
		(initial(suit.flags_inv_transparent) & HIDEGLOVES))
		update_worn_gloves()

	update_worn_oversuit()

/mob/living/carbon/human/can_unEquip(obj/item/I, force = FALSE, disable_messages = TRUE, atom/newloc = null, no_move = FALSE, invdrop = TRUE, silent = TRUE)
	. = ..()
	var/obj/item/organ/O = I
	if(istype(O) && O.owner == src)
		return FALSE // keep a good grip on your heart

/mob/living/carbon/human/do_unEquip(obj/item/I, force = FALSE, atom/newloc, no_move = FALSE, invdrop = TRUE, silent = FALSE)
	. = ..() //See mob.dm for an explanation on this and some rage about people copypasting instead of calling ..() like they should.
	if(!. || !I)
		return .
	//if we actually unequipped an item, this is because we dont want to run this proc twice, once for carbons and once for humans
	var/not_handled = FALSE
	if(I == wear_suit)
		if(s_store && invdrop)
			drop_item_ground(s_store, force = TRUE) //It makes no sense for your suit storage to stay on you if you drop your suit.
		wear_suit = null
		if(!QDELETED(src))
			wear_suit_update(I)
			if(I.breakout_time) //when unequipping a straightjacket
				REMOVE_TRAIT(src, TRAIT_RESTRAINED, SUIT_TRAIT)

	else if(I == w_uniform)
		if(invdrop && !dna.species.nojumpsuit)
			if(r_store)
				drop_item_ground(r_store, force = TRUE) //Again, makes sense for pockets to drop.
			if(l_store)
				drop_item_ground(l_store, force = TRUE)
			if(wear_id)
				drop_item_ground(wear_id, force = TRUE)
			if(belt)
				drop_item_ground(belt, force = TRUE)
			if(wear_pda)
				drop_item_ground(wear_pda, force = TRUE)
		w_uniform = null
		if(!QDELETED(src))
			update_worn_undersuit()

	else if(I == gloves)
		gloves = null
		if(!QDELETED(src))
			update_worn_gloves()

	else if(I == neck)
		neck = null
		if(!QDELETED(src))
			update_worn_neck()

	else if(I == glasses)
		glasses = null
		if(!QDELETED(src))
			wear_glasses_update(I)

	else if(I == head)
		head = null
		if(!QDELETED(src))
			update_head(I, toggle_off = TRUE)

	else if(I == r_ear)
		r_ear = null
		if(invdrop && I.slot_flags_2 & ITEM_FLAG_TWOEARS)
			drop_item_ground(l_ear, silent = TRUE)
		if(!QDELETED(src))
			update_worn_ears()

	else if(I == l_ear)
		l_ear = null
		if(invdrop && I.slot_flags_2 & ITEM_FLAG_TWOEARS)
			drop_item_ground(r_ear, silent = TRUE)
		if(!QDELETED(src))
			update_worn_ears()

	else if(I == shoes)
		shoes = null
		if(!QDELETED(src))
			update_worn_shoes()

	else if(I == belt)
		belt = null
		if(!QDELETED(src))
			update_worn_belt()

	else if(I == wear_mask)
		wear_mask = null
		if(!QDELETED(src))
			wear_mask_update(I, toggle_off = TRUE)

	else if(I == wear_id)
		wear_id = null
		if(!QDELETED(src))
			update_hud_set()
			update_worn_id()

	else if(I == wear_pda)
		wear_pda = null
		if(!QDELETED(src))
			update_worn_pda()

	else if(I == r_store)
		r_store = null
		if(!QDELETED(src))
			update_pockets()

	else if(I == l_store)
		l_store = null
		if(!QDELETED(src))
			update_pockets()

	else if(I == s_store)
		s_store = null
		if(!QDELETED(src))
			update_suit_storage()

	else if(I == back)
		back = null
		if(!QDELETED(src))
			update_worn_back()

	else if(I == r_hand)
		r_hand = null
		if(!QDELETED(src))
			update_held_items()

	else if(I == l_hand)
		l_hand = null
		if(!QDELETED(src))
			update_held_items()
	else
		not_handled = TRUE

	if(not_handled)
		return .

	update_equipment_speed_mods()

/mob/living/carbon/human/can_equip(obj/item/I, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE, bypass_obscured = FALSE, bypass_incapacitated = FALSE)
	return dna.species.can_equip(I, slot, src, disable_warning, bypass_equip_delay_self, bypass_obscured, bypass_incapacitated)

/**
 * This is an UNSAFE proc. Use mob_can_equip() before calling this one! Or rather use equip_to_slot_if_possible().
 * Initial is used to indicate whether or not this is the initial equipment (job datums etc) or just a player doing it.
 */
/mob/living/carbon/human/equip_to_slot(obj/item/I, slot, initial)
	if(!slot)
		return
	if(!istype(I))
		return
	if(!has_organ_for_slot(slot))
		return

	if(get_slot_by_item(I))
		do_unEquip(I, invdrop = FALSE)

	if(I.pulledby)
		I.pulledby.stop_pulling()

	I.pixel_x = initial(I.pixel_x)
	I.pixel_y = initial(I.pixel_y)
	I.screen_loc = null
	if(client)
		client.screen -= I

	for(var/mob/dead/observer/observe as anything in inventory_observers)
		if(observe.client && observe.client.eye == src && observe.do_observe_target == src)
			observe.client.screen -= I
		else
			observe.handle_when_autoobserve_move()
			LAZYREMOVE(inventory_observers, observe)

	I.forceMove(src)
	I.layer = ABOVE_HUD_LAYER
	SET_PLANE_EXPLICIT(I, ABOVE_HUD_PLANE, src)

	var/not_handled = FALSE

	switch(slot)
		if(ITEM_SLOT_BACK)
			back = I
			update_worn_back()

		if(ITEM_SLOT_MASK)
			wear_mask = I
			wear_mask_update(I, toggle_off = FALSE)

		if(ITEM_SLOT_NECK)
			neck = I
			update_worn_neck()

		if(ITEM_SLOT_HANDCUFFED)
			set_handcuffed(I)

		if(ITEM_SLOT_LEGCUFFED)
			set_legcuffed(I)
			update_legcuffed_status()

		if(ITEM_SLOT_HAND_LEFT)
			. ||= put_in_l_hand(I)
			update_held_items()

		if(ITEM_SLOT_HAND_RIGHT)
			. ||= put_in_r_hand(I)
			update_held_items()

		if(ITEM_SLOT_BELT)
			belt = I
			update_worn_belt()

		if(ITEM_SLOT_ID)
			wear_id = I
			if(length(hud_list))
				update_hud_set()
			update_worn_id()

		if(ITEM_SLOT_PDA)
			wear_pda = I
			update_worn_pda()

		if(ITEM_SLOT_EAR_LEFT)
			l_ear = I
			if(l_ear.slot_flags_2 & ITEM_FLAG_TWOEARS)
				I.make_offear(ITEM_SLOT_EAR_RIGHT, src)
			update_worn_ears()

		if(ITEM_SLOT_EAR_RIGHT)
			r_ear = I
			if(r_ear.slot_flags_2 & ITEM_FLAG_TWOEARS)
				I.make_offear(ITEM_SLOT_EAR_LEFT, src)
			update_worn_ears()

		if(ITEM_SLOT_EYES)
			glasses = I
			wear_glasses_update(I)

		if(ITEM_SLOT_GLOVES)
			gloves = I
			update_worn_gloves()

		if(ITEM_SLOT_HEAD)
			head = I
			update_head(I)

		if(ITEM_SLOT_FEET)
			shoes = I
			update_worn_shoes()

		if(ITEM_SLOT_CLOTH_OUTER)
			wear_suit = I
			wear_suit_update(I)
			if(I.breakout_time) //when equipping a straightjacket
				ADD_TRAIT(src, TRAIT_RESTRAINED, SUIT_TRAIT)

		if(ITEM_SLOT_CLOTH_INNER)
			w_uniform = I
			update_worn_undersuit()

		if(ITEM_SLOT_POCKET_LEFT)
			l_store = I
			update_pockets()

		if(ITEM_SLOT_POCKET_RIGHT)
			r_store = I
			update_pockets()

		if(ITEM_SLOT_SUITSTORE)
			s_store = I
			update_suit_storage()

		if(ITEM_SLOT_BACKPACK)
			if(isstorage(back))
				if(get_active_hand() == I)
					temporarily_remove_item_from_inventory(I)
				I.forceMove(back)
			else if(ismodcontrol(back))
				var/obj/item/mod/control/control = back
				I.forceMove(control.bag || drop_location())
			else
				I.item_flags &= ~IN_STORAGE
				I.forceMove(drop_location())

			I.item_flags |= IN_STORAGE

		if(ITEM_SLOT_ACCESSORY)
			var/obj/item/clothing/under/uniform = w_uniform
			uniform.attackby(I, src)

		else
			not_handled = TRUE
			to_chat(src, span_warning("You are trying to equip this item to an unsupported inventory slot. Report this to a coder!"))
	//Item has been handled at this point and equipped callback can be safely called
	//We cannot call it for items that have not been handled as they are not yet correctly
	//in a slot (handled further down inheritance chain, probably living/carbon/human/equip_to_slot
	if(!not_handled && !(slot & ITEM_SLOT_HANDS)) // put in hands calls equipped on its own, annoyingly
		return has_equipped(I, slot, initial)

/mob/living/carbon/has_equipped(obj/item/item, slot, initial = FALSE)
	. = ..()
	if(!.)
		return

	hud_used?.update_locked_slots()
	if(!(slot & item.slot_flags)) // Things below only update if slotted in (ie: not held)
		return
	add_item_coverage(item)


/mob/living/carbon/has_unequipped(obj/item/item)
	. = ..()
	if(!.)
		return

	hud_used?.update_locked_slots()
	remove_item_coverage(item)

/**
 * Returns the item currently in the slot
 */
/mob/living/carbon/human/get_item_by_slot(slot_flag)
	switch(slot_flag)
		if(ITEM_SLOT_BACK)
			return back
		if(ITEM_SLOT_MASK)
			return wear_mask
		if(ITEM_SLOT_NECK)
			return neck
		if(ITEM_SLOT_HANDCUFFED)
			return handcuffed
		if(ITEM_SLOT_LEGCUFFED)
			return legcuffed
		if(ITEM_SLOT_HAND_LEFT)
			return l_hand
		if(ITEM_SLOT_HAND_RIGHT)
			return r_hand
		if(ITEM_SLOT_BELT)
			return belt
		if(ITEM_SLOT_ID)
			return wear_id
		if(ITEM_SLOT_PDA)
			return wear_pda
		if(ITEM_SLOT_EAR_LEFT)
			return l_ear
		if(ITEM_SLOT_EAR_RIGHT)
			return r_ear
		if(ITEM_SLOT_EYES)
			return glasses
		if(ITEM_SLOT_GLOVES)
			return gloves
		if(ITEM_SLOT_HEAD)
			return head
		if(ITEM_SLOT_FEET)
			return shoes
		if(ITEM_SLOT_CLOTH_OUTER)
			return wear_suit
		if(ITEM_SLOT_CLOTH_INNER)
			return w_uniform
		if(ITEM_SLOT_POCKET_LEFT)
			return l_store
		if(ITEM_SLOT_POCKET_RIGHT)
			return r_store
		if(ITEM_SLOT_SUITSTORE)
			return s_store
	return null

/**
 * Returns the item current slot ID by passed item.
 * Returns `null` if slot is not found.
 */
/mob/living/carbon/human/get_slot_by_item(item)
	if(item == back)
		return ITEM_SLOT_BACK
	if(item == wear_mask)
		return ITEM_SLOT_MASK
	if(item == neck)
		return ITEM_SLOT_NECK
	if(item == handcuffed)
		return ITEM_SLOT_HANDCUFFED
	if(item == legcuffed)
		return ITEM_SLOT_LEGCUFFED
	if(item == l_hand)
		return ITEM_SLOT_HAND_LEFT
	if(item == r_hand)
		return ITEM_SLOT_HAND_RIGHT
	if(item == belt)
		return ITEM_SLOT_BELT
	if(item == wear_id)
		return ITEM_SLOT_ID
	if(item == wear_pda)
		return ITEM_SLOT_PDA
	if(item == l_ear)
		return ITEM_SLOT_EAR_LEFT
	if(item == r_ear)
		return ITEM_SLOT_EAR_RIGHT
	if(item == glasses)
		return ITEM_SLOT_EYES
	if(item == gloves)
		return ITEM_SLOT_GLOVES
	if(item == head)
		return ITEM_SLOT_HEAD
	if(item == shoes)
		return ITEM_SLOT_FEET
	if(item == wear_suit)
		return ITEM_SLOT_CLOTH_OUTER
	if(item == w_uniform)
		return ITEM_SLOT_CLOTH_INNER
	if(item == l_store)
		return ITEM_SLOT_POCKET_LEFT
	if(item == r_store)
		return ITEM_SLOT_POCKET_RIGHT
	if(item == s_store)
		return ITEM_SLOT_SUITSTORE
	return NONE

/mob/living/carbon/human/get_all_slots()
	. = get_head_slots() | get_body_slots()

/mob/living/carbon/human/proc/get_body_slots()
	return list(
		l_hand,
		r_hand,
		back,
		s_store,
		handcuffed,
		legcuffed,
		wear_suit,
		gloves,
		shoes,
		belt,
		wear_id,
		wear_pda,
		l_store,
		r_store,
		w_uniform
		)

/mob/living/carbon/human/proc/get_head_slots()
	return list(
		head,
		wear_mask,
		glasses,
		r_ear,
		l_ear,
		)

/mob/living/carbon/human/proc/equipOutfit(outfit, visualsOnly = FALSE)
	var/datum/outfit/O = null

	if(ispath(outfit))
		O = new outfit
	else
		O = outfit
		if(!istype(O))
			return 0
	if(!O)
		return 0

	return O.equip(src, visualsOnly)

/mob/living/carbon/human/get_visible_items()
	var/list/visible_items = ..()
	var/obj/item/clothing/under/under = w_uniform

	if(istype(under) && length(under.accessories) && (under in visible_items))
		visible_items += under.accessories

	return visible_items

//delete all equipment without dropping anything
/mob/living/carbon/human/proc/delete_equipment()
	for(var/slot in get_all_slots())//order matters, dependant slots go first
		qdel(slot)

/**
 * Used to return a list of equipped items on a human mob; does not by default include held items, see include_flags
 *
 * Argument(s):
 * * Optional - include_flags, (see obj.flags.dm) describes which optional things to include or not (pockets, accessories, held items)
 */

/mob/living/carbon/human/get_equipped_items(include_flags = NONE)
	var/list/items = ..()
	if(!(include_flags & INCLUDE_POCKETS))
		items -= list(l_store, r_store, s_store)
	if((include_flags & INCLUDE_ACCESSORIES) && w_uniform)
		var/obj/item/clothing/under/worn_under = w_uniform
		items += worn_under.accessories
	return items

/mob/living/carbon/human/get_equipped_slots(include_pockets = FALSE, include_hands = FALSE)
	. = ..()
	if(belt)
		. |= ITEM_SLOT_BELT
	if(l_ear)
		. |= ITEM_SLOT_EAR_LEFT
	if(r_ear)
		. |= ITEM_SLOT_EAR_RIGHT
	if(glasses)
		. |= ITEM_SLOT_EYES
	if(gloves)
		. |= ITEM_SLOT_GLOVES
	if(neck)
		. |= ITEM_SLOT_NECK
	if(shoes)
		. |= ITEM_SLOT_FEET
	if(wear_id)
		. |= ITEM_SLOT_ID
	if(wear_pda)
		. |= ITEM_SLOT_PDA
	if(w_uniform)
		. |= ITEM_SLOT_CLOTH_INNER
	if(include_pockets)
		if(r_store)
			. |= ITEM_SLOT_POCKET_RIGHT
		if(l_store)
			. |= ITEM_SLOT_POCKET_LEFT
		if(s_store)
			. |= ITEM_SLOT_SUITSTORE

/mob/living/carbon/human/equipped_speed_mods()
	. = ..()
	for(var/obj/item/thing as anything in get_equipped_items())
		if(!(thing.item_flags & IGNORE_SLOWDOWN))
			. += thing.slowdown

/// Returns if the carbon is wearing shock proof gloves
/mob/living/carbon/human/proc/wearing_shock_proof_gloves()
	return gloves?.siemens_coefficient == 0

/// take the most recent item out of a slot or place held item in a slot
/mob/living/carbon/human/proc/smart_equip_targeted(slot_type = ITEM_SLOT_BELT, slot_item_name = "пояс")
	if(incapacitated)
		return
	var/obj/item/thing = get_active_hand()
	var/obj/item/equipped_item = get_item_by_slot(slot_type)

	if(!equipped_item) // We also let you equip an item like this
		if(!thing)
			balloon_alert(src, "отсутствует [slot_item_name]")
			return
		if(equip_to_slot_if_possible(thing, slot_type))
			update_held_items()
		return

	var/obj/item/storage/storage
	if(isstorage(equipped_item))
		storage = equipped_item

	if(!storage)
		if(!thing)
			equipped_item.attack_hand(src)
		else
			balloon_alert(src, "[slot_item_name] занят")
		return

	if(thing)
		if(storage.can_be_inserted(thing))
			storage.handle_item_insertion(thing)
		return

	if(!length(storage.contents))
		balloon_alert(src, "[slot_item_name] пуст")
		return

	var/obj/item/stored = storage.contents[length(storage.contents)]
	if(!stored || stored.on_found(src))
		return
	stored.attack_hand(src) // take out thing from item in storage slot

/// Adds the passed item's coverage to the mob's coverage related flags
/mob/living/carbon/proc/add_item_coverage(obj/item/item)
	var/pre_coverage = obscured_slots
	obscured_slots |= item.flags_inv
	covered_slots |= item.flags_inv /*| item.transparent_protection*/
	if(pre_coverage != obscured_slots)
		item_coverage_changed(obscured_slots & ~pre_coverage, pre_coverage & ~obscured_slots)

/// Removes the passed item's coverage from the mob's coverage related flags
/mob/living/carbon/proc/remove_item_coverage(obj/item/item)
	refresh_obscured() // No way to remove a single item's coverage without recalculating everything

/mob/living/carbon/refresh_obscured()
	var/pre_coverage = obscured_slots

	obscured_slots = NONE
	covered_slots = NONE
	for(var/obj/item/other_equipped_item as anything in get_equipped_items())
		obscured_slots |= other_equipped_item.flags_inv
		covered_slots |= other_equipped_item.flags_inv /*| other_equipped_item.transparent_protection*/

	if(HAS_TRAIT(src, TRAIT_HUSK) /*|| HAS_TRAIT(src, TRAIT_INVISIBLE_MAN)*/)
		obscured_slots |= HIDEHAIR|HIDEFACIALHAIR

	if(pre_coverage != obscured_slots)
		item_coverage_changed(obscured_slots & ~pre_coverage, pre_coverage & ~obscured_slots)

/**
 * Called when a mob's obscured slots change
 *
 * Args
 * * added_slots - slots that were added to obscured_slots
 * * removed_slots - slots that were removed from obscured_slots
 */
/mob/living/carbon/proc/item_coverage_changed(added_slots, removed_slots)
	SEND_SIGNAL(src, COMSIG_CARBON_ITEM_COVERAGE_CHANGED, added_slots, removed_slots)
	update_clothing(hidden_slots_to_inventory_slots(added_slots|removed_slots))
	/*
	if((added_slots|removed_slots) & HIDESNOUT)
		synchronize_bodyshapes()
	*/
	if((added_slots|removed_slots) & (HIDEHAIR|HIDEFACIALHAIR))
		update_hair()
	/*
	if((added_slots|removed_slots) & HIDEEYES)
		update_eyes()
	*/
	// HIDEJUMPSUIT is for digitigrade legs, HIDEEARS is for lizard frills, HIDEHAIR is for felinid ears and lizard horns, the others should be obvious
	// future todo; we should collect a list of all bodypart overlays and what conceals/reveals them dynamically, rather than hardcoding this
	if((added_slots|removed_slots) & (HIDEJUMPSUIT|HIDEHAIR|HIDETAIL))
		update_body()


/mob/living/carbon/human/toggle_internals(obj/item/tank, is_external = FALSE)
	// Just close the tank if it's the one the mob already has open.
	var/obj/item/existing_tank = is_external ? external : internal
	if(tank == existing_tank)
		return toggle_close_internals(is_external)

	// Use breathing tube regardless of mask.
	if(can_breathe_tube())
		return toggle_open_internals(tank, is_external)

	// Use mask in absence of tube.
	if(can_breathe_mask())
		return toggle_open_internals(tank, is_external)
	// We have a valid mask but it's pulled down
	else if(isclothing(wear_mask))
		var/obj/item/clothing/mask = wear_mask
		if(mask.up && (mask.visor_flags & MASKINTERNALS) && !(mask.clothing_flags & INTERNALS_ADJUST_EXEMPT) && mask.adjust_visor(src))
			return toggle_open_internals(tank, is_external)

	// Use helmet in absence of tube or valid mask.
	if(can_breathe_helmet())
		return toggle_open_internals(tank, is_external)
	// We have a valid helmet but its visor is up
	else if(isclothing(head))
		var/obj/item/clothing/helmet = head
		if(helmet.up && (helmet.visor_flags & HEADINTERNALS) && !(helmet.clothing_flags & INTERNALS_ADJUST_EXEMPT) && helmet.adjust_visor(src))
			return toggle_open_internals(tank, is_external)

	// Notify user of missing valid breathing apparatus.
	if(wear_mask)
		// Invalid mask
		to_chat(src, span_warning("[DECLENT_RU_CAP(wear_mask, NOMINATIVE)] не совместима с [tank.declent_ru(INSTRUMENTAL)]!"))
	else if(head)
		// Invalid headgear
		to_chat(src, span_warning("[DECLENT_RU_CAP(head, NOMINATIVE)] не герметична! Вам нужна маска!"))
	else
		// Not wearing any breathing apparatus.
		to_chat(src, span_warning("Вам нужна маска!"))

/// Returns TRUE if the tank successfully toggles open/closed. Opens the tank only if a breathing apparatus is found.
/mob/living/carbon/human/toggle_externals(obj/item/tank)
	return toggle_internals(tank, TRUE)

/// Returns the helmet if an air tank compatible helmet is equipped.
/mob/living/carbon/human/proc/can_breathe_helmet()
	if(astype(head, /obj/item/clothing)?.clothing_flags & HEADINTERNALS)
		return head

/// Returns the mask if an air tank compatible mask is equipped.
/mob/living/carbon/human/proc/can_breathe_mask()
	if(astype(wear_mask, /obj/item/clothing)?.clothing_flags & MASKINTERNALS)
		return wear_mask

/// Returns the object that allows us to breathe internals - tube implant, mask or helmet
/mob/living/carbon/human/can_breathe_internals()
	return can_breathe_tube() || can_breathe_mask() || can_breathe_helmet()

