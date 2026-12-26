/mob/living/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/movetype_handler)
	register_init_signals()
	var/datum/atom_hud/data/human/medical/advanced/medhud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	medhud.add_atom_to_hud(src)
	faction += PERSONAL_FACTION(src)
	determine_move_and_pull_forces()
	gravity_setup()
	if(unique_name)
		set_name()
	if(ventcrawler_trait)
		var/static/list/ventcrawler_sanity = list(
			TRAIT_VENTCRAWLER_ALWAYS,
			TRAIT_VENTCRAWLER_NUDE,
			TRAIT_VENTCRAWLER_ALIEN,
		)
		if(ventcrawler_trait in ventcrawler_sanity)
			ADD_TRAIT(src, ventcrawler_trait, INNATE_TRAIT)
		else
			stack_trace("Mob [type] has improper ventcrawler_trait value.")

	if(mobility_flags & MOBILITY_REST)
		ASSIGN_GAME_VERB(src, /mob/living, toggle_resting)
		if(!density)	// we want undense mobs to stay undense when they stop resting
			ADD_TRAIT(src, TRAIT_UNDENSE, INNATE_TRAIT)

	if(length(weather_immunities))
		add_traits(weather_immunities, INNATE_TRAIT)

	register_context()

	GLOB.mob_living_list += src

/mob/living/Destroy()
	if(leaned_object)
		stop_leaning()
	for(var/s in ownedSoullinks)
		var/datum/soullink/S = s
		S.ownerDies(FALSE)
		qdel(s) //If the owner is destroy()'d, the soullink is destroy()'d
	ownedSoullinks = null
	for(var/s in sharedSoullinks)
		var/datum/soullink/S = s
		S.sharerDies(FALSE)
		S.removeSoulsharer(src) //If a sharer is destroy()'d, they are simply removed
	sharedSoullinks = null
	remove_from_all_data_huds()
	now_pushing = null
	if(LAZYLEN(status_effects))
		for(var/s in status_effects)
			var/datum/status_effect/S = s
			if(S.on_remove_on_mob_delete) //the status effect calls on_remove when its mob is deleted
				qdel(S)
			else
				S.be_replaced()
	GLOB.mob_living_list -= src
	remove_from_respawnable_list()
	QDEL_NULL(middleClickOverride)
	if(mind?.current == src)
		mind.current = null
	return ..()

// Used to determine the forces dependend on the mob size
// Will only change the force if the force was not set in the mob type itself
/mob/living/proc/determine_move_and_pull_forces()
	var/value
	switch(mob_size)
		if(MOB_SIZE_TINY)
			value = MOVE_FORCE_EXTREMELY_WEAK
		if(MOB_SIZE_SMALL)
			value = MOVE_FORCE_WEAK
		if(MOB_SIZE_HUMAN)
			value = MOVE_FORCE_NORMAL
		if(MOB_SIZE_LARGE)
			value = MOVE_FORCE_NORMAL // For now
	if(!move_force)
		move_force = value
	if(!pull_force)
		pull_force = value
	if(!move_resist)
		move_resist = value

/mob/living/prepare_huds()
	..()
	prepare_data_huds()

/mob/living/proc/prepare_data_huds()
	med_hud_set_health()
	med_hud_set_status()

/mob/living/ghostize(can_reenter_corpse = 1)
	. = ..()
	SEND_SIGNAL(src, COMSIG_LIVING_GHOSTIZED)

/mob/living/proc/OpenCraftingMenu()
	return

/mob/living/IsLying()
	return body_position == LYING_DOWN

/mob/living/onZImpact(turf/impacted_turf, levels, impact_flags = NONE)
	if(!isopenspaceturf(impacted_turf))
		impact_flags |= ZImpactDamage(impacted_turf, levels)

	return ..()

/**
 * Called when this mob is receiving damage from falling
 *
 * * impacted_turf - the turf we are falling onto
 * * levels - the number of levels we are falling
 */
/mob/living/proc/ZImpactDamage(turf/impacted_turf, levels)
	. = SEND_SIGNAL(src, COMSIG_LIVING_Z_IMPACT, levels, impacted_turf)
	if(. & ZIMPACT_CANCEL_DAMAGE)
		return .

	// If you are incapped, you probably can't brace yourself
	var/can_help_themselves = !INCAPACITATED_IGNORING(src, INCAPABLE_RESTRAINTS)
	if(can_help_themselves)
		var/obj/item/organ/external/wing/bodypart_wing = get_organ(BODY_ZONE_WING)
		if(bodypart_wing && !bodypart_wing.has_fracture()) // wings can soften
			visible_message(
				span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] жёстко приземля[PLUR_ET_YUT(src)]ся на [impacted_turf.declent_ru(ACCUSATIVE)], но оста[PLUR_YOT_YUT(src)]ся невредим[GEND_A_O_Y(src)] после падения."),
				span_notice("Вы жёство приземляетесь на [impacted_turf.declent_ru(ACCUSATIVE)], но остаётесь невредимы."),
			)
			AdjustKnockdown(levels * (4 SECONDS))
			return . | ZIMPACT_NO_MESSAGE

	var/incoming_damage = 25 + (levels - 1) * 50
	var/cat = iscat(src)
	var/functional_legs = TRUE
	var/skip_weaken = FALSE
	if(ishuman(src))
		for(var/zone in list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
			var/obj/item/organ/external/leg = get_organ(zone)
			if(leg && leg.has_fracture())
				functional_legs = FALSE
				break
	// cat check, work only for 1 level fall
	if(levels <= 1 && ((istajaran(src) && functional_legs) || cat) && body_position != LYING_DOWN && can_help_themselves)
		. |= ZIMPACT_NO_MESSAGE|ZIMPACT_NO_SPIN
		skip_weaken = TRUE
		if(cat || HAS_TRAIT(src, TRAIT_DWARF)) // lil' bounce kittens
			visible_message(
				span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] жёстко приземля[PLUR_ET_YUT(src)]ся на [impacted_turf.declent_ru(ACCUSATIVE)], и вскакива[PLUR_ET_YUT(src)] на ноги!"),
				span_notice("Вы жёстко приземляетесь на [impacted_turf.declent_ru(ACCUSATIVE)], и вскакиваете на ноги!"),
			)
			return .
		incoming_damage *= 1.2 // at least no stuns
		visible_message(
			span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] жёстко приземля[PLUR_ET_YUT(src)]ся на [impacted_turf.declent_ru(ACCUSATIVE)] и болезненно вста[PLUR_YOT_YUT(src)] на ноги!"),
			span_userdanger("Вы грубо приземляетесь на [impacted_turf.declent_ru(ACCUSATIVE)] и рефлекторно встаёте на ноги — это больно!"),
		)

	if(body_position != LYING_DOWN)
		var/damage_for_each_leg = round(incoming_damage / 4)
		apply_damage(damage_for_each_leg, BRUTE, BODY_ZONE_L_LEG)
		apply_damage(damage_for_each_leg, BRUTE, BODY_ZONE_R_LEG)
		apply_damage(damage_for_each_leg, BRUTE, BODY_ZONE_PRECISE_L_FOOT)
		apply_damage(damage_for_each_leg, BRUTE, BODY_ZONE_PRECISE_R_FOOT)
	else
		apply_damage(incoming_damage, BRUTE)

	if(skip_weaken)
		return

	if(levels > 1)
		if(prob(50))
			emote("scream") //for fun
		AdjustWeakened(levels * 5 SECONDS)
		return
	// fall to 1 level
	AdjustKnockdown(5 SECONDS)
	return . |= ZIMPACT_NO_SPIN

// Generic Bump(). Override MobBump() and ObjBump() instead of this.
/mob/living/Bump(atom/bumped_atom)
	. = ..()
	if(.) // we were thrown onto something
		return .
	if(buckled || now_pushing)
		return .
	if(isliving(bumped_atom))
		if(MobBump(bumped_atom))
			return .
	else if(isobj(bumped_atom))
		if(ObjBump(bumped_atom))
			return .
	if(ismovable(bumped_atom))
		if(PushAM(bumped_atom, move_force))
			return .

//Called when we bump into a mob
/mob/living/proc/MobBump(mob/living/bumped_mob)
	// even if we don't push/swap places, we "touched" them, so spread fire
	spreadFire(bumped_mob)
	SEND_SIGNAL(src, COMSIG_LIVING_MOB_BUMP, bumped_mob)

	if(get_confusion() && get_disoriented())
		Weaken(1 SECONDS)
		take_organ_damage(rand(5, 10))
		bumped_mob.Weaken(1 SECONDS)
		bumped_mob.take_organ_damage(rand(5, 10))
		visible_message(
			span_danger("[name] вреза[PLUR_ET_YUT(src)]ся в [bumped_mob.declent_ru(ACCUSATIVE)], сбивая друг друга с ног!"),
			span_userdanger("Вы жестко врезаетесь в [bumped_mob.declent_ru(ACCUSATIVE)]!"),
		)
		playsound(src, 'sound/weapons/punch1.ogg', 50, TRUE)
		return TRUE

	// no pushing if we're already pushing past something
	if(now_pushing)
		return TRUE

	// spread diseases
	for(var/datum/disease/virus/virus in diseases)
		virus.Contract(bumped_mob, act_type = CONTACT, need_protection_check = TRUE)

	for(var/datum/disease/virus/virus in bumped_mob.diseases)
		virus.Contract(src, act_type = CONTACT, need_protection_check = TRUE)

	if(bumped_mob.pulledby && bumped_mob.pulledby != src && HAS_TRAIT(bumped_mob, TRAIT_RESTRAINED))
		if(!(world.time % 5))
			to_chat(src, span_warning("[bumped_mob.declent_ru(NOMINATIVE)] сопротивляется, вы не можете пройти!"))
		return TRUE

	if(isliving(bumped_mob.pulling) && HAS_TRAIT(bumped_mob.pulling, TRAIT_RESTRAINED))
		if(!(world.time % 5))
			to_chat(src, span_warning("[bumped_mob.declent_ru(NOMINATIVE)] сопротивляется, вы не можете пройти!"))
		return TRUE

	if(moving_diagonally) //no mob swap during diagonal moves.
		return TRUE

	if(has_status_effect(STATUS_EFFECT_UNBALANCED))
		// Don't swap while being shoved by air.
		return TRUE

	// if bumped mob is anchored or we are pulling dense object, lets just skip to pushing
	if(bumped_mob.anchored || (isobj(pulling) && pulling.density))
		return FALSE

	// if bumped mob pulling dense object we will check their pull dir
	// no swaps no pushes if object is one tile away in front of our direction
	if(isobj(bumped_mob.pulling) && bumped_mob.pulling.density && (dir & get_dir(bumped_mob, bumped_mob.pulling)))
		return TRUE

	if(!bumped_mob.buckled && !bumped_mob.has_buckled_mobs())
		var/mob_swap = FALSE
		// can't swap with immovable objects unless they help us
		var/too_strong = (move_force < bumped_mob.move_resist)
		// the puller can always swap with their pullee
		if(bumped_mob.pulledby == src && !too_strong)
			mob_swap = TRUE
		// can't swap or push mobs in neck grab
		else if(\
			(bumped_mob.pulling && bumped_mob.grab_state >= GRAB_NECK) || \
			(bumped_mob.pulledby && bumped_mob.pulledby.grab_state >= GRAB_NECK))
			return TRUE
		// restrained people act if they were on 'help' intent to prevent a person being pulled from being separated from their puller
		else if(\
			((HAS_TRAIT(bumped_mob, TRAIT_RESTRAINED) && !too_strong) || bumped_mob.a_intent == INTENT_HELP) && \
			(HAS_TRAIT(src, TRAIT_RESTRAINED) || a_intent == INTENT_HELP))
			mob_swap = TRUE

		if(mob_swap)
			//switch our position with bumped_mob
			if(loc && !loc.Adjacent(bumped_mob.loc))
				return TRUE

			now_pushing = bumped_mob
			var/oldloc = loc
			var/oldbumpedloc = bumped_mob.loc

			// we give PASSMOB to both mobs to avoid bumping other mobs during swap.
			var/bumped_mob_passmob = (bumped_mob.pass_flags & PASSMOB)
			var/src_passmob = (pass_flags & PASSMOB)
			bumped_mob.pass_flags |= PASSMOB
			pass_flags |= PASSMOB

			var/move_failed = FALSE
			// its important that we move first in case of pulled dense objects
			if(!Move(oldbumpedloc) || !bumped_mob.Move(oldloc))
				bumped_mob.forceMove(oldbumpedloc)
				forceMove(oldloc)
				move_failed = TRUE
			if(!src_passmob)
				pass_flags &= ~PASSMOB
			if(!bumped_mob_passmob)
				bumped_mob.pass_flags &= ~PASSMOB

			now_pushing = null

			if(!move_failed)
				return TRUE

	// okay, so we didn't switch. but should we push?
	// not if he's not CANPUSH of course
	if(!(bumped_mob.status_flags & CANPUSH) || HAS_TRAIT(bumped_mob, TRAIT_PUSHIMMUNE))
		return TRUE

//Called when we bump into an obj
/mob/living/proc/ObjBump(obj/object)
	if(get_confusion() && get_disoriented())
		Weaken(1 SECONDS)
		take_organ_damage(rand(5, 10))
		visible_message(
			span_danger("[name] вреза[PLUR_ET_YUT(src)]ся в [object.declent_ru(ACCUSATIVE)]!"),
			span_userdanger("Вы жестко врезаетесь в [object.declent_ru(ACCUSATIVE)]!"),
		)
		playsound(src, 'sound/weapons/punch1.ogg', 50, TRUE)

