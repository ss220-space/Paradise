// This makes sure that mobs with clients/keys are not just deleted from the game.
/mob/Destroy()
	persistent_client?.set_mob(null)
	remove_from_mob_list()
	remove_from_alive_mob_list()
	remove_from_dead_mob_list()
	focus = null
	if(s_active)
		s_active.close(src)
	for(var/mob/dead/observer/observe in orbiters)
		if(!istype(observe))
			continue
		observe.stop_orbit()
		observe.reset_perspective(null)

	for(var/mob/dead/observer/ghost as anything in inventory_observers)
		ghost.handle_when_autoobserve_move()

	QDEL_NULL(hud_used)
	lose_hearing_sensitivity()
	if(mind && mind.current == src)
		spellremove(src)
	mobspellremove(src)
	QDEL_LIST(diseases)
	for(var/datum/action/action in actions)
		action.HideFrom(src)
		action.clear_ref(src)
	LAZYCLEARLIST(actions)

	if(length(progressbars))
		stack_trace("[src] destroyed with elements in its progressbars list")
		progressbars = null

	for(var/alert in alerts)
		clear_alert(alert, TRUE)

	if(client)
		clear_client_in_contents()
	ghostize()
	QDEL_LIST_ASSOC_VAL(tkgrabbed_objects)
	if(buckled)
		buckled.unbuckle_mob(src, force = TRUE)

	LAssailant = null
	GLOB.left_player_list -= src

	if(mind?.current == src)
		mind.current = null

	LAZYCLEARLIST(screens)
	clear_fullscreens()

	key = null
	ckey = null
	tts_effect_override_source = null
	return ..()

/mob/Initialize(mapload)
	add_to_mob_list()
	if(stat == DEAD)
		add_to_dead_mob_list()
	else
		add_to_alive_mob_list()
	update_incapacitated()
	set_focus(src)
	prepare_huds()
	become_hearing_sensitive()
	for(var/datum/atom_hud/alternate_appearance/alt_hud as anything in GLOB.active_alternate_appearances)
		alt_hud.apply_to_new_mob(src)

	. = ..()
	update_config_movespeed()
	update_movespeed()
	initialize_actionspeed()
	if(can_strip())
		ADD_TRAIT(src, TRAIT_CAN_STRIP, GENERIC_TRAIT)

	AddComponent(/datum/component/pref_holder)

/mob/vv_edit_var(var_name, var_value)
	switch(var_name)
		if(NAMEOF(src, focus))
			set_focus(var_value)
			. = TRUE
		if(NAMEOF(src, machine))
			set_machine(var_value)
			. = TRUE
		if(NAMEOF(src, nutrition))
			set_nutrition(var_value)
			. = TRUE
		if(NAMEOF(src, stat))
			set_stat(var_value)
			. = TRUE

	if(!isnull(.))
		datum_flags |= DF_VAR_EDITED
		return .

	var/slowdown_edit = (var_name == NAMEOF(src, cached_multiplicative_slowdown))
	var/diff
	if(slowdown_edit && isnum(cached_multiplicative_slowdown) && isnum(var_value))
		remove_movespeed_modifier(/datum/movespeed_modifier/admin_varedit)
		diff = var_value - cached_multiplicative_slowdown

	. = ..()

	if(. && slowdown_edit && isnum(diff))
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/admin_varedit, multiplicative_slowdown = diff)

/**
 * Prepare the huds for this atom
 *
 * Goes through hud_possible list and adds the images to the hud_list variable (if not already cached)
 */
/atom/proc/prepare_huds()
	if(hud_list) // I choose to be lienient about people calling this proc more then once
		return

	var/static/list/hud_dmis
	if(!hud_dmis)
		hud_dmis = list(
			PRESSURE_HUD = 'icons/effects/effects.dmi',
		)

	hud_list = list()
	for(var/hud in hud_possible)
		var/hint = hud_possible[hud]

		if(hint == HUD_LIST_LIST)
			hud_list[hud] = list()

		else
			var/use_this_dmi = hud_dmis[hud]
			if(!use_this_dmi)
				use_this_dmi = 'icons/mob/hud.dmi'
			var/image/I = image(use_this_dmi, src, "")
			I.appearance_flags = RESET_COLOR|PIXEL_SCALE|KEEP_APART
			hud_list[hud] = I
		set_hud_image_active(hud, update_huds = FALSE) //by default everything is active. but dont add it to huds to keep control.


/mob/proc/generate_name()
	return name

/mob/proc/GetAltName()
	return ""

/**
 * Some kind of debug verb that gives atmosphere environment details
 */
GAME_VERB_PROC(/mob, Cell, "Cell", ADMIN_CATEGORY_DEBUG)

	var/turf/location = get_turf(src)

	to_chat(usr,"Coordinates: [x],[y] \n")
	atmos_scan(usr, location, silent = TRUE)

/mob/proc/show_message(msg, type, alt_msg, alt_type, chat_message_type, avoid_highlighting = FALSE)

	if(!client)
		return

	msg = copytext_char(msg, 1, MAX_MESSAGE_LEN)

	// Return TRUE if we sent the original msg, otherwise return FALSE
	. = TRUE

	if(type)
		if((type & EMOTE_VISIBLE) && !has_vision(information_only = TRUE))	//Vision related
			if(!alt_msg)
				return FALSE
			msg = alt_msg
			type = alt_type
			. = FALSE

		if(type & EMOTE_AUDIBLE && HAS_TRAIT(src, TRAIT_DEAF))	//Hearing related
			if(!alt_msg)
				return FALSE
			msg = alt_msg
			type = alt_type
			. = FALSE
			if((type & EMOTE_VISIBLE) && !has_vision(information_only = TRUE))
				return FALSE

	// Added voice muffling for Issue 41.
	if(stat == UNCONSCIOUS)
		if(type & EMOTE_AUDIBLE) //audio
			to_chat(src, "<i>…Вам почти удаётся расслышать чьи-то слова…</i>", MESSAGE_TYPE_LOCALCHAT)
			return FALSE
	to_chat(src, msg, chat_message_type)

// Show a message to all mobs in sight of this one
// This would be for visible actions by the src mob
// message is the message output to anyone who can see e.g. "[src] does something!"
// self_message (optional) is what the src mob sees  e.g. "You do something!"
// blind_message (optional) is what blind people will hear e.g. "You hear something!"
/mob/visible_message(message, self_message, blind_message, list/ignored_mobs, chat_message_type, vision_distance = DEFAULT_MESSAGE_RANGE, visible_message_flags = NONE)
	if(!isturf(loc))
		vision_distance = floor(vision_distance / 2)
	. = ..()
	if(!self_message)
		return
	var/block_self_highlight = (visible_message_flags & BLOCK_SELF_HIGHLIGHT_MESSAGE)
	if(visible_message_flags & WITH_EMPHASIS_MESSAGE)
		self_message = apply_message_emphasis(self_message)
	if(visible_message_flags & EMOTE_MESSAGE)
		self_message = span_emote("<b>[declent_ru(NOMINATIVE)]</b> [self_message]") // May make more sense as "You do x"

	if(visible_message_flags & ALWAYS_SHOW_SELF_MESSAGE)
		to_chat(src, self_message, avoid_highlighting = block_self_highlight)
	else
		show_message(self_message, EMOTE_VISIBLE, blind_message, EMOTE_AUDIBLE, avoid_highlighting = block_self_highlight)

// Show a message to all mobs in sight of this atom
// Use for objects performing visible actions
// message is output to anyone who can see, e.g. "The [src] does something!"
// blind_message (optional) is what blind people will hear e.g. "You hear something!"
/atom/proc/visible_message(message, self_message, blind_message, list/ignored_mobs, chat_message_type, vision_distance = DEFAULT_MESSAGE_RANGE, visible_message_flags = NONE)
	var/turf/turf = get_turf(src)
	if(!turf)
		return

	if(!islist(ignored_mobs))
		ignored_mobs = list(ignored_mobs)

	var/list/hearers = get_hearers_in_view(vision_distance, src) //caches the hearers and then removes ignored mobs.
	hearers -= ignored_mobs

	if(self_message)
		hearers -= src

	if(visible_message_flags & WITH_EMPHASIS_MESSAGE)
		message = apply_message_emphasis(message)
	if(visible_message_flags & EMOTE_MESSAGE)
		message = span_emote("<b>[declent_ru(NOMINATIVE)]</b> [message]")

	for(var/mob/mob in hearers)
		if(!mob.client)
			continue

		//This entire if/else chain could be in two lines but isn't for readibilties sake.
		var/msg = message
		var/msg_type = EMOTE_VISIBLE

		if(mob.see_invisible < invisibility)//if src is invisible to M
			msg = blind_message
			msg_type = EMOTE_AUDIBLE
		else if(turf != loc && turf != src) //if src is inside something and not a turf.
			if(mob != loc) // Only give the blind message to hearers that aren't the location
				msg = blind_message
				msg_type = EMOTE_AUDIBLE
		else if(!HAS_TRAIT(mob, TRAIT_HEAR_THROUGH_DARKNESS) && mob.lighting_alpha < LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE && turf.is_softly_lit() && !in_range(turf, mob)) //if it is too dark, unless we're right next to them.
			msg = blind_message
			msg_type = EMOTE_AUDIBLE
		if(!msg)
			continue

		mob.show_message(msg, msg_type, blind_message, EMOTE_AUDIBLE)

