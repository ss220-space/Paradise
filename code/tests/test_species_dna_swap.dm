/// Shared checks for species signal listeners on a human whose DNA is replaced.
/datum/unit_test/room_test/species_dna_swap
	abstract_type = /datum/unit_test/room_test/species_dna_swap

/// Returns the species instances registered on `target` for `signal`.
/datum/unit_test/room_test/species_dna_swap/proc/species_listeners(datum/target, signal)
	. = list()
	var/entry = target._listen_lookup?[signal]
	if(islist(entry))
		for(var/datum/species/listener in entry)
			. += listener
	else if(istype(entry, /datum/species))
		. += entry

/// Returns the species instances registered on `target` for any signal, other than the mob's own species.
/datum/unit_test/room_test/species_dna_swap/proc/foreign_species_listeners(mob/living/carbon/human/target)
	. = list()
	for(var/signal in target._listen_lookup)
		for(var/datum/species/listener as anything in species_listeners(target, signal))
			if(listener != target.dna.species)
				. |= listener

/// Returns how many actions of `action_type` `target` has.
/datum/unit_test/room_test/species_dna_swap/proc/count_actions(mob/target, action_type)
	. = 0
	for(var/datum/action/action in target.actions)
		if(istype(action, action_type))
			.++

/// Returns a human of `species_type`.
/datum/unit_test/room_test/species_dna_swap/proc/make_human(species_type)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.set_species(species_type)
	return human

/// Checks the cloning sequence (set_species(), then a DNA copy), driven through the gene applier.
/datum/unit_test/room_test/species_dna_swap/clone_sequence

/datum/unit_test/room_test/species_dna_swap/clone_sequence/Run()
	var/mob/living/carbon/human/grey_donor = make_human(/datum/species/grey)
	var/mob/living/carbon/human/clone = allocate(/mob/living/carbon/human)

	// The cloning pod and the changeling's human form run the same sequence.
	var/old_disable_robotics_consoles = GLOB.disable_robotics_consoles
	var/obj/machinery/transformer/gene_applier/applier = new(null)
	GLOB.disable_robotics_consoles = old_disable_robotics_consoles
	applier.template = grey_donor.dna.Clone()
	applier.do_transform(clone)
	QDEL_NULL(applier.template)
	qdel(applier)

	TEST_ASSERT_EQUAL(clone.dna.species.type, /datum/species/grey, "The gene applier did not make the mob grey")
	var/datum/dna/gene/remotetalk = GLOB.assigned_gene_blocks[GLOB.remotetalkblock]
	TEST_ASSERT(remotetalk.is_active(clone), "The grey's remote talk gene is not active after the gene applier")
	var/list/foreign = foreign_species_listeners(clone)
	TEST_ASSERT_EQUAL(length(foreign), 0, "The gene applier left [length(foreign)] species instances other than the mob's own registered on it")
	var/list/listeners = species_listeners(clone, COMSIG_SINK_ACT)
	TEST_ASSERT_EQUAL(length(listeners), 1, "The gene applier left [length(listeners)] grey listeners")
	clone.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(length(species_listeners(clone, COMSIG_SINK_ACT)), 0, "A grey listener stayed after the mob became human")
	TEST_ASSERT_NOT(SEND_SIGNAL(clone, COMSIG_SINK_ACT) & COMSIG_SINK_ACT_SUCCESS, "A human still reacts to a sink as a grey")

/// Checks change_dna() into another species: stable mutagen and a changeling's transformation.
/datum/unit_test/room_test/species_dna_swap/change_dna_new_species

