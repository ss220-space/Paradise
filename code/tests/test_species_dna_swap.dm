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

/**
 * Checks that `target` became a grey with only its own species instance registered on it, then makes it human
 * and checks that no grey listener stays.
 *
 * Arguments:
 * * target - a human that `source` just gave a grey's DNA
 * * source - what gave the DNA, for the failure messages
 *
 * Returns TRUE when every check passed.
 */
/datum/unit_test/room_test/species_dna_swap/proc/check_grey_then_human(mob/living/carbon/human/target, source)
	TEST_ASSERT_EQUAL(target.dna.species.type, /datum/species/grey, "[source] did not make the mob grey")
	TEST_ASSERT_NOTNULL(GLOB.species_prototypes[/datum/species/grey], "No prototype for /datum/species/grey")
	TEST_ASSERT_NOTEQUAL(target.dna.species, GLOB.species_prototypes[/datum/species/grey], "[source] gave the mob the shared prototype")
	var/list/foreign = foreign_species_listeners(target)
	TEST_ASSERT_EQUAL(length(foreign), 0, "[source] left [length(foreign)] species instances other than the mob's own registered on it")
	var/list/listeners = species_listeners(target, COMSIG_SINK_ACT)
	TEST_ASSERT_EQUAL(length(listeners), 1, "[source] left [length(listeners)] grey listeners")
	target.set_species(/datum/species/human)
	TEST_ASSERT_EQUAL(length(species_listeners(target, COMSIG_SINK_ACT)), 0, "A grey listener stayed after the mob from [source] became human")
	TEST_ASSERT_NOT(SEND_SIGNAL(target, COMSIG_SINK_ACT) & COMSIG_SINK_ACT_SUCCESS, "A human from [source] still reacts to a sink as a grey")
	return TRUE

/// Checks the gene applier (set_species(), then a DNA copy).
/datum/unit_test/room_test/species_dna_swap/clone_sequence

/datum/unit_test/room_test/species_dna_swap/clone_sequence/Run()
	var/mob/living/carbon/human/grey_donor = make_human(/datum/species/grey)
	var/mob/living/carbon/human/clone = allocate(/mob/living/carbon/human)

	var/old_disable_robotics_consoles = GLOB.disable_robotics_consoles
	var/obj/machinery/transformer/gene_applier/applier = new(null)
	GLOB.disable_robotics_consoles = old_disable_robotics_consoles
	applier.template = grey_donor.dna.Clone(share_species = TRUE)
	applier.do_transform(clone)
	QDEL_NULL(applier.template)
	qdel(applier)

	var/datum/dna/gene/remotetalk = GLOB.assigned_gene_blocks[GLOB.remotetalkblock]
	TEST_ASSERT(remotetalk.is_active(clone), "The grey's remote talk gene is not active after the gene applier")
	check_grey_then_human(clone, "The gene applier")

/// Checks the body the cloning pod grows from a grey's record.
/datum/unit_test/room_test/species_dna_swap/clonepod_body

/datum/unit_test/room_test/species_dna_swap/clonepod_body/Run()
	var/mob/living/carbon/human/grey_donor = make_human(/datum/species/grey)
	var/obj/machinery/clonepod/pod = allocate(/obj/machinery/clonepod)
	var/datum/dna2/record/record = new
	record.dna = grey_donor.dna.Clone(share_species = TRUE)
	record.dna.real_name = "r72d clone"

	var/mob/living/carbon/human/clone = pod.create_clone_body(record)
	qdel(record)
	TEST_ASSERT_EQUAL(clone.real_name, "r72d clone", "The cloning pod did not give the clone the record's name")
	check_grey_then_human(clone, "The cloning pod")
	qdel(clone)

/// Checks a changeling's human form taken from a grey's DNA while in the lesser form.
/datum/unit_test/room_test/species_dna_swap/changeling_human_form

/datum/unit_test/room_test/species_dna_swap/changeling_human_form/Run()
	var/mob/living/carbon/human/grey_donor = make_human(/datum/species/grey)
	var/mob/living/carbon/human/changeling = make_human(/datum/species/monkey)
	var/datum/antagonist/changeling/cling = new
	var/datum/action/changeling/humanform/human_form = new
	human_form.cling = cling
	cling.acquired_powers = list(human_form)

	human_form.take_form(changeling, grey_donor.dna)
	qdel(human_form)
	qdel(cling)
	check_grey_then_human(changeling, "The changeling's human form")

