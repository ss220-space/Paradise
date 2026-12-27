#define SECURE_CRATE_STAGE_NO_BROKEN 0
#define SECURE_CRATE_STAGE_PANEL_OPEN 3
#define SECURE_CRATE_STAGE_WIRES_PREPARED 2
#define SECURE_CRATE_STAGE_OPENED 1

// MARK: Secure crate
/obj/structure/closet/crate/secure
	name = "secure crate"
	desc = "Грузовой ящик с замком."
	icon_state = "securecrate"
	overlay_locked = "securecrater"
	overlay_unlocked = "securecrateg"
	overlay_sparking = "securecratesparks"
	max_integrity = 500
	armor = list(MELEE = 30, BULLET = 50, LASER = 50, ENERGY = 100, BOMB = 0, BIO = 0, FIRE = 80, ACID = 80)
	damage_deflection = 25
	locked = TRUE
	overlay_lightmask = "securecrate_lightmask"
	can_be_emissive = TRUE
	secure = TRUE

	var/tamperproof = 0
	/// Overlay for crate with broken lock
	var/overlay_broken = "securecrateemag"

/obj/structure/closet/crate/secure/get_ru_names()
	if(initial(name) != /obj/structure/closet/crate/secure::name)
		return alist()
	return alist(
		NOMINATIVE = "защищённый ящик",
		GENITIVE = "защищённого ящика",
		DATIVE = "защищённому ящику",
		ACCUSATIVE = "защищённый ящик",
		INSTRUMENTAL = "защищённым ящиком",
		PREPOSITIONAL = "защищённом ящике",
	)

/obj/structure/closet/crate/secure/update_overlays()
	. = ..()
	if(locked)
		. += overlay_locked
	else if(broken && overlay_broken)
		. += overlay_broken
	else
		. += overlay_unlocked

/obj/structure/closet/crate/secure/take_damage(damage_amount, damage_type = BRUTE, damage_flag = "", sound_effect = TRUE, attack_dir, armour_penetration = 0)
	if(prob(tamperproof) && damage_amount >= DAMAGE_PRECISION)
		boom()
	else
		return ..()

/obj/structure/closet/crate/secure/proc/boom(mob/user)
	if(user)
		to_chat(user, span_danger("Срабатывает защита ящика от вскрытия!"))
		investigate_log("[key_name_log(user)] has detonated a [src]", INVESTIGATE_BOMB)
		add_attack_logs(user, src, "has detonated", ATKLOG_MOST)
	dump_contents()
	explosion(get_turf(src), heavy_impact_range = 1, light_impact_range = 5, flash_range = 5, cause = src)
	qdel(src)


/obj/structure/closet/crate/secure/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(!locked)
		return FALSE

	locked = FALSE
	broken = TRUE
	playsound(loc, SFX_SPARKS, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	flick_overlay_view(mutable_appearance(icon, overlay_sparking), sparking_duration)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_icon)), sparking_duration)
	if(user)
		balloon_alert(user, "разблокировано")
	return TRUE

/obj/structure/closet/crate/secure/emp_act(severity)
	. = ..()
	for(var/obj/object in src)
		object.emp_act(severity)
	if(broken || opened)
		return
	if(prob(50 / severity))
		locked = !locked
		playsound(loc, SFX_SPARKS, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		flick_overlay_view(mutable_appearance(icon, overlay_sparking), sparking_duration)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_icon)), sparking_duration)
	if(prob(20 / severity))
		if(locked)
			req_access = list()
			req_access += pick(get_all_accesses())
		else
			open()

