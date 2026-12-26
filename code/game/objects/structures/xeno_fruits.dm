/// Plasma cost of planting a resin fruit.
#define XENO_FRUIT_PLASMA_COST 100
/// Time a picked resin fruit stays fresh before rotting away.
#define XENO_FRUIT_DECAY_TIME 2 MINUTES
/// Time it takes to eat or feed a resin fruit.
#define XENO_FRUIT_FEED_TIME 2 SECONDS
/// Time it takes to pick a mature resin fruit.
#define XENO_FRUIT_PICKUP_TIME 2 SECONDS
/// Radial menu labels for planting resin fruits.
#define XENO_FRUIT_CHOICE_HEAL "Плод лечения"
#define XENO_FRUIT_CHOICE_PLASMA "Плод плазмы"
#define XENO_FRUIT_CHOICE_PROTECTION "Плод защиты"
#define XENO_FRUIT_CHOICE_SPEED "Плод скорости"

/**
 * # Resin fruit
 *
 * A pulsing fruit growing on alien weeds.
 * It matures after `mature_time`, can be picked up into an item of `item_type`,
 * and is deleted together with the weed it is bound to.
 */
/obj/structure/alien/fruit
	name = "resin fruit"
	desc = "Пульсирующий смоляной плод, растущий на траве улья."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_greater_immature"
	anchored = TRUE
	max_integrity = 50
	layer = ABOVE_OBJ_LAYER
	/// Icon state used while the fruit is immature.
	var/immature_icon_state = "fruit_greater_immature"
	/// Icon state used after the fruit has matured.
	var/mature_icon_state = "fruit_greater"
	/// Time from planting until the fruit matures.
	var/mature_time = 40 SECONDS
	/// Whether the fruit has matured and can be picked up.
	var/mature = FALSE
	/// Whether a mob is currently picking this fruit up. Prevents concurrent pickups.
	var/picked = FALSE
	/// If TRUE, Destroy() does not notify the bound resin drone. Set when the fruit is removed intentionally.
	var/silent_destroy = FALSE
	/// Status effect applied to an alien that eats this fruit.
	var/effect_type
	/// Type path of the item created when this fruit is picked up.
	var/item_type = /obj/item/xeno_fruit
	/// Weak reference to the resin drone that planted this fruit, or null.
	var/datum/weakref/bound_xeno
	/// Weed this fruit is bound to. The fruit is deleted when the weed is deleted.
	var/obj/structure/alien/weeds/bound_weed

/obj/structure/alien/fruit/get_ru_names()
	return alist(
		NOMINATIVE = "смоляной плод",
		GENITIVE = "смоляного плода",
		DATIVE = "смоляному плоду",
		ACCUSATIVE = "смоляной плод",
		INSTRUMENTAL = "смоляным плодом",
		PREPOSITIONAL = "смоляном плоде",
	)

/obj/structure/alien/fruit/Initialize(mapload, obj/structure/alien/weeds/weed, mob/living/carbon/alien/humanoid/drone/resin_drone/xeno)
	. = ..()
	if(!istype(xeno))
		return INITIALIZE_HINT_QDEL
	bound_xeno = WEAKREF(xeno)
	RegisterSignal(xeno, COMSIG_QDELETING, PROC_REF(on_bound_xeno_deleted))
	bound_weed = weed
	if(bound_weed)
		RegisterSignal(bound_weed, COMSIG_QDELETING, PROC_REF(on_weed_deleted))
	update_icon()
	addtimer(CALLBACK(src, PROC_REF(mature_fruit)), mature_time, TIMER_UNIQUE)

/obj/structure/alien/fruit/update_icon_state()
	. = ..()
	icon_state = mature ? mature_icon_state : immature_icon_state

/// Marks the fruit as mature and refreshes its icon.
/// Takes no arguments, returns nothing, and does nothing if the fruit is already mature or deleted.
/obj/structure/alien/fruit/proc/mature_fruit()
	if(QDELETED(src) || mature)
		return
	mature = TRUE
	update_icon()

/// Signal handler for the bound weed being deleted. Takes no explicit arguments, returns nothing,
/// and deletes the fruit so it cannot outlive its weed.
/obj/structure/alien/fruit/proc/on_weed_deleted()
	SIGNAL_HANDLER
	qdel(src)

/// Signal handler for the bound resin drone being deleted. Takes the deleted drone as the signal source,
/// returns nothing and clears `bound_xeno`.
/obj/structure/alien/fruit/proc/on_bound_xeno_deleted(datum/source)
	SIGNAL_HANDLER
	bound_xeno = null

