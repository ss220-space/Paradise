/obj/structure/lattice
	name = "lattice"
	desc = "Лёгкая опорная решётка."
	icon = 'icons/obj/smooth_structures/lattice.dmi'
	icon_state = "lattice-31"
	base_icon_state = "lattice"
	anchored = TRUE
	armor = list(MELEE = 50, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 50)
	max_integrity = 50
	layer = LATTICE_LAYER //under pipes
	plane = FLOOR_PLANE // I'd set to GAME_PLANE, but may fuck with pipes, srubbers and pumps. Also you see better lower floor under catwalk.
	var/number_of_rods = 1
	canSmoothWith = SMOOTH_GROUP_LATTICE + SMOOTH_GROUP_CATWALK + SMOOTH_GROUP_WALLS + SMOOTH_GROUP_FLOOR
	smooth = SMOOTH_BITMASK
	smoothing_groups = SMOOTH_GROUP_LATTICE
	obj_flags = BLOCK_Z_OUT_DOWN | BLOCK_Z_IN_UP
	var/list/give_turf_traits = list(TRAIT_CHASM_STOPPED, TRAIT_IMMERSE_STOPPED)

/obj/structure/lattice/get_ru_names()
	return alist(
		NOMINATIVE = "решётка",
		GENITIVE = "решётки",
		DATIVE = "решётке",
		ACCUSATIVE = "решётку",
		INSTRUMENTAL = "решёткой",
		PREPOSITIONAL = "решётке",
	)

/obj/structure/lattice/Initialize(mapload)
	. = ..()
	for(var/obj/structure/lattice/lattice in loc)
		if(lattice == src)
			continue
		WARNING("multiple lattices found in ([loc.x], [loc.y], [loc.z], [get_area(lattice)])")
		return INITIALIZE_HINT_QDEL

	if(length(give_turf_traits))
		give_turf_traits = string_list(give_turf_traits)
		AddElement(/datum/element/give_turf_traits, give_turf_traits)

// so items on the lattice fall when the lattice is destroyed
/obj/structure/lattice/Destroy(force)
	var/turf/turfloc = loc
	. = ..()
	if(isturf(turfloc))
		for(var/thing_that_falls in turfloc)
			turfloc.zFall(thing_that_falls)

/obj/structure/lattice/examine(mob/user)
	. = ..()
	. += deconstruction_hints(user)

/obj/structure/lattice/proc/deconstruction_hints(mob/user)
	return span_notice("Стержни, похоже, можно <b>перерезать</b>. Здесь есть место для дополнительных <i>стержней</i> или <i>плитки</i>.")

/obj/structure/lattice/wirecutter_act(mob/living/user, obj/item/I)
	. = ..()
	new /obj/item/stack/rods(get_turf(src), number_of_rods)
	deconstruct()

/obj/structure/lattice/deconstruct(disassembled)
	var/turf/O = get_turf(loc)
	..() //then we delete ourself proper way
	if(isopenspaceturf(O))
		for(var/atom/movable/movable in O)
			if(!movable.currently_z_moving)
				O.zFall(movable, falling_from_move = TRUE)

/obj/structure/lattice/catwalk/deconstruct()
	var/turf/T = loc
	for(var/obj/structure/cable/C in T)
		C.deconstruct()
	..()

/obj/structure/lattice/proc/replace_with_catwalk()
	var/list/post_replacement_callbacks = list()
	SEND_SIGNAL(src, COMSIG_LATTICE_PRE_REPLACE_WITH_CATWALK, post_replacement_callbacks)
	var/turf/turf = loc
	qdel(src)
	var/new_catwalk = new /obj/structure/lattice/catwalk(turf)
	for(var/datum/callback/callback as anything in post_replacement_callbacks)
		callback.Invoke(new_catwalk)

/obj/structure/lattice/attackby(obj/item/I, mob/user, list/modifiers)
	if((resistance_flags & INDESTRUCTIBLE) || !isturf(loc))
		return ATTACK_CHAIN_BLOCKED_ALL
	add_fingerprint(user)
	I.melee_attack_chain(user, loc, modifiers)	// hand this off to the turf instead (for building plating, catwalks, etc)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/structure/lattice/ratvar_act()
	new /obj/structure/lattice/clockwork(loc)
	qdel(src)

/obj/structure/lattice/blob_act(obj/structure/blob/B)
	return

/obj/structure/lattice/singularity_pull(atom/singularity, current_size)
	if(current_size >= STAGE_FOUR)
		deconstruct()

