/obj/item/clothing/under/shorts
	name = "athletic shorts"
	desc = "95% полиэстера и 5% спандекса!"
	gender = PLURAL
	body_parts_covered = LOWER_TORSO
	displays_id = 0

/obj/item/clothing/under/shorts/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/shorts::name)
		return ..()
	return alist(
		NOMINATIVE = "спортивные шорты",
		GENITIVE = "спортивных шорт",
		DATIVE = "спортивным шортам",
		ACCUSATIVE = "спортивные шорты",
		INSTRUMENTAL = "спортивными шортами",
		PREPOSITIONAL = "спортивных шортах",
	)

/obj/item/clothing/under/shorts/red
	name = "red athletic shorts"
	icon_state = "redshorts"
	item_color = "redshorts"

/obj/item/clothing/under/shorts/red/get_ru_names()
	return alist(
		NOMINATIVE = "красные шорты",
		GENITIVE = "красных шорт",
		DATIVE = "красным шортам",
		ACCUSATIVE = "красные шорты",
		INSTRUMENTAL = "красными шортами",
		PREPOSITIONAL = "красных шортах",
	)

/obj/item/clothing/under/shorts/green
	name = "green athletic shorts"
	icon_state = "greenshorts"
	item_color = "greenshorts"

/obj/item/clothing/under/shorts/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёные шорты",
		GENITIVE = "зелёных шорт",
		DATIVE = "зелёным шортам",
		ACCUSATIVE = "зелёные шорты",
		INSTRUMENTAL = "зелёными шортами",
		PREPOSITIONAL = "зелёных шортах",
	)

/obj/item/clothing/under/shorts/blue
	name = "blue athletic shorts"
	icon_state = "blueshorts"
	item_color = "blueshorts"

/obj/item/clothing/under/shorts/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синие шорты",
		GENITIVE = "синих шорт",
		DATIVE = "синим шортам",
		ACCUSATIVE = "синие шорты",
		INSTRUMENTAL = "синими шортами",
		PREPOSITIONAL = "синих шортах",
	)

/obj/item/clothing/under/shorts/black
	name = "black athletic shorts"
	icon_state = "blackshorts"
	item_color = "blackshorts"

/obj/item/clothing/under/shorts/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрные шорты",
		GENITIVE = "чёрных шорт",
		DATIVE = "чёрным шортам",
		ACCUSATIVE = "чёрные шорты",
		INSTRUMENTAL = "чёрными шортами",
		PREPOSITIONAL = "чёрных шортах",
	)

/obj/item/clothing/under/shorts/grey
	name = "grey athletic shorts"
	icon_state = "greyshorts"
	item_color = "greyshorts"

/obj/item/clothing/under/shorts/grey/get_ru_names()
	return alist(
		NOMINATIVE = "серые шорты",
		GENITIVE = "серых шорт",
		DATIVE = "серым шортам",
		ACCUSATIVE = "серые шорты",
		INSTRUMENTAL = "серыми шортами",
		PREPOSITIONAL = "серых шортах",
	)
