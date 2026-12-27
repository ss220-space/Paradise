/// Checks that each kind of DNA record holds the shared species prototype instead of its own species instance.
/datum/unit_test/room_test/species_dna_swap/record_dna_holds_prototype
	/// The records that hold something other than the prototype, one line each, so one run names every wrong source
	var/list/wrong_sources

/**
 * Notes `source` in `wrong_sources` when `record_dna` holds anything other than the prototype of `species_type`.
 *
 * Arguments:
 * * source - the record, for the failure message
 * * record_dna - the record's DNA
 * * species_type - the species the record should have
 */
/datum/unit_test/room_test/species_dna_swap/record_dna_holds_prototype/proc/check_record(source, datum/dna/record_dna, species_type)
	var/datum/species/prototype = GLOB.species_prototypes[species_type]
	if(isnull(prototype))
		wrong_sources += "no prototype for [species_type] ([source])"
		return
	if(!istype(record_dna))
		wrong_sources += "[source] has no DNA"
		return
	if(record_dna.species != prototype)
		wrong_sources += "[source] holds [record_dna.species?.type || "nothing"] that is not the [species_type] prototype"

/datum/unit_test/room_test/species_dna_swap/record_dna_holds_prototype/Run()
	wrong_sources = list()
	var/mob/living/carbon/human/grey = make_human(/datum/species/grey)
	grey.real_name = "r81a grey"

	var/list/blood_data = grey.get_blood_data(/datum/reagent/blood)
	check_record("Blood data", blood_data["dna"], /datum/species/grey)

	var/mob/living/carbon/human/ling = allocate(/mob/living/carbon/human)
	ling.mind_initialize()
	var/datum/antagonist/changeling/cling = new
	cling.owner = ling.mind
	cling.absorbed_dna = list()
	cling.absorb_dna(grey)
	var/datum/dna/absorbed = length(cling.absorbed_dna) ? cling.absorbed_dna[1] : null
	// Never added to the mind, so the antagonist must not try to detach from it
	cling.owner = null
	cling.absorbed_dna = null
	qdel(cling)
	SSticker.minds -= ling.mind
	check_record("A changeling's absorbed DNA", absorbed, /datum/species/grey)

	var/datum/dna2/record/record = new
	record.dna = grey.dna.Clone(share_species = TRUE)
	var/datum/dna2/record/record_copy = record.copy()
	check_record("A copied DNA record", record_copy.dna, /datum/species/grey)
	qdel(record_copy)
	qdel(record)

	var/obj/item/dnainjector/hulkmut/injector = allocate(/obj/item/dnainjector/hulkmut)
	check_record("A premade DNA injector", injector.buf?.dna, /datum/species/human)

	var/obj/item/disk/data/demo/disk = allocate(/obj/item/disk/data/demo)
	check_record("A premade data disk", disk.buf?.dna, /datum/species/human)

	var/obj/item/mmi/mmi = allocate(/obj/item/mmi)
	mmi.transfer_identity(grey, FALSE)
	check_record("An MMI's brain", mmi.held_brain?.dna, /datum/species/grey)

	TEST_ASSERT(!length(wrong_sources), "Records without the species prototype: [jointext(wrong_sources, "; ")]")

/// Checks that a human made from a record that holds the prototype gets its own species instance and the prototype gains nothing.
/datum/unit_test/room_test/species_dna_swap/prototype_record_to_live_mob

