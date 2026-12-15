#define BUBBLEGUM_SMASH (health <= maxHealth * 0.5 || second_life) // angery
#define BUBBLEGUM_CAN_ENRAGE (enrage_till + (enrage_time * 2) <= world.time)
#define BUBBLEGUM_IS_ENRAGED (enrage_till > world.time)

/*

BUBBLEGUM

Bubblegum spawns randomly wherever a lavaland creature is able to spawn. It is the most powerful slaughter demon in existence.
Bubblegum's footsteps are heralded by shaking booms, proving its tremendous size.

It acts as a melee creature, chasing down and attacking its target while also using different attacks to augment its power

It leaves blood trails behind wherever it goes, its clones do as well.
It tries to strike at its target through any bloodpools under them; if it fails to do that.
If it does warp it will enter an enraged state, becoming immune to all projectiles, becoming much faster, and dealing damage and knockback to anything that gets in the cloud around it.
It may summon clones charging from all sides, one of these charges being bubblegum himself.
It can charge at its target, and also heavily damaging anything directly hit in the charge.
If at half health it will start to charge from all sides with clones.

When Bubblegum dies, it leaves behind a chest that contains:
	1. A H.E.C.K. mining suit
	2. A spellblade that can slice off limbs at range

Difficulty: Hard

*/

/mob/living/simple_animal/hostile/megafauna/bubblegum
	name = "bubblegum"
	desc = "В иерархии демонов резни, он — король."
	health = 2500
	maxHealth = 2500
	attacktext = "кромсает"
	attack_sound = 'sound/misc/demon_attack1.ogg'
	icon_state = "bubblegum"
	icon_living = "bubblegum"
	friendly = "пристально смотрит"
	icon = 'icons/mob/lavaland/96x96megafauna.dmi'
	speak_emote = list("рычит")
	armour_penetration = 40
	melee_damage_lower = 40
	melee_damage_upper = 40
	speed = 5
	move_to_delay = 5
	retreat_distance = 5
	minimum_distance = 5
	rapid_melee = 8 // every 1/4 second
	melee_queue_distance = 20 // as far as possible really, need this because of blood warp
	ranged = TRUE
	pixel_x = -32
	base_pixel_x = -32
	del_on_death = TRUE
	crusher_loot = list(/obj/structure/closet/crate/necropolis/bubblegum/crusher)
	loot = list(/obj/structure/closet/crate/necropolis/bubblegum)
	blood_volume = BLOOD_VOLUME_MAXIMUM //BLEED FOR ME
	var/actively_moving = FALSE
	var/turf/charging
	var/enrage_till = 0
	var/enrage_time = 70
	/// Is it on its enraged exclusive second life?
	var/second_life = FALSE
	/// Does it have a portal to the funny second life arena created?
	var/obj/effect/portal/redspace/second_life_portal
	/// Max healing bubblegum can get from being enraged
	var/maximum_enraged_healing = 500
	/// Enraged healing recived
	var/enraged_healing = 0
	/// Summoned by Vazz: not counted by the "only one Bubblegum" rule, and charges through him without a collision.
	var/is_vazz_summon = FALSE
	achievement_type = /datum/award/achievement/boss/bubblegum_kill
	crusher_achievement_type = /datum/award/achievement/boss/bubblegum_crusher
	score_achievement_type = /datum/award/score/bubblegum_score
	deathmessage = "погружается в лужу крови, покидая битву. Вы победили... на сей раз."
	death_sound = 'sound/misc/enter_blood.ogg'
	attack_action_types = list(
		/datum/action/innate/megafauna_attack/triple_charge,
		/datum/action/innate/megafauna_attack/hallucination_charge,
		/datum/action/innate/megafauna_attack/hallucination_surround,
		/datum/action/innate/megafauna_attack/blood_warp,
	)

/mob/living/simple_animal/hostile/megafauna/bubblegum/get_ru_names()
	return alist(
		NOMINATIVE = "Бубльгум",
		GENITIVE = "Бубльгума",
		DATIVE = "Бубльгуму",
		ACCUSATIVE = "Бубльгума",
		INSTRUMENTAL = "Бубльгумом",
		PREPOSITIONAL = "Бубльгуме",
	)

/mob/living/simple_animal/hostile/megafauna/bubblegum/Initialize(mapload)
	. = ..()
	if(true_spawn)
		for(var/mob/living/simple_animal/hostile/megafauna/bubblegum/B in GLOB.alive_mob_list)
			if(B != src && !B.is_vazz_summon)
				qdel(src) //There can be only one
				return
	ADD_TRAIT(src, TRAIT_NO_FLOATING_ANIM, INNATE_TRAIT)
	AddElement(/datum/element/simple_flying)

/datum/action/innate/megafauna_attack/triple_charge
	name = "Тройной заряд"
	button_icon = 'icons/mob/actions/actions.dmi'
	button_icon_state = "sniper_zoom"
	chosen_message = span_colossus_alt("Вы трижды атакуете цель, на которую нажмёте.")
	chosen_attack_num = 1

/datum/action/innate/megafauna_attack/hallucination_charge
	name = "Заряд галлюцинаций"
	button_icon = 'icons/effects/bubblegum.dmi'
	button_icon_state = "smack ya one"
	chosen_message = span_colossus_alt("Вы атакуете цель, на которую нажмёте, с галлюцинациями.")
	chosen_attack_num = 2

