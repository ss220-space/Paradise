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
	var/dna_refs_before = refcount(dna)
	var/mob_refs_before = refcount(human)
	set_insurance_account_DNA(human, account)
	var/mob_refs_after = refcount(human)
	var/dna_refs_after = refcount(dna)
	TEST_ASSERT(dna_refs_after == dna_refs_before, "linking an account added a reference to the mob's DNA datum: refcount [dna_refs_before] -> [dna_refs_after]")
	TEST_ASSERT(mob_refs_after == mob_refs_before, "linking an account added a reference to the mob: refcount [mob_refs_before] -> [mob_refs_after]")
	human.body_account = null
	qdel(account)

/// The account a job hands out at spawn must become the body's insurance account.
/datum/unit_test/insurance_account_from_job/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.mind_initialize()
	var/datum/job/job = SSjobs.GetJob(JOB_TITLE_CIVILIAN)
	TEST_ASSERT_NOTNULL(job, "no [JOB_TITLE_CIVILIAN] job to create the account for")
	SSjobs.CreateMoneyAccount(human, JOB_TITLE_CIVILIAN, job)
	var/datum/money_account/account = human.mind.initial_account
	var/datum/money_account/insurance_account = get_insurance_account(human)
	GLOB.all_money_accounts -= account
	human.body_account = null
	human.mind.initial_account = null
	qdel(account)
	TEST_ASSERT_NOTNULL(account, "CreateMoneyAccount() created no account")
	TEST_ASSERT_EQUAL(insurance_account, account, "the insurance lookup does not find the account created for the job")

/// Taking another body's DNA must keep the recipient's own account and must not hand over the donor's.
/datum/unit_test/insurance_account_after_foreign_dna/Run()
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/recipient = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/unlinked = allocate(/mob/living/carbon/human)
	var/datum/money_account/donor_account = new
	var/datum/money_account/recipient_account = new
	set_insurance_account_DNA(donor, donor_account)
	set_insurance_account_DNA(recipient, recipient_account)

	recipient.take_dna_copy(donor.dna)
	unlinked.take_dna_copy(donor.dna)
	var/datum/money_account/recipient_lookup = get_insurance_account(recipient)
	var/datum/money_account/recipient_body_lookup = get_insurance_account_DNA(recipient)
	var/datum/money_account/unlinked_lookup = get_insurance_account(unlinked)
	donor.body_account = null
	recipient.body_account = null
	qdel(donor_account)
	qdel(recipient_account)
	TEST_ASSERT_EQUAL(recipient_lookup, recipient_account, "the insurance lookup of the recipient does not return its own account after taking the donor's DNA")
	TEST_ASSERT_EQUAL(recipient_body_lookup, recipient_account, "the body lookup of the recipient does not return its own account after taking the donor's DNA")
	TEST_ASSERT_NULL(unlinked_lookup, "a body with no linked account got one by taking the donor's DNA")
