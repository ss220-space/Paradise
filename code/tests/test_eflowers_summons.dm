/// A mob tamed with the enchanted flowers must leave the summons when it is deleted, or the bouquet keeps it from being garbage collected.
/datum/unit_test/room_test/eflowers_summons_deleted

/datum/unit_test/room_test/eflowers_summons_deleted/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/eflowers/flowers = allocate(/obj/item/eflowers)
	var/mob/living/simple_animal/animal = allocate(/mob/living/simple_animal/pet/dog/corgi)
	animal.loot = list(/obj/item/paper)
	flowers.tame(animal, user)
	var/obj/item/paper/dropped = locate() in animal.loc
	TEST_ASSERT_NOTNULL(dropped, "the tamed mob did not drop its loot")
	qdel(dropped)
	TEST_ASSERT_EQUAL(length(animal.loot), 0, "the tamed mob kept its loot")
	TEST_ASSERT_EQUAL(animal.color, "#11c42f", "the tamed mob was not coloured green")
	TEST_ASSERT(animal in flowers.summons, "the tamed mob is not in the summons")
	TEST_ASSERT_EQUAL(animal.faction, user.faction, "the tamed mob did not take the user's faction")

	flowers.tame(animal, user)
	TEST_ASSERT_EQUAL(length(flowers.summons), 1, "taming the same mob twice added it twice")

	qdel(animal)
	TEST_ASSERT_EQUAL(length(flowers.summons), 0, "the deleted tamed mob stayed in the summons")
