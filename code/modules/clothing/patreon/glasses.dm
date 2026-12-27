/*
		Donator Glasses Loadout for Patreon
*/
//Kamina shades
/obj/item/clothing/glasses/fluff/kamina
	name = "Spiky Orange-tinted Shades"
	desc = "Давай, давай!"
	icon_state = "gar"
	item_state = "gar"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/eyes.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/eyes.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/eyes.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/eyes.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/eyes.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/eyes.dmi',
	)

/obj/item/clothing/glasses/fluff/kamina/get_ru_names()
	if(initial(name) != /obj/item/clothing/glasses/fluff/kamina::name)
		return alist()
	return alist(
		NOMINATIVE = "очки с заострёнными оранжевыми стёклами",
		GENITIVE = "очков с заострёнными оранжевыми стёклами",
		DATIVE = "очкам с заострёнными оранжевыми стёклами",
		ACCUSATIVE = "очки с заострёнными оранжевыми стёклами",
		INSTRUMENTAL = "очками с заострёнными оранжевыми стёклами",
		PREPOSITIONAL = "очках с заострёнными оранжевыми стёклами",
	)

//Green Kamina shades
/obj/item/clothing/glasses/fluff/kamina/green
	name = "Spiky Green-tinted Shades"
	desc = "Боритесь с системой!"
	icon_state = "garm"
	item_state = "garm"

/obj/item/clothing/glasses/fluff/kamina/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/glasses/fluff/kamina/green::name)
		return alist()
	return alist(
		NOMINATIVE = "очки с заострёнными зелёными стёклами",
		GENITIVE = "очков с заострёнными зелёными стёклами",
		DATIVE = "очкам с заострёнными зелёными стёклами",
		ACCUSATIVE = "очки с заострёнными зелёными стёклами",
		INSTRUMENTAL = "очками с заострёнными зелёными стёклами",
		PREPOSITIONAL = "очках с заострёнными зелёными стёклами",
	)
