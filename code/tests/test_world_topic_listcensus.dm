/// The file a census writes.
#define LISTCENSUS_TEST_FILE "data/list_census.json"
/// The result file of the tests that set their own.
#define LISTCENSUS_TEST_OWN_FILE "data/list_census_test.json"
/// A regular file that the write-error test uses as a folder.
#define LISTCENSUS_TEST_BLOCKER_FILE "data/list_census_test_blocker"
/// Added to a result path for the file a census writes first.
#define LISTCENSUS_TEST_PARTIAL_SUFFIX ".partial"
/// A complete earlier result the tests expect to survive.
#define LISTCENSUS_TEST_OLD_RESULT "{\"state\":\"done\",\"owners\":{}}"
/// The stop reason of a census stopped by the end of the round.
#define LISTCENSUS_TEST_ROUND_END_STOP "round ended"
/// How often a running census recomputes its top owners.
#define LISTCENSUS_TEST_TOP_REFRESH (30 SECONDS)
/// Owner keys in the top owner refresh tests.
#define LISTCENSUS_TEST_REFRESH_KEYS 100
/// Overrun slices in a row after which a census stops itself.
#define LISTCENSUS_TEST_MAX_OVERRUN_TICKS 20
/// How long a census may run.
#define LISTCENSUS_TEST_MAX_DURATION (90 MINUTES)
/// Lists nested deeper than this below a var are not counted.
#define LISTCENSUS_TEST_MAX_DEPTH 8
/// A tick usage over the overrun line.
#define LISTCENSUS_TEST_OVERRUN_USAGE 150
/// A tick usage under the overrun line.
#define LISTCENSUS_TEST_NORMAL_USAGE 50
/// A tick usage at the start of a slice, under every line.
#define LISTCENSUS_TEST_START_USAGE 10
/// A tick usage at the start of a slice that the MC had already pushed over the overrun line.
#define LISTCENSUS_TEST_MC_OVERRUN_USAGE 120
/// The tick usage under which a census starts a slice.
#define LISTCENSUS_TEST_TICK_BUDGET 50
/// The tick percent one slice uses beyond its start.
#define LISTCENSUS_TEST_SLICE_USAGE 25
/// The tick percent one slice always gets.
#define LISTCENSUS_TEST_SLICE_MIN 1
/// The only address the topic answers.
#define LISTCENSUS_TEST_LOCAL_ADDR "127.0.0.1"
/// An address the topic refuses.
#define LISTCENSUS_TEST_REMOTE_ADDR "10.0.0.2"
/// The comms key set while the topic test runs.
#define LISTCENSUS_TEST_KEY "world_topic_listcensus_test_key"
/// Ticks the topic test waits at most for a stopped census to write its file and free its state.
#define LISTCENSUS_TEST_STOP_TICKS 100
/// Slots of the census bitmap; as the topic test's free chunk, the bitmap goes in one cut.
#define LISTCENSUS_TEST_BITMAP_SLOTS 1048576
/// Sleeps after which a test census's tick goes quiet, so a wait that ignores the time limit still ends.
#define LISTCENSUS_TEST_QUIET_AFTER 3
/// Top owners a status reply keeps.
#define LISTCENSUS_TEST_TOP_OWNERS 20
/// Walk steps between two budget checks in list_census_check_every.
#define LISTCENSUS_TEST_CHECK_EVERY 4
/// The stop reason `listcensus=stop` gives.
#define LISTCENSUS_TEST_TOPIC_STOP "stopped by topic"
/// Entries freed per cut in list_census_release.
#define LISTCENSUS_TEST_FREE_CHUNK 2
/// What an owner key may hold: a type path or `global`, a var name, and a `[]` per nesting level.
/// Owner and holder keys in the batch test: more than two of the census's write batches.
#define LISTCENSUS_TEST_BATCH_KEYS 450
/// DNA entries in the holder yield test.
#define LISTCENSUS_TEST_HELD_YIELDS 3
#define LISTCENSUS_TEST_KEY_PATTERN @"^(global|/[A-Za-z0-9_/]+)\|[A-Za-z0-9_]+(\[\])*$"

/// A datum with list vars for the census tests.
/datum/list_census_test_holder
	/// A flat list.
	var/list/plain
	/// A list holding lists.
	var/list/nested
	/// A list with a list as an assoc value.
	var/list/assoc
	/// A list another holder also holds.
	var/list/shared
	/// A chain of lists nested deeper than the census counts.
	var/list/deep
	/// An alist, outside the plain list id space.
	var/alist/other
	/// Not a list.
	var/number = 1
	/// A DNA or species, for the holder tests.
	var/datum/held

/// An atom with a list var, to check that the walk skips the built-in list vars.
/obj/list_census_test_atom
	/// A flat list.
	var/list/plain
	/// A list a holder counted first, so this var's key has only a shared ref.
	var/list/shared

/// A stand-in for a client in the clients phase: unit tests can't make a /client, and the walk reads only its vars and type.
/datum/list_census_test_client
	/// A flat list.
	var/list/plain
	/// Named as a client's built-in list var, which the walk skips.
	var/list/screen
	/// Named as a client's built-in list var, which the walk skips.
	var/list/images
	/// Never part of an owner key.
	var/ckey = "census_test_ckey"

/// A census whose phases walk given roots: none in globals and images, stand-in clients, test datums and atoms.
/datum/list_census/test_usage/phases
	/// Walked in the datums phase.
	var/list/datum_roots = list()
	/// Walked in the atoms phase.
	var/list/atom_roots = list()
	/// Walked in the clients phase.
	var/list/client_roots = list()
	/// Ends the round at the first sleep.
	var/round_end_at_pause = FALSE

/datum/list_census/test_usage/phases/walk_globals()
	return

/datum/list_census/test_usage/phases/census_clients()
	return client_roots

/datum/list_census/test_usage/phases/walk_all_datums()
	walk_roots(datum_roots)
	return FALSE

/datum/list_census/test_usage/phases/walk_images()
	return

/datum/list_census/test_usage/phases/walk_atoms()
	walk_roots(atom_roots)

/datum/list_census/test_usage/phases/check_limits()
	if(round_end_at_pause)
		stop(LISTCENSUS_TEST_ROUND_END_STOP)
		return
	..()

/// A census whose walk, once armed, yields after every root and changes the world during its first sleep.
/datum/list_census/test_changes
	/// Deleted during the first sleep after arming.
	var/datum/list_census_test_holder/to_delete
	/// Gets a new list in its `plain` var during the first sleep after arming.
	var/datum/list_census_test_holder/to_change
	/// Set once the bitmap is filled, so the change happens during the walk.
	var/armed = FALSE
	/// Times the walk slept after arming.
	var/pauses = 0
	/// Set while the walk reads one root, so it yields only between roots.
	var/in_root = FALSE
	check_every = 1

/datum/list_census/test_changes/tick_usage()
	return 0

/datum/list_census/test_changes/over_budget()
	return armed && !in_root

/datum/list_census/test_changes/walk_datum(datum/thing)
	in_root = TRUE
	..()
	in_root = FALSE

/datum/list_census/test_changes/pause()
	if(armed)
		pauses++
	if(pauses == 1 && to_delete)
		qdel(to_delete)
		to_delete = null
		to_change.plain = list(7, 8)
	..()

/// A census that reads its tick usage from a var and only counts its sleeps.
/datum/list_census/test_usage
	/// What tick_usage() returns.
	var/usage = 0
	/// Added to `usage` at every sleep.
	var/usage_step = 0
	/// Makes every budget check yield.
	var/always_yield = FALSE
	/// Times the walk slept.
	var/pauses = 0
	/// Deleted at the first sleep.
	var/datum/to_delete
	/// What before_master() returns.
	var/before_mc = FALSE
	/// Stops the census at the first sleep.
	var/stop_at_pause = FALSE
	/// If set, `usage` drops to 0 after this many sleeps.
	var/quiet_after = 0
	check_every = 1

/datum/list_census/test_usage/tick_usage()
	return usage

/datum/list_census/test_usage/before_master()
	return before_mc

/datum/list_census/test_usage/over_budget()
	return always_yield || ..()

/datum/list_census/test_usage/pause()
	pauses++
	usage += usage_step
	if(quiet_after && pauses >= quiet_after)
		usage = 0
	if(stop_at_pause)
		stop("unit test")
	if(to_delete)
		qdel(to_delete)
		to_delete = null

/// A census that counts its offers to the top owner lists.
/datum/list_census/test_usage/count_offers
	/// Times offer_top() ran.
	var/offers = 0

/datum/list_census/test_usage/count_offers/offer_top(list/top, key, value, shared)
	offers++
	..()

/// Fills the counters of `census` with [LISTCENSUS_TEST_REFRESH_KEYS] owner keys and makes its top owner refresh due.
/proc/list_census_test_refresh_due(datum/list_census/census)
	for(var/index in 1 to LISTCENSUS_TEST_REFRESH_KEYS)
		census.lists_by_key["unit|test[index]"] = index
		census.elements_by_key["unit|test[index]"] = index
	census.top_at -= LISTCENSUS_TEST_TOP_REFRESH + 1 SECONDS