/datum/action/innate/megafauna_attack/hallucination_surround
	name = "Окружение цели"
	button_icon = 'icons/turf/walls/wall.dmi'
	button_icon_state = "wall"
	chosen_message = span_colossus_alt("Вы окружаете цель, на которую нажмёте, с галлюцинациями.")
	chosen_attack_num = 3

/datum/action/innate/megafauna_attack/blood_warp
	name = "Кровавый варп"
	button_icon = 'icons/effects/blood.dmi'
	button_icon_state = "floor1"
	chosen_message = span_colossus_alt("Вы телепортируетесь к крови вокруг выбранной позиции.")
	chosen_attack_num = 4

/mob/living/simple_animal/hostile/megafauna/bubblegum/enrage()
	. = ..()
	if(!.)
		return

	maxHealth = 2000 //Less health, as a phase 2
	health = 2000
	rapid_melee = 12 //Don't stand still
	vision_range = 18
	loot = list(/obj/effect/decal/cleanable/blood/gibs/bubblegum) //You'll get it in phase 2.
	crusher_loot = list(/obj/effect/decal/cleanable/blood/gibs/bubblegum)
	RegisterSignal(src, COMSIG_HOSTILE_FOUND_TARGET, PROC_REF(i_see_you))
	for(var/mob/living/carbon/human/H in range(18)) //suprise motherfucker bubblegum wakes up fast
		to_chat(H, span_colossus("<b>Ты СМЕЕШЬ оскорблять моё тело этими конструкциями? Я проклинаю тебя, как ты проклинаешь МЕНЯ!</b>"))
		FindTarget(list(H)) //From down town with the pile driver

/mob/living/simple_animal/hostile/megafauna/bubblegum/unrage()
	return //They are pissed. Also whoever enraged them is stuck fighting them so, kinda a M.A.D situation.

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/i_see_you(source, target)
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	H.apply_status_effect(STATUS_EFFECT_BUBBLEGUM_CURSE, src)
	if(second_life)
		H.clear_fullscreen("bubblegum")
		H.overlay_fullscreen("bubblegum", /atom/movable/screen/fullscreen/fog, 2)

/mob/living/simple_animal/hostile/megafauna/bubblegum/death(gibbed)
	QDEL_NULL(second_life_portal)
	if(enraged && !second_life)
		var/obj/structure/closet/crate/necropolis/bubblegum/bait/jebait = new /obj/structure/closet/crate/necropolis/bubblegum/bait(get_turf(src))
		var/obj/effect/bubblegum_trigger/great_chest_ahead = new /obj/effect/bubblegum_trigger(jebait, ListTargets())
		new /obj/effect/landmark/spawner/bubblegum_exit(get_turf(src))
		great_chest_ahead.forceMove(jebait)
	if(second_life)
		var/area/A = get_area(src)
		for(var/mob/M in A)
			to_chat(M, span_colossus("<b>ТЫ СУКА... Я... Я... до тебя доберусь. Наслаждайся последними днями своей жизни...</b>"))
		new /obj/effect/bubblegum_exit(get_turf(src))
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/OpenFire(atom/A)
	if(second_life)
		Shoot(A)

	if(charging)
		return

	anger_modifier = clamp(((maxHealth - health)/60),0,20)
	enrage_time = initial(enrage_time) * clamp(anger_modifier / 20, 0.5, 1)
	ranged_cooldown = world.time + 50

	if(client)
		switch(chosen_attack)
			if(1)
				triple_charge()
			if(2)
				hallucination_charge()
			if(3)
				surround_with_hallucinations()
			if(4)
				blood_warp()
		return

	if(!try_bloodattack() || prob(25 + anger_modifier))
		blood_warp()

	if(!BUBBLEGUM_SMASH)
		triple_charge()
	else
		if(prob(25) && enraged)
			hit_up_narsi()
			return
		if(prob(50 + anger_modifier))
			hallucination_charge()
		else
			surround_with_hallucinations()

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/triple_charge()
	charge(delay = 9)
	UNTIL_DEATH_CHECK(src, !charging)
	charge(delay = 6)
	UNTIL_DEATH_CHECK(src, !charging)
	charge(delay = 3)
	SetRecoveryTime(15)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/hallucination_charge()
	if(!BUBBLEGUM_SMASH || prob(33))
		hallucination_charge_around(times = 6, delay = 12)
		SetRecoveryTime(10)
	else
		hallucination_charge_around(times = 4, delay = 14)
		UNTIL_DEATH_CHECK(src, !charging)
		hallucination_charge_around(times = 4, delay = 12)
		UNTIL_DEATH_CHECK(src, !charging)
		hallucination_charge_around(times = 4, delay = 11)
		UNTIL_DEATH_CHECK(src, !charging)
		triple_charge()
		SetRecoveryTime(20)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/surround_with_hallucinations()
	for(var/i = 1 to 5)
		INVOKE_ASYNC(src, PROC_REF(hallucination_charge_around), 2, 8, 2, FALSE, 4)
		if(ismob(target))
			charge(delay = 9)
			UNTIL_DEATH_CHECK(src, !charging)
		else
			SLEEP_CHECK_DEATH(src, 2 SECONDS)
	SetRecoveryTime(20)

