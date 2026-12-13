
/*
	run_armor_check(a,b)
	args
	a:def_zone - What part is getting hit, if null will check entire body
	b:attack_flag - What type of attack, bullet, laser, energy, melee

	Returns
	0 - no block
	1 - halfblock
	2 - fullblock
*/
/mob/living/proc/run_armor_check(def_zone, attack_flag = MELEE, absorb_text, soften_text, armour_penetration, penetrated_text)
	var/armor = getarmor(def_zone, attack_flag)

	//the if "armor" check is because this is used for everything on /living, including humans
	if(armor && armor < 100 && armour_penetration) // Armor with 100+ protection can not be penetrated for admin items
		armor = max(0, armor - armour_penetration)
		if(penetrated_text)
			to_chat(src, span_userdanger("[penetrated_text]"))
		else
			to_chat(src, span_userdanger("Ваша броня пробита!"))

	if(armor >= 100)
		if(absorb_text)
			to_chat(src, span_userdanger("[absorb_text]"))
		else
			to_chat(src, span_userdanger("Ваша броня поглощает удар!"))
	else if(armor > 0)
		if(soften_text)
			to_chat(src, span_userdanger("[soften_text]"))
		else
			to_chat(src, span_userdanger("Ваша броня смягчает удар!"))
	return armor

//if null is passed for def_zone, then this should return something appropriate for all zones (e.g. area effect damage)
/mob/living/proc/getarmor(def_zone, attack_flag)
	return 0

/mob/living/proc/is_mouth_covered(head_only = FALSE, mask_only = FALSE)
	return FALSE

/mob/living/proc/is_eyes_covered(check_glasses = TRUE, check_head = TRUE, check_mask = TRUE)
	return FALSE

/mob/living/bullet_act(obj/projectile/proj, def_zone)
	var/datum/armor_hit/hit = proj.check_hit_armor(src, def_zone)
	if(!proj.nodamage)
		apply_damage(hit.damage, proj.damage_type, def_zone, hit.blocked)
		if(proj.dismemberment)
			check_projectile_dismemberment(proj, def_zone)
	return proj.on_hit(src, hit.blocked, def_zone)

/mob/living/proc/check_projectile_dismemberment(obj/projectile/P, def_zone)
	return 0

/// As the name suggests, this should be called to apply electric shocks.
/mob/living/proc/electrocute_act(shock_damage, atom/source, siemens_coeff = 1, flags = NONE, jitter_time = 10 SECONDS, stutter_time = 6 SECONDS, stun_duration = 4 SECONDS)
	if(SEND_SIGNAL(src, COMSIG_LIVING_ELECTROCUTE_ACT, shock_damage, source, siemens_coeff, flags) & COMPONENT_LIVING_BLOCK_SHOCK)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_GODMODE)) //godmode
		return FALSE
	shock_damage *= siemens_coeff
	if(!(flags & SHOCK_IGNORE_IMMUNITY))
		if((flags & SHOCK_TESLA) && HAS_TRAIT(src, TRAIT_TESLA_SHOCKIMMUNE))
			return FALSE
		if(HAS_TRAIT(src, TRAIT_SHOCKIMMUNE))
			return FALSE
	if(shock_damage < 1)
		return FALSE
	var/is_atom_source = istype(source)
	if(!(flags & SHOCK_ILLUSION))
		apply_damage(shock_damage, BURN, spread_damage = TRUE)
		if(getFireLoss() > 100)
			add_shared_particles(/particles/smoke/burning)
			addtimer(CALLBACK(src, TYPE_PROC_REF(/atom/movable, remove_shared_particles), /particles/smoke/burning), 10 SECONDS)
		if(shock_damage > 200)
			visible_message(
				span_danger("[capitalize(is_atom_source? source.declent_ru(NOMINATIVE) : "[source]")] поразил электрической дугой [declent_ru(ACCUSATIVE)]!"),
				span_userdanger("Электрическая дуга от [is_atom_source? source.declent_ru(GENITIVE) : "[source]" ] вспыхивает и убивает вас!"),
				span_italics("Вы слышите треск, похожий на молнию!")
			)
			playsound(loc, 'sound/effects/eleczap.ogg', 50, TRUE, -1)
			explosion(loc, devastation_range = -1, heavy_impact_range = 0, light_impact_range = 2, flash_range = 2, cause = "[name] over electrocuted by [source]")
	else
		apply_damage(shock_damage, STAMINA)
	if(!(flags & SHOCK_SUPPRESS_MESSAGE))
		visible_message(
			span_danger("[capitalize(is_atom_source? source.declent_ru(NOMINATIVE) : "[source]")] ударил[is_atom_source? GEND_A_O_I(source) : ""] током [declent_ru(ACCUSATIVE)]!"),
			span_userdanger("Вы чувствуете как через ваше тело проходит электрический разряд!"),
			span_hear("Вы слышите громкий электрический треск."),
		)
	return shock_damage

