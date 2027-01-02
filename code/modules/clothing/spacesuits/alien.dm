//Skrell space gear. Sleek like a wetsuit.
/obj/item/clothing/head/helmet/space/skrell
	name = "Skrellian helmet"
	desc = "Плавные очертания и блестящая полировка. Всё равно похож на аквариум."
	species_restricted = list(SPECIES_SKRELL,SPECIES_HUMAN)

/obj/item/clothing/head/helmet/space/skrell/get_ru_names()
	return alist(
		NOMINATIVE = "шлем скрелла",
		GENITIVE = "шлема скрелла",
		DATIVE = "шлему скрелла",
		ACCUSATIVE = "шлем скрелла",
		INSTRUMENTAL = "шлемом скрелла",
		PREPOSITIONAL = "шлеме скрелла",
	)

/obj/item/clothing/head/helmet/space/skrell/white
	icon_state = "skrell_helmet_white"
	item_state = "skrell_helmet_white"
	item_color = "skrell_helmet_white"

/obj/item/clothing/head/helmet/space/skrell/black
	icon_state = "skrell_helmet_black"
	item_state = "skrell_helmet_black"
	item_color = "skrell_helmet_black"

/obj/item/clothing/suit/space/skrell
	name = "Skrellian hardsuit"
	desc = "Похож на гидрокостюм с бесшовно прилегающими усиленными пластинами. Весьма шикарно."
	species_restricted = list(SPECIES_SKRELL,SPECIES_HUMAN)

/obj/item/clothing/suit/space/skrell/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС скрелла",
		GENITIVE = "ИКСа скрелла",
		DATIVE = "ИКСу скрелла",
		ACCUSATIVE = "ИКС скрелла",
		INSTRUMENTAL = "ИКСом скрелла",
		PREPOSITIONAL = "ИКСе скрелла",
	)

/obj/item/clothing/suit/space/skrell/white
	icon_state = "skrell_suit_white"
	item_state = "skrell_suit_white"
	item_color = "skrell_suit_white"

/obj/item/clothing/suit/space/skrell/black
	icon_state = "skrell_suit_black"
	item_state = "skrell_suit_black"
	item_color = "skrell_suit_black"

//Unathi space gear. Huge and restrictive.
/obj/item/clothing/head/helmet/space/unathi
	icon = 'icons/obj/clothing/species/unathi/hats.dmi'
	icon_state = null
	species_restricted = list(SPECIES_UNATHI)
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/unathi/helmet_cheap
	name = "NT breacher helmet"
	desc = "Дешёвая копия боевого шлема унатхов. Осторожнее с шипом, им можно выколоть глаз!"
	icon_state = "unathi_helm_cheap"
	item_state = "unathi_helm_cheap"
	item_color = "unathi_helm_cheap"

/obj/item/clothing/head/helmet/space/unathi/helmet_cheap/get_ru_names()
	return alist(
		NOMINATIVE = "шлем штурмового скафандра НТ",
		GENITIVE = "шлема штурмового скафандра НТ",
		DATIVE = "шлему штурмового скафандра НТ",
		ACCUSATIVE = "шлем штурмового скафандра НТ",
		INSTRUMENTAL = "шлемом штурмового скафандра НТ",
		PREPOSITIONAL = "шлеме штурмового скафандра НТ",
	)

/obj/item/clothing/suit/space/unathi
	icon = 'icons/obj/clothing/species/unathi/suits.dmi'
	icon_state = null
	species_restricted = list(SPECIES_UNATHI)
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/space/unathi/rig_cheap
	name = "NT breacher chassis"
	desc = "Дешёвая копия боевого ИКСа унатхов от НТ. Выглядит как рыба, движется как рыба, а управляется как корова."
	icon_state = "rig-unathi-cheap"
	item_state = "rig-unathi-cheap"

/obj/item/clothing/suit/space/unathi/rig_cheap/get_ru_names()
	return alist(
		NOMINATIVE = "штурмовой скафандр НТ",
		GENITIVE = "штурмового скафандра НТ",
		DATIVE = "штурмовому скафандру НТ",
		ACCUSATIVE = "штурмовой скафандр НТ",
		INSTRUMENTAL = "штурмовым скафандром НТ",
		PREPOSITIONAL = "штурмовом скафандре НТ",
	)

/obj/item/clothing/head/helmet/space/unathi/breacher
	name = "breacher helm"
	desc = "Старинный, потёртый, со следами боёв. Как и его носитель."
	icon_state = "unathi_breacher"
	item_state = "unathi_breacher"
	item_color = "unathi_breacher"

/obj/item/clothing/head/helmet/space/unathi/breacher/get_ru_names()
	return alist(
		NOMINATIVE = "шлем штурмового скафандра унатхов",
		GENITIVE = "шлема штурмового скафандра унатхов",
		DATIVE = "шлему штурмового скафандра унатхов",
		ACCUSATIVE = "шлем штурмового скафандра унатхов",
		INSTRUMENTAL = "шлемом штурмового скафандра унатхов",
		PREPOSITIONAL = "шлеме штурмового скафандра унатхов",
	)

/obj/item/clothing/suit/space/unathi/breacher
	name = "breacher chassis"
	desc = "Огромный, громоздкий и до смешного тяжёлый. Словно носить на себе танк."
	icon_state = "unathi_breacher"
	item_state = "unathi_breacher"
	item_color = "unathi_breacher"

/obj/item/clothing/suit/space/unathi/breacher/get_ru_names()
	return alist(
		NOMINATIVE = "штурмовой скафандр унатхов",
		GENITIVE = "штурмового скафандра унатхов",
		DATIVE = "штурмовому скафандру унатхов",
		ACCUSATIVE = "штурмовой скафандр унатхов",
		INSTRUMENTAL = "штурмовым скафандром унатхов",
		PREPOSITIONAL = "штурмовом скафандре унатхов",
	)

/obj/item/storage/backpack/alien
	name = "alien backpack"
	desc = "Alien backpack, made from synthetic fiber."
	icon_state = "backpack_gold_vox"
	item_state = "backpack_gold_vox"
	var/list/species_restricted = list(SPECIES_VOX)

/obj/item/storage/backpack/alien/satchel
	name = "alien satchel"
	icon_state = "satchel_gold_vox"
	item_state = "satchel_gold_vox"

/obj/item/storage/backpack/alien/duffel
	name = "alien duffelbag"
	icon_state = "duffel_gold_vox"
	item_state = "duffel_gold_vox"
	max_combined_w_class = 30
	slowdown = 1

