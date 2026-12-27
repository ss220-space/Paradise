/*
 * Contents:
 *		Welding mask
 *		Cakehat
 *		Ushanka
 *		Pumpkin head
 *		Kitty ears
 *		Cardborg Disguise
 *		Head Mirror
		frog hat
 */

/*
 * Welding mask
 */
/obj/item/clothing/head/welding
	name = "welding helmet"
	desc = "A head-mounted face cover designed to protect the wearer completely from space-arc eye."
	icon_state = "welding"
	base_icon_state = "welding"
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	item_state = "welding"
	materials = list(MAT_METAL=1750, MAT_GLASS=400)
	flash_protect = FLASH_PROTECTION_WELDER
	tint = 2
	can_toggle = TRUE
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 60)
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME
	visor_flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME
	visor_flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH|PEPPERPROOF
	visor_vars_to_toggle = VISOR_FLASHPROTECT | VISOR_TINT
	clothing_flags = parent_type::clothing_flags|STACKABLE_HELMET_EXEMPT
	actions_types = list(/datum/action/item_action/toggle)
	visor_flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME
	resistance_flags = FIRE_PROOF
	/// Name icon_state, which is used for painting
	var/paint = null

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/welding/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Переключить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/head/welding/flamedecal
	name = "flame decal welding helmet"
	desc = "Сварочный шлем с рисунком пламени и несколькими загадочными, едва разборчивыми надписями."
	icon_state = "welding_redflame"

/obj/item/clothing/head/welding/flamedecal/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/welding/flamedecal::name)
		return alist()
	return alist(
		NOMINATIVE = "сварочный шлем с рисунком пламени",
		GENITIVE = "сварочного шлема с рисунком пламени",
		DATIVE = "сварочному шлему с рисунком пламени",
		ACCUSATIVE = "сварочный шлем с рисунком пламени",
		INSTRUMENTAL = "сварочным шлемом с рисунком пламени",
		PREPOSITIONAL = "сварочном шлеме с рисунком пламени",
	)

/obj/item/clothing/head/welding/flamedecal/blue
	name = "blue flame decal welding helmet"
	desc = "Сварочный шлем с рисунком синего пламени."
	icon_state = "welding_blueflame"

/obj/item/clothing/head/welding/flamedecal/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/welding/flamedecal/blue::name)
		return alist()
	return alist(
		NOMINATIVE = "сварочный шлем с синим пламенем",
		GENITIVE = "сварочного шлема с синим пламенем",
		DATIVE = "сварочному шлему с синим пламенем",
		ACCUSATIVE = "сварочный шлем с синим пламенем",
		INSTRUMENTAL = "сварочным шлемом с синим пламенем",
		PREPOSITIONAL = "сварочном шлеме с синим пламенем",
	)

/obj/item/clothing/head/welding/flamedecal/white
	name = "white decal welding helmet"
	desc = "Белый сварочный шлем с нанесённым на него символом."
	icon_state = "welding_white"

/obj/item/clothing/head/welding/flamedecal/white/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/welding/flamedecal/white::name)
		return alist()
	return alist(
		NOMINATIVE = "белый сварочный шлем",
		GENITIVE = "белого сварочного шлема",
		DATIVE = "белому сварочному шлему",
		ACCUSATIVE = "белый сварочный шлем",
		INSTRUMENTAL = "белым сварочным шлемом",
		PREPOSITIONAL = "белом сварочном шлеме",
	)

/obj/item/clothing/head/welding/bigbrother
	name = "big brother decal welding helmet"
	desc = "Сварочный шлем с полосами и красным защитным стеклом."
	icon_state = "welding_bigbrother"

/obj/item/clothing/head/welding/bigbrother/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/welding/bigbrother::name)
		return alist()
	return alist(
		NOMINATIVE = "сварочный шлем Большого Брата",
		GENITIVE = "сварочного шлема Большого Брата",
		DATIVE = "сварочному шлему Большого Брата",
		ACCUSATIVE = "сварочный шлем Большого Брата",
		INSTRUMENTAL = "сварочным шлемом Большого Брата",
		PREPOSITIONAL = "сварочном шлеме Большого Брата",
	)

