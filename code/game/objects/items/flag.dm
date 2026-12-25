/obj/item/flag
	name = "flag"
	desc = "Иногда флаг — это просто флаг."
	icon = 'icons/obj/flag.dmi'
	icon_state = "ntflag"
	slot_flags = ITEM_SLOT_NECK
	lefthand_file = 'icons/mob/inhands/flags_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/flags_righthand.dmi'
	item_flags = NO_PIXEL_RANDOM_DROP
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 40
	resistance_flags = FLAMMABLE
	custom_fire_overlay = "fire"
	var/rolled = FALSE

/obj/item/flag/get_ru_names()
	return alist(
		NOMINATIVE = "флаг",
		GENITIVE = "флага",
		DATIVE = "флагу",
		ACCUSATIVE = "флаг",
		INSTRUMENTAL = "флагом",
		PREPOSITIONAL = "флаге",
	)

/obj/item/flag/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(ATTACK_CHAIN_CANCEL_CHECK(.) || !I.get_temperature() || (resistance_flags & ON_FIRE))
		return .
	. |= ATTACK_CHAIN_SUCCESS
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] поджига[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] с помощью [I.declent_ru(GENITIVE)]."),
		span_notice("Вы поджигаете [declent_ru(ACCUSATIVE)] с помощью [I.declent_ru(GENITIVE)]."),
		span_italics("Вы слышите тихий свист."),
	)
	fire_act()

/obj/item/flag/attack_self(mob/user)
	rolled = !rolled
	user.visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] [rolled ? "сворачива[PLUR_ET_YUT(user)]" : "разворачива[PLUR_ET_YUT(user)]"] [declent_ru(ACCUSATIVE)]."), span_notice("Вы [rolled ? "сворачиваете" : "разворачиваете"] [declent_ru(ACCUSATIVE)]."), span_warning("Вы слышите шорох ткани."))
	update_icon(UPDATE_ICON_STATE)

/obj/item/flag/fire_act(exposed_temperature, exposed_volume)
	..()
	update_icon(UPDATE_ICON_STATE)

/obj/item/flag/extinguish()
	..()
	update_icon(UPDATE_ICON_STATE)

/obj/item/flag/update_icon_state()
	updateFlagIcon()
	item_state = icon_state
	if(rolled)
		icon_state = "[icon_state]_rolled"
		custom_fire_overlay = "fire_rolled"
	else
		custom_fire_overlay = initial(custom_fire_overlay)
	if(resistance_flags & ON_FIRE)
		item_state = "[item_state]_fire"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/flag/proc/updateFlagIcon()
	icon_state = initial(icon_state)

/obj/item/flag/nt
	name = "Nanotrasen flag"
	desc = "Флаг, гордо демонстрирующий логотип \"НаноТрейзен\"."

/obj/item/flag/clown
	name = "Clown Planet flag"
	desc = "Знамя Его Величества короля Сквиджлса Восьмого."
	icon_state = "clownflag"

/obj/item/flag/mime
	name = "Mime Revolution flag"
	desc = "Знамя славных революционных сил, борющихся с угнетателями на Планете Клоунов."
	icon_state = "mimeflag"

/obj/item/flag/ian
	name = "Ian flag"
	desc = "Знамя Иана."
	icon_state = "ianflag"

//Species flags

/obj/item/flag/species/slime
	name = "Slime People flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Слаймолюдов."
	icon_state = "slimeflag"

/obj/item/flag/species/skrell
	name = "Skrell flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Скреллов."
	icon_state = "skrellflag"

/obj/item/flag/species/vox
	name = "Vox flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Воксов."
	icon_state = "voxflag"

/obj/item/flag/species/machine
	name = "Synthetics flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Синтетиков."
	icon_state = "machineflag"

/obj/item/flag/species/diona
	name = "Diona flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Дион."
	icon_state = "dionaflag"

/obj/item/flag/species/human
	name = "Human flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Людей."
	icon_state = "humanflag"

/obj/item/flag/species/greys
	name = "Greys flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Серых."
	icon_state = "greysflag"

/obj/item/flag/species/kidan
	name = "Kidan flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Кидан."
	icon_state = "kidanflag"

/obj/item/flag/species/taj
	name = "Tajaran flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Таяран."
	icon_state = "tajflag"

/obj/item/flag/species/unathi
	name = "Unathi flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Унатхов."
	icon_state = "unathiflag"

/obj/item/flag/species/vulp
	name = "Vulpkanin flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Вульпканинов."
	icon_state = "vulpflag"

/obj/item/flag/species/drask
	name = "Drask flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Драсков."
	icon_state = "draskflag"

/obj/item/flag/species/plasma
	name = "Plasmaman flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Плазмаменов."
	icon_state = "plasmaflag"

/obj/item/flag/species/nian
	name = "NIAN flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Луам."
	icon_state = "nianflag"

/obj/item/flag/species/wryn
	name = "Wryn flag"
	desc = "Флаг, с гордостью провозглашающий превосходство Вринов."
	icon_state = "wrynflag"

//Department Flags

/obj/item/flag/cargo
	name = "Cargonia flag"
	desc = "Флаг независимого суверенного государства Каргония."
	icon_state = "cargoflag"

/obj/item/flag/med
	name = "Medistan flag"
	desc = "Флаг независимого суверенного государства Медистан."
	icon_state = "medflag"

/obj/item/flag/sec
	name = "Brigston flag"
	desc = "Флаг независимого суверенного государства Бригстон."
	icon_state = "secflag"

