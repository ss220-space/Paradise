/obj/item/clothing/mask/gas
	name = "gas mask"
	desc = "Полностью закрывающая лицо маска, которую можно подключить к системе подачи воздуха."
	gender = MALE
	icon_state = "gas_alt"
	clothing_flags = BLOCK_GAS_SMOKE_EFFECT|MASKINTERNALS
	flags_inv = HIDEGLASSES|HIDENAME
	flags_cover = MASKCOVERSMOUTH|MASKCOVERSEYES
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "gas_alt"
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01
	resistance_flags = NONE
	undyeable = TRUE
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)
	/// Max numbers of installable filters
	var/max_filters = 1
	/// List to keep track of each filter
	var/list/gas_filters
	/// Type of filter that spawns on roundstart
	var/starting_filter_type = /obj/item/gas_filter
	/// Cigarette in the mask
	var/obj/item/clothing/mask/cigarette/cig

/obj/item/clothing/mask/gas/get_ru_names()
	return alist(
		NOMINATIVE = "противогаз",
		GENITIVE = "противогаза",
		DATIVE = "противогазу",
		ACCUSATIVE = "противогаз",
		INSTRUMENTAL = "противогазом",
		PREPOSITIONAL = "противогазе",
	)

/obj/item/clothing/mask/gas/Initialize(mapload)
	. = ..()
	if(!max_filters || !starting_filter_type)
		return

	for(var/i in 1 to max_filters)
		var/obj/item/gas_filter/inserted_filter = new starting_filter_type(src)
		LAZYADD(gas_filters, inserted_filter)
	has_filter = TRUE

/// Replaces ordinary starting filters with the /obj/item/gas_filter typepath supplied in filter_type, preserving count and condition.
/obj/item/clothing/mask/gas/proc/replace_default_filters(filter_type)
	if(!ispath(filter_type, /obj/item/gas_filter) || !max_filters || starting_filter_type != /obj/item/gas_filter || !length(gas_filters))
		return
	for(var/index in 1 to length(gas_filters))
		var/obj/item/gas_filter/filter = gas_filters[index]
		if(QDELETED(filter) || filter.type != /obj/item/gas_filter || filter.loc != src)
			continue
		var/obj/item/gas_filter/replacement = new filter_type(src)
		replacement.filter_status = filter.filter_status
		gas_filters[index] = replacement
		qdel(filter)

/obj/item/clothing/mask/gas/separate_worn_overlays(mutable_appearance/standing, mutable_appearance/draw_target)
	. = ..()
	if(cig)
		. += cig.build_worn_icon(default_layer = FACEMASK_LAYER, default_icon_file = 'icons/mob/clothing/mask.dmi')

/obj/item/clothing/mask/gas/Destroy()
	QDEL_LAZYLIST(gas_filters)
	return..()

/obj/item/clothing/mask/gas/equipped(mob/equipee, slot)
	cig?.equipped(equipee, slot)
	return ..()

/obj/item/clothing/mask/gas/adjust_visor(mob/living/user)
	if(!isnull(cig))
		balloon_alert(user, "сигарета мешает!")
		return FALSE
	return ..()

/obj/item/clothing/mask/gas/examine(mob/user)
	. = ..()
	if(cig)
		. += span_notice("В слоте для фильтров застря[GEND_LA_LO_LI(cig)] [cig.declent_ru(NOMINATIVE)].")
	if(max_filters > 0 && !cig)
		. += span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] имеет [max_filters] слот[DECL_0_A_OV(max_filters)] для фильтров.")
	var/filters_count = LAZYLEN(gas_filters)
	if(LAZYLEN(gas_filters) > 0)
		. += span_notice("Сейчас установлено [filters_count] фильтр[DECL_0_A_OV(filters_count)] с прочностью [get_filter_durability()]%.")
		. += span_notice("Фильтры можно извлечь, щёлкнув правой кнопкой мыши пустой рукой по [declent_ru(DATIVE)].")

/obj/item/clothing/mask/gas/Exited(atom/movable/gone)
	. = ..()
	if(gone != cig)
		return
	cig = null
	if(ismob(loc))
		var/mob/wearer = loc
		wearer.update_worn_mask()

/obj/item/clothing/mask/gas/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	var/valid_wearer = ismob(loc)
	var/mob/wearer = loc
	if(istype(tool, /obj/item/clothing/mask/cigarette))
		if(max_filters <= 0 || cig)
			balloon_alert(user, "нельзя вставить!")
			return ..()

		if(has_filter)
			balloon_alert(user, "уже есть фильтр!")
			return ..()

		cig = tool
		if(valid_wearer)
			cig.equipped(loc, wearer.get_slot_by_item(cig))

		cig.forceMove(src)
		if(valid_wearer)
			wearer.update_worn_mask()
		return ITEM_INTERACT_SUCCESS

	if(cig)
		var/cig_interaction = cig.item_interaction(user, tool)
		if(valid_wearer)
			wearer.update_worn_mask()
		return cig_interaction

	if(!istype(tool, /obj/item/gas_filter))
		return ..()

	if(LAZYLEN(gas_filters) >= max_filters)
		return ..()

	if(!user.transfer_item_to_loc(tool, src))
		return ..()

	LAZYADD(gas_filters, tool)
	has_filter = TRUE
	return ITEM_INTERACT_SUCCESS

/obj/item/clothing/mask/gas/attack_hand_secondary(mob/user, list/modifiers)
	if(cig)
		user.put_in_hands(cig)
		cig = null
		if(ismob(loc))
			var/mob/wearer = loc
			wearer.update_worn_mask()
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(!has_filter || !max_filters)
		return SECONDARY_ATTACK_CONTINUE_CHAIN
	for(var/i in 1 to max_filters)
		var/obj/item/gas_filter/filter = locate() in src
		if(!filter)
			continue
		user.put_in_hands(filter)
		LAZYREMOVE(gas_filters, filter)
	if(LAZYLEN(gas_filters) <= 0)
		has_filter = FALSE
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

///Check _masks.dm for this one
/obj/item/clothing/mask/gas/consume_filter(datum/gas_mixture/breath)
	if(LAZYLEN(gas_filters) <= 0 || max_filters == 0)
		return breath
	var/obj/item/gas_filter/gas_filter = pick(gas_filters)
	var/datum/gas_mixture/filtered_breath = gas_filter.reduce_filter_status(breath)
	if(gas_filter.filter_status <= 0)
		LAZYREMOVE(gas_filters, gas_filter)
		qdel(gas_filter)
	if(LAZYLEN(gas_filters) <= 0)
		has_filter = FALSE
	return filtered_breath

