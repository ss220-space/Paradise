/obj/item/clothing/ears/earmuffs
	name = "earmuffs"
	desc = "Protects your hearing from loud noises, and quiet ones as well."
	icon_state = "earmuffs"
	item_state = "earmuffs"
	slot_flags_2 = ITEM_FLAG_TWOEARS
	item_flags = BANGPROTECT_TOTAL|HEALS_EARS
	strip_delay = 15
	put_on_delay = 25
	resistance_flags = FLAMMABLE
	clothing_traits = list(TRAIT_DEAF)

/obj/item/clothing/ears/earrings
	name = "Earrings"
	gender = PLURAL
	desc = "Простые золотые серёжки"
	icon_state = "earring_gold"
	item_state = "earring_gold"
	species_restricted = list(SPECIES_HUMAN, SPECIES_VOX, SPECIES_VULPKANIN, SPECIES_TAJARAN, SPECIES_DIONA, SPECIES_DRASK, SPECIES_SLIMEPERSON, SPECIES_SKRELL, SPECIES_MACHINEPERSON, SPECIES_MOTH, SPECIES_NUCLEATION)

/// Returns an empty alist for differently named earrings rather than displaying the gold pair's case forms.
/obj/item/clothing/ears/earrings/get_ru_names()
	if(initial(name) != /obj/item/clothing/ears/earrings::name)
		return alist()
	return alist(
		NOMINATIVE = "серьги",
		GENITIVE = "серёг",
		DATIVE = "серьгам",
		ACCUSATIVE = "серьги",
		INSTRUMENTAL = "серьгами",
		PREPOSITIONAL = "серьгах",
	)

/obj/item/clothing/ears/earrings/Nt
	name = "Earrings NT"
	desc = "Золотые серьги с гравировкой НТ"
	icon_state = "earring_NT"
	item_state = "earring_NT"

/obj/item/clothing/ears/earrings/Nt/get_ru_names()
	if(initial(name) != /obj/item/clothing/ears/earrings/Nt::name)
		return alist()
	return alist(
		NOMINATIVE = "серьги \"Нанотрейзен\"",
		GENITIVE = "серёг \"Нанотрейзен\"",
		DATIVE = "серьгам \"Нанотрейзен\"",
		ACCUSATIVE = "серьги \"Нанотрейзен\"",
		INSTRUMENTAL = "серьгами \"Нанотрейзен\"",
		PREPOSITIONAL = "серьгах \"Нанотрейзен\"",
	)

/obj/item/clothing/ears/earrings/silver
	name = "Silver earings"
	desc = "Простые серебряные серьги"
	icon_state = "earring_silver"
	item_state = "earring_silver"

/obj/item/clothing/ears/earrings/silver/get_ru_names()
	if(initial(name) != /obj/item/clothing/ears/earrings/silver::name)
		return alist()
	return alist(
		NOMINATIVE = "серебряные серьги",
		GENITIVE = "серебряных серёг",
		DATIVE = "серебряным серьгам",
		ACCUSATIVE = "серебряные серьги",
		INSTRUMENTAL = "серебряными серьгами",
		PREPOSITIONAL = "серебряных серьгах",
	)
