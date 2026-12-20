/// A module deleted while attached must leave every list and action of its chassis.
/datum/unit_test/room_test/mecha_equipment_qdel_unlinks

/datum/unit_test/room_test/mecha_equipment_qdel_unlinks/Run()
	var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	mech.occupant = pilot
	drill.attach(mech, MECH_HAND_LEFT)
	var/datum/action/module_action = mech.module_actions[drill]
	var/was_selected = mech.selected_equipment_in_hands[MECH_HAND_LEFT] == drill
	TEST_ASSERT_NOTNULL(module_action, "the attached drill got no module action")
	TEST_ASSERT(module_action in pilot.actions, "the pilot did not get the drill's module action")
	qdel(drill)
	mech.occupant = null

	TEST_ASSERT(QDELETED(module_action), "the deleted drill's module action was not deleted")
	TEST_ASSERT_NOT(module_action in pilot.actions, "the pilot kept the deleted drill's module action")
	TEST_ASSERT(was_selected, "the attached drill was not selected")
	TEST_ASSERT_NULL(drill.chassis, "the deleted drill kept its chassis")
	TEST_ASSERT_NOT(drill in mech.equipment, "the deleted drill stayed in the mech's equipment")
	TEST_ASSERT_NOT(drill in mech.equipment_in_hands?[MECH_HAND_LEFT], "the deleted drill stayed in the mech's left hand")
	TEST_ASSERT_NULL(mech.selected_equipment_in_hands[MECH_HAND_LEFT], "the deleted drill stayed selected")
	TEST_ASSERT_NOT(drill in mech.module_actions, "the deleted drill kept its module action")

/// An integrated module refuses to detach, but deleting it still takes it out of every list and action of its chassis.
/datum/unit_test/room_test/mecha_integrated_equipment_qdel_unlinks

/datum/unit_test/room_test/mecha_integrated_equipment_qdel_unlinks/Run()
	var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	mech.occupant = pilot
	drill.attach(mech, MECH_HAND_LEFT)
	drill.integrated = TRUE

	TEST_ASSERT_NOT(drill.detach(get_turf(mech)), "the integrated drill was detached")
	TEST_ASSERT_EQUAL(drill.chassis, mech, "the integrated drill lost its chassis on a refused detach")
	TEST_ASSERT(drill in mech.equipment, "the integrated drill left the mech's equipment on a refused detach")
	var/datum/action/module_action = mech.module_actions[drill]
	TEST_ASSERT_NOTNULL(module_action, "the integrated drill lost its module action on a refused detach")

	qdel(drill)
	mech.occupant = null

	TEST_ASSERT_NULL(drill.chassis, "the deleted integrated drill kept its chassis")
	TEST_ASSERT_NOT(drill in mech.equipment, "the deleted integrated drill stayed in the mech's equipment")
	TEST_ASSERT_NOT(drill in mech.equipment_in_hands?[MECH_HAND_LEFT], "the deleted integrated drill stayed in the mech's left hand")
	TEST_ASSERT_NULL(mech.selected_equipment_in_hands[MECH_HAND_LEFT], "the deleted integrated drill stayed selected")
	TEST_ASSERT_NOT(drill in mech.module_actions, "the deleted integrated drill kept its module action")
	TEST_ASSERT(QDELETED(module_action), "the deleted integrated drill's module action was not deleted")

/// A mech destroyed into a wreck deletes its unsalvaged modules without runtimes, though the dense wreck blocks its turf.
/datum/unit_test/room_test/mecha_wreck_deletes_equipment
	/// Deleted modules still in the mech's equipment when the mech's own deletion started.
	var/list/deleted_left

/// Records the deleted modules the mech still lists; its Destroy() clears the list, so the end state can't show them.
/datum/unit_test/room_test/mecha_wreck_deletes_equipment/proc/on_mech_qdeleting(obj/mecha/mech)
	SIGNAL_HANDLER
	deleted_left = list()
	for(var/obj/item/mecha_parts/mecha_equipment/module as anything in mech.equipment)
		if(QDELETED(module))
			deleted_left += "[module]"