#define BUBLEGUM_CHARGE_SPEED 0.4

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/charge(atom/chargeat = target, delay = 5, chargepast = 2)
	if(!chargeat)
		return
	var/turf/chargeturf = get_turf(chargeat)
	if(!chargeturf || chargeturf.z != z)
		return
	var/dir = get_dir(src, chargeturf)
	var/turf/target_turf = get_ranged_target_turf(chargeturf, dir, chargepast)
	if(!target_turf)
		return
	GLOB.move_manager.stop_looping(src)
	new /obj/effect/temp_visual/dragon_swoop/bubblegum(target_turf)
	charging = target_turf
	actively_moving = FALSE
	INVOKE_ASYNC(src, PROC_REF(DestroySurroundings))
	setDir(dir)
	var/obj/effect/temp_visual/decoy/decoy = new(loc, src)
	animate(decoy, alpha = 0, color = "#FF0000", transform = matrix() * 2, time = 0.3 SECONDS)
	RegisterSignal(src, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_move), override = TRUE)
	SLEEP_CHECK_DEATH(src, delay)
	var/datum/move_loop/new_loop = GLOB.move_manager.home_onto(src, target_turf, delay = BUBLEGUM_CHARGE_SPEED, timeout = 3 SECONDS, priority = MOVEMENT_ABOVE_SPACE_PRIORITY)
	if(!new_loop)
		charging = null
		return
	RegisterSignal(new_loop, COMSIG_MOVELOOP_PREPROCESS_CHECK, PROC_REF(pre_move), override = TRUE)
	RegisterSignal(new_loop, COMSIG_MOVELOOP_POSTPROCESS, PROC_REF(post_move), override = TRUE)
	RegisterSignal(new_loop, COMSIG_QDELETING, PROC_REF(charge_end), override = TRUE)
	return TRUE

