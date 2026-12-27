/obj/item/clothing/mask/muzzle
	name = "muzzle"
	gender = MALE
	desc = "Чтобы прекратить этот ужасный шум."
	icon_state = "muzzle"
	item_state = "muzzle"
	flags_cover = MASKCOVERSMOUTH
	gas_transfer_coefficient = 0.90
	put_on_delay = 2 SECONDS
	var/resist_time = 0 //deciseconds of how long you need to gnaw to get rid of the gag, 0 to make it impossible to remove
	var/mute = MUZZLE_MUTE_ALL
	var/radio_mute = FALSE
	var/security_lock = FALSE // Requires brig access to remove 0 - Remove as normal
	var/locked = FALSE //Indicates if a mask is locked, should always start as 0.

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/muzzle/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/muzzle::name)
		return alist()
	return alist(
		NOMINATIVE = "намордник",
		GENITIVE = "намордника",
		DATIVE = "наморднику",
		ACCUSATIVE = "намордник",
		INSTRUMENTAL = "намордником",
		PREPOSITIONAL = "наморднике",
	)

// Clumsy folks can't take the mask off themselves.
/obj/item/clothing/mask/muzzle/attack_hand(mob/user)
	if(user.wear_mask == src && !user.IsAdvancedToolUser())
		return 0
	else if(security_lock && locked)
		if(do_unlock(user))
			visible_message(span_danger("[user] отпира[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."), \
								span_userdanger("[user] отпира[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."))
	..()
	return 1

/obj/item/clothing/mask/muzzle/proc/do_break()
	if(security_lock)
		security_lock = FALSE
		locked = FALSE
		REMOVE_TRAIT(src, TRAIT_NODROP, MUZZLE_TRAIT)
		desc += " Похоже, замок сломан."
		return TRUE
	else
		return FALSE

/obj/item/clothing/mask/muzzle/proc/do_unlock(mob/living/carbon/human/user)
	if(istype(user.get_inactive_hand(), /obj/item/card/emag))
		to_chat(user, span_warning("Замок вибрирует: карта принудительно открывает его."))
		do_break()
		return TRUE
	else if(ACCESS_BRIG in user.get_access())
		to_chat(user, span_warning("Намордник отпирается со щелчком."))
		locked = FALSE
		REMOVE_TRAIT(src, TRAIT_NODROP, MUZZLE_TRAIT)
		return TRUE

	to_chat(user, span_warning("Чтобы снять намордник, нужна ID-карта с доступом в бриг (на вас или в неактивной руке)."))
	return FALSE

/obj/item/clothing/mask/muzzle/proc/do_lock(mob/living/carbon/human/user)
	if(security_lock)
		locked = TRUE
		ADD_TRAIT(src, TRAIT_NODROP, MUZZLE_TRAIT)
		return TRUE
	return FALSE

/obj/item/clothing/mask/muzzle/tapegag
	name = "tape gag"
	desc = "М-м-мх!"
	icon_state = "tapegag"
	item_state = null
	w_class = WEIGHT_CLASS_TINY
	resist_time = 150
	mute = MUZZLE_MUTE_MUFFLE
	item_flags = DROPDEL
	var/trashtype = /obj/item/trash/tapetrash

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
	)

/obj/item/clothing/mask/muzzle/tapegag/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/muzzle/tapegag::name)
		return alist()
	return alist(
		NOMINATIVE = "кляп из клейкой ленты",
		GENITIVE = "кляпа из клейкой ленты",
		DATIVE = "кляпу из клейкой ленты",
		ACCUSATIVE = "кляп из клейкой ленты",
		INSTRUMENTAL = "кляпом из клейкой ленты",
		PREPOSITIONAL = "кляпе из клейкой ленты",
	)

/obj/item/clothing/mask/muzzle/tapegag/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(slot != ITEM_SLOT_MASK)
		return .
	var/obj/item/trash/tapetrash/trash_gag = new trashtype(get_turf(src))
	transfer_fingerprints_to(trash_gag)
	user.transfer_fingerprints_to(trash_gag)
	user.put_in_active_hand(trash_gag, ignore_anim = FALSE)
	playsound(user, 'sound/items/poster_ripped.ogg', 40, TRUE)
	if(user.has_pain())
		// We have to use timer, since an item is still on user, while this proc is called
		addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, emote), "scream"), 0)

/obj/item/clothing/mask/muzzle/tapegag/thick
	name = "thick tape gag"
	icon_state = "thicktapegag"
	radio_mute = TRUE
	trashtype = /obj/item/trash/tapetrash/thick

/obj/item/clothing/mask/muzzle/tapegag/thick/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/muzzle/tapegag/thick::name)
		return alist()
	return alist(
		NOMINATIVE = "толстый кляп из клейкой ленты",
		GENITIVE = "толстого кляпа из клейкой ленты",
		DATIVE = "толстому кляпу из клейкой ленты",
		ACCUSATIVE = "толстый кляп из клейкой ленты",
		INSTRUMENTAL = "толстым кляпом из клейкой ленты",
		PREPOSITIONAL = "толстом кляпе из клейкой ленты",
	)

/obj/item/clothing/mask/muzzle/safety
	name = "safety muzzle"
	desc = "Намордник, защищающий окружающих от укусов."
	icon_state = "muzzle_secure"
	item_state = "muzzle_secure"
	mute = MUZZLE_MUTE_NONE
	security_lock = TRUE
	materials = list(MAT_METAL=500, MAT_GLASS=50)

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
	)