// Show a message to all mobs in earshot of this one
// This would be for audible actions by the src mob
// message is the message output to anyone who can hear.
// self_message (optional) is what the src mob hears.
// deaf_message (optional) is what deaf people will see.
// hearing_distance (optional) is the range, how many tiles away the message can be heard.
/mob/audible_message(message, deaf_message, hearing_distance)
	var/range = 7
	if(hearing_distance)
		range = hearing_distance
	var/msg = message
	for(var/mob/M as anything in viewers(range, src))
		M.show_message(msg, EMOTE_AUDIBLE, deaf_message, EMOTE_VISIBLE)

	// based on say code
	var/omsg = replacetext(message, "<b>[DECLENT_RU_CAP(src, NOMINATIVE)]</b> ", "")
	var/list/listening_obj = new
	for(var/atom/movable/A in view(range, src))
		if(ismob(A))
			var/mob/M = A
			for(var/obj/O in M.contents)
				listening_obj |= O
		else if(isobj(A))
			var/obj/O = A
			listening_obj |= O
	for(var/obj/O in listening_obj)
		O.hear_message(src, omsg)

// Show a message to all mobs in earshot of this atom
// Use for objects performing audible actions
// message is the message output to anyone who can hear.
// deaf_message (optional) is what deaf people will see.
// hearing_distance (optional) is the range, how many tiles away the message can be heard.
/atom/proc/audible_message(message, deaf_message, hearing_distance)
	var/range = 7
	if(hearing_distance)
		range = hearing_distance
	for(var/mob/M as anything in viewers(range, src))
		M.show_message(message, EMOTE_AUDIBLE, deaf_message, EMOTE_VISIBLE)

/mob/proc/findname(msg)
	for(var/mob/M in GLOB.mob_list)
		if(M.real_name == text("[]", msg))
			return M
	return 0

/mob/proc/get_visible_mobs()
	var/list/seen_mobs = list()
	var/list/actual_view = client ? view(client) : view(src)
	for(var/mob/M in actual_view)
		seen_mobs += M
	return seen_mobs

/**
 * Called by using Activate Held Object with an empty hand/limb
 *
 * Does nothing by default. The intended use is to allow limbs to call their
 * own attack_self procs. It is up to the individual mob to override this
 * parent and actually use it.
 */
/mob/proc/limb_attack_self()
	return

/**
 * Returns an assoc list which contains the mobs in range and their "visible" name.
 * Mobs out of view but in range will be listed as unknown. Else they will have their visible name
 */
/mob/proc/get_telepathic_targets()
	var/list/validtargets = new /list()
	var/turf/T = get_turf(src)
	var/list/mobs_in_view = get_visible_mobs()

	for(var/mob/living/M in range(14, T))
		if(M?.mind)
			if(M == src)
				continue
			var/mob_name
			if(M in mobs_in_view)
				mob_name = M.name
			else
				mob_name = "Unknown entity"
			var/i = 0
			var/result_name
			do
				result_name = mob_name
				if(i++)
					result_name += " ([i])" // Avoid dupes
			while(validtargets[result_name])
			validtargets[result_name] = M
	return validtargets

/**
 * Reset the attached clients perspective (viewpoint)
 *
 * reset_perspective(null) set eye to common default : mob on turf, loc otherwise
 * reset_perspective(thing) set the eye to the thing (if it's equal to current default reset to mob perspective)
 */
/mob/proc/reset_perspective(atom/new_eye)
	SHOULD_CALL_PARENT(TRUE)
	if(!client)
		return

	if(new_eye)
		if(ismovable(new_eye))
			//Set the new eye unless it's us
			if(new_eye != src)
				client.perspective = EYE_PERSPECTIVE
				client.set_eye(new_eye)
			else
				client.set_eye(client.mob)
				client.perspective = MOB_PERSPECTIVE

		else if(isturf(new_eye))
			//Set to the turf unless it's our current turf
			if(new_eye != loc)
				client.perspective = EYE_PERSPECTIVE
				client.set_eye(new_eye)
			else
				client.set_eye(client.mob)
				client.perspective = MOB_PERSPECTIVE
		else
			return TRUE //no setting eye to stupid things like areas or whatever
	else
		//Reset to common defaults: mob if on turf, otherwise current loc
		if(isturf(loc))
			client.set_eye(client.mob)
			client.perspective = MOB_PERSPECTIVE
		else
			client.perspective = EYE_PERSPECTIVE
			client.set_eye(loc)
	/// Signal sent after the eye has been successfully updated, with the client existing.
	SEND_SIGNAL(src, COMSIG_MOB_RESET_PERSPECTIVE)
	return TRUE

/mob/living/reset_perspective(atom/new_eye)
	. = ..()
	if(!.)
		return
	// Above check means the mob has a client
	update_sight()
	update_fullscreen()
	update_pipe_vision()

/// Proc used to handle the fullscreen overlay updates, realistically meant for the reset_perspective() proc.
/mob/living/proc/update_fullscreen()
	if(client.eye && client.eye != src)
		var/atom/client_eye = client.eye
		client_eye.get_remote_view_fullscreens(src)
	else
		clear_fullscreen("remote_view", 0)

/mob/dead/reset_perspective(atom/new_eye)
	. = ..()
	if(.)
		// Allows sharing HUDs with ghosts
		if(hud_used)
			client.clear_screen()
			hud_used.show_hud(hud_used.hud_version)

/mob/proc/clear_client_in_contents()
	if(!client?.movingmob)
		return
	LAZYREMOVE(client.movingmob.client_mobs_in_contents, src)
	client.movingmob = null

GAME_VERB_CONTEXT(/mob, examinate, "Осмотреть", VERB_NO_DESCRIPTION, VERB_CATEGORY_HIDDEN, /atom)
	VERB_ARG_TYPED(examinify, VERB_ARG_TYPE_MOB | VERB_ARG_TYPE_OBJ | VERB_ARG_TYPE_TURF, VERB_ARG_SOURCE_VIEW, /atom)
	if(!client)
		return

	DEFAULT_QUEUE_OR_CALL_VERB(VERB_CALLBACK(src, PROC_REF(run_examinate), examinify))

/mob/proc/run_examinate(atom/examinify, force_examinate_more = FALSE)
	if(QDELETED(examinify)) // since this can run async we might have had the atom get qdeleted already
		return

	if(isturf(examinify) && !(sight & SEE_TURFS) && !(examinify in view(client ? client.view : world.view, src)))
		// shift-click catcher may issue examinate() calls for out-of-sight turfs
		return

	var/turf/examine_turf = get_turf(examinify)
	if(is_blind()) //blind people see things differently (through touch)
		if(!blind_examine_check(examinify))
			return
	else if(examine_turf && !(examine_turf.luminosity || examine_turf.dynamic_lumcount) && \
		get_dist(src, examine_turf) > 1 && \
		!has_nightvision()) // If you aren't blind, it's in darkness (that you can't see) and farther then next to you
		return

	face_atom(examinify)
	var/result_combined
	if(client)
		LAZYINITLIST(client.recent_examines)
		var/ref_to_atom = examinify.UID()
		var/examine_time = client.recent_examines[ref_to_atom]
		if(force_examinate_more || (examine_time && (world.time - examine_time < EXAMINE_MORE_WINDOW)))
			var/list/result = examinify.examine_more(src)
			if(!length(result))
				result += span_notice("<i>Вы внимательно осматриваете [examinify.declent_ru(ACCUSATIVE)], но не замечаете новых деталей...</i>")
			result_combined = boxed_message(jointext(result, "<br>"))
		else
			client.recent_examines[ref_to_atom] = world.time // set to when we last normal examine'd them
			addtimer(CALLBACK(src, PROC_REF(clear_from_recent_examines), ref_to_atom), RECENT_EXAMINE_MAX_WINDOW)
			handle_eye_contact(examinify)

	if(!result_combined)
		var/list/result = examinify.examine(src)
		var/atom_title = examinify.examine_title(src, thats = TRUE)
		examining(examinify, result)
		SEND_SIGNAL(src, COMSIG_MOB_EXAMINING, examinify, result)
		var/list/more_result = examinify.examine_more(src)
		if(length(more_result))
			result += span_notice("<i>Вы можете <a href='byond://?src=[UID()];run_examinate=[examinify.UID()]'>осмотреть</a> [examinify.declent_ru(ACCUSATIVE)] более тщательно...</i>")
		result_combined = (atom_title ? fieldset_block("[atom_title].", jointext(result, "<br>"), "boxed_message left_align_text") : boxed_message(jointext(result, "<br>")))

	to_chat(src, span_infoplain(result_combined))
	SEND_SIGNAL(src, COMSIG_MOB_EXAMINATE, examinify)

