#ifdef LIVE_REFERENCE_HUNT
/// Stand-in clients the cost measurement scans.
#define CLIENT_CHECK_TEST_HOLDERS 100
/// Items in each stand-in's screen list for the cost measurement.
#define CLIENT_CHECK_TEST_SCREEN 200
/// Items in each stand-in's images list for the cost measurement.
#define CLIENT_CHECK_TEST_IMAGES 2000
/// rust_g timer id of the cost measurement.
#define CLIENT_CHECK_TEST_TIMER "live_hunt_client_check"
/// Most loop passes spent reaching the tick budget before a check that must start over it.
#define CLIENT_CHECK_TEST_MAX_BURN 100000000

/// Stands in for a client in the client var check: the test server has no clients.
/datum/client_check_stand_in
	/// Stands in for client.eye.
	var/datum/eye
	/// Stands in for client.screen.
	var/list/screen = list()
	/// Stands in for client.images.
	var/list/images = list()
	/// Stands in for an associative client list such as seen_messages.
	var/list/seen = list()

/datum/client_check_stand_in/Destroy()
	eye = null
	screen = null
	images = null
	seen = null
	return ..()

/// The object the client var check looks for.
/datum/client_check_target

/// Checks SSgarbage's client var check: a hit in a direct var, a list key, an assoc value and a list in an assoc value, no hit, a deleted object and the per-type cap.
/datum/unit_test/live_hunt_client_check

/datum/unit_test/live_hunt_client_check/Run()
	var/old_hunt_enabled = CONFIG_GET(flag/live_reference_hunt)
	var/old_max_client_checks = SSgarbage.max_client_checks
	var/list/old_client_checks = SSgarbage.client_checks.Copy()
	var/datum/client_check_target/target = new
	var/datum/other = new
	var/list/stand_ins = list()

	check_scan(target, other, stand_ins)
	check_lines(target, stand_ins)
	check_cap(target)
	measure_cost(target, stand_ins)

	CONFIG_SET(flag/live_reference_hunt, old_hunt_enabled)
	SSgarbage.max_client_checks = old_max_client_checks
	SSgarbage.client_checks = old_client_checks
	QDEL_LIST_CONTENTS(stand_ins)
	qdel(other)
	qdel(target)

/// One text per hit of scan_holder(): "holder type var name kind".
/datum/unit_test/live_hunt_client_check/proc/hit_texts(list/hits)
	. = list()
	for(var/list/hit as anything in hits)
		. += "[hit[1]] [hit[2]] [hit[3]]"

/// Makes a stand-in, kept in `stand_ins` for cleanup.
/datum/unit_test/live_hunt_client_check/proc/new_stand_in(list/stand_ins)
	var/datum/client_check_stand_in/stand_in = new
	stand_ins += stand_in
	return stand_in

/// Checks scan_holder() finds `target` in a direct var, a list key, an assoc value and a list in an assoc value, and nowhere else.
/datum/unit_test/live_hunt_client_check/proc/check_scan(datum/target, datum/other, list/stand_ins)
	var/datum/client_check_stand_in/direct = new_stand_in(stand_ins)
	direct.eye = target
	direct.screen += other
	TEST_ASSERT_EQUAL(jointext(hit_texts(SSgarbage.scan_holder(direct, target)), ";"), "/datum/client_check_stand_in eye direct", "direct var")

	var/datum/client_check_stand_in/plain_key = new_stand_in(stand_ins)
	plain_key.images += other
	plain_key.images += target
	TEST_ASSERT_EQUAL(jointext(hit_texts(SSgarbage.scan_holder(plain_key, target)), ";"), "/datum/client_check_stand_in images list", "key of a built-in list var")

	var/datum/client_check_stand_in/assoc_key = new_stand_in(stand_ins)
	assoc_key.seen[target] = "seen"
	TEST_ASSERT_EQUAL(jointext(hit_texts(SSgarbage.scan_holder(assoc_key, target)), ";"), "/datum/client_check_stand_in seen list", "key of an assoc list var")

	var/datum/client_check_stand_in/assoc_value = new_stand_in(stand_ins)
	assoc_value.seen["message"] = target
	assoc_value.seen[other] = "other"
	TEST_ASSERT_EQUAL(jointext(hit_texts(SSgarbage.scan_holder(assoc_value, target)), ";"), "/datum/client_check_stand_in seen assoc", "assoc value")

	// The shape of client.seen_messages: turf to a list of chat messages.
	var/datum/client_check_stand_in/nested = new_stand_in(stand_ins)
	nested.seen[other] = list(other, target)
	TEST_ASSERT_EQUAL(jointext(hit_texts(SSgarbage.scan_holder(nested, target)), ";"), "/datum/client_check_stand_in seen nested", "list in an assoc value")

	check_scan_guards(target)

	var/datum/client_check_stand_in/no_hit = new_stand_in(stand_ins)
	no_hit.eye = other
	no_hit.screen += other
	no_hit.seen["message"] = other
	no_hit.seen["messages"] = list(other)
	TEST_ASSERT_EQUAL(length(SSgarbage.scan_holder(no_hit, target)), 0, "hits in a stand-in without the target")

