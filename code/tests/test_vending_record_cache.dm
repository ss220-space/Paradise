/// Checks that the vending record text, cached once per product type, matches what a fresh instance of that type gives,
/// and that machines share the cached text instead of making their own instance.
/datum/unit_test/vending_record_text_cache
	/// Product types that pick their name or description at random in Initialize(), so a fresh instance can differ from the cached one.
	var/list/random_text_types = list(
		/obj/item/reagent_containers/cup/glass/mug/novelty,
		/obj/item/reagent_containers/food/snacks/donut,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/storage/fancy/cigarettes/cigpack_carp,
		/obj/item/storage/fancy/cigarettes/cigpack_med,
		/obj/item/storage/fancy/cigarettes/cigpack_midori,
		/obj/item/storage/fancy/cigarettes/cigpack_richard,
		/obj/item/storage/fancy/cigarettes/cigpack_robust,
		/obj/item/storage/fancy/cigarettes/cigpack_robustgold,
		/obj/item/storage/fancy/cigarettes/cigpack_syndicate,
		/obj/item/storage/fancy/cigarettes/cigpack_uplift,
		/obj/item/storage/fancy/cigarettes/dromedaryco,
		/obj/item/storage/fancy/cigarettes/syndicate,
	)
	/// A machine whose shared text cache gets the probe, cleared in Destroy()
	var/obj/machinery/vending/probe_machine

/datum/unit_test/vending_record_text_cache/Destroy()
	if(probe_machine)
		probe_machine.product_text_cache -= /obj/item/vending_record_probe
		probe_machine = null
	return ..()

/datum/unit_test/vending_record_text_cache/Run()
	var/list/checked_types = list()
	for(var/vending_type in subtypesof(/obj/machinery/vending))
		var/obj/machinery/vending/machine = allocate(vending_type)
		for(var/datum/data/vending_product/record as anything in machine.product_records + machine.hidden_records + machine.premium_records)
			var/typepath = record.product_path
			if(checked_types[typepath] || (typepath in random_text_types))
				continue
			checked_types[typepath] = TRUE
			check_record(record, machine)
	TEST_ASSERT(length(checked_types), "no vending machine has a product record")

	var/obj/machinery/vending/first = allocate(/obj/machinery/vending/cigarette)
	var/obj/machinery/vending/second = allocate(/obj/machinery/vending/cigarette)

	// Only the probe's counter proves the second machine made no instance: random text can match by chance.
	probe_machine = first
	first.product_text_cache -= /obj/item/vending_record_probe
	var/made_before = /obj/item/vending_record_probe::made
	var/list/probe_records = list()
	first.build_inventory(list(/obj/item/vending_record_probe = 1), probe_records, list())
	second.build_inventory(list(/obj/item/vending_record_probe = 1), probe_records, list())
	QDEL_LIST_CONTENTS(probe_records)
	TEST_ASSERT_EQUAL(/obj/item/vending_record_probe::made - made_before, 1, "probe instances made by two machines")

	var/list/first_records = list()
	var/list/second_records = list()
	first.build_inventory(random_text_types, first_records, list())
	second.build_inventory(random_text_types, second_records, list())
	TEST_ASSERT_EQUAL(length(first_records), length(random_text_types), "records built from the random text types")
	TEST_ASSERT_EQUAL(length(second_records), length(random_text_types), "records built from the random text types")
	for(var/i in 1 to length(first_records))
		var/datum/data/vending_product/first_record = first_records[i]
		var/datum/data/vending_product/second_record = second_records[i]
		var/first_text = "[first_record.name]|[first_record.short_name]|[first_record.desc]"
		var/second_text = "[second_record.name]|[second_record.short_name]|[second_record.desc]"
		if(first_text != second_text)
			TEST_FAIL("[first_record.product_path]: two machines show different text, the cache was not used: \"[first_text]\" and \"[second_text]\"")
	QDEL_LIST_CONTENTS(first_records)
	QDEL_LIST_CONTENTS(second_records)

/// Fails if the record's text differs from a fresh instance of its product made inside the machine.
/datum/unit_test/vending_record_text_cache/proc/check_record(datum/data/vending_product/record, obj/machinery/vending/machine)
	var/typepath = record.product_path
	var/obj/item/fresh = new typepath(machine)
	var/expected_name = DECLENT_RU_CAP(fresh, NOMINATIVE)
	var/expected_short_name = capitalize(fresh.get_short_name())
	var/expected_desc = fresh.desc
	var/expected_colorable = !!(fresh.greyscale_config && fresh.greyscale_colors)
	qdel(fresh)
	if(record.name != expected_name)
		TEST_FAIL("[typepath]: record name \"[record.name]\", a fresh instance gives \"[expected_name]\"")
	if(record.short_name != expected_short_name)
		TEST_FAIL("[typepath]: record short_name \"[record.short_name]\", a fresh instance gives \"[expected_short_name]\"")
	if(record.desc != expected_desc)
		TEST_FAIL("[typepath]: record desc \"[record.desc]\", a fresh instance gives \"[expected_desc]\"")
	if(record.colorable != expected_colorable)
		TEST_FAIL("[typepath]: record colorable [record.colorable], a fresh instance gives [expected_colorable]")

