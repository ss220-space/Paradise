/obj/item/clothing/suit/armor
	abstract_type = /obj/item/clothing/suit/armor
	allowed = list(
		/obj/item/twohanded/spear/secspear,
		/obj/item/gun/energy,
		/obj/item/reagent_containers/spray/pepper,
		/obj/item/gun/projectile,
		/obj/item/ammo_box,
		/obj/item/ammo_casing,
		/obj/item/melee/baton,
		/obj/item/restraints/handcuffs,
		/obj/item/flashlight/seclite,
		/obj/item/kitchen/knife/combat,
	)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	cold_protection = UPPER_TORSO|LOWER_TORSO
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	heat_protection = UPPER_TORSO|LOWER_TORSO
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	strip_delay = 60
	put_on_delay = 40
	max_integrity = 250
	resistance_flags = NONE
	armor = list(MELEE = 30, BULLET = 30, LASER = 30, ENERGY = 20, BOMB = 25, BIO = 0, FIRE = 50, ACID = 50)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)
	w_class = WEIGHT_CLASS_NORMAL
	undyeable = TRUE

/obj/item/clothing/suit/armor/vest
	name = "armor"
	desc = "Бронежилет, способный выдержать некоторое количество повреждений."
	icon_state = "armor"
	item_state = "armor"
	blood_overlay_type = "armor"
	dog_fashion = /datum/dog_fashion/back

/obj/item/clothing/suit/armor/vest/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/armor/vest::name)
		return ..()
	return alist(
		NOMINATIVE = "бронежилет",
		GENITIVE = "бронежилета",
		DATIVE = "бронежилету",
		ACCUSATIVE = "бронежилет",
		INSTRUMENTAL = "бронежилетом",
		PREPOSITIONAL = "бронежилете",
	)

/obj/item/clothing/suit/armor/vest/jacket
	name = "military jacket"
	gender = FEMALE
	desc = "Старая военная куртка с защитной подкладкой."
	icon_state = "militaryjacket"
	item_state = "militaryjacket"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/suit/armor/vest/jacket/get_ru_names()
	return alist(
		NOMINATIVE = "военная куртка",
		GENITIVE = "военной куртки",
		DATIVE = "военной куртке",
		ACCUSATIVE = "военную куртку",
		INSTRUMENTAL = "военной курткой",
		PREPOSITIONAL = "военной куртке",
	)

/obj/item/clothing/suit/armor/vest/combat
	name = "combat vest"
	icon_state = "armor-combat"
	item_state = "bulletproof"

/obj/item/clothing/suit/armor/vest/combat/get_ru_names()
	return alist(
		NOMINATIVE = "боевой жилет",
		GENITIVE = "боевого жилета",
		DATIVE = "боевому жилету",
		ACCUSATIVE = "боевой жилет",
		INSTRUMENTAL = "боевым жилетом",
		PREPOSITIONAL = "боевом жилете",
	)

/obj/item/clothing/suit/armor/vest/security
	name = "security armor"
	desc = "Бронежилет, защищающий от некоторых повреждений. Имеет крепление для голографического жетона."
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)
	var/obj/item/clothing/accessory/holobadge/attached_badge

/obj/item/clothing/suit/armor/vest/security/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет СБ",
		GENITIVE = "бронежилета СБ",
		DATIVE = "бронежилету СБ",
		ACCUSATIVE = "бронежилет СБ",
		INSTRUMENTAL = "бронежилетом СБ",
		PREPOSITIONAL = "бронежилете СБ",
	)

/obj/item/clothing/suit/armor/vest/security/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins)

/obj/item/clothing/suit/armor/vest/security/update_overlays()
	. = ..()
	if(!attached_badge)
		return
	. += mutable_appearance(icon, "badge")
	update_equipped_item(update_speedmods = FALSE)

/obj/item/clothing/suit/armor/vest/security/update_desc(updates = ALL)
	. = ..()
	if(attached_badge)
		desc = "Бронежилет, защищающий от некоторых повреждений. На нём закреплён [attached_badge.declent_ru(NOMINATIVE)]."
	else
		desc = initial(desc)