/// Checks scan_holder() skips a number in a list var without losing the var's later entries, and finds no nested hit in an atom held as an assoc value.
/datum/unit_test/live_hunt_client_check/proc/check_scan_guards(datum/target)
	var/datum/client_check_stand_in/number_first = new
	number_first.seen += 5
	number_first.seen["message"] = target
	var/list/number_hits = hit_texts(SSgarbage.scan_holder(number_first, target))

	var/obj/container = allocate(/obj)
	var/obj/inside = allocate(/obj)
	inside.forceMove(container)
	var/datum/client_check_stand_in/atom_value = new
	atom_value.seen["container"] = container
	var/list/atom_hits = hit_texts(SSgarbage.scan_holder(atom_value, inside))

	number_first.seen.Cut()
	atom_value.seen.Cut()
	qdel(number_first)
	qdel(atom_value)
	TEST_ASSERT_EQUAL(jointext(number_hits, ";"), "/datum/client_check_stand_in seen assoc", "assoc value after a number in the list")
	TEST_ASSERT_EQUAL(length(atom_hits), 0, "hits for an object inside an atom held as an assoc value: [jointext(atom_hits, ";")]")

/// Checks the log lines of client_check() for hits, no hit and an object that is gone.
/datum/unit_test/live_hunt_client_check/proc/check_lines(datum/target, list/stand_ins)
	var/path = target.type
	var/ref = text_ref(target)
	var/list/lines = SSgarbage.client_check(path, ref, target.gc_destroyed, stand_ins.Copy())
	var/list/expected = list(
		"## CLIENT CHECK Found [path] in /datum/client_check_stand_in eye var (direct)",
		"## CLIENT CHECK Found [path] in /datum/client_check_stand_in images var (list)",
		"## CLIENT CHECK Found [path] in /datum/client_check_stand_in seen var (list)",
		"## CLIENT CHECK Found [path] in /datum/client_check_stand_in seen var (assoc)",
		"## CLIENT CHECK Found [path] in /datum/client_check_stand_in seen var (nested)",
	)
	TEST_ASSERT_EQUAL(length(lines), length(expected), "hit lines: [jointext(lines, " | ")]")
	for(var/line in expected)
		TEST_ASSERT(line in lines, "missing hit line [line]")

	var/datum/client_check_stand_in/no_hit = stand_ins[length(stand_ins)]
	lines = SSgarbage.client_check(path, ref, target.gc_destroyed, list(null, no_hit))
	TEST_ASSERT_EQUAL(jointext(lines, ";"), "## CLIENT CHECK No client var holds [path], 1 clients checked (as a var's value, a list var's key, its assoc value or a key of a list in its assoc value)", "no hit")

	lines = SSgarbage.client_check(path, ref, 1, stand_ins.Copy())
	TEST_ASSERT_EQUAL(jointext(lines, ";"), "## CLIENT CHECK [path] was deleted before the check ended", "queued at another time")
	lines = SSgarbage.client_check(/datum/client_check_stand_in, ref, target.gc_destroyed, stand_ins.Copy())
	TEST_ASSERT_EQUAL(jointext(lines, ";"), "## CLIENT CHECK /datum/client_check_stand_in was deleted before the check ended", "another object at the ref")

/// Checks try_client_check() starts no check with the hunt off in the config, and at most max_client_checks checks per type with it on.
/datum/unit_test/live_hunt_client_check/proc/check_cap(datum/target)
	SSgarbage.client_checks -= target.type
	SSgarbage.max_client_checks = 2
	CONFIG_SET(flag/live_reference_hunt, FALSE)
	TEST_ASSERT_NOT(SSgarbage.try_client_check(target, list()), "check with the hunt off in the config")
	TEST_ASSERT_NULL(SSgarbage.client_checks[target.type], "checks counted with the hunt off in the config")
	CONFIG_SET(flag/live_reference_hunt, TRUE)
	TEST_ASSERT(SSgarbage.try_client_check(target, list()), "first check")
	TEST_ASSERT(SSgarbage.try_client_check(target, list()), "second check")
	TEST_ASSERT_NOT(SSgarbage.try_client_check(target, list()), "third check over the cap")
	TEST_ASSERT_EQUAL(SSgarbage.client_checks[target.type], 2, "checks counted")
	SSgarbage.max_client_checks = 0
	SSgarbage.client_checks -= target.type
	TEST_ASSERT_NOT(SSgarbage.try_client_check(target, list()), "check with max_client_checks 0")

/// Logs how long scan_holder() takes over CLIENT_CHECK_TEST_HOLDERS stand-ins with full screen and images lists.
/datum/unit_test/live_hunt_client_check/proc/measure_cost(datum/target, list/stand_ins)
	var/list/screen = list()
	for(var/i in 1 to CLIENT_CHECK_TEST_SCREEN)
		screen += new /image
	var/list/images = list()
	for(var/i in 1 to CLIENT_CHECK_TEST_IMAGES)
		images += new /image
	var/list/holders = list()
	for(var/i in 1 to CLIENT_CHECK_TEST_HOLDERS)
		var/datum/client_check_stand_in/holder = new_stand_in(stand_ins)
		holder.screen = screen.Copy()
		holder.images = images.Copy()
		holders += holder

	rustg_time_reset(CLIENT_CHECK_TEST_TIMER)
	for(var/datum/holder as anything in holders)
		SSgarbage.scan_holder(holder, target)
	var/scan_us = rustg_time_microseconds(CLIENT_CHECK_TEST_TIMER)

	for(var/datum/client_check_stand_in/holder as anything in holders)
		holder.seen = holder.images
		holder.images = list()
	rustg_time_reset(CLIENT_CHECK_TEST_TIMER)
	for(var/datum/holder as anything in holders)
		SSgarbage.scan_holder(holder, target)
	var/assoc_us = rustg_time_microseconds(CLIENT_CHECK_TEST_TIMER)

	log_world("## CLIENT CHECK cost: [CLIENT_CHECK_TEST_HOLDERS] stand-ins, [CLIENT_CHECK_TEST_SCREEN] screen + [CLIENT_CHECK_TEST_IMAGES] images each: [scan_us / 1000] ms; with the images in an assoc-scanned list: [assoc_us / 1000] ms")

