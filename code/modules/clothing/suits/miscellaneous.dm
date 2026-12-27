/*
 * Contains:
 *		Lasertag
 *		Costume
 *		Winter Coats
 *		Misc
 */

/*
 * Lasertag
 */
/obj/item/clothing/suit/bluetag
	name = "blue laser tag armour"
	gender = FEMALE
	desc = "Синяя гордость на всю станцию."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "bluetag"
	item_state = "bluetag"
	blood_overlay_type = "armor"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	allowed = list (/obj/item/gun/energy/laser/tag/blue)
	resistance_flags = NONE

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/bluetag/get_ru_names()
	return alist(
		NOMINATIVE = "синяя броня для лазертага",
		GENITIVE = "синей брони для лазертага",
		DATIVE = "синей броне для лазертага",
		ACCUSATIVE = "синюю броню для лазертага",
		INSTRUMENTAL = "синей бронёй для лазертага",
		PREPOSITIONAL = "синей броне для лазертага",
	)

/obj/item/clothing/suit/redtag
	name = "red laser tag armour"
	gender = FEMALE
	desc = "Пиу-пиу-пиу."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "redtag"
	item_state = "redtag"
	blood_overlay_type = "armor"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	allowed = list (/obj/item/gun/energy/laser/tag/red)
	resistance_flags = NONE

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/redtag/get_ru_names()
	return alist(
		NOMINATIVE = "красная броня для лазертага",
		GENITIVE = "красной брони для лазертага",
		DATIVE = "красной броне для лазертага",
		ACCUSATIVE = "красную броню для лазертага",
		INSTRUMENTAL = "красной бронёй для лазертага",
		PREPOSITIONAL = "красной броне для лазертага",
	)

/*
 * Costume
 */
/obj/item/clothing/suit/pirate_brown
	name = "brown pirate coat"
	gender = NEUTER
	desc = "Йо-хо-хо!"
	icon_state = "pirate_old"
	item_state = "pirate_old"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/pirate_brown/get_ru_names()
	return alist(
		NOMINATIVE = "коричневое пальто пирата",
		GENITIVE = "коричневого пальто пирата",
		DATIVE = "коричневому пальто пирата",
		ACCUSATIVE = "коричневое пальто пирата",
		INSTRUMENTAL = "коричневым пальто пирата",
		PREPOSITIONAL = "коричневом пальто пирата",
	)

/obj/item/clothing/suit/pirate_black
	name = "black pirate coat"
	gender = NEUTER
	desc = "Йо-хо-хо!"
	icon_state = "pirate"
	item_state = "pirate"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/pirate_black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрное пальто пирата",
		GENITIVE = "чёрного пальто пирата",
		DATIVE = "чёрному пальто пирата",
		ACCUSATIVE = "чёрное пальто пирата",
		INSTRUMENTAL = "чёрным пальто пирата",
		PREPOSITIONAL = "чёрном пальто пирата",
	)

/obj/item/clothing/suit/hgpirate
	name = "pirate captain coat"
	gender = NEUTER
	desc = "Йо-хо-хо!"
	icon_state = "hgpirate"
	item_state = "hgpirate"
	flags_inv = HIDEJUMPSUIT
	flags_inv_transparent = HIDEJUMPSUIT

/obj/item/clothing/suit/hgpirate/get_ru_names()
	return alist(
		NOMINATIVE = "пальто пиратского капитана",
		GENITIVE = "пальто пиратского капитана",
		DATIVE = "пальто пиратского капитана",
		ACCUSATIVE = "пальто пиратского капитана",
		INSTRUMENTAL = "пальто пиратского капитана",
		PREPOSITIONAL = "пальто пиратского капитана",
	)

/obj/item/clothing/suit/cyborg_suit
	name = "cyborg suit"
	desc = "Часть маскарадного костюма робота."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "death"
	item_state = "death"
	flags = CONDUCT
	fire_resist = T0C+5200
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	undyeable = TRUE

/obj/item/clothing/suit/cyborg_suit/get_ru_names()
	return alist(
		NOMINATIVE = "костюм робота",
		GENITIVE = "костюма робота",
		DATIVE = "костюму робота",
		ACCUSATIVE = "костюм робота",
		INSTRUMENTAL = "костюмом робота",
		PREPOSITIONAL = "костюме робота",
	)

/obj/item/clothing/suit/greatcoat
	name = "great coat"
	gender = FEMALE
	desc = "Нацистская военная шинель."
	icon_state = "nazi"
	item_state = "nazi"

/obj/item/clothing/suit/greatcoat/get_ru_names()
	return alist(
		NOMINATIVE = "немецкая шинель",
		GENITIVE = "немецкой шинели",
		DATIVE = "немецкой шинели",
		ACCUSATIVE = "немецкую шинель",
		INSTRUMENTAL = "немецкой шинелью",
		PREPOSITIONAL = "немецкой шинели",
	)

/obj/item/clothing/suit/johnny_coat
	name = "johnny~~ coat"
	desc = "Джонни..."
	icon_state = "johnny"
	item_state = "johnny"

/obj/item/clothing/suit/johnny_coat/get_ru_names()
	return alist(
		NOMINATIVE = "плащ Джонни",
		GENITIVE = "плаща Джонни",
		DATIVE = "плащу Джонни",
		ACCUSATIVE = "плащ Джонни",
		INSTRUMENTAL = "плащом Джонни",
		PREPOSITIONAL = "плаще Джонни",
	)

/obj/item/clothing/suit/justice
	name = "justice suit"
	desc = "Выглядит довольно нелепо."
	icon_state = "justice"
	item_state = "justice"
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT

/obj/item/clothing/suit/justice/get_ru_names()
	return alist(
		NOMINATIVE = "костюм правосудия",
		GENITIVE = "костюма правосудия",
		DATIVE = "костюму правосудия",
		ACCUSATIVE = "костюм правосудия",
		INSTRUMENTAL = "костюмом правосудия",
		PREPOSITIONAL = "костюме правосудия",
	)

/obj/item/clothing/suit/judgerobe
	name = "judge's robe"
	gender = FEMALE
	desc = "Эта мантия внушает почтение."
	icon_state = "judge"
	item_state = "judge"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	allowed = list(/obj/item/storage/fancy/cigarettes,/obj/item/stack/spacecash)
	flags_inv = HIDEJUMPSUIT

/// Keeps the custom name of the Supreme Judge robe placed on CentCom maps.
/obj/item/clothing/suit/judgerobe/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/judgerobe/get_ru_names()
	return alist(
		NOMINATIVE = "мантия судьи",
		GENITIVE = "мантии судьи",
		DATIVE = "мантии судьи",
		ACCUSATIVE = "мантию судьи",
		INSTRUMENTAL = "мантией судьи",
		PREPOSITIONAL = "мантии судьи",
	)

/obj/item/clothing/suit/wcoat
	name = "waistcoat"
	desc = "Для изысканного и смертоносного веселья."
	icon_state = "vest"
	item_state = "wcoat"
	blood_overlay_type = "armor"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/wcoat/get_ru_names()
	return alist(
		NOMINATIVE = "жилет",
		GENITIVE = "жилета",
		DATIVE = "жилету",
		ACCUSATIVE = "жилет",
		INSTRUMENTAL = "жилетом",
		PREPOSITIONAL = "жилете",
	)

/obj/item/clothing/suit/apron/overalls
	name = "coveralls"
	desc = "Комплект рабочей одежды из джинсовой ткани."
	icon_state = "overalls"
	item_state = "overalls"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS

/obj/item/clothing/suit/apron/overalls/get_ru_names()
	return alist(
		NOMINATIVE = "джинсовый полукомбинезон",
		GENITIVE = "джинсового полукомбинезона",
		DATIVE = "джинсовому полукомбинезону",
		ACCUSATIVE = "джинсовый полукомбинезон",
		INSTRUMENTAL = "джинсовым полукомбинезоном",
		PREPOSITIONAL = "джинсовом полукомбинезоне",
	)

/obj/item/clothing/suit/syndicatefake
	name = "black and red space suit replica"
	gender = FEMALE
	icon_state = "syndicate-black-red"
	item_state = "syndicate-black-red"
	desc = "Пластиковая копия скафандра Синдиката. Вы будете выглядеть как настоящий кровожадный агент! Это игрушка, для космоса не предназначена."
	w_class = WEIGHT_CLASS_NORMAL
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals/emergency_oxygen,/obj/item/toy)
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	resistance_flags = NONE
	undyeable = TRUE

/obj/item/clothing/suit/syndicatefake/get_ru_names()
	return alist(
		NOMINATIVE = "копия чёрно-красного скафандра",
		GENITIVE = "копии чёрно-красного скафандра",
		DATIVE = "копии чёрно-красного скафандра",
		ACCUSATIVE = "копию чёрно-красного скафандра",
		INSTRUMENTAL = "копией чёрно-красного скафандра",
		PREPOSITIONAL = "копии чёрно-красного скафандра",
	)

/obj/item/clothing/suit/hastur
	name = "Hastur's robes"
	gender = NEUTER
	desc = "Одежда, не предназначенная для человека."
	icon_state = "hastur"
	item_state = "hastur"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	flags_inv = HIDESHOES|HIDEJUMPSUIT

/obj/item/clothing/suit/hastur/get_ru_names()
	return alist(
		NOMINATIVE = "одеяние Хастура",
		GENITIVE = "одеяния Хастура",
		DATIVE = "одеянию Хастура",
		ACCUSATIVE = "одеяние Хастура",
		INSTRUMENTAL = "одеянием Хастура",
		PREPOSITIONAL = "одеянии Хастура",
	)

/obj/item/clothing/suit/imperium_monk
	name = "imperium monk"
	gender = FEMALE
	desc = "А ТЫ сегодня уничтожил ксеноса?"
	icon_state = "imperium_monk"
	item_state = "imperium_monk"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	flags_inv = HIDESHOES|HIDEJUMPSUIT
	allowed = list(/obj/item/storage/bible, /obj/item/nullrod, /obj/item/reagent_containers/cup/glass/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)

/obj/item/clothing/suit/imperium_monk/get_ru_names()
	return alist(
		NOMINATIVE = "мантия монаха Империума",
		GENITIVE = "мантии монаха Империума",
		DATIVE = "мантии монаха Империума",
		ACCUSATIVE = "мантию монаха Империума",
		INSTRUMENTAL = "мантией монаха Империума",
		PREPOSITIONAL = "мантии монаха Империума",
	)

/obj/item/clothing/suit/chickensuit
	name = "chicken suit"
	desc = "Костюм, созданный в незапамятные времена древней империей KFC."
	icon_state = "chickensuit"
	item_state = "chickensuit"
	body_parts_covered = UPPER_TORSO|ARMS|LOWER_TORSO|LEGS|FEET
	flags_inv = HIDESHOES|HIDEJUMPSUIT
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/chickensuit/get_ru_names()
	return alist(
		NOMINATIVE = "костюм курицы",
		GENITIVE = "костюма курицы",
		DATIVE = "костюму курицы",
		ACCUSATIVE = "костюм курицы",
		INSTRUMENTAL = "костюмом курицы",
		PREPOSITIONAL = "костюме курицы",
	)

/obj/item/clothing/suit/corgisuit
	name = "corgi suit"
	desc = "Костюм, созданный в давние времена в древней империи KFC."
	icon_state = "corgisuit"
	item_state = "chickensuit"
	body_parts_covered = UPPER_TORSO|ARMS|LOWER_TORSO|LEGS|FEET
	flags_inv = HIDEJUMPSUIT
	dog_fashion = /datum/dog_fashion/back

/obj/item/clothing/suit/corgisuit/get_ru_names()
	return alist(
		NOMINATIVE = "костюм корги",
		GENITIVE = "костюма корги",
		DATIVE = "костюму корги",
		ACCUSATIVE = "костюм корги",
		INSTRUMENTAL = "костюмом корги",
		PREPOSITIONAL = "костюме корги",
	)

/obj/item/clothing/suit/corgisuit/super_hero
	name = "super-hero corgi suit"
	desc = "Костюм, созданный в давние времена в древней империи KFC. В нём пульсирует странная сила."

/obj/item/clothing/suit/corgisuit/super_hero/get_ru_names()
	return alist(
		NOMINATIVE = "костюм супергероя-корги",
		GENITIVE = "костюма супергероя-корги",
		DATIVE = "костюму супергероя-корги",
		ACCUSATIVE = "костюм супергероя-корги",
		INSTRUMENTAL = "костюмом супергероя-корги",
		PREPOSITIONAL = "костюме супергероя-корги",
	)

/obj/item/clothing/suit/corgisuit/super_hero/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/suit/corgisuit/super_hero/en
	name = "super-hero E-N suit"
	icon_state = "ensuit"

/obj/item/clothing/suit/corgisuit/super_hero/en/get_ru_names()
	return alist(
		NOMINATIVE = "костюм супергероя E-N",
		GENITIVE = "костюма супергероя E-N",
		DATIVE = "костюму супергероя E-N",
		ACCUSATIVE = "костюм супергероя E-N",
		INSTRUMENTAL = "костюмом супергероя E-N",
		PREPOSITIONAL = "костюме супергероя E-N",
	)

/obj/item/clothing/suit/corgisuit/super_hero/en/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/clothing/suit/corgisuit/super_hero/en/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/suit/corgisuit/super_hero/en/process()
	if(prob(2))
		for(var/obj/object in orange(2, src))
			if(!object.anchored && (object.flags & CONDUCT))
				step_towards(object, src)
		for(var/mob/living/silicon/robot in orange(2,src))
			if(isAI(robot))
				continue
			step_towards(robot, src)
		for(var/mob/living/carbon/human/machine/IPC in orange(2,src))
			step_towards(IPC, src)

/obj/item/clothing/suit/monkeysuit
	name = "monkey suit"
	desc = "Костюм, превращающий владельца в подобие примата."
	icon_state = "monkeysuit"
	item_state = "monkeysuit"
	body_parts_covered = UPPER_TORSO|ARMS|LOWER_TORSO|LEGS|FEET|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAIL

/obj/item/clothing/suit/monkeysuit/get_ru_names()
	return alist(
		NOMINATIVE = "костюм обезьяны",
		GENITIVE = "костюма обезьяны",
		DATIVE = "костюму обезьяны",
		ACCUSATIVE = "костюм обезьяны",
		INSTRUMENTAL = "костюмом обезьяны",
		PREPOSITIONAL = "костюме обезьяны",
	)

/obj/item/clothing/suit/holidaypriest
	name = "holiday priest"
	gender = FEMALE
	desc = "Славный праздник, сын мой."
	icon_state = "holidaypriest"
	item_state = "holidaypriest"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	flags_inv = HIDEJUMPSUIT
	allowed = list(/obj/item/storage/bible, /obj/item/nullrod, /obj/item/reagent_containers/cup/glass/bottle/holywater, /obj/item/storage/fancy/candle_box, /obj/item/candle, /obj/item/tank/internals/emergency_oxygen)