/**
 * Getter for overall filter durability, takes into consideration all filters filter_status
 */
/obj/item/clothing/mask/gas/proc/get_filter_durability()
	var/max_filters_durability = LAZYLEN(gas_filters) * 100
	var/current_filters_durability
	for(var/obj/item/gas_filter/gas_filter as anything in gas_filters)
		current_filters_durability += gas_filter.filter_status
	var/durability = (current_filters_durability / max_filters_durability) * 100
	return durability

// MARK: Welding gas mask
/obj/item/clothing/mask/gas/welding
	name = "welding gas mask"
	desc = "Противогаз, со встроенным лицевым щитком и сварочными очками. Был спроектирован ботанами, поэтому выглядит как череп."
	icon_state = "weldingmask"
	item_state = "weldingmask"
	materials = list(MAT_METAL=4000, MAT_GLASS=2000)
	flash_protect = FLASH_PROTECTION_WELDER
	tint = 2
	toggle_message = "You pull the visor down."
	alt_toggle_message = "You push the visor up."
	can_toggle = TRUE
	armor = list(MELEE = 10, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 55)
	origin_tech = "materials=2;engineering=3"
	actions_types = list(/datum/action/item_action/toggle)
	visor_flags_cover = MASKCOVERSEYES
	visor_flags_inv = HIDEGLASSES
	resistance_flags = FIRE_PROOF
	clothing_flags = parent_type::clothing_flags | INTERNALS_ADJUST_EXEMPT
	visor_toggle_up_sound = SFX_VISOR_UP
	visor_toggle_down_sound = SFX_VISOR_DOWN

/obj/item/clothing/mask/gas/welding/get_ru_names()
	return alist(
		NOMINATIVE = "сварочный протовогаз",
		GENITIVE = "сварочного протовогаза",
		DATIVE = "сварочному протовогазу",
		ACCUSATIVE = "сварочный протовогаз",
		INSTRUMENTAL = "сварочным протовогазом",
		PREPOSITIONAL = "сварочном протовогазе",
	)

/obj/item/clothing/mask/gas/welding/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Переключить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/gas/welding/attack_self(mob/user)
	adjust_visor(user)

//marK: Explorer gas mask
/obj/item/clothing/mask/gas/explorer
	name = "explorer gas mask"
	desc = "Противогаз военного качества, который можно подключить к системе подачи воздуха."
	icon_state = "gas_mining"
	armor = list(MELEE = 10, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 0, BIO = 50, FIRE = 20, ACID = 40)
	resistance_flags = FIRE_PROOF
	can_toggle = TRUE
	visor_flags = BLOCK_GAS_SMOKE_EFFECT | MASKINTERNALS
	visor_flags_inv = HIDEFACIALHAIR
	visor_flags_cover = MASKCOVERSMOUTH
	actions_types = list(/datum/action/item_action/adjust)

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/gas/explorer/get_ru_names()
	return alist(
		NOMINATIVE = "противогаз исследователя",
		GENITIVE = "противогаза исследователя",
		DATIVE = "противогазу исследователя",
		ACCUSATIVE = "противогаз исследователя",
		INSTRUMENTAL = "противогазом исследователя",
		PREPOSITIONAL = "противогазе исследователя",
	)

/obj/item/clothing/mask/gas/explorer/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поднять/Опустить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/gas/explorer/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/mask/gas/explorer/visor_toggling()
	. = ..()
	// adjusted = out of the way = smaller = can fit in boxes
	w_class = up ? WEIGHT_CLASS_SMALL : WEIGHT_CLASS_NORMAL

/obj/item/clothing/mask/gas/explorer/folded
	w_class = WEIGHT_CLASS_SMALL

/obj/item/clothing/mask/gas/explorer/folded/Initialize(mapload)
	. = ..()
	visor_toggling()

//Bane gas mask
/obj/item/clothing/mask/banemask
	name = "bane mask"
	desc = "Никому не было до меня дела, пока я не надел маску."
	icon_state = "bane_mask"
	clothing_flags = BLOCK_GAS_SMOKE_EFFECT|MASKINTERNALS
	flags_inv = HIDEHEADSETS|HIDEGLASSES|HIDENAME
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES
	w_class = WEIGHT_CLASS_NORMAL
	item_state = "bane_mask"
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.01

/obj/item/clothing/mask/banemask/get_ru_names()
	return alist(
		NOMINATIVE = "маска Бейна",
		GENITIVE = "маски Бейна",
		DATIVE = "маске Бейна",
		ACCUSATIVE = "маску Бейна",
		INSTRUMENTAL = "маской Бейна",
		PREPOSITIONAL = "маске Бейна",
	)

// MARK: Plague doctor
//Plague Dr suit can be found in clothing/suits/bio.dm
/obj/item/clothing/mask/gas/plaguedoctor
	name = "plague doctor mask"
	desc = "Обновленная версия классической маски, которую можно подключить к системе подачи воздуха."
	gender = FEMALE
	icon_state = "plaguedoctor"
	item_state = "gas_mask"
	armor = list(MELEE = 0, BULLET = 0, LASER = 2, ENERGY = 2, BOMB = 0, BIO = 75, FIRE = 0, ACID = 0)

/obj/item/clothing/mask/gas/plaguedoctor/get_ru_names()
	return alist(
		NOMINATIVE = "маска чумного доктора",
		GENITIVE = "маски чумного доктора",
		DATIVE = "маске чумного доктора",
		ACCUSATIVE = "маску чумного доктора",
		INSTRUMENTAL = "маской чумного доктора",
		PREPOSITIONAL = "маске чумного доктора",
	)

/obj/item/clothing/mask/gas/swat
	name = "SWAT mask"
	desc = "Плотно прилегающая к коже тактическая маска, которую можно подключить к системе подачи воздуха."
	gender = FEMALE
	icon_state = "swat"
	armor = list(MELEE = 15, BULLET = 15, LASER = 15, ENERGY = 15, BOMB = 15, BIO = 50, FIRE = 100, ACID = 50)

