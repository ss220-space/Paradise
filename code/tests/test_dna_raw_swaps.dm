/// Checks the admin reset of a changeling to its first stored DNA.
/datum/unit_test/room_test/species_dna_swap/changeling_reset_first_dna

/datum/unit_test/room_test/species_dna_swap/changeling_reset_first_dna/Run()
	var/mob/living/carbon/human/ling = allocate(/mob/living/carbon/human)
	ling.mind_initialize()
	var/datum/dna/record = ling.dna.Clone()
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
	qdel(record)
	SSticker.minds -= ling.mind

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
	// serialize() fills SLOT_HUD_AMOUNT entries, but deserialize() reads the jumpsuit and suit by their slot flags
	var/list/equip = list()
	equip.len = max(ITEM_SLOT_CLOTH_INNER, ITEM_SLOT_CLOTH_OUTER)
	data["equip"] = equip

	grey.deserialize(data)
	TEST_ASSERT_EQUAL(grey.dna.species.type, /datum/species/moth, "deserialize() did not make the mob a moth")
	TEST_ASSERT_NOTEQUAL(grey.dna.species, GLOB.species_prototypes[/datum/species/moth], "deserialize() gave the mob the shared prototype")
	TEST_ASSERT_EQUAL(length(species_listeners(grey, COMSIG_SINK_ACT)), 0, "A grey listener stayed after deserialize()")
	TEST_ASSERT_NOT(SEND_SIGNAL(grey, COMSIG_SINK_ACT) & COMSIG_SINK_ACT_SUCCESS, "The deserialized moth still reacts to a sink as a grey")
	var/list/foreign = foreign_species_listeners(grey)
	TEST_ASSERT_EQUAL(length(foreign), 0, "deserialize() left [length(foreign)] species instances other than the mob's own registered on it")
	var/list/listeners = species_listeners(grey, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	TEST_ASSERT_EQUAL(length(listeners), 1, "deserialize() left [length(listeners)] moth listeners on the mob")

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