/// Checks a wizard's copy summoned by a sword that duplicates a grey user.
/datum/unit_test/room_test/species_dna_swap/multisword_copy

/datum/unit_test/room_test/species_dna_swap/multisword_copy/Run()
	var/mob/living/carbon/human/grey_user = make_human(/datum/species/grey)
	var/obj/item/multisword/pike/pike = allocate(/obj/item/multisword/pike)
	var/mob/living/carbon/human/copy = allocate(/mob/living/carbon/human)

	pike.set_copy_body(copy, grey_user)
	check_grey_then_human(copy, "The multiverse copy")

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

/// Checks that change_dna() into a golem or a monkey, whose species gain names the mob, runs without runtimes and leaves the mob the donor's name.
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

/// Checks change_dna() between species types with the same name (stable mutagen with a pod diona's blood): the organs stay.
/datum/unit_test/room_test/species_dna_swap/change_dna_same_name_subtype

/datum/unit_test/room_test/species_dna_swap/change_dna_same_name_subtype/Run()
	var/mob/living/carbon/human/pod_donor = make_human(/datum/species/diona/pod)
	var/mob/living/carbon/human/diona = make_human(/datum/species/diona)
	var/obj/item/organ/internal/body_egg/alien_embryo/embryo = new(diona)
	TEST_ASSERT(embryo in diona.internal_organs, "The alien embryo was not implanted")
	embryo.stage = 2
	var/obj/item/organ/internal/heart = diona.get_organ_slot(INTERNAL_ORGAN_HEART)
	var/obj/item/organ/external/chest = diona.get_organ(BODY_ZONE_CHEST)
	var/datum/species/old_species = diona.dna.species

	diona.change_dna(pod_donor.dna, TRUE, TRUE)
	TEST_ASSERT_EQUAL(diona.dna.species.type, /datum/species/diona/pod, "change_dna() did not make the mob a pod diona")
	TEST_ASSERT_NOTEQUAL(diona.dna.species, old_species, "change_dna() kept the old species instance")
	TEST_ASSERT_NOTEQUAL(diona.dna.species, GLOB.species_prototypes[/datum/species/diona/pod], "change_dna() gave the mob the shared prototype")
	TEST_ASSERT("vines" in diona.faction, "The pod diona's species gain did not run")
	TEST_ASSERT(!QDELETED(embryo) && (embryo in diona.internal_organs), "change_dna() replaced the alien embryo")
	TEST_ASSERT_EQUAL(embryo.stage, 2, "The alien embryo lost its stage")
	TEST_ASSERT_EQUAL(diona.get_organ_slot(INTERNAL_ORGAN_HEART), heart, "change_dna() replaced the heart")
	TEST_ASSERT_EQUAL(diona.get_organ(BODY_ZONE_CHEST), chest, "change_dna() replaced the chest")
	var/list/foreign = foreign_species_listeners(diona)
	TEST_ASSERT_EQUAL(length(foreign), 0, "change_dna() left [length(foreign)] species instances other than the mob's own registered on it")

/// Checks change_dna() from a pod diona to a regular diona: the pod's species loss runs and the organs stay.
/datum/unit_test/room_test/species_dna_swap/change_dna_same_name_parent

/datum/unit_test/room_test/species_dna_swap/change_dna_same_name_parent/Run()
	var/mob/living/carbon/human/diona_donor = make_human(/datum/species/diona)
	var/mob/living/carbon/human/pod = make_human(/datum/species/diona/pod)
	TEST_ASSERT("vines" in pod.faction, "A new pod diona is not in the vines faction")
	var/obj/item/organ/internal/heart = pod.get_organ_slot(INTERNAL_ORGAN_HEART)

	pod.change_dna(diona_donor.dna, TRUE, TRUE)
	TEST_ASSERT_EQUAL(pod.dna.species.type, /datum/species/diona, "change_dna() did not make the mob a regular diona")
	TEST_ASSERT_NOT("vines" in pod.faction, "The pod diona's species loss did not run")
	TEST_ASSERT_EQUAL(pod.get_organ_slot(INTERNAL_ORGAN_HEART), heart, "change_dna() replaced the heart")
	var/list/foreign = foreign_species_listeners(pod)
	TEST_ASSERT_EQUAL(length(foreign), 0, "change_dna() left [length(foreign)] species instances other than the mob's own registered on it")

