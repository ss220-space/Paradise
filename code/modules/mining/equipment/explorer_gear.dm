/****************Explorer's Suit and Mask****************/
/obj/item/clothing/suit/hooded/explorer
	name = "explorer suit"
	desc = "Бронированный костюм, созданный для исследования и работы в суровых условиях."
	icon_state = "explorer"
	item_state = "explorer"
	item_color = "explorer"
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	hoodtype = /obj/item/clothing/head/hooded/explorer
	armor = list(MELEE = 30, BULLET = 20, LASER = 20, ENERGY = 20, BOMB = 50, BIO = 100, FIRE = 50, ACID = 50)
	allowed = ALLOWED_MINING_SUIT_ITEMS
	resistance_flags = FIRE_PROOF
	hide_tail_by_species = list(SPECIES_VOX , SPECIES_VULPKANIN , SPECIES_UNATHI, SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_DRACONOID, SPECIES_TAJARAN)

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
	)

/obj/item/clothing/suit/hooded/explorer/get_ru_names()
	return alist(
		NOMINATIVE = "костюм исследователя",
		GENITIVE = "костюма исследователя",
		DATIVE = "костюму исследователя",
		ACCUSATIVE = "костюм исследователя",
		INSTRUMENTAL = "костюмом исследователя",
		PREPOSITIONAL = "костюме исследователя",
	)

/obj/item/clothing/head/hooded/explorer
	name = "explorer hood"
	desc = "Бронированный капюшон, созданный для исследования и работы в суровых условиях."
	icon_state = "explorer"
	item_state = "explorer"
	flags_cover = HEADCOVERSEYES
	clothing_flags = HEADINTERNALS
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT
	max_heat_protection_temperature = FIRE_HELM_MAX_TEMP_PROTECT
	armor = list(MELEE = 30, BULLET = 20, LASER = 20, ENERGY = 20, BOMB = 50, BIO = 100, FIRE = 50, ACID = 50)
	resistance_flags = FIRE_PROOF

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/head.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/head.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/head.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
	)

/obj/item/clothing/head/hooded/explore/get_ru_names()
	return alist(
		NOMINATIVE = "капюшон исследователя",
		GENITIVE = "капюшона исследователя",
		DATIVE = "капюшону исследователя",
		ACCUSATIVE = "капюшон исследователя",
		INSTRUMENTAL = "капюшоном исследователя",
		PREPOSITIONAL = "капюшоне исследователя",
	)

/obj/item/clothing/suit/space/hostile_environment
	name = "H.E.C.K. suit"
	desc = "Экспериментальный Кинетический Защитный Обшитый Костюм: костюм, специально созданный для защиты от широкого спектра опасностей Лазиса. Прошлому его владельцу этого, видимо, не хватило."
	icon_state = "hostile_env"
	item_state = "hostile_env"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | LAVA_PROOF | ACID_PROOF
	slowdown = 0
	armor = list(MELEE = 70, BULLET = 50, LASER = 50, ENERGY = 50, BOMB = 50, BIO = 100, FIRE = 100, ACID = 100)
	allowed = ALLOWED_MINING_SUIT_ITEMS
	jetpack = /obj/item/tank/jetpack/suit
	jetpack_upgradable = TRUE

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
	)

/obj/item/clothing/suit/space/hostile_environment/get_ru_names()
	return alist(
		NOMINATIVE = "Э.К.З.О. костюм",
		GENITIVE = "Э.К.З.О. костюма ",
		DATIVE = "Э.К.З.О. костюму",
		ACCUSATIVE = "Э.К.З.О. костюм",
		INSTRUMENTAL = "Э.К.З.О. костюмом",
		PREPOSITIONAL = "Э.К.З.О. костюме",
	)

/obj/item/clothing/suit/space/hostile_environment/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)
	AddElement(/datum/element/radiation_protected_clothing)
	START_PROCESSING(SSobj, src)

