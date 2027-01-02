/// The cooldown between visual alert animations.
#define SNAKE_ALERT_COOLDOWN (10 SECONDS)

/obj/structure/closet/cardboard
	name = "large cardboard box"
	desc = "Просто коробка..."
	gender = FEMALE
	icon = 'icons/obj/cardboard_boxes.dmi'
	icon_state = "cardboard"
	anchorable = FALSE
	resistance_flags = FLAMMABLE
	max_integrity = 70
	integrity_failure = 0
	open_sound = 'sound/machines/cardboard_box.ogg'
	close_sound = 'sound/machines/cardboard_box.ogg'
	close_sound_volume = 35
	material_drop = /obj/item/stack/sheet/cardboard
	no_overlays = TRUE
	/// Current cardboard look provided by spray can painting.
	var/current_decal = ""
	/// How fast a mob can move inside this box.
	var/move_speed_multiplier = 1
	/// The cooldown timestamp used for alert animations.
	COOLDOWN_DECLARE(recently_alerted_cd)
	/// The cooldown timestamp used for movement.
	COOLDOWN_DECLARE(recently_moved_cd)

/obj/structure/closet/cardboard/get_ru_names()
	if(initial(name) != /obj/structure/closet/cardboard::name)
		return alist()
	return alist(
		NOMINATIVE = "большая картонная коробка",
		GENITIVE = "большой картонной коробки",
		DATIVE = "большой картонной коробке",
		ACCUSATIVE = "большую картонную коробку",
		INSTRUMENTAL = "большой картонной коробкой",
		PREPOSITIONAL = "большой картонной коробке",
	)

/obj/structure/closet/cardboard/relaymove(mob/living/user, direction)
	if(!COOLDOWN_FINISHED(src, recently_moved_cd) || !istype(user) || opened || user.incapacitated || !isturf(loc) || no_gravity() || !relaymove_multiz_check(direction))
		return

	var/turf/cur_pos = get_turf(src)
	var/turf/next_step = get_step(src, direction)
	if(!next_step)
		return

	// By default, while inside a box, we move at walk speed
	var/delay = CONFIG_GET(number/movedelay/walk_delay)
	// Also species speed mod is considered
	if(user.dna?.species.speed_mod)
		delay += user.dna.species.speed_mod
	// And finally the multipler of the box is applied
	delay *= move_speed_multiplier

	. = Move(next_step, direction)
	if(. && ISDIAGONALDIR(direction))
		delay *= sqrt(2)

	if(.)
		on_move(cur_pos, next_step, direction)

	set_glide_size(DELAY_TO_GLIDE_SIZE(delay))
	COOLDOWN_START(src, recently_moved_cd, delay)

/obj/structure/closet/cardboard/attackby(obj/item/item, mob/user, params)
	if(issoap(item))
		balloon_alert(user, "очистка...")
		user.visible_message(
			"[user.declent_ru(NOMINATIVE)] начина[PLUR_ET_YUT(user)] стирать рисунки с [declent_ru(GENITIVE)].",
			ignored_mobs = user
		)
		if(!do_after(user, 3 SECONDS, src))
			return ATTACK_CHAIN_BLOCKED_ALL

		color = null
		return ATTACK_CHAIN_BLOCKED_ALL

	if(!iscrayon(item))
		return ..()

	var/obj/item/toy/crayon/crayon = item
	balloon_alert(user, "покраска...")
	user.visible_message(
		span_notice("[user.declent_ru(NOMINATIVE)] начина[PLUR_ET_YUT(user)] красить [declent_ru(ACCUSATIVE)]."),
		ignored_mobs = user
	)
	if(!do_after(user, 3 SECONDS, src))
		return ATTACK_CHAIN_BLOCKED_ALL

	color = crayon.colour
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/structure/closet/cardboard/proc/relaymove_multiz_check(direction)
	return direction != UP && direction != DOWN

/obj/structure/closet/cardboard/proc/on_move(turf/old_loc, turf/new_loc, direction)
	return