/obj/item/clothing/mask/gas/swat/get_ru_names()
	return alist(
		NOMINATIVE = "маска спецназа",
		GENITIVE = "маски спецназа",
		DATIVE = "маске спецназа",
		ACCUSATIVE = "маску спецназа",
		INSTRUMENTAL = "маской спецназа",
		PREPOSITIONAL = "маске спецназа",
	)

/obj/item/clothing/mask/gas/swat/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tts_modifier, SOUND_EFFECT_MASKFILTER)

/obj/item/clothing/mask/gas/syndicate
	name = "syndicate mask"
	desc = "Плотно прилегающая к коже тактическая маска, которую можно подключить к системе подачи воздуха."
	gender = FEMALE
	icon_state = "swat"
	armor = list(MELEE = 15, BULLET = 15, LASER = 15, ENERGY = 15, BOMB = 15, BIO = 50, FIRE = 100, ACID = 50)
	strip_delay = 60

/obj/item/clothing/mask/gas/syndicate/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tts_modifier, SOUND_EFFECT_MASKFILTER)

/obj/item/clothing/mask/gas/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "маска \"Синдиката\"",
		GENITIVE = "маски \"Синдиката\"",
		DATIVE = "маске \"Синдиката\"",
		ACCUSATIVE = "маску \"Синдиката\"",
		INSTRUMENTAL = "маской \"Синдиката\"",
		PREPOSITIONAL = "маске \"Синдиката\"",
	)

// MARK: Clown hat
/obj/item/clothing/mask/gas/clown_hat
	name = "clown wig and mask"
	desc = "Маскарадный набор настоящего проказника. Клоун никогда не будет полноценным без своего парика и маски. Вы можете изменить её внешний вид в руках."
	icon_state = "clown"
	item_state = "clown_hat"
	flags_inv = parent_type::flags_inv|HIDEHAIR
	clothing_flags = MASKINTERNALS
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE
	dog_fashion = /datum/dog_fashion/head/clown
	starting_filter_type = null
	var/static/list/mask_type = list("Истинная форма" = /obj/item/clothing/mask/gas/clown_hat,
							"Женственная форма" = /obj/item/clothing/mask/gas/clown_hat/sexy,
							"Безумная форма" = /obj/item/clothing/mask/gas/clown_hat/joker,
							"Радужная форма" = /obj/item/clothing/mask/gas/clown_hat/rainbow)
	var/static/list/mask_icons = list("Истинная форма" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "clown"),
							"Женственная форма" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "sexyclown"),
							"Безумная форма" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "joker"),
							"Радужная форма" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "rainbow"))


/obj/item/clothing/mask/gas/clown_hat/get_ru_names()
	return alist(
		NOMINATIVE = "клоунский парик с маской",
		GENITIVE = "клоунского парика с маской",
		DATIVE = "клоунскому парику с маской",
		ACCUSATIVE = "клоунский парик с маской",
		INSTRUMENTAL = "клоунским париком с маской",
		PREPOSITIONAL = "клоунском парике с маской",
	)

/obj/item/clothing/mask/gas/clown_hat/proc/mask_action(mob/user)
	var/mask_choice = show_radial_menu(user, src, mask_icons)
	var/picked_mask = mask_type[mask_choice]

	if(QDELETED(src) || !picked_mask)
		return
	if(user.stat || !in_range(user, src))
		return
	var/obj/item/clothing/mask/gas/clown_hat/new_mask = new picked_mask(get_turf(user))
	qdel(src)
	var/obj/item/clothing/weared_mask = user.get_item_by_slot(ITEM_SLOT_MASK)
	if(user.wear_mask)
		user.drop_item_ground(weared_mask)
	user.equip_to_slot(new_mask, ITEM_SLOT_MASK)
	user.balloon_alert(user, "внешний вид изменён!")
	return TRUE

/obj/item/clothing/mask/gas/clown_hat/attack_self(mob/user)
	mask_action(user)

/obj/item/clothing/mask/gas/clown_hat/click_alt(mob/user)
	mask_action(user)

/obj/item/clothing/mask/gas/clown_hat/sexy
	name = "sexy-clown wig and mask"
	desc = "Женственная клоунская маска для начинающих кроссдрессеров или женщин — артисток. Вы можете изменить её внешний вид в руках."
	icon_state = "sexyclown"
	item_state = "sexyclown"

/obj/item/clothing/mask/gas/clown_hat/sexy/get_ru_names()
	return alist(
		NOMINATIVE = "сексуальный клоунский парик с маской",
		GENITIVE = "сексуального клоунского парика с маской",
		DATIVE = "сексуальному клоунскому парику с маской",
		ACCUSATIVE = "сексуальный клоунский парик с маской",
		INSTRUMENTAL = "сексуальным клоунским париком с маской",
		PREPOSITIONAL = "сексуальном клоунском парике с маской",
	)

/obj/item/clothing/mask/gas/clown_hat/joker
	name = "deranged clown wig and mask"
	desc = "Дурацкая клоунская маска, вызывающее безумное веселье. Вы можете изменить её внешний вид в руках."
	icon_state = "joker"
	item_state = "joker"

/obj/item/clothing/mask/gas/clown_hat/joker/get_ru_names()
	return alist(
		NOMINATIVE = "клоунский парик с маской настоящего безумца",
		GENITIVE = "клоунского парика с маской настоящего безумца",
		DATIVE = "клоунскому парику с маской настоящего безумца",
		ACCUSATIVE = "клоунский парик с маской настоящего безумца",
		INSTRUMENTAL = "клоунским париком с маской настоящего безумца",
		PREPOSITIONAL = "клоунском парике с маской настоящего безумца",
	)

/obj/item/clothing/mask/gas/clown_hat/rainbow
	name = "rainbow clown wig and mask"
	desc = "Разноцветная клоунская маска для тех, кто любит ослеплять и впечатлять публику. Вы можете изменить её внешний вид в руках."
	icon_state = "rainbow"
	item_state = "rainbow"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/gas/clown_hat/rainbow/get_ru_names()
	return alist(
		NOMINATIVE = "радужный клоунский парик с маской",
		GENITIVE = "радужного клоунского парика с маской",
		DATIVE = "радужному клоунскому парику с маской",
		ACCUSATIVE = "радужный клоунский парик с маской",
		INSTRUMENTAL = "радужным клоунским париком с маской",
		PREPOSITIONAL = "радужном клоунском парике с маской",
	)