/obj/item/clothing/suit/space/hostile_environment/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/suit/space/hostile_environment/process()
	var/mob/living/carbon/C = loc
	if(istype(C) && prob(2)) //cursed by bubblegum
		if(prob(15))
			C.cause_hallucination(/datum/hallucination/delusion/preset/demon, "hostile environment suit hallucination", duration = 100, skip_nearby = FALSE)
			to_chat(C, span_colossus("<b>[pick("МЕНЯ НЕ УБИТЬ.", "НАЧНИ ТУТ РЕЗНЮ!", "Я ТЕБЯ ВИЖУ.", "МЫ ОДНО ЦЕЛОЕ!", "СМЕРТИ МЕНЯ НЕ СДЕРЖАТЬ.", "УСТРОЙ КРОВАВУЮ БАНЮ!")]</b>"))
		else
			if(HAS_TRAIT(C, TRAIT_ANOSMIA)) //Anosmia quirk holder cannot fell any smell
				to_chat(C, span_warning("[pick("Вы слышите тихий шепот.", "Вам жарко.", "Вы слышите рёв вдали.")]"))
			else
				to_chat(C, span_warning("[pick("Вы слышите тихий шепот.", "Вы чуете пепел.", "Вам жарко.", "Вы слышите рёв вдали.")]"))

/obj/item/clothing/suit/space/hostile_environment/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	// We are in the nullspace
	if(!new_turf)
		return
	if(!is_mining_level(new_turf.z))
		armor = getArmor(melee = 35, bullet = 25, laser = 25, energy = 25, bomb = 25, bio = 50, fire = 50, acid = 50)
		return
	armor = getArmor(melee = 70, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 100, acid = 100)

/obj/item/clothing/head/helmet/space/hostile_environment
	name = "H.E.C.K. helmet"
	desc = "Экспериментальный Кинетический Защитный Обшитый Шлем: шлем, специально созданный для защиты от широкого спектра опасностей Лазиса. Прошлому его владельцу этого, видимо, не хватило."
	icon_state = "hostile_env"
	item_state = "hostile_env"
	var/add_glass_overlay = TRUE
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor = list(MELEE = 70, BULLET = 50, LASER = 50, ENERGY = 50, BOMB = 50, BIO = 100, FIRE = 100, ACID = 100)
	resistance_flags = FIRE_PROOF | LAVA_PROOF | ACID_PROOF

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hostile_environment/get_ru_names()
	return alist(
		NOMINATIVE = "Э.К.З.О. шлем",
		GENITIVE = "Э.К.З.О. шлема ",
		DATIVE = "Э.К.З.О. шлему",
		ACCUSATIVE = "Э.К.З.О. шлем",
		INSTRUMENTAL = "Э.К.З.О. шлемом",
		PREPOSITIONAL = "Э.К.З.О. шлеме",
	)

/obj/item/clothing/head/helmet/space/hostile_environment/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spraycan_paintable)
	AddElement(/datum/element/radiation_protected_clothing)
	update_icon(UPDATE_OVERLAYS)

/obj/item/clothing/head/helmet/space/hostile_environment/update_overlays()
	. = ..()
	if(add_glass_overlay)
		. += mutable_appearance(icon, "hostile_env_glass", appearance_flags = RESET_COLOR)

/obj/item/clothing/head/helmet/space/hostile_environment/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	// We are in the nullspace
	if(!new_turf)
		return
	if(!is_mining_level(new_turf.z))
		armor = getArmor(melee = 35, bullet = 25, laser = 25, energy = 25, bomb = 25, bio = 50, fire = 50, acid = 50)
		return
	armor = getArmor(melee = 70, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 100, acid = 100)

/obj/item/clothing/suit/space/hostile_environment/mk2
	name = "H.E.C.K. suit Mk II"
	desc = "Личная броня, выкованная её владельцем с помощью сил Лаваленда. Его происхождение известно лишь немногим."
	icon_state = "hostile_env_mk2"
	item_state = "hostile_env_mk2"
	armor = list(MELEE = 80, BULLET = 60, LASER = 60, ENERGY = 60, BOMB = 90, BIO = 100, FIRE = 100, ACID = 100)
	allowed = ALLOWED_MINING_SUIT_ITEMS

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/suit.dmi',
	)

