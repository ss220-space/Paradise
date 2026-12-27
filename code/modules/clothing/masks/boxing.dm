/obj/item/clothing/mask/balaclava
	name = "balaclava"
	desc = "МНОГО ДЕНЕГ!"
	icon_state = "balaclava"
	item_state = "balaclava"
	can_toggle = TRUE
	flags_inv = HIDENAME|HIDEFACIALHAIR|HIDEHEADHAIR
	adjusted_flags = ITEM_SLOT_HEAD
	visor_flags_inv = HIDENAME|HIDEFACIALHAIR
	actions_types = list(/datum/action/item_action/adjust)
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/balaclava/get_ru_names()
	return alist(
		NOMINATIVE = "балаклава",
		GENITIVE = "балаклавы",
		DATIVE = "балаклаве",
		ACCUSATIVE = "балаклаву",
		INSTRUMENTAL = "балаклавой",
		PREPOSITIONAL = "балаклаве",
	)

/obj/item/clothing/mask/balaclava/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поднять/Опустить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/balaclava/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/mask/luchador
	name = "Luchador Mask"
	desc = "Такие маски носят крепкие бойцы, которые взмывают высоко в воздух, чтобы победить противников!"
	icon_state = "luchag"
	item_state = "luchag"
	flags_inv = HIDENAME|HIDEHAIR

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/luchador/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/luchador::name)
		return alist()
	return alist(
		NOMINATIVE = "маска лучадора",
		GENITIVE = "маски лучадора",
		DATIVE = "маске лучадора",
		ACCUSATIVE = "маску лучадора",
		INSTRUMENTAL = "маской лучадора",
		PREPOSITIONAL = "маске лучадора",
	)

/obj/item/clothing/mask/luchador/tecnicos
	name = "Tecnicos Mask"
	desc = "Такие маски носят бойцы, которые защищают справедливость и сражаются честно."
	icon_state = "luchador"
	item_state = "luchador"

/obj/item/clothing/mask/luchador/tecnicos/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/luchador/tecnicos::name)
		return alist()
	return alist(
		NOMINATIVE = "маска текнико",
		GENITIVE = "маски текнико",
		DATIVE = "маске текнико",
		ACCUSATIVE = "маску текнико",
		INSTRUMENTAL = "маской текнико",
		PREPOSITIONAL = "маске текнико",
	)

/obj/item/clothing/mask/luchador/rudos
	name = "Rudos Mask"
	desc = "Такие маски носят бойцы, готовые пойти на всё ради победы."
	icon_state = "luchar"
	item_state = "luchar"

/obj/item/clothing/mask/luchador/rudos/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/luchador/rudos::name)
		return alist()
	return alist(
		NOMINATIVE = "маска рудо",
		GENITIVE = "маски рудо",
		DATIVE = "маске рудо",
		ACCUSATIVE = "маску рудо",
		INSTRUMENTAL = "маской рудо",
		PREPOSITIONAL = "маске рудо",
	)