/// Handles adding examine messages for the target that are specific to this mob, e.g. a blood worm examining how much blood a living target has.
/mob/proc/examining(atom/target, list/result)
	SHOULD_NOT_SLEEP(TRUE)
	return

/mob/Topic(href, list/href_list)
	. = ..()
	if(.)
		return
	if(href_list["run_examinate"])
		var/atom/examined_atom = locateUID(href_list["run_examinate"])
		//run_examinate only early returns this check for turfs for some reason.
		if(examined_atom in view(client ? client.view : world.view, src))
			run_examinate(examined_atom, force_examinate_more = TRUE)

/mob/proc/blind_examine_check(atom/examined_thing)
	return TRUE //The non-living will always succeed at this check.

/mob/living/blind_examine_check(atom/examined_thing)
	//need to be next to something and awake
	if(!Adjacent(examined_thing) || incapacitated)
		to_chat(src, span_warning("Здесь что-то есть, но вы не можете это разглядеть!"))
		return FALSE

	//you can examine things you're holding directly, but you can't examine other things if your hands are full
	/// the item in our active hand
	var/obj/item/active_item = get_active_hand()
	var/boosted = FALSE
	if(active_item)
		if(HAS_TRAIT(active_item, TRAIT_BLIND_TOOL)) //TODO: дать трейт трости, реворкнув её TG-лайк (сейчас трейт нигде не используется)
			boosted = TRUE
		else if(active_item != examined_thing)
			examined_thing.balloon_alert(src, "освободите руки, чтобы осмотреть!")
			return FALSE

	//you can only initiate exaimines if you have a hand, it's not disabled, and only as many examines as you have hands
	/// our active hand, to check if it's disabled/detached
	if(get_active_hand() || do_after_count() >= usable_hands)
		examined_thing.balloon_alert(src, "нет свободных рук для осмотра!")
		return FALSE

	//you can only queue up one examine on something at a time
	if(DOING_INTERACTION_WITH_TARGET(src, examined_thing))
		return FALSE

	examined_thing.balloon_alert(src, "попытка нащупать объект...")
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] шар[PLUR_IT_YAT(src)]ся вокруг руками в поисках [examined_thing.declent_ru(GENITIVE)]."))

	/// how long it takes for the blind person to find the thing they're examining
	var/examine_delay_length = rand(1 SECONDS, 2 SECONDS)
	if(boosted)
		examine_delay_length = 0.5 SECONDS
	if(client?.recent_examines && client?.recent_examines[examined_thing.UID()]) //easier to find things we just touched
		examine_delay_length = 0.33 SECONDS
	else if(isobj(examined_thing))
		examine_delay_length *= 1.5
	else if(ismob(examined_thing) && examined_thing != src)
		examine_delay_length *= 2

	if(examine_delay_length > 0 && !do_after(src, examine_delay_length, target = examined_thing))
		balloon_alert(src, "не удалось осмотреть!")
		return FALSE

	return TRUE


/mob/proc/clear_from_recent_examines(ref_to_clear)
	SIGNAL_HANDLER
	if(!client)
		return
	LAZYREMOVE(client.recent_examines, ref_to_clear)

/**
 * handle_eye_contact() is called when we examine() something. If we examine an alive mob with a mind who has examined us in the last 2 seconds within 5 tiles, we make eye contact!
 *
 * Note that if either party has their face obscured, the other won't get the notice about the eye contact
 * Also note that examine_more() doesn't proc this or extend the timer, just because it's simpler this way and doesn't lose much.
 * The nice part about relying on examining is that we don't bother checking visibility, because we already know they were both visible to each other within the last second, and the one who triggers it is currently seeing them
 */
/mob/proc/handle_eye_contact(mob/living/examined_mob)
	return

/mob/living/handle_eye_contact(mob/living/examined_mob)
	if(!istype(examined_mob) || src == examined_mob || examined_mob.stat >= UNCONSCIOUS || !client || is_blind())
		return

	var/imagined_eye_contact = FALSE
	if(!LAZYACCESS(examined_mob.client?.recent_examines, src.UID()))
		return

	if(get_dist(src, examined_mob) > EYE_CONTACT_RANGE)
		return

	// check to see if their face is blocked or, if not, a signal blocks it
	if(examined_mob.can_eye_contact() && SEND_SIGNAL(src, COMSIG_MOB_EYECONTACT, examined_mob, TRUE) != COMSIG_BLOCK_EYECONTACT)
		var/obj/item/clothing/eye_cover = examined_mob.get_item_by_slot(ITEM_SLOT_EYES)
		if(!istype(eye_cover) || (!eye_cover.tint && !eye_cover.flash_protect))
			var/msg = span_smallnotice("Вы встречаетесь взглядом с [examined_mob.declent_ru(INSTRUMENTAL)].")
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), src, msg), 0.3 SECONDS) // so the examine signal has time to fire and this will print after

	if(!(!imagined_eye_contact && can_eye_contact() && !examined_mob.is_blind() && SEND_SIGNAL(examined_mob, COMSIG_MOB_EYECONTACT, src, FALSE) != COMSIG_BLOCK_EYECONTACT))
		return

	var/obj/item/clothing/eye_cover = get_item_by_slot(ITEM_SLOT_EYES)
	if(!istype(eye_cover) || (!eye_cover.tint && !eye_cover.flash_protect))
		var/msg = span_smallnotice("[DECLENT_RU_CAP(src, NOMINATIVE)] встреча[PLUR_ET_YUT(src)]ся с вами взглядом.")
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), examined_mob, msg), 0.3 SECONDS)

/// Checks if we can make eye contact or someone can make eye contact with us
/mob/living/proc/can_eye_contact()
	return TRUE

/mob/living/carbon/can_eye_contact()
	return !(check_obscured_slots() & ITEM_SLOT_EYES)

/mob/proc/mode()
	DEFAULT_QUEUE_OR_CALL_VERB(VERB_CALLBACK(src, PROC_REF(execute_mode)))

///proc version to finish /mob/verb/mode() execution. used in case the proc needs to be queued for the tick after its first called
/mob/proc/execute_mode()

	if(ismecha(loc))
		var/obj/mecha/mecha = loc
		if(src == mecha.occupant)
			var/list/modules = list()
			for(var/key, module in mecha.selected_equipment_in_hands)
				modules += module
			var/obj/item/mecha_parts/mecha_equipment/selected = tgui_input_list(usr, "Выберите модуль", "Выбор модуля", modules)
			if(!selected)
				return
			selected.self_occupant_attack()
		return

	var/obj/item/I = get_active_hand()
	if(I)
		I.attack_self(src)
		update_held_items()
		return

	if(pulling && isliving(src))
		var/mob/living/grabber = src
		if(!isnull(grabber.pull_hand) && grabber.pull_hand != PULL_WITHOUT_HANDS)
			if(grabber.next_move <= world.time && grabber.hand == grabber.pull_hand)
				grabber.grab(pulling)
			return

	limb_attack_self()

/// Cleanup proc that's called when a mob loses a client, either through client destroy or logout
/// Logout happens post client del, so we can't just copypaste this there. This keeps things clean and consistent
/mob/proc/become_uncliented()
	if(!canon_client)
		return

	for(var/datum/callback/callback as anything in persistent_client?.post_logout_callbacks)
		callback.Invoke()

	if(canon_client?.movingmob)
		LAZYREMOVE(canon_client.movingmob.client_mobs_in_contents, src)
		canon_client.movingmob = null

	canon_client = null
	GLOB.left_player_list |= src