/obj/structure/alien/fruit/Destroy()
	if(bound_weed)
		if(!QDELETED(bound_weed))
			UnregisterSignal(bound_weed, COMSIG_QDELETING)
		bound_weed = null
	if(bound_xeno)
		var/mob/living/carbon/alien/humanoid/drone/resin_drone/bound = bound_xeno.resolve()
		if(!QDELETED(bound))
			UnregisterSignal(bound, COMSIG_QDELETING)
			bound.current_fruits -= src
			if(!silent_destroy && !picked)
				to_chat(bound, span_warning("Один из ваших растущих смоляных плодов был уничтожен!"))
	bound_xeno = null
	return ..()

/obj/structure/alien/fruit/attack_alien(mob/living/carbon/alien/user)
	if(!istype(user))
		return
	if(user.a_intent == INTENT_HARM)
		return ..()
	return pick_up(user)

/obj/structure/alien/fruit/attack_hand(mob/living/user)
	if(isalien(user) && user.a_intent != INTENT_HARM)
		return pick_up(user)
	return ..()

/obj/structure/alien/fruit/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(!isliving(over_object) || !isalien(over_object) || !Adjacent(over_object))
		return
	var/mob/living/living_over = over_object
	return pick_up(living_over)

/// Starts picking the fruit up into a held item. Can be called from alien attack, hand attack or drag-drop handlers.
/// Sets `picked` for the duration of the interaction so only one mob can pick the fruit up at a time.
/// Takes `user` - the mob picking the fruit up.
/// Returns FALSE if the fruit is already being picked up, is not mature, the interaction is interrupted or the fruit disappears.
/// On success returns TRUE after creating an item of `item_type` in the user's hands or on the fruit's turf,
/// transferring the bound resin drone link to it, suppressing the destruction warning and deleting the fruit.
/obj/structure/alien/fruit/proc/pick_up(mob/living/user)
	if(picked)
		return FALSE
	if(!mature)
		user.balloon_alert(user, "ещё не созрел!")
		return FALSE
	picked = TRUE
	user.visible_message(span_noticealien("[DECLENT_RU_CAP(user, NOMINATIVE)] начинает срывать [declent_ru(ACCUSATIVE)]."))
	if(!do_after(user, XENO_FRUIT_PICKUP_TIME, src, max_interact_count = 1))
		picked = FALSE
		return FALSE
	if(QDELETED(src) || !mature)
		return FALSE
	var/obj/item/xeno_fruit/item = new item_type(get_turf(src))
	if(bound_xeno)
		var/mob/living/carbon/alien/humanoid/drone/resin_drone/bound = bound_xeno.resolve()
		if(!QDELETED(bound))
			item.bind_to_drone(bound)
			bound.current_fruits -= src
	item.start_decay_timer()
	if(!user.put_in_hands(item))
		item.forceMove(get_turf(src))
	user.visible_message(span_noticealien("[DECLENT_RU_CAP(user, NOMINATIVE)] срывает [declent_ru(ACCUSATIVE)]."))
	silent_destroy = TRUE
	qdel(src)
	return TRUE

/// Resin fruit that heals the alien that eats it.
/obj/structure/alien/fruit/heal
	name = "heal fruit"
	effect_type = /datum/status_effect/xeno_fruit_heal
	item_type = /obj/item/xeno_fruit/heal

/obj/structure/alien/fruit/heal/get_ru_names()
	return alist(
		NOMINATIVE = "плод лечения",
		GENITIVE = "плода лечения",
		DATIVE = "плоду лечения",
		ACCUSATIVE = "плод лечения",
		INSTRUMENTAL = "плодом лечения",
		PREPOSITIONAL = "плоде лечения",
	)

/// Resin fruit that restores plasma to the alien that eats it.
/obj/structure/alien/fruit/plasma
	name = "plasma fruit"
	mature_time = 60 SECONDS
	immature_icon_state = "fruit_plasma_immature"
	mature_icon_state = "fruit_plasma"
	effect_type = /datum/status_effect/xeno_fruit_plasma
	item_type = /obj/item/xeno_fruit/plasma

/obj/structure/alien/fruit/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "плод плазмы",
		GENITIVE = "плода плазмы",
		DATIVE = "плоду плазмы",
		ACCUSATIVE = "плод плазмы",
		INSTRUMENTAL = "плодом плазмы",
		PREPOSITIONAL = "плоде плазмы",
	)

/// Resin fruit that reduces damage taken by the alien that eats it.
/obj/structure/alien/fruit/protection
	name = "protection fruit"
	immature_icon_state = "fruit_unstable_immature"
	mature_icon_state = "fruit_unstable"
	effect_type = /datum/status_effect/xeno_fruit_protection
	item_type = /obj/item/xeno_fruit/protection