/obj/item/clothing/suit/armor/vest/security/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/clothing/accessory/holobadge))
		add_fingerprint(user)
		if(attached_badge)
			to_chat(user, span_warning("На [declent_ru(PREPOSITIONAL)] уже есть [attached_badge.declent_ru(NOMINATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		to_chat(user, span_notice("Вы прицепили [I.declent_ru(ACCUSATIVE)] к [declent_ru(DATIVE)]."))
		attached_badge = I
		var/datum/action/item_action/remove_badge/holoaction = new(src)
		holoaction.Grant(user)
		update_appearance(UPDATE_ICON_STATE|UPDATE_OVERLAYS|UPDATE_DESC)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/clothing/suit/armor/vest/security/attack_self(mob/user)
	if(attached_badge)
		add_fingerprint(user)
		user.put_in_hands(attached_badge)
		for(var/datum/action/item_action/remove_badge/action in actions)
			LAZYREMOVE(actions, action)
			action.Remove(user)
		to_chat(user, span_notice("Вы снимаете [attached_badge.declent_ru(ACCUSATIVE)] с [declent_ru(GENITIVE)]."))
		attached_badge = null
		update_appearance(UPDATE_ICON_STATE|UPDATE_DESC)
		update_equipped_item()
		return
	..()

/obj/item/clothing/suit/armor/vest/blueshield
	name = "blueshield security armor"
	desc = "Бронежилет со знаком офицера \"Синий Щит\"."
	icon_state = "blueshield"
	item_state = "blueshield"

/obj/item/clothing/suit/armor/vest/blueshield/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет офицера \"Синий Щит\"",
		GENITIVE = "бронежилета офицера \"Синий Щит\"",
		DATIVE = "бронежилету офицера \"Синий Щит\"",
		ACCUSATIVE = "бронежилет офицера \"Синий Щит\"",
		INSTRUMENTAL = "бронежилетом офицера \"Синий Щит\"",
		PREPOSITIONAL = "бронежилете офицера \"Синий Щит\"",
	)

/obj/item/clothing/suit/armor/vest/bloody
	name = "bloodied security armor"
	desc = "Жилет, залитый кровью серых комбинезонов. Видал лучшие дни."
	icon_state = "bloody_armor"
	item_state = "bloody_armor"
	sprite_sheets = null

/obj/item/clothing/suit/armor/vest/bloody/get_ru_names()
	return alist(
		NOMINATIVE = "окровавленный бронежилет СБ",
		GENITIVE = "окровавленного бронежилета СБ",
		DATIVE = "окровавленному бронежилету СБ",
		ACCUSATIVE = "окровавленный бронежилет СБ",
		INSTRUMENTAL = "окровавленным бронежилетом СБ",
		PREPOSITIONAL = "окровавленном бронежилете СБ",
	)

/obj/item/clothing/suit/armor/secjacket
	name = "security jacket"
	gender = FEMALE
	desc = "Прочная чёрная куртка из усиленной ткани с эмблемой корпоративной службы безопасности."
	icon_state = "secjacket_open"
	item_state = "secjacket"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	armor = list(melee = 25, bullet = 15, laser = 25, energy = 10, bomb = 25, bio = 0, fire = 50, acid = 50)
	cold_protection = UPPER_TORSO|LOWER_TORSO|ARMS
	heat_protection = UPPER_TORSO|LOWER_TORSO|ARMS
	ignore_suitadjust = FALSE
	adjust_flavour = "unzip"

/obj/item/clothing/suit/armor/secjacket/get_ru_names()
	return alist(
		NOMINATIVE = "куртка СБ",
		GENITIVE = "куртки СБ",
		DATIVE = "куртке СБ",
		ACCUSATIVE = "куртку СБ",
		INSTRUMENTAL = "курткой СБ",
		PREPOSITIONAL = "куртке СБ",
	)

/obj/item/clothing/suit/armor/secjacket/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Открыть/Закрыть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/armor/hos
	name = "armored coat"
	gender = NEUTER
	desc = "Пальто, усиленное специальным сплавом ради защиты и стиля."
	icon_state = "hos"
	item_state = "hos"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS|LEGS
	armor = list(MELEE = 30, BULLET = 30, LASER = 30, ENERGY = 25, BOMB = 25, BIO = 0, FIRE = 70, ACID = 90)
	flags_inv = HIDEJUMPSUIT
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	strip_delay = 80

/obj/item/clothing/suit/armor/hos/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/armor/hos::name)
		return ..()
	return alist(
		NOMINATIVE = "бронированное пальто",
		GENITIVE = "бронированного пальто",
		DATIVE = "бронированному пальто",
		ACCUSATIVE = "бронированное пальто",
		INSTRUMENTAL = "бронированным пальто",
		PREPOSITIONAL = "бронированном пальто",
	)

/obj/item/clothing/suit/armor/hos/alt
	name = "armored trenchoat"
	gender = MALE
	desc = "Плащ, усиленный лёгким кевларом. Воплощение тактической одежды гражданского покроя."
	icon_state = "hostrench_open"
	item_state = "hostrench_open"
	flags_inv_transparent = HIDEJUMPSUIT
	ignore_suitadjust = FALSE
	adjust_flavour = "unbutton"

/// Keeps the mapped Warden coat name instead of showing the standard armor case forms.
/obj/item/clothing/suit/armor/hos/alt/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/armor/hos/alt/get_ru_names()
	return alist(
		NOMINATIVE = "бронированный тренч",
		GENITIVE = "бронированного тренча",
		DATIVE = "бронированному тренчу",
		ACCUSATIVE = "бронированный тренч",
		INSTRUMENTAL = "бронированным тренчем",
		PREPOSITIONAL = "бронированном тренче",
	)

/obj/item/clothing/suit/armor/hos/alt/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Открыть/Закрыть [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/suit/armor/hos/jensen
	name = "armored trenchcoat"
	gender = MALE
	desc = "Тренч, усиленный специальным сплавом ради защиты и стиля."
	icon_state = "jensencoat"
	item_state = "jensencoat"
	flags_inv_transparent = HIDEJUMPSUIT
	sprite_sheets = null

/obj/item/clothing/suit/armor/hos/jensen/get_ru_names()
	return alist(
		NOMINATIVE = "бронированный тренч",
		GENITIVE = "бронированного тренча",
		DATIVE = "бронированному тренчу",
		ACCUSATIVE = "бронированный тренч",
		INSTRUMENTAL = "бронированным тренчем",
		PREPOSITIONAL = "бронированном тренче",
	)

/obj/item/clothing/suit/armor/vest/warden
	name = "Warden's armored jacket"
	gender = FEMALE
	desc = "Бронированная куртка с серебряными знаками различия."
	icon_state = "warden_jacket"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS
	cold_protection = UPPER_TORSO|LOWER_TORSO|HANDS
	heat_protection = UPPER_TORSO|LOWER_TORSO|HANDS
	strip_delay = 70
	resistance_flags = FLAMMABLE
	dog_fashion = null

/obj/item/clothing/suit/armor/vest/warden/get_ru_names()
	return alist(
		NOMINATIVE = "бронированная куртка смотрителя",
		GENITIVE = "бронированной куртки смотрителя",
		DATIVE = "бронированной куртке смотрителя",
		ACCUSATIVE = "бронированную куртку смотрителя",
		INSTRUMENTAL = "бронированной курткой смотрителя",
		PREPOSITIONAL = "бронированной куртке смотрителя",
	)

/obj/item/clothing/suit/armor/vest/warden/alt
	name = "warden's jacket"
	desc = "Тёмно-синяя бронированная куртка с синими погонами и надписью \"Warden\" на нагрудном кармане."
	icon_state = "warden_jacket_alt"

/obj/item/clothing/suit/armor/vest/warden/alt/get_ru_names()
	return alist(
		NOMINATIVE = "куртка смотрителя",
		GENITIVE = "куртки смотрителя",
		DATIVE = "куртке смотрителя",
		ACCUSATIVE = "куртку смотрителя",
		INSTRUMENTAL = "курткой смотрителя",
		PREPOSITIONAL = "куртке смотрителя",
	)

/obj/item/clothing/suit/storage/sec_rps
	name = "security belt-shoulder system"
	gender = FEMALE
	desc = "Снаряжение для офицеров, предпочитающих стиль безопасности."
	icon_state = "sec_rps"
	armor=  list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 5, BIO = 0, FIRE = 0, ACID = 0)
	undyeable = TRUE
	allowed = list(/obj/item/gun/energy,/obj/item/reagent_containers/spray/pepper,/obj/item/gun/projectile,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/flashlight/seclite,/obj/item/kitchen/knife/combat)
	pockets_count = 4
	pockets_max_combined_w_class = 8

