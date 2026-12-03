/mob/living/carbon/Initialize(mapload)
	. = ..()
	GLOB.carbon_list += src
	AddComponent(/datum/component/anti_juggling)
	ADD_TRAIT(src, TRAIT_CAN_HOLD_ITEMS, INNATE_TRAIT) // Carbons are assumed to be innately capable of having arms, we check their arms count instead
	breathing_loop = new(src, _direct = TRUE)

/mob/living/carbon/Destroy()
	// We need to delete the back slot first, for modsuits. Otherwise, we have issues.
	if(back)
		var/obj/item = back
		temporarily_remove_item_from_inventory(item)
		qdel(item)
	// This clause is here due to items falling off from limb deletion
	for(var/obj/item in get_all_slots())
		temporarily_remove_item_from_inventory(item)
		qdel(item)
	QDEL_LIST(internal_organs)
	QDEL_LIST(stomach_contents)
	QDEL_LIST(processing_patches)
	QDEL_NULL(breathing_loop)
	var/mob/living/simple_animal/borer/B = has_brain_worms()
	if(B)
		B.leave_host()
		qdel(B)
	GLOB.carbon_list -= src
	return ..()

/mob/living/carbon/handle_atom_del(atom/A)
	LAZYREMOVE(processing_patches, A)
	return ..()

/mob/living/carbon/blob_act(obj/structure/blob/B)
	if(stat == DEAD)
		return
	else
		show_message(span_userdanger("Блоб атакует!"))
		adjustBruteLoss(10)

/mob/living/carbon/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	. = ..()
	if(.)
		if(HAS_TRAIT(src, TRAIT_FAT) && m_intent == MOVE_INTENT_RUN && bodytemperature <= 360)
			adjust_bodytemperature(2)

		// Moving around increases germ_level faster
		if(germ_level < GERM_LEVEL_MOVE_CAP && prob(8))
			germ_level++

#define STOMACH_ATTACK_DELAY 4

/mob/living/carbon/relaymove(mob/user, direction)
	if(LAZYLEN(stomach_contents))
		if(user in stomach_contents)
			if(last_stomach_attack + STOMACH_ATTACK_DELAY > world.time)
				return

			last_stomach_attack = world.time
			for(var/mob/M in hearers(4, src))
				if(M.client)
					M.show_message(span_warning("Вы слышите, как в животе [name] что-то урчит."), 2)

			var/obj/item/I = user.get_active_hand()
			if(I?.force)
				apply_damage(rand(round(I.force / 4), I.force), def_zone = BODY_ZONE_CHEST)

				for(var/mob/M in viewers(user, null))
					if(M.client)
						M.show_message(span_warning("[user] атаку[PLUR_ET_YUT(user)] стенку желудка [name], используя [I.declent_ru(ACCUSATIVE)]!"), 2)
				playsound(user.loc, 'sound/effects/attackblob.ogg', 50, TRUE)

				if(prob(getBruteLoss() - 50))
					gib()

#undef STOMACH_ATTACK_DELAY

/mob/living/carbon/proc/has_mutated_organs()
	return FALSE

/mob/living/carbon/vomit(
	vomit_flags = VOMIT_CATEGORY_DEFAULT,
	vomit_type = /obj/effect/decal/cleanable/vomit/toxic,
	lost_nutrition = VOMIT_NUTRITION_LOSS,
	stun_base_time = VOMIT_STUN_TIME,
	distance = VOMIT_DISTANCE,
	purge_ratio = 0.1
)
	var/force = (vomit_flags & MOB_VOMIT_FORCE)
	if((HAS_TRAIT(src, TRAIT_NO_HUNGER) || HAS_TRAIT(src, TRAIT_TOXINLOVER)) && !force)
		return FALSE

	if(!force && HAS_TRAIT(src, TRAIT_STRONG_STOMACH))
		lost_nutrition *= 0.5

	SEND_SIGNAL(src, COMSIG_CARBON_VOMITED, distance, force)

	// cache some stuff that we'll need later (at least multiple times)
	var/starting_dir = dir
	var/message = (vomit_flags & MOB_VOMIT_MESSAGE)
	var/stun = (vomit_flags & MOB_VOMIT_STUN)
	var/knockdown = (vomit_flags & MOB_VOMIT_KNOCKDOWN)
	var/blood = (vomit_flags & MOB_VOMIT_BLOOD)

	if(is_muzzled())
		if(message)
			balloon_alert(src, "ваш рот закрыт!")

		return FALSE

	if(!force && !blood && (nutrition - VOMIT_SAFE_NUTRITION) < lost_nutrition)
		if(message)
			visible_message(span_warning("[name] сухо кашля[PLUR_ET_YUT(src)]."), \
							span_userdanger("Вы пытаетесь проблеваться, но в вашем желудке пусто!"))

		if(stun)
			var/stun_time = stun_base_time * 2.5
			if(HAS_TRAIT(src, TRAIT_STRONG_STOMACH))
				stun_time *= 0.5
			Stun(stun_time)
		if(knockdown)
			Knockdown(stun_base_time * 2.5)
		return TRUE

	if(is_mouth_covered()) //make this add a blood/vomit overlay later it'll be hilarious
		if(message)
			visible_message(span_danger("[name] блю[PLUR_YOT_YUT(src)] на себя!"), \
					span_userdanger("Вы блюёте на себя!"))
			//add_mood_event("vomit", /datum/mood_event/vomitself)
		distance = 0
	else if(message)
		visible_message(span_danger("[name] блю[PLUR_YOT_YUT(src)]!"), \
						span_userdanger("Вы блюёте!"))
		//if(!HAS_TRAIT(src, TRAIT_VOMIT_SLURPER))
			//add_mood_event("vomit", /datum/mood_event/vomit)

	if(stun)
		var/stun_time = stun_base_time
		if(!blood && HAS_TRAIT(src, TRAIT_STRONG_STOMACH))
			stun_time *= 0.5
		Stun(stun_time)
	if(knockdown)
		Knockdown(stun_base_time)

	playsound(get_turf(src), 'sound/effects/splat.ogg', 50, TRUE)
	var/need_mob_update = FALSE
	var/turf/location = get_turf(src)

	if(!location)
		return FALSE

	if(!blood)
		adjust_nutrition(-lost_nutrition)
		need_mob_update += adjustToxLoss(-3, updating_health = FALSE)

	var/max_nutriment_vomit_dist = 0
	if(lost_nutrition)
		max_nutriment_vomit_dist = floor((nutrition - VOMIT_SAFE_NUTRITION) / lost_nutrition)

	for(var/i in 1 to distance)
		if(max_nutriment_vomit_dist >= i)
			location.add_vomit_floor(src, vomit_type, vomit_flags, purge_ratio)
			adjust_nutrition(-lost_nutrition)

			if(stun)
				adjustToxLoss(-3)

		if(blood)
			if(location)
				add_splatter_floor(location)

			if(vomit_flags & MOB_VOMIT_HARM)
				need_mob_update += adjustBruteLoss(3, updating_health = FALSE)

		location = get_step(location, starting_dir)

		if(location.is_blocked_turf())
			break

	if(need_mob_update) // so we only have to call updatehealth() once as opposed to n times
		updatehealth()

	return FALSE