/// Called when we want to push an atom/movable
/mob/living/proc/PushAM(atom/movable/AM, force = move_force)
	if(now_pushing || QDELETED(AM))
		return
	if(moving_diagonally) // no pushing during diagonal moves
		return
	if(!client && (mob_size < MOB_SIZE_SMALL))
		return
	if(SEND_SIGNAL(AM, COMSIG_MOVABLE_BUMP_PUSHED, src, force) & COMPONENT_NO_PUSH)
		return
	now_pushing = AM
	SEND_SIGNAL(src, COMSIG_LIVING_PUSHING_MOVABLE, AM)
	var/dir_to_target = get_dir(src, AM)

	// If there's no dir_to_target then the player is on the same turf as the atom they're trying to push.
	// This can happen when a player is stood on the same turf as a directional window. All attempts to push the window
	// will fail as get_dir will return 0 and the player will be unable to move the window when it should be pushable.
	// In this scenario, we will use the facing direction of the /mob/living attempting to push the atom as a fallback.
	if(!dir_to_target)
		dir_to_target = dir

	var/push_anchored = FALSE
	if((AM.move_resist * MOVE_FORCE_CRUSH_RATIO) <= force)
		if(move_crush(AM, move_force, dir_to_target))
			push_anchored = TRUE

	// trigger move_crush and/or force_push regardless of if we can push it normally
	if((AM.move_resist * MOVE_FORCE_FORCEPUSH_RATIO) <= force)
		if(force_push(AM, move_force, dir_to_target, push_anchored))
			push_anchored = TRUE

	var/pushing_mob = isliving(AM)
	var/mob/living/mob_to_push = AM
	if(pushing_mob)
		// we cannot push mobs into dense objects behind them
		var/turf/turf_to_check = get_step(mob_to_push, dir)
		if(!turf_to_check || turf_to_check.density)
			now_pushing = null
			return
		var/border_dir = get_dir(turf_to_check, mob_to_push)
		for(var/atom/movable/thing as anything in turf_to_check)
			if(!thing.CanPass(mob_to_push, border_dir))
				now_pushing = null
				return
		var/atom/movable/mob_buckle = mob_to_push.buckled
		// If we can't pull them because of what they're buckled to, make sure we can push the thing they're buckled to instead.
		// If neither are true, we're not pushing anymore.
		if(mob_buckle && (mob_buckle.buckle_prevents_pull || (force < (mob_buckle.move_resist * MOVE_FORCE_PUSH_RATIO))))
			now_pushing = null
			return

	if((AM.anchored && !push_anchored) || (force < (AM.move_resist * MOVE_FORCE_PUSH_RATIO)))
		now_pushing = null
		return

	if(is_window(AM))
		var/obj/structure/window/window = AM
		if(window.fulltile)
			for(var/obj/structure/window/win in get_step(window, dir_to_target))
				now_pushing = null
				return

	if(pulling == AM)
		stop_pulling()

	var/current_dir
	if(pushing_mob)
		current_dir = AM.dir
	var/list/old_locs = AM.anchored ? AM.locs.Copy() : null
	if(AM.Move(get_step(AM.loc, dir_to_target), dir_to_target))
		// Anchored things can be holding back air, and most don't expect to get moved.
		if(AM.anchored)
			AM.move_update_air(old_locs)
		AM.add_fingerprint(src)
		Move(get_step(loc, dir_to_target), dir_to_target)
		if(pushing_mob && mob_to_push.buckled)
			mob_to_push.buckled.set_glide_size(glide_size)
		else
			AM.set_glide_size(glide_size)
	if(current_dir)
		if(pushing_mob && mob_to_push.buckled)
			mob_to_push.buckled.setDir(current_dir)
		else
			AM.setDir(current_dir)
	now_pushing = null

/mob/living/proc/can_track(mob/living/user)
	//basic fast checks go first. When overriding this proc, I recommend calling ..() at the end.
	var/turf/source_turf = get_turf(src)
	if(!source_turf)
		return FALSE

	if(!is_level_reachable(source_turf.z))
		return FALSE

	if(!isnull(user) && src == user)
		return FALSE

	if(invisibility || alpha == 0)//cloaked
		return FALSE

	if(HAS_TRAIT(src, TRAIT_AI_UNTRACKABLE))
		return FALSE

	// Now, are they viewable by a camera? (This is last because it's the most intensive check)
	if(!near_camera(src))
		return FALSE

	return TRUE

/mob/living/can_perform_action(atom/target, action_bitflags)
	if(!istype(target))
		CRASH("Missing target arg for can_perform_action")

	if(stat != CONSCIOUS)
		to_chat(src, span_warning("Вы ещё не совсем осознаёте происходящее!"))
		return FALSE

	if(!(interaction_flags_atom & INTERACT_ATOM_IGNORE_INCAPACITATED))
		var/ignore_flags = NONE
		if(interaction_flags_atom & INTERACT_ATOM_IGNORE_RESTRAINED)
			ignore_flags |= INCAPABLE_RESTRAINTS

		if(!(interaction_flags_atom & INTERACT_ATOM_CHECK_GRAB))
			ignore_flags |= INCAPABLE_GRAB

		if(INCAPACITATED_IGNORING(src, ignore_flags))
			to_chat(src, span_warning("Вы сейчас недееспособны!"))
			return FALSE

	// If the MOBILITY_UI bitflag is not set it indicates the mob's hands are cutoff, blocked, or handcuffed
	// Note - AI's and borgs have the MOBILITY_UI bitflag set even though they don't have hands
	// Also if it is not set, the mob could be incapcitated, knocked out, unconscious, asleep, EMP'd, etc.
	if(!(mobility_flags & MOBILITY_UI) && !(action_bitflags & ALLOW_RESTING))
		to_chat(src, span_warning("Вы недостаточно подвижны для этого!"))
		return FALSE

	// NEED_HANDS is already checked by MOBILITY_UI for humans so this is for silicons
	if(action_bitflags & NEED_HANDS)
		if(HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
			to_chat(src, span_warning("Ваши руки заблокированы для этого действия!"))
			return FALSE
		if(!usable_hands) // almost redundant if it weren't for mobs
			to_chat(src, span_warning("У вас нет рук для этого действия!"))
			return FALSE

	if(!(action_bitflags & ALLOW_PAI) && ispAI(src))
		to_chat(src, span_warning("Ваш голокорпус не позволяет это сделать!"))
		return FALSE

	if(!(action_bitflags & BYPASS_ADJACENCY) && ((action_bitflags & NOT_INSIDE_TARGET) || !recursive_loc_check(src, target)) && !target.IsReachableBy(src))
		if(has_unlimited_silicon_privilege && !ispAI(src))
			if(!(action_bitflags & ALLOW_SILICON_REACH)) // silicons can ignore range checks (except pAIs)
				if(!(action_bitflags & SILENT_ADJACENCY))
					to_chat(src, span_warning("Вы слишком далеко!"))
				return FALSE
		else // just a normal carbon mob
			if(action_bitflags & FORBID_TELEKINESIS_REACH)
				if(!(action_bitflags & SILENT_ADJACENCY))
					to_chat(src, span_warning("Вы слишком далеко!"))
				return FALSE

			if(!HAS_TRAIT(src, TRAIT_TELEKINESIS))
				if(!(action_bitflags & SILENT_ADJACENCY))
					to_chat(src, span_warning("Вы слишком далеко!"))
				return FALSE

	if((action_bitflags & NEED_VENTCRAWL) && !HAS_TRAIT(src, TRAIT_VENTCRAWLER_NUDE) && !HAS_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS))
		to_chat(src, span_warning("Вы не поместитесь!"))
		return FALSE

	if((action_bitflags & NEED_DEXTERITY) && !IsAdvancedToolUser(src))
		to_chat(src, span_warning("У вас недостаточно ловкости для этого!"))
		return FALSE

	if((action_bitflags & NEED_LITERACY) && !is_literate())
		to_chat(src, span_warning("Вы не можете это осознать!"))
		return FALSE

	return TRUE

/mob/living/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	// all this repeated spaghetti code is used to properly register projectiles
	if(mover.pass_flags == PASSEVERYTHING)
		return TRUE
	if(mover.pass_flags & pass_flags_self)
		return TRUE
	if(mover.throwing && (pass_flags_self & LETPASSTHROW))
		return TRUE
	if(mover in buckled_mobs)
		return TRUE
	var/is_projectile = isprojectile(mover)
	if(!density || is_projectile)
		if(is_projectile)
			return projectile_allow_through(mover, border_dir)
		return TRUE
	if(mover.throwing)
		return body_position == LYING_DOWN || mover.throwing.get_thrower() == src
	if(pulling && pulling == mover && grab_state >= GRAB_NECK)	// pulled mob can step through us
		return TRUE
	if(buckled == mover)
		return TRUE
	return !mover.density || body_position == LYING_DOWN

/// Special projectiles handling for living mobs
/mob/living/proc/projectile_allow_through(obj/projectile/projectile, border_dir)
	// DEAD mobs are fine to skip if they are not dense or lying
	if(stat == DEAD && projectile.original != src)
		return !density || body_position == LYING_DOWN

	var/allow = FALSE
	// always hitting dense/standing mobs
	if(density || body_position == STANDING_UP)
		var/def_zone_hit_chance = projectile.calculate_hit_chance(projectile, src)
		allow = !prob(def_zone_hit_chance)
	//if this is clicked target in lying down
	else if(projectile.original == src)
		var/def_zone_hit_chance = projectile.calculate_hit_chance(projectile, src)
		allow = !prob(def_zone_hit_chance)
	// otherwise chance to hit is defined by the projectile var/hit_crawling_mobs_chance
	else
		var/def_zone_hit_chance = projectile.calculate_hit_chance(projectile, src)
		var/total_hit_chance = projectile.hit_crawling_mobs_chance * def_zone_hit_chance / 100
		allow = !prob(total_hit_chance)

	if(allow && COOLDOWN_FINISHED(src, bullet_miss_cooldown))
		COOLDOWN_START(src, bullet_miss_cooldown, 0.5 SECONDS)
		playsound_local(src, projectile.miss_sound, 25, TRUE, falloff_distance = 0, distance_multiplier = 0, use_reverb = FALSE)

	return allow

/mob/living/tompost_bump_override(atom/movable/mover, border_dir)
	if(pulling && pulling.loc == loc && pulling.density && !pulling.CanPass(mover, border_dir))
		var/check_dir = dir
		if(check_dir & border_dir)	// mover approaches from the front
			return pulling
		if(REVERSE_DIR(check_dir) & border_dir)	// mover approaches from behind
			return src
		return prob(50) ? pulling : src	// fifty fifty for the sides
	if(pulledby && pulledby.loc == loc && pulledby.density && !pulledby.CanPass(mover, border_dir))
		var/check_dir = pulledby.dir
		if(check_dir & border_dir)
			return src
		if(REVERSE_DIR(check_dir) & border_dir)
			return pulledby
		return prob(50) ? pulledby : src

//for more info on why this is not atom/pull, see examinate() in mob.dm
/mob/living/proc/pulled(atom/movable/to_pull)
	if(istype(to_pull) && Adjacent(to_pull))
		start_pulling(to_pull)
	else
		stop_pulling()

/mob/living/stop_pulling()
	if(isliving(pulling))
		reset_pull_offsets(pulling)
	..()
	if(pull_hand != PULL_WITHOUT_HANDS)
		pull_hand = null
	update_hands_HUD()
	update_pull_movespeed()
	pullin?.update_icon(UPDATE_ICON_STATE)

/mob/living/proc/stop_hand_bleedsuppress()
	left_hand_bleed_suppress_lib = null
	right_hand_bleed_suppress_lib = null
	update_hands_HUD()

//same as above
/mob/living/pointed(atom/A)
	if(incapacitated)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_FAKEDEATH))
		return FALSE
	return ..()

/mob/living/run_pointed(atom/target)
	if(!..())
		return FALSE

	var/obj/item/hand_item = get_active_hand()
	var/pointed_object = "[target.declent_ru(ACCUSATIVE)]"

	if(target.loc in src)
		var/atom/inside = target.loc
		pointed_object += " внутри [inside.declent_ru(GENITIVE)]"

	if(isgun(hand_item) && target != hand_item)
		if(a_intent == INTENT_HELP || !ismob(target))
			visible_message("<b>[declent_ru(NOMINATIVE)]</b> указыва[PLUR_ET_YUT(src)] [hand_item.declent_ru(INSTRUMENTAL)] на [pointed_object].")
			return TRUE

		hand_item.interact_with_atom_secondary(target, src)
		return TRUE

	if(istype(hand_item, /obj/item/toy/russian_revolver/trick_revolver) && target != hand_item)
		var/obj/item/toy/russian_revolver/trick_revolver/trick = hand_item
		visible_message(span_danger("[declent_ru(NOMINATIVE)] направля[PLUR_ET_YUT(src)] [trick.declent_ru(INSTRUMENTAL)] на... и [trick.declent_ru(NOMINATIVE)] срабатывает у н[GEND_HIS_HER(src)] в руках!"))
		trick.shoot_gun(src)
		add_emote_logs(src, "point to [key_name(target)] [COORD(target)]")
		return TRUE

	visible_message("<b>[declent_ru(NOMINATIVE)]</b> указыва[PLUR_ET_YUT(src)] на [pointed_object].")
	add_emote_logs(src, "point to [key_name(target)] [COORD(target)]")
	return TRUE

/mob/living/proc/InCritical()
	return (health < HEALTH_THRESHOLD_CRIT && health > HEALTH_THRESHOLD_DEAD && stat == UNCONSCIOUS)

/mob/living/ex_act(severity, target)
	. = ..()
	flash_eyes()