/obj/item/clothing/suit/holidaypriest/get_ru_names()
	return alist(
		NOMINATIVE = "мантия священника",
		GENITIVE = "мантии священника",
		DATIVE = "мантии священника",
		ACCUSATIVE = "мантию священника",
		INSTRUMENTAL = "мантией священника",
		PREPOSITIONAL = "мантии священника",
	)

/obj/item/clothing/suit/cardborg
	name = "cardborg suit"
	desc = "Обычная картонная коробка с отверстиями по бокам."
	icon_state = "cardborg"
	item_state = "cardborg"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	flags_inv = HIDEJUMPSUIT
	species_disguise = "High-tech robot"
	dog_fashion = /datum/dog_fashion/back

/obj/item/clothing/suit/cardborg/get_ru_names()
	return alist(
		NOMINATIVE = "костюм картборга",
		GENITIVE = "костюма картборга",
		DATIVE = "костюму картборга",
		ACCUSATIVE = "костюм картборга",
		INSTRUMENTAL = "костюмом картборга",
		PREPOSITIONAL = "костюме картборга",
	)

/obj/item/clothing/suit/cardborg/equipped(mob/living/user, slot, initial = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_CLOTH_OUTER)
		disguise(user)

/obj/item/clothing/suit/cardborg/dropped(mob/living/user, slot, silent = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_CLOTH_OUTER)
		user.remove_alt_appearance("standard_borg_disguise")

/obj/item/clothing/suit/cardborg/proc/disguise(mob/living/carbon/human/H, obj/item/clothing/head/cardborg/borghead)
	if(istype(H))
		if(!borghead)
			borghead = H.head
		if(istype(borghead, /obj/item/clothing/head/cardborg)) //why is this done this way? because equipped() is called BEFORE THE ITEM IS IN THE SLOT WHYYYY
			var/image/I = image(icon = 'icons/mob/robots.dmi' , icon_state = "robot", loc = H)
			I.override = 1
			I.overlays += image(icon = 'icons/mob/robots.dmi' , icon_state = "eyes-robot") //gotta look realistic
			add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/silicons, "standard_borg_disguise", I) //you look like a robot to robots! (including yourself because you're totally a robot)

/obj/item/clothing/suit/snowman
	name = "snowman outfit"
	desc = "Два белых шара, покрытые блестящей мишурой. Праздник к нам приходит."
	icon_state = "snowman"
	item_state = "snowman"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	flags_inv = HIDEJUMPSUIT

/obj/item/clothing/suit/snowman/get_ru_names()
	return alist(
		NOMINATIVE = "костюм снеговика",
		GENITIVE = "костюма снеговика",
		DATIVE = "костюму снеговика",
		ACCUSATIVE = "костюм снеговика",
		INSTRUMENTAL = "костюмом снеговика",
		PREPOSITIONAL = "костюме снеговика",
	)

/obj/item/clothing/suit/hooded/carp_costume
	name = "carp costume"
	desc = "Костюм из \"искусственной\" чешуи карпа. Попахивает."
	icon_state = "carp_casual"
	item_state = "labcoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	cold_protection = UPPER_TORSO|LOWER_TORSO|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT	//Space carp like space, so you should too
	allowed = list(/obj/item/tank/internals/emergency_oxygen)
	hoodtype = /obj/item/clothing/head/hooded/carp_hood
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/hooded/carp_costume/get_ru_names()
	return alist(
		NOMINATIVE = "костюм карпа",
		GENITIVE = "костюма карпа",
		DATIVE = "костюму карпа",
		ACCUSATIVE = "костюм карпа",
		INSTRUMENTAL = "костюмом карпа",
		PREPOSITIONAL = "костюме карпа",
	)

/obj/item/clothing/head/hooded/carp_hood
	name = "carp hood"
	desc = "Капюшон от костюма карпа."
	icon_state = "carp_casual"
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	flags_inv = HIDEHEADSETS|HIDEHAIR

/obj/item/clothing/head/hooded/carp_hood/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон карпа",
		GENITIVE = "капюшона карпа",
		DATIVE = "капюшону карпа",
		ACCUSATIVE = "капюшон карпа",
		INSTRUMENTAL = "капюшоном карпа",
		PREPOSITIONAL = "капюшоне карпа",
	)

/obj/item/clothing/suit/hooded/salmon_costume
	name = "salmon suit"
	desc = "Костюм из настоящей лососёвой чешуи. Ужасно пахнет!"
	icon_state = "salmon"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	allowed = list(/obj/item/fish/salmon, /obj/item/fish_eggs/salmon)
	hoodtype = /obj/item/clothing/head/hooded/salmon_hood

/obj/item/clothing/suit/hooded/salmon_costume/get_ru_names()
	return alist(
		NOMINATIVE = "костюм лосося",
		GENITIVE = "костюма лосося",
		DATIVE = "костюму лосося",
		ACCUSATIVE = "костюм лосося",
		INSTRUMENTAL = "костюмом лосося",
		PREPOSITIONAL = "костюме лосося",
	)

/obj/item/clothing/head/hooded/salmon_hood
	name = "salmon hood"
	desc = "Капюшон от костюма лосося."
	icon_state = "salmon"
	flags_inv = HIDEHEADSETS|HIDEHAIR

/obj/item/clothing/head/hooded/salmon_hood/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон лосося",
		GENITIVE = "капюшона лосося",
		DATIVE = "капюшону лосося",
		ACCUSATIVE = "капюшон лосося",
		INSTRUMENTAL = "капюшоном лосося",
		PREPOSITIONAL = "капюшоне лосося",
	)

/obj/item/clothing/suit/hooded/bee_costume // It's Hip!
	name = "bee costume"
	desc = "Побудь настоящей королевой!"
	icon_state = "bee"
	item_state = "labcoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	clothing_flags = THICKMATERIAL
	hoodtype = /obj/item/clothing/head/hooded/bee_hood

/obj/item/clothing/suit/hooded/bee_costume/get_ru_names()
	return alist(
		NOMINATIVE = "костюм пчелы",
		GENITIVE = "костюма пчелы",
		DATIVE = "костюму пчелы",
		ACCUSATIVE = "костюм пчелы",
		INSTRUMENTAL = "костюмом пчелы",
		PREPOSITIONAL = "костюме пчелы",
	)

/obj/item/clothing/head/hooded/bee_hood
	name = "bee hood"
	desc = "Капюшон от костюма пчелы."
	icon_state = "bee"
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEHEADSETS|HIDEHAIR

/obj/item/clothing/head/hooded/bee_hood/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон пчелы",
		GENITIVE = "капюшона пчелы",
		DATIVE = "капюшону пчелы",
		ACCUSATIVE = "капюшон пчелы",
		INSTRUMENTAL = "капюшоном пчелы",
		PREPOSITIONAL = "капюшоне пчелы",
	)

/obj/item/clothing/suit/bloated_human	//OH MY GOD WHAT HAVE YOU DONE!?!?!?
	name = "bloated human suit"
	desc = "Ужасный раздутый костюм из человеческой кожи."
	icon_state = "lingspacesuit"
	item_state = "lingspacesuit"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/bloated_human/get_ru_names()
	return alist(
		NOMINATIVE = "костюм из человеческой кожи",
		GENITIVE = "костюма из человеческой кожи",
		DATIVE = "костюму из человеческой кожи",
		ACCUSATIVE = "костюм из человеческой кожи",
		INSTRUMENTAL = "костюмом из человеческой кожи",
		PREPOSITIONAL = "костюме из человеческой кожи",
	)

/obj/item/clothing/suit/draculacoat // Bleh!
	name = "transylvanian coat"
	gender = NEUTER
	desc = "<i>Что такое космонавт? Жалкая кучка секретов.</i>"
	icon_state = "draculacoat"
	item_state = "draculacoat"

/obj/item/clothing/suit/draculacoat/get_ru_names()
	return alist(
		NOMINATIVE = "пальто из Трансильвании",
		GENITIVE = "пальто из Трансильвании",
		DATIVE = "пальто из Трансильвании",
		ACCUSATIVE = "пальто из Трансильвании",
		INSTRUMENTAL = "пальто из Трансильвании",
		PREPOSITIONAL = "пальто из Трансильвании",
	)

/*
 * Winter Coats
 */

/obj/item/clothing/suit/hooded/wintercoat
	name = "winter coat"
	gender = FEMALE
	desc = "Тяжёлая куртка из \"синтетического\" меха животных."
	icon_state = "wintercoat"
	item_state = "coatwinter"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	cold_protection = UPPER_TORSO|LOWER_TORSO|ARMS
	min_cold_protection_temperature = COAT_MIN_TEMP_PROTECT
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 10, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/toy, /obj/item/storage/fancy/cigarettes, /obj/item/lighter)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/wintercoat/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/hooded/wintercoat::name)
		return ..()
	return alist(
		NOMINATIVE = "зимняя куртка",
		GENITIVE = "зимней куртки",
		DATIVE = "зимней куртке",
		ACCUSATIVE = "зимнюю куртку",
		INSTRUMENTAL = "зимней курткой",
		PREPOSITIONAL = "зимней куртке",
	)

/obj/item/clothing/head/hooded/winterhood
	name = "winter hood"
	desc = "Капюшон тяжёлой зимней куртки."
	icon_state = "winterhood"
	cold_protection = HEAD
	min_cold_protection_temperature = COAT_HOOD_MIN_TEMP_PROTECT
	flags_inv = HIDEHEADSETS|HIDEHAIR

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/hooded/winterhood/get_ru_names()
	return alist(
		NOMINATIVE = "зимний капюшон",
		GENITIVE = "зимнего капюшона",
		DATIVE = "зимнему капюшону",
		ACCUSATIVE = "зимний капюшон",
		INSTRUMENTAL = "зимним капюшоном",
		PREPOSITIONAL = "зимнем капюшоне",
	)

/obj/item/clothing/suit/hooded/wintercoat/captain
	name = "captain's winter coat"
	icon_state = "wintercoat_captain"
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "coatcaptain"
	armor = list(MELEE = 25, BULLET = 30, LASER = 30, ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 0, ACID = 50)
	allowed = list(/obj/item/gun/energy, /obj/item/reagent_containers/spray/pepper, /obj/item/gun/projectile, /obj/item/ammo_box,/obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/flashlight/seclite)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/captain

/obj/item/clothing/suit/hooded/wintercoat/captain/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка капитана",
		GENITIVE = "зимней куртки капитана",
		DATIVE = "зимней куртке капитана",
		ACCUSATIVE = "зимнюю куртку капитана",
		INSTRUMENTAL = "зимней курткой капитана",
		PREPOSITIONAL = "зимней куртке капитана",
	)

/obj/item/clothing/head/hooded/winterhood/captain
	icon_state = "winterhood_captain"

/obj/item/clothing/suit/hooded/wintercoat/security
	name = "security winter coat"
	icon_state = "wintercoat_sec"
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "coatsecurity"
	armor = list(MELEE = 15, BULLET = 10, LASER = 15, ENERGY = 5, BOMB = 15, BIO = 0, FIRE = 30, ACID = 30)
	allowed = list(/obj/item/gun/energy, /obj/item/reagent_containers/spray/pepper, /obj/item/gun/projectile, /obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/restraints/handcuffs, /obj/item/flashlight/seclite)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/security

/obj/item/clothing/suit/hooded/wintercoat/security/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка СБ",
		GENITIVE = "зимней куртки СБ",
		DATIVE = "зимней куртке СБ",
		ACCUSATIVE = "зимнюю куртку СБ",
		INSTRUMENTAL = "зимней курткой СБ",
		PREPOSITIONAL = "зимней куртке СБ",
	)

/obj/item/clothing/head/hooded/winterhood/security
	icon_state = "winterhood_sec"

/obj/item/clothing/suit/hooded/wintercoat/security/hos
	name = "head of securiry winter coat"
	icon_state = "wintercoat_hos"
	item_state = "coathos"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/security/hos

/obj/item/clothing/suit/hooded/wintercoat/security/hos/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка главы службы безопасности",
		GENITIVE = "зимней куртки главы службы безопасности",
		DATIVE = "зимней куртке главы службы безопасности",
		ACCUSATIVE = "зимнюю куртку главы службы безопасности",
		INSTRUMENTAL = "зимней курткой главы службы безопасности",
		PREPOSITIONAL = "зимней куртке главы службы безопасности",
	)

/obj/item/clothing/head/hooded/winterhood/security/hos
	icon_state = "winterhood_hos"

/obj/item/clothing/suit/hooded/wintercoat/medical
	name = "medical winter coat"
	icon_state = "wintercoat_med"
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "coatmedical"
	allowed = list(/obj/item/analyzer, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/reagent_containers/applicator,/obj/item/healthanalyzer,/obj/item/flashlight/pen, /obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/baton/telescopic, /obj/item/stack/medical, /obj/item/reagent_containers/food/pill, /obj/item/rad_laser)
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 50, FIRE = 0, ACID = 45)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/medical

/obj/item/clothing/suit/hooded/wintercoat/medical/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя медицинская куртка",
		GENITIVE = "зимней медицинской куртки",
		DATIVE = "зимней медицинской куртке",
		ACCUSATIVE = "зимнюю медицинскую куртку",
		INSTRUMENTAL = "зимней медицинской курткой",
		PREPOSITIONAL = "зимней медицинской куртке",
	)

/obj/item/clothing/head/hooded/winterhood/medical
	icon_state = "winterhood_med"

/obj/item/clothing/suit/hooded/wintercoat/medical/cmo
	name = "chief medical officer winter coat"
	icon_state = "wintercoat_cmo"
	item_state = "coatcmo"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/medical/cmo

/obj/item/clothing/suit/hooded/wintercoat/medical/cmo/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка главного врача",
		GENITIVE = "зимней куртки главного врача",
		DATIVE = "зимней куртке главного врача",
		ACCUSATIVE = "зимнюю куртку главного врача",
		INSTRUMENTAL = "зимней курткой главного врача",
		PREPOSITIONAL = "зимней куртке главного врача",
	)

/obj/item/clothing/head/hooded/winterhood/medical/cmo
	icon_state = "winterhood_cmo"

/obj/item/clothing/suit/hooded/wintercoat/medical/science
	name = "science winter coat"
	icon_state = "wintercoat_sci"
	item_state = "coatscience"
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 10, bio = 0, fire = 0, acid = 0)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/science

/obj/item/clothing/suit/hooded/wintercoat/medical/science/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка научного отдела",
		GENITIVE = "зимней куртки научного отдела",
		DATIVE = "зимней куртке научного отдела",
		ACCUSATIVE = "зимнюю куртку научного отдела",
		INSTRUMENTAL = "зимней курткой научного отдела",
		PREPOSITIONAL = "зимней куртке научного отдела",
	)

/obj/item/clothing/head/hooded/winterhood/science
	icon_state = "winterhood_sci"

/obj/item/clothing/suit/hooded/wintercoat/medical/science/rd
	name = "research director winter coat"
	icon_state = "wintercoat_rd"
	item_state = "coatrd"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/science/rd