/obj/item/clothing/mask/gas/clownwiz
	name = "wizard clown wig and mask"
	desc = "Некоторые приколы невозможно провернуть без крупицы магии."
	icon_state = "wizzclown"
	item_state = "wizzclown"
	flags_cover = MASKCOVERSEYES
	flags_inv = HIDEHEADSETS|HIDEGLASSES|HIDEHAIR
	magical = TRUE

/obj/item/clothing/mask/gas/clownwiz/get_ru_names()
	return alist(
		NOMINATIVE = "магический клоунский парик с маской",
		GENITIVE = "магического клоунского парика с маской",
		DATIVE = "магическому клоунскому парику с маской",
		ACCUSATIVE = "магический клоунский парик с маской",
		INSTRUMENTAL = "магическим клоунским париком с маской",
		PREPOSITIONAL = "магическом клоунском парике с маской",
	)

/obj/item/clothing/mask/gas/clown_hat/nodrop

/obj/item/clothing/mask/gas/clown_hat/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)


// MARK: Mime mask
/obj/item/clothing/mask/gas/mime
	name = "happy mime mask"
	desc = "Классическая театральная маска, для мастеров пантомимы."
	gender = FEMALE
	icon_state = "happymask"
	item_state = "mime"
	clothing_flags = MASKINTERNALS
	flags_cover = MASKCOVERSEYES
	resistance_flags = FLAMMABLE
	starting_filter_type = null
	var/static/list/mask_type = list("Счастливая маска" = /obj/item/clothing/mask/gas/mime,
							"Печальная маска" = /obj/item/clothing/mask/gas/mime/sad,
							"Злобная маска" = /obj/item/clothing/mask/gas/mime/angry,
							"Равнодушная маска" = /obj/item/clothing/mask/gas/mime/clueless,
							"Маска Трагика" = /obj/item/clothing/mask/gas/mime/morutopia,
							"Сексуальная маска" = /obj/item/clothing/mask/gas/mime/sexy)
	var/static/list/mask_icons = list("Счастливая маска" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "happymask"),
							"Печальная маска" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "sadmask"),
							"Злобная маска" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "angrymask"),
							"Равнодушная маска" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "cluelessmask"),
							"Маска Трагика" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "morutopia"),
							"Сексуальная маска" = image(icon = 'icons/obj/clothing/masks.dmi', icon_state = "sexymime"))

/obj/item/clothing/mask/gas/mime/get_ru_names()
	return alist(
		NOMINATIVE = "счастливая маска мима",
		GENITIVE = "счастливой маски мима",
		DATIVE = "счастливой маске мима",
		ACCUSATIVE = "счастливую маску мима",
		INSTRUMENTAL = "счастливой маской мима",
		PREPOSITIONAL = "счастливой маске мима",
	)

/obj/item/clothing/mask/gas/mime/proc/mask_action(mob/user)
	var/mask_choice = show_radial_menu(user, src, mask_icons)
	var/picked_mask = mask_type[mask_choice]

	if(QDELETED(src) || !picked_mask)
		return
	if(user.stat || !in_range(user, src))
		return
	var/obj/item/clothing/mask/gas/mime/new_mask = new picked_mask(get_turf(user))
	qdel(src)
	var/obj/item/clothing/weared_mask = user.get_item_by_slot(ITEM_SLOT_MASK)
	if(user.wear_mask)
		user.drop_item_ground(weared_mask)
	user.equip_to_slot(new_mask, ITEM_SLOT_MASK)
	user.balloon_alert(user, "внешний вид изменён!")
	return TRUE

/obj/item/clothing/mask/gas/mime/attack_self(mob/user)
	mask_action(user)

/obj/item/clothing/mask/gas/mime/click_alt(mob/user)
	mask_action(user)

/obj/item/clothing/mask/gas/mime/equipped(mob/user, slot, initial)
	. = ..()

	if(!user?.mind || slot != ITEM_SLOT_MASK)
		return


	/*//var/obj/effect/proc_holder/spell/mime/speak/mask/mask_spell = null
	for(var/obj/effect/proc_holder/spell/mime/speak/spell in user.mind.spell_list)
		if(istype(spell, /obj/effect/proc_holder/spell/mime/speak/mask))
			//mask_spell = spell
			continue
		if(spell)
			return

	// if(mask_spell)
	// 	mask_spell.action.enable_invisibility(FALSE)
	// 	return

	user.mind.AddSpell(new /obj/effect/proc_holder/spell/mime/speak/mask)*/

/obj/item/clothing/mask/gas/mime/dropped(mob/user, slot, silent = FALSE)
	. = ..()

	if(!user?.mind || slot != ITEM_SLOT_MASK)
		return


	/*var/obj/effect/proc_holder/spell/mime/speak/mask/spell = locate() in user.mind.spell_list
	if(!spell)
		return

	// if(spell.cooldown_handler.is_on_cooldown())
	// 	spell.action.enable_invisibility(TRUE)
	// 	return

	if(HAS_MIND_TRAIT(user, TRAIT_MIMING))
		spell.cast(list(user))
	user.mind.RemoveSpell(spell)*/

/obj/item/clothing/mask/gas/mime/sad
	name = "sad mime mask"
	icon_state = "sadmask"

/obj/item/clothing/mask/gas/mime/sad/get_ru_names()
	return alist(
		NOMINATIVE = "печальная маска мима",
		GENITIVE = "печальной маски мима",
		DATIVE = "печальной маске мима",
		ACCUSATIVE = "печальную маску мима",
		INSTRUMENTAL = "печальной маской мима",
		PREPOSITIONAL = "печальной маске мима",
	)

/obj/item/clothing/mask/gas/mime/angry
	name = "angry mime mask"
	icon_state = "angrymask"

/obj/item/clothing/mask/gas/mime/angry/get_ru_names()
	return alist(
		NOMINATIVE = "злобная маска мима",
		GENITIVE = "злобной маски мима",
		DATIVE = "злобной маске мима",
		ACCUSATIVE = "злобную маску мима",
		INSTRUMENTAL = "злобной маской мима",
		PREPOSITIONAL = "злобной маске мима",
	)

/obj/item/clothing/mask/gas/mime/clueless
	name = "clueless mime mask"
	icon_state = "cluelessmask"

