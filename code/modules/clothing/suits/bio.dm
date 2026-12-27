//Biosuit complete with shoes (in the item sprite)
/obj/item/clothing/head/bio_hood
	name = "bio hood"
	icon_state = "bio"
	desc = "Капюшон, защищающий голову и лицо от биологических загрязнений."
	permeability_coefficient = 0.01
	clothing_flags = THICKMATERIAL|HEADINTERNALS
	flags_inv = HIDEHAIR|HIDEMASK|HIDEHEADSETS|HIDEGLASSES
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 100, FIRE = 30, ACID = 100)
	resistance_flags = ACID_PROOF

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/bio_hood/get_ru_names()
	return alist(
		NOMINATIVE = "биозащитный капюшон",
		GENITIVE = "биозащитного капюшона",
		DATIVE = "биозащитному капюшону",
		ACCUSATIVE = "биозащитный капюшон",
		INSTRUMENTAL = "биозащитным капюшоном",
		PREPOSITIONAL = "биозащитном капюшоне",
	)

/obj/item/clothing/suit/bio_suit
	name = "bio suit"
	desc = "Костюм, защищающий от биологических загрязнений."
	icon_state = "bio"
	item_state = "bio_suit"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	clothing_flags = THICKMATERIAL
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	slowdown = 1
	allowed = list(/obj/item/tank/internals/emergency_oxygen,/obj/item/pen,/obj/item/flashlight/pen)
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 100, FIRE = 30, ACID = 100)
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	strip_delay = 70
	put_on_delay = 70
	resistance_flags = ACID_PROOF
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/bio_suit/get_ru_names()
	return alist(
		NOMINATIVE = "биозащитный костюм",
		GENITIVE = "биозащитного костюма",
		DATIVE = "биозащитному костюму",
		ACCUSATIVE = "биозащитный костюм",
		INSTRUMENTAL = "биозащитным костюмом",
		PREPOSITIONAL = "биозащитном костюме",
	)

//Standard biosuit, orange stripe
/obj/item/clothing/head/bio_hood/general
	icon_state = "bio_general"

/obj/item/clothing/suit/bio_suit/general
	icon_state = "bio_general"

//Virology biosuit, green stripe
/obj/item/clothing/head/bio_hood/virology
	icon_state = "bio_virology"

/obj/item/clothing/suit/bio_suit/virology
	icon_state = "bio_virology"

//Security biosuit, grey with red stripe across the chest
/obj/item/clothing/head/bio_hood/security
	armor = list(MELEE = 25, BULLET = 15, LASER = 25, ENERGY = 10, BOMB = 25, BIO = 100, FIRE = 30, ACID = 100)
	icon_state = "bio_security"

/obj/item/clothing/suit/bio_suit/security
	armor = list(MELEE = 25, BULLET = 15, LASER = 25, ENERGY = 10, BOMB = 25, BIO = 100, FIRE = 30, ACID = 100)
	icon_state = "bio_security"

//Janitor's biosuit, grey with purple arms
/obj/item/clothing/head/bio_hood/janitor
	desc = "Капюшон защитного комплекта уборщика. Защищает голову и лицо от биологических загрязнений."
	icon_state = "bio_janitor"

/obj/item/clothing/head/bio_hood/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "биозащитный капюшон уборщика",
		GENITIVE = "биозащитного капюшона уборщика",
		DATIVE = "биозащитному капюшону уборщика",
		ACCUSATIVE = "биозащитный капюшон уборщика",
		INSTRUMENTAL = "биозащитным капюшоном уборщика",
		PREPOSITIONAL = "биозащитном капюшоне уборщика",
	)

/obj/item/clothing/suit/bio_suit/janitor
	desc = "Защитный костюм для работы с биологическими загрязнениями."
	icon_state = "bio_janitor"

/obj/item/clothing/suit/bio_suit/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "биозащитный костюм уборщика",
		GENITIVE = "биозащитного костюма уборщика",
		DATIVE = "биозащитному костюму уборщика",
		ACCUSATIVE = "биозащитный костюм уборщика",
		INSTRUMENTAL = "биозащитным костюмом уборщика",
		PREPOSITIONAL = "биозащитном костюме уборщика",
	)

//Scientist's biosuit, white with a pink-ish hue
/obj/item/clothing/head/bio_hood/scientist
	icon_state = "bio_scientist"

/obj/item/clothing/suit/bio_suit/scientist
	icon_state = "bio_scientist"

//CMO's biosuit, blue stripe
/obj/item/clothing/suit/bio_suit/cmo
	icon_state = "bio_cmo"

/obj/item/clothing/head/bio_hood/cmo
	icon_state = "bio_cmo"

//Plague Dr mask can be found in clothing/masks/gasmask.dm
/obj/item/clothing/suit/bio_suit/plaguedoctorsuit
	name = "Plague doctor suit"
	desc = "Когда-то защищал врачей от чёрной смерти. Теперь уж точно спасёт от вирусов... наверное."
	icon_state = "plaguedoctor"
	strip_delay = 40
	put_on_delay = 20

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)
	hide_tail_by_species = list(SPECIES_TAJARAN, SPECIES_UNATHI, SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_DRACONOID, SPECIES_VULPKANIN)

/obj/item/clothing/suit/bio_suit/plaguedoctorsuit/get_ru_names()
	return alist(
		NOMINATIVE = "костюм чумного доктора",
		GENITIVE = "костюма чумного доктора",
		DATIVE = "костюму чумного доктора",
		ACCUSATIVE = "костюм чумного доктора",
		INSTRUMENTAL = "костюмом чумного доктора",
		PREPOSITIONAL = "костюме чумного доктора",
	)
