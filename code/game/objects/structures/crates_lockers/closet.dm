GLOBAL_LIST_EMPTY(closets)

// MARK: Basic Closet
/obj/structure/closet
	name = "closet"
	desc = "Обычный шкафчик для хранения вещей."
	gender = MALE
	icon = 'icons/obj/closet.dmi'
	icon_state = "closed"
	density = TRUE
	layer = LOW_ITEM_LAYER // Prevents items from dropping on turf visually
	max_integrity = 200
	integrity_failure = 50
	armor = list(MELEE = 20, BULLET = 10, LASER = 10, ENERGY = 0, BOMB = 10, BIO = 0, FIRE = 70, ACID = 60)
	flags = BLOCKS_LIGHT
	pass_flags_self = PASSSTRUCTURE | LETPASSCLICKS

	/// If TRUE, uses only icon_closed/icon_opened states and skips all overlay logic.
	var/no_overlays = FALSE
	/// Base icon state when closed (kept for compatibility).
	var/icon_closed = "closed"
	/// Base icon state when opened.
	var/icon_opened = "open"

	// Overlay icons used by default; override in subtypes if needed.
	/// Overlay shown when the closet is sparking (e.g., during emag or break attempt).
	var/overlay_sparking = "sparking"
	/// Overlay shown when a secure closet is unlocked.
	var/overlay_unlocked = "unlocked"
	/// Overlay shown when a secure closet is locked.
	var/overlay_locked = "locked"
	/// TODO: overlay for lockers that lack the 'locker' sprite variant.
	var/overlay_locker = null
	/// Custom overlay for the door when facing the viewer (replaces the default door overlay).
	var/custom_door_overlay = null
	/// Custom overlay for the inside of the door when opened.
	var/custom_open_overlay = null

	/// If TRUE, the closet will not become dense even when closed.
	var/ignore_density_closed = FALSE
	/// Is the closet currently open?
	var/opened = FALSE
	/// Is the closet welded shut?
	var/welded = FALSE
	/// Is the closet locked? (Only meaningful if `secure` is TRUE.)
	var/locked = FALSE
	/// Can the closet be anchored/unanchored with a wrench?
	var/anchorable = TRUE
	/// Is this a secure locker? Also enables fancy indicator lights on the door overlay.
	var/secure = FALSE
	/// Time required to break out of the closet from the inside.
	var/breakout_time = 2 MINUTES
	/// Whether the closet is considered 'large' (affects passing through certain openings).
	var/large = TRUE
	/// Can this closet be welded shut?
	var/can_weld_shut = TRUE
	/// If TRUE, this closet is wall-mounted and never blocks movement.
	var/wall_mounted = FALSE
	/// Timestamp of the last bang sound (used in subtypes).
	var/lastbang
	/// Sound played when the closet is opened.
	var/open_sound = 'sound/machines/closet_open.ogg'
	/// Sound played when the closet is closed.
	var/close_sound = 'sound/machines/closet_close.ogg'
	/// Volume of the open sound.
	var/open_sound_volume = 35
	/// Volume of the close sound.
	var/close_sound_volume = 50
	/// Duration of the sparking effect when the lock is broken.
	var/sparking_duration = 1 SECONDS
	/// Maximum number of items that can be scooped up when the closet is closed.
	var/storage_capacity = 30
	/// Maximum number of mobs that can be scooped up when the closet is closed. If `null`, there is no limit.
	var/mob_storage_capacity
	/// Material type dropped when the closet is deconstructed.
	var/material_drop = /obj/item/stack/sheet/metal
	/// Amount of material dropped upon deconstruction.
	var/material_drop_amount = 2
	/// If TRUE, the closet ignores shove impacts from players.
	var/ignore_shoves = FALSE
	/// If TRUE, the closet will not open when thrown against a wall.
	var/no_throw_opens = FALSE
	/// Cooldown for messages shown when attempting to open a locked closet from the inside.
	COOLDOWN_DECLARE(message_cd)
	/// If TRUE, the closet remains dense (blocks movement) even when open.
	var/dense_when_open = FALSE

	/// Maximum pixel shift along the X axis during shaking animation.
	var/x_shake_pixel_shift = 2
	/// Maximum pixel shift along the Y axis during shaking animation.
	var/y_shake_pixel_shift = 1

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/structure/closet/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Only use generic declensions for types that keep the base name; named variants fall back to their own names.
/obj/structure/closet/get_ru_names()
	if(initial(name) != /obj/structure/closet::name)
		return alist()
	return alist(
		NOMINATIVE = "шкафчик",
		GENITIVE = "шкафчика",
		DATIVE = "шкафчику",
		ACCUSATIVE = "шкафчик",
		INSTRUMENTAL = "шкафчиком",
		PREPOSITIONAL = "шкафчике",
	)


