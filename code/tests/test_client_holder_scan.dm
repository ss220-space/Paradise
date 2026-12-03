#ifdef LIVE_REFERENCE_HUNT
/// Checks [/datum/holder_scan] and [/datum/holder_scan_plan]: every holder kind is found, the depth limit and the budget hold, a scan split into slices covers every var once, and a var too big for a slice is skipped.
/datum/unit_test/client_holder_scan

/// A stand-in for GLOB or a subsystem: a root whose vars the scan reads.
/datum/holder_scan_test_root
	var/datum/held
	var/list/nested
	var/list/assoc
	var/alist/number_keys
	var/list/at_depth_limit
	var/list/past_depth_limit
	var/list/plain_numbers
	var/list/big

/// A root with one var too big for a small slice.
/datum/holder_scan_test_big_root
	var/list/many

/// A root of two vars; the budget cuts a slice in the second.
/datum/holder_scan_test_partial_root
	var/list/first
	var/list/second

/// A root that holds BYOND's built-in lists, whose values cannot be read by key.
/datum/holder_scan_test_special_root
	var/list/special

/// A scan that runtimes on one path, as a stand-in for a list shape the scan does not handle.
/datum/holder_scan/holder_scan_test_runtime

/datum/holder_scan/holder_scan_test_runtime/check_value(value, path, depth)
	if(path == "ROOT.held")
		CRASH("holder scan test runtime")
	return ..()