/mob/living/carbon/gib()
	. = death(TRUE)
	if(!.)
		return
	var/drop_loc = drop_location()
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		var/atom/movable/thing = organ.remove(src)
		if(!QDELETED(thing))
			thing.forceMove(drop_loc)
			if(isturf(thing.loc))
				thing.throw_at(get_edge_target_turf(src, pick(GLOB.alldirs)), rand(1, 3), 5)

	for(var/mob/target in src)
		LAZYREMOVE(stomach_contents, target)
		target.forceMove(drop_loc)
		visible_message(span_danger("[target] вырыва[PLUR_ET_YUT(target)]ся из нутра [name]!"))

/// Adds to the parent by also adding functionality to propagate shocks through pulling and doing some fluff effects.
/mob/living/carbon/electrocute_act(shock_damage, atom/source, siemens_coeff = 1, flags = NONE, jitter_time = 10 SECONDS, stutter_time = 6 SECONDS, stun_duration = 4 SECONDS)
	. = ..()
	if(!.)
		return .

	//Propagation through pulling
	if(!(flags & SHOCK_ILLUSION))
		shock_internal_organs(shock_damage)
		var/list/shocking_queue = list()
		if(iscarbon(pulling) && source != pulling)
			shocking_queue += pulling
		if(iscarbon(pulledby) && source != pulledby)
			shocking_queue += pulledby
		if(iscarbon(buckled) && source != buckled)
			shocking_queue += buckled
		for(var/mob/living/carbon/carried in buckled_mobs)
			if(source != carried)
				shocking_queue += carried
		//Found our victims, now lets shock them all
		for(var/mob/living/carbon/victim as anything in shocking_queue)
			if(victim == src)
				continue

			victim.electrocute_act(shock_damage * 0.75, src, 1, flags, jitter_time, stutter_time, stun_duration)

	//Stun
	var/should_stun = (!(flags & SHOCK_TESLA) || siemens_coeff > 0.5) && !(flags & SHOCK_NOSTUN)
	var/knockdown = (flags & SHOCK_KNOCKDOWN)
	var/immediately_stun = should_stun && !(flags & SHOCK_DELAY_STUN)
	if(immediately_stun)
		if(knockdown)
			Knockdown(stun_duration)
		else
			Stun(stun_duration)

	//Jitter and other fluff.
	AdjustJitter(jitter_time)
	AdjustStuttering(stutter_time)
	if(should_stun)
		addtimer(CALLBACK(src, PROC_REF(secondary_shock), knockdown, stun_duration), 2 SECONDS)

	return shock_damage

/// Called slightly after electrocute act to apply a secondary stun.
/mob/living/carbon/proc/secondary_shock(knockdown, stun_duration)
	if(knockdown)
		Knockdown(stun_duration)
	else
		Weaken(stun_duration)