#undef BUBLEGUM_CHARGE_SPEED

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/on_move(atom/source, atom/new_loc)
	SIGNAL_HANDLER
	if(!actively_moving)
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
	new /obj/effect/temp_visual/decoy/fading(loc, src)
	INVOKE_ASYNC(src, PROC_REF(DestroySurroundings))

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/pre_move(datum/source)
	SIGNAL_HANDLER
	actively_moving = TRUE

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/post_move(datum/source)
	SIGNAL_HANDLER
	actively_moving = FALSE
	if(get_turf(src) == charging)
		qdel(source)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/charge_end(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(src, COMSIG_MOVABLE_PRE_MOVE)
	try_bloodattack()
	actively_moving = FALSE
	charging = null

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/get_mobs_on_blood()
	var/list/targets = ListTargets()
	. = list()
	for(var/mob/living/L in targets)
		var/list/bloodpool = get_pools(get_turf(L), 0)
		if(length(bloodpool) && (!faction_check_mob(L) || L.stat == DEAD))
			. += L

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/try_bloodattack()
	var/list/targets = get_mobs_on_blood()
	if(length(targets))
		INVOKE_ASYNC(src, PROC_REF(bloodattack), targets, prob(enraged ? 75 : 50))
		return TRUE
	return FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/bloodattack(list/targets, handedness)
	var/mob/living/target_one = pick_n_take(targets)
	var/turf/target_one_turf = get_turf(target_one)
	var/mob/living/target_two
	if(length(targets))
		target_two = pick_n_take(targets)
		var/turf/target_two_turf = get_turf(target_two)
		if(target_two.stat != CONSCIOUS || prob(10))
			bloodgrab(target_two_turf, handedness)
		else
			bloodsmack(target_two_turf, handedness)

	if(target_one)
		var/list/pools = get_pools(get_turf(target_one), 0)
		if(length(pools))
			target_one_turf = get_turf(target_one)
			if(target_one_turf)
				if(target_one.stat != CONSCIOUS || prob(10))
					bloodgrab(target_one_turf, !handedness)
				else
					bloodsmack(target_one_turf, !handedness)

	if(!target_two && target_one)
		var/list/poolstwo = get_pools(get_turf(target_one), 0)
		if(length(poolstwo))
			target_one_turf = get_turf(target_one)
			if(target_one_turf)
				if(target_one.stat != CONSCIOUS || prob(10))
					bloodgrab(target_one_turf, handedness)
				else
					bloodsmack(target_one_turf, handedness)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/bloodsmack(turf/T, handedness)
	if(handedness)
		if(istype(src, /mob/living/simple_animal/hostile/megafauna/bubblegum/shadow))
			new /obj/effect/temp_visual/bubblegum_hands/shadow_rightsmack(T)
		else
			new /obj/effect/temp_visual/bubblegum_hands/rightsmack(T)
	else
		if(istype(src, /mob/living/simple_animal/hostile/megafauna/bubblegum/shadow))
			new /obj/effect/temp_visual/bubblegum_hands/shadow_leftsmack(T)
		else
			new /obj/effect/temp_visual/bubblegum_hands/leftsmack(T)
	SLEEP_CHECK_DEATH(src, 4)
	for(var/mob/living/L in T)
		if(!faction_check_mob(L))
			to_chat(L, span_userdanger("[declent_ru(NOMINATIVE)] разрывает вас!"))
			playsound(T, attack_sound, 100, TRUE, -1)
			var/limb_to_hit = L.get_organ(pick(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_R_LEG, BODY_ZONE_L_LEG, BODY_ZONE_TAIL, BODY_ZONE_WING))
			L.apply_damage(second_life ? 20 : 10, BRUTE, limb_to_hit, L.run_armor_check(limb_to_hit, MELEE, null, null, armour_penetration))
	SLEEP_CHECK_DEATH(src, 3)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/bloodgrab(turf/T, handedness)
	if(handedness)
		if(istype(src, /mob/living/simple_animal/hostile/megafauna/bubblegum/shadow))
			new /obj/effect/temp_visual/bubblegum_hands/shadow_rightpaw(T)
			new /obj/effect/temp_visual/bubblegum_hands/shadow_rightthumb(T)
		else
			new /obj/effect/temp_visual/bubblegum_hands/rightpaw(T)
			new /obj/effect/temp_visual/bubblegum_hands/rightthumb(T)
	else
		if(istype(src, /mob/living/simple_animal/hostile/megafauna/bubblegum/shadow))
			new /obj/effect/temp_visual/bubblegum_hands/shadow_leftpaw(T)
			new /obj/effect/temp_visual/bubblegum_hands/shadow_leftthumb(T)
		else
			new /obj/effect/temp_visual/bubblegum_hands/leftpaw(T)
			new /obj/effect/temp_visual/bubblegum_hands/leftthumb(T)
	SLEEP_CHECK_DEATH(src, 6)
	for(var/mob/living/L in T)
		if(!faction_check_mob(L))
			if(L.stat != CONSCIOUS)
				to_chat(L, span_userdanger("[declent_ru(NOMINATIVE)] тащит вас через кровь!"))
				playsound(T, 'sound/misc/enter_blood.ogg', 100, TRUE, -1)
				var/turf/targetturf = get_step(src, dir)
				L.forceMove(targetturf)
				playsound(targetturf, 'sound/misc/exit_blood.ogg', 100, TRUE, -1)
				addtimer(CALLBACK(src, PROC_REF(devour), L), 2)
	SLEEP_CHECK_DEATH(src, 1)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/hit_up_narsi()
	SetRecoveryTime(20)
	narsi_call(pick("[SSticker.cultdat.entity_name], я взываю к ТЕБЕ для одной услуги, которую ты мне должен!","[SSticker.cultdat.entity_title1], я взываю к тебе за поддержкой...","Давай посмотрим, как тебе понравятся приспешники [SSticker.cultdat.entity_title2]!","О, [SSticker.cultdat.entity_title3] присоединись ко мне, чтобы РАЗОРВАТЬ ЭТОГО ЩЕНКА НА ЧАСТИ!"))
	var/list/turfs = list()
	var/constructs = 0
	for(var/turf/T in view(6, target))
		if(T.density)
			continue
		if(T in range(2, target))
			continue
		turfs += T
		var/amount = second_life ? 4 : 3
		while(constructs < amount && length(turfs))
			var/turf/spot = pick_n_take(turfs)
			if(!spot)
				return
			var/mob/living/simple_animal/hostile/construct/wraith/hostile/bubblegum/summon = new /mob/living/simple_animal/hostile/construct/wraith/hostile/bubblegum(spot)
			summon.faction = faction.Copy()
			on_narsi_summon(summon)
			constructs++

/// The line hit_up_narsi() opens with.
/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/narsi_call(line)
	visible_message(span_colossus("<b>[line]</b>"))

/// Called for every construct hit_up_narsi() makes.
/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/on_narsi_summon(mob/living/minion)
	return

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/blood_warp()
	if(Adjacent(target))
		return FALSE
	var/list/can_jaunt = get_pools(get_turf(src), 1)
	if(!length(can_jaunt))
		return FALSE

	var/list/pools = get_pools(get_turf(target), 5)
	var/list/pools_to_remove = get_pools(get_turf(target), 4)
	pools -= pools_to_remove
	if(!length(pools))
		return FALSE

	var/obj/effect/temp_visual/decoy/DA = new /obj/effect/temp_visual/decoy(loc,src)
	DA.color = "#FF0000"
	var/oldtransform = DA.transform
	DA.transform = matrix()*2
	animate(DA, alpha = 255, color = initial(DA.color), transform = oldtransform, time = 3)
	SLEEP_CHECK_DEATH(src, 3)
	qdel(DA)

	var/obj/effect/decal/cleanable/blood/found_bloodpool
	pools = get_pools(get_turf(target), 5)
	pools_to_remove = get_pools(get_turf(target), 4)
	pools -= pools_to_remove
	if(length(pools))
		shuffle_inplace(pools)
		found_bloodpool = pick(pools)
	if(found_bloodpool)
		visible_message(span_danger("[declent_ru(NOMINATIVE)] погружается в кровь..."))
		playsound(get_turf(src), 'sound/misc/enter_blood.ogg', 100, TRUE, -1)
		forceMove(get_turf(found_bloodpool))
		playsound(get_turf(src), 'sound/misc/exit_blood.ogg', 100, TRUE, -1)
		visible_message(span_danger("И выпрыгивает обратно!"))
		blood_enrage()
		return TRUE
	return FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/be_aggressive()
	if(BUBBLEGUM_IS_ENRAGED)
		return TRUE
	if(isliving(target))
		var/mob/living/livingtarget = target
		return (livingtarget.stat != CONSCIOUS || livingtarget.body_position == LYING_DOWN)
	return FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/get_retreat_distance()
	return (be_aggressive() ? null : initial(retreat_distance))

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/get_minimum_distance()
	return (be_aggressive() ? 1 : initial(minimum_distance))

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/update_approach()
	retreat_distance = get_retreat_distance()
	minimum_distance = get_minimum_distance()

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/blood_enrage()
	if(!BUBBLEGUM_CAN_ENRAGE)
		return FALSE
	enrage_till = world.time + enrage_time
	if(enraged && enraged_healing < maximum_enraged_healing && !second_life)
		adjustHealth(-75)
	update_approach()
	change_move_delay(enraged ? 3 : 4) //3 if enraged, 4 otherwise
	var/newcolor = rgb(149, 10, 10)
	add_atom_colour(newcolor, TEMPORARY_COLOUR_PRIORITY)
	var/datum/callback/cb = CALLBACK(src, PROC_REF(blood_enrage_end))
	addtimer(cb, enrage_time)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/blood_enrage_end(newcolor = rgb(149, 10, 10))
	update_approach()
	change_move_delay()
	remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, newcolor)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/change_move_delay(newmove = initial(move_to_delay))
	move_to_delay = newmove
	set_varspeed(move_to_delay)
	handle_automated_action() // need to recheck movement otherwise move_to_delay won't update until the next checking aka will be wrong speed for a bit

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/get_pools(turf/T, range)
	. = list()
	for(var/obj/effect/decal/cleanable/nearby in view(T, range))
		if(nearby.can_bloodcrawl_in())
			. += nearby

