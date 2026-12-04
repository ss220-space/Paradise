#ifdef LIVE_REFERENCE_HUNT
/// Checks [/datum/holder_scan] and [/datum/holder_scan_plan]: every holder kind is found, the depth limit, the budget and the slice time hold, a scan split into slices covers every var once, a var too big for a slice is skipped, and the datums met are queued once, down to the level limit, with their chain in the path.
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

/// A datum the scan meets below a root var: a link of a chain, or a holder.
/datum/holder_scan_test_link
	var/datum/next
	var/list/items

/datum/holder_scan_test_link/Destroy(force)
	next = null
	items = null
	return ..()

/// A root of one var, the start of a chain of datums.
/datum/holder_scan_test_chain_root
	var/datum/held

/// A root that holds one datum of each kind the scan treats apart.
/datum/holder_scan_test_kinds_root
	var/turf/floor
	var/area/place
	var/obj/item/item
	var/atom/movable/screen/screen
	var/datum/weakref/weak
	var/datum/holder_scan_test_link/link

/// A datum type the gone-datum check queues and frees.
/datum/holder_scan_test_gone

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
	partial_plan.add_var(partial_root, "first", "PARTIAL.first")
	partial_plan.add_var(partial_root, "second", "PARTIAL.second")
	var/datum/holder_scan/partial_slice = partial_plan.run_slice(target, 15, 4, 7)
	TEST_ASSERT_EQUAL(partial_plan.cursor, 2, "the budget did not stop the slice in its second unit (checked [partial_slice.checked])")
	TEST_ASSERT_EQUAL(jointext(partial_slice.found, ","), "PARTIAL.second\[1\]", "a slice lost its client's hit in a unit the next slice scans again")
	TEST_ASSERT_EQUAL(partial_slice.units, 1, "units counted for a slice cut in its second unit")
	TEST_ASSERT_EQUAL(partial_slice.last_path, "PARTIAL.first", "last unit of a slice cut in its second unit")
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
	too_big_plan.add_var(too_big_root, "first", "TOO_BIG.first")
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
	global_plan.max_datum_level = 0
	var/datum/holder_scan/global_scan = global_plan.run_slice(GLOB, 1000000, 1, 1)
	TEST_ASSERT("global.GLOB" in global_scan.found, "holder scan missed GLOB in the native globals; found: [jointext(global_scan.found, ",")]")

	check_datum_chain(target)
	check_datum_dedupe(target)
	check_datum_kinds()
	check_too_big_queues(target)
	check_gone()
	check_roots_not_queued()
	check_time_cap(target)
	check_datums_after_their_root(target)
	check_closer_root_requeues(target)

/// The vars of datums met below a root var are scanned down to max_datum_level, and a hit names the chain of datums.
/datum/unit_test/client_holder_scan/proc/check_datum_chain(datum/target)
	var/datum/holder_scan_test_chain_root/chain_root = new
	var/datum/holder_scan_test_link/first = new
	var/datum/holder_scan_test_link/second = new
	var/datum/holder_scan_test_link/third = new
	chain_root.held = first
	first.next = second
	second.items = list(target)
	second.next = third
	// Three datums below the root var: past the limit of 2.
	third.next = target
	var/datum/holder_scan_plan/plan = new
	plan.add_root("CHAIN", chain_root)
	var/list/chain_found = list()
	while(!plan.is_complete() && plan.slices < 100)
		var/datum/holder_scan/slice = plan.run_slice(target, 1000, 4, 100)
		chain_found += slice.found
	TEST_ASSERT(plan.is_complete(), "holder scan of a datum chain did not finish in 100 slices")
	TEST_ASSERT_EQUAL(jointext(chain_found, ","), "CHAIN.held -> [first.type].next -> [second.type].items\[1\]", "holder scan of a datum chain")
	TEST_ASSERT_EQUAL(length(plan.unit_vars) - plan.root_units, 2, "datums queued from a chain: [jointext(plan.unit_paths.Copy(plan.root_units + 1), ",")]")
	TEST_ASSERT_EQUAL(jointext(plan.unit_levels.Copy(plan.root_units + 1), ","), "1,2", "levels of the queued datums")
	TEST_ASSERT_EQUAL(length(plan.too_big), 0, "holder scan of a datum chain too big: [jointext(plan.too_big, ",")]")
	// Slices that fit one datum each still follow the chain across them.
	var/datum/holder_scan_plan/sliced_plan = new
	sliced_plan.add_root("CHAIN", chain_root)
	// A rotated plan keeps its root vars at level 0.
	sliced_plan.rotate(1)
	var/list/sliced_found = list()
	while(!sliced_plan.is_complete() && sliced_plan.slices < 100)
		var/datum/holder_scan/slice = sliced_plan.run_slice(target, length(second.vars) + 1, 4, 100)
		sliced_found += slice.found
	TEST_ASSERT(sliced_plan.slices > 2, "a datum chain in small slices took [sliced_plan.slices] slices")
	TEST_ASSERT_EQUAL(jointext(sliced_found, ","), jointext(chain_found, ","), "sliced holder scan of a datum chain")
	TEST_ASSERT_EQUAL(length(sliced_plan.too_big), 0, "sliced holder scan of a datum chain too big: [jointext(sliced_plan.too_big, ",")]")
	qdel(third)
	qdel(second)
	qdel(first)

