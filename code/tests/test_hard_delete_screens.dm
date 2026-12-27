/// Stands in for a `/client`, which unit tests cannot create.
/datum/client_screen_standin
	var/list/screen = list()
	/// Whether the watching movable was still on this screen when `del` reached it.
	var/held_at_del

/// Types of their own, so that no other test adds to their deletion statistics.
/atom/movable/hard_delete_screens_test
	/// The stand-in whose screen this movable checks in its Del().
	var/datum/client_screen_standin/watched

/atom/movable/hard_delete_screens_test/Del()
	watched?.held_at_del = (src in watched.screen)
	return ..()

/datum/hard_delete_screens_test

/datum/unit_test/hard_delete_screens
	abstract_type = /datum/unit_test/hard_delete_screens

/// Hard deletes `thing` while `clients` stand in for the connected ones. Returns `type_info`, its type's deletion statistics.
/datum/unit_test/hard_delete_screens/proc/hard_delete(datum/thing, list/clients, datum/qdel_item/type_info = new(thing.type))
	var/thing_type = thing.type
	var/datum/qdel_item/old_type_info = SSgarbage.items[thing_type]
	var/list/old_clients = GLOB.clients
	SSgarbage.items[thing_type] = type_info
	GLOB.clients = clients
	SSgarbage.HardDelete(thing)
	GLOB.clients = old_clients
	if(old_type_info)
		SSgarbage.items[thing_type] = old_type_info
	else
		SSgarbage.items -= thing_type
	return type_info

/// A movable must leave every screen before `del`, and its type must be reported.
/datum/unit_test/hard_delete_screens/on_screens/Run()
	var/atom/movable/hard_delete_screens_test/thing = allocate(/atom/movable/hard_delete_screens_test)
	var/atom/movable/hard_delete_screens_test/other = allocate(/atom/movable/hard_delete_screens_test)
	var/datum/client_screen_standin/first = allocate(/datum/client_screen_standin)
	var/datum/client_screen_standin/no_screen = allocate(/datum/client_screen_standin)
	var/datum/client_screen_standin/without = allocate(/datum/client_screen_standin)
	var/datum/client_screen_standin/last = allocate(/datum/client_screen_standin)
	first.screen += list(other, thing)
	no_screen.screen = null
	without.screen += other
	last.screen += thing
	thing.watched = last

	var/datum/qdel_item/type_info = hard_delete(thing, list(first, null, no_screen, without, last))
	TEST_ASSERT_NULL(thing, "the movable was not deleted")
	TEST_ASSERT_EQUAL(last.held_at_del, FALSE, "the movable was on the last screen when it was deleted")
	TEST_ASSERT_EQUAL(type_info.hard_deletes, 1, "hard deletes counted for the type")
	TEST_ASSERT_EQUAL(length(first.screen), 1, "things left on the first screen")
	TEST_ASSERT_EQUAL(first.screen[1], other, "another movable was taken off the first screen")
	TEST_ASSERT_NULL(no_screen.screen, "a client without a screen got one")
	TEST_ASSERT_EQUAL(length(without.screen), 1, "things left on the screen without the movable")
	TEST_ASSERT_EQUAL(length(last.screen), 0, "things left on the last screen")
	TEST_ASSERT_EQUAL(type_info.extra_details?.Join("|"), "Was still on the screen of 2 clients", "details reported for the type")

/// A type that leaks many movables must not repeat the same detail for each of them.
/datum/unit_test/hard_delete_screens/repeated/Run()
	var/datum/qdel_item/type_info
	for(var/i in 1 to 2)
		var/atom/movable/hard_delete_screens_test/thing = allocate(/atom/movable/hard_delete_screens_test)
		var/datum/client_screen_standin/holder = allocate(/datum/client_screen_standin)
		holder.screen += thing
		type_info = type_info ? hard_delete(thing, list(holder), type_info) : hard_delete(thing, list(holder))
	TEST_ASSERT_EQUAL(type_info.hard_deletes, 2, "hard deletes counted for the type")
	TEST_ASSERT_EQUAL(type_info.extra_details?.Join("|"), "Was still on the screen of 1 client", "details reported for the type")

/// A movable on no screen must be deleted with nothing reported.
/datum/unit_test/hard_delete_screens/on_no_screen/Run()
	var/atom/movable/hard_delete_screens_test/thing = allocate(/atom/movable/hard_delete_screens_test)
	var/datum/client_screen_standin/without = allocate(/datum/client_screen_standin)
	var/datum/qdel_item/type_info = hard_delete(thing, list(without))
	TEST_ASSERT_NULL(thing, "the movable was not deleted")
	TEST_ASSERT_NULL(type_info.extra_details, "details were reported for a movable on no screen")

/// Screens hold only movables, so nothing must look for another datum there.
/datum/unit_test/hard_delete_screens/not_movable/Run()
	var/datum/hard_delete_screens_test/thing = allocate(/datum/hard_delete_screens_test)
	var/datum/client_screen_standin/holder = allocate(/datum/client_screen_standin)
	holder.screen += thing
	var/datum/qdel_item/type_info = hard_delete(thing, list(holder))
	TEST_ASSERT_NULL(thing, "the datum was not deleted")
	TEST_ASSERT_EQUAL(length(holder.screen), 1, "length of the list that held the datum")
	TEST_ASSERT_NULL(type_info.extra_details, "details were reported for a datum that is not a movable")
