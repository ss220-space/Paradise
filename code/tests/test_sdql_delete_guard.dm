/// A datum that SDQL and admin proc calls may delete, and that counts its `Destroy()` calls.
/datum/sdql_delete_guard_target
	/// How many times `Destroy()` ran on this datum.
	var/destroy_calls = 0

/datum/sdql_delete_guard_target/Destroy()
	destroy_calls++
	return ..()

/// A target that rejects deletion the way `/datum/admins` does.
/datum/sdql_delete_guard_target/protected

/datum/sdql_delete_guard_target/protected/can_vv_delete()
	return FALSE

/datum/sdql_delete_guard_target/protected/Destroy(force)
	if(refuse_admin_proccall_delete(src))
		return QDEL_HINT_LETMELIVE
	return ..()

/// Holds the targets so a query can select them without scanning every datum in the world.
/datum/sdql_delete_guard_holder
	/// The targets, the protected one first so the query has to go on past it.
	var/list/targets

/// Force-deletes `target`, as some procs an admin can call do with their arguments.
/datum/sdql_delete_guard_holder/proc/force_delete(datum/target)
	qdel(target, TRUE)

/**
 * Targets and holder for the SDQL delete guard tests; runs queries the way a non-superuser admin would.
 *
 * `HandleUserlessSDQL()` runs the query with `usr` set to the proc call handler, so `WrapAdminProcCall()` has a caller,
 * and every `/datum/sdql2_query` starts with `superuser` FALSE.
 */
/datum/sdql_delete_guard_fixture
	/// The target whose `can_vv_delete()` returns FALSE.
	var/datum/sdql_delete_guard_target/protected/protected_target
	/// The target that may be deleted.
	var/datum/sdql_delete_guard_target/plain_target
	/// The holder that queries select the targets from.
	var/datum/sdql_delete_guard_holder/holder
	/// `GLOB.LastAdminCalledProc` before the test, restored afterwards.
	var/old_last_called_proc
	/// `GLOB.LastAdminCalledTargetUID` before the test, restored afterwards.
	var/old_last_called_target_uid
	/// The proc call handler's name before the test: `remove_caller()` leaves "ProcCall Handler ()" behind.
	var/old_handler_name

/datum/sdql_delete_guard_fixture/New()
	old_last_called_proc = GLOB.LastAdminCalledProc
	old_last_called_target_uid = GLOB.LastAdminCalledTargetUID
	old_handler_name = GLOB.AdminProcCallHandler.name
	protected_target = new
	plain_target = new
	holder = new
	holder.targets = list(protected_target, plain_target)

/datum/sdql_delete_guard_fixture/Destroy()
	holder.targets = null
	QDEL_NULL(holder)
	QDEL_NULL(protected_target)
	QDEL_NULL(plain_target)
	GLOB.LastAdminCalledProc = old_last_called_proc
	GLOB.LastAdminCalledTargetUID = old_last_called_target_uid
	GLOB.AdminProcCallHandler.name = old_handler_name
	return ..()

/**
 * Runs a query on the targets as a non-superuser.
 *
 * Arguments:
 * * query_head - the query up to its selector, e.g. "DELETE"
 *
 * Returns the query that ran.
 */
/datum/sdql_delete_guard_fixture/proc/run_on_targets(query_head)
	var/holder_ref = copytext("\ref[holder]", 2, -1)
	HandleUserlessSDQL("sdql_delete_guard test", "[query_head] /datum/sdql_delete_guard_target IN {[holder_ref]}.targets")
	return GLOB.sdql2_queries[length(GLOB.sdql2_queries)]

/datum/unit_test/sdql_delete_guard_delete_query/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	var/datum/sdql2_query/query = fixture.run_on_targets("DELETE")
	TEST_ASSERT(QDELETED(fixture.plain_target), "DELETE kept a datum that may be deleted")
	TEST_ASSERT(!QDELETED(fixture.protected_target), "DELETE deleted a datum whose can_vv_delete() is FALSE")
	TEST_ASSERT_EQUAL(fixture.protected_target.destroy_calls, 0, "Destroy() calls on the protected datum")
	TEST_ASSERT_EQUAL(query.obj_count_skipped, 1, "skipped count of the DELETE query")

