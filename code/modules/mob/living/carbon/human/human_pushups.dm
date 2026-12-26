#define PUSHUP_HANDS_DURATION_BASE 4
#define PUSHUP_HANDS_DURATION_PER_STRENGTH 0.25
#define PUSHUP_KNEES_DURATION_BASE 4
#define PUSHUP_KNEES_DURATION_PER_STRENGTH 0.1
#define PUSHUP_HANDS_STAMINA_BASE 15.5
#define PUSHUP_HANDS_STAMINA_PER_STRENGTH 1.5
#define PUSHUP_KNEES_STAMINA_BASE 10
#define PUSHUP_KNEES_STAMINA_PER_STRENGTH 1.5
#define PUSHUP_HANDS_STRENGTH_BASE 1
#define PUSHUP_HANDS_STRENGTH_PER_STRENGTH 0.33
#define PUSHUP_KNEES_STRENGTH_BASE 0.5
#define PUSHUP_KNEES_STRENGTH_PER_STRENGTH 0.25
#define PUSHUP_MIN_NUTRITION_COST 10
#define PUSHUP_NUTRITION_PER_STRENGTH 25
#define PUSHUP_ANIMATION_AMPLITUDE 7
#define PUSHUP_ANIMATION_TAG "pushup_animation"

/datum/emote/living/carbon/human/pushups
	name = "Отжиматься на руках"
	key = "pushups"
	/// Which pushup variation this emote starts.
	var/pushup_type = PUSHUP_TYPE_HANDS

/datum/emote/living/carbon/human/pushups/knees
	name = "Отжиматься с опорой на колени"
	key = "knee_pushups"
	pushup_type = PUSHUP_TYPE_KNEES

/datum/emote/living/carbon/human/pushups/run_emote(mob/living/carbon/human/user, params, type_override, intentional)
	if(!intentional)
		return TRUE
	if(!user.can_do_pushups(pushup_type))
		return TRUE
	INVOKE_ASYNC(user, TYPE_PROC_REF(/mob/living/carbon/human, start_pushups), pushup_type)
	return TRUE

/mob/living/carbon/human/proc/get_pushup_duration(pushup_type, strength_level = null)
	if(isnull(strength_level))
		strength_level = get_strength_level_number()
	switch(pushup_type)
		if(PUSHUP_TYPE_HANDS)
			return round(max(0, PUSHUP_HANDS_DURATION_BASE - PUSHUP_HANDS_DURATION_PER_STRENGTH * strength_level) SECONDS)
		if(PUSHUP_TYPE_KNEES)
			return round(max(0, PUSHUP_KNEES_DURATION_BASE - PUSHUP_KNEES_DURATION_PER_STRENGTH * strength_level) SECONDS)
	CRASH("Unknown pushup type: [pushup_type]")

/mob/living/carbon/human/proc/get_pushup_stamina_cost(pushup_type, strength_level = null)
	if(isnull(strength_level))
		strength_level = get_strength_level_number()
	switch(pushup_type)
		if(PUSHUP_TYPE_HANDS)
			return max(0, PUSHUP_HANDS_STAMINA_BASE - PUSHUP_HANDS_STAMINA_PER_STRENGTH * strength_level)
		if(PUSHUP_TYPE_KNEES)
			return max(0, PUSHUP_KNEES_STAMINA_BASE - PUSHUP_KNEES_STAMINA_PER_STRENGTH * strength_level)
	CRASH("Unknown pushup type: [pushup_type]")

/mob/living/carbon/human/proc/get_pushup_strength_gain(pushup_type, strength_level = null)
	if(isnull(strength_level))
		strength_level = get_strength_level_number()
	switch(pushup_type)
		if(PUSHUP_TYPE_HANDS)
			return max(0, PUSHUP_HANDS_STRENGTH_BASE - PUSHUP_HANDS_STRENGTH_PER_STRENGTH * strength_level)
		if(PUSHUP_TYPE_KNEES)
			return max(0, PUSHUP_KNEES_STRENGTH_BASE - PUSHUP_KNEES_STRENGTH_PER_STRENGTH * strength_level)
	CRASH("Unknown pushup type: [pushup_type]")

/mob/living/carbon/human/proc/get_pushup_nutrition_cost(pushup_type, strength_level = null)
	var/gain = get_pushup_strength_gain(pushup_type, strength_level)
	return max(PUSHUP_MIN_NUTRITION_COST, gain * PUSHUP_NUTRITION_PER_STRENGTH)

