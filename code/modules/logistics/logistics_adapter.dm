/**
 * Storage adapter used by a logistics interface to read and move stock.
 * 
 */
/datum/logistics_adapter
	var/obj/machinery/host

/datum/logistics_adapter/New(obj/machinery/new_host)
	host = new_host

/datum/logistics_adapter/Destroy()
	host = null
	return ..()

/// Returns list of lists: id, name, amount, icon, icon_state
/datum/logistics_adapter/proc/list_stock()
	return list()

/datum/logistics_adapter/proc/get_amount(stock_id)
	return 0

/datum/logistics_adapter/proc/get_free_sheets()
	return 0

/datum/logistics_adapter/proc/get_accept_capacity(stock_id)
	return get_free_sheets()

/datum/logistics_adapter/proc/uses_shared_unit_capacity()
	return TRUE

/// Returns 0-100 fill percent, or null if capacity is unlimited/unknown.
/datum/logistics_adapter/proc/get_fill_percent()
	return null

/datum/logistics_adapter/proc/get_stock_type(stock_id)
	return logistics_stock_path(stock_id)

/datum/logistics_adapter/proc/can_accept_stock(stock_id)
	return FALSE

/**
 * Reads what one UI refresh needs from the storage.
 *
 * Returns a list with "stock" (as list_stock() returns it) and "fill_percent" (as get_fill_percent() returns it).
 * A subtype may add what its get_accepted_stock_ids() needs to answer without reading the storage again.
 * The result describes the storage at the time of the call: use it within one refresh only.
 */
/datum/logistics_adapter/proc/read_stock_snapshot()
	return list(
		"stock" = list_stock(),
		"fill_percent" = get_fill_percent(),
	)

/**
 * Returns the ids from stock_ids that can_accept_stock() accepts, in the order given.
 *
 * Arguments:
 * * stock_ids - stock ids to check
 * * snapshot - this adapter's read_stock_snapshot() from the same refresh, or null
 */
/datum/logistics_adapter/proc/get_accepted_stock_ids(list/stock_ids, list/snapshot)
	. = list()
	for(var/stock_id in stock_ids)
		if(can_accept_stock(stock_id))
			. += stock_id

/datum/logistics_adapter/proc/can_insert_item(obj/item/item)
	return FALSE

/datum/logistics_adapter/proc/item_matches_stock(obj/item/item, stock_id)
	if(!item || !stock_id)
		return FALSE
	var/path = logistics_stock_path(stock_id)
	return path && istype(item, path)

/proc/logistics_item_units(obj/item/item)
	if(!item)
		return 0
	if(isstack(item))
		var/obj/item/stack/stack = item
		if(stack.logistics_count_amount)
			return stack.get_amount()
	return 1

/proc/logistics_stock_counts_amount(stock_id)
	var/path = logistics_stock_path(stock_id)
	if(!ispath(path, /obj/item/stack))
		return FALSE
	var/obj/item/stack/stack_path = path
	return initial(stack_path.logistics_count_amount)

/// Returns TRUE if the item was fully consumed by storage.
/datum/logistics_adapter/proc/insert_item(obj/item/item)
	return FALSE

/// Extracts items totaling amount of stock_id into target. Returns amount extracted.
/datum/logistics_adapter/proc/extract(stock_id, amount, atom/target)
	return 0

/**
 * Returns the shared map of stack types to material stock ids, built on the first call.
 *
 * Each material's sheet type and all its subtypes map to "[sheet_type]". When sheet types overlap,
 * the first material in `valid_subtypesof(/datum/material)` order wins.
 */
/proc/logistics_sheet_stock_ids()
	var/static/list/stock_ids
	if(stock_ids)
		return stock_ids
	stock_ids = list()
	for(var/datum/material/mat as anything in valid_subtypesof(/datum/material))
		var/sheet_path = initial(mat.sheet_type)
		if(!sheet_path)
			continue
		var/stock_id = "[sheet_path]"
		for(var/stack_type in typesof(sheet_path))
			if(!stock_ids[stack_type])
				stock_ids[stack_type] = stock_id
	return stock_ids

/proc/logistics_stock_id_for_item(obj/item/item)
	if(!item)
		return null
	if(isstack(item))
		var/list/sheet_stock_ids = logistics_sheet_stock_ids()
		var/sheet_stock_id = sheet_stock_ids[item.type]
		if(sheet_stock_id)
			return sheet_stock_id
		var/obj/item/stack/stack = item
		if(stack.merge_type)
			return "[stack.merge_type]"
	return "[item.type]"

/proc/logistics_stock_id_for_material(datum/material/material)
	if(!material)
		return null
	if(material.sheet_type)
		return "[material.sheet_type]"
	if(material.id)
		return LOGISTICS_MATERIAL_STOCK_ID(material.id)
	return null