/obj/item/clothing/mask/gas/mime/clueless/get_ru_names()
	return alist(
		NOMINATIVE = "равнодушная маска мима",
		GENITIVE = "равнодушной маски мима",
		DATIVE = "равнодушной маске мима",
		ACCUSATIVE = "равнодушную маску мима",
		INSTRUMENTAL = "равнодушной маской мима",
		PREPOSITIONAL = "равнодушной маске мима",
	)

/obj/item/clothing/mask/gas/mime/morutopia
	name = "Tragedian mask"
	icon_state = "morutopia"

/obj/item/clothing/mask/gas/mime/morutopia/get_ru_names()
	return alist(
		NOMINATIVE = "маска Трагика",
		GENITIVE = "маски Трагика",
		DATIVE = "маске Трагика",
		ACCUSATIVE = "маску Трагика",
		INSTRUMENTAL = "маской Трагика",
		PREPOSITIONAL = "маске Трагика",
	)

/obj/item/clothing/mask/gas/mime/wizard
	name = "magical mime mask"
	desc = "Маска мима, которая сверкает от наполняющей её силы. Её глаза смотрят вам в душу."
	flags_inv = HIDEHEADSETS|HIDEGLASSES
	magical = TRUE

/obj/item/clothing/mask/gas/mime/wizard/get_ru_names()
	return alist(
		NOMINATIVE = "магическая маска мима",
		GENITIVE = "магической маски мима",
		DATIVE = "магической маске мима",
		ACCUSATIVE = "магическую маску мима",
		INSTRUMENTAL = "магической маской мима",
		PREPOSITIONAL = "магической маске мима",
	)

/obj/item/clothing/mask/gas/mime/nodrop

/obj/item/clothing/mask/gas/mime/nodrop/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/mask/gas/monkeymask
	name = "monkey mask"
	desc = "Маска, которую надевают, когда ведут себя как макаки."
	gender = FEMALE
	icon_state = "monkeymask"
	item_state = "monkeymask"
	resistance_flags = FLAMMABLE
	clothing_flags = MASKINTERNALS

/obj/item/clothing/mask/gas/monkeymask/get_ru_names()
	return alist(
		NOMINATIVE = "маска обезьяны",
		GENITIVE = "маски обезьяны",
		DATIVE = "маске обезьяны",
		ACCUSATIVE = "маску обезьяны",
		INSTRUMENTAL = "маской обезьяны",
		PREPOSITIONAL = "маске обезьяны",
	)

/obj/item/clothing/mask/gas/mime/sexy
	name = "sexy mime mask"
	desc = "Классическая женская маска мима."
	icon_state = "sexymime"
	item_state = "sexymime"

/obj/item/clothing/mask/gas/mime/sexy/get_ru_names()
	return alist(
		NOMINATIVE = "сексуальная маска мима",
		GENITIVE = "сексуальной маски мима",
		DATIVE = "сексуальной маске мима",
		ACCUSATIVE = "сексуальную маску мима",
		INSTRUMENTAL = "сексуальной маской мима",
		PREPOSITIONAL = "сексуальной маске мима",
	)

/obj/item/clothing/mask/gas/mime/old

	name = "classic mime mask"
	desc = "Маска мима прямиком из 2568."
	icon_state = "mime_old"
	item_state = "mime_old"

/obj/item/clothing/mask/gas/mime/old/get_ru_names()
	return alist(
		NOMINATIVE = "классическая маска мима",
		GENITIVE = "классической маски мима",
		DATIVE = "классической маске мима",
		ACCUSATIVE = "классическую маску мима",
		INSTRUMENTAL = "классической маской мима",
		PREPOSITIONAL = "классической маске мима",
	)

// MARK: Cyborg gas mask
/obj/item/clothing/mask/gas/cyborg
	name = "cyborg visor"
	desc = "Бип буп."
	icon_state = "death"
	resistance_flags = FLAMMABLE

/obj/item/clothing/mask/gas/cyborg/get_ru_names()
	return alist(
		NOMINATIVE = "визор робота",
		GENITIVE = "визора робота",
		DATIVE = "визору робота",
		ACCUSATIVE = "визор робота",
		INSTRUMENTAL = "визором робота",
		PREPOSITIONAL = "визоре робота",
	)

/obj/item/clothing/mask/gas/owl_mask
	name = "owl mask"
	desc = "У-у-у-у!"
	gender = FEMALE
	icon_state = "owl"
	resistance_flags = FLAMMABLE
	actions_types = list(/datum/action/item_action/hoot)
	clothing_flags = MASKINTERNALS

/obj/item/clothing/mask/gas/owl_mask/get_ru_names()
	return alist(
		NOMINATIVE = "маска совы",
		GENITIVE = "маски совы",
		DATIVE = "маске совы",
		ACCUSATIVE = "маску совы",
		INSTRUMENTAL = "маской совы",
		PREPOSITIONAL = "маске совы",
	)

/obj/item/clothing/mask/gas/owl_mask/super_hero

/obj/item/clothing/mask/gas/owl_mask/super_hero/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/mask/gas/owl_mask/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Ухнуть")

/obj/item/clothing/mask/gas/owl_mask/attack_self()
	hoot()

/obj/item/clothing/mask/gas/owl_mask/proc/hoot()
	if(cooldown < world.time - 35) // A cooldown, to stop people being jerks
		playsound(src.loc, 'sound/creatures/hoot.ogg', 50, TRUE)
		cooldown = world.time


// MARK: Security gas mask
#define AGGRESSIVENESS_FIRST_POSITION 1
#define AGGRESSIVENESS_SECOND_POSITION 2
#define AGGRESSIVENESS_THIRD_POSITION 3
#define AGGRESSIVENESS_FOURTH_POSITION 4
#define AGGRESSIVENESS_BROKEN 5