/obj/structure/closet/crate/secure/screwdriver_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!locked || broken != SECURE_CRATE_STAGE_NO_BROKEN || user.a_intent == INTENT_HARM)
		return
	. = TRUE
	balloon_alert(user, "откручиваем панель...")
	CALCULATE_SKILL_MOD(user, LOCKPICK_SPEED_MOD, lockpick_mod)
	if(!tool.use_tool(src, user, 16 SECONDS * lockpick_mod, volume = tool.tool_volume))
		return
	if(prob(95)) // EZ
		if(broken == SECURE_CRATE_STAGE_PANEL_OPEN)
			return
		balloon_alert(user, "панель снята")
		desc += " Панель управления снята."
		broken = SECURE_CRATE_STAGE_PANEL_OPEN
		//icon_state = icon_off // Crates has no icon_off :(
		return
	// Bad day)
	var/mob/living/carbon/human/human = user
	var/obj/item/organ/external/affecting = human.get_organ(user.r_hand == tool ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
	user.apply_damage(5, BRUTE , affecting)
	user.emote("scream")
	to_chat(user, span_warning("[tool.declent_ru(NOMINATIVE)] сорвал[GEND_SYA_AS_OS_IS(tool)]ась и повредил[GEND_A_O_I(tool)] [affecting.declent_ru(ACCUSATIVE)]!"))

/obj/structure/closet/crate/secure/wirecutter_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!locked || broken != SECURE_CRATE_STAGE_PANEL_OPEN || user.a_intent == INTENT_HARM)
		return
	. = TRUE
	balloon_alert(user, "подготавливаем провода...")
	CALCULATE_SKILL_MOD(user, LOCKPICK_SPEED_MOD, lockpick_mod)
	if(!tool.use_tool(src, user, 16 SECONDS * lockpick_mod, volume = tool.tool_volume))
		return
	CALCULATE_SKILL_MOD(user, LOCKPICK_POSITIVE_CHANCE_MOD, prob_mod)
	if(prob(80 * prob_mod)) // Good hacker!
		if(broken == SECURE_CRATE_STAGE_WIRES_PREPARED)
			return
		balloon_alert(user, "провода подготовлены")
		desc += " Провода отключены и торчат наружу."
		broken = SECURE_CRATE_STAGE_WIRES_PREPARED
		return
	balloon_alert(user, "не тот провод!")
	do_sparks(5, TRUE, src)
	electrocute_mob(user, get_area(src), src, 0.5, TRUE)

/obj/structure/closet/crate/secure/multitool_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!locked || broken != SECURE_CRATE_STAGE_WIRES_PREPARED || user.a_intent == INTENT_HARM)
		return
	. = TRUE
	balloon_alert(user, "подключаем провода...")
	CALCULATE_SKILL_MOD(user, LOCKPICK_SPEED_MOD, lockpick_mod)
	if(!tool.use_tool(src, user, 16 SECONDS * lockpick_mod, volume = tool.tool_volume))
		return
	CALCULATE_SKILL_MOD(user, LOCKPICK_POSITIVE_CHANCE_MOD, prob_mod)
	if(prob(80 * prob_mod)) // Good hacker!
		if(broken == SECURE_CRATE_STAGE_NO_BROKEN || broken == SECURE_CRATE_STAGE_OPENED)
			return
		balloon_alert(user, "взломано!")
		desc += " Замок отключён."
		broken = SECURE_CRATE_STAGE_OPENED // Can be emagged
		emag_act(user)
		return
	balloon_alert(user, "не тот провод!")
	do_sparks(5, TRUE, src)
	electrocute_mob(user, get_area(src), src, 0.5, TRUE)

// MARK: Specific secure crates
/obj/structure/closet/crate/secure/weapon
	desc = "Запирающийся ящик для оружия."
	name = "weapons crate"
	icon_state = "weaponcrate"
	overlay_locked = "heavycrate_locked"
	overlay_unlocked = "heavycrate_unlocked"
	overlay_sparking = "heavycrate_sparks"
	overlay_broken = "heavycrate_hacking"
	overlay_lightmask = "heavysecurecrate_lightmask"
	req_access = list(ACCESS_SECURITY)

/obj/structure/closet/crate/secure/weapon/get_ru_names()
	return alist(
		NOMINATIVE = "оружейный ящик",
		GENITIVE = "оружейного ящика",
		DATIVE = "оружейному ящику",
		ACCUSATIVE = "оружейный ящик",
		INSTRUMENTAL = "оружейным ящиком",
		PREPOSITIONAL = "оружейном ящике",
	)

/obj/structure/closet/crate/secure/weapon/veihit
	name = "highrisk crate"
	icon_state = "mortar"
	overlay_locked = "mortar_locked"
	overlay_unlocked = "mortar_unlocked"
	overlay_sparking = "mortar_sparks"
	overlay_broken = "mortar_hacking"
	overlay_lightmask = "mortar_lightmask"

