/// The holodeck perfect-copies template items and deletes the copies. Deleting a copy must not delete or unregister what the template holds.
/datum/unit_test/duplicate_object_keeps_original_datums

/datum/unit_test/duplicate_object_keeps_original_datums/Run()
	var/obj/item/clothing/mask/gas/owl_mask/original = allocate(/obj/item/clothing/mask/gas/owl_mask)
	TEST_ASSERT_EQUAL(LAZYLEN(original.gas_filters), 1, "The owl mask has no gas filter, so this test checks nothing")
	TEST_ASSERT_EQUAL(LAZYLEN(original.actions), 1, "The owl mask has no action, so this test checks nothing")
	var/obj/item/gas_filter/filter = original.gas_filters[1]
	var/datum/action/hoot = original.actions[1]

	var/obj/item/clothing/mask/gas/owl_mask/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	LAZYADD(allocated, copy)
	qdel(copy)

	if(QDELETED(filter) || !(filter in original.gas_filters))
		TEST_FAIL("Deleting a perfect copy deleted its original's gas filter or took it out of the original's list")
	if(QDELETED(hoot) || !(hoot in original.actions))
		TEST_FAIL("Deleting a perfect copy deleted its original's action or took it out of the original's list")
	var/list/hoot_procs = LAZYACCESS(original._signal_procs, hoot)
	if(!LAZYACCESS(hoot_procs, COMSIG_QDELETING))
		TEST_FAIL("Deleting a perfect copy unregistered its original's handler for its action's deletion")

/// A test-only item with one list var for each kind of content that `DuplicateObject` tells apart.
/obj/item/duplicate_object_test_item
	/// Numbers and strings only.
	var/list/plain_values
	/// Holds itself as an element.
	var/list/self_holding
	/// Holds a list whose key is a datum.
	var/list/nested_datum_key
	/// Holds a list whose value is a datum.
	var/list/nested_datum_value
	/// Datums each item makes for itself in Initialize.
	var/list/own_datums

/obj/item/duplicate_object_test_item/Initialize(mapload)
	. = ..()
	own_datums = list(new /datum)

/obj/item/duplicate_object_test_item/Destroy()
	self_holding?.Cut()
	QDEL_LIST_CONTENTS(own_datums)
	return ..()

/// A perfect copy takes lists of plain values by value, leaves out lists that hold a datum at any depth, and keeps its own lists of datums.
/datum/unit_test/duplicate_object_list_vars

/datum/unit_test/duplicate_object_list_vars/Run()
	var/test_trait = "duplicate_object_test_trait"
	var/obj/item/duplicate_object_test_item/original = allocate(/obj/item/duplicate_object_test_item)
	original.plain_values = list(10, "two", "three" = 3)
	original.self_holding = list("self")
	original.self_holding += list(original.self_holding)
	var/datum/key_datum = new
	var/datum/value_datum = new
	var/list/key_holder = list()
	key_holder[key_datum] = TRUE
	original.nested_datum_key = list(key_holder)
	original.nested_datum_value = list("holder" = list("datum" = value_datum))
	QDEL_LIST_CONTENTS(original.own_datums)
	ADD_TRAIT(original, test_trait, INNATE_TRAIT)

	var/obj/item/duplicate_object_test_item/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	LAZYADD(allocated, copy)

	if(length(copy.plain_values) != 3 || copy.plain_values[1] != 10 || copy.plain_values[2] != "two" || copy.plain_values["three"] != 3)
		TEST_FAIL("A perfect copy did not copy a list of numbers and strings")
	if(copy.plain_values == original.plain_values)
		TEST_FAIL("A perfect copy shares its original's list of numbers and strings")
	if(length(copy.self_holding) != 2)
		TEST_FAIL("A perfect copy did not copy a list that holds itself")
	if(copy.nested_datum_key)
		TEST_FAIL("A perfect copy took a list that holds a datum as a nested key")
	if(copy.nested_datum_value)
		TEST_FAIL("A perfect copy took a list that holds a datum as a nested value")
	var/list/trait_sources = LAZYACCESS(copy._status_traits, test_trait)
	if(trait_sources && trait_sources == original._status_traits[test_trait])
		TEST_FAIL("A perfect copy shares its original's trait source list")
	if(length(copy.own_datums) != 1)
		TEST_FAIL("A perfect copy lost the datums it made in Initialize to its original's empty list")
	qdel(key_datum)
	qdel(value_datum)
