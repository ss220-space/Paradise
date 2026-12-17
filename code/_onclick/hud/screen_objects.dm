/**
 * Screen objects
 * Todo: improve/re-implement
 *
 * Screen objects are only used for the hud and should not appear anywhere "in-game".
 * They are used with the client/screen list and the screen_loc var.
 * For more information, see the byond documentation on the screen_loc and screen vars.
 */
/atom/movable/screen
	name = ""
	icon = 'icons/mob/screen_gen.dmi'
	layer = HUD_LAYER
	// NOTE: screen objects do NOT change their plane to match the z layer of their owner
	// You shouldn't need this, but if you ever do and it's widespread, reconsider what you're doing.
	plane = HUD_PLANE
	appearance_flags = APPEARANCE_UI
	interaction_flags_atom = parent_type::interaction_flags_atom | INTERACT_ATOM_MOUSEDROP_IGNORE_CHECKS
	flags = NO_SCREENTIPS
	/// A reference to the object in the slot. Grabs or items, generally, but any datum will do.
	var/datum/weakref/master_ref = null
	VAR_PRIVATE/datum/hud/hud = null
	/**
	 * Map name assigned to this object.
	 * Automatically set by /client/proc/add_obj_to_map.
	 */
	var/assigned_map
	/**
	 * Mark this object as garbage-collectible after you clean the map
	 * it was registered on.
	 *
	 * This could probably be changed to be a proc, for conditional removal.
	 * But for now, this works.
	 */
	var/del_on_map_removal = TRUE
	/// If FALSE, this will not be cleared when calling /client/clear_screen()
	var/clear_with_screen = TRUE
	/// If TRUE, clicking the screen element will fall through and perform a default "Click" call
	/// Obviously this requires your Click override, if any, to call parent on their own.
	/// This is set to FALSE to default to dissade you from doing this.
	/// Generally we don't want default Click stuff, which results in bugs like using Telekinesis on a screen element
	/// or trying to point your gun at your screen.
	var/default_click = FALSE

/atom/movable/screen/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	if(isnull(hud_owner)) //some screens set their hud owners on /new, this prevents overriding them with null post atoms init
		return
	set_new_hud(hud_owner)

/atom/movable/screen/Destroy()
	master_ref = null
	hud = null
	return ..()

/atom/movable/screen/Click(location, control, params)
	if(flags & INITIALIZED)
		SEND_SIGNAL(src, COMSIG_SCREEN_ELEMENT_CLICK, location, control, params, usr)

	if(default_click)
		return ..()

/// Screen elements are always on top of the players screen and don't move so yes they are adjacent
/atom/movable/screen/Adjacent(atom/neighbor, atom/target, atom/movable/mover)
	return TRUE

/atom/movable/screen/examine(mob/user)
	return list()

/atom/movable/screen/orbit()
	return

/atom/movable/screen/proc/component_click(atom/movable/screen/component_button/component, params)
	return

///setter used to set our new hud
/atom/movable/screen/proc/set_new_hud(datum/hud/hud_owner)
	if(hud)
		UnregisterSignal(hud, COMSIG_QDELETING)
	if(isnull(hud_owner))
		hud = null
		return
	hud = hud_owner
	RegisterSignal(hud, COMSIG_QDELETING, PROC_REF(on_hud_delete))

/atom/movable/screen/proc/on_hud_delete(datum/source)
	SIGNAL_HANDLER

	set_new_hud(hud_owner = null)

/atom/movable/screen/text
	icon = null
	icon_state = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	screen_loc = "CENTER-7,CENTER-7"
	maptext_height = 480
	maptext_width = 480

/atom/movable/screen/close
	name = "close"
	layer = ABOVE_HUD_LAYER
	plane = ABOVE_HUD_PLANE
	icon_state = "backpack_close"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/close/Initialize(mapload, datum/hud/hud_owner, new_master)
	. = ..()
	master_ref = WEAKREF(new_master)

