#define STORAGE_CAP_WIDTH 2
#define STORED_CAP_WIDTH 4
#define BASE_STORAGE_WIDTH 200
#define MAX_LINE_WIDTH 292

#define STORAGE_TILE_POSITION_X 4
#define STORAGE_TILE_POSITION_Y 2
#define STORAGE_PIXEL_POSITION_X 16
#define STORAGE_PIXEL_POSITION_Y 16
// 3 in an number choosen by altering diffent values, to make gaps more lovely looking
#define STORAGE_SIZE_MULTIPLIER_Y (ICON_SIZE_Y - 3)

// To clarify:
// For use_to_pickup and allow_quick_gather functionality,
// see item/attackby() (/game/objects/items.dm, params)
// Do not remove this functionality without good reason, cough reagent_containers cough.
// -Sayu

/obj/item/storage
	name = "storage"
	icon = 'icons/obj/storage.dmi'
	flags = BLOCKS_LIGHT
	interaction_flags_click = ALLOW_RESTING | FORBID_TELEKINESIS_REACH
	abstract_type = /obj/item/storage
	/// No message on putting items in
	var/silent = FALSE
	/// List of objects which this item can store (if set, it can't store anything else)
	var/list/can_hold = list()
	/// List of objects that can be stored, regardless of w_class
	var/list/w_class_override = list()
	/// List of objects which this item can't store (in effect only if can_hold isn't set)
	var/list/cant_hold = list()
	/// Max size of objects that this object can store (in effect only if can_hold isn't set)
	var/max_w_class = WEIGHT_CLASS_SMALL
	/// Min size of objects that this object can store (in effect only if can_hold isn't set)
	var/min_w_class
	/// The sum of the w_classes of all the items in this storage item.
	var/max_combined_w_class = 14
	var/storage_slots = 7
	/// Set this to make it possible to use this item in an inverse way, so you can have the item in your hand and click items on the floor to pick them up.
	var/use_to_pickup
	/// Set this to make the storage item group contents of the same type and display them as a number.
	var/display_contents_with_number
	/// Set this variable to allow the object to have the 'empty' verb, which dumps all the contents on the floor.
	var/allow_quick_empty
	/// Set this variable to allow the object to have the 'toggle mode' verb, which quickly collects all items from a tile.
	var/allow_quick_gather
	/// FALSE = pick one at a time, TRUE = pick all on tile
	var/pickup_all_on_tile = TRUE
	/// Sound played when used. `null` for no sound.
	var/use_sound = SFX_RUSTLE
	/// What kind of [/obj/item/stack] can this be folded into. (e.g. Boxes and cardboard)
	var/foldable = null
	/// How much of the stack item do you get.
	var/foldable_amt = 0
	/// Increase "w_class" of storage when something inside it
	var/dynamic_storage_size = FALSE
	// "w_class" of storage when something inside it
	var/storage_with_item_size = WEIGHT_CLASS_BULKY

	var/storage_type = /datum/storage

/obj/item/storage/Initialize(mapload)
	. = ..()

	if(w_class_override)
		w_class_override = string_list(w_class_override)

	create_storage(storage_type = storage_type)
	atom_storage.rustle_sound = SFX_RUSTLE
	sync_storage_settings()

	populate_contents()

/// Applies this item's storage variables to the owned storage datum.
/obj/item/storage/proc/sync_storage_settings()
	if(!atom_storage)
		return

	atom_storage.max_slots = storage_slots
	atom_storage.max_specific_storage = max_w_class
	atom_storage.max_total_storage = max_combined_w_class
	atom_storage.min_specific_storage = min_w_class || 0
	atom_storage.set_holdable(can_hold, cant_hold, w_class_override)
	atom_storage.silent = silent
	atom_storage.numerical_stacking = !!display_contents_with_number
	atom_storage.allow_quick_empty = allow_quick_empty
	atom_storage.allow_quick_gather = allow_quick_gather
	atom_storage.use_to_pickup = use_to_pickup
	atom_storage.collection_mode = pickup_all_on_tile ? COLLECT_EVERYTHING : COLLECT_ONE
	atom_storage.open_sound = use_sound

/obj/item/storage/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/contextual_screentip_bare_hands, rmb_text = "Открыть")

/obj/item/storage/Destroy()
	for(var/obj/O in contents)
		O.mouse_opacity = initial(O.mouse_opacity)

	. = ..()

/obj/item/storage/attack_self(mob/user)
	. = ..()
	if(allow_quick_empty && user.is_in_active_hand(src))
		return
	if(foldable)
		fold(user)

/**
 * Hook for storage subtypes that need custom mouse-drop behavior.
 * Called by [/datum/storage/proc/on_mousedrop_onto] before the generic storage handling.
 *
 * Return `COMPONENT_CANCEL_MOUSEDROP_ONTO` to prevent the generic handling from running.
 */
/obj/item/storage/proc/on_mouse_drop_dragged(atom/source, atom/over_object, mob/user)
	return NONE

