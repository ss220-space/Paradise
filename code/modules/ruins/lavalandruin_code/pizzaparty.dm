/obj/effect/spawner/lootdrop/pizzaparty
	name = "pizza bomb spawner"
	loot = list(
		/obj/item/pizzabox/margherita = 3,
		/obj/item/pizzabox/meat = 3,
		/obj/item/pizzabox/mushroom = 3,
		/obj/item/pizza_bomb = 1,
	)
	lootdoubles = FALSE

/obj/structure/reagent_dispensers/water_cooler/pizzaparty
	name = "punch cooler"
	reagent_id = /datum/reagent/consumable/ethanol/bacchus_blessing

/obj/structure/reagent_dispensers/water_cooler/pizzaparty/get_ru_names()
	return alist(
		NOMINATIVE = "кулер с пуншем",
		GENITIVE = "кулера с пуншем",
		DATIVE = "кулеру с пуншем",
		ACCUSATIVE = "кулер с пуншем",
		INSTRUMENTAL = "кулером с пуншем",
		PREPOSITIONAL = "кулере с пуншем",
	)
