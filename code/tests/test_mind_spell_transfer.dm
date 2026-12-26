/// Checks that moving a mind between bodies keeps one entry per spell, grants each spell to the current body only, and that AddSpell() never lists a spell twice.
/datum/unit_test/room_test/mind_transfer_keeps_spell_list

/datum/unit_test/room_test/mind_transfer_keeps_spell_list/Run()
	// Teardown deletes in list order. The spell goes first: deleted after a body that owned it, the spell failed to garbage-collect.
	var/datum/action/cooldown/spell/vamp_specialize/spell = new
	LAZYADD(allocated, spell)
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	first.mind_initialize()
	var/datum/mind/mind = first.mind
	// mind.transfer_to() resets the combos of a known martial art, which reads hud_used, and a body that never had a client has no HUD.
	mind.martial_art = null
	LAZYADD(allocated, mind)
	mind.AddSpell(spell)
	TEST_ASSERT_EQUAL(spell.owner, first, "AddSpell() did not grant the spell to the mind's body")

	for(var/transfer in 1 to 4)
		var/mob/living/old_body = mind.current
		mind.transfer_to(transfer % 2 ? second : first)
		TEST_ASSERT_EQUAL(LAZYLEN(mind.spell_list), 1, "transfer [transfer] changed the number of the mind's spells")
		TEST_ASSERT_EQUAL(spell.owner, mind.current, "transfer [transfer] did not make the new body the spell's owner")
		TEST_ASSERT(spell in mind.current.actions, "transfer [transfer] did not add the spell to the new body's actions")
		TEST_ASSERT(!(spell in old_body.actions), "transfer [transfer] left the spell in the old body's actions")

	mind.AddSpell(spell)
	TEST_ASSERT_EQUAL(LAZYLEN(mind.spell_list), 1, "AddSpell() listed a spell twice")
	mind.RemoveSpell(spell)