/obj/item/flag/rnd
	name = "Scientopia flag"
	desc = "Флаг независимого суверенного государства Научград."
	icon_state = "rndflag"

/obj/item/flag/atmos
	name = "Atmosia flag"
	desc = "Флаг независимого суверенного государства Атмосия."
	icon_state = "atmosflag"

/obj/item/flag/command
	name = "Command flag"
	desc = "Флаг независимого суверенного государства Командбург."

//Antags

/obj/item/flag/grey
	name = "Greytide flag"
	desc = "Знамя, сшитое из старого серого комбинезона."
	icon_state = "greyflag"

/obj/item/flag/syndi
	name = "Syndicate flag"
	desc = "Флаг, гордо демонстрирующий логотип Синдиката."
	icon_state = "syndiflag"

/obj/item/flag/wiz
	name = "Wizard Federation flag"
	desc = "Флаг, гордо демонстрирующий логотип Волшебной Федерации."
	icon_state = "wizflag"

/obj/item/flag/cult
	name = "Nar'Sie Cultist flag"
	desc = "Флаг, гордо демонстрирующий логотип культистов."
	icon_state = "cultflag"

/obj/item/flag/ninja
	name = "Spider Clan flag"
	desc = "Флаг, гордо демонстрирующий логотип грозного Паучьего Клана, известного своими убийцами, что работают на тех, кто платит больше."
	icon_state = "ninjaflag"

/obj/item/flag/ussp
	name = "USSP flag"
	desc = "Флаг, гордо демонстрирующий логотип Союза Советских Социалистических Планет и провозглашающий превосходство Революции и Советского Народа."
	icon_state = "usspflag"

//Chameleon

/obj/item/flag/chameleon
	origin_tech = "syndicate=1;magnets=4"
	var/updated_icon_state = null
	var/used = FALSE
	var/obj/item/grenade/boobytrap = null
	var/mob/trapper = null

/obj/item/flag/chameleon/Initialize(mapload)
	updated_icon_state = icon_state
	. = ..()

/obj/item/flag/chameleon/Destroy()
	QDEL_NULL(boobytrap)
	return ..()

/obj/item/flag/chameleon/attack_self(mob/user)
	if(used)
		return ..()

	var/list/flag_types = typesof(/obj/item/flag) - list(/obj/item/flag, /obj/item/flag/chameleon, /obj/item/flag/chameleon/depot)
	var/list/flag = list()

	for(var/flag_type in flag_types)
		var/obj/item/flag/F = new flag_type
		flag[capitalize(F.name)] = F

	var/list/show_flag = list("EXIT" = null) + sortList(flag)

	var/input_flag = tgui_input_list(user, "Выберите флаг, под который можно замаскироваться.", "Выберите флаг.", show_flag)

	if(user && (src in user.contents))

		var/obj/item/flag/chosen_flag = flag[input_flag]

		if(chosen_flag && !used)
			name = chosen_flag.name
			icon_state = chosen_flag.icon_state
			updated_icon_state = icon_state
			desc = chosen_flag.desc
			used = TRUE

/obj/item/flag/chameleon/attackby(obj/item/I, mob/user, params)
	if(isgrenade(I))
		if(boobytrap)
			to_chat(user, span_warning("Здесь уже установлена [boobytrap.declent_ru(NOMINATIVE)]."))
			return ATTACK_CHAIN_PROCEED_NO_AFTERATTACK
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		boobytrap = I
		trapper = user
		to_chat(user, span_notice("Вы прячете [I.declent_ru(ACCUSATIVE)] в [declent_ru(PREPOSITIONAL)]. Она взорвётся спустя некоторое время после того, как флаг подожгут."))
		var/turf/bombturf = get_turf(src)
		add_game_logs("has hidden [I] in the [src] ready for detonation at [AREACOORD(bombturf)].", user)
		investigate_log("[key_name_log(user)] has hidden [I] in the [src] ready for detonation.", INVESTIGATE_BOMB)
		add_attack_logs(user, src, "has hidden [I] ready for detonation in", ATKLOG_MOST)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(I.get_temperature() && !(resistance_flags & ON_FIRE) && boobytrap && trapper)
		var/turf/bombturf = get_turf(src)
		add_game_logs("has lit the [src] trapped with [boobytrap] by [key_name_log(trapper)] at [AREACOORD(bombturf)].", user)
		investigate_log("[key_name_log(user)] has lit the [src] trapped with [boobytrap] by [key_name_log(trapper)].", INVESTIGATE_BOMB)
		add_attack_logs(user, src, "has lit (booby trapped with [boobytrap]", ATKLOG_FEW)
		burn()
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/flag/chameleon/screwdriver_act(mob/user, obj/item/I)
	if(!boobytrap || user != trapper)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	to_chat(user, span_notice("Вы извлекаете [boobytrap.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]."))
	boobytrap.forceMove(get_turf(src))
	boobytrap = null
	trapper = null

/obj/item/flag/chameleon/burn()
	if(boobytrap)
		fire_act()
		addtimer(CALLBACK(src, PROC_REF(prime_boobytrap)), boobytrap.det_time)
	else
		..()

/obj/item/flag/chameleon/proc/prime_boobytrap()
	boobytrap.forceMove(get_turf(loc))
	boobytrap.prime()
	boobytrap = null
	burn()

/obj/item/flag/chameleon/updateFlagIcon()
	icon_state = updated_icon_state

/obj/item/flag/chameleon/depot/Initialize(mapload)
	. = ..()
	boobytrap = new /obj/item/grenade/gas/plasma(src)