/obj/item/clothing/suit/storage/sec_rps/get_ru_names()
	return alist(
		NOMINATIVE = "ременно-плечевая система СБ",
		GENITIVE = "ременно-плечевой системы СБ",
		DATIVE = "ременно-плечевой системе СБ",
		ACCUSATIVE = "ременно-плечевую систему СБ",
		INSTRUMENTAL = "ременно-плечевой системой СБ",
		PREPOSITIONAL = "ременно-плечевой системе СБ",
	)

/obj/item/clothing/suit/armor/vest/capcarapace
	name = "captain's carapace"
	desc = "Бронежилет с керамическими пластинами и наплечниками. Усиленная защита сочетается с подвижностью. Выдаётся лучшим из лучших, хотя и натирает грудь."
	icon_state = "capcarapace"
	armor = list(MELEE = 50, BULLET = 40, LASER = 50, ENERGY = 20, BOMB = 25, BIO = 0, FIRE = 100, ACID = 90)
	dog_fashion = null
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/armor/vest/capcarapace/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет капитана",
		GENITIVE = "бронежилета капитана",
		DATIVE = "бронежилету капитана",
		ACCUSATIVE = "бронежилет капитана",
		INSTRUMENTAL = "бронежилетом капитана",
		PREPOSITIONAL = "бронежилете капитана",
	)

/obj/item/clothing/suit/armor/vest/capcarapace/alt
	name = "captain's parade jacket"
	gender = FEMALE
	desc = "На случай, когда обычный бронежилет слишком непритязателен."
	icon_state = "capformal"
	item_state = "capspacesuit"

/obj/item/clothing/suit/armor/vest/capcarapace/alt/get_ru_names()
	return alist(
		NOMINATIVE = "парадная куртка капитана",
		GENITIVE = "парадной куртки капитана",
		DATIVE = "парадной куртке капитана",
		ACCUSATIVE = "парадную куртку капитана",
		INSTRUMENTAL = "парадной курткой капитана",
		PREPOSITIONAL = "парадной куртке капитана",
	)

/obj/item/clothing/suit/armor/riot
	gender = FEMALE
	name = "Riot Suit"
	desc = "Броня с толстой защитной прокладкой для защиты от ударов в ближнем бою. Выглядит неповоротливой."
	icon_state = "riot"
	item_state = "swat_suit"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	armor = list(MELEE = 50, BULLET = 10, LASER = 10, ENERGY = 20, BOMB = 0, BIO = 0, FIRE = 80, ACID = 80)
	flags_inv = HIDEJUMPSUIT
	flags_inv_transparent = HIDEJUMPSUIT
	strip_delay = 80
	put_on_delay = 60
	hide_tail_by_species = list(SPECIES_VOX)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
	)

/obj/item/clothing/suit/armor/riot/get_ru_names()
	return alist(
		NOMINATIVE = "противоударная броня",
		GENITIVE = "противоударной брони",
		DATIVE = "противоударной броне",
		ACCUSATIVE = "противоударную броню",
		INSTRUMENTAL = "противоударной бронёй",
		PREPOSITIONAL = "противоударной броне",
	)

/obj/item/clothing/suit/armor/riot/knight
	gender = MALE
	name = "plate armour"
	desc = "Классические латы, отлично защищающие от ударов в ближнем бою."
	icon_state = "knight_green"
	item_state = "knight_green"
	slowdown = 1
	hide_tail_by_species = list(SPECIES_VULPKANIN)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/riot/knight/get_ru_names()
	return alist(
		NOMINATIVE = "латный доспех",
		GENITIVE = "латного доспеха",
		DATIVE = "латному доспеху",
		ACCUSATIVE = "латный доспех",
		INSTRUMENTAL = "латным доспехом",
		PREPOSITIONAL = "латном доспехе",
	)

/obj/item/clothing/suit/armor/riot/knight/yellow
	icon_state = "knight_yellow"
	item_state = "knight_yellow"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/riot/knight/blue
	icon_state = "knight_blue"
	item_state = "knight_blue"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/riot/knight/red
	icon_state = "knight_red"
	item_state = "knight_red"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/riot/knight/templar
	name = "crusader armour"
	desc = "На то воля Божья!"
	icon_state = "knight_templar"
	item_state = "knight_templar"
	allowed = list(/obj/item/nullrod/claymore, /obj/item/storage/belt/claymore)
	armor = list(melee = 25, bullet = 5, laser = 5, energy = 5, bomb = 0, bio = 0, fire = 80, acid = 80)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/riot/knight/templar/get_ru_names()
	return alist(
		NOMINATIVE = "доспех крестоносца",
		GENITIVE = "доспеха крестоносца",
		DATIVE = "доспеху крестоносца",
		ACCUSATIVE = "доспех крестоносца",
		INSTRUMENTAL = "доспехом крестоносца",
		PREPOSITIONAL = "доспехе крестоносца",
	)

/obj/item/clothing/suit/armor/vest/durathread
	name = "durathread vest"
	desc = "Жилет из дюраткани с кожаными вставками, служащими защитными пластинами."
	icon_state = "durathread"
	item_state = "durathread"
	max_integrity = 200
	resistance_flags = FLAMMABLE
	armor = list(MELEE = 20, BULLET = 10, LASER = 30, ENERGY = 15, BOMB = 15, BIO = 0, FIRE = 40, ACID = 50)

/obj/item/clothing/suit/armor/vest/durathread/get_ru_names()
	return alist(
		NOMINATIVE = "жилет из дюраткани",
		GENITIVE = "жилета из дюраткани",
		DATIVE = "жилету из дюраткани",
		ACCUSATIVE = "жилет из дюраткани",
		INSTRUMENTAL = "жилетом из дюраткани",
		PREPOSITIONAL = "жилете из дюраткани",
	)

/obj/item/clothing/suit/armor/bulletproof
	gender = FEMALE
	name = "Bulletproof Vest"
	desc = "Броня, хорошо защищающая от огнестрельного оружия и в меньшей степени от взрывов."
	icon_state = "bulletproof"
	item_state = "armor"
	blood_overlay_type = "armor"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	armor = list(MELEE = 15, BULLET = 45, LASER = 10, ENERGY = 20, BOMB = 40, BIO = 0, FIRE = 50, ACID = 50)
	strip_delay = 70
	put_on_delay = 50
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
	)