/mob/living/carbon/proc/help_shake_act(mob/living/carbon/shaker)
	if(shaker == src && ishuman(src))
		check_self_for_injuries()
		return

	if(on_fire)
		var/self_message = span_warning("Вы пытаетесь потушить [name].")
		if(prob(30) && ishuman(shaker)) // 30% chance of burning your hands
			var/mob/living/carbon/human/human_shaker = shaker
			var/protected = FALSE // Protected from the fire

			if((human_shaker.gloves?.max_heat_protection_temperature > 360) || HAS_TRAIT(human_shaker, TRAIT_RESIST_HEAT))
				protected = TRUE

			if(!protected)
				human_shaker.apply_damage(5, BURN, def_zone = human_shaker.hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)
				self_message = span_danger("Вы обжигаете свои руки, пытаясь потушить [name]!")
				human_shaker.update_icons()

		shaker.visible_message(span_warning("[shaker] пыта[PLUR_ET_YUT(shaker)]ся потушить [name]."), self_message)
		playsound(get_turf(src), 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
		adjust_fire_stacks(-0.5)
		return

	if(health < HEALTH_THRESHOLD_CRIT)
		return

	if(player_logged)
		shaker.visible_message(
			span_notice("[shaker] встряхива[PLUR_ET_YUT(shaker)] [name], но он[GEND_A_O_I(src)] не отвеча[PLUR_ET_YUT(shaker)]. Вероятно, у н[GEND_HIS_HER(src)] КРС."),
			span_notice("Вы встряхиваете [name], но он[GEND_A_O_I(src)] не отвеча[PLUR_ET_YUT(shaker)]. Вероятно, у н[GEND_HIS_HER(src)] КРС.")
		)

	if(body_position == LYING_DOWN) // /vg/: For hugs. This is how update_icon figgers it out, anyway.  - N3X15
		add_attack_logs(shaker, src, "Shaked", ATKLOG_ALL)

		if(ishuman(src))
			var/mob/living/carbon/human/human_src = src
			if(human_src.w_uniform)
				human_src.w_uniform.add_fingerprint(shaker)

		set_resting(FALSE, instant = TRUE)
		AdjustSleeping(-10 SECONDS)
		AdjustParalysis(-6 SECONDS)
		AdjustStunned(-6 SECONDS)
		AdjustWeakened(-6 SECONDS)
		AdjustKnockdown(-6 SECONDS)
		adjustStaminaLoss(-10)

		if(body_position != STANDING_UP && !resting && !buckled)
			get_up(instant = TRUE)

		playsound(loc, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)

		if(!player_logged)
			shaker.visible_message(
				span_notice("[shaker] тряс[PLUR_YOT_UT(shaker)] [name], пытаясь поднять [GEND_HIS_HER(src)]."),
				span_notice("Вы трясёте [name], пытаясь поднять [GEND_HIS_HER(src)]."),
			)
		return

	// BEGIN HUGCODE - N3X
	playsound(get_turf(src), 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	if(shaker.zone_selected == BODY_ZONE_HEAD)
		shaker.visible_message(
			span_notice("[shaker] глад[PLUR_IT_YAT(shaker)] [name] по голове."),
			span_notice("Вы гладите [name] по голове."),
		)
	else
		shaker.visible_message(
			span_notice("[shaker] [pick("обнима[PLUR_ET_YUT(shaker)]", "тепло обнима[PLUR_ET_YUT(shaker)]", "прижима[PLUR_ET_YUT(shaker)] к груди", "приобнима[PLUR_ET_YUT(shaker)]", "прижима[PLUR_ET_YUT(shaker)] к груди голову", "приобнима[PLUR_ET_YUT(shaker)] за плечи")] [name]."),
			span_notice("Вы обнимаете [name]."),
		)

	if(ishuman(src))
		var/mob/living/carbon/human/human_src = src
		if(human_src.wear_suit)
			human_src.wear_suit.add_fingerprint(shaker)
		else if(human_src.w_uniform)
			human_src.w_uniform.add_fingerprint(shaker)

/mob/living/carbon/proc/check_self_for_injuries()
	var/mob/living/carbon/human/human_src = src
	visible_message(span_notice("[name] осматрива[PLUR_ET_YUT(src)] себя."),
					span_notice("Вы осматриваете себя на наличие травм."))

	var/list/status_list = list()

	var/list/missing = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_PRECISE_L_HAND,
		BODY_ZONE_PRECISE_R_HAND,
		BODY_ZONE_PRECISE_L_FOOT,
		BODY_ZONE_PRECISE_R_FOOT,
	)

	var/static/list/ignore_fracture_zones = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_PRECISE_GROIN,
	)

	for(var/obj/item/organ/external/bodypart as anything in human_src.bodyparts)
		missing -= bodypart.limb_zone
		var/list/part_statuses = list()
		var/brutedamage = bodypart.brute_dam
		var/burndamage = bodypart.burn_dam

		if(brutedamage > 0)
			if(brutedamage < 20)
				part_statuses += "ушиблен[GEND_A_O_Y(bodypart)]"
			else if(brutedamage < 40)
				part_statuses += "побит[GEND_A_O_Y(bodypart)]"
			else
				part_statuses += "искалечен[GEND_A_O_Y(bodypart)]"

		if(burndamage > 0)
			if(burndamage < 10)
				part_statuses += "покрыт[GEND_A_O_Y(bodypart)] волдырями"
			else if(burndamage < 40)
				part_statuses += "обожен[GEND_A_O_Y(bodypart)]"
			else
				part_statuses += "сло[PLUR_IT_YAT(bodypart)]ся кусками обожжённой плоти"

		if(bodypart.has_fracture())
			if(!(bodypart.limb_zone in ignore_fracture_zones))
				if(bodypart.is_splinted())
					part_statuses += "зафиксирован[GEND_A_O_Y(bodypart)] шиной"
				else
					part_statuses += "сломан[GEND_A_O_Y(bodypart)]"

		if(bodypart.bleeding_amount > 0)
			var/suppressed = bodypart.bleeding_amount <= bodypart.bleedsuppress
			if(suppressed)
				part_statuses += "перевязан[GEND_A_O_Y(bodypart)] чем-то окровавленным"
			else if(bodypart.has_arterial_bleeding())
				part_statuses += "из н[GEND_HIS_HER(bodypart)] хлещет кровь"
			else if(bodypart.has_heavy_bleeding())
				part_statuses += "обильно кровоточ[PLUR_IT_AT(bodypart)]"
			else
				part_statuses += "кровоточ[PLUR_IT_AT(bodypart)]"
		else if(bodypart.bleedsuppress > 0)
			part_statuses += "перевязан[GEND_A_O_Y(bodypart)]"

		if(bodypart.status & ORGAN_MUTATED)
			part_statuses = list("выгляд[PLUR_IT_YAT(bodypart)] неестественно")

		var/msg
		if(!length(part_statuses))
			msg = span_notice("Ваш[GEND_A_E_I(bodypart)] [bodypart.declent_ru_base(NOMINATIVE)] в порядке.")
		else
			var/status_text = russian_list(part_statuses, "")
			msg = span_warning("Ваш[GEND_A_E_I(bodypart)] [bodypart.declent_ru_base(NOMINATIVE)] [status_text].")

		status_list += msg

		for(var/obj/item/embedded as anything in bodypart.embedded_objects)
			status_list += "\t <a href='byond://?src=[UID()];embedded_object=[embedded.UID()];embedded_limb=[bodypart.UID()]' class='warning'>В ваш[GEND_EM_EI_EM_IH(bodypart)] [bodypart.declent_ru_base(GENITIVE)] застрял[GEND_A_O_I(embedded)] [icon2html(embedded, src)] [embedded.declent_ru(NOMINATIVE)]!</a>"

		if(bodypart.tourniquet && bodypart == bodypart.tourniquet.applied_bodypart)
			status_list += "\t <a href='byond://?src=[UID()];tourniquet_object=[bodypart.tourniquet.UID()];limb=[bodypart.UID()]' class='warning'>Ваш[GEND_A_E_I(bodypart)] [bodypart.declent_ru_base(NOMINATIVE)] пережат[GEND_A_O_Y(bodypart)] [icon2html(bodypart.tourniquet, src)] [bodypart.tourniquet.declent_ru(INSTRUMENTAL)]!</a>"
		if(bodypart.has_fracture() && bodypart.fracture == FRACTURE_TYPE_OPEN)
			status_list += "\t <a href='byond://?src=[UID()];open_fracture_limb=[bodypart.UID()]' class='warning'>Из [GEND_YOURS(bodypart)] [bodypart.declent_ru_base(GENITIVE)] торчит кость!</a>"

	if(LAZYLEN(missing))
		for(var/limb_part in missing)
			status_list += span_boldannounceic("У вас отсутствует [parse_zone(limb_part)]!")

	if(staminaloss)
		if(staminaloss > 30)
			status_list += span_danger("Вы истощены!")
		else
			status_list += span_notice("Вы чувствуете усталость.")

	to_chat(src, boxed_message(status_list.Join("\n")))

	if((isskeleton(human_src) || HAS_TRAIT(human_src, TRAIT_SKELETON)) && (!human_src.w_uniform) && (!human_src.wear_suit))
		human_src.play_xylophone()