/obj/item/clothing/suit/hooded/wintercoat/medical/science/rd/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка директора исследований",
		GENITIVE = "зимней куртки директора исследований",
		DATIVE = "зимней куртке директора исследований",
		ACCUSATIVE = "зимнюю куртку директора исследований",
		INSTRUMENTAL = "зимней курткой директора исследований",
		PREPOSITIONAL = "зимней куртке директора исследований",
	)

/obj/item/clothing/head/hooded/winterhood/science/rd
	icon_state = "winterhood_rd"

/obj/item/clothing/suit/hooded/wintercoat/engineering
	name = "engineering winter coat"
	icon_state = "wintercoat_engi"
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "coatengineer"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 30, ACID = 45)
	allowed = list(/obj/item/flashlight, /obj/item/t_scanner, /obj/item/tank/internals/emergency_oxygen, /obj/item/rcd, /obj/item/rpd)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/engineering

/obj/item/clothing/suit/hooded/wintercoat/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя инженерная куртка",
		GENITIVE = "зимней инженерной куртки",
		DATIVE = "зимней инженерной куртке",
		ACCUSATIVE = "зимнюю инженерную куртку",
		INSTRUMENTAL = "зимней инженерной курткой",
		PREPOSITIONAL = "зимней инженерной куртке",
	)

/obj/item/clothing/head/hooded/winterhood/engineering
	icon_state = "winterhood_engi"

/obj/item/clothing/suit/hooded/wintercoat/engineering/atmos
	name = "atmospherics winter coat"
	icon_state = "wintercoat_atmos"
	item_state = "coatatmos"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/engineering/atmos

/obj/item/clothing/suit/hooded/wintercoat/engineering/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка атмосферного техника",
		GENITIVE = "зимней куртки атмосферного техника",
		DATIVE = "зимней куртке атмосферного техника",
		ACCUSATIVE = "зимнюю куртку атмосферного техника",
		INSTRUMENTAL = "зимней курткой атмосферного техника",
		PREPOSITIONAL = "зимней куртке атмосферного техника",
	)

/obj/item/clothing/head/hooded/winterhood/engineering/atmos
	icon_state = "winterhood_atmos"

/obj/item/clothing/suit/hooded/wintercoat/engineering/ce
	name = "chief engineer winter coat"
	icon_state = "wintercoat_ce"
	item_state = "coatce"
	hoodtype = /obj/item/clothing/head/hooded/winterhood/engineering/ce

/obj/item/clothing/suit/hooded/wintercoat/engineering/ce/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка главного инженера",
		GENITIVE = "зимней куртки главного инженера",
		DATIVE = "зимней куртке главного инженера",
		ACCUSATIVE = "зимнюю куртку главного инженера",
		INSTRUMENTAL = "зимней курткой главного инженера",
		PREPOSITIONAL = "зимней куртке главного инженера",
	)

/obj/item/clothing/head/hooded/winterhood/engineering/ce
	icon_state = "winterhood_ce"

/obj/item/clothing/suit/hooded/wintercoat/hydro
	name = "hydroponics winter coat"
	desc = "Тёплая куртка из синтетического меха."
	icon_state = "wintercoat_hydro"
	item_state = "coathydro"
	allowed = list(/obj/item/reagent_containers/spray/plantbgone,/obj/item/plant_analyzer,/obj/item/seeds,/obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/cultivator,/obj/item/reagent_containers/spray/pestspray,/obj/item/hatchet,/obj/item/storage/bag/plants)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/hydro

/obj/item/clothing/suit/hooded/wintercoat/hydro/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка ботаника",
		GENITIVE = "зимней куртки ботаника",
		DATIVE = "зимней куртке ботаника",
		ACCUSATIVE = "зимнюю куртку ботаника",
		INSTRUMENTAL = "зимней курткой ботаника",
		PREPOSITIONAL = "зимней куртке ботаника",
	)

/obj/item/clothing/head/hooded/winterhood/hydro
	desc = "Капюшон зимней куртки."
	icon_state = "winterhood_hydro"

/obj/item/clothing/head/hooded/winterhood/hydro/get_ru_names()
	return alist(
		NOMINATIVE = "зимний капюшон ботаника",
		GENITIVE = "зимнего капюшона ботаника",
		DATIVE = "зимнему капюшону ботаника",
		ACCUSATIVE = "зимний капюшон ботаника",
		INSTRUMENTAL = "зимним капюшоном ботаника",
		PREPOSITIONAL = "зимнем капюшоне ботаника",
	)

/obj/item/clothing/suit/hooded/wintercoat/cargo
	name = "cargo winter coat"
	desc = "Тёплая куртка из синтетического меха."
	icon_state = "wintercoat_cargo"
	item_state = "coatcargo"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/storage/fancy/cigarettes, /obj/item/clothing/mask/cigarette, /obj/item/lighter, /obj/item/rcs, /obj/item/stack/packageWrap, /obj/item/stack/wrapping_paper, /obj/item/destTagger, /obj/item/pen, /obj/item/paper, /obj/item/stamp)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/cargo

/obj/item/clothing/suit/hooded/wintercoat/cargo/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/hooded/wintercoat/cargo::name)
		return ..()
	return alist(
		NOMINATIVE = "зимняя куртка грузчика",
		GENITIVE = "зимней куртки грузчика",
		DATIVE = "зимней куртке грузчика",
		ACCUSATIVE = "зимнюю куртку грузчика",
		INSTRUMENTAL = "зимней курткой грузчика",
		PREPOSITIONAL = "зимней куртке грузчика",
	)

/obj/item/clothing/head/hooded/winterhood/cargo
	desc = "Капюшон зимней куртки."
	icon_state = "winterhood_cargo"

/obj/item/clothing/head/hooded/winterhood/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "зимний капюшон грузчика",
		GENITIVE = "зимнего капюшона грузчика",
		DATIVE = "зимнему капюшону грузчика",
		ACCUSATIVE = "зимний капюшон грузчика",
		INSTRUMENTAL = "зимним капюшоном грузчика",
		PREPOSITIONAL = "зимнем капюшоне грузчика",
	)

/obj/item/clothing/suit/hooded/wintercoat/miner
	name = "mining winter coat"
	desc = "Тёплая куртка из синтетического меха."
	icon_state = "wintercoat_miner"
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "coatminer"
	allowed = ALLOWED_MINING_SUIT_ITEMS
	armor = list(MELEE = 30, BULLET = 20, LASER = 20, ENERGY = 20, BOMB = 50, BIO = 100, FIRE = 50, ACID = 50)
	resistance_flags = FIRE_PROOF
	hoodtype = /obj/item/clothing/head/hooded/winterhood/miner

/obj/item/clothing/suit/hooded/wintercoat/miner/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка шахтёра",
		GENITIVE = "зимней куртки шахтёра",
		DATIVE = "зимней куртке шахтёра",
		ACCUSATIVE = "зимнюю куртку шахтёра",
		INSTRUMENTAL = "зимней курткой шахтёра",
		PREPOSITIONAL = "зимней куртке шахтёра",
	)

/obj/item/clothing/head/hooded/winterhood/miner
	desc = "Капюшон зимней куртки."
	icon_state = "winterhood_miner"
	armor = list(MELEE = 30, BULLET = 20, LASER = 20, ENERGY = 20, BOMB = 50, BIO = 100, FIRE = 50, ACID = 50)
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/hooded/winterhood/miner/get_ru_names()
	return alist(
		NOMINATIVE = "зимний капюшон шахтёра",
		GENITIVE = "зимнего капюшона шахтёра",
		DATIVE = "зимнему капюшону шахтёра",
		ACCUSATIVE = "зимний капюшон шахтёра",
		INSTRUMENTAL = "зимним капюшоном шахтёра",
		PREPOSITIONAL = "зимнем капюшоне шахтёра",
	)

/obj/item/clothing/suit/hooded/wintercoat/hop
	name = "head of personel winter coat"
	icon_state = "wintercoat_hop"
	item_state = "coathop"
	armor = list(MELEE = 15, BULLET = 10, LASER = 15, ENERGY = 5, BOMB = 15, BIO = 0, FIRE = 30, ACID = 30)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/hop

/obj/item/clothing/suit/hooded/wintercoat/hop/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка главы персонала",
		GENITIVE = "зимней куртки главы персонала",
		DATIVE = "зимней куртке главы персонала",
		ACCUSATIVE = "зимнюю куртку главы персонала",
		INSTRUMENTAL = "зимней курткой главы персонала",
		PREPOSITIONAL = "зимней куртке главы персонала",
	)

/obj/item/clothing/head/hooded/winterhood/hop
	icon_state = "winterhood_hop"

/obj/item/clothing/suit/hooded/wintercoat/cargo/qm
	name = "quartermaster winter coat"
	icon_state = "wintercoat_qm"
	item_state = "coatqm"
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/storage/fancy/cigarettes, /obj/item/clothing/mask/cigarette, /obj/item/lighter, /obj/item/rcs, /obj/item/stack/packageWrap, /obj/item/stack/wrapping_paper, /obj/item/destTagger, /obj/item/pen, /obj/item/paper, /obj/item/stamp, /obj/item/gun/projectile/shotgun)
	hoodtype = /obj/item/clothing/head/hooded/winterhood/qm

/obj/item/clothing/suit/hooded/wintercoat/cargo/qm/get_ru_names()
	return alist(
		NOMINATIVE = "зимняя куртка квартирмейстера",
		GENITIVE = "зимней куртки квартирмейстера",
		DATIVE = "зимней куртке квартирмейстера",
		ACCUSATIVE = "зимнюю куртку квартирмейстера",
		INSTRUMENTAL = "зимней курткой квартирмейстера",
		PREPOSITIONAL = "зимней куртке квартирмейстера",
	)

/obj/item/clothing/head/hooded/winterhood/qm
	desc = "Капюшон зимней куртки."
	icon_state = "winterhood_qm"

/obj/item/clothing/head/hooded/winterhood/qm/get_ru_names()
	return alist(
		NOMINATIVE = "зимний капюшон квартирмейстера",
		GENITIVE = "зимнего капюшона квартирмейстера",
		DATIVE = "зимнему капюшону квартирмейстера",
		ACCUSATIVE = "зимний капюшон квартирмейстера",
		INSTRUMENTAL = "зимним капюшоном квартирмейстера",
		PREPOSITIONAL = "зимнем капюшоне квартирмейстера",
	)

/*
 * Misc
 */

//hoodies
/obj/item/clothing/suit/hooded/hoodie
	name = "black hoodie"
	gender = FEMALE
	desc = "Толстовка с капюшоном. У большинства толстовок с капюшоном он есть."
	icon_state = "black_hoodie"
	item_state = "blueshieldcoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen)
	hoodtype = /obj/item/clothing/head/hooded/hood
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/hoodie/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/hooded/hoodie::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрная толстовка",
		GENITIVE = "чёрной толстовки",
		DATIVE = "чёрной толстовке",
		ACCUSATIVE = "чёрную толстовку",
		INSTRUMENTAL = "чёрной толстовкой",
		PREPOSITIONAL = "чёрной толстовке",
	)

/obj/item/clothing/head/hooded/hood
	name = "black hood"
	desc = "Капюшон от толстовки."
	icon_state = "blackhood"
	cold_protection = HEAD
	flags_inv = HIDEHEADSETS|HIDEHAIR

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/hooded/hood/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hooded/hood::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрный капюшон",
		GENITIVE = "чёрного капюшона",
		DATIVE = "чёрному капюшону",
		ACCUSATIVE = "чёрный капюшон",
		INSTRUMENTAL = "чёрным капюшоном",
		PREPOSITIONAL = "чёрном капюшоне",
	)

/obj/item/clothing/head/hooded/hood/blue
	icon_state = "bluehood"

/obj/item/clothing/head/hooded/hood/white
	icon_state = "whitehood"

/obj/item/clothing/suit/hooded/hoodie/blue
	name = "blue hoodie"
	icon_state = "blue_hoodie"
	hoodtype = /obj/item/clothing/head/hooded/hood/blue

/obj/item/clothing/suit/hooded/hoodie/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синяя толстовка",
		GENITIVE = "синей толстовки",
		DATIVE = "синей толстовке",
		ACCUSATIVE = "синюю толстовку",
		INSTRUMENTAL = "синей толстовкой",
		PREPOSITIONAL = "синей толстовке",
	)

/obj/item/clothing/suit/hooded/hoodie/mit
	name = "Martian Institute of Technology hoodie"
	desc = "Толстовка Марсианского технологического института, которой гордятся студенты и выпускники. На спине буквы MIT."
	icon_state = "mit_hoodie"

/obj/item/clothing/suit/hooded/hoodie/mit/get_ru_names()
	return alist(
		NOMINATIVE = "толстовка МТИ",
		GENITIVE = "толстовки МТИ",
		DATIVE = "толстовке МТИ",
		ACCUSATIVE = "толстовку МТИ",
		INSTRUMENTAL = "толстовкой МТИ",
		PREPOSITIONAL = "толстовке МТИ",
	)

/obj/item/clothing/suit/hooded/hoodie/cut
	name = "Canaan University of Technology hoodie"
	desc = "Яркая толстовка с эмблемой Ханаанского технологического университета спереди."
	icon_state = "cut_hoodie"
	hoodtype = /obj/item/clothing/head/hooded/hood/white

/obj/item/clothing/suit/hooded/hoodie/cut/get_ru_names()
	return alist(
		NOMINATIVE = "толстовка Ханаанского технологического университета",
		GENITIVE = "толстовки Ханаанского технологического университета",
		DATIVE = "толстовке Ханаанского технологического университета",
		ACCUSATIVE = "толстовку Ханаанского технологического университета",
		INSTRUMENTAL = "толстовкой Ханаанского технологического университета",
		PREPOSITIONAL = "толстовке Ханаанского технологического университета",
	)

/obj/item/clothing/suit/hooded/hoodie/lam
	name = "Lunar Academy of Medicine hoodie"
	desc = "Яркая толстовка с эмблемой Лунной медицинской академии на спине."
	icon_state = "lam_hoodie"
	hoodtype = /obj/item/clothing/head/hooded/hood/white

/obj/item/clothing/suit/hooded/hoodie/lam/get_ru_names()
	return alist(
		NOMINATIVE = "толстовка Лунной медицинской академии",
		GENITIVE = "толстовки Лунной медицинской академии",
		DATIVE = "толстовке Лунной медицинской академии",
		ACCUSATIVE = "толстовку Лунной медицинской академии",
		INSTRUMENTAL = "толстовкой Лунной медицинской академии",
		PREPOSITIONAL = "толстовке Лунной медицинской академии",
	)

/obj/item/clothing/suit/hooded/hoodie/nt
	name = "Nanotrasen hoodie"
	desc = "Синяя толстовка с эмблемой \"Нанотрейзен\" на спине."
	icon_state = "nt_hoodie"
	hoodtype = /obj/item/clothing/head/hooded/hood/blue

