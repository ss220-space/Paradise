//Let's keep clothing sorting clean. This is for all the oldstation clothes.

/obj/item/clothing/under/retro/security
	desc = "Устаревший корпоративный комбинезон службы безопасности. Прочная ткань? Отсутствует. \"Нанотрейзен\" снова сэкономила."
	name = "retro security officer's uniform"
	gender = FEMALE
	icon_state = "retro_sec"
	item_state = "retro_sec"
	item_color = "retro_sec"
	displays_id = 0

/obj/item/clothing/under/retro/security/get_ru_names()
	return alist(
		NOMINATIVE = "ретро-униформа офицера СБ",
		GENITIVE = "ретро-униформы офицера СБ",
		DATIVE = "ретро-униформе офицера СБ",
		ACCUSATIVE = "ретро-униформу офицера СБ",
		INSTRUMENTAL = "ретро-униформой офицера СБ",
		PREPOSITIONAL = "ретро-униформе офицера СБ",
	)

/obj/item/clothing/under/retro/medical
	desc = "Некогда биозащитная медицинская форма. Светоотражающие полосы поблёкли и больше не отражают свет."
	name = "retro medical officer's uniform"
	gender = FEMALE
	icon_state = "retro_med"
	item_state = "retro_med"
	item_color = "retro_med"
	displays_id = 0

/// Preserves distinct mapped medical uniform names unless instance forms are supplied.
/obj/item/clothing/under/retro/medical/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/under/retro/medical/get_ru_names()
	return alist(
		NOMINATIVE = "ретро-униформа медика",
		GENITIVE = "ретро-униформы медика",
		DATIVE = "ретро-униформе медика",
		ACCUSATIVE = "ретро-униформу медика",
		INSTRUMENTAL = "ретро-униформой медика",
		PREPOSITIONAL = "ретро-униформе медика",
	)

/obj/item/clothing/under/retro/engineering
	desc = "Выцветший грязный инженерный комбинезон. Весь в масле, пыли и грязи."
	name = "retro engineering uniform"
	gender = FEMALE
	icon_state = "retro_eng"
	item_state = "retro_eng"
	item_color = "retro_eng"
	displays_id = 0

/// Old station maps use this type for the miners’ uniform.
/obj/item/clothing/under/retro/engineering/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/under/retro/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "ретро-униформа инженера",
		GENITIVE = "ретро-униформы инженера",
		DATIVE = "ретро-униформе инженера",
		ACCUSATIVE = "ретро-униформу инженера",
		INSTRUMENTAL = "ретро-униформой инженера",
		PREPOSITIONAL = "ретро-униформе инженера",
	)

/obj/item/clothing/under/retro/science
	desc = "Выцветшая рубашка поло и белые брюки. Какой нелепый галстук."
	name = "retro science officer's uniform"
	gender = FEMALE
	icon_state = "retro_sci"
	item_state = "retro_sci"
	item_color = "retro_sci"
	displays_id = 0

/obj/item/clothing/under/retro/science/get_ru_names()
	return alist(
		NOMINATIVE = "ретро-униформа учёного",
		GENITIVE = "ретро-униформы учёного",
		DATIVE = "ретро-униформе учёного",
		ACCUSATIVE = "ретро-униформу учёного",
		INSTRUMENTAL = "ретро-униформой учёного",
		PREPOSITIONAL = "ретро-униформе учёного",
	)