/// A census whose result write fails after its first batch.
/datum/list_census/test_usage/write_fails

/datum/list_census/test_usage/write_fails/write_batch(list/batch, written, path, last = FALSE)
	..()
	throw EXCEPTION("list_census_write_failure")

/// A census that sees the round as ended whenever it checks its limits; the ticker state is put back before anything can run.
/datum/list_census/test_usage/round_end

/datum/list_census/test_usage/round_end/check_limits()
	var/old_state = SSticker.current_state
	SSticker.current_state = GAME_STATE_FINISHED
	..()
	SSticker.current_state = old_state

/// A census whose partial result file is deleted after its last batch, before the move.
/datum/list_census/test_usage/partial_lost

/datum/list_census/test_usage/partial_lost/write_batch(list/batch, written, path, last = FALSE)
	. = ..()
	if(last)
		fdel(path)

/// A census that records whether it reached the move of its result.
/datum/list_census/test_usage/records_move
	/// Whether move_result() ran.
	var/moved = FALSE

/datum/list_census/test_usage/records_move/move_result(partial)
	moved = TRUE
	..()

/// A census whose closing append fails: its partial file is replaced by a folder of the same name first.
/datum/list_census/test_usage/records_move/append_fails

/datum/list_census/test_usage/records_move/append_fails/write_batch(list/batch, written, path, last = FALSE)
	if(last)
		fdel(path)
		rustg_file_write("blocker", "[path]/blocker")
	return ..()

/// A census whose copy over the result fails: the result path is a folder by the time it moves its partial file.
/datum/list_census/test_usage/copy_fails

/datum/list_census/test_usage/copy_fails/move_result(partial)
	fdel(result_path)
	rustg_file_write("blocker", "[result_path]/blocker")
	..()

/// Returns a chain of `levels` lists, each holding the next.
/proc/list_census_test_chain(levels)
	var/list/top = list()
	var/list/current = top
	for(var/level in 2 to levels)
		var/list/next = list()
		current += list(next)
		current = next
	return top

/// Checks the census counts on test datums: per key, nesting, assoc values, shared lists, the depth limit, alists and atom built-ins, and the result file.
/datum/unit_test/list_census_walk

/datum/unit_test/list_census_walk/Run()
	var/old_file = fexists(LISTCENSUS_TEST_FILE) ? file2text(LISTCENSUS_TEST_FILE) : null
	var/datum/list_census_test_holder/first = new
	var/datum/list_census_test_holder/second = new
	var/obj/list_census_test_atom/test_atom = allocate(/obj/list_census_test_atom)
	var/list/shared_list = list(1, 2)
	first.plain = list(1, 2, 3)
	first.nested = list(list(1), list(2, 3), 4)
	first.assoc = list("a" = list(1, 2, 3), "b" = 5)
	first.assoc[list(1)] = list(2, 3)
	first.shared = shared_list
	second.shared = shared_list
	first.deep = list_census_test_chain(LISTCENSUS_TEST_MAX_DEPTH + 3)
	second.other = alist("a" = 1)
	test_atom.plain = list(1)
	test_atom.shared = shared_list

	var/datum/list_census/test_usage/census = new
	census.walk_roots(list(first, second, test_atom))
	var/list/lists = census.lists_by_key.Copy()
	var/list/elements = census.elements_by_key.Copy()
	var/list/shared = census.shared_by_key.Copy()
	var/list/element_counter = census.elements_by_key
	census.finish()
	var/list/status = census.status()
	var/file_text = file2text(LISTCENSUS_TEST_FILE)
	var/partial_left = fexists("[LISTCENSUS_TEST_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]")
	fdel(LISTCENSUS_TEST_FILE)
	fdel("[LISTCENSUS_TEST_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]")
	if(old_file)
		rustg_file_write(old_file, LISTCENSUS_TEST_FILE)
	QDEL_NULL(first)
	QDEL_NULL(second)
	test_atom.shared = null

	var/holder = "[/datum/list_census_test_holder]"
	var/atom_shared_key = "[/obj/list_census_test_atom]|shared"
	TEST_ASSERT_EQUAL(lists["[holder]|plain"], 1, "lists under plain")
	TEST_ASSERT_EQUAL(elements["[holder]|plain"], 3, "elements under plain")
	TEST_ASSERT_EQUAL(lists["[holder]|nested"], 1, "lists under nested")
	TEST_ASSERT_EQUAL(lists["[holder]|nested\[]"], 2, "lists one level inside nested")
	TEST_ASSERT_EQUAL(elements["[holder]|nested\[]"], 3, "elements one level inside nested")
	TEST_ASSERT_EQUAL(lists["[holder]|assoc\[]"], 3, "lists inside assoc: an assoc value, and a list key with its list value")
	TEST_ASSERT_EQUAL(elements["[holder]|assoc\[]"], 6, "elements inside assoc")
	TEST_ASSERT_EQUAL(lists["[holder]|shared"], 1, "a list two holders hold is counted once")
	TEST_ASSERT_EQUAL(shared["[holder]|shared"], 1, "the second ref to a shared list")
	TEST_ASSERT_NULL(lists[atom_shared_key], "lists under a var that only holds a list counted before")
	TEST_ASSERT_EQUAL(shared[atom_shared_key], 1, "shared refs under a var that only holds a list counted before")
	var/deep_key = "[holder]|deep"
	for(var/level in 0 to LISTCENSUS_TEST_MAX_DEPTH)
		TEST_ASSERT_EQUAL(lists[deep_key], 1, "lists at depth [level] of deep")
		deep_key += "\[]"
	TEST_ASSERT_NULL(lists[deep_key], "lists below the depth limit")
	TEST_ASSERT_NULL(lists["[holder]|number"], "a var that holds no list")
	TEST_ASSERT_NULL(lists["[holder]|other"], "an alist counted as a plain list")
	TEST_ASSERT_EQUAL(length(census.other_refs), 1, "kinds of refs outside the plain list id space: [json_encode(census.other_refs)]")
	TEST_ASSERT_EQUAL(lists["[/obj/list_census_test_atom]|plain"], 1, "lists under the atom's plain")
	for(var/key in lists)
		TEST_ASSERT(!findtext(key, "[/obj/list_census_test_atom]|contents") && !findtext(key, "[/obj/list_census_test_atom]|verbs") && !findtext(key, "[/obj/list_census_test_atom]|overlays"), "the walk read a built-in list var: [key]")
	TEST_ASSERT_EQUAL(census.pauses, 0, "sleeps of a walk under its budget")
	TEST_ASSERT_EQUAL(census.datums_walked, 2, "datums walked")
	TEST_ASSERT_EQUAL(census.atoms_walked, 1, "atoms walked")
	TEST_ASSERT_EQUAL(census.state, "done", "state after finish()")
	TEST_ASSERT_EQUAL(census.phase, "done", "phase after finish()")
	TEST_ASSERT_EQUAL(status["phase"], "done", "phase in the status of a finished census")
	TEST_ASSERT_EQUAL(status["counts_are_lower_bounds"], TRUE, "status does not mark the counts as lower bounds")
	TEST_ASSERT(findtext(status["lower_bound_note"], "lower bounds"), "status has no lower bound note: [status["lower_bound_note"]]")
	var/shared_top_row
	for(var/list/row as anything in status["top_by_lists"])
		if(row[1] == "[holder]|shared")
			shared_top_row = json_encode(row)
	TEST_ASSERT_EQUAL(shared_top_row, json_encode(list("[holder]|shared", 1, 1)), "top owner row of shared: key, lists, shared refs")
	TEST_ASSERT_NULL(census.seen_ids, "finish() kept the bitmap")
	TEST_ASSERT_NULL(census.lists_by_key, "finish() kept the counters")
	TEST_ASSERT_EQUAL(length(element_counter), 0, "finish() dropped the counters whole instead of emptying them")

	TEST_ASSERT(istext(file_text), "finish() wrote no [LISTCENSUS_TEST_FILE]")
	var/list/result = json_decode(file_text)
	TEST_ASSERT_EQUAL(result["state"], "done", "state in the file")
	TEST_ASSERT_EQUAL(result["lists"], census.lists_counted, "lists in the file")
	TEST_ASSERT_EQUAL(result["counts_are_lower_bounds"], TRUE, "the file does not mark the counts as lower bounds")
	TEST_ASSERT_EQUAL(result["lower_bound_note"], status["lower_bound_note"], "lower bound note in the file")
	TEST_ASSERT(findtext(result["summary_moment"], "before writing"), "the file does not say when its summary was taken: [result["summary_moment"]]")
	var/list/owners = result["owners"]
	TEST_ASSERT_EQUAL(length(owners), length(lists) + 1, "owner keys in the file: every counted key and the shared-only one")
	var/list/plain_row = owners["[holder]|plain"]
	TEST_ASSERT_EQUAL(json_encode(plain_row), "\[1,3,0]", "file row of plain")
	TEST_ASSERT_EQUAL(json_encode(owners["[holder]|shared"]), "\[1,2,1]", "file row of shared")
	TEST_ASSERT_EQUAL(json_encode(owners[atom_shared_key]), "\[0,0,1]", "file row of a key with only a shared ref")
	var/regex/key_pattern = regex(LISTCENSUS_TEST_KEY_PATTERN)
	for(var/key in owners)
		TEST_ASSERT(key_pattern.Find(key), "owner key with more than a type path and var names: [key]")
	TEST_ASSERT(!findtext(file_text, "\[0x"), "the file holds a ref")
	TEST_ASSERT(!partial_left, "finish() left the partial file")