// Please dont override this unless you absolutely have to
/obj/structure/closet/Initialize(mapload)
	. = ..()
	GLOB.closets += src
	if(mapload && !opened)
		// Youre probably asking, why is this a 0 seconds timer AA?
		// Well, I will tell you. One day, all /obj/effect/spawner will use Initialize
		// This includes maint loot spawners. The problem with that is if a closet loads before a spawner,
		// the loot will just be in a pile. Adding a timer with 0 delay will cause it to only take in contents once the MC has loaded,
		// therefore solving the issue on mapload. During rounds, everything will happen as normal
		END_OF_TICK(CALLBACK(src, PROC_REF(take_contents)))
	update_icon() // Set it to the right icon if needed
	populate_contents()
	register_context()

/obj/structure/closet/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	var/screentip_change = FALSE

	if(isnull(held_item))
		if(!welded)
			context[SCREENTIP_CONTEXT_LMB] = opened ? "Закрыть" : "Открыть"
			context[SCREENTIP_CONTEXT_RMB] = opened ? "Закрыть" : "Открыть"
		if(secure && !broken)
			if(opened)
				context[SCREENTIP_CONTEXT_RMB] = "Закрыть"
			else
				context[SCREENTIP_CONTEXT_RMB] = !locked ? "Запереть" : "Отпереть"
				if(locked)
					context[SCREENTIP_CONTEXT_LMB] = "Отпереть"
		screentip_change = TRUE
	if(secure && !opened && is_id_card(held_item))
		context[SCREENTIP_CONTEXT_LMB] = !locked ? "Запереть" : "Отпереть"
		context[SCREENTIP_CONTEXT_RMB] = !locked ? "Запереть" : "Отпереть"
		screentip_change = TRUE

	if(iswelder(held_item))
		if(opened)
			context[SCREENTIP_CONTEXT_LMB] = "Разобрать"
			screentip_change = TRUE
		else
			if(!welded && can_weld_shut)
				context[SCREENTIP_CONTEXT_LMB] = "Заварить"
				screentip_change = TRUE
			else if(welded)
				context[SCREENTIP_CONTEXT_LMB] = "Разрезать шов"
				screentip_change = TRUE

	if(istype(held_item) && held_item.tool_behaviour == TOOL_WRENCH && anchorable)
		context[SCREENTIP_CONTEXT_RMB] = anchored ? "Открепить" : "Закрепить"
		screentip_change = TRUE

	return screentip_change ? CONTEXTUAL_SCREENTIP_SET : NONE

/obj/structure/closet/examine(mob/user)
	. = ..()
	if(can_weld_shut && !welded)
		. += span_notice("Можно [EXAMINE_HINT("заварить")], чтобы не открывал[GEND_SYA_AS_OS_IS(src)].")
	if(welded)
		. += span_notice("Швы [EXAMINE_HINT("заварены")].")
	if(anchorable && !anchored)
		. += span_notice("Можно прикрепить к полу [EXAMINE_HINT("болтами")].")
	if(anchored)
		. += span_notice("Крепление к полу: [anchorable ? EXAMINE_HINT("болты") : "несъёмное"].")

