/*
 * Contains:
 *		Security
 *		Detective
 *		Head of Security
 */

/*
 * Security
 */
/obj/item/clothing/under/rank/warden
	desc = "Комбинезон изготовлен из более прочной ткани, чем обычная форма. На плечах имеется надпись \"Warden\"."
	name = "warden's jumpsuit"
	icon_state = "warden"
	item_state = "r_suit"
	item_color = "warden"
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 30, ACID = 30)
	strip_delay = 50

/obj/item/clothing/under/rank/warden/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/warden::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон смотрителя",
		GENITIVE = "комбинезона смотрителя",
		DATIVE = "комбинезону смотрителя",
		ACCUSATIVE = "комбинезон смотрителя",
		INSTRUMENTAL = "комбинезоном смотрителя",
		PREPOSITIONAL = "комбинезоне смотрителя",
	)

/obj/item/clothing/under/rank/warden/skirt
	desc = "Комбинезон-юбка смотрителя из более прочной ткани. На плечах имеется надпись \"Warden\"."
	name = "warden's jumpskirt"
	icon_state = "wardenf"
	item_color = "wardenf"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/rank/warden/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка смотрителя",
		GENITIVE = "комбинезона-юбки смотрителя",
		DATIVE = "комбинезону-юбке смотрителя",
		ACCUSATIVE = "комбинезон-юбку смотрителя",
		INSTRUMENTAL = "комбинезоном-юбкой смотрителя",
		PREPOSITIONAL = "комбинезоне-юбке смотрителя",
	)

/obj/item/clothing/under/rank/security
	name = "security officer's jumpsuit"
	desc = "Форма изготовлена из более прочного материала, чем обычные комбинезоны, и обеспечивает дополнительную защиту."
	icon_state = "security"
	item_state = "r_suit"
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 30, ACID = 30)
	strip_delay = 50

/obj/item/clothing/under/rank/security/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/security::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон офицера СБ",
		GENITIVE = "комбинезона офицера СБ",
		DATIVE = "комбинезону офицера СБ",
		ACCUSATIVE = "комбинезон офицера СБ",
		INSTRUMENTAL = "комбинезоном офицера СБ",
		PREPOSITIONAL = "комбинезоне офицера СБ",
	)

/obj/item/clothing/under/rank/security/sensor
	sensor_mode = SENSOR_COORDS
	random_sensor = FALSE

/obj/item/clothing/under/rank/security/cadet
	name = "security cadet jumpsuit"
	icon_state = "cadet"
	item_color = "cadet"

/obj/item/clothing/under/rank/security/cadet/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/security/cadet::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон кадета СБ",
		GENITIVE = "комбинезона кадета СБ",
		DATIVE = "комбинезону кадета СБ",
		ACCUSATIVE = "комбинезон кадета СБ",
		INSTRUMENTAL = "комбинезоном кадета СБ",
		PREPOSITIONAL = "комбинезоне кадета СБ",
	)

/obj/item/clothing/under/rank/security/cadet/skirt
	name = "security cadet jumpskirt"
	icon_state = "cadetf"
	item_color = "cadetf"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/under/rank/security/cadet/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка кадета СБ",
		GENITIVE = "комбинезона-юбки кадета СБ",
		DATIVE = "комбинезону-юбке кадета СБ",
		ACCUSATIVE = "комбинезон-юбку кадета СБ",
		INSTRUMENTAL = "комбинезоном-юбкой кадета СБ",
		PREPOSITIONAL = "комбинезоне-юбке кадета СБ",
	)

/obj/item/clothing/under/rank/security/cadet/assistant
	name = "security assistant jumpsuit"
	icon_state = "sec_ass"
	item_color = "sec_ass"

/obj/item/clothing/under/rank/security/cadet/assistant/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/security/cadet/assistant::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон помощника офицера СБ",
		GENITIVE = "комбинезона помощника офицера СБ",
		DATIVE = "комбинезону помощника офицера СБ",
		ACCUSATIVE = "комбинезон помощника офицера СБ",
		INSTRUMENTAL = "комбинезоном помощника офицера СБ",
		PREPOSITIONAL = "комбинезоне помощника офицера СБ",
	)