/mob/living/acid_act(acidpwr, acid_volume)
	take_organ_damage(acidpwr * min(1, acid_volume * 0.1))
	return 1

/mob/living/welder_act(mob/user, obj/item/I)
	if(!I.tool_use_check(user, 0, silent = TRUE)) //Don't need the message, just if it succeeded
		return
	if(IgniteMob())
		message_admins("[key_name_admin(user)] set [key_name_admin(src)] on fire with [I]")
		add_attack_logs(user, src, "set on fire with [I]")

/mob/living/update_stat(reason = "none given", should_log = FALSE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		set_stat(CONSCIOUS)
	med_hud_set_health()
	med_hud_set_status()
	update_health_hud()
	update_stamina_hud()
	update_nutrition_hud()
	update_damage_hud()
	if(should_log)
		log_debug("[src] update_stat([reason][HAS_TRAIT(src, TRAIT_GODMODE) ? ", GODMODE" : ""])")

///Sets the current mob's health value. Do not call directly if you don't know what you are doing, use the damage procs, instead.
/mob/living/proc/set_health(new_value)
	. = health
	health = new_value

/mob/living/proc/updatehealth(reason = "none given", should_log = FALSE)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		set_health(maxHealth)
		update_stat("updatehealth([reason])", should_log)
		return
	set_health(maxHealth - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss() - getCloneLoss())
	update_stat("updatehealth([reason])", should_log)

//This proc is used for mobs which are affected by pressure to calculate the amount of pressure that actually
//affects them once clothing is factored in. ~Errorage
/mob/living/proc/calculate_affecting_pressure(pressure)
	return 0

/mob/living/proc/adjustBodyTemp(actual, desired, incrementboost)
	var/temperature = actual
	var/difference = abs(actual-desired)	//get difference
	var/increments = difference/10 //find how many increments apart they are
	var/change = increments*incrementboost	// Get the amount to change by (x per increment)

	// Too cold
	if(actual < desired)
		temperature += change
		if(actual > desired)
			temperature = desired
	// Too hot
	if(actual > desired)
		temperature -= change
		if(actual < desired)
			temperature = desired
//	if(ishuman(src))
//		to_chat(world, "[src] ~ [bodytemperature] ~ [temperature]")
	return temperature

/mob/proc/get_contents()
	return

//Recursive function to find everything a mob is holding.
/mob/living/get_contents(obj/item/storage/Storage = null)
	var/list/L = list()

	if(Storage) //If it called itself
		L += Storage.return_inv()

		//Leave this commented out, it will cause storage items to exponentially add duplicate to the list
		//for(var/obj/item/storage/S in Storage.return_inv()) //Check for storage items
		//	L += get_contents(S)

		for(var/obj/item/gift/G in Storage.return_inv()) //Check for gift-wrapped items
			L += G.gift
			if(isstorage(G.gift))
				L += get_contents(G.gift)

		for(var/obj/item/smallDelivery/D in Storage.return_inv()) //Check for package wrapped items
			L += D.wrapped
			if(isstorage(D.wrapped)) //this should never happen
				L += get_contents(D.wrapped)
		return L

	else

		L += contents
		for(var/obj/item/storage/S in contents)	//Check for storage items
			L += get_contents(S)
		for(var/obj/item/clothing/suit/storage/S in contents)//Check for labcoats and jackets
			L += get_contents(S)
		for(var/obj/item/clothing/accessory/storage/S in contents)//Check for holsters
			L += get_contents(S)
		for(var/obj/item/implant/storage/I in contents) //Check for storage implants.
			L += I.get_contents()
		for(var/obj/item/gift/G in contents) //Check for gift-wrapped items
			L += G.gift
			if(isstorage(G.gift))
				L += get_contents(G.gift)

		for(var/obj/item/smallDelivery/D in contents) //Check for package wrapped items
			L += D.wrapped
			if(isstorage(D.wrapped)) //this should never happen
				L += get_contents(D.wrapped)
		for(var/obj/item/folder/F in contents)
			L += F.contents //Folders can't store any storage items.

		return L

/mob/living/proc/check_contents_for(A)
	var/list/L = get_contents()

	for(var/obj/B in L)
		if(B.type == A)
			return 1
	return 0

// Living mobs use can_inject() to make sure that the mob is not syringe-proof in general.
/mob/living/proc/can_inject(mob/user, error_msg, target_zone, penetrate_thick, ignore_pierceimmune)
	return TRUE

/mob/living/is_injectable(mob/user, allowmobs = TRUE)
	return (allowmobs && reagents && can_inject(user))

/mob/living/is_drawable(mob/user, allowmobs = TRUE)
	return (allowmobs && reagents && can_inject(user))

/mob/living/proc/restore_all_organs()
	return

/mob/living/proc/revive()
	if(QDELETED(src))
		return FALSE
	rejuvenate()

/mob/living/carbon/revive()
	if(reagents)
		reagents.clear_reagents()
		QDEL_LIST(reagents.addiction_list)
		reagents.addiction_threshold_accumulated.Cut()

	if(iscultist(src))
		if(SSticker.mode.cult_risen)
			SSticker.mode.rise(src)
		if(SSticker.mode.cult_ascendant)
			SSticker.mode.ascend(src)

	QDEL_LIST(processing_patches)
	..()

/mob/living/carbon/human/revive()
	//Fix up all organs and replace lost ones.
	check_and_regenerate_organs() //Regenerate limbs and organs only if they're really missing.

	var/update_appearance = FALSE
	if(remove_skeleton(update_appearance = FALSE))
		update_appearance = TRUE
	if(cure_husk(update_appearance = FALSE))
		update_appearance = TRUE
	if(update_appearance)
		UpdateAppearance()
	revive_no_clone_removal()
	set_coretemperature(get_body_temp_normal(apply_change = FALSE))
	heat_exposure_stacks = 0
	seconds_in_low_pressure = 0

	if(!client || !key) //Don't boot out anyone already in the mob.
		for(var/obj/item/organ/internal/brain/H in world)
			if(H.brainmob)
				if(H.brainmob.real_name == src.real_name)
					if(H.brainmob.mind)
						H.brainmob.mind.transfer_to(src)
						qdel(H)

	..()

// rejuvenate: Called by `revive` to get the mob into a revivable state
// the admin "rejuvenate" command calls `revive`, not this proc.
/mob/living/proc/rejuvenate(remove_disease = TRUE)
	var/mob/living/carbon/human/human_mob = null //Get this declared for use later.

	// shut down various types of badness
	setToxLoss(0)
	setOxyLoss(0)
	setCloneLoss(0)
	setBrainLoss(0)
	setStaminaLoss(0)
	SetSleeping(0)
	SetDisgust(0)
	SetParalysis(0, TRUE)
	SetStunned(0, TRUE)
	SetWeakened(0, TRUE)
	SetSlowed(0)
	SetImmobilized(0)
	SetLoseBreath(0)
	SetDizzy(0)
	SetJitter(0)
	SetStuttering(0)
	SetConfused(0)
	SetDrowsy(0)
	SetDruggy(0)
	SetHallucinate(0)
	set_nutrition(NUTRITION_LEVEL_FED + 50)
	set_bodytemperature(get_body_temp_normal(apply_change = FALSE))
	CureBlind()
	CureNearsighted()
	CureMute()
	CureDeaf()
	CureTourettes()
	CureEpilepsy()
	CureCoughing()
	CureNervous()
	cure_radiation()
	SetEyeBlind(0)
	SetEyeBlurry(0)
	SetDeaf(0)
	heal_overall_damage(1000, 1000)
	ExtinguishMob()
	if(remove_disease)
		CureAllDiseases(FALSE)
	suiciding = 0
	if(buckled) //Unbuckle the mob and clear the alerts.
		buckled.unbuckle_mob(src, force = TRUE)

	SEND_SIGNAL(src, COMSIG_LIVING_AHEAL)
	restore_all_organs()
	surgeries.Cut() //End all surgeries.
	if(stat == DEAD)
		update_revive()
	else if(stat == UNCONSCIOUS)
		set_stat(CONSCIOUS)

	get_up(instant = TRUE)

	update_fire()
	regenerate_icons()
	restore_blood()
	clear_alert(ALERT_BLEEDING)
	if(human_mob)
		human_mob.update_eyes()
		human_mob.update_dna()
	return

/mob/living/carbon/rejuvenate(remove_disease = TRUE)
	. = ..()
	uncuff()

/mob/living/carbon/human/rejuvenate(remove_disease = TRUE)
	. = ..()
	set_heartattack(FALSE)
	decaylevel = 0
	remove_all_embedded_objects()
	remove_all_parasites()

/mob/living/proc/remove_CC()
	SetWeakened(0)
	SetStunned(0)
	SetParalysis(0)
	SetKnockdown(0)
	SetImmobilized(0)
	SetSleeping(0)
	setStaminaLoss(0)
	SetSlowed(0)

/mob/living/proc/UpdateDamageIcon()
	return

GAME_VERB_SRC(/mob/living, Examine_OOC, view(), "Мета-инфа (OOC)", VERB_CATEGORY_HIDDEN)

	if(CONFIG_GET(flag/allow_metadata))
		if(client)
			to_chat(usr, "[src]'s Metainfo:<br>[client.prefs.metadata]")
		else
			to_chat(usr, "[src] does not have any stored infomation!")
	else
		to_chat(usr, "OOC Metadata is not supported by this server!")

/mob/living/get_spacemove_backup(movement_dir)
	if(movement_dir == 0 && has_status_effect(STATUS_EFFECT_UNBALANCED))
		return
	return ..()

/mob/living/Move(atom/newloc, direct = NONE, glide_size_override = 0, update_dir = TRUE)
	if(lying_angle != 0 && !buckled)
		lying_angle_on_movement(direct)

	if(buckled && buckled.loc != newloc) //not updating position
		if(!buckled.anchored)
			buckled.moving_from_pull = moving_from_pull
			. = buckled.Move(newloc, direct)
			buckled?.moving_from_pull = null
		return .

	if(pulling)
		update_pull_movespeed()

	update_push_movespeed()

	var/turf/old_loc = loc

	. = ..()

	if(isliving(pulling))
		set_pull_offsets(pulling, grab_state)

	if(s_active && !(s_active.IsReachableBy(src)))	//check !(s_active in contents) first so we hopefully don't have to call get_turf() so much.
		s_active.close(src)

	if(body_position == LYING_DOWN && !buckled && prob(getBruteLoss() * 200 / maxHealth))
		makeTrail(old_loc)

///Called by mob Move() when the lying_angle is different than zero, to better visually simulate crawling.
/mob/living/proc/lying_angle_on_movement(direct)
	if(direct & EAST)
		set_lying_angle(LYING_ANGLE_EAST)
	else if(direct & WEST)
		set_lying_angle(LYING_ANGLE_WEST)

/mob/living/move_from_pull(atom/movable/puller, turf/target_turf, glide_size_override)
	..()
	if(buckled || body_position == LYING_DOWN || m_intent == MOVE_INTENT_WALK || puller.grab_state > GRAB_PASSIVE || get_confusion() <= 0 || !prob(4))
		return
	Knockdown(3 SECONDS)
	puller.stop_pulling()
	visible_message(span_danger("Ноги [name] путаются и [GEND_HE_SHE(src)] с грохотом пада[PLUR_ET_YUT(src)] на пол!"))

/mob/living/proc/makeTrail(turf/target_turf)
	if(no_gravity())
		return

	if(!isturf(loc))
		return

	var/trail_type = getTrail()
	if(!trail_type)
		return

	if(blood_volume < 0.5 * BLOOD_VOLUME_SURVIVE) // don't leave trail if blood volume below a threshold
		return

	apply_blood_trail_bleeding()

	var/newdir = get_dir(target_turf, loc)
	if(newdir != src.dir)
		newdir = newdir | dir

		if(newdir == 3) //N + S
			newdir = NORTH

		else if(newdir == 12) //E + W
			newdir = EAST

	if((newdir in GLOB.cardinal) && (prob(50)))
		newdir = turn(get_dir(target_turf, loc), 180)

	//prepare on floor blood trail
	var/on_floor_blood_exists = FALSE
	for(var/obj/effect/decal/cleanable/trail_holder/trail in loc) // checks for blood splatter already on the floor
		on_floor_blood_exists = TRUE
	if(!on_floor_blood_exists)
		new /obj/effect/decal/cleanable/trail_holder(loc)

	for(var/obj/effect/decal/cleanable/trail_holder/trail in loc)
		if((((newdir in trail.existing_dirs) && trail_type != "trails_1" && trail_type != "trails_2") || length(trail.existing_dirs) > 16))
			continue //maximum amount of overlays is 16 (all light & heavy directions filled)

		trail.existing_dirs += newdir
		trail.overlays.Add(image('icons/effects/blood.dmi', trail_type, dir = newdir))
		trail.transfer_mob_blood_dna(src)

		if(ishuman(src))
			var/mob/living/carbon/human/human_target = src
			if(human_target.dna.species.blood_color)
				trail.color = human_target.dna.species.blood_color
			continue

		trail.color = BLOOD_COLOR_RED

/mob/living/proc/apply_blood_trail_bleeding() // that depends on our brute damage.
	var/brute_ratio = round(getBruteLoss() / maxHealth, 0.1)
	setBlood(max(blood_volume - max(1, brute_ratio * 2), 0))

/mob/living/carbon/human/makeTrail(turf/T)
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD) || !bleed_rate)
		return
	..()

/mob/living/carbon/human/apply_blood_trail_bleeding() // that depends on our bleed rate
	AdjustBlood(-bleed_rate)