/datum/unit_test/client_holder_scan/Run()
	var/datum/target = new
	var/datum/holder_scan_test_root/root = new
	root.held = target
	root.nested = list("a", list("b", target))
	root.assoc = list("key" = target)
	root.number_keys = alist()
	root.number_keys[5] = target
	root.at_depth_limit = list(list(list(list(target))))
	root.past_depth_limit = list(list(list(list(list(target)))))
	// Read as an index, 7 would be out of bounds and runtime.
	root.plain_numbers = list(7)
	// Longer than the big-list limit below: checked with `in`, not walked.
	root.big = list(1, 2, 3, target)
	var/list/expected = list(
		"ROOT.held",
		"ROOT.nested\[2\]\[2\]",
		"ROOT.assoc\[1\].value",
		"ROOT.number_keys\[1\].value",
		"ROOT.at_depth_limit\[1\]\[1\]\[1\]\[1\]",
		"ROOT.big\[in\]",
	)

	// One slice with room for everything.
	var/datum/holder_scan_plan/plan = new
	plan.add_root("ROOT", root)
	var/datum/holder_scan/scan = plan.run_slice(target, 1000, 4, 3)
	for(var/path in expected)
		TEST_ASSERT(path in scan.found, "holder scan missed [path]; found: [jointext(scan.found, ",")]")
	TEST_ASSERT_EQUAL(length(scan.found), length(expected), "holder scan found: [jointext(scan.found, ",")]")
	TEST_ASSERT(!scan.budget_hit, "holder scan hit a budget of 1000 entries")
	TEST_ASSERT(plan.is_complete(), "holder scan plan not complete after one large slice")
	TEST_ASSERT_EQUAL(length(scan.big_lists), 1, "holder scan big lists: [jointext(scan.big_lists, ",")]")
	// Plain lists, alists and assoc lists read every value they hold; only built-in lists may be unread.
	TEST_ASSERT_EQUAL(length(scan.unread), 0, "holder scan unread lists: [jointext(scan.unread, ",")]")

	// Small slices: together they find the same holders.
	var/datum/holder_scan_plan/sliced_plan = new
	sliced_plan.add_root("ROOT", root)
	var/list/sliced_found = list()
	var/list/sliced_unread = list()
	while(!sliced_plan.is_complete() && sliced_plan.slices < 100)
		var/datum/holder_scan/slice = sliced_plan.run_slice(target, 8, 4, 3)
		sliced_found += slice.found
		sliced_unread += slice.unread
	TEST_ASSERT_EQUAL(length(sliced_unread), 0, "sliced holder scan unread lists: [jointext(sliced_unread, ",")]")
	TEST_ASSERT(sliced_plan.is_complete(), "sliced holder scan did not finish in 100 slices")
	TEST_ASSERT(sliced_plan.slices > 1, "a budget of 8 entries should need more than one slice")
	TEST_ASSERT_EQUAL(length(sliced_plan.too_big), 0, "sliced holder scan too big: [jointext(sliced_plan.too_big, ",")]")
	for(var/path in expected)
		TEST_ASSERT(path in sliced_found, "sliced holder scan missed [path]; found: [jointext(sliced_found, ",")]")

	// The budget stops a slice in its second unit. Each slice runs for another client: the hit stays in its slice, and the big and unread lists of the cut unit are left to the next slice.
	var/datum/target_next = new
	var/obj/item/cut_holder = new(null)
	new /obj/item(cut_holder)
	new /obj/item(cut_holder)
	var/datum/holder_scan_test_partial_root/partial_root = new
	partial_root.first = list(list(1, 2, 3, 4, 5, 6, 7, 8), cut_holder.contents)
	partial_root.second = list(target, list(1, 2, 3, 4, 5, 6, 7, 8), cut_holder.contents, 1, 2, 3, target_next)
	var/datum/holder_scan_plan/partial_plan = new
	partial_plan.unit_roots = list(partial_root, partial_root)
	partial_plan.unit_vars = list("first", "second")
	partial_plan.unit_paths = list("PARTIAL.first", "PARTIAL.second")
	var/datum/holder_scan/partial_slice = partial_plan.run_slice(target, 15, 4, 7)
	TEST_ASSERT_EQUAL(partial_plan.cursor, 2, "the budget did not stop the slice in its second unit (checked [partial_slice.checked])")
	TEST_ASSERT_EQUAL(jointext(partial_slice.found, ","), "PARTIAL.second\[1\]", "a slice lost its client's hit in a unit the next slice scans again")
	TEST_ASSERT_EQUAL(jointext(partial_slice.big_lists, ","), "PARTIAL.first\[1\]", "big lists of a slice cut in its second unit")
	TEST_ASSERT_EQUAL(jointext(partial_slice.unread, ","), "PARTIAL.first\[2\]", "unread lists of a slice cut in its second unit")
	var/datum/holder_scan/partial_rescan = partial_plan.run_slice(target_next, 100, 4, 7)
	TEST_ASSERT_EQUAL(jointext(partial_rescan.found, ","), "PARTIAL.second\[7\]", "the slice that scans the unit again")
	TEST_ASSERT_EQUAL(jointext(partial_rescan.big_lists, ","), "PARTIAL.second\[2\]", "big lists of the slice that scans the unit again")
	TEST_ASSERT_EQUAL(jointext(partial_rescan.unread, ","), "PARTIAL.second\[3\]", "unread lists of the slice that scans the unit again")
	qdel(cut_holder)

	// A unit too big for a whole slice is never scanned again, so it keeps what it recorded.
	var/datum/holder_scan_test_partial_root/too_big_root = new
	too_big_root.first = list(list(1, 2, 3, 4, 5, 6), 1, 2, 3, 4)
	var/datum/holder_scan_plan/too_big_plan = new
	too_big_plan.unit_roots = list(too_big_root)
	too_big_plan.unit_vars = list("first")
	too_big_plan.unit_paths = list("TOO_BIG.first")
	var/datum/holder_scan/too_big_slice = too_big_plan.run_slice(target, 5, 4, 5)
	TEST_ASSERT_EQUAL(jointext(too_big_plan.too_big, ","), "TOO_BIG.first", "holder scan too big vars")
	TEST_ASSERT_EQUAL(jointext(too_big_slice.big_lists, ","), "TOO_BIG.first\[1\]", "a too big unit lost its big lists")

	// A var larger than a whole slice is reported and skipped, and the scan goes on to the next root.
	var/datum/holder_scan_test_big_root/big_root = new
	big_root.many = list(1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
	var/datum/holder_scan_plan/big_plan = new
	big_plan.add_root("BIG", big_root)
	big_plan.add_root("ROOT", root)
	var/list/big_plan_found = list()
	while(!big_plan.is_complete() && big_plan.slices < 100)
		var/datum/holder_scan/slice = big_plan.run_slice(target, 8, 4, 100)
		big_plan_found += slice.found
	TEST_ASSERT(big_plan.is_complete(), "holder scan with a too big var did not finish in 100 slices")
	TEST_ASSERT_EQUAL(jointext(big_plan.too_big, ","), "BIG.many", "holder scan too big vars")
	TEST_ASSERT("ROOT.held" in big_plan_found, "holder scan stopped after a too big var")

	// The budget holds for an assoc value and for a big list.
	var/datum/holder_scan/value_scan = new(target, 2, 4, 100)
	value_scan.check_value(list("key" = target), "ASSOC", 0)
	TEST_ASSERT(value_scan.budget_hit, "holder scan read an assoc value past its budget")
	TEST_ASSERT_EQUAL(length(value_scan.found), 0, "holder scan found an assoc value past its budget")
	var/datum/holder_scan/big_scan = new(target, 1, 4, 1)
	big_scan.check_value(list(1, target), "BIGLIST", 0)
	TEST_ASSERT(big_scan.budget_hit, "holder scan checked a big list past its budget")
	TEST_ASSERT_EQUAL(length(big_scan.found), 0, "holder scan found in a big list past its budget")
	// A big list costs one entry per 300 it holds, rounded up: 2401 cost 9 and fit a budget of 10, 2701 cost 10 and do not.
	var/list/fits = list()
	fits.len = 2401
	fits[2401] = target
	var/datum/holder_scan/fits_scan = new(target, 10, 4, 5)
	fits_scan.check_value(fits, "FITS", 0)
	TEST_ASSERT_EQUAL(jointext(fits_scan.found, ","), "FITS\[in\]", "holder scan of a big list within its budget")
	TEST_ASSERT_EQUAL(fits_scan.checked, 10, "entries charged for a big list of 2401")
	var/list/too_long = list()
	too_long.len = 2701
	too_long[2701] = target
	var/datum/holder_scan/too_long_scan = new(target, 10, 4, 5)
	too_long_scan.check_value(too_long, "TOO_LONG", 0)
	TEST_ASSERT(too_long_scan.budget_hit, "holder scan checked a big list that costs more than its budget")
	TEST_ASSERT_EQUAL(length(too_long_scan.found), 0, "holder scan found in a big list that costs more than its budget")

	// Built-in lists: their keys are checked, their values are skipped, and the scan goes on.
	var/obj/item/special_holder = new(null)
	var/obj/item/special_inner = new(special_holder)
	var/obj/item/special_second = new(special_holder)
	special_holder.overlays += "holder_scan_test"
	var/datum/holder_scan_test_special_root/special_root = new
	special_root.special = list(special_holder.overlays, special_holder.contents, special_holder.verbs, target)
	var/datum/holder_scan_plan/special_plan = new
	special_plan.add_root("SPECIAL", special_root)
	var/datum/holder_scan/special_scan = special_plan.run_slice(target, 1000, 4, 100)
	TEST_ASSERT(special_plan.is_complete(), "holder scan over built-in lists did not finish")
	TEST_ASSERT_EQUAL(length(special_plan.runtimes), 0, "holder scan over built-in lists runtimed: [jointext(special_plan.runtimes, ",")]")
	TEST_ASSERT("SPECIAL.special\[4\]" in special_scan.found, "holder scan stopped at a built-in list; found: [jointext(special_scan.found, ",")]")
	TEST_ASSERT("SPECIAL.special\[1\]" in special_scan.unread, "holder scan unread lists: [jointext(special_scan.unread, ",")]")
	TEST_ASSERT("SPECIAL.special\[2\]" in special_scan.unread, "holder scan unread lists: [jointext(special_scan.unread, ",")]")
	var/datum/holder_scan/inner_scan = special_plan.run_slice(special_inner, 1000, 4, 100)
	TEST_ASSERT(!length(inner_scan.found), "a complete plan scanned again")
	// The key after a failed value read is still checked, and the list is reported once.
	var/datum/holder_scan/contents_scan = new(special_second, 1000, 4, 100)
	contents_scan.check_value(special_holder.contents, "CONTENTS", 0)
	TEST_ASSERT("CONTENTS\[2\]" in contents_scan.found, "holder scan missed a key of a built-in list; found: [jointext(contents_scan.found, ",")]")
	TEST_ASSERT_EQUAL(jointext(contents_scan.unread, ","), "CONTENTS", "holder scan unread lists")
	var/list/unique_unread = unique_list(special_scan.unread)
	TEST_ASSERT_EQUAL(length(unique_unread), length(special_scan.unread), "holder scan reported a list twice: [jointext(special_scan.unread, ",")]")
	qdel(special_holder)

	// A unit that runtimes is reported and skipped; the slice goes on with the next unit.
	var/datum/holder_scan_plan/runtime_plan = new
	runtime_plan.scan_type = /datum/holder_scan/holder_scan_test_runtime
	runtime_plan.add_root("ROOT", root)
	var/list/runtime_found = list()
	while(!runtime_plan.is_complete() && runtime_plan.slices < 100)
		var/datum/holder_scan/slice = runtime_plan.run_slice(target, 1000, 4, 3)
		runtime_found += slice.found
	TEST_ASSERT_EQUAL(runtime_plan.slices, 1, "a runtime cost the holder scan extra slices")
	TEST_ASSERT_EQUAL(length(runtime_plan.runtimes), 1, "holder scan runtimes: [jointext(runtime_plan.runtimes, ",")]")
	TEST_ASSERT(findtext(runtime_plan.runtimes[1], "ROOT.held (holder scan test runtime") == 1, "holder scan runtime not named: [jointext(runtime_plan.runtimes, ",")]")
	TEST_ASSERT("ROOT.nested\[2\]\[2\]" in runtime_found, "holder scan stopped after a runtime; found: [jointext(runtime_found, ",")]")

	// A rotated plan starts at the offset and still covers every unit.
	var/datum/holder_scan_plan/rotated_plan = new
	rotated_plan.add_root("ROOT", root)
	var/list/unrotated_paths = rotated_plan.unit_paths.Copy()
	rotated_plan.rotate(length(unrotated_paths) + 3)
	TEST_ASSERT_EQUAL(rotated_plan.unit_paths[1], unrotated_paths[4], "rotated plan starts at the wrong unit")
	TEST_ASSERT_EQUAL(rotated_plan.unit_paths[length(unrotated_paths)], unrotated_paths[3], "rotated plan ends at the wrong unit")
	TEST_ASSERT_EQUAL(rotated_plan.unit_roots[1], root, "rotated plan lost a unit's root")
	var/datum/holder_scan/rotated_scan = rotated_plan.run_slice(target, 1000, 4, 3)
	TEST_ASSERT_EQUAL(length(rotated_scan.found), length(expected), "rotated holder scan found: [jointext(rotated_scan.found, ",")]")
	TEST_ASSERT_EQUAL(length(rotated_scan.unread), 0, "rotated holder scan unread lists: [jointext(rotated_scan.unread, ",")]")

	// The native globals are scanned by var name.
	var/datum/holder_scan_plan/global_plan = new
	global_plan.add_root("global", null)
	var/datum/holder_scan/global_scan = global_plan.run_slice(GLOB, 1000000, 1, 1)
	TEST_ASSERT("global.GLOB" in global_scan.found, "holder scan missed GLOB in the native globals; found: [jointext(global_scan.found, ",")]")
#endif
