/// Checks that organ and bodypart DNA hold the shared species prototype and the mob's own DNA does not.
/datum/unit_test/room_test/organ_dna_shares_species_prototype

/datum/unit_test/room_test/organ_dna_shares_species_prototype/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/species/own_species = human.dna.species
	TEST_ASSERT_NOTEQUAL(own_species, GLOB.species_prototypes[own_species.type], "The human's own DNA holds the shared species prototype")

	var/checked = 0
	for(var/obj/item/organ/organ as anything in human.bodyparts + human.internal_organs)
		if(!organ.dna)
			continue
		checked++
		var/datum/species/organ_species = organ.dna.species
		TEST_ASSERT_EQUAL(organ_species, GLOB.species_prototypes[organ_species.type], "[organ.type] holds its own [organ_species.type] instead of the prototype")
	TEST_ASSERT(checked, "The human has no organ with DNA")

/// Checks that a loose organ, which makes its own DNA, gets the prototype of the default species or of its `species_type`.
/datum/unit_test/room_test/loose_organ_dna_shares_prototype

/datum/unit_test/room_test/loose_organ_dna_shares_prototype/Run()
	var/obj/item/organ/internal/heart/heart = allocate(/obj/item/organ/internal/heart)
	TEST_ASSERT_EQUAL(heart.dna?.species, GLOB.species_prototypes[/datum/species/human], "A loose heart holds its own species instead of the human prototype")

	var/obj/item/organ/internal/liver/kidan/liver = allocate(/obj/item/organ/internal/liver/kidan)
	TEST_ASSERT_EQUAL(liver.dna?.species, GLOB.species_prototypes[/datum/species/kidan], "A loose kidan liver holds its own species instead of the kidan prototype")

/// Checks that a removed head, an organ loaded from saved data and a DNA copy for an organ all get the prototype.
/datum/unit_test/room_test/organ_dna_prototype_paths

/datum/unit_test/room_test/organ_dna_prototype_paths/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.set_species(/datum/species/skrell)
	var/datum/species/skrell_prototype = GLOB.species_prototypes[/datum/species/skrell]
	TEST_ASSERT_NOTNULL(skrell_prototype, "No prototype for /datum/species/skrell")

	var/datum/dna/organ_copy = donor.dna.Clone(share_species = TRUE)
	TEST_ASSERT_EQUAL(organ_copy.species, skrell_prototype, "Clone(share_species = TRUE) made its own species")
	qdel(organ_copy)

	var/obj/item/organ/internal/heart/heart = human.get_int_organ(/obj/item/organ/internal/heart)
	TEST_ASSERT_NOTNULL(heart, "The human has no heart")
	heart.deserialize(list("dna" = donor.dna.serialize()))
	TEST_ASSERT_EQUAL(heart.dna.species, skrell_prototype, "A deserialized organ holds its own species instead of the prototype")

	var/obj/item/organ/external/head/head = human.get_organ(BODY_ZONE_HEAD)
	TEST_ASSERT_NOTNULL(head, "The human has no head")
	QDEL_NULL(head.dna)
	head.remove(human)
	var/datum/species/head_species = head.dna?.species
	qdel(head)
	TEST_ASSERT_EQUAL(head_species, GLOB.species_prototypes[/datum/species/human], "A removed head holds its own species instead of the prototype")

/// Checks that one more human adds at most two species objects: its own and a transient one from set_species().
/datum/unit_test/room_test/species_instances_per_human

/datum/unit_test/room_test/species_instances_per_human/Run()
	var/before = count_species()
	allocate(/mob/living/carbon/human)
	var/added = count_species() - before
	TEST_ASSERT(added <= 2, "One human added [added] species objects, expected at most 2")

/// Returns the number of `/datum/species` objects in existence.
/datum/unit_test/room_test/species_instances_per_human/proc/count_species()
	. = 0
	for(var/datum/thing)
		if(istype(thing, /datum/species))
			.++

/// Checks that a mob whose DNA is replaced still holds its own species, never a prototype or the source's instance.
/datum/unit_test/room_test/live_mob_keeps_own_species