/// Override this to spawn your things in. This lets you use probabilities, and also doesnt cause init overrides
/obj/structure/closet/proc/populate_contents()
	return

// This is called on Initialize to add contents on the tile
/obj/structure/closet/proc/take_contents()
	var/atom/location = drop_location()
	if(!location)
		return
	var/itemcount = 0
	for(var/obj/item/item in location)
		if(item.density || item.anchored || item == src)
			continue
		item.forceMove(src)
		// Ensure the storage cap is respected
		if(++itemcount >= storage_capacity)
			break

// Fix for #383 - C4 deleting fridges with corpses
/obj/structure/closet/Destroy(force)
	GLOB.closets -= src
	if(force)
		for(var/atom/movable/thing in contents)
			qdel(thing, force)

		return ..()

	dump_contents()
	return ..()

/obj/structure/closet/vv_edit_var(var_name, var_value)
	if(var_name == NAMEOF(src, opened))
		if(var_value == opened)
			return FALSE
		if(var_value && !opened && open(force = TRUE))
			datum_flags |= DF_VAR_EDITED
			return TRUE
		else if(!var_value && opened && close())
			datum_flags |= DF_VAR_EDITED
			return TRUE
		return FALSE
	. = ..()
	if(var_name == NAMEOF(src, welded) && welded && !can_weld_shut)
		can_weld_shut = TRUE
	else if(var_name == NAMEOF(src, can_weld_shut) && !can_weld_shut && welded)
		welded = FALSE
		update_appearance()
	if(var_name in list(NAMEOF(src, locked), NAMEOF(src, welded), NAMEOF(src, secure)))
		update_appearance()

/obj/structure/closet/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(wall_mounted)
		return TRUE

/obj/structure/closet/proc/can_open(mob/living/user, force = FALSE)
	if(force)
		return TRUE
	if(welded || locked)
		return FALSE
	if(isliving(user))
		if(!(user.mobility_flags & MOBILITY_USE))
			return FALSE
	var/turf/current_turf = get_turf(src)
	for(var/mob/living/user_living in current_turf)
		if(user_living.anchored || IS_HORIZONTAL(user_living) && user_living.mob_size > MOB_SIZE_TINY && user_living.density)
			if(user)
				to_chat(user, span_danger("Сверху лежит что-то большое и мешает открыть [declent_ru(ACCUSATIVE)]."))
			return FALSE
	return TRUE

/obj/structure/closet/proc/can_close(mob/living/user)
	var/turf/current_turf = get_turf(src)
	for(var/obj/structure/closet/closet in current_turf)
		if(closet != src && !closet.wall_mounted)
			if(user)
				balloon_alert(user, "мешает [closet.declent_ru(NOMINATIVE)]!")
			return FALSE
	for(var/mob/living/user_living in current_turf)
		if(user_living.anchored || IS_HORIZONTAL(user_living) && user_living.mob_size > MOB_SIZE_TINY && user_living.density)
			if(user)
				to_chat(user, span_danger("Внутри что-то слишком большое. Закрыть [declent_ru(ACCUSATIVE)] не получается."))
			return FALSE
	return TRUE

/obj/structure/closet/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(no_throw_opens || welded || locked)
		return
	if(iswallturf(hit_atom) && prob(10))
		open()

/obj/structure/closet/proc/dump_contents()
	var/atom/drop_spot = drop_location()
	for(var/atom/movable/item in src)
		item.forceMove(drop_spot)
		if(throwing) // you keep some momentum when getting out of a thrown closet
			step(item, dir)
	if(throwing)
		throwing.finalize()

/// Proc to write checks before opening a door
/obj/structure/closet/proc/before_open(mob/living/user, force)
	return TRUE