/// Checks a walk that sleeps while a root is deleted and a list is replaced: no runtime, the deleted root skipped, the shared list counted once, and no ref left to a walked root or list once the census ends.
/datum/unit_test/list_census_world_changes

/datum/unit_test/list_census_world_changes/Run()
	var/datum/list_census_test_holder/first = new
	var/datum/list_census_test_holder/deleted = new
	var/datum/list_census_test_holder/changed = new
	var/list/shared_list = list(1)
	first.plain = list(1, 2)
	first.shared = shared_list
	changed.shared = shared_list
	deleted.plain = list(3)
	changed.plain = list(4)
	var/first_plain_refs = refcount(first.plain)
	var/first_refs = refcount(first)

	var/datum/list_census/test_changes/census = new
	census.to_delete = deleted
	census.to_change = changed
	census.armed = TRUE
	census.walk_roots(list(first, deleted, changed))
	var/holder = "[/datum/list_census_test_holder]"
	var/plain_lists = census.lists_by_key["[holder]|plain"]
	var/shared_lists = census.lists_by_key["[holder]|shared"]
	var/shared_refs = census.shared_by_key["[holder]|shared"]
	census.free_state()

	TEST_ASSERT_EQUAL(census.pauses, 3, "sleeps of a walk over three roots")
	TEST_ASSERT_NULL(census.stop_reason, "the walk stopped")
	TEST_ASSERT_EQUAL(census.skipped_deleted, 1, "roots skipped as deleted")
	TEST_ASSERT_EQUAL(plain_lists, 2, "lists under plain: the first root's and the list set during the sleep")
	TEST_ASSERT_EQUAL(shared_lists, 1, "a shared list counted once across a sleep")
	TEST_ASSERT_EQUAL(shared_refs, 1, "refs to the shared list after it was counted")
	TEST_ASSERT_EQUAL(refcount(first.plain), first_plain_refs, "refs to a counted list after the census")
	TEST_ASSERT_EQUAL(refcount(first), first_refs, "refs to a walked root after the census")
	QDEL_NULL(first)
	QDEL_NULL(changed)
	deleted = null

/// Checks the stop limits: overrun slices in a row, a normal slice resetting the run, slices the MC had already overrun not counting, and the time limit.
/datum/unit_test/list_census_limits

/datum/unit_test/list_census_limits/Run()
	var/datum/list_census/census = new
	census.free_state()
	for(var/slice in 1 to LISTCENSUS_TEST_MAX_OVERRUN_TICKS - 1)
		census.note_slice_end(LISTCENSUS_TEST_START_USAGE, LISTCENSUS_TEST_OVERRUN_USAGE)
	census.check_limits()
	TEST_ASSERT_NULL(census.stop_reason, "stopped after [LISTCENSUS_TEST_MAX_OVERRUN_TICKS - 1] overrun slices")
	census.note_slice_end(LISTCENSUS_TEST_START_USAGE, LISTCENSUS_TEST_NORMAL_USAGE)
	for(var/slice in 1 to LISTCENSUS_TEST_MAX_OVERRUN_TICKS - 1)
		census.note_slice_end(LISTCENSUS_TEST_START_USAGE, LISTCENSUS_TEST_OVERRUN_USAGE)
	census.check_limits()
	TEST_ASSERT_NULL(census.stop_reason, "a normal slice did not reset the overrun run")
	for(var/slice in 1 to LISTCENSUS_TEST_MAX_OVERRUN_TICKS)
		census.note_slice_end(LISTCENSUS_TEST_MC_OVERRUN_USAGE, LISTCENSUS_TEST_OVERRUN_USAGE)
	census.check_limits()
	TEST_ASSERT_NULL(census.stop_reason, "stopped on slices that started over the line")
	census.note_slice_end(LISTCENSUS_TEST_START_USAGE, LISTCENSUS_TEST_OVERRUN_USAGE)
	census.check_limits()
	TEST_ASSERT_EQUAL(census.stop_reason, "[LISTCENSUS_TEST_MAX_OVERRUN_TICKS] overrun ticks in a row", "stop reason after the overrun limit, with slices that started over the line in the run")
	TEST_ASSERT_EQUAL(census.overrun_ticks, 2 * LISTCENSUS_TEST_MAX_OVERRUN_TICKS - 1, "overrun slices counted")
	TEST_ASSERT_EQUAL(census.slices, 3 * LISTCENSUS_TEST_MAX_OVERRUN_TICKS, "slices counted")
	TEST_ASSERT_EQUAL(census.max_slice_usage, LISTCENSUS_TEST_OVERRUN_USAGE, "highest slice usage")
	TEST_ASSERT_EQUAL(census.max_slice_work, LISTCENSUS_TEST_OVERRUN_USAGE - LISTCENSUS_TEST_START_USAGE, "most tick percent one slice used")

	var/datum/list_census/young = new
	young.free_state()
	young.started_at -= LISTCENSUS_TEST_MAX_DURATION - 1 MINUTES
	young.check_limits()
	TEST_ASSERT_NULL(young.stop_reason, "stopped before the time limit")
	var/datum/list_census/old = new
	old.free_state()
	old.started_at -= LISTCENSUS_TEST_MAX_DURATION + 1 SECONDS
	old.check_limits()
	TEST_ASSERT_EQUAL(old.stop_reason, "ran [LISTCENSUS_TEST_MAX_DURATION / (1 MINUTES)] minutes", "stop reason after the time limit")

/// Checks the slice budget: how far a slice may run from where it starts, the wait while the tick is over the budget, and a stop ending that wait.
/datum/unit_test/list_census_budget

/datum/unit_test/list_census_budget/Run()
	var/datum/list_census/test_usage/census = new
	census.free_state()
	census.usage = LISTCENSUS_TEST_START_USAGE
	census.begin_slice()
	TEST_ASSERT_EQUAL(census.slice_limit, LISTCENSUS_TEST_START_USAGE + LISTCENSUS_TEST_SLICE_USAGE, "slice limit from a quiet tick")
	census.usage = LISTCENSUS_TEST_START_USAGE + LISTCENSUS_TEST_SLICE_USAGE
	TEST_ASSERT(!census.over_budget(), "over budget at the slice limit")
	census.usage += 0.5
	TEST_ASSERT(census.over_budget(), "not over budget past the slice limit")
	census.usage = LISTCENSUS_TEST_TICK_BUDGET - LISTCENSUS_TEST_SLICE_USAGE / 2
	census.begin_slice()
	TEST_ASSERT_EQUAL(census.slice_limit, LISTCENSUS_TEST_TICK_BUDGET, "slice limit close to the budget")
	census.usage = LISTCENSUS_TEST_TICK_BUDGET - LISTCENSUS_TEST_SLICE_MIN / 2
	census.begin_slice()
	TEST_ASSERT_EQUAL(census.slice_limit, census.usage + LISTCENSUS_TEST_SLICE_MIN, "slice limit just under the budget")
	census.usage = LISTCENSUS_TEST_START_USAGE
	census.before_mc = TRUE
	census.begin_slice()
	TEST_ASSERT_EQUAL(census.slice_limit, LISTCENSUS_TEST_START_USAGE + LISTCENSUS_TEST_SLICE_MIN, "slice limit before the MC ran in the tick")
	census.before_mc = FALSE

	census.usage = LISTCENSUS_TEST_TICK_BUDGET + 2 * LISTCENSUS_TEST_SLICE_USAGE
	census.usage_step = -1.5 * LISTCENSUS_TEST_SLICE_USAGE
	census.end_slice()
	TEST_ASSERT_EQUAL(census.pauses, 2, "sleeps before a slice could start under the budget")
	TEST_ASSERT_EQUAL(census.slice_start_usage, census.usage, "start of the slice after the wait")
	TEST_ASSERT_EQUAL(census.slices, 1, "slices counted")

	census.pauses = 0
	census.usage = LISTCENSUS_TEST_TICK_BUDGET + 2 * LISTCENSUS_TEST_SLICE_USAGE
	census.usage_step = 0
	census.stop("unit test")
	census.end_slice()
	TEST_ASSERT_EQUAL(census.pauses, 1, "sleeps over the budget after a stop")

/// Checks that the walk yields between the vars of one datum, and leaves a datum deleted during that sleep.
/datum/unit_test/list_census_yields

/datum/unit_test/list_census_yields/Run()
	var/datum/list_census_test_holder/holder = new
	var/datum/list_census/test_usage/census = new
	census.always_yield = TRUE
	census.to_delete = holder
	census.walk_roots(list(holder))
	census.free_state()
	TEST_ASSERT_EQUAL(census.pauses, 2, "sleeps of a walk whose root was deleted at its first sleep: one in its vars, one after it")
	TEST_ASSERT_EQUAL(census.datums_walked, 1, "datums walked")
	TEST_ASSERT_NULL(census.stop_reason, "the walk stopped")
	holder = null

