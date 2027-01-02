// Sprites by Ollanius, edited and animated by FreeStylaLT. CC-BY-SA 3.0
// From Rotwood-Vale/Ratwood-2.0 icons/mob/overhead_effects.dmi:
// https://github.com/Rotwood-Vale/Ratwood-2.0/pull/1820

#define HAND_GESTURE_RECOVERY (1.5 SECONDS)
#define HAND_GESTURE_OFFSET 20
#define HAND_GESTURE_DURATION (2.5 SECONDS)

/mob/living/carbon
	COOLDOWN_DECLARE(hand_gesture_cooldown)

/mob/living/carbon/ranged_secondary_attack(atom/target, list/modifiers)
	if(..())
		return TRUE
	if(iscarbon(target))
		return perform_hand_gesture(target)

/// Checks whether src can show a hand gesture to target.
/mob/living/carbon/proc/can_perform_hand_gesture(mob/living/carbon/target)
	if(stat == DEAD || incapacitated || !client || !COOLDOWN_FINISHED(src, hand_gesture_cooldown))
		return FALSE
	if(!real_human_being() || !can_unarmed_attack() || get_active_hand() || !has_active_hand() || target.stat == DEAD || !isturf(loc))
		return FALSE
	return TRUE

/// Performs the gesture for current intent and start cooldowns.
/mob/living/carbon/proc/perform_hand_gesture(mob/living/carbon/target)
	if(!can_perform_hand_gesture(target))
		return FALSE

	var/gesture_state
	var/message

	switch(a_intent)
		if(INTENT_HELP)
			gesture_state = "wavefriendly"
			message = "маш[PLUR_ET_UT(src)] [target.declent_ru(DATIVE)]."

		if(INTENT_DISARM)
			gesture_state = "dismiss"
			message = "прогоня[PLUR_ET_YUT(src)] [target.declent_ru(ACCUSATIVE)] жестом."

		if(INTENT_GRAB)
			gesture_state = "beckon"
			message = "подзыва[PLUR_ET_YUT(src)] [target.declent_ru(ACCUSATIVE)] к себе."

		if(INTENT_HARM)
			gesture_state = "taunt"
			message = "угрожа[PLUR_ET_YUT(src)] [target.declent_ru(DATIVE)] жестом."
		else
			return FALSE

	COOLDOWN_START(src, hand_gesture_cooldown, HAND_GESTURE_DURATION + HAND_GESTURE_RECOVERY)
	COOLDOWN_START(target, hand_gesture_cooldown, max(HAND_GESTURE_DURATION, COOLDOWN_TIMELEFT(target, hand_gesture_cooldown)))

	add_emote_logs(src, "hand gesture ([gesture_state]) to [key_name(target)] [COORD(target)]")
	show_hand_gesture(gesture_state, message)
	return TRUE

/// Sends the gesture message and overlay.
/mob/living/carbon/proc/show_hand_gesture(gesture_state, message)
	visible_message(span_emote("<b>[DECLENT_RU_CAP(src, NOMINATIVE)]</b> [message]"))
	var/mutable_appearance/gesture = mutable_appearance('icons/effects/hand_gestures.dmi', gesture_state, ABOVE_MOB_LAYER)
	SET_PLANE_EXPLICIT(gesture, BALLOON_CHAT_PLANE, src)
	gesture.appearance_flags = RESET_ALPHA|RESET_COLOR|RESET_TRANSFORM
	gesture.pixel_y = HAND_GESTURE_OFFSET
	flick_overlay_view(gesture, HAND_GESTURE_DURATION)

#undef HAND_GESTURE_RECOVERY
#undef HAND_GESTURE_OFFSET
#undef HAND_GESTURE_DURATION
