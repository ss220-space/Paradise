/* Tables
 * Contains:
 *		Tables
 *		Glass Tables
 *		Wooden Tables
 *		Reinforced Tables
 */

/*
 * MARK: Tables
 */

/obj/structure/table
	name = "table"
	desc = "Квадратный металлический лист на четырёх металлических ножках."
	icon = 'icons/obj/smooth_structures/table.dmi'
	icon_state = "table"
	base_icon_state = "table"
	density = TRUE
	anchored = TRUE
	layer = TABLE_LAYER
	pass_flags_self = PASSTABLE|LETPASSTHROW
	can_astar_pass = CANASTARPASS_ALWAYS_PROC
	max_integrity = 100
	integrity_failure = 30
	smooth = SMOOTH_BITMASK
	smoothing_groups = SMOOTH_GROUP_TABLES
	canSmoothWith = SMOOTH_GROUP_TABLES
	creates_cover = TRUE
	var/static/list/give_turf_traits
	var/frame = /obj/structure/table_frame
	var/framestack = /obj/item/stack/rods
	var/buildstack = /obj/item/stack/sheet/metal
	var/busy = FALSE
	var/buildstackamount = 1
	var/framestackamount = 2
	var/deconstruction_ready = TRUE
	var/flip_sound = 'sound/machines/wooden_closet_close.ogg'
	var/flipped = FALSE
	/// Can this table be flipped?
	var/can_be_flipped = TRUE

/obj/structure/table/get_ru_names()
	return alist(
		NOMINATIVE = "стол",
		GENITIVE = "стола",
		DATIVE = "столу",
		ACCUSATIVE = "стол",
		INSTRUMENTAL = "столом",
		PREPOSITIONAL = "столе",
	)

/obj/structure/table/ComponentInitialize()
	. = ..()
	make_climbable()

/obj/structure/table/Initialize(mapload)
	. = ..()
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
		COMSIG_ATOM_EXIT = PROC_REF(on_exit),
	)
	AddElement(/datum/element/connect_loc, loc_connections)
	update_flipped_turf()

/obj/structure/table/examine(mob/user)
	. = ..()

	if(flip_check())
		. += span_notice("Можно <b>кликнуть в намерении \"Обезоружить\"</b> чтобы [flipped ? "вернуть [declent_ru(ACCUSATIVE)] в исходное положение" : "перевернуть [declent_ru(ACCUSATIVE)]"].")

	. += deconstruction_hints(user)

/obj/structure/table/proc/deconstruction_hints(mob/user)
	return span_notice("Верхняя часть крепится <b>винтами</b>, но основные <b>болты</b> тоже видны.")

/obj/structure/table/update_icon(updates = ALL)
	. = ..()
	update_smoothing()

/obj/structure/table/update_icon_state()
	if(flipped)
		var/type = 0
		var/subtype = null
		for(var/direction in list(turn(dir, 90), turn(dir, -90)))
			var/obj/structure/table/other_table = locate(/obj/structure/table,get_step(src, direction))
			if(other_table?.flipped)
				type++
				if(type == 1)
					subtype = direction == turn(dir, 90) ? "-" : "+"

		icon_state = "[initial(icon_state)]["flip"][type][type == 1 ? subtype : ""]"

/obj/structure/table/proc/update_smoothing()
	if(smooth)
		QUEUE_SMOOTH(src)
		QUEUE_SMOOTH_NEIGHBORS(src)

	if(flipped)
		clear_smooth_overlays()

/obj/structure/table/narsie_act()
	new /obj/structure/table/wood(loc)
	qdel(src)

/obj/structure/table/ratvar_act()
	new /obj/structure/table/reinforced/brass(loc)
	qdel(src)

///Adds the element used to make the object climbable, and also the one that shift the mob buckled to it up.
/obj/structure/table/proc/make_climbable()
	AddElement(/datum/element/climb_walkable)
	AddElement(/datum/element/climbable)
	AddElement(/datum/element/elevation, pixel_shift = 12)