/obj/item/clothing/suit/hooded/hoodie/nt/get_ru_names()
	return alist(
		NOMINATIVE = "толстовка \"Нанотрейзен\"",
		GENITIVE = "толстовки \"Нанотрейзен\"",
		DATIVE = "толстовке \"Нанотрейзен\"",
		ACCUSATIVE = "толстовку \"Нанотрейзен\"",
		INSTRUMENTAL = "толстовкой \"Нанотрейзен\"",
		PREPOSITIONAL = "толстовке \"Нанотрейзен\"",
	)

/obj/item/clothing/suit/hooded/hoodie/tp
	name = "Tharsis Polytech hoodie"
	desc = "Тёмная толстовка с эмблемой Тарсийского политехнического института на спине."
	icon_state = "tp_hoodie"

/obj/item/clothing/suit/hooded/hoodie/tp/get_ru_names()
	return alist(
		NOMINATIVE = "толстовка Тарсийского политеха",
		GENITIVE = "толстовки Тарсийского политеха",
		DATIVE = "толстовке Тарсийского политеха",
		ACCUSATIVE = "толстовку Тарсийского политеха",
		INSTRUMENTAL = "толстовкой Тарсийского политеха",
		PREPOSITIONAL = "толстовке Тарсийского политеха",
	)

/obj/item/clothing/suit/straight_jacket
	name = "straight jacket"
	gender = FEMALE
	desc = "Рубашка, полностью сковывающая движения владельца."
	icon_state = "straight_jacket"
	item_state = "straight_jacket"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	strip_delay = 6 SECONDS
	breakout_time = 5 MINUTES
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/straight_jacket/get_ru_names()
	return alist(
		NOMINATIVE = "смирительная рубашка",
		GENITIVE = "смирительной рубашки",
		DATIVE = "смирительной рубашке",
		ACCUSATIVE = "смирительную рубашку",
		INSTRUMENTAL = "смирительной рубашкой",
		PREPOSITIONAL = "смирительной рубашке",
	)

/obj/item/clothing/suit/ianshirt
	name = "worn shirt"
	gender = FEMALE
	desc = "Старая, на удивление удобная футболка с изображением Иана. Не то чтобы она обнимает владельца, но ощущение похожее. Хороша для сна."
	icon_state = "ianshirt"
	item_state = "ianshirt"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/ianshirt/get_ru_names()
	return alist(
		NOMINATIVE = "потёртая футболка",
		GENITIVE = "потёртой футболки",
		DATIVE = "потёртой футболке",
		ACCUSATIVE = "потёртую футболку",
		INSTRUMENTAL = "потёртой футболкой",
		PREPOSITIONAL = "потёртой футболке",
	)

//pyjamas
//originally intended to be pinstripes >.>

/obj/item/clothing/under/bluepyjamas
	name = "blue pyjamas"
	gender = FEMALE
	desc = "Немного старомодная одежда для сна."
	icon_state = "blue_pyjamas"
	item_state = "blue_pyjamas"

/obj/item/clothing/under/bluepyjamas/get_ru_names()
	return alist(
		NOMINATIVE = "синяя пижама",
		GENITIVE = "синей пижамы",
		DATIVE = "синей пижаме",
		ACCUSATIVE = "синюю пижаму",
		INSTRUMENTAL = "синей пижамой",
		PREPOSITIONAL = "синей пижаме",
	)

/obj/item/clothing/under/redpyjamas
	name = "red pyjamas"
	gender = FEMALE
	desc = "Немного старомодная одежда для сна."
	icon_state = "red_pyjamas"
	item_state = "red_pyjamas"

/obj/item/clothing/under/redpyjamas/get_ru_names()
	return alist(
		NOMINATIVE = "красная пижама",
		GENITIVE = "красной пижамы",
		DATIVE = "красной пижаме",
		ACCUSATIVE = "красную пижаму",
		INSTRUMENTAL = "красной пижамой",
		PREPOSITIONAL = "красной пижаме",
	)

//coats

/obj/item/clothing/suit/leathercoat
	name = "leather coat"
	desc = "Длинный плотный плащ из чёрной кожи."
	icon_state = "leathercoat"
	item_state = "leathercoat"
	resistance_flags = FIRE_PROOF
	armor = list(melee = 10, bullet = 5, laser = 10, energy = 15, bomb = 15, bio = 0, fire = 15, acid = 15)

/obj/item/clothing/suit/leathercoat/get_ru_names()
	return alist(
		NOMINATIVE = "кожаный плащ",
		GENITIVE = "кожаного плаща",
		DATIVE = "кожаному плащу",
		ACCUSATIVE = "кожаный плащ",
		INSTRUMENTAL = "кожаным плащом",
		PREPOSITIONAL = "кожаном плаще",
	)

/obj/item/clothing/suit/storage/browntrenchcoat
	name = "brown trench coat"
	desc = "Заставляет выделяться, хотя такие обычно носят для маскировки. Хорошая попытка слиться с толпой!"
	icon_state = "brtrenchcoat"
	item_state = "brtrenchcoat"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/browntrenchcoat/get_ru_names()
	return alist(
		NOMINATIVE = "коричневый тренч",
		GENITIVE = "коричневого тренча",
		DATIVE = "коричневому тренчу",
		ACCUSATIVE = "коричневый тренч",
		INSTRUMENTAL = "коричневым тренчем",
		PREPOSITIONAL = "коричневом тренче",
	)

/obj/item/clothing/suit/storage/blacktrenchcoat
	name = "black trench coat"
	desc = "Этот оттенок чёрного придаёт вам немного зловещий вид. Для любителей мафиозного стиля."
	icon_state = "bltrenchcoat"
	item_state = "bltrenchcoat"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)
	armor = list(melee = 5, bullet = 5, laser = 10, energy = 10, bomb = 15, bio = 0, fire = 10, acid = 10)

/obj/item/clothing/suit/storage/blacktrenchcoat/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/storage/blacktrenchcoat::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрный тренч",
		GENITIVE = "чёрного тренча",
		DATIVE = "чёрному тренчу",
		ACCUSATIVE = "чёрный тренч",
		INSTRUMENTAL = "чёрным тренчем",
		PREPOSITIONAL = "чёрном тренче",
	)

/obj/item/clothing/suit/storage/leather_trenchcoat/runner
	name = "leather trenchcoat"
	desc = "Длинное кожаное пальто-тренч с натуральным мехом. Вы чувствуете себя одиноко, когда носите его..."
	icon_state = "bladerunner_coat"
	item_state = "bladerunner_coat"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/storage/leather_trenchcoat/runner/get_ru_names()
	return alist(
		NOMINATIVE = "кожаный тренч",
		GENITIVE = "кожаного тренча",
		DATIVE = "кожаному тренчу",
		ACCUSATIVE = "кожаный тренч",
		INSTRUMENTAL = "кожаным тренчем",
		PREPOSITIONAL = "кожаном тренче",
	)

//trackjackets

/obj/item/clothing/suit/tracksuit
	name = "black tracksuit"
	desc = "Лёгкий и стильный. Что ещё можно пожелать от спортивного костюма?"
	icon_state = "trackjacket_open"
	item_state = "bltrenchcoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	ignore_suitadjust = FALSE
	actions_types = list(/datum/action/item_action/openclose)
	adjust_flavour = "unzip"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/tracksuit/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный спортивный костюм",
		GENITIVE = "чёрного спортивного костюма",
		DATIVE = "чёрному спортивному костюму",
		ACCUSATIVE = "чёрный спортивный костюм",
		INSTRUMENTAL = "чёрным спортивным костюмом",
		PREPOSITIONAL = "чёрном спортивном костюме",
	)

/obj/item/clothing/suit/tracksuit/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Открыть/Закрыть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/tracksuit/green
	name = "green tracksuit"
	icon_state = "trackjacketgreen_open"

/obj/item/clothing/suit/tracksuit/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный спортивный костюм",
		GENITIVE = "зелёного спортивного костюма",
		DATIVE = "зелёному спортивному костюму",
		ACCUSATIVE = "зелёный спортивный костюм",
		INSTRUMENTAL = "зелёным спортивным костюмом",
		PREPOSITIONAL = "зелёном спортивном костюме",
	)

/obj/item/clothing/suit/tracksuit/red
	name = "red tracksuit"
	icon_state = "trackjacketred_open"

/obj/item/clothing/suit/tracksuit/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный спортивный костюм",
		GENITIVE = "красного спортивного костюма",
		DATIVE = "красному спортивному костюму",
		ACCUSATIVE = "красный спортивный костюм",
		INSTRUMENTAL = "красным спортивным костюмом",
		PREPOSITIONAL = "красном спортивном костюме",
	)

/obj/item/clothing/suit/tracksuit/white
	name = "white tracksuit"
	icon_state = "trackjacketwhite_open"

/obj/item/clothing/suit/tracksuit/white/get_ru_names()
	return alist(
		NOMINATIVE = "белый спортивный костюм",
		GENITIVE = "белого спортивного костюма",
		DATIVE = "белому спортивному костюму",
		ACCUSATIVE = "белый спортивный костюм",
		INSTRUMENTAL = "белым спортивным костюмом",
		PREPOSITIONAL = "белом спортивном костюме",
	)

//actual suits

/obj/item/clothing/under/stripper/mankini
	name = "the mankini"
	gender = NEUTER
	desc = "Ни один порядочный мужчина не надел бы это безобразие."
	icon_state = "mankini"
	item_color = "mankini"

/// Preserves the lucky underwear name used in the USSP ruin.
/obj/item/clothing/under/stripper/mankini/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/under/stripper/mankini/get_ru_names()
	return alist(
		NOMINATIVE = "манкини",
		GENITIVE = "манкини",
		DATIVE = "манкини",
		ACCUSATIVE = "манкини",
		INSTRUMENTAL = "манкини",
		PREPOSITIONAL = "манкини",
	)

/obj/item/clothing/suit/jacket/miljacket
	name = "olive military jacket"
	gender = FEMALE
	desc = "Прочная и удобная брезентовая куртка в стиле классической американской военной формы, оливкового цвета."
	icon_state = "militaryjacket"
	item_state = "militaryjacket"
	ignore_suitadjust = TRUE
	actions_types = null
	adjust_flavour = null
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals/emergency_oxygen,/obj/item/toy,/obj/item/storage/fancy/cigarettes,/obj/item/lighter,/obj/item/gun/projectile/automatic/pistol,/obj/item/gun/projectile/revolver,/obj/item/gun/projectile/revolver/detective)

/obj/item/clothing/suit/jacket/miljacket/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/jacket/miljacket::name)
		return ..()
	return alist(
		NOMINATIVE = "оливковая куртка военного",
		GENITIVE = "оливковой куртки военного",
		DATIVE = "оливковой куртке военного",
		ACCUSATIVE = "оливковую куртку военного",
		INSTRUMENTAL = "оливковой курткой военного",
		PREPOSITIONAL = "оливковой куртке военного",
	)

/obj/item/clothing/suit/jacket/miljacket/navy
	name = "navy military jacket"
	desc = "Прочная и удобная брезентовая куртка в стиле классической американской военной формы, тёмно-синего цвета."
	icon_state = "navy_jacket"

/obj/item/clothing/suit/jacket/miljacket/navy/get_ru_names()
	return alist(
		NOMINATIVE = "тёмно-синяя куртка военного",
		GENITIVE = "тёмно-синей куртки военного",
		DATIVE = "тёмно-синей куртке военного",
		ACCUSATIVE = "тёмно-синюю куртку военного",
		INSTRUMENTAL = "тёмно-синей курткой военного",
		PREPOSITIONAL = "тёмно-синей куртке военного",
	)

/obj/item/clothing/suit/jacket/miljacket/desert
	name = "desert military jacket"
	desc = "Прочная и удобная брезентовая куртка в стиле классической американской военной формы, песочного цвета."
	icon_state = "desert_jacket"

/obj/item/clothing/suit/jacket/miljacket/desert/get_ru_names()
	return alist(
		NOMINATIVE = "песочная куртка военного",
		GENITIVE = "песочной куртки военного",
		DATIVE = "песочной куртке военного",
		ACCUSATIVE = "песочную куртку военного",
		INSTRUMENTAL = "песочной курткой военного",
		PREPOSITIONAL = "песочной куртке военного",
	)

/obj/item/clothing/suit/jacket/miljacket/white
	name = "white military jacket"
	desc = "Прочная и удобная брезентовая куртка в стиле классической американской военной формы, белого цвета."
	icon_state = "white_jacket"

/obj/item/clothing/suit/jacket/miljacket/white/get_ru_names()
	return alist(
		NOMINATIVE = "белая куртка военного",
		GENITIVE = "белой куртки военного",
		DATIVE = "белой куртке военного",
		ACCUSATIVE = "белую куртку военного",
		INSTRUMENTAL = "белой курткой военного",
		PREPOSITIONAL = "белой куртке военного",
	)

/obj/item/clothing/suit/xenos
	name = "xenos suit"
	desc = "Костюм из хитинового панциря ксеноморфа."
	icon_state = "xenos"
	item_state = "xenos_helm"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/xenos/get_ru_names()
	return alist(
		NOMINATIVE = "костюм из ксенохитина",
		GENITIVE = "костюма из ксенохитина",
		DATIVE = "костюму из ксенохитина",
		ACCUSATIVE = "костюм из ксенохитина",
		INSTRUMENTAL = "костюмом из ксенохитина",
		PREPOSITIONAL = "костюме из ксенохитина",
	)

//swimsuit
/obj/item/clothing/under/swimsuit/

/obj/item/clothing/under/swimsuit/black
	name = "black swimsuit"
	desc = "Старомодный чёрный купальник."
	icon_state = "swim_black"
	item_color = "swim_black"

/obj/item/clothing/under/swimsuit/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный купальник",
		GENITIVE = "чёрного купальника",
		DATIVE = "чёрному купальнику",
		ACCUSATIVE = "чёрный купальник",
		INSTRUMENTAL = "чёрным купальником",
		PREPOSITIONAL = "чёрном купальнике",
	)

/obj/item/clothing/under/swimsuit/blue
	name = "blue swimsuit"
	desc = "Старомодный синий купальник."
	icon_state = "swim_blue"
	item_color = "swim_blue"

/obj/item/clothing/under/swimsuit/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий купальник",
		GENITIVE = "синего купальника",
		DATIVE = "синему купальнику",
		ACCUSATIVE = "синий купальник",
		INSTRUMENTAL = "синим купальником",
		PREPOSITIONAL = "синем купальнике",
	)

/obj/item/clothing/under/swimsuit/purple
	name = "purple swimsuit"
	desc = "Старомодный фиолетовый купальник."
	icon_state = "swim_purp"
	item_color = "swim_purp"

/obj/item/clothing/under/swimsuit/purple/get_ru_names()
	return alist(
		NOMINATIVE = "фиолетовый купальник",
		GENITIVE = "фиолетового купальника",
		DATIVE = "фиолетовому купальнику",
		ACCUSATIVE = "фиолетовый купальник",
		INSTRUMENTAL = "фиолетовым купальником",
		PREPOSITIONAL = "фиолетовом купальнике",
	)