/obj/item/clothing/mask/muzzle/safety/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/muzzle/safety::name)
		return alist()
	return alist(
		NOMINATIVE = "защитный намордник",
		GENITIVE = "защитного намордника",
		DATIVE = "защитному наморднику",
		ACCUSATIVE = "защитный намордник",
		INSTRUMENTAL = "защитным намордником",
		PREPOSITIONAL = "защитном наморднике",
	)

/obj/item/clothing/mask/muzzle/safety/shock
	name = "shock muzzle"
	desc = "Намордник, предотвращающий укусы. Оснащён системой коррекции поведения."
	var/obj/item/assembly/trigger = null
	origin_tech = "materials=1;engineering=1"
	materials = list(MAT_METAL=500, MAT_GLASS=50)

/obj/item/clothing/mask/muzzle/safety/shock/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/muzzle/safety/shock::name)
		return alist()
	return alist(
		NOMINATIVE = "электрошоковый намордник",
		GENITIVE = "электрошокового намордника",
		DATIVE = "электрошоковому наморднику",
		ACCUSATIVE = "электрошоковый намордник",
		INSTRUMENTAL = "электрошоковым намордником",
		PREPOSITIONAL = "электрошоковом наморднике",
	)

/obj/item/clothing/mask/muzzle/safety/shock/Destroy()
	. = ..()
	QDEL_NULL(proximity_monitor)

/obj/item/clothing/mask/muzzle/safety/shock/attackby(obj/item/I, mob/user, params)
	if(issignaler(I) || istype(I, /obj/item/assembly/voice))
		add_fingerprint(user)
		if(trigger)
			to_chat(user, span_warning("К [declent_ru(DATIVE)] уже подключено устройство: [trigger.declent_ru(NOMINATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		trigger = I
		trigger.master = src
		trigger.holder = src
		proximity_monitor = new(src)
		to_chat(user, span_notice("Вы подключаете [I.declent_ru(ACCUSATIVE)] к [declent_ru(DATIVE)]."))
		return ATTACK_CHAIN_BLOCKED_ALL

	if(isassembly(I))
		add_fingerprint(user)
		to_chat(user, span_notice("[DECLENT_RU_CAP(I, NOMINATIVE)] не подходит. Попробуйте сигнальное устройство или анализатор голоса."))
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/item/clothing/mask/muzzle/safety/shock/screwdriver_act(mob/user, obj/item/I)
	if(!trigger)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	to_chat(user, span_notice("Вы отсоединяете [trigger.declent_ru(ACCUSATIVE)] от [declent_ru(GENITIVE)]."))
	trigger.forceMove(get_turf(user))
	trigger.master = null
	trigger.holder = null
	trigger = null
	QDEL_NULL(proximity_monitor)

/obj/item/clothing/mask/muzzle/safety/shock/proc/can_shock(obj/item/clothing/C)
	if(istype(C))
		if(isliving(C.loc))
			return C.loc
	else if(isliving(loc))
		return loc
	return FALSE

/obj/item/clothing/mask/muzzle/safety/shock/proc/process_activation(obj/D, normal = 1, special = 1)
	var/mob/living/L = can_shock(loc)
	if(!L)
		return
	to_chat(L, span_danger("Вы чувствуете резкий удар током!"))
	do_sparks(3, TRUE, L)

	L.Weaken(10 SECONDS)
	L.Stuttering(2 SECONDS)
	L.Jitter(40 SECONDS)

/obj/item/clothing/mask/muzzle/safety/shock/HasProximity(atom/movable/AM)
	if(trigger)
		trigger.HasProximity(AM)

/obj/item/clothing/mask/muzzle/safety/shock/hear_talk(mob/living/M, list/message_pieces)
	. = ..()
	if(trigger)
		trigger.hear_talk(M, message_pieces)

/obj/item/clothing/mask/muzzle/safety/shock/hear_message(mob/living/M, msg)
	if(trigger)
		trigger.hear_message(M, msg)

/obj/item/clothing/mask/surgical
	name = "sterile mask"
	desc = "Одноразовая маска, изготовленная из стерильного материала. \
			Обеспечивает защиту от биологического загрязнения и воздушно-капельных инфекций. \
			Обладает высокой степенью проницаемости газов и практически не пропускает вредные вещества."
	icon_state = "sterile"
	item_state = "sterile"
	w_class = WEIGHT_CLASS_TINY
	flags_inv = HIDENAME
	flags_cover = MASKCOVERSMOUTH
	flags_inv = HIDENAME
	visor_flags_cover = MASKCOVERSMOUTH
	gas_transfer_coefficient = 0.90
	permeability_coefficient = 0.01
	can_toggle = TRUE
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 25, FIRE = 0, ACID = 0)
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

/obj/item/clothing/mask/surgical/get_ru_names()
	return alist(
		NOMINATIVE = "стерильная маска",
		GENITIVE = "стерильной маски",
		DATIVE = "стерильной маске",
		ACCUSATIVE = "стерильную маску",
		INSTRUMENTAL = "стерильной маской",
		PREPOSITIONAL = "стерильной маске",
	)

/obj/item/clothing/mask/surgical/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поднять/Опустить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/surgical/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/mask/fakemoustache
	name = "completely real moustache"
	gender = PLURAL
	desc = "Усы совершенно настоящие."
	icon_state = "fake-moustache"
	flags_inv = HIDENAME
	dog_fashion = /datum/dog_fashion/head/not_ian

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
	)

