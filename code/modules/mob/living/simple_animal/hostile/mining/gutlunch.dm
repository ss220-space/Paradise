//Gutlunches, passive mods that devour blood and gibs
/// Step delay of a ridden gutlunch on Lavaland, in deciseconds. An ash walker runs a tile in 2 (run delay 1 from the config, plus 1.5 for carbon humans, minus 0.5 for the ash walker's species speed on the mining z-level), so 2.5 keeps the ride at about 80% of an ash walker's speed.
#define GUTLUNCH_RIDE_STEP_DELAY 2.5
/// Step delay of a ridden gutlunch walking through lava, in deciseconds. Lava slows the ride down a lot: half speed.
#define GUTLUNCH_RIDE_LAVA_STEP_DELAY 5
/// Step delay of a ridden gutlunch off Lavaland, in deciseconds. The same as the gutlunch's own [move_to_delay][/mob/living/simple_animal/var/move_to_delay]: away from the ash wastes it just ambles, it does not carry anyone anywhere fast.
#define GUTLUNCH_RIDE_OFF_LAVALAND_DELAY 15
/// How fast a ridden gutlunch drags its rider's temperature back to normal. Half the standard rate, so the ride warms the rider up in a dozen seconds instead of instantly.
#define GUTLUNCH_RIDE_WARMUP_RATE (BODYTEMP_STANDARD_CHANGE_RATE * 0.5)
/// Offset source for the extra height a rider gets from sitting on top of the gutlunch.
#define GUTLUNCH_RIDER_HEIGHT_SOURCE "gutlunch_rider_height"
/// Scale of an adult male gutlunch's sprite. The gubbuck is drawn smaller than the rest of its species, and the same factor is needed when a Lazarus injector brings one back upright.
#define GUTLUNCH_GUBBUCK_SCALE 0.85
/// Trait source for the temporary lava immunity a rider gets while climbing onto a gutlunch standing in lava.
#define GUTLUNCH_MOUNTING_TRAIT_SOURCE "gutlunch_mounting"

/mob/living/simple_animal/hostile/asteroid/gutlunch
	name = "gutlunch"
	desc = "Падальщик, питающийся сырым мясом. Часто встречается рядом с пеплоходцами. Производит густое питательное молоко."
	icon = 'icons/mob/lavaland/lavaland_monsters.dmi'
	icon_state = "gutlunch"
	icon_living = "gutlunch"
	icon_dead = "gutlunch"
	speak_emote = list("воркует", "трепещет")
	emote_hear = list("издает трель")
	emote_see = list("принюхивается", "рыгает")
	weather_immunities = list(TRAIT_LAVA_IMMUNE, TRAIT_ASHSTORM_IMMUNE)
	faction = list("mining", "ashwalker")
	density = FALSE
	speak_chance = 1
	turns_per_move = 8
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	move_to_delay = 15
	response_disarm = "аккуратно отодвигает"
	response_harm   = "шлёпает"
	friendly = "щиплет"
	a_intent = INTENT_HELP
	ventcrawler_trait = TRAIT_VENTCRAWLER_ALWAYS
	gold_core_spawnable = FRIENDLY_SPAWN
	stat_attack = UNCONSCIOUS
	gender = NEUTER
	stop_automated_movement_when_pulled = TRUE
	stat_exclusive = TRUE
	robust_searching = TRUE
	search_objects = 3 //Ancient simplemob AI shitcode. This makes them ignore all other mobs.
	del_on_death = TRUE
	deathmessage = "заваливается на бок."

	animal_species = /mob/living/simple_animal/hostile/asteroid/gutlunch
	childtype = list(/mob/living/simple_animal/hostile/asteroid/gutlunch/grublunch = 100)

	wanted_objects = list(/obj/effect/decal/cleanable/blood/gibs, /obj/item/organ/internal)

/mob/living/simple_animal/hostile/asteroid/gutlunch/get_ru_names()
	return alist(
		NOMINATIVE = "кишкожор",
		GENITIVE = "кишкожора",
		DATIVE = "кишкожору",
		ACCUSATIVE = "кишкожора",
		INSTRUMENTAL = "кишкожором",
		PREPOSITIONAL = "кишкожоре",
	)

