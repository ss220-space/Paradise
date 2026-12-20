#define LOGISTICS_TEST_SENTINEL_ID "logistics_test_sentinel"

/// Every stack type gets the stock id the per-call material scan used to give it.
/datum/unit_test/logistics_sheet_stock_ids_match_materials

/datum/unit_test/logistics_sheet_stock_ids_match_materials/Run()
	var/list/sheet_stock_ids = logistics_sheet_stock_ids()
	TEST_ASSERT(length(sheet_stock_ids), "the sheet stock id map is empty")
	var/list/materials = valid_subtypesof(/datum/material)
	for(var/stack_type in typesof(/obj/item/stack))
		var/expected_id = null
		for(var/datum/material/mat as anything in materials)
			var/sheet_path = initial(mat.sheet_type)
			if(sheet_path && ispath(stack_type, sheet_path))
				expected_id = "[sheet_path]"
				break
		TEST_ASSERT_EQUAL(sheet_stock_ids[stack_type], expected_id, "wrong sheet stock id for [stack_type]")
	for(var/key in sheet_stock_ids)
		TEST_ASSERT(ispath(key, /obj/item/stack), "the sheet stock id map holds a non-stack-type key: [key]")
		TEST_ASSERT(istext(sheet_stock_ids[key]), "the sheet stock id map holds a non-text id for [key]")

/// A smartfridge scan returns the same amounts as before and reads stack ids from the shared map.
/datum/unit_test/room_test/logistics_smartfridge_amounts
	/// Adapter made for the test fridge, deleted in Destroy().
	var/datum/logistics_adapter/smartfridge/adapter
	/// Stack type this test points at the sentinel id in the shared map, removed again in Destroy().
	var/injected_type

/datum/unit_test/room_test/logistics_smartfridge_amounts/Destroy()
	if(injected_type)
		var/list/sheet_stock_ids = logistics_sheet_stock_ids()
		sheet_stock_ids -= injected_type
		injected_type = null
	QDEL_NULL(adapter)
	return ..()

/datum/unit_test/room_test/logistics_smartfridge_amounts/Run()
	var/obj/machinery/smartfridge/fridge = allocate(/obj/machinery/smartfridge)
	TEST_ASSERT(isturf(fridge.loc), "the fridge must stand on a turf: its Destroy() drops its contents there")
	adapter = new(fridge)
	allocate(/obj/item/stack/sheet/metal, fridge, 7, FALSE)
	allocate(/obj/item/stack/sheet/metal/fifty, fridge, 3, FALSE)
	allocate(/obj/item/stack/rods, fridge, 4, FALSE)
	allocate(/obj/item/stack/medical/bruise_pack, fridge, 2, FALSE)
	allocate(/obj/item/pen, fridge)
	allocate(/obj/item/pen, fridge)

	var/metal_id = "[/obj/item/stack/sheet/metal]"
	var/rods_id = "[/obj/item/stack/rods]"
	var/bruise_id = "[/obj/item/stack/medical/bruise_pack]"
	var/pen_id = "[/obj/item/pen]"
	TEST_ASSERT_EQUAL(adapter.get_amount(metal_id), 10, "metal sheets and their subtype count under one material stock id")
	TEST_ASSERT_EQUAL(adapter.get_amount(rods_id), 4, "rods count their stack amount")
	TEST_ASSERT_EQUAL(adapter.get_amount(bruise_id), 1, "a stack that does not count its amount counts as one item")
	TEST_ASSERT_EQUAL(adapter.get_amount(pen_id), 2, "each non-stack item counts as one")
	TEST_ASSERT_EQUAL(adapter.get_amount("[/obj/item/stack/sheet/glass]"), 0, "an absent stock id counts zero")

	var/list/listed = list()
	for(var/list/entry as anything in adapter.list_stock())
		listed[entry["id"]] = entry["amount"]
	TEST_ASSERT_EQUAL(length(listed), 4, "list_stock lists one entry per stock id")
	TEST_ASSERT_EQUAL(listed[metal_id], 10, "list_stock metal amount")
	TEST_ASSERT_EQUAL(listed[rods_id], 4, "list_stock rods amount")
	TEST_ASSERT_EQUAL(listed[bruise_id], 1, "list_stock bruise pack amount")
	TEST_ASSERT_EQUAL(listed[pen_id], 2, "list_stock pen amount")

	var/list/sheet_stock_ids = logistics_sheet_stock_ids()
	TEST_ASSERT_NULL(sheet_stock_ids[/obj/item/stack/rods], "rods are not a material sheet")
	injected_type = /obj/item/stack/rods
	sheet_stock_ids[injected_type] = LOGISTICS_TEST_SENTINEL_ID
	var/sentinel_amount = adapter.get_amount(LOGISTICS_TEST_SENTINEL_ID)
	sheet_stock_ids -= injected_type
	injected_type = null
	TEST_ASSERT_EQUAL(sentinel_amount, 4, "the scan did not read stack stock ids from the shared map")