/obj/item/clothing/mask/fakemoustache/get_ru_names()
	return alist(
		NOMINATIVE = "совершенно настоящие усы",
		GENITIVE = "совершенно настоящих усов",
		DATIVE = "совершенно настоящим усам",
		ACCUSATIVE = "совершенно настоящие усы",
		INSTRUMENTAL = "совершенно настоящими усами",
		PREPOSITIONAL = "совершенно настоящих усах",
	)

/obj/item/clothing/mask/fakemoustache/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Изменить")

/obj/item/clothing/mask/fakemoustache/attack_self(mob/user)
	pontificate(user)

/obj/item/clothing/mask/fakemoustache/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_MASK)
		return TRUE

/obj/item/clothing/mask/fakemoustache/proc/pontificate(mob/user)
	user.visible_message(span_danger("[user] подкручива[PLUR_ET_YUT(user)] усы и [pick("злобно", "безумно", "дьявольски", "коварно")] хохоч[PLUR_ET_UT(user)]!"))

//scarves (fit in in mask slot)

/obj/item/clothing/mask/bluescarf
	name = "blue neck scarf"
	gender = MALE
	desc = "Синий шейный шарф."
	icon_state = "darkbluescarf"
	item_state = "darkbluescarf"
	flags_cover = MASKCOVERSMOUTH
	gas_transfer_coefficient = 0.90

/obj/item/clothing/mask/bluescarf/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bluescarf::name)
		return alist()
	return alist(
		NOMINATIVE = "синий шарф",
		GENITIVE = "синего шарфа",
		DATIVE = "синему шарфу",
		ACCUSATIVE = "синий шарф",
		INSTRUMENTAL = "синим шарфом",
		PREPOSITIONAL = "синем шарфе",
	)

/obj/item/clothing/mask/redscarf
	name = "red scarf"
	gender = MALE
	desc = "Красно-белый клетчатый шейный шарф."
	icon_state = "redscarf"
	item_state = "redscarf"
	flags_cover = MASKCOVERSMOUTH
	gas_transfer_coefficient = 0.90

/obj/item/clothing/mask/redscarf/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/redscarf::name)
		return alist()
	return alist(
		NOMINATIVE = "красно-белый клетчатый шарф",
		GENITIVE = "красно-белого клетчатого шарфа",
		DATIVE = "красно-белому клетчатому шарфу",
		ACCUSATIVE = "красно-белый клетчатый шарф",
		INSTRUMENTAL = "красно-белым клетчатым шарфом",
		PREPOSITIONAL = "красно-белом клетчатом шарфе",
	)

/obj/item/clothing/mask/greenscarf
	name = "green scarf"
	gender = MALE
	desc = "Зелёный шейный шарф."
	icon_state = "greenscarf"
	item_state = "greenscarf"
	flags_cover = MASKCOVERSMOUTH
	gas_transfer_coefficient = 0.90

/obj/item/clothing/mask/greenscarf/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/greenscarf::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёный шарф",
		GENITIVE = "зелёного шарфа",
		DATIVE = "зелёному шарфу",
		ACCUSATIVE = "зелёный шарф",
		INSTRUMENTAL = "зелёным шарфом",
		PREPOSITIONAL = "зелёном шарфе",
	)

/obj/item/clothing/mask/pig
	name = "pig mask"
	desc = "Резиновая маска свиньи."
	icon_state = "pig"
	item_state = "pig"
	flags_inv = HIDENAME|HIDEHAIR
	flags_cover = MASKCOVERSMOUTH|MASKCOVERSEYES

/obj/item/clothing/mask/pig/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/pig::name)
		return alist()
	return alist(
		NOMINATIVE = "маска свиньи",
		GENITIVE = "маски свиньи",
		DATIVE = "маске свиньи",
		ACCUSATIVE = "маску свиньи",
		INSTRUMENTAL = "маской свиньи",
		PREPOSITIONAL = "маске свиньи",
	)

/obj/item/clothing/mask/horsehead
	name = "horse head mask"
	desc = "Маска в форме головы лошади из мягкого винила и латекса."
	icon_state = "horsehead"
	item_state = "horsehead"
	flags_inv = HIDENAME|HIDEHAIR
	var/voicechange = FALSE
	var/temporaryname = " the Horse"
	var/originalname = ""

	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
	)

/obj/item/clothing/mask/horsehead/get_ru_names()
	return alist(
		NOMINATIVE = "маска лошадиной головы",
		GENITIVE = "маски лошадиной головы",
		DATIVE = "маске лошадиной головы",
		ACCUSATIVE = "маску лошадиной головы",
		INSTRUMENTAL = "маской лошадиной головы",
		PREPOSITIONAL = "маске лошадиной головы",
	)

/obj/item/clothing/mask/horsehead/equipped(mob/user, slot, initial)
	. = ..()

	if(HAS_TRAIT_FROM(src, TRAIT_NODROP, CURSED_ITEM_TRAIT(type)))	//cursed masks only
		originalname = user.real_name
		if(!user.real_name || user.real_name == UNKNOWN_NAME_RUS)
			user.real_name = "A Horse With No Name" //it felt good to be out of the rain
		else
			user.real_name = "[user.name][temporaryname]"

