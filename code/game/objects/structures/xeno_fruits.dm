#define XENO_FRUIT_PLASMA_COST 100
#define XENO_FRUIT_DECAY_TIME 2 MINUTES
#define XENO_FRUIT_FEED_TIME 2 SECONDS

/obj/structure/alien/fruit
	name = "resin fruit"
	desc = "Пульсирующий смоляной плод, растущий на траве улья."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_greater_immature"
	density = FALSE
	opacity = FALSE
	anchored = TRUE
	max_integrity = 50
	layer = ABOVE_OBJ_LAYER
	var/immature_icon_state = "fruit_greater_immature"
	var/mature_icon_state = "fruit_greater"
	var/mature_time = 40 SECONDS
	var/mature = FALSE
	var/picked = FALSE
	var/silent_destroy = FALSE
	var/effect_type
	var/item_type = /obj/item/xeno_fruit
	var/mob/living/carbon/alien/humanoid/drone/resin_drone/bound_xeno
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
	bound_xeno = xeno
	bound_weed = weed
	if(bound_weed)
		RegisterSignal(bound_weed, COMSIG_QDELETING, PROC_REF(on_weed_deleted))
	update_icon()
	addtimer(CALLBACK(src, PROC_REF(mature_fruit)), mature_time, TIMER_UNIQUE)

/obj/structure/alien/fruit/update_icon_state()
	. = ..()
	icon_state = mature ? mature_icon_state : immature_icon_state

/obj/structure/alien/fruit/proc/mature_fruit()
	if(QDELETED(src) || mature)
		return
	mature = TRUE
	update_icon()

/obj/structure/alien/fruit/proc/on_weed_deleted()
	SIGNAL_HANDLER
	qdel(src)

/obj/structure/alien/fruit/Destroy()
	if(bound_weed)
		if(!QDELETED(bound_weed))
			UnregisterSignal(bound_weed, COMSIG_QDELETING)
		bound_weed = null
	if(!QDELETED(bound_xeno))
		bound_xeno.current_fruits -= src
		if(!silent_destroy && !picked)
			to_chat(bound_xeno, span_warning("Один из ваших растущих смоляных плодов был уничтожен!"))
	bound_xeno = null
	return ..()

/obj/structure/alien/fruit/attack_alien(mob/living/carbon/alien/user)
	if(!istype(user))
		return
	if(user.a_intent == INTENT_HARM)
		return ..()
	return try_eat(user)

/obj/structure/alien/fruit/attack_hand(mob/living/user)
	if(isalien(user) && user.a_intent != INTENT_HARM)
		return try_eat(user)
	return ..()

/obj/structure/alien/fruit/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	if(!isliving(over) || !isalien(over) || !Adjacent(over))
		return ..()
	var/mob/living/living_over = over
	return pick_up(living_over)

/obj/structure/alien/fruit/proc/try_eat(mob/living/user)
	if(picked)
		return FALSE
	if(!mature)
		user.balloon_alert(user, "ещё не созрел!")
		return FALSE
	picked = TRUE
	user.visible_message(span_noticealien("[DECLENT_RU_CAP(user, NOMINATIVE)] начинает поедать [declent_ru(ACCUSATIVE)]."))
	if(!do_after(user, XENO_FRUIT_FEED_TIME, src, max_interact_count = 1))
		picked = FALSE
		return FALSE
	if(QDELETED(src) || !mature)
		return FALSE
	user.apply_status_effect(effect_type)
	to_chat(user, span_noticealien("Мы съедаем [declent_ru(ACCUSATIVE)] и чувствуем прилив сил."))
	if(loc)
		playsound(loc, 'sound/creatures/alien/xeno_talk.ogg', 30, TRUE)
	qdel(src)
	return TRUE

/obj/structure/alien/fruit/proc/pick_up(mob/living/user)
	if(picked)
		return FALSE
	if(!mature)
		user.balloon_alert(user, "ещё не созрел!")
		return FALSE
	picked = TRUE
	var/obj/item/xeno_fruit/item = new item_type(get_turf(src))
	if(!QDELETED(bound_xeno))
		item.bound_xeno = bound_xeno
		bound_xeno.current_fruits -= src
	item.start_decay_timer()
	if(!user.put_in_hands(item))
		item.forceMove(get_turf(src))
	user.visible_message(span_noticealien("[DECLENT_RU_CAP(user, NOMINATIVE)] срывает [declent_ru(ACCUSATIVE)]."))
	silent_destroy = TRUE
	qdel(src)
	return TRUE