/obj/structure/table/attack_hand(mob/living/user)
	..()
	if(climber)
		climber.Weaken(4 SECONDS)
		climber.visible_message(
			span_warning("[climber.name] сброшен со стола!"),
			span_warning("Вас сбросили со стола!"),
			span_warning("Слышно, как кто-то упал со стола!")
		)
	else if(user.pulling && user.pulling.pass_flags & PASSTABLE)
		user.Move_Pulled(src)
		if(user.pulling.loc == loc)
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] кладёт [user.pulling.declent_ru(ACCUSATIVE)] на [declent_ru(ACCUSATIVE)]."),
				span_warning("Вы кладёте [user.pulling.declent_ru(ACCUSATIVE)] на [declent_ru(ACCUSATIVE)].")
			)
			user.stop_pulling()
	else if(user.a_intent == INTENT_DISARM)
		actual_flip(user)

/obj/structure/table/attack_tk() // no telehulk sorry
	return

/obj/structure/table/proc/item_placed(item)
	return

/obj/structure/table/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER

	INVOKE_ASYNC(src, PROC_REF(table_crossed), arrived, old_loc)

/obj/structure/table/proc/table_crossed(atom/movable/arrived, atom/old_loc)
	if(arrived.throwing && isliving(arrived))
		clumse_stuff(arrived)

/obj/structure/table/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(.)
		return TRUE
	if(isprojectile(mover))
		return check_cover(mover)
	if(mover.throwing)
		return TRUE
	if(mover.movement_type & MOVETYPES_NOT_TOUCHING_GROUND)
		return TRUE
	if(length(get_atoms_of_type(get_turf(mover), /obj/structure/table) - mover))
		var/obj/structure/table/other_table = locate(/obj/structure/table) in get_turf(mover)
		if(!other_table.flipped)
			return TRUE
	if(flipped)
		return dir != border_dir

/obj/structure/table/CanAStarPass(to_dir, datum/can_pass_info/pass_info)
	if(!density)
		return TRUE
	if(pass_info.pass_flags == PASSEVERYTHING || (pass_info.pass_flags & PASSTABLE))
		return TRUE
	return FALSE

/obj/structure/table/proc/on_exit(datum/source, atom/movable/leaving, direction)
	SIGNAL_HANDLER

	if(leaving.movement_type & PHASING)
		return

	if(leaving == src)
		return // Let's not block ourselves.

	if(!flipped)
		return

	if(checkpass(leaving, PASSTABLE) || ((pass_flags_self & LETPASSTHROW) && leaving.throwing))
		return

	if(density && dir == direction)
		leaving.Bump(src)
		return COMPONENT_ATOM_BLOCK_EXIT

/**
 * Determines whether a projectile crossing our turf should be stopped.
 * Return FALSE to stop the projectile.
 *
 * Arguments:
 * * P - The projectile trying to cross.
 */
/obj/structure/table/proc/check_cover(obj/projectile/P)
	. = TRUE

	if(!flipped)
		return .

	if(in_range(P.starting, loc)) // Tables won't help you if people are THIS close
		return .

	var/proj_dir = get_dir(P, loc)
	var/block_dir = get_dir(get_step(loc, dir), loc)
	var/full_protection = (proj_dir & block_dir)
	var/half_protection = ((proj_dir == get_clockwise_dir(block_dir)) || (proj_dir == get_anticlockwise_dir(block_dir)))

	if(!full_protection && !half_protection)	// Back/side shots may pass
		return .

	if(prob(half_protection ? 40 : 60))
		return FALSE // Blocked

/obj/structure/table/can_touch(mob/living/user, flip = FALSE)
	. = ..()
	if(flip && user.mob_size <= MOB_SIZE_TINY)
		to_chat(user, span_notice("Вы слишком маленький, чтобы перевернуть [declent_ru(ACCUSATIVE)]."))
		return FALSE
	if(. && !flip && flipped)
		to_chat(user, span_notice("Вы не можете забраться на перевернутый стол."))
		return FALSE

