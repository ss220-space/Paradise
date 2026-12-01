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

#undef CLIENT_CHECK_TEST_HOLDERS
#undef CLIENT_CHECK_TEST_SCREEN
#undef CLIENT_CHECK_TEST_IMAGES
#undef CLIENT_CHECK_TEST_TIMER
#endif