/mob/living/proc/getTrail()
	if(getBruteLoss() < 300)
		return pick("ltrails_1", "ltrails_2")
	else
		return pick("trails_1", "trails_2")

/mob/living/experience_pressure_difference(force, direction, gravity)
	// Buckled mobs are held by what they are buckled to. Gust protection: immune.
	if(buckled || move_resist == INFINITY || HAS_TRAIT(src, TRAIT_GUSTPROTECTION))
		return AIR_PUSH_NONE

	var/mass = max(move_resist, 1)
	// What we pull is skipped by the wind, so its mass holds us back instead.
	if(pulling && pulling.move_resist != INFINITY)
		mass += max(pulling.move_resist, 1)

	var/my_gravity = (movement_type & (FLYING | FLOATING)) ? 0 : gravity_state
	var/grip = 1
	// Magboots also give no-slip; their grip already covers it.
	if(mob_negates_gravity())
		grip *= AIR_PUSH_GRIP_NEGATES_GRAVITY
		my_gravity = max(my_gravity, 1)
	else if(air_push_has_no_slip())
		grip *= AIR_PUSH_GRIP_NO_SLIP
	if(body_position == LYING_DOWN)
		grip *= AIR_PUSH_GRIP_LYING
	if(m_intent == MOVE_INTENT_WALK)
		grip *= AIR_PUSH_GRIP_WALKING

	var/r = force / (mass * max(my_gravity, AIR_PUSH_MIN_GRAVITY) * grip)
	if(r >= SSair.air_push_r_sound)
		air_push_hear(r)
	// A slip knocks down a mob that was standing before it, as air_slip() decides; a mob immune to knockdown stays up and is only dragged.
	var/was_standing = body_position != LYING_DOWN
	. = apply_air_push(r, direction)
	if(. == AIR_PUSH_THROW)
		air_push_chat(span_danger("[declent_ru(NOMINATIVE)] уносит потоком воздуха!"), span_userdanger("Вас затягивает потоком воздуха!"))
	else if(. == AIR_PUSH_SLIP)
		air_push_chat(null, span_userdanger((was_standing && !air_push_has_no_slip() && IsKnockdown()) ? "Поток воздуха сбивает вас с ног!" : "Поток воздуха тащит вас!"))

/// The wind on us is strong enough to hear: the sound at most once per AIR_PUSH_SOUND_COOLDOWN, louder as `r` grows.
/mob/living/proc/air_push_hear(r)
	if(world.time < next_air_push_sound)
		return
	next_air_push_sound = world.time + AIR_PUSH_SOUND_COOLDOWN
	air_push_sound(clamp(30 + 10 * r, 30, 80))

/// Plays the wind to this mob alone at `volume`.
/mob/living/proc/air_push_sound(volume)
	playsound_local(get_turf(src), 'sound/effects/space_wind.ogg', volume, TRUE)

/// Tells us, and shows those around when `seen` is set, that the wind slipped or threw us; at most once per AIR_PUSH_CHAT_COOLDOWN. Returns TRUE when shown.
/mob/living/proc/air_push_chat(seen, self)
	if(world.time < next_air_push_chat)
		return FALSE
	next_air_push_chat = world.time + AIR_PUSH_CHAT_COOLDOWN
	if(seen)
		visible_message(seen, self)
	else
		to_chat(src, self)
	return TRUE

/*//////////////////////
	START RESIST PROCS
*///////////////////////

/mob/living/can_resist()
	if(next_move > world.time)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_INCAPACITATED))
		return FALSE
	return TRUE

GAME_VERB(/mob/living, resist, "Сопротивляться", VERB_CATEGORY_IC)
	DEFAULT_QUEUE_OR_CALL_VERB(VERB_CALLBACK(src, PROC_REF(execute_resist)))

///proc extender of [/mob/living/verb/resist] meant to make the process queable if the server is overloaded when the verb is called
/mob/living/proc/execute_resist()
	if(!can_resist())
		return
	changeNext_move(CLICK_CD_RESIST)

	SEND_SIGNAL(src, COMSIG_LIVING_RESIST, src)
	//resisting grabs (as if it helps anyone...)
	if(!HAS_TRAIT(src, TRAIT_RESTRAINED) && pulledby)
		add_attack_logs(src, pulledby, "resisted grab")
		resist_grab()
		return

	//unbuckling yourself
	if(buckled && last_special <= world.time)
		resist_buckle()

	//Breaking out of a container (Locker, sleeper, cryo...)
	else if(loc != get_turf(src))
		loc.container_resist_act(src)

	else if(mobility_flags & MOBILITY_MOVE)
		if(on_fire)
			resist_fire() //stop, drop, and roll
		else if(last_special <= world.time)
			resist_restraints() //trying to remove cuffs.

/*////////////////////
	RESIST SUBPROCS
*/////////////////////

/// Used to override victim resist chances.
/mob/living/proc/get_resist_chance(mob/living/grabber)
	. = 100
	if(!grabber || grabber.grab_state < GRAB_AGGRESSIVE)
		return .
	var/datum/antagonist/vampire/vampire = grabber.mind?.has_antag_datum(/datum/antagonist/vampire)
	var/datum/vampire_passive/upgraded_grab/vampire_grab = vampire?.get_ability(/datum/vampire_passive/upgraded_grab)
	switch(grabber.grab_state)
		if(GRAB_AGGRESSIVE)
			if(vampire_grab)
				. = vampire_grab.grab_resist_chances[MARTIAL_GRAB_AGGRESSIVE]
			else
				var/martial_override = grabber.mind?.martial_art?.get_resist_chance(GRAB_AGGRESSIVE, grabber.pulling)
				. = isnull(martial_override) ? GRAB_RESIST_CHANCE_AGGRESSIVE : martial_override
		if(GRAB_NECK)
			if(vampire_grab)
				. = vampire_grab.grab_resist_chances[MARTIAL_GRAB_NECK]
			else
				var/martial_override = grabber.mind?.martial_art?.get_resist_chance(GRAB_NECK, grabber.pulling)
				. = isnull(martial_override) ? GRAB_RESIST_CHANCE_NECK : martial_override
		if(GRAB_KILL)
			if(vampire_grab)
				. = vampire_grab.grab_resist_chances[MARTIAL_GRAB_KILL]
			else
				var/martial_override = grabber.mind?.martial_art?.get_resist_chance(GRAB_KILL, grabber.pulling)
				. = isnull(martial_override) ? GRAB_RESIST_CHANCE_KILL : martial_override
	if(. > 0)
		if(ishuman(src))
			var/mob/living/carbon/human/human = src
			. *= human.physiology.grab_resist_mod
		. = round(. * (1 - (clamp(getStaminaLoss(), 0, get_max_stamina()) / get_max_stamina())))
	else if(. < 0)
		. = 0
		stack_trace("Wrong resist chance passed to get_resist_chance(), defaulting to zero.")

/// Basic proc used to resist any grab state.
/mob/proc/resist_grab(moving_resist = FALSE)
	return TRUE //returning FALSE means we successfully broke free

/mob/living/resist_grab(moving_resist = FALSE)
	if(pulledby.grab_state < GRAB_AGGRESSIVE)
		pulledby.stop_pulling()
		return FALSE

	if(!COOLDOWN_FINISHED(src, grab_resist_delay))
		return TRUE

	var/resist_chance = get_resist_chance(pulledby)
	if(resist_chance > 0 && prob(resist_chance))
		add_attack_logs(pulledby, src, "broke grab", ATKLOG_ALL)
		visible_message(
			span_danger("[name] вырвал[GEND_SYA_AS_OS_IS(src)] из захвата [pulledby.name]!"),
			span_danger("Вы вырвались из захвата [pulledby.name]!"),
			ignored_mobs = pulledby,
		)
		to_chat(pulledby, span_danger("[name] вырвал[GEND_SYA_AS_OS_IS(src)] из Вашего захвата!"))
		pulledby.stop_pulling()
		return FALSE

	var/resist_stamina_cost = 20
	switch(pulledby.grab_state)
		if(GRAB_NECK)
			resist_stamina_cost += rand(5, 10)
		if(GRAB_KILL)
			resist_stamina_cost += rand(10, 15)
	adjustStaminaLoss(resist_stamina_cost)//failure to escape still imparts a pretty serious penalty
	visible_message(
		span_danger("[name] не удаётся вырваться из захвата [pulledby.name]!"),
		span_danger("Вам не удаётся вырваться из захвата [pulledby.name]!"),
		ignored_mobs = pulledby,
	)
	to_chat(pulledby, span_danger("[name] пыта[PLUR_ET_YUT(src)]ся вырваться из Вашего захвата!"))
	COOLDOWN_START(src, grab_resist_delay, 2 SECONDS)
	if(moving_resist && client) //we resisted by trying to move
		client.move_delay = world.time + 2 SECONDS
	return TRUE

/mob/living/proc/resist_buckle()
	buckled.user_unbuckle_mob(src, src)

/mob/living/proc/resist_muzzle()
	return

/mob/living/proc/resist_fire()
	return FALSE

/mob/living/proc/resist_restraints()
	return FALSE

/*//////////////////////
	END RESIST PROCS
*///////////////////////

/mob/living/proc/Exhaust()
	to_chat(src, span_notice("Вы слишком истощены, чтобы продолжать..."))
	Weaken(10 SECONDS)

/mob/living/proc/is_facehugged()
	return FALSE

/mob/living/proc/update_gravity(gravity)
	// Handle movespeed stuff
	var/speed_change = max(0, gravity - STANDARD_GRAVITY)
	if(speed_change)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/gravity, multiplicative_slowdown = speed_change)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/gravity)

	// Time to add/remove gravity alerts. sorry for the mess it's gotta be fast
	var/atom/movable/screen/alert/gravity_alert = LAZYACCESS(alerts, ALERT_GRAVITY)
	switch(gravity)
		if(-INFINITY to NEGATIVE_GRAVITY)
			if(!istype(gravity_alert, /atom/movable/screen/alert/negative))
				throw_alert(ALERT_GRAVITY, /atom/movable/screen/alert/negative)
				ADD_TRAIT(src, TRAIT_MOVE_UPSIDE_DOWN, NEGATIVE_GRAVITY_TRAIT)
				var/matrix/flipped_matrix = transform
				flipped_matrix.b = -flipped_matrix.b
				flipped_matrix.e = -flipped_matrix.e
				animate(src, transform = flipped_matrix, pixel_y = pixel_y+4, time = 0.5 SECONDS, easing = EASE_OUT)
				base_pixel_y += 4
		if(NEGATIVE_GRAVITY + 0.01 to 0)
			if(!istype(gravity_alert, /atom/movable/screen/alert/weightless))
				throw_alert(ALERT_GRAVITY, /atom/movable/screen/alert/weightless)
				ADD_TRAIT(src, TRAIT_MOVE_FLOATING, NO_GRAVITY_TRAIT)
		if(0.01 to STANDARD_GRAVITY)
			if(gravity_alert)
				clear_alert(ALERT_GRAVITY)
		if(STANDARD_GRAVITY + 0.01 to GRAVITY_DAMAGE_THRESHOLD - 0.01)
			throw_alert(ALERT_GRAVITY, /atom/movable/screen/alert/highgravity)
		if(GRAVITY_DAMAGE_THRESHOLD to INFINITY)
			throw_alert(ALERT_GRAVITY, /atom/movable/screen/alert/veryhighgravity)

	// If we had no gravity alert, or the same alert as before, go home
	if(!gravity_alert || LAZYACCESS(alerts, ALERT_GRAVITY) == gravity_alert)
		return

	// By this point we know that we do not have the same alert as we used to
	if(istype(gravity_alert, /atom/movable/screen/alert/weightless))
		REMOVE_TRAIT(src, TRAIT_MOVE_FLOATING, NO_GRAVITY_TRAIT)

	else if(istype(gravity_alert, /atom/movable/screen/alert/negative))
		REMOVE_TRAIT(src, TRAIT_MOVE_UPSIDE_DOWN, NEGATIVE_GRAVITY_TRAIT)
		var/matrix/flipped_matrix = transform
		flipped_matrix.b = -flipped_matrix.b
		flipped_matrix.e = -flipped_matrix.e
		animate(src, transform = flipped_matrix, pixel_y = pixel_y-4, time = 0.5 SECONDS, easing = EASE_OUT)
		base_pixel_y -= 4

///Proc to modify the value of num_legs and hook behavior associated to this event.
/mob/living/proc/set_num_legs(new_value)
	if(num_legs == new_value)
		return
	. = num_legs
	num_legs = new_value

///Proc to modify the value of usable_legs and hook behavior associated to this event.
/mob/living/proc/set_usable_legs(new_value, special = ORGAN_MANIPULATION_DEFAULT)
	if(usable_legs == new_value)
		return
	if(new_value < 0) // Sanity check
		stack_trace("[src] had set_usable_legs() called on them with a negative value!")
		new_value = 0

	. = usable_legs
	usable_legs = new_value

	if(special != ORGAN_MANIPULATION_DEFAULT)
		return .

	if(new_value > .) // Gained leg usage.
		REMOVE_TRAIT(src, TRAIT_FLOORED, LACKING_LOCOMOTION_APPENDAGES_TRAIT)
		REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, LACKING_LOCOMOTION_APPENDAGES_TRAIT)
	else if(!(movement_type & (FLYING|FLOATING))) //Lost leg usage, not flying.
		if(!usable_legs)
			ADD_TRAIT(src, TRAIT_FLOORED, LACKING_LOCOMOTION_APPENDAGES_TRAIT)
			if(!usable_hands)
				ADD_TRAIT(src, TRAIT_IMMOBILIZED, LACKING_LOCOMOTION_APPENDAGES_TRAIT)

	update_limbless_slowdown()