/obj/structure/closet/cardboard/open(mob/living/user, force = FALSE)
	if(opened || !can_open())
		return FALSE

	if(!COOLDOWN_FINISHED(src, recently_alerted_cd))
		return ..()

	var/list/viewing_clients = list()
	var/list/mobs_in_contents = list()
	for(var/mob/living/SNAKE in contents)
		if(SNAKE.client)
			viewing_clients += SNAKE.client
			mobs_in_contents += SNAKE

	if(!length(viewing_clients))
		return ..()

	var/list/all_viewers = viewers(src)
	var/list/conscious_viewers = list()
	for(var/mob/viewer as anything in all_viewers)
		if(viewer.client)
			viewing_clients += viewer.client
		if(!viewer.stat)
			conscious_viewers += viewer

	if(!length(conscious_viewers))
		return ..()

	COOLDOWN_START(src, recently_alerted_cd, SNAKE_ALERT_COOLDOWN)
	var/list/no_visual_alerts = (all_viewers - conscious_viewers) + mobs_in_contents
	for(var/mob/viewer as anything in (all_viewers + mobs_in_contents))
		viewer.playsound_local(viewer, 'sound/machines/chime.ogg', 25, FALSE)
		if(!(viewer in no_visual_alerts))
			do_alert_animation(viewer, viewing_clients)

	return ..()

/obj/structure/closet/cardboard/welder_act(mob/living/user, obj/item/I)
	return

/obj/structure/closet/cardboard/wirecutter_act(mob/living/user, obj/item/I)
	if(!opened)
		return FALSE
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return .
	new /obj/item/stack/sheet/cardboard(loc, 4)
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] разреза[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)] при помощи [I.declent_ru(GENITIVE)]."),
		span_notice("Вы разрезаете [declent_ru(ACCUSATIVE)]."),
		span_italics("Слышно, как режут картон."),
	)
	qdel(src)

/obj/structure/closet/cardboard/attackby(obj/item/I, mob/user, params)
	if(!opened || !istype(I, /obj/item/toy/crayon/spraycan))
		return ..()

	. = ATTACK_CHAIN_PROCEED
	add_fingerprint(user)
	var/obj/item/toy/crayon/spraycan/can = I
	if(can.capped)
		to_chat(user, span_warning("Сначала снимите колпачок с баллончика."))
		return .

	var/static/list/decal_collection = list(
		"Атмосферный отдел" = "atmospherics", "Бармен" = "bartender", "Парикмахер" = "barber",
		"Офицер \"Синий Щит\"" = "blueshield", "Бриг-медик" = "brig_physician", "Капитан" = "captain",
		"Снабжение" = "cargo", "Главный инженер" = "chief_engineer", "Священник" = "chaplain",
		"Повар" = "chef", "Химик" = "chemist", "Гражданский" = "civilian",
		"Клоун" = "clown", "Главный врач" = "cmo", "Патологоанатом" = "coroner",
		"Детектив" = "detective", "Инженерный отдел" = "engineering", "Генетика" = "genetics",
		"Глава персонала" = "hop", "Глава Службы Безопасности" = "hos", "Гидропоника" = "hydroponics",
		"Адвокат" = "lawyer", "Уборщик" = "janitor", "Магистрат" = "magistrate",
		"Механик" = "mechanic", "Медицинский отдел" = "medical", "Мим" = "mime",
		"Шахтёры" = "mining", "Представитель \"Нанотрейзен\"" = "nt_representative", "Парамедик" = "paramedic",
		"Пилот СБ" = "pod_pilot", "Заключённый" = "prisoner", "Научный руководитель" = "research_director",
		"Служба безопасности" = "security", "Синдикат" = "syndicate", "Психиатр" = "therapist",
		"Вирусология" = "virology", "Смотритель" = "warden", "Ксенобиология" = "xenobiology",
	)
	var/new_decal = tgui_input_list(user, "Выберите рисунок", "Раскрасить коробку", decal_collection)
	if(!new_decal)
		return .
	if(user.incapacitated)
		to_chat(user, span_warning("Сейчас Вы не в состоянии это сделать."))
		return .
	if(can != user.get_active_hand())
		to_chat(user, span_warning("Возьмите [can.declent_ru(ACCUSATIVE)] в активную руку."))
		return .
	if(!Adjacent(user))
		to_chat(user, span_warning("Вы слишком далеко от [declent_ru(GENITIVE)]."))
		return .
	new_decal = decal_collection[new_decal]
	if(new_decal == current_decal)
		to_chat(user, span_warning("На коробку уже нанесён этот рисунок."))
		return .

	. = ATTACK_CHAIN_PROCEED_SUCCESS
	current_decal = new_decal
	update_icon()