/obj/item/clothing/under/rank/security/cadet/assistant/skirt
	name = "security assistant jumpskirt"
	icon_state = "sec_ass_f"
	item_color = "sec_ass_f"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/under/rank/security/cadet/assistant/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка помощника офицера СБ",
		GENITIVE = "комбинезона-юбки помощника офицера СБ",
		DATIVE = "комбинезону-юбке помощника офицера СБ",
		ACCUSATIVE = "комбинезон-юбку помощника офицера СБ",
		INSTRUMENTAL = "комбинезоном-юбкой помощника офицера СБ",
		PREPOSITIONAL = "комбинезоне-юбке помощника офицера СБ",
	)

/obj/item/clothing/under/rank/security/skirt
	name = "security officer's jumpskirt"
	desc = "Комбинезон-юбка офицера службы безопасности. Изготовлен из более прочного материала, чем стандартная форма."
	icon_state = "securityf"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/rank/security/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка офицера СБ",
		GENITIVE = "комбинезона-юбки офицера СБ",
		DATIVE = "комбинезону-юбке офицера СБ",
		ACCUSATIVE = "комбинезон-юбку офицера СБ",
		INSTRUMENTAL = "комбинезоном-юбкой офицера СБ",
		PREPOSITIONAL = "комбинезоне-юбке офицера СБ",
	)

/obj/item/clothing/under/rank/dispatch
	name = "dispatcher's uniform"
	gender = FEMALE
	desc = "Рубашка и брюки цвета хаки с нашивкой службы безопасности."
	icon_state = "dispatch"
	item_state = "dispatch"
	item_color = "dispatch"
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 30, ACID = 30)

/obj/item/clothing/under/rank/dispatch/get_ru_names()
	return alist(
		NOMINATIVE = "униформа диспетчера СБ",
		GENITIVE = "униформы диспетчера СБ",
		DATIVE = "униформе диспетчера СБ",
		ACCUSATIVE = "униформу диспетчера СБ",
		INSTRUMENTAL = "униформой диспетчера СБ",
		PREPOSITIONAL = "униформе диспетчера СБ",
	)

/obj/item/clothing/under/rank/security2
	name = "alternative security officer's uniform"
	gender = FEMALE
	desc = "Форма из более прочной ткани, обеспечивающей дополнительную защиту."
	icon_state = "redshirt2"
	item_state = "redshirt2"
	item_color = "redshirt2"
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 30, ACID = 30)

/obj/item/clothing/under/rank/security2/get_ru_names()
	return alist(
		NOMINATIVE = "альтернативная униформа офицера СБ",
		GENITIVE = "альтернативной униформы офицера СБ",
		DATIVE = "альтернативной униформе офицера СБ",
		ACCUSATIVE = "альтернативную униформу офицера СБ",
		INSTRUMENTAL = "альтернативной униформой офицера СБ",
		PREPOSITIONAL = "альтернативной униформе офицера СБ",
	)

/obj/item/clothing/under/rank/security/corp
	name = "corporative security officer's uniform"
	gender = FEMALE
	icon_state = "sec_corporate"
	item_state = "sec_corporate"
	item_color = "sec_corporate"

/obj/item/clothing/under/rank/security/corp/get_ru_names()
	return alist(
		NOMINATIVE = "корпоративная униформа офицера СБ",
		GENITIVE = "корпоративной униформы офицера СБ",
		DATIVE = "корпоративной униформе офицера СБ",
		ACCUSATIVE = "корпоративную униформу офицера СБ",
		INSTRUMENTAL = "корпоративной униформой офицера СБ",
		PREPOSITIONAL = "корпоративной униформе офицера СБ",
	)

/obj/item/clothing/under/rank/warden/corp
	icon_state = "warden_corporate"
	item_state = "warden_corporate"
	item_color = "warden_corporate"

/*
 * Detective
 */
/obj/item/clothing/under/det
	name = "hard-worn suit"
	desc = "Тот, кто носит этот костюм, явно настроен серьёзно."
	icon_state = "detective"
	item_state = "det"
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 30, ACID = 30)
	strip_delay = 50

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/det/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/det::name)
		return ..()
	return alist(
		NOMINATIVE = "потёртый костюм детектива",
		GENITIVE = "потёртого костюма детектива",
		DATIVE = "потёртому костюму детектива",
		ACCUSATIVE = "потёртый костюм детектива",
		INSTRUMENTAL = "потёртым костюмом детектива",
		PREPOSITIONAL = "потёртом костюме детектива",
	)