///Proc to modify the value of num_hands and hook behavior associated to this event.
/mob/living/proc/set_num_hands(new_value)
	if(num_hands == new_value)
		return
	. = num_hands
	num_hands = new_value

///Proc to modify the value of usable_hands and hook behavior associated to this event.
/mob/living/proc/set_usable_hands(new_value, special = ORGAN_MANIPULATION_DEFAULT, hand_index)
	if(usable_hands == new_value)
		return
	. = usable_hands
	usable_hands = new_value

	if(special != ORGAN_MANIPULATION_DEFAULT)
		return .

	if(hand_index && pulling && !isnull(pull_hand) && pull_hand != PULL_WITHOUT_HANDS)
		if((hand_index == BODY_ZONE_PRECISE_L_HAND && pull_hand == PULL_HAND_LEFT) || (hand_index == BODY_ZONE_PRECISE_R_HAND && pull_hand == PULL_HAND_RIGHT))
			stop_pulling()

	if(new_value > .) // Gained hand usage.
		REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, LACKING_LOCOMOTION_APPENDAGES_TRAIT)
	else if(!(movement_type & (FLYING|FLOATING)) && !usable_hands && !usable_legs) //Lost a hand, not flying, no hands left, no legs.
		ADD_TRAIT(src, TRAIT_IMMOBILIZED, LACKING_LOCOMOTION_APPENDAGES_TRAIT)

	if(!usable_legs)
		update_limbless_slowdown()	// in case we got new hand but have no legs

/mob/living/proc/update_limbless_slowdown()
	if(usable_legs < default_num_legs)
		var/limbless_slowdown = (default_num_legs - usable_legs) * 4 - get_crutches()
		if(!usable_legs && usable_hands < default_num_hands)
			limbless_slowdown += (default_num_hands - usable_hands) * 4
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/limbless, multiplicative_slowdown = limbless_slowdown)
	else
		remove_movespeed_modifier(/datum/movespeed_modifier/limbless)

/// Returns a modifier of all items considered as crutches in hands.
/mob/living/proc/get_crutches()
	. = 0
	// Canes and crutches help you stand (if the latter is ever added)
	// One cane mitigates a broken leg+foot, or a missing foot.
	// Two canes are needed for a lost leg. If you are missing both legs or you are lying, canes aren't gonna help you.
	if(body_position == LYING_DOWN)
		return .
	. += l_hand?.is_crutch()
	. += r_hand?.is_crutch()

//called when the mob receives a bright flash
/mob/living/proc/flash_eyes(intensity = 1, override_blindness_check, affect_silicon, visual, type = /atom/movable/screen/fullscreen/flash)
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return FALSE

	if(SEND_SIGNAL(src, COMSIG_LIVING_EARLY_FLASH_EYES, intensity, override_blindness_check, affect_silicon, visual, type) & STOP_FLASHING_EYES)
		return FALSE

	if(check_eye_prot() < intensity && (override_blindness_check || !HAS_TRAIT(src, TRAIT_BLIND)) && !HAS_TRAIT(src, TRAIT_FLASH_PROTECTION))
		overlay_fullscreen("flash", type)
		addtimer(CALLBACK(src, PROC_REF(clear_fullscreen), "flash", 25), 25)
		return TRUE

/mob/living/proc/check_eye_prot()
	var/eye_prot = FLASH_PROTECTION_NONE
	var/datum/antagonist/vampire/vampire = mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vampire?.get_ability(/datum/vampire_passive/eyes_flash_protection))
		eye_prot += FLASH_PROTECTION_FLASH
	if(vampire?.get_ability(/datum/vampire_passive/eyes_welding_protection))
		eye_prot += FLASH_PROTECTION_FLASH
	return eye_prot

/mob/living/proc/check_ear_prot()
	var/datum/antagonist/vampire/vampire = mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vampire?.get_ability(/datum/vampire_passive/ears_bang_protection))
		return HEARING_PROTECTION_TOTAL
	return HEARING_PROTECTION_NONE

/mob/living/singularity_act()
	investigate_log("has been consumed by the singularity.", INVESTIGATE_ENGINE) //Oh that's where the clown ended up!
	investigate_log("has been gibbed by the singularity.", INVESTIGATE_DEATHS)
	gib()
	return 20

/mob/living/singularity_pull(atom/singularity, current_size)
	..()
	if(move_resist == INFINITY)
		return
	if(current_size >= STAGE_SIX) //your puny magboots/wings/whatever will not save you against supermatter singularity
		throw_at(singularity, 14, 3, src, TRUE)
	else if(!mob_negates_gravity())
		step_towards(src, singularity)

/mob/living/narsie_act()
	if(client)
		make_new_construct(/mob/living/simple_animal/hostile/construct/harvester, src, cult_override = TRUE)
	spawn_dust()
	gib()

/mob/living/ratvar_act(weak = FALSE)
	if(weak)
		return //It's too weak to break a flesh!
	if(client)
		switch(rand(1,3))
			if(1)
				var/mob/living/simple_animal/hostile/clockwork/marauder/cog = new (get_turf(src))
				if(mind)
					SSticker.mode.add_clocker(mind)
					mind.transfer_to(cog)
				else
					cog.possess_by_player(client.key)
			if(2)
				var/mob/living/silicon/robot/cogscarab/cog = new (get_turf(src))
				if(mind)
					SSticker.mode.add_clocker(mind)
					mind.transfer_to(cog)
				else
					cog.possess_by_player(client.key)
			if(3)
				var/mob/living/silicon/robot/cog = new (get_turf(src))
				if(mind)
					SSticker.mode.add_clocker(mind)
					mind.transfer_to(cog)
				else
					cog.possess_by_player(client.key)
				cog.ratvar_act()
	spawn_dust()
	gib()

/mob/living/do_attack_animation(atom/A, visual_effect_icon, obj/item/used_item, no_effect)
	if(!used_item)
		used_item = get_active_hand()
		if(!visual_effect_icon && used_item?.attack_effect_override)
			visual_effect_icon = used_item.attack_effect_override
	..()

/// Helper proc that causes the mob to do a jittering animation by jitter_amount.
/// `jitter_amount` will only apply up to 300 (maximum jitter effect).
/mob/living/proc/do_jitter_animation(jitter_amount = 100, loop_amount = 6)
	var/amplitude = min(4, (jitter_amount / 100) + 1)
	var/pixel_w_diff = rand(-amplitude, amplitude)
	var/pixel_z_diff = rand(-amplitude / 3, amplitude / 3)
	animate(src, pixel_w = pixel_w_diff, pixel_z = pixel_z_diff, time = 0.2 SECONDS, loop = loop_amount, flags = ANIMATION_RELATIVE|ANIMATION_PARALLEL)
	animate(pixel_w = -pixel_w_diff, pixel_z = -pixel_z_diff, time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)

/mob/living/proc/get_temperature(datum/gas_mixture/environment)
	if(istype(loc, /obj/structure/closet/crate/critter))
		return environment.temperature()
	if(ismecha(loc))
		var/obj/mecha/mecha = loc
		var/datum/gas_mixture/cabin = mecha.return_obj_air()
		if(cabin)
			return cabin.temperature()
		return environment.temperature()
	if(isvampirecoffin(loc))
		var/obj/structure/closet/coffin/vampire/coffin = loc
		var/datum/gas_mixture/coffin_air = coffin.return_obj_air()
		return coffin_air.temperature()
	if(isspacepod(loc))
		var/obj/spacepod/pod = loc
		return pod.cabin_air.temperature()
	if(istype(loc, /obj/structure/transit_tube_pod))
		return environment.temperature()
	if(isspaceturf(get_turf(src)))
		var/turf/heat_turf = get_turf(src)
		return heat_turf.temperature
	if(istype(loc, /obj/machinery/atmospherics/unary/cryo_cell))
		var/obj/machinery/atmospherics/unary/cryo_cell/C = loc
		if(C.air_contents.total_moles() < 10)
			return environment.temperature()
		else
			return C.air_contents.temperature()
	if(environment)
		return environment.temperature()
	return T0C

/mob/living/proc/spawn_dust()
	new /obj/effect/decal/cleanable/ash(loc)

//used in datum/reagents/reaction() proc
/mob/living/proc/get_permeability_protection()
	return 0

/mob/living/proc/attempt_harvest(obj/item/I, mob/user)
	if(user.a_intent != INTENT_HARM || stat != DEAD || !I.sharp || (!butcher_results && !is_monkeybasic(src))) //can we butcher it?
		return FALSE
	. = TRUE
	to_chat(user, span_notice("Вы начинаете разделывать [declent_ru(ACCUSATIVE)]..."))
	playsound(loc, 'sound/weapons/slice.ogg', 50, TRUE, -1)
	CALCULATE_SKILL_MOD(user, BUTCHERING_SPEED_MOD, butchering_skill_mod)
	var/butchering_duration = I.has_speed_harvest ? 1 SECONDS : (4 SECONDS * mob_size)
	if(!do_after(user, butchering_duration * butchering_skill_mod, src, NONE, max_interact_count = 1, cancel_on_max = TRUE) || !Adjacent(user))
		return .
	harvest(user)

/mob/living/proc/harvest(mob/living/user)
	if(QDELETED(src) || !butcher_results)
		return
	for(var/path in butcher_results)
		for(var/i in 1 to butcher_results[path])
			new path(loc)
		butcher_results.Remove(path) //In case you want to have things like simple_animals drop their butcher results on gib, so it won't double up below.
	visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] разделывает [declent_ru(ACCUSATIVE)]."))
	gib()

/mob/living/proc/can_use_guns(obj/item/gun/gun)
	if(gun.trigger_guard != TRIGGER_GUARD_ALLOW_ALL && !IsAdvancedToolUser() && !is_monkeybasic(src))
		to_chat(src, span_warning("У вас недостаточно ловкости для этого!"))
		return FALSE
	if(gun.trigger_guard == TRIGGER_GUARD_NONE)
		to_chat(src, span_warning("Вы не можете стрелять из этого!"))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		balloon_alert(src, "руки скованы!")
		return FALSE
	return TRUE

/mob/living/can_be_pulled(atom/movable/puller, grab_state, force, supress_message)
	return ..() && !(buckled?.buckle_prevents_pull)

/mob/living/proc/can_pull(hand_to_check, supress_message = FALSE)
	if(pull_hand == PULL_WITHOUT_HANDS)
		return TRUE
	var/hand_occupied = (hand_to_check == ACTIVE_HAND_LEFT) ? l_hand : r_hand
	if(hand_occupied || (!isnull(pull_hand) && hand_to_check == pull_hand))
		if(!supress_message)
			to_chat(src, span_warning("Освободите [(hand_to_check == ACTIVE_HAND_LEFT) ? "левую" : "правую"] руку!"))
		return FALSE
	return TRUE

