//Contains: Engineering department jumpsuits
/obj/item/clothing/under/rank/chief_engineer
	desc = "Светоотражающий комбинезон для инженеров, достаточно безумных, чтобы стать главными. Обеспечивает небольшую защиту от радиации."
	name = "chief engineer's jumpsuit"
	icon_state = "chief"
	item_state = "chief"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 40)
	resistance_flags = NONE

/obj/item/clothing/under/rank/chief_engineer/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/chief_engineer::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон главного инженера",
		GENITIVE = "комбинезона главного инженера",
		DATIVE = "комбинезону главного инженера",
		ACCUSATIVE = "комбинезон главного инженера",
		INSTRUMENTAL = "комбинезоном главного инженера",
		PREPOSITIONAL = "комбинезоне главного инженера",
	)

/obj/item/clothing/under/rank/chief_engineer/skirt
	desc = "Светоотражающий комбинезон-юбка для главного инженера. Обеспечивает небольшую защиту от радиации."
	name = "chief engineer's jumpskirt"
	icon_state = "chieff"
	item_color = "chieff"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/under/rank/chief_engineer/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка главного инженера",
		GENITIVE = "комбинезона-юбки главного инженера",
		DATIVE = "комбинезону-юбке главного инженера",
		ACCUSATIVE = "комбинезон-юбку главного инженера",
		INSTRUMENTAL = "комбинезоном-юбкой главного инженера",
		PREPOSITIONAL = "комбинезоне-юбке главного инженера",
	)

/obj/item/clothing/under/rank/atmospheric_technician
	desc = "Рабочая форма атмосферного специалиста."
	name = "atmospheric technician's jumpsuit"
	icon_state = "atmos"
	item_state = "atmos_suit"
	item_color = "atmos"
	resistance_flags = NONE

/obj/item/clothing/under/rank/atmospheric_technician/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/atmospheric_technician::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон атмосферного специалиста",
		GENITIVE = "комбинезона атмосферного специалиста",
		DATIVE = "комбинезону атмосферного специалиста",
		ACCUSATIVE = "комбинезон атмосферного специалиста",
		INSTRUMENTAL = "комбинезоном атмосферного специалиста",
		PREPOSITIONAL = "комбинезоне атмосферного специалиста",
	)

/obj/item/clothing/under/rank/atmospheric_technician/skirt
	desc = "Рабочий комбинезон-юбка атмосферного специалиста."
	name = "atmospheric technician's jumpskirt"
	icon_state = "atmosf"
	item_color = "atmosf"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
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

/obj/item/clothing/under/rank/atmospheric_technician/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка атмосферного специалиста",
		GENITIVE = "комбинезона-юбки атмосферного специалиста",
		DATIVE = "комбинезону-юбке атмосферного специалиста",
		ACCUSATIVE = "комбинезон-юбку атмосферного специалиста",
		INSTRUMENTAL = "комбинезоном-юбкой атмосферного специалиста",
		PREPOSITIONAL = "комбинезоне-юбке атмосферного специалиста",
	)

/obj/item/clothing/under/rank/engineer
	desc = "Оранжевый светоотражающий комбинезон инженера. Обеспечивает небольшую защиту от радиации."
	name = "engineer's jumpsuit"
	icon_state = "engine"
	item_state = "engi_suit"
	item_color = "engine"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 60, ACID = 20)
	resistance_flags = NONE

/obj/item/clothing/under/rank/engineer/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/engineer::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон инженера",
		GENITIVE = "комбинезона инженера",
		DATIVE = "комбинезону инженера",
		ACCUSATIVE = "комбинезон инженера",
		INSTRUMENTAL = "комбинезоном инженера",
		PREPOSITIONAL = "комбинезоне инженера",
	)

/obj/item/clothing/under/rank/engineer/sensor
	sensor_mode = SENSOR_COORDS
	random_sensor = FALSE

/obj/item/clothing/under/rank/engineer/trainee
	name = "engineer trainee jumpsuit"
	icon_state = "trainee"
	item_color = "trainee"

/obj/item/clothing/under/rank/engineer/trainee/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/engineer/trainee::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон инженера-стажёра",
		GENITIVE = "комбинезона инженера-стажёра",
		DATIVE = "комбинезону инженера-стажёра",
		ACCUSATIVE = "комбинезон инженера-стажёра",
		INSTRUMENTAL = "комбинезоном инженера-стажёра",
		PREPOSITIONAL = "комбинезоне инженера-стажёра",
	)

/obj/item/clothing/under/rank/engineer/trainee/skirt
	name = "engineer trainee jumpskirt"
	icon_state = "traineef"
	item_color = "traineef"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/under/rank/engineer/trainee/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка инженера-стажёра",
		GENITIVE = "комбинезона-юбки инженера-стажёра",
		DATIVE = "комбинезону-юбке инженера-стажёра",
		ACCUSATIVE = "комбинезон-юбку инженера-стажёра",
		INSTRUMENTAL = "комбинезоном-юбкой инженера-стажёра",
		PREPOSITIONAL = "комбинезоне-юбке инженера-стажёра",
	)

/obj/item/clothing/under/rank/engineer/trainee/assistant
	name = "engineer assistant jumpsuit"
	icon_state = "eng_ass"
	item_color = "eng_ass"

