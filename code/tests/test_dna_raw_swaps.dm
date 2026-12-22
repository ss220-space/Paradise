#define DNA_SWAP_TEST_TRAIT "dna_swap_test"

/// Checks the admin reset of a changeling to its first stored DNA.
/datum/unit_test/room_test/species_dna_swap/changeling_reset_first_dna

/datum/unit_test/room_test/species_dna_swap/changeling_reset_first_dna/Run()
	var/mob/living/carbon/human/ling = allocate(/mob/living/carbon/human)
	ling.mind_initialize()
	var/datum/dna/record = ling.dna.Clone(share_species = TRUE)
	LAZYADD(allocated, record)
	var/datum/species/record_species = record.species
	var/datum/antagonist/changeling/cling = new
	cling.owner = ling.mind
	cling.absorbed_dna = list(record)
	ling.set_species(/datum/species/moth)
	ling.real_name = "r72g moth form"
	ling.flavor_text = "r72g flavor"

	var/reset = cling.reset_to_first_dna()
	// Never added to the mind, so the antagonist must not try to detach from it
	cling.owner = null
	cling.absorbed_dna = null
	qdel(cling)
	SSticker.minds -= ling.mind

	TEST_ASSERT(reset, "reset_to_first_dna() refused a human with stored DNA")
	TEST_ASSERT_EQUAL(ling.dna.species.type, /datum/species/human, "The reset did not give the mob the record's species")
	TEST_ASSERT_NOTEQUAL(ling.dna, record, "The reset gave the mob the changeling's stored record")
	TEST_ASSERT_EQUAL(record.species, record_species, "The reset replaced the record's species instance")
	TEST_ASSERT_NOTEQUAL(ling.dna.species, record_species, "The reset gave the mob the record's species instance")
	TEST_ASSERT_EQUAL(length(species_listeners(ling, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)), 0, "A moth listener stayed after the reset")
	var/list/foreign = foreign_species_listeners(ling)
	TEST_ASSERT_EQUAL(length(foreign), 0, "The reset left [length(foreign)] species instances other than the mob's own registered on it")
	TEST_ASSERT_EQUAL(count_actions(ling, /datum/action/innate/cocoon), 0, "The cocoon action stayed after the reset")
	TEST_ASSERT_EQUAL(ling.real_name, record.real_name, "The reset did not give the mob the record's name")
	TEST_ASSERT_EQUAL(ling.flavor_text, "r72g flavor", "The reset cleared the flavor text")

	ling.set_species(/datum/species/grey)
	TEST_ASSERT_EQUAL(record.species, record_species, "A species change after the reset wrote into the changeling's record")

/// Checks that the admin reset refuses a changeling with no stored DNA and a body that is not a human.
/datum/unit_test/room_test/species_dna_swap/changeling_reset_refusals

/datum/unit_test/room_test/species_dna_swap/changeling_reset_refusals/Run()
	var/mob/living/carbon/human/ling = allocate(/mob/living/carbon/human)
	ling.mind_initialize()
	var/mob/living/simple_animal/pet/dog/corgi/corgi = allocate(/mob/living/simple_animal/pet/dog/corgi)
	corgi.mind_initialize()
	var/datum/dna/record = ling.dna.Clone()
	var/datum/antagonist/changeling/cling = new

	cling.owner = ling.mind
	cling.absorbed_dna = list()
	var/reset_without_dna = cling.reset_to_first_dna()
	cling.owner = corgi.mind
	cling.absorbed_dna = list(record)
	var/reset_corgi = cling.reset_to_first_dna()

	// Never added to the mind, so the antagonist must not try to detach from it
	cling.owner = null
	cling.absorbed_dna = null
	qdel(cling)
	qdel(record)
	SSticker.minds -= list(ling.mind, corgi.mind)

	TEST_ASSERT(!reset_without_dna, "reset_to_first_dna() accepted a changeling with no stored DNA")
	TEST_ASSERT(!reset_corgi, "reset_to_first_dna() accepted a body that is not a human")

/// Checks that a human deserialized into another species drops the listeners of the species it had.
/datum/unit_test/room_test/species_dna_swap/human_deserialize_pairs_species