/// Checks that the walk checks its budget once every [LISTCENSUS_TEST_CHECK_EVERY] steps.
/datum/unit_test/list_census_check_every

/datum/unit_test/list_census_check_every/Run()
	var/list/numbers = list(1, 2, 3, 4, 5, 6, 7, 8)
	var/datum/list_census/test_usage/census = new
	census.check_every = LISTCENSUS_TEST_CHECK_EVERY
	census.always_yield = TRUE
	census.visit_list(numbers, "unit|test", 0)
	census.free_state()
	TEST_ASSERT_EQUAL(census.pauses, length(numbers) / LISTCENSUS_TEST_CHECK_EVERY, "sleeps over [length(numbers)] elements")

/// Checks the top owner rows: sorted by count, highest first, cut at [LISTCENSUS_TEST_TOP_OWNERS], each with its shared refs.
/datum/unit_test/list_census_top

/datum/unit_test/list_census_top/Run()
	var/datum/list_census/census = new
	census.free_state()
	var/list/top = list()
	for(var/value in list(1, 3, 2, 5, 4))
		census.offer_top(top, "unit|test[value]", value, value * 10)
	TEST_ASSERT_EQUAL(json_encode(top), json_encode(list(list("unit|test5", 5, 50), list("unit|test4", 4, 40), list("unit|test3", 3, 30), list("unit|test2", 2, 20), list("unit|test1", 1, 10))), "top owner rows")
	for(var/value in 1 to LISTCENSUS_TEST_TOP_OWNERS)
		census.offer_top(top, "unit|more[value]", 10 + value, 0)
	TEST_ASSERT_EQUAL(length(top), LISTCENSUS_TEST_TOP_OWNERS, "top owner rows past the limit")
	var/list/first = top[1]
	var/list/last = top[LISTCENSUS_TEST_TOP_OWNERS]
	TEST_ASSERT_EQUAL(first[2], 10 + LISTCENSUS_TEST_TOP_OWNERS, "highest count first")
	TEST_ASSERT_EQUAL(last[2], 11, "lowest kept count last")

/// Checks that the time limit ends the wait for a quiet tick in every phase: walking stops with its stop reason; writing and freeing keep theirs and only stop waiting; status names the phase.
/datum/unit_test/list_census_time_limit

/datum/unit_test/list_census_time_limit/Run()
	for(var/phase in list("atoms", "writing", "freeing"))
		var/datum/list_census/test_usage/census = new
		census.free_state()
		census.phase = phase
		census.started_at -= LISTCENSUS_TEST_MAX_DURATION + 1 SECONDS
		census.usage = LISTCENSUS_TEST_OVERRUN_USAGE
		census.quiet_after = LISTCENSUS_TEST_QUIET_AFTER
		census.end_slice()
		TEST_ASSERT_EQUAL(census.pauses, 1, "sleeps on busy ticks past the time limit in phase [phase]")
		TEST_ASSERT_EQUAL(census.time_limit_phase, phase, "phase the time limit was passed in")
		var/list/status = census.status()
		TEST_ASSERT_EQUAL(status["time_limit_phase"], phase, "time_limit_phase in status")
		if(phase == "atoms")
			TEST_ASSERT_EQUAL(census.stop_reason, "ran [LISTCENSUS_TEST_MAX_DURATION / (1 MINUTES)] minutes", "stop reason of a walk past the time limit")
		else
			TEST_ASSERT_NULL(census.stop_reason, "the time limit set a stop reason in phase [phase]")

/// Checks that a stop during a sleep ends the walk at its next budget check, inside a list and inside a datum's vars, with no sleep after it, and that a stop while the result is written changes nothing.
/datum/unit_test/list_census_stop

/datum/unit_test/list_census_stop/Run()
	var/datum/list_census/test_usage/in_list = new
	in_list.check_every = LISTCENSUS_TEST_CHECK_EVERY
	in_list.always_yield = TRUE
	in_list.stop_at_pause = TRUE
	in_list.visit_list(list(1, 2, 3, 4, list(5), list(6), list(7), list(8)), "unit|test", 0)
	in_list.free_state()
	TEST_ASSERT_EQUAL(in_list.lists_counted, 1, "lists counted after a stop at the first check: the outer list only")

	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	holder.shared = list(2)
	var/datum/list_census/test_usage/full = new
	full.walk_roots(list(holder))
	full.free_state()
	var/datum/list_census/test_usage/in_vars = new
	in_vars.always_yield = TRUE
	in_vars.stop_at_pause = TRUE
	in_vars.walk_roots(list(holder))
	in_vars.free_state()
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(in_vars.pauses, 1, "sleeps of a walk stopped at its first sleep")
	TEST_ASSERT(in_vars.lists_counted < full.lists_counted, "a walk stopped in the first var still counted [in_vars.lists_counted] of [full.lists_counted] lists")

	var/datum/list_census/writing = new
	writing.free_state()
	writing.phase = "writing"
	writing.stop("unit test")
	TEST_ASSERT_NULL(writing.stop_reason, "stop reason set while the result is written")

/// Checks that the end of a census empties the bitmap and the counters [LISTCENSUS_TEST_FREE_CHUNK] entries per cut with a budget check after each, through release_state() and fail_with() alike, and that a stop while it frees changes nothing.
/datum/unit_test/list_census_release

/datum/unit_test/list_census_release/Run()
	var/datum/list_census/test_usage/census = new
	census.free_chunk = LISTCENSUS_TEST_FREE_CHUNK
	census.always_yield = TRUE
	census.stop_at_pause = TRUE
	census.seen_ids = new /list(2 * LISTCENSUS_TEST_FREE_CHUNK)
	for(var/index in 1 to LISTCENSUS_TEST_FREE_CHUNK + 1)
		census.lists_by_key["unit|test[index]"] = index
		census.elements_by_key["unit|test[index]"] = index
	census.shared_by_key["unit|test1"] = 1
	var/list/counters = list(census.seen_ids, census.lists_by_key, census.elements_by_key, census.shared_by_key)
	census.release_state()
	// 2 cuts of the bitmap, 2 of each of two counters and 1 of the shared counter.
	TEST_ASSERT_EQUAL(census.pauses, 7, "sleeps while freeing")
	for(var/list/counter as anything in counters)
		TEST_ASSERT_EQUAL(length(counter), 0, "a counter dropped whole instead of emptied")
	TEST_ASSERT_NULL(census.seen_ids, "release_state() kept the bitmap")
	TEST_ASSERT_NULL(census.shared_by_key, "release_state() kept the counters")
	TEST_ASSERT_EQUAL(census.phase, "freeing", "phase while freeing")
	TEST_ASSERT_NULL(census.stop_reason, "a stop while freeing set a stop reason")

	var/datum/list_census/test_usage/failing = new
	failing.free_chunk = LISTCENSUS_TEST_FREE_CHUNK
	failing.always_yield = TRUE
	failing.phase = "atoms"
	failing.seen_ids = new /list(2 * LISTCENSUS_TEST_FREE_CHUNK)
	var/list/bitmap = failing.seen_ids
	failing.fail_with(EXCEPTION("list_census_release"))
	TEST_ASSERT_EQUAL(length(bitmap), 0, "fail_with() dropped the bitmap whole instead of emptying it")
	TEST_ASSERT_EQUAL(failing.pauses, 2, "sleeps while a failed census frees")
	TEST_ASSERT_NULL(failing.seen_ids, "fail_with() kept the bitmap")
	TEST_ASSERT_EQUAL(failing.state, "failed", "state after fail_with()")
	TEST_ASSERT_EQUAL(failing.phase, "atoms", "phase after fail_with(): the one it failed in")

/// Checks that a stop at the end of a slice skips the top owner refresh due then.
/datum/unit_test/list_census_stop_skips_refresh

/datum/unit_test/list_census_stop_skips_refresh/Run()
	var/datum/list_census/test_usage/count_offers/census = new
	census.always_yield = TRUE
	census.stop_at_pause = TRUE
	list_census_test_refresh_due(census)
	census.check_tick()
	census.free_state()
	TEST_ASSERT_EQUAL(census.offers, 0, "offers to the top owners after a stop at the end of a slice")

/// Checks that a stop during the walk ends a running top owner refresh at its next yield, and that the final refresh while writing still runs to the end.
/datum/unit_test/list_census_stop_ends_refresh

/datum/unit_test/list_census_stop_ends_refresh/Run()
	var/datum/list_census/test_usage/count_offers/census = new
	census.always_yield = TRUE
	census.stop_at_pause = TRUE
	census.phase = "atoms"
	list_census_test_refresh_due(census)
	census.refresh_top()
	var/offers_walking = census.offers
	census.offers = 0
	census.phase = "writing"
	census.refresh_top()
	census.free_state()
	TEST_ASSERT_EQUAL(offers_walking, 2, "offers to the top owners after a stop in the walk: the first key's two")
	TEST_ASSERT_EQUAL(census.offers, 2 * LISTCENSUS_TEST_REFRESH_KEYS, "offers in the final refresh of a stopped census")

