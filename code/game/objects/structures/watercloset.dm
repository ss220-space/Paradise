//todo: toothbrushes, and some sort of "toilet-filthinator" for the hos

#define WASH_CHOICE "Помыть"
#define STASH_CHOICE "Спрятать предмет"
#define DISCONNECT_CHOICE "Отключить"
#define CONNECT_CHOICE "Подключить"
#define ROTATE_CHOICE "Повернуть"

#define SHIFTING_SINK 14
#define SHIFTING_SINK_KITCHEN 16
#define SHIFTING_SHOWER 16
#define SHIFTING_TOILET 8

/obj/structure/toilet
	name = "toilet"
	gender = MALE
	desc = "Унитаз марки НТ-451. Предназначен для смыва мелких отходов. Выглядит необычайно чистым."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "toilet00"
	anchored = TRUE
	dir = EAST
	var/open = 0			//if the lid is up
	var/cistern = 0			//if the cistern bit is open
	var/w_items = 0			//the combined w_class of all the items in the cistern
	var/mob/living/swirlie = null	//the mob being given a swirlie

/obj/structure/toilet/get_ru_names()
	return alist(
		NOMINATIVE = "унитаз",
		GENITIVE = "унитаза",
		DATIVE = "унитазу",
		ACCUSATIVE = "унитаз",
		INSTRUMENTAL = "унитазом",
		PREPOSITIONAL = "унитазе",
	)

MAPPING_DIRECTIONAL_HELPERS_CUSTOM(/obj/structure/toilet, SHIFTING_TOILET, -SHIFTING_TOILET, 0, 0)

MAPPING_DIRECTIONAL_HELPERS_CUSTOM(/obj/structure/toilet/bluespace, SHIFTING_TOILET, -SHIFTING_TOILET, 0, 0)

/obj/structure/toilet/Initialize(mapload)
	. = ..()
	open = round(rand(0, 1))
	update_icon()

/obj/structure/toilet/Destroy()
	swirlie = null
	return ..()

/obj/structure/toilet/attack_hand(mob/living/user)
	if(swirlie)
		add_fingerprint(user)
		user.changeNext_move(CLICK_CD_MELEE)
		playsound(src.loc, "swing_hit", 25, TRUE)
		swirlie.visible_message(
			span_danger("[user] бь[PLUR_ET_YUT(user)] головой [swirlie] об унитаз!"),
			span_userdanger("[user] бь[PLUR_ET_YUT(user)] вас головой об унитаз!"),
			span_italics("Вы слышите гулкий звон фарфора.")
		)
		swirlie.adjustBruteLoss(5)
		return

	if(cistern && !open && IsReachableBy(user))
		if(!length(contents))
			to_chat(user, span_notice("В бачке ничего нет."))
			return
		else
			var/obj/item/item = pick(contents)
			add_fingerprint(user)
			if(ishuman(user))
				item.forceMove_turf()
				user.put_in_hands(item, ignore_anim = FALSE)
			else
				item.loc = get_turf(src)
			to_chat(user, span_notice("Вы находите [item.declent_ru(ACCUSATIVE)] в бачке."))
			w_items -= item.w_class
			return

	add_fingerprint(user)
	open = !open
	update_icon()

/obj/structure/toilet/update_icon_state()
	icon_state = "toilet[open][cistern]"

	if(!anchored)
		pixel_x = 0
		pixel_y = 0
		layer = initial(layer)
		return

	if(dir == NORTH || dir == SOUTH)
		pixel_x = 0
		pixel_y = (dir == NORTH) ? SHIFTING_TOILET : -SHIFTING_TOILET
		layer = (dir == NORTH) ? initial(layer) : FLY_LAYER
	else
		pixel_x = 0
		pixel_y = 0
		layer = initial(layer)

/obj/structure/toilet/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	if(grabber.grab_state < GRAB_AGGRESSIVE || !isliving(grabbed_thing))
		return FALSE
	var/mob/living/victim = grabbed_thing
	if(victim.loc != get_turf(src))
		to_chat(grabber, span_warning("[victim] долж[GEND_EN_NA_NO_NY(victim)] быть на [declent_ru(PREPOSITIONAL)]!"))
		return FALSE
	add_fingerprint(grabber)
	if(open && !swirlie)
		do_swirlie(grabber, victim)
		return TRUE
	do_smash_into_toilet(grabber, victim)
	return TRUE

/obj/structure/toilet/proc/do_swirlie(mob/living/grabber, mob/living/victim)
	swirlie = victim
	var/was_alive = (swirlie.stat != DEAD)
	var/prev_angle = victim.lying_angle
	var/oldx = victim.pixel_x
	var/oldy = victim.pixel_y
	var/swirlie_x = 0
	var/swirlie_y = 24
	var/swirlie_y_down = 8
	// begin up victim
	victim.set_lying_angle(180)
	victim.visible_message(
		span_danger("[grabber] поднима[PLUR_ET_YUT(grabber)] [victim] над унитазом!"),
		span_userdanger("[grabber] поднима[PLUR_ET_YUT(grabber)] вас над унитазом!"),
	)
	animate(victim, pixel_x = swirlie_x, pixel_y = swirlie_y, time = 0.8 SECONDS)
	if(!do_after(grabber, 0.8 SECONDS, src, NONE, max_interact_count = 1) || grabber.pulling != victim)
		cancel_swirlie_act(victim, oldx, oldy, prev_angle)
		return
	// begin move down into toilet
	victim.visible_message(
		span_danger("[grabber] начина[PLUR_ET_YUT(grabber)] окунать голову [victim] в унитаз!"),
		span_userdanger("[grabber] начина[PLUR_ET_YUT(grabber)] окунать вашу голову в унитаз..."),
	)
	animate(victim, pixel_x = swirlie_x, pixel_y = swirlie_y_down, time = 1.2 SECONDS)
	if(!do_after(grabber, 1.2 SECONDS, src, NONE, max_interact_count = 1) || grabber.pulling != victim)
		cancel_swirlie_act(victim, oldx, oldy, prev_angle)
		return
	// begin flushing water with victim
	victim.visible_message(
		span_danger("[grabber] окуна[PLUR_ET_YUT(grabber)] голову [victim] в унитаз!"),
		span_userdanger("[grabber] окуна[PLUR_ET_YUT(grabber)] вашу голову в унитаз!"),
		span_italics("Вы слышите звук смыва унитаза."),
	)
	playsound(loc, 'sound/items/toilet_flush.ogg', 80, TRUE)
	if(!do_after(grabber, 1 SECONDS, src, NONE, max_interact_count = 1) || grabber.pulling != victim)
		cancel_swirlie_act(victim, oldx, oldy, prev_angle)
		return
	// success toilet swirlie
	apply_swirlie_effect(grabber, victim)
	if(was_alive && swirlie.stat == DEAD && swirlie.client)
		swirlie.client.give_award(/datum/award/achievement/misc/swirlie, swirlie)
	cancel_swirlie_act(victim, oldx, oldy, prev_angle)