GAME_VERB(/mob, memory, "Заметки", VERB_CATEGORY_IC)
	if(mind)
		mind.show_memory(src)
	else
		to_chat(src, "The game appears to have misplaced your mind datum, so we can't show you your notes.")


GAME_VERB(/mob, add_memory, "Добавить заметку", VERB_CATEGORY_IC)
	VERB_ARG(msg, VERB_ARG_TYPE_MESSAGE, VERB_ARG_SOURCE_INPUT)

	msg = copytext(msg, 1, MAX_MESSAGE_LEN)
	msg = sanitize_simple(html_encode(msg), list("\n" = "<br>"))
	msg = sanitize_censored_patterns(msg)

	var/combined = length(memory + msg)
	if(mind && (combined < MAX_PAPER_MESSAGE_LEN))
		mind.store_memory(msg)
	else if(combined >= MAX_PAPER_MESSAGE_LEN)
		to_chat(src, "Your brain can't hold that much information!")
		return
	else
		to_chat(src, "The game appears to have misplaced your mind datum, so we can't show you your notes.")

/mob/proc/store_memory(msg as message, popup, sane = 1)
	msg = copytext(msg, 1, MAX_MESSAGE_LEN)

	if(sane)
		msg = sanitize(msg)

	if(length(memory) == 0)
		memory += msg
	else
		memory += "<br>[msg]"

	if(popup)
		memory()

/mob/proc/update_flavor_text()

	if(usr != src)
		to_chat(usr, "No.")
	var/msg = tgui_input_text(usr, "Set the flavor text in your 'examine' verb. The flavor text should be a physical descriptor of your character at a glance. SFW Drawn Art of your character is acceptable.", "Описание внешности", flavor_text, max_length = MAX_PAPER_MESSAGE_LEN, multiline = TRUE)
	if(isnull(msg))
		return
	if(stat)
		to_chat(usr, span_notice("You have to be conscious to change your flavor text"))
		return
	flavor_text = msg

/mob/proc/print_flavor_text(shrink = TRUE)
	if(flavor_text && flavor_text != "")
		var/msg = replacetext(flavor_text, "\n", " ")
		if(length(msg) <= 60 || !shrink)
			return span_notice("[msg]") // There is already encoded by tgui_input
		else
			return span_notice("[copytext_preserve_html(msg, 1, 57)]... <a href='byond://?src=[UID()];flavor_more=1'>More...</a>")

GAME_VERB(/mob, abandon_mob, "Возродиться", VERB_CATEGORY_OOC)

	if(!GLOB.abandon_allowed)
		to_chat(usr, span_warning("Respawning is disabled."))
		return

	if(stat != DEAD || !SSticker)
		to_chat(usr, span_boldnotice("You must be dead to use this!"))
		return

	if(!(usr in GLOB.respawnable_list))
		to_chat(usr, "You are not dead or you have given up your right to be respawned!")
		return

	var/deathtime = world.time - persistent_client.time_of_death
	if(isobserver(src))
		var/mob/dead/observer/G = src
		if(cannotPossess(G))
			to_chat(usr, span_warning("Upon using the antagHUD you forfeited the ability to join the round."))
			return

	var/deathtimeminutes = round(deathtime / 600)
	var/pluralcheck = "minute"
	if(deathtimeminutes == 0)
		pluralcheck = ""
	else if(deathtimeminutes == 1)
		pluralcheck = " [deathtimeminutes] minute and"
	else if(deathtimeminutes > 1)
		pluralcheck = " [deathtimeminutes] minutes and"
	var/deathtimeseconds = round((deathtime - deathtimeminutes * 600) / 10,1)

	if(deathtimeminutes < GLOB.respawn_delay)
		to_chat(usr, "You have been dead for[pluralcheck] [deathtimeseconds] seconds.")
		to_chat(usr, span_warning("You must wait [CONFIG_GET(number/respawn_delay)] minutes to respawn!"))
		return

	if(alert("Are you sure you want to respawn?", "Are you sure?", "Yes", "No") != "Yes")
		return

	add_game_logs("has respawned.", usr)

	to_chat(usr, span_boldnotice("Make sure to play a different character, and please roleplay correctly!"))

	if(!client)
		add_game_logs("respawn failed due to disconnect.", usr)
		return
	client.screen.Cut()
	client.screen += client.void

	if(!client)
		add_game_logs("respawn failed due to disconnect.", usr)
		return

	usr.remove_from_respawnable_list()
	var/mob/new_player/M = new /mob/new_player()
	if(!client)
		add_game_logs("respawn failed due to disconnect.", usr)
		qdel(M)
		return

	M.possess_by_player(key)
	usr.add_to_respawnable_list()
	return

/mob/proc/is_dead()
	return stat == DEAD

GAME_VERB(/mob, cancel_camera, "Сбросить позицию камеры", VERB_CATEGORY_OOC)

	reset_perspective(null)
	unset_machine()
	if(isliving(src))
		if(src:cameraFollow)
			src:cameraFollow = null

/mob/Topic(href, href_list)
	. = ..()
	if(href_list["mach_close"])
		unset_machine()
		close_window(src, href_list["mach_close"])

	if(href_list["flavor_more"])
		var/datum/browser/popup = new(usr, name, name, 500, 200)
		popup.set_content("<tt>[replacetext(flavor_text, "\n", "<br>")]</tt>")
		popup.open(TRUE)
		onclose(usr, name)
	if(href_list["flavor_change"])
		update_flavor_text()

	if(href_list["scoreboard"])
		var/datum/browser/popup = new(usr, "roundstats", "Round Stats", 700, 900)
		popup.set_content(GLOB.scoreboard)
		popup.open(FALSE)

/mob/mouse_drop_dragged(atom/over_object, mob/living/user, src_location, over_location, params)
	if(user == src || over_object != user || !HAS_TRAIT(user, TRAIT_CAN_STRIP))
		return
	if(!user.can_strip || isliving(user) && user.mob_size <= MOB_SIZE_SMALL)
		return // Stops pAI drones and small mobs (borers, parrots, crabs) from stripping people. --DZD
	if(IsFrozen(src) && !is_admin(user))
		to_chat(user, span_boldnotice("Interacting with admin-frozen players is not permitted."))
		return
	if(isLivingSSD(src) && user.client?.send_ssd_warning(src))
		return

/**
 * Checks whether a mob can perform an action to interact with an object
 *
 * The default behavior checks if the mob is:
 * * Directly adjacent (1-tile radius)
 * * Standing up (not resting)
 * * Allows telekinesis to be used to skip adjacent checks (if they have DNA mutation)
 * *
 * action_bitflags: (see code/__DEFINES/mobs.dm)
 * * NEED_GRAVITY - If gravity must be present to perform action (can't use pens without gravity)
 * * NEED_LITERACY - If reading is required to perform action (can't read a book if you are illiterate)
 * * NEED_LIGHT - If lighting must be present to perform action (can't heal someone in the dark)
 * * NEED_DEXTERITY - If other mobs (monkeys, aliens, etc) can perform action (can't use computers if you are a monkey)
 * * NEED_HANDS - If hands are required to perform action (can't pickup items if you are a cyborg)
 * * FORBID_TELEKINESIS_REACH - If telekinesis is forbidden to perform action from a distance (ex. canisters are blacklisted from telekinesis manipulation)
 * * ALLOW_SILICON_REACH - If silicons are allowed to perform action from a distance (silicons can operate airlocks from far away)
 * * ALLOW_RESTING - If resting on the floor is allowed to perform action ()
 * * ALLOW_VENTCRAWL - Mobs with ventcrawl traits can alt-click this to vent
 * * BYPASS_ADJACENCY - The target does not have to be adjacent
 * * SILENT_ADJACENCY - Adjacency is required but errors are not printed
 * * NOT_INSIDE_TARGET - The target maybe adjacent but the mob should not be inside the target
 * * ALLOW_PAI - Allows pAIs to perform an action
 *
 * silence_adjacency: Sometimes we want to use this proc to check interaction without allowing it to throw errors for base case adjacency
 * Alt click uses this, as otherwise you can detect what is interactable from a distance via the error message
**/
/mob/proc/can_perform_action(atom/target, action_bitflags)
	return