/obj/structure/closet/cardboard/update_icon_state() //Not deriving, because of different logic.
	if(!opened)
		if(current_decal)
			icon_state = "cardboard_[current_decal]"
		else
			icon_state = "cardboard"
	else
		if(current_decal)
			icon_state = "cardboard_open_[current_decal]"
		else
			icon_state = "cardboard_open"

/obj/structure/closet/cardboard/update_overlays()
	. = list()

/proc/do_alert_animation(atom/source, list/passed_clients)
	if(!passed_clients)
		passed_clients = list()
		for(var/mob/viewer as anything in viewers(source))
			if(viewer.client)
				passed_clients += viewer.client
	var/image/image = image('icons/obj/cardboard_boxes.dmi', source, "cardboard_special", source.layer + 0.01)
	SET_PLANE_EXPLICIT(image, ABOVE_LIGHTING_PLANE, source)
	image.alpha = 0
	flick_overlay(image, passed_clients, 1.5 SECONDS)
	animate(image, pixel_z = 32, alpha = 255, time = 0.5 SECONDS, easing = ELASTIC_EASING)
	animate(alpha = 0, time = 0.3 SECONDS)

/obj/structure/closet/cardboard/take_damage(damage_amount, damage_type = BRUTE, damage_flag = "", sound_effect = TRUE, attack_dir, armour_penetration = 0)
	. = ..()
	if(damage_flag == MELEE)
		return
	var/list/humans = list()
	for(var/mob/living/carbon/human/human in contents)
		if(istype(human))
			humans += human
	if(length(humans) <= 0)
		return
	var/mob/living/carbon/human/target = pick(humans)
	var/armor = target.run_armor_check(BODY_ZONE_CHEST, damage_flag, armour_penetration)
	target.apply_damage(damage_amount, damage_type, BODY_ZONE_CHEST, armor)

#undef SNAKE_ALERT_COOLDOWN

/obj/structure/closet/cardboard/agent/nullspace
	name = "блюспейс коробка"
	desc = "Коробка пропитанная силой блюспейса, созданная лучшими учёными с планеты клоунов."
	default_alpha = LIGHTING_PLANE_ALPHA_VISIBLE

/obj/structure/closet/cardboard/agent/nullspace/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс коробка",
		GENITIVE = "блюспейс коробки",
		DATIVE = "блюспейс коробке",
		ACCUSATIVE = "блюспейс коробку",
		INSTRUMENTAL = "блюспейс коробкой",
		PREPOSITIONAL = "блюспейс коробке",
	)

/obj/structure/closet/cardboard/agent/nullspace/go_invisible()
	return

/obj/structure/closet/cardboard/agent/nullspace/proc/change_colour()
	color = RANDOM_COLOUR

/obj/structure/closet/cardboard/agent/nullspace/relaymove_multiz_check(direction)
	return TRUE

/obj/structure/closet/cardboard/agent/nullspace/on_move(turf/old_loc, turf/new_loc, direction)
	if(direction != UP && direction != DOWN)
		return

	playsound(old_loc, 'sound/magic/blink.ogg', 50)
	old_loc.visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] [direction == UP ? "улета[PLUR_ET_YUT(src)] ввысь, сквозь потолок" : "провалива[PLUR_ET_YUT(src)]ся сквозь пол"]!"))
	do_sparks(rand(2, 5), TRUE, old_loc)
	playsound(new_loc, 'sound/magic/blink.ogg', 50)
	new_loc.visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] [direction == UP ? "появля[PLUR_ET_YUT(src)]ся из под пола" : "пада[PLUR_ET_YUT(src)] сквозь потолок"]!"))
	do_sparks(rand(2, 5), TRUE, new_loc)
	change_colour()

/obj/structure/closet/cardboard/agent/nullspace/create_fake_box()
	return
