/obj/item/clothing/gloves/boxing/green
	icon_state = "boxinggreen"
	item_state = "boxinggreen"

/obj/item/clothing/gloves/boxing/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/boxing/green::name)
		return ..()
	return alist(
		NOMINATIVE = "зелёные боксёрские перчатки",
		GENITIVE = "зелёных боксёрских перчаток",
		DATIVE = "зелёным боксёрским перчаткам",
		ACCUSATIVE = "зелёные боксёрские перчатки",
		INSTRUMENTAL = "зелёными боксёрскими перчатками",
		PREPOSITIONAL = "зелёных боксёрских перчатках",
	)

/obj/item/clothing/gloves/boxing/blue
	icon_state = "boxingblue"
	item_state = "boxingblue"

/obj/item/clothing/gloves/boxing/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/boxing/blue::name)
		return ..()
	return alist(
		NOMINATIVE = "синие боксёрские перчатки",
		GENITIVE = "синих боксёрских перчаток",
		DATIVE = "синим боксёрским перчаткам",
		ACCUSATIVE = "синие боксёрские перчатки",
		INSTRUMENTAL = "синими боксёрскими перчатками",
		PREPOSITIONAL = "синих боксёрских перчатках",
	)

/obj/item/clothing/gloves/boxing/yellow
	icon_state = "boxingyellow"
	item_state = "boxingyellow"

/obj/item/clothing/gloves/boxing/yellow/get_ru_names()
	if(initial(name) != /obj/item/clothing/gloves/boxing/yellow::name)
		return ..()
	return alist(
		NOMINATIVE = "жёлтые боксёрские перчатки",
		GENITIVE = "жёлтых боксёрских перчаток",
		DATIVE = "жёлтым боксёрским перчаткам",
		ACCUSATIVE = "жёлтые боксёрские перчатки",
		INSTRUMENTAL = "жёлтыми боксёрскими перчатками",
		PREPOSITIONAL = "жёлтых боксёрских перчатках",
	)
