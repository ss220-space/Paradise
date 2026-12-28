/// Checks that a mob with no client, such as Pun Pun driven by its AI, can click a bar sign without a runtime and without changing the sign.
/datum/unit_test/barsign_ai_click

/datum/unit_test/barsign_ai_click/Run()
	var/obj/structure/sign/barsign/sign = allocate(/obj/structure/sign/barsign)
	sign.req_access = null
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/old_name = sign.name

	// A runtime thrown out of Run() would end the test before its asserts, so it is caught here.
	try
		sign.attack_hand(monkey)
	catch(var/exception/error)
		TEST_FAIL("A client-less mob clicking the bar sign caused a runtime: [error.name]")

	TEST_ASSERT_EQUAL(sign.name, old_name, "A client-less mob changed the bar sign")