/mob/living/start_pulling(atom/movable/pulled_atom, state, force = pull_force, supress_message = FALSE)
	if(QDELETED(pulled_atom) || QDELETED(src))
		return FALSE
	if(!pulled_atom.can_be_pulled(src, state, force))
		return FALSE
	if(throwing || !(mobility_flags & MOBILITY_PULL))
		return FALSE
	if(SEND_SIGNAL(src, COMSIG_LIVING_TRY_PULL, pulled_atom, force) & COMSIG_LIVING_CANCEL_PULL)
		return FALSE
	if(SEND_SIGNAL(pulled_atom, COMSIG_LIVING_TRYING_TO_PULL, src, force) & COMSIG_LIVING_CANCEL_PULL)
		return FALSE

	pulled_atom.add_fingerprint(src)

	// If we're pulling something then drop what we're currently pulling and pull this instead.
	if(pulling)
		// Are we trying to pull something we are already pulling with the same hand? Then just stop here, no need to continue.
		if(pulled_atom == pulling && (pull_hand == PULL_WITHOUT_HANDS || pull_hand == hand))
			return FALSE
		stop_pulling()

	// carbons can try to pull with other hand
	if(iscarbon(src))
		var/active_hand_available = can_pull(hand, supress_message = TRUE)
		var/inactive_hand_available = can_pull(!hand, supress_message = TRUE)
		if(!active_hand_available && !inactive_hand_available)
			if(!supress_message)
				can_pull(hand)	// we still need to inform user about his active hand unavailability
			return FALSE
		if(!active_hand_available && !swap_hand())
			return FALSE
	else if(!can_pull(hand, supress_message))
		return FALSE

	. = TRUE

	changeNext_move(CLICK_CD_GRABBING)

	if(pulled_atom.pulledby)
		if(!supress_message)
			pulled_atom.visible_message(
				span_danger("[name] перехватил[GEND_A_O_I(src)] [pulled_atom.name] у [pulled_atom.pulledby.name]."),
				span_danger("[name] перехватил[GEND_A_O_I(src)] Вас у [pulled_atom.pulledby.name]!"),
			)
			to_chat(src, span_notice("Вы перехватили [pulled_atom.name] у [pulled_atom.pulledby.name]!"))
		add_attack_logs(pulled_atom, pulled_atom.pulledby, "pulled from", ATKLOG_ALMOSTALL)
		pulled_atom.pulledby.stop_pulling() //an object can't be pulled by two mobs at once.

	if(pull_hand != PULL_WITHOUT_HANDS)
		pull_hand = hand
	pulling = pulled_atom
	pulled_atom.set_pulledby(src)

	SEND_SIGNAL(src, COMSIG_LIVING_START_PULL, pulled_atom, state, force)

	if(!supress_message)
		var/sound_to_play = 'sound/weapons/thudswoosh.ogg'
		if(ishuman(src))
			var/mob/living/carbon/human/human_grabber = src
			//if(human_grabber.dna.species.grab_sound)
			//	sound_to_play = human_puller.dna.species.grab_sound
			if(HAS_TRAIT(human_grabber, TRAIT_STRONG_GRABBER))
				sound_to_play = null
		if(sound_to_play)
			playsound(loc, sound_to_play, 50, TRUE, -1)

	pullin?.update_icon(UPDATE_ICON_STATE)
	update_hands_HUD()

	if(ismob(pulled_atom))
		var/mob/pulled_mob = pulled_atom
		add_attack_logs(src, pulled_mob, "passively grabbed", ATKLOG_ALMOSTALL)

		pulled_mob.LAssailant = iscarbon(src) ? WEAKREF(src) : null

		if(!supress_message && !(iscarbon(pulled_mob) && HAS_TRAIT(src, TRAIT_STRONG_GRABBER)))
			if(ishuman(pulled_mob))
				var/mob/living/carbon/human/grabbed_human = pulled_mob
				var/grabbed_by_hands = (zone_selected == BODY_ZONE_PRECISE_R_HAND || zone_selected == BODY_ZONE_PRECISE_L_HAND) && grabbed_human.usable_hands > 0
				grabbed_human.visible_message(
					span_warning("[name] схватил[GEND_A_O_I(src)] [grabbed_human.name][grabbed_by_hands ? " за руки" : ""]!"),
					span_warning("[name] схватил[GEND_A_O_I(src)] Вас[grabbed_by_hands ? " за руки" : ""]!"),
					ignored_mobs = src,
				)
				to_chat(src, span_notice("Вы cхватили [grabbed_human.name][grabbed_by_hands ? " за руки" : ""]!"))
			else
				pulled_mob.visible_message(
					span_warning("[name] схватил[GEND_A_O_I(src)] [pulled_mob.declent_ru(ACCUSATIVE)]!"),
					span_warning("[name] схватил[GEND_A_O_I(src)] Вас!"),
					ignored_mobs = src,
				)
				to_chat(src, span_notice("Вы схватили [pulled_mob.declent_ru(ACCUSATIVE)]!"))

		if(isliving(pulled_mob))
			var/mob/living/pulled_living = pulled_mob

			SEND_SIGNAL(pulled_living, COMSIG_LIVING_GET_PULLED, src)

			//Share diseases that are spread by touch
			for(var/datum/disease/virus/virus in diseases)
				virus.Contract(pulled_living, act_type = CONTACT, need_protection_check = TRUE, zone = zone_selected)

			for(var/datum/disease/virus/virus in pulled_living.diseases)
				virus.Contract(src, act_type = CONTACT, need_protection_check = TRUE, zone = hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND)

			if(iscarbon(pulled_living) && HAS_TRAIT(src, TRAIT_STRONG_GRABBER))
				pulled_living.grabbedby(src)

			set_pull_offsets(pulled_living, state)

		pulled_mob.LAssailant = iscarbon(src) ? WEAKREF(src) : null

	update_pull_movespeed()

/mob/living/proc/set_pull_offsets(mob/living/target, grab_state_to_offset = GRAB_PASSIVE, animate = TRUE)
	if(HAS_TRAIT(target, TRAIT_FORCE_GRASPED))
		return // Force Grab should not rotate or pixel-shift the victim.
	if(target.buckled)
		return //don't make them change direction or offset them if they're buckled into something.
	var/offset = 0
	switch(grab_state_to_offset)
		if(GRAB_PASSIVE)
			offset = GRAB_PIXEL_SHIFT_PASSIVE
		if(GRAB_AGGRESSIVE)
			offset = GRAB_PIXEL_SHIFT_AGGRESSIVE
		if(GRAB_NECK)
			offset = GRAB_PIXEL_SHIFT_NECK
		if(GRAB_KILL)
			offset = GRAB_PIXEL_SHIFT_KILL
	var/same_loc = target.loc == loc
	var/direction = same_loc ? dir : get_dir(target, src)
	target.setDir(direction)
	target.update_layer()
	var/dir_filter = target.dir
	if(ISDIAGONALDIR(dir_filter))
		dir_filter = EWCOMPONENT(dir_filter)
	switch(dir_filter)
		if(NORTH)
			target.add_offsets(GRABBING_TRAIT, x_add = 0, y_add = offset, animate = animate)
		if(SOUTH)
			target.add_offsets(GRABBING_TRAIT, x_add = 0, y_add = -offset, animate = animate)
		if(EAST)
			if(target.lying_angle == LYING_ANGLE_WEST) //update the dragged dude's direction if we've turned
				target.set_lying_angle(LYING_ANGLE_EAST)
			target.add_offsets(GRABBING_TRAIT, x_add = offset, y_add = 0, animate = animate)
		if(WEST)
			if(target.lying_angle == LYING_ANGLE_EAST)
				target.set_lying_angle(LYING_ANGLE_WEST)
			target.add_offsets(GRABBING_TRAIT, x_add = -offset, y_add = 0, animate = animate)

/mob/living/proc/reset_pull_offsets(mob/living/target, override)
	if(!override && target.buckled)
		return
	update_layer()
	target.remove_offsets(GRABBING_TRAIT)

/mob/living/Move_Pulled(atom/moving_atom)
	. = ..()
	if(!. || !isliving(pulling))
		return .
	set_pull_offsets(pulling, grab_state)

/// Proc extender of quick equip verb when user tries to equip grab or pull.
/// Returning TRUE will add 1s. cooldown on the next move.
/mob/living/proc/on_grab_quick_equip(atom/movable/grabbed_thing, current_pull_hand)
	return FALSE

/mob/living/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	if(grabber.grab_state < GRAB_AGGRESSIVE || !isliving(grabbed_thing))
		return FALSE
	var/mob/living/target = grabbed_thing
	switch(grabber.a_intent)
		if(INTENT_HARM)
			if(target != src || !ishuman(target) || !ishuman(grabber) || target.body_position == LYING_DOWN)
				return FALSE
			var/mob/living/carbon/human/attacker = grabber
			var/mob/living/carbon/human/victim = target
			var/obj/item/organ/external/head/head = victim.get_organ(BODY_ZONE_HEAD)
			if(!head)
				return FALSE
			victim.visible_message(
				span_danger("[attacker] нанос[PLUR_IT_YAT(attacker)] удар головой в мягкие ткани черепа [victim.name]!"),
				span_userdanger("[attacker] нанос[PLUR_IT_YAT(attacker)] удар головой в мягкие ткани Вашего черепа!"),
			)
			attacker.do_attack_animation(victim, no_effect = TRUE)
			var/damage = 5
			if(attacker.head)
				damage += attacker.head.force * 3
			victim.apply_damage(damage*rand(90, 110)/100, BRUTE, BODY_ZONE_HEAD, victim.run_armor_check(head, MELEE))
			if(prob(40))
				victim.Knockdown(2 SECONDS)
			playsound(victim.loc, SFX_DESECRATION, 35, TRUE, -1)
			add_attack_logs(attacker, victim, "Headbutted")
			return TRUE

		if(INTENT_GRAB)
			if(grabber == src)
				return target.devoured(grabber)
	return FALSE

/mob/living/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents = TRUE)
	..()
	update_z(new_turf?.z)

/mob/living/proc/fakefireextinguish()
	return

/mob/living/proc/fakefire()
	return

/mob/living/extinguish_light(force = FALSE)
	for(var/obj/item/item as anything in get_equipped_items(INCLUDE_POCKETS | INCLUDE_HELD))
		item.extinguish_light(force)

/mob/living/throw_at(atom/target, range, speed, mob/thrower, spin, diagonals_first, datum/callback/callback, force, dodgeable, block_movement)
	stop_pulling()
	return ..()

/mob/living/hit_by_thrown_mob(mob/living/throwned_mob, datum/thrownthing/throwingdatum, damage, mob_hurt, self_hurt)
	if(throwned_mob == src || (movement_type & MOVETYPES_NOT_TOUCHING_GROUND) || !density)
		return
	playsound(src, 'sound/weapons/punch1.ogg', 50, TRUE)
	if(mob_hurt)
		return
	if(!self_hurt)
		take_organ_damage(damage)

	throwned_mob.take_organ_damage(damage)
	throwned_mob.Weaken(3 SECONDS)
	throwned_mob.visible_message(
		span_danger("[DECLENT_RU_CAP(throwned_mob, NOMINATIVE)] вреза[PLUR_ET_UT(throwned_mob)]ся в [declent_ru(ACCUSATIVE)], сбивая [GEND_HIS_HER(src)] с ног!"),
		span_userdanger("Вы врезаетесь в [declent_ru(ACCUSATIVE)]!")
	)

/mob/living/proc/get_visible_species()	// Used only in /mob/living/carbon/human and /mob/living/simple_animal/hostile/morph
	return UNKNOWN_STATUS_RUS

/**
 * Can this mob see in the dark
 *
 * Cursed version of checking lighting_cutoffs, just making orientation on nightvision see_in_dark analog
 *
**/
/mob/proc/has_nightvision()
	return nightvision >= 4

/mob/living/proc/examine_distance_check(atom/target)
	if(target in view(client.maxview(), client.eye))
		return TRUE

/mob/living/proc/hindered_inspection(atom/target)
	if(QDELETED(src) || QDELETED(target))
		return TRUE
	face_atom(target)
	if(!has_vision(information_only = TRUE))
		to_chat(src, boxed_message(span_notice("Здесь что-то есть, но вы не видите — что именно.")), MESSAGE_TYPE_INFO, confidential = TRUE)
		return TRUE
	return FALSE

/**
 * Sets the mob's direction lock towards a given atom.
 *
 * Arguments:
 * * a - The atom to face towards.
 * * track - If TRUE, updates our direction relative to the atom when moving.
 */
/mob/living/proc/set_forced_look(atom/A, track = FALSE)
	forced_look = track ? A.UID() : get_cardinal_dir(src, A)
	setDir()
	add_movespeed_modifier(/datum/movespeed_modifier/forced_look)
	to_chat(src, span_userdanger("Вы теперь смотрите в направлении [track ? A : dir2text(forced_look)]. Чтобы отменить, Shift+СКМ по себе."))
	throw_alert(ALERT_DIRECTION_LOCK, /atom/movable/screen/alert/direction_lock)

/**
 * Clears the mob's direction lock if enabled.
 *
 * Arguments:
 * * quiet - Whether to display a chat message.
 */
/mob/living/proc/clear_forced_look(quiet = FALSE)
	if(!forced_look)
		return
	forced_look = null
	remove_movespeed_modifier(/datum/movespeed_modifier/forced_look)
	if(!quiet)
		to_chat(src, span_notice("Блокировка направления отменена."))
	clear_alert(ALERT_DIRECTION_LOCK)

/mob/living/face_atom(atom/A)
	. = ..()
	if(. && isliving(pulling) && pulling.loc == loc)
		set_pull_offsets(pulling, grab_state)

/mob/living/setDir(newdir)
	if(forced_look)	// this should be an element at least
		if(isnum(forced_look))
			newdir = forced_look
		else
			var/atom/look_at = locateUID(forced_look)
			if(istype(look_at))
				newdir = get_cardinal_dir(src, look_at)
	return ..()

///Reports the event of the change in value of the buckled variable.
/mob/living/proc/set_buckled(new_buckled)
	if(new_buckled == buckled)
		return
	SEND_SIGNAL(src, COMSIG_LIVING_SET_BUCKLED, new_buckled)
	. = buckled
	buckled = new_buckled

	if(buckled)
		if(!HAS_TRAIT(buckled, TRAIT_NO_IMMOBILIZE))
			ADD_TRAIT(src, TRAIT_IMMOBILIZED, BUCKLED_TRAIT)
		switch(buckled.buckle_lying)
			if(NO_BUCKLE_LYING) // The buckle doesn't force a lying angle.
				REMOVE_TRAIT(src, TRAIT_FLOORED, BUCKLED_TRAIT)
			if(0) // Forcing to a standing position.
				REMOVE_TRAIT(src, TRAIT_FLOORED, BUCKLED_TRAIT)
				set_body_position(STANDING_UP)
			else // Forcing to a lying position.
				ADD_TRAIT(src, TRAIT_FLOORED, BUCKLED_TRAIT)
				set_body_position(LYING_DOWN)
				set_lying_angle(buckled.buckle_lying)
	else
		remove_traits(list(TRAIT_IMMOBILIZED, TRAIT_FLOORED), BUCKLED_TRAIT)
		if(.) // We unbuckled from something.
			var/atom/movable/old_buckled = .
			if(old_buckled.buckle_lying == 0) // The buckle forced us to stay up (like a chair)
				if(HAS_TRAIT(src, TRAIT_FLOORED)) // We want to rest or are otherwise floored, so let's drop on the ground.
					on_fall()
					set_body_position(LYING_DOWN)
				else if(resting)
					set_lying_on_rest()

/mob/living/set_pulledby(new_pulledby)
	. = ..()
	if(. == FALSE) //null is a valid value here, we only want to return if FALSE is explicitly passed.
		return .

	update_incapacitated()
	/*
	if(pulledby)
		if(!. && stat == SOFT_CRIT)
			ADD_TRAIT(src, TRAIT_IMMOBILIZED, PULLED_WHILE_SOFTCRIT_TRAIT)
	else if(. && stat == SOFT_CRIT)
		REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, PULLED_WHILE_SOFTCRIT_TRAIT)
	*/