/obj/item/clothing/suit/space/hostile_environment/mk2/get_ru_names()
	return alist(
		NOMINATIVE = "Э.К.З.О. костюм Мк II",
		GENITIVE = "Э.К.З.О. костюма Мк II",
		DATIVE = "Э.К.З.О. костюму Мк II",
		ACCUSATIVE = "Э.К.З.О. костюм Мк II",
		INSTRUMENTAL = "Э.К.З.О. костюмом Мк II",
		PREPOSITIONAL = "Э.К.З.О. костюме Мк II",
	)

/obj/item/clothing/suit/space/hostile_environment/mk2/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)
	AddComponent(/datum/component/anti_magic, ALL_MAGIC_RESISTANCE, block_magic = CALLBACK(src, PROC_REF(on_block_magic)),check_blocking = CALLBACK(src, PROC_REF(can_block_mk2_magic)))

/obj/item/clothing/suit/space/hostile_environment/mk2/proc/can_block_mk2_magic()
	var/mob/living/carbon/human/wearer = loc
	if(!istype(wearer))
		return FALSE
	return wearer.wear_suit == src && istype(wearer.head, /obj/item/clothing/head/helmet/space/hostile_environment/mk2)

/obj/item/clothing/suit/space/hostile_environment/mk2/proc/on_block_magic(mob/living/carbon/user, obj/item/source)
	to_chat(user, span_colossus("Тебя защитила более сильная магия, чем та, что была направлена на тебя."))

/obj/item/clothing/suit/space/hostile_environment/mk2/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/clothing/suit/space/hostile_environment/mk2/process()
	var/mob/living/carbon/C = loc
	if(istype(C) && prob(2)) //cursed by vazzek
		if(prob(15))
			C.cause_hallucination(/datum/hallucination/delusion/preset/demon, "hostile environment suit hallucination", duration = 100, skip_nearby = FALSE)
			to_chat(C, span_colossus("<b>[pick("ТЫ ЗАШЁЛ СЛИШКОМ ДАЛЕКО.", "СКОЛЬКО ЕЩЁ ТЫ БУДЕШЬ ИСКАТЬ?", "ТВОЙ ПУТЬ ЕЩЁ НЕ ОКОНЧЕН.", "ТЫ ПОМНИШЬ, КЕМ БЫЛ?", "ПОКОЙ НЕ ДЛЯ ТЕБЯ.", "УСТРОЙ КРОВАВУЮ БАНЮ!")]</b>"))
		else
			to_chat(C, span_warning("[pick("Вы слышите тихий металлический скрежет.", "В воздухе будто пахнет кровью.", "Вам кажется, что кто-то зовёт вас.", "Вас не покидает чуство утраты.", "Потерянный. Ради чего всё это?.")]"))

/obj/item/clothing/suit/space/hostile_environment/mk2/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	// We are in the nullspace
	if(!new_turf)
		return
	if(!is_mining_level(new_turf.z))
		armor = getArmor(melee = 60, bullet = 40, laser = 40, energy = 40, bomb = 60, bio = 100, fire = 100, acid = 100)
		return
	armor = getArmor(melee = 80, bullet = 60, laser = 60, energy = 60, bomb = 90, bio = 100, fire = 100, acid = 100)

/obj/item/clothing/head/helmet/space/hostile_environment/mk2
	name = "H.E.C.K. helmet Mk II"
	desc = "Личная броня, выкованная её владельцем с помощью сил Лаваленда. Его происхождение известно лишь немногим."
	icon_state = "hostile_env_mk2"
	item_state = "hostile_env_mk2"
	add_glass_overlay = FALSE
	armor = list(MELEE = 80, BULLET = 60, LASER = 60, ENERGY = 60, BOMB = 90, BIO = 100, FIRE = 100, ACID = 100)

	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hostile_environment/mk2/get_ru_names()
	return alist(
		NOMINATIVE = "Э.К.З.О. шлем Мк II",
		GENITIVE = "Э.К.З.О. шлема Мк II ",
		DATIVE = "Э.К.З.О. шлему Мк II",
		ACCUSATIVE = "Э.К.З.О. шлем Мк II",
		INSTRUMENTAL = "Э.К.З.О. шлемом Мк II",
		PREPOSITIONAL = "Э.К.З.О. шлеме Мк II",
	)

