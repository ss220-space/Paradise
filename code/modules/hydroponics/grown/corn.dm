// Corn
/obj/item/seeds/corn
	name = "pack of corn seeds"
	packet_contents = "семян кукурузы"
	desc = "Вот бы не сморозить какую-нибудь кукурузость..."
	icon_state = "seed-corn"
	species = "corn"
	plantname = "Corn Stalks"
	plant_name_ru = "кукуруза"
	product = /obj/item/reagent_containers/food/snacks/grown/corn
	maturation = 8
	potency = 20
	growthstages = 3
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "corn-grow" // Uses one growth icons set for all the subtypes
	icon_dead = "corn-dead" // Same for the dead icon
	mutatelist = list(/obj/item/seeds/corn/snapcorn)
	reagents_add = list(/datum/reagent/consumable/cornoil = 0.2, /datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/corn
	seed = /obj/item/seeds/corn
	name = "ear of corn"
	gender = MALE
	desc = "Сюда бы ещё кусочек масла!"
	icon_state = "corn"
	cooked_type = /obj/item/reagent_containers/food/snacks/popcorn
	filling_color = "#FFFF00"
	trash = /obj/item/grown/corncob
	bitesize_mod = 2
	tastes = list("corn" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/whiskey
	wine_power = 0.4

/obj/item/reagent_containers/food/snacks/grown/corn/get_ru_names()
	return alist(
		NOMINATIVE = "початок кукурузы",
		GENITIVE = "початка кукурузы",
		DATIVE = "початку кукурузы",
		ACCUSATIVE = "початок кукурузы",
		INSTRUMENTAL = "початком кукурузы",
		PREPOSITIONAL = "початке кукурузы",
	)

/obj/item/grown/corncob
	name = "corn cob"
	gender = FEMALE
	desc = "Напоминание о недавней трапезе."
	icon_state = "corncob"
	item_state = "corncob"
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3

/obj/item/grown/corncob/get_ru_names()
	return alist(
		NOMINATIVE = "кукурузная кочерыжка",
		GENITIVE = "кукурузной кочерыжки",
		DATIVE = "кукурузной кочерыжке",
		ACCUSATIVE = "кукурузную кочерыжку",
		INSTRUMENTAL = "кукурузной кочерыжкой",
		PREPOSITIONAL = "кукурузной кочерыжке",
	)

/obj/item/grown/corncob/attackby(obj/item/I, mob/user, params)
	if(I.sharp)
		to_chat(user, span_notice("С помощью [I.declent_ru(GENITIVE)] вы вырезали из кочерыжки трубку."))
		var/obj/item/clothing/mask/cigarette/pipe/cobpipe/pipe = new(drop_location())
		transfer_fingerprints_to(pipe)
		pipe.add_fingerprint(user)
		if(loc == user)
			user.temporarily_remove_item_from_inventory(src, force = TRUE)
			user.put_in_hands(pipe)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

// Snapcorn
/obj/item/seeds/corn/snapcorn
	name = "pack of snapcorn seeds"
	packet_contents = "семян хлопающей кукурузы"
	desc = "Только не хлопайте ушами!"
	icon_state = "seed-snapcorn"
	species = "snapcorn"
	plantname = "Snapcorn Stalks"
	plant_name_ru = "хлопающая кукуруза"
	product = /obj/item/grown/snapcorn
	mutatelist = list()
	rarity = 10

/obj/item/grown/snapcorn
	seed = /obj/item/seeds/corn/snapcorn
	name = "snap corn"
	gender = MALE
	desc = "Початок, на котором растут хлопушки."
	icon_state = "snapcorn"
	item_state = "corncob"
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	var/snap_pops = 1

/obj/item/grown/snapcorn/get_ru_names()
	return alist(
		NOMINATIVE = "початок хлопающей кукурузы",
		GENITIVE = "початка хлопающей кукурузы",
		DATIVE = "початку хлопающей кукурузы",
		ACCUSATIVE = "початок хлопающей кукурузы",
		INSTRUMENTAL = "початком хлопающей кукурузы",
		PREPOSITIONAL = "початке хлопающей кукурузы",
	)

/obj/item/grown/snapcorn/add_juice()
	..()
	snap_pops = max(round(seed.potency/8), 1)

/obj/item/grown/snapcorn/attack_self(mob/user)
	..()
	to_chat(user, span_notice("Вы снимаете хлопушку с початка."))
	var/obj/item/toy/snappop/S = new /obj/item/toy/snappop(user.loc)
	if(ishuman(user))
		user.put_in_hands(S)
	snap_pops -= 1
	if(!snap_pops)
		new /obj/item/grown/corncob(user.loc)
		qdel(src)