/obj/structure/toilet/proc/cancel_swirlie_act(mob/living/victim, oldx, oldy, prev_angle)
	animate(victim, pixel_x = oldx, pixel_y = oldy, time = 0.1 SECONDS)
	victim.set_lying_angle(prev_angle)
	victim.update_offsets()
	if(victim.body_position == LYING_DOWN)
		victim.on_lying_down()
	else
		victim.on_standing_up()
	swirlie = null

/obj/structure/toilet/proc/apply_swirlie_effect(mob/living/grabber, mob/living/victim)
	victim.SetEyeBlurry(5 SECONDS)
	if(victim.internal)
		return

	victim.adjustOxyLoss(15)
	if(!victim.is_injectable(grabber) || victim.reagents.total_volume >= victim.reagents.maximum_volume)
		return

	var/datum/reagents/reagents = new()
	reagents.add_reagent(/datum/reagent/fishwater/toiletwater, 5)
	reagents.trans_to(victim, 5)
	QDEL_NULL(reagents)

/obj/structure/toilet/proc/do_smash_into_toilet(mob/living/grabber, mob/living/victim)
	playsound(loc, 'sound/effects/bang.ogg', 25, TRUE)
	victim.visible_message(
		span_danger("[grabber] бь[PLUR_ET_YUT(grabber)] [victim] головой об [declent_ru(NOMINATIVE)]!"),
		span_userdanger("[grabber] бь[PLUR_ET_YUT(grabber)] вас головой об [declent_ru(NOMINATIVE)]!"),
	)
	victim.adjustBruteLoss(5)

/obj/structure/toilet/attackby(obj/item/item, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(is_reagent_container(item))
		add_fingerprint(user)
		if(!open)
			balloon_alert(user, "нужно открыть")
			return ATTACK_CHAIN_PROCEED
		var/obj/item/reagent_containers/container = item
		if(!container.is_refillable())
			to_chat(user, span_warning("[DECLENT_RU_CAP(container, NOMINATIVE)] не предназначен для повторного заполнения."))
			balloon_alert(user, "не удалось")
			return ATTACK_CHAIN_PROCEED
		if(container.reagents.holder_full())
			to_chat(user, span_warning("[DECLENT_RU_CAP(container, NOMINATIVE)] уже полный..."))
			balloon_alert(user, "уже полный")
			return ATTACK_CHAIN_PROCEED
		container.reagents.add_reagent(/datum/reagent/fishwater/toiletwater, min(container.volume - container.reagents.total_volume, container.amount_per_transfer_from_this))
		to_chat(user, span_notice("Вы заполняете [container.declent_ru(NOMINATIVE)] из [declent_ru(GENITIVE)]."))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(cistern)
		add_fingerprint(user)
		stash_goods(item, user)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/toilet/crowbar_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	to_chat(user, span_notice("Вы начинаете [cistern ? "ставить крышку на бачок" : "снимать крышку с бачка"]..."))
	playsound(loc, 'sound/effects/stonedoor_openclose.ogg', 50, TRUE)
	if(I.use_tool(src, user, 30, volume = I.tool_volume))
		user.visible_message(
			span_notice("[user] [cistern ? "поставил[GEND_A_O_I(user)] крышку на место" : "снял[PLUR_I(user)] крышку с бачка"]!"),
			span_notice("Вы [cistern ? "поставили крышку на место" : "сняли крышку с бачка"]!"),
			span_italics("Вы слышите скрип фарфора."))
		cistern = !cistern
		update_icon()

/obj/structure/toilet/wrench_act(mob/user, obj/item/item)
	. = TRUE
	if(!item.tool_use_check(user, 0))
		return
	var/choices = list()
	if(cistern)
		choices += STASH_CHOICE
	if(anchored)
		choices += DISCONNECT_CHOICE
	else
		choices += CONNECT_CHOICE
		choices += ROTATE_CHOICE

	var/response = tgui_input_list(user, "Что вы хотите сделать?", "[declent_ru(NOMINATIVE)]", choices)
	if(!Adjacent(user) || !response)	//moved away or cancelled
		return
	switch(response)
		if(STASH_CHOICE)
			stash_goods(item, user)
		if(DISCONNECT_CHOICE)
			user.visible_message(
				span_notice("[user] начина[PLUR_ET_YUT(user)] отсоединять [declent_ru(NOMINATIVE)]."),
				span_notice("Вы начинаете отсоединять [declent_ru(NOMINATIVE)]..."))
			if(item.use_tool(src, user, 40, volume = item.tool_volume))
				if(!loc || !anchored)
					return
				user.visible_message(
					span_notice("[user] отсоединя[PLUR_ET_YUT(user)] [declent_ru(NOMINATIVE)]!"),
					span_notice("Вы отсоединили [declent_ru(NOMINATIVE)]!"))
				balloon_alert(user, "отсоединено")
				set_anchored(FALSE)
		if(CONNECT_CHOICE)
			user.visible_message(
				span_notice("[user] начина[PLUR_ET_YUT(user)] подключать [declent_ru(NOMINATIVE)]."),
				span_notice("Вы начинаете подключать [declent_ru(NOMINATIVE)]..."))
			if(item.use_tool(src, user, 40, volume = item.tool_volume))
				if(!loc || anchored)
					return
				user.visible_message(
					span_notice("[user] подключил[PLUR_I(user)] [declent_ru(NOMINATIVE)]!"),
					span_notice("Вы подключили [declent_ru(NOMINATIVE)]!"))
				balloon_alert(user, "соединено")
				set_anchored(TRUE)
		if(ROTATE_CHOICE)
			var/list/dir_choices = list("Север" = NORTH, "Восток" = EAST, "Юг" = SOUTH, "Запад" = WEST)
			var/selected = tgui_input_list(user, "Выберите направление соединения.", "Направление соединения", dir_choices)
			dir = dir_choices[selected]
	update_icon()

/obj/structure/toilet/proc/stash_goods(obj/item/item, mob/user)
	if(!item)
		return
	if(item.w_class > WEIGHT_CLASS_NORMAL) // if item size > 3
		balloon_alert(user, "не помещается")
		return
	if(w_items + item.w_class > WEIGHT_CLASS_HUGE) // if item size > 5
		balloon_alert(user, "бачок уже полон")
		return
	if(!user.drop_transfer_item_to_loc(item, src))
		balloon_alert(user, "не удалось")
		return
	w_items += item.w_class
	to_chat(user, span_notice("Вы осторожно поместили [item.declent_ru(ACCUSATIVE)] внутрь бачка."))

/obj/structure/toilet/secret
	var/secret_type = null

/obj/structure/toilet/secret/Initialize(mapload)
	. = ..()
	if(secret_type)
		var/obj/item/secret = new secret_type(src)
		secret.desc += " Это секрет!"
		w_items += secret.w_class

MAPPING_DIRECTIONAL_HELPERS_CUSTOM(/obj/structure/toilet/secret, SHIFTING_TOILET, -SHIFTING_TOILET, 0, 0)

// This toilet made specially for map editor, collects objects on same turf at map loading as well as closets do.
// regular toilet can't do this. has the same restrictions for objects like regular toilet has.
/obj/structure/toilet/cancollectmapitems/Initialize(mapload)
	..()
	return INITIALIZE_HINT_LATELOAD

/obj/structure/toilet/cancollectmapitems/LateInitialize()
	for(var/obj/item/I in loc)
		if(w_items > WEIGHT_CLASS_HUGE) //if items summary size >= 5 , stop collecting
			break

		if(I.w_class > WEIGHT_CLASS_NORMAL) // if item size > 3 , skip the item, get the next
			continue

		if(I.w_class + w_items <= WEIGHT_CLASS_HUGE) // if items summary size <= than 5 , add item in contents
			w_items += I.w_class
			I.forceMove(src)

/obj/structure/toilet/golden_toilet
	name = "Золотой унитаз"
	desc = "Поговаривают, что 7 веков назад у каждого арабского шейха был такой унитаз. Им явно кто-то пользовался..."
	icon_state = "gold_toilet00"

/obj/structure/toilet/golden_toilet/get_ru_names()
	return alist(
		NOMINATIVE = "золотой унитаз",
		GENITIVE = "золотого унитаза",
		DATIVE = "золотому унитазу",
		ACCUSATIVE = "золотой унитаз",
		INSTRUMENTAL = "золотым унитазом",
		PREPOSITIONAL = "золотом унитазе",
	)

/obj/structure/toilet/golden_toilet/update_icon_state()
	. = ..()
	icon_state = "gold_toilet[open][cistern]"

MAPPING_DIRECTIONAL_HELPERS_CUSTOM(/obj/structure/toilet/golden_toilet, SHIFTING_TOILET, -SHIFTING_TOILET, 0, 0)

/obj/structure/toilet/captain_toilet
	name = "Унитаз Капитана"
	desc = "Престижное седалище для престижной персоны. Судя по форме, был идеально подготовлен под седальное место Капитана."
	icon_state = "captain_toilet00"

/obj/structure/toilet/captain_toilet/get_ru_names()
	return alist(
		NOMINATIVE = "унитаз капитана",
		GENITIVE = "унитаза капитана",
		DATIVE = "унитазу капитана",
		ACCUSATIVE = "унитаз капитана",
		INSTRUMENTAL = "унитазом капитана",
		PREPOSITIONAL = "унитазе капитана",
	)

/obj/structure/toilet/captain_toilet/update_icon_state()
	. = ..()
	icon_state = "captain_toilet[open][cistern]"

MAPPING_DIRECTIONAL_HELPERS_CUSTOM(/obj/structure/toilet/captain_toilet, SHIFTING_TOILET, -SHIFTING_TOILET, 0, 0)

/obj/structure/urinal
	name = "urinal"
	gender = MALE
	desc = "Экспериментальный писсуар модели HU-452."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "urinal"
	anchored = TRUE

/obj/structure/urinal/get_ru_names()
	return alist(
		NOMINATIVE = "писсуар",
		GENITIVE = "писсуара",
		DATIVE = "писсуару",
		ACCUSATIVE = "писсуар",
		INSTRUMENTAL = "писсуаром",
		PREPOSITIONAL = "писсуаре",
	)

/obj/structure/urinal/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = ..()
	if(grabber.grab_state < GRAB_AGGRESSIVE || !isliving(grabbed_thing))
		return FALSE
	var/mob/living/victim = grabbed_thing
	if(victim.loc != get_turf(src))
		to_chat(grabber, span_warning("[DECLENT_RU_CAP(victim, NOMINATIVE)] долж[GEND_EN_NA_NO_NY(victim)] находиться у писсуара!"))
		return FALSE
	add_fingerprint(grabber)
	playsound(loc, 'sound/effects/bang.ogg', 25, TRUE)
	victim.visible_message(
		span_danger("[grabber] бь[PLUR_ET_YUT(grabber)] [victim.declent_ru(ACCUSATIVE)] о писсуар!"),
		span_userdanger("[grabber] бь[PLUR_ET_YUT(grabber)] вас о писсуар!"),
	)
	victim.adjustBruteLoss(8)
	return TRUE

/obj/structure/urinal/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(anchored)
		user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] отсоединять [declent_ru(ACCUSATIVE)]."), span_notice("Вы начинаете отсоединять [declent_ru(ACCUSATIVE)]..."))
		if(I.use_tool(src, user, 40, volume = I.tool_volume))
			if(!loc || !anchored)
				return
			user.visible_message(span_notice("[user] отсоединя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."), span_notice("Вы отсоединяете [declent_ru(ACCUSATIVE)]."))
			set_anchored(FALSE)
			pixel_x = 0
			pixel_y = 0
	else
		user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] подключать [declent_ru(ACCUSATIVE)]."), span_notice("Вы начинаете подключать [declent_ru(ACCUSATIVE)]..."))
		if(I.use_tool(src, user, 40, volume = I.tool_volume))
			if(!loc || anchored)
				return
			user.visible_message(span_notice("[user] подключа[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."), span_notice("Вы подключаете [declent_ru(ACCUSATIVE)]."))
			set_anchored(TRUE)
			pixel_x = 0
			pixel_y = 32

