/// A vampire thrall that skips the game mode lists, which do not exist before the round starts.
/datum/antagonist/mindslave/thrall/removal_test
	silent = TRUE
	give_objectives = FALSE

/datum/antagonist/mindslave/thrall/removal_test/add_owner_to_gamemode()
	return

/datum/antagonist/mindslave/thrall/removal_test/remove_owner_from_gamemode()
	return

/// Checks that removing a vampire thrall frees its owner: no thrall datum, no vampire faction, and the vampire forgets it.
/datum/unit_test/vampire_thrall_removal

/datum/unit_test/vampire_thrall_removal/Run()
	var/huds_before = length(GLOB.all_huds)
	var/mob/living/carbon/human/master = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/thrall = allocate(/mob/living/carbon/human)
	master.mind_initialize()
	thrall.mind_initialize()
	var/datum/antagonist/vampire/vampire = new
	LAZYADD(master.mind.antag_datums, vampire)
	var/datum/antagonist/mindslave/thrall/removal_test/thrall_datum = thrall.mind.add_antag_datum(new /datum/antagonist/mindslave/thrall/removal_test(master.mind))
	vampire.thralls |= WEAKREF(thrall_datum)
	check_removal(thrall, thrall_datum, vampire)

	LAZYREMOVE(master.mind.antag_datums, vampire)
	GLOB.antagonists -= vampire
	var/datum/mindslaves/slaved = master.mind.som
	master.mind.som = null
	if(slaved)
		slaved.leave_serv_hud(master.mind)
		QDEL_NULL(slaved.thrallhud)
		qdel(slaved)
	SSticker.minds -= list(master.mind, thrall.mind)
	TEST_ASSERT_EQUAL(length(GLOB.all_huds), huds_before, "HUDs left after the test")

/datum/unit_test/vampire_thrall_removal/proc/check_removal(mob/living/carbon/human/thrall, datum/antagonist/mindslave/thrall/thrall_datum, datum/antagonist/vampire/vampire)
	TEST_ASSERT(isvampirethrall(thrall), "The thrall did not become a vampire thrall")
	TEST_ASSERT(ROLE_VAMPIRE in thrall.faction, "The thrall did not join the vampire faction")
	thrall.mind.remove_antag_datum(thrall_datum)
	TEST_ASSERT(!isvampirethrall(thrall), "The thrall is still a vampire thrall after its removal")
	TEST_ASSERT(!(ROLE_VAMPIRE in thrall.faction), "The removed thrall kept the vampire faction")
	TEST_ASSERT_EQUAL(length(vampire.thralls), 0, "The vampire still lists the removed thrall")