/obj/item/clothing/under/det/skirt
	name = "hard-worn skirt"
	gender = FEMALE
	icon_state = "detective_skirt"
	item_color = "detective_skirt"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/det/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "потёртая форма детектива с юбкой",
		GENITIVE = "потёртой формы детектива с юбкой",
		DATIVE = "потёртой форме детектива с юбкой",
		ACCUSATIVE = "потёртую форму детектива с юбкой",
		INSTRUMENTAL = "потёртой формой детектива с юбкой",
		PREPOSITIONAL = "потёртой форме детектива с юбкой",
	)

/obj/item/clothing/under/det/noir
	name = "hard-worn black suit"
	desc = "Владелец этого костюма явно занимается сомнительными делами."
	icon_state = "noirdet"
	item_state = "noir"
	item_color = "noirdet"

/obj/item/clothing/under/det/noir/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/det/noir::name)
		return ..()
	return alist(
		NOMINATIVE = "потёртый чёрный костюм детектива",
		GENITIVE = "потёртого чёрного костюма детектива",
		DATIVE = "потёртому чёрному костюму детектива",
		ACCUSATIVE = "потёртый чёрный костюм детектива",
		INSTRUMENTAL = "потёртым чёрным костюмом детектива",
		PREPOSITIONAL = "потёртом чёрном костюме детектива",
	)

/obj/item/clothing/under/det/noir/skirt
	name = "hard-worn black skirt"
	gender = FEMALE
	icon_state = "noirdet_skirt"
	item_state = "noir_skirt"
	item_color = "noirdet_skirt"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
	)

/obj/item/clothing/under/det/noir/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "потёртая чёрная униформа детектива с юбкой",
		GENITIVE = "потёртой чёрной униформы детектива с юбкой",
		DATIVE = "потёртой чёрной униформе детектива с юбкой",
		ACCUSATIVE = "потёртую чёрную униформу детектива с юбкой",
		INSTRUMENTAL = "потёртой чёрной униформой детектива с юбкой",
		PREPOSITIONAL = "потёртой чёрной униформе детектива с юбкой",
	)

/obj/item/clothing/under/det/alt_a
	icon_state = "detective_suit_grey"

/obj/item/clothing/under/det/alt_a/skirt
	name = "hard-worn skirt"
	gender = FEMALE
	icon_state = "detective_skirt_grey"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/uniform.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/vulpkanin/uniform.dmi',
	)

/obj/item/clothing/under/det/alt_a/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "потёртая форма детектива с юбкой",
		GENITIVE = "потёртой формы детектива с юбкой",
		DATIVE = "потёртой форме детектива с юбкой",
		ACCUSATIVE = "потёртую форму детектива с юбкой",
		INSTRUMENTAL = "потёртой формой детектива с юбкой",
		PREPOSITIONAL = "потёртой форме детектива с юбкой",
	)

/obj/item/clothing/under/det/alt_b
	icon_state = "detective_suit_alt"
	item_color = "detective_suit_alt"

/*
 * Head of Security
 */
/obj/item/clothing/under/rank/head_of_security
	desc = "Комбинезон для тех немногих, кто достаточно предан своей работе, чтобы возглавить службу безопасности. Имеет дополнительное бронирование."
	name = "head of security's jumpsuit"
	icon_state = "hos"
	item_state = "r_suit"
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 50)
	strip_delay = 60

/obj/item/clothing/under/rank/head_of_security/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/head_of_security::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон главы службы безопасности",
		GENITIVE = "комбинезона главы службы безопасности",
		DATIVE = "комбинезону главы службы безопасности",
		ACCUSATIVE = "комбинезон главы службы безопасности",
		INSTRUMENTAL = "комбинезоном главы службы безопасности",
		PREPOSITIONAL = "комбинезоне главы службы безопасности",
	)

/obj/item/clothing/under/rank/head_of_security/skirt
	desc = "Стильный комбинезон-юбка главы службы безопасности. Имеет дополнительное бронирование."
	name = "head of security's jumpskirt"
	icon_state = "hosf"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/rank/head_of_security/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка главы службы безопасности",
		GENITIVE = "комбинезона-юбки главы службы безопасности",
		DATIVE = "комбинезону-юбке главы службы безопасности",
		ACCUSATIVE = "комбинезон-юбку главы службы безопасности",
		INSTRUMENTAL = "комбинезоном-юбкой главы службы безопасности",
		PREPOSITIONAL = "комбинезоне-юбке главы службы безопасности",
	)