/obj/structure/lattice/rcd_construct_act(mob/user, obj/item/rcd/our_rcd, rcd_mode)
	. = ..()
	if(rcd_mode != RCD_MODE_TURF)
		return RCD_NO_ACT
	if(our_rcd.useResource(RCD_COST_FLOOR, user))
		to_chat(user, "Печать пола...")
		playsound(get_turf(our_rcd), our_rcd.usesound, 50, TRUE)
		var/turf/AT = get_turf(src)
		add_attack_logs(user, AT, "Constructed floor with RCD")
		AT.ChangeTurf(our_rcd.floor_type)
		return RCD_ACT_SUCCESSFULL
	to_chat(user, span_warning("ОШИБКА! Недостаточно материи для печати пола!"))
	playsound(get_turf(our_rcd), 'sound/machines/click.ogg', 50, TRUE)
	return RCD_ACT_FAILED

/obj/structure/lattice/clockwork
	name = "cog lattice"
	desc = "Лёгкая опорная решётка. Такие скрепляют станцию Юстициара воедино."
	icon = 'icons/obj/smooth_structures/lattice_clockwork.dmi'
	icon_state = "lattice-0"

/obj/structure/lattice/clockwork/get_ru_names()
	return alist(
		NOMINATIVE = "зубчатая решётка",
		GENITIVE = "зубчатой решётки",
		DATIVE = "зубчатой решётке",
		ACCUSATIVE = "зубчатую решётку",
		INSTRUMENTAL = "зубчатой решёткой",
		PREPOSITIONAL = "зубчатой решётке",
	)

/obj/structure/lattice/clockwork/Initialize(mapload)
	. = ..()
	ratvar_act()

/obj/structure/lattice/clockwork/ratvar_act()
	if((x + y) % 2 != 0)
		icon = 'icons/obj/smooth_structures/lattice_clockwork_large.dmi'
		pixel_x = -9
		pixel_y = -9
	else
		icon = 'icons/obj/smooth_structures/lattice_clockwork.dmi'
		pixel_x = 0
		pixel_y = 0
	return TRUE

/obj/structure/lattice/catwalk
	name = "catwalk"
	desc = "Мостик для удобного маневрирования в открытом космосе и прокладки кабелей."
	icon = 'icons/obj/smooth_structures/catwalk.dmi'
	icon_state = "catwalk-0"
	base_icon_state = "catwalk"
	number_of_rods = 2
	canSmoothWith = SMOOTH_GROUP_CATWALK
	smoothing_groups = SMOOTH_GROUP_CATWALK
	give_turf_traits = list(TRAIT_CHASM_STOPPED, TRAIT_TURF_IGNORE_SLOWDOWN, TRAIT_IMMERSE_STOPPED)

/obj/structure/lattice/catwalk/get_ru_names()
	return alist(
		NOMINATIVE = "мостик",
		GENITIVE = "мостика",
		DATIVE = "мостику",
		ACCUSATIVE = "мостик",
		INSTRUMENTAL = "мостиком",
		PREPOSITIONAL = "мостике",
	)

/obj/structure/lattice/catwalk/deconstruction_hints(mob/user)
	to_chat(user, span_notice("Опорные стержни, похоже, можно <b>перерезать</b>."))

/obj/structure/lattice/catwalk/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	var/turf/T = loc
	for(var/obj/structure/cable/C in T)
		C.deconstruct()
	. = ..()

/obj/structure/lattice/catwalk/ratvar_act()
	new /obj/structure/lattice/catwalk/clockwork(loc)
	qdel(src)

/obj/structure/lattice/catwalk/clockwork
	name = "clockwork catwalk"
	icon = 'icons/obj/smooth_structures/catwalk_clockwork.dmi'
	base_icon_state = "catwalk_clockwork"
	icon_state = "catwalk_clockwork-0"

/obj/structure/lattice/catwalk/clockwork/get_ru_names()
	return alist(
		NOMINATIVE = "часовой мостик",
		GENITIVE = "часового мостика",
		DATIVE = "часовому мостику",
		ACCUSATIVE = "часовой мостик",
		INSTRUMENTAL = "часовым мостиком",
		PREPOSITIONAL = "часовом мостике",
	)

/obj/structure/lattice/catwalk/clockwork/Initialize(mapload)
	. = ..()
	ratvar_act()
	if(!mapload)
		new /obj/effect/temp_visual/ratvar/floor/catwalk(loc)
		new /obj/effect/temp_visual/ratvar/beam/catwalk(loc)

/obj/structure/lattice/catwalk/clockwork/ratvar_act()
	if((x + y) % 2 != 0)
		icon = 'icons/obj/smooth_structures/catwalk_clockwork_large.dmi'
		pixel_x = -9
		pixel_y = -9
	else
		icon = 'icons/obj/smooth_structures/catwalk_clockwork.dmi'
		pixel_x = 0
		pixel_y = 0
	return TRUE