/obj/structure/closet/proc/open(mob/living/user, force = FALSE)
	if(opened || !can_open(user, force))
		return FALSE

	if(!before_open(user, force))
		return FALSE
	welded = FALSE
	unlock()
	if(open_sound)
		playsound(loc, open_sound, open_sound_volume, TRUE, -3)
	else
		playsound(loc, 'sound/machines/click.ogg', open_sound_volume, TRUE, -3)
	opened = TRUE
	if(!dense_when_open)
		set_density(FALSE)
	dump_contents()
	update_appearance()
	after_open(user, force)
	return TRUE

/obj/structure/closet/set_opened()
	open()

/// Proc to override for effects after opening a door
/obj/structure/closet/proc/after_open(mob/living/user, force = FALSE)
	return

///Proc to write checks before closing a door
/obj/structure/closet/proc/before_close(mob/living/user)
	return TRUE

/obj/structure/closet/proc/close(mob/living/user)
	if(!opened || !can_close(user))
		return FALSE

	if(!before_close(user))
		return FALSE

	var/itemcount = 0
	var/mobcount = 0

	//Cham Projector Exception
	for(var/obj/effect/dummy/chameleon/AD in loc)
		if(itemcount >= storage_capacity)
			break
		AD.forceMove(src)
		itemcount++

	for(var/obj/item/I in loc)
		if(itemcount >= storage_capacity)
			break
		if(!I.anchored && I.can_put_in_closet)
			I.forceMove(src)
			itemcount++

	for(var/mob/M in loc)
		if(itemcount >= storage_capacity)
			break
		if(!isnull(mob_storage_capacity) && (mobcount >= mob_storage_capacity))
			break
		if(isobserver(M))
			continue
		if(istype(M, /mob/living/simple_animal/bot/mulebot))
			continue
		if(ismegafauna(M))
			continue
		if(M.buckled || M.anchored || M.has_buckled_mobs())
			continue
		if(isAI(M))
			continue

		M.forceMove(src)
		itemcount++
		mobcount++

	opened = FALSE
	set_density(ignore_density_closed ? FALSE : TRUE)
	update_appearance()
	after_close(user)
	if(close_sound)
		playsound(loc, close_sound, close_sound_volume, TRUE, -3)
	else
		playsound(loc, 'sound/machines/click.ogg', close_sound_volume, TRUE, -3)
	return TRUE

///Proc to do effects after closet has closed
/obj/structure/closet/proc/after_close(mob/living/user)
	return

/obj/structure/closet/set_closed()
	close()

/**
 * Toggles a closet open or closed, to the opposite state. Does not respect locked or welded states, however.
 */
/obj/structure/closet/proc/toggle(mob/living/user)
	if(opened)
		return close(user)
	else
		return open(user)

/obj/structure/closet/deconstruct(disassembled = TRUE)
	if(ispath(material_drop) && material_drop_amount && !(obj_flags & NODECONSTRUCT))
		new material_drop(loc, material_drop_amount)
	qdel(src)

/obj/structure/closet/obj_break(damage_flag)
	if(!broken && !(obj_flags & NODECONSTRUCT))
		bust_open()

/obj/structure/closet/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	return mouse_drop_receive(grabbed_thing, grabber) //act like they were dragged onto the closet