#define SHOWER_FREEZING "freezing"
#define SHOWER_FREEZING_TEMP 100
#define SHOWER_NORMAL "normal"
#define SHOWER_NORMAL_TEMP 300
#define SHOWER_BOILING "boiling"
#define SHOWER_BOILING_TEMP 400
/// The volume of its internal reagents the shower applies to everything it sprays.
#define SHOWER_SPRAY_VOLUME 5
/// How much the volume of the shower's spay reagents are amplified by when it sprays something.
#define SHOWER_EXPOSURE_MULTIPLIER 2 // Showers effectively double exposed reagents
/// How long we run in TIMED mode
#define SHOWER_TIMED_LENGTH (15 SECONDS)

/// Run the shower until we run out of reagents.
#define SHOWER_MODE_UNTIL_EMPTY 0
/// Run the shower for SHOWER_TIMED_LENGTH time, or until we run out of reagents.
#define SHOWER_MODE_TIMED 1
/// Run the shower forever, pausing when we run out of liquid, and then resuming later.
#define SHOWER_MODE_FOREVER 2
/// Number of modes to cycle through
#define SHOWER_MODE_COUNT 3

GLOBAL_ALIST_INIT(shower_mode_descriptions, alist(
	SHOWER_MODE_UNTIL_EMPTY = "работать до опустошения бака",
	SHOWER_MODE_TIMED = "работать не дольше 15 секунд и выключиться, если бак опустеет",
	SHOWER_MODE_FOREVER = "работать без ограничения времени и включаться снова после пополнения",
))