/obj/structure/closet/crate/secure/weapon/veihit/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для особо ценных предметов",
		GENITIVE = "ящика для особо ценных предметов",
		DATIVE = "ящику для особо ценных предметов",
		ACCUSATIVE = "ящик для особо ценных предметов",
		INSTRUMENTAL = "ящиком для особо ценных предметов",
		PREPOSITIONAL = "ящике для особо ценных предметов",
	)

/obj/structure/closet/crate/secure/plasma
	desc = "Запирающийся ящик для плазмы."
	name = "plasma crate"
	icon_state = "plasmacrate"
	overlay_locked = "heavycrate_locked"
	overlay_unlocked = "heavycrate_unlocked"
	overlay_sparking = "heavycrate_sparks"
	overlay_broken = "heavycrate_hacking"
	overlay_lightmask = "heavysecurecrate_lightmask"

/obj/structure/closet/crate/secure/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для плазмы",
		GENITIVE = "ящика для плазмы",
		DATIVE = "ящику для плазмы",
		ACCUSATIVE = "ящик для плазмы",
		INSTRUMENTAL = "ящиком для плазмы",
		PREPOSITIONAL = "ящике для плазмы",
	)

/obj/structure/closet/crate/secure/gear
	desc = "Запирающийся ящик для снаряжения."
	name = "gear crate"
	icon_state = "secgearcrate"

/obj/structure/closet/crate/secure/gear/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для снаряжения",
		GENITIVE = "ящика для снаряжения",
		DATIVE = "ящику для снаряжения",
		ACCUSATIVE = "ящик для снаряжения",
		INSTRUMENTAL = "ящиком для снаряжения",
		PREPOSITIONAL = "ящике для снаряжения",
	)

/obj/structure/closet/crate/secure/hydrosec
	desc = "Ящик с замком, окрашенный в цвета отдела ботаники."
	name = "secure hydroponics crate"
	icon_state = "hydrosecurecrate"
	req_access = list(ACCESS_HYDROPONICS)

/obj/structure/closet/crate/secure/hydrosec/get_ru_names()
	return alist(
		NOMINATIVE = "защищённый ящик гидропоники",
		GENITIVE = "защищённого ящика гидропоники",
		DATIVE = "защищённому ящику гидропоники",
		ACCUSATIVE = "защищённый ящик гидропоники",
		INSTRUMENTAL = "защищённым ящиком гидропоники",
		PREPOSITIONAL = "защищённом ящике гидропоники",
	)

/obj/structure/closet/crate/secure/bin
	desc = "Контейнер с замком."
	name = "secure bin"
	icon_state = "largebins"
	overlay_locked = "largebinr"
	overlay_unlocked = "largebing"
	overlay_sparking = "largebinsparks"
	overlay_broken = "largebinemag"

/obj/structure/closet/crate/secure/bin/get_ru_names()
	return alist(
		NOMINATIVE = "запирающийся контейнер",
		GENITIVE = "запирающегося контейнера",
		DATIVE = "запирающемуся контейнеру",
		ACCUSATIVE = "запирающийся контейнер",
		INSTRUMENTAL = "запирающимся контейнером",
		PREPOSITIONAL = "запирающемся контейнере",
	)

/obj/structure/closet/crate/secure/bin/anchored
	anchored = TRUE

/obj/structure/closet/crate/secure/large
	name = "large crate"
	desc = "Тяжёлый металлический ящик с электронным замком."
	icon_state = "largemetal"
	overlay_locked = "largemetalr"
	overlay_unlocked = "largemetalg"
	overlay_broken = ""
	elevation = 22

/obj/structure/closet/crate/secure/large/get_ru_names()
	return alist(
		NOMINATIVE = "большой ящик",
		GENITIVE = "большого ящика",
		DATIVE = "большому ящику",
		ACCUSATIVE = "большой ящик",
		INSTRUMENTAL = "большим ящиком",
		PREPOSITIONAL = "большом ящике",
	)

/obj/structure/closet/crate/secure/large/close()
	. = ..()
	if(!.)//we can hold up to one large item
		return
	var/found = FALSE
	for(var/obj/structure/structure in loc)
		if(structure == src)
			continue
		if(structure.anchored)
			continue
		found = TRUE
		structure.forceMove(src)
		break
	if(found)
		return
	for(var/obj/machinery/machinery in loc)
		if(machinery.anchored)
			continue
		machinery.forceMove(src)
		break

/obj/structure/closet/crate/secure/large/reinforced
	desc = "Тяжёлый укреплённый ящик из металла с электронным замком."
	icon_state = "largermetal"