/obj/structure/closet/attackby(obj/item/used, mob/user, params)
	if(opened)
		if(user.a_intent == INTENT_HARM || (used.item_flags & ABSTRACT) || used.is_robot_module())
			return ..()
		if(!user.drop_transfer_item_to_loc(used, drop_location())) //couldn't drop the item
			return ..()
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(used, /obj/item/rcs))
		var/obj/item/rcs/rcs = used
		add_fingerprint(user)
		rcs.try_send_container(user, src)
		return ATTACK_CHAIN_BLOCKED_ALL

	var/is_emag = istype(used, /obj/item/card/emag)
	if(is_emag || istype(used, /obj/item/melee/energy/blade))
		add_fingerprint(user)
		if(broken)
			var/add_flags = NONE
			if(is_emag)
				add_flags |= ATTACK_CHAIN_NO_AFTERATTACK
			return ..() | add_flags
		emag_act(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(used, /obj/item/stack/packageWrap))
		return ATTACK_CHAIN_PROCEED	// afterattack handles it

	if(user.a_intent != INTENT_HARM || (used.item_flags & NOBLUDGEON))
		if((!toggle(user)) && !opened && secure && locked)
			togglelock(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/closet/proc/togglelock(mob/living/user)
	if(!istype(user))
		return FALSE
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED))
		balloon_alert(user, "невозможно!")
		return FALSE
	if(opened)
		balloon_alert(user, "нужно закрыть!")
		return FALSE
	if(broken)
		balloon_alert(user, "сломано!")
		return FALSE
	if(user.loc == src)
		balloon_alert(user, "невозможно изнутри!")
		return FALSE
	if(allowed(user) && secure)
		locked = !locked
		playsound(loc, SFX_CLOSET_TOGGLE_LOCK, 15, TRUE, -3)
		balloon_alert_to_viewers("[locked ? "за" : "от"]крыва[PLUR_ET_YUT(user)] замок", "замок [locked ? "за" : "от"]крыт")
		update_appearance()
	else
		balloon_alert(user, "нет доступа!")
	if(iscarbon(user))
		add_fingerprint(user)
	update_appearance()
	return TRUE

/obj/structure/closet/welder_act(mob/user, obj/item/used)
	. = TRUE
	if(!opened && user.loc == src)
		to_chat(user, span_warning("Изнутри до сварного шва не добраться!"))
		return
	if(!used.tool_use_check(user, 0))
		return
	if(opened)
		WELDER_ATTEMPT_SLICING_MESSAGE
		CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
		if(used.use_tool(src, user, 4 SECONDS * construction_mod, volume = used.tool_volume))
			WELDER_SLICING_SUCCESS_MESSAGE
			deconstruct(TRUE)
			return
	else
		if(!can_weld_shut)
			return
		var/welding_action = welded ? "разрезать" : "заваривать"
		user.visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] [welding_action] шов на [declent_ru(PREPOSITIONAL)]..."),
			span_notice("Вы начинаете [welding_action] шов на [declent_ru(PREPOSITIONAL)]..."),
			span_warning("Слышен треск сварки.")
		)
		CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
		if(used.use_tool(src, user, 1.5 SECONDS * construction_mod, volume = used.tool_volume))
			if(opened)
				to_chat(user, span_notice("Для этого нужно закрыть [declent_ru(ACCUSATIVE)]!"))
				return
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] [welded ? "разреза" : "заварива"][PLUR_ET_YUT(user)] шов на [declent_ru(PREPOSITIONAL)]!"),
				span_notice("Вы [welded ? "разрезаете" : "завариваете"] шов на [declent_ru(PREPOSITIONAL)]!")
			)
			welded = !welded
			update_icon()

