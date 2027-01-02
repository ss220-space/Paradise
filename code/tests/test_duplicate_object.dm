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
	/// An alist, so numeric keys hold values.
	var/alist/numbered_values

#define DUPLICATE_OBJECT_INIT_TRAIT "duplicate_object_init_trait"
#define DUPLICATE_OBJECT_LATE_TRAIT "duplicate_object_late_trait"
#define DUPLICATE_OBJECT_OVERLAY_STATE "duplicate_object_test"

/obj/item/duplicate_object_test_item/Initialize(mapload)
	. = ..()
	own_datums = list(new /datum)
	ADD_TRAIT(src, DUPLICATE_OBJECT_INIT_TRAIT, INNATE_TRAIT)

/obj/item/duplicate_object_test_item/Destroy()
	self_holding?.Cut()
	QDEL_LIST_CONTENTS(own_datums)
	return ..()

/// A perfect copy takes lists of plain values by value, leaves out lists that hold a datum at any depth, and keeps its own lists of datums.
/datum/unit_test/duplicate_object_list_vars

/datum/unit_test/duplicate_object_list_vars/Run()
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
	if(length(copy.own_datums) != 1)
		TEST_FAIL("A perfect copy lost the datums it made in Initialize to its original's empty list")
	qdel(key_datum)
	qdel(value_datum)

/// A perfect copy has its original's traits, its own trait source lists, and the traits its own Initialize gave it.
/datum/unit_test/duplicate_object_traits

/datum/unit_test/duplicate_object_traits/Run()
	var/obj/item/duplicate_object_test_item/original = allocate(/obj/item/duplicate_object_test_item)
	ADD_TRAIT(original, DUPLICATE_OBJECT_LATE_TRAIT, INNATE_TRAIT)

	var/obj/item/duplicate_object_test_item/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	LAZYADD(allocated, copy)

	if(!HAS_TRAIT_FROM(copy, DUPLICATE_OBJECT_LATE_TRAIT, INNATE_TRAIT))
		TEST_FAIL("A perfect copy lacks a trait its original got after Initialize")
	var/list/late_sources = LAZYACCESS(copy._status_traits, DUPLICATE_OBJECT_LATE_TRAIT)
	if(late_sources && late_sources == original._status_traits[DUPLICATE_OBJECT_LATE_TRAIT])
		TEST_FAIL("A perfect copy shares its original's source list of a trait added after Initialize")
	var/list/init_sources = LAZYACCESS(copy._status_traits, DUPLICATE_OBJECT_INIT_TRAIT)
	if(length(init_sources) != 1 || !(INNATE_TRAIT in init_sources))
		TEST_FAIL("A perfect copy has the wrong sources for a trait both its Initialize and its original gave it: [json_encode(init_sources)]")
	if(init_sources && init_sources == original._status_traits[DUPLICATE_OBJECT_INIT_TRAIT])
		TEST_FAIL("A perfect copy shares its original's source list of a trait from Initialize")

	REMOVE_TRAIT(original, DUPLICATE_OBJECT_LATE_TRAIT, INNATE_TRAIT)
	if(!HAS_TRAIT_FROM(copy, DUPLICATE_OBJECT_LATE_TRAIT, INNATE_TRAIT))
		TEST_FAIL("Removing a trait from the original removed it from its perfect copy")

/// A perfect copy of an atom with overlays keeps them. `overlays` is a special list, which `list_holds_datum()` walks by element only.
/datum/unit_test/duplicate_object_overlays

/datum/unit_test/duplicate_object_overlays/Run()
	var/obj/item/duplicate_object_test_item/original = allocate(/obj/item/duplicate_object_test_item)
	original.add_overlay(mutable_appearance('icons/effects/effects.dmi', DUPLICATE_OBJECT_OVERLAY_STATE))
	TEST_ASSERT(has_test_overlay(original), "The original has no test overlay, so this test checks nothing")

	var/obj/item/duplicate_object_test_item/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	LAZYADD(allocated, copy)

	TEST_ASSERT(has_test_overlay(copy), "A perfect copy did not keep the overlay its original got after Initialize")

/// Returns TRUE when the atom's overlays hold the overlay this test adds.
/datum/unit_test/duplicate_object_overlays/proc/has_test_overlay(atom/checked)
	for(var/mutable_appearance/overlay as anything in checked.overlays)
		if(overlay.icon_state == DUPLICATE_OBJECT_OVERLAY_STATE)
			return TRUE
	return FALSE

/// A datum under a numeric key of an alist counts as held, so a perfect copy doesn't take the alist.
/datum/unit_test/duplicate_object_alist

/datum/unit_test/duplicate_object_alist/Run()
	var/obj/item/duplicate_object_test_item/original = allocate(/obj/item/duplicate_object_test_item)
	var/datum/value_datum = new
	original.numbered_values = alist()
	original.numbered_values[1] = value_datum

	var/obj/item/duplicate_object_test_item/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	LAZYADD(allocated, copy)

	if(!list_holds_datum(original.numbered_values))
		TEST_FAIL("list_holds_datum() missed a datum under a numeric key of an alist")
	if(copy.numbered_values)
		TEST_FAIL("A perfect copy took an alist that holds a datum under a numeric key")
	original.numbered_values = null
	qdel(value_datum)

#undef DUPLICATE_OBJECT_INIT_TRAIT
#undef DUPLICATE_OBJECT_LATE_TRAIT
#undef DUPLICATE_OBJECT_OVERLAY_STATE