/// Preserves custom names on armor placed for the Special Reaction Team.
/obj/item/clothing/suit/armor/bulletproof/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/clothing/suit/armor/bulletproof/get_ru_names()
	return alist(
		NOMINATIVE = "противопульная броня",
		GENITIVE = "противопульной брони",
		DATIVE = "противопульной броне",
		ACCUSATIVE = "противопульную броню",
		INSTRUMENTAL = "противопульной бронёй",
		PREPOSITIONAL = "противопульной броне",
	)

/obj/item/clothing/suit/armor/laserproof
	name = "Ablative Armor Vest"
	desc = "Экспериментальный высокотехнологичный бронежилет, изготовленный из светоотражающего материала, предназначен для отражения энергетических лучей. Устаревшая амуниция, была снята с вооружения \"Нанотрейзен\"."
	icon_state = "armor_reflec"
	item_state = "armor_reflec"
	blood_overlay_type = "armor"
	armor = list(MELEE = 10, BULLET = 10, LASER = 60, ENERGY = 50, BOMB = 0, BIO = 0, FIRE = 100, ACID = 100)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/hit_reflect_chance = 50

/obj/item/clothing/suit/armor/laserproof/get_ru_names()
	return alist(
		NOMINATIVE = "абляционный бронежилет",
		GENITIVE = "абляционного бронежилета",
		DATIVE = "абляционному бронежилету",
		ACCUSATIVE = "абляционный бронежилет",
		INSTRUMENTAL = "абляционным бронежилетом",
		PREPOSITIONAL = "абляционном бронежилете",
	)

/obj/item/clothing/suit/armor/laserproof/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/high_value_item)

/obj/item/clothing/suit/armor/laserproof/IsReflect()
	return prob(hit_reflect_chance)

/obj/item/clothing/suit/armor/vest/det_suit
	desc = "Бронежилет с жетоном детектива."
	icon_state = "detective-armor"
	allowed = list(/obj/item/tank/internals/emergency_oxygen,/obj/item/reagent_containers/spray/pepper,/obj/item/flashlight,/obj/item/gun,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/storage/fancy/cigarettes,/obj/item/lighter,/obj/item/detective_scanner,/obj/item/taperecorder)
	resistance_flags = FLAMMABLE
	dog_fashion = null

//Reactive armor
/obj/item/clothing/suit/armor/reactive
	name = "reactive armor"
	gender = FEMALE
	desc = "Похоже, почему-то не работает."
	var/active = FALSE
	var/emp_d = FALSE
	icon_state = "reactiveoff"
	item_state = "reactiveoff"
	blood_overlay_type = "armor"
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 100)
	actions_types = list(/datum/action/item_action/toggle)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	hit_reaction_chance = 50

/obj/item/clothing/suit/armor/reactive/get_ru_names()
	return alist(
		NOMINATIVE = "реактивная броня",
		GENITIVE = "реактивной брони",
		DATIVE = "реактивной броне",
		ACCUSATIVE = "реактивную броню",
		INSTRUMENTAL = "реактивной бронёй",
		PREPOSITIONAL = "реактивной броне",
	)

/obj/item/clothing/suit/armor/reactive/update_icon_state()
	icon_state =  "reactive[active ? "" : "off"]"
	item_state =  "reactive[active ? "" : "off"]"

/obj/item/clothing/suit/armor/reactive/attack_self(mob/user)
	if(emp_d)
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] отключён из-за электромагнитного импульса!"))
		return
	active = !active
	update_icon(UPDATE_ICON_STATE)
	add_fingerprint(user)
	to_chat(user, span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] теперь [active ? "активен" : "неактивен"]."))
	update_equipped_item()

/obj/item/clothing/suit/armor/reactive/emp_act(severity)
	active = FALSE
	emp_d = TRUE
	update_icon(UPDATE_ICON_STATE)
	addtimer(CALLBACK(src, PROC_REF(reboot)), 100 / severity)
	if(ishuman(loc))
		var/mob/living/carbon/human/user = loc
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] начинает глючить!"))
		update_equipped_item()
	..()

/obj/item/clothing/suit/armor/reactive/proc/reboot()
	emp_d = FALSE
	if(ishuman(loc))
		var/mob/living/carbon/human/user = loc
		update_equipped_item()
		to_chat(user, span_notice("Похоже, [declent_ru(NOMINATIVE)] снова функционирует нормально."))

//When the wearer gets hit, this armor will teleport the user a short distance away (to safety or to more danger, no one knows. That's the fun of it!)
/obj/item/clothing/suit/armor/reactive/teleport
	name = "reactive teleport armor"
	desc = "Кто-то отделил голову нашего директора исследований от туловища!"
	var/tele_range = 2

/obj/item/clothing/suit/armor/reactive/teleport/get_ru_names()
	return alist(
		NOMINATIVE = "реактивная телепортационная броня",
		GENITIVE = "реактивной телепортационной брони",
		DATIVE = "реактивной телепортационной броне",
		ACCUSATIVE = "реактивную телепортационную броню",
		INSTRUMENTAL = "реактивной телепортационной бронёй",
		PREPOSITIONAL = "реактивной телепортационной броне",
	)

/obj/item/clothing/suit/armor/reactive/teleport/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/high_value_item)

/obj/item/clothing/suit/armor/reactive/teleport/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "атаку", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(!active)
		return HIT_RESULT_FAILED
	if(prob(hit_reaction_chance))
		var/mob/living/carbon/human/H = owner
		owner.visible_message(
			span_danger("Реактивная телепортная система отражает [attack_text] [H.declent_ru(GENITIVE)]!")
		)
		var/list/turfs = new/list()
		for(var/turf/T in orange(tele_range, H))
			if(isspaceturf(T))
				continue
			if(T.density)
				continue
			if(T.x>world.maxx-tele_range || T.x<tele_range)
				continue
			if(T.y>world.maxy-tele_range || T.y<tele_range)
				continue
			turfs += T
		if(!length(turfs))
			turfs += pick(/turf in orange(tele_range, H))
		var/turf/picked = pick(turfs)
		if(!isturf(picked))
			return HIT_RESULT_FAILED
		H.forceMove(picked)
		return HIT_RESULT_SUCCESS
	return HIT_RESULT_FAILED

/obj/item/clothing/suit/armor/reactive/fire
	name = "reactive incendiary armor"

/obj/item/clothing/suit/armor/reactive/fire/get_ru_names()
	return alist(
		NOMINATIVE = "реактивная зажигательная броня",
		GENITIVE = "реактивной зажигательной брони",
		DATIVE = "реактивной зажигательной броне",
		ACCUSATIVE = "реактивную зажигательную броню",
		INSTRUMENTAL = "реактивной зажигательной бронёй",
		PREPOSITIONAL = "реактивной зажигательной броне",
	)