/atom/movable/screen/close/Click()
	var/obj/item/storage/storage = master_ref?.resolve()
	if(istype(storage))
		storage.close(usr)
		return TRUE
	var/datum/storage/datum_storage = master_ref?.resolve()
	if(istype(datum_storage))
		datum_storage.hide_contents(usr)
		return TRUE

/atom/movable/screen/drop
	name = "accurate drop"
	icon_state = "act_drop"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/drop/Click()
	if(usr.stat == CONSCIOUS)
		usr.drop_from_active_hand()

/atom/movable/screen/act_intent
	name = "intent"
	icon_state = "help"
	screen_loc = ui_acti
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/act_intent/Click(location, control, params)
	if(is_advanced_user(usr))
		var/list/modifiers = params2list(params)
		var/_x = text2num(LAZYACCESS(modifiers, ICON_X))
		var/_y = text2num(LAZYACCESS(modifiers, ICON_Y))
		if(_x <= 16 && _y <= 16)
			usr.a_intent_change(INTENT_HARM)
		else if(_x <= 16 && _y >= 17)
			usr.a_intent_change(INTENT_HELP)
		else if(_x >= 17 && _y <= 16)
			usr.a_intent_change(INTENT_GRAB)
		else if(_x >= 17 && _y >= 17)
			usr.a_intent_change(INTENT_DISARM)
	else
		usr.a_intent_change("right")

/// Proc used to check if we swap intents based on click location
/atom/movable/screen/act_intent/proc/is_advanced_user(mob/user)
	if(ishuman(usr) || isdevil(usr)) // someone should probably draw separate intents for devils
		return TRUE
	return FALSE

/// Separate act_intent for swarmers
/atom/movable/screen/act_intent/swarmer
	icon = 'icons/mob/screen_swarmer.dmi'
	screen_loc = ui_zonesel

/// Swarmers have the same kind of intents humans do
/atom/movable/screen/act_intent/swarmer/is_advanced_user(mob/user)
	if(isswarmer(user))
		return TRUE
	return FALSE

/atom/movable/screen/act_intent/alien
	icon = 'icons/mob/screen_alien.dmi'

/atom/movable/screen/act_intent/robot
	icon = 'icons/mob/screen_robot.dmi'

/atom/movable/screen/act_intent/robot/AI
	screen_loc = "SOUTH+1:6,EAST-1:32"

/atom/movable/screen/mov_intent
	name = "run/walk toggle"
	icon_state = "running"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/mov_intent/update_icon_state()
	if(hud?.mymob)
		icon_state = (hud.mymob.m_intent == MOVE_INTENT_RUN) ? "running" : "walking"
	else
		icon_state = initial(icon_state)

/atom/movable/screen/act_intent/simple_animal
	icon = 'icons/mob/screen_simplemob.dmi'

/atom/movable/screen/act_intent/guardian
	icon = 'icons/mob/guardian.dmi'

/atom/movable/screen/mov_intent/Click()
	usr.toggle_move_intent()

/atom/movable/screen/pull
	name = "stop pulling"
	icon_state = "pull"
	base_icon_state = "pull"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/pull/Click()
	if(isobserver(usr))
		return
	usr.stop_pulling()

/atom/movable/screen/pull/update_icon_state()
	icon_state = "[base_icon_state][hud?.mymob?.pulling ? "" : "0"]"

/atom/movable/screen/resist
	name = "resist"
	icon = 'icons/mob/screen_midnight.dmi'
	icon_state = "act_resist"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/resist/Click()
	if(isliving(usr))
		var/mob/living/L = usr
		L.resist()

/atom/movable/screen/throw_catch
	name = "throw/catch"
	icon = 'icons/mob/screen_midnight.dmi'
	icon_state = "act_throw_off"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/throw_catch/Click()
	if(iscarbon(usr))
		var/mob/living/carbon/C = usr
		C.toggle_throw_mode()

/atom/movable/screen/storage
	name = "storage"

/atom/movable/screen/storage/Initialize(mapload, datum/hud/hud_owner, new_master)
	. = ..()
	master_ref = WEAKREF(new_master)