/obj/structure/alien/fruit/protection/get_ru_names()
	return alist(
		NOMINATIVE = "плод защиты",
		GENITIVE = "плода защиты",
		DATIVE = "плоду защиты",
		ACCUSATIVE = "плод защиты",
		INSTRUMENTAL = "плодом защиты",
		PREPOSITIONAL = "плоде защиты",
	)

/// Resin fruit that speeds up the alien that eats it.
/obj/structure/alien/fruit/speed
	name = "speed fruit"
	mature_time = 60 SECONDS
	immature_icon_state = "fruit_speed_immature"
	mature_icon_state = "fruit_speed"
	effect_type = /datum/status_effect/xeno_fruit_speed
	item_type = /obj/item/xeno_fruit/speed

/obj/structure/alien/fruit/speed/get_ru_names()
	return alist(
		NOMINATIVE = "плод скорости",
		GENITIVE = "плода скорости",
		DATIVE = "плоду скорости",
		ACCUSATIVE = "плод скорости",
		INSTRUMENTAL = "плодом скорости",
		PREPOSITIONAL = "плоде скорости",
	)

/**
 * # Xeno fruit
 *
 * A picked-up resin fruit. Decays after XENO_FRUIT_DECAY_TIME and can be eaten by aliens
 * to apply `effect_type`.
 */
/obj/item/xeno_fruit
	name = "resin fruit"
	desc = "Сорванный смоляной плод. Со временем портится."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_greater_item"
	w_class = WEIGHT_CLASS_SMALL
	/// Status effect applied when the fruit is eaten.
	var/effect_type
	/// Weak reference to the resin drone that planted the source fruit, or null.
	var/datum/weakref/bound_xeno
	/// Timer id of the decay timer, or null if the timer is not running.
	var/decay_timer_id

/obj/item/xeno_fruit/get_ru_names()
	return alist(
		NOMINATIVE = "смоляной плод",
		GENITIVE = "смоляного плода",
		DATIVE = "смоляному плоду",
		ACCUSATIVE = "смоляной плод",
		INSTRUMENTAL = "смоляным плодом",
		PREPOSITIONAL = "смоляном плоде",
	)

/obj/item/xeno_fruit/allowed_for_alien()
	return TRUE

/// Binds the picked fruit to the resin drone that grew it and clears the link when that drone is deleted.
/// Takes `bound` - the resin drone that grew the fruit. Returns nothing; stores a weak reference and
/// registers a deletion handler on the drone.
/obj/item/xeno_fruit/proc/bind_to_drone(mob/living/carbon/alien/humanoid/drone/resin_drone/bound)
	if(!istype(bound))
		return
	bound_xeno = WEAKREF(bound)
	RegisterSignal(bound, COMSIG_QDELETING, PROC_REF(on_bound_drone_deleted))

/// Signal handler for the bound resin drone being deleted. Takes the deleted drone as the signal source,
/// returns nothing and clears `bound_xeno`.
/obj/item/xeno_fruit/proc/on_bound_drone_deleted(datum/source)
	SIGNAL_HANDLER
	bound_xeno = null

/// Starts the decay timer if it is not already running. Takes no arguments, returns nothing,
/// and schedules rot() after XENO_FRUIT_DECAY_TIME.
/obj/item/xeno_fruit/proc/start_decay_timer()
	if(decay_timer_id)
		return
	decay_timer_id = addtimer(CALLBACK(src, PROC_REF(rot)), XENO_FRUIT_DECAY_TIME, TIMER_UNIQUE | TIMER_STOPPABLE)

/// Decay timer callback that deletes the fruit. Takes no arguments and returns nothing;
/// clears the timer id, warns a mob holding the fruit and plays a break sound before qdel().
/obj/item/xeno_fruit/proc/rot()
	decay_timer_id = null
	if(QDELETED(src))
		return
	if(ismob(loc))
		to_chat(loc, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] сгнивает и рассыпается в пыль!"))
	if(loc)
		playsound(loc, 'sound/creatures/alien/xeno_resin_break.ogg', 30, TRUE)
	qdel(src)

/obj/item/xeno_fruit/Destroy()
	if(bound_xeno)
		var/mob/living/carbon/alien/humanoid/drone/resin_drone/bound = bound_xeno.resolve()
		if(!QDELETED(bound))
			UnregisterSignal(bound, COMSIG_QDELETING)
			bound.current_fruits -= src
	bound_xeno = null
	return ..()