/proc/logistics_stock_path(stock_id)
	if(!istext(stock_id) || !length(stock_id))
		return null
	if(IS_LOGISTICS_MATERIAL_STOCK_ID(stock_id))
		return null
	return text2path(stock_id)

/proc/logistics_stock_display_name(stock_id)
	if(!stock_id)
		return "???"
	for(var/datum/material/mat as anything in valid_subtypesof(/datum/material))
		var/sheet_path = initial(mat.sheet_type)
		if(sheet_path && "[sheet_path]" == stock_id)
			return initial(mat.name)
	var/path = logistics_stock_path(stock_id)
	if(ispath(path, /obj/item))
		var/obj/item/item_path = path
		return initial(item_path.name)
	return stock_id

/datum/logistics_adapter/material_container

/datum/logistics_adapter/material_container/proc/get_container()
	if(!host)
		return null
	return host.GetComponent(/datum/component/material_container)

/datum/logistics_adapter/material_container/proc/find_material_by_stock_id(stock_id)
	var/datum/component/material_container/container = get_container()
	if(!container || !stock_id)
		return null
	for(var/mat_id, stored_material in container.materials)
		var/datum/material/material = stored_material
		if(logistics_stock_id_for_material(material) == stock_id)
			return material
	return null

/datum/logistics_adapter/material_container/proc/find_material_by_sheet(obj/item/item)
	var/datum/component/material_container/container = get_container()
	if(!container || !item)
		return null
	for(var/mat_id, stored_material in container.materials)
		var/datum/material/material = stored_material
		if(material.sheet_type && istype(item, material.sheet_type))
			return material
	return null

/datum/logistics_adapter/material_container/list_stock()
	. = list()
	var/datum/component/material_container/container = get_container()
	if(!container)
		return
	for(var/mat_id, stored_material in container.materials)
		var/datum/material/material = stored_material
		var/sheets = container.amount2sheet(material.amount)
		if(sheets <= 0)
			continue
		var/stock_id = logistics_stock_id_for_material(material)
		if(!stock_id)
			continue
		var/obj/item/stack/sheet_path = material.sheet_type
		. += list(list(
			"id" = stock_id,
			"name" = material.name,
			"amount" = sheets,
			"icon" = sheet_path ? initial(sheet_path.icon) : null,
			"icon_state" = sheet_path ? initial(sheet_path.icon_state) : null,
		))

/datum/logistics_adapter/material_container/get_amount(stock_id)
	var/datum/component/material_container/container = get_container()
	var/datum/material/material = find_material_by_stock_id(stock_id)
	if(!container || !material)
		return 0
	return container.amount2sheet(material.amount)

/datum/logistics_adapter/material_container/get_free_sheets()
	var/datum/component/material_container/container = get_container()
	if(!container)
		return 0
	if(container.max_amount >= INFINITY)
		return INFINITY
	return container.amount2sheet(max(container.max_amount - container.total_amount, 0))

/datum/logistics_adapter/material_container/get_fill_percent()
	var/datum/component/material_container/container = get_container()
	if(!container || container.max_amount <= 0 || container.max_amount >= INFINITY)
		return null
	return round(100 * container.total_amount / container.max_amount)

/datum/logistics_adapter/material_container/can_accept_stock(stock_id)
	if(get_free_sheets() <= 0)
		return FALSE
	return !!find_material_by_stock_id(stock_id)

/datum/logistics_adapter/material_container/can_insert_item(obj/item/item)
	if(!isstack(item))
		return FALSE
	var/datum/component/material_container/container = get_container()
	var/datum/material/material = find_material_by_sheet(item)
	if(!container || !material)
		return FALSE
	return container.get_item_material_amount(item) > 0 && get_free_sheets() > 0

/datum/logistics_adapter/material_container/insert_item(obj/item/item)
	if(!can_insert_item(item))
		return FALSE
	var/obj/item/stack/stack = item
	var/datum/component/material_container/container = get_container()
	var/inserted = container.insert_stack(stack, stack.amount)
	return inserted && QDELETED(stack)

/datum/logistics_adapter/material_container/extract(stock_id, amount, atom/target)
	if(amount <= 0)
		return 0
	var/datum/component/material_container/container = get_container()
	var/datum/material/material = find_material_by_stock_id(stock_id)
	if(!container || !material)
		return 0
	amount = min(amount, container.amount2sheet(material.amount))
	if(amount <= 0)
		return 0
	return container.retrieve_sheets(amount, material.id, target)

/datum/logistics_adapter/smartfridge

/datum/logistics_adapter/smartfridge/proc/get_fridge()
	if(!issmartfridge(host))
		return null
	return host