/obj/item/clothing/mask/horsehead/dropped(mob/user, slot, silent = FALSE) //this really shouldn't happen, but call it extreme caution
	if(slot == ITEM_SLOT_MASK && HAS_TRAIT_FROM(src, TRAIT_NODROP, CURSED_ITEM_TRAIT(type)))
		goodbye_horses(loc)
	. = ..()

/obj/item/clothing/mask/horsehead/Destroy()
	if(HAS_TRAIT_FROM(src, TRAIT_NODROP, CURSED_ITEM_TRAIT(type)))
		goodbye_horses(loc)
	return ..()

/obj/item/clothing/mask/horsehead/proc/goodbye_horses(mob/user) //I'm flying over you
	if(!ismob(user))
		return
	if(user.real_name == "[originalname][temporaryname]" || user.real_name == "A Horse With No Name") //if it's somehow changed while the mask is on it doesn't revert
		user.real_name = originalname

/obj/item/clothing/mask/horsehead/change_speech_verb()
	if(voicechange)
		return pick("рж[PLUR_YOT_UT(loc)]", "фырка[PLUR_ET_YUT(loc)]", "говор[PLUR_IT_YAT(loc)]")

/obj/item/clothing/mask/face
	flags_inv = HIDENAME
	flags_cover = MASKCOVERSMOUTH

/obj/item/clothing/mask/face/rat
	name = "rat mask"
	desc = "Маска из мягкого винила и латекса в виде головы крысы."
	icon_state = "rat"
	item_state = "rat"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/rat/get_ru_names()
	return alist(
		NOMINATIVE = "маска крысы",
		GENITIVE = "маски крысы",
		DATIVE = "маске крысы",
		ACCUSATIVE = "маску крысы",
		INSTRUMENTAL = "маской крысы",
		PREPOSITIONAL = "маске крысы",
	)

/obj/item/clothing/mask/face/fox
	name = "fox mask"
	desc = "Маска из мягкого винила и латекса в виде головы лисы."
	icon_state = "fox"
	item_state = "fox"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/fox/get_ru_names()
	return alist(
		NOMINATIVE = "маска лисы",
		GENITIVE = "маски лисы",
		DATIVE = "маске лисы",
		ACCUSATIVE = "маску лисы",
		INSTRUMENTAL = "маской лисы",
		PREPOSITIONAL = "маске лисы",
	)

/obj/item/clothing/mask/face/bee
	name = "bee mask"
	desc = "Маска из мягкого винила и латекса в виде головы пчелы."
	icon_state = "bee"
	item_state = "bee"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/bee/get_ru_names()
	return alist(
		NOMINATIVE = "маска пчелы",
		GENITIVE = "маски пчелы",
		DATIVE = "маске пчелы",
		ACCUSATIVE = "маску пчелы",
		INSTRUMENTAL = "маской пчелы",
		PREPOSITIONAL = "маске пчелы",
	)

/obj/item/clothing/mask/face/bear
	name = "bear mask"
	desc = "Маска из мягкого винила и латекса в виде головы медведя."
	icon_state = "bear"
	item_state = "bear"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/bear/get_ru_names()
	return alist(
		NOMINATIVE = "маска медведя",
		GENITIVE = "маски медведя",
		DATIVE = "маске медведя",
		ACCUSATIVE = "маску медведя",
		INSTRUMENTAL = "маской медведя",
		PREPOSITIONAL = "маске медведя",
	)

/obj/item/clothing/mask/face/bat
	name = "bat mask"
	desc = "Маска из мягкого винила и латекса в виде головы летучей мыши."
	icon_state = "bat"
	item_state = "bat"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/bat/get_ru_names()
	return alist(
		NOMINATIVE = "маска летучей мыши",
		GENITIVE = "маски летучей мыши",
		DATIVE = "маске летучей мыши",
		ACCUSATIVE = "маску летучей мыши",
		INSTRUMENTAL = "маской летучей мыши",
		PREPOSITIONAL = "маске летучей мыши",
	)

/obj/item/clothing/mask/face/raven
	name = "raven mask"
	desc = "Маска из мягкого винила и латекса в виде головы ворона."
	icon_state = "raven"
	item_state = "raven"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/raven/get_ru_names()
	return alist(
		NOMINATIVE = "маска ворона",
		GENITIVE = "маски ворона",
		DATIVE = "маске ворона",
		ACCUSATIVE = "маску ворона",
		INSTRUMENTAL = "маской ворона",
		PREPOSITIONAL = "маске ворона",
	)

/obj/item/clothing/mask/face/jackal
	name = "jackal mask"
	desc = "Маска из мягкого винила и латекса в виде головы шакала."
	icon_state = "jackal"
	item_state = "jackal"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/jackal/get_ru_names()
	return alist(
		NOMINATIVE = "маска шакала",
		GENITIVE = "маски шакала",
		DATIVE = "маске шакала",
		ACCUSATIVE = "маску шакала",
		INSTRUMENTAL = "маской шакала",
		PREPOSITIONAL = "маске шакала",
	)