/obj/machinery/shower
	name = "shower"
	desc = "Душ модели HS-451. Установлен отделом гигиены \"Нанотрейзен\" в 2550-х годах."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "shower"
	anchored = TRUE
	dir = EAST
	layer = ABOVE_WINDOW_LAYER
	use_power = NO_POWER_USE
	/// Does the user want the shower on or off?
	var/intended_on = FALSE
	/// Is the shower actually spitting out water currently
	var/actually_on = FALSE
	/// What temperature the shower reagents are set to.
	var/current_temperature = SHOWER_NORMAL
	/// What sound will be played on loop when the shower is on and pouring water.
	var/datum/looping_sound/showering/soundloop
	COOLDOWN_DECLARE(wash_cooldown)
	/// What reagent should the shower be filled with when initially built.
	var/reagent_id = /datum/reagent/water
	/// How much reagent capacity should the shower begin with when built.
	var/reagent_capacity = 200
	/// How many units the shower refills every second.
	var/refill_rate = 0.5
	/// Does the shower have a water recycler to recollect its water supply?
	var/has_water_reclaimer = TRUE
	/// Which mode the shower is operating in.
	var/mode = SHOWER_MODE_UNTIL_EMPTY
	/// How far to shift the sprite when placing.
	var/pixel_shift = SHIFTING_SHOWER

/obj/machinery/shower/get_ru_names()
	return alist(
		NOMINATIVE = "душ",
		GENITIVE = "душа",
		DATIVE = "душу",
		ACCUSATIVE = "душ",
		INSTRUMENTAL = "душем",
		PREPOSITIONAL = "душе",
	)

/obj/machinery/shower/Initialize(mapload, newdir)
	. = ..()
	if(newdir)
		setDir(newdir)
	soundloop = new(src, FALSE)
	switch(dir)
		if(NORTH)
			pixel_x = 0
			pixel_y = pixel_shift
		if(SOUTH)
			pixel_x = 0
			pixel_y = -pixel_shift
			layer = FLY_LAYER
		if(EAST)
			pixel_x = pixel_shift
			pixel_y = 0
		if(WEST)
			pixel_x = -pixel_shift
			pixel_y = 0
	create_reagents(reagent_capacity)
	if(src.has_water_reclaimer)
		reagents.add_reagent(reagent_id, reagent_capacity)
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
		COMSIG_ATOM_EXITED = PROC_REF(on_exited),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/machinery/shower/Destroy()
	QDEL_NULL(soundloop)
	QDEL_NULL(reagents)
	var/obj/effect/mist/mist = locate() in loc
	if(!QDELETED(mist))
		QDEL_IN(mist, 25 SECONDS)
	return ..()

/obj/machinery/shower/examine(mob/user)
	. = ..()
	. += span_notice("На термостате виден регулировочный винт.")
	if(has_water_reclaimer)
		. += span_notice("Внутри установлен регенератор воды. Его можно поддеть и вынуть.")
	. += span_notice("Режим работы: [GLOB.shower_mode_descriptions[mode]].")
	. += span_notice("Запас жидкости: [reagents.total_volume] из [reagents.maximum_volume] ед.")

MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/shower, (16), (16))

//add heat controls? when emagged, you can freeze to death in it?

/obj/effect/mist
	name = "mist"
	gender = MALE
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "mist"
	layer = FLY_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/mist/get_ru_names()
	return alist(
		NOMINATIVE = "пар",
		GENITIVE = "пара",
		DATIVE = "пару",
		ACCUSATIVE = "пар",
		INSTRUMENTAL = "паром",
		PREPOSITIONAL = "паре",
	)

/obj/machinery/shower/attack_hand(mob/user)
	. = ..()
	if(.)
		return

	intended_on = !intended_on
	if(!update_actually_on(intended_on))
		balloon_alert(user, "нет воды!")
		return FALSE

	balloon_alert(user, "душ [intended_on ? "включён" : "выключен"]")
	return TRUE

/// Returns the thermostat setting shown to players.
/obj/machinery/shower/proc/get_temperature_label()
	switch(current_temperature)
		if(SHOWER_FREEZING)
			return "ледяная"
		if(SHOWER_BOILING)
			return "кипяток"
	return "обычная"

/obj/machinery/shower/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/analyzer))
		add_fingerprint(user)
		to_chat(user, span_notice("Режим температуры воды: [get_temperature_label()]."))
		return ATTACK_CHAIN_PROCEED_SUCCESS
	return ..()

/obj/machinery/shower/wrench_act(mob/user, obj/item/I)
	to_chat(user, span_notice("Вы начинаете регулировать температуру воды с помощью [I.declent_ru(GENITIVE)]."))
	if(I.use_tool(src, user, 5 SECONDS))
		switch(current_temperature)
			if(SHOWER_NORMAL)
				current_temperature = SHOWER_FREEZING
			if(SHOWER_FREEZING)
				current_temperature = SHOWER_BOILING
			if(SHOWER_BOILING)
				current_temperature = SHOWER_NORMAL

		user.visible_message(
			span_notice("[user] регулиру[PLUR_ET_YUT(user)] душ с помощью [I.declent_ru(GENITIVE)]."),
			span_notice("Вы устанавливаете температуру воды: [get_temperature_label()]."),
		)
		add_hiddenprint(user)
	handle_mist()
	return TRUE

/obj/machinery/shower/welder_act(mob/user, obj/item/I)
	. = TRUE
	if(actually_on)
		to_chat(user, span_warning("Перед демонтажем выключите душ."))
		return
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message(
		span_notice("[user] начина[PLUR_ET_YUT(user)] срезать крепления душа..."),
		span_notice("Вы начинаете срезать крепления душа..."),
		span_italics("Слышно шипение сварки."),
	)
	if(I.use_tool(src, user, 4 SECONDS, volume = I.tool_volume))
		user.visible_message(
			span_notice("[user] среза[PLUR_ET_YUT(user)] крепления душа."),
			span_notice("Вы срезаете крепления душа."),
		)
		var/obj/item/mounted/shower/shower = new /obj/item/mounted/shower(get_turf(user))
		transfer_prints_to(shower, TRUE)
		qdel(src)

/obj/machinery/shower/multitool_act(mob/living/user, obj/item/tool)
	. = ..()
	if(.)
		return

	tool.play_tool_sound(src)
	mode = (mode + 1) % SHOWER_MODE_COUNT
	begin_processing()
	to_chat(user, span_notice("Вы меняете режим работы душа: [GLOB.shower_mode_descriptions[mode]]."))
	return TRUE

/obj/machinery/shower/update_overlays()
	. = ..()
	if(!actually_on)
		return
	var/mutable_appearance/water_falling = mutable_appearance(icon, "water", ABOVE_MOB_LAYER, appearance_flags = KEEP_APART)
	water_falling.color = mix_color_from_reagents(reagents.reagent_list)
	water_falling.dir = dir
	switch(dir)
		if(NORTH)
			water_falling.pixel_y -= pixel_shift
		if(SOUTH)
			water_falling.pixel_y += pixel_shift
		if(EAST)
			water_falling.pixel_x -= pixel_shift
		if(WEST)
			water_falling.pixel_x += pixel_shift
	. += water_falling

/obj/machinery/shower/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	if(same_z_layer)
		return ..()
	update_appearance()
	return ..()