/mob/proc/is_mechanical()
	return mind && (mind.assigned_role == JOB_TITLE_CYBORG || mind.assigned_role == JOB_TITLE_AI)

/mob/proc/is_ready()
	return client && !!mind

/mob/proc/is_in_brig()
	if(!loc || !loc.loc)
		return 0

	// They should be in a cell or the Brig portion of the shuttle.
	var/area/A = loc.loc
	if(!istype(A, /area/station/security/prison))
		if(!istype(A, /area/shuttle/escape) || loc.name != "Brig floor")
			return 0

	// If they still have their ID they're not brigged.
	for(var/obj/item/card/id/card in src)
		return 0
	for(var/obj/item/pda/P in src)
		if(P.id)
			return 0

	return 1

/mob/proc/get_gender()
	return gender

/mob/proc/is_muzzled()
	return 0

/mob/proc/get_status_tab_items()
	SHOULD_CALL_PARENT(TRUE)
	. = list()
	SEND_SIGNAL(src, COMSIG_MOB_GET_STATUS_TAB_ITEMS, .)
	return .

/mob/proc/IsAdvancedToolUser()//This might need a rename but it should replace the can this mob use things check
	return FALSE

/mob/proc/can_use_machinery(obj/machinery/mach)
	return IsAdvancedToolUser()

/mob/proc/swap_hand()
	return

/mob/proc/activate_hand(selhand)
	return

GAME_VERB(/mob/dead/observer, respawn, "Стать животным", VERB_CATEGORY_GHOST)
	if(jobban_isbanned(usr, ROLE_SENTIENT))
		to_chat(usr, span_warning("Вам запрещено играть за разумных животных."))
		return

	if(!SSticker || SSticker.current_state < GAME_STATE_PLAYING)
		to_chat(src, span_warning("Вы не можете возродиться как НИП до начала игры!"))
		return

	if(stat != DEAD && !isobserver(usr))
		to_chat(usr, span_warning("Вы не мертвы или отказались от права на возрождение!"))
		return

	var/list/allowed_creatures = list()
	for(var/mob/living/alive_mob as anything in GLOB.alive_mob_list)
		if(!alive_mob.key && alive_mob.stat != DEAD && safe_respawn(alive_mob, TRUE))
			allowed_creatures[++allowed_creatures.len] = "[alive_mob.name]" + " ([get_area_name(alive_mob, TRUE)])"
			allowed_creatures["[alive_mob.name]" + " ([get_area_name(alive_mob, TRUE)])"] = alive_mob

	allowed_creatures.Insert(1, "Mouse")

	var/mob/living/picked = tgui_input_list(usr, "Пожалуйста, выберите НИП для возрождения", "Возродиться как НИП", allowed_creatures)
	if(!picked)
		return

	if(picked == "Mouse")
		become_mouse()
		return

	var/mob/living/picked_mob = allowed_creatures[picked]
	var/message = picked_mob.get_npc_respawn_message()

	if(QDELETED(picked_mob) || picked_mob.key || picked_mob.stat == DEAD)
		to_chat(usr, span_warning("[capitalize(picked_mob)] больше недоступен для возрождения!"))
		return

	if(isborer(picked_mob))
		var/mob/living/simple_animal/borer/borer = picked_mob
		borer.transfer_personality(usr.client)
		return

	to_chat(usr, span_notice(message))
	usr.remove_from_respawnable_list()
	picked_mob.possess_by_player(key)

/mob/proc/become_mouse()
	var/timedifference = world.time - client.time_joined_as_mouse
	if(client.time_joined_as_mouse && timedifference <= GLOB.mouse_respawn_time * 600)
		var/timedifference_text = time2text(GLOB.mouse_respawn_time * 600 - timedifference,"mm:ss")
		to_chat(src, span_warning("You may only spawn again as a mouse more than [GLOB.mouse_respawn_time] minutes after last spawn. You have [timedifference_text] left."))
		return

	//find a viable mouse candidate
	var/list/found_vents = get_valid_vent_spawns(min_network_size = 0)
	if(length(found_vents))
		remove_from_respawnable_list()
		client.time_joined_as_mouse = world.time
		var/obj/vent_found = pick(found_vents)
		var/choosen_type = prob(90) ? /mob/living/simple_animal/mouse : /mob/living/simple_animal/mouse/rat
		var/mob/living/simple_animal/mouse/host = new choosen_type(vent_found.loc)
		host.possess_by_player(ckey)
		to_chat(host, span_notice("You are now a mouse. Try to avoid interaction with players, and do not give hints away that you are more than a simple rodent."))
	else
		to_chat(src, span_warning("Unable to find any unwelded vents to spawn mice at."))

/mob/proc/assess_threat() //For sec bot threat assessment
	return 5

/mob/proc/get_ghost(even_if_they_cant_reenter = 0)
	if(mind)
		return mind.get_ghost(even_if_they_cant_reenter)

/mob/proc/grab_ghost(force)
	if(mind)
		return mind.grab_ghost(force = force)

/mob/proc/notify_ghost_cloning(message = "Someone is trying to revive you. Re-enter your corpse if you want to be revived!", sound = 'sound/effects/genetics.ogg', atom/source = null, flashwindow = TRUE)
	var/mob/dead/observer/ghost = get_ghost()
	if(ghost)
		if(flashwindow)
			window_flash(ghost.client)
		ghost.notify_cloning(message, sound, source)
		return ghost

/mob/proc/fakevomit(green = 0, no_text = 0) //for aesthetic vomits that need to be instant and do not stun. -Fox
	if(stat==DEAD)
		return
	var/turf/location = loc
	if(issimulatedturf(location))
		if(green)
			if(!no_text)
				visible_message(span_warning("[src.name] вырвало зелёной липкой массой!"),span_warning("Вас вырвало зелёной липкой массой!"))
			location.add_vomit_floor(src, vomit_type = /obj/effect/decal/cleanable/vomit/green)
		else
			if(!no_text)
				visible_message(span_warning("[src.name] наблевал[GEND_A_O_I(src)] на себя!"),span_warning("Вы наблевали на себя!"))
			location.add_vomit_floor(src, vomit_type = /obj/effect/decal/cleanable/vomit/toxic)

/mob/proc/AddSpell(datum/action/cooldown/spell/spell)
	if(!istype(spell))
		return
	LAZYADD(mob_spell_list, spell)
	spell.Grant(src)

/mob/proc/RemoveSpell(datum/action/cooldown/spell/instance_or_path)
	if(!ispath(instance_or_path))
		instance_or_path = instance_or_path.type
	for(var/datum/action/cooldown/spell/spell as anything in mob_spell_list)
		if(spell.type == instance_or_path)
			LAZYREMOVE(mob_spell_list, spell)
			qdel(spell)

//override to avoid rotating pixel_xy on mobs
/mob/shuttleRotate(rotation)
	dir = angle2dir(rotation+dir2angle(dir))

/**
 * Buckle to another mob
 *
 * You can buckle on mobs if you're next to them since most are dense
 *
 * Turns you to face the other mob too
 */
/mob/is_buckle_possible(mob/living/target, force = FALSE, check_loc = TRUE)
	if(target.buckled)
		return FALSE
	return ..()

/**
 * Buckle a living mob to this mob. Also turns you to face the other mob
 *
 * You can buckle on mobs if you're next to them since most are dense
 */
/mob/buckle_mob(mob/living/target, force = FALSE, check_loc = TRUE, buckle_mob_flags= NONE)
	if(target.buckled)
		return FALSE
	return ..()

///Call back post buckle to a mob to offset your visual height
/mob/post_buckle_mob(mob/living/target)
	target.pixel_y += target.get_mob_buckling_height(src)
	if(target.layer < layer)
		target.layer = layer + 0.01

///Call back post unbuckle from a mob, (reset your visual height here)
/mob/post_unbuckle_mob(mob/living/target)
	target.pixel_y -= target.get_mob_buckling_height(src)
	target.layer = initial(target.layer)

///returns the height in pixel the mob should have when buckled to another mob.
/mob/proc/get_mob_buckling_height(mob/seat)
	if(isliving(seat))
		var/mob/living/L = seat
		if(L.mob_size <= MOB_SIZE_SMALL) //being on top of a small mob doesn't put you very high.
			return 0
	return 9

//Can the mob see reagents inside of containers?
/mob/proc/can_see_reagents()
	return FALSE

/mob/proc/can_see_food()
	return FALSE

