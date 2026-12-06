#ifdef LIVE_REFERENCE_HUNT
/// Stand-in clients the cost measurement scans.
#define CLIENT_CHECK_TEST_HOLDERS 100
/// Items in each stand-in's screen list for the cost measurement.
#define CLIENT_CHECK_TEST_SCREEN 200
/// Items in each stand-in's images list for the cost measurement.
#define CLIENT_CHECK_TEST_IMAGES 2000
/// rust_g timer id of the cost measurement.
#define CLIENT_CHECK_TEST_TIMER "live_hunt_client_check"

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

/// Checks SSgarbage's client var check: a hit in a direct var, a list key and an assoc value, no hit, a deleted object and the per-type cap.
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

/// Checks scan_holder() finds `target` in a direct var, a list key and an assoc value, and nowhere else.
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

	var/datum/client_check_stand_in/no_hit = new_stand_in(stand_ins)
	no_hit.eye = other
	no_hit.screen += other
	no_hit.seen["message"] = other
	TEST_ASSERT_EQUAL(length(SSgarbage.scan_holder(no_hit, target)), 0, "hits in a stand-in without the target")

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
	)
	TEST_ASSERT_EQUAL(length(lines), length(expected), "hit lines: [jointext(lines, " | ")]")
	for(var/line in expected)
		TEST_ASSERT(line in lines, "missing hit line [line]")

	var/datum/client_check_stand_in/no_hit = stand_ins[length(stand_ins)]
	lines = SSgarbage.client_check(path, ref, target.gc_destroyed, list(null, no_hit))
	TEST_ASSERT_EQUAL(jointext(lines, ";"), "## CLIENT CHECK No client var holds [path], 1 clients checked", "no hit")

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
	/// TRUE if it reaches its hard delete while its search runs.
	var/reaches_hard_delete = FALSE
	/// A failed object of another type that fails while this search runs.
	var/datum/fails_meanwhile

/datum/live_hunt_search_target/_search_references()
	searched_at = world.time
	if(reaches_hard_delete)
		// What HandleQueue() does when the searched object reaches the hard delete queue.
		SSgarbage.hunt_held_delete = TRUE
	if(fails_meanwhile)
		SSgarbage.try_hunt_references(fails_meanwhile, 1)
	references_to_clear = 0

/// A second failed type, which waits in pending_hunts while the first one's search runs.
/datum/live_hunt_search_target/pending

/// Checks a search whose object reached its hard delete while a second type waited: the object goes back to the hard delete queue once, and the second search starts on a later tick.
/datum/unit_test/live_hunt_held_delete
	/// Most ticks to wait for the pending search.
	var/max_wait_ticks = 10

/datum/unit_test/live_hunt_held_delete/Run()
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
	held.reaches_hard_delete = TRUE
	held.fails_meanwhile = waiting
	waiting.gc_destroyed = world.time

	// No real failed object may take the search while the hunt is on.
	SSgarbage.can_fire = FALSE
	CONFIG_SET(flag/live_reference_hunt, TRUE)
	SSgarbage.max_hunted_types = length(SSgarbage.hunted_types) + 2
	SSgarbage.last_hunt_end = -1
	SSgarbage.try_hunt_references(held, 1)
	var/ended_at = world.time
	var/held_flag_after = SSgarbage.hunt_held_delete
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
	SSgarbage.hunt_held_delete = FALSE
	SSgarbage.can_fire = old_can_fire
	held.fails_meanwhile = null
	held.gc_destroyed = null
	waiting.gc_destroyed = null
	qdel(held)
	qdel(waiting)

	TEST_ASSERT_NOTNULL(held_searched_at, "the first search did not run")
	TEST_ASSERT_EQUAL(held_queued, 1, "times the held object went back to the hard delete queue when its search ended")
	TEST_ASSERT_EQUAL(held_queued_later, 0, "the held object went back to the hard delete queue again after its search ended")
	TEST_ASSERT_NOT(held_flag_after, "the held flag stayed on after the search ended")
	TEST_ASSERT_NULL(hunted_ref_after, "the ended search still counts as running")
	TEST_ASSERT_EQUAL(pending_after, text_ref(waiting), "the second type was not pending when the first search ended")
	TEST_ASSERT_NOT(started_in_call, "the pending search started in the call where the first one ended")
	TEST_ASSERT_NOTNULL(waiting_searched_at, "the pending search did not start within [max_wait_ticks] ticks")
	TEST_ASSERT(waiting_searched_at > ended_at, "the pending search started in the tick the first one ended")

/// Removes every entry for `thing` from SSgarbage's hard delete queue and returns how many there were.
/datum/unit_test/live_hunt_held_delete/proc/take_from_hard_delete_queue(datum/thing)
	. = 0
	var/list/queue = SSgarbage.queues[GC_QUEUE_HARDDELETE]
	for(var/i in length(queue) to 1 step -1)
		var/list/entry = queue[i]
		if(entry[GC_QUEUE_ITEM_REF] == thing)
			queue.Cut(i, i + 1)
			.++

#undef CLIENT_CHECK_TEST_HOLDERS
#undef CLIENT_CHECK_TEST_SCREEN
#undef CLIENT_CHECK_TEST_IMAGES
#undef CLIENT_CHECK_TEST_TIMER
#endif