/obj/item/clothing/head/helmet/space/hostile_environment/mk2/Initialize(mapload)
	. = ..()

/obj/item/clothing/head/helmet/space/hostile_environment/mk2/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	// We are in the nullspace
	if(!new_turf)
		return
	if(!is_mining_level(new_turf.z))
		armor = getArmor(melee = 60, bullet = 40, laser = 40, energy = 40, bomb = 60, bio = 100, fire = 100, acid = 100)
		return
	armor = getArmor(melee = 80, bullet = 60, laser = 60, energy = 60, bomb = 90, bio = 100, fire = 100, acid = 100)

/obj/item/clothing/head/helmet/space/hardsuit/champion
	name = "champion's helmet"
	desc = "Лишь одного взгляда в глаза этого шлема хватит, чтобы посеять ужас."
	icon_state = "hardsuit0-berserker"
	item_color = "berserker"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 80, acid = 80)
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hardsuit/champion/get_ru_names()
	return alist(
		NOMINATIVE = "чемпионский шлем",
		GENITIVE = "чемпионского шлема",
		DATIVE = "чемпионскому шлему",
		ACCUSATIVE = "чемпионский шлем",
		INSTRUMENTAL = "чемпионским шлемом",
		PREPOSITIONAL = "чемпионском шлеме",
	)