/obj/item/storage/proc/return_inv()
	var/list/L = list()

	L += contents

	for(var/obj/item/storage/S in src)
		L += S.return_inv()
	for(var/obj/item/gift/G in src)
		L += G.gift
		if(isstorage(G.gift))
			L += G.gift:return_inv()
	for(var/obj/item/folder/F in src)
		L += F.contents
	return L

/obj/item/storage/proc/show_to(mob/user, from_inv_observers = FALSE)
	atom_storage?.show_contents(user, from_inv_observers)

/obj/item/storage/proc/hide_from(mob/user, from_inv_observers = FALSE)
	atom_storage?.hide_contents(user, from_inv_observers)

/obj/item/storage/proc/hide_from_all_viewers()
	atom_storage?.close_all()

/obj/item/storage/proc/open(mob/user)
	if(user?.hud_used?.is_shown_robot_modules())
		user.hud_used.toggle_show_robot_modules()
	atom_storage?.open_storage(user)

/obj/item/storage/proc/close(mob/user)
	atom_storage?.hide_contents(user)

/datum/item_storage_box
	// Borders and filling of item storage box
	var/atom/movable/screen/storage/start
	var/atom/movable/screen/storage/continued
	var/atom/movable/screen/storage/end

/datum/item_storage_box/New()
	. = ..()
	start = new()
	start.icon_state = "stored_start"
	continued = new()
	continued.icon_state = "stored_continue"
	end = new()
	end.icon_state = "stored_end"

/datum/item_storage_box/proc/screens_list()
	return list(start, continued, end)

/datum/item_storage_box/proc/modify(startpoint, endpoint, lines_num, current_level, ui_icon, ui_color)
	// Change icon
	if(ui_icon)
		start.icon = ui_icon
		continued.icon = ui_icon
		end.icon = ui_icon
	if(ui_color)
		start.color = ui_color
		continued.color = ui_color
		end.color = ui_color

	// Calcylate Y offset for current level
	var/box_offset = STORAGE_SIZE_MULTIPLIER_Y * (lines_num - current_level - 1)

	// Modify start
	var/matrix/modify_matrix = matrix(start.transform)
	modify_matrix.Translate(startpoint, box_offset)
	start.transform = modify_matrix

	// Modify continue
	modify_matrix = matrix(continued.transform)
	modify_matrix.Scale((endpoint - startpoint - STORED_CAP_WIDTH * 2) / ICON_SIZE_X, 1)
	modify_matrix.Translate(startpoint + (endpoint - startpoint) / 2 - (ICON_SIZE_X - STORAGE_PIXEL_POSITION_X), box_offset)
	continued.transform = modify_matrix

	// Modify end
	modify_matrix = matrix(end.transform)
	modify_matrix.Translate(endpoint - STORED_CAP_WIDTH, box_offset)
	end.transform = modify_matrix

/datum/item_storage_box/Destroy(force, ...)
	QDEL_NULL(start)
	QDEL_NULL(continued)
	QDEL_NULL(end)
	return ..()

/datum/numbered_display
	var/obj/item/sample_object
	var/number

/datum/numbered_display/New(obj/item/sample, amount = 1)
	if(!istype(sample))
		qdel(src)
		return
	sample_object = sample
	number = amount

//This proc determins the size of the inventory to be displayed. Please touch it only if you know what you're doing.
/// This proc returns TRUE if the item can be picked up and FALSE if it can't.
/// Set the stop_messages to stop it from printing messages
/obj/item/storage/proc/can_be_inserted(obj/item/W, stop_messages = FALSE)
	if(!atom_storage || !istype(W))
		return FALSE
	return atom_storage.can_insert(W, usr, messages = !stop_messages)

/// This proc handles items being inserted. It does not perform any checks of whether an item can or can't be inserted. That's done by can_be_inserted()
/// The stop_warning parameter will stop the insertion message from being displayed. It is intended for cases where you are inserting multiple items at once,
/// such as when picking up all the items on a tile with one click.
/obj/item/storage/proc/handle_item_insertion(obj/item/W, prevent_warning = FALSE)
	if(!atom_storage || !istype(W))
		return FALSE
	return atom_storage.finish_insert(W, usr, override = prevent_warning, messages = !prevent_warning)

/// Call this proc to handle the removal of an item from the storage item. The item will be moved to the atom sent as new_target
/obj/item/storage/proc/remove_from_storage(obj/item/W, atom/new_location)
	if(!atom_storage || !istype(W))
		return FALSE
	return atom_storage.attempt_remove(W, new_location, silent = TRUE)

/obj/item/storage/deconstruct(disassembled = TRUE)
	var/drop_loc = loc
	if(ismob(loc))
		drop_loc = get_turf(src)
	for(var/obj/item/I in contents)
		remove_from_storage(I, drop_loc)
	qdel(src)

/obj/item/storage/proc/attempt_insert(obj/item/item)
	if(!atom_storage)
		return FALSE
	return atom_storage.attempt_insert(item, usr)