/obj/item/clothing/under/swimsuit/green
	name = "green swimsuit"
	desc = "Старомодный зелёный купальник."
	icon_state = "swim_green"
	item_color = "swim_green"

/obj/item/clothing/under/swimsuit/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёный купальник",
		GENITIVE = "зелёного купальника",
		DATIVE = "зелёному купальнику",
		ACCUSATIVE = "зелёный купальник",
		INSTRUMENTAL = "зелёным купальником",
		PREPOSITIONAL = "зелёном купальнике",
	)

/obj/item/clothing/under/swimsuit/red
	name = "red swimsuit"
	desc = "Старомодный красный купальник."
	icon_state = "swim_red"
	item_color = "swim_red"

/obj/item/clothing/under/swimsuit/red/get_ru_names()
	return alist(
		NOMINATIVE = "красный купальник",
		GENITIVE = "красного купальника",
		DATIVE = "красному купальнику",
		ACCUSATIVE = "красный купальник",
		INSTRUMENTAL = "красным купальником",
		PREPOSITIONAL = "красном купальнике",
	)

/obj/item/clothing/suit/storage/mercy_hoodie
	name = "mercy robe"
	gender = FEMALE
	desc = "Мягкая белая мантия из синтетических волокон с усиленной защитой от биологических угроз. Несмотря на несколько перекрывающихся слоёв, она не сковывает движений. Знак мастерства врача."
	icon_state = "mercy_hoodie"
	item_state = "mercy_hoodie"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	allowed = list(/obj/item/tank/internals/emergency_oxygen,/obj/item/pen,/obj/item/flashlight/pen)
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 100, fire = 50, acid = 50)
	flags_inv = HIDEJUMPSUIT|HIDETAIL

/obj/item/clothing/suit/storage/mercy_hoodie/get_ru_names()
	return alist(
		NOMINATIVE = "мантия милосердия",
		GENITIVE = "мантии милосердия",
		DATIVE = "мантии милосердия",
		ACCUSATIVE = "мантию милосердия",
		INSTRUMENTAL = "мантией милосердия",
		PREPOSITIONAL = "мантии милосердия",
	)

/obj/item/clothing/head/mercy_hood
	name = "Mercy Hood"
	desc = "Мягкий белый капюшон из синтетического волокна с улучшенной биозащитой. Элегантная форма сохраняет хороший обзор."
	icon_state = "mercy_hood"
	item_state = "mercy_hood"
	permeability_coefficient = 0.01
	flags_inv = HIDEHAIR|HIDEMASK|HIDEHEADSETS|HIDEGLASSES
	flags_cover = HEADCOVERSEYES
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 100, fire = 50, acid = 50)

/obj/item/clothing/head/mercy_hood/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон милосердия",
		GENITIVE = "капюшона милосердия",
		DATIVE = "капюшону милосердия",
		ACCUSATIVE = "капюшон милосердия",
		INSTRUMENTAL = "капюшоном милосердия",
		PREPOSITIONAL = "капюшоне милосердия",
	)

/obj/item/clothing/suit/jacket
	name = "bomber jacket"
	desc = "Очки-авиаторы в комплект не входят."
	icon_state = "bomber"
	item_state = "bomber"
	ignore_suitadjust = FALSE
	suit_adjusted = TRUE
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals/emergency_oxygen,/obj/item/toy,/obj/item/storage/fancy/cigarettes,/obj/item/lighter)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	cold_protection = UPPER_TORSO|LOWER_TORSO|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	adjust_flavour = "unzip"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/jacket/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/jacket::name)
		return ..()
	return alist(
		NOMINATIVE = "бомбер",
		GENITIVE = "бомбера",
		DATIVE = "бомберу",
		ACCUSATIVE = "бомбер",
		INSTRUMENTAL = "бомбером",
		PREPOSITIONAL = "бомбере",
	)

/obj/item/clothing/suit/jacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/jacket/pilot
	name = "security bomber jacket"
	desc = "Стильный потёртый бронированный чёрный бомбер с эмблемой службы безопасности НТ на груди. Выглядит крепким."
	w_class = WEIGHT_CLASS_NORMAL
	icon_state = "bombersec"
	item_state = "bombersec"
	//Inherited from Security armour.
	allowed = list(/obj/item/gun/energy,/obj/item/reagent_containers/spray/pepper,/obj/item/gun/projectile,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/flashlight/seclite,/obj/item/kitchen/knife/combat)
	heat_protection = UPPER_TORSO|LOWER_TORSO
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	strip_delay = 60
	put_on_delay = 40
	armor = list(melee = 25, bullet = 15, laser = 25, energy = 10, bomb = 25, bio = 0, fire = 50, acid = 50)
	//End of inheritance from Security armour.

/obj/item/clothing/suit/jacket/pilot/get_ru_names()
	return alist(
		NOMINATIVE = "бомбер СБ",
		GENITIVE = "бомбера СБ",
		DATIVE = "бомберу СБ",
		ACCUSATIVE = "бомбер СБ",
		INSTRUMENTAL = "бомбером СБ",
		PREPOSITIONAL = "бомбере СБ",
	)

/obj/item/clothing/suit/jacket/leather
	name = "leather jacket"
	gender = FEMALE
	desc = "Причёска а-ля помпадур в комплект не входит."
	icon_state = "leatherjacket"
	ignore_suitadjust = TRUE
	actions_types = null
	adjust_flavour = null
	resistance_flags = NONE
	armor = list(melee = 10, bullet = 5, laser = 10, energy = 15, bomb = 15, bio = 0, fire = 15, acid = 15)

/obj/item/clothing/suit/jacket/leather/get_ru_names()
	return alist(
		NOMINATIVE = "кожаная куртка",
		GENITIVE = "кожаной куртки",
		DATIVE = "кожаной куртке",
		ACCUSATIVE = "кожаную куртку",
		INSTRUMENTAL = "кожаной курткой",
		PREPOSITIONAL = "кожаной куртке",
	)

/obj/item/clothing/suit/jacket/motojacket
	name = "leather motorcycle jacket"
	gender = FEMALE
	desc = "Винтажная классика, любимая рокерами, бунтарями и панками."
	icon_state = "motojacket_open"
	item_state = "motojacket_open"
	actions_types = list(/datum/action/item_action/zipper)

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)
	armor = list(melee = 10, bullet = 5, laser = 10, energy = 15, bomb = 15, bio = 0, fire = 15, acid = 15)

/obj/item/clothing/suit/jacket/motojacket/get_ru_names()
	return alist(
		NOMINATIVE = "мотоциклетная куртка",
		GENITIVE = "мотоциклетной куртки",
		DATIVE = "мотоциклетной куртке",
		ACCUSATIVE = "мотоциклетную куртку",
		INSTRUMENTAL = "мотоциклетной курткой",
		PREPOSITIONAL = "мотоциклетной куртке",
	)

/obj/item/clothing/suit/jacket/leather/overcoat
	name = "leather overcoat"
	gender = NEUTER
	desc = "Чертовски хорошее пальто."
	icon_state = "leathercoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS|LEGS
	cold_protection = UPPER_TORSO|LOWER_TORSO|ARMS|LEGS

/obj/item/clothing/suit/jacket/leather/overcoat/get_ru_names()
	return alist(
		NOMINATIVE = "кожаное пальто",
		GENITIVE = "кожаного пальто",
		DATIVE = "кожаному пальто",
		ACCUSATIVE = "кожаное пальто",
		INSTRUMENTAL = "кожаным пальто",
		PREPOSITIONAL = "кожаном пальто",
	)

/obj/item/clothing/suit/officercoat
	name = "Clown Officer's Coat"
	gender = FEMALE
	desc = "Элегантная офицерская шинель клоуна, тоже от Хуго Босса."
	icon_state = "officersuit"
	item_state = "officersuit"
	ignore_suitadjust = FALSE
	suit_adjusted = TRUE
	actions_types = list(/datum/action/item_action/button)
	adjust_flavour = "unbutton"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/officercoat/get_ru_names()
	return alist(
		NOMINATIVE = "шинель офицера-клоуна",
		GENITIVE = "шинели офицера-клоуна",
		DATIVE = "шинели офицера-клоуна",
		ACCUSATIVE = "шинель офицера-клоуна",
		INSTRUMENTAL = "шинелью офицера-клоуна",
		PREPOSITIONAL = "шинели офицера-клоуна",
	)

/obj/item/clothing/suit/soldiercoat
	name = "Clown Soldier's Coat"
	gender = FEMALE
	desc = "Шинель, спасающая клоунского солдата от холода долгими зимними ночами на фронте."
	icon_state = "soldiersuit"
	item_state = "soldiersuit"
	ignore_suitadjust = FALSE
	suit_adjusted = TRUE
	actions_types = list(/datum/action/item_action/button)
	adjust_flavour = "unbutton"

	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/soldiercoat/get_ru_names()
	return alist(
		NOMINATIVE = "шинель клоунского солдата",
		GENITIVE = "шинели клоунского солдата",
		DATIVE = "шинели клоунского солдата",
		ACCUSATIVE = "шинель клоунского солдата",
		INSTRUMENTAL = "шинелью клоунского солдата",
		PREPOSITIONAL = "шинели клоунского солдата",
	)

/obj/item/clothing/suit/sovietcoat
	name = "Soviet greatcoat"
	gender = FEMALE
	desc = "Военная шинель из грубой шерсти, достаточно плотной для защиты от непогоды."
	icon_state = "sovietcoat"
	item_state = "sovietcoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	armor = list(melee = 15, bullet = 15, laser = 15, energy = 5, bomb = 15, bio = 0, fire = 30, acid = 30)
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	allowed = list(/obj/item/flashlight,/obj/item/gun/energy,/obj/item/gun/projectile,/obj/item/ammo_box)

/obj/item/clothing/suit/sovietcoat/get_ru_names()
	return alist(
		NOMINATIVE = "советская шинель",
		GENITIVE = "советской шинели",
		DATIVE = "советской шинели",
		ACCUSATIVE = "советскую шинель",
		INSTRUMENTAL = "советской шинелью",
		PREPOSITIONAL = "советской шинели",
	)

/obj/item/clothing/suit/sovietcoat/officer
	name = "Soviet officer's greatcoat"
	desc = "Военная шинель из дорогой шерсти. Повязка СССП выдаёт важную персону."
	icon_state = "sovietofficercoat"
	item_state = "sovietofficercoat"
	armor = list(melee = 25, bullet = 25, laser = 25, energy = 10, bomb = 20, bio = 0, fire = 30, acid = 30)

/obj/item/clothing/suit/sovietcoat/officer/get_ru_names()
	return alist(
		NOMINATIVE = "советская офицерская шинель",
		GENITIVE = "советской офицерской шинели",
		DATIVE = "советской офицерской шинели",
		ACCUSATIVE = "советскую офицерскую шинель",
		INSTRUMENTAL = "советской офицерской шинелью",
		PREPOSITIONAL = "советской офицерской шинели",
	)

/obj/item/clothing/suit/russiancoat
	name = "russian coat"
	gender = FEMALE
	desc = "Шуба для сильных морозов, сделанная из настоящего медвежьего меха."
	item_state = "rus_coat"
	icon_state = "rus_coat"

/obj/item/clothing/suit/russiancoat/get_ru_names()
	return alist(
		NOMINATIVE = "русская шуба",
		GENITIVE = "русской шубы",
		DATIVE = "русской шубе",
		ACCUSATIVE = "русскую шубу",
		INSTRUMENTAL = "русской шубой",
		PREPOSITIONAL = "русской шубе",
	)

/obj/item/clothing/suit/lordadmiral
	name = "Lord Admiral's Coat"
	gender = NEUTER
	desc = "Скоро вы будете управлять королевским флотом!"
	icon_state = "lordadmiral"
	item_state = "lordadmiral"
	allowed = list (/obj/item/gun)

/obj/item/clothing/suit/lordadmiral/get_ru_names()
	return alist(
		NOMINATIVE = "пальто лорда-адмирала",
		GENITIVE = "пальто лорда-адмирала",
		DATIVE = "пальто лорда-адмирала",
		ACCUSATIVE = "пальто лорда-адмирала",
		INSTRUMENTAL = "пальто лорда-адмирала",
		PREPOSITIONAL = "пальто лорда-адмирала",
	)

/obj/item/clothing/suit/fluff/noble_coat
	name = "noble coat"
	gender = NEUTER
	desc = "Яркие синие, фиолетовые и зелёные оттенки вызывают чувства, неотличимые от несварения желудка."
	icon = 'icons/obj/clothing/suits.dmi'
	icon_state = "noble_coat"
	item_state = "noble_coat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/suit/fluff/noble_coat/get_ru_names()
	return alist(
		NOMINATIVE = "дворянское пальто",
		GENITIVE = "дворянского пальто",
		DATIVE = "дворянскому пальто",
		ACCUSATIVE = "дворянское пальто",
		INSTRUMENTAL = "дворянским пальто",
		PREPOSITIONAL = "дворянском пальто",
	)

///Advanced Protective Suit, AKA, God Mode in wearable form.

/obj/item/clothing/suit/advanced_protective_suit
	name = "Advanced Protective Suit"
	desc = "Невероятно сложный костюм с таким количеством кнопок и регуляторов, что разобраться в них невозможно."
	w_class = WEIGHT_CLASS_BULKY
	icon_state = "bomb"
	item_state = "bomb"
	actions_types = list(/datum/action/item_action/toggle)
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	clothing_flags = STOPSPRESSUREDAMAGE|THICKMATERIAL
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS|HEAD
	armor = list(melee = 100, bullet = 100, laser = 100, energy = 100, bomb = 100, bio = 100, fire = 100, acid = 100)
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | FEET | ARMS | HANDS | HEAD
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	heat_protection = UPPER_TORSO | LOWER_TORSO|LEGS|FEET|ARMS|HANDS | HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	slowdown = -10
	siemens_coefficient = 0
	var/on = 0

/obj/item/clothing/suit/advanced_protective_suit/get_ru_names()
	return alist(
		NOMINATIVE = "улучшенный защитный костюм",
		GENITIVE = "улучшенного защитного костюма",
		DATIVE = "улучшенному защитному костюму",
		ACCUSATIVE = "улучшенный защитный костюм",
		INSTRUMENTAL = "улучшенным защитным костюмом",
		PREPOSITIONAL = "улучшенном защитном костюме",
	)

/obj/item/clothing/suit/advanced_protective_suit/Destroy()
	if(on)
		on = 0
		STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/suit/advanced_protective_suit/ui_action_click(mob/user, datum/action/action, leftclick)
	if(on)
		on = 0
		REMOVE_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
		to_chat(usr, "You turn the suit's special processes off.")
	else
		on = 1
		ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
		to_chat(usr, "You turn the suit's special processes on.")
		START_PROCESSING(SSobj, src)

/obj/item/clothing/suit/advanced_protective_suit/IsReflect()
	return (on)