/obj/item/xeno_fruit/attack_self(mob/user)
	. = ..()
	if(!isliving(user) || !isalien(user))
		return
	var/mob/living/living_user = user
	feed(living_user, living_user)

/obj/item/xeno_fruit/attack(mob/living/target, mob/living/user, list/modifiers, def_zone, skip_attack_anim = FALSE)
	if(!isalien(user))
		return ..()
	feed(target, user)

/// Feeds the fruit to an alien target. Used both for eating the fruit in hand and feeding another alien.
/// Takes XENO_FRUIT_FEED_TIME via do_after; on completion applies `effect_type` to the target,
/// notifies the bound resin drone if it is neither the user nor the target, plays a sound and deletes the fruit.
/// Takes `target` - the alien that eats the fruit, and `user` - the alien performing the feeding.
/obj/item/xeno_fruit/proc/feed(mob/living/target, mob/living/user)
	if(!isalien(user))
		user.balloon_alert(user, "этот плод предназначен только ксеноморфам")
		return FALSE
	if(!isalien(target))
		user.balloon_alert(user, "подходит только ксеноморфам")
		return FALSE
	if(target.stat == DEAD)
		return FALSE
	if(QDELETED(src))
		return FALSE
	if(user == target)
		to_chat(user, span_notice("Мы начинаем поедать [declent_ru(ACCUSATIVE)]."))
		if(!do_after(user, XENO_FRUIT_FEED_TIME, target, max_interact_count = 1))
			return FALSE
	else
		user.visible_message(span_noticealien("[DECLENT_RU_CAP(user, NOMINATIVE)] начинает кормить [target.declent_ru(ACCUSATIVE)] [declent_ru(INSTRUMENTAL)]."), span_notice("Мы начинаем кормить [target.declent_ru(ACCUSATIVE)] плодом [declent_ru(INSTRUMENTAL)]."))
		if(!do_after(user, XENO_FRUIT_FEED_TIME, target, max_interact_count = 1))
			return FALSE
	if(QDELETED(src) || QDELETED(target) || target.stat == DEAD)
		return FALSE
	if(!isalien(target))
		if(!QDELETED(user))
			user.balloon_alert(user, "подходит только ксеноморфам")
		return FALSE
	target.apply_status_effect(effect_type)
	playsound(target, 'sound/creatures/alien/xeno_talk.ogg', 30, TRUE)
	if(bound_xeno)
		var/mob/living/carbon/alien/humanoid/drone/resin_drone/bound = bound_xeno.resolve()
		if(!QDELETED(bound) && bound != user && bound != target)
			to_chat(bound, span_warning("Один из наших собранных смоляных плодов был съеден."))
	qdel(src)
	return TRUE

/// Picked heal fruit.
/obj/item/xeno_fruit/heal
	name = "heal fruit"
	effect_type = /datum/status_effect/xeno_fruit_heal

/obj/item/xeno_fruit/heal/get_ru_names()
	return alist(
		NOMINATIVE = "плод лечения",
		GENITIVE = "плода лечения",
		DATIVE = "плоду лечения",
		ACCUSATIVE = "плод лечения",
		INSTRUMENTAL = "плодом лечения",
		PREPOSITIONAL = "плоде лечения",
	)

/// Picked plasma fruit.
/obj/item/xeno_fruit/plasma
	name = "plasma fruit"
	icon_state = "fruit_plasma_item"
	effect_type = /datum/status_effect/xeno_fruit_plasma

/obj/item/xeno_fruit/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "плод плазмы",
		GENITIVE = "плода плазмы",
		DATIVE = "плоду плазмы",
		ACCUSATIVE = "плод плазмы",
		INSTRUMENTAL = "плодом плазмы",
		PREPOSITIONAL = "плоде плазмы",
	)

/// Picked protection fruit.
/obj/item/xeno_fruit/protection
	name = "protection fruit"
	icon_state = "fruit_unstable_item"
	effect_type = /datum/status_effect/xeno_fruit_protection

/obj/item/xeno_fruit/protection/get_ru_names()
	return alist(
		NOMINATIVE = "плод защиты",
		GENITIVE = "плода защиты",
		DATIVE = "плоду защиты",
		ACCUSATIVE = "плод защиты",
		INSTRUMENTAL = "плодом защиты",
		PREPOSITIONAL = "плоде защиты",
	)

/// Picked speed fruit.
/obj/item/xeno_fruit/speed
	name = "speed fruit"
	icon_state = "fruit_speed_item"
	effect_type = /datum/status_effect/xeno_fruit_speed

