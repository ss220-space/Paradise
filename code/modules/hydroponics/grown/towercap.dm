/obj/item/seeds/tower
	name = "pack of tower-cap mycelium"
	packet_contents = "мицелия башнегриба"
	desc = "Из этого мицелия вырастают башнегрибы."
	icon_state = "mycelium-tower"
	species = "towercap"
	plantname = "Tower Caps"
	plant_name_ru = "башнегриб"
	product = /obj/item/grown/log
	lifespan = 80
	endurance = 50
	maturation = 15
	production = 1
	yield = 5
	potency = 50
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_mushrooms.dmi'
	icon_dead = "towercap-dead"
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	mutatelist = list(/obj/item/seeds/tower/steel)

/obj/item/seeds/tower/steel
	name = "pack of steel-cap mycelium"
	packet_contents = "мицелия стального башнегриба"
	desc = "Из этого мицелия вырастают стальные брёвна."
	icon_state = "mycelium-steelcap"
	species = "steelcap"
	plantname = "Steel Caps"
	plant_name_ru = "стальной башнегриб"
	reagents_add = list(/datum/reagent/iron = 0.05)
	product = /obj/item/grown/log/steel
	mutatelist = list()
	rarity = 20

/obj/item/grown/log
	seed = /obj/item/seeds/tower
	name = "tower-cap log"
	desc = "Да оно не просто неплохое — оно отличное!"
	icon_state = "logs"
	force = 5
	throwforce = 5
	throw_range = 3
	origin_tech = "materials=1"
	attack_verb = list("ударил", "огрел")
	var/plank_type = /obj/item/stack/sheet/wood
	var/plank_name = "wooden planks"
	var/static/list/accepted = typecacheof(list(
		/obj/item/reagent_containers/food/snacks/grown/tobacco,
		/obj/item/reagent_containers/food/snacks/grown/tea,
		/obj/item/reagent_containers/food/snacks/grown/ambrosia/vulgaris,
		/obj/item/reagent_containers/food/snacks/grown/ambrosia/deus,
		/obj/item/reagent_containers/food/snacks/grown/wheat,
	))

/obj/item/grown/log/get_ru_names()
	return alist(
		NOMINATIVE = "бревно башнегриба",
		GENITIVE = "бревна башнегриба",
		DATIVE = "бревну башнегриба",
		ACCUSATIVE = "бревно башнегриба",
		INSTRUMENTAL = "бревном башнегриба",
		PREPOSITIONAL = "бревне башнегриба",
	)

/obj/item/grown/log/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		if(!isturf(loc))
			add_fingerprint(user)
			to_chat(user, span_warning("Чтобы нарубить досок, сначала положите [declent_ru(ACCUSATIVE)] на пол."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы раскололи [declent_ru(ACCUSATIVE)] на доски."))
		var/seed_modifier = 0
		if(seed)
			seed_modifier = round(seed.potency / 25)
		var/obj/item/stack/planks = new plank_type(loc, 1 + seed_modifier)
		transfer_fingerprints_to(planks)
		planks.add_fingerprint(user)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(CheckAccepted(I))
		var/obj/item/reagent_containers/food/snacks/grown/leaf = I
		if(!leaf.dry)
			add_fingerprint(user)
			to_chat(user, span_warning("Сначала высушите [leaf.declent_ru(ACCUSATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(leaf, src))
			return ..()
		to_chat(user, span_notice("Вы оборачиваете [declent_ru(ACCUSATIVE)] листьями и делаете факел."))
		var/obj/item/flashlight/flare/torch/torch = new(drop_location())
		transfer_fingerprints_to(torch)
		leaf.transfer_fingerprints_to(torch)
		torch.add_fingerprint(user)
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
			user.put_in_hands(torch)
		qdel(leaf)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/grown/log/proc/CheckAccepted(obj/item/I)
	return is_type_in_typecache(I, accepted)

/obj/item/grown/log/tree
	seed = null
	name = "wood log"
	desc = "Побереги-и-ись!"

/obj/item/grown/log/tree/get_ru_names()
	return alist(
		NOMINATIVE = "бревно",
		GENITIVE = "бревна",
		DATIVE = "бревну",
		ACCUSATIVE = "бревно",
		INSTRUMENTAL = "бревном",
		PREPOSITIONAL = "бревне",
	)

/obj/item/grown/log/steel
	seed = /obj/item/seeds/tower/steel
	name = "steel-cap log"
	desc = "Состоит из металла."
	icon_state = "steellogs"
	plank_type = /obj/item/stack/rods
	plank_name = "rods"

/obj/item/grown/log/steel/get_ru_names()
	return alist(
		NOMINATIVE = "бревно стального башнегриба",
		GENITIVE = "бревна стального башнегриба",
		DATIVE = "бревну стального башнегриба",
		ACCUSATIVE = "бревно стального башнегриба",
		INSTRUMENTAL = "бревном стального башнегриба",
		PREPOSITIONAL = "бревне стального башнегриба",
	)

/obj/item/grown/log/steel/CheckAccepted(obj/item/I)
	return FALSE

/obj/item/seeds/bamboo
	name = "pack of bamboo seeds"
	packet_contents = "семян бамбука"
	desc = "Бамбук славится гибкими и прочными стеблями."
	icon_state = "seed-bamboo"
	species = "bamboo"
	plantname = "Bamboo"
	plant_name_ru = "бамбук"
	product = /obj/item/grown/log/bamboo
	lifespan = 80
	endurance = 70
	maturation = 15
	production = 2
	yield = 5
	potency = 50
	growthstages = 2
	icon_dead = "bamboo-dead"
	genes = list(/datum/plant_gene/trait/repeated_harvest)

/obj/item/grown/log/bamboo
	seed = /obj/item/seeds/bamboo
	name = "bamboo log"
	gender = MALE
	desc = "Длинный и прочный стебель бамбука."
	icon_state = "bamboo"
	plank_type = /obj/item/stack/sheet/bamboo
	plank_name = "bamboo sticks"

/obj/item/grown/log/bamboo/get_ru_names()
	return alist(
		NOMINATIVE = "стебель бамбука",
		GENITIVE = "стебля бамбука",
		DATIVE = "стеблю бамбука",
		ACCUSATIVE = "стебель бамбука",
		INSTRUMENTAL = "стеблем бамбука",
		PREPOSITIONAL = "стебле бамбука",
	)

/obj/item/grown/log/bamboo/CheckAccepted(obj/item/I)
	return FALSE

/obj/structure/punji_sticks
	name = "punji sticks"
	desc = "Don't step on this."
	icon = 'icons/obj/hydroponics/equipment.dmi'
	icon_state = "punji"
	resistance_flags = FLAMMABLE
	max_integrity = 30
	anchored = TRUE

/obj/structure/punji_sticks/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/caltrop, 20, 30, 100, 6 SECONDS, CALTROP_BYPASS_SHOES)
