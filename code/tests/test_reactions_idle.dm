// The reagent holder's no-reaction cache, /datum/reagents/var/reactions_idle. Charcoal is ash and salt at 100 C or more.

/// A holder of ash alone stops looking for reactions while it is heated, and starts again when a partner reagent is added.
/datum/unit_test/reactions_idle_cache

/datum/unit_test/reactions_idle_cache/Run()
	var/obj/item/reagent_containers/cup/beaker/beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	var/datum/reagents/holder = beaker.reagents
	holder.add_reagent(/datum/reagent/ash, 10)
	// As a fire heats an ash pile: every exposure ends in handle_reactions().
	for(var/i in 1 to 20)
		holder.temperature_reagents(1000)
	TEST_ASSERT(holder.reactions_idle, "a holder of ash alone still looks for reactions after 20 heats")
	TEST_ASSERT(holder.chem_temp > T0C + 100, "the ash was heated only to [holder.chem_temp] K, too cold for charcoal")

	holder.add_reagent(/datum/reagent/consumable/sodiumchloride, 1)
	TEST_ASSERT(holder.has_reagent(/datum/reagent/medicine/charcoal), "salt added to hot ash made no charcoal: reactions_idle [holder.reactions_idle], [holder.chem_temp] K")

/// A reaction that fails only on temperature, or on a reagent present in too small an amount, keeps the holder looking for reactions.
/datum/unit_test/reactions_idle_temperature

/datum/unit_test/reactions_idle_temperature/Run()
	var/obj/item/reagent_containers/cup/beaker/beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	var/datum/reagents/holder = beaker.reagents
	holder.add_reagent(/datum/reagent/ash, 10)
	holder.add_reagent(/datum/reagent/consumable/sodiumchloride, 10)
	TEST_ASSERT(!holder.has_reagent(/datum/reagent/medicine/charcoal), "ash and salt made charcoal at [holder.chem_temp] K")
	TEST_ASSERT(!holder.reactions_idle, "ash and salt too cold for charcoal stopped looking for reactions")
	for(var/i in 1 to 30)
		holder.temperature_reagents(1000)
		if(holder.has_reagent(/datum/reagent/medicine/charcoal))
			break
	TEST_ASSERT(holder.has_reagent(/datum/reagent/medicine/charcoal), "heated ash and salt made no charcoal: reactions_idle [holder.reactions_idle], [holder.chem_temp] K")

	// Too little salt, hot enough: a volume change made without the holder's procs must still start the reaction.
	var/obj/item/reagent_containers/cup/beaker/short_beaker = allocate(/obj/item/reagent_containers/cup/beaker)
	var/datum/reagents/short_holder = short_beaker.reagents
	short_holder.add_reagent(/datum/reagent/ash, 10, reagtemp = T0C + 200)
	short_holder.add_reagent(/datum/reagent/consumable/sodiumchloride, 0.5, reagtemp = T0C + 200)
	TEST_ASSERT(!short_holder.has_reagent(/datum/reagent/medicine/charcoal), "half a unit of salt made charcoal")
	TEST_ASSERT(!short_holder.reactions_idle, "ash with too little salt stopped looking for reactions")
	var/datum/reagent/salt = short_holder.has_reagent(/datum/reagent/consumable/sodiumchloride, 0)
	salt.volume = 2
	short_holder.temperature_reagents(T0C + 200)
	TEST_ASSERT(short_holder.has_reagent(/datum/reagent/medicine/charcoal), "salt raised to 2 units outside the holder's procs made no charcoal")
