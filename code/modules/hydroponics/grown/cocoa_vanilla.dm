// Cocoa Pod
/obj/item/seeds/cocoapod
	name = "pack of cocoa pod seeds"
	packet_contents = "семян какао"
	desc = "Из этих семян вырастает дерево какао. Кажется, от них можно растолстеть." //SIC: cocoa is the seeds. The trees are spelled cacao.
	icon_state = "seed-cocoapod"
	species = "cocoapod"
	plantname = "Cocao Tree"
	plant_name_ru = "дерево какао"
	product = /obj/item/reagent_containers/food/snacks/grown/cocoapod
	lifespan = 20
	maturation = 5
	production = 5
	yield = 2
	growthstages = 5
	growing_icon = 'icons/obj/hydroponics/growing_fruits.dmi'
	icon_grow = "cocoapod-grow"
	icon_dead = "cocoapod-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list(/obj/item/seeds/cocoapod/vanillapod, /obj/item/seeds/cocoapod/bungotree)
	reagents_add = list(/datum/reagent/consumable/cocoa = 0.25, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/cocoapod
	seed = /obj/item/seeds/cocoapod
	name = "cocoa pod"
	gender = MALE
	desc = "Калорийно... М-м-м, шоколад."
	icon_state = "cocoapod"
	filling_color = "#FFD700"
	bitesize_mod = 2
	tastes = list("cocoa" = 1)
	distill_reagent = "creme_de_cacao"

/obj/item/reagent_containers/food/snacks/grown/cocoapod/get_ru_names()
	return alist(
		NOMINATIVE = "плод какао",
		GENITIVE = "плода какао",
		DATIVE = "плоду какао",
		ACCUSATIVE = "плод какао",
		INSTRUMENTAL = "плодом какао",
		PREPOSITIONAL = "плоде какао",
	)

// Vanilla Pod
/obj/item/seeds/cocoapod/vanillapod
	name = "pack of vanilla pod seeds"
	packet_contents = "семян ванили"
	desc = "Из этих семян вырастает ванильное дерево. Кажется, от них можно растолстеть."
	icon_state = "seed-vanillapod"
	species = "vanillapod"
	plantname = "Vanilla Tree"
	plant_name_ru = "ванильное дерево"
	product = /obj/item/reagent_containers/food/snacks/grown/vanillapod
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/vanilla = 0.25, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/vanillapod
	seed = /obj/item/seeds/cocoapod/vanillapod
	name = "vanilla pod"
	gender = MALE
	desc = "Калорийно... М-м-м, ваниль."
	icon_state = "vanillapod"
	filling_color = "#FFD700"
	tastes = list("vanilla" = 1)
	distill_reagent = /datum/reagent/consumable/vanilla //Takes longer, but you can get even more vanilla from it.

/obj/item/reagent_containers/food/snacks/grown/vanillapod/get_ru_names()
	return alist(
		NOMINATIVE = "стручок ванили",
		GENITIVE = "стручка ванили",
		DATIVE = "стручку ванили",
		ACCUSATIVE = "стручок ванили",
		INSTRUMENTAL = "стручком ванили",
		PREPOSITIONAL = "стручке ванили",
	)

/obj/item/seeds/cocoapod/bungotree
	name = "pack of bungo tree seeds"
	packet_contents = "семян дерева бунго"
	desc = "Тяжёлые, почти идеально круглые семена дерева бунго."
	icon_state = "seed-bungotree"
	species = "bungotree"
	plantname = "Bungo Tree"
	plant_name_ru = "дерево бунго"
	product = /obj/item/reagent_containers/food/snacks/grown/bungofruit
	lifespan = 30
	maturation = 4
	yield = 3
	production = 7
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/enzyme = 0.1, /datum/reagent/consumable/nutriment = 0.1)
	growthstages = 4
	icon_grow = "bungotree-grow"
	icon_dead = "bungotree-dead"
	rarity = 15

/obj/item/reagent_containers/food/snacks/grown/bungofruit
	seed = /obj/item/seeds/cocoapod/bungotree
	name = "bungo fruit"
	gender = MALE
	desc = "Под прочной кожистой оболочкой скрываются сочная мякоть и крупная ядовитая косточка."
	icon_state = "bungo"
	trash = /obj/item/reagent_containers/food/snacks/grown/bungopit
	filling_color = "#E8C22F"
	bitesize_mod = 2
	tastes = list("bungo" = 2, "tropical fruitiness" = 1)
	distill_reagent = null

/obj/item/reagent_containers/food/snacks/grown/bungofruit/get_ru_names()
	return alist(
		NOMINATIVE = "плод бунго",
		GENITIVE = "плода бунго",
		DATIVE = "плоду бунго",
		ACCUSATIVE = "плод бунго",
		INSTRUMENTAL = "плодом бунго",
		PREPOSITIONAL = "плоде бунго",
	)

/obj/item/reagent_containers/food/snacks/grown/bungopit
	seed = /obj/item/seeds/cocoapod/bungotree
	name = "bungo pit"
	gender = FEMALE
	icon_state = "bungopit"
	desc = "Крупная косточка. Говорят, её яда достаточно, чтобы остановить сердце человека."
	bitesize_mod = 1
	throwforce = 5
	throw_speed = 3
	tastes = list("acrid bitterness" = 1)

/obj/item/reagent_containers/food/snacks/grown/bungopit/get_ru_names()
	return alist(
		NOMINATIVE = "косточка бунго",
		GENITIVE = "косточки бунго",
		DATIVE = "косточке бунго",
		ACCUSATIVE = "косточку бунго",
		INSTRUMENTAL = "косточкой бунго",
		PREPOSITIONAL = "косточке бунго",
	)

/obj/item/reagent_containers/food/snacks/grown/bungopit/Initialize(mapload, obj/item/seeds/new_seed)
	. = ..()
	reagents.clear_reagents()
	reagents.add_reagent(/datum/reagent/bungotoxin, seed.potency * 0.10) //More than this will kill at too low potency
	reagents.add_reagent(/datum/reagent/consumable/nutriment, seed.potency * 0.04)
	update_icon()