/// Checks that a census whose result write fails leaves the previous result as it was.
/datum/unit_test/list_census_write_failure

/datum/unit_test/list_census_write_failure/Run()
	var/partial = "[LISTCENSUS_TEST_OWN_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]"
	rustg_file_write(LISTCENSUS_TEST_OLD_RESULT, LISTCENSUS_TEST_OWN_FILE)
	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	var/datum/list_census/test_usage/write_fails/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list(holder))
	try
		census.finish()
	catch(var/exception/error)
		census.fail_with(error)
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	fdel(partial)
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(census.state, "failed", "state after a failed write")
	TEST_ASSERT_EQUAL(file_text, LISTCENSUS_TEST_OLD_RESULT, "the previous result after a failed write")

/// Checks that a census whose partial file is gone before the move fails and leaves the previous result as it was.
/datum/unit_test/list_census_partial_lost

/datum/unit_test/list_census_partial_lost/Run()
	rustg_file_write(LISTCENSUS_TEST_OLD_RESULT, LISTCENSUS_TEST_OWN_FILE)
	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	var/datum/list_census/test_usage/partial_lost/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list(holder))
	try
		census.finish()
	catch(var/exception/error)
		census.fail_with(error)
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(census.state, "failed", "state after the partial file was lost")
	TEST_ASSERT_EQUAL(file_text, LISTCENSUS_TEST_OLD_RESULT, "the previous result after the partial file was lost")

/// Checks that a census whose header write fails stops before it moves anything over the result: rust_g returns write errors as text instead of throwing.
/datum/unit_test/list_census_write_error

/datum/unit_test/list_census_write_error/Run()
	// A regular file used as a folder makes every write under it fail.
	rustg_file_write("blocker", LISTCENSUS_TEST_BLOCKER_FILE)
	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	var/datum/list_census/test_usage/records_move/census = new
	census.result_path = "[LISTCENSUS_TEST_BLOCKER_FILE]/result.json"
	census.walk_roots(list(holder))
	try
		census.finish()
	catch(var/exception/error)
		census.fail_with(error)
	fdel(LISTCENSUS_TEST_BLOCKER_FILE)
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(census.state, "failed", "state after failed writes")
	TEST_ASSERT(!census.moved, "the census moved its partial result after its writes failed")

/// Checks that a census whose closing append fails keeps the previous result and never moves its partial file.
/datum/unit_test/list_census_append_error

/datum/unit_test/list_census_append_error/Run()
	var/partial = "[LISTCENSUS_TEST_OWN_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]"
	rustg_file_write(LISTCENSUS_TEST_OLD_RESULT, LISTCENSUS_TEST_OWN_FILE)
	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	var/datum/list_census/test_usage/records_move/append_fails/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list(holder))
	try
		census.finish()
	catch(var/exception/error)
		census.fail_with(error)
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	fdel("[partial]/")
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(census.state, "failed", "state after a failed append")
	TEST_ASSERT(!census.moved, "the census moved its partial result after an append failed")
	TEST_ASSERT_EQUAL(file_text, LISTCENSUS_TEST_OLD_RESULT, "the previous result after a failed append")

/// Checks that a census whose copy over the result fails ends as failed and keeps its partial file.
/datum/unit_test/list_census_copy_error

/datum/unit_test/list_census_copy_error/Run()
	var/partial = "[LISTCENSUS_TEST_OWN_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]"
	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	var/datum/list_census/test_usage/copy_fails/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list(holder))
	try
		census.finish()
	catch(var/exception/error)
		census.fail_with(error)
	var/partial_left = fexists(partial)
	fdel("[LISTCENSUS_TEST_OWN_FILE]/")
	fdel(LISTCENSUS_TEST_OWN_FILE)
	fdel(partial)
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(census.state, "failed", "state after a failed copy")
	TEST_ASSERT(partial_left, "a census whose copy failed deleted its partial file")

/// Checks the clients walk: lists in a client's vars count under its type, its built-in list vars are skipped, a gone client is skipped, and no var of the ended census holds a client.
/datum/unit_test/list_census_clients

/datum/unit_test/list_census_clients/Run()
	var/datum/list_census_test_client/first = new
	var/datum/list_census_test_client/second = new
	first.plain = list(1, 2)
	first.screen = list(3)
	first.images = list(4)
	second.plain = list(5)
	var/list/clients = list(first, null, second)
	var/datum/list_census/test_usage/census = new
	census.free_chunk = LISTCENSUS_TEST_BITMAP_SLOTS
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_clients(clients)
	var/list/lists = census.lists_by_key.Copy()
	var/list/elements = census.elements_by_key.Copy()
	var/other_ref_count = length(census.other_refs)
	census.finish()
	var/list/status = census.status()
	var/clients_walked = census.clients_walked
	var/datums_walked = census.datums_walked
	var/list/holding_vars = list()
	for(var/name in census.vars)
		var/value = census.vars[name]
		if(value == first || value == second || (islist(value) && ((first in value) || (second in value))))
			holding_vars += name
	census = null
	clients.Cut()
	QDEL_NULL(first)
	QDEL_NULL(second)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	fdel("[LISTCENSUS_TEST_OWN_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]")

	var/client_type = "[/datum/list_census_test_client]"
	TEST_ASSERT_EQUAL(lists["[client_type]|plain"], 2, "lists under a client var, counted per client")
	TEST_ASSERT_EQUAL(elements["[client_type]|plain"], 3, "elements under a client var")
	TEST_ASSERT_NULL(lists["[client_type]|screen"], "the walk read a client's built-in screen var")
	TEST_ASSERT_NULL(lists["[client_type]|images"], "the walk read a client's built-in images var")
	TEST_ASSERT_EQUAL(other_ref_count, 0, "lists of other kinds read in a client, its vars list among them")
	TEST_ASSERT_EQUAL(clients_walked, 2, "clients walked, the gone one skipped")
	TEST_ASSERT_EQUAL(datums_walked, 0, "clients counted as datums")
	TEST_ASSERT_EQUAL(status["clients"], 2, "clients in status")
	TEST_ASSERT_EQUAL(length(holding_vars), 0, "vars of the ended census that hold a walked client: [jointext(holding_vars, ", ")]")
	var/regex/key_pattern = regex(LISTCENSUS_TEST_KEY_PATTERN)
	for(var/key in lists)
		TEST_ASSERT(key_pattern.Find(key), "owner key with more than a type path and var names: [key]")
		TEST_ASSERT(!findtext(key, "census_test_ckey"), "owner key with a client's ckey: [key]")

/// Checks the phases of a world walk: their order with the clients phase, a row per phase with its time and running totals, things walked per phase, and where a stop at the end of the round cut the walk, in status and the result file.
/datum/unit_test/list_census_phases

