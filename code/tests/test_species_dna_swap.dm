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
	applier.template = grey_donor.dna.Clone()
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
	record.dna = grey_donor.dna.Clone()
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