/// Checks a client check started over the tick budget yields before its first scan, so it sees the object deleted meanwhile.
/datum/unit_test/live_hunt_client_check_yield
	/// The lines of the check this test started, once it ends.
	var/list/lines
	/// Most ticks to wait for the check to end.
	var/max_wait_ticks = 20

/datum/unit_test/live_hunt_client_check_yield/Run()
	var/datum/client_check_target/target = new
	var/datum/client_check_stand_in/stand_in = new
	stand_in.eye = target
	target.gc_destroyed = 1
	for(var/i in 1 to CLIENT_CHECK_TEST_MAX_BURN)
		if(TICK_CHECK)
			break
	var/over_budget = TICK_CHECK
	start_check(target.type, text_ref(target), target.gc_destroyed, list(stand_in))
	target.gc_destroyed = 2
	for(var/i in 1 to max_wait_ticks)
		if(lines)
			break
		sleep(world.tick_lag)
	var/list/check_lines = lines

	stand_in.eye = null
	target.gc_destroyed = null
	qdel(stand_in)
	qdel(target)

	TEST_ASSERT(over_budget, "the tick budget was not reached before the check")
	TEST_ASSERT_NOTNULL(check_lines, "the check did not end within [max_wait_ticks] ticks")
	TEST_ASSERT_EQUAL(jointext(check_lines, ";"), "## CLIENT CHECK [/datum/client_check_target] was deleted before the check ended", "a check over the tick budget scanned before it yielded")

/// Runs SSgarbage.client_check() without waiting for it and keeps its lines in `lines`.
/datum/unit_test/live_hunt_client_check_yield/proc/start_check(path, ref, destroyed_at, list/holders)
	set waitfor = FALSE
	lines = SSgarbage.client_check(path, ref, destroyed_at, holders)

/// Checks try_hunt_references() starts no search and queues nothing while the hunt is off in the config, whatever max_hunted_types says.
/datum/unit_test/live_hunt_off

/datum/unit_test/live_hunt_off/Run()
	var/old_hunt_enabled = CONFIG_GET(flag/live_reference_hunt)
	var/old_max_hunted_types = SSgarbage.max_hunted_types
	var/old_last_hunt_end = SSgarbage.last_hunt_end
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	var/datum/client_check_target/target = new
	var/list/old_hunted_types = SSgarbage.hunted_types.Copy()
	var/list/old_pending_hunts = SSgarbage.pending_hunts.Copy()

	CONFIG_SET(flag/live_reference_hunt, FALSE)
	SSgarbage.max_hunted_types = 3
	SSgarbage.last_hunt_end = -1
	SSgarbage.try_hunt_references(target, 1)
	var/started_ref = SSgarbage.hunted_ref
	var/hunted = !!SSgarbage.hunted_types[target.type]
	var/pending = !!SSgarbage.pending_hunts[target.type]

	// With the hunt on, right after a search ended, the type waits in the queue instead of starting a search
	CONFIG_SET(flag/live_reference_hunt, TRUE)
	SSgarbage.last_hunt_end = world.time + 10 SECONDS
	SSgarbage.try_hunt_references(target, 1)
	var/started_ref_on = SSgarbage.hunted_ref
	var/pending_on = SSgarbage.pending_hunts[target.type]

	CONFIG_SET(flag/live_reference_hunt, old_hunt_enabled)
	SSgarbage.max_hunted_types = old_max_hunted_types
	SSgarbage.last_hunt_end = old_last_hunt_end
	SSgarbage.hunted_types = old_hunted_types
	SSgarbage.pending_hunts = old_pending_hunts
	qdel(target)

	TEST_ASSERT_NULL(started_ref, "a live search started with the hunt off in the config")
	TEST_ASSERT_NOT(hunted, "the type was marked as searched with the hunt off in the config")
	TEST_ASSERT_NOT(pending, "the type was queued for a search with the hunt off in the config")
	TEST_ASSERT_NULL(started_ref_on, "a live search started while the previous one had just ended")
	TEST_ASSERT_EQUAL(pending_on, text_ref(target), "with the hunt on in the config, the type was not queued for the next search")

/// A failed object whose live search ends at once, so a test can run a whole search.
/datum/live_hunt_search_target
	/// world.time when its search ran, or null.
	var/searched_at
	/// A failed object of another type that fails while this search runs.
	var/datum/fails_meanwhile

/datum/live_hunt_search_target/_search_references()
	searched_at = world.time
	if(fails_meanwhile)
		SSgarbage.try_hunt_references(fails_meanwhile, 1)
	references_to_clear = 0

/// A second failed type, which waits in pending_hunts while the first one's search runs.
/datum/live_hunt_search_target/pending

/// Checks a search that ends while a second type waits: the search queues nothing for hard delete, and the second search starts on a later tick.
/datum/unit_test/live_hunt_next_pending
	/// Most ticks to wait for the pending search.
	var/max_wait_ticks = 10