/obj/item/clothing/mask/gas/sechailer
	name = "security gas mask"
	desc = "Стандартный противогаз, выдаваемый службе безопасности. Внутри установлен \"Подчи-о-натор 3000\", который проигрывает с дюжину фраз, требующих всякое отребье прекратить всякое сопротивление."
	icon_state = "sechailer"
	item_state = "sechailer"
	armor = list(MELEE = 5, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 0, BIO = 10, FIRE = 10, ACID = 10)
	flags_inv = HIDEFACIALHAIR|HIDENAME
	flags_cover = MASKCOVERSMOUTH | PEPPERPROOF
	visor_flags = BLOCK_GAS_SMOKE_EFFECT | MASKINTERNALS
	visor_vars_to_toggle = VISOR_TINT
	visor_flags_inv = HIDEFACIALHAIR | HIDENAME
	visor_flags_cover = MASKCOVERSMOUTH | PEPPERPROOF
	clothing_traits = list(TRAIT_SECDEATH)
	can_toggle = TRUE
	actions_types = list(/datum/action/item_action/halt, /datum/action/item_action/adjust)
	custom_price = PAYCHECK_CREW
	var/phrase = 1
	var/aggressiveness = AGGRESSIVENESS_FIRST_POSITION
	var/safety = 1
	var/static/list/phrase_list = list(

								"halt"			= "HALT! HALT! HALT! HALT!",
								"bobby"		= "Stop in the name of the Law.",
								"compliance"	= "Compliance is in your best interest.",
								"justice"		= "Prepare for justice!",
								"running"		= "Running will only increase your sentence.",
								"dontmove"		= "Don't move, Creep!",
								"floor"			= "Down on the floor, Creep!",
								"robocop"		= "Dead or alive you're coming with me.",
								"god"			= "God made today for the crooks we could not catch yesterday.",
								"freeze"		= "Freeze, Scum Bag!",
								"imperial"		= "Stop right there, criminal scum!",
								"bash"			= "Stop or I'll bash you.",
								"harry"			= "Go ahead, make my day.",
								"asshole"		= "Stop breaking the law, asshole.",
								"stfu"			= "You have the right to shut the fuck up",
								"shutup"		= "Shut up crime!",
								"super"			= "Face the wrath of the golden bolt.",
								"dredd"			= "I am, the LAW!"
								)

/obj/item/clothing/mask/gas/sechailer/get_ru_names()
	return alist(
		NOMINATIVE = "противогаз службы безопасности",
		GENITIVE = "противогаза службы безопасности",
		DATIVE = "противогазу службы безопасности",
		ACCUSATIVE = "противогаз службы безопасности",
		INSTRUMENTAL = "противогазом службы безопасности",
		PREPOSITIONAL = "противогазе службы безопасности",
	)

/obj/item/clothing/mask/gas/sechailer/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tts_modifier, SOUND_EFFECT_MASKFILTER)

/obj/item/clothing/mask/gas/sechailer/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поднять/Опустить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/gas/sechailer/folded
	w_class = WEIGHT_CLASS_SMALL

/obj/item/clothing/mask/gas/sechailer/folded/Initialize(mapload)
	. = ..()
	visor_toggling()

/obj/item/clothing/mask/gas/sechailer/tactical
	name = "Security gas mask FCO-26"
	desc = "Тактический противогаз чёрного цвета с красными обзорными стёклами. Разработан компанией \"Стальная Гвардия\" специально для сотрудников станционной службы безопасности \"Нанотрейзен\". Обеспечивает защиту лица, глаз и органов дыхания от неблагоприятных условий внешней среды."
	icon_state = "tactical_mask"
	armor = list(MELEE = 10, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 0, BIO = 50, FIRE = 10, ACID = 30)
	flags_inv = HIDEFACIALHAIR | HIDENAME | HIDEGLASSES | HIDEHEADSETS | HIDEHAIR
	visor_flags_inv = NONE
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	visor_flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	aggressiveness = AGGRESSIVENESS_THIRD_POSITION
	phrase = 12
	can_toggle = FALSE
	actions_types = list(/datum/action/item_action/halt)
	custom_price = PAYCHECK_COMMAND

/obj/item/clothing/mask/gas/sechailer/tactical/get_ru_names()
	return alist(
		NOMINATIVE = "тактический противогаз СБ",
		GENITIVE = "тактического противогаза СБ",
		DATIVE = "тактическому противогазу СБ",
		ACCUSATIVE = "тактический противогаз СБ",
		INSTRUMENTAL = "тактическим противогазом СБ",
		PREPOSITIONAL = "тактическом противогазе СБ",
	)

/obj/item/clothing/mask/gas/sechailer/hos
	name = "HOS SWAT mask"
	desc = "Тактический противогаз чёрного цвета с более агрессивным Подчи-о-натором 3000."
	icon_state = "hosmask"
	armor = list(MELEE = 10, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 50, FIRE = 100, ACID = 50)
	flags_inv = HIDEFACIALHAIR | HIDENAME | HIDEGLASSES | HIDEHEADSETS | HIDEHAIR
	visor_flags_inv = NONE
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	visor_flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	aggressiveness = AGGRESSIVENESS_THIRD_POSITION
	phrase = 12
	can_toggle = FALSE
	actions_types = list(/datum/action/item_action/halt)

/obj/item/clothing/mask/gas/sechailer/hos/get_ru_names()
	return alist(
		NOMINATIVE = "тактический противогаз ГСБ",
		GENITIVE = "тактического противогаза ГСБ",
		DATIVE = "тактическому противогазу ГСБ",
		ACCUSATIVE = "тактический противогаз ГСБ",
		INSTRUMENTAL = "тактическим противогазом ГСБ",
		PREPOSITIONAL = "тактическом противогазе ГСБ",
	)

/obj/item/clothing/mask/gas/sechailer/warden
	name = "Warden SWAT mask"
	desc = "Тактический противогаз синего цвета с более агрессивным Подчи-о-натором 3000."
	icon_state = "wardenmask"
	armor = list(MELEE = 10, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 50, FIRE = 100, ACID = 50)
	flags_inv = HIDEFACIALHAIR | HIDENAME | HIDEGLASSES | HIDEHEADSETS | HIDEHAIR
	visor_flags_inv = NONE
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	visor_flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	aggressiveness = AGGRESSIVENESS_THIRD_POSITION
	phrase = 12
	can_toggle = FALSE
	actions_types = list(/datum/action/item_action/halt)

/obj/item/clothing/mask/gas/sechailer/warden/get_ru_names()
	return alist(
		NOMINATIVE = "тактический противогаз смотрителя",
		GENITIVE = "тактического противогаза смотрителя",
		DATIVE = "тактическому противогазу смотрителя",
		ACCUSATIVE = "тактический противогаз смотрителя",
		INSTRUMENTAL = "тактическим противогазом смотрителя",
		PREPOSITIONAL = "тактическом противогазе смотрителя",
	)