/obj/item/clothing/under/rank/head_of_security/corp
	icon_state = "hos_corporate"
	item_state = "hos_corporate"
	item_color = "hos_corporate"

/obj/item/clothing/under/rank/head_of_security/alt
	icon_state = "hosalt"
	item_state = "hosalt"
	item_color = "hosalt"

/obj/item/clothing/under/rank/head_of_security/alt/skirt
	icon_state = "hosalt_skirt"
	item_state = "hosalt_skirt"
	item_color = "hosalt_skirt"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
	)

/obj/item/clothing/under/rank/head_of_security/alt/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка главы службы безопасности",
		GENITIVE = "комбинезона-юбки главы службы безопасности",
		DATIVE = "комбинезону-юбке главы службы безопасности",
		ACCUSATIVE = "комбинезон-юбку главы службы безопасности",
		INSTRUMENTAL = "комбинезоном-юбкой главы службы безопасности",
		PREPOSITIONAL = "комбинезоне-юбке главы службы безопасности",
	)

/obj/item/clothing/under/rank/head_of_security/paradef
	desc = "Стильный комбинезон-юбка главы службы безопасности с дополнительным бронированием. Предназначен для парадов."
	name = "head of security's parade jumpskirt"
	icon_state = "hos_parade_fem"
	item_state = "hos_parade_fem"
	item_color = "hos_parade_fem"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
	)

/obj/item/clothing/under/rank/head_of_security/paradef/get_ru_names()
	return alist(
		NOMINATIVE = "парадный комбинезон-юбка главы службы безопасности",
		GENITIVE = "парадного комбинезона-юбки главы службы безопасности",
		DATIVE = "парадному комбинезону-юбке главы службы безопасности",
		ACCUSATIVE = "парадный комбинезон-юбку главы службы безопасности",
		INSTRUMENTAL = "парадным комбинезоном-юбкой главы службы безопасности",
		PREPOSITIONAL = "парадном комбинезоне-юбке главы службы безопасности",
	)

//Jensen cosplay gear

/obj/item/clothing/under/rank/head_of_security/jensen
	desc = "Вы ведь не просили ничего настолько стильного."
	icon_state = "jensen"
	item_state = "jensen"
	item_color = "jensen"

//Paradise Station

/obj/item/clothing/suit/armor/hos/hosnavyjacket
	name = "head of security navy jacket"
	gender = FEMALE
	desc = "Тёмно-синяя защитная куртка главы службы безопасности."
	icon_state = "hosdnavyjacket"
	item_state = "hosdnavyjacket"

/obj/item/clothing/suit/armor/hos/hosnavyjacket/get_ru_names()
	return alist(
		NOMINATIVE = "тёмно-синяя куртка главы службы безопасности",
		GENITIVE = "тёмно-синей куртки главы службы безопасности",
		DATIVE = "тёмно-синей куртке главы службы безопасности",
		ACCUSATIVE = "тёмно-синюю куртку главы службы безопасности",
		INSTRUMENTAL = "тёмно-синей курткой главы службы безопасности",
		PREPOSITIONAL = "тёмно-синей куртке главы службы безопасности",
	)

/obj/item/clothing/suit/armor/hos/hosbluejacket
	name = "head of security blue jacket"
	gender = FEMALE
	desc = "Синяя защитная куртка главы службы безопасности."
	icon_state = "hosbluejacket"
	item_state = "hosbluejacket"

/obj/item/clothing/suit/armor/hos/hosbluejacket/get_ru_names()
	return alist(
		NOMINATIVE = "синяя куртка главы службы безопасности",
		GENITIVE = "синей куртки главы службы безопасности",
		DATIVE = "синей куртке главы службы безопасности",
		ACCUSATIVE = "синюю куртку главы службы безопасности",
		INSTRUMENTAL = "синей курткой главы службы безопасности",
		PREPOSITIONAL = "синей куртке главы службы безопасности",
	)

