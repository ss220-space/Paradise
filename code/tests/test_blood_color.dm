/// Checks that get_blood_color() and get_blood_data_color() give the colour that the full blood data holds.
/datum/unit_test/room_test/blood_color_matches_blood_data
	/// Species to check, red blood and exotic blood among them, and two without blood.
	var/list/species_types = list(
		/datum/species/human,
		/datum/species/drask,
		/datum/species/slime,
		/datum/species/grey,
		/datum/species/skrell,
		/datum/species/vox,
		/datum/species/kidan,
		/datum/species/diona,
		/datum/species/moth,
		/datum/species/machine,
		/datum/species/golem,
	)
	/// Blood groups to give each human.
	var/list/blood_groups = list("O-", "AB+")
	/// Reagents to pass to get_blood_data_color() directly: every reagent a species bleeds.
	var/list/reagent_types = list(
		/datum/reagent/blood,
		/datum/reagent/slimejelly,
		/datum/reagent/medicine/cryoxadone,
	)
	/// Mobs other than humans to check.
	var/list/other_mob_types = list(
		/mob/living/simple_animal/hostile/facehugger,
		/mob/living/simple_animal/pet/dog/corgi,
	)

/datum/unit_test/room_test/blood_color_matches_blood_data/Run()
	for(var/species_type in species_types)
		for(var/blood_group in blood_groups)
			var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
			human.set_species(species_type)
			human.dna.blood_type = blood_group
			var/label = "[species_type] [blood_group]"
			check_mob(human, label)
			for(var/reagent_type in reagent_types)
				var/list/blood_data = human.get_blood_data(reagent_type)
				var/expected = LAZYACCESS(blood_data, "blood_color")
				var/actual = human.get_blood_data_color(reagent_type)
				if(actual != expected)
					TEST_FAIL("[label]: get_blood_data_color([reagent_type]) gave [actual || "null"], the blood data holds [expected || "null"]")

	// Only this mob's own species instance gets the new colour, so the shared prototype keeps its own
	var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human)
	slime.set_species(/datum/species/slime)
	TEST_ASSERT(slime.dna.species != get_species_prototype(/datum/species/slime), "the human shares the slime species prototype")
	var/first_colour = slime.get_blood_color()
	slime.dna.species.blood_color = "#123456"
	TEST_ASSERT_NOTEQUAL(first_colour, "#123456", "the slime already had the test colour")
	TEST_ASSERT_EQUAL(slime.get_blood_color(), "#123456", "get_blood_color() kept the colour from before the species colour changed")

	for(var/mob_type in other_mob_types)
		check_mob(allocate(mob_type), "[mob_type]")

/// Fails the test when `living`'s get_blood_color() differs from the colour built from its full blood data.
/datum/unit_test/room_test/blood_color_matches_blood_data/proc/check_mob(mob/living/living, label)
	var/expected = color_from_blood_data(living)
	var/actual = living.get_blood_color()
	if(actual != expected)
		TEST_FAIL("[label]: get_blood_color() gave [actual || "null"], the blood data gives [expected || "null"]")

/// Returns `living`'s blood colour worked out from its full blood data.
/datum/unit_test/room_test/blood_color_matches_blood_data/proc/color_from_blood_data(mob/living/living)
	if(HAS_TRAIT(living, TRAIT_NO_BLOOD))
		return null
	var/blood_type = living.get_blood_type()
	var/list/blood_data = living.get_blood_data(blood_type)
	var/blood_color = LAZYACCESS(blood_data, "blood_color")
	if(blood_color)
		return blood_color
	var/datum/reagent/exotic = GLOB.chemical_reagents_list[blood_type]
	return exotic?.color

/// Checks that get_blood_color() on a human copies no DNA (a copy also makes a species instance).
/datum/unit_test/room_test/blood_color_copies_no_dna

/datum/unit_test/room_test/blood_color_copies_no_dna/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/dna/own_dna = human.dna
	var/datum/dna/unit_test_clone_counter/counter = new(own_dna.species)
	counter.unique_enzymes = own_dna.unique_enzymes
	counter.blood_type = own_dna.blood_type
	counter.real_name = own_dna.real_name

	human.dna = counter
	var/blood_color = human.get_blood_color()
	human.dna = own_dna
	var/clones = counter.clones
	counter.species = null
	qdel(counter)

	TEST_ASSERT_EQUAL(blood_color, own_dna.species.blood_color, "get_blood_color() gave the wrong colour")
	TEST_ASSERT_EQUAL(clones, 0, "get_blood_color() copied the human's DNA")