/datum/logistics_adapter/smartfridge/proc/is_storage_item(obj/item/item)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || !item)
		return FALSE
	if(item in fridge.component_parts)
		return FALSE
	return TRUE

/datum/logistics_adapter/smartfridge/list_stock()
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge)
		return list()
	var/list/amounts = list()
	var/list/samples = list()
	for(var/obj/item/item in fridge.contents)
		if(!is_storage_item(item))
			continue
		var/stock_id = logistics_stock_id_for_item(item)
		if(!stock_id)
			continue
		amounts[stock_id] += logistics_item_units(item)
		if(!samples[stock_id])
			samples[stock_id] = item
	return build_stock_entries(amounts, samples)

/**
 * Returns list_stock() entries for the given tallies.
 *
 * Arguments:
 * * amounts - stock id to its total units
 * * samples - stock id to one stored item of that id, for its name and icon
 */
/datum/logistics_adapter/smartfridge/proc/build_stock_entries(list/amounts, list/samples)
	. = list()
	for(var/stock_id, amount in amounts)
		var/obj/item/sample = samples[stock_id]
		. += list(list(
			"id" = stock_id,
			"name" = sample.declent_ru(NOMINATIVE),
			"amount" = amount,
			"icon" = sample.icon,
			"icon_state" = sample.icon_state,
		))

/datum/logistics_adapter/smartfridge/get_amount(stock_id)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || !stock_id)
		return 0
	. = 0
	for(var/obj/item/item in fridge.contents)
		if(!is_storage_item(item))
			continue
		if(logistics_stock_id_for_item(item) == stock_id)
			. += logistics_item_units(item)

/datum/logistics_adapter/smartfridge/proc/get_stored_count()
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge)
		return 0
	return fridge.get_stored_item_count()

/datum/logistics_adapter/smartfridge/get_free_sheets()
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge)
		return 0
	return max(fridge.max_n_of_items - get_stored_count(), 0)

/datum/logistics_adapter/smartfridge/get_accept_capacity(stock_id)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || !stock_id)
		return 0
	var/path = logistics_stock_path(stock_id)
	var/free_slots = get_free_sheets()
	if(!logistics_stock_counts_amount(stock_id))
		return free_slots
	var/obj/item/stack/stack_path = path
	var/max_amt = initial(stack_path.max_amount)
	if(max_amt <= 0)
		max_amt = 1
	var/merge_room = 0
	for(var/obj/item/stack/existing in fridge.contents)
		if(!is_storage_item(existing))
			continue
		if(logistics_stock_id_for_item(existing) != stock_id)
			continue
		merge_room += max(existing.max_amount - existing.get_amount(), 0)
	return merge_room + free_slots * max_amt

/datum/logistics_adapter/smartfridge/uses_shared_unit_capacity()
	return FALSE

/datum/logistics_adapter/smartfridge/get_fill_percent()
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || fridge.max_n_of_items <= 0)
		return null
	return round(100 * get_stored_count() / fridge.max_n_of_items)

/datum/logistics_adapter/smartfridge/proc/fridge_can_merge_stacks(obj/item/stack/incoming, obj/item/stack/existing)
	if(QDELETED(incoming) || QDELETED(existing))
		return FALSE
	if(!istype(existing, incoming.merge_type))
		return FALSE
	if(incoming.get_amount() <= 0 || existing.get_amount() <= 0)
		return FALSE
	if(incoming.is_cyborg || existing.is_cyborg)
		return FALSE
	return TRUE

/datum/logistics_adapter/smartfridge/can_accept_stock(stock_id)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || !stock_id)
		return FALSE
	if(get_accept_capacity(stock_id) <= 0)
		return FALSE
	if(get_amount(stock_id) > 0)
		return TRUE
	var/path = logistics_stock_path(stock_id)
	if(!ispath(path, /obj/item))
		return FALSE
	return is_type_in_typecache(path, fridge.accepted_items_typecache)

/**
 * Reads the fridge's contents once.
 *
 * Besides "stock" and "fill_percent", returns "amounts" (stock id to units, as get_amount() counts them),
 * "merge_room" (stock id to the units its stored stacks can still take) and "stored_count" (stored items).
 */
/datum/logistics_adapter/smartfridge/read_stock_snapshot()
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge)
		return list(
			"stock" = list(),
			"fill_percent" = null,
		)
	var/list/amounts = list()
	var/list/samples = list()
	var/list/merge_room = list()
	var/stored_count = 0
	for(var/obj/item/item in fridge.contents)
		if(!is_storage_item(item))
			continue
		stored_count++
		var/stock_id = logistics_stock_id_for_item(item)
		if(!stock_id)
			continue
		amounts[stock_id] += logistics_item_units(item)
		if(!samples[stock_id])
			samples[stock_id] = item
		if(isstack(item))
			var/obj/item/stack/stack = item
			merge_room[stock_id] += max(stack.max_amount - stack.get_amount(), 0)
	return list(
		"stock" = build_stock_entries(amounts, samples),
		"fill_percent" = fridge.max_n_of_items > 0 ? round(100 * stored_count / fridge.max_n_of_items) : null,
		"amounts" = amounts,
		"merge_room" = merge_room,
		"stored_count" = stored_count,
	)

