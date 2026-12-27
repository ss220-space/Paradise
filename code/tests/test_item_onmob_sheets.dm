/// Checks that the items of one type share one `onmob_sheets` list, and that changing one item's sheets, directly or by
/// recolouring it, leaves the other items of its type unchanged.
/datum/unit_test/item_onmob_sheets_shared

/datum/unit_test/item_onmob_sheets_shared/Run()
	var/obj/item/clothing/head/first = allocate(/obj/item/clothing/head)
	var/obj/item/clothing/head/second = allocate(/obj/item/clothing/head)
	TEST_ASSERT(first.onmob_sheets == second.onmob_sheets, "two items of one type hold separate onmob_sheets lists")
	var/list/shared = second.onmob_sheets
	var/old_head = shared[ITEM_SLOT_HEAD_STRING]
	var/new_head = 'icons/mob/custom_synthetic/custom_head.dmi'
	first.set_onmob_sheet(ITEM_SLOT_HEAD_STRING, new_head)
	TEST_ASSERT_EQUAL(first.onmob_sheets[ITEM_SLOT_HEAD_STRING], new_head, "set_onmob_sheet() did not set the sheet")
	TEST_ASSERT_EQUAL(shared[ITEM_SLOT_HEAD_STRING], old_head, "a change to one item's sheet changed the list its type shares")
	TEST_ASSERT(second.onmob_sheets == shared, "an item lost its type's shared list when another item changed")

	// An item that owns its list and is then given another one (chameleon, washing machine) must copy that one too.
	var/obj/item/clothing/head/donor = allocate(/obj/item/clothing/head)
	first.onmob_sheets = donor.onmob_sheets
	first.set_onmob_sheet(ITEM_SLOT_HEAD_STRING, new_head)
	TEST_ASSERT_EQUAL(first.onmob_sheets[ITEM_SLOT_HEAD_STRING], new_head, "set_onmob_sheet() wrote into a list the item no longer uses")
	TEST_ASSERT_EQUAL(donor.onmob_sheets[ITEM_SLOT_HEAD_STRING], old_head, "set_onmob_sheet() changed a list given to the item by another")

	var/obj/item/clothing/under/color/black/plain = allocate(/obj/item/clothing/under/color/black)
	var/obj/item/clothing/under/color/black/dyed = allocate(/obj/item/clothing/under/color/black)
	var/old_uniform = plain.onmob_sheets[ITEM_SLOT_CLOTH_INNER_STRING]
	dyed.set_greyscale_colors("#ff0000")
	TEST_ASSERT_NOTEQUAL(dyed.onmob_sheets[ITEM_SLOT_CLOTH_INNER_STRING], old_uniform, "recolouring did not change the worn sheet")
	TEST_ASSERT_EQUAL(plain.onmob_sheets[ITEM_SLOT_CLOTH_INNER_STRING], old_uniform, "recolouring one item changed another item of its type")