/obj/machinery/shower/proc/handle_mist()
	// If there is no mist, and the shower was turned on (on a non-freezing temp): make mist in 5 seconds
	// If there was already mist, and the shower was turned off (or made cold): remove the existing mist in 25 sec
	var/obj/effect/mist/mist = locate() in loc
	if(!mist && actually_on && current_temperature != SHOWER_FREEZING)
		addtimer(CALLBACK(src, PROC_REF(make_mist)), 5 SECONDS)

	if(mist && (!actually_on || current_temperature == SHOWER_FREEZING))
		addtimer(CALLBACK(src, PROC_REF(clear_mist)), 25 SECONDS)

/obj/machinery/shower/proc/make_mist()
	var/obj/effect/mist/mist = locate() in loc
	if(!mist && actually_on && current_temperature != SHOWER_FREEZING)
		var/obj/effect/mist/new_mist = new /obj/effect/mist(loc)
		new_mist.color = mix_color_from_reagents(reagents.reagent_list)

/obj/machinery/shower/proc/clear_mist()
	var/obj/effect/mist/mist = locate() in loc
	if(mist && (!actually_on || current_temperature == SHOWER_FREEZING))
		qdel(mist)

/obj/machinery/shower/proc/on_entered(datum/source, atom/movable/enterer)
	SIGNAL_HANDLER

	if(actually_on && reagents.total_volume)
		expose_to_reagents(enterer)

/obj/machinery/shower/proc/on_exited(datum/source, atom/movable/exiter)
	SIGNAL_HANDLER

	if(!iscarbon(exiter))
		return

	var/obj/machinery/shower/locate_new_shower = locate() in get_turf(exiter)
	if(locate_new_shower && isturf(exiter.loc))
		return
	var/mob/living/take_his_status_effect = exiter
	take_his_status_effect.remove_status_effect(/datum/status_effect/washing_regen)

/obj/machinery/shower/proc/expose_to_reagents(atom/target)
	var/purity_volume = reagents.total_volume * 0.70 	// need 70% of total reagents
	var/datum/reagent/blood/bloody_shower = reagents.has_reagent(/datum/reagent/blood, amount=purity_volume)
	var/datum/reagent/water/clean_shower = reagents.has_reagent(/datum/reagent/water, amount=purity_volume)
	// we only care about blood and h20 for mood/status effect
	var/datum/reagent/shower_reagent = bloody_shower || clean_shower || null

	reagents.set_reagent_temp(convertHeat())
	reagents.reaction(target, REAGENT_TOUCH, SHOWER_EXPOSURE_MULTIPLIER * SHOWER_SPRAY_VOLUME / max(reagents.total_volume, SHOWER_SPRAY_VOLUME))
	if(!isliving(target))
		return
	var/mob/living/living_target = target
	check_heat(living_target)

	if(iscarbon(living_target))
		living_target.apply_status_effect(/datum/status_effect/washing_regen, shower_reagent)
		//living_target.add_mood_event("shower", /datum/mood_event/shower, shower_reagent)

/obj/machinery/shower/proc/convertHeat()
	switch(current_temperature)
		if(SHOWER_BOILING)
			return SHOWER_BOILING_TEMP
		if(SHOWER_NORMAL)
			return SHOWER_NORMAL_TEMP
		if(SHOWER_FREEZING)
			return SHOWER_FREEZING_TEMP

/**
 * Toggle whether shower is actually on and outputting water.
 * May not match what user asked to happen by clicking.
 * Returns TRUE if the state was changed.
 *
 * Arguments:
 * * new_on_state - new state
 */
/obj/machinery/shower/proc/update_actually_on(new_on_state)
	if(new_on_state == actually_on)
		return FALSE

	// Check if we have enough reagents to actually turn on.
	if(new_on_state && reagents.total_volume < SHOWER_SPRAY_VOLUME)
		return FALSE

	actually_on = new_on_state

	update_appearance()
	handle_mist()
	if(new_on_state)
		begin_processing()
		soundloop.start()
		COOLDOWN_START(src, wash_cooldown, SHOWER_TIMED_LENGTH)
	else
		soundloop.stop()
		var/turf/simulated/tile = loc
		if(istype(tile) && tile.density)
			tile.MakeSlippery(TURF_WET_WATER, min_wet_time = 5 SECONDS, wet_time_to_add = 1 SECONDS)
		for(var/mob/living/carbon/showerer in loc)
			showerer.remove_status_effect(/datum/status_effect/washing_regen)
	return TRUE

/obj/machinery/shower/process(seconds_per_tick)
	// the TIMED mode cutoff feature. User has to manually reactivate.
	if(intended_on && mode == SHOWER_MODE_TIMED && COOLDOWN_FINISHED(src, wash_cooldown))
		// the TIMED mode cutoff feature. User has to manually reactivate.
		intended_on = FALSE

	// Out of water.
	if(actually_on && reagents.total_volume < SHOWER_SPRAY_VOLUME)
		update_actually_on(FALSE)

		// Don't turn back on.
		if(mode != SHOWER_MODE_FOREVER)
			intended_on = FALSE
	else
		// Cycle: update_actually_on() will only change state if appropriate.
		update_actually_on(intended_on)

	// Reclaim water
	if(!actually_on)
		if(has_water_reclaimer && reagents.total_volume < reagents.maximum_volume)
			reagents.add_reagent(reagent_id, refill_rate * seconds_per_tick)
			return 0

		// FOREVER mode stays processing so it can cycle back on.
		return mode == SHOWER_MODE_FOREVER ? 0 : PROCESS_KILL
	// Assemble cleaning flags
	var/purity_volume = reagents.total_volume * 0.70 	// need 70% of total reagents
	var/datum/reagent/water/clean_shower = reagents.has_reagent(/datum/reagent/water, amount=purity_volume)

	// radiation my beloved
	var/rad_purity_volume = reagents.total_volume * 0.20 // need 20% of total reagents
	var/radium_volume = reagents.get_reagent_amount(/datum/reagent/radium)
	var/uranium_volume = reagents.get_reagent_amount(/datum/reagent/uranium)
	var/polonium_volume = reagents.get_reagent_amount(/datum/reagent/polonium) * 3 // highly radioactive
	var/total_radiation_volume = (radium_volume + uranium_volume + polonium_volume)
	var/radioactive_shower = total_radiation_volume >= rad_purity_volume

	var/wash_flags = NONE
	if(clean_shower)
		wash_flags |= CLEAN_WASH
	if(!radioactive_shower)
		// note it is possible to have a clean_shower that is radioactive (+70% water mixed with +20% radiation)
		wash_flags |= CLEAN_RAD

	// Wash up.
	loc.wash_tg(wash_flags, TRUE)
	expose_to_reagents(loc)
	for(var/atom/movable/movable_content as anything in loc)
		expose_to_reagents(movable_content) // Wash the items on the turf (=expose them to the shower reagent)
	reagents.remove_all(SHOWER_SPRAY_VOLUME)

/obj/machinery/shower/proc/check_heat(mob/M)
	if(current_temperature == SHOWER_NORMAL)
		return
	if(iscarbon(M))
		var/mob/living/carbon/C = M

		if(current_temperature == SHOWER_FREEZING)
			to_chat(C, span_warning("Вода ледяная!"))

		else if(current_temperature == SHOWER_BOILING)
			C.adjustFireLoss(5)
			to_chat(C, span_danger("Вода обжигает!"))

