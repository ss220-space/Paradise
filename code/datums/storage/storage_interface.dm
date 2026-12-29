/// Datum tracker for storage UI
/datum/storage_interface
	/// UI elements for this theme
	var/atom/movable/screen/storage/start
	var/atom/movable/screen/storage/end
	var/atom/movable/screen/storage/continued
	var/atom/movable/screen/storage/top
	var/atom/movable/screen/storage/bottom

	/// Transparent hitbox covering the whole grid of cells
	var/atom/movable/screen/storage/place_items
	/// Anchor for per-item cell backgrounds; positioned at the bottom-left cell
	var/atom/movable/screen/storage/cell_anchor

	/// Storage closer ref
	var/atom/movable/screen/close/closer

	/// Per-item background boxes currently attached to cell_anchor
	var/list/datum/item_storage_box/item_boxes

	/// Items currently displayed on the screen by this interface (including numerical stacking samples)
	var/list/obj/item/displayed_items

	/// Storage that owns us
	var/datum/storage/parent_storage

	/// How many columns/rows are currently shown
	var/columns = 1
	var/rows = 1

	/// Screen location of the content area (top-left cell), used by add_items
	var/screen_start_x = 4
	var/screen_pixel_x = 16
	var/screen_start_y = 2
	var/screen_pixel_y = 16

	/// Width of the content area in pixels (for the closer position)
	var/frame_line_width = 0

/datum/storage_interface/New(ui_style, datum/storage/parent_storage, mob/user)
	..()
	src.parent_storage = parent_storage
	var/datum/hud/owner_hud = user.hud_used

	closer = new(null, owner_hud, parent_storage)

	start = new(null, owner_hud, parent_storage)
	start.icon_state = "storage_start"
	end = new(null, owner_hud, parent_storage)
	end.icon_state = "storage_end"
	continued = new(null, owner_hud, parent_storage)
	continued.icon_state = "storage_continue"
	top = new(null, owner_hud, parent_storage)
	top.icon_state = "storage_top"
	bottom = new(null, owner_hud, parent_storage)
	bottom.icon_state = "storage_bottom"

	cell_anchor = new(null, owner_hud, parent_storage)
	cell_anchor.mouse_opacity = MOUSE_OPACITY_TRANSPARENT

	place_items = new(null, owner_hud, parent_storage)
	place_items.icon_state = "stored_continue"
	place_items.alpha = 0
	place_items.mouse_opacity = MOUSE_OPACITY_OPAQUE

	for(var/atom/movable/screen/ui_elem as anything in list_ui_elements(initializing = TRUE))
		ui_elem.icon = ui_style

/// Returns all UI elements under this theme
/datum/storage_interface/proc/list_ui_elements(initializing = FALSE)
	return list(start, end, continued, top, bottom, cell_anchor, place_items, closer)

/datum/storage_interface/Destroy(force)
	QDEL_LIST(item_boxes)
	item_boxes = null
	QDEL_NULL(closer)
	QDEL_NULL(start)
	QDEL_NULL(end)
	QDEL_NULL(continued)
	QDEL_NULL(top)
	QDEL_NULL(bottom)
	QDEL_NULL(cell_anchor)
	QDEL_NULL(place_items)
	LAZYCLEARLIST(displayed_items)
	displayed_items = null
	parent_storage = null
	return ..()