#undef LOGISTICS_TEST_SENTINEL_ID

/// Adapter that counts the calls that read the fridge's contents.
/datum/logistics_adapter/smartfridge/scan_counting
	/// Calls so far that read the fridge's contents.
	var/scans = 0

/datum/logistics_adapter/smartfridge/scan_counting/list_stock()
	scans++
	return ..()

/datum/logistics_adapter/smartfridge/scan_counting/get_amount(stock_id)
	scans++
	return ..()

/datum/logistics_adapter/smartfridge/scan_counting/get_accept_capacity(stock_id)
	scans++
	return ..()

/datum/logistics_adapter/smartfridge/scan_counting/get_stored_count()
	scans++
	return ..()

/datum/logistics_adapter/smartfridge/scan_counting/read_stock_snapshot()
	scans++
	return ..()

/// Base for tests on smartfridges with logistics interfaces on one net.
/datum/unit_test/room_test/logistics_fridges
	abstract_type = /datum/unit_test/room_test/logistics_fridges
	/// Net the test's interfaces share, deleted in Destroy().
	var/datum/logistics_net/net

/datum/unit_test/room_test/logistics_fridges/Destroy()
	QDEL_NULL(net)
	return ..()

/// Returns the logistics interface of a new fridge on the test turf, added to the test net.
/datum/unit_test/room_test/logistics_fridges/proc/add_node()
	var/obj/machinery/smartfridge/fridge = allocate(/obj/machinery/smartfridge)
	var/datum/component/logistics_interface/interface = fridge.AddComponent(/datum/component/logistics_interface)
	if(!net)
		net = new
	net.add_interface(interface)
	return interface

/**
 * Checks the accepted ids viewer's UI lists for each node against per-id can_accept_stock().
 *
 * Arguments:
 * * viewer - interface whose ui_data() is read
 * * expected - for each node in net order, the ids the fixture should accept
 *
 * Returns null when they all agree, or what differs.
 */
/datum/unit_test/room_test/logistics_fridges/proc/accepted_mismatch(datum/component/logistics_interface/viewer, list/expected)
	var/list/data = viewer.ui_data(null)
	var/list/net_ids = list()
	for(var/list/entry as anything in data["net_stock"])
		net_ids += entry["id"]
	var/list/nodes = data["nodes"]
	if(length(nodes) != length(expected))
		return "the UI lists [length(nodes)] nodes, the test expects [length(expected)]"
	for(var/i in 1 to length(nodes))
		var/datum/component/logistics_interface/interface = net.interfaces[i]
		var/list/oracle = list()
		for(var/stock_id in net_ids)
			if(interface.adapter.can_accept_stock(stock_id))
				oracle += stock_id
		var/oracle_text = jointext(oracle, ",")
		if(length(oracle ^ expected[i]))
			return "fixture: node [i] can_accept_stock() accepts [oracle_text], the test expects [jointext(expected[i], ",")]"
		var/list/node = nodes[i]
		var/accepted_text = jointext(node["accepted"], ",")
		if(accepted_text != oracle_text)
			return "node [i]: the UI lists [accepted_text], can_accept_stock() accepts [oracle_text]"
		var/direct_text = jointext(interface.adapter.get_accepted_stock_ids(net_ids), ",")
		if(direct_text != oracle_text)
			return "node [i]: get_accepted_stock_ids() without a snapshot gives [direct_text], can_accept_stock() accepts [oracle_text]"
	return null

/// A fridge scan reuses the sheet stock id map instead of building it again.
/datum/unit_test/room_test/logistics_fridges/sheet_map_built_once

/datum/unit_test/room_test/logistics_fridges/sheet_map_built_once/Run()
	var/datum/component/logistics_interface/node = add_node()
	TEST_ASSERT(isturf(node.adapter.host.loc), "the fridge must stand on a turf: its Destroy() drops its contents there")
	allocate(/obj/item/stack/sheet/metal, node.adapter.host, 5, FALSE)
	var/list/before = logistics_sheet_stock_ids()
	var/amount = node.adapter.get_amount("[/obj/item/stack/sheet/metal]")
	TEST_ASSERT_EQUAL(amount, 5, "metal sheets in the fridge")
	TEST_ASSERT(logistics_sheet_stock_ids() == before, "the sheet stock id map was built again during a scan")

/// The single-pass snapshot gives the stock, fill percent and amounts the separate reads give.
/datum/unit_test/room_test/logistics_fridges/snapshot_matches_reads