/datum/unit_test/live_hunt_next_pending/Run()
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	TEST_ASSERT_EQUAL(length(SSgarbage.pending_hunts), 0, "searches are pending before the test")
	var/old_hunt_enabled = CONFIG_GET(flag/live_reference_hunt)
	var/old_max_hunted_types = SSgarbage.max_hunted_types
	var/old_last_hunt_end = SSgarbage.last_hunt_end
	var/old_can_fire = SSgarbage.can_fire
	var/list/old_hunted_types = SSgarbage.hunted_types.Copy()
	var/list/old_pending_hunts = SSgarbage.pending_hunts.Copy()
	var/datum/live_hunt_search_target/held = new
	var/datum/live_hunt_search_target/pending/waiting = new
	held.fails_meanwhile = waiting
	waiting.gc_destroyed = world.time

	// No real failed object may take the search while the hunt is on.
	SSgarbage.can_fire = FALSE
	CONFIG_SET(flag/live_reference_hunt, TRUE)
	SSgarbage.max_hunted_types = length(SSgarbage.hunted_types) + 2
	SSgarbage.last_hunt_end = -1
	SSgarbage.try_hunt_references(held, 1)
	var/ended_at = world.time
	var/hunted_ref_after = SSgarbage.hunted_ref
	var/pending_after = SSgarbage.pending_hunts[waiting.type]
	var/started_in_call = !isnull(waiting.searched_at)
	var/held_queued = take_from_hard_delete_queue(held)
	for(var/i in 1 to max_wait_ticks)
		if(!isnull(waiting.searched_at))
			break
		sleep(world.tick_lag)
	// The pending search's end sets its own hunt_next_pending() timer; let it fire before the state is restored.
	if(!isnull(waiting.searched_at))
		for(var/i in 1 to 3)
			sleep(world.tick_lag)
	var/held_queued_later = take_from_hard_delete_queue(held)
	var/held_searched_at = held.searched_at
	var/waiting_searched_at = waiting.searched_at

	CONFIG_SET(flag/live_reference_hunt, old_hunt_enabled)
	SSgarbage.max_hunted_types = old_max_hunted_types
	SSgarbage.last_hunt_end = old_last_hunt_end
	SSgarbage.hunted_types = old_hunted_types
	SSgarbage.pending_hunts = old_pending_hunts
	SSgarbage.hunted_ref = null
	SSgarbage.can_fire = old_can_fire
	held.fails_meanwhile = null
	held.gc_destroyed = null
	waiting.gc_destroyed = null
	qdel(held)
	qdel(waiting)

	TEST_ASSERT_NOTNULL(held_searched_at, "the first search did not run")
	TEST_ASSERT_EQUAL(held_queued, 0, "the searched object was queued for hard delete when its search ended")
	TEST_ASSERT_EQUAL(held_queued_later, 0, "the searched object was queued for hard delete after its search ended")
	TEST_ASSERT_NULL(hunted_ref_after, "the ended search still counts as running")
	TEST_ASSERT_EQUAL(pending_after, text_ref(waiting), "the second type was not pending when the first search ended")
	TEST_ASSERT_NOT(started_in_call, "the pending search started in the call where the first one ended")
	TEST_ASSERT_NOTNULL(waiting_searched_at, "the pending search did not start within [max_wait_ticks] ticks")
	TEST_ASSERT(waiting_searched_at > ended_at, "the pending search started in the tick the first one ended")

/// Removes every entry for `thing` from SSgarbage's hard delete queue and returns how many there were.
/datum/unit_test/live_hunt_next_pending/proc/take_from_hard_delete_queue(datum/thing)
	. = 0
	var/list/queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	for(var/i in length(queue) to 1 step -1)
		var/list/entry = queue[i]
		if(entry[GC_QUEUE_ITEM_REF] == thing)
			queue.Cut(i, i + 1)
			.++

/// The object of a live search in [/datum/unit_test/live_hunt_hold_timeout].
/datum/live_hunt_hold_target

/**
 * Checks the hard delete queue keeps the object of a running live search queued, and hard deletes it once the search is past its timeout.
 *
 * Runs HandleQueue() on test queues swapped in without a sleep, so no fire of SSgarbage sees them.
 */
/datum/unit_test/live_hunt_hold_timeout