/obj/item/clothing/mask/face/tribal
	name = "tribal mask"
	desc = "Маска, вырезанная из дерева и тщательно украшенная вручную."
	icon_state = "bumba"
	item_state = "bumba"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/tribal/get_ru_names()
	return alist(
		NOMINATIVE = "ритуальная маска",
		GENITIVE = "ритуальной маски",
		DATIVE = "ритуальной маске",
		ACCUSATIVE = "ритуальную маску",
		INSTRUMENTAL = "ритуальной маской",
		PREPOSITIONAL = "ритуальной маске",
	)

/obj/item/clothing/mask/face/fawkes
	name = "Guy Fawkes mask"
	desc = "Маска помогает вспомнить одну определённую дату."
	icon_state = "fawkes"
	item_state = "fawkes"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
	)

/obj/item/clothing/mask/face/fawkes/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/face/fawkes::name)
		return alist()
	return alist(
		NOMINATIVE = "маска Гая Фокса",
		GENITIVE = "маски Гая Фокса",
		DATIVE = "маске Гая Фокса",
		ACCUSATIVE = "маску Гая Фокса",
		INSTRUMENTAL = "маской Гая Фокса",
		PREPOSITIONAL = "маске Гая Фокса",
	)

/obj/item/clothing/mask/gas/clown_hat/pennywise
	name = "Pennywise Mask"
	gender = FEMALE
	desc = "Пожиратель миров. И детей."
	icon_state = "pennywise_mask"
	item_state = "pennywise_mask"
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/gas/clown_hat/pennywise/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/gas/clown_hat/pennywise::name)
		return alist()
	return alist(
		NOMINATIVE = "маска Пеннивайза",
		GENITIVE = "маски Пеннивайза",
		DATIVE = "маске Пеннивайза",
		ACCUSATIVE = "маску Пеннивайза",
		INSTRUMENTAL = "маской Пеннивайза",
		PREPOSITIONAL = "маске Пеннивайза",
	)

/obj/item/clothing/mask/gas/clown_hat/sweettooth
	name = "Sweet Tooth Mask"
	desc = "Брутальная маска клоуна. Она до сих пор пахнет цирком. И керосином."
	icon_state = "sweettooth_mask"
	item_state = "sweettooth_mask"
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/gas/clown_hat/sweettooth/get_ru_names()
	return alist(
		NOMINATIVE = "Маска Сладкоежки",
		GENITIVE = "Маски Сладкоежки",
		DATIVE = "Маске Сладкоежки",
		ACCUSATIVE = "Маску Сладкоежки",
		INSTRUMENTAL = "Маской Сладкоежки",
		PREPOSITIONAL = "Маске Сладкоежки",
	)

/obj/item/clothing/mask/gas/clown_hat/rockso
	name = "Rockso Mask"
	gender = FEMALE
	desc = "КЛОУН РОК-Н-РОЛЛЬЩИК!"
	icon_state = "rocksomask"
	item_state = "rocksomask"
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_KIDAN = 'icons/mob/clothing/species/kidan/mask.dmi',
		SPECIES_WRYN = 'icons/mob/clothing/species/wryn/mask.dmi',
	)

/obj/item/clothing/mask/gas/clown_hat/rockso/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/gas/clown_hat/rockso::name)
		return alist()
	return alist(
		NOMINATIVE = "маска Роксо",
		GENITIVE = "маски Роксо",
		DATIVE = "маске Роксо",
		ACCUSATIVE = "маску Роксо",
		INSTRUMENTAL = "маской Роксо",
		PREPOSITIONAL = "маске Роксо",
	)

// Bandanas
/obj/item/clothing/mask/bandana
	name = "bandana"
	desc = "Разноцветная бандана."
	icon_state = "bandbotany"
	w_class = WEIGHT_CLASS_TINY
	flags_cover = MASKCOVERSMOUTH
	flags_inv = HIDENAME|HIDEFACIALHAIR
	visor_flags_inv = HIDENAME|HIDEFACIALHAIR
	visor_flags_cover = MASKCOVERSMOUTH
	adjusted_flags = ITEM_SLOT_HEAD
	can_toggle = TRUE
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
	)
	dying_key = DYE_REGISTRY_BANDANA

/obj/item/clothing/mask/bandana/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana::name)
		return ..()
	return alist(
		NOMINATIVE = "бандана",
		GENITIVE = "банданы",
		DATIVE = "бандане",
		ACCUSATIVE = "бандану",
		INSTRUMENTAL = "банданой",
		PREPOSITIONAL = "бандане",
	)

/obj/item/clothing/mask/bandana/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поднять/Опустить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/bandana/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/mask/bandana/adjust_visor(mob/living/user)
	if(slot_flags & ITEM_SLOT_NECK)
		to_chat(user, span_warning("Вам нужно расстегнуть [declent_ru(ACCUSATIVE)], чтобы надеть это на голову!"))
		return FALSE
	return ..()

/obj/item/clothing/mask/bandana/visor_toggling()
	. = ..()
	if(.)
		undyeable = up ? TRUE : initial(undyeable)

/obj/item/clothing/mask/bandana/red
	name = "red bandana"
	icon_state = "bandred"
	item_color = "red"
	desc = "Красная бандана."

/obj/item/clothing/mask/bandana/red/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/red::name)
		return alist()
	return alist(
		NOMINATIVE = "красная бандана",
		GENITIVE = "красной банданы",
		DATIVE = "красной бандане",
		ACCUSATIVE = "красную бандану",
		INSTRUMENTAL = "красной банданой",
		PREPOSITIONAL = "красной бандане",
	)