/obj/structure/closet/mouse_drop_receive(atom/movable/target_movable, mob/living/user, params)
	if(!istype(target_movable) || target_movable.anchored || is_screen_atom(target_movable))
		return FALSE
	if(user == target_movable) //try to climb onto it
		return ..()
	if(!opened)
		return FALSE
	if(!isturf(target_movable.loc))
		return FALSE
	if(user.pulling == target_movable)
		user.stop_pulling()

	var/actually_is_mob = FALSE
	if(isliving(target_movable))
		actually_is_mob = TRUE
	else if(!isitem(target_movable))
		return FALSE
	var/turf/current_turf = get_turf(src)
	add_fingerprint(user)
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] [actually_is_mob ? "пыта[PLUR_ET_YUT(user)]ся запихнуть" : "запихива[PLUR_ET_YUT(user)]"] [target_movable.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
		span_warning("Вы [actually_is_mob ? "пытаетесь запихнуть" : "запихиваете"] [target_movable.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
		span_hear("Слышен лязг."),
	)
	if(actually_is_mob)
		if(do_after(user, 4 SECONDS, target_movable))
			user.visible_message(
				span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] запихива[PLUR_ET_YUT(user)] [target_movable.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
				span_notice("Вы запихиваете [target_movable.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
				span_hear("Слышен громкий металлический лязг."),
			)
			var/mob/living/target_living = target_movable
			if(!issilicon(target_living))
				target_living.Knockdown(4 SECONDS)
			target_movable.forceMove(current_turf)
			close()
			add_attack_logs(user, target_movable, "stuffed inside of [src]", ATKLOG_ALMOSTALL)
			return TRUE
	else
		target_movable.forceMove(current_turf)
		return TRUE

/obj/structure/closet/wrench_act_secondary(mob/living/user, obj/item/tool)
	if(!anchorable)
		balloon_alert(user, "нет крепёжных болтов!")
		return TRUE
	if(isinspace() && !anchored) // We want to prevent anchoring a locker in space, but we should still be able to unanchor it there
		balloon_alert(user, "не к чему прикрутить!")
		return TRUE
	default_unfasten_wrench(user, tool, 5 SECONDS)
	tool.play_tool_sound(src, 75)
	user.balloon_alert_to_viewers("[anchored ? "закреплено" : "откреплено"]")
	return TRUE

/obj/structure/closet/relaymove(mob/living/user, direction)
	if(user.stat || !isturf(loc))
		return
	if(locked)
		if(COOLDOWN_FINISHED(src, message_cd))
			COOLDOWN_START(src, message_cd, 5 SECONDS)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, ACCUSATIVE)] никак не открыть!"))
		return
	container_resist_act(user)

/obj/structure/closet/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	if(.)
		return

	if(user.body_position == LYING_DOWN && get_dist(src, user) > 0)
		return

	if(toggle(user))
		return TRUE

	if(!opened && secure && locked)
		return togglelock(user)

/obj/structure/closet/attack_hand_secondary(mob/user, modifiers)
	. = ..()
	if(!user.can_perform_action(src) || !isturf(loc))
		return
	if(!opened && secure)
		togglelock(user)
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/closet/attack_ghost(mob/user)
	if(user.can_advanced_admin_interact())
		toggle(user)

/obj/structure/closet/attack_robot(mob/user)
	if(user.Adjacent(src))
		return attack_hand(user)

/obj/structure/closet/attack_ai(mob/user)
	if(isrobot(user) && Adjacent(user)) //Robots can open/close it, but not the AI
		attack_hand(user)

/obj/structure/closet/attack_robot_secondary(mob/user, list/modifiers)
	if(!user.Adjacent(src))
		return SECONDARY_ATTACK_CONTINUE_CHAIN
	togglelock(user)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

// tk grab then use on self
/obj/structure/closet/attack_self_tk(mob/user)
	add_fingerprint(user)
	toggle(user)

GAME_VERB_SRC(/obj/structure/closet, verb_toggleopen, view(1), "Toggle Open", VERB_CATEGORY_HIDDEN)

	if(!usr.can_perform_action(src) || !isturf(loc))
		return

	if(ishuman(usr) || isrobot(usr) || isdrone(usr) || istype(usr, /mob/living/simple_animal/hostile/gorilla))
		add_fingerprint(usr)
		toggle(usr)
	else
		to_chat(usr, span_warning("Вы не можете этого сделать."))

/obj/structure/closet/update_icon(updates = ALL)
	if(no_overlays)
		return ..(UPDATE_ICON_STATE)
	return ..()

/obj/structure/closet/update_icon_state()
	if(no_overlays)
		icon_state = opened ? icon_opened : icon_closed