/mob/living/carbon/flash_eyes(intensity = 1, override_blindness_check, affect_silicon, visual, type = /atom/movable/screen/fullscreen/flash)
	. = ..()
	var/damage = intensity - check_eye_prot()
	var/extra_damage = 0
	if(.)
		if(visual)
			return

		var/obj/item/organ/internal/eyes/E = get_int_organ(/obj/item/organ/internal/eyes)
		if(!E || (E?.weld_proof))
			return

		if(weakeyes)
			Stun(4 SECONDS)

		var/extra_darkview = 0
		if(E.see_in_dark)
			extra_darkview = max(E.see_in_dark - 2, 0)
			extra_damage = extra_darkview

		var/light_amount = 10 // assume full brightness
		if(isturf(loc))
			var/turf/T = loc
			light_amount = round(T.get_lumcount() * 10)

		// a dark view of 8, in full darkness, will result in maximum 1st tier damage
		var/extra_prob = (10 - light_amount) * extra_darkview

		switch(damage)
			if(1)
				to_chat(src, span_warning("Ваши глаза немного щиплет."))
				var/minor_damage_multiplier = min(40 + extra_prob, 100) / 100
				var/minor_damage = minor_damage_multiplier * (1 + extra_damage)
				E.internal_receive_damage(minor_damage, silent = TRUE)
			if(2)
				to_chat(src, span_warning("Ваши глаза болят от яркого света."))
				E.internal_receive_damage(rand(2, 4) + extra_damage, silent = TRUE)

			else
				to_chat(src, span_danger("Ваши глаза сильно болят от яркого света!"))
				E.internal_receive_damage(rand(12, 16) + extra_damage, silent = TRUE)

		if(E.damage >= E.min_bruised_damage)
			if(E.damage >= E.min_broken_damage)
				EyeBlind(E.damage STATUS_EFFECT_CONSTANT)
			EyeBlurry(clamp(floor((E.damage - E.min_bruised_damage) / 5) * 5 + EYE_BLUR_SCALE_STEP, 0, EYE_BLUR_SCALE_MAX_DURATION))

			if(E.damage > (E.min_bruised_damage + E.min_broken_damage) / 2)
				if(!E.is_robotic())
					to_chat(src, span_danger("Ваши глаза начинают сильно болеть!"))
				else //snowflake conditions piss me off for the record
					to_chat(src, span_danger("Вас ослепила вспышка!"))

			else if(E.damage >= E.min_broken_damage)
				to_chat(src, span_danger("Вы ничего не видите!"))

			else
				to_chat(src, span_warning("Ваши глаза болят."))
		return TRUE

	else if(damage == 0) // just enough protection
		if(prob(20))
			to_chat(src, span_notice("Что-то яркое вспыхнуло на периферии вашего зрения."))

/mob/living/carbon/proc/create_dna()
	if(!dna)
		dna = new()

/mob/living/carbon/proc/getDNA()
	return dna

/mob/living/carbon/proc/setDNA(datum/dna/newDNA)
	dna = newDNA

/mob/living/carbon/can_ventcrawl(obj/machinery/atmospherics/ventcrawl_target, provide_feedback = TRUE, entering = FALSE)
	. = ..()
	if(!. || !entering)
		return .

	var/alien_trait = HAS_TRAIT(src, TRAIT_VENTCRAWLER_ALIEN)
	if(alien_trait && !is_hands_free())
		if(provide_feedback)
			balloon_alert(src, "ваши руки заняты!")
		return FALSE

	if(!alien_trait && !HAS_TRAIT(src, TRAIT_VENTCRAWLER_ITEM_BASED) && HAS_TRAIT(src, TRAIT_VENTCRAWLER_NUDE) && \
		!HAS_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS) && length(get_equipped_items(INCLUDE_POCKETS | INCLUDE_HELD)))
		if(provide_feedback)
			balloon_alert(src, "ваши предметы мешают!")
		return FALSE

//Throwing stuff

/mob/living/carbon/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum, speed)
	. = ..()

	if(has_status_effect(STATUS_EFFECT_LUNGING))
		return

	if(has_status_effect(STATUS_EFFECT_CHARGING))
		var/hit_something = FALSE
		if(ismovable(hit_atom))
			var/atom/movable/AM = hit_atom
			var/atom/throw_target = get_edge_target_turf(AM, dir)
			if(!AM.anchored || ismecha(AM))
				if(!HAS_TRAIT(src, TRAIT_ATTACK_ON_THROW_IMPACT))
					AM.throw_at(throw_target, 5, 12, src)
				hit_something = TRUE

		if(isobj(hit_atom))
			var/obj/O = hit_atom
			O.take_damage(150, BRUTE)
			hit_something = TRUE

		if(isliving(hit_atom))
			var/mob/living/L = hit_atom
			shake_camera(L, 4, 3)
			if(HAS_TRAIT(src, TRAIT_ATTACK_ON_THROW_IMPACT))
				var/obj/item/attack_item = get_active_hand()
				if(attack_item)
					attack_item.attack(L, src)
				L.Knockdown(1 SECONDS)
			else
				L.adjustBruteLoss(60)
				L.Knockdown(12 SECONDS)
				L.Confused(10 SECONDS)
			hit_something = TRUE

		if(isturf(hit_atom))
			var/turf/T = hit_atom
			if(iswallturf(T))
				T.dismantle_wall(TRUE)
				hit_something = TRUE

		if(hit_something)
			visible_message(span_danger("[name] вреза[PLUR_ET_YUT(src)]ся в [hit_atom.declent_ru(ACCUSATIVE)]!"),
							span_userdanger("Вы врезаетесь в [hit_atom.declent_ru(ACCUSATIVE)]!"))
			playsound(get_turf(src), 'sound/effects/meteorimpact.ogg', 100, TRUE)

		return

	if(has_status_effect(STATUS_EFFECT_IMPACT_IMMUNE))
		return

	var/damage = 10 + 1.5 * speed // speed while thrower is standing still is 2, while walking with an aggressive grab is 2.4, highest speed is 14
	hit_atom.hit_by_thrown_mob(src, throwingdatum, damage, FALSE, FALSE)