/obj/item/clothing/suit/armor/reactive/fire/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "атаку", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(!active)
		return HIT_RESULT_FAILED
	if(prob(hit_reaction_chance))
		owner.visible_message(
			span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] блокирует [attack_text], выпуская струи пламени!")
		)
		for(var/mob/living/carbon/C in range(6, owner))
			if(C != owner)
				C.fire_stacks += 8
				C.IgniteMob()
		owner.fire_stacks = -20
		return HIT_RESULT_SUCCESS
	return HIT_RESULT_FAILED

/obj/item/clothing/suit/armor/reactive/stealth
	name = "reactive stealth armor"

/obj/item/clothing/suit/armor/reactive/stealth/get_ru_names()
	return alist(
		NOMINATIVE = "реактивная маскировочная броня",
		GENITIVE = "реактивной маскировочной брони",
		DATIVE = "реактивной маскировочной броне",
		ACCUSATIVE = "реактивную маскировочную броню",
		INSTRUMENTAL = "реактивной маскировочной бронёй",
		PREPOSITIONAL = "реактивной маскировочной броне",
	)

/obj/item/clothing/suit/armor/reactive/stealth/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "удар", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(!active)
		return HIT_RESULT_FAILED
	if(prob(hit_reaction_chance))
		var/mob/living/simple_animal/hostile/illusion/escape/E = new(owner.loc)
		E.Copy_Parent(owner, 50)
		E.GiveTarget(owner) //so it starts running right away
		E.Goto(owner, E.move_to_delay, E.minimum_distance)
		owner.alpha = 0
		owner.visible_message(
			span_danger("[owner] получает [attack_text] в грудь!")
		) //We pretend to be hit, since blocking it would stop the message otherwise
		spawn(40)
			owner.alpha = initial(owner.alpha)
		return HIT_RESULT_SUCCESS

/obj/item/clothing/suit/armor/reactive/tesla
	name = "reactive tesla armor"

/obj/item/clothing/suit/armor/reactive/tesla/get_ru_names()
	return alist(
		NOMINATIVE = "реактивная броня Теслы",
		GENITIVE = "реактивной брони Теслы",
		DATIVE = "реактивной броне Теслы",
		ACCUSATIVE = "реактивную броню Теслы",
		INSTRUMENTAL = "реактивной бронёй Теслы",
		PREPOSITIONAL = "реактивной броне Теслы",
	)

/obj/item/clothing/suit/armor/reactive/tesla/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "атаку", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(!active)
		return HIT_RESULT_FAILED
	if(prob(hit_reaction_chance))
		owner.visible_message(
			span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] блокирует [attack_text], испуская разряды молний!")
		)
		for(var/mob/living/M in view(6, owner))
			if(M == owner)
				continue
			owner.Beam(M,icon_state="lightning[rand(1, 12)]",icon='icons/effects/effects.dmi',time=5)
			M.adjustFireLoss(25)
			playsound(M, 'sound/machines/defib_zap.ogg', 50, TRUE, -1)
		return HIT_RESULT_SUCCESS

//All of the armor below is mostly unused

/obj/item/clothing/suit/armor/centcomm
	name = "Cent. Com. armor"
	gender = FEMALE
	desc = "Бронекостюм, защищающий от некоторых повреждений."
	icon_state = "centcom"
	item_state = "centcom"
	w_class = WEIGHT_CLASS_BULKY
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	allowed = list(/obj/item/gun/energy,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/tank/internals/emergency_oxygen)
	clothing_flags = THICKMATERIAL
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	cold_protection = UPPER_TORSO | LOWER_TORSO | LEGS | FEET | ARMS | HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_TEMP_PROTECT
	sprite_sheets = null
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 50, BOMB = 100, BIO = 100, FIRE = 90, ACID = 90)

/obj/item/clothing/suit/armor/centcomm/get_ru_names()
	return alist(
		NOMINATIVE = "броня Центрального командования",
		GENITIVE = "брони Центрального командования",
		DATIVE = "броне Центрального командования",
		ACCUSATIVE = "броню Центрального командования",
		INSTRUMENTAL = "бронёй Центрального командования",
		PREPOSITIONAL = "броне Центрального командования",
	)

/obj/item/clothing/suit/armor/heavy
	name = "heavy armor"
	gender = FEMALE
	desc = "Тяжёлый бронекостюм, способный выдерживать умеренные повреждения."
	icon_state = "heavy"
	item_state = "swat_suit"
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 50, BOMB = 100, BIO = 100, FIRE = 90, ACID = 90)
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.90
	clothing_flags = THICKMATERIAL
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	slowdown = 3
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	hide_tail_by_species = list(SPECIES_VOX)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/heavy/get_ru_names()
	return alist(
		NOMINATIVE = "тяжёлая броня",
		GENITIVE = "тяжёлой брони",
		DATIVE = "тяжёлой броне",
		ACCUSATIVE = "тяжёлую броню",
		INSTRUMENTAL = "тяжёлой бронёй",
		PREPOSITIONAL = "тяжёлой броне",
	)

/obj/item/clothing/suit/armor/tdome
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 50, BOMB = 100, BIO = 100, FIRE = 90, ACID = 90)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	flags_inv = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	clothing_flags = THICKMATERIAL
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	hide_tail_by_species = list(SPECIES_VOX, SPECIES_VULPKANIN)

/obj/item/clothing/suit/armor/tdome/red
	name = "Red Thunderdome Armor"
	gender = FEMALE
	desc = "Броня красной команды Тандердома."
	icon_state = "tdred"
	item_state = "tdred"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/tdome/red/get_ru_names()
	return alist(
		NOMINATIVE = "броня красной команды арены",
		GENITIVE = "брони красной команды арены",
		DATIVE = "броне красной команды арены",
		ACCUSATIVE = "броню красной команды арены",
		INSTRUMENTAL = "бронёй красной команды арены",
		PREPOSITIONAL = "броне красной команды арены",
	)

/obj/item/clothing/suit/armor/tdome/green
	name = "Green Thunderdome Armor"
	gender = FEMALE
	desc = "Броня зелёной команды Тандердома."
	icon_state = "tdgreen"
	item_state = "tdgreen"
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/tdome/green/get_ru_names()
	return alist(
		NOMINATIVE = "броня зелёной команды арены",
		GENITIVE = "брони зелёной команды арены",
		DATIVE = "броне зелёной команды арены",
		ACCUSATIVE = "броню зелёной команды арены",
		INSTRUMENTAL = "бронёй зелёной команды арены",
		PREPOSITIONAL = "броне зелёной команды арены",
	)