#undef SHOWER_FREEZING
#undef SHOWER_FREEZING_TEMP
#undef SHOWER_NORMAL
#undef SHOWER_NORMAL_TEMP
#undef SHOWER_BOILING
#undef SHOWER_BOILING_TEMP
#undef SHOWER_SPRAY_VOLUME
#undef SHOWER_EXPOSURE_MULTIPLIER
#undef SHOWER_TIMED_LENGTH
#undef SHOWER_MODE_UNTIL_EMPTY
#undef SHOWER_MODE_TIMED
#undef SHOWER_MODE_FOREVER
#undef SHOWER_MODE_COUNT


/obj/item/bikehorn/rubberducky
	name = "rubber ducky"
	gender = FEMALE
	desc = "С резиновой уточкой даже станционный душ превращается в праздник."	//thanks doohl
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "rubberducky"
	item_state = "rubberducky"
	honk_sounds = list('sound/items/squeaktoy.ogg' = 1)
	attack_verb = list("квакнул", "пискнул")

/// A renamed instance without explicit declensions must use its current name instead of cached type names.
/obj/item/bikehorn/rubberducky/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/item/bikehorn/rubberducky/get_ru_names()
	return alist(
		NOMINATIVE = "резиновая уточка",
		GENITIVE = "резиновой уточки",
		DATIVE = "резиновой уточке",
		ACCUSATIVE = "резиновую уточку",
		INSTRUMENTAL = "резиновой уточкой",
		PREPOSITIONAL = "резиновой уточке",
	)

/obj/item/bikehorn/rubberducky/captain
	name = "уточка-капитан"
	desc = "Капитан всех уточек на этой станции. Крайне важная и престижная уточка. Выпущены в ограниченных экземплярах и только для капитанов. Ценная находка для коллекционеров."
	icon_state = "captain_rubberducky"
	item_state = "captain_rubberducky"

/obj/item/bikehorn/rubberducky/captain/get_ru_names()
	return alist(
		NOMINATIVE = "уточка-капитан",
		GENITIVE = "уточки-капитана",
		DATIVE = "уточке-капитану",
		ACCUSATIVE = "уточку-капитана",
		INSTRUMENTAL = "уточкой-капитаном",
		PREPOSITIONAL = "уточке-капитане",
	)

/obj/structure/sink
	name = "sink"
	gender = FEMALE
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "sink"
	desc = "Раковина, в которой можно вымыть руки и умыться."
	anchored = TRUE
	layer = ABOVE_WINDOW_LAYER
	var/busy = 0	//Something's being washed at the moment
	var/can_move = 1	//if the sink can be disconnected and moved
	var/can_rotate = 1	//if the sink can be rotated to face alternate directions
	///Capacity of this sink
	var/capacity = 100
	///What kind of reagent is produced by this sink by default? (We now have actual plumbing, Arcane, August 2020)
	var/dispensedreagent = /datum/reagent/water
	///Does the sink have a water recycler to recollect its water supply?
	var/has_water_reclaimer = TRUE
	///Units of water to reclaim per second
	var/reclaim_rate = 0.5

/obj/structure/sink/get_ru_names()
	return alist(
		NOMINATIVE = "раковина",
		GENITIVE = "раковины",
		DATIVE = "раковине",
		ACCUSATIVE = "раковину",
		INSTRUMENTAL = "раковиной",
		PREPOSITIONAL = "раковине",
	)

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/sink, (SHIFTING_SINK), (SHIFTING_SINK))

/obj/structure/sink/Initialize(mapload)
	. = ..()
	create_reagents(capacity)
	if(has_water_reclaimer)
		reagents.add_reagent(dispensedreagent, capacity)
	register_context()

/obj/structure/sink/examine(mob/user)
	. = ..()
	if(has_water_reclaimer)
		. += span_notice("Внутри установлен регенератор воды. Его можно поддеть и вынуть.")
	. += span_notice("Запас жидкости: [reagents.total_volume] из [reagents.maximum_volume] ед.")

/obj/structure/sink/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	. = NONE
	if(isnull(held_item))
		context[SCREENTIP_CONTEXT_LMB] = "Помыть руки"
		return CONTEXTUAL_SCREENTIP_SET

	if(is_reagent_container(held_item) && held_item.is_refillable() && !held_item.reagents.holder_full())
		context[SCREENTIP_CONTEXT_LMB] = "Наполнить ёмкость"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/mop) || astype(held_item, /obj/item/rag)?.blood_level == 0)
		context[SCREENTIP_CONTEXT_LMB] = "Намочить швабру"
		return CONTEXTUAL_SCREENTIP_SET

	if(!user.a_intent != INTENT_HARM || (held_item.item_flags & NOBLUDGEON))
		context[SCREENTIP_CONTEXT_LMB] = "Вымыть предмет"
		return CONTEXTUAL_SCREENTIP_SET

/obj/structure/sink/attack_hand(mob/user)
	if(!user || !istype(user))
		return
	if(!iscarbon(user))
		return
	if(!Adjacent(user))
		return
	if(!anchored)
		to_chat(user, span_warning("Сначала закрепите и подключите раковину гаечным ключом."))
		return
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/organ/external/temp = H.bodyparts_by_name[BODY_ZONE_PRECISE_R_HAND]
		if(user.hand)
			temp = H.bodyparts_by_name[BODY_ZONE_PRECISE_L_HAND]
		if(temp && !temp.is_usable())
			to_chat(user, span_notice("Вы пытаетесь пошевелить рукой, но она вас не слушается!"))
			return

	if(busy)
		to_chat(user, span_notice("Здесь уже кто-то моется."))
		return
	var/washing_face = FALSE
	if(user.zone_selected in list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH))
		washing_face = TRUE
	user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] мыть [washing_face ? "своё лицо" : "свои руки"]..."), \
						span_notice("Вы начинаете мыть [washing_face ? "своё лицо" : "свои руки"]..."))
	busy = TRUE

	if(!do_after(user, 4 SECONDS, src))
		busy = FALSE
		return

	add_fingerprint(user)

	busy = FALSE

	reagents.reaction(user, REAGENT_TOUCH, 5 / max(reagents.total_volume, 5))
	reagents.remove_all(5)
	START_PROCESSING(SSobj, src)

	user.visible_message(span_notice("[user] помыл[GEND_A_O_I(user)] [washing_face ? "своё лицо" : "свои руки"], используя [declent_ru(ACCUSATIVE)]."), \
						span_notice("Вы помыли [washing_face ? "своё лицо" : "свои руки"], используя [declent_ru(ACCUSATIVE)]."))

	if(SEND_SIGNAL(user, COMSIG_SINK_ACT) & COMSIG_SINK_ACT_SUCCESS) // special sink acts
		return

	if(washing_face)
		SEND_SIGNAL(user, COMSIG_COMPONENT_CLEAN_FACE_ACT, CLEAN_WASH)
	else if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		if(!human_user.wash_hands(CLEAN_WASH))
			to_chat(user, span_warning("У вас чем-то закрыты руки!"))
			return
	else
		user.wash_tg(CLEAN_WASH)