/obj/item/xeno_fruit/speed/get_ru_names()
	return alist(
		NOMINATIVE = "плод скорости",
		GENITIVE = "плода скорости",
		DATIVE = "плоду скорости",
		ACCUSATIVE = "плод скорости",
		INSTRUMENTAL = "плодом скорости",
		PREPOSITIONAL = "плоде скорости",
	)

/**
 * # Plant resin fruit
 *
 * Innate action that lets a resin drone plant a resin fruit on alien weeds.
 * Costs XENO_FRUIT_PLASMA_COST plasma and is limited by the drone's `max_fruits`.
 */
/datum/action/innate/alien/plant_resin_fruit
	name = "Посадить смоляной плод (100)"
	desc = "Посадить смоляной плод на траве улья. Максимум 6 растущих плодов."
	button_icon_state = "gardener_plant"
	check_flags = AB_CHECK_CONSCIOUS

/// Opens the fruit selection menu and plants the chosen fruit after rechecking availability.
/datum/action/innate/alien/plant_resin_fruit/Activate()
	if(!IsAvailable())
		return
	var/mob/living/carbon/alien/humanoid/drone/resin_drone/R = owner
	if(!istype(R))
		return
	if(!isturf(R.loc))
		R.balloon_alert(R, "невозможно!")
		return
	if(!R.is_on_alien_weeds())
		R.balloon_alert(R, "нужна смоляная трава!")
		return
	if(locate(/obj/structure/alien/fruit) in R.loc)
		R.balloon_alert(R, "здесь уже есть плод!")
		return
	if(length(R.current_fruits) >= R.max_fruits)
		to_chat(R, span_warning("Достигнуто максимальное количество растущих фруктов ([R.max_fruits])!"))
		return
	if(R.get_plasma() < XENO_FRUIT_PLASMA_COST)
		R.balloon_alert(R, "недостаточно плазмы!")
		return
	var/static/list/fruit_images = list(
		XENO_FRUIT_CHOICE_HEAL = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_greater"),
		XENO_FRUIT_CHOICE_PLASMA = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_plasma"),
		XENO_FRUIT_CHOICE_PROTECTION = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_unstable"),
		XENO_FRUIT_CHOICE_SPEED = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_speed"),
	)
	var/choice = show_radial_menu(R, R, fruit_images, src, radius = 40)
	if(!choice)
		return
	if(!IsAvailable() || owner != R)
		return
	if(!isturf(R.loc))
		return
	if(!R.is_on_alien_weeds())
		R.balloon_alert(R, "нужна смоляная трава!")
		return
	if(locate(/obj/structure/alien/fruit) in R.loc)
		R.balloon_alert(R, "здесь уже есть плод!")
		return
	if(length(R.current_fruits) >= R.max_fruits)
		to_chat(R, span_warning("Достигнуто максимальное количество растущих фруктов ([R.max_fruits])!"))
		return
	if(R.get_plasma() < XENO_FRUIT_PLASMA_COST)
		R.balloon_alert(R, "недостаточно плазмы!")
		return
	var/fruit_path
	switch(choice)
		if(XENO_FRUIT_CHOICE_HEAL)
			fruit_path = /obj/structure/alien/fruit/heal
		if(XENO_FRUIT_CHOICE_PLASMA)
			fruit_path = /obj/structure/alien/fruit/plasma
		if(XENO_FRUIT_CHOICE_PROTECTION)
			fruit_path = /obj/structure/alien/fruit/protection
		if(XENO_FRUIT_CHOICE_SPEED)
			fruit_path = /obj/structure/alien/fruit/speed
	if(!fruit_path)
		return
	var/turf/T = get_turf(R)
	var/obj/structure/alien/weeds/weed = locate(/obj/structure/alien/weeds) in T
	var/obj/structure/alien/fruit/F = new fruit_path(T, weed, R)
	if(QDELETED(F))
		return
	R.current_fruits += F
	R.adjust_alien_plasma(-XENO_FRUIT_PLASMA_COST)
	R.visible_message(span_noticealien("[DECLENT_RU_CAP(R, NOMINATIVE)] выделяет смолу и формирует [F.declent_ru(ACCUSATIVE)]."))
	playsound_xenobuild(F)

#undef XENO_FRUIT_PLASMA_COST
#undef XENO_FRUIT_DECAY_TIME
#undef XENO_FRUIT_FEED_TIME
#undef XENO_FRUIT_PICKUP_TIME
#undef XENO_FRUIT_CHOICE_HEAL
#undef XENO_FRUIT_CHOICE_PLASMA
#undef XENO_FRUIT_CHOICE_PROTECTION
#undef XENO_FRUIT_CHOICE_SPEED