/// Checks that the vending UI static data shows each record, in its own group, with the record's text, and makes no product instances.
/datum/unit_test/vending_static_data_uses_records
	/// The machine under test, whose records get UIDs and are deleted in Destroy()
	var/obj/machinery/vending/machine

/datum/unit_test/vending_static_data_uses_records/Destroy()
	// The machine's Destroy() leaves its records alone, and only a record's own Destroy() takes its UID out of the registry.
	if(machine)
		machine.product_text_cache -= /obj/item/vending_record_probe
		QDEL_LIST_CONTENTS(machine.product_records)
		QDEL_LIST_CONTENTS(machine.hidden_records)
		QDEL_LIST_CONTENTS(machine.premium_records)
		machine = null
	return ..()

/datum/unit_test/vending_static_data_uses_records/Run()
	machine = allocate(/obj/machinery/vending/cigarette)
	// A probe record in each group keeps every group's checks running whatever the machine stocks.
	machine.build_inventory(list(/obj/item/vending_record_probe = 1), machine.hidden_records, list(), premium = TRUE)
	machine.build_inventory(list(/obj/item/vending_record_probe = 1), machine.premium_records, list(), premium = TRUE)
	machine.build_inventory(list(/obj/item/vending_record_probe = 1), machine.product_records, list())
	// Every other record matches the text cache and no cigarette product is colorable, so the probe record differs from both.
	var/datum/data/vending_product/probe_record = machine.product_records[length(machine.product_records)]
	probe_record.name = "probe record name"
	probe_record.short_name = "probe record short name"
	probe_record.desc = "probe record desc"
	probe_record.colorable = TRUE
	var/made_before = /obj/item/vending_record_probe::made
	var/items_before = count_items()
	var/list/data = machine.ui_static_data(null)
	var/items_after = count_items()
	if(items_after != items_before)
		TEST_FAIL("building the UI static data changed the number of items in the world from [items_before] to [items_after]")
	if(/obj/item/vending_record_probe::made != made_before)
		TEST_FAIL("building the UI static data made [/obj/item/vending_record_probe::made - made_before] product instances")

	var/list/groups = list(
		"product_records" = machine.product_records,
		"hidden_records" = machine.hidden_records,
		"premium_records" = machine.premium_records,
	)
	for(var/group in groups)
		var/list/records = groups[group]
		var/list/static_records = data[group]
		TEST_ASSERT(length(records), "the cigarette machine has no [group]")
		TEST_ASSERT_EQUAL(length(static_records), length(records), "[group] in the static data")
		for(var/i in 1 to length(records))
			check_static_record(static_records[i], records[i], group)

/// Fails unless a static data entry names the record and shows its text and its type's icon
/datum/unit_test/vending_static_data_uses_records/proc/check_static_record(list/static_record, datum/data/vending_product/record, group)
	if(static_record["ref"] != record.UID())
		TEST_FAIL("[group]: [record.product_path] is not where its record is in the machine")
		return
	var/obj/item/item_type = record.product_path
	if(static_record["name"] != record.name)
		TEST_FAIL("[record.product_path]: static data name \"[static_record["name"]]\", record name \"[record.name]\"")
	if(static_record["short_name"] != record.short_name)
		TEST_FAIL("[record.product_path]: static data short_name \"[static_record["short_name"]]\", record short_name \"[record.short_name]\"")
	if(static_record["desc"] != record.desc)
		TEST_FAIL("[record.product_path]: static data desc \"[static_record["desc"]]\", record desc \"[record.desc]\"")
	if(static_record["colorable"] != record.colorable)
		TEST_FAIL("[record.product_path]: static data colorable [static_record["colorable"]], record colorable [record.colorable]")
	if(static_record["icon"] != initial(item_type.icon) || static_record["icon_state"] != initial(item_type.icon_state))
		TEST_FAIL("[record.product_path]: static data icon [static_record["icon"]] \"[static_record["icon_state"]]\" differs from its type")

/// Returns the number of items in the world, including ones in nullspace.
/datum/unit_test/vending_static_data_uses_records/proc/count_items()
	var/count = 0
	for(var/obj/item/item in world)
		count++
	return count

/// A vending product that counts how many were made, so a test sees one made and deleted in the same call
/obj/item/vending_record_probe
	name = "vending record probe"
	/// How many of this item were made this round
	var/static/made = 0

/obj/item/vending_record_probe/Initialize(mapload)
	. = ..()
	made++
