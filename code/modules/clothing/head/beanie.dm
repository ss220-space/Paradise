
//BeanieStation13 Redux

//Plus a bobble hat, lets be inclusive!!

/obj/item/clothing/head/beanie //Default is white, this is meant to be seen
	name = "white beanie"
	gender = FEMALE
	desc = "Стильная тёплая вязаная шапка для любителей моды и тех, кто не переносит холода."
	icon_state = "beanie" //Default white
	item_color = "beanie"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/beanie/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie::name)
		return alist()
	return alist(
		NOMINATIVE = "белая шапка",
		GENITIVE = "белой шапки",
		DATIVE = "белой шапке",
		ACCUSATIVE = "белую шапку",
		INSTRUMENTAL = "белой шапкой",
		PREPOSITIONAL = "белой шапке",
	)

/obj/item/clothing/head/beanie/black
	name = "black beanie"
	color = "#4A4A4B" //Grey but it looks black

/obj/item/clothing/head/beanie/black/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/black::name)
		return alist()
	return alist(
		NOMINATIVE = "чёрная шапка",
		GENITIVE = "чёрной шапки",
		DATIVE = "чёрной шапке",
		ACCUSATIVE = "чёрную шапку",
		INSTRUMENTAL = "чёрной шапкой",
		PREPOSITIONAL = "чёрной шапке",
	)

/obj/item/clothing/head/beanie/red
	name = "red beanie"
	color = "#D91414" //Red

/obj/item/clothing/head/beanie/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/red::name)
		return alist()
	return alist(
		NOMINATIVE = "красная шапка",
		GENITIVE = "красной шапки",
		DATIVE = "красной шапке",
		ACCUSATIVE = "красную шапку",
		INSTRUMENTAL = "красной шапкой",
		PREPOSITIONAL = "красной шапке",
	)

/obj/item/clothing/head/beanie/green
	name = "green beanie"
	color = "#5C9E54" //Green

/obj/item/clothing/head/beanie/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/green::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёная шапка",
		GENITIVE = "зелёной шапки",
		DATIVE = "зелёной шапке",
		ACCUSATIVE = "зелёную шапку",
		INSTRUMENTAL = "зелёной шапкой",
		PREPOSITIONAL = "зелёной шапке",
	)

/obj/item/clothing/head/beanie/darkblue
	name = "dark blue beanie"
	color = "#1E85BC" //Blue

/obj/item/clothing/head/beanie/darkblue/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/darkblue::name)
		return alist()
	return alist(
		NOMINATIVE = "тёмно-синяя шапка",
		GENITIVE = "тёмно-синей шапки",
		DATIVE = "тёмно-синей шапке",
		ACCUSATIVE = "тёмно-синюю шапку",
		INSTRUMENTAL = "тёмно-синей шапкой",
		PREPOSITIONAL = "тёмно-синей шапке",
	)

/obj/item/clothing/head/beanie/purple
	name = "purple beanie"
	color = "#9557C5" //purple

/obj/item/clothing/head/beanie/purple/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/purple::name)
		return alist()
	return alist(
		NOMINATIVE = "фиолетовая шапка",
		GENITIVE = "фиолетовой шапки",
		DATIVE = "фиолетовой шапке",
		ACCUSATIVE = "фиолетовую шапку",
		INSTRUMENTAL = "фиолетовой шапкой",
		PREPOSITIONAL = "фиолетовой шапке",
	)

/obj/item/clothing/head/beanie/yellow
	name = "yellow beanie"
	color = "#E0C14F" //Yellow

/obj/item/clothing/head/beanie/yellow/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/yellow::name)
		return alist()
	return alist(
		NOMINATIVE = "жёлтая шапка",
		GENITIVE = "жёлтой шапки",
		DATIVE = "жёлтой шапке",
		ACCUSATIVE = "жёлтую шапку",
		INSTRUMENTAL = "жёлтой шапкой",
		PREPOSITIONAL = "жёлтой шапке",
	)

/obj/item/clothing/head/beanie/orange
	name = "orange beanie"
	color = "#C67A4B" //orange

/obj/item/clothing/head/beanie/orange/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/orange::name)
		return alist()
	return alist(
		NOMINATIVE = "оранжевая шапка",
		GENITIVE = "оранжевой шапки",
		DATIVE = "оранжевой шапке",
		ACCUSATIVE = "оранжевую шапку",
		INSTRUMENTAL = "оранжевой шапкой",
		PREPOSITIONAL = "оранжевой шапке",
	)

/obj/item/clothing/head/beanie/cyan
	name = "cyan beanie"
	color = "#54A3CE" //Cyan (Or close to it)

/obj/item/clothing/head/beanie/cyan/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/cyan::name)
		return alist()
	return alist(
		NOMINATIVE = "голубая шапка",
		GENITIVE = "голубой шапки",
		DATIVE = "голубой шапке",
		ACCUSATIVE = "голубую шапку",
		INSTRUMENTAL = "голубой шапкой",
		PREPOSITIONAL = "голубой шапке",
	)

//Striped Beanies have unique sprites