/// Updates position of all UI elements
/datum/storage_interface/proc/update_position(screen_start_x, screen_pixel_x, screen_start_y, screen_pixel_y, columns, rows, mob/user_looking, atom/real_location, list/datum/numbered_display/numbered_contents)
	src.columns = columns
	src.rows = rows
	src.screen_start_x = screen_start_x
	src.screen_pixel_x = screen_pixel_x
	src.screen_start_y = screen_start_y
	src.screen_pixel_y = screen_pixel_y

	var/y_enlarge = (ICON_SIZE_Y + (rows - 1) * ICON_SIZE_Y) / ICON_SIZE_Y
	var/y_offset = floor(16 * y_enlarge)

	var/line_width = columns * ICON_SIZE_X
	src.frame_line_width = line_width

	var/matrix/modify_matrix = matrix()
	modify_matrix.Scale((line_width - 1) / ICON_SIZE_X, y_enlarge)
	continued.transform = modify_matrix

	modify_matrix = matrix()
	modify_matrix.Scale(1, y_enlarge)
	start.transform = modify_matrix
	end.transform = modify_matrix

	modify_matrix = matrix()
	modify_matrix.Scale((line_width + 2) / ICON_SIZE_X, 1)
	top.transform = modify_matrix
	bottom.transform = modify_matrix

	start.screen_loc = "[4]:[16],[2]:[y_offset]"
	continued.screen_loc = "[4]:[floor(line_width / 2 + 2)],[2]:[y_offset]"
	end.screen_loc = "[4]:[16 + line_width + 1],[2]:[y_offset]"

	top.screen_loc = "[4]:[floor(line_width / 2 + 2)],[2]:[y_offset + round(ICON_SIZE_Y / 2) * (rows - 1)]"
	bottom.screen_loc = "[4]:[floor(line_width / 2 + 2)],[2]:[16]"

	closer.screen_loc = "[4]:[line_width + 16 + 2 + 1],[2]:[16]"

	cell_anchor.screen_loc = "[screen_start_x]:[screen_pixel_x],[screen_start_y]:[screen_pixel_y]"

	var/start_pixel_x = screen_start_x * ICON_SIZE_X + screen_pixel_x
	var/start_pixel_y = screen_start_y * ICON_SIZE_Y + screen_pixel_y
	var/end_pixel_x = start_pixel_x + (columns - 1) * ICON_SIZE_X
	var/end_pixel_y = start_pixel_y + (rows - 1) * ICON_SIZE_Y
	place_items.screen_loc = spanning_screen_loc(start_pixel_x, start_pixel_y, end_pixel_x, end_pixel_y)

	add_items(screen_start_x, screen_pixel_x, screen_start_y, screen_pixel_y, columns, rows, user_looking, real_location, numbered_contents)

/datum/storage_interface/proc/add_items(screen_start_x, screen_pixel_x, screen_start_y, screen_pixel_y, columns, rows, mob/user_looking, atom/real_location, list/datum/numbered_display/numbered_contents)
	var/current_x = screen_start_x
	var/current_y = screen_start_y + rows - 1

	if(LAZYLEN(item_boxes))
		QDEL_LIST(item_boxes)
		item_boxes = null
	cell_anchor.overlays.Cut()

	// Reset HUD state of every item, including hidden numerical-stacking duplicates,
	// so they cannot intercept clicks over the grid.
	for(var/obj/item/thing in real_location)
		thing.screen_loc = null
		thing.mouse_opacity = initial(thing.mouse_opacity)
		thing.layer = initial(thing.layer)
		SET_PLANE_IMPLICIT(thing, initial(thing.plane))
		thing.maptext = ""
		thing.pixel_x = thing.base_pixel_x
		thing.pixel_y = thing.base_pixel_y

	var/list/obj/storage_contents = list()
	if(islist(numbered_contents))
		for(var/content_type in numbered_contents)
			var/datum/numbered_display/numberdisplay = numbered_contents[content_type]
			storage_contents[numberdisplay.sample_object] = MAPTEXT("<font color='white'>[(numberdisplay.number > 1)? "[numberdisplay.number]" : ""]</font>")
	else
		for(var/obj/item as anything in real_location)
			storage_contents[item] = ""

	displayed_items = list()
	var/column = 0
	for(var/obj/item/item as anything in storage_contents)
		var/row_from_bottom = current_y - screen_start_y
		displayed_items += item
		item.mouse_opacity = MOUSE_OPACITY_OPAQUE
		item.screen_loc = "[current_x]:[screen_pixel_x],[screen_start_y]:[screen_pixel_y + ICON_SIZE_Y * row_from_bottom]"
		item.maptext = storage_contents[item]
		item.layer = ABOVE_HUD_LAYER
		SET_PLANE_EXPLICIT(item, ABOVE_HUD_PLANE, real_location)
		item.pixel_x = item.base_pixel_x
		item.pixel_y = item.base_pixel_y

		// Restore the per-slot background box behind the item icon
		var/startpoint = column * ICON_SIZE_X + 1
		var/endpoint = startpoint + ICON_SIZE_X - 1
		var/datum/item_storage_box/item_box = new()
		item_box.modify(startpoint, endpoint, rows, rows - row_from_bottom - 1, cell_anchor.icon, null)
		for(var/atom/movable/screen/box_piece as anything in item_box.screens_list())
			box_piece.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		cell_anchor.add_overlay(item_box.screens_list())
		LAZYADD(item_boxes, item_box)

		column++
		current_x++
		if(column >= columns)
			column = 0
			current_x = screen_start_x
			current_y--
			if(current_y < screen_start_y)
				break
