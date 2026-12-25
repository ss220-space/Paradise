/datum/unit_test/room_test/closet_contained_light/Run()
	var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate)
	var/obj/item/flashlight/flare/glowstick/stick = allocate(/obj/item/flashlight/flare/glowstick)
	var/turf/sample = get_step(run_loc_floor_bottom_left, EAST)
	TEST_ASSERT(crate.open(), "Could not open the crate")
	var/unlit = sample.dynamic_lumcount
	stick.turn_on()
	var/lit = sample.dynamic_lumcount
	TEST_ASSERT(lit > unlit, "The exposed glowstick did not light the adjacent turf")

	TEST_ASSERT(crate.close(), "Could not close the crate")
	TEST_ASSERT_EQUAL(stick.loc, crate, "The crate did not collect the glowstick")
	TEST_ASSERT_EQUAL(sample.dynamic_lumcount, unlit, "Light escaped the closed crate")
	TEST_ASSERT(crate.open(), "Could not reopen the crate")
	TEST_ASSERT_EQUAL(sample.dynamic_lumcount, lit, "Reopening the crate did not restore the light")

	var/obj/structure/closet/secure_closet/guncabinet/cabinet = allocate(/obj/structure/closet/secure_closet/guncabinet)
	stick.forceMove(cabinet)
	TEST_ASSERT_EQUAL(sample.dynamic_lumcount, lit, "The display cabinet blocked the light")
	var/obj/item/storage/toolbox/toolbox = allocate(/obj/item/storage/toolbox)
	stick.forceMove(toolbox)
	TEST_ASSERT_EQUAL(sample.dynamic_lumcount, unlit, "Light escaped the toolbox")


/datum/unit_test/room_test/gun_stand_light/Run()
	var/obj/structure/closet/gun_stand/cargo_defender/stand = allocate(/obj/structure/closet/gun_stand/cargo_defender)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/gun_module/under/flashlight/rifle/module = allocate(/obj/item/gun_module/under/flashlight/rifle)
	var/obj/item/gun/gun = stand.stored_item
	var/turf/sample = get_step(run_loc_floor_bottom_left, EAST)
	TEST_ASSERT_NOTNULL(gun, "The stand did not start with a gun")
	stand.attack_hand(user)
	TEST_ASSERT_EQUAL(gun.loc, user, "Could not take the gun from the stand")
	TEST_ASSERT(user.put_in_hands(module), "Could not pick up the underbarrel light")
	TEST_ASSERT(module.try_attach(gun, user, instant = TRUE), "Could not attach the underbarrel light")
	var/unlit = sample.dynamic_lumcount
	gun.toggle_gunlight(user, silent = TRUE)
	var/lit = sample.dynamic_lumcount
	TEST_ASSERT(lit > unlit, "The attached underbarrel light did not light the adjacent turf")

	stand.attackby(gun, user)
	TEST_ASSERT_EQUAL(gun.loc, stand, "Could not return the gun to the stand")
	TEST_ASSERT_EQUAL(sample.dynamic_lumcount, lit, "The open stand blocked the underbarrel light")