/atom/movable/screen/storage/Click(location, control, params)
	if(world.time <= usr.next_move)
		return TRUE

	if(INCAPACITATED_IGNORING(usr, INCAPABLE_RESTRAINTS|INCAPABLE_GRAB))
		return TRUE

	if(ismecha(usr.loc)) // stops inventory actions in a mech
		return TRUE

	if(is_ventcrawling(usr)) // stops inventory actions in vents
		return TRUE

	var/obj/item/inserted = usr.get_active_hand()

	var/obj/item/storage/storage_master = master_ref?.resolve()
	if(istype(storage_master) && inserted)
		storage_master.attempt_insert(inserted)
		return TRUE

	var/datum/storage/datum_storage = master_ref?.resolve()
	if(!istype(datum_storage))
		return FALSE
	if(inserted)
		datum_storage.attempt_insert(inserted, usr)

	return TRUE

/atom/movable/screen/storage/mouse_drop_receive(obj/item/dropped, mob/user, params)
	var/datum/resolved = master_ref?.resolve()
	if(!user || !resolved || !istype(dropped) || INCAPACITATED_IGNORING(user, INCAPABLE_RESTRAINTS|INCAPABLE_GRAB) || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || ismecha(user.loc))
		return

	if(is_ventcrawling(user))
		return

	if(istype(resolved, /datum/storage))
		var/datum/storage/datum_storage = resolved
		var/atom/real_location = datum_storage.real_location
		if(dropped.loc == real_location) // If the item is already in the storage, move it to the end of the list
			if(real_location.contents[length(real_location.contents)] == dropped)
				return

			var/list/new_contents = real_location.contents.Copy()
			if(datum_storage.numerical_stacking)
				var/list/obj/item/to_append = list()
				for(var/obj/item/stored_item in real_location.contents)
					if(stored_item.type == dropped.type && stored_item.name == dropped.name)
						new_contents -= stored_item
						to_append += stored_item
				new_contents.Add(to_append)
			else
				new_contents -= dropped
				new_contents += dropped
			real_location.contents = new_contents

			if(user.active_storage == datum_storage)
				datum_storage.refresh_views()
		else // If it's not in the storage, try putting it inside
			datum_storage.attempt_insert(dropped, user)
		return

	if(!istype(resolved, /obj/item/storage))
		return

	var/obj/item/storage/storage = resolved
	if(dropped in storage.contents) // If the item is already in the storage, move them to the end of the list
		if(storage.contents[length(storage.contents)] == dropped) // No point moving them at the end if they're already there!
			return

		var/list/new_contents = storage.contents.Copy()
		if(storage.display_contents_with_number)
			// Basically move all occurences of dropped to the end of the list.
			var/list/obj/item/to_append = list()
			for(var/obj/item/stored_item in storage.contents)
				if(storage.can_items_stack(stored_item, dropped))
					new_contents -= stored_item
					to_append += stored_item

			new_contents.Add(to_append)
		else
			new_contents -= dropped
			new_contents += dropped // oof
		storage.contents = new_contents

		if(user.s_active == storage)
			storage.orient2hud(user)
			storage.show_to(user)
	else // If it's not in the storage, try putting it inside
		storage.attempt_insert(dropped)

/atom/movable/screen/storage/space_box
	screen_loc = "7,7 to 10,8"

/atom/movable/screen/storage/cell
	icon_state = "stored_continue"

/atom/movable/screen/storage/cell/mouse_drop_receive(atom/target, mob/living/user, params)
	var/datum/storage/storage = master_ref?.resolve()

	if (isnull(storage) || !istype(user) || storage != user.active_storage)
		return

	if(is_ventcrawling(user) || INCAPACITATED_IGNORING(user, INCAPABLE_RESTRAINTS|INCAPABLE_GRAB) || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || ismecha(user.loc))
		return

	if (target.loc != storage.real_location)
		return

	/// Due to items in storage ignoring transparency for click hitboxes, this only can happen if we drag onto a free cell - aka after all current contents
	storage.real_location.contents -= target
	storage.real_location.contents += target
	storage.refresh_views()