/obj/item/storage/proc/drop_inventory(user)
	if(!atom_storage)
		return
	if(user)
		atom_storage.hide_contents(user)
	var/turf/current_turf = get_turf(src)
	for(var/obj/item/item in contents.Copy())
		atom_storage.attempt_remove(item, current_turf, silent = TRUE)
		item.scatter_atom()
		CHECK_TICK

/**
 * Populates the container with items
 *
 * Override with whatever you want to put in the container
 */
/obj/item/storage/proc/populate_contents()
	return // Override

/obj/item/storage/hear_talk(mob/living/M, list/message_pieces)
	..()
	for(var/obj/O in contents)
		O.hear_talk(M, message_pieces)

/obj/item/storage/hear_message(mob/living/M, msg)
	..()
	for(var/obj/O in contents)
		O.hear_message(M, msg)

/obj/item/storage/proc/fold(mob/user)
	if(length(contents))
		user.balloon_alert(user, "внутри что-то есть!")
		return
	if(!ispath(foldable))
		return

	var/found = FALSE
	for(var/mob/M in range(1))
		if(M == user)
			found = TRUE
			break
	atom_storage?.close_all()
	if(!found)	// User is too far away
		return
	user.balloon_alert(user, "сложено")
	var/obj/item/stack/I = new foldable(get_turf(src), foldable_amt)
	user.put_in_hands(I)
	qdel(src)

/obj/item/storage/serialize()
	var/data = ..()
	var/list/content_list = list()
	data["content"] = content_list
	data["slots"] = storage_slots
	data["max_w_class"] = max_w_class
	data["max_c_w_class"] = max_combined_w_class
	for(var/thing in contents)
		var/atom/movable/AM = thing
		// This code does not watch out for infinite loops
		// But then again a tesseract would destroy the server anyways
		// Also I wish I could just insert a list instead of it reading it the wrong way
		content_list.len++
		content_list[length(content_list)] = AM.serialize()
	return data

/obj/item/storage/deserialize(list/data)
	if(isnum(data["slots"]))
		storage_slots = data["slots"]
	if(isnum(data["max_w_class"]))
		max_w_class = data["max_w_class"]
	if(isnum(data["max_c_w_class"]))
		max_combined_w_class = data["max_c_w_class"]
	sync_storage_settings()
	for(var/thing in contents)
		qdel(thing) // out with the old
	for(var/thing in data["content"])
		if(islist(thing))
			list_to_object(thing, src)
		else if(thing == null)
			stack_trace("Null entry found in storage/deserialize.")
		else
			stack_trace("Non-list thing found in storage/deserialize (Thing: [thing])")
	..()

/obj/item/storage/AllowDrop()
	return TRUE

/obj/item/storage/ex_act(severity, target)
	for(var/atom/A in contents)
		A.ex_act(severity, target)
		CHECK_TICK
	return ..()

/// Returns examine lines describing how full this storage item is.
/obj/item/storage/proc/storage_fullness_examine(mob/user)
	. = list()
	if(!in_range(user, src))
		return

	var/space_used = 0
	var/max_space = 0
	if(!QDELETED(atom_storage) && atom_storage.max_total_storage > 0)
		space_used = atom_storage.get_total_weight()
		max_space = atom_storage.max_total_storage
	else
		for(var/obj/item/contained_item as anything in contents)
			space_used += contained_item.w_class
		max_space = max_combined_w_class

	if(space_used <= 0)
		. += span_boldnotice("Пусто.")
		return
	if(max_space <= 0)
		. += span_boldnotice("Заполнено.")
		return
	if(space_used <= max_space * 0.6)
		. += span_boldnotice("Место начинает заканчиваться.")
	else if(space_used <= max_space * 0.8)
		. += span_boldnotice("Близится к заполнению.")
	else if(space_used < max_space)
		. += span_boldnotice("Почти заполнено.")
	else
		. += span_boldnotice("Заполнено.")

/obj/item/storage/proc/can_items_stack(obj/item/item_1, obj/item/item_2)
	if(!item_1 || !item_2)
		return

	return item_1.type == item_2.type && item_1.name == item_2.name

/obj/item/storage/proc/swap_items(obj/item/item_1, obj/item/item_2, mob/user = null)
	if(!(item_1.loc == src && item_2.loc == src))
		return

	var/index_1 = contents.Find(item_1)
	var/index_2 = contents.Find(item_2)

	var/list/new_contents = contents.Copy()
	new_contents.Swap(index_1, index_2)
	contents = new_contents

	if(user && user.active_storage == atom_storage)
		atom_storage.refresh_views()
	return TRUE

#undef STORAGE_CAP_WIDTH
#undef STORED_CAP_WIDTH
#undef BASE_STORAGE_WIDTH
#undef MAX_LINE_WIDTH

#undef STORAGE_TILE_POSITION_X
#undef STORAGE_TILE_POSITION_Y
#undef STORAGE_PIXEL_POSITION_X
#undef STORAGE_PIXEL_POSITION_Y
#undef STORAGE_SIZE_MULTIPLIER_Y