/obj/item/clothing/head/welding/slavic
	name = "slavic decal welding helmet"
	desc = "Сварочный шлем с полосами и жёлтым защитным стеклом."
	icon_state = "welding_slavic"

/obj/item/clothing/head/welding/slavic/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/welding/slavic::name)
		return alist()
	return alist(
		NOMINATIVE = "славянский сварочный шлем",
		GENITIVE = "славянского сварочного шлема",
		DATIVE = "славянскому сварочному шлему",
		ACCUSATIVE = "славянский сварочный шлем",
		INSTRUMENTAL = "славянским сварочным шлемом",
		PREPOSITIONAL = "славянском сварочном шлеме",
	)

/obj/item/clothing/head/welding/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/head/welding/attackby(obj/item/I, mob/living/user)
	if(istype(I, /obj/item/toy/crayon/spraycan))
		add_fingerprint(user)
		adjust_paint(user, I)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(issoap(I) && paint)
		add_fingerprint(user)
		adjust_paint()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/clothing/head/welding/update_icon_state()
	icon_state = paint ? paint : base_icon_state
	return ..()

/obj/item/clothing/head/welding/proc/adjust_paint(mob/living/user = null, obj/item/toy/crayon/spraycan/spray = null)
	if(spray && user)
		if(paint)
			to_chat(user, span_warning("Похоже, тут уже есть слой краски!"))
			return
		if(!spray.can_paint(src, user))
			return
		var/list/weld_icons = null
		for(var/weld_icon in spray.weld_icons)
			weld_icons += list("[weld_icon]" = image(icon = src.icon, icon_state = spray.weld_icons[weld_icon]))
		var/choice = show_radial_menu(user, src, weld_icons)
		if(!choice || spray.loc != user)
			return
		spray.draw_paint(user)
		paint = spray.weld_icons[choice]
	else
		paint = null
	update_icon(UPDATE_ICON_STATE)
	update_equipped_item(update_speedmods = FALSE)

/*
 * Cakehat
 */
/obj/item/clothing/head/cakehat
	name = "cake-hat"
	gender = FEMALE
	desc = "Выглядит аппетитно!"
	icon_state = "cake0"
	base_icon_state = "cake"
	flags_cover = HEADCOVERSEYES
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	var/on_fire = FALSE
	light_system = OVERLAY_LIGHT
	light_on = FALSE
	light_range = 1.5
	light_color = LIGHT_COLOR_DIM_YELLOW
	heat = T999K

/obj/item/clothing/head/cakehat/get_ru_names()
	return alist(
		NOMINATIVE = "шляпа в виде торта",
		GENITIVE = "шляпы в виде торта",
		DATIVE = "шляпе в виде торта",
		ACCUSATIVE = "шляпу в виде торта",
		INSTRUMENTAL = "шляпой в виде торта",
		PREPOSITIONAL = "шляпе в виде торта",
	)

/obj/item/clothing/head/cakehat/process()
	if(!on_fire)
		return PROCESS_KILL

	var/turf/cake_turf = loc
	if(is_equipped(INCLUDE_POCKETS | INCLUDE_HELD))
		cake_turf = loc.loc

	if(isturf(cake_turf))
		cake_turf.hotspot_expose(700, 1)

/obj/item/clothing/head/cakehat/attack_self(mob/user)
	toggle_cake_light(user)

/obj/item/clothing/head/cakehat/proc/toggle_cake_light(mob/user)
	on_fire = !on_fire
	update_icon(UPDATE_ICON_STATE)
	user?.visible_message(
		span_notice("[user] [on_fire ? "зажига[PLUR_ET_YUT(user)]" : "туш[PLUR_IT_AT(user)]"] [declent_ru(ACCUSATIVE)]."),
		span_notice("Вы [on_fire ? "зажигаете" : "тушите"] [declent_ru(ACCUSATIVE)]."),
	)
	if(on_fire)
		set_light_on(TRUE)
		force = 3
		damtype = BURN
		START_PROCESSING(SSobj, src)
	else
		set_light_on(FALSE)
		force = 0
		damtype = BRUTE
		STOP_PROCESSING(SSobj, src)