/obj/item/clothing/suit/armor/hos/officernavyjacket
	name = "officer's navy jacket"
	gender = FEMALE
	desc = "Тёмно-синяя защитная куртка офицера службы безопасности."
	icon_state = "officerdnavyjacket"
	item_state = "officerdnavyjacket"

/obj/item/clothing/suit/armor/hos/officernavyjacket/get_ru_names()
	return alist(
		NOMINATIVE = "тёмно-синяя куртка офицера СБ",
		GENITIVE = "тёмно-синей куртки офицера СБ",
		DATIVE = "тёмно-синей куртке офицера СБ",
		ACCUSATIVE = "тёмно-синюю куртку офицера СБ",
		INSTRUMENTAL = "тёмно-синей курткой офицера СБ",
		PREPOSITIONAL = "тёмно-синей куртке офицера СБ",
	)

/obj/item/clothing/suit/armor/hos/officerbluejacket
	name = "officer's blue jacket"
	gender = FEMALE
	desc = "Синяя защитная куртка офицера службы безопасности."
	icon_state = "officerbluejacket"
	item_state = "officerbluejacket"

/obj/item/clothing/suit/armor/hos/officerbluejacket/get_ru_names()
	return alist(
		NOMINATIVE = "синяя куртка офицера СБ",
		GENITIVE = "синей куртки офицера СБ",
		DATIVE = "синей куртке офицера СБ",
		ACCUSATIVE = "синюю куртку офицера СБ",
		INSTRUMENTAL = "синей курткой офицера СБ",
		PREPOSITIONAL = "синей куртке офицера СБ",
	)

//TG Station

/obj/item/clothing/under/rank/security/formal
	name = "security suit"
	desc = "Парадный костюм службы безопасности с пряжкой \"Нанотрейзен\"."
	icon_state = "security_formal"
	item_state = "gy_suit"
	item_color = "security_formal"

/obj/item/clothing/under/rank/security/formal/get_ru_names()
	return alist(
		NOMINATIVE = "парадный костюм офицера СБ",
		GENITIVE = "парадного костюма офицера СБ",
		DATIVE = "парадному костюму офицера СБ",
		ACCUSATIVE = "парадный костюм офицера СБ",
		INSTRUMENTAL = "парадным костюмом офицера СБ",
		PREPOSITIONAL = "парадном костюме офицера СБ",
	)

/obj/item/clothing/under/rank/warden/formal
	name = "warden's suit"
	desc = "Парадный костюм смотрителя с синими знаками отличия и вышитой на плечах надписью \"Warden\"."
	icon_state = "warden_formal"
	item_state = "gy_suit"
	item_color = "warden_formal"

/obj/item/clothing/under/rank/warden/formal/get_ru_names()
	return alist(
		NOMINATIVE = "парадный костюм смотрителя",
		GENITIVE = "парадного костюма смотрителя",
		DATIVE = "парадному костюму смотрителя",
		ACCUSATIVE = "парадный костюм смотрителя",
		INSTRUMENTAL = "парадным костюмом смотрителя",
		PREPOSITIONAL = "парадном костюме смотрителя",
	)

/obj/item/clothing/under/rank/head_of_security/formal
	name = "head of security's suit"
	desc = "Парадный костюм, украшенный знаками различия главы службы безопасности."
	icon_state = "hos_formal"
	item_state = "gy_suit"
	item_color = "hos_formal"

/obj/item/clothing/under/rank/head_of_security/formal/get_ru_names()
	return alist(
		NOMINATIVE = "парадный костюм главы службы безопасности",
		GENITIVE = "парадного костюма главы службы безопасности",
		DATIVE = "парадному костюму главы службы безопасности",
		ACCUSATIVE = "парадный костюм главы службы безопасности",
		INSTRUMENTAL = "парадным костюмом главы службы безопасности",
		PREPOSITIONAL = "парадном костюме главы службы безопасности",
	)

//Brig Physician
/obj/item/clothing/under/rank/security/brigphys
	desc = "Защитная форма бриг-медика сочетает функции медицинской и охранной униформы."
	name = "brig physician's jumpsuit"
	icon_state = "brig_phys"
	item_state = "brig_phys"
	item_color = "brig_phys"
	permeability_coefficient = 0.50
	armor = list(melee = 10, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, fire = 30, acid = 30)

