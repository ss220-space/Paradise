/obj/item/seeds/comfrey
	name = "pack of comfrey seeds"
	packet_contents = "семян окопника"
	desc = "Из этих семян вырастает окопник."
	icon_state = "seed-cabbage"
	species = "cabbage"
	plantname = "comfrey"
	plant_name_ru = "окопник"
	product = /obj/item/reagent_containers/food/snacks/grown/comfrey
	yield = 2
	maturation = 3
	growthstages = 1
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	reagents_add = list(/datum/reagent/medicine/styptic_powder = 0.1)

/obj/item/reagent_containers/food/snacks/grown/comfrey
	seed = /obj/item/seeds/comfrey
	name = "comfrey leaf"
	gender = MALE
	desc = "Разомните лист, чтобы сделать припарку."
	icon_state = "tea_astra_leaves"
	color = "#378C61"
	tastes = list("comfrey" = 1)
	bitesize_mod = 2

/obj/item/reagent_containers/food/snacks/grown/comfrey/get_ru_names()
	return alist(
		NOMINATIVE = "лист окопника",
		GENITIVE = "листа окопника",
		DATIVE = "листу окопника",
		ACCUSATIVE = "лист окопника",
		INSTRUMENTAL = "листом окопника",
		PREPOSITIONAL = "листе окопника",
	)

/obj/item/reagent_containers/food/snacks/grown/comfrey/attack_self(mob/user)
	var/obj/item/stack/medical/bruise_pack/comfrey/comfrey = new(get_turf(user))
	comfrey.heal_brute = min(seed.potency * 0.75, comfrey.max_heal)
	to_chat(user, span_notice("Вы растёрли [declent_ru(ACCUSATIVE)] и приготовили припарку."))
	user.temporarily_remove_item_from_inventory(src)
	qdel(src)

/obj/item/seeds/aloe
	name = "pack of aloe seeds"
	packet_contents = "семян алоэ вера"
	desc = "Из этих семян вырастает алоэ вера."
	icon_state = "seed-aloe"
	species = "aloe"
	plantname = "Aloe Vera Plant"
	plant_name_ru = "алоэ вера"
	product = /obj/item/reagent_containers/food/snacks/grown/aloe
	yield = 2
	growthstages = 5
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "aloe-grow"
	icon_dead = "aloe-dead"
	reagents_add = list(/datum/reagent/medicine/silver_sulfadiazine = 0.1)

/obj/item/reagent_containers/food/snacks/grown/aloe
	seed = /obj/item/seeds/aloe
	name = "aloe leaf"
	gender = MALE
	desc = "Разомните лист, чтобы сделать припарку."
	icon_state = "aloe"
	color = "#4CC5C7"
	tastes = list("aloe" = 1)
	bitesize_mod = 2

/obj/item/reagent_containers/food/snacks/grown/aloe/get_ru_names()
	return alist(
		NOMINATIVE = "лист алоэ",
		GENITIVE = "листа алоэ",
		DATIVE = "листу алоэ",
		ACCUSATIVE = "лист алоэ",
		INSTRUMENTAL = "листом алоэ",
		PREPOSITIONAL = "листе алоэ",
	)

/obj/item/reagent_containers/food/snacks/grown/aloe/attack_self(mob/user)
	var/obj/item/stack/medical/ointment/aloe/aloe = new(get_turf(user))
	aloe.heal_burn = min(seed.potency * 0.75, aloe.max_heal)
	to_chat(user, span_notice("Вы растёрли [declent_ru(ACCUSATIVE)] и приготовили припарку."))
	user.temporarily_remove_item_from_inventory(src)
	qdel(src)