/atom/movable/screen/storage/corner
	icon_state = "storage_corner_topleft"

/atom/movable/screen/storage/corner/top_right
	icon_state = "storage_corner_topright"

/atom/movable/screen/storage/corner/bottom_left
	icon_state = "storage_corner_bottomleft"

/atom/movable/screen/storage/corner/bottom_right
	icon_state = "storage_corner_bottomright"

/atom/movable/screen/storage/rowjoin
	name = "storage"
	icon_state = "storage_rowjoin_left"
	alpha = 0

/atom/movable/screen/storage/rowjoin/right
	icon_state = "storage_rowjoin_right"


/atom/movable/screen/zone_sel
	name = "damage zone"
	icon_state = "zone_sel"
	screen_loc = ui_zonesel
	mouse_over_pointer = MOUSE_HAND_POINTER
	var/overlay_file = 'icons/mob/zone_sel.dmi'
	var/selecting = BODY_ZONE_CHEST
	var/list/hover_overlays_cache
	var/list/selecting_overlays_cache
	var/hovering

/atom/movable/screen/zone_sel/Initialize(mapload, datum/hud/hud_owner, icon, alpha, color)
	. = ..()
	hover_overlays_cache = list()
	selecting_overlays_cache = list()
	if(icon)
		src.icon = icon
	if(alpha)
		src.alpha = alpha
	if(color)
		src.color = color
	hud.mymob.zone_selected = selecting
	update_icon(UPDATE_OVERLAYS)

/atom/movable/screen/zone_sel/Destroy()
	QDEL_LIST_ASSOC_VAL(hover_overlays_cache)
	QDEL_LIST_ASSOC_VAL(selecting_overlays_cache)
	return ..()

/atom/movable/screen/zone_sel/Click(location, control, params)
	if(isobserver(usr))
		return FALSE

	var/list/modifiers = params2list(params)
	var/icon_x = text2num(LAZYACCESS(modifiers, ICON_X))
	var/icon_y = text2num(LAZYACCESS(modifiers, ICON_Y))
	var/choice = get_zone_at(icon_x, icon_y)
	if(!choice)
		return TRUE

	if(LAZYACCESS(modifiers, ALT_CLICK))
		click_alt(usr, choice)
		return

	return set_selected_zone(choice)

/atom/movable/screen/zone_sel/click_alt(mob/user, choice)

	if(user.next_click > world.time || user.next_move > world.time)
		return CLICK_ACTION_BLOCKING
	user.changeNext_click(1)

	var/obj/item/holding_item = user.get_active_hand()
	var/old_selecting = selecting
	if(!istype(holding_item))
		return CLICK_ACTION_BLOCKING
	if(!set_selected_zone(choice, FALSE))
		return CLICK_ACTION_BLOCKING
	holding_item.melee_attack_chain(user, user)
	set_selected_zone(old_selecting, FALSE)
	return CLICK_ACTION_SUCCESS

/atom/movable/screen/zone_sel/MouseEntered(location, control, params)
	. = ..()
	MouseMove(location, control, params)

/atom/movable/screen/zone_sel/MouseMove(location, control, params)
	if(isobserver(usr))
		return

	var/list/modifiers = params2list(params)
	var/icon_x = text2num(LAZYACCESS(modifiers, ICON_X))
	var/icon_y = text2num(LAZYACCESS(modifiers, ICON_Y))
	var/choice = get_zone_at(icon_x, icon_y)

	if(!choice)
		cut_overlay(hover_overlays_cache[hovering])
		hovering = null
		return

	if(choice == hovering)
		return

	cut_overlay(hover_overlays_cache[hovering])
	hovering = choice

	var/mutable_appearance/hovering_olay = hover_overlays_cache[hovering]
	if(!hovering_olay)
		hovering_olay = mutable_appearance(overlay_file, "[hovering]", alpha = 128, appearance_flags = RESET_COLOR)
		hover_overlays_cache[hovering] = hovering_olay

	add_overlay(hovering_olay)