/obj/item/clothing/head/cakehat/update_icon_state()
	icon_state = "[base_icon_state][on_fire]"

/obj/item/clothing/head/cakehat/extinguish_light(force = FALSE)
	if(!force || !on_fire)
		return
	toggle_cake_light()

/obj/item/clothing/head/cakehat/get_temperature()
	return on_fire * heat

/*
 * Soviet Hats
 */
/obj/item/clothing/head/ushanka
	name = "ushanka"
	gender = FEMALE
	desc = "Идеальный головной убор для сибирской зимы, да?"
	icon_state = "ushanka"
	item_state = "ushanka"
	flags_inv = HIDEHEADSETS
	cold_protection = HEAD
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT
	dog_fashion = /datum/dog_fashion/head/ushanka
	can_toggle = TRUE
	toggle_on_message = "You raise the ear flaps on"
	toggle_off_message = "You lower the ear flaps on"
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/ushanka/get_ru_names()
	return alist(
		NOMINATIVE = "ушанка",
		GENITIVE = "ушанки",
		DATIVE = "ушанке",
		ACCUSATIVE = "ушанку",
		INSTRUMENTAL = "ушанкой",
		PREPOSITIONAL = "ушанке",
	)

/obj/item/clothing/head/ushanka/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Опустить/поднять уши")

/obj/item/clothing/head/sovietsidecap
	name = "Soviet side cap"
	gender = FEMALE
	desc = "Простая военная пилотка с советской звездой. Вместо защиты даёт революционный дух."
	icon_state = "sovietsidecap"
	item_state = "sovietsidecap"

/obj/item/clothing/head/sovietsidecap/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sovietsidecap::name)
		return alist()
	return alist(
		NOMINATIVE = "советская пилотка",
		GENITIVE = "советской пилотки",
		DATIVE = "советской пилотке",
		ACCUSATIVE = "советскую пилотку",
		INSTRUMENTAL = "советской пилоткой",
		PREPOSITIONAL = "советской пилотке",
	)

/obj/item/clothing/head/sovietofficerhat
	name = "Soviet officer hat"
	gender = FEMALE
	desc = "Офицерская фуражка, выделяющая владельца среди солдат."
	icon_state = "sovietofficerhat"
	item_state = "sovietofficerhat"

/obj/item/clothing/head/sovietofficerhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sovietofficerhat::name)
		return alist()
	return alist(
		NOMINATIVE = "советская офицерская фуражка",
		GENITIVE = "советской офицерской фуражки",
		DATIVE = "советской офицерской фуражке",
		ACCUSATIVE = "советскую офицерскую фуражку",
		INSTRUMENTAL = "советской офицерской фуражкой",
		PREPOSITIONAL = "советской офицерской фуражке",
	)

/obj/item/clothing/head/sovietadmiralhat
	name = "Soviet admiral hat"
	gender = FEMALE
	desc = "Эта фуражка явно принадлежит кому-то очень важному."
	icon_state = "sovietadmiralhat"
	item_state = "sovietadmiralhat"

/obj/item/clothing/head/sovietadmiralhat/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/sovietadmiralhat::name)
		return alist()
	return alist(
		NOMINATIVE = "советская адмиральская фуражка",
		GENITIVE = "советской адмиральской фуражки",
		DATIVE = "советской адмиральской фуражке",
		ACCUSATIVE = "советскую адмиральскую фуражку",
		INSTRUMENTAL = "советской адмиральской фуражкой",
		PREPOSITIONAL = "советской адмиральской фуражке",
	)

/obj/item/clothing/head/soviethelmet
	name = "SSh-68"
	desc = "Советский стальной боевой шлем."
	icon_state = "soviethelm"
	item_state = "soviethelm"
	flags_inv = HIDEHEADSETS|HIDEHAIR
	armor = list(MELEE = 25, BULLET = 35, LASER = 15, ENERGY = 10, BOMB = 30, BIO = 0, FIRE = 30, ACID = 30)
	materials = list(MAT_METAL=2500)