//Non-hardsuit ERT armor.
/obj/item/clothing/suit/armor/vest/ert
	name = "emergency response team armor"
	desc = "Бронежилет бойца отряда быстрого реагирования \"Нанотрейзен\"."
	icon_state = "ertarmor_cmd"
	armor = list(melee = 30, bullet = 30, laser = 30, energy = 30, bomb = 20, bio = 0, fire = 50, acid = 50)

/obj/item/clothing/suit/armor/vest/ert/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет ОБР",
		GENITIVE = "бронежилета ОБР",
		DATIVE = "бронежилету ОБР",
		ACCUSATIVE = "бронежилет ОБР",
		INSTRUMENTAL = "бронежилетом ОБР",
		PREPOSITIONAL = "бронежилете ОБР",
	)

//Commander
/obj/item/clothing/suit/armor/vest/ert/command
	name = "emergency response team commander armor"
	desc = "Бронежилет командира ОБР с синими вставками."

/obj/item/clothing/suit/armor/vest/ert/command/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет командира ОБР",
		GENITIVE = "бронежилета командира ОБР",
		DATIVE = "бронежилету командира ОБР",
		ACCUSATIVE = "бронежилет командира ОБР",
		INSTRUMENTAL = "бронежилетом командира ОБР",
		PREPOSITIONAL = "бронежилете командира ОБР",
	)

//Security
/obj/item/clothing/suit/armor/vest/ert/security
	name = "emergency response team security armor"
	desc = "Бронежилет сотрудника службы безопасности ОБР с красными вставками."
	icon_state = "ertarmor_sec"

/obj/item/clothing/suit/armor/vest/ert/security/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет бойца ОБР",
		GENITIVE = "бронежилета бойца ОБР",
		DATIVE = "бронежилету бойца ОБР",
		ACCUSATIVE = "бронежилет бойца ОБР",
		INSTRUMENTAL = "бронежилетом бойца ОБР",
		PREPOSITIONAL = "бронежилете бойца ОБР",
	)

/obj/item/clothing/suit/armor/vest/ert/security/paranormal
	name = "emergency response team paranormal armor"
	desc = "Бронежилет специалиста по паранормальным угрозам, украшенный символами крестоносцев."
	icon_state = "knight_templar"
	item_state = "knight_templar"
	hide_tail_by_species = list(SPECIES_VOX, SPECIES_VULPKANIN)
	allowed = list(/obj/item/nullrod/claymore, /obj/item/storage/belt/claymore, /obj/item/gun/energy,/obj/item/reagent_containers/spray/pepper,/obj/item/gun/projectile,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/flashlight/seclite,/obj/item/kitchen/knife/combat)
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/armor/vest/ert/security/paranormal/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет паранормального отряда",
		GENITIVE = "бронежилета паранормального отряда",
		DATIVE = "бронежилету паранормального отряда",
		ACCUSATIVE = "бронежилет паранормального отряда",
		INSTRUMENTAL = "бронежилетом паранормального отряда",
		PREPOSITIONAL = "бронежилете паранормального отряда",
	)

//Engineer
/obj/item/clothing/suit/armor/vest/ert/engineer
	name = "emergency response team engineer armor"
	desc = "Бронежилет инженера ОБР с оранжевыми вставками."
	icon_state = "ertarmor_eng"

/obj/item/clothing/suit/armor/vest/ert/engineer/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет инженера ОБР",
		GENITIVE = "бронежилета инженера ОБР",
		DATIVE = "бронежилету инженера ОБР",
		ACCUSATIVE = "бронежилет инженера ОБР",
		INSTRUMENTAL = "бронежилетом инженера ОБР",
		PREPOSITIONAL = "бронежилете инженера ОБР",
	)

//Medical
/obj/item/clothing/suit/armor/vest/ert/medical
	name = "emergency response team medical armor"
	desc = "Бронежилет медика ОБР с красно-белыми вставками."
	icon_state = "ertarmor_med"

/obj/item/clothing/suit/armor/vest/ert/medical/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет медика ОБР",
		GENITIVE = "бронежилета медика ОБР",
		DATIVE = "бронежилету медика ОБР",
		ACCUSATIVE = "бронежилет медика ОБР",
		INSTRUMENTAL = "бронежилетом медика ОБР",
		PREPOSITIONAL = "бронежилете медика ОБР",
	)

//Janitorial
/obj/item/clothing/suit/armor/vest/ert/janitor
	name = "emergency response team janitor armor"
	desc = "Бронежилет уборщика ОБР с красно-белыми вставками."
	icon_state = "ertarmor_jan"

/obj/item/clothing/suit/armor/vest/ert/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет уборщика ОБР",
		GENITIVE = "бронежилета уборщика ОБР",
		DATIVE = "бронежилету уборщика ОБР",
		ACCUSATIVE = "бронежилет уборщика ОБР",
		INSTRUMENTAL = "бронежилетом уборщика ОБР",
		PREPOSITIONAL = "бронежилете уборщика ОБР",
	)

//same defense as basic sec armor
/obj/item/clothing/suit/storage/lawyer/blackjacket/armored
	desc = "Элегантный классический пиджак, усиленный защитным слоем на туловище."
	allowed = list(/obj/item/tank/internals/emergency_oxygen, /obj/item/gun/projectile/revolver, /obj/item/gun/projectile/automatic/pistol)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO
	cold_protection = UPPER_TORSO|LOWER_TORSO
	min_cold_protection_temperature = ARMOR_MIN_TEMP_PROTECT
	heat_protection = UPPER_TORSO|LOWER_TORSO
	max_heat_protection_temperature = ARMOR_MAX_TEMP_PROTECT
	armor = list(melee = 25, bullet = 15, laser = 25, energy = 10, bomb = 25, bio = 0, fire = 40, acid = 40)

//LAVALAND!

/obj/item/clothing/suit/hooded/drake
	name = "drake armour"
	icon_state = "dragon"
	item_state = "dragon"
	desc = "Доспехи, созданные из останков пепельного дракона."
	allowed = ALLOWED_MINING_SUIT_ITEMS
	armor = list(MELEE = 70, BULLET = 30, LASER = 50, ENERGY = 40, BOMB = 70, BIO = 60, FIRE = 100, ACID = 100)
	hoodtype = /obj/item/clothing/head/hooded/drake
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
	)
	hide_tail_by_species = list(SPECIES_VULPKANIN)