/// Updates the grab state of the mob and updates movespeed
/mob/living/setGrabState(newstate)
	. = ..()
	update_hands_HUD()
	switch(grab_state)
		if(GRAB_PASSIVE)
			remove_movespeed_modifier(MOVESPEED_ID_MOB_GRAB_STATE)
		if(GRAB_AGGRESSIVE)
			add_movespeed_modifier(/datum/movespeed_modifier/grab_slowdown/aggressive)
		if(GRAB_NECK)
			add_movespeed_modifier(/datum/movespeed_modifier/grab_slowdown/neck)
		if(GRAB_KILL)
			add_movespeed_modifier(/datum/movespeed_modifier/grab_slowdown/kill)

/// Proc to append behavior to the condition of being handsblocked. Called when the condition starts.
/mob/living/proc/on_handsblocked_start()
	drop_from_hands()
	stop_pulling()
	stop_hand_bleedsuppress()
	add_traits(list(TRAIT_UI_BLOCKED, TRAIT_PULL_BLOCKED), TRAIT_HANDS_BLOCKED)

/// Proc to append behavior to the condition of being handsblocked. Called when the condition ends.
/mob/living/proc/on_handsblocked_end()
	remove_traits(list(TRAIT_UI_BLOCKED, TRAIT_PULL_BLOCKED), TRAIT_HANDS_BLOCKED)

/**
 * Changes the inclination angle of a mob, used by humans and others to differentiate between standing up and prone positions.
 *
 * In BYOND-angles 0 is NORTH, 90 is EAST, 180 is SOUTH and 270 is WEST.
 * This usually means that 0 is standing up, 90 and 270 are horizontal positions to right and left respectively, and 180 is upside-down.
 * Mobs that do now follow these conventions due to unusual sprites should require a special handling or redefinition of this proc, due to the density and layer changes.
 * The return of this proc is the previous value of the modified lying_angle if a change was successful (might include zero), or null if no change was made.
 */
/mob/living/proc/set_lying_angle(new_lying)
	if(new_lying == lying_angle)
		return
	. = lying_angle
	lying_angle = new_lying
	if(lying_angle != lying_prev)
		update_transform()
		lying_prev = lying_angle
		pulledby?.set_pull_offsets(src, pulledby.grab_state)

/// Changes the value of the [living/body_position] variable. Call this before set_lying_angle()
/mob/living/proc/set_body_position(new_value)
	if(body_position == new_value)
		return
	if((new_value == LYING_DOWN) && !(mobility_flags & MOBILITY_LIEDOWN))
		return
	. = body_position
	body_position = new_value
	SEND_SIGNAL(src, COMSIG_LIVING_SET_BODY_POSITION, new_value, .)
	if(new_value == LYING_DOWN) // From standing to lying down.
		on_lying_down()
	else // From lying down to standing up.
		on_standing_up()

/// Proc to append behavior to the condition of being floored. Called when the condition starts.
/mob/living/proc/on_floored_start()
	if(body_position == STANDING_UP) //force them on the ground
		on_fall()
		set_body_position(LYING_DOWN)

/// Proc to append behavior to the condition of being floored. Called when the condition ends.
/mob/living/proc/on_floored_end()
	if(!resting)
		get_up()

#define LYING_OFFSET "lying_offset"
/// Proc to append behavior related to lying down.
/mob/living/proc/on_lying_down(new_lying_angle)
	update_layer()
	add_traits(list(TRAIT_UI_BLOCKED, TRAIT_PULL_BLOCKED, TRAIT_UNDENSE), LYING_DOWN_TRAIT)
	if(HAS_TRAIT(src, TRAIT_FLOORED) && !(dir & (NORTH|SOUTH)))
		setDir(pick(NORTH, SOUTH)) // We are and look helpless.
	if(rotate_on_lying)
		add_offsets(LYING_OFFSET, y_add = pixel_y_lying_offset)
	if(!buckled || buckled.buckle_lying == NO_BUCKLE_LYING)
		lying_angle_on_lying_down(new_lying_angle)

/// Special interaction on lying down, to transform its sprite by a rotation. Used on carbon level.
/mob/living/proc/lying_angle_on_lying_down(new_lying_angle)
	return

/// Proc to append behavior related to lying down.
/mob/living/proc/on_standing_up()
	update_layer()
	remove_traits(list(TRAIT_UI_BLOCKED, TRAIT_PULL_BLOCKED, TRAIT_UNDENSE), LYING_DOWN_TRAIT)
	// Make sure it doesn't go out of the southern bounds of the tile when standing.
	remove_offsets(LYING_OFFSET)
	set_lying_angle(0)

#undef LYING_OFFSET

/// Returns what the body_position_pixel_y_offset should be if the current size were `value`
/mob/living/proc/get_transform_translation_size(value)
	return (value-1) * get_cached_height() * 0.5

GAME_VERB_PROC(/mob/living, toggle_resting, "Лечь", VERB_CATEGORY_IC)

	set_resting(!resting, silent = FALSE)

///Proc to hook behavior to the change of value in the resting variable.
/mob/living/proc/set_resting(new_resting, silent = TRUE, instant = FALSE)
	if(!(mobility_flags & MOBILITY_REST))
		return
	if(new_resting == resting)
		return

	. = resting
	resting = new_resting
	if(new_resting)
		if(body_position == LYING_DOWN)
			if(!silent)
				to_chat(src, span_notice("Теперь вы будете стараться оставаться в положении лёжа."))
		else if(HAS_TRAIT(src, TRAIT_FORCED_STANDING) || (buckled && buckled.buckle_lying != NO_BUCKLE_LYING))
			if(!silent)
				to_chat(src, span_notice("Вы ляжете при первой возможности."))
		else
			if(!silent)
				to_chat(src, span_notice("Вы ложитесь."))
			set_lying_on_rest(instant)
	else
		if(body_position == STANDING_UP)
			if(!silent)
				to_chat(src, span_notice("Теперь вы будете стараться оставаться в положении стоя."))
		else if(HAS_TRAIT(src, TRAIT_FLOORED) || (buckled && buckled.buckle_lying != NO_BUCKLE_LYING))
			if(!silent)
				to_chat(src, span_notice("Вы встанете при первой возможности."))
		else
			if(!silent)
				to_chat(src, span_notice("Вы встаёте."))
			get_up(instant)

	SEND_SIGNAL(src, COMSIG_LIVING_RESTING, new_resting, silent, instant)
	update_resting()

/// Proc to append and redefine behavior to the change of the [/mob/living/var/resting] variable.
/mob/living/proc/update_resting()
	//update_rest_hud_icon()
	return

/// Change the [body_position] to [LYING_DOWN] and update associated behavior.
/mob/living/proc/set_lying_on_rest(instant = FALSE)
	set waitfor = FALSE

	if(!instant && !do_after(src, 1 SECONDS, src, DA_IGNORE_USER_LOC_CHANGE|DA_IGNORE_HELD_ITEM|DA_IGNORE_RESTRAINED, extra_checks = CALLBACK(src, TYPE_PROC_REF(/mob/living, lying_down_checks_callback)), interaction_key = DOAFTER_SOURCE_LYING_DOWN, max_interact_count = 1))
		return
	if(!lying_down_checks_callback())
		return

	set_body_position(LYING_DOWN)
	post_lying_on_rest()

/// Any post effects like icons changes place here
/mob/living/proc/post_lying_on_rest()
	return

/mob/living/proc/lying_down_checks_callback()
	if(!resting || body_position == LYING_DOWN || HAS_TRAIT(src, TRAIT_FORCED_STANDING) || (buckled && buckled.buckle_lying != NO_BUCKLE_LYING))
		return FALSE
	return TRUE

/// Change the [body_position] to [STANDING_UP] and update associated behavior.
/mob/living/proc/get_up(instant = FALSE)
	set waitfor = FALSE

	if(!instant && !do_after(src, 1 SECONDS, src, DA_IGNORE_USER_LOC_CHANGE|DA_IGNORE_LYING|DA_IGNORE_HELD_ITEM|DA_IGNORE_RESTRAINED, extra_checks = CALLBACK(src, TYPE_PROC_REF(/mob/living, get_up_checks_callback)), interaction_key = DOAFTER_SOURCE_GETTING_UP, max_interact_count = 1))
		return
	if(!get_up_checks_callback())
		return
	set_body_position(STANDING_UP)
	post_get_up()

/// Any post effects like icons changes place here
/mob/living/proc/post_get_up()
	return

/mob/living/proc/get_up_checks_callback()
	if(resting || body_position == STANDING_UP || HAS_TRAIT(src, TRAIT_FLOORED) || (buckled && buckled.buckle_lying != NO_BUCKLE_LYING))
		return FALSE
	return TRUE

/// Called when mob changes from a standing position into a prone while lacking the ability to stand up at the moment.
/mob/living/proc/on_fall()
	SHOULD_CALL_PARENT(TRUE)

	SEND_SIGNAL(src, COMSIG_LIVING_THUD)
	return

/mob/living/set_stat(new_stat)
	. = ..()
	if(isnull(.))
		return .

	switch(.) //Previous stat.
		if(CONSCIOUS)
			if(stat >= UNCONSCIOUS)
				ADD_TRAIT(src, TRAIT_IMMOBILIZED, TRAIT_KNOCKEDOUT)
			add_traits(list(TRAIT_HANDS_BLOCKED, TRAIT_INCAPACITATED, TRAIT_FLOORED), STAT_TRAIT)
			set_typing_indicator(FALSE)
			update_sight()
			update_blind_effects()
			update_blurry_effects()
			update_unconscious_overlay()
		if(UNCONSCIOUS)
			update_sight()
			update_blind_effects()
			update_blurry_effects()
			update_unconscious_overlay()
		if(DEAD)
			REMOVE_TRAIT(src, TRAIT_DEAF, STAT_TRAIT)
			update_sight()
			update_blind_effects()
			update_blurry_effects()
			update_unconscious_overlay()
			add_to_alive_mob_list()
			remove_from_dead_mob_list()

	switch(stat) //Current stat.
		if(CONSCIOUS)
			if(. >= UNCONSCIOUS)
				REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, TRAIT_KNOCKEDOUT)
			remove_traits(list(TRAIT_HANDS_BLOCKED, TRAIT_INCAPACITATED, TRAIT_FLOORED), STAT_TRAIT)
		if(DEAD)
			ADD_TRAIT(src, TRAIT_DEAF, STAT_TRAIT)
			SetDizzy(0)
			SetJitter(0)
			SetLoseBreath(0)
			SetDisgust(0)
			SetEyeBlurry(0)
			remove_from_alive_mob_list()
			add_to_dead_mob_list()

/// Updates hands HUD element.
/mob/living/proc/update_hands_HUD()
	if(!hud_used)
		return
	for(var/atom/movable/screen/inventory/hand/hand_box as anything in hud_used.hand_slots)
		hand_box.update_icon(UPDATE_OVERLAYS)

/// Gets movable in currently active hand.
/mob/living/proc/get_active_pull_hand(skip_handless_pull = TRUE)
	if(!pulling || isnull(pull_hand))
		return null
	if(!skip_handless_pull && pull_hand == PULL_WITHOUT_HANDS)
		return pulling
	if(pull_hand == hand)
		return pulling
	return null

/// Gets movable in currently inactive hand.
/mob/living/proc/get_inactive_pull_hand(skip_handless_pull = TRUE)
	if(!pulling || isnull(pull_hand))
		return null
	if(!skip_handless_pull && pull_hand == PULL_WITHOUT_HANDS)
		return pulling
	if(pull_hand != hand)
		return pulling
	return null

/// Proc used to correctly update current layer for living mobs.
/mob/living/proc/update_layer()
	if(pulledby && loc == pulledby.loc)
		layer = (pulledby.dir & NORTH) ? pulledby.layer - 0.001 : pulledby.layer + 0.001
		return
	layer = (body_position == LYING_DOWN) ? LYING_MOB_LAYER : initial(layer)

/**
 * Updates mob's SSD status with all the necessaey checks.
 *
 * Arguments:
 * * enable (boolean) - `TRUE` to set SSD status, `FALSE` to remove.
 *
 * Returns `TRUE` on success, `FALSE` otherwise.
 */
/mob/living/proc/set_SSD(enable)
	if(!mind || !last_known_ckey)	// mindless / non player mobs are skipped
		return FALSE

	if(enable)
		if(stat == DEAD)	// dead mobs are skipped, unless we are removing SSD status
			return FALSE
		if(!mind.active || (ckey && ckey[1] == "@"))	// aghosting will do this, we want to avoid SSDing admemes
			return FALSE
		if(!isnull(player_logged))	// already in SSD, return TRUE and we are done
			return TRUE
		// this causes instant sleep and tags a player as SSD. See [/proc/handle_SSD()] for furthering SSD
		player_logged = 0
		Sleeping(4 SECONDS)
		. = TRUE
	else
		if(isnull(player_logged))	// SSD status is removed already, return TRUE and we are done
			return TRUE
		player_logged = null
		. = TRUE

	update_ssd_overlay()	// special SSD overlay handling

GAME_VERB_HIDDEN(/mob/living, succumb, "succumb")
	VERB_ARG(whispered, VERB_ARG_TYPE_NUM, VERB_ARG_SOURCE_INPUT)
	// if you use the verb you better mean it
	do_succumb(!whispered)