/datum/unit_test/live_hunt_hold_timeout/Run()
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	var/datum/live_hunt_hold_target/held = new
	var/datum/live_hunt_hold_target/other_due = new
	var/datum/live_hunt_hold_target/not_due = new
	var/hard_delete_wait = SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE]
	var/old_hunt_started_at = SSgarbage.hunt_started_at
	var/old_totaldels = SSgarbage.totaldels
	var/old_delslasttick = SSgarbage.delslasttick
	var/old_fail_count = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE]
	var/old_highest_del_ms = SSgarbage.highest_del_ms
	var/old_highest_del_type_string = SSgarbage.highest_del_type_string
	var/had_item = !isnull(SSgarbage.items[/datum/live_hunt_hold_target])
	if(!had_item)
		SSgarbage.items[/datum/live_hunt_hold_target] = new /datum/qdel_item(/datum/live_hunt_hold_target)
	var/datum/qdel_item/item = SSgarbage.items[/datum/live_hunt_hold_target]
	var/old_hard_deletes = item.hard_deletes
	var/old_hard_delete_time = item.hard_delete_time
	var/old_hard_delete_max = item.hard_delete_max

	// A fire that paused leaves HandleQueue() a count of handled entries to cut on its next call. This call cuts them from the real queue and handles nothing.
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = INFINITY
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = hard_delete_wait

	var/list/real_queues = SSgarbage.queues
	SSgarbage.queues = list(list(), list(), list())
	var/list/hard_queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	var/due_at = world.time - hard_delete_wait - 1
	held.gc_destroyed = due_at
	other_due.gc_destroyed = due_at
	not_due.gc_destroyed = world.time
	var/held_ref = text_ref(held)
	SSgarbage.hunted_ref = held_ref
	var/list/old_counted_refs = SSgarbage.hunt_counted_refs
	SSgarbage.hunt_counted_refs = list()

	// Inside the timeout. HandleQueue() is called twice: outside a fire it returns after its first hard delete and cuts on the next call, with the re-queued entry already in the queue.
	SSgarbage.hunt_started_at = REALTIMEOFDAY
	hard_queue[++hard_queue.len] = list(due_at, held, held.gc_destroyed)
	hard_queue[++hard_queue.len] = list(due_at, other_due, other_due.gc_destroyed)
	hard_queue[++hard_queue.len] = list(world.time, not_due, not_due.gc_destroyed)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	var/held_entries_inside = count_entries(hard_queue, held)
	var/not_due_entries_inside = count_entries(hard_queue, not_due)
	var/queue_length_inside = length(hard_queue)
	var/hunted_ref_inside = SSgarbage.hunted_ref
	var/other_deleted = isnull(other_due)

	// A second pass over the re-queued entry, still inside the timeout: its object was counted as a failure on the first.
	hard_queue.Cut()
	hard_queue[++hard_queue.len] = list(due_at, held, held.gc_destroyed)
	var/fails_before_second = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE]
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	var/fails_second_pass = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE] - fails_before_second
	var/held_entries_second = count_entries(hard_queue, held)

	// Past the timeout.
	SSgarbage.hunt_started_at = -INFINITY
	hard_queue.Cut()
	hard_queue[++hard_queue.len] = list(due_at, held, held.gc_destroyed)
	hard_queue[++hard_queue.len] = list(world.time, not_due, not_due.gc_destroyed)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	var/held_deleted = isnull(held)
	var/not_due_entries_past = count_entries(hard_queue, not_due)
	var/queue_length_past = length(hard_queue)
	var/hunted_ref_past = SSgarbage.hunted_ref

	SSgarbage.queues = real_queues
	SSgarbage.hunted_ref = null
	SSgarbage.hunt_started_at = old_hunt_started_at
	SSgarbage.hunt_counted_refs = old_counted_refs
	SSgarbage.totaldels = old_totaldels
	SSgarbage.delslasttick = old_delslasttick
	SSgarbage.fail_counts[GC_QUEUE_HARDDELETE] = old_fail_count
	SSgarbage.highest_del_ms = old_highest_del_ms
	SSgarbage.highest_del_type_string = old_highest_del_type_string
	if(had_item)
		item.hard_deletes = old_hard_deletes
		item.hard_delete_time = old_hard_delete_time
		item.hard_delete_max = old_hard_delete_max
	else
		SSgarbage.items -= /datum/live_hunt_hold_target
	hard_queue.Cut()
	not_due.gc_destroyed = null
	qdel(not_due)
	if(held)
		held.gc_destroyed = null
		qdel(held)
	if(other_due)
		other_due.gc_destroyed = null
		qdel(other_due)

	TEST_ASSERT_EQUAL(held_entries_inside, 1, "entries of the searched object in the hard delete queue inside the timeout")
	TEST_ASSERT_EQUAL(not_due_entries_inside, 1, "entries of an object not yet due inside the timeout")
	TEST_ASSERT_EQUAL(queue_length_inside, 2, "hard delete queue length inside the timeout")
	TEST_ASSERT(other_deleted, "a due object behind the searched one was not hard deleted inside the timeout")
	TEST_ASSERT_EQUAL(hunted_ref_inside, held_ref, "the search stopped counting as running inside the timeout")
	TEST_ASSERT_EQUAL(fails_second_pass, 0, "hard delete failures added by a second pass over the searched object")
	TEST_ASSERT_EQUAL(held_entries_second, 1, "entries of the searched object after a second pass inside the timeout")
	TEST_ASSERT(held_deleted, "the searched object was not hard deleted past the timeout")
	TEST_ASSERT_NULL(hunted_ref_past, "the search still counts as running after its object was hard deleted")
	TEST_ASSERT_EQUAL(not_due_entries_past, 1, "entries of an object not yet due past the timeout")
	TEST_ASSERT_EQUAL(queue_length_past, 1, "hard delete queue length past the timeout")

/**
 * Checks that a search past its timeout lets a pending type's search start without a new failure.
 *
 * Runs HandleQueue() on test queues swapped in and swapped back before any sleep, so no fire of SSgarbage sees them.
 */
/datum/unit_test/live_hunt_timeout_next_pending
	/// Most ticks to wait for the pending search.
	var/max_wait_ticks = 10

