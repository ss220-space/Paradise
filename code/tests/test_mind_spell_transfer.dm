/// Checks that moving a mind between bodies keeps one entry per spell, grants each spell to the current body only, and that AddSpell() never lists a spell twice.
/datum/unit_test/room_test/mind_transfer_keeps_spell_list

/datum/unit_test/room_test/mind_transfer_keeps_spell_list/Run()
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	first.mind_initialize()
	var/datum/mind/mind = first.mind
	// mind.transfer_to() resets the combos of a known martial art, which reads hud_used, and a body that never had a client has no HUD.
	mind.martial_art = null
	var/datum/action/cooldown/spell/vamp_specialize/spell = new
	mind.AddSpell(spell)
	TEST_ASSERT_EQUAL(spell.owner, first, "AddSpell() did not grant the spell to the mind's body")

	for(var/transfer in 1 to 4)
		mind.transfer_to(transfer % 2 ? second : first)
		TEST_ASSERT_EQUAL(LAZYLEN(mind.spell_list), 1, "transfer [transfer] changed the number of the mind's spells")
		TEST_ASSERT_EQUAL(spell.owner, mind.current, "transfer [transfer] left the spell on the old body")

	TEST_ASSERT(!(spell in second.actions), "the body the mind left kept the spell")
	mind.AddSpell(spell)
	TEST_ASSERT_EQUAL(LAZYLEN(mind.spell_list), 1, "AddSpell() listed a spell twice")
	mind.RemoveSpell(spell)