/obj/effect/decal/cleanable/blood/bubblegum
	bloodiness = 0

/obj/effect/decal/cleanable/blood/bubblegum/can_bloodcrawl_in()
	return TRUE

/// Makes one decoy for hallucination_charge_around().
/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/create_hallucination(turf/place)
	return new /mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination(place)

/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/hallucination_charge_around(times = 4, delay = 9, chargepast = 0, useoriginal = TRUE, radius)
	var/startingangle = rand(1, 360)
	if(!target)
		return
	if(target.z != z)
		return
	var/turf/chargeat = get_turf(target)
	if(!chargeat)
		return
	var/srcplaced = FALSE
	if(!radius)
		radius = times
	for(var/i = 1 to times)
		var/ang = (startingangle + 360/times * i)
		var/turf/place = locate(chargeat.x + cos(ang) * radius, chargeat.y + sin(ang) * radius, chargeat.z)
		if(!place)
			continue
		if(!nest || nest?.parent && get_dist(nest.parent, place) <= nest_range)
			if(!srcplaced && useoriginal)
				forceMove(place)
				srcplaced = TRUE
				continue
		var/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/hallucination = create_hallucination(place)
		INVOKE_ASYNC(hallucination, PROC_REF(charge), chargeat, delay, chargepast)

	if(useoriginal)
		INVOKE_ASYNC(src, PROC_REF(charge), chargeat, delay, chargepast)

/mob/living/simple_animal/hostile/megafauna/bubblegum/adjustBruteLoss(
	amount = 0,
	updating_health = TRUE,
	def_zone = null,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
	sharp = FALSE,
	silent = FALSE,
	affect_robotic = TRUE,
)
	. = ..()
	if(. && prob(25))
		var/obj/effect/decal/cleanable/blood/gibs/bubblegum/B = new /obj/effect/decal/cleanable/blood/gibs/bubblegum(loc)
		if(prob(40))
			step(B, pick(GLOB.cardinal))
		else
			B.setDir(pick(GLOB.cardinal))

/obj/effect/decal/cleanable/blood/gibs/bubblegum
	name = "thick blood"
	desc = "Густая, разбрызганная кровь."
	random_icon_states = list("gib3", "gib5", "gib6")

/obj/effect/decal/cleanable/blood/gibs/bubblegum/get_ru_names()
	return alist(
		NOMINATIVE = "густая кровь",
		GENITIVE = "густой крови",
		DATIVE = "густой крови",
		ACCUSATIVE = "густую кровь",
		INSTRUMENTAL = "густой кровью",
		PREPOSITIONAL = "густой крови",
	)

/obj/effect/decal/cleanable/blood/gibs/bubblegum/can_bloodcrawl_in()
	return TRUE

/mob/living/simple_animal/hostile/megafauna/bubblegum/do_attack_animation(atom/A, visual_effect_icon, obj/item/used_item, no_effect)
	if(!charging)
		..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/AttackingTarget()
	if(!charging)
		. = ..()
		if(.)
			recovery_time = world.time + 20 // can only attack melee once every 2 seconds but rapid_melee gives higher priority

/mob/living/simple_animal/hostile/megafauna/bubblegum/bullet_act(obj/projectile/P)
	if(BUBBLEGUM_IS_ENRAGED)
		visible_message(span_danger("[declent_ru(NOMINATIVE)] отражает снаряд; его нельзя поразить дальнобойным оружием, когда он в ярости!"), span_userdanger("Вы отражаете снаряд!"))
		playsound(src, SFX_BULLET_MISS_ALT, 300, TRUE)
		return
	..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/ex_act(severity, target)
	if(severity <= EXPLODE_LIGHT)
		return

	severity = EXPLODE_LIGHT // puny mortals
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(istype(mover, /mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination))
		return TRUE

/mob/living/simple_animal/hostile/megafauna/bubblegum/Goto(target, delay, minimum_distance)
	if(!charging)
		return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/MoveToTarget(list/possible_targets)
	if(!charging)
		return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	update_approach()
	if(movement_dir)
		new /obj/effect/decal/cleanable/blood/bubblegum(loc)
	playsound(src, 'sound/effects/meteorimpact.ogg', 200, TRUE, 2, TRUE)
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/Bump(atom/bumped_atom)
	. = ..()
	if(!charging)
		return .
	if(isturf(bumped_atom) || (isobj(bumped_atom) && bumped_atom.density))
		bumped_atom.ex_act(EXPLODE_HEAVY)
		return .
	if(!isliving(bumped_atom))
		return .
	var/mob/living/bumped_living = bumped_atom
	var/turf/living_turf = get_turf(bumped_living)
	bumped_living.visible_message(span_danger("[DECLENT_RU_CAP(src, NOMINATIVE)] врезается в [bumped_living.declent_ru(ACCUSATIVE)]!"), span_userdanger("[DECLENT_RU_CAP(src, NOMINATIVE)] втаптывает вас в землю!"))
	forceMove(living_turf)
	bumped_living.apply_damage(istype(src, /mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination) ? 15 : 30, BRUTE)
	playsound(living_turf, 'sound/effects/meteorimpact.ogg', 100, TRUE)
	shake_camera(bumped_living, 4, 3)
	shake_camera(src, 2, 3)