/obj/item/clothing/under/rank/security/brigphys/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/security/brigphys::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон бриг-медика",
		GENITIVE = "комбинезона бриг-медика",
		DATIVE = "комбинезону бриг-медика",
		ACCUSATIVE = "комбинезон бриг-медика",
		INSTRUMENTAL = "комбинезоном бриг-медика",
		PREPOSITIONAL = "комбинезоне бриг-медика",
	)

/obj/item/clothing/under/rank/security/brigphys/skirt
	desc = "Комбинезон-юбка бриг-медика. Обеспечивает защиту медицинской и охранной формы."
	name = "brig physician's jumpskirt"
	icon_state = "brig_physf"
	item_state = "brig_physf"
	item_color = "brig_physf"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/uniform.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/uniform.dmi',
	)

/obj/item/clothing/under/rank/security/brigphys/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка бриг-медика",
		GENITIVE = "комбинезона-юбки бриг-медика",
		DATIVE = "комбинезону-юбке бриг-медика",
		ACCUSATIVE = "комбинезон-юбку бриг-медика",
		INSTRUMENTAL = "комбинезоном-юбкой бриг-медика",
		PREPOSITIONAL = "комбинезоне-юбке бриг-медика",
	)

/obj/item/clothing/under/rank/security/brigmedical
	desc = "Комбинезон медика СБ синего цвета 26-го века. Является компромиссом между санитарными нормами и стандартами защиты."
	name = "brig medical's jumpsuit"
	icon_state = "brig_medical"
	item_state = "brig_medical"
	item_color = "brig_medical"
	permeability_coefficient = 0.50
	armor = list(melee = 10, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 10, fire = 30, acid = 30)

/obj/item/clothing/under/rank/security/brigmedical/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/security/brigmedical::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон медика СБ",
		GENITIVE = "комбинезона медика СБ",
		DATIVE = "комбинезону медика СБ",
		ACCUSATIVE = "комбинезон медика СБ",
		INSTRUMENTAL = "комбинезоном медика СБ",
		PREPOSITIONAL = "комбинезоне медика СБ",
	)

/obj/item/clothing/under/rank/security/brigmedical/skirt
	name = "brig medical's jumpskirt"
	desc = "Синий комбинезон-юбка медика СБ. Компромисс между санитарными нормами и стандартами защиты."
	icon_state = "brigmed_skirt"
	item_state = "brigmed_skirt"
	item_color = "brigmed_skirt"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/uniform.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/uniform.dmi',
	)

/obj/item/clothing/under/rank/security/brigmedical/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка медика СБ",
		GENITIVE = "комбинезона-юбки медика СБ",
		DATIVE = "комбинезону-юбке медика СБ",
		ACCUSATIVE = "комбинезон-юбку медика СБ",
		INSTRUMENTAL = "комбинезоном-юбкой медика СБ",
		PREPOSITIONAL = "комбинезоне-юбке медика СБ",
	)

//Pod Pilot
/obj/item/clothing/under/rank/security/pod_pilot
	desc = "Обычная униформа пилота службы безопасности."
	name = "pod pilot's jumpsuit"
	icon_state = "pod_pilot"
	item_state = "pod_pilot"
	item_color = "pod_pilot"

/obj/item/clothing/under/rank/security/pod_pilot/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/security/pod_pilot::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон пилота СБ",
		GENITIVE = "комбинезона пилота СБ",
		DATIVE = "комбинезону пилота СБ",
		ACCUSATIVE = "комбинезон пилота СБ",
		INSTRUMENTAL = "комбинезоном пилота СБ",
		PREPOSITIONAL = "комбинезоне пилота СБ",
	)

/obj/item/clothing/under/rank/security/pod_pilot/skirt
	desc = "Обычный комбинезон-юбка пилота службы безопасности."
	name = "pod pilot's jumpskirt"
	icon_state = "pod_pilotf"
	item_state = "pod_pilotf"
	item_color = "pod_pilotf"

/obj/item/clothing/under/rank/security/pod_pilot/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка пилота СБ",
		GENITIVE = "комбинезона-юбки пилота СБ",
		DATIVE = "комбинезону-юбке пилота СБ",
		ACCUSATIVE = "комбинезон-юбку пилота СБ",
		INSTRUMENTAL = "комбинезоном-юбкой пилота СБ",
		PREPOSITIONAL = "комбинезоне-юбке пилота СБ",
	)
