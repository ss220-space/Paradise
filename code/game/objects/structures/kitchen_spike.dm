
//////Kitchen Spike

/obj/structure/kitchenspike_frame
	name = "meatspike frame"
	gender = FEMALE
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "spikeframe"
	desc = "На эту раму крепят крюки для разделки туш."
	density = TRUE
	max_integrity = 200

/obj/structure/kitchenspike_frame/get_ru_names()
	return alist(
		NOMINATIVE = "рама мясного крюка",
		GENITIVE = "рамы мясного крюка",
		DATIVE = "раме мясного крюка",
		ACCUSATIVE = "раму мясного крюка",
		INSTRUMENTAL = "рамой мясного крюка",
		PREPOSITIONAL = "раме мясного крюка",
	)

/obj/structure/kitchenspike_frame/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/stack/rods))
		add_fingerprint(user)
		var/obj/item/stack/rods/rods = I
		if(!rods.use(4))
			to_chat(user, span_warning("Чтобы установить крюки, нужно не меньше четырёх прутьев."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы крепите крюки к раме."))
		var/obj/structure/kitchenspike/spikes = new(loc)
		transfer_fingerprints_to(spikes)
		spikes.add_fingerprint(user)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/kitchenspike_frame/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return .
	add_fingerprint(user)
	set_anchored(!anchored)
	to_chat(user, span_notice("Вы [anchored ? "прикручиваете раму к полу" : "откручиваете раму от пола"]."))

/obj/structure/kitchenspike
	name = "meat spike"
	gender = MALE
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "spike"
	desc = "На этот крюк подвешивают туши для разделки."
	density = TRUE
	anchored = TRUE
	buckle_lying = 0
	can_buckle = TRUE
	max_integrity = 250
	buckle_lying = 180

/obj/structure/kitchenspike/get_ru_names()
	return alist(
		NOMINATIVE = "мясной крюк",
		GENITIVE = "мясного крюка",
		DATIVE = "мясному крюку",
		ACCUSATIVE = "мясной крюк",
		INSTRUMENTAL = "мясным крюком",
		PREPOSITIONAL = "мясном крюке",
	)

/obj/structure/kitchenspike/Destroy()
	unbuckle_all_mobs(force = TRUE)
	return ..()

/obj/structure/kitchenspike/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	if(grabber.grab_state < GRAB_AGGRESSIVE || !isliving(grabbed_thing))
		return FALSE
	if(has_buckled_mobs())
		to_chat(grabber, span_danger("Крюк занят! Сначала закончите разделку."))
		return FALSE
	if(!do_after(grabber, 12 SECONDS, src, NONE) || !grabber || !grabbed_thing || grabber.pulling != grabbed_thing)
		return FALSE
	if(!spike(grabbed_thing))
		return FALSE
	add_fingerprint(grabber)
	grabbed_thing.visible_message(
		span_danger("[grabber] насажива[PLUR_ET_YUT(grabber)] [grabbed_thing.declent_ru(ACCUSATIVE)] на мясной крюк!"),
		span_userdanger("[grabber] насажива[PLUR_ET_YUT(grabber)] вас на мясной крюк!"),
		span_italics("Слышно влажное хлюпанье."),
	)
	return TRUE

/obj/structure/kitchenspike/crowbar_act(mob/living/user, obj/item/I)
	. = TRUE
	if(has_buckled_mobs())
		to_chat(user, span_warning("Сначала освободите крюк!"))
		return .
	if(!I.use_tool(src, user, 2 SECONDS, volume = 100) || has_buckled_mobs())
		return .
	to_chat(user, span_notice("Вы вытаскиваете крюки из рамы."))
	deconstruct(TRUE)

/obj/structure/kitchenspike/proc/spike(mob/living/victim)
	if(!istype(victim))
		return FALSE
	if(has_buckled_mobs()) //to prevent spam/queing up attacks
		return FALSE
	if(victim.buckled)
		return FALSE
	victim.forceMove(loc)
	return buckle_mob(victim, force = TRUE, check_loc = FALSE)

/obj/structure/kitchenspike/is_user_buckle_possible(mob/living/target, mob/user, check_loc = TRUE)
	return FALSE	//Don't want them getting put on the rack other than by spiking

/obj/structure/kitchenspike/user_unbuckle_mob(mob/living/target, mob/living/user)
	if(target != user)
		target.visible_message(
			span_notice("[user] пыта[PLUR_ET_YUT(user)]ся снять [target.declent_ru(ACCUSATIVE)] с крюка!"),
			span_notice("[user] пыта[PLUR_ET_YUT(user)]ся снять вас с крюка, растравляя раны!"),
			span_italics("Слышно влажное хлюпанье."),
		)
		if(!do_after(user, 30 SECONDS, src))
			if(target?.buckled)
				target.visible_message(
					span_notice("[DECLENT_RU_CAP(user, DATIVE)] не удаётся освободить [target.declent_ru(ACCUSATIVE)]!"),
					span_notice("[DECLENT_RU_CAP(user, DATIVE)] не удаётся снять вас с крюка.")
				)
			return
	else
		target.visible_message(
			span_warning("[target] пыта[PLUR_ET_YUT(target)]ся сорваться с крюка!"),
			span_notice("Вы пытаетесь сорваться с крюка и растравливаете раны! Не двигайтесь две минуты."),
			span_italics("Слышно влажное хлюпанье."),
		)
		target.adjustBruteLoss(30)
		if(!do_after(target, 2 MINUTES, src))
			if(target?.buckled)
				to_chat(target, span_warning("Вам не удалось освободиться!"))
			return
	return ..()

/obj/structure/kitchenspike/post_buckle_mob(mob/living/carbon/human/target)
	playsound(loc, 'sound/effects/splat.ogg', 25, TRUE)
	target.emote("scream")
	if(ishuman(target))
		target.add_splatter_floor()
	target.adjustBruteLoss(30)
	target.add_offsets(type, x_add = -1)
	target.set_lying_angle(buckle_lying)

/obj/structure/kitchenspike/post_unbuckle_mob(mob/living/target)
	target.adjustBruteLoss(30)
	target.emote("scream")
	target.remove_offsets(type)
	target.AdjustWeakened(20 SECONDS)

/obj/structure/kitchenspike/deconstruct(disassembled = TRUE)
	if(disassembled)
		var/obj/F = new /obj/structure/kitchenspike_frame(loc)
		transfer_fingerprints_to(F)
	else
		new /obj/item/stack/sheet/metal(loc, 4)
	new /obj/item/stack/rods(loc, 4)
	qdel(src)

