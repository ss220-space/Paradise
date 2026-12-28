/// VV finds a list only through its owner's var and a path of positions, and only while the owner shows that var.
/datum/unit_test/vv_list_address

/datum/unit_test/vv_list_address/Run()
	var/datum/vv_list_address_test_target/target = new
	var/address = VV_LIST_ADDRESS(target, "items")
	var/list/found_items = vv_locate_list(address)
	var/list/found_nested = vv_locate_list(VV_LIST_ADDRESS_STEP(address, "1"))
	var/list/found_assoc = vv_locate_list(VV_LIST_ADDRESS_STEP(address, "a2"))
	var/found_text_key = vv_locate_list(VV_LIST_ADDRESS_STEP(address, "2"))
	var/found_out_of_range = vv_locate_list(VV_LIST_ADDRESS_STEP(address, "3"))
	var/found_padded = vv_locate_list(VV_LIST_ADDRESS_STEP(address, "01"))
	var/found_hidden = vv_locate_list(VV_LIST_ADDRESS(target, "hidden_items"))
	var/found_by_ref = locate_vv_href(text_ref(target.items))
	var/found_protected_global = vv_locate_list(VV_LIST_ADDRESS(GLOB, "VVlocked"))
	var/found_vars = vv_locate_list(VV_LIST_ADDRESS(target, "vars"))
	var/found_by_loose_owner = vv_locate_list("[VV_LIST_ADDRESS_PREFIX][text_ref(target)]'x[VV_LIST_ADDRESS_SEP]items")
	var/var_address_is_var = vv_list_address_is_var(address)
	var/nested_address_is_var = vv_list_address_is_var(VV_LIST_ADDRESS_STEP(address, "1"))
	var/vars_row = target.vv_get_var("vars")
	var/row = debug_variable("items", target.items, 0, target)
	var/var_item_row = debug_variable(1, null, 1, target.items, owner_address = address)
	var/nested_item_row = debug_variable(1, null, 1, target.items[1], owner_address = VV_LIST_ADDRESS_STEP(address, "1"))
	var/items_ref = text_ref(target.items)
	var/list/items = target.items
	var/change_kept = vv_list_var_change(target, "items", items)
	var/change_replaced = vv_list_var_change(target, "items", list())
	var/change_owner_only = vv_list_var_change(target, "items", null)
	var/obj/filtered = allocate(/obj)
	filtered.filters += filter(type = "blur", size = 1)
	var/change_filters = vv_list_var_change(filtered, "filters", filtered.filters)
	qdel(target)
	var/change_deleted = vv_list_var_change(target, "items", items)
	var/change_deleted_owner_only = vv_list_var_change(target, "items", null)

	TEST_ASSERT(found_items == items, "A readable list var was not found by its address")
	TEST_ASSERT(found_nested == items[1], "A nested list was not found by its position")
	TEST_ASSERT(found_assoc == items["key"], "An associated list was not found by its key's position")
	TEST_ASSERT_NULL(found_text_key, "A text key was returned as a list")
	TEST_ASSERT_NULL(found_out_of_range, "A position past the end was accepted")
	TEST_ASSERT_NULL(found_padded, "A position written in a non-canonical form was accepted")
	TEST_ASSERT_NULL(found_hidden, "A list var hidden by can_vv_get was found")
	TEST_ASSERT_NULL(found_by_ref, "A list was found by its \\ref")
	TEST_ASSERT_NULL(found_protected_global, "A protected global list was found")
	TEST_ASSERT_NULL(found_vars, "The vars list, which holds hidden values, was found")
	TEST_ASSERT_NULL(found_by_loose_owner, "A list was found through an owner part that isn't exactly the owner's UID")
	TEST_ASSERT(var_address_is_var, "The address of a var isn't taken as one")
	TEST_ASSERT(!nested_address_is_var, "The address of a nested list is taken as a var's")
	TEST_ASSERT(!findtext(vars_row, "Vars=~"), "The vars row links a list address")
	TEST_ASSERT(findtext(row, "Vars=[address]"), "The VV row doesn't link the list by its address")
	TEST_ASSERT(!findtext(row, items_ref), "The VV row links the list by its \\ref")
	TEST_ASSERT(findtext(var_item_row, VV_HK_LIST_EDIT) && !findtext(var_item_row, "(READ ONLY)"), "An item of a list var has no edit links")
	TEST_ASSERT(findtext(nested_item_row, "(READ ONLY)") && !findtext(nested_item_row, VV_HK_LIST_EDIT), "An item of a nested list has edit links")
	TEST_ASSERT_NULL(change_kept, "An edit of the list the var still holds is refused")
	TEST_ASSERT_NOTNULL(change_replaced, "An edit of a list the var no longer holds is written back")
	TEST_ASSERT_NULL(change_filters, "An edit of an atom's filters is refused, though each read of them gives a new list")
	TEST_ASSERT_NOTNULL(change_deleted, "An edit is written back to a deleted owner")
	TEST_ASSERT_NULL(change_owner_only, "An owner-only check refuses a live owner")
	TEST_ASSERT_NOTNULL(change_deleted_owner_only, "An owner-only check passes a deleted owner")

/// A datum with a readable list var and a list var its `can_vv_get` hides. It shows `vars`, as mobs and clients do.
/datum/vv_list_address_test_target
	/// Readable through VV: a nested list, then a key with an associated list.
	var/list/items = list(list("nested"), "key" = list(1))
	/// Hidden by `can_vv_get`.
	var/list/hidden_items = list("hidden")

/datum/vv_list_address_test_target/can_vv_get(var_name)
	if(var_name == NAMEOF(src, hidden_items))
		return FALSE
	// The base datum hides `vars`; showing it here leaves only the address checks to refuse it.
	if(var_name == "vars")
		return TRUE
	return ..()
