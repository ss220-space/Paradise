/datum/unit_test/room_test/bubblegum_hardmode/Run()
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/bubblegum = allocate(/mob/living/simple_animal/hostile/megafauna/bubblegum)
	TEST_ASSERT(!QDELETED(bubblegum), "Bubblegum failed to spawn")
	TEST_ASSERT_EQUAL(bubblegum.health, bubblegum.maxHealth, "Bubblegum must start at full health")
	TEST_ASSERT(bubblegum.stat != DEAD, "Bubblegum must start alive")

	if(bubblegum.enraged)
		TEST_FAIL("Bubblegum starts in hard mode")

	TEST_ASSERT_EQUAL(bubblegum.enrage(), FALSE, "Bubblegum accepted hard mode activation")
	TEST_ASSERT_NOT(bubblegum.enraged, "Bubblegum entered hard mode")

	qdel(bubblegum)
	TEST_ASSERT_NOT(bubblegum in GLOB.alive_mob_list, "Deleted Bubblegum is still registered as alive")