/datum/unit_test/live_hunt_timeout_next_pending/Run()
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	TEST_ASSERT_EQUAL(length(SSgarbage.pending_hunts), 0, "searches are pending before the test")
	var/datum/live_hunt_hold_target/stuck = new
	var/datum/live_hunt_search_target/pending/waiting = new
	var/hard_delete_wait = SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE]
	var/old_hunt_enabled = CONFIG_GET(flag/live_reference_hunt)
	var/old_max_hunted_types = SSgarbage.max_hunted_types
	var/old_last_hunt_end = SSgarbage.last_hunt_end
	var/old_can_fire = SSgarbage.can_fire
	var/old_hunt_started_at = SSgarbage.hunt_started_at
	var/list/old_hunted_types = SSgarbage.hunted_types.Copy()
	var/list/old_pending_hunts = SSgarbage.pending_hunts.Copy()
	var/list/old_counted_refs = SSgarbage.hunt_counted_refs
	var/old_totaldels = SSgarbage.totaldels
	var/old_delslasttick = SSgarbage.delslasttick
	var/old_fail_count = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE]
	var/old_highest_del_ms = SSgarbage.highest_del_ms
	var/old_highest_del_type_string = SSgarbage.highest_del_type_string
	var/had_item = !isnull(SSgarbage.items[/datum/live_hunt_hold_target])
	if(!had_item)
		SSgarbage.items[/datum/live_hunt_hold_target] = new /datum/qdel_item(/datum/live_hunt_hold_target)
	var/datum/qdel_item/item = SSgarbage.items[/datum/live_hunt_hold_target]
	var/old_hard_deletes = item.hard_deletes
	var/old_hard_delete_time = item.hard_delete_time
	var/old_hard_delete_max = item.hard_delete_max

	// No real failed object may take the search while the hunt is on.
	SSgarbage.can_fire = FALSE
	CONFIG_SET(flag/live_reference_hunt, TRUE)
	SSgarbage.max_hunted_types = length(SSgarbage.hunted_types) + 1
	SSgarbage.last_hunt_end = -1
	waiting.gc_destroyed = world.time
	SSgarbage.pending_hunts[waiting.type] = text_ref(waiting)

	// A fire that paused leaves HandleQueue() a count of handled entries to cut on its next call. This call cuts them from the real queue and handles nothing.
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = INFINITY
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = hard_delete_wait

	// No search runs for `stuck`, as when one never returns, and it is past its timeout.
	var/list/real_queues = SSgarbage.queues
	SSgarbage.queues = list(list(), list(), list())
	var/list/hard_queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	var/due_at = world.time - hard_delete_wait - 1
	stuck.gc_destroyed = due_at
	SSgarbage.hunted_ref = text_ref(stuck)
	SSgarbage.hunt_started_at = -INFINITY
	SSgarbage.hunt_counted_refs = list()
	hard_queue[++hard_queue.len] = list(due_at, stuck, stuck.gc_destroyed)
	// Outside a fire HandleQueue() returns after its first hard delete and cuts the entry on the next call.
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.queues = real_queues
	var/stuck_deleted = isnull(stuck)
	var/hunted_ref_after = SSgarbage.hunted_ref
	var/started_in_call = !isnull(waiting.searched_at)
	for(var/i in 1 to max_wait_ticks)
		if(!isnull(waiting.searched_at))
			break
		sleep(world.tick_lag)
	// The pending search's end sets its own hunt_next_pending() timer; let it fire before the state is restored.
	if(!isnull(waiting.searched_at))
		for(var/i in 1 to 3)
			sleep(world.tick_lag)
	var/waiting_searched_at = waiting.searched_at

	CONFIG_SET(flag/live_reference_hunt, old_hunt_enabled)
	SSgarbage.max_hunted_types = old_max_hunted_types
	SSgarbage.last_hunt_end = old_last_hunt_end
	SSgarbage.hunted_types = old_hunted_types
	SSgarbage.pending_hunts = old_pending_hunts
	SSgarbage.hunted_ref = null
	SSgarbage.hunt_started_at = old_hunt_started_at
	SSgarbage.hunt_counted_refs = old_counted_refs
	SSgarbage.totaldels = old_totaldels
	SSgarbage.delslasttick = old_delslasttick
	SSgarbage.fail_counts[GC_QUEUE_HARDDELETE] = old_fail_count
	SSgarbage.highest_del_ms = old_highest_del_ms
	SSgarbage.highest_del_type_string = old_highest_del_type_string
	SSgarbage.can_fire = old_can_fire
	if(had_item)
		item.hard_deletes = old_hard_deletes
		item.hard_delete_time = old_hard_delete_time
		item.hard_delete_max = old_hard_delete_max
	else
		SSgarbage.items -= /datum/live_hunt_hold_target
	if(stuck)
		stuck.gc_destroyed = null
		qdel(stuck)
	waiting.gc_destroyed = null
	qdel(waiting)

	TEST_ASSERT(stuck_deleted, "the object of the timed-out search was not hard deleted")
	TEST_ASSERT_NULL(hunted_ref_after, "the timed-out search still counts as running")
	TEST_ASSERT_NOT(started_in_call, "the pending search started inside HandleQueue()")
	TEST_ASSERT_NOTNULL(waiting_searched_at, "the pending search did not start within [max_wait_ticks] ticks of the timeout")

/// Returns how many entries of `queue` hold `thing`.
/datum/unit_test/live_hunt_hold_timeout/proc/count_entries(list/queue, datum/thing)
	. = 0
	for(var/list/entry as anything in queue)
		if(entry[GC_QUEUE_ITEM_REF] == thing)
			.++

/**
 * Checks each object a live search keeps in the hard delete queue counts once in fail_counts over all its passes:
 * when its search ends, when the search times out, and when the next search's object passes before its last pass.
 * An object no search kept still counts, and an object collected after its search drops its counted entry.
 *
 * Runs HandleQueue() on test queues swapped in without a sleep, so no fire of SSgarbage sees them.
 */
/datum/unit_test/live_hunt_count_once