/obj/item/clothing/suit/space/hardsuit/champion
	name = "champion's hardsuit"
	desc = "Изнутри этой брони эхом проносятся голоса, медленно сводя с ума своего носителя."
	icon_state = "hardsuit-berserker"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	slowdown = 0.25 // you are wearing a POWERFUL energy suit, after all
	clothing_flags = FIXED_SLOWDOWN // no heretic magic
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/champion
	allowed = ALLOWED_MINING_SUIT_ITEMS
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 80, acid = 80)
	sprite_sheets = list(
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/space/hardsuit/champion/get_ru_names()
	return alist(
		NOMINATIVE = "чемпионская броня",
		GENITIVE = "чемпионской брони",
		DATIVE = "чемпионской броне",
		ACCUSATIVE = "чемпионскую броню",
		INSTRUMENTAL = "чемпионской бронёй",
		PREPOSITIONAL = "чемпионской броне",
	)
/obj/item/clothing/head/helmet/space/hardsuit/champion/templar
	name = "dark templar's helmet"
	desc = "Сквозь тьму мы видим свет."
	icon_state = "hardsuit0-templar"
	item_color = "templar"

/obj/item/clothing/head/helmet/space/hardsuit/champion/templar/get_ru_names()
	return alist(
		NOMINATIVE = "шлем Чёрного Храмовника",
		GENITIVE = "шлема Чёрного Храмовника",
		DATIVE = "шлему Чёрного Храмовника",
		ACCUSATIVE = "шлем Чёрного Храмовника",
		INSTRUMENTAL = "шлемом Чёрного Храмовника",
		PREPOSITIONAL = "шлеме Чёрного Храмовника",
	)
/obj/item/clothing/suit/space/hardsuit/champion/templar
	name = "dark templar's hardsuit"
	desc = "Без жалости! Без сожалений! Без страха!"
	icon_state = "darktemplar-follower0"
	item_color = "darktemplar-follower0"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/champion/templar
	species_restricted = list(SPECIES_HUMAN, SPECIES_SLIMEPERSON, SPECIES_SKELETON, SPECIES_NUCLEATION, SPECIES_MACHINEPERSON, SPECIES_PLASMAMAN, SPECIES_DIONA, SPECIES_KIDAN, SPECIES_SHADOW_BASIC) // only humanoids. And we don't have animal sprites.

/obj/item/clothing/suit/space/hardsuit/champion/templar/get_ru_names()
	return alist(
		NOMINATIVE = "доспехи Чёрного Храмовника",
		GENITIVE = "доспехов Чёрного Храмовника",
		DATIVE = "доспехам Чёрного Храмовника",
		ACCUSATIVE = "доспехи Чёрного Храмовника",
		INSTRUMENTAL = "доспехами Чёрного Храмовника",
		PREPOSITIONAL = "доспехах Чёрного Храмовника",
	)
/obj/item/clothing/head/helmet/space/hardsuit/champion/templar/premium
	name = "high dark templar's helmet"
	desc = "Галактика принадлежит Императору..."
	icon_state = "hardsuit0-hightemplar"
	item_color = "hightemplar"

/obj/item/clothing/head/helmet/space/hardsuit/champion/templar/premium/get_ru_names()
	return alist(
		NOMINATIVE = "шлем высшего Чёрного Храмовника",
		GENITIVE = "шлема высшего Чёрного Храмовника",
		DATIVE = "шлему высшего Чёрного Храмовника",
		ACCUSATIVE = "шлем высшего Чёрного Храмовника",
		INSTRUMENTAL = "шлемом высшего Чёрного Храмовника",
		PREPOSITIONAL = "шлеме высшего Чёрного Храмовника",
	)
/obj/item/clothing/suit/space/hardsuit/champion/templar/premium
	name = "high dark templar's hardsuit"
	desc = "...и любой, кто оспаривает это — враг, которого необходимо уничтожить."
	icon_state = "darktemplar-chaplain0"
	item_color = "darktemplar-chaplain0"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/champion/templar/premium

/obj/item/clothing/suit/space/hardsuit/champion/templar/premium/get_ru_names()
	return alist(
		NOMINATIVE = "доспехи высшего Чёрного Храмовника",
		GENITIVE = "доспехов высшего Чёрного Храмовника",
		DATIVE = "доспехам высшего Чёрного Храмовника",
		ACCUSATIVE = "доспехи высшего Чёрного Храмовника",
		INSTRUMENTAL = "доспехами высшего Чёрного Храмовника",
		PREPOSITIONAL = "доспехах высшего Чёрного Храмовника",
	)
/obj/item/clothing/head/helmet/space/hardsuit/champion/inquisitor
	name = "inquisitor's helmet"
	desc = "Шлем, носимый теми, кто зарабатывает на хлеб борьбой с паранормальным."
	icon_state = "hardsuit0-inquisitor"
	item_color = "inquisitor"

/obj/item/clothing/head/helmet/space/hardsuit/champion/inquisitor/get_ru_names()
	return alist(
		NOMINATIVE = "шлем инквизитора",
		GENITIVE = "шлема инквизитора",
		DATIVE = "шлему инквизитора",
		ACCUSATIVE = "шлем инквизитора",
		INSTRUMENTAL = "шлемом инквизитора",
		PREPOSITIONAL = "шлеме инквизитора",
	)

/obj/item/clothing/suit/space/hardsuit/champion/inquisitor
	name = "inquisitor's hardsuit"
	desc = "На этот скафандр наложены мощные охранные чары, защищающие владельца от паранормальных угроз любого характера."
	icon_state = "hardsuit-inquisitor"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/champion/inquisitor

/obj/item/clothing/suit/space/hardsuit/champion/inquisitor/get_ru_names()
	return alist(
		NOMINATIVE = "скафандр инквизитора",
		GENITIVE = "скафандра инквизитора",
		DATIVE = "скафандру инквизитора",
		ACCUSATIVE = "скафандр инквизитора",
		INSTRUMENTAL = "скафандром инквизитора",
		PREPOSITIONAL = "скафандре инквизитора",
	)

/obj/item/clothing/suit/hooded/pathfinder
	name = "pathfinder cloak"
	desc = "Тяжёлая мантия, сшитая из сухожилий и шкур, предназначенная для защиты носителя от опасной погоды."
	allowed = ALLOWED_MINING_SUIT_ITEMS
	icon_state = "pathcloak"
	item_state = "pathcloak"
	armor = list(MELEE = 40, BULLET = 40, LASER = 40, ENERGY = 40, BOMB = 60, BIO = 100, FIRE = 50, ACID = 50)
	resistance_flags = FIRE_PROOF
	body_parts_covered = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	cold_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	heat_protection = UPPER_TORSO|LOWER_TORSO|LEGS|ARMS
	hide_tail_by_species = list(SPECIES_VOX , SPECIES_VULPKANIN , SPECIES_UNATHI, SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_DRACONOID, SPECIES_TAJARAN)
	hoodtype = /obj/item/clothing/head/hooded/pathfinder
	species_restricted = list("exclude", "lesser form")

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/hooded/pathfinder/get_ru_names()
	return alist(
		NOMINATIVE = "мантия первопроходца",
		GENITIVE = "мантии первопроходца",
		DATIVE = "мантии первопроходца",
		ACCUSATIVE = "мантию первопроходца",
		INSTRUMENTAL = "мантией первопроходца",
		PREPOSITIONAL = "мантии первопроходца",
	)
/obj/item/clothing/head/hooded/pathfinder
	name = "pathfinder kasa"
	desc = "Головной убор, созданный из костей и связок, предназначенный для защиты носителя от опасной погоды."
	icon_state = "pathhead"
	item_state = "pathhead"
	flags_cover = HEADCOVERSEYES
	armor = list(MELEE = 40, BULLET = 40, LASER = 40, ENERGY = 40, BOMB = 60, BIO = 100, FIRE = 50, ACID = 50)
	resistance_flags = FIRE_PROOF
	min_cold_protection_temperature = FIRE_HELM_MIN_TEMP_PROTECT
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
	)