//Can this mob leave its location without breaking things terrifically?
/mob/proc/can_safely_leave_loc()
	return TRUE // Yes, you can

/mob/proc/IsVocal()
	return TRUE

/mob/proc/cannot_speak_loudly()
	return FALSE

/mob/proc/get_access_locations()
	return list()

//Must return list or IGNORE_ACCESS
/mob/proc/get_access()
	. = list()
	for(var/obj/item/access_location in get_access_locations())
		. |= access_location.GetAccess()

/mob/update_tts_seed(new_tts_seed)
	. = ..()
	if(. && dna)
		dna.tts_seed_dna = new_tts_seed

/*
 * * Creates Log Record for Log Viewer
 * log_type - look __DEFINES/logs.dm (example: ATTACK_LOG, SAY_LOG, MISC_LOGS)
 * what - happened that got logged a mob. Someone screamed or planted an explosion
 * target - who targeted
 * where(optional) - at what placed
 */
/mob/proc/create_log(log_type, what, target = null, turf/where = get_turf(src))
	if(!ckey)
		return
	var/real_ckey = ckey
	if(ckey[1] == "@") // Admin aghosting will do this
		real_ckey = copytext(ckey, 2)
	var/datum/log_record/record = new(log_type, src, what, target, where, world.time)
	GLOB.logging.add_log(real_ckey, record)

/mob/proc/create_attack_log(text, collapse = TRUE)
	LAZYINITLIST(attack_log_old)
	create_log_in_list(attack_log_old, text, collapse, last_log)
	last_log = world.timeofday

/mob/proc/create_debug_log(text, collapse = TRUE)
	LAZYINITLIST(debug_log)
	create_log_in_list(debug_log, text, collapse, world.timeofday)

/proc/create_log_in_list(list/target, text, collapse = TRUE, last_log)//forgive me code gods for this shitcode proc
	//this proc enables lovely stuff like an attack log that looks like this: "[18:20:29-18:20:45]21x John Smith attacked Andrew Jackson with a crowbar."
	//That makes the logs easier to read, but because all of this is stored in strings, weird things have to be used to get it all out.
	var/new_log = "\[[time_stamp()]\] [text]"

	if(length(target))//if there are other logs already present
		var/previous_log = target[length(target)]//get the latest log
		var/last_log_is_range = (copytext(previous_log, 10, 11) == "-") //whether the last log is a time range or not. The "-" will be an indicator that it is.
		var/x_sign_position = findtext(previous_log, "x")

		if(world.timeofday - last_log > 100)//if more than 10 seconds from last log
			collapse = 0//don't collapse anyway

		//the following checks if the last log has the same contents as the new one
		if(last_log_is_range)
			if(!(copytext(previous_log, x_sign_position + 13) == text))//the 13 is there because of span classes; you won't see those normally in-game
				collapse = 0
		else
			if(!(copytext(previous_log, 12) == text))
				collapse = 0

		if(collapse == 1)
			var/rep = 0
			var/old_timestamp = copytext(previous_log, 2, 10)//copy the first time value. This one doesn't move when it's a timespan, so no biggie
			//An attack log entry can either be a time range with multiple occurences of an action or a single one, with just one time stamp
			if(last_log_is_range)

				rep = text2num(copytext(previous_log, 44, x_sign_position))//get whatever number is right before the 'x'

			new_log = "\[[old_timestamp]-[time_stamp()]\]<font color='purple'><b>[rep?rep+1:2]x</b></font> [text]"
			target -= target[length(target)]//remove the last log

	target += new_log

///Can this mob resist (default FALSE)
/mob/proc/can_resist()
	return FALSE		//overridden in living.dm

///Can this mob use strip menu (defaut TRUE)
/mob/proc/can_strip()
	return TRUE

///Spin this mob around it's central axis
/mob/proc/spin(spintime, speed)
	set waitfor = FALSE
	var/our_dir = dir
	if((spintime < 1) || (speed < 1) || !spintime || !speed)
		return

	while(spintime >= speed)
		sleep(speed)
		switch(our_dir)
			if(NORTH)
				our_dir = EAST
			if(SOUTH)
				our_dir = WEST
			if(EAST)
				our_dir = SOUTH
			if(WEST)
				our_dir = NORTH
		setDir(our_dir)
		spintime -= speed

/mob/proc/is_literate()
	return universal_speak

/mob/proc/faction_check_mob(mob/target, exact_match)
	if(exact_match) //if we need an exact match, we need to do some bullfuckery.
		var/list/faction_src = faction.Copy()
		var/list/faction_target = target.faction.Copy()
		var/src_faction = PERSONAL_FACTION(src)
		var/target_faction = PERSONAL_FACTION(target)
		if(!(src_faction in faction_target)) //if they don't have our ref faction, remove it from our factions list.
			faction_src -= src_faction //if we don't do this, we'll never have an exact match.
		if(!(PERSONAL_FACTION(target) in faction_src))
			faction_target -= target_faction //same thing here.
		return faction_check(faction_src, faction_target, TRUE)
	return faction_check(faction, target.faction, FALSE)

/proc/faction_check(list/faction_A, list/faction_B, exact_match)
	var/list/match_list
	if(exact_match)
		match_list = faction_A & faction_B //only items in both lists
		var/length = LAZYLEN(match_list)
		if(length)
			return (length == LAZYLEN(faction_A)) //if they're not the same len(gth) or we don't have a len, then this isn't an exact match.
	else
		match_list = faction_A & faction_B
		return LAZYLEN(match_list)
	return FALSE

/mob/proc/update_sight()
	//SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
	sync_lighting_plane_alpha()

///Update the mouse pointer of the attached client in this mob
/mob/proc/update_mouse_pointer()
	if(!client)
		return

	if(client.mouse_pointer_icon != initial(client.mouse_pointer_icon))//only send changes to the client if theyre needed
		client.mouse_pointer_icon = initial(client.mouse_pointer_icon)

	if(examine_cursor_icon && client.keys_held["Shift"]) //mouse shit is hardcoded, make this non hard-coded once we make mouse modifiers bindable
		client.mouse_pointer_icon = examine_cursor_icon

	if(scope_pointer_icon)
		client.mouse_pointer_icon = scope_pointer_icon

	if(client.mouse_override_icon)
		client.mouse_pointer_icon = client.mouse_override_icon

/mob/proc/set_vision_override(datum/vision_override/O)
	QDEL_NULL(vision_type)
	if(O) //in case of null
		vision_type = new O
		for(var/mob/dead/observer/observe as anything in inventory_observers)
			if(!observe.client)
				observe.handle_when_autoobserve_move()
				LAZYREMOVE(inventory_observers, observe)
				continue
			observe.vision_type = vision_type
	update_sight()

/mob/proc/sync_lighting_plane_alpha()
	if(!hud_used)
		return
	for(var/atom/movable/screen/plane_master/rendering_plate/lighting/light_plane as anything in hud_used.get_true_plane_masters(RENDER_PLANE_LIGHTING))
		light_plane.set_alpha(lighting_alpha)

	sync_nightvision_screen() //Sync up the overlay used for nightvision to the amount of see_in_dark a mob has. This needs to be called everywhere sync_lighting_plane_alpha() is.

/mob/proc/sync_nightvision_screen()
	var/atom/movable/screen/fullscreen/see_through_darkness/S = screens["see_through_darkness"]
	if(S)
		var/suffix = ""
		var/nighvision_coeff = nightvision
		switch(nighvision_coeff)
			if(3 to 8)
				suffix = "_[nighvision_coeff]"
			if(8 to INFINITY)
				suffix = "_8"

		S.icon_state = "[initial(S.icon_state)][suffix]"

///Adjust the nutrition of a mob
/mob/proc/adjust_nutrition(change, forced)
	nutrition = max(0, nutrition + change)

///Force set the mob nutrition
/mob/proc/set_nutrition(change, forced)
	nutrition = max(0, change)

///Makes a call in the context of a different usr. Use sparingly
/world/proc/invoke_callback_with_usr(mob/user_mob, datum/callback/invoked_callback, ...)
	var/temp = usr
	usr = user_mob
	if(length(args) > 2)
		. = invoked_callback.Invoke(arglist(args.Copy(3)))
	else
		. = invoked_callback.Invoke()
	usr = temp

GLOBAL_LIST_INIT(holy_areas, typecacheof(list(
	/area/station/service/chapel,
	/area/station/maintenance/chapel
)))