/datum/unit_test/room_test/mecha_wreck_deletes_equipment/Run()
	var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley)
	var/turf/mech_turf = get_turf(mech)
	var/list/modules = list(
		allocate(/obj/item/mecha_parts/mecha_equipment/drill),
		allocate(/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp),
		allocate(/obj/item/mecha_parts/mecha_equipment/mining_scanner),
	)
	var/list/hands = list(MECH_HAND_LEFT, MECH_HAND_RIGHT, null)
	for(var/i in 1 to length(modules))
		var/obj/item/mecha_parts/mecha_equipment/module = modules[i]
		module.salvageable = FALSE
		module.attach(mech, hands[i])

	RegisterSignal(mech, COMSIG_QDELETING, PROC_REF(on_mech_qdeleting))
	var/runtimes_before = GLOB.total_runtimes
	mech.obj_destruction(BOMB)
	var/runtimes = GLOB.total_runtimes - runtimes_before
	var/obj/structure/mecha_wreckage/wreck = locate() in mech_turf
	if(wreck)
		LAZYADD(allocated, wreck)

	TEST_ASSERT_NOTNULL(deleted_left, "the destroyed mech was not deleted")
	TEST_ASSERT_EQUAL(length(deleted_left), 0, "deleted modules stayed in the mech's equipment: [jointext(deleted_left, ", ")]")
	TEST_ASSERT_EQUAL(runtimes, 0, "destroying the mech into a wreck raised runtimes")
	TEST_ASSERT_NOTNULL(wreck, "the destroyed mech left no wreck")
	for(var/obj/item/mecha_parts/mecha_equipment/module as anything in modules)
		TEST_ASSERT(QDELETED(module), "[module] was not deleted with the mech")
		TEST_ASSERT_NULL(module.chassis, "[module] kept its chassis")
		TEST_ASSERT_NOT(module in wreck.crowbar_salvage, "the wreck holds the unsalvaged [module]")

/// Detaching onto a turf moves the module out and frees it, also when a dense object stands on that turf.
/datum/unit_test/room_test/mecha_equipment_detach_to_turf

/datum/unit_test/room_test/mecha_equipment_detach_to_turf/Run()
	var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley)
	var/turf/mech_turf = get_turf(mech)
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	var/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/clamp = allocate(/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp)
	drill.attach(mech, MECH_HAND_LEFT)
	clamp.attach(mech, MECH_HAND_RIGHT)
	drill.set_ready_state(FALSE)

	drill.detach(get_turf(drill))
	TEST_ASSERT(drill.equip_ready, "the detached drill stayed not ready")
	TEST_ASSERT_EQUAL(drill.loc, mech_turf, "the detached drill is not on the mech's turf")
	TEST_ASSERT_NULL(drill.chassis, "the detached drill kept its chassis")
	TEST_ASSERT_NULL(drill.stored_in, "the detached drill kept its hand")
	TEST_ASSERT_NOT(drill in mech.equipment, "the detached drill stayed in the mech's equipment")
	TEST_ASSERT_NULL(mech.selected_equipment_in_hands[MECH_HAND_LEFT], "the detached drill stayed selected")
	TEST_ASSERT_NOT(HAS_TRAIT(drill, TRAIT_NODROP), "the detached drill can't be dropped")

	allocate(/obj/structure/mecha_wreckage/ripley, mech_turf)
	clamp.detach(mech_turf)
	TEST_ASSERT_EQUAL(clamp.loc, mech_turf, "the clamp did not reach the turf with a dense object")
	TEST_ASSERT_NULL(clamp.chassis, "the clamp detached onto a turf with a dense object kept its chassis")
	TEST_ASSERT_NOT(clamp in mech.equipment, "the clamp detached onto a turf with a dense object stayed in the mech's equipment")

/// A module salvaged into the wreck comes out free and works when attached to another mech.
/datum/unit_test/room_test/mecha_wreck_salvage_reattach