/datum/unit_test/room_test/live_mob_keeps_own_species/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/donor = allocate(/mob/living/carbon/human)
	donor.set_species(/datum/species/skrell)
	var/datum/species/skrell_prototype = GLOB.species_prototypes[/datum/species/skrell]

	human.change_dna(donor.dna, TRUE)
	TEST_ASSERT_EQUAL(human.dna.species.type, /datum/species/skrell, "change_dna() did not change the species")
	TEST_ASSERT_NOTEQUAL(human.dna.species, skrell_prototype, "change_dna() gave the mob the shared prototype")
	TEST_ASSERT_NOTEQUAL(human.dna.species, donor.dna.species, "change_dna() gave the mob the donor's species instance")

	// The cloning pod's sequence (code/game/machinery/cloning.dm).
	var/datum/dna/record_dna = donor.dna.Clone()
	human.set_species(/datum/species/human)
	human.set_species(record_dna.species.type)
	human.dna = record_dna.Clone()
	var/datum/species/record_species = record_dna.species
	qdel(record_dna)
	TEST_ASSERT_EQUAL(human.dna.species.type, /datum/species/skrell, "The cloning sequence did not give the mob the donor's species")
	TEST_ASSERT_NOTEQUAL(human.dna.species, skrell_prototype, "The cloning sequence gave the mob the shared prototype")
	TEST_ASSERT_NOTEQUAL(human.dna.species, record_species, "The cloning sequence gave the mob the record's species instance")

	human.set_species(/datum/species/human)
	// The cloning sequence above already gave the mob the donor's enzymes
	human.dna.unique_enzymes = "r72f own"
	donor.dna.transfer_identity(human)
	var/datum/species/kept_species = human.dna.species
	TEST_ASSERT_EQUAL(human.dna.unique_enzymes, donor.dna.unique_enzymes, "transfer_identity() did not give the mob the donor's DNA")
	TEST_ASSERT_EQUAL(kept_species.type, /datum/species/skrell, "transfer_identity() did not change the species")
	TEST_ASSERT_NOTEQUAL(kept_species, skrell_prototype, "transfer_identity() gave the mob the shared prototype")
	TEST_ASSERT_NOTEQUAL(kept_species, donor.dna.species, "transfer_identity() gave the mob the donor's species instance")

/// Checks that admin variable edits refuse a shared species prototype and still work on a mob's own species.
/datum/unit_test/room_test/species_prototype_refuses_var_edit

/datum/unit_test/room_test/species_prototype_refuses_var_edit/Run()
	var/datum/species/prototype = GLOB.species_prototypes[/datum/species/human]
	var/old_name = prototype.name
	var/accepted = prototype.vv_edit_var(NAMEOF(prototype, name), "edited")
	var/edited_name = prototype.name
	prototype.name = old_name
	TEST_ASSERT_NOT(accepted, "vv_edit_var() accepted an edit on a prototype")
	TEST_ASSERT_EQUAL(edited_name, old_name, "The prototype's name changed")
	TEST_ASSERT_NOT(prototype.can_vv_delete(), "A prototype allows admin deletion")

	// An admin can edit the registry list itself; dropping the entry must not unlock the prototype.
	GLOB.species_prototypes -= /datum/species/human
	var/accepted_unlisted = prototype.vv_edit_var(NAMEOF(prototype, name), "edited")
	var/edited_unlisted_name = prototype.name
	prototype.name = old_name
	GLOB.species_prototypes[/datum/species/human] = prototype
	TEST_ASSERT_NOT(accepted_unlisted, "vv_edit_var() accepted an edit on a prototype dropped from the registry")
	TEST_ASSERT_EQUAL(edited_unlisted_name, old_name, "The unlisted prototype's name changed")

	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/species/own_species = human.dna.species
	TEST_ASSERT(own_species.can_vv_delete(), "A mob's own species refuses admin deletion")
	TEST_ASSERT(own_species.vv_edit_var(NAMEOF(own_species, blood_color), "#123456"), "vv_edit_var() refused an edit on a mob's own species")
	TEST_ASSERT_EQUAL(own_species.blood_color, "#123456", "The mob's species was not edited")
