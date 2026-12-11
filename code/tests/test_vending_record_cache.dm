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

	// Without the cache each machine shows the text of its own random instance, and these would differ
	var/obj/machinery/vending/first = allocate(/obj/machinery/vending/cigarette)
	var/obj/machinery/vending/second = allocate(/obj/machinery/vending/cigarette)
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