/obj/item/clothing/suit/advanced_protective_suit/process()
	if(on)
		var/mob/living/carbon/human/user = src.loc
		if(user && ishuman(user) && (user.wear_suit == src))
			if(user.reagents.get_reagent_amount(/datum/reagent/medicine/stimulants) < 15)
				user.reagents.add_reagent(/datum/reagent/medicine/stimulants, 15)
			if(user.reagents.get_reagent_amount(/datum/reagent/medicine/adminordrazine) < 15)
				user.reagents.add_reagent(/datum/reagent/medicine/adminordrazine, 15)
			if(user.reagents.get_reagent_amount(/datum/reagent/medicine/adminordrazine/nanites) < 15)
				user.reagents.add_reagent(/datum/reagent/medicine/adminordrazine/nanites, 15)
			if(user.reagents.get_reagent_amount(/datum/reagent/medicine/syndicate_nanites) < 15)
				user.reagents.add_reagent(/datum/reagent/medicine/syndicate_nanites, 15)
	else
		STOP_PROCESSING(SSobj, src)

//Syndicate Chaplain Robe (WOLOLO!)
/obj/item/clothing/suit/hooded/chaplain_hoodie/missionary_robe
	w_class = WEIGHT_CLASS_NORMAL
	armor = list(melee = 10, bullet = 10, laser = 5, energy = 5, bomb = 0, bio = 0, fire = 30, acid = 30)
	var/obj/item/nullrod/missionary_staff/linked_staff = null

/obj/item/clothing/suit/hooded/chaplain_hoodie/missionary_robe/examine_more(mob/user)
	. = ..()
	. += span_warning("This robe is made of reinforced fibers, granting it superior protection. The robes also wirelessly generate power for the neurotransmitter in the linked missionary staff while being worn.")

/obj/item/clothing/suit/hooded/chaplain_hoodie/missionary_robe/Destroy()
	if(linked_staff)	//delink on destruction
		linked_staff.robes = null
		linked_staff = null
	STOP_PROCESSING(SSobj, src)	//probably is cleared in a parent call already, but just in case we're gonna do it here
	return ..()

/obj/item/clothing/suit/hooded/chaplain_hoodie/missionary_robe/equipped(mob/living/carbon/human/H, slot, initial)
	. = ..()

	if(!istype(H) || slot != ITEM_SLOT_CLOTH_OUTER)
		STOP_PROCESSING(SSobj, src)
	else
		START_PROCESSING(SSobj, src)

/obj/item/clothing/suit/hooded/chaplain_hoodie/missionary_robe/process()
	if(!linked_staff)	//if we don't have a linked staff, the rest of this is useless
		return

	if(!ishuman(loc))		//if we somehow try to process while not on a human, remove ourselves from processing and return
		STOP_PROCESSING(SSobj, src)
		return

	var/mob/living/carbon/human/H = loc

	if(linked_staff.faith >= 100)	//if the linked staff is fully recharged, do nothing
		return

	// Do not allow the staff to recharge if it's more than 3 tiles away from the robe. If get_dist returns 0, the robe and the staff in the same tile.
	if(!(get_dist(H, linked_staff) <= 3))
		if(prob(10))	//10% chance per process should avoid being too spammy, can tweak if it ends up still being too frequent.
			to_chat(H, span_warning("Your staff is unable to charge at this range. Get closer!"))
		return

	linked_staff.faith += 5
	if(linked_staff.faith >= 100)	//if this charge puts the staff at or above full, notify the wearer
		to_chat(H, span_notice("Faith renewed; ready to convert new followers."))

/obj/item/clothing/suit/tailcoat
	name = "victorian tailcoat"
	desc = "Элегантный фрак викторианской эпохи."
	icon_state = "tailcoat"
	item_state = "tailcoat"

/obj/item/clothing/suit/tailcoat/get_ru_names()
	return alist(
		NOMINATIVE = "викторианский фрак",
		GENITIVE = "викторианского фрака",
		DATIVE = "викторианскому фраку",
		ACCUSATIVE = "викторианский фрак",
		INSTRUMENTAL = "викторианским фраком",
		PREPOSITIONAL = "викторианском фраке",
	)

/obj/item/clothing/suit/victcoat
	name = "ladies victorian coat"
	gender = NEUTER
	desc = "Элегантное женское пальто викторианской эпохи."
	icon_state = "ladiesvictoriancoat"
	item_state = "ladiesvictoriancoat"

/obj/item/clothing/suit/victcoat/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/victcoat::name)
		return ..()
	return alist(
		NOMINATIVE = "женское пальто викторианской эпохи",
		GENITIVE = "женского пальто викторианской эпохи",
		DATIVE = "женскому пальто викторианской эпохи",
		ACCUSATIVE = "женское пальто викторианской эпохи",
		INSTRUMENTAL = "женским пальто викторианской эпохи",
		PREPOSITIONAL = "женском пальто викторианской эпохи",
	)

/obj/item/clothing/suit/victcoat/red
	name = "ladies red victorian coat"
	desc = "Элегантное красное пальто викторианской эпохи."
	icon_state = "ladiesredvictoriancoat"
	item_state = "ladiesredvictoriancoat"

/obj/item/clothing/suit/victcoat/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/victcoat/red::name)
		return ..()
	return alist(
		NOMINATIVE = "красное пальто викторианской эпохи",
		GENITIVE = "красного пальто викторианской эпохи",
		DATIVE = "красному пальто викторианской эпохи",
		ACCUSATIVE = "красное пальто викторианской эпохи",
		INSTRUMENTAL = "красным пальто викторианской эпохи",
		PREPOSITIONAL = "красном пальто викторианской эпохи",
	)

/obj/item/clothing/suit/ghost_sheet
	name = "ghost sheet"
	desc = "Руки парят сами собой, от чего становится ещё страшнее."
	icon_state = "ghost_sheet"
	item_state = "ghost_sheet"
	throw_speed = 1
	throw_range = 2
	w_class = WEIGHT_CLASS_TINY
	flags_inv = HIDEGLOVES|HIDEHEADSETS|HIDENAME|HIDEHAIR

/obj/item/clothing/suit/ghost_sheet/get_ru_names()
	return alist(
		NOMINATIVE = "костюм привидения",
		GENITIVE = "костюма привидения",
		DATIVE = "костюму привидения",
		ACCUSATIVE = "костюм привидения",
		INSTRUMENTAL = "костюмом привидения",
		PREPOSITIONAL = "костюме привидения",
	)

/obj/item/clothing/suit/ghost_sheet/Initialize(mapload)
	. = ..()
	if(SSholiday.check_holidays(HALLOWEEN))
		update_icon(UPDATE_OVERLAYS)
	//AddElement(/datum/element/adjust_fishing_difficulty, 8)

/obj/item/clothing/suit/ghost_sheet/worn_overlays(mutable_appearance/standing, isinhands, icon_file, bodyshape = NONE)
	. = ..()
	if(!isinhands && SSholiday.check_holidays(HALLOWEEN))
		. += emissive_appearance('icons/mob/mob.dmi', "ghost", offset_spokesman = src, alpha = src.alpha)

/obj/item/clothing/suit/cyberpunk
	name = "long cyberpunk black coat"
	gender = NEUTER
	desc = "Никто не знает, почему оно называется киберпанком, зато выглядит круто."
	icon_state = "cyberpunksleek_long_black"

/obj/item/clothing/suit/cyberpunk/get_ru_names()
	return alist(
		NOMINATIVE = "чёрное пальто в стиле киберпанк",
		GENITIVE = "чёрного пальто в стиле киберпанк",
		DATIVE = "чёрному пальто в стиле киберпанк",
		ACCUSATIVE = "чёрное пальто в стиле киберпанк",
		INSTRUMENTAL = "чёрным пальто в стиле киберпанк",
		PREPOSITIONAL = "чёрном пальто в стиле киберпанк",
	)

/obj/item/clothing/suit/cyberpunk/white
	name = "long cyberpunk white coat"
	icon_state = "cyberpunksleek_long_white"

/obj/item/clothing/suit/cyberpunk/white/get_ru_names()
	return alist(
		NOMINATIVE = "белое пальто в стиле киберпанк",
		GENITIVE = "белого пальто в стиле киберпанк",
		DATIVE = "белому пальто в стиле киберпанк",
		ACCUSATIVE = "белое пальто в стиле киберпанк",
		INSTRUMENTAL = "белым пальто в стиле киберпанк",
		PREPOSITIONAL = "белом пальто в стиле киберпанк",
	)

/obj/item/clothing/suit/cyberpunk/green
	name = "long cyberpunk green coat"
	icon_state = "cyberpunksleek_long_green"

/obj/item/clothing/suit/cyberpunk/green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёное пальто в стиле киберпанк",
		GENITIVE = "зелёного пальто в стиле киберпанк",
		DATIVE = "зелёному пальто в стиле киберпанк",
		ACCUSATIVE = "зелёное пальто в стиле киберпанк",
		INSTRUMENTAL = "зелёным пальто в стиле киберпанк",
		PREPOSITIONAL = "зелёном пальто в стиле киберпанк",
	)

/obj/item/clothing/suit/cyberpunk/brown
	name = "long cyberpunk brown coat"
	icon_state = "cyberpunksleek_long"

/obj/item/clothing/suit/cyberpunk/brown/get_ru_names()
	return alist(
		NOMINATIVE = "коричневое пальто в стиле киберпанк",
		GENITIVE = "коричневого пальто в стиле киберпанк",
		DATIVE = "коричневому пальто в стиле киберпанк",
		ACCUSATIVE = "коричневое пальто в стиле киберпанк",
		INSTRUMENTAL = "коричневым пальто в стиле киберпанк",
		PREPOSITIONAL = "коричневом пальто в стиле киберпанк",
	)

/obj/item/clothing/suit/triad
	name = "Long Tangzhuang"
	desc = "Традиционная китайская одежда элегантного покроя."
	icon_state = "triadkillers"

/obj/item/clothing/suit/triad/get_ru_names()
	return alist(
		NOMINATIVE = "длинный танчжуан",
		GENITIVE = "длинного танчжуана",
		DATIVE = "длинному танчжуану",
		ACCUSATIVE = "длинный танчжуан",
		INSTRUMENTAL = "длинным танчжуаном",
		PREPOSITIONAL = "длинном танчжуане",
	)

/obj/item/clothing/suit/hooded/hijab
	name = "hijab"
	desc = "Тёмное одеяние, скрывающее тело."
	icon_state = "hijab"
	flags_inv = HIDETAIL
	hoodtype = /obj/item/clothing/head/hooded/hijab
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/hijab/get_ru_names()
	return alist(
		NOMINATIVE = "хиджаб",
		GENITIVE = "хиджаба",
		DATIVE = "хиджабу",
		ACCUSATIVE = "хиджаб",
		INSTRUMENTAL = "хиджабом",
		PREPOSITIONAL = "хиджабе",
	)

/obj/item/clothing/head/hooded/hijab
	name = "hijab hood"
	desc = "Тёмное одеяние скрывающее лицо."
	icon_state = "hijab_head"
	flags_inv = HIDEHEADSETS|HIDENAME|HIDEHAIR
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/hooded/hijab/get_ru_names()
	return alist(
		NOMINATIVE = "хиджаб",
		GENITIVE = "хиджаба",
		DATIVE = "хиджабу",
		ACCUSATIVE = "хиджаб",
		INSTRUMENTAL = "хиджабом",
		PREPOSITIONAL = "хиджабе",
	)

// Suragi start
// Suragi parent
/obj/item/clothing/suit/storage/suragi_jacket
	name = "Suragi Jacket"
	gender = FEMALE
	desc = "Перекур."
	icon_state = "suragi_jacket_civ"
	blood_overlay_type = ""
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals/emergency_oxygen,/obj/item/toy,/obj/item/storage/fancy/cigarettes,/obj/item/lighter,/obj/item/gun/projectile/automatic/pistol,/obj/item/gun/projectile/revolver,/obj/item/gun/projectile/revolver/detective)

/obj/item/clothing/suit/storage/suragi_jacket/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\"",
		GENITIVE = "куртки \"Сураги\"",
		DATIVE = "куртке \"Сураги\"",
		ACCUSATIVE = "куртку \"Сураги\"",
		INSTRUMENTAL = "курткой \"Сураги\"",
		PREPOSITIONAL = "куртке \"Сураги\"",
	)

// Suragi Children
/obj/item/clothing/suit/storage/suragi_jacket/civ
	desc = "Стандартная оранжевая куртка от \"Сураги Кит\". Очень прочная. В ней почему-то хочется танцевать."
	item_state = "suragi_jacket_civ"
	armor = list(MELEE = 5, BULLET = 2, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/obj/item/clothing/suit/storage/suragi_jacket/sec
	name = "Security Suragi Jacket"
	desc = "Стандартная чёрно-красная куртка от \"Сураги Кит\". Очень прочная. Это что, пятно крови?"
	icon_state = "suragi_jacket_sec"
	item_state = "suragi_jacket_sec"
	armor = list(MELEE = 25, BULLET = 15, LASER = 25, ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 50, ACID = 50)
	allowed = list(/obj/item/gun/energy,/obj/item/reagent_containers/spray/pepper,/obj/item/gun/projectile,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/flashlight/seclite,/obj/item/kitchen/knife/combat)

/obj/item/clothing/suit/storage/suragi_jacket/sec/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" СБ",
		GENITIVE = "куртки \"Сураги\" СБ",
		DATIVE = "куртке \"Сураги\" СБ",
		ACCUSATIVE = "куртку \"Сураги\" СБ",
		INSTRUMENTAL = "курткой \"Сураги\" СБ",
		PREPOSITIONAL = "куртке \"Сураги\" СБ",
	)

/obj/item/clothing/suit/storage/suragi_jacket/cargo
	name = "Cargo Suragi Jacket"
	desc = "Стандартная серо-жёлтая куртка от \"Сураги Кит\". Очень прочная, пахнет тяжёлым трудом. И потом. Особенно потом. О боже."
	icon_state = "suragi_jacket_carg"
	item_state = "suragi_jacket_carg"
	armor = list(MELEE = 5, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals/emergency_oxygen, /obj/item/storage/fancy/cigarettes, /obj/item/clothing/mask/cigarette, /obj/item/lighter, /obj/item/rcs, /obj/item/stack/packageWrap, /obj/item/stack/wrapping_paper, /obj/item/destTagger, /obj/item/pen, /obj/item/paper, /obj/item/stamp)

/obj/item/clothing/suit/storage/suragi_jacket/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" снабжения",
		GENITIVE = "куртки \"Сураги\" снабжения",
		DATIVE = "куртке \"Сураги\" снабжения",
		ACCUSATIVE = "куртку \"Сураги\" снабжения",
		INSTRUMENTAL = "курткой \"Сураги\" снабжения",
		PREPOSITIONAL = "куртке \"Сураги\" снабжения",
	)

