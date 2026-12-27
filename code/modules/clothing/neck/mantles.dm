//Mantles!

/obj/item/clothing/neck/mantle
	name = "mantle"
	gender = FEMALE
	desc = "Тяжёлая стёганая мантия — чтобы плечам было тепло и выглядели стильно."
	icon_state = "mantle"
	body_parts_covered = UPPER_TORSO | ARMS
	cold_protection = UPPER_TORSO | ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT

/obj/item/clothing/neck/mantle/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия",
		GENITIVE = "мантии",
		DATIVE = "мантии",
		ACCUSATIVE = "мантию",
		INSTRUMENTAL = "мантией",
		PREPOSITIONAL = "мантии",
	)

/obj/item/clothing/neck/mantle/regal
	name = "regal shawl"
	desc = "Роскошная накидка для знати, изготовленная из качественных материалов."
	icon_state = "regal_mantle"

/obj/item/clothing/neck/mantle/regal/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/regal::name)
		return ..()
	return alist(
		NOMINATIVE = "царственная накидка",
		GENITIVE = "царственной накидки",
		DATIVE = "царственной накидке",
		ACCUSATIVE = "царственную накидку",
		INSTRUMENTAL = "царственной накидкой",
		PREPOSITIONAL = "царственной накидке",
	)

/obj/item/clothing/neck/mantle/old
	name = "old scarf"
	gender = MALE
	desc = "Потрёпанный и выцветший шарф. Слегка пахнет сигарами."
	icon_state = "old_mantle"

/obj/item/clothing/neck/mantle/old/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/old::name)
		return ..()
	return alist(
		NOMINATIVE = "старый шарф",
		GENITIVE = "старого шарфа",
		DATIVE = "старому шарфу",
		ACCUSATIVE = "старый шарф",
		INSTRUMENTAL = "старым шарфом",
		PREPOSITIONAL = "старом шарфе",
	)

/obj/item/clothing/neck/mantle/cowboy
	name = "old wrappings"
	gender = PLURAL
	desc = "Сшитые куски одежды, поверх которых намотаны бинты."
	icon_state = "cowboy_mantle"

/obj/item/clothing/neck/mantle/cowboy/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/cowboy::name)
		return ..()
	return alist(
		NOMINATIVE = "старые обмотки",
		GENITIVE = "старых обмоток",
		DATIVE = "старым обмоткам",
		ACCUSATIVE = "старые обмотки",
		INSTRUMENTAL = "старыми обмотками",
		PREPOSITIONAL = "старых обмотках",
	)

/obj/item/clothing/neck/mantle/scarf
	name = "black scarf"
	gender = MALE
	desc = "Чёрный тканевый шарф."
	icon_state = "blackscarf"

/obj/item/clothing/neck/mantle/scarf/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/scarf::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрный шарф",
		GENITIVE = "чёрного шарфа",
		DATIVE = "чёрному шарфу",
		ACCUSATIVE = "чёрный шарф",
		INSTRUMENTAL = "чёрным шарфом",
		PREPOSITIONAL = "чёрном шарфе",
	)

/obj/item/clothing/neck/mantle/scarf/blue
	name = "blue scarf"
	desc = "Синий тканевый шарф."
	icon_state = "bluescarf"

/obj/item/clothing/neck/mantle/scarf/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/scarf/blue::name)
		return ..()
	return alist(
		NOMINATIVE = "синий шарф",
		GENITIVE = "синего шарфа",
		DATIVE = "синему шарфу",
		ACCUSATIVE = "синий шарф",
		INSTRUMENTAL = "синим шарфом",
		PREPOSITIONAL = "синем шарфе",
	)

/obj/item/clothing/neck/mantle/scarf/red
	name = "red scarf"
	desc = "Красный тканевый шарф."
	icon_state = "redscarf"

/obj/item/clothing/neck/mantle/scarf/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/scarf/red::name)
		return ..()
	return alist(
		NOMINATIVE = "красный шарф",
		GENITIVE = "красного шарфа",
		DATIVE = "красному шарфу",
		ACCUSATIVE = "красный шарф",
		INSTRUMENTAL = "красным шарфом",
		PREPOSITIONAL = "красном шарфе",
	)

/obj/item/clothing/neck/mantle/scarf/yellow
	name = "yellow scarf"
	desc = "Жёлтый тканевый шарф."
	icon_state = "yellowscarf"

/obj/item/clothing/neck/mantle/scarf/yellow/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/scarf/yellow::name)
		return ..()
	return alist(
		NOMINATIVE = "жёлтый шарф",
		GENITIVE = "жёлтого шарфа",
		DATIVE = "жёлтому шарфу",
		ACCUSATIVE = "жёлтый шарф",
		INSTRUMENTAL = "жёлтым шарфом",
		PREPOSITIONAL = "жёлтом шарфе",
	)