/obj/item/clothing/mask/bandana/blue
	name = "blue bandana"
	icon_state = "bandblue"
	item_color = "blue"
	desc = "Синяя бандана."

/obj/item/clothing/mask/bandana/blue/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/blue::name)
		return alist()
	return alist(
		NOMINATIVE = "синяя бандана",
		GENITIVE = "синей банданы",
		DATIVE = "синей бандане",
		ACCUSATIVE = "синюю бандану",
		INSTRUMENTAL = "синей банданой",
		PREPOSITIONAL = "синей бандане",
	)

/obj/item/clothing/mask/bandana/gold
	name = "gold bandana"
	icon_state = "bandgold"
	item_color = "yellow"
	desc = "Золотистая бандана."

/obj/item/clothing/mask/bandana/gold/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/gold::name)
		return alist()
	return alist(
		NOMINATIVE = "золотистая бандана",
		GENITIVE = "золотистой банданы",
		DATIVE = "золотистой бандане",
		ACCUSATIVE = "золотистую бандану",
		INSTRUMENTAL = "золотистой банданой",
		PREPOSITIONAL = "золотистой бандане",
	)

/obj/item/clothing/mask/bandana/green
	name = "green bandana"
	icon_state = "bandgreen"
	item_color = "green"
	desc = "Зелёная бандана."

/obj/item/clothing/mask/bandana/green/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/green::name)
		return alist()
	return alist(
		NOMINATIVE = "зелёная бандана",
		GENITIVE = "зелёной банданы",
		DATIVE = "зелёной бандане",
		ACCUSATIVE = "зелёную бандану",
		INSTRUMENTAL = "зелёной банданой",
		PREPOSITIONAL = "зелёной бандане",
	)

/obj/item/clothing/mask/bandana/orange
	name = "orange bandana"
	icon_state = "bandorange"
	item_color = "orange"
	desc = "Оранжевая бандана."

/obj/item/clothing/mask/bandana/orange/get_ru_names()
	return alist(
		NOMINATIVE = "оранжевая бандана",
		GENITIVE = "оранжевой банданы",
		DATIVE = "оранжевой бандане",
		ACCUSATIVE = "оранжевую бандану",
		INSTRUMENTAL = "оранжевой банданой",
		PREPOSITIONAL = "оранжевой бандане",
	)

/obj/item/clothing/mask/bandana/purple
	name = "purple bandana"
	icon_state = "bandpurple"
	item_color = "purple"
	desc = "Фиолетовая бандана."

/obj/item/clothing/mask/bandana/purple/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/purple::name)
		return alist()
	return alist(
		NOMINATIVE = "фиолетовая бандана",
		GENITIVE = "фиолетовой банданы",
		DATIVE = "фиолетовой бандане",
		ACCUSATIVE = "фиолетовую бандану",
		INSTRUMENTAL = "фиолетовой банданой",
		PREPOSITIONAL = "фиолетовой бандане",
	)

/obj/item/clothing/mask/bandana/botany
	name = "botany bandana"
	desc = "Зелёная бандана с тонкой подкладкой из наноматериалов."

/obj/item/clothing/mask/bandana/botany/get_ru_names()
	return alist(
		NOMINATIVE = "бандана ботаника",
		GENITIVE = "банданы ботаника",
		DATIVE = "бандане ботаника",
		ACCUSATIVE = "бандану ботаника",
		INSTRUMENTAL = "банданой ботаника",
		PREPOSITIONAL = "бандане ботаника",
	)

/obj/item/clothing/mask/bandana/skull
	name = "skull bandana"
	desc = "Чёрная бандана с рисунком черепа."
	icon_state = "bandskull"

/obj/item/clothing/mask/bandana/skull/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/skull::name)
		return alist()
	return alist(
		NOMINATIVE = "чёрная бандана с черепом",
		GENITIVE = "чёрной банданы с черепом",
		DATIVE = "чёрной бандане с черепом",
		ACCUSATIVE = "чёрную бандану с черепом",
		INSTRUMENTAL = "чёрной банданой с черепом",
		PREPOSITIONAL = "чёрной бандане с черепом",
	)

/obj/item/clothing/mask/bandana/black
	name = "black bandana"
	icon_state = "bandblack"
	item_color = "black"
	desc = "Чёрная бандана."

/obj/item/clothing/mask/bandana/black/get_ru_names()
	return alist(
		NOMINATIVE = "чёрная бандана",
		GENITIVE = "чёрной банданы",
		DATIVE = "чёрной бандане",
		ACCUSATIVE = "чёрную бандану",
		INSTRUMENTAL = "чёрной банданой",
		PREPOSITIONAL = "чёрной бандане",
	)

/obj/item/clothing/mask/bandana/durathread
	name = "durathread bandana"
	desc = "Бандана из дюраткани. Хотелось бы верить, что она защищает, но ткань слишком тонкая."
	icon_state = "banddurathread"

/obj/item/clothing/mask/bandana/durathread/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/bandana/durathread::name)
		return alist()
	return alist(
		NOMINATIVE = "бандана из дюраткани",
		GENITIVE = "банданы из дюраткани",
		DATIVE = "бандане из дюраткани",
		ACCUSATIVE = "бандану из дюраткани",
		INSTRUMENTAL = "банданой из дюраткани",
		PREPOSITIONAL = "бандане из дюраткани",
	)

