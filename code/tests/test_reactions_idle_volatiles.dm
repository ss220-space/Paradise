/// A holder that stopped looking for reactions still runs its volatile check when something sets trigger_volatiles.
/datum/unit_test/reactions_idle_volatiles

/datum/unit_test/reactions_idle_volatiles/Run()
	var/obj/item/reagent_containers/cup/beaker/beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	var/datum/reagents/holder = beaker.reagents
	holder.add_reagent(/datum/reagent/ash, 10)
	holder.temperature_reagents(1000)
	TEST_ASSERT(holder.reactions_idle, "a holder of ash alone still looks for reactions after a heat")
	// Ash does not burn, so the check finds nothing to combust and only clears the flag.
	holder.trigger_volatiles = TRUE
	holder.handle_reactions()
	TEST_ASSERT(!holder.trigger_volatiles, "an idle holder skipped its volatile check")