/mob/living/simple_animal/hostile/asteroid/gutlunch/Initialize(mapload)
	if(gender != MALE)
		add_udder()
	. = ..()

/mob/living/simple_animal/hostile/asteroid/gutlunch/proc/add_udder()
	AddComponent(/datum/component/udder, /obj/item/udder/gutlunch, UDDER_EXAMINE | UDDER_GENERATE_ON_CONSUME, null, wanted_objects)

/mob/living/simple_animal/hostile/asteroid/gutlunch/register_init_signals()
	. = ..()
	RegisterSignal(src, SIGNAL_ADDTRAIT(TRAIT_UDDER_FULL), PROC_REF(on_udder_fullness_changed))
	RegisterSignal(src, SIGNAL_REMOVETRAIT(TRAIT_UDDER_FULL), PROC_REF(on_udder_fullness_changed))

/mob/living/simple_animal/hostile/asteroid/gutlunch/proc/on_udder_fullness_changed(datum/source)
	SIGNAL_HANDLER

	if(QDELETED(src))
		return

	regenerate_icons()

/mob/living/simple_animal/hostile/asteroid/gutlunch/regenerate_icons()
	..()
	if(HAS_TRAIT(src, TRAIT_UDDER_FULL))
		add_overlay("gl_full")


/mob/living/simple_animal/hostile/asteroid/gutlunch/relaymove(mob/living/user, direction)
	if(!LAZYLEN(buckled_mobs) || !(user in buckled_mobs))
		return ..()
	if(user.stat != CONSCIOUS || HAS_TRAIT(user, TRAIT_INCAPACITATED) || HAS_TRAIT_NOT_FROM(user, TRAIT_IMMOBILIZED, BUCKLED_TRAIT))
		return FALSE
	return relaydrive(user, direction)

/mob/living/simple_animal/hostile/asteroid/gutlunch/post_unbuckle_mob(mob/living/target)
	. = ..()
	target.remove_offsets(GUTLUNCH_RIDER_HEIGHT_SOURCE, animate = FALSE)

/mob/living/simple_animal/hostile/asteroid/gutlunch/revive()
	. = ..()
	transform = matrix()

/**
 * # Gutlunch riding component
 *
 * Ridden adult gutlunch: sets the step delay for rider-driven steps and warms the rider up.
 * Faster on Lavaland, slower in lava, just ambles off it.
 */
/datum/component/riding/creature/gutlunch
	vehicle_move_delay = GUTLUNCH_RIDE_STEP_DELAY
	/// Step delay of a ridden gutlunch on Lavaland, in deciseconds. A var on top of the define, so the speed can be tuned on a running server with VV instead of a recompile.
	var/lavaland_step_delay = GUTLUNCH_RIDE_STEP_DELAY
	/// Same, for wading through lava.
	var/lava_step_delay = GUTLUNCH_RIDE_LAVA_STEP_DELAY
	/// Same, off Lavaland, where the gutlunch only ambles.
	var/off_lavaland_step_delay = GUTLUNCH_RIDE_OFF_LAVALAND_DELAY

/datum/component/riding/creature/gutlunch/Initialize(mob/living/riding_mob, force = FALSE, ride_check_flags = NONE, potion_boost = FALSE)
	if(!istype(parent, /mob/living/simple_animal/hostile/asteroid/gutlunch) || (!force && !iscarbon(riding_mob)))
		return COMPONENT_INCOMPATIBLE
	return ..()