/obj/structure/table/mouse_drop_receive(obj/dropping, mob/user, params)
	if(!isitem(dropping) || user.get_active_hand() != dropping)
		return ..()
	if(isrobot(user) || user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		return
	if(istype(dropping, /obj/item/storage/bag/tray)) // we don't put the tray on the table
		return
	if(!user.drop_item_ground(dropping))
		return
	if(dropping.loc != loc)
		add_fingerprint(user)
		step(dropping, get_dir(dropping, src))
		return

/obj/structure/table/proc/tablepush(mob/living/victim, mob/user)
	if(HAS_TRAIT(user, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		to_chat(user, span_danger("Бросок [victim.declent_ru(ACCUSATIVE)] на стол может причинить вред!"))
		return FALSE
	if(victim.buckled)
		to_chat(user, span_warning("[DECLENT_RU_CAP(victim, NOMINATIVE)] уже пристегнут к [victim.buckled.declent_ru(DATIVE)]!"))
		return FALSE
	var/obj/blocking_object = density_check(user)
	if(blocking_object)
		to_chat(user, span_warning("Не получается — мешает [blocking_object.declent_ru(NOMINATIVE)]!"))
		return FALSE
	victim.forceMove(get_turf(src))
	victim.Weaken(4 SECONDS)
	item_placed(victim)
	victim.visible_message(
		span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] толка[PLUR_ET_YUT(user)] [victim.declent_ru(GENITIVE)] на [declent_ru(ACCUSATIVE)]."),
		span_userdanger("[user] толка[PLUR_ET_YUT(user)] вас на [declent_ru(ACCUSATIVE)]."),
	)
	add_attack_logs(user, victim, "Pushed onto a table")
	return TRUE

/obj/structure/table/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	if(isitem(grabbed_thing))
		if(step(grabbed_thing, get_dir(grabbed_thing.loc, loc)))
			grabber.stop_pulling()
		return TRUE
	if(grabber.grab_state < GRAB_AGGRESSIVE || !isliving(grabbed_thing))
		return FALSE
	tablepush(grabbed_thing, grabber)
	add_fingerprint(grabber)
	return TRUE

/obj/structure/table/attackby(obj/item/I, mob/user, list/modifiers)
	if(user.a_intent == INTENT_HARM || (I.item_flags & ABSTRACT) || I.is_robot_module())
		return ..()
	if(!user.transfer_item_to_loc(I, loc))
		return ..()
	. = ATTACK_CHAIN_BLOCKED_ALL
	add_fingerprint(user)
	//Center the icon where the user clicked.
	if(!LAZYACCESS(modifiers, ICON_X) || !LAZYACCESS(modifiers, ICON_Y))
		return .
	//Clamp it so that the icon never moves more than 16 pixels in either direction (thus leaving the table turf)
	I.pixel_x = clamp(text2num(LAZYACCESS(modifiers, ICON_X)) - 16, - (ICON_SIZE_X / 2), ICON_SIZE_X / 2)
	I.pixel_y = clamp(text2num(LAZYACCESS(modifiers, ICON_Y)) - 16, - (ICON_SIZE_Y / 2), ICON_SIZE_Y / 2)
	item_placed(I)
	SEND_SIGNAL(I, COMSIG_ITEM_PLACED_ON_TABLE, user, src)

/obj/structure/table/shove_impact(mob/living/target, mob/living/attacker)
	if(locate(/obj/structure/table) in get_turf(target))
		return FALSE
	if(flipped)
		return FALSE
	var/pass_flags_cache = target.pass_flags
	target.pass_flags |= PASSTABLE
	if(target.Move(loc))
		. = TRUE
		target.Knockdown(4 SECONDS)
		add_attack_logs(attacker, target, "pushed onto [src]", ATKLOG_ALL)
	else
		. = FALSE
	target.pass_flags = pass_flags_cache

/obj/structure/table/screwdriver_act(mob/user, obj/item/I)
	if(obj_flags & NODECONSTRUCT)
		return
	if(!deconstruction_ready)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	TOOL_ATTEMPT_DISMANTLE_MESSAGE
	if(I.use_tool(src, user, 20, volume = I.tool_volume) && deconstruction_ready)
		deconstruct(TRUE)
		TOOL_DISMANTLE_SUCCESS_MESSAGE

/obj/structure/table/wrench_act(mob/user, obj/item/I)
	if(obj_flags & NODECONSTRUCT)
		return
	if(!deconstruction_ready)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	TOOL_ATTEMPT_DISMANTLE_MESSAGE
	if(I.use_tool(src, user, 40, volume = I.tool_volume) && deconstruction_ready)
		deconstruct(TRUE, TRUE)
		TOOL_DISMANTLE_SUCCESS_MESSAGE

/obj/structure/table/deconstruct(disassembled = TRUE, wrench_disassembly = FALSE)
	if(!(obj_flags & NODECONSTRUCT))
		var/turf/T = get_turf(src)
		new buildstack(T, buildstackamount)
		if(!wrench_disassembly)
			new frame(T)
		else
			new framestack(T, framestackamount)
	qdel(src)

/obj/structure/table/proc/straight_table_check(direction)
	var/obj/structure/table/check_table
	for(var/angle in list(-90, 90))
		check_table = locate() in get_step(loc, turn(direction, angle))
		if(check_table && !check_table.flipped)
			return FALSE
	check_table = locate() in get_step(loc, direction)
	if(!check_table || check_table.flipped)
		return TRUE
	if(istype(check_table, /obj/structure/table/reinforced) && !check_table.deconstruction_ready)
		return FALSE
	return check_table.straight_table_check(direction)

GAME_VERB_SRC(/obj/structure/table, do_flip, oview(1), "Flip/Unflip table", VERB_CATEGORY_HIDDEN)
	actual_flip(usr)

/// Used to determine whether the table can be flipped over.
/obj/structure/table/proc/flip_check()
	return can_be_flipped

/// Used for determine the proc of subsequent flipping/unflipping.
/obj/structure/table/proc/actual_flip(mob/living/user)
	if(!flip_check() || !can_touch(user, flip = TRUE))
		return

	if(!flipped)
		if(!flip(get_cardinal_dir(user, src)))
			to_chat(user, span_notice("Никак не поддаётся."))
			return

		user.visible_message(span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] переворачивает [declent_ru(ACCUSATIVE)]!"))
		if(HAS_TRAIT(src, TRAIT_CLIMBABLE))
			structure_shaken()
		RemoveElement(/datum/element/climb_walkable)
		RemoveElement(/datum/element/climbable)
		RemoveElement(/datum/element/elevation, pixel_shift = 12)
	else
		if(!unflip())
			to_chat(user, span_notice("Никак не поддаётся."))
			return
		make_climbable()

/obj/structure/table/proc/flip(direction, throw_around = TRUE)
	if(flipped)
		return FALSE

	if(!straight_table_check(turn(direction, 90)) || !straight_table_check(turn(direction, -90)))
		return FALSE

	if(throw_around)
		var/list/targets = list(get_step(src, dir), get_step(src, turn(dir, 45)), get_step(src, turn(dir, -45)))
		for(var/atom/movable/thing in get_turf(src))
			if(thing.anchored)
				continue
			INVOKE_ASYNC(thing, TYPE_PROC_REF(/atom/movable, throw_at), pick(targets), 1, 1)
	dir = direction
	if(dir != NORTH)
		layer = 5
	flipped = TRUE
	smooth = NONE
	flags |= ON_BORDER
	playsound(loc, flip_sound, 100, TRUE)
	update_flipped_turf()

	for(var/check_dir in list(turn(direction, 90), turn(direction, -90)))
		var/obj/structure/table/other_table = locate(/obj/structure/table, get_step(src, check_dir))
		if(other_table)
			other_table.flip(direction, throw_around)
	update_icon(UPDATE_ICON_STATE)

	creates_cover = FALSE
	if(isturf(loc))
		REMOVE_TRAIT(loc, TRAIT_TURF_COVERED, UNIQUE_TRAIT_SOURCE(src))

	return TRUE

/obj/structure/table/proc/unflip()
	if(!flipped)
		return FALSE

	var/can_flip = TRUE
	for(var/mob/check in oview(src, 0))
		can_flip = FALSE
		break
	if(!can_flip)
		return FALSE

	layer = initial(layer)
	flipped = FALSE
	smooth = initial(smooth) | SMOOTH_OBJ
	flags &= ~ON_BORDER
	playsound(loc, flip_sound, 100, TRUE)
	update_flipped_turf()

	for(var/check_dir in list(turn(dir, 90), turn(dir, -90)))
		var/obj/structure/table/other_table = locate(/obj/structure/table, get_step(src, check_dir))
		if(other_table)
			other_table.unflip()

	dir = initial(dir)
	update_icon()

	creates_cover = TRUE
	if(isturf(loc))
		ADD_TRAIT(loc, TRAIT_TURF_COVERED, UNIQUE_TRAIT_SOURCE(src))

	return TRUE

/obj/structure/table/proc/update_flipped_turf()
	var/static/list/give_turf_traits
	if(!give_turf_traits)
		give_turf_traits = string_list(list(TRAIT_TURF_IGNORE_SLOWDOWN, TRAIT_TURF_IGNORE_SLIPPERY, TRAIT_IMMERSE_STOPPED))
	if(flipped)
		RemoveElement(/datum/element/give_turf_traits, give_turf_traits)
	else
		AddElement(/datum/element/give_turf_traits, give_turf_traits)

/*
 * MARK: Glass Tables
 */

/obj/structure/table/glass
	name = "glass table"
	desc = "Выглядит хрупко. Наверное, не стоит на него натыкаться."
	icon = 'icons/obj/smooth_structures/glass_table.dmi'
	icon_state = "glass_table-0"
	buildstack = /obj/item/stack/sheet/glass
	can_be_flipped = FALSE
	canSmoothWith = null
	max_integrity = 70
	resistance_flags = ACID_PROOF
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 100)
	var/list/debris = list()
	smoothing_groups = SMOOTH_GROUP_GLASS_TABLES
	canSmoothWith = SMOOTH_GROUP_GLASS_TABLES
	base_icon_state = "glass_table"

/obj/structure/table/glass/get_ru_names()
	return alist(
		NOMINATIVE = "стеклянный стол",
		GENITIVE = "стеклянного стола",
		DATIVE = "стеклянному столу",
		ACCUSATIVE = "стеклянный стол",
		INSTRUMENTAL = "стеклянным столом",
		PREPOSITIONAL = "стеклянном столе",
	)

/obj/structure/table/glass/Initialize(mapload)
	. = ..()
	debris += new frame
	debris += new /obj/item/shard

/obj/structure/table/glass/Destroy()
	for(var/i in debris)
		qdel(i)
	. = ..()

/obj/structure/table/glass/table_crossed(atom/movable/arrived, atom/old_loc)
	. = ..()

	if(obj_flags & NODECONSTRUCT)
		return

	if(!isliving(arrived))
		return

	// Don't break if they're just flying past
	if(arrived.throwing)
		addtimer(CALLBACK(src, PROC_REF(throw_check), arrived), 0.5 SECONDS)
	else
		check_break(arrived)

/obj/structure/table/glass/proc/throw_check(mob/living/M)
	if(M.loc == get_turf(src))
		check_break(M)

/obj/structure/table/glass/proc/check_break(mob/living/M)
	if(M.incorporeal_move || (M.movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		return

	// It won't break with neative gravity.
	if(M.has_gravity() > NO_GRAVITY && M.mob_size > MOB_SIZE_SMALL)
		table_shatter(M)

/obj/structure/table/glass/flip(direction, throw_around = TRUE)
	deconstruct(FALSE)
	return TRUE

/obj/structure/table/glass/proc/table_shatter(mob/living/L)
	visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] разбивается!"), span_danger("Вы слышите, как бьется стекло"))
	var/turf/T = get_turf(src)
	playsound(T, SFX_SHATTER, 50, TRUE)
	for(var/I in debris)
		var/atom/movable/AM = I
		AM.forceMove(T)
		debris -= AM
		if(istype(AM, /obj/item/shard))
			AM.throw_impact(L)
	L.Knockdown(4 SECONDS)
	qdel(src)

/obj/structure/table/glass/shove_impact(mob/living/target, mob/living/attacker)
	var/pass_flags_cache = target.pass_flags
	target.pass_flags |= PASSTABLE
	if(target.Move(loc)) // moving onto a table smashes it, stunning them
		. = TRUE
		add_attack_logs(attacker, target, "pushed onto [src]", ATKLOG_ALL)
	else
		. = FALSE
	target.pass_flags = pass_flags_cache

/obj/structure/table/glass/deconstruct(disassembled = TRUE, wrench_disassembly = FALSE)
	if(!(obj_flags & NODECONSTRUCT))
		if(disassembled)
			..()
			return
		else
			var/turf/T = get_turf(src)
			playsound(T, SFX_SHATTER, 50, TRUE)
			for(var/X in debris)
				var/atom/movable/AM = X
				AM.forceMove(T)
				debris -= AM
	qdel(src)

/obj/structure/table/glass/narsie_act()
	color = NARSIE_WINDOW_COLOUR
	for(var/obj/item/shard/S in debris)
		S.color = NARSIE_WINDOW_COLOUR

/*
 * MARK: Wooden tables
 */

/obj/structure/table/wood
	name = "wooden table"
	desc = "Не подносите к этому огонь. Говорят, это легко загорается."
	icon = 'icons/obj/smooth_structures/wood_table.dmi'
	base_icon_state = "wood_table"
	icon_state = "wood_table"
	frame = /obj/structure/table_frame/wood
	framestack = /obj/item/stack/sheet/wood
	buildstack = /obj/item/stack/sheet/wood
	max_integrity = 70
	canSmoothWith = SMOOTH_GROUP_WOOD_TABLES
	smoothing_groups = SMOOTH_GROUP_WOOD_TABLES
	resistance_flags = FLAMMABLE

/obj/structure/table/wood/get_ru_names()
	return alist(
		NOMINATIVE = "деревянный стол",
		GENITIVE = "деревянного стола",
		DATIVE = "деревянному столу",
		ACCUSATIVE = "деревянный стол",
		INSTRUMENTAL = "деревянным столом",
		PREPOSITIONAL = "деревянном столе",
	)

/obj/structure/table/wood/add_debris_element()
	generate_debris_handler(DEBRIS_WOOD, -40, 5)

/obj/structure/table/wood/narsie_act(total_override = TRUE)
	if(!total_override)
		..()

/obj/structure/table/wood/poker //No specialties, Just a mapping object.
	name = "gambling table"
	desc = "Сомнительный стол для сомнительных дел в сомнительных местах."
	icon = 'icons/obj/smooth_structures/poker_table.dmi'
	icon_state = "poker_table"
	base_icon_state = "poker_table"
	buildstack = /obj/item/stack/tile/carpet

/obj/structure/table/wood/poker/get_ru_names()
	return alist(
		NOMINATIVE = "игровой стол",
		GENITIVE = "игрового стола",
		DATIVE = "игровому столу",
		ACCUSATIVE = "игровой стол",
		INSTRUMENTAL = "игровым столом",
		PREPOSITIONAL = "игровом столе",
	)

/obj/structure/table/wood/poker/narsie_act()
	..(FALSE)

/*
 * MARK: Fancy Tables
 */

/obj/structure/table/wood/fancy
	name = "fancy table"
	desc = "Стандартный металлический каркас стола, накрытый на удивление роскошной узорчатой скатертью."
	icon = 'icons/obj/smooth_structures/fancy_table.dmi'
	icon_state = "fancy_table"
	can_be_flipped = FALSE
	frame = /obj/structure/table_frame
	framestack = /obj/item/stack/rods
	buildstack = /obj/item/stack/tile/carpet
	base_icon_state = "fancy_table"
	canSmoothWith = SMOOTH_GROUP_FANCY_WOOD_TABLES
	smoothing_groups = SMOOTH_GROUP_FANCY_WOOD_TABLES

/obj/structure/table/wood/fancy/get_ru_names()
	return alist(
		NOMINATIVE = "изысканный стол",
		GENITIVE = "изысканного стола",
		DATIVE = "изысканному столу",
		ACCUSATIVE = "изысканный стол",
		INSTRUMENTAL = "изысканным столом",
		PREPOSITIONAL = "изысканном столе",
	)

/obj/structure/table/wood/fancy/black
	icon_state = "fancy_table_black"
	base_icon_state = "fancy_table_black"
	buildstack = /obj/item/stack/tile/carpet/black
	icon = 'icons/obj/smooth_structures/fancy_table_black.dmi'

/obj/structure/table/wood/fancy/blue
	icon_state = "fancy_table_blue"
	base_icon_state = "fancy_table_blue"
	buildstack = /obj/item/stack/tile/carpet/blue
	icon = 'icons/obj/smooth_structures/fancy_table_blue.dmi'

/obj/structure/table/wood/fancy/cyan
	icon_state = "fancy_table_cyan"
	base_icon_state = "fancy_table_cyan"
	buildstack = /obj/item/stack/tile/carpet/cyan
	icon = 'icons/obj/smooth_structures/fancy_table_cyan.dmi'

/obj/structure/table/wood/fancy/green
	icon_state = "fancy_table_green"
	base_icon_state = "fancy_table_green"
	buildstack = /obj/item/stack/tile/carpet/green
	icon = 'icons/obj/smooth_structures/fancy_table_green.dmi'

/obj/structure/table/wood/fancy/orange
	icon_state = "fancy_table_orange"
	base_icon_state = "fancy_table_orange"
	buildstack = /obj/item/stack/tile/carpet/orange
	icon = 'icons/obj/smooth_structures/fancy_table_orange.dmi'

/obj/structure/table/wood/fancy/purple
	icon_state = "fancy_table_purple"
	base_icon_state = "fancy_table_purple"
	buildstack = /obj/item/stack/tile/carpet/purple
	icon = 'icons/obj/smooth_structures/fancy_table_purple.dmi'

/obj/structure/table/wood/fancy/red
	icon_state = "fancy_table_red"
	base_icon_state = "fancy_table_red"
	buildstack = /obj/item/stack/tile/carpet/red
	icon = 'icons/obj/smooth_structures/fancy_table_red.dmi'

/obj/structure/table/wood/fancy/royalblack
	icon_state = "fancy_table_royalblack"
	base_icon_state = "fancy_table_royalblack"
	buildstack = /obj/item/stack/tile/carpet/royalblack
	icon = 'icons/obj/smooth_structures/fancy_table_royalblack.dmi'

/obj/structure/table/wood/fancy/royalblue
	icon_state = "fancy_table_royalblue"
	base_icon_state = "fancy_table_royalblue"
	buildstack = /obj/item/stack/tile/carpet/royalblue
	icon = 'icons/obj/smooth_structures/fancy_table_royalblue.dmi'

/*
 * MARK: Reinforced tables
 */

/obj/structure/table/reinforced
	name = "reinforced table"
	desc = "Усиленная версия стола на четырёх ножках."
	icon = 'icons/obj/smooth_structures/reinforced_table.dmi'
	icon_state = "reinforced_table"
	base_icon_state = "reinforced_table"
	deconstruction_ready = FALSE
	buildstack = /obj/item/stack/sheet/plasteel
	max_integrity = 200
	integrity_failure = 50
	can_be_flipped = FALSE
	armor = list(MELEE = 10, BULLET = 30, LASER = 30, ENERGY = 100, BOMB = 20, BIO = 0, FIRE = 80, ACID = 70)

/obj/structure/table/reinforced/get_ru_names()
	return alist(
		NOMINATIVE = "укрепленный стол",
		GENITIVE = "укрепленного стола",
		DATIVE = "укрепленному столу",
		ACCUSATIVE = "укрепленный стол",
		INSTRUMENTAL = "укрепленным столом",
		PREPOSITIONAL = "укрепленном столе",
	)

/obj/structure/table/reinforced/deconstruction_hints(mob/user)
	if(deconstruction_ready)
		return span_notice("Верхняя крышка <i>отварена</i>, и <b>болты</b> основного каркаса обнажены.")
	return span_notice("Верхняя крышка прочно <b>приварена</b>.")

/obj/structure/table/reinforced/flip_check()
	return ..() && deconstruction_ready

/obj/structure/table/reinforced/welder_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	to_chat(user, span_notice("Вы начинаете [deconstruction_ready ? "заваривать" : "разваривать"] стол..."))
	if(I.use_tool(src, user, 50, volume = I.tool_volume))
		to_chat(user, span_notice("Вы [deconstruction_ready ? "заварили" : "разварили"] стол."))
		deconstruction_ready = !deconstruction_ready

/obj/structure/table/reinforced/brass
	name = "brass table"
	desc = "Массивный латунный стол со слегка скошенными краями."
	icon = 'icons/obj/smooth_structures/brass_table.dmi'
	icon_state = "brass_table-0"
	base_icon_state = "brass_table"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	frame = /obj/structure/table_frame/brass
	framestack = /obj/item/stack/sheet/brass
	buildstack = /obj/item/stack/sheet/brass
	framestackamount = 1
	canSmoothWith = SMOOTH_GROUP_BRONZE_TABLES
	smoothing_groups = SMOOTH_GROUP_BRONZE_TABLES

/obj/structure/table/reinforced/brass/get_ru_names()
	return alist(
		NOMINATIVE = "латунный стол",
		GENITIVE = "латунного стола",
		DATIVE = "латунному столу",
		ACCUSATIVE = "латунный стол",
		INSTRUMENTAL = "латунным столом",
		PREPOSITIONAL = "латунном столе",
	)

/obj/structure/table/reinforced/brass/fake
	desc = "Массивный латунный стол со слегка скошенными краями и совершенно не волшебный."
	frame = /obj/structure/table_frame/brass/fake
	framestack = /obj/item/stack/sheet/brass_fake
	buildstack = /obj/item/stack/sheet/brass_fake

/obj/structure/table/reinforced/brass/narsie_act()
	take_damage(rand(15, 45), BRUTE)
	if(src) //do we still exist?
		var/previouscolor = color
		color = COLOR_CULT_RED
		animate(src, color = previouscolor, time = 8)

/obj/structure/table/reinforced/brass/ratvar_act()
	update_integrity(max_integrity)

/obj/structure/table/reinforced/brass/fake/ratvar_act()
	return

/obj/structure/table/tray
	name = "surgical tray"
	desc = "Небольшой металлический поднос на колёсиках. Что, если на него залезть?"
	anchored = FALSE
	smooth = NONE
	smoothing_groups = null
	canSmoothWith = null
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "tray"
	can_be_flipped = FALSE
	buildstack = /obj/item/stack/sheet/mineral/titanium
	buildstackamount = 2
	var/list/typecache_can_hold = list(/mob, /obj/item)
	var/list/held_items = list()

/obj/structure/table/tray/get_ru_names()
	return alist(
		NOMINATIVE = "хирургический лоток",
		GENITIVE = "хирургического лотка",
		DATIVE = "хирургическому лотку",
		ACCUSATIVE = "хирургический лоток",
		INSTRUMENTAL = "хирургическим лотком",
		PREPOSITIONAL = "хирургическом лотке",
	)

/obj/structure/table/tray/Initialize(mapload)
	. = ..()
	typecache_can_hold = typecacheof(typecache_can_hold)
	for(var/atom/movable/held in get_turf(src))
		if(!held.anchored && held.move_resist != INFINITY && is_type_in_typecache(held, typecache_can_hold))
			held_items += held.UID()

/obj/structure/table/tray/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	var/atom/OldLoc = loc

	. = ..()
	if(!.) // ..() will return 0 if we didn't actually move anywhere.
		return .

	if(direct & (direct - 1)) // This represents a diagonal movement, which is split into multiple cardinal movements. We'll handle moving the items on the cardinals only.
		return .

	playsound(loc, pick('sound/items/cartwheel1.ogg', 'sound/items/cartwheel2.ogg'), 100, TRUE, ignore_walls = FALSE)

	var/atom/movable/held
	for(var/held_uid in held_items)
		held = locateUID(held_uid)
		if(!held)
			held_items -= held_uid
			continue
		if(OldLoc != held.loc)
			held_items -= held_uid
			continue
		held.forceMove(newloc)

/obj/structure/table/tray/can_be_pulled(atom/movable/puller, grab_state, force, supress_message)
	if(loc != puller.loc)
		held_items -= puller.UID()
	if(isliving(puller) && (puller.UID() in held_items))
		return FALSE
	return ..()

/obj/structure/table/tray/item_placed(atom/movable/item)
	. = ..()
	if(is_type_in_typecache(item, typecache_can_hold))
		held_items += item.UID()
		if(isliving(item))
			var/mob/living/M = item
			if(M.pulling == src)
				M.stop_pulling()

/obj/structure/table/tray/deconstruct(disassembled = TRUE, wrench_disassembly = 0)
	if(!(obj_flags & NODECONSTRUCT))
		var/turf/T = get_turf(src)
		new buildstack(T, buildstackamount)
	qdel(src)

/obj/structure/table/tray/deconstruction_hints(mob/user)
	return span_notice("Конструкция скреплена <b>винтами</b> и <b>болтами</b>.")

/obj/structure/table/tray/narsie_act()
	return

/obj/structure/table/tray/ratvar_act()
	return