/datum/unit_test/live_hunt_count_once/Run()
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	var/datum/live_hunt_hold_target/ended = new
	var/datum/live_hunt_hold_target/timed_out = new
	var/datum/live_hunt_hold_target/first = new
	var/datum/live_hunt_hold_target/second = new
	var/datum/live_hunt_hold_target/unrelated = new
	var/datum/live_hunt_hold_target/collected = new
	var/hard_delete_wait = SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE]
	var/old_hunt_started_at = SSgarbage.hunt_started_at
	var/list/old_counted_refs = SSgarbage.hunt_counted_refs
	var/old_totaldels = SSgarbage.totaldels
	var/old_delslasttick = SSgarbage.delslasttick
	var/old_totalgcs = SSgarbage.totalgcs
	var/old_gcedlasttick = SSgarbage.gcedlasttick
	var/old_fail_count = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE]
	var/old_pass_count = SSgarbage.pass_counts[GC_QUEUE_HARDDELETE]
	var/old_highest_del_ms = SSgarbage.highest_del_ms
	var/old_highest_del_type_string = SSgarbage.highest_del_type_string
	var/had_item = !isnull(SSgarbage.items[/datum/live_hunt_hold_target])
	if(!had_item)
		SSgarbage.items[/datum/live_hunt_hold_target] = new /datum/qdel_item(/datum/live_hunt_hold_target)
	var/datum/qdel_item/item = SSgarbage.items[/datum/live_hunt_hold_target]
	var/old_hard_deletes = item.hard_deletes
	var/old_hard_delete_time = item.hard_delete_time
	var/old_hard_delete_max = item.hard_delete_max

	// A fire that paused leaves HandleQueue() a count of handled entries to cut on its next call. This call cuts them from the real queue and handles nothing.
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = INFINITY
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = hard_delete_wait

	var/list/real_queues = SSgarbage.queues
	SSgarbage.queues = list(list(), list(), list())
	SSgarbage.hunt_counted_refs = list()
	var/due_at = world.time - hard_delete_wait - 1
	// No loop: its var would keep a ref to `collected`, which must be held by the queue alone for its pass.
	ended.gc_destroyed = due_at
	timed_out.gc_destroyed = due_at
	first.gc_destroyed = due_at
	second.gc_destroyed = due_at
	unrelated.gc_destroyed = due_at
	collected.gc_destroyed = due_at

	// One pass that keeps the object, then its search ends.
	SSgarbage.hunted_ref = text_ref(ended)
	SSgarbage.hunt_started_at = REALTIMEOFDAY
	var/fails_ended = pass_over(list(ended))
	SSgarbage.hunted_ref = null
	fails_ended += pass_over(list(ended))
	var/ended_deleted = isnull(ended)

	// One pass that keeps the object, then its search times out.
	SSgarbage.hunted_ref = text_ref(timed_out)
	SSgarbage.hunt_started_at = REALTIMEOFDAY
	var/fails_timed_out = pass_over(list(timed_out))
	SSgarbage.hunt_started_at = -INFINITY
	fails_timed_out += pass_over(list(timed_out))
	var/timed_out_deleted = isnull(timed_out)
	var/hunted_after_timeout = SSgarbage.hunted_ref

	// The search for `first` ends and the next one starts on `second`, queued earlier, so its pass comes before the last pass of `first`.
	SSgarbage.hunted_ref = text_ref(first)
	SSgarbage.hunt_started_at = REALTIMEOFDAY
	var/fails_interleaved = pass_over(list(first))
	SSgarbage.hunted_ref = text_ref(second)
	fails_interleaved += pass_over(list(second, first))
	var/first_deleted = isnull(first)
	SSgarbage.hunted_ref = null
	fails_interleaved += pass_over(list(second))
	var/second_deleted = isnull(second)

	// A leftover entry under the ref `unrelated` has, from an earlier object deleted at another time.
	SSgarbage.hunt_counted_refs[text_ref(unrelated)] = due_at - 1
	var/fails_unrelated = pass_over(list(unrelated))
	var/unrelated_deleted = isnull(unrelated)

	// Kept once, then nothing holds it but the queue once its search ends.
	var/collected_ref = text_ref(collected)
	SSgarbage.hunted_ref = collected_ref
	SSgarbage.hunt_started_at = REALTIMEOFDAY
	pass_over(list(collected))
	SSgarbage.hunted_ref = null
	var/list/hard_queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	hard_queue.Cut()
	hard_queue[++hard_queue.len] = list(due_at, collected, due_at)
	collected = null
	var/passes_before = SSgarbage.pass_counts[GC_QUEUE_HARDDELETE]
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	var/collected_passes = SSgarbage.pass_counts[GC_QUEUE_HARDDELETE] - passes_before
	var/collected_entry_left = !isnull(SSgarbage.hunt_counted_refs[collected_ref])
	var/counted_left = length(SSgarbage.hunt_counted_refs)

	SSgarbage.queues = real_queues
	SSgarbage.hunted_ref = null
	SSgarbage.hunt_started_at = old_hunt_started_at
	SSgarbage.hunt_counted_refs = old_counted_refs
	SSgarbage.totaldels = old_totaldels
	SSgarbage.delslasttick = old_delslasttick
	SSgarbage.totalgcs = old_totalgcs
	SSgarbage.gcedlasttick = old_gcedlasttick
	SSgarbage.fail_counts[GC_QUEUE_HARDDELETE] = old_fail_count
	SSgarbage.pass_counts[GC_QUEUE_HARDDELETE] = old_pass_count
	SSgarbage.highest_del_ms = old_highest_del_ms
	SSgarbage.highest_del_type_string = old_highest_del_type_string
	if(had_item)
		item.hard_deletes = old_hard_deletes
		item.hard_delete_time = old_hard_delete_time
		item.hard_delete_max = old_hard_delete_max
	else
		SSgarbage.items -= /datum/live_hunt_hold_target
	hard_queue.Cut()
	for(var/datum/live_hunt_hold_target/left as anything in list(ended, timed_out, first, second, unrelated))
		if(left)
			left.gc_destroyed = null
			qdel(left)

	TEST_ASSERT_EQUAL(fails_ended, 1, "hard delete failures of an object kept once and deleted after its search ended")
	TEST_ASSERT(ended_deleted, "the object was not hard deleted after its search ended")
	TEST_ASSERT_EQUAL(fails_timed_out, 1, "hard delete failures of an object kept once and deleted after its search timed out")
	TEST_ASSERT(timed_out_deleted, "the object was not hard deleted after its search timed out")
	TEST_ASSERT_NULL(hunted_after_timeout, "the search still counts as running after its object was hard deleted")
	TEST_ASSERT_EQUAL(fails_interleaved, 2, "hard delete failures of two searched objects whose passes interleave")
	TEST_ASSERT(first_deleted && second_deleted, "an object of the interleaved searches was not hard deleted")
	TEST_ASSERT_EQUAL(fails_unrelated, 1, "hard delete failures of an object no search kept, under a ref an earlier kept object had")
	TEST_ASSERT(unrelated_deleted, "the object no search kept was not hard deleted")
	TEST_ASSERT_EQUAL(collected_passes, 1, "passes of the object collected after its search")
	TEST_ASSERT(!collected_entry_left, "the counted entry of an object collected after its search was kept")
	TEST_ASSERT_EQUAL(counted_left, 0, "counted entries left after every kept object was deleted or collected")