/mob/living/carbon/hit_by_thrown_mob(mob/living/throwned_mob, datum/thrownthing/throwingdatum, damage, mob_hurt, self_hurt)
	/*
	for(var/obj/item/twohanded/dualsaber/D in contents)
		if(D.wielded && D.force)
			visible_message(span_danger("[name] impales [throwned_mob] with [D], before dropping them on the ground!"))
			throwned_mob.apply_damage(100, BRUTE, BODY_ZONE_CHEST, sharp = TRUE, used_weapon = "Impaled on [D].")
			throwned_mob.Stun(2 SECONDS) //Punishment. This could also be used by a traitor to throw someone into a dsword to kill them, but hey, teamwork!
			throwned_mob.Weaken(2 SECONDS)
			D.melee_attack_chain(src, throwned_mob) //attack animation / jedi spin
			C.emote("scream")
			return
	*/
	. = ..()
	Weaken(3 SECONDS)

/mob/living/carbon/proc/toggle_throw_mode()
	if(in_throw_mode)
		throw_mode_off()
	else
		throw_mode_on()
	var/obj/item/I = get_active_hand()
	if(I)
		SEND_SIGNAL(I, COMSIG_CARBON_TOGGLE_THROW, in_throw_mode)

#define THROW_MODE_ICON 'icons/effects/cult_target.dmi'

/mob/living/carbon/proc/throw_mode_off()
	in_throw_mode = FALSE
	if(throw_icon) //in case we don't have the HUD and we use the hotkey
		throw_icon.icon_state = "act_throw_off"
	if(client?.mouse_override_icon == THROW_MODE_ICON)
		client.mouse_override_icon = null
		update_mouse_pointer()

/mob/living/carbon/proc/throw_mode_on()
	SIGNAL_HANDLER //This signal is here so we can turn throw mode back on via carp when an object is caught
	if(!client)
		return
	in_throw_mode = TRUE
	if(throw_icon)
		throw_icon.icon_state = "act_throw_on"
	if(!client.mouse_override_icon)
		client.mouse_override_icon = THROW_MODE_ICON
		update_mouse_pointer()
	// we nullify click cd when someone tries to throw a grabbed mob
	// improves combat robustness a lot
	if(pulling && grab_state > GRAB_PASSIVE)
		changeNext_move(0)

#undef THROW_MODE_ICON

/mob/proc/throw_item(atom/target)
	SEND_SIGNAL(src, COMSIG_MOB_THROW, target)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_CARBON_THROW_THING, src, target)
	return TRUE

/mob/living/carbon/proc/get_throw_speed(speed)
	var/list/speed_mods = list()
	SEND_SIGNAL(src, COMSIG_GET_THROW_SPEED_MODIFIERS, speed_mods)
	for(var/mod in speed_mods)
		speed *= mod

	return speed

/mob/living/carbon/proc/get_throw_range(range)
	var/list/range_deltas = list()
	if(range <= 1)
		return range

	SEND_SIGNAL(src, COMSIG_GET_THROW_RANGE_DELTAS, range_deltas)
	for(var/delta in range_deltas)
		range += delta

	return max(0, range)

/mob/living/carbon/throw_item(atom/target)
	. = ..()

	throw_mode_off()

	if(!target || !isturf(loc) || is_screen_atom(target))
		return FALSE

	var/atom/movable/thrown_thing
	var/obj/item/held_item = get_active_hand()
	// we can't check for if it's a neckgrab throw when totaling up power_throw
	// since we've already stopped pulling them by then, so get it early
	var/neckgrab_throw = FALSE
	if(!held_item)
		if(isliving(pulling) && grab_state >= GRAB_AGGRESSIVE && (pull_hand == PULL_WITHOUT_HANDS || pull_hand == hand))
			var/mob/living/throwable_mob = pulling
			if(!throwable_mob.buckled)
				thrown_thing = throwable_mob
				if(grab_state >= GRAB_NECK)
					neckgrab_throw = TRUE
				stop_pulling()
				if(HAS_TRAIT(src, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
					to_chat(src, span_notice("Вы осторожно отпускаете [throwable_mob.declent_ru(ACCUSATIVE)]."))
					return FALSE
	else
		if(held_item.override_throw(src, target))
			return FALSE
		thrown_thing = held_item.on_thrown(src, target)

	if(!thrown_thing)
		return FALSE

	var/mob/living/throwing_mob
	if(isliving(thrown_thing))
		throwing_mob = thrown_thing
		var/turf/start_T = get_turf(loc) //Get the start and target tile for the descriptors
		var/turf/end_T = get_turf(target)
		if(start_T && end_T)
			var/start_T_descriptor = "<font color='#6b5d00'>tile at [AREACOORD(start_T)]</font>"
			var/end_T_descriptor = "<font color='#6b4400'>tile at [AREACOORD(end_T)]</font>"
			add_attack_logs(src, throwing_mob, "Thrown from [start_T_descriptor] with the target [end_T_descriptor]")

	//We assign a default frequency number for the sound of the throw.
	var/frequency_number = 1
	if(!throwing_mob)
		var/obj/item/thrown_item = thrown_thing	// always item otherwise
		//At normal weight, the frequency is at 1. For tiny, it is 1.25. For huge, it is 0.75.
		frequency_number = 1 - (thrown_item.w_class - 3) / 8

	var/power_throw = 0
	if(HAS_TRAIT(src, TRAIT_HULK))
		power_throw++
	if(HAS_TRAIT(src, TRAIT_DWARF))
		power_throw--
	if(throwing_mob && HAS_TRAIT(throwing_mob, TRAIT_DWARF))
		power_throw++
	if(neckgrab_throw)
		power_throw++

	do_attack_animation(target, no_effect = TRUE)
	var/sound/throwsound = 'sound/weapons/throw.ogg'
	var/power_throw_text = ""
	if(power_throw > 0) //If we have anything that boosts our throw power like hulk, we use the rougher heavier variant.
		throwsound = 'sound/weapons/throwhard.ogg'
		power_throw_text = " мощно"
	if(power_throw < 0) //if we have anything that weakens our throw power like dward, we use a slower variant.
		throwsound = 'sound/weapons/throwsoft.ogg'
		power_throw_text = " слабо"

	var/speed = get_throw_speed(max(1, thrown_thing.throw_speed + power_throw))
	var/range = get_throw_range(thrown_thing.throw_range)

	// Adds a bit of randomness in the frequency to not sound exactly the same.
	// The volume of the sound takes the minimum between the distance thrown or the max range an item,
	// but no more than 50. Short throws are quieter. A fast throwing speed also makes the noise sharper.
	frequency_number = frequency_number + (rand(-5, 5) / 100)

	var/volume = min(8 * min(get_dist(loc, target), range), 50)
	playsound(src, throwsound, volume, vary = TRUE, extrarange = -1, frequency = frequency_number)

	visible_message(
		span_danger("[name][power_throw_text] броса[PLUR_ET_YUT(src)] [thrown_thing.declent_ru(ACCUSATIVE)]."),
		span_danger("Вы[power_throw_text] бросаете [thrown_thing.declent_ru(ACCUSATIVE)]."),
	)
	newtonian_move(get_dir(target, src))
	thrown_thing.throw_at(target, range, speed, src, null, null, null, move_force)
	thrown_thing.scatter_atom()

//generates realistic-ish pulse output based on preset levels
/mob/living/carbon/proc/get_pulse(method)	//method 0 is for hands, 1 is for machines, more accurate
	var/temp = 0								//see setup.dm:694
	switch(src.pulse)
		if(PULSE_NONE)
			return "0"
		if(PULSE_SLOW)
			temp = rand(40, 60)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_NORM)
			temp = rand(60, 90)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_FAST)
			temp = rand(90, 120)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_2FAST)
			temp = rand(120, 160)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_THREADY)
			return method ? ">250" : "очень слабый и быстрый"