/datum/unit_test/list_census_phases/Run()
	var/datum/list_census_test_holder/holder = new
	var/datum/list_census_test_client/stand_in = new
	var/obj/list_census_test_atom/test_atom = allocate(/obj/list_census_test_atom)
	holder.plain = list(1)
	holder.nested = list(list(2), list(3))
	stand_in.plain = list(4, 5)
	test_atom.plain = list(6)

	var/datum/list_census/test_usage/phases/census = new
	census.free_chunk = LISTCENSUS_TEST_BITMAP_SLOTS
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.client_roots = list(stand_in)
	census.datum_roots = list(holder)
	census.atom_roots = list(test_atom)
	census.walk_world()
	var/list/status = census.status()
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)

	var/datum/list_census/test_usage/phases/stopped = new
	stopped.free_chunk = LISTCENSUS_TEST_BITMAP_SLOTS
	stopped.result_path = LISTCENSUS_TEST_OWN_FILE
	stopped.always_yield = TRUE
	stopped.round_end_at_pause = TRUE
	stopped.client_roots = list(stand_in)
	stopped.datum_roots = list(holder)
	stopped.atom_roots = list(test_atom)
	stopped.walk_world()
	var/list/stopped_status = stopped.status()
	var/stopped_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	fdel("[LISTCENSUS_TEST_OWN_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]")
	census.client_roots = null
	stopped.client_roots = null
	QDEL_NULL(holder)
	QDEL_NULL(stand_in)

	var/list/rows = status["phases"]
	var/list/names = list()
	var/list/walked = list()
	var/list/lists_at_start = list()
	var/list/elements_at_start = list()
	var/last_start = 0
	for(var/list/row as anything in rows)
		names += row["phase"]
		walked += row["walked"]
		lists_at_start += row["lists_at_start"]
		elements_at_start += row["elements_at_start"]
		TEST_ASSERT(isnum(row["start_seconds"]) && row["start_seconds"] >= last_start, "start_seconds of phase [row["phase"]]: [row["start_seconds"]]")
		last_start = row["start_seconds"]
	TEST_ASSERT_EQUAL(jointext(names, ","), "globals,clients,datums,images,atoms,writing", "phases of a world walk")
	TEST_ASSERT_EQUAL(jointext(walked, ","), "0,1,1,0,1,0", "things walked per phase")
	TEST_ASSERT_EQUAL(jointext(lists_at_start.Copy(1, 6), ","), "0,0,1,5,5", "lists counted when each walk phase began")
	TEST_ASSERT_EQUAL(lists_at_start[6], census.lists_counted, "lists counted when the walk ended")
	TEST_ASSERT_EQUAL(jointext(elements_at_start.Copy(1, 6), ","), "0,0,2,7,7", "elements counted when each walk phase began")
	TEST_ASSERT_EQUAL(elements_at_start[6], census.elements_counted, "elements counted when the walk ended")
	TEST_ASSERT_EQUAL(rows[6]["shared_refs_at_start"], census.shared_refs, "shared refs counted when the walk ended")
	TEST_ASSERT_EQUAL(census.state, "done", "state of the walk")
	TEST_ASSERT_NULL(status["stopped_in_phase"], "stopped_in_phase of a walk that ran to the end")
	TEST_ASSERT_EQUAL(status["last_type"], "[/obj/list_census_test_atom]", "last type walked")
	TEST_ASSERT_EQUAL(status["clients"], 1, "clients in status")
	var/list/result = json_decode(file_text)
	TEST_ASSERT_EQUAL(json_encode(result["phases"]), json_encode(rows), "phases in the file")
	TEST_ASSERT_EQUAL(result["clients"], 1, "clients in the file")

	TEST_ASSERT_EQUAL(stopped.stop_reason, LISTCENSUS_TEST_ROUND_END_STOP, "stop reason of the walk the round end cut")
	TEST_ASSERT_EQUAL(stopped.phase, "done", "phase after a stopped walk finished")
	TEST_ASSERT_EQUAL(stopped_status["stopped_in_phase"], "clients", "phase the round end cut the walk in")
	TEST_ASSERT_EQUAL(stopped_status["last_type"], "[/datum/list_census_test_client]", "last type walked before the stop")
	var/list/stopped_names = list()
	for(var/list/row as anything in stopped_status["phases"])
		stopped_names += row["phase"]
	TEST_ASSERT_EQUAL(jointext(stopped_names, ","), "globals,clients,writing", "phases of a walk the round end cut")
	var/list/stopped_result = json_decode(stopped_text)
	TEST_ASSERT_EQUAL(stopped_result["stopped_in_phase"], "clients", "stopped_in_phase in the file")
	TEST_ASSERT_EQUAL(stopped_result["last_type"], "[/datum/list_census_test_client]", "last_type in the file")
	TEST_ASSERT_EQUAL(length(stopped_result["phases"]), 3, "phase rows in the file of a stopped walk")

/// Checks that a census stops when the round ends and writes what it counted so far, replacing the previous result.
/datum/unit_test/list_census_round_end

/datum/unit_test/list_census_round_end/Run()
	var/partial = "[LISTCENSUS_TEST_OWN_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]"
	rustg_file_write(LISTCENSUS_TEST_OLD_RESULT, LISTCENSUS_TEST_OWN_FILE)
	var/datum/list_census_test_holder/holder = new
	holder.plain = list(1)
	holder.nested = list(list(2), list(3))
	var/datum/list_census/test_usage/full = new
	full.walk_roots(list(holder))
	full.free_state()
	var/datum/list_census/test_usage/round_end/census = new
	census.always_yield = TRUE
	census.free_chunk = LISTCENSUS_TEST_BITMAP_SLOTS
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list(holder))
	// Left over from an earlier census; the header write must replace it, not append to it.
	rustg_file_write("junk", partial)
	census.finish()
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	var/partial_left = fexists(partial)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	fdel(partial)
	QDEL_NULL(holder)
	TEST_ASSERT_EQUAL(census.stop_reason, LISTCENSUS_TEST_ROUND_END_STOP, "stop reason of a census at the end of the round")
	TEST_ASSERT_EQUAL(census.state, "stopped", "state of a census stopped by the end of the round")
	TEST_ASSERT(census.lists_counted < full.lists_counted, "a census stopped at its first sleep still counted [census.lists_counted] of [full.lists_counted] lists")
	TEST_ASSERT(!partial_left, "a census stopped by the end of the round left the partial file")
	TEST_ASSERT_EQUAL(copytext(file_text, 1, 2), "{", "start of the result written over a leftover partial file")
	var/list/result = json_decode(file_text)
	TEST_ASSERT_EQUAL(result["stop_reason"], LISTCENSUS_TEST_ROUND_END_STOP, "stop_reason in the file")
	TEST_ASSERT_EQUAL(result["lists"], census.lists_counted, "lists in the file")

/// Checks the listcensus world topic: address and key checks, refused values, one census at a time, a stop with none running, and a started census stopped by the topic.
/datum/unit_test/world_topic_listcensus
	/// The census `listcensus=start` made in this test, which the cleanup stops and waits for.
	var/datum/list_census/started

/datum/unit_test/world_topic_listcensus/Run()
	var/old_comms_password = CONFIG_GET(string/comms_password)
	var/list/old_spam_handlers = GLOB.world_topic_spam_prevention_handlers.Copy()
	var/datum/list_census/old_census = GLOB.list_census
	var/old_file = fexists(LISTCENSUS_TEST_FILE) ? file2text(LISTCENSUS_TEST_FILE) : null
	CONFIG_SET(string/comms_password, LISTCENSUS_TEST_KEY)
	GLOB.list_census = null

	check_topic()

	if(started?.state == "running")
		started.stop("world_topic_listcensus cleanup")
		if(!wait_for_end(started))
			TEST_FAIL("the census still ran [LISTCENSUS_TEST_STOP_TICKS] ticks after the cleanup stopped it")
			// Deleting it ends its sleeping walk, so it can't write the file after the cleanup removes it.
			del(started)
	started = null
	GLOB.list_census = old_census
	fdel(LISTCENSUS_TEST_FILE)
	fdel("[LISTCENSUS_TEST_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]")
	if(old_file)
		rustg_file_write(old_file, LISTCENSUS_TEST_FILE)
	CONFIG_SET(string/comms_password, old_comms_password)
	GLOB.world_topic_spam_prevention_handlers = old_spam_handlers

/// Sleeps until `census` is no longer running, at most [LISTCENSUS_TEST_STOP_TICKS] ticks; TRUE if it ended.
/datum/unit_test/world_topic_listcensus/proc/wait_for_end(datum/list_census/census)
	for(var/tick in 1 to LISTCENSUS_TEST_STOP_TICKS)
		if(census.state != "running")
			return TRUE
		sleep(world.tick_lag)
	return census.state != "running"

/// Calls world/Topic as a request from `addr` would, without the spam lockout of earlier calls.
/datum/unit_test/world_topic_listcensus/proc/call_topic(query, addr = LISTCENSUS_TEST_LOCAL_ADDR)
	GLOB.world_topic_spam_prevention_handlers -= addr
	return json_decode(world.Topic(query, addr))

