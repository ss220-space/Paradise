/// Counts how many times one signal reaches one datum.
/datum/signal_alias_counter
	/// How many times the signal arrived.
	var/count = 0

/datum/signal_alias_counter/New(datum/target, signal)
	. = ..()
	RegisterSignal(target, signal, PROC_REF(on_signal))

/// Adds one to `count` each time the signal reaches `source`.
/datum/signal_alias_counter/proc/on_signal(datum/source)
	SIGNAL_HANDLER
	count++

/// Checks that signals sent from one proc have their own strings, so each listener hears only its own signal.
/datum/unit_test/signal_alias_strings
	/// Counters made by this test, deleted at the end.
	var/list/counters = list()

/datum/unit_test/signal_alias_strings/Destroy()
	QDEL_LIST_CONTENTS(counters)
	return ..()

/// Returns a new counter for `signal` on `target`.
/datum/unit_test/signal_alias_strings/proc/count_signal(datum/target, signal)
	var/datum/signal_alias_counter/counter = new(target, signal)
	counters += counter
	return counter

/datum/unit_test/signal_alias_strings/Run()
	var/obj/item/item = allocate(/obj/item)
	var/mob/living/carbon/human/clicker = allocate(/mob/living/carbon/human)
	clicker.a_intent = INTENT_HELP

	var/datum/signal_alias_counter/dir_change = count_signal(item, COMSIG_ATOM_DIR_CHANGE)
	var/datum/signal_alias_counter/post_dir_change = count_signal(item, COMSIG_ATOM_POST_DIR_CHANGE)
	item.setDir(item.dir == NORTH ? SOUTH : NORTH)
	TEST_ASSERT_EQUAL(dir_change.count, 1, "COMSIG_ATOM_DIR_CHANGE count after one setDir()")
	TEST_ASSERT_EQUAL(post_dir_change.count, 1, "COMSIG_ATOM_POST_DIR_CHANGE count after one setDir()")

	var/datum/signal_alias_counter/pre_emp = count_signal(item, COMSIG_ATOM_PRE_EMP_ACT)
	var/datum/signal_alias_counter/emp = count_signal(item, COMSIG_ATOM_EMP_ACT)
	item.emp_act(EMP_LIGHT)
	TEST_ASSERT_EQUAL(pre_emp.count, 1, "COMSIG_ATOM_PRE_EMP_ACT count after one emp_act()")
	TEST_ASSERT_EQUAL(emp.count, 1, "COMSIG_ATOM_EMP_ACT count after one emp_act()")

	var/datum/signal_alias_counter/clicker_attack = count_signal(clicker, COMSIG_MOB_ATTACK_RANGED)
	var/datum/signal_alias_counter/clicker_attacked = count_signal(clicker, COMSIG_MOB_ATTACKED_RANGED)
	var/datum/signal_alias_counter/target_attack = count_signal(item, COMSIG_MOB_ATTACK_RANGED)
	var/datum/signal_alias_counter/target_attacked = count_signal(item, COMSIG_MOB_ATTACKED_RANGED)
	clicker.RangedAttack(item)
	TEST_ASSERT_EQUAL(clicker_attack.count, 1, "COMSIG_MOB_ATTACK_RANGED count on the clicker")
	TEST_ASSERT_EQUAL(clicker_attacked.count, 0, "COMSIG_MOB_ATTACKED_RANGED count on the clicker")
	TEST_ASSERT_EQUAL(target_attack.count, 0, "COMSIG_MOB_ATTACK_RANGED count on the target")
	TEST_ASSERT_EQUAL(target_attacked.count, 1, "COMSIG_MOB_ATTACKED_RANGED count on the target")

	var/datum/signal_alias_counter/carbon_try = count_signal(clicker, COMSIG_CARBON_TRY_PUT_IN_HAND)
	var/datum/signal_alias_counter/carbon_try_on_item = count_signal(item, COMSIG_CARBON_TRY_PUT_IN_HAND)
	var/datum/signal_alias_counter/item_try = count_signal(item, COMSIG_ITEM_TRY_PUT_IN_HAND)
	var/datum/signal_alias_counter/item_try_on_carbon = count_signal(clicker, COMSIG_ITEM_TRY_PUT_IN_HAND)
	clicker.put_in_hand_check(item)
	TEST_ASSERT_EQUAL(carbon_try.count, 1, "COMSIG_CARBON_TRY_PUT_IN_HAND count on the carbon")
	TEST_ASSERT_EQUAL(carbon_try_on_item.count, 0, "COMSIG_CARBON_TRY_PUT_IN_HAND count on the item")
	TEST_ASSERT_EQUAL(item_try.count, 1, "COMSIG_ITEM_TRY_PUT_IN_HAND count on the item")
	TEST_ASSERT_EQUAL(item_try_on_carbon.count, 0, "COMSIG_ITEM_TRY_PUT_IN_HAND count on the carbon")