/mob/living/simple_animal/hostile/megafauna/bubblegum/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(istype(mover, /mob/living/simple_animal/hostile/megafauna/bubblegum)) // hallucinations should not be stopping bubblegum or eachother
		return TRUE

/obj/effect/temp_visual/dragon_swoop/bubblegum
	duration = 15

/obj/effect/temp_visual/bubblegum_hands
	icon = 'icons/effects/bubblegum.dmi'
	icon_state = null
	duration = 9
	/// Shadow hands only: the ordinary state, drawn darkened while the icon file has no shadow one.
	var/fallback_state

/obj/effect/temp_visual/bubblegum_hands/Initialize(mapload)
	. = ..()
	if(!fallback_state)
		return
	var/static/list/hand_states
	if(!hand_states)
		hand_states = icon_states('icons/effects/bubblegum.dmi')
	if(!(icon_state in hand_states))
		icon_state = fallback_state
		color = "#6a4c8c"

/obj/effect/temp_visual/bubblegum_hands/rightthumb
	icon_state = "rightthumbgrab"

/obj/effect/temp_visual/bubblegum_hands/leftthumb
	icon_state = "leftthumbgrab"

/obj/effect/temp_visual/bubblegum_hands/rightpaw
	icon_state = "rightpawgrab"
	layer = BELOW_MOB_LAYER

/obj/effect/temp_visual/bubblegum_hands/leftpaw
	icon_state = "leftpawgrab"
	layer = BELOW_MOB_LAYER

/obj/effect/temp_visual/bubblegum_hands/rightsmack
	icon_state = "rightsmack"

/obj/effect/temp_visual/bubblegum_hands/leftsmack
	icon_state = "leftsmack"

// Shadow Bubblegum uses its own hand states from bubblegum.dmi.
/obj/effect/temp_visual/bubblegum_hands/shadow_rightthumb
	icon_state = "shadow_rightthumbgrab"
	fallback_state = "rightthumbgrab"

/obj/effect/temp_visual/bubblegum_hands/shadow_leftthumb
	icon_state = "shadow_leftthumbgrab"
	fallback_state = "leftthumbgrab"

/obj/effect/temp_visual/bubblegum_hands/shadow_rightpaw
	icon_state = "shadow_rightpawgrab"
	fallback_state = "rightpawgrab"
	layer = BELOW_MOB_LAYER

/obj/effect/temp_visual/bubblegum_hands/shadow_leftpaw
	icon_state = "shadow_leftpawgrab"
	fallback_state = "leftpawgrab"
	layer = BELOW_MOB_LAYER

/obj/effect/temp_visual/bubblegum_hands/shadow_rightsmack
	icon_state = "shadow_rightsmack"
	fallback_state = "rightsmack"

/obj/effect/temp_visual/bubblegum_hands/shadow_leftsmack
	icon_state = "shadow_leftsmack"
	fallback_state = "leftsmack"

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination
	name = "bubblegum's hallucination"
	desc = "Погодите, это реально просто галлюцинация?"
	health = 1
	maxHealth = 1
	alpha = 127.5
	crusher_loot = null
	achievement_type = null
	crusher_achievement_type = null
	score_achievement_type = null
	deathmessage = "Взрывается в лужу крови!"
	death_sound = 'sound/effects/splat.ogg'
	true_spawn = FALSE
	loot = list(/obj/effect/decal/cleanable/blood/gibs/bubblegum)

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/get_ru_names()
	return alist(
		NOMINATIVE = "галлюцинация Бубльгума",
		GENITIVE = "галлюцинации Бубльгума",
		DATIVE = "галлюцинации Бубльгума",
		ACCUSATIVE = "галлюцинацию Бубльгума",
		INSTRUMENTAL = "галлюцинацией Бубльгума",
		PREPOSITIONAL = "галлюцинации Бубльгума",
	)

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/Initialize(mapload)
	. = ..()
	toggle_ai(AI_OFF)

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/charge_end(datum/source)
	. = ..()
	if(!QDELETED(src))
		qdel(src)

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/Destroy()
	new /obj/effect/decal/cleanable/blood(get_turf(src))
	. = ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/Life()
	return

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/adjustBruteLoss(
	amount = 0,
	updating_health = TRUE,
	def_zone = null,
	blocked = 0,
	forced = FALSE,
	used_weapon = null,
	sharp = FALSE,
	silent = FALSE,
	affect_robotic = TRUE,
)
	return STATUS_UPDATE_NONE

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/OpenFire()
	return

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/AttackingTarget()
	return

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/try_bloodattack()
	return

/mob/living/simple_animal/hostile/megafauna/bubblegum/round_2
	desc = "О, он просто В БЕШЕНСТВЕ. И довольно сильно ранен..."
	health = 750
	maxHealth = 750
	armour_penetration = 75
	second_life = TRUE
	rapid_melee = 12
	projectiletype = /obj/projectile/magic/arcane_barrage/blood
	projectilesound = 'sound/effects/splat.ogg'
	deathmessage = null
	death_sound = 'sound/hallucinations/veryfar_noise.ogg'
	ranged_cooldown_time = 10
	enraged_loot = /obj/item/disk/fauna_research/bubblegum