/// A datum met in several places at one level is queued and scanned once; one met only as an assoc value is queued too.
/datum/unit_test/client_holder_scan/proc/check_datum_dedupe(datum/target)
	var/datum/holder_scan_test_link/deep = new
	var/datum/holder_scan_test_link/shared = new
	shared.items = list(target, deep)
	var/datum/holder_scan_test_link/valued = new
	valued.items = list(target, deep)
	var/datum/holder_scan_test_partial_root/dedupe_root = new
	dedupe_root.first = list(shared, shared)
	dedupe_root.second = list("key" = shared, "other" = valued)
	var/datum/holder_scan_plan/plan = new
	plan.add_root("DEDUPE", dedupe_root)
	var/datum/holder_scan/scan = plan.run_slice(target, 1000, 4, 100)
	TEST_ASSERT(plan.is_complete(), "holder scan with a shared datum did not finish")
	// shared and valued one level down, deep two levels down below both.
	TEST_ASSERT_EQUAL(length(plan.unit_vars) - plan.root_units, 3, "units queued for shared datums and an assoc value: [jointext(plan.unit_paths.Copy(plan.root_units + 1), ",")]")
	TEST_ASSERT_EQUAL(length(scan.found), 2, "holder scan found in a shared datum and an assoc value: [jointext(scan.found, ",")]")
	qdel(valued)
	qdel(shared)
	qdel(deep)

/// Turfs, areas, objs and the skip types are not queued; screen objects are.
/datum/unit_test/client_holder_scan/proc/check_datum_kinds()
	var/datum/holder_scan_test_kinds_root/kinds_root = new
	kinds_root.floor = locate(1, 1, 1)
	kinds_root.place = get_area(kinds_root.floor)
	TEST_ASSERT_NOTNULL(kinds_root.place, "no area at 1,1,1")
	kinds_root.item = new(null)
	kinds_root.screen = new(null)
	kinds_root.link = new
	kinds_root.weak = WEAKREF(kinds_root.link)
	var/datum/holder_scan_plan/plan = new
	plan.max_datum_level = 1
	plan.add_root("KINDS", kinds_root)
	plan.run_slice(new /datum, 100000, 4, 100)
	var/list/queued_types = plan.unit_types.Copy(plan.root_units + 1)
	TEST_ASSERT_EQUAL(length(queued_types), 2, "queued kinds: [jointext(queued_types, ",")]")
	TEST_ASSERT(kinds_root.screen.type in queued_types, "a screen object was not queued: [jointext(queued_types, ",")]")
	TEST_ASSERT(kinds_root.link.type in queued_types, "a plain datum was not queued: [jointext(queued_types, ",")]")
	QDEL_NULL(kinds_root.item)
	QDEL_NULL(kinds_root.screen)
	QDEL_NULL(kinds_root.link)
	kinds_root.weak = null
	kinds_root.floor = null
	kinds_root.place = null