/obj/structure/closet/crate/secure/scisec
	name = "secure science crate"
	desc = "Ящик с замком, окрашенный в цвета научного отдела."
	icon_state = "scisecurecrate"
	req_access = list(ACCESS_RESEARCH)

/obj/structure/closet/crate/secure/scisec/get_ru_names()
	return alist(
		NOMINATIVE = "защищённый научный ящик",
		GENITIVE = "защищённого научного ящика",
		DATIVE = "защищённому научному ящику",
		ACCUSATIVE = "защищённый научный ящик",
		INSTRUMENTAL = "защищённым научным ящиком",
		PREPOSITIONAL = "защищённом научном ящике",
	)

/obj/structure/closet/crate/engineering
	name = "engineering crate"
	desc = "Ящик для поставок инженерному отделу."
	icon_state = "engicrate"

/obj/structure/closet/crate/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "инженерный ящик",
		GENITIVE = "инженерного ящика",
		DATIVE = "инженерному ящику",
		ACCUSATIVE = "инженерный ящик",
		INSTRUMENTAL = "инженерным ящиком",
		PREPOSITIONAL = "инженерном ящике",
	)

/obj/structure/closet/crate/secure/engineering
	name = "secure engineering crate"
	desc = "Ящик с замком, окрашенный в цвета инженерного отдела."
	icon_state = "engisecurecrate"
	req_access = list(ACCESS_ENGINE)

/obj/structure/closet/crate/secure/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "защищённый инженерный ящик",
		GENITIVE = "защищённого инженерного ящика",
		DATIVE = "защищённому инженерному ящику",
		ACCUSATIVE = "защищённый инженерный ящик",
		INSTRUMENTAL = "защищённым инженерным ящиком",
		PREPOSITIONAL = "защищённом инженерном ящике",
	)

/obj/structure/closet/crate/secure/biohazard
	name = "secure biohazard crate"
	desc = "Запирающийся ящик для биологически опасных материалов."
	icon_state = "biohazard"

/obj/structure/closet/crate/secure/biohazard/get_ru_names()
	return alist(
		NOMINATIVE = "защищённый ящик для биоматериалов",
		GENITIVE = "защищённого ящика для биоматериалов",
		DATIVE = "защищённому ящику для биоматериалов",
		ACCUSATIVE = "защищённый ящик для биоматериалов",
		INSTRUMENTAL = "защищённым ящиком для биоматериалов",
		PREPOSITIONAL = "защищённом ящике для биоматериалов",
	)

/obj/structure/closet/crate/secure/syndicate
	name = "secure suspicious crate"
	desc = "Точно собственность зловещей корпорации! С усиленным замком. А это что, микрофон?"
	icon_state = "syndiesecurecrate"
	material_drop = /obj/item/stack/sheet/mineral/plastitanium
	obj_flags = parent_type::obj_flags|NO_EMAG
	req_access = list(ACCESS_SYNDICATE)

/obj/structure/closet/crate/secure/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "подозрительный защищённый ящик",
		GENITIVE = "подозрительного защищённого ящика",
		DATIVE = "подозрительному защищённому ящику",
		ACCUSATIVE = "подозрительный защищённый ящик",
		INSTRUMENTAL = "подозрительным защищённым ящиком",
		PREPOSITIONAL = "подозрительном защищённом ящике",
	)

// MARK: Blood crates
/obj/structure/closet/crate/secure/blood
	name = "secure human blood crate"
	desc = "Ящик, содержащий капельницы с человеческой кровью."
	icon_state = "bloodcrate"
	material_drop = /obj/item/stack/sheet/mineral/plastitanium
	req_access = list(ACCESS_MEDICAL)

/obj/structure/closet/crate/secure/blood/get_ru_names()
	return alist(
		NOMINATIVE = "комплект донорской крови (человеческий)",
		GENITIVE = "комплекта донорской крови (человеческий)",
		DATIVE = "комплекту донорской крови (человеческий)",
		ACCUSATIVE = "комплект донорской крови (человеческий)",
		INSTRUMENTAL = "комплектом донорской крови (человеческий)",
		PREPOSITIONAL = "комплекте донорской крови (человеческий)",
	)