/atom/movable/screen/zone_sel/MouseExited(location, control, params)
	if(!isobserver(usr) && hovering)
		cut_overlay(hover_overlays_cache[hovering])
		hovering = null

/atom/movable/screen/zone_sel/proc/get_zone_at(icon_x, icon_y)
	switch(icon_y)
		if(1 to 3) //Feet
			switch(icon_x)
				if(10 to 15)
					return BODY_ZONE_PRECISE_R_FOOT
				if(17 to 22)
					return BODY_ZONE_PRECISE_L_FOOT
		if(4 to 9) //Legs
			switch(icon_x)
				if(10 to 15)
					return BODY_ZONE_R_LEG
				if(17 to 22)
					return BODY_ZONE_L_LEG
				if(23 to 29)
					return BODY_ZONE_TAIL
		if(10 to 13) //Hands,groin and wings
			switch(icon_x)
				if(8 to 11)
					return BODY_ZONE_PRECISE_R_HAND
				if(12 to 20)
					return BODY_ZONE_PRECISE_GROIN
				if(21 to 24)
					return BODY_ZONE_PRECISE_L_HAND
				if(3 to 7)
					return BODY_ZONE_WING
				if(25 to 28)
					return BODY_ZONE_WING
		if(14 to 22) //Chest and arms to shoulders and wings
			switch(icon_x)
				if(3 to 7)
					return BODY_ZONE_WING
				if(8 to 11)
					return BODY_ZONE_R_ARM
				if(12 to 20)
					return BODY_ZONE_CHEST
				if(21 to 24)
					return BODY_ZONE_L_ARM
				if(25 to 28)
					return BODY_ZONE_WING
		if(23 to 30)
			switch(icon_x)
				if(4 to 10)
					return BODY_ZONE_WING
				if(12 to 20)	//Head, but we need to check for eye or mouth
					switch(icon_y)
						if(23 to 24)
							if(icon_x in 15 to 17)
								return BODY_ZONE_PRECISE_MOUTH
						if(26) //Eyeline, eyes are on 15 and 17
							if(icon_x in 14 to 18)
								return BODY_ZONE_PRECISE_EYES
						if(25 to 27)
							if(icon_x in 15 to 17)
								return BODY_ZONE_PRECISE_EYES
					return BODY_ZONE_HEAD
				if(22 to 28)
					return BODY_ZONE_WING

/atom/movable/screen/zone_sel/proc/set_selected_zone(choice, update_overlay = TRUE)
	if(!hud || !hud.mymob)
		return FALSE

	if(isobserver(hud.mymob))
		return FALSE

	if(choice != selecting)
		selecting = choice
		hud.mymob.zone_selected = choice
		if(update_overlay)
			update_icon(UPDATE_OVERLAYS)
		SEND_SIGNAL(hud.mymob, COMSIG_MOB_SELECTED_ZONE_SET, choice)
	return TRUE

/atom/movable/screen/zone_sel/update_overlays()
	. = ..()
	var/mutable_appearance/selecting_olay = selecting_overlays_cache[selecting]
	if(!selecting_olay)
		selecting_olay = mutable_appearance(overlay_file, "[selecting]", appearance_flags = RESET_COLOR)
		selecting_overlays_cache[selecting] = selecting_olay
	. += selecting_olay

/atom/movable/screen/zone_sel/alien
	icon = 'icons/mob/screen_alien.dmi'
	overlay_file = 'icons/mob/screen_alien.dmi'

/atom/movable/screen/zone_sel/robot
	icon = 'icons/mob/screen_robot.dmi'

/atom/movable/screen/craft
	name = "crafting menu"
	icon = 'icons/mob/screen_midnight.dmi'
	icon_state = "craft"
	screen_loc = ui_crafting
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/craft/Click()
	if(isobserver(usr))
		return

	var/mob/living/M = usr
	M.OpenCraftingMenu()

/atom/movable/screen/language_menu
	name = "language menu"
	icon = 'icons/mob/screen_midnight.dmi'
	icon_state = "talk_wheel"
	screen_loc = ui_language_menu
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/language_menu/Click()
	var/mob/M = usr
	if(!istype(M))
		return
	M.check_languages()