/obj/item/clothing/suit/hooded/drake/get_ru_names()
	return alist(
		NOMINATIVE = "доспех из дрейка",
		GENITIVE = "доспеха из дрейка",
		DATIVE = "доспеху из дрейка",
		ACCUSATIVE = "доспех из дрейка",
		INSTRUMENTAL = "доспехом из дрейка",
		PREPOSITIONAL = "доспехе из дрейка",
	)

/obj/item/clothing/suit/hooded/drake/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	// We are in the nullspace
	if(!new_turf)
		return
	if(!is_mining_level(new_turf.z))
		armor = getArmor(melee = 35, bullet = 15, laser = 25, energy = 20, bomb = 35, bio = 30, fire = 50, acid = 50)
		return
	armor = getArmor(melee = 70, bullet = 30, laser = 50, energy = 40, bomb = 70, bio = 60, fire = 100, acid = 100)

/obj/item/clothing/head/hooded/drake
	name = "drake helmet"
	icon_state = "dragon"
	item_state = "dragon"
	desc = "Череп дрейка."
	armor = list(MELEE = 70, BULLET = 30, LASER = 50, ENERGY = 40, BOMB = 70, BIO = 60, FIRE = 100, ACID = 100)
	heat_protection = HEAD
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF|ACID_PROOF
	flags_cover = HEADCOVERSEYES

/obj/item/clothing/head/hooded/drake/get_ru_names()
	return alist(
		NOMINATIVE = "шлем из дрейка",
		GENITIVE = "шлема из дрейка",
		DATIVE = "шлему из дрейка",
		ACCUSATIVE = "шлем из дрейка",
		INSTRUMENTAL = "шлемом из дрейка",
		PREPOSITIONAL = "шлеме из дрейка",
	)

/obj/item/clothing/head/hooded/drake/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	// We are in the nullspace
	if(!new_turf)
		return
	if(!is_mining_level(new_turf.z))
		armor = getArmor(melee = 35, bullet = 15, laser = 25, energy = 20, bomb = 35, bio = 30, fire = 50, acid = 50)
		return
	armor = getArmor(melee = 70, bullet = 30, laser = 50, energy = 40, bomb = 70, bio = 60, fire = 100, acid = 100)

/obj/item/clothing/suit/hooded/goliath
	name = "goliath cloak"
	icon_state = "goliath_cloak"
	item_state = "goliath_cloak"
	desc = "Прочный и практичный плащ, созданный из различных материалов, добытых из монстров. Он пользуется большим спросом у тех, кто ведёт жизнь отшельника или изгнанника."
	allowed = ALLOWED_MINING_SUIT_ITEMS
	armor = list(MELEE = 35, BULLET = 10, LASER = 25, ENERGY = 15, BOMB = 35, BIO = 0, FIRE = 50, ACID = 50) //a fair alternative to bone armor, requiring alternative materials and gaining a suit slot
	hoodtype = /obj/item/clothing/head/hooded/goliath
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|ARMS

/obj/item/clothing/suit/hooded/goliath/get_ru_names()
	return alist(
		NOMINATIVE = "накидка из голиафа",
		GENITIVE = "накидки из голиафа",
		DATIVE = "накидке из голиафа",
		ACCUSATIVE = "накидку из голиафа",
		INSTRUMENTAL = "накидкой из голиафа",
		PREPOSITIONAL = "накидке из голиафа",
	)

/obj/item/clothing/head/hooded/goliath
	name = "goliath cloak hood"
	icon_state = "golhood"
	item_state = "golhood"
	desc = "Защитный и скрывающий капюшон."
	armor = list(MELEE = 35, BULLET = 10, LASER = 25, ENERGY = 15, BOMB = 35, BIO = 0, FIRE = 50, ACID = 50)
	flags_cover = HEADCOVERSEYES

/obj/item/clothing/head/hooded/goliath/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон накидки из голиафа",
		GENITIVE = "капюшона накидки из голиафа",
		DATIVE = "капюшону накидки из голиафа",
		ACCUSATIVE = "капюшон накидки из голиафа",
		INSTRUMENTAL = "капюшоном накидки из голиафа",
		PREPOSITIONAL = "капюшоне накидки из голиафа",
	)

/obj/item/clothing/suit/hooded/goliath/wizard
	armor = list(MELEE = 60, BULLET = 10, LASER = 25, ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 80, ACID = 60)
	hoodtype = /obj/item/clothing/head/hooded/goliath/wizard
	magical = TRUE

/obj/item/clothing/head/hooded/goliath/wizard
	name = "shaman skull"
	icon_state = "shamskull"
	item_state = "shamskull"
	desc = "К передней части переделанного шлема прикрутили череп какого-то дохлого зверя."
	armor = list(MELEE = 60, BULLET = 10, LASER = 25, ENERGY = 10, BOMB = 25, BIO = 0, FIRE = 80, ACID = 60)
	magical = TRUE

/obj/item/clothing/head/hooded/goliath/wizard/get_ru_names()
	return alist(
		NOMINATIVE = "череп шамана",
		GENITIVE = "черепа шамана",
		DATIVE = "черепу шамана",
		ACCUSATIVE = "череп шамана",
		INSTRUMENTAL = "черепом шамана",
		PREPOSITIONAL = "черепе шамана",
	)

//mob_size using for crusher mark
/obj/item/clothing/suit/hooded/goliath/wizard/equipped(mob/living/user, slot, initial = FALSE)
	. = ..()
	if(istype(user) && slot == ITEM_SLOT_HEAD)
		user.mob_size = MOB_SIZE_LARGE

/obj/item/clothing/suit/hooded/goliath/wizard/dropped(mob/living/user, slot, silent = FALSE)
	. = ..()
	if(istype(user)&& slot == ITEM_SLOT_HEAD)
		user.mob_size = MOB_SIZE_HUMAN

/obj/item/clothing/suit/armor/bone
	name = "bone armor"
	desc = "Племенной доспех, созданный из костей животных."
	icon_state = "bonearmor"
	item_state = "bonearmor"
	blood_overlay_type = "armor"
	armor = list(MELEE = 45, BULLET = 30, LASER = 30, ENERGY = 20, BOMB = 40, BIO = 0, FIRE = 50, ACID = 50)
	allowed = ALLOWED_MINING_SUIT_ITEMS
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS
	sprite_sheets = list(
		SPECIES_PLASMAMAN = 'icons/mob/clothing/species/plasmaman/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
	)
	hide_tail_by_species = list(SPECIES_VULPKANIN)