/datum/component/riding/creature/gutlunch/post_vehicle_mob_buckle(atom/movable/ridden, atom/movable/rider)
	. = ..()
	var/mob/living/simple_animal/hostile/ridden_gutlunch = ridden
	ridden_gutlunch.GiveTarget(null)
	GLOB.move_manager.stop_looping(ridden_gutlunch)
	REMOVE_TRAIT(ridden_gutlunch, TRAIT_AI_PAUSED, UNIQUE_TRAIT_SOURCE(src))
	var/mob/living/living_rider = rider
	living_rider.add_offsets(GUTLUNCH_RIDER_HEIGHT_SOURCE, y_add = living_rider.get_mob_buckling_height(ridden), animate = FALSE)
	RegisterSignal(rider, COMSIG_LIVING_LIFE, PROC_REF(warm_up_rider))
	rider.visible_message(
		span_notice("[rider] взгроможда[PLUR_ET_YUT(rider)]ся на [ridden.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы взгромождаетесь на [ridden.declent_ru(ACCUSATIVE)]."),
	)
	to_chat(rider, span_notice("Вы чувствуете, как от [ridden.declent_ru(GENITIVE)] под вами разливается приятное тепло."))

/datum/component/riding/creature/gutlunch/handle_unbuckle(mob/living/rider)
	UnregisterSignal(rider, COMSIG_LIVING_LIFE)
	return ..()

/datum/component/riding/creature/gutlunch/Destroy(force)
	var/atom/movable/movable_parent = parent
	if(movable_parent.has_buckled_mobs())
		for(var/mob/living/rider as anything in movable_parent.buckled_mobs)
			UnregisterSignal(rider, COMSIG_LIVING_LIFE)
	return ..()

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/Goto(target, delay, minimum_distance, timeout)
	if(LAZYLEN(buckled_mobs))
		return
	return ..()

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/consider_wakeup()
	if(LAZYLEN(buckled_mobs))
		return
	return ..()

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/handle_automated_movement()
	if(LAZYLEN(buckled_mobs))
		return
	return ..()

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/handle_automated_action()
	if(LAZYLEN(buckled_mobs))
		return FALSE
	return ..()

// Pixel offsets put the rider on the gutlunch's back instead of on top of its sprite.
/datum/component/riding/creature/gutlunch/get_offsets(pass_index)
	var/static/list/ride_offsets = list(
		TEXT_NORTH = list(0, 8),
		TEXT_SOUTH = list(0, 5),
		TEXT_EAST = list(-4, 6),
		TEXT_WEST = list(4, 6),
	)
	return ride_offsets

/datum/component/riding/creature/gutlunch/driver_move(atom/movable/movable_parent, mob/living/user, direction)
	var/mob/living/living_parent = movable_parent
	if(!(living_parent.mobility_flags & MOBILITY_MOVE))
		return COMPONENT_DRIVER_BLOCK_MOVE
	vehicle_move_delay = get_step_delay(movable_parent, get_step(living_parent, direction))
	return ..()

/// Step delay for the next rider-driven step. next_turf is the turf the gutlunch is stepping onto.
/datum/component/riding/creature/gutlunch/proc/get_step_delay(atom/movable/movable_parent, turf/next_turf)
	if(!is_on_lavaland(movable_parent))
		return off_lavaland_step_delay
	if(islava(next_turf || movable_parent.loc))
		return lava_step_delay
	return lavaland_step_delay

/// Returns TRUE if the gutlunch is on Lavaland or in the Bubblegum arena, where riding is fast.
/datum/component/riding/creature/gutlunch/proc/is_on_lavaland(atom/movable/movable_parent)
	return is_mining_level(movable_parent.z) || istype(get_area(movable_parent), /area/ruin/space/bubblegum_arena)

/// COMSIG_LIVING_LIFE handler: drags the rider's temperature to normal, and the core too for cold-blooded riders.
/datum/component/riding/creature/gutlunch/proc/warm_up_rider(mob/living/rider, seconds_per_tick)
	SIGNAL_HANDLER

	if(rider.stat == DEAD) // Corpses cool down to the ambient temperature, no need to fight that.
		return

	var/normal_temp = rider.get_body_temp_normal()
	var/rate = GUTLUNCH_RIDE_WARMUP_RATE * seconds_per_tick
	rider.adjust_bodytemperature(get_temp_change_amount(normal_temp - rider.bodytemperature, rate))
	if(!ishuman(rider) || !HAS_TRAIT(rider, TRAIT_COLD_BLOODED))
		return
	var/mob/living/carbon/human/human_rider = rider
	human_rider.adjust_coretemperature(get_temp_change_amount(normal_temp - human_rider.coretemperature, rate))