/obj/structure/sink/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	add_fingerprint(user)

	if(!anchored)
		to_chat(user, span_warning("Сначала закрепите и подключите раковину гаечным ключом."))
		return ATTACK_CHAIN_PROCEED

	if(busy)
		to_chat(user, span_warning("Здесь уже кто-то моется."))
		return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/toy/waterballoon))
		var/obj/item/toy/waterballoon/balloon = I
		if(balloon.reagents.total_volume < 10)
			balloon.reagents.add_reagent(/datum/reagent/water, min(10 - balloon.reagents.total_volume, 10))
			to_chat(user, span_notice("Вы наполняете шарик из [src.declent_ru(GENITIVE)]."))
			balloon.desc = "Полупрозрачный воздушный шарик, внутри которого плещется какая-то жидкость."
			balloon.update_icon(UPDATE_ICON_STATE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(is_reagent_container(I))
		var/obj/item/reagent_containers/container = I
		if(!reagents.total_volume)
			to_chat(user, span_notice("В раковине нет воды."))
			return ATTACK_CHAIN_PROCEED
		if(container.is_refillable())
			if(!container.reagents.holder_full())
				reagents.trans_to(container, container.amount_per_transfer_from_this)
				START_PROCESSING(SSobj, src)
				to_chat(user, span_notice("Вы наполняете [container.declent_ru(ACCUSATIVE)] из [declent_ru(GENITIVE)]."))
				return ATTACK_CHAIN_PROCEED_SUCCESS
			to_chat(user, span_notice("В ёмкости больше нет места."))
			return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/mop) || astype(I, /obj/item/rag)?.blood_level == 0)
		if(!reagents.total_volume)
			to_chat(user, span_notice("В раковине нет воды."))
			return ATTACK_CHAIN_PROCEED
		reagents.trans_to(I, 5)
		START_PROCESSING(SSobj, src)
		to_chat(user, span_notice("Вы смачиваете [I.declent_ru(ACCUSATIVE)] в воде."))
		playsound(loc, 'sound/effects/slosh.ogg', 25, TRUE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	. = ATTACK_CHAIN_PROCEED_SUCCESS
	busy = TRUE

	if(!do_after(user, 4 SECONDS, target = src))
		busy = FALSE
		return ATTACK_CHAIN_BLOCKED_ALL

	var/wateract = I.wash_tg(CLEAN_WASH)
	busy = FALSE
	reagents.reaction(I, REAGENT_TOUCH, 5 / max(reagents.total_volume, 5))
	reagents.remove_all(5)
	START_PROCESSING(SSobj, src)
	if(wateract)
		I.water_act(20, COLD_WATER_TEMPERATURE, src)

/obj/structure/sink/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	var/choices = list()
	if(anchored)
		choices += WASH_CHOICE
		if(can_move)
			choices += DISCONNECT_CHOICE
	else
		choices += CONNECT_CHOICE
		if(can_rotate)
			choices += ROTATE_CHOICE

	var/response = tgui_input_list(user, "Что вы хотите сделать?", "[declent_ru(NOMINATIVE)]", choices)
	if(!Adjacent(user) || !response)	//moved away or cancelled
		return
	switch(response)
		if(WASH_CHOICE)
			busy = 1
			var/wateract = 0
			wateract = (I.wash_tg(CLEAN_WASH))
			busy = 0
			if(wateract)
				I.water_act(20, COLD_WATER_TEMPERATURE, src)
		if(DISCONNECT_CHOICE)
			user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] отсоединять [declent_ru(ACCUSATIVE)]."), span_notice("Вы начинаете отсоединять [declent_ru(ACCUSATIVE)]..."))
			if(I.use_tool(src, user, 40, volume = I.tool_volume))
				if(!loc || !anchored)
					return
				user.visible_message(span_notice("[user] отсоединя[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."), span_notice("Вы отсоединяете [declent_ru(ACCUSATIVE)]."))
				set_anchored(FALSE)
		if(CONNECT_CHOICE)
			user.visible_message(span_notice("[user] начина[PLUR_ET_YUT(user)] подключать [declent_ru(ACCUSATIVE)]."), span_notice("Вы начинаете подключать [declent_ru(ACCUSATIVE)]..."))
			if(I.use_tool(src, user, 40, volume = I.tool_volume))
				if(!loc || anchored)
					return
				user.visible_message(span_notice("[user] подключа[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."), span_notice("Вы подключаете [declent_ru(ACCUSATIVE)]."))
				set_anchored(TRUE)
		if(ROTATE_CHOICE)
			var/list/dir_choices = list("Север" = NORTH, "Восток" = EAST, "Юг" = SOUTH, "Запад" = WEST)
			var/selected = tgui_input_list(user, "Выберите направление соединения.", "Направление соединения", dir_choices)
			dir = dir_choices[selected]
	update_icon(UPDATE_ICON_STATE)

/obj/structure/sink/update_icon_state()
	if(!can_move)
		return

	if(!can_rotate)
		return

	if(!anchored)
		pixel_x = 0
		pixel_y = 0
		layer = initial(layer)
		return

	if(dir == NORTH || dir == SOUTH)
		pixel_x = 0
		pixel_y = (dir == NORTH) ? SHIFTING_SINK : -SHIFTING_SINK
		layer = (dir == NORTH) ? initial(layer) : FLY_LAYER
	else
		pixel_x = (dir == EAST) ? SHIFTING_SINK : -SHIFTING_SINK
		pixel_y = 0
		layer = initial(layer)

/obj/structure/sink/process(seconds_per_tick)
	// Water reclamation complete?
	if(!has_water_reclaimer || reagents.holder_full())
		return PROCESS_KILL

	reagents.add_reagent(dispensedreagent, reclaim_rate * seconds_per_tick)

/obj/structure/sink/kitchen
	name = "kitchen sink"
	icon_state = "sink_alt"

/obj/structure/sink/kitchen/get_ru_names()
	return alist(
		NOMINATIVE = "кухонная мойка",
		GENITIVE = "кухонной мойки",
		DATIVE = "кухонной мойке",
		ACCUSATIVE = "кухонную мойку",
		INSTRUMENTAL = "кухонной мойкой",
		PREPOSITIONAL = "кухонной мойке",
	)

/obj/structure/sink/kitchen/update_icon_state()
	. = ..()
	if(dir == NORTH || dir == SOUTH)
		pixel_y = (dir == NORTH) ? SHIFTING_SINK_KITCHEN : -SHIFTING_SINK_KITCHEN
	else
		pixel_x = (dir == EAST) ? SHIFTING_SINK_KITCHEN : -SHIFTING_SINK_KITCHEN

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/sink/kitchen, (SHIFTING_SINK_KITCHEN), (SHIFTING_SINK_KITCHEN))

