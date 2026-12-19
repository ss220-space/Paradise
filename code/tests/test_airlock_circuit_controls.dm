/// Checks the controls on both mapped and constructed programmable airlocks.
/datum/unit_test/room_test/airlock_circuit_controls

/datum/unit_test/room_test/airlock_circuit_controls/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/screwdriver/driver = allocate(/obj/item/screwdriver)
	driver.toolspeed = 0
	var/turf/door_turf = get_step(user, EAST)
	var/obj/machinery/door/airlock/mapped = allocate(/obj/machinery/door/airlock/shell, door_turf)
	check_controls(mapped, user, driver)
	if(!succeeded)
		return

	qdel(mapped)
	var/obj/structure/door_assembly/assembly = allocate(/obj/structure/door_assembly, door_turf)
	assembly.state = AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER
	assembly.airlock_electronics = allocate(/obj/item/airlock_electronics, assembly)
	assembly.access_electronics = allocate(/obj/item/access_control, assembly)
	assembly.access_electronics.shell = TRUE
	assembly.access_electronics.selected_accesses = list(ACCESS_CAPTAIN)
	driver.melee_attack_chain(user, assembly, list())
	var/obj/machinery/door/airlock/built = locate(/obj/machinery/door/airlock) in door_turf
	TEST_ASSERT_NOTNULL(built, "The assembly did not produce an airlock")
	TEST_ASSERT_EQUAL(built.type, /obj/machinery/door/airlock, "The constructed airlock should be an ordinary airlock type")
	check_controls(built, user, driver)

/// Checks the tool dispatch, circuit location, and tooltip state for a programmable airlock.
/datum/unit_test/room_test/airlock_circuit_controls/proc/check_controls(obj/machinery/door/airlock/airlock, mob/living/carbon/human/user, obj/item/screwdriver/driver)
	var/datum/component/shell/shell = airlock.GetComponent(/datum/component/shell)
	TEST_ASSERT_NOTNULL(shell, "Airlock has no circuit shell")
	if(user.get_active_hand() != driver)
		TEST_ASSERT(user.put_in_active_hand(driver), "Could not hold the screwdriver")
	driver.melee_attack_chain(user, airlock, list())
	TEST_ASSERT(airlock.panel_open, "Could not open the panel")

	var/obj/item/integrated_circuit/board = allocate(/obj/item/integrated_circuit)
	TEST_ASSERT(user.put_in_inactive_hand(board), "Could not hold the board")
	user.swap_hand()
	board.melee_attack_chain(user, airlock, list())
	user.swap_hand()
	TEST_ASSERT_EQUAL(board.loc, airlock, "Could not install board")

	driver.melee_attack_chain(user, airlock, list())
	TEST_ASSERT_NOT(airlock.panel_open, "Primary screwdriver action must close the panel")
	TEST_ASSERT_EQUAL(board.loc, airlock, "Closing the panel must not remove the board")
	var/list/context = list()
	SEND_SIGNAL(airlock, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, context, driver, user)
	TEST_ASSERT_NULL(context[SCREENTIP_CONTEXT_RMB], "A closed panel must not offer circuit removal")
	var/list/secondary = list(RIGHT_CLICK = "1")
	driver.melee_attack_chain(user, airlock, secondary)
	TEST_ASSERT_EQUAL(board.loc, airlock, "Secondary screwdriver action must not remove a board through a closed panel")

	driver.melee_attack_chain(user, airlock, list())
	TEST_ASSERT(airlock.panel_open, "Could not reopen the panel")
	shell.set_locked(TRUE)
	context = list()
	SEND_SIGNAL(airlock, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, context, driver, user)
	TEST_ASSERT_NULL(context[SCREENTIP_CONTEXT_RMB], "A locked board must not offer circuit removal")
	driver.melee_attack_chain(user, airlock, secondary)
	TEST_ASSERT_EQUAL(board.loc, airlock, "Secondary screwdriver action must not remove a locked board")
	shell.set_locked(FALSE)

	board.admin_only = TRUE
	context = list()
	SEND_SIGNAL(airlock, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, context, driver, user)
	TEST_ASSERT_NULL(context[SCREENTIP_CONTEXT_RMB], "Unauthorized users must not see the removal action")
	driver.melee_attack_chain(user, airlock, secondary)
	TEST_ASSERT_EQUAL(shell.attached_circuit, board, "Unauthorized users must not remove admin-only circuits")
	board.admin_only = FALSE

	TEST_ASSERT(airlock.flags & HAS_CONTEXTUAL_SCREENTIPS, "The airlock must request contextual screentips")

	context = list()
	var/result = SEND_SIGNAL(airlock, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, context, driver, user)
	TEST_ASSERT(result & CONTEXTUAL_SCREENTIP_SET, "The hover action must be visible")
	TEST_ASSERT_EQUAL(context[SCREENTIP_CONTEXT_RMB], "Снять плату", "The open panel must offer circuit removal with the screwdriver")
	driver.melee_attack_chain(user, airlock, secondary)
	TEST_ASSERT(airlock.panel_open, "Removing the board must not close the panel")
	TEST_ASSERT_NULL(shell.attached_circuit, "The board should be detached")
	TEST_ASSERT_EQUAL(user.get_inactive_hand(), board, "The removed board should be recovered in the user's free hand")
	context = list()
	SEND_SIGNAL(airlock, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, context, driver, user)
	TEST_ASSERT_NULL(context[SCREENTIP_CONTEXT_RMB], "An empty shell must not offer circuit removal")

	user.swap_hand()
	board.melee_attack_chain(user, airlock, list())
	user.swap_hand()
	TEST_ASSERT_EQUAL(shell.attached_circuit, board, "Could not reinstall the board")
	var/obj/item/wrench/wrench = allocate(/obj/item/wrench)
	TEST_ASSERT(user.put_in_inactive_hand(wrench), "Could not fill the other hand")
	driver.melee_attack_chain(user, airlock, secondary)
	TEST_ASSERT_EQUAL(board.loc, get_turf(user), "The board should land at the user's feet when both hands are full")
	TEST_ASSERT_EQUAL(user.get_active_hand(), driver, "The screwdriver should remain in the active hand")
	TEST_ASSERT_EQUAL(user.get_inactive_hand(), wrench, "The other item should remain in hand")
	TEST_ASSERT(user.drop_item_ground(wrench), "Could not free the hand for the next check")
