/obj/item/clothing/ears/earmuffs
	name = "earmuffs"
	desc = "Защищает уши от громких звуков, да и от тихих тоже."
	icon_state = "earmuffs"
	item_state = "earmuffs"
	slot_flags_2 = ITEM_FLAG_TWOEARS
	item_flags = BANGPROTECT_TOTAL|HEALS_EARS
	strip_delay = 15
	put_on_delay = 25
	resistance_flags = FLAMMABLE
	clothing_traits = list(TRAIT_DEAF)

/obj/item/clothing/ears/earmuffs/get_ru_names()
	 return alist(
		NOMINATIVE = "наушники",
		GENITIVE = "наушников",
		DATIVE = "наушникам",
		ACCUSATIVE = "наушники",
		INSTRUMENTAL = "наушниками",
		PREPOSITIONAL = "наушниках",
	)

/obj/item/clothing/ears/earrings
	name = "Earrings"
	desc = "Простые золотые серёжки"
	icon_state = "earring_gold"
	item_state = "earring_gold"
	species_restricted = list(SPECIES_HUMAN, SPECIES_VOX, SPECIES_VULPKANIN, SPECIES_TAJARAN, SPECIES_DIONA, SPECIES_DRASK, SPECIES_SLIMEPERSON, SPECIES_SKRELL, SPECIES_MACHINEPERSON, SPECIES_MOTH, SPECIES_NUCLEATION)

/obj/item/clothing/ears/earrings/Nt
	name = "Earrings NT"
	desc = "Золотые серьги с гравировкой НТ"
	icon_state = "earring_NT"
	item_state = "earring_NT"

/obj/item/clothing/ears/earrings/silver
	name = "Silver earings"
	desc = "Простые серебряные серьги"
	icon_state = "earring_silver"
	item_state = "earring_silver"