/**
 * Checks the mob that change_mob_type() made from `source`: it keeps the species instance its own type gave it and takes the rest of `source`'s DNA.
 *
 * Arguments:
 * * new_mob - the mob change_mob_type() returned
 * * source - the mob that changed type
 * * expected_species - the species type of `new_mob`'s type
 * * moth_listeners - how many moth listeners and cocoon actions `new_mob` must have
 *
 * Returns TRUE when every check passed.
 */
/datum/unit_test/room_test/species_dna_swap/proc/check_changed_type(mob/living/carbon/human/new_mob, mob/living/carbon/human/source, expected_species, moth_listeners)
	var/case_name = "[source.dna.species.type] into [new_mob.type]"
	TEST_ASSERT_EQUAL(new_mob.dna.species.type, expected_species, "[case_name] did not keep the new type's species")
	TEST_ASSERT_NOTEQUAL(new_mob.dna.species, GLOB.species_prototypes[expected_species], "[case_name] gave the mob the shared prototype")
	TEST_ASSERT_NOTEQUAL(new_mob.dna, source.dna, "[case_name] gave the new mob the old mob's DNA datum")
	TEST_ASSERT_EQUAL(new_mob.dna.unique_enzymes, source.dna.unique_enzymes, "[case_name] did not copy the old mob's DNA")
	var/list/foreign = foreign_species_listeners(new_mob)
	TEST_ASSERT_EQUAL(length(foreign), 0, "[case_name] left [length(foreign)] species instances other than the mob's own registered on it")
	TEST_ASSERT_EQUAL(length(species_listeners(new_mob, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)), moth_listeners, "[case_name] left the wrong number of moth listeners")
	TEST_ASSERT_EQUAL(count_actions(new_mob, /datum/action/innate/cocoon), moth_listeners, "[case_name] left the wrong number of cocoon actions")
	return TRUE

/// Checks the admin "make human" and "make monkey" options and a typed human path (change_mob_type()).
/datum/unit_test/room_test/species_dna_swap/change_mob_type

/datum/unit_test/room_test/species_dna_swap/change_mob_type/Run()
	var/list/cases = list(
		list(/datum/species/moth, /mob/living/carbon/human, /datum/species/human, 0),
		list(/datum/species/human, /mob/living/carbon/human/moth, /datum/species/moth, 1),
		list(/datum/species/moth, /mob/living/carbon/human/moth, /datum/species/moth, 1),
		list(/datum/species/moth, /mob/living/carbon/human/lesser/monkey, /datum/species/monkey, 0),
	)
	for(var/list/test_case as anything in cases)
		var/mob/living/carbon/human/source = make_human(test_case[1])
		var/mob/living/carbon/human/new_mob = source.change_mob_type(test_case[2], null, null, FALSE, TRUE)
		TEST_ASSERT(istype(new_mob, test_case[2]), "change_mob_type() did not make a [test_case[2]]")
		check_changed_type(new_mob, source, test_case[3], test_case[4])
		// The species the mob kept must be the one that runs its loss on the next species change
		new_mob.set_species(/datum/species/human)
		var/moth_listeners = length(species_listeners(new_mob, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS))
		var/cocoons = count_actions(new_mob, /datum/action/innate/cocoon)
		qdel(new_mob)
		TEST_ASSERT_EQUAL(moth_listeners, 0, "[test_case[1]] into [test_case[2]] kept moth listeners after a change to human")
		TEST_ASSERT_EQUAL(cocoons, 0, "[test_case[1]] into [test_case[2]] kept a cocoon action after a change to human")

	var/mob/living/carbon/human/old_mob = make_human(/datum/species/moth)
	var/mob/living/carbon/human/new_human = old_mob.change_mob_type(/mob/living/carbon/human, null, null, TRUE, TRUE)
	sleep(0.5 SECONDS)
	TEST_ASSERT(QDELETED(old_mob), "change_mob_type() with delete_old_mob did not delete the old mob")
	qdel(new_human)

/// Checks that a mob made by change_mob_type() stays a monkey or a human after a gene check, whatever the old mob was.
/datum/unit_test/room_test/species_dna_swap/change_mob_type_monkey_block