/obj/item/clothing/under/rank/engineer/trainee/assistant/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/engineer/trainee/assistant::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон помощника инженера",
		GENITIVE = "комбинезона помощника инженера",
		DATIVE = "комбинезону помощника инженера",
		ACCUSATIVE = "комбинезон помощника инженера",
		INSTRUMENTAL = "комбинезоном помощника инженера",
		PREPOSITIONAL = "комбинезоне помощника инженера",
	)

/obj/item/clothing/under/rank/engineer/trainee/assistant/skirt
	name = "engineer assistant jumpskirt"
	icon_state = "eng_ass_f"
	item_color = "eng_ass_f"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/under/rank/engineer/trainee/assistant/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка помощника инженера",
		GENITIVE = "комбинезона-юбки помощника инженера",
		DATIVE = "комбинезону-юбке помощника инженера",
		ACCUSATIVE = "комбинезон-юбку помощника инженера",
		INSTRUMENTAL = "комбинезоном-юбкой помощника инженера",
		PREPOSITIONAL = "комбинезоне-юбке помощника инженера",
	)

/obj/item/clothing/under/rank/engineer/skirt
	desc = "Оранжевый светоотражающий комбинезон-юбка. Обеспечивает небольшую защиту от радиации."
	name = "engineer's jumpskirt"
	icon_state = "enginef"
	item_color = "enginef"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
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

/obj/item/clothing/under/rank/engineer/skirt/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка инженера",
		GENITIVE = "комбинезона-юбки инженера",
		DATIVE = "комбинезону-юбке инженера",
		ACCUSATIVE = "комбинезон-юбку инженера",
		INSTRUMENTAL = "комбинезоном-юбкой инженера",
		PREPOSITIONAL = "комбинезоне-юбке инженера",
	)

/obj/item/clothing/under/rank/roboticist
	desc = "Облегающий чёрный комбинезон с усиленными швами, отлично подходит для работы в мастерской."
	name = "roboticist's jumpsuit"
	icon_state = "robotics"
	item_state = "robotics"
	item_color = "robotics"
	resistance_flags = NONE

/obj/item/clothing/under/rank/roboticist/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/roboticist::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон робототехника",
		GENITIVE = "комбинезона робототехника",
		DATIVE = "комбинезону робототехника",
		ACCUSATIVE = "комбинезон робототехника",
		INSTRUMENTAL = "комбинезоном робототехника",
		PREPOSITIONAL = "комбинезоне робототехника",
	)

/obj/item/clothing/under/rank/roboticist/student
	name = "student robotist jumpsuit"	//What a good time to add a cute sprite here.

/obj/item/clothing/under/rank/roboticist/student/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон студента-робототехника",
		GENITIVE = "комбинезона студента-робототехника",
		DATIVE = "комбинезону студента-робототехника",
		ACCUSATIVE = "комбинезон студента-робототехника",
		INSTRUMENTAL = "комбинезоном студента-робототехника",
		PREPOSITIONAL = "комбинезоне студента-робототехника",
	)

/obj/item/clothing/under/rank/roboticist/skirt
	desc = "Облегающий чёрный комбинезон-юбка с усиленными швами, отлично подходит для работы в мастерской."
	name = "roboticist's jumpskirt"
	icon_state = "roboticsf"
	item_color = "roboticsf"

/obj/item/clothing/under/rank/roboticist/skirt/get_ru_names()
	if(initial(name) != /obj/item/clothing/under/rank/roboticist/skirt::name)
		return ..()
	return alist(
		NOMINATIVE = "комбинезон-юбка робототехника",
		GENITIVE = "комбинезона-юбки робототехника",
		DATIVE = "комбинезону-юбке робототехника",
		ACCUSATIVE = "комбинезон-юбку робототехника",
		INSTRUMENTAL = "комбинезоном-юбкой робототехника",
		PREPOSITIONAL = "комбинезоне-юбке робототехника",
	)

/obj/item/clothing/under/rank/roboticist/skirt/student
	name = "student robotist jumpskirt"	//And here too.

/obj/item/clothing/under/rank/roboticist/skirt/student/get_ru_names()
	return alist(
		NOMINATIVE = "комбинезон-юбка студента-робототехника",
		GENITIVE = "комбинезона-юбки студента-робототехника",
		DATIVE = "комбинезону-юбке студента-робототехника",
		ACCUSATIVE = "комбинезон-юбку студента-робототехника",
		INSTRUMENTAL = "комбинезоном-юбкой студента-робототехника",
		PREPOSITIONAL = "комбинезоне-юбке студента-робототехника",
	)

/obj/item/clothing/under/rank/mechanic
	desc = "Рабочий комбинезон механика."
	name = "mechanic's overalls"
	icon_state = "mechanic"
	item_state = "mechanic"
	item_color = "mechanic"

/obj/item/clothing/under/rank/mechanic/get_ru_names()
	return alist(
		NOMINATIVE = "полукомбинезон механика",
		GENITIVE = "полукомбинезона механика",
		DATIVE = "полукомбинезону механика",
		ACCUSATIVE = "полукомбинезон механика",
		INSTRUMENTAL = "полукомбинезоном механика",
		PREPOSITIONAL = "полукомбинезоне механика",
	)