/atom/movable/screen/area_creator
	name = "create new area"
	icon = 'icons/mob/screen_midnight.dmi'
	icon_state = "area_edit"
	screen_loc = ui_area_creator
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/area_creator/Click()
	if(usr.incapacitated || (isobserver(usr) && !usr.can_admin_interact()))
		return TRUE
	var/area/our_area = get_area(usr)
	if(!our_area.outdoors)
		to_chat(usr, span_warning("Здесь уже есть обозначенная зона."))
		return TRUE
	create_area(usr)

/atom/movable/screen/navigate
	name = "navigate menu"
	icon = 'icons/mob/screen_midnight.dmi'
	icon_state = "navigate"
	screen_loc = ui_navigate_menu
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/navigate/Click()
	if(!isliving(usr))
		return TRUE
	var/mob/living/navigator = usr
	navigator.navigate()

/atom/movable/screen/inventory
	/// The identifier for the slot. It has nothing to do with ID cards.
	var/slot_id
	/// The overlay when hovering over with an item in your hand
	var/image/object_overlay

/atom/movable/screen/inventory/MouseEntered(location, control, params)
	. = ..()
	add_overlays()

/atom/movable/screen/inventory/MouseExited(location, control, params)
	..()
	cut_overlay(object_overlay)
	QDEL_NULL(object_overlay)

/atom/movable/screen/inventory/proc/add_overlays()
	var/mob/user = hud?.mymob

	if(!user || !slot_id || (slot_id & ITEM_SLOT_HANDS))
		return

	var/obj/item/holding = user.get_active_hand()

	if(!holding || user.get_item_by_slot(slot_id))
		return

	var/image/item_overlay = image(holding)
	item_overlay.alpha = 92

	if(holding.mob_can_equip(user, slot_id, disable_warning = TRUE, bypass_equip_delay_self = TRUE, bypass_incapacitated = TRUE))
		item_overlay.color = COLOR_GREEN
	else
		item_overlay.color = COLOR_RED

	cut_overlay(object_overlay)
	object_overlay = item_overlay
	add_overlay(object_overlay)

/atom/movable/screen/inventory/Click(location, control, params)
	// At this point in client Click() code we have passed the 1/10 sec check and little else
	// We don't even know if it's a middle click
	if(world.time <= usr.next_move)
		return TRUE

	if(usr.incapacitated)
		return TRUE

	if(ismecha(usr.loc)) // stops inventory actions in a mech
		return TRUE

	if(is_ventcrawling(usr)) // stops inventory actions in vents
		return TRUE

	if(hud?.mymob && slot_id)
		var/obj/item/inv_item = hud.mymob.get_item_by_slot(slot_id)
		if(inv_item)
			return inv_item.Click(location, control, params)

	if(usr.attack_ui(slot_id, params))
		usr.update_held_items()

	return TRUE

/atom/movable/screen/inventory/mouse_drop_receive(obj/item/dropped, mob/user, params)
	if(!user || !istype(dropped) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || ismecha(user.loc) || is_ventcrawling(user))
		return

	if(isalien(user) && !dropped.allowed_for_alien())	// We need to do this here
		return

	if(!in_range(get_turf(dropped), get_turf(user)))
		return

	if(!hud?.mymob || !slot_id)
		return

	if(hud.mymob != user)
		return

	if(!(slot_id & ITEM_SLOT_HANDS))
		return

	if(dropped.loc != user && dropped.anchored)
		return

	if(!dropped.can_pickup(user))
		return

	if((slot_id == ITEM_SLOT_HAND_LEFT && !user.put_in_l_hand(dropped, ignore_anim = FALSE)) || \
		(slot_id == ITEM_SLOT_HAND_RIGHT && !user.put_in_r_hand(dropped, ignore_anim = FALSE)))
		return

	dropped.pickup(user)