/obj/item/clothing/suit/storage/suragi_jacket/atmos
	name = "Atmospherics Suragi Jacket"
	desc = "Стандартная голубая с жёлтым куртка от \"Сураги Кит\". Очень прочная, но не огнеупорная. Или всё-таки да?"
	icon_state = "suragi_jacket_atmos"
	item_state = "suragi_jacket_atmos"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 5, ACID = 0)
	allowed = list (/obj/item/flashlight, /obj/item/t_scanner, /obj/item/tank/internals/emergency_oxygen, /obj/item/rcd, /obj/item/rpd, /obj/item/holosign_creator/atmos)

/obj/item/clothing/suit/storage/suragi_jacket/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" атмосферного техника",
		GENITIVE = "куртки \"Сураги\" атмосферного техника",
		DATIVE = "куртке \"Сураги\" атмосферного техника",
		ACCUSATIVE = "куртку \"Сураги\" атмосферного техника",
		INSTRUMENTAL = "курткой \"Сураги\" атмосферного техника",
		PREPOSITIONAL = "куртке \"Сураги\" атмосферного техника",
	)

/obj/item/clothing/suit/storage/suragi_jacket/eng
	name = "Engineering Suragi Jacket"
	desc = "Стандартная оранжево-серая куртка от \"Сураги Кит\". Очень прочная. Похоже, её поклевала птица: внутри ещё остались красные перья."
	icon_state = "suragi_jacket_eng"
	item_state = "suragi_jacket_eng"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 5, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	allowed = list (/obj/item/flashlight, /obj/item/t_scanner, /obj/item/tank/internals/emergency_oxygen, /obj/item/rcd, /obj/item/rpd, /obj/item/holosign_creator/atmos)

/obj/item/clothing/suit/storage/suragi_jacket/eng/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" инженера",
		GENITIVE = "куртки \"Сураги\" инженера",
		DATIVE = "куртке \"Сураги\" инженера",
		ACCUSATIVE = "куртку \"Сураги\" инженера",
		INSTRUMENTAL = "курткой \"Сураги\" инженера",
		PREPOSITIONAL = "куртке \"Сураги\" инженера",
	)

/obj/item/clothing/suit/storage/suragi_jacket/botany
	name = "Botany Suragi Jacket"
	desc = "Сине-зелёная куртка производства Suragi Kit. Прочная. Пахнет аммиаком и... о-о-о, чувак, без понятия."
	icon_state = "suragi_jacket_botan"
	item_state = "suragi_jacket_botan"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 5, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/reagent_containers/spray/plantbgone,/obj/item/plant_analyzer,/obj/item/seeds,/obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/cultivator,/obj/item/reagent_containers/spray/pestspray,/obj/item/hatchet,/obj/item/storage/bag/plants)

/obj/item/clothing/suit/storage/suragi_jacket/botany/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" ботаника",
		GENITIVE = "куртки \"Сураги\" ботаника",
		DATIVE = "куртке \"Сураги\" ботаника",
		ACCUSATIVE = "куртку \"Сураги\" ботаника",
		INSTRUMENTAL = "курткой \"Сураги\" ботаника",
		PREPOSITIONAL = "куртке \"Сураги\" ботаника",
	)

/obj/item/clothing/suit/storage/suragi_jacket/medic
	name = "Medical Suragi Jacket"
	desc = "Стандартная бело-зелёная куртка от \"Сураги Кит\". Очень прочная и легко моется. Мыть её придётся ЧАСТО."
	icon_state = "suragi_jacket_med"
	item_state = "suragi_jacket_med"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 5, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/analyzer, /obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/hypospray, /obj/item/reagent_containers/applicator, /obj/item/healthanalyzer,
	/obj/item/flashlight/pen, /obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/storage/pill_bottle, /obj/item/paper, /obj/item/melee/baton/telescopic, /obj/item/stack/medical, /obj/item/paper, /obj/item/rad_laser)

/obj/item/clothing/suit/storage/suragi_jacket/medic/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" медика",
		GENITIVE = "куртки \"Сураги\" медика",
		DATIVE = "куртке \"Сураги\" медика",
		ACCUSATIVE = "куртку \"Сураги\" медика",
		INSTRUMENTAL = "курткой \"Сураги\" медика",
		PREPOSITIONAL = "куртке \"Сураги\" медика",
	)

/obj/item/clothing/suit/storage/suragi_jacket/medsec
	name = "Medical Security Suragi Jacket"
	desc = "Стандартная бело-красная куртка от \"Сураги Кит\". Очень прочная. Все вокруг сразу поймут, что клятву Гиппократа вы не давали."
	icon_state = "suragi_jacket_brigmed"
	item_state = "suragi_jacket_brigmed"
	armor = list(MELEE = 5, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 5, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/stack/medical, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/hypospray, /obj/item/reagent_containers/applicator, /obj/item/reagent_containers/syringe, /obj/item/healthanalyzer, /obj/item/flashlight, /obj/item/radio, /obj/item/tank/internals/emergency_oxygen, /obj/item/rad_laser,
	/obj/item/reagent_containers/hypospray, /obj/item/flashlight/pen,/obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/reagent_containers/food/pill, /obj/item/storage/pill_bottle,/obj/item/paper,)

/obj/item/clothing/suit/storage/suragi_jacket/medsec/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" бриг-медика",
		GENITIVE = "куртки \"Сураги\" бриг-медика",
		DATIVE = "куртке \"Сураги\" бриг-медика",
		ACCUSATIVE = "куртку \"Сураги\" бриг-медика",
		INSTRUMENTAL = "курткой \"Сураги\" бриг-медика",
		PREPOSITIONAL = "куртке \"Сураги\" бриг-медика",
	)

/obj/item/clothing/suit/storage/suragi_jacket/virus
	name = "Virology Suragi Jacket"
	desc = "Стандартная зелёно-белая куртка от \"Сураги Кит\". Очень прочная. Поздравляем, это единственная куртка серии без смешного описания. Скука."
	icon_state = "suragi_jacket_virus"
	item_state = "suragi_jacket_virus"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 5, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/analyzer, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/applicator,/obj/item/healthanalyzer,/obj/item/flashlight/pen, /obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/paper,
	/obj/item/stack/medical, /obj/item/dnainjector, /obj/item/reagent_containers/hypospray, /obj/item/reagent_containers/food/pill, /obj/item/storage/pill_bottle, /obj/item/rad_laser)

/obj/item/clothing/suit/storage/suragi_jacket/virus/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" вирусолога",
		GENITIVE = "куртки \"Сураги\" вирусолога",
		DATIVE = "куртке \"Сураги\" вирусолога",
		ACCUSATIVE = "куртку \"Сураги\" вирусолога",
		INSTRUMENTAL = "курткой \"Сураги\" вирусолога",
		PREPOSITIONAL = "куртке \"Сураги\" вирусолога",
	)

/obj/item/clothing/suit/storage/suragi_jacket/chem
	name = "Chemistry Suragi Jacket"
	desc = "Стандартная бело-оранжевая куртка от \"Сураги Кит\". Очень прочная. На ярлыке внутри написано: \"ДА НЕ ГРЕЙТЕ ЖЕ ЧЁРТОВО МАСЛО, ГОСПОДИ!\"."
	icon_state = "suragi_jacket_chem"
	item_state = "suragi_jacket_chem"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 5, ACID = 5)
	allowed = list(/obj/item/analyzer, /obj/item/reagent_containers/syringe, /obj/item/reagent_containers/applicator, /obj/item/flashlight/pen, /obj/item/reagent_containers/cup/bottle, /obj/item/reagent_containers/cup/beaker, /obj/item/storage/pill_bottle, /obj/item/paper,
	/obj/item/stack/medical,/obj/item/dnainjector, /obj/item/reagent_containers/dropper, /obj/item/reagent_containers/hypospray, /obj/item/healthanalyzer, /obj/item/reagent_containers/food/pill, /obj/item/rad_laser)

/obj/item/clothing/suit/storage/suragi_jacket/chem/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" химика",
		GENITIVE = "куртки \"Сураги\" химика",
		DATIVE = "куртке \"Сураги\" химика",
		ACCUSATIVE = "куртку \"Сураги\" химика",
		INSTRUMENTAL = "курткой \"Сураги\" химика",
		PREPOSITIONAL = "куртке \"Сураги\" химика",
	)

/obj/item/clothing/suit/storage/suragi_jacket/genetics
	name = "Genetics Suragi Jacket"
	desc = "Стандартная бело-голубая куртка от \"Сураги Кит\". Очень прочная, но не для ваших экспериментов. Снимите её перед облучением, она дорогая."
	icon_state = "suragi_jacket_genet"
	item_state = "suragi_jacket_genet"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/analyzer,/obj/item/stack/medical,/obj/item/dnainjector,/obj/item/reagent_containers/dropper,/obj/item/reagent_containers/syringe,/obj/item/reagent_containers/hypospray,/obj/item/reagent_containers/applicator,/obj/item/healthanalyzer,/obj/item/flashlight/pen,/obj/item/reagent_containers/cup/bottle,/obj/item/reagent_containers/cup/beaker,/obj/item/reagent_containers/food/pill,/obj/item/storage/pill_bottle,/obj/item/paper,/obj/item/rad_laser)

/obj/item/clothing/suit/storage/suragi_jacket/genetics/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" генетика",
		GENITIVE = "куртки \"Сураги\" генетика",
		DATIVE = "куртке \"Сураги\" генетика",
		ACCUSATIVE = "куртку \"Сураги\" генетика",
		INSTRUMENTAL = "курткой \"Сураги\" генетика",
		PREPOSITIONAL = "куртке \"Сураги\" генетика",
	)

/obj/item/clothing/suit/storage/suragi_jacket/robot
	name = "Robotiscist Suragi Jacket"
	desc = "Стандартная бело-чёрная куртка от \"Сураги Кит\". Очень прочная. Начните гонку ядерных вооружений с СБ стильно."
	icon_state = "suragi_jacket_robotist"
	item_state = "suragi_jacket_robotist"
	armor = list(MELEE = 0, BULLET = 0, LASER = 5,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	allowed = list(/obj/item/robotanalyzer, /obj/item/clothing/glasses/welding, /obj/item/analyzer,/obj/item/stack/medical,/obj/item/dnainjector,/obj/item/reagent_containers/dropper,/obj/item/reagent_containers/syringe,/obj/item/reagent_containers/hypospray,/obj/item/reagent_containers/applicator,/obj/item/healthanalyzer,/obj/item/flashlight/pen,/obj/item/reagent_containers/cup/bottle,/obj/item/reagent_containers/cup/beaker,/obj/item/reagent_containers/food/pill,/obj/item/storage/pill_bottle,/obj/item/paper,/obj/item/rad_laser)

/obj/item/clothing/suit/storage/suragi_jacket/robot/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" робототехника",
		GENITIVE = "куртки \"Сураги\" робототехника",
		DATIVE = "куртке \"Сураги\" робототехника",
		ACCUSATIVE = "куртку \"Сураги\" робототехника",
		INSTRUMENTAL = "курткой \"Сураги\" робототехника",
		PREPOSITIONAL = "куртке \"Сураги\" робототехника",
	)

/obj/item/clothing/suit/storage/suragi_jacket/sci
	name = "Science Suragi Jacket"
	desc = "Стандартная бело-чёрная куртка от \"Сураги Кит\". Очень прочная. Из-за какой-то блюспейс-аномалии карманы, похоже, поменялись местами. Увлекательно! И совершенно бесполезно."
	icon_state = "suragi_jacket_scien"
	item_state = "suragi_jacket_scien"
	armor = list(MELEE = 1, BULLET = 1, LASER = 1, ENERGY = 1, BOMB = 1, BIO = 1, FIRE = 1, ACID = 1)
	allowed = list(/obj/item/analyzer,/obj/item/stack/medical,/obj/item/dnainjector,/obj/item/reagent_containers/dropper,/obj/item/reagent_containers/syringe,/obj/item/reagent_containers/hypospray,/obj/item/reagent_containers/applicator,/obj/item/healthanalyzer,/obj/item/flashlight/pen,/obj/item/reagent_containers/cup/bottle,/obj/item/reagent_containers/cup/beaker,/obj/item/reagent_containers/food/pill,/obj/item/storage/pill_bottle,/obj/item/paper,/obj/item/rad_laser)

/obj/item/clothing/suit/storage/suragi_jacket/sci/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" научного отдела",
		GENITIVE = "куртки \"Сураги\" научного отдела",
		DATIVE = "куртке \"Сураги\" научного отдела",
		ACCUSATIVE = "куртку \"Сураги\" научного отдела",
		INSTRUMENTAL = "курткой \"Сураги\" научного отдела",
		PREPOSITIONAL = "куртке \"Сураги\" научного отдела",
	)

/obj/item/clothing/suit/storage/suragi_jacket/janitor
	name = "Janitor Suragi Jacket"
	desc = "Стандартная фиолетовая куртка от \"Сураги Кит\". Очень прочная и легко моется. В ней вы чувствуете себя сутенёром."
	icon_state = "suragi_jacket_jan"
	item_state = "suragi_jacket_jan"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 3, FIRE = 0, ACID = 3)
	allowed = list(/obj/item/soap, /obj/item/reagent_containers/spray/cleaner, /obj/item/storage/bag/trash, /obj/item/lightreplacer)

/obj/item/clothing/suit/storage/suragi_jacket/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "куртка \"Сураги\" уборщика",
		GENITIVE = "куртки \"Сураги\" уборщика",
		DATIVE = "куртке \"Сураги\" уборщика",
		ACCUSATIVE = "куртку \"Сураги\" уборщика",
		INSTRUMENTAL = "курткой \"Сураги\" уборщика",
		PREPOSITIONAL = "куртке \"Сураги\" уборщика",
	)
// Suragi end

