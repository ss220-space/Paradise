/*
 * Contains:
 *		Fire protection
 *		Bomb protection
 *		Radiation protection
 */

/*
 * Fire protection
 */

/obj/item/clothing/suit/fire
	name = "emergency firesuit"
	desc = "Костюм, защищающий от огня и высокой температуры."
	icon_state = "fire"
	item_state = "fire_suit"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.90
	permeability_coefficient = 0.50
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals/emergency_oxygen,/obj/item/extinguisher)
	slowdown = 1
	armor = list(MELEE = 15, BULLET = 5, LASER = 20, ENERGY = 10, BOMB = 20, BIO = 10, FIRE = 100, ACID = 50)
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	clothing_flags = STOPSPRESSUREDAMAGE|THICKMATERIAL
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	strip_delay = 60
	put_on_delay = 60
	resistance_flags = FIRE_PROOF
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/fire/get_ru_names()
	return alist(
		NOMINATIVE = "аварийный огнезащитный костюм",
		GENITIVE = "аварийного огнезащитного костюма",
		DATIVE = "аварийному огнезащитному костюму",
		ACCUSATIVE = "аварийный огнезащитный костюм",
		INSTRUMENTAL = "аварийным огнезащитным костюмом",
		PREPOSITIONAL = "аварийном огнезащитном костюме",
	)

/obj/item/clothing/suit/fire/firefighter
	desc = "Защищает тело от огня и высокой температуры."
	icon_state = "firesuit"
	item_state = "firefighter"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/fire/firefighter/get_ru_names()
	return alist(
		NOMINATIVE = "костюм пожарного",
		GENITIVE = "костюма пожарного",
		DATIVE = "костюму пожарного",
		ACCUSATIVE = "костюм пожарного",
		INSTRUMENTAL = "костюмом пожарного",
		PREPOSITIONAL = "костюме пожарного",
	)

/obj/item/clothing/suit/fire/heavy
	name = "firesuit"
	desc = "Костюм, защищающий от экстремального жара и огня."
	//icon_state = "thermal"
	item_state = "ro_suit"
	slowdown = 1.5

/obj/item/clothing/suit/fire/heavy/get_ru_names()
	return alist(
		NOMINATIVE = "огнезащитный костюм",
		GENITIVE = "огнезащитного костюма",
		DATIVE = "огнезащитному костюму",
		ACCUSATIVE = "огнезащитный костюм",
		INSTRUMENTAL = "огнезащитным костюмом",
		PREPOSITIONAL = "огнезащитном костюме",
	)

/obj/item/clothing/suit/fire/atmos
	name = "firesuit"
	desc = "Дорогой огнезащитный костюм для самых опасных пожаров на станции. Защищает, даже если на владельце загорелась одежда."
	icon_state = "atmos_firesuit"
	item_state = "firesuit_atmos"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/fire/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "огнезащитный костюм атмосферного техника",
		GENITIVE = "огнезащитного костюма атмосферного техника",
		DATIVE = "огнезащитному костюму атмосферного техника",
		ACCUSATIVE = "огнезащитный костюм атмосферного техника",
		INSTRUMENTAL = "огнезащитным костюмом атмосферного техника",
		PREPOSITIONAL = "огнезащитном костюме атмосферного техника",
	)

/*
 * Bomb protection
 */
/obj/item/clothing/head/bomb_hood
	name = "bomb hood"
	desc = "Использовать при угрозе взрыва."
	icon_state = "bombsuit"
	armor = list(MELEE = 20, BULLET = 0, LASER = 20,ENERGY = 10, BOMB = 100, BIO = 0, FIRE = 80, ACID = 50)
	w_class = WEIGHT_CLASS_NORMAL
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEHAIR|HIDEMASK|HIDEHEADSETS|HIDEGLASSES
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	cold_protection = HEAD
	min_cold_protection_temperature = HELMET_MIN_TEMP_PROTECT
	heat_protection = HEAD
	max_heat_protection_temperature = HELMET_MAX_TEMP_PROTECT
	strip_delay = 70
	put_on_delay = 70
	resistance_flags = NONE

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/bomb_hood/get_ru_names()
	return alist(
		NOMINATIVE = "взрывозащитный капюшон",
		GENITIVE = "взрывозащитного капюшона",
		DATIVE = "взрывозащитному капюшону",
		ACCUSATIVE = "взрывозащитный капюшон",
		INSTRUMENTAL = "взрывозащитным капюшоном",
		PREPOSITIONAL = "взрывозащитном капюшоне",
	)