/mob/living/blob_vore_act(obj/structure/blob/special/core/voring_core)
	. = ..()
	if(HAS_TRAIT(src, TRAIT_BLOB_ZOMBIFIED) || QDELETED(src))
		return FALSE
	if(stat == DEAD)
		forceMove(voring_core)

/mob/living/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_CONTENTS)
		return
	severity += get_emp_protection()
	for(var/obj/inside in contents)
		inside.emp_act(severity)

/mob/living/proc/get_emp_protection()
	return emp_protection

/obj/item/proc/get_volume_by_throwforce_and_or_w_class()
	if(throwforce && w_class)
		return clamp((throwforce + w_class) * 5, 30, 100)// Add the item's throwforce to its weight class and multiply by 5, then clamp the value between 30 and 100
	else if(w_class)
		return clamp(w_class * 8, 20, 100) // Multiply the item's weight class by 8, then clamp the value between 20 and 100
	else
		return 0

/mob/living/proc/thrown_impact_zone(datum/thrownthing/flight)
	var/mob/thrower = flight?.get_thrower()
	if(!thrower || !flight.target_zone || (flight.initial_target ? flight.initial_target.resolve() != src : flight.target_turf != get_turf(src)))
		return scattered_hit_zone()
	return roll_aimed_zone(thrower, flight.target_zone, /datum/skill/combat/melee, get_dist(flight.starting_turf, src))

/**
 * This proc handles being hit by a thrown atom.
 */
/mob/living/hitby(atom/movable/AM, skipcatch, hitpush = TRUE, blocked = FALSE, datum/thrownthing/throwingdatum)
	if(!isitem(AM))
		playsound(loc, 'sound/weapons/genhit.ogg', 50, TRUE, -1) //Item sounds are handled in the item itself
		return ..()

	var/obj/item/thrown_item = AM
	var/zone = thrown_impact_zone(throwingdatum)
	// Resolve the part once, including for items which can embed without brute trauma.
	var/mob/living/carbon/human/patient = src
	var/check_after_armor = ishuman(src) && patient.uses_field_trauma() && thrown_item.damtype == BRUTE && thrown_item.throwforce > 0
	if(!blocked && !check_after_armor && ishuman(src) && locateUID(thrown_item.thrownby) != src && patient.try_embed_thrown_item(thrown_item, throwingdatum, zone))
		hitpush = FALSE
		skipcatch = TRUE
	var/nosell_hit = SEND_SIGNAL(thrown_item, COMSIG_MOVABLE_IMPACT_ZONE, src, zone, throwingdatum) // TODO: find a better way to handle hitpush and skipcatch for humans
	if(nosell_hit)
		skipcatch = TRUE
		hitpush = FALSE

	if(blocked)
		return TRUE

	var/mob/thrower = locateUID(thrown_item.thrownby)
	if(thrower)
		add_attack_logs(thrower, src, "Hit with thrown [thrown_item]", !thrown_item.throwforce ? ATKLOG_ALMOSTALL : null) // Only message if the person gets damages
	if(nosell_hit)
		return ..()

	visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] получа[PLUR_ET_YUT(src)] удар [thrown_item.declent_ru(INSTRUMENTAL)]."),
					span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] получа[PLUR_ET_YUT(src)] удар [thrown_item.declent_ru(INSTRUMENTAL)]."))

	if(!thrown_item.throwforce)
		return

	var/datum/armor_hit/hit = resolve_attack_armor(thrown_item.throwforce, thrown_item.damtype, zone, MELEE, thrown_item.armour_penetration, thrown_item.get_impact_force(thrown_item.throwforce))
	var/sharp = thrown_item.sharp
	if(check_after_armor)
		if(hit.stopped_by_armor)
			sharp = FALSE
		else if(hit.remaining_damage() > 0 && thrower != src && patient.try_embed_thrown_item(thrown_item, throwingdatum, zone))
			hitpush = FALSE
			skipcatch = TRUE
	apply_damage(hit.damage, thrown_item.damtype, zone, hit.blocked, sharp, thrown_item)

	if(QDELETED(src)) //Damage can delete the mob.
		return

	return ..()