/datum/unit_test/room_test/species_dna_swap/human_deserialize_pairs_species/Run()
	var/mob/living/carbon/human/grey = make_human(/datum/species/grey)
	var/mob/living/carbon/human/moth_donor = make_human(/datum/species/moth)
	var/list/data = moth_donor.serialize()

	grey.deserialize(data)
	TEST_ASSERT_EQUAL(grey.dna.species.type, /datum/species/moth, "deserialize() did not make the mob a moth")
	TEST_ASSERT_NOTEQUAL(grey.dna.species, GLOB.species_prototypes[/datum/species/moth], "deserialize() gave the mob the shared prototype")
	TEST_ASSERT_EQUAL(length(species_listeners(grey, COMSIG_SINK_ACT)), 0, "A grey listener stayed after deserialize()")
	TEST_ASSERT_NOT(SEND_SIGNAL(grey, COMSIG_SINK_ACT) & COMSIG_SINK_ACT_SUCCESS, "The deserialized moth still reacts to a sink as a grey")
	var/list/foreign = foreign_species_listeners(grey)
	TEST_ASSERT_EQUAL(length(foreign), 0, "deserialize() left [length(foreign)] species instances other than the mob's own registered on it")
	var/list/listeners = species_listeners(grey, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	TEST_ASSERT_EQUAL(length(listeners), 1, "deserialize() left [length(listeners)] moth listeners on the mob")

/// Checks that a human deserialized from a body of another species keeps the saved gene that the old species had forced, and leaves the saved data as it was.
/datum/unit_test/room_test/species_dna_swap/human_deserialize_keeps_genes

/datum/unit_test/room_test/species_dna_swap/human_deserialize_keeps_genes/Run()
	var/mob/living/carbon/human/golem = make_human(/datum/species/golem/bananium)
	TEST_ASSERT(golem.dna.GetSEState(GLOB.comicblock), "The bananium golem has no comic gene")
	var/mob/living/carbon/human/clown = make_human(/datum/species/human)
	clown.force_gene_block(GLOB.comicblock, TRUE)
	var/list/data = clown.serialize()
	var/list/dna_data = data["dna"]
	var/list/saved_SE = dna_data["SE"]
	var/list/saved_SE_before = saved_SE.Copy()
	var/list/saved_UI = dna_data["UI"]
	var/list/saved_UI_before = saved_UI.Copy()

	golem.deserialize(data)
	TEST_ASSERT_EQUAL(golem.dna.species.type, /datum/species/human, "deserialize() did not make the golem a human")
	TEST_ASSERT(golem.dna.GetSEState(GLOB.comicblock), "The golem species cleared the comic gene from the deserialized DNA")
	TEST_ASSERT(HAS_TRAIT(golem, TRAIT_COMIC), "The saved comic gene is on in the blocks but not active after deserialize()")
	TEST_ASSERT(saved_SE ~= saved_SE_before, "deserialize() changed the saved structural enzymes")
	golem.dna.SetSEState(GLOB.comicblock, FALSE)
	golem.dna.SetUIValue(DNA_UI_HAIR_R, saved_UI_before[DNA_UI_HAIR_R] == 1 ? 2 : 1)
	TEST_ASSERT(saved_SE ~= saved_SE_before, "A gene change after deserialize() wrote into the saved structural enzymes")
	TEST_ASSERT(saved_UI ~= saved_UI_before, "An identity change after deserialize() wrote into the saved unique identity")

/// Checks that a gene active on the body before deserialize() is switched off when the saved blocks have it off.
/datum/unit_test/room_test/species_dna_swap/human_deserialize_drops_genes

/datum/unit_test/room_test/species_dna_swap/human_deserialize_drops_genes/Run()
	var/mob/living/carbon/human/clown = make_human(/datum/species/human)
	clown.force_gene_block(GLOB.comicblock, TRUE)
	TEST_ASSERT(HAS_TRAIT(clown, TRAIT_COMIC), "The forced comic gene is not active")
	var/mob/living/carbon/human/plain = make_human(/datum/species/human)
	TEST_ASSERT(!plain.dna.GetSEState(GLOB.comicblock), "The plain human has the comic gene")

	clown.deserialize(plain.serialize())
	TEST_ASSERT(!clown.dna.GetSEState(GLOB.comicblock), "deserialize() kept the body's comic block")
	TEST_ASSERT(!HAS_TRAIT(clown, TRAIT_COMIC), "The comic gene stayed active after deserialize() loaded blocks without it")

/// Checks that a saved gene whose activation needs MUTCHK_FORCED on this body is active after deserialize().
/datum/unit_test/room_test/species_dna_swap/human_deserialize_forced_genes

/datum/unit_test/room_test/species_dna_swap/human_deserialize_forced_genes/Run()
	var/mob/living/carbon/human/target = make_human(/datum/species/human)
	var/mob/living/carbon/human/source = make_human(/datum/species/human)
	var/list/data = source.serialize()
	var/datum/dna/edited = new
	edited.deserialize(data["dna"])
	edited.SetSEState(GLOB.radblock, TRUE)
	data["dna"] = edited.serialize()
	qdel(edited)
	// The radioactive gene refuses a radiation-immune body unless the check is forced
	ADD_TRAIT(target, TRAIT_RADIMMUNE, DNA_SWAP_TEST_TRAIT)
	target.deserialize(data)
	var/active = LAZYIN(target.active_genes, /datum/dna/gene/disability/radioactive)
	target.force_gene_block(GLOB.radblock, FALSE)
	REMOVE_TRAIT(target, TRAIT_RADIMMUNE, DNA_SWAP_TEST_TRAIT)
	TEST_ASSERT(active, "The saved radioactive gene is not active after deserialize() on a radiation-immune body")

/// Checks that a saved cat ears gene on a headless body activates without a runtime and leaves the head missing.
/datum/unit_test/room_test/species_dna_swap/human_deserialize_headless_catears

/datum/unit_test/room_test/species_dna_swap/human_deserialize_headless_catears/Run()
	var/mob/living/carbon/human/source = make_human(/datum/species/human)
	var/obj/item/organ/external/head/head = source.get_organ(BODY_ZONE_HEAD)
	qdel(head.droplimb(clean = TRUE, silent = TRUE))
	TEST_ASSERT_NULL(source.get_organ(BODY_ZONE_HEAD), "The source human kept its head")
	source.force_gene_block(GLOB.cat_earsblock, TRUE)
	var/list/data = source.serialize()
	var/mob/living/carbon/human/target = make_human(/datum/species/human)

	var/runtimes_before = GLOB.total_runtimes
	target.deserialize(data)
	var/load_runtimes = GLOB.total_runtimes - runtimes_before
	TEST_ASSERT_EQUAL(load_runtimes, 0, "deserialize() of a headless body with cat ears caused [load_runtimes] runtimes")
	TEST_ASSERT_NULL(target.get_organ(BODY_ZONE_HEAD), "deserialize() gave the headless body a head")
	TEST_ASSERT(LAZYIN(target.active_genes, /datum/dna/gene/disability/catears), "The saved cat ears gene is not active after deserialize()")

/// Checks that a saved monkey gene turns the loaded human into a monkey that drops the saved equipment, as a dressed body does.
/datum/unit_test/room_test/species_dna_swap/human_deserialize_monkey_drops_items

/datum/unit_test/room_test/species_dna_swap/human_deserialize_monkey_drops_items/Run()
	var/mob/living/carbon/human/source = make_human(/datum/species/human)
	var/obj/item/crowbar/crowbar = allocate(/obj/item/crowbar)
	TEST_ASSERT(source.put_in_hands(crowbar), "The source human could not hold the crowbar")
	var/list/data = source.serialize()
	var/datum/dna/edited = new
	edited.deserialize(data["dna"])
	edited.SetSEState(GLOB.monkeyblock, TRUE)
	data["dna"] = edited.serialize()
	qdel(edited)
	var/mob/living/carbon/human/target = make_human(/datum/species/human)

	target.deserialize(data)
	var/became_monkey = is_monkeybasic(target)
	var/list/kept = target.get_equipped_items(INCLUDE_POCKETS | INCLUDE_HELD)
	var/kept_count = length(kept)
	for(var/obj/item/item in kept)
		qdel(item)
	for(var/obj/item/crowbar/loaded in get_turf(target))
		if(loaded != crowbar)
			qdel(loaded)
	TEST_ASSERT(became_monkey, "The saved monkey gene did not make the loaded human a monkey")
	TEST_ASSERT_EQUAL(kept_count, 0, "The monkey kept [kept_count] saved items after deserialize()")

/// Checks that a human deserialized from JSON into a species that forces a gene gets that gene even when the saved blocks lack it.
/datum/unit_test/room_test/species_dna_swap/human_deserialize_species_genes

/datum/unit_test/room_test/species_dna_swap/human_deserialize_species_genes/Run()
	var/mob/living/carbon/human/human = make_human(/datum/species/human)
	var/mob/living/carbon/human/golem = make_human(/datum/species/golem/bananium)
	var/list/data = golem.serialize()
	var/datum/dna/edited = new
	edited.deserialize(data["dna"])
	edited.SetSEState(GLOB.comicblock, FALSE)
	data["dna"] = edited.serialize()
	qdel(edited)
	// The admin JSON verb hands deserialize() decoded data, where the species path is text
	data = json_decode(json_encode(data))

	human.deserialize(data)
	TEST_ASSERT_EQUAL(human.dna.species.type, /datum/species/golem/bananium, "deserialize() did not make the human a bananium golem")
	TEST_ASSERT(human.dna.GetSEState(GLOB.comicblock), "The bananium golem did not force the comic gene on the deserialized DNA")

/// Checks that deserialized DNA takes the shared species prototype, whether the species path arrives as a path or as text.
/datum/unit_test/room_test/species_dna_swap/dna_deserialize_prototype

/datum/unit_test/room_test/species_dna_swap/dna_deserialize_prototype/Run()
	var/mob/living/carbon/human/moth = make_human(/datum/species/moth)
	var/list/data = moth.dna.serialize()
	var/datum/species/prototype = GLOB.species_prototypes[/datum/species/moth]
	var/datum/dna/from_path = new
	from_path.deserialize(data)
	data["species"] = "[data["species"]]"
	var/datum/dna/from_text = new
	from_text.deserialize(data)
	var/path_species = from_path.species
	var/text_species = from_text.species
	qdel(from_path)
	qdel(from_text)

	TEST_ASSERT_EQUAL(path_species, prototype, "Deserialized DNA did not take the moth prototype")
	TEST_ASSERT_EQUAL(text_species, prototype, "DNA deserialized from text did not take the moth prototype")

/// Checks that the admin respawn writes a crew record into the mob's own DNA.
/datum/unit_test/room_test/species_dna_swap/admin_respawn_record_dna

/datum/unit_test/room_test/species_dna_swap/admin_respawn_record_dna/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	var/datum/species/own_species = human.dna.species
	var/datum/data/record/record = new
	record.fields["b_dna"] = donor.dna.unique_enzymes
	record.fields["enzymes"] = donor.dna.SE.Copy()
	record.fields["identity"] = donor.dna.UI.Copy()
	// The respawn verb sets the record's blood type before the DNA
	human.dna.blood_type = "AB-"
	human.real_name = "r72g respawned"

	human.apply_dna_record(record)
	qdel(record)
	TEST_ASSERT_EQUAL(human.dna.species, own_species, "The record replaced the mob's species instance")
	TEST_ASSERT_EQUAL(human.dna.blood_type, "AB-", "The record dropped the blood type")
	TEST_ASSERT_EQUAL(human.dna.real_name, "r72g respawned", "The DNA did not take the mob's name")
	TEST_ASSERT_EQUAL(human.dna.unique_enzymes, donor.dna.unique_enzymes, "The record's enzymes were not applied")
	TEST_ASSERT_EQUAL(human.dna.struc_enzymes, donor.dna.struc_enzymes, "The record's structural enzymes were not applied")
	TEST_ASSERT_EQUAL(human.dna.uni_identity, donor.dna.uni_identity, "The record's identity was not applied")

#undef DNA_SWAP_TEST_TRAIT
