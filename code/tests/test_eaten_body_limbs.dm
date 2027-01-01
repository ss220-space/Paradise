/// A mob that eats a body leaves no deleted limb on the ground, where it can't be garbage collected.
/datum/unit_test/room_test/eaten_body_limbs
	abstract_type = /datum/unit_test/room_test/eaten_body_limbs

/// Has the eater of this test eat `body`, which lies dead next to it.
/datum/unit_test/room_test/eaten_body_limbs/proc/eat(mob/living/carbon/human/body)
	return

/datum/unit_test/room_test/eaten_body_limbs/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/shoes/black/worn = allocate(/obj/item/clothing/shoes/black)
	TEST_ASSERT(body.equip_to_slot_if_possible(worn, ITEM_SLOT_FEET), "the body should wear the shoes")
	body.death()
	var/list/limbs = body.bodyparts.Copy()
	TEST_ASSERT(length(limbs) > 1, "the body should have limbs")

	eat(body)

	TEST_ASSERT(!QDELETED(worn), "the worn shoes should survive")
	TEST_ASSERT_EQUAL(worn.loc, run_loc_floor_bottom_left, "the worn shoes should fall to the ground")
	for(var/obj/item/organ/external/limb as anything in limbs)
		TEST_ASSERT(QDELETED(limb), "[limb.type] should be deleted with the body")
		TEST_ASSERT_NULL(limb.loc, "the deleted [limb.type] should lie nowhere")

/datum/unit_test/room_test/eaten_body_limbs/ash_walker_nest

/datum/unit_test/room_test/eaten_body_limbs/ash_walker_nest/eat(mob/living/carbon/human/body)
	var/obj/structure/lavaland/ash_walker/nest = allocate(/obj/structure/lavaland/ash_walker)
	nest.consume()

/datum/unit_test/room_test/eaten_body_limbs/hierophant

/datum/unit_test/room_test/eaten_body_limbs/hierophant/eat(mob/living/carbon/human/body)
	var/mob/living/simple_animal/hostile/megafauna/hierophant/boss = allocate(/mob/living/simple_animal/hostile/megafauna/hierophant)
	boss.devour(body)