/obj/item/clothing/mask/false_cluwne_mask
	name = "cursed clown mask"
	desc = "Выглядит очень, очень странно."
	icon = 'icons/goonstation/objects/clothing/mask.dmi'
	icon_state = "cursedclown"
	item_state = "cclown_hat"
	onmob_sheets = list(
		ITEM_SLOT_MASK_STRING = 'icons/goonstation/mob/clothing/mask.dmi',
	)
	lefthand_file = 'icons/goonstation/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/clothing_righthand.dmi'
	clothing_flags = BLOCK_GAS_SMOKE_EFFECT | MASKINTERNALS | HIDEHEADHAIR
	flags_cover = MASKCOVERSMOUTH

/obj/item/clothing/mask/false_cluwne_mask/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/false_cluwne_mask::name)
		return alist()
	return alist(
		NOMINATIVE = "проклятая клоунская маска",
		GENITIVE = "проклятой клоунской маски",
		DATIVE = "проклятой клоунской маске",
		ACCUSATIVE = "проклятую клоунскую маску",
		INSTRUMENTAL = "проклятой клоунской маской",
		PREPOSITIONAL = "проклятой клоунской маске",
	)

/obj/item/clothing/mask/cursedclown
	name = "cursed clown mask"
	desc = "Выглядит очень, очень странно."
	icon = 'icons/goonstation/objects/clothing/mask.dmi'
	icon_state = "cursedclown"
	item_state = "cclown_hat"
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	onmob_sheets = list(
		ITEM_SLOT_MASK_STRING = 'icons/goonstation/mob/clothing/mask.dmi',
	)
	lefthand_file = 'icons/goonstation/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/clothing_righthand.dmi'
	clothing_flags = MASKINTERNALS
	flags_cover = MASKCOVERSMOUTH

/obj/item/clothing/mask/cursedclown/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/cursedclown::name)
		return alist()
	return alist(
		NOMINATIVE = "проклятая клоунская маска",
		GENITIVE = "проклятой клоунской маски",
		DATIVE = "проклятой клоунской маске",
		ACCUSATIVE = "проклятую клоунскую маску",
		INSTRUMENTAL = "проклятой клоунской маской",
		PREPOSITIONAL = "проклятой клоунской маске",
	)

/obj/item/clothing/mask/cursedclown/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/clothing/mask/cursedclown/equipped(mob/user, slot, initial)
	. = ..()

	var/mob/living/carbon/human/H = user
	if(istype(H) && slot == ITEM_SLOT_MASK)
		to_chat(H, span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] вцепляется в ваше лицо!"))
		if(H.mind && H.mind.assigned_role != "Cluwne")
			H.makeCluwne()

/obj/item/clothing/mask/cursedclown/suicide_act(mob/user)
	user.visible_message(span_danger("[user] заглядыва[PLUR_ET_YUT(user)] в глаза маски. Маска смотрит в ответ!"))
	spawn(10)
		if(user)
			user.gib()
	return OBLITERATION

//voice modulator

/obj/item/clothing/mask/gas/voice_modulator
	name = "modified gas mask"
	desc = "Обычный пожарный противогаз с установленным устройством изменения голоса."
	icon_state = "voice_modulator"
	item_state = "voice_modulator"

	var/obj/item/voice_changer/voice_modulator/voice_modulator

/obj/item/clothing/mask/gas/voice_modulator/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/gas/voice_modulator::name)
		return alist()
	return alist(
		NOMINATIVE = "модифицированный противогаз",
		GENITIVE = "модифицированного противогаза",
		DATIVE = "модифицированному противогазу",
		ACCUSATIVE = "модифицированный противогаз",
		INSTRUMENTAL = "модифицированным противогазом",
		PREPOSITIONAL = "модифицированном противогазе",
	)

/obj/item/clothing/mask/gas/voice_modulator/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tts_modifier, SOUND_EFFECT_MASKFILTER)
	voice_modulator = new(src)

/obj/item/clothing/mask/gas/voice_modulator/Destroy()
	QDEL_NULL(voice_modulator)
	return ..()

/obj/item/clothing/mask/gas/voice_modulator/change_speech_verb()
	if(voice_modulator.active)
		return pick("модулиру[PLUR_ET_YUT(loc)]", "гуд[PLUR_IT_YAT(loc)]", "мыч[PLUR_IT_AT(loc)]", "жужж[PLUR_IT_AT(loc)]")

//sec scarf

/obj/item/clothing/mask/secscarf
	name = "security scarf"
	gender = MALE
	desc = "Чёрный шарф-снуд службы безопасности. Отличная замена балаклаве."
	icon_state = "secscarf"
	item_state = "secscarf"
	flags_inv = HIDENAME|HIDEFACIALHAIR
	flags_cover = MASKCOVERSMOUTH
	visor_flags_cover = MASKCOVERSMOUTH
	can_toggle = TRUE
	strip_delay = 20
	put_on_delay = 20
	armor = list(MELEE = 5, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 10, FIRE = 0, ACID = 0)
	gas_transfer_coefficient = 0.90
	permeability_coefficient = 0.90

	sprite_sheets = list(
		SPECIES_VOX = 'icons/mob/clothing/species/vox/mask.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/mask.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/mask.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/mask.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/mask.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/mask.dmi',
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/mask.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/mask.dmi',
	)

