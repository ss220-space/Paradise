/obj/machinery/vending/cola
	name = "Robust Softdrinks"
	desc = "Автомат с безалкогольными напитками, предоставляемый компанией Robust Industries, LLC."
	icon_state = "cola-machine_off"
	panel_overlay = "cola-machine_panel"
	screen_overlay = "cola-machine"
	lightmask_overlay = "cola-machine_lightmask"
	broken_overlay = "cola-machine_broken"
	broken_lightmask_overlay = "cola-machine_broken_lightmask"
	default_price = PAYCHECK_MIN * 0.6
	default_premium_price = PAYCHECK_LOWER * 0.6

	slogan_list = list(
		"Освеж+ает!",
		"Над+еюсь, вас одол+ела ж+ажда!",
		"Пр+одано б+ольше милли+арда бут+ылок!",
		"Хот+ите пить? Почем+у бы не взять к+олы?",
		"Пож+алуйста, куп+ите нап+иток",
		"В+ыпьем!",
		"Л+учшие нап+итки во всём к+осмосе",
		"Роб+аст с+офтдринкс: кр+епче, чем монтир+овкой по гол+ов+е!"
	)

	products = list(
		/obj/item/reagent_containers/cup/soda_cans/cola = 10,
		/obj/item/reagent_containers/cup/soda_cans/space_mountain_wind = 10,
		/obj/item/reagent_containers/cup/soda_cans/dr_gibb = 10,
		/obj/item/reagent_containers/cup/soda_cans/starkist = 10,
		/obj/item/reagent_containers/cup/soda_cans/space_up = 10,
		/obj/item/reagent_containers/cup/soda_cans/grape_juice = 10,
	)
	premium = list(
		/obj/item/reagent_containers/cup/soda_cans/energy = 10,
		/obj/item/reagent_containers/cup/soda_cans/energy/trop = 10,
		/obj/item/reagent_containers/cup/soda_cans/energy/milk = 10,
		/obj/item/reagent_containers/cup/soda_cans/energy/grey = 10,
		/obj/item/reagent_containers/cup/glass/zaza = 5,
	)
	contraband = list(
		/obj/item/reagent_containers/cup/soda_cans/thirteenloko = 5,
	)
	refill_canister = /obj/item/vending_refill/cola

/obj/machinery/vending/cola/get_ru_names()
	return alist(
		NOMINATIVE = "автомат прохладительных напитков Robust",
		GENITIVE = "автомата прохладительных напитков Robust",
		DATIVE = "автомату прохладительных напитков Robust",
		ACCUSATIVE = "автомат прохладительных напитков Robust",
		INSTRUMENTAL = "автоматом прохладительных напитков Robust",
		PREPOSITIONAL = "автомате прохладительных напитков Robust",
	)