//			output for machines^	^^^^^^^output for people^^^^^^^^^

/mob/living/carbon/on_fall()
	. = ..()
	loc?.handle_fall(src)//it's loc so it doesn't call the mob's handle_fall which does nothing

/mob/living/carbon/resist_buckle()
	INVOKE_ASYNC(src, PROC_REF(resist_muzzle))
	if(!HAS_TRAIT(src, TRAIT_RESTRAINED))
		buckled.user_unbuckle_mob(src, src)
		return

	var/breakout_time = 60 SECONDS
	var/obj/item/restraints = handcuffed
	if(wear_suit?.breakout_time)
		restraints = wear_suit

	if(restraints)
		resist_restraints()
		return

	var/list/breakouttime_modifiers = list()
	SEND_SIGNAL(src, COMSIG_GET_BREAKOUTTIME_MODIFIERS, breakouttime_modifiers)
	for(var/mod in breakouttime_modifiers)
		breakout_time *= mod

	var/is_processed = LAZYACCESS(do_afters, src)

	if(is_processed)
		visible_message(
			span_warning("[name] перестал[GEND_A_O_I(src)] пытаться отстегнуться!"),
			span_notice("Вы перестали пытаться отстегнуться."),
		)
	else
		visible_message(
			span_warning("[name] пыта[PLUR_ET_YUT(src)]ся себя отстегнуть!"),
			span_notice("Вы пытаетесь себя отстегнуть. Это займет примерно [breakout_time * 0.1] секунд[DECL_U_Y_0(breakout_time * 0.1)]."),
		)

	if(do_after(src, breakout_time, src, DEFAULT_DOAFTER_IGNORE|DA_IGNORE_HELD_ITEM, max_interact_count = 1, cancel_on_max = TRUE,
		cancel_message = ""))
		if(!buckled)
			return

		buckled.user_unbuckle_mob(src, src)
		return

	if(!src || !buckled)
		return

	to_chat(src, span_warning("Вам не удалось себя отстегнуть."))

/mob/living/carbon/resist_fire()
	return !!apply_status_effect(STATUS_EFFECT_DROPNROLL)

/mob/living/carbon/emp_act(severity)
	..()
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		organ.emp_act(severity)

/mob/living/carbon/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data
	var/obj/item/organ/internal/xenos/plasmavessel/vessel = get_int_organ(/obj/item/organ/internal/xenos/plasmavessel)
	if(vessel)
		status_tab_data[++status_tab_data.len] = list("Запас плазмы:", "[vessel.stored_plasma]/[vessel.max_plasma]")
	var/obj/item/organ/internal/wryn/glands/glands = get_int_organ(/obj/item/organ/internal/wryn/glands)
	if(glands)
		status_tab_data[++status_tab_data.len] = list("Запас воска: [glands.wax]")

/mob/living/carbon/slip(weaken, obj/slipped_on, lube_flags, tilesSlipped)
	if(movement_type & MOVETYPES_NOT_TOUCHING_GROUND)
		return FALSE

	..()
	return loc.handle_slip(src, weaken, slipped_on, lube_flags, tilesSlipped)

/mob/living/carbon/proc/eat(obj/item/reagent_containers/food/toEat, mob/user, bitesize_override)
	if(!istype(toEat))
		return FALSE
	var/fullness = nutrition + 10
	var/time_to_eat = toEat.eat_time
	if(istype(toEat, /obj/item/reagent_containers/food/snacks))
		for(var/datum/reagent/consumable/C in reagents.reagent_list) //we add the nutrition value of what we're currently digesting
			fullness += C.nutriment_factor * C.volume / (C.metabolization_rate * metabolism_efficiency * digestion_ratio)
	if(user == src)
		if(time_to_eat > 0 && !do_after(user, time_to_eat, timed_action_flags = (DA_IGNORE_LYING|DA_IGNORE_SPACE_DRIFT|DA_IGNORE_SLOWDOWNS), max_interact_count = 1))
			return FALSE
		if(istype(toEat, /obj/item/reagent_containers/cup/glass))
			if(!selfDrink(toEat))
				return FALSE
		else
			if(!selfFeed(toEat, fullness))
				return FALSE
		if(toEat.log_eating)
			var/this_bite = bitesize_override ? bitesize_override : toEat.bitesize
			add_game_logs("Ate [toEat](bite volume: [this_bite*toEat.transfer_efficiency]) containing [toEat.reagents.log_list()]", src)
	else
		if(!forceFed(toEat, user, fullness))
			return FALSE
		var/this_bite = bitesize_override ? bitesize_override : toEat.bitesize
		add_attack_logs(user, src, "Force Fed [toEat](bite volume: [this_bite*toEat.transfer_efficiency]u) containing [toEat.reagents.log_list()]")
	consume(toEat, bitesize_override, can_taste_container = toEat.can_taste)
	SSticker.score.score_food_eaten++
	return TRUE

