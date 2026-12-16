/// The insurance lookup must find the body's account after the mob's DNA datum is replaced.
/datum/unit_test/insurance_account_after_dna_copy/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/money_account/account = new
	set_insurance_account_DNA(human, account)
	TEST_ASSERT_EQUAL(get_insurance_account_DNA(human), account, "the lookup does not find the account linked to the mob")

	var/datum/dna/old_dna = human.dna
	human.take_dna_copy(human.dna)
	TEST_ASSERT_NOTEQUAL(human.dna, old_dna, "take_dna_copy() did not replace the DNA datum")
	TEST_ASSERT_EQUAL(get_insurance_account_DNA(human), account, "the lookup lost the account after take_dna_copy()")
	TEST_ASSERT_EQUAL(get_insurance_account(human), account, "the insurance lookup of a mob with no ID lost the account after take_dna_copy()")
	human.body_account = null
	qdel(account)

/// Linking an account must add no reference to the mob or its DNA datum, so a deleted mob leaves nothing behind.
/datum/unit_test/insurance_account_holds_no_mob_refs/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/dna/dna = human.dna
	var/datum/money_account/account = new
	// Counts are read into locals before any assert, as in test_browser_release.dm.
	var/dna_refs_before = refcount(dna)
	var/mob_refs_before = refcount(human)
	set_insurance_account_DNA(human, account)
	var/mob_refs_after = refcount(human)
	var/dna_refs_after = refcount(dna)
	TEST_ASSERT(dna_refs_after == dna_refs_before, "linking an account added a reference to the mob's DNA datum: refcount [dna_refs_before] -> [dna_refs_after]")
	TEST_ASSERT(mob_refs_after == mob_refs_before, "linking an account added a reference to the mob: refcount [mob_refs_before] -> [mob_refs_after]")
	human.body_account = null
	qdel(account)