/datum/unit_test/room_test/logistics_fridges/snapshot_matches_reads/Run()
	var/datum/component/logistics_interface/node = add_node()
	var/obj/machinery/smartfridge/fridge = node.adapter.host
	TEST_ASSERT(isturf(fridge.loc), "the fridge must stand on a turf: its Destroy() drops its contents there")
	allocate(/obj/item/stack/sheet/metal, fridge, 7, FALSE)
	allocate(/obj/item/stack/sheet/metal/fifty, fridge, 3, FALSE)
	allocate(/obj/item/stack/rods, fridge, 4, FALSE)
	allocate(/obj/item/stack/medical/bruise_pack, fridge, 2, FALSE)
	allocate(/obj/item/pen, fridge)
	allocate(/obj/item/pen, fridge)
	fridge.max_n_of_items = 10

	var/list/snapshot = node.adapter.read_stock_snapshot()
	var/list/read_amounts = list()
	for(var/stock_id in snapshot["amounts"])
		read_amounts[stock_id] = node.adapter.get_amount(stock_id)
	var/from_snapshot = json_encode(list(snapshot["stock"], snapshot["fill_percent"], snapshot["amounts"]))
	var/from_reads = json_encode(list(node.adapter.list_stock(), node.adapter.get_fill_percent(), read_amounts))
	TEST_ASSERT_EQUAL(from_snapshot, from_reads, "the snapshot differs from list_stock(), get_fill_percent() and get_amount()")

/// A fridge with free room accepts what it holds, even what its typecache rejects.
/datum/unit_test/room_test/logistics_fridges/accepted_stocked

/datum/unit_test/room_test/logistics_fridges/accepted_stocked/Run()
	var/datum/component/logistics_interface/stocked = add_node()
	var/datum/component/logistics_interface/other = add_node()
	TEST_ASSERT(isturf(stocked.adapter.host.loc), "the fridges must stand on a turf: their Destroy() drops their contents there")
	allocate(/obj/item/pen, stocked.adapter.host)
	allocate(/obj/item/stack/rods, stocked.adapter.host, 4, FALSE)
	allocate(/obj/item/seeds/wheat, stocked.adapter.host)
	allocate(/obj/item/stack/sheet/metal, other.adapter.host, 5, FALSE)

	var/pen_id = "[/obj/item/pen]"
	var/rods_id = "[/obj/item/stack/rods]"
	var/seeds_id = "[/obj/item/seeds/wheat]"
	var/metal_id = "[/obj/item/stack/sheet/metal]"
	TEST_ASSERT_NULL(accepted_mismatch(stocked, list(
		list(pen_id, rods_id, seeds_id),
		list(seeds_id, metal_id),
	)), "accepted ids of a stocked fridge")

/// A full fridge accepts only what its stored stacks can still take.
/datum/unit_test/room_test/logistics_fridges/accepted_full

/datum/unit_test/room_test/logistics_fridges/accepted_full/Run()
	var/datum/component/logistics_interface/full = add_node()
	var/datum/component/logistics_interface/other = add_node()
	var/obj/machinery/smartfridge/full_fridge = full.adapter.host
	TEST_ASSERT(isturf(full_fridge.loc), "the fridges must stand on a turf: their Destroy() drops their contents there")
	var/obj/item/stack/sheet/metal/metal_path = /obj/item/stack/sheet/metal
	allocate(/obj/item/stack/sheet/metal, full_fridge, initial(metal_path.max_amount), FALSE)
	allocate(/obj/item/stack/rods, full_fridge, 4, FALSE)
	allocate(/obj/item/pen, full_fridge)
	full_fridge.max_n_of_items = 2
	allocate(/obj/item/seeds/wheat, other.adapter.host)

	var/rods_id = "[/obj/item/stack/rods]"
	var/seeds_id = "[/obj/item/seeds/wheat]"
	TEST_ASSERT_EQUAL(full.adapter.get_free_sheets(), 0, "the full fridge has no free slots")
	TEST_ASSERT_NULL(accepted_mismatch(other, list(
		list(rods_id),
		list(seeds_id),
	)), "accepted ids of a full fridge")

/// An empty fridge accepts only what its typecache accepts.
/datum/unit_test/room_test/logistics_fridges/accepted_empty

/datum/unit_test/room_test/logistics_fridges/accepted_empty/Run()
	var/datum/component/logistics_interface/empty = add_node()
	var/datum/component/logistics_interface/other = add_node()
	TEST_ASSERT(isturf(other.adapter.host.loc), "the fridges must stand on a turf: their Destroy() drops their contents there")
	allocate(/obj/item/seeds/wheat, other.adapter.host)
	allocate(/obj/item/pen, other.adapter.host)
	allocate(/obj/item/stack/rods, other.adapter.host, 4, FALSE)

	var/pen_id = "[/obj/item/pen]"
	var/rods_id = "[/obj/item/stack/rods]"
	var/seeds_id = "[/obj/item/seeds/wheat]"
	TEST_ASSERT_NULL(accepted_mismatch(empty, list(
		list(seeds_id),
		list(seeds_id, pen_id, rods_id),
	)), "accepted ids of an empty fridge")

