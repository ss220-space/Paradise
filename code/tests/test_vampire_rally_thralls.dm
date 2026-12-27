/// A vampire thrall that skips the game mode lists, which do not exist before the round starts.
/datum/antagonist/mindslave/thrall/unit_test
	silent = TRUE
	give_objectives = FALSE

/datum/antagonist/mindslave/thrall/unit_test/add_owner_to_gamemode()
	return

/datum/antagonist/mindslave/thrall/unit_test/remove_owner_from_gamemode()
	return

/datum/antagonist/mindslave/thrall/unit_test/detach_from_owner()
	if(istext(master))
		master = null
	return ..()

/// Checks that Rally Thralls finds the vampire thralls near its caster and removes their stuns, and leaves other people alone.
/datum/unit_test/room_test/vampire_rally_thralls

/datum/unit_test/room_test/vampire_rally_thralls/Run()
	var/mob/living/carbon/human/caster = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/thrall = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/bystander = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	caster.mind_initialize()
	thrall.mind_initialize()
	bystander.mind_initialize()
	var/datum/antagonist/mindslave/thrall/unit_test/thrall_datum = thrall.mind.add_antag_datum(new /datum/antagonist/mindslave/thrall/unit_test(caster.mind))
	var/datum/action/cooldown/spell/aoe/rally_thralls/spell = new
	spell.Grant(caster)
	check_rally(spell, caster, thrall, bystander)

	qdel(spell)
	thrall.mind.remove_antag_datum(thrall_datum)
	var/datum/mindslaves/slaved = caster.mind.som
	caster.mind.som = null
	if(slaved)
		slaved.leave_serv_hud(caster.mind)
		QDEL_NULL(slaved.thrallhud)
		qdel(slaved)
	var/datum/atom_hud/antag/vampire_hud = GLOB.huds[ANTAG_HUD_VAMPIRE]
	vampire_hud.leave_hud(caster)
	SSticker.minds -= list(caster.mind, thrall.mind, bystander.mind)

/datum/unit_test/room_test/vampire_rally_thralls/proc/check_rally(datum/action/cooldown/spell/aoe/rally_thralls/spell, mob/living/carbon/human/caster, mob/living/carbon/human/thrall, mob/living/carbon/human/bystander)
	TEST_ASSERT(isvampirethrall(thrall), "The thrall did not become a vampire thrall")
	thrall.SetStunned(10 SECONDS)
	bystander.SetStunned(10 SECONDS)
	spell.cast(caster)
	TEST_ASSERT(!thrall.IsStunned(), "Rally Thralls did not remove the stun of a thrall next to its caster")
	TEST_ASSERT(bystander.IsStunned(), "Rally Thralls removed the stun of someone who is not a thrall")
