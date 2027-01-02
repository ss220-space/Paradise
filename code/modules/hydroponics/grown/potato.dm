// Potato
/obj/item/seeds/potato
	name = "pack of potato seeds"
	packet_contents = "семян картофеля"
	desc = "Сварить, растолочь, в рагу положить!"
	icon_state = "seed-potato"
	species = "potato"
	plantname = "Potato Plants"
	plant_name_ru = "картофель"
	product = /obj/item/reagent_containers/food/snacks/grown/potato
	lifespan = 30
	maturation = 10
	production = 1
	yield = 4
	growthstages = 4
	growing_icon = 'icons/obj/hydroponics/growing_vegetables.dmi'
	icon_grow = "potato-grow"
	icon_dead = "potato-dead"
	genes = list(/datum/plant_gene/trait/battery)
	mutatelist = list(/obj/item/seeds/potato/sweet)
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/potato
	seed = /obj/item/seeds/potato
	name = "potato"
	gender = MALE
	desc = "Сварить, растолочь, в рагу положить!"
	icon_state = "potato"
	filling_color = "#E9967A"
	tastes = list("potato" = 1)
	bitesize = 100
	distill_reagent = /datum/reagent/consumable/ethanol/vodka

/obj/item/reagent_containers/food/snacks/grown/potato/get_ru_names()
	return alist(
		NOMINATIVE = "картофель",
		GENITIVE = "картофеля",
		DATIVE = "картофелю",
		ACCUSATIVE = "картофель",
		INSTRUMENTAL = "картофелем",
		PREPOSITIONAL = "картофеле",
	)

/obj/item/reagent_containers/food/snacks/grown/potato/wedges
	name = "potato wedges"
	gender = PLURAL
	desc = "Картофель, аккуратно нарезанный дольками."
	icon_state = "potato_wedges"
	tastes = list("potato" = 1)
	distill_reagent = /datum/reagent/consumable/ethanol/sbiten

/obj/item/reagent_containers/food/snacks/grown/potato/wedges/get_ru_names()
	return alist(
		NOMINATIVE = "дольки картофеля",
		GENITIVE = "долек картофеля",
		DATIVE = "долькам картофеля",
		ACCUSATIVE = "дольки картофеля",
		INSTRUMENTAL = "дольками картофеля",
		PREPOSITIONAL = "дольках картофеля",
	)

/obj/item/reagent_containers/food/snacks/grown/potato/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.sharp)
		return .

	if(!isturf(loc))
		to_chat(user, span_warning("Чтобы нарезать [declent_ru(ACCUSATIVE)], положите клубень на рабочую поверхность."))
		return .

	var/static/list/acceptable_surfaces = typecacheof(list(
		/obj/structure/table,
		/obj/machinery/optable,
		/obj/item/storage/bag/tray,
	))
	var/acceptable = FALSE
	for(var/thing in loc)
		if(is_type_in_typecache(thing, acceptable_surfaces))
			acceptable = TRUE
			break
	if(!acceptable)
		to_chat(user, span_warning("Здесь резать нельзя. Положите [declent_ru(ACCUSATIVE)] на стол или хотя бы на поднос."))
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	user.visible_message(
		span_notice("[user] нареза[PLUR_ET_YUT(user)] картофель дольками с помощью [I.declent_ru(GENITIVE)]."),
		span_notice("Вы нарезали картофель дольками."),
	)
	var/obj/item/reagent_containers/food/snacks/grown/potato/wedges/wedges = new(loc)
	transfer_fingerprints_to(wedges)
	wedges.add_fingerprint(user)
	qdel(src)

// Sweet Potato
/obj/item/seeds/potato/sweet
	name = "pack of sweet potato seeds"
	packet_contents = "семян батата"
	desc = "Из этих семян вырастает батат."
	icon_state = "seed-sweetpotato"
	species = "sweetpotato"
	plantname = "Sweet Potato Plants"
	plant_name_ru = "батат"
	product = /obj/item/reagent_containers/food/snacks/grown/potato/sweet
	mutatelist = list()
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.1, /datum/reagent/consumable/sugar = 0.1, /datum/reagent/consumable/nutriment/plantmatter = 0.1)

/obj/item/reagent_containers/food/snacks/grown/potato/sweet
	seed = /obj/item/seeds/potato/sweet
	name = "sweet potato"
	desc = "Сладкий клубень."
	tastes = list("sweet potato" = 1)
	icon_state = "sweetpotato"

/obj/item/reagent_containers/food/snacks/grown/potato/sweet/get_ru_names()
	return alist(
		NOMINATIVE = "батат",
		GENITIVE = "батата",
		DATIVE = "батату",
		ACCUSATIVE = "батат",
		INSTRUMENTAL = "бататом",
		PREPOSITIONAL = "батате",
	)