/// The topic checks, between the setup and cleanup in Run().
/datum/unit_test/world_topic_listcensus/proc/check_topic()
	TEST_ASSERT(/datum/world_topic_handler/listcensus::requires_localhost, "listcensus does not require the local address")
	TEST_ASSERT(/datum/world_topic_handler/listcensus::requires_commskey, "listcensus does not require the comms key")
	var/list/reply = call_topic("listcensus=start&key=[LISTCENSUS_TEST_KEY]", LISTCENSUS_TEST_REMOTE_ADDR)
	TEST_ASSERT_EQUAL(reply["error"], "Address not allowed", "listcensus=start from [LISTCENSUS_TEST_REMOTE_ADDR]")
	reply = call_topic("listcensus=start")
	TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "listcensus=start without the key")
	reply = call_topic("listcensus=start&key=wrong_[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["error"], "Invalid Key", "listcensus=start with a wrong key")
	TEST_ASSERT_NULL(GLOB.list_census, "a refused call started a census")

	reply = call_topic("listcensus=status&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["state"], "none", "listcensus=status before any census")
	reply = call_topic("listcensus=stop&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["error"], "no census is running", "listcensus=stop before any census")
	for(var/refused in list("listcensus=go", "listcensus=START", "listcensus=start&listcensus=status", "listcensus="))
		reply = call_topic("[refused]&key=[LISTCENSUS_TEST_KEY]")
		TEST_ASSERT_EQUAL(reply["error"], "listcensus takes start, stop or status", "[refused] was not refused: [json_encode(reply)]")
	TEST_ASSERT_NULL(GLOB.list_census, "a refused value started a census")

	var/datum/list_census/running = new
	running.free_state()
	GLOB.list_census = running
	reply = call_topic("listcensus=start&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["error"], "a census is already running", "listcensus=start while a census runs")
	TEST_ASSERT(GLOB.list_census == running, "a refused start replaced the running census")
	running.phase = "writing"
	reply = call_topic("listcensus=stop&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["error"], "the census is writing its result", "listcensus=stop while the result is written")
	GLOB.list_census = null

	// Nothing sleeps between the two state changes, so the ticker never sees the round as ended.
	var/old_state = SSticker.current_state
	SSticker.current_state = GAME_STATE_FINISHED
	reply = call_topic("listcensus=start&key=[LISTCENSUS_TEST_KEY]")
	SSticker.current_state = old_state
	started = GLOB.list_census
	TEST_ASSERT_EQUAL(reply["error"], "the round has ended", "listcensus=start after the end of the round")
	TEST_ASSERT_NULL(GLOB.list_census, "a census started after the end of the round")

	var/partial = "[LISTCENSUS_TEST_FILE][LISTCENSUS_TEST_PARTIAL_SUFFIX]"
	rustg_file_write(LISTCENSUS_TEST_OLD_RESULT, LISTCENSUS_TEST_FILE)
	rustg_file_write("{", partial)
	reply = call_topic("listcensus=start&key=[LISTCENSUS_TEST_KEY]")
	var/datum/list_census/census = GLOB.list_census
	started = census
	var/kept_result = fexists(LISTCENSUS_TEST_FILE) ? file2text(LISTCENSUS_TEST_FILE) : null
	TEST_ASSERT(reply["success"], "listcensus=start was refused: [json_encode(reply)]")
	TEST_ASSERT(census, "listcensus=start made no census")
	TEST_ASSERT_EQUAL(kept_result, LISTCENSUS_TEST_OLD_RESULT, "the previous result after listcensus=start")
	TEST_ASSERT(!fexists(partial), "listcensus=start kept the partial file of an earlier census")
	census.free_chunk = LISTCENSUS_TEST_BITMAP_SLOTS
	reply = call_topic("listcensus=status&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["state"], "running", "listcensus=status after start")
	TEST_ASSERT_NULL(reply["file"], "listcensus=status names a file while running")
	reply = call_topic("listcensus=stop&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT(reply["success"], "listcensus=stop while a census runs was refused: [json_encode(reply)]")
	reply = call_topic("listcensus=stop&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["error"], "the census is already stopping", "a second listcensus=stop")
	TEST_ASSERT(wait_for_end(census), "the census still ran [LISTCENSUS_TEST_STOP_TICKS] ticks after a stop")
	reply = call_topic("listcensus=status&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["state"], "stopped", "listcensus=status after a stop")
	TEST_ASSERT_EQUAL(reply["phase"], "done", "listcensus=status phase after a stop")
	TEST_ASSERT_EQUAL(reply["stop_reason"], LISTCENSUS_TEST_TOPIC_STOP, "listcensus=status stop_reason")
	TEST_ASSERT_EQUAL(reply["file"], LISTCENSUS_TEST_FILE, "listcensus=status file")
	TEST_ASSERT(fexists(LISTCENSUS_TEST_FILE), "a stopped census wrote no file")
	TEST_ASSERT_NULL(census.seen_ids, "a stopped census kept its bitmap")
	var/list/written = json_decode(file2text(LISTCENSUS_TEST_FILE))
	TEST_ASSERT_EQUAL(written["stop_reason"], LISTCENSUS_TEST_TOPIC_STOP, "stop_reason in the file")
	TEST_ASSERT_EQUAL(written["lists"], census.lists_counted, "lists in the file of a stopped census")
	var/list/written_rows = written["phases"]
	var/list/first_row = length(written_rows) ? written_rows[1] : list()
	TEST_ASSERT_EQUAL(first_row["phase"], "globals", "first phase in the file of a stopped census")
	TEST_ASSERT(written["stopped_in_phase"] in list("globals", "clients", "datums", "images", "atoms"), "stopped_in_phase in the file of a stopped census: [written["stopped_in_phase"]]")
	TEST_ASSERT(istext(written["last_type"]), "last_type in the file of a stopped census: [written["last_type"]]")
	TEST_ASSERT_EQUAL(reply["stopped_in_phase"], written["stopped_in_phase"], "stopped_in_phase in status and the file")
	reply = call_topic("listcensus=stop&key=[LISTCENSUS_TEST_KEY]")
	TEST_ASSERT_EQUAL(reply["error"], "no census is running", "listcensus=stop after the census stopped")

	TEST_ASSERT(!("World topic listcensus called from [LISTCENSUS_TEST_LOCAL_ADDR]" in GLOB.admin_log), "the admin log window has a local listcensus call")
	TEST_ASSERT("World topic listcensus called from [LISTCENSUS_TEST_REMOTE_ADDR]" in GLOB.admin_log, "admin log has no remote listcensus call")
	TEST_ASSERT("World topic listcensus from [LISTCENSUS_TEST_LOCAL_ADDR] started a list census." in GLOB.admin_log, "admin log has no census start")
	TEST_ASSERT("World topic listcensus from [LISTCENSUS_TEST_LOCAL_ADDR] stopped the list census." in GLOB.admin_log, "admin log has no census stop")
	for(var/line in GLOB.admin_log)
		TEST_ASSERT(!findtext(line, LISTCENSUS_TEST_KEY), "admin log line has the comms key: [line]")

/// Shared setup of the holder tests: runs a census over given roots and reads the holders section of its file.
/datum/unit_test/list_census_holders
	abstract_type = /datum/unit_test/list_census_holders

/**
 * Walks `roots` in order with a census that writes to [LISTCENSUS_TEST_OWN_FILE], finishes it and deletes the file.
 * Fails if the census kept or dropped whole a holder map, or wrote a ref.
 *
 * Returns the file's holders section, instances per `<type> @ <holder key>`, or null after a failure.
 */
/datum/unit_test/list_census_holders/proc/census_holders(list/roots)
	var/datum/list_census/test_usage/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(roots)
	var/list/holder_maps = list(census.held_types, census.holder_by_ref, census.dna_by_ref, census.holder_counts)
	census.finish()
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	TEST_ASSERT_NULL(census.held_types, "finish() kept the held types")
	TEST_ASSERT_NULL(census.holder_by_ref, "finish() kept the holders by ref")
	TEST_ASSERT_NULL(census.dna_by_ref, "finish() kept the DNA links")
	TEST_ASSERT_NULL(census.holder_counts, "finish() kept the holder counts")
	for(var/list/holder_map as anything in holder_maps)
		TEST_ASSERT_EQUAL(length(holder_map), 0, "finish() dropped a holder map whole instead of emptying it")
	TEST_ASSERT(istext(file_text), "finish() wrote no [LISTCENSUS_TEST_OWN_FILE]")
	TEST_ASSERT(!findtext(file_text, "\[0x"), "the file holds a ref: [file_text]")
	var/list/result = json_decode(file_text)
	TEST_ASSERT(islist(result["owners"]), "the file has no owners")
	return result["holders"]

/// Checks that an organ's DNA and the species in it count under the organ's `dna` var, and that the census keeps no ref to either.
/datum/unit_test/list_census_holders/organ

/datum/unit_test/list_census_holders/organ/Run()
	var/obj/item/organ/internal/heart/heart = allocate(/obj/item/organ/internal/heart)
	var/datum/dna/heart_dna = heart.dna
	TEST_ASSERT(istype(heart_dna?.species), "a heart outside a mob has no DNA with a species")
	var/datum/species/heart_species = heart_dna.species
	var/dna_refs = refcount(heart_dna)
	var/species_refs = refcount(heart_species)
	var/list/holders = census_holders(list(heart, heart_dna))
	if(!islist(holders))
		return
	var/holder_key = "[heart.type]|dna"
	TEST_ASSERT_EQUAL(holders["[heart_species.type] @ [holder_key]"], 1, "the species in the organ's DNA under the organ's dna var: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(holders["[heart_dna.type] @ [holder_key]"], 1, "the organ's DNA under its dna var: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(length(holders), 2, "holder keys: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(refcount(heart_dna), dna_refs, "refs to a counted DNA after the census")
	TEST_ASSERT_EQUAL(refcount(heart_species), species_refs, "refs to a counted species after the census")

/// Checks that a DNA held as an assoc value of blood data, and its species, count under the data list's element key, as does a DNA held as a plain list element.
/datum/unit_test/list_census_holders/blood

/datum/unit_test/list_census_holders/blood/Run()
	var/datum/reagent/blood/blood = new
	var/datum/dna/blood_dna = new /datum/dna(/datum/species/monkey)
	blood.data["dna"] = blood_dna
	var/datum/list_census_test_holder/list_holder = new
	var/datum/dna/element_dna = new /datum/dna(/datum/species/human)
	list_holder.plain = list(element_dna)
	var/list/holders = census_holders(list(blood, blood_dna, list_holder, element_dna))
	blood.data["dna"] = null
	list_holder.plain = null
	QDEL_NULL(blood)
	QDEL_NULL(blood_dna)
	QDEL_NULL(list_holder)
	QDEL_NULL(element_dna)
	if(!islist(holders))
		return
	var/holder_key = "[/datum/reagent/blood]|data\[]"
	var/element_key = "[/datum/list_census_test_holder]|plain\[]"
	TEST_ASSERT_EQUAL(holders["[/datum/dna] @ [holder_key]"], 1, "a DNA in blood data under the data list's elements: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(holders["[/datum/species/monkey] @ [holder_key]"], 1, "the species of a DNA in blood data: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(holders["[/datum/dna] @ [element_key]"], 1, "a DNA as a list element: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(holders["[/datum/species/human] @ [element_key]"], 1, "the species of a DNA as a list element: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(length(holders), 4, "holder keys: [json_encode(holders)]")

/// Checks that a species and a DNA walked before their holder still count under it, once each, and that a later holder of the same DNA does not take it.
/datum/unit_test/list_census_holders/order

/datum/unit_test/list_census_holders/order/Run()
	var/datum/dna/early_dna = new /datum/dna(/datum/species/monkey)
	var/datum/list_census_test_holder/first = new
	var/datum/list_census_test_holder/second = new
	first.held = early_dna
	second.plain = list(early_dna)
	var/list/holders = census_holders(list(early_dna.species, early_dna, first, second))
	first.held = null
	second.plain = null
	QDEL_NULL(first)
	QDEL_NULL(second)
	QDEL_NULL(early_dna)
	if(!islist(holders))
		return
	var/holder_key = "[/datum/list_census_test_holder]|held"
	TEST_ASSERT_EQUAL(holders["[/datum/dna] @ [holder_key]"], 1, "a DNA walked before its holder: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(holders["[/datum/species/monkey] @ [holder_key]"], 1, "a species walked before the holder of its DNA: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(length(holders), 2, "holder keys: [json_encode(holders)]")

/// Checks that a DNA no var or list holds, and the species in it, count under the unknown holder.
/datum/unit_test/list_census_holders/unreached

/datum/unit_test/list_census_holders/unreached/Run()
	var/datum/dna/lone_dna = new /datum/dna(/datum/species/monkey)
	var/list/holders = census_holders(list(lone_dna))
	QDEL_NULL(lone_dna)
	if(!islist(holders))
		return
	TEST_ASSERT_EQUAL(holders["[/datum/dna] @ ?"], 1, "a DNA no holder reached: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(holders["[/datum/species/monkey] @ ?"], 1, "the species of a DNA no holder reached: [json_encode(holders)]")
	TEST_ASSERT_EQUAL(length(holders), 2, "holder keys: [json_encode(holders)]")

/// Checks that the species of a DNA no var holds counts under a var that holds the species itself, in either walk order.
/datum/unit_test/list_census_holders/lone_dna_species

/datum/unit_test/list_census_holders/lone_dna_species/Run()
	var/datum/dna/lone_dna = new /datum/dna(/datum/species/monkey)
	var/datum/list_census_test_holder/species_holder = new
	species_holder.held = lone_dna.species
	var/list/dna_first = census_holders(list(lone_dna, species_holder))
	var/list/holder_first = census_holders(list(species_holder, lone_dna))
	species_holder.held = null
	QDEL_NULL(species_holder)
	QDEL_NULL(lone_dna)
	if(!islist(dna_first) || !islist(holder_first))
		return
	var/species_key = "[/datum/species/monkey] @ [/datum/list_census_test_holder]|held"
	for(var/list/holders as anything in list(dna_first, holder_first))
		TEST_ASSERT_EQUAL(holders[species_key], 1, "the species of a DNA held by no var: [json_encode(holders)]")
		TEST_ASSERT_EQUAL(holders["[/datum/dna] @ ?"], 1, "a DNA no var holds: [json_encode(holders)]")
		TEST_ASSERT_EQUAL(length(holders), 2, "holder keys: [json_encode(holders)]")

/// Checks that a species held both by a var and by a DNA that has its own holder counts under the DNA's holder, in either walk order.
/datum/unit_test/list_census_holders/held_dna_species

/datum/unit_test/list_census_holders/held_dna_species/Run()
	var/datum/dna/held_dna = new /datum/dna(/datum/species/monkey)
	var/datum/list_census_test_holder/species_holder = new
	var/datum/list_census_test_holder/dna_holder = new
	species_holder.held = held_dna.species
	dna_holder.plain = list(held_dna)
	var/list/direct_first = census_holders(list(species_holder, held_dna, dna_holder))
	var/list/dna_first = census_holders(list(dna_holder, held_dna, species_holder))
	species_holder.held = null
	dna_holder.plain = null
	QDEL_NULL(species_holder)
	QDEL_NULL(dna_holder)
	QDEL_NULL(held_dna)
	if(!islist(direct_first) || !islist(dna_first))
		return
	var/dna_key = "[/datum/list_census_test_holder]|plain\[]"
	for(var/list/holders as anything in list(direct_first, dna_first))
		TEST_ASSERT_EQUAL(holders["[/datum/species/monkey] @ [dna_key]"], 1, "a species held by a var and by a held DNA: [json_encode(holders)]")
		TEST_ASSERT_EQUAL(holders["[/datum/dna] @ [dna_key]"], 1, "a DNA as a list element: [json_encode(holders)]")
		TEST_ASSERT_EQUAL(length(holders), 2, "holder keys: [json_encode(holders)]")

/// Checks a result file with several write batches of owner and holder keys: it parses, and holds every key.
/datum/unit_test/list_census_holders/batches

/datum/unit_test/list_census_holders/batches/Run()
	var/datum/list_census/test_usage/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list())
	for(var/index in 1 to LISTCENSUS_TEST_BATCH_KEYS)
		census.lists_by_key["unit|test[index]"] = 1
		census.elements_by_key["unit|test[index]"] = 1
		census.held_types["held[index]"] = /datum/dna
		census.holder_by_ref["held[index]"] = "unit|test[index]"
	census.finish()
	var/file_text = file2text(LISTCENSUS_TEST_OWN_FILE)
	fdel(LISTCENSUS_TEST_OWN_FILE)
	TEST_ASSERT(istext(file_text), "finish() wrote no [LISTCENSUS_TEST_OWN_FILE]")
	var/list/result = json_decode(file_text)
	TEST_ASSERT_EQUAL(length(result["owners"]), LISTCENSUS_TEST_BATCH_KEYS, "owner keys in the file")
	TEST_ASSERT_EQUAL(length(result["holders"]), LISTCENSUS_TEST_BATCH_KEYS, "holder keys in the file")
	TEST_ASSERT_EQUAL(result["holders"]["[/datum/dna] @ unit|test[LISTCENSUS_TEST_BATCH_KEYS]"], 1, "the last holder key in the file")

/// A census that counts its sleeps while it counts holders.
/datum/list_census/test_usage/holder_pauses
	/// Sleeps during count_holders().
	var/holder_pauses = 0

/datum/list_census/test_usage/holder_pauses/count_holders()
	var/pauses_before = pauses
	..()
	holder_pauses = pauses - pauses_before

/// Checks that counting the holders yields whenever the slice is used up, as the walk does.
/datum/unit_test/list_census_holders/yields

/datum/unit_test/list_census_holders/yields/Run()
	var/datum/list_census/test_usage/holder_pauses/census = new
	census.result_path = LISTCENSUS_TEST_OWN_FILE
	census.walk_roots(list())
	for(var/index in 1 to LISTCENSUS_TEST_HELD_YIELDS)
		census.held_types["held[index]"] = /datum/dna
	census.always_yield = TRUE
	census.finish()
	fdel(LISTCENSUS_TEST_OWN_FILE)
	TEST_ASSERT_EQUAL(census.holder_pauses, LISTCENSUS_TEST_HELD_YIELDS, "sleeps while counting holders")

#undef LISTCENSUS_TEST_FILE
#undef LISTCENSUS_TEST_OWN_FILE
#undef LISTCENSUS_TEST_PARTIAL_SUFFIX
#undef LISTCENSUS_TEST_OLD_RESULT
#undef LISTCENSUS_TEST_ROUND_END_STOP
#undef LISTCENSUS_TEST_TOP_REFRESH
#undef LISTCENSUS_TEST_REFRESH_KEYS
#undef LISTCENSUS_TEST_MAX_OVERRUN_TICKS
#undef LISTCENSUS_TEST_MAX_DURATION
#undef LISTCENSUS_TEST_MAX_DEPTH
#undef LISTCENSUS_TEST_OVERRUN_USAGE
#undef LISTCENSUS_TEST_NORMAL_USAGE
#undef LISTCENSUS_TEST_START_USAGE
#undef LISTCENSUS_TEST_MC_OVERRUN_USAGE
#undef LISTCENSUS_TEST_TICK_BUDGET
#undef LISTCENSUS_TEST_SLICE_USAGE
#undef LISTCENSUS_TEST_SLICE_MIN
#undef LISTCENSUS_TEST_LOCAL_ADDR
#undef LISTCENSUS_TEST_REMOTE_ADDR
#undef LISTCENSUS_TEST_KEY
#undef LISTCENSUS_TEST_STOP_TICKS
#undef LISTCENSUS_TEST_BITMAP_SLOTS
#undef LISTCENSUS_TEST_QUIET_AFTER
#undef LISTCENSUS_TEST_TOP_OWNERS
#undef LISTCENSUS_TEST_KEY_PATTERN
#undef LISTCENSUS_TEST_BATCH_KEYS
#undef LISTCENSUS_TEST_HELD_YIELDS
#undef LISTCENSUS_TEST_CHECK_EVERY
#undef LISTCENSUS_TEST_TOPIC_STOP
#undef LISTCENSUS_TEST_FREE_CHUNK
#undef LISTCENSUS_TEST_BLOCKER_FILE