/mob/living/simple_animal/hostile/megafauna/bubblegum/round_2/Initialize(mapload)
	. = ..()
	for(var/obj/effect/landmark/spawner/bubblegum_exit/E in GLOB.landmarks_list)
		second_life_portal = new /obj/effect/portal/redspace(get_turf(E), get_turf(src), null, 2 HOURS, src, FALSE)
		break
	RegisterSignal(src, COMSIG_HOSTILE_FOUND_TARGET, PROC_REF(i_see_you))
	for(var/mob/living/carbon/human/H in range(20))
		to_chat(H, span_colossus("<b>МОИ РУКИ НАСЛАДЯТСЯ, РАЗРЫВАЯ ТЕБЯ... ПРЯМО ЗДЕСЬ И СЕЙЧАС!</b>"))
		FindTarget(list(H))

// --------------------------------------------------------------------------
// Shadow Bubblegum: Vazz's companion for his final attack (see vazz_duo_summon in vazz.dm)
// --------------------------------------------------------------------------

/// Gives the shadow sprite. While the icon file has no such state a darkened Bubblegum stands in, so it is never invisible.
/mob/living/simple_animal/hostile/megafauna/bubblegum/proc/apply_shadow_look()
	if("shadow_bubblegum" in icon_states(icon))
		icon_state = "shadow_bubblegum"
		icon_living = "shadow_bubblegum"
		return
	icon_state = "bubblegum"
	icon_living = "bubblegum"
	add_atom_colour("#6a4c8c", FIXED_COLOUR_PRIORITY)

/**
 * Fights like Bubblegum, without the blood warp (and so without the blood enrage it leads to), the curse, the second life
 * or any reward. While it has a summoner it attacks only when told to, see vazz_duo_coordinate().
 */
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow
	name = "shadow bubblegum"
	desc = "Тень короля демонов резни, явившаяся на зов Вазза."
	health = 1500
	maxHealth = 1500
	icon_state = "shadow_bubblegum"
	icon_living = "shadow_bubblegum"
	enraged = FALSE // Follows Vazz, see shadow_set_difficulty().
	true_spawn = FALSE
	is_vazz_summon = TRUE
	elimination = TRUE // No achievement or kill statistics.
	crusher_loot = null
	loot = null
	achievement_type = null
	crusher_achievement_type = null
	score_achievement_type = null
	deathmessage = "рассыпается в тёмную кровь."
	attack_action_types = list(
		/datum/action/innate/megafauna_attack/triple_charge,
		/datum/action/innate/megafauna_attack/hallucination_charge,
		/datum/action/innate/megafauna_attack/hallucination_surround,
	)
	/// The Vazz that called it. Without one it picks its attacks itself.
	var/mob/living/simple_animal/hostile/megafauna/vazz/summoner
	/// An attack started by shadow_attack() is still running.
	var/shadow_attacking = FALSE
	/// Set on removal: the delayed steps of running attacks must not go on.
	var/dismissed = FALSE
	/// Weak references to the hallucinations and constructs it made, removed together with it.
	var/list/shadow_minions = list()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/get_ru_names()
	return alist(
		NOMINATIVE = "теневой Бубльгум",
		GENITIVE = "теневого Бубльгума",
		DATIVE = "теневому Бубльгуму",
		ACCUSATIVE = "теневого Бубльгума",
		INSTRUMENTAL = "теневым Бубльгумом",
		PREPOSITIONAL = "теневом Бубльгуме",
	)

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/Initialize(mapload, mob/living/simple_animal/hostile/megafauna/vazz/new_summoner)
	. = ..()
	apply_shadow_look()
	if(!istype(new_summoner))
		return
	summoner = new_summoner
	faction = summoner.faction.Copy()
	shadow_set_difficulty(summoner.enraged)

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/Destroy()
	dismissed = TRUE
	for(var/datum/weakref/minion_ref in shadow_minions)
		var/datum/minion = minion_ref.resolve()
		if(minion)
			qdel(minion)
	shadow_minions.Cut()
	summoner = null
	return ..()

/// No bait chest, portal or exit: Bubblegum leaves those only while enraged or on its second life.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/death(gibbed)
	enraged = FALSE
	return ..()

/// Matches Vazz's difficulty: only the combat side of hard mode, with no curse, second health pool, loot or taunt.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/proc/shadow_set_difficulty(hard_mode)
	enraged = hard_mode
	rapid_melee = hard_mode ? 12 : initial(rapid_melee)
	vision_range = hard_mode ? 18 : initial(vision_range)

/// Difficulty follows Vazz only, so a hard mode grenade does nothing here and Bubblegum's curse is never registered.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/enrage()
	return FALSE

/// Vazz has his own curse: the shadow never applies, refreshes or stacks Bubblegum's.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/i_see_you(source, target)
	return

/// Rises out of the blood, passive until shadow_wake().
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/proc/shadow_rise(rise_time)
	toggle_ai(AI_OFF)
	var/full_alpha = alpha
	alpha = 0
	animate(src, alpha = full_alpha, time = rise_time)
	playsound(src, 'sound/misc/exit_blood.ogg', 100, TRUE, -1)

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/proc/shadow_wake(mob/living/opponent)
	toggle_ai(AI_ON)
	GiveTarget(opponent)