/obj/item/clothing/neck/mantle/scarf/style
	name = "stylish scarf"
	desc = "Стильный шарф. На нём видны инициалы L.C."
	item_state = "ninja_scarf"
	icon_state = "ninja_scarf"

/obj/item/clothing/neck/mantle/scarf/style/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/scarf/style::name)
		return ..()
	return alist(
		NOMINATIVE = "стильный шарф",
		GENITIVE = "стильного шарфа",
		DATIVE = "стильному шарфу",
		ACCUSATIVE = "стильный шарф",
		INSTRUMENTAL = "стильным шарфом",
		PREPOSITIONAL = "стильном шарфе",
	)

//Mantles of the heads

/obj/item/clothing/neck/mantle/captain
	name = "captain's mantle"
	desc = "Модная вещь для правящей элиты. Согревает плечи со вкусом."
	icon_state = "capmantle"

/obj/item/clothing/neck/mantle/captain/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/captain::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия капитана",
		GENITIVE = "мантии капитана",
		DATIVE = "мантии капитана",
		ACCUSATIVE = "мантию капитана",
		INSTRUMENTAL = "мантией капитана",
		PREPOSITIONAL = "мантии капитана",
	)

/obj/item/clothing/neck/mantle/chief_engineer
	name = "chief engineer's mantle"
	desc = "Элегантная мантия главного инженера, внушающая уважение."
	icon_state = "cemantle"

/obj/item/clothing/neck/mantle/chief_engineer/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/chief_engineer::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия главного инженера",
		GENITIVE = "мантии главного инженера",
		DATIVE = "мантии главного инженера",
		ACCUSATIVE = "мантию главного инженера",
		INSTRUMENTAL = "мантией главного инженера",
		PREPOSITIONAL = "мантии главного инженера",
	)

/obj/item/clothing/neck/mantle/chief_medical_officer
	name = "chief medical officer's mantle"
	desc = "Чистая, хорошо впитывающая влагу накидка главного врача."
	icon_state = "cmomantle"

/obj/item/clothing/neck/mantle/chief_medical_officer/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/chief_medical_officer::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия главного врача",
		GENITIVE = "мантии главного врача",
		DATIVE = "мантии главного врача",
		ACCUSATIVE = "мантию главного врача",
		INSTRUMENTAL = "мантией главного врача",
		PREPOSITIONAL = "мантии главного врача",
	)

/obj/item/clothing/neck/mantle/head_of_security
	name = "head of security's mantle"
	desc = "Мантия главы службы безопасности. Осмелитесь ли Вы примерить её?"
	icon_state = "hosmantle"

/obj/item/clothing/neck/mantle/head_of_security/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/head_of_security::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия главы службы безопасности",
		GENITIVE = "мантии главы службы безопасности",
		DATIVE = "мантии главы службы безопасности",
		ACCUSATIVE = "мантию главы службы безопасности",
		INSTRUMENTAL = "мантией главы службы безопасности",
		PREPOSITIONAL = "мантии главы службы безопасности",
	)

/obj/item/clothing/neck/mantle/head_of_personnel
	name = "head of personnel's mantle"
	desc = "Мантия главы персонала. За ней очень хорошо ухаживают."
	icon_state = "hopmantle"

/obj/item/clothing/neck/mantle/head_of_personnel/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/head_of_personnel::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия главы персонала",
		GENITIVE = "мантии главы персонала",
		DATIVE = "мантии главы персонала",
		ACCUSATIVE = "мантию главы персонала",
		INSTRUMENTAL = "мантией главы персонала",
		PREPOSITIONAL = "мантии главы персонала",
	)

//Research Director
/obj/item/clothing/neck/mantle/research_director
	name = "research director's mantle"
	desc = "Твидовая мантия директора исследований. Пахнет наукой."
	icon_state = "rdmantle"

/obj/item/clothing/neck/mantle/research_director/get_ru_names()
	if(initial(name) != /obj/item/clothing/neck/mantle/research_director::name)
		return ..()
	return alist(
		NOMINATIVE = "мантия директора исследований",
		GENITIVE = "мантии директора исследований",
		DATIVE = "мантии директора исследований",
		ACCUSATIVE = "мантию директора исследований",
		INSTRUMENTAL = "мантией директора исследований",
		PREPOSITIONAL = "мантии директора исследований",
	)

/obj/item/clothing/neck/mantle/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)