/obj/structure/closet/update_overlays()
	. = ..()
	if(opened)
		if(custom_open_overlay)
			. += mutable_appearance(icon, "[custom_open_overlay]_open", CLOSET_OLAY_LAYER_DOOR)
		else
			. += mutable_appearance(icon, "[icon_state]_open", CLOSET_OLAY_LAYER_DOOR)
	else
		for(var/olay in apply_contents_overlays())
			. += olay
		if(custom_door_overlay)
			. += mutable_appearance(icon, "[custom_door_overlay]_door", CLOSET_OLAY_LAYER_DOOR)
		else
			. += mutable_appearance(icon, "[icon_state]_door", CLOSET_OLAY_LAYER_DOOR)
		if(welded)
			. += mutable_appearance(icon, "welded", CLOSET_OLAY_LAYER_WELDED)

/**
 * Additional overlays for contents inside the closet. Usefull when the door is transparent.
 */
/obj/structure/closet/proc/apply_contents_overlays()
	RETURN_TYPE(/list)
	. = list()

// Objects that try to exit a locker by stepping were doing so successfully,
// and due to an oversight in turf/Enter() were going through walls.  That
// should be independently resolved, but this is also an interesting twist.
/obj/structure/closet/Exit(atom/movable/leaving, direction)
	open()
	if(leaving.loc == src)
		return FALSE
	return TRUE