/obj/item/clothing/suit/armor/bone/get_ru_names()
	return alist(
		NOMINATIVE = "костяная броня",
		GENITIVE = "костяной брони",
		DATIVE = "костяной броне",
		ACCUSATIVE = "костяную броню",
		INSTRUMENTAL = "костяной броней",
		PREPOSITIONAL = "костяной броне",
	)

/obj/item/clothing/suit/armor/makeshift_armor
	name = "makeshift armor"
	gender = FEMALE
	desc = "Самодельная броня. Каким-то чудом клейкая лента даёт больше защиты, чем сам знак."
	icon_state = "makeshift_armor"
	item_state = "makeshift_armor"
	resistance_flags = FIRE_PROOF
	armor = list(MELEE = 8, BULLET = 5, LASER = 5, ENERGY = 30, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/obj/item/clothing/suit/armor/makeshift_armor/get_ru_names()
	return alist(
		NOMINATIVE = "самодельная броня",
		GENITIVE = "самодельной брони",
		DATIVE = "самодельной броне",
		ACCUSATIVE = "самодельную броню",
		INSTRUMENTAL = "самодельной бронёй",
		PREPOSITIONAL = "самодельной броне",
	)

//Dredd

/obj/item/clothing/suit/armor/vest/street_judge
	name = "judge's security armor"
	desc = "Идеально подойдёт, если хочется произвести впечатление, а не исполнять обязанности."
	icon_state = "streetjudgearmor"
	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
	)

/obj/item/clothing/suit/armor/vest/street_judge/get_ru_names()
	return alist(
		NOMINATIVE = "бронежилет уличного судьи",
		GENITIVE = "бронежилета уличного судьи",
		DATIVE = "бронежилету уличного судьи",
		ACCUSATIVE = "бронежилет уличного судьи",
		INSTRUMENTAL = "бронежилетом уличного судьи",
		PREPOSITIONAL = "бронежилете уличного судьи",
	)

/obj/item/clothing/suit/armor/cartilage //parent type, used in order not to copy-paste same lines in 3 same armors
	name = "cartilage armor"
	desc = "Полностью завершённая броня, сделанная из хрящевых пластин лавовой рыбы. Крепче своих костяных аналогов."
	gender = FEMALE
	icon_state = "cartilage_set"
	item_state = "cartilage_set"
	blood_overlay_type = "armor"
	allowed = ALLOWED_MINING_SUIT_ITEMS
	armor = list(MELEE = 50, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 60, ACID = 60)
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/armor/cartilage/get_ru_names()
	return alist(
		NOMINATIVE = "броня из хрящевых пластин",
		GENITIVE = "брони из хрящевых пластин",
		DATIVE = "броне из хрящевых пластин",
		ACCUSATIVE = "броню из хрящевых пластин",
		INSTRUMENTAL = "броней из хрящевых пластин",
		PREPOSITIONAL = "броне из хрящевых пластин",
	)

/obj/item/clothing/suit/armor/cartilage/cartilage_pads
	name = "cartilage shoulder pads"
	desc = "Достаточно крепкие наплечники, сделанные из хрящевых пластин. Защищают тело, но не предоставляют защиты для ног. Могут быть улучшены до полноценной брони в случае, если будут соединены с поножами, сделанными из того же материала."
	gender = PLURAL
	icon_state = "cartilage_shoulder_pads"
	item_state = "cartilage_shoulder_pads"
	body_parts_covered = UPPER_TORSO|ARMS

/obj/item/clothing/suit/armor/cartilage/cartilage_pads/get_ru_names()
	return alist(
		NOMINATIVE = "наплечники из хрящевых пластин",
		GENITIVE = "наплечников из хрящевых пластин",
		DATIVE = "наплечникам из хрящевых пластин",
		ACCUSATIVE = "наплечники из хрящевых пластин",
		INSTRUMENTAL = "наплечниками из хрящевых пластин",
		PREPOSITIONAL = "наплечниках из хрящевых пластин",
	)

/obj/item/clothing/suit/armor/cartilage/cartilage_pads/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/clothing/suit/armor/cartilage/cartilage_greaves))
		add_fingerprint(user)
		to_chat(user, span_notice("Вы начинаете подвязывать части брони."))
		if(do_after(user, 4 SECONDS, src, max_interact_count = 1))
			to_chat(user, span_notice("Вы улучшили броню!"))
			var/turf/user_turf = get_turf(user)
			var/obj/item/clothing/suit/armor/cartilage/armor = new(user_turf)
			user.put_in_inactive_hand(armor)
			qdel(I)
			qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/clothing/suit/armor/cartilage/cartilage_greaves
	name = "cartilage greaves"
	desc = "Достаточно крепкие поножи, сделанные из хрящевых пластин. Защищают ноги, но не предоставляют защиты для торса. Могут быть улучшены до полноценной брони в случае, если будут соединены с наплечниками, сделанными из того же материала."
	gender = PLURAL
	icon_state = "cartilage_greaves"
	item_state = "cartilage_greaves"
	body_parts_covered = LOWER_TORSO|LEGS

/obj/item/clothing/suit/armor/cartilage/cartilage_greaves/get_ru_names()
	return alist(
		NOMINATIVE = "поножи из хрящевых пластин",
		GENITIVE = "поножей из хрящевых пластин",
		DATIVE = "поножам из хрящевых пластин",
		ACCUSATIVE = "поножи из хрящевых пластин",
		INSTRUMENTAL = "поножами из хрящевых пластин",
		PREPOSITIONAL = "поножах из хрящевых пластин",
	)

/obj/item/clothing/suit/armor/cartilage/cartilage_greaves/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/clothing/suit/armor/cartilage/cartilage_pads))
		add_fingerprint(user)
		to_chat(user, span_notice("Вы начинаете подвязывать части брони."))
		if(do_after(user, 4 SECONDS, src, max_interact_count = 1))
			to_chat(user, span_notice("Вы улучшили броню!"))
			var/turf/user_turf = get_turf(user)
			var/obj/item/clothing/suit/armor/cartilage/armor = new(user_turf)
			user.put_in_inactive_hand(armor)
			qdel(I)
			qdel(src)
			return ATTACK_CHAIN_BLOCKED_ALL
	return ..()