/// One UI refresh reads each fridge's contents once.
/datum/unit_test/room_test/logistics_fridges/accepted_scan_once

/datum/unit_test/room_test/logistics_fridges/accepted_scan_once/Run()
	var/list/datum/logistics_adapter/smartfridge/scan_counting/counters = list()
	for(var/i in 1 to 2)
		var/datum/component/logistics_interface/node = add_node()
		var/obj/machinery/smartfridge/fridge = node.adapter.host
		TEST_ASSERT(isturf(fridge.loc), "the fridges must stand on a turf: their Destroy() drops their contents there")
		qdel(node.adapter)
		node.adapter = new /datum/logistics_adapter/smartfridge/scan_counting(fridge)
		counters += node.adapter
	var/datum/component/logistics_interface/viewer = net.interfaces[1]
	allocate(/obj/item/pen, viewer.adapter.host)
	allocate(/obj/item/stack/rods, viewer.adapter.host, 4, FALSE)
	var/datum/component/logistics_interface/other = net.interfaces[2]
	allocate(/obj/item/seeds/wheat, other.adapter.host)
	allocate(/obj/item/stack/sheet/metal, other.adapter.host, 5, FALSE)

	var/list/data = viewer.ui_data(null)
	var/datum/logistics_adapter/smartfridge/scan_counting/viewer_counter = counters[1]
	var/datum/logistics_adapter/smartfridge/scan_counting/other_counter = counters[2]
	TEST_ASSERT(viewer_counter.scans == 1 && other_counter.scans == 1, "one refresh read the viewer's fridge [viewer_counter.scans] times and the other fridge [other_counter.scans] times")
	TEST_ASSERT_EQUAL(length(data["net_stock"]), 4, "the refresh lists the net's four stock ids")

/// The UI's stock and fill fields match the separate reads, for fridges and a material-container node.
/datum/unit_test/room_test/logistics_fridges/ui_fields_match_reads

/datum/unit_test/room_test/logistics_fridges/ui_fields_match_reads/Run()
	var/datum/component/logistics_interface/viewer = add_node()
	var/datum/component/logistics_interface/other = add_node()
	TEST_ASSERT(isturf(viewer.adapter.host.loc), "the fridges must stand on a turf: their Destroy() drops their contents there")
	allocate(/obj/item/pen, viewer.adapter.host)
	allocate(/obj/item/stack/rods, viewer.adapter.host, 4, FALSE)
	allocate(/obj/item/stack/sheet/metal, other.adapter.host, 5, FALSE)
	allocate(/obj/item/stack/sheet/glass, other.adapter.host, 3, FALSE)
	var/obj/machinery/smartfridge/viewer_fridge = viewer.adapter.host
	viewer_fridge.max_n_of_items = 4
	var/obj/machinery/autolathe/lathe = allocate(/obj/machinery/autolathe)
	var/datum/component/logistics_interface/lathe_node = lathe.AddComponent(/datum/component/logistics_interface)
	TEST_ASSERT(istype(lathe_node.adapter, /datum/logistics_adapter/material_container), "the autolathe node has no material-container adapter")
	net.add_interface(lathe_node)

	var/list/data = viewer.ui_data(null)
	TEST_ASSERT_EQUAL(json_encode(data["local_stock"]), json_encode(viewer.adapter.list_stock()), "the UI's local stock differs from list_stock()")
	TEST_ASSERT_EQUAL(data["fill_percent"], viewer.adapter.get_fill_percent(), "the UI's own fill percent differs from get_fill_percent()")
	var/list/net_ids = list()
	for(var/list/entry as anything in data["net_stock"])
		net_ids += entry["id"]
	var/list/nodes = data["nodes"]
	TEST_ASSERT_EQUAL(length(nodes), 3, "the UI lists every node")
	for(var/i in 1 to length(nodes))
		var/datum/component/logistics_interface/interface = net.interfaces[i]
		var/list/node = nodes[i]
		TEST_ASSERT_EQUAL(node["fill_percent"], interface.adapter.get_fill_percent(), "node [i]: the UI's fill percent differs from get_fill_percent()")
		var/list/oracle = list()
		for(var/stock_id in net_ids)
			if(interface.adapter.can_accept_stock(stock_id))
				oracle += stock_id
		TEST_ASSERT_EQUAL(jointext(node["accepted"], ","), jointext(oracle, ","), "node [i]: the UI's accepted ids differ from can_accept_stock()")
	var/list/lathe_entry = nodes[3]
	TEST_ASSERT(length(lathe_entry["accepted"]), "the autolathe accepts none of the net's sheets, so the test does not reach its accepted ids")