/obj/structure/closet/crate/secure/blood/xeno
	name = "secure xenoblood crate"
	desc = "Ящик, содержащий капельницы с кровью различных рас."
	icon_state = "xenobloodcrate"

/obj/structure/closet/crate/secure/blood/xeno/get_ru_names()
	return alist(
		NOMINATIVE = "комплект донорской крови (ксено)",
		GENITIVE = "комплекта донорской крови (ксено)",
		DATIVE = "комплекту донорской крови (ксено)",
		ACCUSATIVE = "комплект донорской крови (ксено)",
		INSTRUMENTAL = "комплектом донорской крови (ксено)",
		PREPOSITIONAL = "комплекте донорской крови (ксено)",
	)

/obj/structure/closet/crate/secure/blood/mixed
	name = "secure mixed blood crate"
	desc = "Ящик, содержащий капельницы с различной кровью."
	icon_state = "mixbloodcrate"

/obj/structure/closet/crate/secure/blood/mixed/get_ru_names()
	return alist(
		NOMINATIVE = "комплект донорской крови (смешанная)",
		GENITIVE = "комплекта донорской крови (смешанная)",
		DATIVE = "комплекту донорской крови (смешанная)",
		ACCUSATIVE = "комплект донорской крови (смешанная)",
		INSTRUMENTAL = "комплектом донорской крови (смешанная)",
		PREPOSITIONAL = "комплекте донорской крови (смешанная)",
	)

/obj/structure/closet/crate/secure/blood/nitrogenis
	name = "secure nitrogenis blood crate"
	desc = "Ящик, содержащий капельницы с синтетической кровью (Азот)."
	icon_state = "syntheticbloodcrate"

/obj/structure/closet/crate/secure/blood/nitrogenis/get_ru_names()
	return alist(
		NOMINATIVE = "комплект донорской крови (синтетическая кровь — азот)",
		GENITIVE = "комплекта донорской крови (синтетическая кровь — азот)",
		DATIVE = "комплекту донорской крови (синтетическая кровь — азот)",
		ACCUSATIVE = "комплект донорской крови (синтетическая кровь — азот)",
		INSTRUMENTAL = "комплектом донорской крови (синтетическая кровь — азот)",
		PREPOSITIONAL = "комплекте донорской крови (синтетическая кровь — азот)",
	)

/obj/structure/closet/crate/secure/blood/oxygenis
	name = "secure synthetic blood crate"
	desc = "Ящик, содержащий капельницы с синтетической кровью (Кислород)."
	icon_state = "nitrogenbloodcrate"

/obj/structure/closet/crate/secure/blood/oxygenis/get_ru_names()
	return alist(
		NOMINATIVE = "комплект донорской крови (синтетическая кровь — кислород)",
		GENITIVE = "комплекта донорской крови (синтетическая кровь — кислород)",
		DATIVE = "комплекту донорской крови (синтетическая кровь — кислород)",
		ACCUSATIVE = "комплект донорской крови (синтетическая кровь — кислород)",
		INSTRUMENTAL = "комплектом донорской крови (синтетическая кровь — кислород)",
		PREPOSITIONAL = "комплекте донорской крови (синтетическая кровь — кислород)",
	)

/obj/structure/closet/crate/secure/engineering/teg
	name = "thermoelectric generator crate"
	desc = "Внутри лежат детали для сборки термоэлектрического генератора."

/obj/structure/closet/crate/secure/engineering/teg/get_ru_names()
	return alist(
		NOMINATIVE = "ящик с деталями термоэлектрического генератора",
		GENITIVE = "ящика с деталями термоэлектрического генератора",
		DATIVE = "ящику с деталями термоэлектрического генератора",
		ACCUSATIVE = "ящик с деталями термоэлектрического генератора",
		INSTRUMENTAL = "ящиком с деталями термоэлектрического генератора",
		PREPOSITIONAL = "ящике с деталями термоэлектрического генератора",
	)

/obj/structure/closet/crate/secure/engineering/teg/populate_contents()
	new /obj/machinery/power/generator(src)
	new /obj/item/pipe/circulator(src)
	new /obj/item/pipe/circulator(src)

#undef SECURE_CRATE_STAGE_NO_BROKEN
#undef SECURE_CRATE_STAGE_PANEL_OPEN
#undef SECURE_CRATE_STAGE_WIRES_PREPARED
#undef SECURE_CRATE_STAGE_OPENED
