/// Checks that toggling the riot helmet visor updates cover flags, icon states, and eyeshine overlays in both directions.
/datum/unit_test/room_test/riot_helmet_visor_and_eyeshine

/datum/unit_test/room_test/riot_helmet_visor_and_eyeshine/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/organ/internal/eyes/eyes = wearer.get_int_organ(/obj/item/organ/internal/eyes)
	TEST_ASSERT_NOTNULL(eyes, "Test human did not spawn with eyes")
	eyes.see_in_dark = EYE_SHINE_THRESHOLD + 1
	wearer.update_misc_effects()
	TEST_ASSERT(wearer.eyes_shine(), "Human with darksight eyes should have shining eyes when uncovered")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[MISC_LAYER], "Eyeshine overlay should be present before equipping riot helmet")

	var/obj/item/clothing/head/helmet/riot/helmet = allocate(/obj/item/clothing/head/helmet/riot)
	TEST_ASSERT_NOTNULL(locate(/datum/action/item_action/adjust_visor) in helmet.actions, "Riot helmet should have an adjust_visor action")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(helmet, ITEM_SLOT_HEAD, disable_warning = TRUE), "Failed to equip riot helmet")
	TEST_ASSERT_EQUAL(helmet.up, FALSE, "Riot helmet visor should start lowered")
	TEST_ASSERT_EQUAL(helmet.icon_state, "riot", "Riot helmet should start with lowered icon_state")
	TEST_ASSERT_EQUAL(helmet.item_state, "riot_helmet", "Riot helmet should start with lowered item_state")
	TEST_ASSERT_EQUAL(helmet.flags_cover, HEADCOVERSEYES|HEADCOVERSMOUTH, "Riot helmet should cover eyes and mouth when visor is lowered")
	TEST_ASSERT_NOT(wearer.eyes_shine(), "Lowered riot visor should block eyeshine")
	TEST_ASSERT_NULL(wearer.overlays_standing[MISC_LAYER], "Eyeshine overlay should be cleared when riot helmet visor is lowered")

	TEST_ASSERT(helmet.adjust_visor(wearer), "Raising riot helmet visor failed")
	TEST_ASSERT_EQUAL(helmet.up, TRUE, "Riot helmet visor should be raised after adjust_visor()")
	TEST_ASSERT_EQUAL(helmet.icon_state, "riot_up", "Riot helmet should switch icon_state when visor is raised")
	TEST_ASSERT_EQUAL(helmet.item_state, "riot_helmet_up", "Riot helmet should switch item_state when visor is raised")
	TEST_ASSERT_EQUAL(helmet.flags_cover, NONE, "Raising riot visor should remove eye and mouth cover flags")
	TEST_ASSERT(wearer.eyes_shine(), "Raised riot visor should uncover eyes for eyeshine")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[MISC_LAYER], "Raising riot visor should restore the eyeshine overlay on MISC_LAYER")

	TEST_ASSERT(helmet.adjust_visor(wearer), "Lowering riot helmet visor failed")
	TEST_ASSERT_EQUAL(helmet.up, FALSE, "Riot helmet visor should be lowered after second adjust_visor()")
	TEST_ASSERT_EQUAL(helmet.icon_state, "riot", "Riot helmet should restore icon_state when visor is lowered")
	TEST_ASSERT_EQUAL(helmet.item_state, "riot_helmet", "Riot helmet should restore item_state when visor is lowered")
	TEST_ASSERT_EQUAL(helmet.flags_cover, HEADCOVERSEYES|HEADCOVERSMOUTH, "Lowering riot visor should restore eye and mouth cover flags")
	TEST_ASSERT_NOT(wearer.eyes_shine(), "Re-lowered riot visor should block eyeshine again")
	TEST_ASSERT_NULL(wearer.overlays_standing[MISC_LAYER], "Lowering riot visor should remove the eyeshine overlay again")

/// Checks that over-hat tactical glasses render beneath the riot helmet when lowered, hide when raised, and return above head once unequipped.
/datum/unit_test/room_test/riot_helmet_tactical_glasses