/datum/unit_test/room_test/species_dna_swap/prototype_record_to_live_mob/Run()
	var/datum/species/grey_prototype = GLOB.species_prototypes[/datum/species/grey]
	TEST_ASSERT_NOTNULL(grey_prototype, "No prototype for /datum/species/grey")
	var/mob/living/carbon/human/grey_donor = make_human(/datum/species/grey)

	var/list/blood_data = grey_donor.get_blood_data(/datum/reagent/blood)
	var/datum/dna/blood_dna = blood_data["dna"]
	TEST_ASSERT_EQUAL(blood_dna?.species, grey_prototype, "The blood DNA does not hold the grey prototype")
	var/mob/living/carbon/human/from_blood = allocate(/mob/living/carbon/human)
	from_blood.change_dna(blood_dna, TRUE)
	TEST_ASSERT_EQUAL(blood_dna.species, grey_prototype, "change_dna() replaced the blood DNA's species")
	check_grey_then_human(from_blood, "Stable mutagen with blood DNA")

	var/mob/living/carbon/human/ling = allocate(/mob/living/carbon/human)
	ling.mind_initialize()
	var/datum/antagonist/changeling/cling = new
	cling.owner = ling.mind
	cling.absorbed_dna = list()
	cling.absorb_dna(grey_donor)
	var/datum/dna/absorbed = length(cling.absorbed_dna) ? cling.absorbed_dna[1] : null
	cling.owner = null
	cling.absorbed_dna = null
	qdel(cling)
	SSticker.minds -= ling.mind
	TEST_ASSERT_EQUAL(absorbed?.species, grey_prototype, "The changeling's absorbed DNA does not hold the grey prototype")
	LAZYADD(allocated, absorbed)
	ling.change_dna(absorbed, TRUE)
	TEST_ASSERT_EQUAL(absorbed.species, grey_prototype, "change_dna() replaced the absorbed DNA's species")
	check_grey_then_human(ling, "A changeling's transformation")

	var/obj/item/organ/internal/brain/donor_brain = grey_donor.get_int_organ(/obj/item/organ/internal/brain)
	TEST_ASSERT_NOTNULL(donor_brain, "The grey has no brain")
	var/obj/machinery/clonepod/pod = allocate(/obj/machinery/clonepod)
	var/datum/dna2/record/record = new
	record.dna = donor_brain.dna.Clone(share_species = TRUE)
	record.dna.real_name = "r81a brain scan"
	var/mob/living/carbon/human/clone = pod.create_clone_body(record)
	var/datum/species/record_species = record.dna.species
	qdel(record)
	TEST_ASSERT_EQUAL(record_species, grey_prototype, "create_clone_body() replaced the record's species")
	check_grey_then_human(clone, "The cloning pod with a brain scan record")
	qdel(clone)

	TEST_ASSERT(!length(grey_prototype._signal_procs), "The grey prototype registered signals on [length(grey_prototype._signal_procs)] datums")

/// Checks that genes hold no species and that a plain DNA datum still builds its own default species.
/datum/unit_test/gene_dna_holds_no_species

/datum/unit_test/gene_dna_holds_no_species/Run()
	var/list/with_species = list()
	for(var/datum/dna/gene/gene as anything in GLOB.dna_genes)
		if(!isnull(gene.species))
			with_species += "[gene.type]"
	TEST_ASSERT(length(GLOB.dna_genes), "No genes were set up")
	TEST_ASSERT(!length(with_species), "Genes that hold a species: [jointext(with_species, ", ")]")

	var/datum/dna/plain = new
	var/datum/species/plain_species = plain.species
	qdel(plain)
	TEST_ASSERT_EQUAL(plain_species?.type, /datum/species/human, "A new DNA datum did not build the default species")
	TEST_ASSERT_NOTEQUAL(plain_species, GLOB.species_prototypes[/datum/species/human], "A new DNA datum took the shared prototype")

/// Checks that brain mobs keep their own species instance, since code such as a vampire's mind writes to the species of the mob it enters.
/datum/unit_test/room_test/species_dna_swap/brain_mobs_keep_own_species
	/// The brain mobs that hold the prototype or the wrong species, one line each, so one run names every wrong source
	var/list/wrong_sources

/**
 * Notes `source` in `wrong_sources` unless `brainmob` holds its own instance of `species_type`.
 *
 * Arguments:
 * * source - the brain mob's container, for the failure message
 * * brainmob - the brain mob to check
 * * species_type - the species the brain mob should have
 */
/datum/unit_test/room_test/species_dna_swap/brain_mobs_keep_own_species/proc/check_brainmob(source, mob/living/carbon/brain/brainmob, species_type)
	var/datum/species/species = brainmob?.dna?.species
	if(!istype(species, species_type))
		wrong_sources += "[source] holds [species?.type || "nothing"] instead of [species_type]"
		return
	if(species == GLOB.species_prototypes[species_type])
		wrong_sources += "[source] holds the shared [species_type] prototype"

/datum/unit_test/room_test/species_dna_swap/brain_mobs_keep_own_species/Run()
	wrong_sources = list()
	var/mob/living/carbon/human/grey = make_human(/datum/species/grey)

	var/obj/item/mmi/mmi = allocate(/obj/item/mmi)
	mmi.transfer_identity(grey, FALSE)
	check_brainmob("An MMI", mmi.brainmob, /datum/species/grey)

	var/obj/item/organ/internal/brain/brain = grey.get_int_organ(/obj/item/organ/internal/brain)
	TEST_ASSERT_NOTNULL(brain, "The grey has no brain")
	brain.transfer_identity(grey)
	check_brainmob("A brain", brain.brainmob, /datum/species/grey)

	var/obj/item/mmi/robotic_brain/robotic_brain = allocate(/obj/item/mmi/robotic_brain)
	check_brainmob("A robotic brain", robotic_brain.brainmob, /datum/species/machine)

	TEST_ASSERT(!length(wrong_sources), "Brain mobs without their own species: [jointext(wrong_sources, "; ")]")