/obj/item/clothing/head/beanie/christmas
	name = "christmas beanie"
	icon_state = "beaniechristmas"
	item_color = "beaniechristmas"

/obj/item/clothing/head/beanie/christmas/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/christmas::name)
		return alist()
	return alist(
		NOMINATIVE = "рождественская шапка",
		GENITIVE = "рождественской шапки",
		DATIVE = "рождественской шапке",
		ACCUSATIVE = "рождественскую шапку",
		INSTRUMENTAL = "рождественской шапкой",
		PREPOSITIONAL = "рождественской шапке",
	)

/obj/item/clothing/head/beanie/striped
	name = "striped beanie"
	icon_state = "beaniestriped"
	item_color = "beaniestriped"

/obj/item/clothing/head/beanie/striped/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/striped::name)
		return alist()
	return alist(
		NOMINATIVE = "полосатая шапка",
		GENITIVE = "полосатой шапки",
		DATIVE = "полосатой шапке",
		ACCUSATIVE = "полосатую шапку",
		INSTRUMENTAL = "полосатой шапкой",
		PREPOSITIONAL = "полосатой шапке",
	)

/obj/item/clothing/head/beanie/stripedred
	name = "red striped beanie"
	icon_state = "beaniestripedred"
	item_color = "beaniestripedred"

/obj/item/clothing/head/beanie/stripedred/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/stripedred::name)
		return alist()
	return alist(
		NOMINATIVE = "красная полосатая шапка",
		GENITIVE = "красной полосатой шапки",
		DATIVE = "красной полосатой шапке",
		ACCUSATIVE = "красную полосатую шапку",
		INSTRUMENTAL = "красной полосатой шапкой",
		PREPOSITIONAL = "красной полосатой шапке",
	)

/obj/item/clothing/head/beanie/stripedblue
	name = "blue striped beanie"
	icon_state = "beaniestripedblue"
	item_color = "beaniestripedblue"

/obj/item/clothing/head/beanie/stripedblue/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/stripedblue::name)
		return alist()
	return alist(
		NOMINATIVE = "синяя полосатая шапка",
		GENITIVE = "синей полосатой шапки",
		DATIVE = "синей полосатой шапке",
		ACCUSATIVE = "синюю полосатую шапку",
		INSTRUMENTAL = "синей полосатой шапкой",
		PREPOSITIONAL = "синей полосатой шапке",
	)

/obj/item/clothing/head/beanie/stripedgreen
	name = "green striped beanie"
	icon_state = "beaniestripedgreen"
	item_color = "beaniestripedgreen"

/obj/item/clothing/head/beanie/stripedgreen/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/stripedgreen::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёная полосатая шапка",
		GENITIVE = "зелёной полосатой шапки",
		DATIVE = "зелёной полосатой шапке",
		ACCUSATIVE = "зелёную полосатую шапку",
		INSTRUMENTAL = "зелёной полосатой шапкой",
		PREPOSITIONAL = "зелёной полосатой шапке",
	)

/obj/item/clothing/head/beanie/durathread
	name = "durathread beanie"
	desc = "Шапка из дюраткани: прочные волокна обеспечивают владельцу некоторую защиту."
	icon_state = "beaniedurathread"
	item_color = null
	armor = list(MELEE = 15, BULLET = 5, LASER = 15, ENERGY = 5, BOMB = 10, BIO = 0, FIRE = 30, ACID = 5)

/obj/item/clothing/head/beanie/durathread/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/durathread::name)
		return alist()
	return alist(
		NOMINATIVE = "шапка из дюраткани",
		GENITIVE = "шапки из дюраткани",
		DATIVE = "шапке из дюраткани",
		ACCUSATIVE = "шапку из дюраткани",
		INSTRUMENTAL = "шапкой из дюраткани",
		PREPOSITIONAL = "шапке из дюраткани",
	)

/obj/item/clothing/head/beanie/waldo
	name = "red striped bobble hat"
	desc = "В кругосветном путешествии пригодится защита от холода."
	icon_state = "waldo_hat"
	item_color = "waldo_hat"

/obj/item/clothing/head/beanie/waldo/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/waldo::name)
		return alist()
	return alist(
		NOMINATIVE = "красная полосатая шапка с помпоном",
		GENITIVE = "красной полосатой шапки с помпоном",
		DATIVE = "красной полосатой шапке с помпоном",
		ACCUSATIVE = "красную полосатую шапку с помпоном",
		INSTRUMENTAL = "красной полосатой шапкой с помпоном",
		PREPOSITIONAL = "красной полосатой шапке с помпоном",
	)

/obj/item/clothing/head/beanie/rasta
	name = "rastacap"
	gender = MALE
	desc = "Отлично подходит для того, чтобы спрятать дреды."
	icon_state = "beanierasta"
	item_color = "beanierasta"

/obj/item/clothing/head/beanie/rasta/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/beanie/rasta::name)
		return alist()
	return alist(
		NOMINATIVE = "растаманский берет",
		GENITIVE = "растаманского берета",
		DATIVE = "растаманскому берету",
		ACCUSATIVE = "растаманский берет",
		INSTRUMENTAL = "растаманским беретом",
		PREPOSITIONAL = "растаманском берете",
	)
