//Items labled as 'trash' for the trash bag.
//TODO: Make this an item var or something...

//Added by Jack Rost
/obj/item/trash
	icon = 'icons/obj/trash.dmi'
	w_class = WEIGHT_CLASS_TINY
	desc = "This is rubbish."
	resistance_flags = FLAMMABLE

/obj/item/trash/decompile_act(obj/item/matter_decompiler/C, mob/user)
	C.stored_comms["metal"] += 2
	C.stored_comms["wood"] += 1
	C.stored_comms["glass"] += 1
	qdel(src)
	return TRUE

/obj/item/trash/raisins
	name = "raisins 1984"
	icon_state = "1984_raisins"

/obj/item/trash/candy
	name = "Candy"
	icon_state= "candy"

/obj/item/trash/cheesie
	name = "Cheesie honkers"
	icon_state = "cheesie_honkers"

/obj/item/trash/chips
	name = "Chips"
	icon_state = "chips"

/obj/item/trash/popcorn
	name = "Popcorn"
	icon_state = "popcorn"

/obj/item/trash/sosjerky
	name = "Scaredy's Private Reserve Beef Jerky"
	icon_state = "sosjerky"

/obj/item/trash/spacetwinkie
	name = "Space Twinkie"
	icon_state = "space_twinkie"

/obj/item/trash/syndi_cakes
	name = "Syndi cakes"
	icon_state = "syndi_cakes"

/obj/item/trash/waffles
	name = "Waffles"
	icon_state = "waffles"

/obj/item/trash/plate
	name = "Plate"
	gender = FEMALE
	desc = "Пустая тарелка."
	icon_state = "plate"
	resistance_flags = NONE

/obj/item/trash/plate/get_ru_names()
	return alist(
		NOMINATIVE = "тарелка",
		GENITIVE = "тарелки",
		DATIVE = "тарелке",
		ACCUSATIVE = "тарелку",
		INSTRUMENTAL = "тарелкой",
		PREPOSITIONAL = "тарелке",
	)

/obj/item/trash/snack_bowl
	name = "Snack bowl"
	gender = FEMALE
	desc = "Пустая порционная миска."
	icon_state	= "snack_bowl"

/obj/item/trash/snack_bowl/get_ru_names()
	return alist(
		NOMINATIVE = "миска для закусок",
		GENITIVE = "миски для закусок",
		DATIVE = "миске для закусок",
		ACCUSATIVE = "миску для закусок",
		INSTRUMENTAL = "миской для закусок",
		PREPOSITIONAL = "миске для закусок",
	)

/obj/item/trash/choco_dead_moroz
	name = "Chocolate bar wrapper"
	icon_state = "choco_dead_moroz"

/obj/item/trash/choco_dead_moroz/get_ru_names()
	return alist(
		NOMINATIVE = "обёртка от шоколадки",
		GENITIVE = "обёртки от шоколадки",
		DATIVE = "обёртке от шоколадки",
		ACCUSATIVE = "обёртку от шоколадки",
		INSTRUMENTAL = "обёрткой от шоколадки",
		PREPOSITIONAL = "обёртке от шоколадки",
	)

