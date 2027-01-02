
/obj/item/reagent_containers/honeycomb
	name = "honeycomb"
	gender = PLURAL
	desc = "Восковые ячейки правильной шестиугольной формы."
	icon = 'icons/obj/hydroponics/harvest.dmi'
	icon_state = "honeycomb"
	has_variable_transfer_amount = FALSE
	visible_transfer_rate = FALSE
	disease_amount = 0
	volume = 10
	amount_per_transfer_from_this = 0
	list_reagents = list(/datum/reagent/consumable/honey = 5)
	scatter_distance = 8
	var/honey_color = ""

/obj/item/reagent_containers/honeycomb/get_ru_names()
	return alist(
		NOMINATIVE = "медовые соты",
		GENITIVE = "медовых сот",
		DATIVE = "медовым сотам",
		ACCUSATIVE = "медовые соты",
		INSTRUMENTAL = "медовыми сотами",
		PREPOSITIONAL = "медовых сотах",
	)

/obj/item/reagent_containers/honeycomb/Initialize(mapload)
	. = ..()
	scatter_atom()
	update_icon(UPDATE_OVERLAYS)

/obj/item/reagent_containers/honeycomb/update_overlays()
	. = ..()
	var/image/honey
	if(honey_color)
		honey = image(icon = 'icons/obj/hydroponics/harvest.dmi', icon_state = "greyscale_honey")
		honey.color = honey_color
	else
		honey = image(icon = 'icons/obj/hydroponics/harvest.dmi', icon_state = "honey")
	. += honey

/obj/item/reagent_containers/honeycomb/proc/set_reagent(reagent)
	var/datum/reagent/R = GLOB.chemical_reagents_list[reagent]
	if(istype(R))
		name = "honeycomb ([R.name])"
		set_ru_names_suffix(" ([R.name])")
		honey_color = R.color
		reagents.add_reagent(R.type, 5)
	else
		honey_color = ""
	update_icon(UPDATE_OVERLAYS)