/mob/living/proc/do_succumb(cancel_on_no_words)
	if(stat == DEAD)
		to_chat(src, span_notice("Слишком поздно, вы уже мертвы!"))
		return
	if(health >= HEALTH_THRESHOLD_CRIT)
		to_chat(src, span_warning("Вы не можете сдаться смерти! Эта жизнь продолжается!"))
		return

	last_words = null // In case we kept some from last time
	var/final_words = tgui_input_text(src, "Каковы ваши последние слова?", "Goodnight, Sweet Prince")

	if(isnull(final_words) && cancel_on_no_words)
		to_chat(src, span_notice("Вы решаете, что ещё не готовы умирать."))
		return

	if(stat == DEAD)
		return

	if(health >= HEALTH_THRESHOLD_CRIT)
		to_chat(src, span_warning("Вы не можете сдаться смерти! Эта жизнь продолжается!"))
		return

	if(!isnull(final_words))
		last_words = final_words
		whisper(final_words)

	create_log(MISC_LOG, "has succumbed to death with [round(health, 0.1)] points of health")
	adjustOxyLoss(max(health - HEALTH_THRESHOLD_DEAD, 0))
	// super check for weird mobs, including ones that adjust hp
	// we don't want to go overboard and gib them, though
	for(var/i in 1 to 5)
		if(health < HEALTH_THRESHOLD_DEAD)
			break
		take_overall_damage(max(5, health - HEALTH_THRESHOLD_DEAD), 0)

	if(!isnull(final_words))
		addtimer(CALLBACK(src, PROC_REF(death)), 1 SECONDS)
	else
		death()
	to_chat(src, span_notice("Вы сдаётесь и принимаете смерть."))
	apply_status_effect(STATUS_EFFECT_RECENTLY_SUCCUMBED)

/// Updates damage slowdown accordingly to the current health
/mob/living/proc/update_movespeed_damage_modifiers()
	return

/mob/living/magic_charge_act(mob/user)
	if(LAZYLEN(mob_spell_list))
		for(var/datum/action/cooldown/spell/spell as anything in mob_spell_list)
			if(spell.next_use_time >= world.time)
				continue

			spell.reset_spell_cooldown()
			. |= RECHARGE_SUCCESSFUL

	if(LAZYLEN(mind?.spell_list))
		for(var/datum/action/cooldown/spell/spell as anything in mind?.spell_list)
			if(spell.next_use_time >= world.time)
				continue

			spell.reset_spell_cooldown()
			. |= RECHARGE_SUCCESSFUL

	to_chat(src, span_notice("Вы чувствуете [(. & RECHARGE_SUCCESSFUL) ? "поток магической энергии, это приятно!" : "себя очень странно на мгновение, но это проходит."]"))

/mob/living/proc/set_name()
	if(numba == 0)
		numba = rand(1, 1000)
	name = "[name] ([numba])"
	real_name = name

// used by secbot and monkeys Crossed
/mob/living/proc/knockOver(mob/living/carbon/target)
	if(target.key) //save us from monkey hordes
		target.visible_message(span_warning("[pick( \
			"[target] спотыка[PLUR_ET_YUT(target)]ся об [declent_ru(GENITIVE)]!", \
			"[target] опрокидыва[PLUR_ET_YUT(target)]ся на [declent_ru(GENITIVE)]!", \
			"[target] отлета[PLUR_ET_YUT(target)] с пути [declent_ru(GENITIVE)]!", \
			"[DECLENT_RU_CAP(src, NOMINATIVE)] сбивает [target]!", \
			"[DECLENT_RU_CAP(src, NOMINATIVE)] влетает в [target], заставляя [GEND_HIS_HER(target)] упасть!", \
			"[DECLENT_RU_CAP(src, NOMINATIVE)] опрокидывает [target]!")]")
		)

/mob/living/proc/get_fracture_spread_bonus(is_left_hand = TRUE)
	return 0

/// Prints an ominous message if something bad is going to happen to you
/mob/living/proc/ominous_nosebleed()
	to_chat(src, span_warning("You feel a bit nauseous for just a moment."))


/**
 * Adds an offset to the mob's pixel position.
 *
 * * source: The source of the offset, a string
 * * w_add: pixel_w offset
 * * x_add: pixel_x offset
 * * y_add: pixel_y offset
 * * z_add: pixel_z offset
 * * animate: If TRUE, the mob will animate to the new position. If FALSE, it will instantly move.
 */
/mob/living/proc/add_offsets(source, w_add, x_add, y_add, z_add, animate = TRUE)
	LAZYINITLIST(offsets)
	if(isnum(w_add))
		LAZYSET(offsets[PIXEL_W_OFFSET], source, w_add)
	if(isnum(x_add))
		LAZYSET(offsets[PIXEL_X_OFFSET], source, x_add)
	if(isnum(y_add))
		LAZYSET(offsets[PIXEL_Y_OFFSET], source, y_add)
	if(isnum(z_add))
		LAZYSET(offsets[PIXEL_Z_OFFSET], source, z_add)
	update_offsets(animate)

/**
 * Goes through all pixel adjustments and removes any tied to the passed source.
 *
 * * source: The source of the offset to remove
 * * animate: If TRUE, the mob will animate to the position with any offsets removed. If FALSE, it will instantly move.
 */
/mob/living/proc/remove_offsets(source, animate = TRUE)
	for(var/offset in offsets)
		LAZYREMOVE(offsets[offset], source)
		ASSOC_UNSETEMPTY(offsets, offset)
	UNSETEMPTY(offsets)
	update_offsets(animate)

/**
 * Updates the mob's pixel position according to the offsets.
 *
 * * animate: If TRUE, the mob will animate to the new position. If FALSE, it will instantly move.
 *
 * Returns TRUE if the mob's position has changed, FALSE otherwise.
 */
/mob/living/proc/update_offsets(animate = FALSE)
	var/new_w = base_pixel_w
	var/new_x = base_pixel_x
	var/new_y = base_pixel_y
	var/new_z = base_pixel_z

	for(var/offset_key in LAZYACCESS(offsets, PIXEL_W_OFFSET))
		new_w += offsets[PIXEL_W_OFFSET][offset_key]
	for(var/offset_key in LAZYACCESS(offsets, PIXEL_X_OFFSET))
		new_x += offsets[PIXEL_X_OFFSET][offset_key]
	for(var/offset_key in LAZYACCESS(offsets, PIXEL_Y_OFFSET))
		new_y += offsets[PIXEL_Y_OFFSET][offset_key]
	for(var/offset_key in LAZYACCESS(offsets, PIXEL_Z_OFFSET))
		new_z += offsets[PIXEL_Z_OFFSET][offset_key]

	if(new_w == pixel_w && new_x == pixel_x && new_y == pixel_y && new_z == pixel_z)
		return FALSE

	SEND_SIGNAL(src, COMSIG_LIVING_UPDATE_OFFSETS, new_x, new_y, new_w, new_z, animate)

	if(!animate)
		pixel_w = new_w
		pixel_x = new_x
		pixel_y = new_y
		pixel_z = new_z
		return TRUE

	// ensures the floating animation doesn't mess with our animation
	if(HAS_TRAIT(src, TRAIT_MOVE_FLOATING))
		ADD_TRAIT(src, TRAIT_NO_FLOATING_ANIM, UPDATE_OFFSET_TRAIT)
		addtimer(TRAIT_CALLBACK_REMOVE(src, TRAIT_NO_FLOATING_ANIM, UPDATE_OFFSET_TRAIT), 0.3 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE)

	animate(src,
		pixel_w = new_w,
		pixel_x = new_x,
		pixel_y = new_y,
		pixel_z = new_z,
		flags = ANIMATION_PARALLEL,
		time = UPDATE_TRANSFORM_ANIMATION_TIME,
	)
	return TRUE

/**
 * Checks if we are offset by the passed source for the passed pixel.
 *
 * * source: The source of the offset
 * If not supplied, it will report the total offset of the passed pixel.
 * * pixel: Optional, The pixel to check.
 * If not supplied, just reports if it's offset by the source at all (returning the first offset found).
 *
 * Returns the offset if we are, 0 otherwise.
 */
/mob/living/proc/has_offset(source, pixel)
	if(isnull(source) && isnull(pixel))
		stack_trace("has_offset() requires at least one argument.")
		return 0

	if(isnull(source))
		if(!length(offsets?[pixel]))
			return 0

		var/total_found_offset = 0
		for(var/found_offset in offsets[pixel])
			total_found_offset += has_offset(found_offset, pixel)
		return total_found_offset

	if(isnull(pixel))
		for(var/found_pixel in offsets)
			var/found_offset = has_offset(source, found_pixel)
			if(found_offset)
				return found_offset

		return 0

	return offsets?[pixel]?[source] || 0

// Updates offsets if base pixel changes
// Future TODO: move base pixel onto /obj and make mobs just set a base pixel using a source
/mob/living/set_base_pixel_x(new_value)
	. = ..()
	update_offsets()

/mob/living/set_base_pixel_y(new_value)
	. = ..()
	update_offsets()

/// Returns a string for the specified body zone. If we have a bodypart in this zone, refers to its plaintext_zone instead.
/mob/living/proc/parse_zone_with_bodypart(zone)
	var/obj/item/organ/external/part = get_bodypart(zone)

	return part?.plaintext_zone || parse_zone(zone)

/mob/living/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(!isgun(held_item))
		return

	var/obj/item/gun/held_gun = held_item
	if(!held_gun.can_hold_up || user.a_intent != INTENT_HARM)
		return

	context[SCREENTIP_CONTEXT_RMB] = "Взять на мушку"
	return CONTEXTUAL_SCREENTIP_SET

/mob/living/proc/adjust_max_health(amount)
	maxHealth = (maxHealth + amount)
	updatehealth()

/**
 * Used to update the makeup on a human and apply/remove lipstick traits, then store/unstore them on the head object in case it gets severed
 **/
/mob/living/proc/update_lips(new_style, new_color, apply_trait, update = TRUE)
	return

/**
 * A wrapper for [mob/living/carbon/human/proc/update_lips] that sets the lip style and color to null.
 **/
/mob/living/proc/clean_lips()
	return

/mob/living/proc/set_gene_stability(value)
	if(gene_stability == value)
		return

	gene_stability = value

	if(ignore_gene_stability)
		return

	if(value < GENETIC_DAMAGE_STAGE_3)
		apply_status_effect(/datum/status_effect/gene_instability/major/critical)
		return

	if(value < GENETIC_DAMAGE_STAGE_2)
		apply_status_effect(/datum/status_effect/gene_instability/major)
		return

	if(value < GENETIC_DAMAGE_STAGE_1)
		apply_status_effect(/datum/status_effect/gene_instability/minor)
		return
	remove_status_effect(/datum/status_effect/gene_instability)

/mob/living/proc/embed_item_inside(obj/item/thing, embedded_zone, silent = FALSE)
	return

/mob/living/proc/vomit(
	vomit_flags = VOMIT_CATEGORY_DEFAULT,
	vomit_type = /obj/effect/decal/cleanable/vomit/toxic,
	lost_nutrition = VOMIT_NUTRITION_LOSS,
	stun_base_time = VOMIT_STUN_TIME,
	distance = VOMIT_DISTANCE,
)
	return

/mob/living/proc/check_brain_for_complex_interactions()
	return getBrainLoss() < 60

/mob/living/proc/get_static_viruses() //used when creating blood and other infective objects
	if(!LAZYLEN(diseases))
		return
	var/list/datum/disease/result = list()
	for(var/datum/disease/virus/disease in diseases)
		var/static_virus = disease.Copy()
		result += static_virus
	return result

/**
 * add_body_temperature_change Adds modifications to the body temperature
 *
 * This collects all body temperature changes that the mob is experiencing to the list body_temp_changes
 * the aggrogate result is used to derive the new body temperature for the mob
 *
 * arguments:
 * * key_name (str) The unique key for this change, if it already exist it will be overridden
 * * amount (int) The amount of change from the base body temperature
 */
/mob/living/proc/add_body_temperature_change(key_name, amount)
	LAZYSET(body_temp_changes, "[key_name]", amount)

/**
 * remove_body_temperature_change Removes the modifications to the body temperature
 *
 * This removes the recorded change to body temperature from the body_temp_changes list
 *
 * arguments:
 * * key_name (str) The unique key for this change that will be removed
 */
/mob/living/proc/remove_body_temperature_change(key_name)
	LAZYREMOVE(body_temp_changes, key_name)

/**
 * get_body_temp_normal_change Returns the aggregate change to body temperature
 *
 * This aggregates all the changes in the body_temp_changes list and returns the result
 */
/mob/living/proc/get_body_temp_normal_change()
	if(!body_temp_changes)
		return 0
	var/total_change = 0
	for(var/change in body_temp_changes)
		total_change += body_temp_changes["[change]"]
	return total_change

/**
 * get_body_temp_normal Returns the mobs normal body temperature with any modifications applied
 *
 * This applies the result from proc/get_body_temp_normal_change() against the BODYTEMP_NORMAL and returns the result
 *
 * arguments:
 * * apply_change (optional) Default True This applies the changes to body temperature normal
 */
/mob/living/proc/get_body_temp_normal(apply_change = TRUE)
	if(!apply_change)
		return BODYTEMP_NORMAL
	return BODYTEMP_NORMAL + get_body_temp_normal_change()

///Returns the body temperature at which this mob will start taking heat damage.
/mob/living/proc/get_body_temp_heat_damage_limit()
	return BODYTEMP_HEAT_DAMAGE_LIMIT

///Returns the body temperature at which this mob will start taking cold damage.
/mob/living/proc/get_body_temp_cold_damage_limit()
	return BODYTEMP_COLD_DAMAGE_LIMIT

/// Gets the gas mixture the mob is exposed to: the air of the container it is directly inside, if the container holds any, otherwise the air of its turf.
/mob/living/proc/get_environment_air()
	var/datum/gas_mixture/environment = astype(loc, /obj)?.return_obj_air()
	if(!isnull(environment))
		return environment

	var/turf/location = get_turf(src)
	if(isnull(location))
		return null

	return location.get_air()