/obj/item/trash/fried_vox
	name = "Kentucky Fried Vox"
	icon_state = "fried_vox_empty"
	item_state = "fried_vox_empty"
	slot_flags = ITEM_SLOT_HEAD
	dog_fashion = /datum/dog_fashion/head/fried_vox_empty
	sprite_sheets = list(
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/trash/pistachios
	name = "Pistachios pack"
	icon_state = "pistachios_pack"

/obj/item/trash/semki
	name = "Semki pack"
	icon_state = "semki_pack"

/obj/item/trash/tray
	name = "Tray"
	gender = MALE
	desc = "На подносе больше ничего не осталось."
	icon_state = "tray"
	resistance_flags = NONE

/obj/item/trash/tray/get_ru_names()
	return alist(
		NOMINATIVE = "поднос",
		GENITIVE = "подноса",
		DATIVE = "подносу",
		ACCUSATIVE = "поднос",
		INSTRUMENTAL = "подносом",
		PREPOSITIONAL = "подносе",
	)

/obj/item/trash/candle
	name = "candle"
	gender = MALE
	desc = "Почти догоревшая свеча."
	icon = 'icons/obj/candle.dmi'
	icon_state = "candle4"

/obj/item/trash/candle/get_ru_names()
	return alist(
		NOMINATIVE = "огарок свечи",
		GENITIVE = "огарка свечи",
		DATIVE = "огарку свечи",
		ACCUSATIVE = "огарок свечи",
		INSTRUMENTAL = "огарком свечи",
		PREPOSITIONAL = "огарке свечи",
	)

/obj/item/trash/liquidfood
	name = "\"LiquidFood\" ration"
	icon_state = "liquidfood"

/obj/item/trash/can
	name = "crushed can"
	icon_state = "cola"
	var/is_glass = 0
	var/is_plastic = 0
	resistance_flags = NONE

/obj/item/trash/gum
	name = "chewed gum"
	desc = "NOT free candy."
	icon_state = "gum"

/obj/item/trash/tastybread
	name = "bread tube"
	icon_state = "tastybread"

/obj/item/trash/spentcasing
	icon = 'icons/obj/weapons/ammo.dmi'
	name = "bullet casing"
	desc = "A spent bullet casing. Smells like cordite."
	icon_state = "buckshotshell"
	scatter_distance = 10

/obj/item/trash/tapetrash
	name = "old duct tape"
	icon_state = "tape"
	desc = "Not sticky anymore."
	throw_range = 1

/obj/item/trash/tapetrash/thick
	icon_state = "thicktape"
	desc = "Still sticky a bit."

/obj/item/trash/doshik
	name = "packaging from doshik"
	icon_state = "doshik"
	desc = "Still has a delicious smell."

/obj/item/trash/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	return ATTACK_CHAIN_PROCEED

/obj/item/trash/broken_ashtray
	name = "ashtray shards"
	icon = 'icons/obj/ashtray.dmi'
	icon_state = "ashtray_bork_bl"

/obj/item/trash/broken_ashtray/Initialize(mapload)
	. = ..()
	icon_state = "ashtray_bork_" + pick(list("bl","br","gl"))

/obj/item/trash/beans_empty
	name = "beans can"
	desc = "Пустая банка. Надпись на банке — \"Бобы\"."
	icon_state = "beans_empty"

/obj/item/trash/beans_empty/get_ru_names()
	return alist(
		NOMINATIVE = "банка бобов",
		GENITIVE = "банки бобов",
		DATIVE = "банке бобов",
		ACCUSATIVE = "банку бобов",
		INSTRUMENTAL = "банкой бобов",
		PREPOSITIONAL = "банке бобов",
	)

/obj/item/spentcasing
	icon = 'icons/obj/weapons/ammo.dmi'
	icon_state = "buckshotshell"
	name = "Old bullet casing"
	desc = "A spent bullet casing. Smells like rusty metal."

	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	throwforce = 1
	w_class = WEIGHT_CLASS_TINY
	materials = list(MAT_METAL = 100)
	scatter_distance = 10

/obj/item/spentcasing/Initialize(mapload)
	. = ..()
	scatter_atom()
	dir = pick(GLOB.alldirs)

/obj/effect/spawner/lootdrop/spentcasing
	name = "Old 12 gauge spent casings"
	icon_state ="spentcasing_12"
	lootcount = 2

	loot = list(/obj/item/spentcasing)

/obj/item/spentcasing/pistol
	icon_state = "s-casing"

/obj/effect/spawner/lootdrop/spentcasing/pistol
	name = "Old pistol spent casings"
	icon_state ="spentcasing_9"
	lootcount = 3

	loot = list(/obj/item/spentcasing/pistol)

/obj/item/spentcasing/rifle
	icon_state = "762-casing"

/obj/effect/spawner/lootdrop/spentcasing/rifle
	name = "Old rifle spent casings"
	icon_state ="spentcasing_762"
	lootcount = 5

	loot = list(/obj/item/spentcasing/rifle)
