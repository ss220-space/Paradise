/// Checks that a reaction takes its amount from the exact required reagent, not from a subtype listed before it.
/datum/unit_test/reaction_subtype_amount

/datum/unit_test/reaction_subtype_amount/Run()
	var/obj/item/reagent_containers/cup/glass/drinkingglass/glass = allocate(/obj/item/reagent_containers/cup/glass/drinkingglass)
	var/datum/reagents/holder = glass.reagents
	// Chocolate milk is a subtype of milk and goes in first, as after a second pour of milk onto chocolate protein.
	holder.flags |= REAGENT_NOREACT
	holder.add_reagent(/datum/reagent/consumable/nutriment/protein, 8.75)
	holder.add_reagent(/datum/reagent/consumable/drink/milk/chocolate_milk, 2)
	holder.add_reagent(/datum/reagent/consumable/drink/milk, 4)
	holder.flags &= ~REAGENT_NOREACT

	holder.handle_reactions()

	TEST_ASSERT_EQUAL(holder.get_reagent_amount(/datum/reagent/consumable/nutriment/protein/liquid/milk), 5, "protein milk made from 4 units of milk")
	TEST_ASSERT(!holder.has_reagent(/datum/reagent/consumable/drink/milk), "milk left after the reaction")
	TEST_ASSERT_EQUAL(holder.get_reagent_amount(/datum/reagent/consumable/drink/milk/chocolate_milk), 2, "chocolate milk after the reaction")
	TEST_ASSERT_EQUAL(holder.has_reagent(/datum/reagent/consumable/nutriment/protein)?.volume, 7.75, "protein after the reaction")