/// DNA that counts its own copies.
/datum/dna/unit_test_clone_counter
	/// How many times Clone() ran on this DNA.
	var/clones = 0

/datum/dna/unit_test_clone_counter/Clone(share_species = FALSE)
	clones++
	return ..()

/// Checks that blood drips take the bleeder's colour without copying a human's DNA, and that a bleeding animal makes one without runtimes.
/datum/unit_test/room_test/blood_drip_color

/datum/unit_test/room_test/blood_drip_color/Run()
	var/turf/drip_turf = run_loc_floor_bottom_left
	TEST_ASSERT_NULL(locate(/obj/effect/decal/cleanable/blood/drip) in drip_turf, "the test turf already has a blood drip")

	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.set_species(/datum/species/skrell)
	TEST_ASSERT(human.dna.species != get_species_prototype(/datum/species/skrell), "the human shares the skrell species prototype")
	human.dna.species.blood_color = "#123456"

	var/datum/dna/own_dna = human.dna
	var/datum/dna/unit_test_clone_counter/counter = new(own_dna.species)
	counter.unique_enzymes = own_dna.unique_enzymes
	counter.blood_type = own_dna.blood_type
	counter.real_name = own_dna.real_name

	human.dna = counter
	human.add_splatter_floor(drip_turf, small_drip = TRUE)
	var/obj/effect/decal/cleanable/blood/drip/drop = locate() in drip_turf
	var/new_drop_color = drop?.basecolor
	// Another colour, so the next check fails if the added drip does not set it again
	if(drop)
		drop.basecolor = "#000000"
	human.add_splatter_floor(drip_turf, small_drip = TRUE)
	var/added_drop_color = drop?.basecolor
	human.dna = own_dna
	var/clones = counter.clones
	counter.species = null
	qdel(counter)
	qdel(drop)

	var/mob/living/simple_animal/hostile/retaliate/goat/goat = allocate(/mob/living/simple_animal/hostile/retaliate/goat)
	var/runtimes_before = GLOB.total_runtimes
	goat.add_splatter_floor(drip_turf, small_drip = TRUE)
	var/goat_runtimes = GLOB.total_runtimes - runtimes_before
	var/obj/effect/decal/cleanable/blood/drip/goat_drop = locate() in drip_turf
	var/goat_drop_color = goat_drop?.color
	// A goat's blood has no colour, so its drip added to a decal must keep the decal's colour
	if(goat_drop)
		goat_drop.basecolor = "#123456"
	var/runtimes_before_added = GLOB.total_runtimes
	goat.add_splatter_floor(drip_turf, small_drip = TRUE)
	var/goat_runtimes_added = GLOB.total_runtimes - runtimes_before_added
	var/goat_drips = goat_drop?.drips
	var/goat_added_color = goat_drop?.basecolor
	qdel(goat_drop)

	TEST_ASSERT_NOTNULL(drop, "a human's blood drip made no decal")
	TEST_ASSERT_EQUAL(new_drop_color, "#123456", "a new blood drip has the wrong colour")
	TEST_ASSERT_EQUAL(added_drop_color, "#123456", "a blood drip added to a decal has the wrong colour")
	TEST_ASSERT_EQUAL(clones, 0, "a blood drip copied the human's DNA")
	TEST_ASSERT_NOTNULL(goat_drop, "a goat's blood drip made no decal")
	TEST_ASSERT_EQUAL(goat_runtimes, 0, "a goat's blood drip caused [goat_runtimes] runtimes")
	TEST_ASSERT_EQUAL(goat_drop_color, BLOOD_COLOR_RED, "a goat's blood drip has the wrong colour")
	TEST_ASSERT_EQUAL(goat_drips, 2, "a goat's second blood drip was not added to the decal")
	TEST_ASSERT_EQUAL(goat_runtimes_added, 0, "a goat's blood drip added to a decal caused [goat_runtimes_added] runtimes")
	TEST_ASSERT_EQUAL(goat_added_color, "#123456", "a goat's blood drip added to a decal changed its colour")
