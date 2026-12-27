// A receptionist's bell

/obj/item/desk_bell
	name = "desk bell"
	desc = "Основа любой работы с клиентами. Рука так и тянется позвонить. Судя по виду, его можно прикрутить гаечным ключом или открутить отвёрткой."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "desk_bell"
	interaction_flags_mouse_drop = NEED_HANDS
	/// The amount of times this bell has been rang, used to check the chance it breaks
	var/times_rang = 0
	/// Is this bell broken?
	var/broken_ringer = FALSE
	/// Holds the time that the bell can next be rang.
	var/ring_cooldown = 0
	/// The length of the cooldown. Setting it to 0 will skip all cooldowns alltogether.
	var/ring_cooldown_length = 0.5 SECONDS // This is here to protect against tinnitus.
	/// The sound the bell makes
	var/ring_sound = 'sound/machines/bell.ogg'

/obj/item/desk_bell/get_ru_names()
	 return alist(
		NOMINATIVE = "настольный звонок",
		GENITIVE = "настольного звонка",
		DATIVE = "настольному звонку",
		ACCUSATIVE = "настольный звонок",
		INSTRUMENTAL = "настольным звонком",
		PREPOSITIONAL = "настольном звонке",
	)

/obj/item/desk_bell/attack_hand(mob/living/user)
	if((item_flags & IN_INVENTORY) && ishuman(user))
		if(!user.get_active_hand())
			user.put_in_hands(src)
			return TRUE
	if(ring_cooldown > world.time || !anchored)
		return TRUE
	if(!ring_bell(user))
		to_chat(user, span_notice("[src] is silent. Some idiot broke it."))
	ring_cooldown = world.time + ring_cooldown_length
	return TRUE

/obj/item/desk_bell/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(over_object != user || !ishuman(user))
		return

	set_anchored(FALSE)
	if(!user.put_in_hands(src, ignore_anim = FALSE))
		set_anchored(TRUE)
		return

	add_fingerprint(user)
	user.visible_message(span_notice("[user] picks up [src]."))
	return TRUE

// Fix the clapper
/obj/item/desk_bell/screwdriver_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(broken_ringer)
		visible_message(span_notice("[user] begins repairing [src]..."), span_notice("You begin repairing [src]..."))
		tool.play_tool_sound(src)
		if(tool.use_tool(src, user, 5 SECONDS))
			user.visible_message(span_notice("[user] repairs [src]."), span_notice("You repair [src]."))
			playsound(user, 'sound/items/change_drill.ogg', 50, vary = TRUE)
			broken_ringer = FALSE
			times_rang = 0
			return TRUE
		return FALSE

// Deconstruct and Anchor
/obj/item/desk_bell/wrench_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(user.a_intent == INTENT_HARM && !(item_flags & IN_INVENTORY))
		visible_message(span_notice("[user] begins taking apart [src]..."), span_notice("You begin taking apart [src]..."))
		if(tool.use_tool(src, user, 5 SECONDS, volume = tool.tool_volume))
			visible_message(span_notice("[user] takes apart [src]."), span_notice("You take apart [src]."))
			playsound(user, 'sound/items/deconstruct.ogg', 50, vary = TRUE)
			new /obj/item/stack/sheet/metal(drop_location(), 2)
			qdel(src)
			return TRUE
	if(!(item_flags & IN_INVENTORY))
		if(!anchored)
			user.visible_message("[user] begins securing [src]...", "You begin securing [src]...")
			if(!tool.use_tool(src, user, 3 SECONDS, volume = tool.tool_volume))
				return
			set_anchored(TRUE)
		else
			user.visible_message("[user] begins unsecuring [src]...", "You begin unsecuring [src]...")
			if(!tool.use_tool(src, user, 3 SECONDS, volume = tool.tool_volume))
				return
			set_anchored(FALSE)

/// Check if the clapper breaks, and if it does, break it
/obj/item/desk_bell/proc/check_clapper(mob/living/user)
	if(prob(times_rang / 50) && ring_cooldown_length)
		to_chat(user, span_notice("You hear [src]'s clapper fall off of its hinge. Nice job, you broke it."))
		broken_ringer = TRUE

/// Ring the bell
/obj/item/desk_bell/proc/ring_bell(mob/living/user)
	if(broken_ringer)
		return FALSE
	check_clapper(user)
	// The lack of varying is intentional. The only variance occurs on the strike the bell breaks.
	playsound(src, ring_sound, 70, vary = broken_ringer, extrarange = SHORT_RANGE_SOUND_EXTRARANGE)
	flick("desk_bell_ring", src)
	times_rang++
	return TRUE