/mob/living/carbon/human/proc/can_gain_pushup_strength()
	var/datum/component/muscles/muscles = GetComponent(/datum/component/muscles)
	if(!muscles)
		return FALSE
	return muscles.can_become_stronger

/mob/living/carbon/human/proc/has_healthy_pushup_limb_pair(first_zone, second_zone)
	var/obj/item/organ/external/first_limb = bodyparts_by_name[first_zone]
	if(!first_limb || first_limb.has_fracture_or_splint())
		return FALSE
	var/obj/item/organ/external/second_limb = bodyparts_by_name[second_zone]
	return second_limb && !second_limb.has_fracture_or_splint()

/mob/living/carbon/human/proc/has_pushup_limbs(pushup_type)
	switch(pushup_type)
		if(PUSHUP_TYPE_HANDS)
			return has_healthy_pushup_limb_pair(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
		if(PUSHUP_TYPE_KNEES)
			return has_healthy_pushup_limb_pair(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM) && has_healthy_pushup_limb_pair(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	CRASH("Unknown pushup type: [pushup_type]")

/mob/living/carbon/human/proc/is_pushup_animation_blocked()
	return (movement_type & (FLOATING | FLYING)) || HAS_TRAIT(src, TRAIT_MOVE_FLOATING) || HAS_TRAIT(src, TRAIT_MOVE_FLYING)

/mob/living/carbon/human/proc/get_pushup_block_reason(pushup_type, check_interaction = FALSE)
	if(stat != CONSCIOUS || HAS_TRAIT(src, TRAIT_INCAPACITATED))
		return "Вы не можете отжиматься в таком состоянии!"
	if(!IS_HORIZONTAL(src))
		return "Для отжиманий нужно лежать!"
	if(HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		return "Вы не можете использовать руки!"
	if(!can_gain_pushup_strength())
		return "Вы не можете стать сильнее!"
	if(!has_pushup_limbs(pushup_type))
		return "Вы не можете отжиматься с повреждёнными конечностями!"
	if(check_interaction && DOING_INTERACTION(src, DOAFTER_SOURCE_PUSHUPS))
		return "Вы уже отжимаетесь!"
	return null

/mob/living/carbon/human/proc/can_do_pushups(pushup_type)
	if(QDELETED(src))
		return FALSE
	var/block_reason = get_pushup_block_reason(pushup_type, TRUE)
	if(block_reason)
		to_chat(src, span_warning(block_reason))
		return FALSE
	return TRUE

/mob/living/carbon/human/proc/can_continue_pushups(pushup_type)
	if(QDELETED(src))
		return FALSE
	return !get_pushup_block_reason(pushup_type)

/mob/living/carbon/human/proc/play_pushup_animation(duration)
	if(is_pushup_animation_blocked())
		stop_pushup_animation()
		return
	if(duration <= 0)
		return
	var/up_time = duration / 2
	var/down_time = duration - up_time
	animate(src, pixel_z = PUSHUP_ANIMATION_AMPLITUDE, time = up_time, flags = ANIMATION_RELATIVE, tag = PUSHUP_ANIMATION_TAG)
	animate(pixel_z = -PUSHUP_ANIMATION_AMPLITUDE, time = down_time, flags = ANIMATION_RELATIVE)
	pushup_animation_active = TRUE

/mob/living/carbon/human/proc/stop_pushup_animation()
	if(!pushup_animation_active)
		return
	pushup_animation_active = FALSE
	if(QDELETED(src))
		return
	animate(src, tag = PUSHUP_ANIMATION_TAG)

/// Locks the human's facing direction and lying angle to face down for pushups.
/mob/living/carbon/human/proc/begin_pushup_direction_lock()
	if(pushup_direction_locked || QDELETED(src))
		return FALSE
	pushup_restore_forced_look = forced_look
	if(pushup_restore_forced_look)
		clear_forced_look(TRUE)
	var/locked_lying = lying_angle == LYING_ANGLE_WEST ? LYING_ANGLE_WEST : LYING_ANGLE_EAST
	set_lying_angle(locked_lying)
	setDir(locked_lying == LYING_ANGLE_WEST ? WEST : EAST)
	pushup_direction_locked = TRUE
	RegisterSignal(src, COMSIG_ATOM_PRE_DIR_CHANGE, PROC_REF(on_pushup_pre_dir_change))
	return TRUE

/mob/living/carbon/human/proc/on_pushup_pre_dir_change(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	if(new_dir != dir)
		return COMPONENT_ATOM_BLOCK_DIR_CHANGE
	return NONE

/// Ends the pushup direction lock
/mob/living/carbon/human/proc/end_pushup_direction_lock()
	if(!pushup_direction_locked)
		return
	UnregisterSignal(src, COMSIG_ATOM_PRE_DIR_CHANGE)
	pushup_direction_locked = FALSE
	if(QDELETED(src))
		pushup_restore_forced_look = null
		return
	if(pushup_restore_forced_look)
		if(isnum(pushup_restore_forced_look))
			apply_pushup_forced_look(pushup_restore_forced_look)
		else
			var/atom/look_at = locateUID(pushup_restore_forced_look)
			if(istype(look_at))
				apply_pushup_forced_look(pushup_restore_forced_look)
	pushup_restore_forced_look = null

/mob/living/carbon/human/proc/apply_pushup_forced_look(forced_look_value)
	forced_look = forced_look_value
	setDir()
	add_movespeed_modifier(/datum/movespeed_modifier/forced_look)
	throw_alert(ALERT_DIRECTION_LOCK, /atom/movable/screen/alert/direction_lock)

/mob/living/carbon/human/set_lying_angle(new_lying)
	if(pushup_direction_locked && IS_HORIZONTAL(src))
		return
	return ..()

/mob/living/carbon/human/set_forced_look(atom/tartget, track = FALSE)
	if(pushup_direction_locked)
		return
	return ..()

/mob/living/carbon/human/proc/start_pushups(pushup_type)
	if(!can_continue_pushups(pushup_type))
		return
	if(DOING_INTERACTION(src, DOAFTER_SOURCE_PUSHUPS))
		return
	if(!begin_pushup_direction_lock())
		return
	var/pushups_done = 0
	while(can_continue_pushups(pushup_type))
		var/strength_level = get_strength_level_number()
		var/duration = get_pushup_duration(pushup_type, strength_level)
		var/gain = get_pushup_strength_gain(pushup_type, strength_level)
		var/stamina = get_pushup_stamina_cost(pushup_type, strength_level)
		var/nutrition = get_pushup_nutrition_cost(pushup_type, strength_level)
		play_pushup_animation(duration)
		if(!do_after(src, duration, src, timed_action_flags = DA_IGNORE_LYING | DA_IGNORE_SLOWDOWNS, extra_checks = CALLBACK(src, TYPE_PROC_REF(/mob/living/carbon/human, can_continue_pushups), pushup_type), interaction_key = DOAFTER_SOURCE_PUSHUPS, max_interact_count = 1, cog_icon = null))
			stop_pushup_animation()
			break
		stop_pushup_animation()
		if(!can_continue_pushups(pushup_type))
			break
		if(!SEND_SIGNAL(src, COMSIG_MOB_EXERCISED, gain, stamina, nutrition))
			break
		pushups_done++
		visible_message(
			span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] отжал[GEND_SYA_AS_OS_IS(src)] [pushups_done] раз[DECL_0_A_0(pushups_done)]."),
			span_notice("Вы отжались [pushups_done] раз[DECL_0_A_0(pushups_done)]."),
		)
		apply_status_effect(STATUS_EFFECT_EXERCISED)
	end_pushup_direction_lock()

#undef PUSHUP_HANDS_DURATION_BASE
#undef PUSHUP_HANDS_DURATION_PER_STRENGTH
#undef PUSHUP_KNEES_DURATION_BASE
#undef PUSHUP_KNEES_DURATION_PER_STRENGTH
#undef PUSHUP_HANDS_STAMINA_BASE
#undef PUSHUP_HANDS_STAMINA_PER_STRENGTH
#undef PUSHUP_KNEES_STAMINA_BASE
#undef PUSHUP_KNEES_STAMINA_PER_STRENGTH
#undef PUSHUP_HANDS_STRENGTH_BASE
#undef PUSHUP_HANDS_STRENGTH_PER_STRENGTH
#undef PUSHUP_KNEES_STRENGTH_BASE
#undef PUSHUP_KNEES_STRENGTH_PER_STRENGTH
#undef PUSHUP_MIN_NUTRITION_COST
#undef PUSHUP_NUTRITION_PER_STRENGTH
#undef PUSHUP_ANIMATION_AMPLITUDE
#undef PUSHUP_ANIMATION_TAG