/obj/item/clothing/head/hooded/pathfinder/get_ru_names()
	return alist(
		NOMINATIVE = "каса первопроходца",
		GENITIVE = "касы первопроходца",
		DATIVE = "касе первопроходца",
		ACCUSATIVE = "касу первопроходца",
		INSTRUMENTAL = "касой первопроходца",
		PREPOSITIONAL = "касе первопроходца",
	)
/obj/item/clothing/suit/hooded/explorer/mining
	name = "white explorer suit"
	desc = "Ярко-белый бронированный костюм, созданный для экстренного спасения людей в суровых условиях. У вас не получится сохранять его чистым долгое время."
	icon_state = "mining_explorer"
	item_state = "mining_explorer"
	item_color = "mining_explorer"
	hoodtype = /obj/item/clothing/head/hooded/explorer/mining

/obj/item/clothing/suit/hooded/explorer/mining/get_ru_names()
	return alist(
		NOMINATIVE = "белый костюм исследователя",
		GENITIVE = "белого костюма исследователя",
		DATIVE = "белому костюму исследователя",
		ACCUSATIVE = "белый костюм исследователя",
		INSTRUMENTAL = "белым костюмом исследователя",
		PREPOSITIONAL = "белом костюме исследователя",
	)
/obj/item/clothing/head/hooded/explorer/mining
	name = "white explorer hood"
	desc = "Ярко-белый бронированный капюшон, созданный для экстренного спасения людей в суровых условиях. У вас не получится сохранять его чистым долгое время."
	icon_state = "mining_explorer"
	item_state = "mining_explorer"

/obj/item/clothing/head/hooded/explorer/mining/get_ru_names()
	return alist(
		NOMINATIVE = "белый капюшон исследователя",
		GENITIVE = "белого капюшона исследователя",
		DATIVE = "белому капюшону исследователя",
		ACCUSATIVE = "белый капюшон исследователя",
		INSTRUMENTAL = "белым капюшоном исследователя",
		PREPOSITIONAL = "белом капюшоне исследователя",
	)