/datum/unit_test/room_test/species_dna_swap/change_mob_type_monkey_block/Run()
	var/list/cases = list(
		list(/datum/species/human, /mob/living/carbon/human/lesser/monkey, /datum/species/monkey),
		list(/datum/species/monkey, /mob/living/carbon/human, /datum/species/human),
	)
	for(var/list/test_case as anything in cases)
		var/mob/living/carbon/human/source = make_human(test_case[1])
		var/mob/living/carbon/human/new_mob = source.change_mob_type(test_case[2], null, null, FALSE, TRUE)
		new_mob.check_genes()
		TEST_ASSERT_EQUAL(new_mob.dna.species.type, test_case[3], "A gene check changed the species of a [test_case[2]] made from [test_case[1]]")
		qdel(new_mob)

/// Checks that a mob made by change_mob_type() from a grey loses the grey's own telepathy and that the grey keeps it.
/datum/unit_test/room_test/species_dna_swap/change_mob_type_drops_old_species_genes

/datum/unit_test/room_test/species_dna_swap/change_mob_type_drops_old_species_genes/Run()
	var/mob/living/carbon/human/source = make_human(/datum/species/grey)
	var/mob/living/carbon/human/new_mob = source.change_mob_type(/mob/living/carbon/human, null, null, FALSE, TRUE)
	var/se_on = new_mob.dna.GetSEState(GLOB.remotetalkblock)
	var/in_default = LAZYIN(new_mob.dna.default_blocks, GLOB.remotetalkblock)
	new_mob.check_genes()
	// Gene activation runs asynchronously.
	sleep(1)
	var/datum/dna/gene/remotetalk = GLOB.assigned_gene_blocks[GLOB.remotetalkblock]
	var/active = remotetalk.is_active(new_mob)
	qdel(new_mob)
	TEST_ASSERT(!se_on, "A human made from a grey kept the grey's telepathy block on")
	TEST_ASSERT(!in_default, "A human made from a grey kept the grey's telepathy block in its default blocks")
	TEST_ASSERT(!active, "A gene check gave a human made from a grey the grey's telepathy")
	TEST_ASSERT(source.dna.GetSEState(GLOB.remotetalkblock), "change_mob_type() turned off the old grey's telepathy block")
	TEST_ASSERT(LAZYIN(source.dna.default_blocks, GLOB.remotetalkblock), "change_mob_type() removed telepathy from the old grey's default blocks")

/// Checks that a grey made by change_mob_type() from a human has the grey's own telepathy block on.
/datum/unit_test/room_test/species_dna_swap/change_mob_type_sets_new_species_genes

/datum/unit_test/room_test/species_dna_swap/change_mob_type_sets_new_species_genes/Run()
	var/mob/living/carbon/human/source = make_human(/datum/species/human)
	var/mob/living/carbon/human/new_mob = source.change_mob_type(/mob/living/carbon/human/grey, null, null, FALSE, TRUE)
	var/se_on = new_mob.dna.GetSEState(GLOB.remotetalkblock)
	var/in_default = LAZYIN(new_mob.dna.default_blocks, GLOB.remotetalkblock)
	qdel(new_mob)
	TEST_ASSERT(se_on, "A grey made from a human has the grey's telepathy block off")
	TEST_ASSERT(in_default, "A grey made from a human lost its telepathy from its default blocks, so mutadone would turn the block off")

/// Checks a slime that has DNA from an admin change evolving into a slime person: the result keeps its own species instance with its action and DNA listener.
/datum/unit_test/room_test/species_dna_swap/change_mob_type_slime_evolution

/datum/unit_test/room_test/species_dna_swap/change_mob_type_slime_evolution/Run()
	var/mob/living/carbon/human/source = make_human(/datum/species/human)
	var/mob/living/simple_animal/slime/slime = source.change_mob_type(/mob/living/simple_animal/slime, null, null, FALSE, TRUE)
	var/slime_has_dna = !isnull(slime.dna)
	var/mob/living/carbon/human/slime/new_mob = slime.change_mob_type(/mob/living/carbon/human/slime, null, null, FALSE, TRUE)
	qdel(slime)
	var/datum/species/species = new_mob.dna.species
	var/species_type = species.type
	var/is_prototype = (species == GLOB.species_prototypes[/datum/species/slime])
	var/actions = count_actions(new_mob, /datum/action/innate/slime_people_action)
	var/listens = (species in species_listeners(new_mob, COMSIG_HUMAN_UPDATE_DNA))
	var/foreign = length(foreign_species_listeners(new_mob))
	qdel(new_mob)
	TEST_ASSERT(slime_has_dna, "A slime made from a human has no DNA")
	TEST_ASSERT_EQUAL(species_type, /datum/species/slime, "A slime person made from a slime with DNA is not a slime person")
	TEST_ASSERT(!is_prototype, "A slime person made from a slime with DNA got the shared prototype")
	TEST_ASSERT_EQUAL(actions, 1, "A slime person made from a slime with DNA has the wrong number of slime actions")
	TEST_ASSERT(listens, "The species of a slime person made from a slime with DNA does not listen for its DNA updates")
	TEST_ASSERT_EQUAL(foreign, 0, "A slime person made from a slime with DNA has another species instance registered on it")