/datum/unit_test/sdql_delete_guard_global_qdel_call/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	fixture.run_on_targets("CALL global.qdel(src) ON")
	TEST_ASSERT(QDELETED(fixture.plain_target), "CALL global.qdel(src) kept a datum that may be deleted")
	TEST_ASSERT(!QDELETED(fixture.protected_target), "CALL global.qdel(src) deleted a datum whose can_vv_delete() is FALSE")
	TEST_ASSERT_EQUAL(fixture.protected_target.destroy_calls, 0, "Destroy() calls on the protected datum")

/datum/unit_test/sdql_delete_guard_destroy_call/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	fixture.run_on_targets("CALL Destroy() ON")
	TEST_ASSERT_EQUAL(fixture.plain_target.destroy_calls, 1, "Destroy() calls on the datum that may be deleted")
	TEST_ASSERT_EQUAL(fixture.protected_target.destroy_calls, 0, "Destroy() calls on the protected datum")

/datum/unit_test/sdql_delete_guard_signal_qdel_call/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	fixture.run_on_targets("CALL signal_qdel() ON")
	TEST_ASSERT(QDELETED(fixture.plain_target), "CALL signal_qdel() kept a datum that may be deleted")
	TEST_ASSERT(!QDELETED(fixture.protected_target), "CALL signal_qdel() deleted a datum whose can_vv_delete() is FALSE")

/datum/unit_test/sdql_delete_guard_selfdelete_call/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	fixture.run_on_targets("CALL selfdelete() ON")
	TEST_ASSERT(QDELETED(fixture.plain_target), "CALL selfdelete() kept a datum that may be deleted")
	TEST_ASSERT(!QDELETED(fixture.protected_target), "CALL selfdelete() deleted a datum whose can_vv_delete() is FALSE")

/datum/unit_test/sdql_delete_guard_list_qdel_call/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	fixture.run_on_targets("CALL global.______qdel_list_wrapper(\[src\]) ON")
	TEST_ASSERT(QDELETED(fixture.plain_target), "CALL global.______qdel_list_wrapper(\[src\]) kept a datum that may be deleted")
	TEST_ASSERT(!QDELETED(fixture.protected_target), "CALL global.______qdel_list_wrapper(\[src\]) deleted a datum whose can_vv_delete() is FALSE")

/datum/unit_test/sdql_delete_guard_garbage_call/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	HandleUserlessProcCall("sdql_delete_guard test", SSgarbage, "HardDelete", list(fixture.protected_target))
	// HardDelete() uses `del`, which nulls every reference to the datum.
	TEST_ASSERT(fixture.protected_target, "SSgarbage.HardDelete() deleted a datum whose can_vv_delete() is FALSE")
	HandleUserlessProcCall("sdql_delete_guard test", SSgarbage, "Queue", list(fixture.protected_target))
	TEST_ASSERT(!QDELETED(fixture.protected_target), "SSgarbage.Queue() queued a datum whose can_vv_delete() is FALSE")

/datum/unit_test/sdql_delete_guard_named_qdel_argument/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	HandleUserlessProcCall("sdql_delete_guard test", GLOBAL_PROC, "qdel", list("to_delete" = fixture.protected_target))
	TEST_ASSERT(!QDELETED(fixture.protected_target), "qdel(to_delete = ...) deleted a datum whose can_vv_delete() is FALSE")
	HandleUserlessProcCall("sdql_delete_guard test", GLOBAL_PROC, "qdel", list("to_delete" = fixture.plain_target))
	TEST_ASSERT(QDELETED(fixture.plain_target), "qdel(to_delete = ...) kept a datum that may be deleted")