/obj/structure/sink/puddle	//splishy splashy ^_^
	name = "puddle"
	gender = MALE
	desc = "Неглубокий водоём с мутноватой водой. Идеален для мытья рук, полива грядок и философских размышлений о том, кто в нём купался до вас."
	icon_state = "puddle"
	can_move = 0
	can_rotate = 0
	resistance_flags = UNACIDABLE
	has_water_reclaimer = FALSE

/obj/structure/sink/puddle/get_ru_names()
	return alist(
		NOMINATIVE = "пруд",
		GENITIVE = "пруда",
		DATIVE = "пруду",
		ACCUSATIVE = "пруд",
		INSTRUMENTAL = "прудом",
		PREPOSITIONAL = "пруде",
	)

/obj/structure/sink/puddle/Initialize(mapload)
	. = ..()
	if(!has_water_reclaimer)
		reagents.add_reagent(dispensedreagent, capacity)
	var/static/list/loc_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/structure/sink/puddle/attack_hand(mob/user)
	flick("puddle-splash", src)
	return ..()

/obj/structure/sink/puddle/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/shovel))
		user.visible_message(
			span_notice("[user] начина[PLUR_ET_YUT(user)] закапывать [declent_ru(ACCUSATIVE)] при помощи [I.declent_ru(GENITIVE)]."),
			span_notice("Вы начинаете закапывать [declent_ru(ACCUSATIVE)]..."),
		)
		I.play_tool_sound(src, 100)
		flick("puddle-splash", src)
		if(!do_after(user, 5 SECONDS, src, category = DA_CAT_TOOL))
			return ATTACK_CHAIN_PROCEED
		I.play_tool_sound(src, 100)
		user.visible_message(
			span_notice("[user] закопал[GEND_A_O_I(user)] [declent_ru(ACCUSATIVE)] при помощи [I.declent_ru(GENITIVE)]."),
			span_notice("Вы закопали [declent_ru(ACCUSATIVE)]."),
		)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/sink/puddle/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	wash_atom(arrived)

/obj/structure/sink/puddle/proc/wash_atom(atom/target)
	if(isitem(target))
		var/obj/item/item = target
		item.extinguish()

	if(isliving(target))
		var/mob/living/l_target = target
		l_target.ExtinguishMob()
		l_target.adjust_fire_stacks(-20)
		to_chat(l_target, span_warning("Вы насквозь промокли!"))

	target.wash_tg(CLEAN_WASH)

//////////////////////////////////
//		Bathroom Fixture Items	//
//////////////////////////////////

/obj/item/mounted/shower
	name = "shower fixture"
	gender = FEMALE
	desc = "Душевая лейка с самоклеящимся креплением. Просто прислоните её к стене. Сантехник не понадобится!"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "shower"
	item_state = "buildpipe"

/obj/item/mounted/shower/get_ru_names()
	return alist(
		NOMINATIVE = "душевая лейка",
		GENITIVE = "душевой лейки",
		DATIVE = "душевой лейке",
		ACCUSATIVE = "душевую лейку",
		INSTRUMENTAL = "душевой лейкой",
		PREPOSITIONAL = "душевой лейке",
	)

/obj/item/mounted/shower/do_build(turf/on_wall, mob/user)
	var/obj/machinery/shower/shower = new(get_turf(user), get_dir(user, on_wall))
	transfer_fingerprints_to(shower)
	qdel(src)

/obj/item/bathroom_parts
	name = "toilet in a box"
	gender = MALE
	desc = "Всё для сборки унитаза в одной коробке прямиком из Космической Швеции. Название модели невозможно выговорить."
	icon = 'icons/obj/storage/boxes.dmi'
	icon_state = "largebox"
	w_class = WEIGHT_CLASS_BULKY
	var/result = /obj/structure/toilet
	var/result_name = "унитаз"

/obj/item/bathroom_parts/get_ru_names()
	return alist(
		NOMINATIVE = "набор для сборки унитаза",
		GENITIVE = "набора для сборки унитаза",
		DATIVE = "набору для сборки унитаза",
		ACCUSATIVE = "набор для сборки унитаза",
		INSTRUMENTAL = "набором для сборки унитаза",
		PREPOSITIONAL = "наборе для сборки унитаза",
	)

/obj/item/bathroom_parts/urinal
	name = "urinal in a box"
	result = /obj/structure/urinal
	result_name = "писсуар"

/obj/item/bathroom_parts/urinal/get_ru_names()
	return alist(
		NOMINATIVE = "набор для сборки писсуара",
		GENITIVE = "набора для сборки писсуара",
		DATIVE = "набору для сборки писсуара",
		ACCUSATIVE = "набор для сборки писсуара",
		INSTRUMENTAL = "набором для сборки писсуара",
		PREPOSITIONAL = "наборе для сборки писсуара",
	)

/obj/item/bathroom_parts/sink
	name = "sink in a box"
	result = /obj/structure/sink
	result_name = "раковина"

/obj/item/bathroom_parts/sink/get_ru_names()
	return alist(
		NOMINATIVE = "набор для сборки раковины",
		GENITIVE = "набора для сборки раковины",
		DATIVE = "набору для сборки раковины",
		ACCUSATIVE = "набор для сборки раковины",
		INSTRUMENTAL = "набором для сборки раковины",
		PREPOSITIONAL = "наборе для сборки раковины",
	)

/obj/item/bathroom_parts/Initialize(mapload)
	. = ..()
	desc = "[DECLENT_RU_CAP(src, NOMINATIVE)] прямиком из Космической Швеции. Название модели [pick("невозможно выговорить", "пестрит диакритическими знаками", "похоже на набор букв", "на удивление легко произнести")]."

/obj/item/bathroom_parts/attack_self(mob/user)
	var/turf/T = get_turf(user)
	if(!T)
		to_chat(user, span_warning("Здесь ничего не собрать!"))
		return
	if(result in T.contents)
		to_chat(user, span_warning("Здесь уже есть [result_name]."))
		return
	user.visible_message(span_notice("[user] вскрыва[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] и приступа[PLUR_ET_YUT(user)] к сборке."), span_notice("Вы вскрываете [declent_ru(ACCUSATIVE)] и приступаете к сборке."))
	if(do_after(user, 3 SECONDS, user))
		user.visible_message(span_notice("[user] заканчива[PLUR_ET_YUT(user)] сборку. Готово: [result_name]!"), span_notice("Вы заканчиваете сборку. Готово: [result_name]!"))
		var/obj/structure/S = new result(T)
		S.set_anchored(FALSE)
		S.dir = user.dir
		S.update_icon(UPDATE_ICON_STATE)
		user.temporarily_remove_item_from_inventory(src, force = TRUE)
		qdel(src)
		if(prob(50))
			new /obj/item/stack/sheet/cardboard(T)

#undef WASH_CHOICE
#undef STASH_CHOICE
#undef DISCONNECT_CHOICE
#undef CONNECT_CHOICE
#undef ROTATE_CHOICE

#undef SHIFTING_SINK
#undef SHIFTING_SINK_KITCHEN
#undef SHIFTING_SHOWER
#undef SHIFTING_TOILET