/// A unit too big for a whole slice still queues the datums it met.
/datum/unit_test/client_holder_scan/proc/check_too_big_queues(datum/target)
	var/datum/holder_scan_test_link/met = new
	var/datum/holder_scan_test_partial_root/too_big_root = new
	too_big_root.first = list(met, 1, 2, 3, 4, 5, 6, 7, 8)
	var/datum/holder_scan_plan/plan = new
	plan.add_var(too_big_root, "first", "TOO_BIG.first")
	plan.run_slice(target, 5, 4, 100)
	TEST_ASSERT_EQUAL(jointext(plan.too_big, ","), "TOO_BIG.first", "holder scan too big vars")
	TEST_ASSERT_EQUAL(jointext(plan.unit_refs.Copy(2), ","), text_ref(met), "a too big unit did not queue the datum it met")
	qdel(met)

/// A queued datum that is gone, or whose ref now names another type, is counted and skipped.
/datum/unit_test/client_holder_scan/proc/check_gone()
	var/datum/holder_scan_test_gone/freed = new
	var/freed_ref = text_ref(freed)
	// The last reference: BYOND frees it now.
	freed = null
	var/datum/holder_scan_test_link/other = new
	other.items = list(other)
	var/datum/holder_scan_plan/plan = new
	plan.queue_unit(freed_ref, /datum/holder_scan_test_gone, "GONE", 1)
	plan.queue_unit(text_ref(other), /datum/holder_scan_test_gone, "RETYPED", 1)
	// Nothing has this tag, so locate() finds nothing: a ref BYOND has not given out again.
	plan.queue_unit("holder_scan_test_no_such_tag", /datum/holder_scan_test_gone, "MISSING", 1)
	var/datum/holder_scan/scan = plan.run_slice(other, 1000, 4, 100)
	TEST_ASSERT(plan.is_complete(), "holder scan of gone datums did not finish")
	TEST_ASSERT_EQUAL(plan.gone, 3, "gone datums counted")
	TEST_ASSERT_EQUAL(length(plan.runtimes), 0, "holder scan of gone datums runtimed: [jointext(plan.runtimes, ",")]")
	TEST_ASSERT_EQUAL(length(scan.found), 0, "holder scan read a datum of another type: [jointext(scan.found, ",")]")
	other.items = null
	qdel(other)

/// A root met as a datum is not queued: its vars are units already.
/datum/unit_test/client_holder_scan/proc/check_roots_not_queued()
	var/datum/holder_scan_test_chain_root/first_root = new
	var/datum/holder_scan_test_chain_root/second_root = new
	first_root.held = second_root
	second_root.held = first_root
	var/datum/holder_scan_plan/plan = new
	plan.add_root("FIRST", first_root)
	plan.add_root("SECOND", second_root)
	plan.run_slice(new /datum, 1000, 4, 100)
	TEST_ASSERT(plan.is_complete(), "holder scan of two roots did not finish")
	TEST_ASSERT_EQUAL(length(plan.unit_vars) - plan.root_units, 0, "roots queued as datums: [jointext(plan.unit_paths.Copy(plan.root_units + 1), ",")]")
	first_root.held = null
	second_root.held = null

