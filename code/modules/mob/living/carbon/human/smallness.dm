/mob/living/carbon/human/proc/can_be_carried()
	return !QDELETED(src) && HAS_TRAIT(src, TRAIT_SMALL_MOB) && holder_type && isturf(loc) && !buckled && !has_buckled_mobs() && !anchored

/mob/living/carbon/human/proc/can_hold_pickupable_mob(mob/living/carbon/human/passenger)
	if(QDELETED(src) || QDELETED(passenger) || passenger == src || !passenger.can_be_carried())
		return FALSE
	if(!isturf(loc) || incapacitated || HAS_TRAIT(src, TRAIT_HANDS_BLOCKED) || HAS_TRAIT(src, TRAIT_SMALL_MOB))
		return FALSE
	return ((!l_hand && has_left_hand()) || (!r_hand && has_right_hand())) && Adjacent(passenger)

/mob/living/carbon/human/proc/can_request_pick_up_from(mob/living/carbon/human/carrier)
	return !incapacitated && stat == CONSCIOUS && !QDELETED(carrier) && carrier.can_hold_pickupable_mob(src)

/mob/living/carbon/human/proc/offer_self_pick_up(mob/living/carbon/human/carrier)
	if(!can_request_pick_up_from(carrier))
		return FALSE
	carrier.throw_alert("take_pickupable_[UID()]", /atom/movable/screen/alert/take_pickupable_mob, new_master = src)
	to_chat(src, span_notice("Вы попросили [carrier] взять вас на руки."))
	return TRUE

/mob/living/carbon/human/proc/can_complete_grab_pickup(mob/living/carbon/human/passenger)
	return pulling == passenger && grab_state == GRAB_AGGRESSIVE && can_hold_pickupable_mob(passenger)

/mob/living/carbon/human/proc/try_pick_up_grabbed_mob(mob/living/carbon/human/passenger)
	if(!can_complete_grab_pickup(passenger))
		return FALSE

	visible_message(
		span_notice("[src] начинает поднимать [passenger.declent_ru(ACCUSATIVE)] на руки."),
		span_notice("Вы начинаете поднимать [passenger.declent_ru(ACCUSATIVE)] на руки."),
	)
	var/completed = do_after(
		src, 2 SECONDS, passenger,
		timed_action_flags = DA_IGNORE_HELD_ITEM,
		extra_checks = CALLBACK(src, PROC_REF(can_complete_grab_pickup), passenger),
		max_interact_count = 1,
		cancel_on_max = TRUE,
	)
	if(completed && can_complete_grab_pickup(passenger))
		passenger.get_scooped(src)
	return TRUE

/mob/living/carbon/human/proc/can_jump_on_back_of(mob/living/carbon/human/carrier)
	if(!can_be_carried() || incapacitated || body_position != STANDING_UP || HAS_TRAIT(src, TRAIT_CANT_RIDE))
		return FALSE
	if(QDELETED(carrier) || carrier == src || carrier.buckled || carrier.incapacitated || carrier.body_position != STANDING_UP || HAS_TRAIT(carrier, TRAIT_SMALL_MOB))
		return FALSE
	return carrier.is_buckle_possible(src, check_loc = FALSE)

/mob/living/carbon/human/proc/try_jump_on_back(mob/living/carbon/human/carrier)
	if(!can_jump_on_back_of(carrier))
		return FALSE

	visible_message(
		span_notice("[src] готовится запрыгнуть [carrier.declent_ru(DATIVE)] на спину."),
		span_notice("Вы готовитесь запрыгнуть [carrier.declent_ru(DATIVE)] на спину."),
	)
	var/completed = do_after(
		src, 1 SECONDS, carrier,
		timed_action_flags = DA_IGNORE_HELD_ITEM,
		extra_checks = CALLBACK(src, PROC_REF(can_jump_on_back_of), carrier),
		max_interact_count = 1,
		cancel_on_max = TRUE,
	)
	if(!completed || !can_jump_on_back_of(carrier))
		return FALSE
	var/old_glide_size = glide_size
	var/old_buckle_lying = carrier.buckle_lying
	if(carrier.buckle_mob(src, check_loc = FALSE, buckle_mob_flags = RIDER_SMALL_PIGGYBACK))
		return TRUE
	var/datum/component/riding/creature/human/ride = carrier.GetComponent(/datum/component/riding/creature/human)
	if((ride?.ride_check_flags & RIDER_SMALL_PIGGYBACK) && !carrier.has_buckled_mobs())
		REMOVE_TRAIT(src, TRAIT_UNDENSE, VEHICLE_TRAIT)
		set_glide_size(old_glide_size)
		carrier.buckle_lying = old_buckle_lying
		qdel(ride)
	return FALSE

/mob/living/carbon/human/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(user != src || !isstorage(over_object) || !can_climb_into_storage(over_object, feedback = TRUE))
		return ..()

	visible_message(
		span_notice("[src] начинает забираться в [over_object]."),
		span_notice("Вы начинаете забираться в [over_object]."),
	)
	if(!do_after(
		src, 2 SECONDS, over_object,
		timed_action_flags = DA_IGNORE_HELD_ITEM,
		extra_checks = CALLBACK(src, PROC_REF(can_climb_into_storage), over_object),
		max_interact_count = 1,
		cancel_on_max = TRUE,
	))
		return
	climb_into_storage(over_object)

/mob/living/carbon/human/proc/can_climb_into_storage(obj/item/storage/container, feedback = FALSE)
	if(!can_be_carried() || incapacitated || pulledby || QDELETED(container) || !isturf(container.loc) || !Adjacent(container))
		return FALSE
	if(container.accepts_small_humanoids())
		return TRUE
	if(feedback)
		to_chat(src, span_warning("Вы не помещаетесь в [container]!"))
	return FALSE

/mob/living/carbon/human/proc/climb_into_storage(obj/item/storage/container)
	if(!can_climb_into_storage(container))
		return FALSE
	var/obj/item/holder/humanoid/holder = new holder_type(loc)
	if(!container.can_be_inserted(holder, stop_messages = usr != src) || !can_climb_into_storage(container))
		qdel(holder)
		return FALSE
	holder.take_passenger(src)
	if(!container.handle_item_insertion(holder, prevent_warning = TRUE))
		qdel(holder)
		return FALSE
	to_chat(src, span_notice("Вы забираетесь внутрь [container]."))
	return TRUE

/mob/living/carbon/human/get_scooped(mob/living/carbon/human/grabber)
	if(QDELETED(grabber) || !ishuman(grabber) || !grabber.can_hold_pickupable_mob(src))
		return
	var/obj/item/holder/humanoid/holder = new holder_type(loc)
	if(grabber.pulling == src)
		grabber.stop_pulling()
	holder.take_passenger(src)
	if(!grabber.put_in_any_hand_if_possible(holder))
		qdel(holder)
		return
	to_chat(grabber, span_notice("Вы подняли [declent_ru(ACCUSATIVE)] на руки."))
	to_chat(src, span_notice("[grabber.name] поднял[GEND_A_O_I(grabber)] вас на руки."))
	playsound(grabber.loc, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	return holder