/// Fills the swapped-in hard delete queue with one due entry per thing in `things`, in order, runs HandleQueue() over it and returns how much fail_counts grew.
/datum/unit_test/live_hunt_count_once/proc/pass_over(list/things)
	var/list/hard_queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	hard_queue.Cut()
	for(var/datum/thing as anything in things)
		hard_queue[++hard_queue.len] = list(thing.gc_destroyed, thing, thing.gc_destroyed)
	var/fails_before = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE]
	// Outside a fire HandleQueue() returns after each hard delete and cuts the handled entries on its next call.
	for(var/i in 1 to length(things) + 1)
		SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	return SSgarbage.fail_counts[GC_QUEUE_HARDDELETE] - fails_before

/// A searched object whose search sleeps, as a real one does in a live-hunt build.
/datum/live_hunt_kill_target
	/// Whether its search started.
	var/search_started = FALSE

/datum/live_hunt_kill_target/_search_references()
	search_started = TRUE
	sleep(world.tick_lag * 2)
	references_to_clear = 0

/// Checks a search whose object is hard deleted past the timeout while the search sleeps still ends: it sets last_hunt_end without a runtime.
/datum/unit_test/live_hunt_timeout_kill

/datum/unit_test/live_hunt_timeout_kill/Run()
	TEST_ASSERT_NULL(SSgarbage.hunted_ref, "a live search is running before the test")
	var/old_hunt_enabled = CONFIG_GET(flag/live_reference_hunt)
	var/old_max_hunted_types = SSgarbage.max_hunted_types
	var/old_last_hunt_end = SSgarbage.last_hunt_end
	var/old_can_fire = SSgarbage.can_fire
	var/list/old_hunted_types = SSgarbage.hunted_types.Copy()
	var/list/old_pending_hunts = SSgarbage.pending_hunts.Copy()
	var/old_hunt_started_at = SSgarbage.hunt_started_at
	var/list/old_counted_refs = SSgarbage.hunt_counted_refs
	SSgarbage.hunt_counted_refs = list()
	var/old_totaldels = SSgarbage.totaldels
	var/old_delslasttick = SSgarbage.delslasttick
	var/old_fail_count = SSgarbage.fail_counts[GC_QUEUE_HARDDELETE]
	var/old_highest_del_ms = SSgarbage.highest_del_ms
	var/old_highest_del_type_string = SSgarbage.highest_del_type_string
	var/hard_delete_wait = SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE]
	var/datum/live_hunt_kill_target/target = new
	SSgarbage.items[/datum/live_hunt_kill_target] = new /datum/qdel_item(/datum/live_hunt_kill_target)
	var/due_at = world.time - hard_delete_wait - 1
	target.gc_destroyed = due_at

	SSgarbage.can_fire = FALSE
	CONFIG_SET(flag/live_reference_hunt, TRUE)
	SSgarbage.max_hunted_types = length(SSgarbage.hunted_types) + 1
	SSgarbage.last_hunt_end = -1
	SSgarbage.try_hunt_references(target, 1)
	var/search_started = target.search_started
	var/hunted_before = SSgarbage.hunted_ref

	// A fire that paused leaves HandleQueue() a count of handled entries to cut on its next call. This call cuts them from the real queue and handles nothing.
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = INFINITY
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.collection_timeout[GC_QUEUE_HARDDELETE] = hard_delete_wait
	var/list/real_queues = SSgarbage.queues
	SSgarbage.queues = list(list(), list(), list())
	var/list/hard_queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	SSgarbage.hunt_started_at = -INFINITY
	hard_queue[++hard_queue.len] = list(due_at, target, target.gc_destroyed)
	target = null
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.HandleQueue(GC_QUEUE_HARDDELETE)
	SSgarbage.queues = real_queues
	var/hunted_after_delete = SSgarbage.hunted_ref
	for(var/i in 1 to 6)
		sleep(world.tick_lag)
	var/end_after = SSgarbage.last_hunt_end

	CONFIG_SET(flag/live_reference_hunt, old_hunt_enabled)
	SSgarbage.max_hunted_types = old_max_hunted_types
	SSgarbage.last_hunt_end = old_last_hunt_end
	SSgarbage.hunted_types = old_hunted_types
	SSgarbage.pending_hunts = old_pending_hunts
	SSgarbage.hunted_ref = null
	SSgarbage.hunt_started_at = old_hunt_started_at
	SSgarbage.hunt_counted_refs = old_counted_refs
	SSgarbage.can_fire = old_can_fire
	SSgarbage.totaldels = old_totaldels
	SSgarbage.delslasttick = old_delslasttick
	SSgarbage.fail_counts[GC_QUEUE_HARDDELETE] = old_fail_count
	SSgarbage.highest_del_ms = old_highest_del_ms
	SSgarbage.highest_del_type_string = old_highest_del_type_string
	SSgarbage.items -= /datum/live_hunt_kill_target

	TEST_ASSERT(search_started, "the search did not start")
	TEST_ASSERT(hunted_before, "no search was running")
	TEST_ASSERT_NULL(hunted_after_delete, "hunted_ref after the past-timeout hard delete")
	TEST_ASSERT(end_after != -1, "the search did not end after its object was hard deleted past the timeout")

#undef CLIENT_CHECK_TEST_HOLDERS
#undef CLIENT_CHECK_TEST_SCREEN
#undef CLIENT_CHECK_TEST_IMAGES
#undef CLIENT_CHECK_TEST_TIMER
#undef CLIENT_CHECK_TEST_MAX_BURN
#endif