/obj/structure/alien/fruit/heal
	name = "heal fruit"
	mature_time = 40 SECONDS
	immature_icon_state = "fruit_greater_immature"
	mature_icon_state = "fruit_greater"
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

/obj/structure/alien/fruit/protection
	name = "protection fruit"
	mature_time = 40 SECONDS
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

/obj/item/xeno_fruit
	name = "resin fruit"
	desc = "Сорванный смоляной плод. Со временем портится."
	icon = 'icons/mob/xeno/fruits.dmi'
	icon_state = "fruit_greater_item"
	w_class = WEIGHT_CLASS_SMALL
	var/effect_type
	var/mob/living/carbon/alien/humanoid/drone/resin_drone/bound_xeno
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

/obj/item/xeno_fruit/proc/start_decay_timer()
	if(decay_timer_id)
		return
	decay_timer_id = addtimer(CALLBACK(src, PROC_REF(rot)), XENO_FRUIT_DECAY_TIME, TIMER_UNIQUE | TIMER_STOPPABLE)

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
	if(bound_xeno && !QDELETED(bound_xeno))
		bound_xeno.current_fruits -= src
	bound_xeno = null
	return ..()

/obj/item/xeno_fruit/attack_self(mob/user)
	. = ..()
	if(!isliving(user) || !isalien(user))
		return
	var/mob/living/living_user = user
	feed(living_user, living_user)

/obj/item/xeno_fruit/attack(mob/living/target, mob/living/user, params)
	if(!isalien(user))
		return ..()
	if(!isalien(user))
		to_chat(user, span_warning("Этот плод предназначен только для ксеноморфов!"))
		return FALSE
	feed(target, user)

/obj/item/xeno_fruit/proc/feed(mob/living/target, mob/living/user)
	if(!isalien(user))
		to_chat(user, span_warning("Этот плод предназначен только для ксеноморфов!"))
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
	target.apply_status_effect(effect_type)
	playsound(target, 'sound/creatures/alien/xeno_talk.ogg', 30, TRUE)
	if(!QDELETED(bound_xeno) && bound_xeno != user && bound_xeno != target)
		to_chat(bound_xeno, span_warning("Один из наших собранных смоляных плодов был съеден."))
	qdel(src)
	return TRUE

/obj/item/xeno_fruit/heal
	name = "heal fruit"
	icon_state = "fruit_greater_item"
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

// ============================================================
// Способность посадки (только resin drone)
// ============================================================

/datum/action/innate/alien/plant_resin_fruit
	name = "Посадить смоляной плод (100)"
	desc = "Посадить смоляной плод на траве улья. Максимум 6 растущих плодов."
	button_icon_state = "gardener_plant"
	background_icon_state = "bg_alien"
	check_flags = AB_CHECK_CONSCIOUS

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
		"Плод лечения" = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_greater"),
		"Плод плазмы" = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_plasma"),
		"Плод защиты" = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_unstable"),
		"Плод скорости" = image(icon = 'icons/mob/xeno/fruits.dmi', icon_state = "fruit_speed"),
	)
	var/choice = show_radial_menu(R, R, fruit_images, src, radius = 40)
	if(!choice)
		return
	if(!isturf(R.loc) || !R.is_on_alien_weeds())
		return
	if(length(R.current_fruits) >= R.max_fruits)
		to_chat(R, span_warning("Достигнуто максимальное количество растущих фруктов ([R.max_fruits])!"))
		return
	if(R.get_plasma() < XENO_FRUIT_PLASMA_COST)
		R.balloon_alert(R, "недостаточно плазмы!")
		return
	var/fruit_path
	switch(choice)
		if("Плод лечения")
			fruit_path = /obj/structure/alien/fruit/heal
		if("Плод плазмы")
			fruit_path = /obj/structure/alien/fruit/plasma
		if("Плод защиты")
			fruit_path = /obj/structure/alien/fruit/protection
		if("Плод скорости")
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