/obj/item/clothing/head/soviethelmet/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/soviethelmet::name)
		return alist()
	return alist(
		NOMINATIVE = "шлем СШ-68",
		GENITIVE = "шлема СШ-68",
		DATIVE = "шлему СШ-68",
		ACCUSATIVE = "шлем СШ-68",
		INSTRUMENTAL = "шлемом СШ-68",
		PREPOSITIONAL = "шлеме СШ-68",
	)

/*
 * Pumpkin head
 */
/obj/item/clothing/head/hardhat/pumpkinhead
	name = "carved pumpkin"
	desc = "Светильник Джека! Считается, что он отгоняет злых духов."
	icon_state = "hardhat0_pumpkin"//Could stand to be renamed
	item_state = "hardhat0_pumpkin"
	item_color = "pumpkin"
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEHAIR
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	light_range = 2 //luminosity when on

/obj/item/clothing/head/hardhat/pumpkinhead/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat/pumpkinhead::name)
		return alist()
	return alist(
		NOMINATIVE = "резная тыква",
		GENITIVE = "резной тыквы",
		DATIVE = "резной тыкве",
		ACCUSATIVE = "резную тыкву",
		INSTRUMENTAL = "резной тыквой",
		PREPOSITIONAL = "резной тыкве",
	)

/obj/item/clothing/head/hardhat/reindeer
	name = "novelty reindeer hat"
	desc = "Искусственные оленьи рога и такой же ненастоящий красный нос."
	icon_state = "hardhat0_reindeer"
	item_state = "hardhat0_reindeer"
	item_color = "reindeer"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	light_range = 1 //luminosity when on
	dog_fashion = /datum/dog_fashion/head/reindeer

/obj/item/clothing/head/hardhat/reindeer/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/hardhat/reindeer::name)
		return alist()
	return alist(
		NOMINATIVE = "шапка с оленьими рогами",
		GENITIVE = "шапки с оленьими рогами",
		DATIVE = "шапке с оленьими рогами",
		ACCUSATIVE = "шапку с оленьими рогами",
		INSTRUMENTAL = "шапкой с оленьими рогами",
		PREPOSITIONAL = "шапке с оленьими рогами",
	)

/*
 * Kitty ears
 */
/obj/item/clothing/head/kitty
	name = "kitty ears"
	gender = PLURAL
	desc = "Пара кошачьих ушек. Мяу!"
	icon_state = "kitty"
	dog_fashion = /datum/dog_fashion/head/kitty
	var/mob/living/carbon/human/previous_owner
	var/outer_state = "kitty"
	var/inner_state = "kittyinner"

/obj/item/clothing/head/kitty/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/kitty::name)
		return alist()
	return alist(
		NOMINATIVE = "кошачьи ушки",
		GENITIVE = "кошачьих ушек",
		DATIVE = "кошачьим ушкам",
		ACCUSATIVE = "кошачьи ушки",
		INSTRUMENTAL = "кошачьими ушками",
		PREPOSITIONAL = "кошачьих ушках",
	)

/obj/item/clothing/head/kitty/mouse
	name = "mouse ears"
	desc = "Пара мышиных ушек. Пи-пи!"
	icon_state = "mousey"
	outer_state = "mousey"
	inner_state = "mouseyinner"

/obj/item/clothing/head/kitty/mouse/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/kitty/mouse::name)
		return alist()
	return alist(
		NOMINATIVE = "мышиные ушки",
		GENITIVE = "мышиных ушек",
		DATIVE = "мышиным ушкам",
		ACCUSATIVE = "мышиные ушки",
		INSTRUMENTAL = "мышиными ушками",
		PREPOSITIONAL = "мышиных ушках",
	)

/obj/item/clothing/head/kitty/Destroy()
	previous_owner = null
	return ..()

/obj/item/clothing/head/kitty/equipped(mob/user, slot, initial)
	. = ..()
	if(. && slot == ITEM_SLOT_HEAD)
		update_look(user)