/mob/living/simple_animal/hostile/asteroid/gutlunch/ListTargetsLazy(check_z)//override to include wanted_objects as valid targets
	. = ..()
	for(var/atom/movable/movable in view(vision_range, loc))
		if(wanted_objects[movable.type])
			if(isturf(movable.loc))
				. += movable

/mob/living/simple_animal/hostile/asteroid/gutlunch/CanAttack(atom/the_target) // Gutlunch-specific version of CanAttack to handle stupid stat_exclusive = true crap so we don't have to do it for literally every single simple_animal/hostile except the two that spawn in lavaland
	if(isturf(the_target) || !the_target || the_target.type == /atom/movable/lighting_object) // bail out on invalids
		return FALSE

	if(see_invisible < the_target.invisibility)//Target's invisible to us, forget it
		return FALSE

	if(isliving(the_target))
		var/mob/living/L = the_target

		if(faction_check_mob(L) && !attack_same)
			return FALSE
		if(L.stat > stat_attack || L.stat != stat_attack && stat_exclusive)
			return FALSE

		return TRUE

	if(isobj(the_target) && is_type_in_typecache(the_target, wanted_objects))
		return TRUE

	return FALSE

/mob/living/simple_animal/hostile/asteroid/gutlunch/AttackingTarget()
	if(is_type_in_typecache(target, wanted_objects))
		var/atom/food = target
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] с хлюпаньем поглощает [food.declent_ru(ACCUSATIVE)]."))
		SEND_SIGNAL(src, COMSIG_HOSTILE_POST_ATTACKINGTARGET, food, TRUE)
		qdel(food)
		return

	return ..()

/obj/item/udder/gutlunch
	name = "nutrient sac"

/obj/item/udder/gutlunch/get_ru_names()
	return alist(
		NOMINATIVE = "питательный мешок",
		GENITIVE = "питательного мешка",
		DATIVE = "питательному мешку",
		ACCUSATIVE = "питательный мешок",
		INSTRUMENTAL = "питательным мешком",
		PREPOSITIONAL = "питательном мешке",
	)

/obj/item/udder/gutlunch/Initialize(mapload)
	. = ..()
	reagents.maximum_volume = 50

/obj/item/udder/gutlunch/generateMilk()
	reagents.add_reagent(/datum/reagent/bugmilk, rand(2, 5))

//Male gutlunch. They're smaller and more colorful!
/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck
	name = "gubbuck"
	desc = "Самец кишкожора, питающийся сырым мясом. Часто встречается рядом с пеплоходцами."
	gender = MALE
	del_on_death = FALSE
	flip_on_death = TRUE

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/get_ru_names()
	return alist(
		NOMINATIVE = "жирохрюн",
		GENITIVE = "жирохрюна",
		DATIVE = "жирохрюну",
		ACCUSATIVE = "жирохрюна",
		INSTRUMENTAL = "жирохрюном",
		PREPOSITIONAL = "жирохрюне",
	)

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_RIDER_IMMERSION_PROTECTION, INNATE_TRAIT)
	add_atom_colour(pick("#E39FBB", "#D97D64", "#CF8C4A"), FIXED_COLOUR_PRIORITY)
	update_transform(GUTLUNCH_GUBBUCK_SCALE)
	AddElement(/datum/element/ridable, /datum/component/riding/creature/gutlunch)

/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/revive()
	. = ..()
	var/matrix/upright = matrix()
	upright.Scale(GUTLUNCH_GUBBUCK_SCALE)
	transform = upright

/**
 * Only carbons get on.
 *
 * The component returns COMPONENT_INCOMPATIBLE for anyone else, but the ridable element does
 * not block the buckle because of that, and the rider would stay stuck on the gutlunch with
 * nothing to steer it.
 */
/mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck/buckle_mob(mob/living/target, force = FALSE, check_loc = TRUE, buckle_mob_flags = NONE)
	if(!force && !iscarbon(target))
		balloon_alert(target, "не заберётся!")
		return FALSE
	// [/atom/movable/proc/buckle_mob] walks the rider onto the mount's turf before it registers the buckle, so lava  under the gutlunch burns the rider on the way up: riding an immune mount is safe, climbing onto one is not.
	ADD_TRAIT(target, TRAIT_LAVA_IMMUNE, GUTLUNCH_MOUNTING_TRAIT_SOURCE)
	. = ..()
	REMOVE_TRAIT(target, TRAIT_LAVA_IMMUNE, GUTLUNCH_MOUNTING_TRAIT_SOURCE)
	// The riding component is made on [COMSIG_MOVABLE_PREBUCKLE], before the buckle can still fail, and it stops the gutlunch's own walking as it is made: a refused mount would leave the animal standing in place for good.
	if(!. && !LAZYLEN(buckled_mobs))
		qdel(GetComponent(/datum/component/riding/creature/gutlunch))
	return .

//Lady gutlunch. They make the babby.
/mob/living/simple_animal/hostile/asteroid/gutlunch/guthen
	name = "guthen"
	gender = FEMALE
	del_on_death = FALSE
	flip_on_death = TRUE

/mob/living/simple_animal/hostile/asteroid/gutlunch/guthen/get_ru_names()
	return alist(
		NOMINATIVE = "квохтун",
		GENITIVE = "квохтуна",
		DATIVE = "квохтуну",
		ACCUSATIVE = "квохтуна",
		INSTRUMENTAL = "квохтуном",
		PREPOSITIONAL = "квохтуне",
	)

/mob/living/simple_animal/hostile/asteroid/gutlunch/guthen/add_udder()
	AddComponent(/datum/component/udder, /obj/item/udder/gutlunch, UDDER_EXAMINE | UDDER_GENERATE_ON_CONSUME | UDDER_CLEAR_ON_BIRTH, CALLBACK(src, PROC_REF(make_babies)), wanted_objects)

/mob/living/simple_animal/hostile/asteroid/gutlunch/grublunch
	name = "grublunch"
	wanted_objects = list() //They don't eat.
	gold_core_spawnable = NO_SPAWN
	deathmessage = "съёживается и растворяется в пепле."
	var/growth = 0

/mob/living/simple_animal/hostile/asteroid/gutlunch/grublunch/get_ru_names()
	return alist(
		NOMINATIVE = "червожор",
		GENITIVE = "червожора",
		DATIVE = "червожору",
		ACCUSATIVE = "червожора",
		INSTRUMENTAL = "червожором",
		PREPOSITIONAL = "червожоре",
	)

//Baby gutlunch
/mob/living/simple_animal/hostile/asteroid/gutlunch/grublunch/Initialize(mapload)
	. = ..()
	add_atom_colour("#9E9E9E", FIXED_COLOUR_PRIORITY) //Somewhat hidden
	update_transform(0.45)

/mob/living/simple_animal/hostile/asteroid/gutlunch/grublunch/Life()
	..()
	if(stat == DEAD)
		return
	growth++
	if(growth > 50)
		growUp()

/mob/living/simple_animal/hostile/asteroid/gutlunch/grublunch/proc/growUp()
	var/mob/living/L
	if(prob(45))
		L = new /mob/living/simple_animal/hostile/asteroid/gutlunch/gubbuck(loc)
	else
		L = new /mob/living/simple_animal/hostile/asteroid/gutlunch/guthen(loc)
	mind?.transfer_to(L)
	L.faction = faction.Copy()
	L.setDir(dir)
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] вырастает в [L.declent_ru(ACCUSATIVE)]."))
	qdel(src)


#undef GUTLUNCH_RIDE_STEP_DELAY
#undef GUTLUNCH_RIDE_LAVA_STEP_DELAY
#undef GUTLUNCH_RIDE_OFF_LAVALAND_DELAY
#undef GUTLUNCH_RIDE_WARMUP_RATE
#undef GUTLUNCH_RIDER_HEIGHT_SOURCE
#undef GUTLUNCH_GUBBUCK_SCALE
#undef GUTLUNCH_MOUNTING_TRAIT_SOURCE