/obj/item/clothing/suit/bomb_suit
	name = "bomb suit"
	desc = "Костюм для безопасной работы с взрывчатыми веществами."
	icon_state = "bombsuit"
	item_state = "bombsuit"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	clothing_flags = THICKMATERIAL
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	slowdown = 2
	armor = list(MELEE = 20, BULLET = 0, LASER = 20,ENERGY = 10, BOMB = 100, BIO = 0, FIRE = 80, ACID = 50)
	flags_inv = HIDEJUMPSUIT|HIDETAIL
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	strip_delay = 70
	put_on_delay = 70
	resistance_flags = NONE
	undyeable = TRUE

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/bomb_suit/get_ru_names()
	return alist(
		NOMINATIVE = "взрывозащитный костюм",
		GENITIVE = "взрывозащитного костюма",
		DATIVE = "взрывозащитному костюму",
		ACCUSATIVE = "взрывозащитный костюм",
		INSTRUMENTAL = "взрывозащитным костюмом",
		PREPOSITIONAL = "взрывозащитном костюме",
	)

/obj/item/clothing/head/bomb_hood/security
	icon_state = "bombsuitsec"
	item_state = "bombsuitsec"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/// Preserves the custom Altyn name on the bomb hoods placed in ruins.
/obj/item/clothing/head/bomb_hood/security/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/bomb_suit/security
	icon_state = "bombsuitsec"
	item_state = "bombsuitsec"
	flags_inv_transparent = HIDEGLOVES|HIDESHOES
	allowed = list(/obj/item/gun/energy,/obj/item/melee/baton,/obj/item/restraints/handcuffs)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/*
 * Radiation protection
 */
/obj/item/clothing/head/radiation
	name = "radiation hood"
	icon_state = "rad"
	item_state = "rad"
	desc = "Капюшон с защитой от радиации. На этикетке написано: \"Содержит свинец. Не употребляйте изоляцию в пищу\"."
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEHAIR|HIDEMASK|HIDEHEADSETS|HIDEGLASSES
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 60, FIRE = 30, ACID = 30)
	strip_delay = 60
	put_on_delay = 60
	resistance_flags = NONE

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/radiation/get_ru_names()
	return alist(
		NOMINATIVE = "радиозащитный капюшон",
		GENITIVE = "радиозащитного капюшона",
		DATIVE = "радиозащитному капюшону",
		ACCUSATIVE = "радиозащитный капюшон",
		INSTRUMENTAL = "радиозащитным капюшоном",
		PREPOSITIONAL = "радиозащитном капюшоне",
	)

/obj/item/clothing/head/radiation/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/radiation_protected_clothing)

/obj/item/clothing/suit/radiation
	name = "Radiation suit"
	desc = "Костюм для защиты от радиации. На этикетке написано: \"Содержит свинец. Не употребляйте изоляцию в пищу\"."
	icon_state = "rad"
	item_state = "rad_suit"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.90
	permeability_coefficient = 0.50
	clothing_flags = THICKMATERIAL
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS|TAIL
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals/emergency_oxygen)
	slowdown = 1.5
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 60, FIRE = 30, ACID = 30)
	flags_inv = HIDEJUMPSUIT|HIDETAIL
	strip_delay = 60
	put_on_delay = 60
	resistance_flags = NONE

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/radiation/get_ru_names()
	return alist(
		NOMINATIVE = "радиозащитный костюм",
		GENITIVE = "радиозащитного костюма",
		DATIVE = "радиозащитному костюму",
		ACCUSATIVE = "радиозащитный костюм",
		INSTRUMENTAL = "радиозащитным костюмом",
		PREPOSITIONAL = "радиозащитном костюме",
	)

/obj/item/clothing/suit/radiation/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/radiation_protected_clothing)