/obj/item/clothing/head/kitty/proc/update_look(mob/living/carbon/human/user)
	if(!ishuman(user) || user == previous_owner)
		return
	previous_owner = user
	var/obj/item/organ/external/head/head_organ = user.get_organ(BODY_ZONE_HEAD)
	var/icon/new_look = icon('icons/mob/clothing/head.dmi', outer_state)
	new_look.Blend(head_organ.hair_colour, ICON_ADD)
	new_look.Blend(icon('icons/mob/clothing/head.dmi', inner_state), ICON_OVERLAY)
	set_onmob_sheet(ITEM_SLOT_HEAD_STRING, new_look)
	user.update_worn_head()

/obj/item/clothing/head/cardborg
	name = "cardborg helmet"
	desc = "Шлем из картонной коробки."
	icon_state = "cardborg_h"
	item_state = "cardborg_h"
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES|HIDENAME
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH
	species_disguise = "High-tech robot"
	dog_fashion = /datum/dog_fashion/head/cardborg
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/cardborg/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/cardborg::name)
		return alist()
	return alist(
		NOMINATIVE = "картонный шлем",
		GENITIVE = "картонного шлема",
		DATIVE = "картонному шлему",
		ACCUSATIVE = "картонный шлем",
		INSTRUMENTAL = "картонным шлемом",
		PREPOSITIONAL = "картонном шлеме",
	)

/obj/item/clothing/head/cardborg/equipped(mob/living/carbon/human/user, slot, initial)
	. = ..()
	if(ishuman(user) && slot == ITEM_SLOT_HEAD && istype(user.wear_suit, /obj/item/clothing/suit/cardborg))
		var/obj/item/clothing/suit/cardborg/user_suit = user.wear_suit
		user_suit.disguise(user, src)

/obj/item/clothing/head/cardborg/dropped(mob/living/user, slot, silent = FALSE)
	. = ..()
	user.remove_alt_appearance("standard_borg_disguise")

/*
 * Head Mirror
 */
/obj/item/clothing/head/headmirror
	name = "head mirror"
	desc = "Резиновая повязка с блестящим зеркалом спереди. Один из первых признаков сокращения бюджета медотсека."
	icon_state = "head_mirror"
	item_state = "head_mirror"

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/headmirror/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/headmirror::name)
		return alist()
	return alist(
		NOMINATIVE = "налобный рефлектор",
		GENITIVE = "налобного рефлектора",
		DATIVE = "налобному рефлектору",
		ACCUSATIVE = "налобный рефлектор",
		INSTRUMENTAL = "налобным рефлектором",
		PREPOSITIONAL = "налобном рефлекторе",
	)

/obj/item/clothing/head/shapka_pepega
	name = "frog hat"
	desc = "Милая шапочка в виде головы лягушки, окутывающая голову. Мило, мягко и приятно!"
	icon_state = "shapka_pepega"
	item_state = "shapka_pepega"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)
	flags_inv = HIDEHEADSETS|HIDEHAIR

/obj/item/clothing/head/shapka_pepega/get_ru_names()
	return alist(
		NOMINATIVE = "лягушачья шапка",
		GENITIVE = "лягушачьей шапки",
		DATIVE = "лягушачьей шапке",
		ACCUSATIVE = "лягушачью шапку",
		INSTRUMENTAL = "лягушачьей шапкой",
		PREPOSITIONAL = "лягушачьей шапке",
	)

/obj/item/clothing/head/carp_hat
	name = "carp hat"
	desc = "Шапочка в виде устрашающего хищника космоса. Мило!"
	icon_state = "carp_hat"
	item_state = "carp_hat"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)
	flags_inv = HIDEHEADSETS|HIDEHEADHAIR

/obj/item/clothing/head/carp_hat/get_ru_names()
	return alist(
		NOMINATIVE = "карповая шапка",
		GENITIVE = "карповой шапки",
		DATIVE = "карповой шапке",
		ACCUSATIVE = "капровую шапку",
		INSTRUMENTAL = "карповой шапкой",
		PREPOSITIONAL = "карповой шапке",
	)