/// Removes the shadow without a death: no messages, no rewards.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/proc/shadow_dismiss()
	dismissed = TRUE
	toggle_ai(AI_OFF)
	lose_target() // Also stops a charge in progress.
	new /obj/effect/temp_visual/decoy/fading(loc, src)
	playsound(src, 'sound/misc/enter_blood.ogg', 100, TRUE, -1)
	qdel(src)

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/OpenFire(atom/A)
	if(client)
		return ..() // The manual choices. The blood warp does nothing here.
	if(!summoner)
		shadow_attack()
	// Otherwise Vazz starts the attacks, so that the two take turns.

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/blood_warp()
	return FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/proc/shadow_is_attacking()
	return shadow_attacking || charging

/// Bubblegum's choice of attack, without the blood warp. Returns when the attack is over.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/proc/shadow_attack()
	if(shadow_is_attacking() || dismissed || client || stat == DEAD || !target)
		return
	shadow_attacking = TRUE
	anger_modifier = clamp(((maxHealth - health) / 60), 0, 20)
	ranged_cooldown = world.time + 50
	try_bloodattack()
	if(!BUBBLEGUM_SMASH)
		triple_charge()
	else if(enraged && prob(25))
		hit_up_narsi()
	else if(prob(50 + anger_modifier))
		hallucination_charge()
	else
		surround_with_hallucinations()
	shadow_attacking = FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/charge(atom/chargeat = target, delay = 5, chargepast = 2)
	if(dismissed || QDELETED(src))
		return
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/hallucination_charge_around(times = 4, delay = 9, chargepast = 0, useoriginal = TRUE, radius)
	if(dismissed || QDELETED(src))
		return
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/try_bloodattack()
	if(dismissed)
		return FALSE
	return ..()

/// Blood attacks only reach whom Vazz may harm, and leave the dead alone.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/get_mobs_on_blood()
	var/list/targets = ..()
	if(!summoner)
		return targets
	. = list()
	for(var/mob/living/victim in targets)
		if(victim.stat != DEAD && summoner.vazz_can_harm(victim))
			. += victim

/// Fights exactly whom Vazz may fight, and leaves the dead alone.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/CanAttack(atom/the_target)
	if(isliving(the_target) && summoner)
		var/mob/living/victim = the_target
		if(victim.stat == DEAD || !summoner.vazz_can_harm(victim))
			return FALSE
		if(summoner.vazz_is_ashwalker(victim))
			return TRUE
	return ..()

/// In the final phase the call goes straight to the participants' chat: a line seen only nearby is easy to miss.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/narsi_call(line)
	if(!summoner?.final_active)
		return ..()
	summoner.vazz_duo_say(line)

/// Nothing is eaten: Vazz decides what happens to the defeated.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/devour(mob/living/L)
	return FALSE

/// The charge only tramples whom Vazz may harm: never Vazz, his allies or neutral bystanders.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/Bump(atom/bumped_atom)
	if(isliving(bumped_atom) && summoner && !summoner.vazz_can_harm(bumped_atom))
		return
	return ..()

// Attacking the shadow provokes Vazz too. Otherwise a Kidan would stay neutral, and a fight outside his territory would be forgotten.
/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/attackby(obj/item/I, mob/user, ...)
	if(summoner && user && user.a_intent != INTENT_HELP)
		summoner.vazz_note_provoker(user)
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/attack_hand(mob/user, ...)
	if(summoner && user && user.a_intent == INTENT_HARM)
		summoner.vazz_note_provoker(user)
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/mech_melee_attack(obj/mecha/mech, obj/item/mecha_parts/mecha_equipment/selected_module = null)
	if(summoner && mech?.occupant && mech.occupant.a_intent == INTENT_HARM)
		summoner.vazz_note_provoker(mech.occupant)
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/bullet_act(obj/projectile/P)
	if(summoner && P)
		if(P.firer == summoner)
			return -1 // Vazz's shots never hurt his friend.
		summoner.vazz_note_provoker(P.firer)
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/create_hallucination(turf/place)
	var/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/shadow/hallucination = new(place, summoner)
	hallucination.faction = faction.Copy()
	shadow_minions += WEAKREF(hallucination)
	return hallucination

/mob/living/simple_animal/hostile/megafauna/bubblegum/shadow/on_narsi_summon(mob/living/minion)
	shadow_minions += WEAKREF(minion)

/// The shadow's decoys: they look like it, trample only whom it may, and leave nothing behind when destroyed.
/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/shadow
	enraged = FALSE // An enraged Bubblegum's death leaves the bait chest and exit of its second life.
	elimination = TRUE
	is_vazz_summon = TRUE
	var/mob/living/simple_animal/hostile/megafauna/vazz/summoner

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/shadow/Initialize(mapload, mob/living/simple_animal/hostile/megafauna/vazz/new_summoner)
	. = ..()
	apply_shadow_look()
	summoner = new_summoner

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/shadow/Destroy()
	summoner = null
	return ..()

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/shadow/enrage()
	return FALSE

/mob/living/simple_animal/hostile/megafauna/bubblegum/hallucination/shadow/Bump(atom/bumped_atom)
	if(isliving(bumped_atom) && summoner && !summoner.vazz_can_harm(bumped_atom))
		return
	return ..()

#undef BUBBLEGUM_SMASH
#undef BUBBLEGUM_CAN_ENRAGE
#undef BUBBLEGUM_IS_ENRAGED