/datum/unit_test/room_test/riot_helmet_tactical_glasses/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/glasses/hud/security/sunglasses/tacticool/glasses = allocate(/obj/item/clothing/glasses/hud/security/sunglasses/tacticool)
	var/obj/item/clothing/head/helmet/riot/helmet = allocate(/obj/item/clothing/head/helmet/riot)

	TEST_ASSERT(wearer.equip_to_slot_if_possible(glasses, ITEM_SLOT_EYES, disable_warning = TRUE), "Failed to equip tactical glasses")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Tactical glasses should render on OVER_HEAD_LAYER without a helmet")

	TEST_ASSERT(wearer.equip_to_slot_if_possible(helmet, ITEM_SLOT_HEAD, disable_warning = TRUE), "Failed to equip riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Lowered tactical glasses should not render above the riot helmet")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[GLASSES_LAYER] || wearer.overlays_standing[GLASSES_OVER_LAYER], "Lowered tactical glasses should render underneath the riot helmet")

	TEST_ASSERT(glasses.adjust_visor(wearer), "Raising tactical glasses failed")
	TEST_ASSERT_EQUAL(glasses.up, TRUE, "Tactical glasses should be raised")
	TEST_ASSERT_NULL(wearer.overlays_standing[GLASSES_LAYER], "Raised tactical glasses should be hidden under the riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[GLASSES_OVER_LAYER], "Raised tactical glasses should not use GLASSES_OVER_LAYER under the riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[OVER_MASK_LAYER], "Raised tactical glasses should not use OVER_MASK_LAYER under the riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Raised tactical glasses should not render on OVER_HEAD_LAYER under the riot helmet")

	TEST_ASSERT(glasses.adjust_visor(wearer), "Lowering tactical glasses failed")
	TEST_ASSERT_EQUAL(glasses.up, FALSE, "Tactical glasses should be lowered again")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[GLASSES_LAYER] || wearer.overlays_standing[GLASSES_OVER_LAYER], "Re-lowered tactical glasses should render underneath the riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Re-lowered tactical glasses should stay beneath the riot helmet")

	TEST_ASSERT(wearer.drop_item_ground(helmet, force = TRUE), "Failed to remove riot helmet")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Tactical glasses should return to OVER_HEAD_LAYER after removing the riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[GLASSES_LAYER], "Tactical glasses should not remain on GLASSES_LAYER after removing the riot helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[GLASSES_OVER_LAYER], "Tactical glasses should not remain on GLASSES_OVER_LAYER after removing the riot helmet")

/// Checks that knight helmets do not inherit riot visor toggling or under-hat glasses suppression.
/datum/unit_test/room_test/knight_helmet_no_visor_override

/datum/unit_test/room_test/knight_helmet_no_visor_override/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/glasses/hud/security/sunglasses/tacticool/glasses = allocate(/obj/item/clothing/glasses/hud/security/sunglasses/tacticool)
	var/obj/item/clothing/head/helmet/riot/knight/knight_helmet = allocate(/obj/item/clothing/head/helmet/riot/knight)

	TEST_ASSERT_EQUAL(knight_helmet.can_toggle, FALSE, "Knight helmet should not allow visor toggling")
	TEST_ASSERT_EQUAL(knight_helmet.glasses_under_hat, FALSE, "Knight helmet should not inherit glasses_under_hat from riot helmet")
	TEST_ASSERT_EQUAL(knight_helmet.visor_flags_cover, NONE, "Knight helmet should not have visor cover flags")
	TEST_ASSERT_NULL(locate(/datum/action/item_action/adjust_visor) in knight_helmet.actions, "Knight helmet should not inherit the adjust_visor action")

	TEST_ASSERT(wearer.equip_to_slot_if_possible(glasses, ITEM_SLOT_EYES, disable_warning = TRUE), "Failed to equip tactical glasses")
	TEST_ASSERT(wearer.equip_to_slot_if_possible(knight_helmet, ITEM_SLOT_HEAD, disable_warning = TRUE), "Failed to equip knight helmet")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Lowered tactical glasses should keep rendering on OVER_HEAD_LAYER with a knight helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[GLASSES_LAYER], "Lowered tactical glasses should not move under a knight helmet")
	TEST_ASSERT_NULL(wearer.overlays_standing[GLASSES_OVER_LAYER], "Lowered tactical glasses should not move to GLASSES_OVER_LAYER under a knight helmet")

	TEST_ASSERT(glasses.adjust_visor(wearer), "Raising tactical glasses with knight helmet failed")
	TEST_ASSERT_EQUAL(glasses.up, TRUE, "Tactical glasses should be raised")
	TEST_ASSERT_NOTNULL(wearer.overlays_standing[OVER_HEAD_LAYER], "Raised tactical glasses should remain visible on OVER_HEAD_LAYER with a knight helmet")

	TEST_ASSERT_NOT(knight_helmet.attack_self(wearer), "attack_self() should not toggle a knight helmet")
	TEST_ASSERT_EQUAL(knight_helmet.up, FALSE, "Knight helmet should remain closed after attack_self()")
	TEST_ASSERT_EQUAL(knight_helmet.flags_cover, HEADCOVERSEYES|HEADCOVERSMOUTH, "Knight helmet cover flags should remain unchanged")