/datum/unit_test/room_test/mecha_wreck_salvage_reattach/Run()
	var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley)
	var/turf/mech_turf = get_turf(mech)
	var/obj/mecha/working/ripley/other = allocate(/obj/mecha/working/ripley, run_loc_floor_top_right)
	var/obj/item/mecha_parts/mecha_equipment/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/drill)
	mech.equipment_salvage_chance = 100
	drill.attach(mech, MECH_HAND_LEFT)

	mech.obj_destruction(BOMB)
	var/obj/structure/mecha_wreckage/wreck = locate() in mech_turf
	if(wreck)
		LAZYADD(allocated, wreck)

	TEST_ASSERT_NOTNULL(wreck, "the destroyed mech left no wreck")
	TEST_ASSERT(drill in wreck.crowbar_salvage, "the salvaged drill is not in the wreck's salvage")
	TEST_ASSERT_EQUAL(drill.loc, wreck, "the salvaged drill is not inside the wreck")
	TEST_ASSERT_NULL(drill.chassis, "the salvaged drill kept the destroyed mech as its chassis")
	TEST_ASSERT_NULL(drill.stored_in, "the salvaged drill kept its hand")
	TEST_ASSERT_NOT(HAS_TRAIT(drill, TRAIT_NODROP), "the salvaged drill can't be dropped")

	wreck.crowbar_salvage -= drill
	drill.forceMove(get_turf(other))
	drill.attach(other, MECH_HAND_LEFT)
	TEST_ASSERT(drill in other.equipment, "the salvaged drill did not attach to another mech")
	TEST_ASSERT_EQUAL(drill.chassis, other, "the salvaged drill did not take the other mech as its chassis")
	TEST_ASSERT_EQUAL(other.selected_equipment_in_hands[MECH_HAND_LEFT], drill, "the salvaged drill was not selected in the other mech")

/// A syringe gun upgrade, which the gun drops while the dying Odysseus handles its equipment, still gets its salvage roll.
/datum/unit_test/room_test/mecha_wreck_salvages_syringe_upgrade

/datum/unit_test/room_test/mecha_wreck_salvages_syringe_upgrade/Run()
	var/obj/mecha/medical/odysseus/mech = allocate(/obj/mecha/medical/odysseus)
	var/turf/mech_turf = get_turf(mech)
	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/gun = allocate(/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun)
	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/upgrade = allocate(/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade)
	gun.attach(mech, MECH_HAND_LEFT)
	upgrade.attach(mech)
	mech.equipment_salvage_chance = 100

	var/runtimes_before = GLOB.total_runtimes
	mech.obj_destruction(BOMB)
	var/runtimes = GLOB.total_runtimes - runtimes_before
	var/obj/structure/mecha_wreckage/wreck = locate() in mech_turf
	if(wreck)
		LAZYADD(allocated, wreck)

	TEST_ASSERT_EQUAL(runtimes, 0, "destroying the Odysseus with a syringe gun and its upgrade raised runtimes")
	TEST_ASSERT_NOTNULL(wreck, "the destroyed Odysseus left no wreck")
	TEST_ASSERT(gun in wreck.crowbar_salvage, "the syringe gun was not salvaged")
	TEST_ASSERT(upgrade in wreck.crowbar_salvage, "the syringe gun upgrade was not salvaged")
	TEST_ASSERT_EQUAL(upgrade.loc, wreck, "the salvaged syringe gun upgrade is not inside the wreck")

/// A mech deleted without a wreck frees its modules without runtimes, the syringe gun dropping its upgrade included.
/datum/unit_test/room_test/mecha_qdel_frees_equipment

/datum/unit_test/room_test/mecha_qdel_frees_equipment/Run()
	var/obj/mecha/medical/odysseus/mech = allocate(/obj/mecha/medical/odysseus)
	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/gun = allocate(/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun)
	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/upgrade = allocate(/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade)
	gun.attach(mech, MECH_HAND_LEFT)
	upgrade.attach(mech)

	var/runtimes_before = GLOB.total_runtimes
	qdel(mech)
	var/runtimes = GLOB.total_runtimes - runtimes_before

	TEST_ASSERT_EQUAL(runtimes, 0, "deleting the Odysseus with a syringe gun and its upgrade raised runtimes")
	TEST_ASSERT(QDELETED(gun), "the syringe gun survived the deleted mech")
	TEST_ASSERT_NULL(gun.chassis, "the syringe gun kept the deleted mech as its chassis")
	TEST_ASSERT_NULL(upgrade.chassis, "the syringe gun upgrade kept the deleted mech as its chassis")