/obj/item/clothing/mask/gas/sechailer/swat
	name = "SWAT mask"
	desc = "Тактический противогаз с более агрессивным Подчи-о-натором 3000."
	icon_state = "officermask"
	armor = list(MELEE = 10, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 50, FIRE = 100, ACID = 50)
	flags_inv = HIDEFACIALHAIR | HIDENAME | HIDEGLASSES | HIDEHEADSETS | HIDEHAIR
	visor_flags_inv = NONE
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	visor_flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	aggressiveness = AGGRESSIVENESS_THIRD_POSITION
	phrase = 12
	can_toggle = FALSE
	actions_types = list(/datum/action/item_action/halt)

/obj/item/clothing/mask/gas/sechailer/swat/get_ru_names()
	return alist(
		NOMINATIVE = "тактический противогаз",
		GENITIVE = "тактического противогаза",
		DATIVE = "тактическому противогазу",
		ACCUSATIVE = "тактический противогаз",
		INSTRUMENTAL = "тактическим противогазом",
		PREPOSITIONAL = "тактическом противогазе",
	)

/obj/item/clothing/mask/gas/sechailer/blue
	name = "blue SWAT mask"
	desc = "Тактический противогаз, окрашенный в неоново-синие цвета. Используется для деморализации Грейтадеров."
	icon_state = "blue_sechailer"
	item_state = "blue_sechailer"
	armor = list(MELEE = 10, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 50, FIRE = 100, ACID = 50)
	flags_inv = HIDEFACIALHAIR | HIDENAME | HIDEGLASSES | HIDEHEADSETS | HIDEHAIR
	visor_flags_inv = NONE
	flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	visor_flags_cover = MASKCOVERSMOUTH | MASKCOVERSEYES | PEPPERPROOF
	aggressiveness = AGGRESSIVENESS_THIRD_POSITION
	phrase = 12
	can_toggle = FALSE
	actions_types = list(/datum/action/item_action/halt)

/obj/item/clothing/mask/gas/sechailer/blue/get_ru_names()
	return alist(
		NOMINATIVE = "синий тактический противогаз",
		GENITIVE = "синего тактического противогаза",
		DATIVE = "синему тактическому противогазу",
		ACCUSATIVE = "синий тактический противогаз",
		INSTRUMENTAL = "синимтактическим противогазом",
		PREPOSITIONAL = "синем тактическом противогазе",
	)

/obj/item/clothing/mask/gas/sechailer/cyborg
	name = "security hailer"
	desc = "Набор предзаписанных сообщений, которые киборги используют при преследовании преступников."
	icon = 'icons/obj/device.dmi'
	icon_state = "taperecorder_idle"
	can_toggle = FALSE
	actions_types = list(/datum/action/item_action/halt)

/obj/item/clothing/mask/gas/sechailer/cyborg/get_ru_names()
	return alist(
		NOMINATIVE = "мегафон службы безопасности",
		GENITIVE = "мегафона службы безопасности",
		DATIVE = "мегафону службы безопасности",
		ACCUSATIVE = "мегафон службы безопасности",
		INSTRUMENTAL = "мегафоном службы безопасности",
		PREPOSITIONAL = "мегафоне службы безопасности",
	)

/obj/item/clothing/mask/gas/sechailer/ui_action_click(mob/user, datum/action/action, leftclick = TRUE)
	if(istype(action, /datum/action/item_action/halt) && leftclick)
		halt()
	else if(istype(action, /datum/action/item_action/selectphrase) || (istype(action, /datum/action/item_action/halt) && !leftclick))
		var/key = switch_halt_phrase(user)
		var/datum/action/item_action/halt/halt_action = locate() in actions
		if(halt_action)
			halt_action.name = "[uppertext(key)]!"
			halt_action.UpdateButtonIcon()
	else
		return ..()

/obj/item/clothing/mask/gas/sechailer/proc/switch_halt_phrase(mob/user)
	var/key = phrase_list[phrase]
	var/message = phrase_list[key]

	if(obj_flags & EMAGGED)
		to_chat(user, span_notice("You set the restrictor to: FUCK YOUR CUNT YOU SHIT EATING COCKSUCKER MAN EAT A DONG FUCKING ASS RAMMING SHIT FUCK EAT PENISES IN YOUR FUCK FACE AND SHIT OUT ABORTIONS OF FUCK AND DO SHIT IN YOUR ASS YOU COCK FUCK SHIT MONKEY FUCK ASS WANKER FROM THE DEPTHS OF SHIT."))
		return

	switch(aggressiveness)
		if(AGGRESSIVENESS_FIRST_POSITION)
			phrase = (phrase < 6) ? (phrase + 1) : 1
			key = phrase_list[phrase]
			message = phrase_list[key]
			to_chat(user,span_notice("You set the restrictor to: [message]"))
		if(AGGRESSIVENESS_SECOND_POSITION)
			phrase = (phrase < 11 && phrase >= 7) ? (phrase + 1) : 7
			key = phrase_list[phrase]
			message = phrase_list[key]
			to_chat(user,span_notice("You set the restrictor to: [message]"))
		if(AGGRESSIVENESS_THIRD_POSITION)
			phrase = (phrase < 18 && phrase >= 12 ) ? (phrase + 1) : 12
			key = phrase_list[phrase]
			message = phrase_list[key]
			to_chat(user,span_notice("You set the restrictor to: [message]"))
		if(AGGRESSIVENESS_FOURTH_POSITION)
			phrase = (phrase < 18 && phrase >= 1 ) ? (phrase + 1) : 1
			key = phrase_list[phrase]
			message = phrase_list[key]
			to_chat(user,span_notice("You set the restrictor to: [message]"))
		else
			to_chat(user, span_notice("It's broken."))

	return key