/mob/proc/holy_check()
	if(!is_type_in_typecache(get_area(src), GLOB.holy_areas))
		return FALSE

	if(!mind)
		return FALSE

	//Allows cult to bypass holy areas once they summon
	var/datum/game_mode/gamemode = SSticker.mode
	if(iscultist(src) && gamemode.cult_objs.cult_status == NARSIE_HAS_RISEN)
		return FALSE

	//Execption for Holy Constructs
	if(isconstruct(src) && !iscultist(src))
		return FALSE

	to_chat(src, span_warning("Your powers are useless on this holy ground."))
	return TRUE

/mob/proc/reset_visibility()
	invisibility = initial(invisibility)
	alpha = initial(alpha)
	add_to_all_human_data_huds()

/mob/proc/make_invisible()
	invisibility = INVISIBILITY_LEVEL_TWO
	alpha = 128
	remove_from_all_data_huds()

/mob/proc/set_stat(new_stat)
	if(new_stat == stat)
		return
	. = stat
	stat = new_stat
	SEND_SIGNAL(src, COMSIG_MOB_STATCHANGE, new_stat, .)
	if(.)
		set_typing_indicator(FALSE)

/**
 * Called when this mob slips over, override as needed
 *
 * weaken_amount - time (in deciseconds) the slip leaves them on the ground
 * slipped_on - optional, what'd we slip on? if not set, we assume they just fell over
 * lube - bitflag of "lube flags", see [mobs.dm] for more information
 * tilesSlipped - how many tiles will we slip through.
 */
/mob/proc/slip(weaken_amount, obj/slipped_on, lube_flags, tilesSlipped)
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_MOB_SLIPPED, weaken_amount, slipped_on, lube_flags, tilesSlipped)

/mob/proc/IsLying()
	return FALSE

///Ignores specific action slowdowns. Accepts a list of slowdowns.
/mob/proc/add_actionspeed_mod_immunities(source, slowdown_type, update = TRUE)
	if(islist(slowdown_type))
		for(var/listed_type in slowdown_type)
			if(ispath(listed_type))
				listed_type = "[listed_type]" //Path2String
			LAZYADDASSOCLIST(actionspeed_mod_immunities, listed_type, source)
	else
		if(ispath(slowdown_type))
			slowdown_type = "[slowdown_type]" //Path2String
		LAZYADDASSOCLIST(actionspeed_mod_immunities, slowdown_type, source)
	if(update)
		update_actionspeed()

///Unignores specific action slowdowns. Accepts a list of slowdowns.
/mob/proc/remove_actionspeed_mod_immunities(source, slowdown_type, update = TRUE)
	if(islist(slowdown_type))
		for(var/listed_type in slowdown_type)
			if(ispath(listed_type))
				listed_type = "[listed_type]" //Path2String
			LAZYREMOVEASSOC(actionspeed_mod_immunities, listed_type, source)
	else
		if(ispath(slowdown_type))
			slowdown_type = "[slowdown_type]" //Path2String
		LAZYREMOVEASSOC(actionspeed_mod_immunities, slowdown_type, source)
	if(update)
		update_actionspeed()

/mob/proc/update_z(new_z) // 1+ to register, null to unregister
	if(registered_z == new_z)
		return
	if(registered_z)
		SSmobs.clients_by_zlevel[registered_z] -= src
	if(isnull(client))
		registered_z = null
		return
	if(!new_z)
		registered_z = new_z
		return
	//Figure out how many clients were here before
	var/oldlen = SSmobs.clients_by_zlevel[new_z].len
	SSmobs.clients_by_zlevel[new_z] += src
	for(var/index in length(SSidlenpcpool.idle_mobs_by_zlevel[new_z]) to 1 step -1) //Backwards loop because we're removing (guarantees optimal rather than worst-case performance), it's fine to use .len here but doesn't compile on 511
		var/mob/living/simple_animal/animal = SSidlenpcpool.idle_mobs_by_zlevel[new_z][index]
		if(animal)
			if(!oldlen)
				//Start AI idle if nobody else was on this z level before (mobs will switch off when this is the case)
				animal.toggle_ai(AI_IDLE)
			//If they are also within a close distance ask the AI if it wants to wake up
			if(get_dist(get_turf(src), get_turf(animal)) < MAX_SIMPLEMOB_WAKEUP_RANGE)
				animal.consider_wakeup() // Ask the mob if it wants to turn on it's AI
		//They should clean up in destroy, but often don't so we get them here
		else
			SSidlenpcpool.idle_mobs_by_zlevel[new_z] -= animal
	registered_z = new_z

/mob/proc/track_z()
	if(client || registered_z) // This is a temporary error tracker to make sure we've caught everything
		var/turf/T = get_turf(src)
		if(client && registered_z != T.z)
			message_admins("[src] [ADMIN_FLW(src, "FLW")] has somehow ended up in Z-level [T.z] despite being registered in Z-level [registered_z]. If you could ask them how that happened and notify the coders, it would be appreciated.")
			add_misc_logs(src, "Z-TRACKING: [src] has somehow ended up in Z-level [T.z] despite being registered in Z-level [registered_z].")
			update_z(T.z)
		else if(!client && registered_z)
			add_misc_logs(src, "Z-TRACKING: [src] of type [src.type] has a Z-registration despite not having a client.")
			update_z(null)

/// Assigns a (c)key to this mob.
/mob/proc/possess_by_player(ckey)
	SHOULD_NOT_OVERRIDE(TRUE)
	if(isnull(ckey))
		return

	if(!istext(ckey))
		CRASH("Tried to assign a mob a non-text ckey, wtf?!")

	src.ckey = ckey(ckey)

/**
 * set every hud image in the given category active so other people with the given hud can see it.
 * Arguments:
 * * hud_category - the index in our active_hud_list corresponding to an image now being shown.
 * * update_huds - if FALSE we will just put the hud_category into active_hud_list without actually updating the atom_hud datums subscribed to it
 * * exclusive_hud - if given a reference to an atom_hud, will just update that hud instead of all global ones attached to that category.
 * This is because some atom_hud subtypes arent supposed to work via global categories, updating normally would affect all of these which we dont want.
 */
/atom/proc/set_hud_image_active(hud_category, update_huds = TRUE, datum/atom_hud/exclusive_hud)
	if(!istext(hud_category) || !hud_list?[hud_category] || active_hud_list?[hud_category])
		return FALSE

	LAZYSET(active_hud_list, hud_category, hud_list[hud_category])

	if(!update_huds)
		return TRUE

	if(exclusive_hud)
		exclusive_hud.add_single_hud_category_on_atom(src, hud_category)
	else
		for(var/datum/atom_hud/hud_to_update as anything in GLOB.huds_by_category[hud_category])
			hud_to_update.add_single_hud_category_on_atom(src, hud_category)

	return TRUE

/// Sets every hud image in the given category inactive so no one can see it
/atom/proc/set_hud_image_inactive(hud_category, update_huds = TRUE, datum/atom_hud/exclusive_hud)
	if(!istext(hud_category))
		return FALSE

	if(!update_huds)
		LAZYREMOVE(active_hud_list, hud_category)
		return TRUE

	if(exclusive_hud)
		exclusive_hud.remove_single_hud_category_on_atom(src, hud_category)
	else
		for(var/datum/atom_hud/hud_to_update as anything in GLOB.huds_by_category[hud_category])
			hud_to_update.remove_single_hud_category_on_atom(src, hud_category)

	LAZYREMOVE(active_hud_list, hud_category)

	return TRUE

/mob/compressor_grind()
	gib()

/**
 * Checks to see if the mob can cast normal magic spells.
 *
 * args:
 * * magic_flags (optional) A bitfield with the type of magic being cast (see flags at: /datum/component/anti_magic)
**/
/mob/proc/can_cast_magic(magic_flags = MAGIC_RESISTANCE)
	if(magic_flags == NONE) // magic with the NONE flag can always be cast
		return TRUE

	var/restrict_magic_flags = SEND_SIGNAL(src, COMSIG_MOB_RESTRICT_MAGIC, magic_flags)
	return restrict_magic_flags == NONE