/atom/movable/screen/inventory/hand
	//interaction_flags_atom = NONE //so dragging objects into hands icon don't skip adjacency & other checks
	/// Previous UI style, used by user. Requires to properly update user's active hand overlay.
	var/prev_ui_style
	/// Currently used overlay for active hand. It's icon switches with user's theme.
	var/mutable_appearance/active_overlay

#define HAND_OVERLAY_BLOCKED 1
#define HAND_OVERLAY_HANDCUFFED_LEFT 2
#define HAND_OVERLAY_HANDCUFFED_RIGHT 3
#define HAND_GRAB_PASSIVE 4
#define HAND_GRAB_AGGRESSIVE 5
#define HAND_GRAB_NECK 6
#define HAND_GRAB_KILL 7
#define HAND_GRAB_SUPPRESS_BLOODLOSS 8

/atom/movable/screen/inventory/hand/update_overlays()
	. = ..()

	if(!hud || !hud.mymob)
		return .

	var/mob/user = hud.mymob

	var/static/list/hand_overlays
	if(isnull(hand_overlays))
		hand_overlays = list(
			iconstate2appearance('icons/mob/screen_gen.dmi', "blocked"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "gabrielle"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "markus"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "grab_passive"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "grab_aggressive"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "grab_neck"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "grab_kill"),
			iconstate2appearance('icons/mob/screen_gen.dmi', "grab_bleed"),
		)

	if(!active_overlay)
		active_overlay = mutable_appearance(icon, "hand_active")
		prev_ui_style = user.client?.prefs?.UI_style
	else if(user.client?.prefs && user.client.prefs.UI_style != prev_ui_style)
		active_overlay.icon = ui_style2icon(user.client.prefs.UI_style)
		prev_ui_style = user.client.prefs.UI_style

	var/hand_blocked = FALSE
	var/left_hand = (slot_id == ITEM_SLOT_HAND_LEFT)
	if(iscarbon(user))
		var/mob/living/carbon/carbon_user = user
		var/obj/item/organ/external/limb = user.get_organ(left_hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
		if(!isalien(carbon_user) && !isdevil(carbon_user) && (!limb || !limb.is_usable()))
			hand_blocked = TRUE
			. += hand_overlays[HAND_OVERLAY_BLOCKED]

		else if(carbon_user.handcuffed)
			hand_blocked = TRUE
			. += left_hand ? hand_overlays[HAND_OVERLAY_HANDCUFFED_LEFT] : hand_overlays[HAND_OVERLAY_HANDCUFFED_RIGHT]

	if(!hand_blocked && user.pulling && isliving(user))
		var/mob/living/grabber = user
		if(!isnull(grabber.pull_hand) && grabber.pull_hand != PULL_WITHOUT_HANDS)
			var/grab_overlay
			switch(grabber.grab_state)
				if(GRAB_PASSIVE)
					grab_overlay = hand_overlays[HAND_GRAB_PASSIVE]
				if(GRAB_AGGRESSIVE)
					grab_overlay = hand_overlays[HAND_GRAB_AGGRESSIVE]
				if(GRAB_NECK)
					grab_overlay = hand_overlays[HAND_GRAB_NECK]
				if(GRAB_KILL)
					grab_overlay = hand_overlays[HAND_GRAB_KILL]

			if((left_hand && grabber.pull_hand == PULL_HAND_LEFT) || (!left_hand && grabber.pull_hand == PULL_HAND_RIGHT))
				. += grab_overlay
	else if(!hand_blocked && isliving(user))
		var/mob/living/grabber = user
		var/suppress_target_bodypart = left_hand ? grabber.left_hand_bleed_suppress_lib : grabber.right_hand_bleed_suppress_lib

		if(suppress_target_bodypart)
			. += hand_overlays[HAND_GRAB_SUPPRESS_BLOODLOSS]

	if((left_hand && user.hand == ACTIVE_HAND_LEFT) || (!left_hand && user.hand == ACTIVE_HAND_RIGHT))
		. += active_overlay

#undef HAND_OVERLAY_BLOCKED
#undef HAND_OVERLAY_HANDCUFFED_LEFT
#undef HAND_OVERLAY_HANDCUFFED_RIGHT
#undef HAND_GRAB_PASSIVE
#undef HAND_GRAB_AGGRESSIVE
#undef HAND_GRAB_NECK
#undef HAND_GRAB_KILL
#undef HAND_GRAB_SUPPRESS_BLOODLOSS

/atom/movable/screen/inventory/hand/Click(location, control, params)
	// At this point in client Click() code we have passed the 1/10 sec check and little else
	// We don't even know if it's a middle click
	var/mob/user = hud?.mymob
	if(usr != user)
		return TRUE

	if(world.time <= user.next_move)
		return TRUE

	if(user.incapacitated)
		return TRUE

	if(ismecha(user.loc)) // stops inventory actions in a mech
		return TRUE

	if(is_ventcrawling(user)) // stops inventory actions in vents
		return TRUE

	switch(slot_id)
		if(ITEM_SLOT_HAND_RIGHT)
			user.activate_hand(ACTIVE_HAND_RIGHT)
		if(ITEM_SLOT_HAND_LEFT)
			user.activate_hand(ACTIVE_HAND_LEFT)
	return TRUE

/atom/movable/screen/swap_hand
	name = "swap hand"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/swap_hand/Click()
	// At this point in client Click() code we have passed the 1/10 sec check and little else
	// We don't even know if it's a middle click
	if(world.time <= usr.next_move)
		return TRUE

	if(usr.incapacitated)
		return TRUE

	if(ismob(usr))
		var/mob/user = usr
		user.swap_hand()
	return TRUE

/atom/movable/screen/healths
	name = "health"
	icon_state = "health0"
	screen_loc = ui_health

/atom/movable/screen/stamina_bar
	name = "stamina"
	icon_state = "stamina0"
	screen_loc = ui_stamina

/atom/movable/screen/nutrition_bar
	name = "nutrition"
	icon = 'icons/hud/screen_hunger.dmi'
	icon_state = "default_full"
	screen_loc = ui_nutrition

/atom/movable/screen/healths/alien
	icon = 'icons/mob/screen_alien.dmi'
	screen_loc = ui_alien_health

/atom/movable/screen/healths/blob
	name = "blob health"
	icon_state = "block"
	screen_loc = ui_internal
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/healths/blob/overmind
	name = "overmind health"
	icon = 'icons/hud/blob.dmi'
	icon_state = "corehealth"
	screen_loc = ui_blobbernaut_overmind_health

/atom/movable/screen/healths/bot
	icon = 'icons/mob/screen_bot.dmi'
	screen_loc = ui_borg_health

/atom/movable/screen/healths/robot
	icon = 'icons/mob/screen_robot.dmi'
	screen_loc = ui_borg_health

/atom/movable/screen/healths/corgi
	icon = 'icons/mob/screen_corgi.dmi'

/atom/movable/screen/healths/slime
	icon = 'icons/mob/screen_slime.dmi'
	icon_state = "slime_health0"
	screen_loc = ui_slime_health
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/healths/guardian
	name = "summoner health"
	icon = 'icons/mob/guardian.dmi'
	icon_state = "base"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/healthdoll
	name = "health doll"
	icon_state = "healthdoll_DEAD"
	screen_loc = ui_healthdoll
	var/list/cached_healthdoll_overlays = list() // List of icon states (strings) for overlays

/atom/movable/screen/healthdoll/Click()
	if(ishuman(usr) && !usr.is_dead())
		var/mob/living/carbon/H = usr
		H.check_self_for_injuries()

/atom/movable/screen/healthdoll/living
	var/filtered = FALSE //so we don't repeatedly create the mask of the mob every update

/atom/movable/screen/component_button
	mouse_over_pointer = MOUSE_HAND_POINTER
	var/atom/movable/screen/parent

/atom/movable/screen/component_button/Initialize(mapload, atom/movable/screen/parent)
	. = ..()
	src.parent = parent

/atom/movable/screen/component_button/Click(location, control, params)
	if(parent)
		parent.component_click(src, params)