/**
 * Proc that checks if our mob is strong enough to prevent mecha melee attacks from pushing and paralyzing
 */
/mob/living/proc/is_strong()
	return FALSE

/mob/living/mech_melee_attack(obj/mecha/mech, obj/item/mecha_parts/mecha_equipment/selected_module = null)
	if(mech.occupant.a_intent == INTENT_HARM)
		if(HAS_TRAIT(mech.occupant, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
			to_chat(mech.occupant, span_warning("Вы не хотите навредить живым существам!"))
			return
		mech.do_attack_animation(src, used_item = selected_module)
		if(mech.damtype == BRUTE && !is_strong())
			step_away(src, mech, 15)
		switch(mech.damtype)
			if(BRUTE)
				if(!is_strong())
					Weaken(3 SECONDS)
				take_overall_damage(rand(mech.force / 2, mech.force))
				playsound(src, 'sound/weapons/punch4.ogg', 50, TRUE)
			if(FIRE)
				take_overall_damage(0, rand(mech.force / 2, mech.force))
				playsound(src, 'sound/items/welder.ogg', 50, TRUE)
			if(TOX)
				mech.mech_toxin_damage(src)
			else
				return
		mech.occupant_message(span_danger("Вы ударяете [declent_ru(ACCUSATIVE)]."))
		visible_message(span_danger("[DECLENT_RU_CAP(mech, NOMINATIVE)] ударя[PLUR_ET_YUT(mech)] [declent_ru(ACCUSATIVE)]!"), span_userdanger("[DECLENT_RU_CAP(mech, NOMINATIVE)] ударя[PLUR_ET_YUT(mech)] вас!"))
		add_attack_logs(mech.occupant, src, "Mecha-meleed with [mech]")
	else
		if(!is_strong())
			step_away(src, mech)
			add_attack_logs(mech.occupant, src, "Mecha-pushed with [mech]", ATKLOG_ALL)
			mech.occupant_message(span_warning("Вы толкаете [declent_ru(ACCUSATIVE)] в сторону."))
			visible_message(span_warning("[DECLENT_RU_CAP(mech, NOMINATIVE)] отталкива[PLUR_ET_YUT(mech)] [declent_ru(ACCUSATIVE)] в сторону."))
		else
			mech.occupant_message(span_warning("Вы пытаетесь оттолкнуть [declent_ru(ACCUSATIVE)] в сторону, но это не срабатывает."))
			visible_message(span_warning("[DECLENT_RU_CAP(mech, NOMINATIVE)] безуспешно пытается оттолкнуть [declent_ru(ACCUSATIVE)] в сторону."))

//Mobs on Fire
/mob/living/proc/IgniteMob()
	if(fire_stacks > 0 && !on_fire)
		if(HAS_TRAIT(src, TRAIT_NO_FIRE))
			return FALSE
		on_fire = TRUE
		visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] загора[PLUR_ET_YUT(src)]ся!"), span_userdanger("Вы загораетесь!"))
		set_light_range(light_range + 3)
		set_light_color("#ED9200")
		throw_alert("fire", /atom/movable/screen/alert/fire)
		update_fire()
		SEND_SIGNAL(src, COMSIG_LIVING_IGNITED)
		return TRUE
	return FALSE

/mob/living/proc/ExtinguishMob()
	if(!on_fire)
		return

	on_fire = FALSE
	fire_stacks = 0
	set_light_range(max(0,light_range - 3))
	set_light_color(initial(light_color))
	clear_alert("fire")
	update_fire()

/mob/living/proc/update_fire()
	return

/mob/living/proc/adjust_fire_stacks(add_fire_stacks) //Adjusting the amount of fire_stacks we have on person
	SEND_SIGNAL(src, COMSIG_MOB_ADJUST_FIRE)
	fire_stacks = clamp(fire_stacks + add_fire_stacks, -20, 20)
	var/datum/status_effect/stacking/wet/wet_effect = has_status_effect(/datum/status_effect/stacking/wet)
	wet_effect?.combine_wet_and_fire()
	if(on_fire && fire_stacks <= 0)
		ExtinguishMob()

/**
 * Burns a mob and slowly puts the fires out. Returns TRUE if the mob is on fire
 */
/mob/living/proc/handle_fire()
	if(fire_stacks < 0) //If we've doused ourselves in water to avoid fire, dry off slowly
		fire_stacks = min(0, fire_stacks + 1)//So we dry ourselves back to default, nonflammable.
	if(!on_fire)
		return FALSE
	if(fire_stacks > 0)
		adjust_fire_stacks(-0.1) //the fire is slowly consumed
		for(var/obj/item/clothing/C in contents)
			C.catch_fire()
	else
		ExtinguishMob()
		return FALSE
	var/turf/location = get_turf(src)
	var/datum/gas_mixture/gas = location?.get_air() // Check if we're standing in an oxygenless environment
	if(!gas || gas.moles[/datum/gas/oxygen] < 1)
		ExtinguishMob() //If there's no oxygen in the tile we're on, put out the fire
		return FALSE
	location.hotspot_expose(700, 10)
	SEND_SIGNAL(src, COMSIG_LIVING_FIRE_TICK)
	return TRUE

/mob/living/proc/WetMob(wet_type = /datum/status_effect/stacking/wet)
	var/datum/status_effect/stacking/wet/effect = has_status_effect(wet_type)
	return effect?.WetMob()

/mob/living/proc/adjust_wet_stacks(add_wet_stacks, wet_type = /datum/status_effect/stacking/wet) //Adjusting the amount of fire_stacks we have on person
	var/datum/status_effect/stacking/wet/effect = has_status_effect(wet_type)
	if(effect)
		effect.add_stacks(add_wet_stacks)
	else
		apply_status_effect(wet_type, add_wet_stacks)

/mob/living/proc/DryMob(wet_type = /datum/status_effect/stacking/wet)
	var/datum/status_effect/stacking/wet/effect = has_status_effect(wet_type)
	return effect?.DryMob()

/// Returns the amount of wet stacks on this mob, or 0 if it is dry.
/mob/living/proc/get_wet_stacks(wet_type = /datum/status_effect/stacking/wet)
	var/datum/status_effect/stacking/wet/effect = has_status_effect(wet_type)
	return effect?.stacks || 0

/mob/living/fire_act(exposed_temperature, exposed_volume)
	..()
	adjust_fire_stacks(3)
	IgniteMob()

//Share fire evenly between the two mobs
//Called in MobBump() and Crossed()
/mob/living/proc/spreadFire(mob/living/L)
	if(!istype(L))
		return
	var/L_old_on_fire = L.on_fire

	if(on_fire) //Only spread fire stacks if we're on fire
		fire_stacks /= 2
		L.fire_stacks += fire_stacks
		if(L.IgniteMob())
			add_attack_logs(src, L, "bumped and set on fire")

	if(L_old_on_fire) //Only ignite us and gain their stacks if they were onfire before we bumped them
		L.fire_stacks /= 2
		fire_stacks += L.fire_stacks
		IgniteMob()

/mob/living/water_act(volume, temperature, source, method = REAGENT_TOUCH)
	. = ..()
	adjust_fire_stacks(-(volume * 0.2))

//This is called when the mob is thrown into a dense turf
/mob/living/proc/turf_collision(turf/T, speed)
	src.take_organ_damage(speed*5)

/mob/living/proc/near_wall(direction, distance=1)
	var/turf/T = get_step(get_turf(src),direction)
	var/turf/last_turf = src.loc
	var/i = 1

	while(i>0 && i<=distance)
		if(T.density) //Turf is a wall!
			return last_turf
		i++
		last_turf = T
		T = get_step(T,direction)

	return 0

/**
 * Called when a mob is grabbing another mob.
 */
/mob/living/proc/grab(mob/living/target)
	if(!istype(target))
		return FALSE
	if(SEND_SIGNAL(src, COMSIG_LIVING_GRAB, target) & COMPONENT_CANCEL_ATTACK_CHAIN)
		return FALSE
	//if(target.check_block(src, 0, "[src]'s grab"))
	//	return FALSE
	target.grabbedby(src)
	return TRUE

/**
 * Called when this mob is grabbed by another mob.
 */
/mob/living/proc/grabbedby(mob/living/grabber, supress_message = FALSE)
	if(grabber == src || anchored || !isturf(grabber.loc) || !(grabber.mobility_flags & MOBILITY_PULL))
		return FALSE

	// This if-statement checks if the user is horizontal, and if the user either has no martial art, or has judo, drunk fighting or krav, in which case it should also fail
	if(IS_HORIZONTAL(grabber) && (!grabber.mind.martial_art || !grabber.mind.martial_art.can_horizontally_grab))
		to_chat(grabber, span_warning("Вам не удаётся взять [declent_ru(ACCUSATIVE)] в захват!"))
		return FALSE

	if(!grabber.pulling || grabber.pulling != src)
		return grabber.start_pulling(src, supress_message = supress_message)

	if(!isnull(grabber.pull_hand) && grabber.pull_hand != PULL_WITHOUT_HANDS && grabber.pull_hand != grabber.hand)
		var/previous_grab_state = grabber.grab_state
		. = grabber.start_pulling(src, supress_message = previous_grab_state)
		if(. && previous_grab_state)	// swapping hand with grab results in the same grab state for another hand
			return grippedby(grabber, grab_state_override = previous_grab_state)
		return .

	if(!(status_flags & CANPUSH) || HAS_TRAIT(src, TRAIT_PUSHIMMUNE))
		if(!supress_message)
			to_chat(grabber, span_warning("Вы не можете усилить хватку над [name]!"))
		return FALSE

	if(grabber.grab_state >= GRAB_AGGRESSIVE && (HAS_TRAIT(grabber, TRAIT_PACIFISM) || GLOB.pacifism_after_gt))
		if(!supress_message)
			to_chat(grabber, span_warning("Вы не хотите навредить [name]!"))
		return FALSE

	var/result = grippedby(grabber)
	update_incapacitated()

	return result

/// Proc to upgrade a simple pull into a more aggressive grab.
/mob/living/proc/grippedby(mob/living/grabber, grab_state_override)
	if(isnull(grab_state_override) && grabber.grab_state >= grabber.max_grab)
		return FALSE
	if(!isnull(grab_state_override) && grab_state_override > grabber.max_grab)
		return FALSE
	grabber.changeNext_move(CLICK_CD_GRABBING)
	var/sound_to_play = 'sound/weapons/thudswoosh.ogg'
	//if(ishuman(grabber))
	//	var/mob/living/carbon/human/human_grabber = grabber
	//	if(grabber.dna.species.grab_sound)
	//		sound_to_play = grabber.dna.species.grab_sound
	playsound(loc, sound_to_play, 50, TRUE, -1)

	if(isnull(grab_state_override) && grabber.grab_state) //only the first upgrade is instantaneous
		var/old_grab_state = grabber.grab_state
		visible_message(
			span_danger("[grabber.name] начина[PLUR_ET_YUT(grabber)] усиливать хватку над [name]!"),
			span_userdanger("[grabber.name] начина[PLUR_ET_YUT(grabber)] усиливать хватку над Вами!"),
			span_italics("Вы слышите агрессивную возню!"),
			ignored_mobs = grabber,
		)
		to_chat(grabber, span_danger("Вы усиливаете хватку над [name]!"))
		switch(grabber.grab_state)
			if(GRAB_AGGRESSIVE)
				add_attack_logs(grabber, src, "attempted to neck grab", ATKLOG_ALL)
			if(GRAB_NECK)
				add_attack_logs(grabber, src, "attempted to strangle", ATKLOG_ALL)
		CALCULATE_SKILL_MOD(grabber, FISTS_GRAB_MOD, grab_skill_mod)
		if(!do_after(grabber, get_grab_upgrade_time(grabber) * grab_skill_mod, src, DA_IGNORE_USER_LOC_CHANGE|DA_IGNORE_TARGET_LOC_CHANGE|DA_IGNORE_HELD_ITEM, extra_checks = CALLBACK(src, PROC_REF(grab_checks_callback), grabber, old_grab_state), max_interact_count = 1, cancel_on_max = TRUE, cancel_message = span_notice("Вы перестали усиливать захват.")))
			return FALSE
		if(!grab_checks_callback(grabber, old_grab_state))
			return FALSE

	grabber.setGrabState(isnull(grab_state_override) ? grabber.grab_state + 1 : grab_state_override)

	switch(grabber.grab_state)
		if(GRAB_AGGRESSIVE)
			var/add_log = ""
			if(HAS_TRAIT(grabber, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
				visible_message(
					span_danger("[grabber.name] крепко сжима[PLUR_ET_YUT(grabber)] [name]!"),
					span_danger("[grabber.name] крепко сжима[PLUR_ET_YUT(grabber)] Вас!"),
					span_italics("Вы слышите агрессивную возню!"),
					ignored_mobs = grabber,
				)
				to_chat(grabber, span_danger("Вы крепко сжимаете [name]!"))
				add_log = " (pacifist)"
			else
				visible_message(
					span_danger("[grabber.name] агрессивно хвата[PLUR_ET_YUT(grabber)] [name]!"),
					span_danger("[grabber.name] агрессивно хвата[PLUR_ET_YUT(grabber)] Вас!"),
					span_italics("Вы слышите агрессивную возню!"),
					ignored_mobs = grabber,
				)
				to_chat(grabber, span_danger("Вы агрессивно хватаете [name]!"))
			add_attack_logs(grabber, src, "grabbed aggressively[add_log]", ATKLOG_ALL)
		if(GRAB_NECK)
			add_attack_logs(grabber, src, "grabbed (neck grab)", ATKLOG_ALL)
			visible_message(
				span_danger("[grabber.name] хвата[PLUR_ET_YUT(grabber)] [name] за шею!"),
				span_userdanger("[grabber.name] хвата[PLUR_ET_YUT(grabber)] Вас за шею!"),
				span_italics("Вы слышите агрессивную возню!"),
				ignored_mobs = grabber,
			)
			to_chat(grabber, span_danger("Вы хватаете [name] за шею!"))
			if(!buckled && !HAS_TRAIT(src, TRAIT_FORCE_GRASPED))
				Move(grabber.loc)
		if(GRAB_KILL)
			add_attack_logs(grabber, src, "strangled (kill grab)", ATKLOG_ALL)
			visible_message(
				span_danger("[grabber.name] душ[PLUR_IT_AT(grabber)] [name]!"),
				span_userdanger("[grabber.name] душ[PLUR_IT_AT(grabber)] Вас!"),
				span_italics("Вы слышите агрессивную возню!"),
				ignored_mobs = grabber,
			)
			to_chat(grabber, span_danger("Вы душите [name]!"))
			if(!buckled && !HAS_TRAIT(src, TRAIT_FORCE_GRASPED))
				Move(grabber.loc)
	grabber.set_pull_offsets(src, grabber.grab_state)
	return TRUE

/// Addtitional checks for do_after.
/mob/living/proc/grab_checks_callback(mob/living/grabber, old_grab_state)
	return grabber.pulling && grabber.pulling == src && grabber.grab_state == old_grab_state && isturf(grabber.loc) && isturf(loc)

/// Used to override grab upgrade speed.
/mob/living/proc/get_grab_upgrade_time(mob/living/grabber)
	if(!grabber.mind)
		return GRAB_UPGRADE_TIME

	var/datum/antagonist/vampire/vampire = grabber.mind.has_antag_datum(/datum/antagonist/vampire)
	var/datum/vampire_passive/upgraded_grab/vampire_grab = vampire?.get_ability(/datum/vampire_passive/upgraded_grab)
	if(vampire_grab)
		return vampire_grab.grab_speed

	CALCULATE_SKILL_MOD(src, GRAB_SPEED_MODIFIERS, mod)
	var/normal_grab_update_time = GRAB_UPGRADE_TIME * mod
	return isnull(grabber.mind?.martial_art?.grab_speed) ? normal_grab_update_time : grabber.mind.martial_art.grab_speed

/mob/living/attack_slime(mob/living/simple_animal/slime/M)
	if(!SSticker)
		to_chat(M, "Вы не можете нападать на людей, пока игра не началась.")
		return

	if(M.buckled)
		if(M in buckled_mobs)
			M.Feedstop()
		return // can't attack while eating!

	if(HAS_TRAIT(src, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		to_chat(M, span_warning("Вы не хотите никому навредить!"))
		return FALSE

	if(stat != DEAD)
		add_attack_logs(M, src, "Slime'd")
		M.do_attack_animation(src)
		visible_message(
			span_danger("[DECLENT_RU_CAP(M, NOMINATIVE)] поглоща[PLUR_ET_YUT(M)] [declent_ru(ACCUSATIVE)]!"),
			span_userdanger("[M.declent_ru(NOMINATIVE)] поглоща[PLUR_ET_YUT(M)] вас!"))
		return TRUE

/mob/living/attack_animal(mob/living/simple_animal/M)
	M.face_atom(src)
	if((M.a_intent == INTENT_HELP && M.ckey) || M.melee_damage_upper == 0)
		if(!M.friendly)
			return FALSE
		M.custom_emote(EMOTE_VISIBLE, "[M.friendly] [declent_ru(ACCUSATIVE)].")
		return FALSE
	if(HAS_TRAIT(M, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		to_chat(M, span_warning("Вы не хотите никому навредить!"))
		return FALSE

	if(M.attack_sound)
		playsound(loc, M.attack_sound, 50, TRUE, 1)
	M.do_attack_animation(src)
	visible_message(span_danger("[DECLENT_RU_CAP(M, NOMINATIVE)] [M.attacktext] [declent_ru(ACCUSATIVE)]!"), \
					span_userdanger("[DECLENT_RU_CAP(M, NOMINATIVE)] [M.attacktext] [declent_ru(ACCUSATIVE)]!"))
	add_attack_logs(M, src, "Animal attacked")
	SEND_SIGNAL(src, COMSIG_SIMPLE_ANIMAL_ATTACKEDBY, M)
	return TRUE

/mob/living/attack_larva(mob/living/carbon/alien/larva/L)
	switch(L.a_intent)
		if(INTENT_HELP)
			visible_message(span_notice("[L.declent_ru(NOMINATIVE)] тр[PLUR_YOT_UT(L)]ся головой о [declent_ru(ACCUSATIVE)]."))
			return FALSE

		else
			if(HAS_TRAIT(L, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
				to_chat(L, span_warning("Вы не хотите никому навредить!"))
				return FALSE

			L.do_attack_animation(src)
			if(prob(90))
				add_attack_logs(L, src, "Larva attacked")
				visible_message(span_danger("[DECLENT_RU_CAP(L, NOMINATIVE)] куса[PLUR_ET_YUT(L)] [declent_ru(ACCUSATIVE)]!"), \
						span_userdanger("[DECLENT_RU_CAP(L, NOMINATIVE)] куса[PLUR_ET_YUT(L)] [declent_ru(ACCUSATIVE)]!"))
				playsound(loc, 'sound/weapons/bite.ogg', 50, TRUE, -1)
				return TRUE
			else
				visible_message(span_danger("[DECLENT_RU_CAP(L, NOMINATIVE)] пыта[PLUR_ET_YUT(L)]ся укусить [declent_ru(ACCUSATIVE)]!"), \
					span_userdanger("[DECLENT_RU_CAP(L, NOMINATIVE)] пыта[PLUR_ET_YUT(L)]ся укусить [declent_ru(ACCUSATIVE)]!"))
	return FALSE

/mob/living/attack_alien(mob/living/carbon/alien/humanoid/M)
	SEND_SIGNAL(src, COMSIG_MOB_ATTACK_ALIEN, M)
	switch(M.a_intent)
		if(INTENT_HELP)
			visible_message(span_notice("[M.declent_ru(NOMINATIVE)] глад[PLUR_IT_YAT(M)] [declent_ru(ACCUSATIVE)] своей серповидной рукой."))
			return FALSE
		if(INTENT_GRAB)
			grabbedby(M)
			return FALSE
		if(INTENT_HARM)
			if(HAS_TRAIT(M, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
				to_chat(M, span_warning("Вы не хотите никому навредить!"))
				return FALSE
			M.do_attack_animation(src)
			return TRUE
		if(INTENT_DISARM)
			M.do_attack_animation(src, ATTACK_EFFECT_DISARM)
			return TRUE

/mob/living/proc/cult_self_harm(damage)
	return FALSE

/mob/living/RangedAttack(atom/A, params) //Player firing
	if(HAS_TRAIT(src, TRAIT_PACIFISM) || GLOB.pacifism_after_gt)
		return
	if(dirslash_enabled && a_intent != INTENT_HELP)
		var/turf/turf_attacking = get_step(src, get_compass_dir(src, A))
		if(turf_attacking)
			var/mob/living/target = locate() in turf_attacking
			if(target && Adjacent(target))
				changeNext_move(CLICK_CD_MELEE)
				return UnarmedAttack(target, TRUE)
	return ..()

/mob/living/shove_impact(mob/living/target, mob/living/attacker)
	if(body_position == LYING_DOWN)
		return FALSE
	add_attack_logs(attacker, target, "pushed into [src]", ATKLOG_ALL)
	playsound(src, 'sound/weapons/punch1.ogg', 50, TRUE)
	target.Knockdown(1 SECONDS) // knock them both down
	Knockdown(1 SECONDS)
	return TRUE

/mob/living/attack_basic_mob(mob/living/basic/user)
	if(user.melee_damage == 0)
		if(user != src)
			visible_message(span_notice("[user] [user.friendly_verb_continuous] [declent_ru(ACCUSATIVE)]!"), \
				span_notice("[user] [user.friendly_verb_continuous] вас!"))
			to_chat(user, span_notice("Вы [user.friendly_verb_simple] [declent_ru(ACCUSATIVE)]!"))
		return FALSE
	if(GLOB.pacifism_after_gt || HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("Вы не хотите никому вредить."))
		return FALSE

	if(user.attack_sound)
		playsound(loc, user.attack_sound, 50, TRUE, 1)
	user.do_attack_animation(src)
	visible_message(span_danger("[user] [user.attack_verb_continuous] [declent_ru(ACCUSATIVE)]!"), \
					span_userdanger("[user] [user.attack_verb_continuous] вас!"))
	to_chat(user, span_danger("Вы [user.attack_verb_simple] [declent_ru(ACCUSATIVE)]!"))
	add_attack_logs(user, src, "атаковал")
	return TRUE

/mob/living/handle_flamer_fire(obj/flamer_fire/fire, damage, delta_time)
	. = ..()
	fire.set_on_fire(src)

/mob/living/handle_flamer_fire_crossed(obj/flamer_fire/fire)
	. = ..()
	fire.set_on_fire(src)