/mob/living/carbon/proc/selfFeed(obj/item/reagent_containers/food/toEat, fullness)
	if(ispill(toEat))
		to_chat(src, span_notice("Вы [toEat.apply_method]ли [toEat.declent_ru(ACCUSATIVE)]."))
	else
		if(toEat.junkiness && satiety < -150 && nutrition > NUTRITION_LEVEL_STARVING + 50)
			to_chat(src, span_notice("Вы не хотите есть вредную пищу прямо сейчас."))
			return FALSE
		if(fullness <= 50)
			to_chat(src, span_warning("Вы жадко откусываете кусок от [toEat.declent_ru(GENITIVE)] и проглатываете, не жуя!"))
		else if(fullness > 50 && fullness < 150)
			to_chat(src, span_notice("Вы жадко кусаете [toEat.declent_ru(ACCUSATIVE)]."))
		else if(fullness > 150 && fullness < 500)
			to_chat(src, span_notice("Вы откусываете от [toEat.declent_ru(GENITIVE)]."))
		else if(fullness > 500 && fullness < 600)
			to_chat(src, span_notice("Вы без особого желания откусываете от [toEat.declent_ru(GENITIVE)]."))
		else if(fullness > (600 * (1 + overeatduration / 2000)))	// The more you eat - the more you can eat
			to_chat(src, span_warning("Вы не можете заставить себя съесть хотя бы кусочек от [toEat.declent_ru(GENITIVE)]!"))
			return FALSE
	return TRUE

/mob/living/carbon/proc/selfDrink(obj/item/reagent_containers/cup/glass/toDrink, mob/user)
	return TRUE

/mob/living/carbon/proc/forceFed(obj/item/reagent_containers/food/toEat, mob/user, fullness)
	if(!ispill(toEat) && fullness <= (600 * (1 + overeatduration / 1000)))
		visible_message(span_warning("[user] не мо[PLUR_JET_GUT(user)]ся заставить [src] [toEat.apply_method]ть [toEat.declent_ru(ACCUSATIVE)]!"))
		return FALSE

	if(!toEat.instant_application)
		visible_message(span_warning("[user] пыта[PLUR_ET_YUT(user)]ся заставить [src] [toEat.apply_method]ть [toEat.declent_ru(ACCUSATIVE)]!"))
		if(!do_after(user, 3 SECONDS, src, NONE))
			return FALSE

	visible_message(span_warning("[user] заставля[PLUR_ET_YUT(user)] [src] [toEat.apply_method]ть [toEat.declent_ru(ACCUSATIVE)]!"))
	return TRUE

/*TO DO - If/when stomach organs are introduced, override this at the human level sending the item to the stomach
so that different stomachs can handle things in different ways VB*/
/mob/living/carbon/proc/consume(obj/item/reagent_containers/food/toEat, bitesize_override, can_taste_container = TRUE)
	var/this_bite = bitesize_override ? bitesize_override : toEat.bitesize
	if(!toEat.reagents)
		return
	if(satiety > -200)
		satiety -= toEat.junkiness
	if(toEat.consume_sound)
		playsound(loc, toEat.consume_sound, rand(10,50), 1)
	if(toEat.has_special_eating_effects)
		toEat.on_mob_eating_effect(src)
	if(toEat.reagents.total_volume)
		var/fraction = min(this_bite/toEat.reagents.total_volume, 1)
		if(fraction)
			if(can_taste_container)
				taste(toEat.reagents)
				toEat.check_liked(fraction, src)
			toEat.reagents.reaction(src, toEat.apply_type, fraction)
			toEat.reagents.trans_to(src, this_bite*toEat.transfer_efficiency)

/mob/living/carbon/proc/can_breathe_gas()
	if(HAS_TRAIT(src, TRAIT_NO_BREATH))
		return FALSE

	if(!wear_mask && !head)
		return TRUE

	var/obj/item/clothing/our_mask = wear_mask
	var/obj/item/clothing/our_helmet = head
	if(!internal \
		&& !(isclothing(our_mask) && (our_mask.clothing_flags & BLOCK_GAS_SMOKE_EFFECT)) \
		&& !(isclothing(our_helmet) && (our_helmet.clothing_flags & BLOCK_GAS_SMOKE_EFFECT)))
		return TRUE

	return FALSE

//to recalculate and update the mob's total tint from tinted equipment it's wearing.
/mob/living/carbon/proc/update_tint()
	if(!GLOB.tinted_weldhelh)
		return
	var/tinttotal = get_total_tint()
	if(tinttotal >= TINT_BLIND)
		overlay_fullscreen("tint", /atom/movable/screen/fullscreen/blind)
	else if(tinttotal >= TINT_IMPAIR)
		overlay_fullscreen("tint", /atom/movable/screen/fullscreen/impaired, 2)
	else
		clear_fullscreen("tint", 0)

/// Checks eye covering items for visually impairing tinting, such as welding masks. 0 & 1 = no impairment, 2 = welding mask overlay, 3 = casual blindness.
/mob/living/proc/get_total_tint()
	. = 0

/mob/living/carbon/get_total_tint()
	. = ..()
	if(istype(head, /obj/item/clothing/head))
		var/obj/item/clothing/head/HT = head
		. += HT.tint
	if(wear_mask)
		. += wear_mask.tint

/mob/living/carbon/human/get_total_tint()
	. = ..()
	if(glasses)
		var/obj/item/clothing/glasses/G = glasses
		. += G.tint

/mob/living/carbon/proc/shock_internal_organs(intensity)
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		organ.shock_organ(intensity)