/**
 * Applies the capacity rule of can_accept_stock() to every id from one snapshot instead of reading the fridge per id.
 * A change to that rule has to be made in both procs; the logistics UI test compares their answers.
 */
/datum/logistics_adapter/smartfridge/get_accepted_stock_ids(list/stock_ids, list/snapshot)
	. = list()
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge)
		return
	if(!snapshot)
		snapshot = read_stock_snapshot()
	var/list/amounts = snapshot["amounts"]
	var/list/merge_room = snapshot["merge_room"]
	var/free_slots = max(fridge.max_n_of_items - snapshot["stored_count"], 0)
	for(var/stock_id in stock_ids)
		if(!stock_id)
			continue
		var/capacity = free_slots
		if(logistics_stock_counts_amount(stock_id))
			var/obj/item/stack/stack_path = logistics_stock_path(stock_id)
			var/max_amt = initial(stack_path.max_amount)
			if(max_amt <= 0)
				max_amt = 1
			capacity = merge_room[stock_id] + free_slots * max_amt
		if(capacity <= 0)
			continue
		if(amounts[stock_id] > 0)
			. += stock_id
			continue
		var/path = logistics_stock_path(stock_id)
		if(ispath(path, /obj/item) && is_type_in_typecache(path, fridge.accepted_items_typecache))
			. += stock_id

/datum/logistics_adapter/smartfridge/can_insert_item(obj/item/item)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || !item)
		return FALSE
	if(!fridge.accept_check(item))
		return FALSE
	var/stock_id = logistics_stock_id_for_item(item)
	if(!stock_id)
		return FALSE
	return get_accept_capacity(stock_id) >= logistics_item_units(item)

/datum/logistics_adapter/smartfridge/insert_item(obj/item/item)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || !can_insert_item(item))
		return FALSE
	if(!isstack(item))
		return load_item(fridge, item)
	var/obj/item/stack/incoming = item
	if(!incoming.logistics_count_amount)
		return load_item(fridge, item)
	merge_incoming_stack(fridge, incoming)
	if(QDELETED(incoming) || incoming.get_amount() <= 0)
		fridge.update_icon(UPDATE_OVERLAYS)
		return TRUE
	if(get_free_sheets() <= 0)
		return FALSE
	return load_item(fridge, incoming)

/datum/logistics_adapter/smartfridge/extract(stock_id, amount, atom/target)
	var/obj/machinery/smartfridge/fridge = get_fridge()
	if(!fridge || amount <= 0 || !target || !stock_id)
		return 0
	var/extracted = 0
	for(var/obj/item/item in fridge.contents)
		if(extracted >= amount)
			break
		if(!is_storage_item(item))
			continue
		if(logistics_stock_id_for_item(item) != stock_id)
			continue
		var/units = logistics_item_units(item)
		var/take = min(units, amount - extracted)
		if(take <= 0)
			continue
		if(isstack(item) && take < units)
			var/obj/item/stack/stack = item
			var/obj/item/stack/split_out = stack.split(null, take)
			split_out.forceMove(target)
			extracted += take
			continue
		var/item_name = item.declent_ru(NOMINATIVE)
		fridge.item_quants[item_name] = max((fridge.item_quants[item_name] || 0) - 1, 0)
		item.forceMove(target)
		extracted += take
	if(extracted)
		fridge.update_icon(UPDATE_OVERLAYS)
	return extracted

/datum/logistics_adapter/smartfridge/proc/merge_incoming_stack(obj/machinery/smartfridge/fridge, obj/item/stack/incoming)
	for(var/obj/item/stack/existing in fridge.contents)
		if(QDELETED(incoming) || incoming.get_amount() <= 0)
			break
		if(!is_storage_item(existing))
			continue
		if(!fridge_can_merge_stacks(incoming, existing))
			continue
		var/transfer = min(incoming.get_amount(), existing.max_amount - existing.get_amount())
		if(transfer <= 0)
			continue
		existing.add(transfer)
		incoming.use(transfer)

/datum/logistics_adapter/smartfridge/proc/load_item(obj/machinery/smartfridge/fridge, obj/item/item)
	if(!fridge.load(item))
		return FALSE
	fridge.update_icon(UPDATE_OVERLAYS)
	return TRUE