/// Checks that a mob given a copy of another mob's DNA (the cloner's path) owns its innate gene blocks: changing them leaves the other mob's alone.
/datum/unit_test/room_test/species_dna_swap/dna_copy_owns_default_blocks

/datum/unit_test/room_test/species_dna_swap/dna_copy_owns_default_blocks/Run()
	var/mob/living/carbon/human/donor = make_human(/datum/species/human)
	var/mob/living/carbon/human/target = make_human(/datum/species/human)
	LAZYOR(donor.dna.default_blocks, GLOB.clumsyblock)
	target.copy_dna_keep_species(donor.dna)
	TEST_ASSERT(LAZYIN(target.dna.default_blocks, GLOB.clumsyblock), "A DNA copy did not take the donor's innate blocks")
	LAZYREMOVE(target.dna.default_blocks, GLOB.clumsyblock)
	LAZYOR(target.dna.default_blocks, GLOB.comicblock)
	TEST_ASSERT(LAZYIN(donor.dna.default_blocks, GLOB.clumsyblock), "Removing an innate block from a DNA copy removed it from the donor")
	TEST_ASSERT(!LAZYIN(donor.dna.default_blocks, GLOB.comicblock), "Adding an innate block to a DNA copy added it to the donor")

/// Checks that a slime person made by a slime's own evolution gets the slime's colour as its blood colour.
/datum/unit_test/room_test/species_dna_swap/slime_evolution_blood_colour

/datum/unit_test/room_test/species_dna_swap/slime_evolution_blood_colour/Run()
	var/mob/living/simple_animal/slime/slime = allocate(/mob/living/simple_animal/slime, null, "grey", new /datum/slime_age/slimeman)
	var/turf/place = get_turf(slime)
	var/expected_colour = slime.colour_rgb(slime.colour)
	slime.Evolve()
	var/mob/living/carbon/human/slime/new_mob = locate() in place
	TEST_ASSERT_NOTNULL(new_mob, "An evolving slime made no slime person")
	var/species_colour = new_mob.dna.species.blood_color
	var/mob_colour = new_mob.blood_color
	var/skin_colour = new_mob.skin_colour
	var/obj/item/organ/external/chest = new_mob.get_organ(BODY_ZONE_CHEST)
	var/limb_colour = chest?.s_col
	qdel(new_mob)
	TEST_ASSERT(istext(species_colour), "An evolved slime person's species has a blood colour that is not a colour")
	TEST_ASSERT_EQUAL(species_colour, mob_colour, "An evolved slime person's species blood colour differs from its own")
	TEST_ASSERT_EQUAL(mob_colour, expected_colour, "An evolved slime person's blood colour is not the slime's colour")
	TEST_ASSERT_EQUAL(skin_colour, expected_colour, "An evolved slime person's skin colour is not the slime's colour")
	TEST_ASSERT_EQUAL(limb_colour, expected_colour, "An evolved slime person's chest was not recoloured to the slime's colour")

/// Checks that a slime person's blood follows its skin colour on both the mob and its species.
/datum/unit_test/room_test/species_dna_swap/slime_blend_blood_colour

/datum/unit_test/room_test/species_dna_swap/slime_blend_blood_colour/Run()
	var/mob/living/carbon/human/slime/slime_person = allocate(/mob/living/carbon/human/slime)
	var/datum/species/slime/species = slime_person.dna.species
	TEST_ASSERT(istype(species), "A slime person has no slime species")
	slime_person.skin_colour = "#ff0000"
	species.blend(slime_person)
	var/expected_colour = BlendRGB("#ff0000", "#acacac", 0.5)
	TEST_ASSERT_EQUAL(slime_person.blood_color, expected_colour, "A slime person's blood did not take its blended skin colour")
	TEST_ASSERT_EQUAL(species.blood_color, expected_colour, "A slime person's species blood did not take its blended skin colour")