/obj/structure/closet/container_resist_act(mob/living/user, loc_required = TRUE)
	if(opened)
		return
	if(ismovable(loc))
		user.changeNext_move(CLICK_CD_BREAKOUT)
		user.last_special = world.time + CLICK_CD_BREAKOUT
		var/atom/movable/movable_parent = loc
		movable_parent.relay_container_resist_act(user, src)
		return
	if(!welded && !locked)
		open(user)
		return

	if(DOING_INTERACTION_WITH_TARGET(user, src))
		return
	//okay, so the closet is either welded or locked... resist!!!
	user.changeNext_move(CLICK_CD_BREAKOUT)
	user.last_special = world.time + CLICK_CD_BREAKOUT
	user.visible_message(
		span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] начина[PLUR_ET_YUT(src)] ходить ходуном!"),
		span_notice("Вы упираетесь спиной в стенку и пытаетесь выдавить дверь. Это займёт примерно [breakout_time / (1 SECONDS)] сек."),
		span_hear("Из [declent_ru(GENITIVE)] доносится стук."),
	)

	addtimer(CALLBACK(src, PROC_REF(check_if_shake)), 1 SECONDS)

	if(do_after(user,(breakout_time), target = src))
		if(!user || user.stat != CONSCIOUS || (loc_required && (user.loc != src)) || opened || (!locked && !welded))
			return
		//we check after a while whether there is a point of resisting anymore and whether the user is capable of resisting
		user.visible_message(
			span_danger("[DECLENT_RU_CAP(user, NOMINATIVE)] вырыва[PLUR_ET_YUT(user)]ся из [declent_ru(GENITIVE)]!"),
			span_notice("Вы вырываетесь из [declent_ru(GENITIVE)]!"),
		)
		if(secure)
			playsound(loc, SFX_SPARKS, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
			flick_overlay_view(mutable_appearance(icon, overlay_sparking), sparking_duration)
		bust_open()
	else
		if(user.loc == src) //so we don't get the message if we resisted multiple times and succeeded.
			to_chat(user, span_warning("Вам не удалось выбраться из [declent_ru(GENITIVE)]!"))

/obj/structure/closet/relay_container_resist_act(mob/living/user, obj/container)
	container_resist_act(user)

/// Check if someone is still resisting inside, and choose to either keep shaking or stop shaking the closet
/obj/structure/closet/proc/check_if_shake()
	// Assuming we decide to shake again, how long until we check to shake again
	var/next_check_time = 1 SECONDS

	// How long we shake between different calls of Shake(), so that it starts shaking and stops, instead of a steady shake
	var/shake_duration =  0.3 SECONDS

	for(var/mob/living/mob in contents)
		if(DOING_INTERACTION_WITH_TARGET(mob, src))
			// Shake and queue another check_if_shake
			Shake(x_shake_pixel_shift, y_shake_pixel_shift, shake_duration, shake_interval = 0.1 SECONDS)
			addtimer(CALLBACK(src, PROC_REF(check_if_shake)), next_check_time)
			return TRUE

	// If we reach here, nobody is resisting, so don't shake
	return FALSE

/obj/structure/closet/proc/bust_open()
	SIGNAL_HANDLER
	welded = FALSE //applies to all lockers
	unlock() //applies to critter crates and secure lockers only
	broken = TRUE //applies to secure lockers only
	open(force = TRUE)

/// toggles the lock state of a closet
/obj/structure/closet/proc/lock()
	if(locked)
		return
	locked = TRUE
	play_closet_lock_sound()
	update_appearance()

/// unlocks the closet
/obj/structure/closet/proc/unlock()
	if(!locked)
		return
	locked = FALSE
	play_closet_lock_sound()
	update_appearance()

/// plays the closet's lock/unlock sound, this should be placed AFTER you've changed the lock state
/obj/structure/closet/proc/play_closet_lock_sound()
	playsound(src, SFX_CLOSET_TOGGLE_LOCK, 50, TRUE)

/obj/structure/closet/get_remote_view_fullscreens(mob/user)
	if(user.stat == DEAD || !(user.sight & (SEEOBJS|SEEMOBS)))
		user.overlay_fullscreen("remote_view", /atom/movable/screen/fullscreen/impaired, 1)

/obj/structure/closet/ex_act(severity, target)
	contents_explosion()
	return ..()

/obj/structure/closet/proc/contents_explosion(severity, target)
	for(var/atom/target_atom in contents)
		target_atom.ex_act(severity, target)
		CHECK_TICK

/obj/structure/closet/singularity_act()
	dump_contents()
	return ..()

/obj/structure/closet/AllowDrop()
	return TRUE

/obj/structure/closet/force_eject_occupant(mob/target)
	// Its okay to silently teleport mobs out of lockers, since the only thing affected is their contents list.
	return

/obj/structure/closet/click_alt(mob/living/simple_animal/hostile/gorilla/gorilla)
	if(istype(gorilla))
		gorilla.face_atom(src)
		toggle()
		gorilla.oogaooga()
		return CLICK_ACTION_SUCCESS
	return ..()

/obj/structure/closet/shove_impact(mob/living/target, mob/living/attacker)
	if(ignore_shoves)
		return ..()

	if(opened && can_close())
		target.forceMove(src)
		visible_message(
			span_danger("[DECLENT_RU_CAP(attacker, NOMINATIVE)] заталкива[PLUR_ET_YUT(attacker)] [target.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]!"),
			span_userdanger("Вы заталкиваете [target.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]!"),
			span_warning("Слышен глухой удар, а затем лязг захлопнувшейся дверцы.")
		)
		close()
		add_attack_logs(attacker, target, "shoved into [src]")
		return TRUE

	if(locked && allowed(target))
		locked = !locked
		visible_message(span_danger("[DECLENT_RU_CAP(attacker, NOMINATIVE)] толка[PLUR_ET_YUT(attacker)] [target.declent_ru(ACCUSATIVE)] на [declent_ru(ACCUSATIVE)]. От удара замок [locked ? "закрывается" : "открывается"]!"))
		target.Knockdown(3 SECONDS)
		playsound(loc, SFX_CLOSET_TOGGLE_LOCK, 15, TRUE, -3)
		update_icon()
		return TRUE

	if(!opened && can_open())
		open()
		visible_message(span_danger("[DECLENT_RU_CAP(attacker, NOMINATIVE)] толка[PLUR_ET_YUT(attacker)] [target.declent_ru(ACCUSATIVE)] на [declent_ru(ACCUSATIVE)]. От удара дверца распахивается!"))
		target.Knockdown(3 SECONDS)
		return TRUE

	return ..()