/obj/item/clothing/mask/secscarf/get_ru_names()
	if(initial(name) != /obj/item/clothing/mask/secscarf::name)
		return alist()
	return alist(
		NOMINATIVE = "шарф службы безопасности",
		GENITIVE = "шарфа службы безопасности",
		DATIVE = "шарфу службы безопасности",
		ACCUSATIVE = "шарф службы безопасности",
		INSTRUMENTAL = "шарфом службы безопасности",
		PREPOSITIONAL = "шарфе службы безопасности",
	)

/obj/item/clothing/mask/secscarf/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/right_click_mapper/attack_self, "Поднять/Опустить [declent_ru(ACCUSATIVE)]")

/obj/item/clothing/mask/secscarf/attack_self(mob/user)
	adjust_visor(user)

/obj/item/clothing/head/paper_bag
	name = "paper bag"
	desc = "Надетый на голову бумажный пакет. Очень хлипкий!"
	icon_state = "paper_bag"
	item_state = "paper_bag"
	w_class = WEIGHT_CLASS_TINY
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	flags_inv = HIDEHEADSETS|HIDEGLASSES|HIDENAME|HIDEMASK|HIDENECK|HIDE_ALL_HAIR
	item_flags = DROPDEL
	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/head.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/head.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/head.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/head.dmi',
	)

/obj/item/clothing/head/paper_bag/get_ru_names()
	return alist(
		NOMINATIVE = "бумажный пакет",
		GENITIVE = "бумажного пакета",
		DATIVE = "бумажному пакету",
		ACCUSATIVE = "бумажный пакет",
		INSTRUMENTAL = "бумажным пакетом",
		PREPOSITIONAL = "бумажном пакете",
	)

/obj/item/clothing/head/paper_bag/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	if(!user || slot != ITEM_SLOT_HEAD)
		return .
	var/turf/turf = get_turf(user)
	if(!turf)
		return .
	playsound(user, 'sound/items/poster_ripped.ogg', 40, TRUE)
	user.clear_fullscreen("fullyblack")
	user.update_blind_effects()

/obj/item/clothing/head/paper_bag/equipped(mob/living/living, slot)
	. = ..()
	if(!living || slot != ITEM_SLOT_HEAD)
		return .
	living.overlay_fullscreen("fullyblack", /atom/movable/screen/fullscreen/fullyblack)

// MARK: Whistle
/obj/item/clothing/mask/whistle
	name = "whistle"
	desc = "Компактное сигнальное устройство, издающее громкий и четкий звук, используемое для подачи сигналов, привлечения внимания и координации действий в различных ситуациях, от спортивных мероприятий до чрезвычайных происшествий."
	icon_state = "whistle"
	item_state = "whistle"
	gender = MALE
	w_class = WEIGHT_CLASS_TINY
	actions_types = list(/datum/action/item_action/activate)
	custom_price = PAYCHECK_MIN
	/// Sound use for activate whistle
	var/activate_sound = 'sound/items/whistle.ogg'
	COOLDOWN_DECLARE(use_cd)

/obj/item/clothing/mask/whistle/get_ru_names()
	return alist(
		NOMINATIVE = "свисток",
		GENITIVE = "свистка",
		DATIVE = "свистку",
		ACCUSATIVE = "свисток",
		INSTRUMENTAL = "свистком",
		PREPOSITIONAL = "свистке",
	)

/obj/item/clothing/mask/whistle/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/item_skins)

/obj/item/clothing/mask/whistle/attack_self(mob/user)
	if(!COOLDOWN_FINISHED(src, use_cd))
		return FALSE
	COOLDOWN_START(src, use_cd, 2 SECONDS)
	user.visible_message(span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] дует в свисток!"))
	playsound(user, activate_sound, 70, TRUE)

/obj/item/clothing/mask/rabbit_mask
	name = "rabbit mask"
	desc = "Слегка помятая маска зайца на резинке."
	icon_state = "rabbit_mask"
	item_state = "rabbit_mask"
	flags_inv = HIDENAME
	species_restricted = list("exclude", SPECIES_VULPKANIN, SPECIES_GREY, SPECIES_VOX, SPECIES_VOX_ARMALIS, "lesser form")

/obj/item/clothing/mask/rabbit_mask/get_ru_names()
	return alist(
		NOMINATIVE = "маска зайца",
		GENITIVE = "маски зайца",
		DATIVE = "маске зайца",
		ACCUSATIVE = "маску зайца",
		INSTRUMENTAL = "маской зайца",
		PREPOSITIONAL = "маске зайца",
	)

/obj/item/clothing/mask/fox_mask
	name = "fox mask"
	desc = "Слегка помятая маска лиса на резинке."
	icon_state = "fox_mask"
	item_state = "fox_mask"
	flags_inv = HIDENAME
	species_restricted = list("exclude", SPECIES_VULPKANIN, SPECIES_GREY, SPECIES_VOX, SPECIES_VOX_ARMALIS, "lesser form")

/obj/item/clothing/mask/fox_mask/get_ru_names()
	return alist(
		NOMINATIVE = "маска лиса",
		GENITIVE = "маски лиса",
		DATIVE = "маске лиса",
		ACCUSATIVE = "маску лиса",
		INSTRUMENTAL = "маской лиса",
		PREPOSITIONAL = "маске лиса",
	)