/datum/unit_test/sdql_delete_guard_argument_deleting_proc/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	var/obj/item/item = allocate(/obj/item)
	HandleUserlessProcCall("sdql_delete_guard test", item, "remove_item_action", list(fixture.protected_target))
	TEST_ASSERT(!QDELETED(fixture.protected_target), "A proc that deletes its argument deleted a datum whose can_vv_delete() is FALSE")
	HandleUserlessProcCall("sdql_delete_guard test", item, "remove_item_action", list(fixture.plain_target))
	TEST_ASSERT(QDELETED(fixture.plain_target), "A proc that deletes its argument kept a datum that may be deleted")

/datum/unit_test/sdql_delete_guard_forced_argument_delete/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	HandleUserlessProcCall("sdql_delete_guard test", fixture.holder, "force_delete", list(fixture.protected_target))
	TEST_ASSERT(!QDELETED(fixture.protected_target), "A proc that force-deletes its argument deleted a datum whose can_vv_delete() is FALSE")
	HandleUserlessProcCall("sdql_delete_guard test", fixture.holder, "force_delete", list(fixture.plain_target))
	TEST_ASSERT(QDELETED(fixture.plain_target), "A proc that force-deletes its argument kept a datum that may be deleted")

/datum/unit_test/sdql_delete_guard_delete_outside_proc_call/Run()
	var/datum/sdql_delete_guard_target/protected/target = allocate(/datum/sdql_delete_guard_target/protected)
	qdel(target)
	TEST_ASSERT(QDELETED(target), "qdel() outside an admin proc call kept a datum whose can_vv_delete() is FALSE")
	TEST_ASSERT_EQUAL(target.destroy_calls, 1, "Destroy() calls on the protected datum after qdel()")
	var/datum/sdql_delete_guard_target/protected/forced_target = allocate(/datum/sdql_delete_guard_target/protected)
	qdel(forced_target, TRUE)
	TEST_ASSERT(QDELETED(forced_target), "qdel(force = TRUE) outside an admin proc call kept a datum whose can_vv_delete() is FALSE")
	TEST_ASSERT_EQUAL(forced_target.destroy_calls, 1, "Destroy() calls on the protected datum after qdel(force = TRUE)")

/datum/unit_test/sdql_delete_guard_bitfield/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	var/datum/bitfield/bitfield = allocate(/datum/bitfield)
	var/obj/item/item = allocate(/obj/item)
	HandleUserlessProcCall("sdql_delete_guard test", item, "remove_item_action", list(bitfield))
	TEST_ASSERT(!QDELETED(bitfield), "A proc that deletes its argument deleted a /datum/bitfield")
	HandleUserlessProcCall("sdql_delete_guard test", fixture.holder, "force_delete", list(bitfield))
	TEST_ASSERT(!QDELETED(bitfield), "A proc that force-deletes its argument deleted a /datum/bitfield")

/datum/unit_test/sdql_delete_guard_admin_holder/Run()
	TEST_ASSERT(GLOB.AdminProcCallHandler, "no proc call handler")
	var/datum/sdql_delete_guard_fixture/fixture = allocate(/datum/sdql_delete_guard_fixture)
	var/obj/item/item = allocate(/obj/item)
	// An underscore can't be in a real ckey, so no admin's entry in GLOB.admin_datums is replaced.
	var/test_ckey = "sdql_delete_guard_test"
	var/datum/admins/admin_holder = new("Test", 0, test_ckey)
	HandleUserlessProcCall("sdql_delete_guard test", item, "remove_item_action", list(admin_holder))
	var/kept_after_delete = !QDELETED(admin_holder)
	HandleUserlessProcCall("sdql_delete_guard test", fixture.holder, "force_delete", list(admin_holder))
	var/kept_after_forced_delete = !QDELETED(admin_holder)
	// Cleaned up before the asserts, which return early.
	GLOB.admin_datums -= test_ckey
	qdel(admin_holder)
	TEST_ASSERT(kept_after_delete, "A proc that deletes its argument deleted a /datum/admins")
	TEST_ASSERT(kept_after_forced_delete, "A proc that force-deletes its argument deleted a /datum/admins")
	TEST_ASSERT(QDELETED(admin_holder), "qdel() outside an admin proc call kept a /datum/admins")