/obj/item/clothing/suit/mr_chang_coat
	name = "Marketing agent's haori"
	desc = "Увлекательный наряд уважающего себя продавца. Состав: 95% полиэстера, 15% хлопка, 5% рамена, 456% прибыли."
	icon_state = "mr_chang_coat"
	item_state = "mr_chang_coat"
	armor = list(MELEE = 10, BULLET = 10, LASER = 10,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS|LEGS
	allowed = list()
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/mr_chang_coat/get_ru_names()
	return alist(
		NOMINATIVE = "хаори рекламного агента",
		GENITIVE = "хаори рекламного агента",
		DATIVE = "хаори рекламного агента",
		ACCUSATIVE = "хаори рекламного агента",
		INSTRUMENTAL = "хаори рекламного агента",
		PREPOSITIONAL = "хаори рекламного агента",
	)

/obj/item/clothing/suit/hoodie
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hoodie/plaidhoodie_green
	name = "green plaid hoodie"
	gender = FEMALE
	desc = "Модная зелёная клетчатая толстовка с капюшоном."
	icon_state = "plaidhoodie_green"
	item_state = "plaidhoodie_green"

/obj/item/clothing/suit/hoodie/plaidhoodie_green/get_ru_names()
	return alist(
		NOMINATIVE = "зелёная клетчатая толстовка",
		GENITIVE = "зелёной клетчатой толстовки",
		DATIVE = "зелёной клетчатой толстовке",
		ACCUSATIVE = "зелёную клетчатую толстовку",
		INSTRUMENTAL = "зелёной клетчатой толстовкой",
		PREPOSITIONAL = "зелёной клетчатой толстовке",
	)

/obj/item/clothing/suit/hoodie/plaidhoodie_white
	name = "white plaid hoodie"
	gender = FEMALE
	desc = "Модная белая клетчатая толстовка с капюшоном."
	icon_state = "plaidhoodie_white"
	item_state = "plaidhoodie_white"

/obj/item/clothing/suit/hoodie/plaidhoodie_white/get_ru_names()
	return alist(
		NOMINATIVE = "белая клетчатая толстовка",
		GENITIVE = "белой клетчатой толстовки",
		DATIVE = "белой клетчатой толстовке",
		ACCUSATIVE = "белую клетчатую толстовку",
		INSTRUMENTAL = "белой клетчатой толстовкой",
		PREPOSITIONAL = "белой клетчатой толстовке",
	)

/obj/item/clothing/suit/hoodie/plaidhoodie_red
	name = "red plaid hoodie"
	gender = FEMALE
	desc = "Модная красная клетчатая толстовка с капюшоном."
	icon_state = "plaidhoodie_red"
	item_state = "plaidhoodie_red"

/obj/item/clothing/suit/hoodie/plaidhoodie_red/get_ru_names()
	return alist(
		NOMINATIVE = "красная клетчатая толстовка",
		GENITIVE = "красной клетчатой толстовки",
		DATIVE = "красной клетчатой толстовке",
		ACCUSATIVE = "красную клетчатую толстовку",
		INSTRUMENTAL = "красной клетчатой толстовкой",
		PREPOSITIONAL = "красной клетчатой толстовке",
	)

/obj/item/clothing/suit/hoodie/plaidhoodie_yellow
	name = "yellow plaid hoodie"
	gender = FEMALE
	desc = "Модная жёлтая клетчатая толстовка с капюшоном."
	icon_state = "plaidhoodie_yellow"
	item_state = "plaidhoodie_yellow"

/obj/item/clothing/suit/hoodie/plaidhoodie_yellow/get_ru_names()
	return alist(
		NOMINATIVE = "жёлтая клетчатая толстовка",
		GENITIVE = "жёлтой клетчатой толстовки",
		DATIVE = "жёлтой клетчатой толстовке",
		ACCUSATIVE = "жёлтую клетчатую толстовку",
		INSTRUMENTAL = "жёлтой клетчатой толстовкой",
		PREPOSITIONAL = "жёлтой клетчатой толстовке",
	)

/obj/item/clothing/suit/blackcoat
	name = "black coat"
	desc = "Длинный кожаный плащ. В нём чувствуешь себя человеком."
	icon_state = "blackcoat"
	item_state = "blackcoat"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	flags_inv = HIDEJUMPSUIT
	flags_inv_transparent = HIDEJUMPSUIT
	ignore_suitadjust = FALSE
	suit_adjusted = TRUE
	actions_types = list(/datum/action/item_action/button)
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/blackcoat/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный плащ",
		GENITIVE = "чёрного плаща",
		DATIVE = "чёрному плащу",
		ACCUSATIVE = "чёрный плащ",
		INSTRUMENTAL = "чёрным плащом",
		PREPOSITIONAL = "чёрном плаще",
	)

/obj/item/clothing/suit/towel
	name = "towel"
	desc = "Мягкое хлопковое полотенце."
	icon_state = "towel_long"
	item_state = "towel"
	item_flags = SKIP_ATTACK_MESSAGE
	body_parts_covered = LOWER_TORSO | UPPER_TORSO
	var/drop_amount = 3
	var/wet_stacks_removed = 5
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
	)

/obj/item/clothing/suit/towel/get_ru_names()
	return alist(
		NOMINATIVE = "полотенце",
		GENITIVE = "полотенца",
		DATIVE = "полотенцу",
		ACCUSATIVE = "полотенце",
		INSTRUMENTAL = "полотенцем",
		PREPOSITIONAL = "полотенце",
	)

/obj/item/clothing/suit/towel/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)

/obj/item/clothing/suit/towel/attack_self(mob/living/carbon/user)
	if(!istype(user) || !user.get_wet_stacks())
		return ..()

	INVOKE_ASYNC(src, PROC_REF(wipe_dry), user, user)

/obj/item/clothing/suit/towel/afterattack(mob/living/carbon/target, mob/user, proximity_flag, list/modifiers, status)
	. = ..()

	if(!istype(target) || !target.get_wet_stacks())
		return

	INVOKE_ASYNC(src, PROC_REF(wipe_dry), target, user)

/obj/item/clothing/suit/towel/proc/wipe_dry(mob/living/carbon/target, mob/user)
	if(QDELETED(target) || QDELETED(user) || QDELETED(src))
		return

	if(target == user)
		user.visible_message(
			span_warning("[user] вытира[PLUR_ET_YUT(user)] себя [declent_ru(INSTRUMENTAL)]."),
			span_notice("Вы вытираетесь [declent_ru(INSTRUMENTAL)]."),
		)
	else
		user.visible_message(
			span_warning("[user] начина[PLUR_ET_YUT(user)] вытирать [target.declent_ru(ACCUSATIVE)] [declent_ru(INSTRUMENTAL)]."),
			span_notice("Вы начинаете вытирать [target.declent_ru(ACCUSATIVE)] [declent_ru(INSTRUMENTAL)]."),
			ignored_mobs = target,
		)
		target.balloon_alert(target, "вас вытирают")

	while(!QDELETED(target) && !QDELETED(user) && !QDELETED(src) && target.get_wet_stacks() > 0)
		if(!do_after(user, 2.5 SECONDS, target))
			return
		if(QDELETED(target) || QDELETED(user) || QDELETED(src))
			return
		var/wet_stacks_before = target.get_wet_stacks()
		target.adjust_wet_stacks(-wet_stacks_removed)
		if(target.get_wet_stacks() >= wet_stacks_before)
			return

	to_chat(user, span_notice("Вы вытерли [target == user ? "себя" : target.declent_ru(ACCUSATIVE)] досуха."))

/obj/item/clothing/suit/towel/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.sharp)
		return .

	. |= ATTACK_CHAIN_BLOCKED_ALL
	var/obj/item/stack/sheet/cloth/cloth = new(drop_location(), drop_amount)
	transfer_fingerprints_to(cloth)
	cloth.add_fingerprint(user)
	to_chat(user, span_notice("Вы разрываете [declent_ru(ACCUSATIVE)] на куски."))
	qdel(src)

/obj/item/clothing/suit/towel/alt
	icon_state = "towel_long_alt"
	item_state = "towel_alt"

/obj/item/clothing/suit/towel/alt/equipped(mob/user, slot, initial)
	. = ..()

	if(slot != ITEM_SLOT_CLOTH_OUTER)
		return .

	update_icon(UPDATE_ICON_STATE)
	user.wear_suit_update(src)

/obj/item/clothing/suit/towel/alt/update_icon_state()
	if(ishumanbasic(loc))
		var/mob/living/carbon/human/user = loc
		. = user.gender == FEMALE

	icon_state = "[initial(icon_state)][. ? "_woman" : null]"

/obj/item/clothing/suit/towel/short
	icon_state = "towel"
	drop_amount = 2
	slot_flags = ITEM_SLOT_CLOTH_OUTER | ITEM_SLOT_HEAD
	body_parts_covered = LOWER_TORSO

/obj/item/clothing/suit/towel/short/equipped(mob/user, slot, initial)
	. = ..()

	update_icon(UPDATE_ICON_STATE)

	if(slot & (ITEM_SLOT_CLOTH_OUTER | ITEM_SLOT_HEAD))
		update_equipped_item(update_speedmods = FALSE)

/obj/item/clothing/suit/towel/short/update_icon_state()
	if(!isliving(loc))
		return

	var/mob/living/user = loc
	var/slot = user.get_slot_by_item(src)

	icon_state = "[initial(icon_state)][slot == ITEM_SLOT_HEAD ? "_head" : null]"

/obj/item/clothing/suit/towel/short/alt
	icon_state = "towel_alt"
	item_state = "towel_alt"

/obj/item/clothing/suit/hooded/ghostfacesuit
	name = "Ghostface suit"
	desc = "Чёрный, просторный балахон, что может навеивать смутные напоминания о чём-то."
	icon_state = "ghostface_suit"
	item_state = "ghostface_suit"
	body_parts_covered = UPPER_TORSO|ARMS|LOWER_TORSO|LEGS|FEET
	flags_inv = HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	hoodtype = /obj/item/clothing/head/hooded/ghostface
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/ghostfacesuit/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный балахон",
		GENITIVE = "чёрного балахона",
		DATIVE = "чёрному балахону",
		ACCUSATIVE = "чёрный балахон",
		INSTRUMENTAL = "чёрным балахоном",
		PREPOSITIONAL = "чёрном балахоне",
	)

/obj/item/clothing/suit/hooded/ghostfacesuit/update_icon_state()
	return

/obj/item/clothing/head/hooded/ghostface
	name = "Ghostface hood"
	desc = "Чёрный капюшон. Он вам что-то точно напоминает..."
	icon_state = "ghostface_hood"
	item_state = "ghostface"
	flags_inv = HIDEHEADSETS|HIDEHAIR
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/head/hooded/ghostface/get_ru_names()
	return alist(
		NOMINATIVE = "чёрный капюшон",
		GENITIVE = "чёрного капюшона",
		DATIVE = "чёрному капюшону",
		ACCUSATIVE = "чёрный капюшон",
		INSTRUMENTAL = "чёрным капюшоном",
		PREPOSITIONAL = "чёрном капюшоне",
	)

/obj/item/clothing/head/hooded/ghostface/true
	armor = list(melee = 30, bullet = 10, laser = 5, energy = 5, bomb = 0, bio = 0, fire = 10, acid = 10)

/obj/item/clothing/suit/hooded/ghostfacesuit/devil
	desc = "Чёрный с прожилками красного просторный балахон, что может навеивать смутные напоминания о чём-то."
	icon_state = "devil_ghostface_suit"
	item_state = "devil_ghostface_suit"

/obj/item/clothing/suit/hooded/ghostfacesuit/devil/get_ru_names()
	return alist(
		NOMINATIVE = "кроваво-чёрный балахон",
		GENITIVE = "кроваво-чёрного балахона",
		DATIVE = "кроваво-чёрному балахону",
		ACCUSATIVE = "кроваво-чёрный балахон",
		INSTRUMENTAL = "кроваво-чёрным балахоном",
		PREPOSITIONAL = "кроваво-чёрном балахоне",
	)

/obj/item/clothing/suit/hooded/ghostfacesuit/true
	armor = list(melee = 30, bullet = 10, laser = 5, energy = 5, bomb = 0, bio = 0, fire = 10, acid = 10)
	hoodtype = /obj/item/clothing/head/hooded/ghostface/true

/obj/item/clothing/suit/hooded/ghostfacesuit/devil/true
	armor = list(melee = 30, bullet = 10, laser = 5, energy = 5, bomb = 0, bio = 0, fire = 10, acid = 10)
	hoodtype = /obj/item/clothing/head/hooded/ghostface/true

/obj/item/clothing/suit/hooded/penguin_costume
	name = "penguin suit"
	desc = "Глупый и забавный полноразмерный костюм пингвина."
	icon_state = "penguin"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS|TAIL
	hide_tail_by_species = list(
		SPECIES_TAJARAN,
		SPECIES_UNATHI,
		SPECIES_ASHWALKER_BASIC,
		SPECIES_ASHWALKER_SHAMAN,
		SPECIES_DRACONOID,
		SPECIES_VOX,
		SPECIES_VULPKANIN,
		SPECIES_WRYN,
	)
	hoodtype = /obj/item/clothing/head/hooded/penguin_hood
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
	)

/obj/item/clothing/suit/hooded/penguin_costume/get_ru_names()
	return alist(
		NOMINATIVE = "костюм пингвина",
		GENITIVE = "костюма пингвина",
		DATIVE = "костюму пингвина",
		ACCUSATIVE = "костюм пингвина",
		INSTRUMENTAL = "костюмом пингвина",
		PREPOSITIONAL = "костюме пингвина",
	)

/obj/item/clothing/head/hooded/penguin_hood
	name = "penguin hood"
	desc = "Капюшон от костюма пингвина."
	icon_state = "penguin"
	flags_inv = HIDEHEADSETS|HIDEHAIR
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/head.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/head.dmi',
	)

/obj/item/clothing/head/hooded/penguin_hood/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон костюма пингвина",
		GENITIVE = "капюшона костюма пингвина",
		DATIVE = "капюшону костюма пингвина",
		ACCUSATIVE = "капюшон костюма пингвина",
		INSTRUMENTAL = "капюшоном костюмома пингвина",
		PREPOSITIONAL = "капюшоне костюма пингвина",
	)

/obj/item/clothing/suit/storage/bomber
	name = "bomber"
	desc = "Тёплая толстовка."
	icon_state = "hoody_undershirt"
	item_state = "hoody_undershirt"
	color = "#ffffffff"

/obj/item/clothing/suit/storage/bomber/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/suit/storage/bomber/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)

/obj/item/clothing/suit/storage/bomber/get_ru_names()
	return alist(
		NOMINATIVE = "толстовка",
		GENITIVE = "толстовки",
		DATIVE = "толстовке",
		ACCUSATIVE = "толстовку",
		INSTRUMENTAL = "толстовкой",
		PREPOSITIONAL = "толстовке",
	)

/obj/item/clothing/suit/storage/zazalord
	name = "zaza-lord swag bomber"
	desc = "Бомбер, выпущенный ограниченным тиражом корпорацией \"Robust Softdrinks\" в рамках рекламной компании нового напитка \"Заза\". Выдавался за собранные крышки от бутылок."
	icon_state = "hoody_zaza"
	item_state = "hoody_zaza"

/obj/item/clothing/suit/storage/zazalord/get_ru_names()
	return alist(
		NOMINATIVE = "заза-лорд бомбер",
		GENITIVE = "заза-лорд бомбера",
		DATIVE = "заза-лорд бомберу",
		ACCUSATIVE = "заза-лорд бомбера",
		INSTRUMENTAL = "заза-лорд бомбером",
		PREPOSITIONAL = "заза-лорд бомбере",
	)

/obj/item/clothing/suit/red_jacket
	name = "red jacket"
	gender = FEMALE
	desc = "Стильная красная короткая куртка."
	icon_state = "red_jacket"
	item_state = "red_jacket"
	body_parts_covered = UPPER_TORSO|ARMS
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

/obj/item/clothing/suit/red_jacket/get_ru_names()
	return alist(
		NOMINATIVE = "красная куртка",
		GENITIVE = "красной куртки",
		DATIVE = "красной куртке",
		ACCUSATIVE = "красную куртку",
		INSTRUMENTAL = "красной курткой",
		PREPOSITIONAL = "красной куртке",
	)

/obj/item/clothing/suit/red_jacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Застегнуть/Расстегнуть [declent_ru(ACCUSATIVE)]")