/datum/unit_test/room_test/species_dna_swap/change_dna_new_species/Run()
	var/obj/item/melee/flyswatter/swatter = allocate(/obj/item/melee/flyswatter)
	var/mob/living/carbon/human/moth_donor = make_human(/datum/species/moth)
	var/single_modifier = moth_donor.get_incoming_damage_modifier(10, BRUTE, null, FALSE, swatter)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)

	var/runtimes_before = GLOB.total_runtimes
	human.change_dna(moth_donor.dna, TRUE)
	TEST_ASSERT_EQUAL(GLOB.total_runtimes, runtimes_before, "change_dna() into a moth runtimed")
	TEST_ASSERT_EQUAL(human.dna.species.type, /datum/species/moth, "change_dna() did not make the mob a moth")
	TEST_ASSERT_NOTEQUAL(human.dna.species, GLOB.species_prototypes[/datum/species/moth], "change_dna() gave the mob the shared prototype")
	var/list/foreign = foreign_species_listeners(human)
	TEST_ASSERT_EQUAL(length(foreign), 0, "change_dna() left [length(foreign)] species instances other than the mob's own registered on it")
	var/list/listeners = species_listeners(human, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	TEST_ASSERT_EQUAL(length(listeners), 1, "change_dna() left [length(listeners)] moth listeners on the mob")
	TEST_ASSERT_EQUAL(human.get_incoming_damage_modifier(10, BRUTE, null, FALSE, swatter), single_modifier, "The flyswatter modifier is applied more than once")
	TEST_ASSERT_EQUAL(count_actions(human, /datum/action/innate/cocoon), 1, "change_dna() did not grant the cocoon action exactly once")

	human.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(length(species_listeners(human, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)), 0, "A moth listener stayed after the mob became human")
	TEST_ASSERT_EQUAL(count_actions(human, /datum/action/innate/cocoon), 0, "The cocoon action stayed after the mob became human")

/// Checks change_dna() within the same species: a changeling's transformation that keeps the species.
/datum/unit_test/room_test/species_dna_swap/change_dna_same_species

/datum/unit_test/room_test/species_dna_swap/change_dna_same_species/Run()
	var/mob/living/carbon/human/moth_donor = make_human(/datum/species/moth)
	var/mob/living/carbon/human/moth = make_human(/datum/species/moth)
	var/datum/species/own_species = moth.dna.species

	moth.change_dna(moth_donor.dna, FALSE)
	TEST_ASSERT_EQUAL(moth.dna.species, own_species, "change_dna() within a species replaced the mob's own species instance")
	TEST_ASSERT_NOTEQUAL(moth.dna, moth_donor.dna, "change_dna() gave the mob the donor's DNA datum")
	var/list/foreign = foreign_species_listeners(moth)
	TEST_ASSERT_EQUAL(length(foreign), 0, "change_dna() within a species left [length(foreign)] species instances other than the mob's own registered on it")
	TEST_ASSERT_EQUAL(length(species_listeners(moth, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)), 1, "change_dna() within a species did not leave exactly one moth listener")

/// Checks a human mob spawn, which re-applies the mob's own DNA (code/modules/awaymissions/corpse.dm).
/datum/unit_test/room_test/species_dna_swap/change_dna_own_dna

/datum/unit_test/room_test/species_dna_swap/change_dna_own_dna/Run()
	var/mob/living/carbon/human/spawned = make_human(/datum/species/moth)
	var/datum/species/own_species = spawned.dna.species

	spawned.change_dna(spawned.dna, TRUE, TRUE)
	TEST_ASSERT_EQUAL(spawned.dna.species, own_species, "change_dna() with the mob's own DNA replaced its species instance")
	var/list/foreign = foreign_species_listeners(spawned)
	TEST_ASSERT_EQUAL(length(foreign), 0, "change_dna() with the mob's own DNA left [length(foreign)] species instances other than the mob's own registered on it")
	TEST_ASSERT_EQUAL(length(species_listeners(spawned, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)), 1, "change_dna() with the mob's own DNA did not leave exactly one moth listener")

/// Checks a DNA copy of another species type made without a species change by the caller.
/datum/unit_test/room_test/species_dna_swap/change_dna_other_type

/datum/unit_test/room_test/species_dna_swap/change_dna_other_type/Run()
	var/mob/living/carbon/human/moth_donor = make_human(/datum/species/moth)
	var/mob/living/carbon/human/grey = make_human(/datum/species/grey)

	grey.change_dna(moth_donor.dna, FALSE)
	TEST_ASSERT_EQUAL(grey.dna.species.type, /datum/species/moth, "change_dna() did not give the mob the donor's species")
	TEST_ASSERT_NOTEQUAL(grey.dna.species, GLOB.species_prototypes[/datum/species/moth], "change_dna() gave the mob the shared prototype")
	var/list/foreign = foreign_species_listeners(grey)
	TEST_ASSERT_EQUAL(length(foreign), 0, "A DNA copy of another species left [length(foreign)] species instances other than the mob's own registered on it")
	TEST_ASSERT_EQUAL(length(species_listeners(grey, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)), 1, "A DNA copy of another species did not run the new species' gain")
	TEST_ASSERT_EQUAL(count_actions(grey, /datum/action/innate/cocoon), 1, "A DNA copy of another species did not grant the cocoon action exactly once")

/// Checks that change_dna() into a golem or a monkey runs the species gain once and gives the mob the donor's name, which the gain overwrites.
/datum/unit_test/room_test/species_dna_swap/change_dna_keeps_donor_name

/datum/unit_test/room_test/species_dna_swap/change_dna_keeps_donor_name/Run()
	for(var/species_type in list(/datum/species/golem, /datum/species/monkey))
		var/mob/living/carbon/human/donor = make_human(species_type)
		donor.real_name = "donor of [species_type]"
		donor.dna.real_name = donor.real_name
		var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
		var/runtimes_before = GLOB.total_runtimes
		human.change_dna(donor.dna, TRUE)
		TEST_ASSERT_EQUAL(GLOB.total_runtimes, runtimes_before, "change_dna() into [species_type] runtimed")
		TEST_ASSERT_EQUAL(human.dna.species.type, species_type, "change_dna() did not change the species")
		TEST_ASSERT_EQUAL(human.real_name, donor.real_name, "change_dna() into [species_type] did not keep the donor's name")

/// Checks that change_dna() into a draconid leaves the draconid's red eyes.
/datum/unit_test/room_test/species_dna_swap/change_dna_draconid_eyes

/datum/unit_test/room_test/species_dna_swap/change_dna_draconid_eyes/Run()
	var/mob/living/carbon/human/draconid = make_human(/datum/species/unathi/draconid)
	var/draconid_eyes = draconid.get_eye_color()
	TEST_ASSERT_EQUAL(lowertext(draconid_eyes), "#a02720", "A new draconid does not have red eyes")

	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.change_eye_color("#00FF00")
	human.change_dna(draconid.dna, TRUE)
	TEST_ASSERT_EQUAL(human.dna.species.type, /datum/species/unathi/draconid, "change_dna() did not make the mob a draconid")
	TEST_ASSERT_EQUAL(human.get_eye_color(), draconid_eyes, "change_dna() into a draconid did not give the mob red eyes")