/**
 * Checks to see if the mob can block magic
 *
 * args:
 * * casted_magic_flags (optional) A bitfield with the types of magic resistance being checked (see flags at: /datum/component/anti_magic)
 * * charge_cost (optional) The cost of charge to block a spell that will be subtracted from the protection used
**/
/mob/proc/can_block_magic(casted_magic_flags = MAGIC_RESISTANCE, charge_cost = 1, list/antimagic_sources = null)
	if(casted_magic_flags == NONE) // magic with the NONE flag is immune to blocking
		return FALSE

	// A list of all things which are providing anti-magic to us
	if(!antimagic_sources)
		antimagic_sources = list()
	var/is_magic_blocked = FALSE

	if(SEND_SIGNAL(src, COMSIG_MOB_RECEIVE_MAGIC, casted_magic_flags, charge_cost, antimagic_sources) & COMPONENT_BLOCK_MAGIC)
		is_magic_blocked = TRUE
	if(HAS_TRAIT(src, TRAIT_ANTIMAGIC))
		is_magic_blocked = TRUE
	if((casted_magic_flags & MAGIC_RESISTANCE_HOLY) && HAS_MIND_TRAIT(src, TRAIT_HOLY))
		is_magic_blocked = TRUE

	if(is_magic_blocked && charge_cost > 0 && !HAS_TRAIT(src, TRAIT_RECENTLY_BLOCKED_MAGIC))
		on_block_magic_effects(casted_magic_flags, antimagic_sources)

	return is_magic_blocked

/// Blocks magic and returns one source of anti-magic that blocked it.
/// Returns the mob itself when the protection comes from an anti-magic trait.
/// Returns FALSE if the magic was not blocked.
/mob/proc/can_block_magic_and_get_source(casted_magic_flags = MAGIC_RESISTANCE, charge_cost = 1)
	var/list/antimagic_sources = list()
	if(!can_block_magic(casted_magic_flags, charge_cost, antimagic_sources))
		return FALSE
	return length(antimagic_sources) ? pick(antimagic_sources) : src

/// Called whenever a magic effect with a charge cost is blocked and we haven't recently blocked magic.
/mob/proc/on_block_magic_effects(magic_flags, list/antimagic_sources)
	return

/mob/living/on_block_magic_effects(magic_flags, list/antimagic_sources)
	ADD_TRAIT(src, TRAIT_RECENTLY_BLOCKED_MAGIC, MAGIC_TRAIT)
	addtimer(TRAIT_CALLBACK_REMOVE(src, TRAIT_RECENTLY_BLOCKED_MAGIC, MAGIC_TRAIT), 6 SECONDS)

	var/mutable_appearance/antimagic_effect
	var/antimagic_color
	var/atom/antimagic_source = length(antimagic_sources) ? pick(antimagic_sources) : src

	if(magic_flags & MAGIC_RESISTANCE)
		visible_message(
			span_warning("[src] pulses red as [ismob(antimagic_source) ? p_they() : antimagic_source] absorbs magic energy!"),
			span_userdanger("An intense magical aura pulses around [ismob(antimagic_source) ? "you" : antimagic_source] as it dissipates into the air!"),
		)
		antimagic_effect = mutable_appearance('icons/effects/effects.dmi', "shield-red", MOB_SHIELD_LAYER)
		antimagic_color = LIGHT_COLOR_BLOOD_MAGIC
		playsound(src, 'sound/effects/magic_block.ogg', 50, TRUE)

	else if(magic_flags & MAGIC_RESISTANCE_HOLY)
		visible_message(
			span_warning("[src] starts to glow as [ismob(antimagic_source) ? p_they() : antimagic_source] emits a halo of light!"),
			span_userdanger("A feeling of warmth washes over [ismob(antimagic_source) ? "you" : antimagic_source] as rays of light surround your body and protect you!"),
		)
		antimagic_effect = mutable_appearance('icons/effects/genetics.dmi', "servitude", -MUTATIONS_LAYER)
		antimagic_color = LIGHT_COLOR_HOLY_MAGIC
		playsound(src, 'sound/effects/magic_block_holy.ogg', 50, TRUE)

	else if(magic_flags & MAGIC_RESISTANCE_MIND)
		visible_message(
			span_warning("[src] forehead shines as [ismob(antimagic_source) ? p_they() : antimagic_source] repulses magic from their mind!"),
			span_userdanger("A feeling of cold splashes on [ismob(antimagic_source) ? "you" : antimagic_source] as your forehead reflects magic usering your mind!"),
		)
		antimagic_effect = mutable_appearance('icons/effects/genetics.dmi', "telekinesishead_s", MOB_SHIELD_LAYER)
		antimagic_color = LIGHT_COLOR_DARK_BLUE
		playsound(src, 'sound/effects/magic_block_mind.ogg', 50, TRUE)

	mob_light(range = 2, power = 2, color = antimagic_color, duration = 5 SECONDS)
	add_overlay(antimagic_effect)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, cut_overlay), antimagic_effect), 5 SECONDS)

/**
 * Checks if there is enough light where the mob is located
 *
 * Args:
 *  light_amount (optional) - A decimal amount between 1.0 through 0.0 (default is 0.2)
 */
/mob/proc/has_light_nearby(light_amount = LIGHTING_TILE_IS_DARK)
	var/turf/mob_location = get_turf(src)
	var/area/mob_area = get_area(src)

	if(mob_location.get_lumcount() > light_amount)
		return TRUE
	else if(!mob_area.static_lighting)
		return TRUE

	return FALSE

/**
 * Helpful for when a players uplink window gets glitched to above their screen.
 * preventing them from moving the UPLINK window.
 */
GAME_VERB(/mob, reset_ui_positions_for_mob, "Reset UI Positions", VERB_CATEGORY_SPECIALVERBS)
	SStgui.reset_ui_position(src)

/mob/proc/add_to_respawnable_list()
	GLOB.respawnable_list |= src
	RegisterSignal(src, COMSIG_QDELETING, PROC_REF(remove_from_respawnable_list))

/mob/proc/remove_from_respawnable_list()
	GLOB.respawnable_list -= src
	UnregisterSignal(src, COMSIG_QDELETING)

/mob/key_down(key, client/client, full_key)
	..()
	SEND_SIGNAL(src, COMSIG_MOB_KEYDOWN, key, client, full_key)

/// Called whenever anything that modifes incapacitated is ran, updates it and sends a signal if it changes
/// Returns TRUE if anything changed, FALSE otherwise
/mob/proc/update_incapacitated()
	SIGNAL_HANDLER
	var/old_incap = incapacitated
	incapacitated = build_incapacitated()
	if(old_incap == incapacitated)
		return FALSE

	SEND_SIGNAL(src, COMSIG_MOB_INCAPACITATE_CHANGED, old_incap, incapacitated)
	return TRUE

/// Returns an updated incapacitated bitflag. If a flag is set it means we're incapacitated in that case
/mob/proc/build_incapacitated()
	return NONE

/**
 * Proc that returns TRUE if the mob can write using the writing_instrument, FALSE otherwise.
 *
 * This proc a side effect, outputting a message to the mob's chat with a reason if it returns FALSE.
 * Unless silent_if_not_writing_tool is TRUE. In that case it'll be silent if it isn't a writing implement/tool/instrument w/e.
 */
/mob/proc/can_write(obj/item/writing_instrument, silent_if_not_writing_tool = FALSE)
	if(!writing_instrument)
		return FALSE

	if(!IS_WRITING_UTENSIL(writing_instrument))
		if(!silent_if_not_writing_tool)
			to_chat(src, span_warning("You can't write with \the [writing_instrument]!"))
		return FALSE

	if(!is_literate())
		to_chat(src, span_warning("You try to write, but don't know how to spell anything!"))
		return FALSE

	if(!has_light_nearby() && !has_nightvision())
		to_chat(src, span_warning("It's too dark in here to write anything!"))
		return FALSE

	if(has_gravity())
		return TRUE

	var/obj/item/pen/pen = writing_instrument

	if(istype(pen) && pen.requires_gravity)
		to_chat(src, span_warning("You try to write, but \the [writing_instrument] doesn't work in zero gravity!"))
		return FALSE

	return TRUE

/// Can this mob read
/mob/proc/can_read(atom/viewed_atom, reading_check_flags = (READING_CHECK_LITERACY|READING_CHECK_LIGHT), silent = FALSE)
	if((reading_check_flags & READING_CHECK_LITERACY) && !is_literate())
		if(!silent)
			to_chat(src, span_warning("Вы пытаетесь прочитать [declent_ru(viewed_atom, ACCUSATIVE)], но не можете понять ни слова."))
		return FALSE

	if((reading_check_flags & READING_CHECK_LIGHT) && !has_light_nearby() && !has_nightvision())
		if(!silent)
			to_chat(src, span_warning("Здесь слишком темно, чтобы читать!"))
		return FALSE

	return TRUE