/obj/structure/lattice/fireproof
	name = "fireproof lattice"
	desc = "Лёгкая опорная решётка из жаропрочного сплава."
	icon = 'icons/obj/smooth_structures/lattice_f.dmi'
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	armor = list(MELEE = 70, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 40, BIO = 0, FIRE = 100, ACID = 70)
	max_integrity = 100

/obj/structure/lattice/fireproof/get_ru_names()
	return alist(
		NOMINATIVE = "огнеупорная решётка",
		GENITIVE = "огнеупорной решётки",
		DATIVE = "огнеупорной решётке",
		ACCUSATIVE = "огнеупорную решётку",
		INSTRUMENTAL = "огнеупорной решёткой",
		PREPOSITIONAL = "огнеупорной решётке",
	)

/obj/structure/lattice/fireproof/wirecutter_act(mob/living/user, obj/item/I)
	to_chat(user, span_notice("Вы начали срезать усиленные прутья, это займёт некоторое время..."))
	if(!I.use_tool(src, user, 20, volume = I.tool_volume))
		to_chat(user, span_warning("Вам необходимо не прерывать процесс."))
		return
	to_chat(user, span_notice("Вы срезали усиленные прутья!"))
	new /obj/item/stack/rods/fireproof(get_turf(src), 1)
	deconstruct()

/obj/structure/lattice/catwalk/fireproof
	name = "strong catwalk"
	desc = "Усиленный мостик, способный выдерживать высокие температуры и сильные нагрузки."
	armor = list(MELEE = 70, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 50, BIO = 0, FIRE = 100, ACID = 80)
	max_integrity = 150
	icon = 'icons/obj/smooth_structures/strong_catwalk.dmi'
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	number_of_rods = 3
	give_turf_traits = list(TRAIT_LAVA_STOPPED, TRAIT_CHASM_STOPPED, TRAIT_TURF_IGNORE_SLOWDOWN, TRAIT_IMMERSE_STOPPED)

/obj/structure/lattice/catwalk/fireproof/get_ru_names()
	return alist(
		NOMINATIVE = "усиленный мостик",
		GENITIVE = "усиленного мостика",
		DATIVE = "усиленному мостику",
		ACCUSATIVE = "усиленный мостик",
		INSTRUMENTAL = "усиленным мостиком",
		PREPOSITIONAL = "усиленном мостике",
	)

/obj/structure/lattice/catwalk/fireproof/wirecutter_act(mob/living/user, obj/item/I)
	to_chat(user, span_notice("Вы начали срезать усиленные прутья, это займёт некоторое время..."))
	if(!I.use_tool(src, user, 80, volume = I.tool_volume))
		to_chat(user, span_warning("Вам необходимо не прерывать процесс."))
		return
	to_chat(user, span_notice("Вы срезали усиленный мостик!"))
	new /obj/item/stack/rods/fireproof(get_turf(src), 3)
	deconstruct()

/obj/structure/lattice/catwalk/fireproof/swarmer_catwalk
	name = "swarmer catwalk"
	desc = "Сетчатая конструкция, напоминающая мостик, создаваемая \"Свармерами\" для перемещения по опасной местности."
	icon = 'icons/obj/smooth_structures/swarmer_catwalk.dmi'
	base_icon_state = "swarmer_catwalk"
	icon_state = "swarmer_catwalk-0"

/obj/structure/lattice/catwalk/fireproof/swarmer_catwalk/get_ru_names()
	return alist(
		NOMINATIVE = "мостик свармеров",
		GENITIVE = "мостика свармеров",
		DATIVE = "мостику свармеров",
		ACCUSATIVE = "мостик свармеров",
		INSTRUMENTAL = "мостиком свармеров",
		PREPOSITIONAL = "мостике свармеров",
	)

/obj/structure/lattice/catwalk/mapping
	name = "reinforced catwalk"
	desc = "Основательно укреплённый мостик, используемый для строительства переправ во враждебной среде. Похоже, ничто не сможет его сдвинуть."
	resistance_flags = INDESTRUCTIBLE
	icon = 'icons/obj/smooth_structures/strong_catwalk.dmi'
	give_turf_traits = list(TRAIT_LAVA_STOPPED, TRAIT_CHASM_STOPPED, TRAIT_TURF_IGNORE_SLOWDOWN, TRAIT_IMMERSE_STOPPED)

/obj/structure/lattice/catwalk/mapping/get_ru_names()
	return alist(
		NOMINATIVE = "укреплённый мостик",
		GENITIVE = "укреплённого мостика",
		DATIVE = "укреплённому мостику",
		ACCUSATIVE = "укреплённый мостик",
		INSTRUMENTAL = "укреплённым мостиком",
		PREPOSITIONAL = "укреплённом мостике",
	)

/obj/structure/lattice/catwalk/mapping/deconstruction_hints(mob/user)
	return