/obj/item/clothing/mask/gas/sechailer/screwdriver_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	switch(aggressiveness)
		if(AGGRESSIVENESS_FIRST_POSITION)
			to_chat(user, span_notice("You set the aggressiveness restrictor to the second position."))
			aggressiveness = AGGRESSIVENESS_SECOND_POSITION
			phrase = 7
		if(AGGRESSIVENESS_SECOND_POSITION)
			to_chat(user, span_notice("You set the aggressiveness restrictor to the third position."))
			aggressiveness = AGGRESSIVENESS_THIRD_POSITION
			phrase = 13
		if(AGGRESSIVENESS_THIRD_POSITION)
			to_chat(user, span_notice("You set the aggressiveness restrictor to the fourth position."))
			aggressiveness = AGGRESSIVENESS_FOURTH_POSITION
			phrase = 1
		if(AGGRESSIVENESS_FOURTH_POSITION)
			to_chat(user, span_notice("You set the aggressiveness restrictor to the first position."))
			aggressiveness = AGGRESSIVENESS_FIRST_POSITION
			phrase = 1
		if(5)
			to_chat(user, span_warning("You adjust the restrictor but nothing happens, probably because its broken."))

/obj/item/clothing/mask/gas/sechailer/wirecutter_act(mob/living/user, obj/item/I)
	. = TRUE
	if(aggressiveness == AGGRESSIVENESS_BROKEN)
		to_chat(user, span_warning("The [name] is already broken."))
		return .
	var/confirm = tgui_alert(user, "Do you want to cut off the voice modulator? Warning: It will destroy mask's functionality.", "Cut voice modulator?", list("Yes", "No"))
	if(confirm != "Yes" || aggressiveness == AGGRESSIVENESS_BROKEN || !Adjacent(user) || user.incapacitated)
		return .
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	aggressiveness = AGGRESSIVENESS_BROKEN
	to_chat(user, span_warning("You have cut off the voice modulator, the mask is broken now."))

/obj/item/clothing/mask/gas/sechailer/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/mask/gas/sechailer/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	if(user)
		to_chat(user, "<span class='warning'>You silently fry [src]'s vocal circuit with the cryptographic sequencer.")
	return TRUE

/obj/item/clothing/mask/gas/sechailer/proc/halt()
	var/key = phrase_list[phrase]
	var/message = phrase_list[key]

	if(cooldown < world.time - 35) // A cooldown, to stop people being jerks
		if(obj_flags & EMAGGED)
			message = "FUCK YOUR CUNT YOU SHIT EATING COCKSUCKER MAN EAT A DONG FUCKING ASS RAMMING SHIT FUCK EAT PENISES IN YOUR FUCK FACE AND SHIT OUT ABORTIONS OF FUCK AND DO SHIT IN YOUR ASS YOU COCK FUCK SHIT MONKEY FUCK ASS WANKER FROM THE DEPTHS OF SHIT."
			usr.visible_message("[usr]'s Compli-o-Nator: <font color='red' size='4'><b>[message]</b></font>")
			playsound(src.loc, 'sound/voice/binsult.ogg', 100, FALSE, 4)
			cooldown = world.time
			return

		usr.visible_message("[usr]'s Compli-o-Nator: <font color='red' size='4'><b>[message]</b></font>")
		playsound(src.loc, "sound/voice/complionator/[key].ogg", 100, FALSE, 4)
		cooldown = world.time

#undef AGGRESSIVENESS_FIRST_POSITION
#undef AGGRESSIVENESS_SECOND_POSITION
#undef AGGRESSIVENESS_THIRD_POSITION
#undef AGGRESSIVENESS_FOURTH_POSITION
#undef AGGRESSIVENESS_BROKEN

// MARK: Ghostface mask
/obj/item/clothing/mask/gas/ghostface
	name = "Ghostface mask"
	desc = "Вытянутая белая маска, рот которой открыт в немом крике. Но вот в чём вопрос — ужаса, или ярости?"
	icon_state = "ghostface_mask"
	item_state = "ghostface_mask"
	flags_inv = HIDEGLASSES
	flags_cover = HIDENAME|MASKCOVERSMOUTH|MASKCOVERSEYES
	species_restricted = list(SPECIES_HUMAN, SPECIES_MACHINEPERSON, SPECIES_SKRELL, SPECIES_SLIMEPERSON, SPECIES_DIONA, SPECIES_NUCLEATION)

/obj/item/clothing/mask/gas/ghostface/get_ru_names()
	return alist(
		NOMINATIVE = "кричащая маска",
		GENITIVE = "кричащей маски",
		DATIVE = "кричащей маске",
		ACCUSATIVE = "кричащую маску",
		INSTRUMENTAL = "кричащей маской",
		PREPOSITIONAL = "кричащей маске",
	)

/obj/item/clothing/mask/gas/ghostface/equipped(mob/user, slot, initial)
	if(ishuman(user))
		if(slot == ITEM_SLOT_MASK)
			var/mob/living/carbon/human/H = user
			H.name_override = "Ghostface"
	. = ..()

/obj/item/clothing/mask/gas/ghostface/dropped(mob/user, slot, silent = FALSE)
	if(ishuman(user))
		if(slot == ITEM_SLOT_MASK)
			var/mob/living/carbon/human/H = user
			if(H.name_override == "Ghostface")
				H.name_override = FALSE
	. = ..()

/obj/item/clothing/mask/gas/ghostface/true
	armor = list(melee = 30, bullet = 10, laser = 5, energy = 5, bomb = 0, bio = 0, fire = 10, acid = 10)
	var/obj/item/voice_changer/ghostface/voice_changer

/obj/item/clothing/mask/gas/ghostface/true/devil
	icon_state = "devil_ghostface_mask"

/obj/item/clothing/mask/gas/ghostface/true/Initialize(mapload)
	. = ..()
	voice_changer = new(src)

/obj/item/clothing/mask/gas/ghostface/true/Destroy()
	QDEL_NULL(voice_changer)
	return ..()

/obj/item/clothing/mask/gas/ghostface/devil
	icon_state = "devil_ghostface_mask"

/obj/item/clothing/mask/gas/mining_medic
	name = "mining respirator"
	desc = "Небольшой респиратор без защитного стекла и с несъёмными фильтрами, который можно подключить к системе подачи воздуха. Защищает лёгкие от попадания пепла."
	flags_inv = HIDENAME
	flags_cover = MASKCOVERSMOUTH
	icon_state = "mining_gas"
	item_state = "mining_gas"

/obj/item/clothing/mask/gas/mining_medic/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрский респиратор",
		GENITIVE = "шахтёрского респиратора",
		DATIVE = "шахтёрскому респиратору",
		ACCUSATIVE = "шахтёрский респиратор",
		INSTRUMENTAL = "шахтёрским респиратоом",
		PREPOSITIONAL = "шахтёрском распираторе",
	)