/// A slice past its time starts no new unit; its first unit always runs.
/datum/unit_test/client_holder_scan/proc/check_time_cap(datum/target)
	var/datum/holder_scan_test_partial_root/timed_root = new
	timed_root.first = list(1)
	timed_root.second = list(target)
	var/datum/holder_scan_plan/plan = new
	plan.add_var(timed_root, "first", "TIMED.first")
	plan.add_var(timed_root, "second", "TIMED.second")
	// Any time is past -1 ms.
	var/datum/holder_scan/first_slice = plan.run_slice(target, 1000, 4, 100, -1)
	TEST_ASSERT_EQUAL(plan.cursor, 2, "a slice past its time went on to its second unit")
	TEST_ASSERT_EQUAL(length(first_slice.found), 0, "a slice past its time scanned the next unit")
	var/datum/holder_scan/second_slice = plan.run_slice(target, 1000, 4, 100, -1)
	TEST_ASSERT_EQUAL(jointext(second_slice.found, ","), "TIMED.second\[1\]", "the next slice after a timed out one")
	TEST_ASSERT(plan.is_complete(), "timed out slices did not finish the plan")
	// Each slice starts its own clock: one that starts long after the last still goes past its first unit.
	var/datum/holder_scan_plan/late_plan = new
	late_plan.add_var(timed_root, "first", "LATE.first")
	late_plan.add_var(timed_root, "second", "LATE.second")
	sleep(3)
	late_plan.run_slice(target, 1000, 4, 100, 150)
	TEST_ASSERT(late_plan.is_complete(), "a slice started 300 ms after the last stopped after its first unit")
	// Inside a time-limited unit the timer is read every 4096 entries; the first unit of a slice has no time limit.
	var/list/long = list()
	for(var/i in 1 to 5000)
		long += i
	var/datum/holder_scan/timed_scan = new(target, 100000, 4, 10000)
	timed_scan.max_ms = -1
	timed_scan.check_value(long, "LONG", 0)
	TEST_ASSERT(timed_scan.budget_hit, "a time-limited unit past its time was not stopped")
	TEST_ASSERT_EQUAL(timed_scan.checked, 4096, "entries read by a time-limited unit past its time")
	var/datum/holder_scan/untimed_scan = new(target, 100000, 4, 10000)
	untimed_scan.check_value(long, "LONG", 0)
	TEST_ASSERT(!untimed_scan.budget_hit, "a unit without a time limit was stopped")
	TEST_ASSERT_EQUAL(untimed_scan.checked, 5001, "entries read by a unit without a time limit")

/// The datums below a root var are scanned before the next root var, so a round that does not finish still reaches datums.
/datum/unit_test/client_holder_scan/proc/check_datums_after_their_root(datum/target)
	var/datum/holder_scan_test_partial_root/order_root = new
	var/datum/holder_scan_test_link/link = new
	link.items = list(target)
	order_root.first = list(link)
	order_root.second = list(target)
	var/datum/holder_scan_plan/plan = new
	plan.add_var(order_root, "first", "ORDER.first")
	plan.add_var(order_root, "second", "ORDER.second")
	var/datum/holder_scan/scan = plan.run_slice(target, 1000, 4, 100)
	TEST_ASSERT_EQUAL(jointext(scan.found, ","), "ORDER.first\[1\] -> [link.type].items\[1\],ORDER.second\[1\]", "scan order of a datum and the next root var")
	TEST_ASSERT_EQUAL(scan.units, 3, "units read by the slice")
	TEST_ASSERT_EQUAL(scan.first_path, "ORDER.first", "first unit of the slice")
	TEST_ASSERT_EQUAL(scan.last_path, "ORDER.second", "last unit of the slice")
	qdel(link)

/// A datum first met two levels below a root var is queued again when a later root var holds it, so the datums it holds are scanned.
/datum/unit_test/client_holder_scan/proc/check_closer_root_requeues(datum/target)
	var/datum/holder_scan_test_link/upper = new
	var/datum/holder_scan_test_link/shared = new
	var/datum/holder_scan_test_link/lower = new
	lower.items = list(target)
	shared.items = list(lower)
	upper.items = list(shared)
	var/datum/holder_scan_test_partial_root/requeue_root = new
	requeue_root.first = list(upper)
	requeue_root.second = list(shared)
	var/datum/holder_scan_plan/plan = new
	plan.add_var(requeue_root, "first", "REQUEUE.first")
	plan.add_var(requeue_root, "second", "REQUEUE.second")
	var/datum/holder_scan/scan = plan.run_slice(target, 100000, 4, 100)
	TEST_ASSERT(plan.is_complete(), "holder scan with a datum met closer later did not finish")
	TEST_ASSERT_EQUAL(jointext(scan.found, ","), "REQUEUE.second\[1\] -> [shared.type].items\[1\] -> [lower.type].items\[1\]", "a datum two below a later root var")
	TEST_ASSERT_EQUAL(jointext(plan.unit_levels, ","), "0,0,1,2,1,2", "levels of the units")
	qdel(lower)
	qdel(shared)
	qdel(upper)
#endif
