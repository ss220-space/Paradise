/// Checks that a `DROPDEL` item put on a mob stays alive, and when dropped ends up deleted and in null space, not on the floor.
/datum/unit_test/room_test/dropdel_item_equip_and_drop

/datum/unit_test/room_test/dropdel_item_equip_and_drop/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/restraints/handcuffs/energy/cult/used/shackles = new(null)
	TEST_ASSERT(wearer.apply_restraints(shackles, ITEM_SLOT_HANDCUFFED, TRUE), "The wearer was not shackled")
	TEST_ASSERT(!QDELETED(shackles), "The shackles deleted themselves while being put on")

	wearer.uncuff()

	TEST_ASSERT(QDELETED(shackles), "The shackles did not delete themselves on drop")
	TEST_ASSERT_NULL(wearer.handcuffed, "The wearer is still shackled")
	TEST_ASSERT_NULL(shackles.loc, "The deleted shackles were left in a location")

/// Checks that a cryopod despawn does not leave a `DROPDEL` item of its occupant in the pod or on the floor.
/datum/unit_test/room_test/cryopod_despawn_dropdel_item

/datum/unit_test/room_test/cryopod_despawn_dropdel_item/Run()
	var/obj/machinery/cryopod/pod = allocate(/obj/machinery/cryopod)
	pod.control_computer = allocate(/obj/machinery/computer/cryopod)
	pod.syndicate = TRUE
	var/mob/living/carbon/human/occupant = allocate(/mob/living/carbon/human)
	var/obj/item/restraints/handcuffs/energy/cult/used/shackles = new(null)
	TEST_ASSERT(occupant.apply_restraints(shackles, ITEM_SLOT_HANDCUFFED, TRUE), "The occupant was not shackled")
	pod.take_occupant(occupant)

	pod.despawn_occupant()

	TEST_ASSERT(QDELETED(occupant), "The pod did not delete its occupant")
	TEST_ASSERT(QDELETED(shackles), "The shackles did not delete themselves on drop")
	TEST_ASSERT_NULL(shackles.loc, "The deleted shackles were left in a location")

/// The same check for an alien, which has its own `equip_to_slot`.
/datum/unit_test/room_test/dropdel_item_equip_and_drop_alien

/datum/unit_test/room_test/dropdel_item_equip_and_drop_alien/Run()
	var/mob/living/carbon/alien/humanoid/hunter/wearer = allocate(/mob/living/carbon/alien/humanoid/hunter)
	var/obj/item/restraints/handcuffs/energy/cult/used/shackles = new(null)
	TEST_ASSERT(wearer.apply_restraints(shackles, ITEM_SLOT_HANDCUFFED, TRUE), "The alien was not shackled")
	TEST_ASSERT(!QDELETED(shackles), "The shackles deleted themselves while being put on the alien")

	wearer.uncuff()

	TEST_ASSERT(QDELETED(shackles), "The shackles did not delete themselves when the alien dropped them")
	TEST_ASSERT_NULL(wearer.handcuffed, "The alien is still shackled")
	TEST_ASSERT_NULL(shackles.loc, "The deleted shackles were left in a location")

/// Earmuffs on one ear create a `DROPDEL` item inside the wearer for the other ear; putting it on must not delete it.
/datum/unit_test/room_test/earmuffs_both_ears

/datum/unit_test/room_test/earmuffs_both_ears/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/ears/earmuffs/muffs = allocate(/obj/item/clothing/ears/earmuffs)
	TEST_ASSERT(wearer.equip_to_slot_if_possible(muffs, ITEM_SLOT_EAR_LEFT), "The earmuffs could not be put on")
	TEST_ASSERT_EQUAL(wearer.l_ear, muffs, "The earmuffs fell off the left ear")
	TEST_ASSERT(wearer.r_ear && !QDELETED(wearer.r_ear), "The earmuffs' item for the other ear was deleted or never put on")

/// Moving a held item to another slot takes it out of the hand.
/datum/unit_test/room_test/equip_from_hand_leaves_hand

/datum/unit_test/room_test/equip_from_hand_leaves_hand/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/head/beret/hat = allocate(/obj/item/clothing/head/beret)
	wearer.equip_to_slot(hat, ITEM_SLOT_HAND_LEFT)
	TEST_ASSERT_EQUAL(wearer.l_hand, hat, "The hat was not put in the left hand")
	wearer.equip_to_slot(hat, ITEM_SLOT_HEAD)
	TEST_ASSERT_EQUAL(wearer.head, hat, "The hat was not put on the head")
	TEST_ASSERT_NULL(wearer.l_hand, "The hat put on the head is still in the left hand")

	var/mob/living/carbon/alien/humanoid/hunter/alien = allocate(/mob/living/carbon/alien/humanoid/hunter)
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	alien.equip_to_slot(pen, ITEM_SLOT_HAND_LEFT)
	TEST_ASSERT_EQUAL(alien.l_hand, pen, "The pen was not put in the alien's left hand")
	alien.equip_to_slot(pen, ITEM_SLOT_POCKET_LEFT)
	TEST_ASSERT_EQUAL(alien.l_store, pen, "The pen was not put in the alien's pocket")
	TEST_ASSERT_NULL(alien.l_hand, "The pen put in the alien's pocket is still in its left hand")
