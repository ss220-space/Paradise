/obj/structure/closet/secure_closet/cabinet/bar
	name = "booze cabinet"
	req_access = list(ACCESS_BAR)

/obj/structure/closet/secure_closet/cabinet/bar/get_ru_names()
	if(initial(name) != /obj/structure/closet/secure_closet/cabinet/bar::name)
		return alist()
	return alist(
		NOMINATIVE = "шкаф для спиртного",
		GENITIVE = "шкафа для спиртного",
		DATIVE = "шкафу для спиртного",
		ACCUSATIVE = "шкаф для спиртного",
		INSTRUMENTAL = "шкафом для спиртного",
		PREPOSITIONAL = "шкафе для спиртного",
	)

/obj/structure/closet/secure_closet/cabinet/bar/populate_contents()
	for(var/pivo = 1 to 10)
		new /obj/item/reagent_containers/cup/soda_cans/beer(src)