/mob/living/carbon/update_sight()
	if(!client)
		return

	if(stat == DEAD)
		grant_death_vision()
		return

	set_invis_see(initial(see_invisible))
	set_sight(initial(sight))
	lighting_alpha = initial(lighting_alpha)
	nightvision = initial(nightvision)

	for(var/obj/item/organ/internal/cyberimp/eyes/cyber_eyes in internal_organs)
		add_sight(cyber_eyes.vision_flags)

		if(cyber_eyes.see_in_dark)
			nightvision = max(nightvision, cyber_eyes.see_in_dark)

		if(cyber_eyes.see_invisible)
			set_invis_see(min(see_invisible, cyber_eyes.see_invisible))

		if(!isnull(cyber_eyes.lighting_alpha))
			lighting_alpha = min(lighting_alpha, cyber_eyes.lighting_alpha)

	if(client.eye && client.eye != src)
		var/atom/atom = client.eye

		if(atom.update_remote_sight(src)) // returns TRUE if we override all other sight updates.
			return

	if(HAS_TRAIT(src, TRAIT_XRAY))
		add_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)
		lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE

	if(HAS_TRAIT(src, TRAIT_THERMAL_VISION))
		add_sight(SEE_MOBS)
		lighting_alpha = min(lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)

	if(HAS_TRAIT(src, TRAIT_MESON_VISION))
		add_sight(SEE_TURFS)
		lighting_alpha = min(lighting_alpha, LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)

	if(HAS_TRAIT(src, TRAIT_NIGHT_VISION))
		nightvision = max(nightvision, 8)
		lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE

	if(HAS_TRAIT(src, TRAIT_ECHOLOCATOR))
		add_sight(SEE_MOBS|SEE_TURFS)
		lighting_alpha = max(lighting_alpha, LIGHTING_PLANE_ALPHA_INVISIBLE)

	return ..()

/mob/living/carbon/ExtinguishMob()
	for(var/X in get_equipped_items())
		var/obj/item/I = X
		I.acid_level = 0 //washes off the acid on our clothes
		I.extinguish() //extinguishes our clothes
	..()

/mob/living/carbon/proc/shock_reduction()
	var/shock_reduction = 0
	if(reagents)
		for(var/datum/reagent/R in reagents.reagent_list)
			if(R.shock_reduction)
				shock_reduction += R.shock_reduction
	return shock_reduction

/mob/living/carbon/can_change_move_intent(silent = FALSE)
	if(m_intent == MOVE_INTENT_WALK && legcuffed)
		if(!silent)
			to_chat(src, span_warning("Ваши ноги скованы! Вы не сможете бежать, пока не снимете [legcuffed.declent_ru(ACCUSATIVE)]."))
		return FALSE
	return ..()

/mob/living/carbon/lying_angle_on_lying_down(new_lying_angle)
	if(!new_lying_angle)
		set_lying_angle(pick(LYING_ANGLE_EAST, LYING_ANGLE_WEST))
	else
		set_lying_angle(new_lying_angle)

/mob/living/carbon/set_body_position(new_value)
	. = ..()
	if(isnull(.))
		return .
	if(new_value == LYING_DOWN && (!HAS_TRAIT(src, TRAIT_NOKNOCKDOWNSLOWDOWN) || resting))
		add_movespeed_modifier(/datum/movespeed_modifier/carbon_crawling)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/carbon_crawling)

/mob/living/carbon/proc/remove_all_parasites(vomit_organs = FALSE)
	var/static/list/parasite_organs = typecacheof(list(
		/obj/item/organ/internal/body_egg,
		/obj/item/organ/internal/legion_tumour,
	))

	var/should_vomit = FALSE
	var/turf/current_turf = get_turf(src)
	for(var/obj/item/organ/internal/organ as anything in internal_organs)
		if(!is_type_in_typecache(organ, parasite_organs))
			continue
		organ.remove(src)
		if(QDELETED(organ))
			continue
		if(vomit_organs)
			should_vomit = TRUE
			organ.forceMove(current_turf)
		else
			qdel(organ)

	if(should_vomit)
		fakevomit()

/mob/living/carbon/on_no_breath_trait_gain(datum/source)
	. = ..()

	co2overloadtime = 0

/mob/living/carbon/check_smart_brain()
	var/obj/item/organ/internal/brain/mobs_brain = get_organ_slot(INTERNAL_ORGAN_BRAIN)
	if(mobs_brain?.smart_mind)
		return TRUE

	return ..()

/**
 * If an organ exists in the slot requested, and we are capable of taking damage (we don't have TRAIT_GODMODE), call the damage proc on that organ.
 *
 * Arguments:
 * * slot - organ slot, like [ORGAN_SLOT_HEART]
 * * amount - damage to be done
 * * maximum - currently an arbitrarily large number, can be set so as to limit damage
 * * required_organ_flag - targets only a specific organ type if set to ORGAN_ORGANIC or ORGAN_ROBOTIC
 *
 * Returns: The net change in damage from apply_organ_damage()
 */
/mob/living/carbon/adjust_organ_loss(slot, amount, maximum, affect_robotic = FALSE)
	var/obj/item/organ/internal/affected_organ = get_organ_slot(slot)
	if(!affected_organ || HAS_TRAIT(src, TRAIT_GODMODE))
		return FALSE
	if(affect_robotic && !affected_organ.is_robotic())
		return FALSE
	return affected_organ.internal_receive_damage(min(amount, maximum))

/mob/living/carbon/proc/spew_organ(power = 5, amt = 1)
	for(var/i in 1 to amt)
		if(!length(internal_organs))
			break //Guess we're out of organs!
		var/obj/item/organ/guts = pick(internal_organs)
		var/turf/current_turf = get_turf(src)
		guts.remove(src)
		guts.forceMove(current_turf)
		var/atom/throw_target = get_edge_target_turf(guts, dir)
		guts.throw_at(throw_target, power, 4, src)

/mob/living/carbon/wash_tg(clean_types)
	. = ..()
	// Wash equipped stuff that cannot be covered
	for(var/obj/item/held_thing in list(l_hand, r_hand))
		. |= held_thing.wash_tg(clean_types)

	// Check and wash stuff that isn't covered
	var/covered = hidden_slots_to_inventory_slots(covered_slots)
	for(var/obj/item/worn as anything in get_equipped_items())
		var/slot = get_slot_by_item(worn)
		// Don't wash glasses if something other than them is covering our eyes
		if(slot == ITEM_SLOT_EYES && is_eyes_covered(ITEM_SLOT_MASK|ITEM_SLOT_HEAD))
			continue
		if(!(covered & slot))
			// /obj/item/wash() already updates our clothing slot
			. = worn.wash_tg(clean_types) || .


/**
 * This proc is used to determine whether or not the mob can handle touching an acid affected object.
 */
/mob/living/carbon/proc/can_touch_acid(atom/acided_atom, acid_power, acid_volume)
	// So people can take their own clothes off
	if((acided_atom == src) || (acided_atom.loc == src))
		return TRUE
	if((acid_power * acid_volume) < ACID_LEVEL_HANDBURN)
		return TRUE
	return FALSE
