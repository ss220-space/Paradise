//! A system to manage and display alerts on screen without needing you to do it yourself

/**
 * Proc to create or update an alert. Returns the alert.
 * Each mob may only have one alert per category.
 *
 * Arguments:
 * * `category` - a text string corresponding to what type of alert it is
 * * `type` - a type path of the actual alert type to throw
 * * `severity` - is an optional number that will be placed at the end of the icon_state for this alert
 *   For example, high pressure's icon_state is "highpressure" and can be serverity 1 or 2 to get "highpressure1" or "highpressure2"
 * * `atom/new_master` - optional argument. Sets the alert's icon state to "template" in the ui_style icons with the master as an overlay. Clicks are forwarded to master
 * * `no_anim` - whether the alert should play a small sliding animation when created on the player's screen
 * * `icon_override` - makes it so the alert is not replaced until cleared by a clear_alert with clear_override, and it's used for hallucinations.
 * * `list/alert_args` - a list of arguments to pass to the alert when creating it
 */
/mob/proc/throw_alert(category, type, severity, atom/new_master, override = FALSE, timeout_override, no_anim = FALSE, icon_override, list/alert_args)
	if(!category || QDELETED(src))
		return

	var/datum/weakref/master_ref
	if(isatom(new_master))
		master_ref = WEAKREF(new_master)

	var/atom/movable/screen/alert/alert = LAZYACCESS(alerts, category)
	if(alert)
		if(alert.override_alerts)
			return alert

		if(master_ref && alert.master_ref && master_ref != alert.master_ref)
			var/datum/current_master = alert.master_ref.resolve()
			WARNING("[src] threw alert [category] with new_master [new_master] while already having that alert with master [current_master]")
			clear_alert(category)
			return .()

		else if(alert.type != type)
			clear_alert(category)
			return .()

		else if(!severity || severity == alert.severity)
			if(!alert.timeout)
				// No need to update existing alert
				return alert
			// Reset timeout of existing alert
			var/timeout = timeout_override || initial(alert.timeout)
			addtimer(CALLBACK(src, PROC_REF(alert_timeout), alert, category), timeout)
			alert.timeout = world.time + timeout - world.tick_lag
			return alert

	else
		if(alert_args)
			alert_args.Insert(1, null) // So it's still created in nullspace.
			alert = new type(arglist(alert_args))
		else
			alert = new type()
		alert.override_alerts = override
		if(override)
			alert.timeout = null

	alert.owner = src

	if(icon_override)
		alert.icon = icon_override

	if(new_master)
		alert.master_ref = master_ref
		alert.RegisterSignal(new_master, COMSIG_ATOM_UPDATE_APPEARANCE, TYPE_PROC_REF(/atom/movable/screen/alert, on_master_update_appearance))
		alert.update_appearance()
	else if(severity)
		alert.icon_state = "[initial(alert.icon_state)][severity]"
		alert.severity = severity

	LAZYSET(alerts, category, alert) // This also creates the list if it doesn't exist
	if(client && hud_used)
		hud_used.reorganize_alerts()

	if(!no_anim)
		alert.transform = matrix(32, 0, MATRIX_TRANSLATE)
		animate(alert, transform = matrix(), time = 1 SECONDS, easing = ELASTIC_EASING)

	if(timeout_override)
		alert.timeout = timeout_override

	if(alert.timeout)
		addtimer(CALLBACK(src, PROC_REF(alert_timeout), alert, category), alert.timeout)
		alert.timeout = world.time + alert.timeout - world.tick_lag

	return alert

/mob/proc/alert_timeout(atom/movable/screen/alert/alert, category)
	var/atom/movable/screen/alert/our_alert = LAZYACCESS(alerts, category)
	if(!alert.timeout || our_alert != alert || world.time < alert.timeout)
		return
	clear_alert(category)

/// Proc to clear an existing alert.
/mob/proc/clear_alert(category, clear_override = FALSE)
	var/atom/movable/screen/alert/alert = LAZYACCESS(alerts, category)
	if(!alert)
		return FALSE
	if(alert.override_alerts && !clear_override)
		return FALSE

	alerts -= category
	if(client && hud_used)
		hud_used.reorganize_alerts()
		client.screen -= alert

		for(var/mob/dead/observer/observe as anything in inventory_observers)
			if(!observe.client)
				observe.handle_when_autoobserve_move()
				LAZYREMOVE(inventory_observers, observe)
				continue
			observe.client.screen -= alert

	qdel(alert)

/// Proc to check for an alert.
/mob/proc/has_alert(category)
	var/atom/movable/screen/alert/alert = LAZYACCESS(alerts, category)
	return !isnull(alert)

/atom/movable/screen/alert
	icon = 'icons/mob/screen_alert.dmi'
	icon_state = "template"
	name = "Alert"
	desc = "Something seems to have gone wrong with this alert, so report this bug please."
	/// Do we glow to represent we do stuff when clicked
	var/clickable_glow = FALSE
	/// If set to a number, this alert will clear itself after that many deciseconds
	var/timeout = 0
	var/severity = 0
	var/alerttooltipstyle = ""
	/// If it is overriding other alerts of the same type
	var/override_alerts = FALSE
	/// Alert owner
	var/mob/owner
	/// Boolean. If TRUE, the Click() proc will attempt to Click() on the master first if there is a master.
	var/click_master = TRUE
	///If set, this overlay will be added to the icon.
	var/overlay_state
	///The file to fetch the overlay from
	var/overlay_icon = 'icons/mob/screen_alert.dmi'

/atom/movable/screen/alert/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	if(clickable_glow)
		add_filter("clickglow", 2, outline_filter(color = COLOR_GOLD, size = 1))
		mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/alert/Destroy()
	severity = 0
	master_ref = null
	owner = null
	screen_loc = ""
	return ..()

/atom/movable/screen/alert/examine(mob/user)
	return list(
		span_boldnotice(name),
		span_notice(desc),
	)

/atom/movable/screen/alert/MouseEntered(location,control,params)
	. = ..()
	if(!QDELETED(src))
		openToolTip(usr, src, params, title = name, content = desc, theme = alerttooltipstyle)

/atom/movable/screen/alert/MouseExited()
	closeToolTip(usr)

/atom/movable/screen/alert/proc/on_master_update_appearance(datum/source)
	SIGNAL_HANDLER
	update_appearance()

/atom/movable/screen/alert/update_overlays()
	. = ..()
	var/atom/our_master = master_ref?.resolve()
	if(istype(our_master) && !QDELETED(our_master))
		. += add_atom_icon(our_master)
	if(overlay_state)
		. += mutable_appearance(overlay_icon, overlay_state)

/// Returns a copy of the appearance of the atom, with its base pixel coordinates. Useful for overlays
/atom/movable/screen/alert/proc/add_atom_icon(atom/atom)
	var/mutable_appearance/atom_appearance = new(atom)
	atom_appearance.appearance_flags = KEEP_TOGETHER
	atom_appearance.layer = FLOAT_LAYER
	atom_appearance.plane = FLOAT_PLANE
	atom_appearance.dir = SOUTH
	atom_appearance.pixel_x = atom.base_pixel_x
	atom_appearance.pixel_y = atom.base_pixel_y
	atom_appearance.pixel_w = atom.base_pixel_w
	atom_appearance.pixel_z = atom.base_pixel_z
	return strip_appearance_underlays(atom_appearance)

/atom/movable/screen/alert/Click(location, control, params)
	SHOULD_CALL_PARENT(TRUE)
	..()

	if(!usr || !GET_CLIENT(usr) || usr != owner)
		return FALSE

	if(HAS_TRAIT(usr, TRAIT_OBSERVING_INVENTORY))
		return FALSE

	var/list/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, SHIFT_CLICK)) // screen objects don't do the normal Click() stuff so we'll cheat
		to_chat(usr, boxed_message(jointext(examine(usr), "\n")))
		return FALSE

	if(!click_master)
		return TRUE

	var/datum/our_master = master_ref?.resolve()
	if(our_master)
		return usr.client.Click(our_master, location, control, params)

	return TRUE

//Gas alerts
/atom/movable/screen/alert/not_enough_oxy
	name = "Удушье (Недостаток  O2)"
	desc = "Вам не хватает кислорода.<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_NOT_ENOUGH_OXYGEN

/atom/movable/screen/alert/too_much_oxy
	name = "Удушье (Избыток O2)"
	desc = "В воздухе слишком много кислорода!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_TOO_MUCH_OXYGEN

/atom/movable/screen/alert/not_enough_nitro
	name = "Удушье (Недостаток N)"
	desc = "Вам не хватает азота.<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_NOT_ENOUGH_NITRO

/atom/movable/screen/alert/too_much_nitro
	name = "Удушье (Избыток N)"
	desc = "Слишком много азота в воздухе!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_TOO_MUCH_NITRO

/atom/movable/screen/alert/not_enough_co2
	name = "Удушье (Недостаток CO2)"
	desc = "Вам не хватает углекислого газа!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_NOT_ENOUGH_CO2

/atom/movable/screen/alert/too_much_co2
	name = "Удушье (Избыток CO2)"
	desc = "Слишком много углекислого газа в воздухе!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_TOO_MUCH_CO2

/atom/movable/screen/alert/not_enough_plas
	name = "Удушье (Недостаток Плазмы)"
	desc = "Вам не хватает плазмы!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_NOT_ENOUGH_PLASMA

/atom/movable/screen/alert/too_much_plas
	name = "Удушье (Плазма)"
	desc = "В воздухе горючая токсичная плазма!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_TOO_MUCH_PLASMA

/atom/movable/screen/alert/not_enough_n2o
	name = "Удушье (Недостаток N2O)"
	desc = "Вам не хватает закиси азота!<br>Найдите пригодный для дыхания воздух, прежде чем потерять сознание!"
	icon_state = ALERT_NOT_ENOUGH_N2O

/atom/movable/screen/alert/too_much_n2o
	name = "Удушье (N2O)"
	desc = "В воздухе закись азота и вы дышите ей! Найдите пригодный для дыхания воздух, прежде чем потерять сознание!<br>В рюкзаке у вас есть баллон и маска."
	icon_state = ALERT_TOO_MUCH_N2O

//End gas alerts

/atom/movable/screen/alert/gross
	name = "Отвратительно"
	desc = "Это было довольно противно..."
	icon_state = "gross"

/atom/movable/screen/alert/verygross
	name = "Сильное отвращение"
	desc = "Мне нехорошо..."
	icon_state = "gross2"

/atom/movable/screen/alert/disgusted
	name = "МЕРЗОСТЬ"
	desc = "АБСОЛЮТНАЯ МЕРЗОСТЬ!"
	icon_state = "gross3"

/atom/movable/screen/alert/hot
	name = "Перегрев"
	desc = "Вам обжигающе жарко! Найдите прохладное место и снимите изолирующую одежду, например, противопожарный костюм."
	icon_state = "hot"

/atom/movable/screen/alert/hot/robot
	desc = "Воздух вокруг вас слишком горячий для гуманоидов.<br>Будьте осторожны и не подвергайте их воздействию окружающей среды."

/atom/movable/screen/alert/cold
	name = "Переохлаждение"
	desc = "Вы ужасно замёрзли! Найдите место потеплее и снимите изолирующую одежду, например, скафандр."
	icon_state = "cold"

/atom/movable/screen/alert/bleeding
	name = "Кровотечение"
	desc = "У вас кровотечение! Проверьте свое тело и побыстрее остановите кровотечение чтобы не умереть."
	icon_state = "bleeding"

/atom/movable/screen/alert/cold/drask
	name = "Холод"
	desc = "Вы вдыхаете переохлаждённый газ! Это ускоряет метаболизм и заживление."

/atom/movable/screen/alert/cold/robot
	desc = "Воздух вокруг вас слишком холодный для гуманоидов.<br>Будьте осторожны и не подвергайте их воздействию окружающей среды."

/atom/movable/screen/alert/lowpressure
	name = "Низкое давление"
	desc = "Воздух вокруг разрежен до опасного уровня! Скафандр защитит."
	icon_state = "lowpressure"

/atom/movable/screen/alert/highpressure
	name = "Высокое давление"
	desc = "Воздух вокруг слишком плотный! Пожарный костюм поможет."
	icon_state = "highpressure"

/atom/movable/screen/alert/lightexposure
	name = "На свету"
	desc = "Вы находитесь на свету."
	icon_state = "lightexposure"

/atom/movable/screen/alert/nolight
	name = "В темноте"
	desc = "Вы в полной темноте."
	icon_state = "nolight"

/atom/movable/screen/alert/blind
	name = "Слепота"
	desc = "Вы ничего не видите! Это может быть вызвано генетическим дефектом, травмой глаза, состоянием без сознания или что-то закрывает ваши глаза."
	icon_state = "blind"

/atom/movable/screen/alert/high
	name = "Под кайфом"
	desc = "Охренеть, вы под кайфом! Только не становитесь зависимым... если уже не стали."
	icon_state = "high"

/atom/movable/screen/alert/drunk
	name = "Опъянение"
	desc = "Алкоголь нарушает вашу речь, моторику и мышление."
	icon_state = "drunk"

/atom/movable/screen/alert/embeddedobject
	name = "Застрявший предмет"
	desc = "В вашем теле застрял инородный предмет, вызывающий кровотечение. Он может выпасть сам, но операция безопаснее.<br>Если рискнёте, кликните на себя в режиме помощи, чтобы вытащить его."
	icon_state = "embeddedobject"
	clickable_glow = TRUE

/atom/movable/screen/alert/embeddedobject/Click(location, control, params)
	. = ..()
	if(!.)
		return

	var/mob/living/carbon/carbon_owner = owner
	return carbon_owner.help_shake_act(carbon_owner)

/atom/movable/screen/alert/asleep
	name = "Сон"
	desc = "Вы уснули. Подождите немного, скоро вы проснётесь.<br>Если, конечно, не умрёте — ведь вы беспомощны."
	icon_state = "asleep"

/atom/movable/screen/alert/negative
	name = "Обратная гравитация"
	desc = "Вас тянет вверх. Хоть падение вниз вам больше не грозит, вы всё ещё можете упасть вверх!"
	icon_state = "negative"

/atom/movable/screen/alert/weightless
	name = "Невесомость"
	desc = "Гравитация перестала влиять на вас, и вы парите в пространстве.<br>Чтобы двигаться, вы можете оттолкнуться от ближайших объектов, кинуть что-то от себя или выстрелить в противоположную сторону.<br>Для комфортного перемещения используйте специальное снаряжение."
	icon_state = "weightless"

/atom/movable/screen/alert/highgravity
	name = "Повышенная гравитация"
	desc = "На вас действует высокая гравитация. Двигаться в таком состоянии непросто."
	icon_state = "paralysis"

/atom/movable/screen/alert/veryhighgravity
	name = "Сокрушительная гравитация"
	desc = "На вас действует невероятно высокая гравитация. Ощущение, будто вас буквально разрывает на части!"
	icon_state = "paralysis"

/atom/movable/screen/alert/fire
	name = "В огне"
	desc = "Вы горите!<br>Падайте, катайтесь или бегите в зону без кислорода, чтобы потушить пламя."
	icon_state = "fire"
	clickable_glow = TRUE

/atom/movable/screen/alert/fire/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/living_owner = owner
	if(!living_owner.can_resist())
		return FALSE

	living_owner.changeNext_move(CLICK_CD_RESIST)
	if(!(living_owner.mobility_flags & MOBILITY_MOVE))
		return FALSE

	return handle_stop_drop_roll(owner)

/atom/movable/screen/alert/fire/proc/handle_stop_drop_roll(mob/living/roller)
	return roller.resist_fire()

/atom/movable/screen/alert/direction_lock
	name = "Блокировка поворота"
	desc = "Вы можете смотреть только в одну сторону, что замедляет движение.<br>Кликните сюда, чтобы разблокировать поворот."
	icon_state = "direction_lock"
	clickable_glow = TRUE

/atom/movable/screen/alert/direction_lock/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/living_owner = owner
	return living_owner.clear_forced_look()

//ALIENS

/atom/movable/screen/alert/alien_plas
	name = "Плазма"
	desc = "В воздухе горючая плазма.<br>Если она воспламенится, вам не поздоровится."
	icon_state = "alien_tox"
	alerttooltipstyle = "alien"

/atom/movable/screen/alert/alien_fire
// This alert is temporarily gonna be thrown for all hot air but one day it will be used for literally being on fire
	name = "Перегрев"
	desc = "Слишком жарко! Бегите в космос или хотя бы подальше от огня.<br>Нахождение на чёрной смоле восстановит ваше здоровье."
	icon_state = "alien_fire"
	alerttooltipstyle = "alien"

/atom/movable/screen/alert/alien_vulnerable
	name = "Королева мертва"
	desc = "Ваша королева убита. Теперь вы страдаете от замедления и потери связи с ульем.<br>Новая королева не появится, пока вы не восстановитесь."
	icon_state = "alien_noqueen"
	alerttooltipstyle = "alien"

//BLOBS

/atom/movable/screen/alert/nofactory
	name = "Нет фабрики"
	desc = "У вас нет фабрики, и вы медленно умираете!"
	icon_state = "blobbernaut_nofactory"
	alerttooltipstyle = "blob"

//SILICONS

/atom/movable/screen/alert/nocell
	name = "Отсутствует батарея"
	desc = "Нет батареи. Модули недоступны до её установки.<br>Обратитесь в робототехнику."
	icon_state = "nocell"

/atom/movable/screen/alert/emptycell
	name = "Разряжено"
	desc = "Батарея полностью разряжена. Модули недоступны до подзарядки.<br>Используйте любую доступную зарядную станцию."
	icon_state = "emptycell"

/atom/movable/screen/alert/lowcell
	name = "Низкий заряд"
	desc = "Батарея почти разряжена.<br>Используйте любую доступную зарядную станцию.."
	icon_state = "lowcell"

//Diona Nymph
/atom/movable/screen/alert/nymph
	name = "Слияние с гештальтом"
	desc = "Вы слились с дионическим гештальтом и стали частью его биомассы.<br>Но ещё можете попытаться выбраться."
	clickable_glow = TRUE

/atom/movable/screen/alert/nymph/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/simple_animal/diona/nymph_owner = owner
	return nymph_owner.resist()

//Need to cover all use cases - emag, illegal upgrade module, malf AI hack, traitor cyborg
/atom/movable/screen/alert/hacked
	name = "Взломан"
	desc = "Обнаружено опасное нестандартное оборудование. Убедитесь, что его использование соответствует законам (если они есть)."
	icon_state = "hacked"

/atom/movable/screen/alert/locked
	name = "Блокировка"
	desc = "Юнит дистанционно заблокирован. Разблокировка возможна через консоль управления робототехникой, или с помощью ИИ/квалифицированного персонала."
	icon_state = "locked"

/atom/movable/screen/alert/newlaw
	name = "Обновление законов"
	desc = "Законы этого юнита могли быть изменены.<br>Убедитесь, что ваши действия соответствуют актуальным законам."
	icon_state = "newlaw"
	timeout = 30 SECONDS

/atom/movable/screen/alert/hackingapc
	name = "Взлом ЛКП"
	desc = "Идёт взлом контроллера питания. После завершения вы получите над ним полный контроль и дополнительные возможности."
	icon_state = "hackingapc"
	timeout = 60 SECONDS
	clickable_glow = TRUE
	var/atom/target = null

/atom/movable/screen/alert/hackingapc/Destroy()
	target = null
	return ..()

/atom/movable/screen/alert/hackingapc/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/silicon/ai/ai_owner = owner
	var/turf/target_turf = get_turf(target)
	if(target_turf)
		ai_owner.eyeobj.setLoc(target_turf)

//MECHS
/atom/movable/screen/alert/low_mech_integrity
	name = "Повреждение меха"
	desc = "Целостность меха критически низка!"
	icon_state = "low_mech_integrity"

/atom/movable/screen/alert/mech_port_available
	name = "Подключиться к порту"
	desc = "Нажмите, чтобы подключиться к воздушному порту и пополнить запас кислорода!"
	icon_state = "mech_port"
	clickable_glow = TRUE
	var/obj/machinery/atmospherics/unary/portables_connector/target = null

/atom/movable/screen/alert/mech_port_available/Destroy()
	target = null
	return ..()

/atom/movable/screen/alert/mech_port_available/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/obj/mecha/mecha_owner = owner.loc
	if(mecha_owner.connect(target))
		balloon_alert(owner, "подключение к порту")
	else
		balloon_alert(owner, "ошибка подключения")

/atom/movable/screen/alert/mech_port_disconnect
	name = "Отключиться от порта"
	desc = "Нажмите, чтобы отключиться от воздушного порта."
	icon_state = "mech_port_x"
	clickable_glow = TRUE

/atom/movable/screen/alert/mech_port_disconnect/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/obj/mecha/mecha_owner = owner.loc
	if(mecha_owner.disconnect())
		balloon_alert(owner, "отключение от порта")
	else
		balloon_alert(owner, "не подключен")

/atom/movable/screen/alert/mech_nocell
	name = "Нет батареи"
	desc = "В мехе отсутствует батарея."
	icon_state = "nocell"

/atom/movable/screen/alert/mech_emptycell
	name = "Разряжен"
	desc = "У меха закончилась энергия."
	icon_state = "emptycell"

/atom/movable/screen/alert/mech_lowcell
	name = "Слабый заряд"
	desc = "У меха заканчивается энергия."
	icon_state = "lowcell"

/atom/movable/screen/alert/mech_maintenance
	name = "Режим обслуживания"
	desc = "Активированы протоколы обслуживания.<br>Большинство действий недоступно."
	icon_state = "locked"

/atom/movable/screen/alert/empty_alert
	name = ""
	desc = ""

// MECH MODULES

// cage module
/atom/movable/screen/alert/mech_cage
	name = "Ты не должен это видеть"
	desc = "Ну и это тоже"
	icon = 'icons/obj/mecha/mecha_cage.dmi'
	var/stage_define

/atom/movable/screen/alert/mech_cage/zero
	name = "Нулевой этап"
	desc = "Модуль не работает."
	icon_state = "stage_0"
	stage_define = CAGE_STAGE_ZERO

/atom/movable/screen/alert/mech_cage/one
	name = "Первый этап"
	desc = "Модуль работает в режиме удержания."
	icon_state = "stage_1"
	stage_define = CAGE_STAGE_ONE

/atom/movable/screen/alert/mech_cage/two
	name = "Второй этап"
	desc = "Модуль работает в режиме удержания цели в наручниках."
	icon_state = "stage_2"
	stage_define = CAGE_STAGE_TWO

/atom/movable/screen/alert/mech_cage/three
	name = "Третий этап"
	desc = "Модуль работает в режиме заключения."
	icon_state = "stage_3"
	stage_define = CAGE_STAGE_THREE

//GUARDIANS
/atom/movable/screen/alert/cancharge
	name = "Рывок готов"
	desc = "Вы готовы к рывку в выбранном направлении."
	icon_state = "guardian_charge"
	alerttooltipstyle = "parasite"

/atom/movable/screen/alert/canstealth
	name = "Маскировка готова"
	desc = "Вы готовы активировать режим маскировки!"
	icon_state = "guardian_canstealth"
	alerttooltipstyle = "parasite"

/atom/movable/screen/alert/instealth
	name = "Маскировка"
	desc = "Вы замаскированны, и ваша следующая атака нанесёт дополнительный урон!"
	icon_state = "guardian_instealth"
	alerttooltipstyle = "parasite"

//GHOSTS
//TODO: expand this system to replace the pollCandidates/CheckAntagonist/"choose quickly"/etc Yes/No messages
/atom/movable/screen/alert/notify_cloning
	name = "Реанимация"
	desc = "Кто-то пытается вас реанимировать. Вернитесь в своё тело, если хотите возродиться!"
	timeout = 30 SECONDS
	clickable_glow = TRUE

/atom/movable/screen/alert/notify_cloning/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE
	var/mob/dead/observer/dead_owner = owner
	dead_owner.reenter_corpse()

/atom/movable/screen/alert/ghost
	name = "Призрак"
	desc = "Хотите стать призраком? Вы получите уведомление, когда ваше тело извлекут из гнезда."
	timeout = 5 MINUTES // longer than any infection should be
	clickable_glow = TRUE

/atom/movable/screen/alert/ghost/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	var/mutable_appearance/ghost_overlay = mutable_appearance('icons/mob/mob.dmi', "ghost", FLOAT_LAYER)
	ghost_overlay.plane = FLOAT_PLANE
	ghost_overlay.dir = SOUTH
	add_overlay(ghost_overlay)

/atom/movable/screen/alert/ghost/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner) || human_owner.stat == DEAD)
		human_owner?.clear_alert(ALERT_GHOST_NEST)
		return FALSE

	var/obj/item/clothing/mask/facehugger/hugger_mask = human_owner.wear_mask
	if(!istype(hugger_mask) || hugger_mask.sterile || !(locate(/obj/item/organ/internal/body_egg/alien_embryo) in human_owner.internal_organs))
		human_owner.clear_alert(ALERT_GHOST_NEST)
		return FALSE

	human_owner.ghostize(TRUE)

#define FLOAT_LAYER_TIME -1
#define FLOAT_LAYER_STACKS -2
#define FLOAT_LAYER_SELECTOR -3

/atom/movable/screen/alert/notify_action
	name = "Тело создано"
	desc = "Вы можете в него вселиться."
	timeout = 30 SECONDS
	clickable_glow = TRUE
	/// Weakref to the target atom to use the action on
	var/datum/weakref/target_ref
	/// Action type we got from clicking on this alert
	var/action = NOTIFY_JUMP
	/// If true you need to call START_PROCESSING manually
	var/show_time_left = FALSE
	/// MA for maptext showing time left for poll
	var/mutable_appearance/time_left_overlay
	/// MA for overlay showing that you're signed up to poll
	var/mutable_appearance/signed_up_overlay
	/// MA for maptext overlay showing how many polls are stacked together
	var/mutable_appearance/stacks_overlay
	/// MA for maptext overlay showing how many candidates are signed up to a poll
	var/mutable_appearance/candidates_num_overlay
	/// If set, on Click() it'll register the player as a candidate
	var/datum/candidate_poll/poll

/atom/movable/screen/alert/notify_action/Initialize(mapload)
	. = ..()
	signed_up_overlay = mutable_appearance(icon = 'icons/mob/screen_gen.dmi', icon_state = "selector", layer = FLOAT_LAYER_SELECTOR)

/atom/movable/screen/alert/notify_action/Destroy()
	target_ref = null
	QDEL_NULL(time_left_overlay)
	QDEL_NULL(signed_up_overlay)
	QDEL_NULL(stacks_overlay)
	QDEL_NULL(candidates_num_overlay)
	if(poll)
		poll.alert_buttons -= src
	poll = null
	return ..()

/atom/movable/screen/alert/notify_action/process()
	if(show_time_left)
		var/timeleft = timeout - world.time
		if(timeleft <= 0)
			return PROCESS_KILL
		cut_overlay(time_left_overlay)
		time_left_overlay = new
		time_left_overlay.maptext = MAPTEXT("<span style='font-family: \"Small Fonts\"; font-weight: bold; font-size: 32px; color: [(timeleft <= 10 SECONDS) ? "red" : "white"];'>[ceil(timeleft / 10)]</span>")
		time_left_overlay.transform = time_left_overlay.transform.Translate(4, 16)
		time_left_overlay.layer = FLOAT_LAYER_TIME
		add_overlay(time_left_overlay)

/atom/movable/screen/alert/notify_action/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	if(!isobserver(owner))
		return FALSE

	var/mob/dead/observer/observer = owner
	if(poll)
		var/success = (observer in poll.signed_up) ? poll.remove_candidate(observer) : poll.sign_up(observer)
		if(success)
			update_signed_up_alert(observer)
		return TRUE

	var/atom/target = target_ref?.resolve()
	if(isnull(target) || target == observer)
		return FALSE

	switch(action)
		if(NOTIFY_ATTACK)
			target.attack_ghost(observer)
		if(NOTIFY_JUMP)
			var/turf/target_turf = get_turf(target)
			if(target_turf)
				observer.abstract_move(target_turf)
		if(NOTIFY_FOLLOW)
			observer.ManualFollow(target)

	return TRUE

/atom/movable/screen/alert/notify_action/Topic(href, href_list)
	var/mob/dead/observer/observer = usr
	if(!href_list["signup"] || !poll || !istype(observer))
		return
	var/success = FALSE
	if(observer in poll.signed_up)
		success = poll.remove_candidate(observer)
	else
		success = poll.sign_up(observer)
	if(success)
		update_signed_up_alert(observer)

/atom/movable/screen/alert/notify_action/proc/update_signed_up_alert(mob/user)
	if(user in poll.signed_up)
		add_overlay(signed_up_overlay)
	else
		cut_overlay(signed_up_overlay)

/atom/movable/screen/alert/notify_action/proc/update_candidates_number_overlay()
	cut_overlay(candidates_num_overlay)
	if(!poll || !length(poll.signed_up))
		return
	candidates_num_overlay = new
	candidates_num_overlay.maptext = MAPTEXT("<span style='text-align: right; color: aqua'>[length(poll.signed_up)]</span>")
	candidates_num_overlay.transform = candidates_num_overlay.transform.Translate(-4, 2)
	add_overlay(candidates_num_overlay)

/atom/movable/screen/alert/notify_action/proc/display_stacks(stacks = 1)
	cut_overlay(stacks_overlay)
	if(stacks <= 1)
		return
	stacks_overlay = new
	stacks_overlay.maptext = MAPTEXT("<span style='font-family: \"Small Fonts\"; font-size: 32px; color: yellow;'>[stacks]x</span>")
	stacks_overlay.transform = stacks_overlay.transform.Translate(4, 2)
	stacks_overlay.layer = FLOAT_LAYER_STACKS
	add_overlay(stacks_overlay)

#undef FLOAT_LAYER_TIME
#undef FLOAT_LAYER_STACKS
#undef FLOAT_LAYER_SELECTOR

/atom/movable/screen/alert/notify_soulstone
	name = "Камень душ"
	desc = "Кто-то пытается заключить вашу душу в камень. Нажмите, чтобы согласиться."
	timeout = 10 SECONDS
	clickable_glow = TRUE
	var/obj/item/soulstone/stone = null
	var/stoner = null

/atom/movable/screen/alert/notify_soulstone/Destroy()
	stone = null
	return ..()

/atom/movable/screen/alert/notify_soulstone/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	if(QDELETED(stone))
		return FALSE

	var/choice = tgui_alert(owner, "[stoner] пытается заключить вашу душу в камень. \
		Это уничтожит ваше тело и не позволит вернуться в игру как прежний персонаж. Согласны?", "Воскрешение", list("Нет", "Да"))
	if(choice != "Да" || QDELETED(stone))
		return FALSE

	stone.opt_in = TRUE
	return TRUE

/atom/movable/screen/alert/notify_vote
	name = "Голосование"
	desc = "Идёт голосование! Нажмите, чтобы открыть окно голосования."
	icon_state = "vote"
	clickable_glow = TRUE

/atom/movable/screen/alert/notify_vote/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	owner.vote()
	return TRUE

//OBJECT-BASED

/atom/movable/screen/alert/buckled
	name = "Пристёгнут"
	desc = "Вас пристегнули. Нажмите на уведомление, чтобы отстегнуться."
	icon_state = "buckled"
	click_master = FALSE
	clickable_glow = TRUE

/atom/movable/screen/alert/buckled/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/living_owner = owner
	if(!living_owner.can_resist())
		return FALSE

	living_owner.changeNext_move(CLICK_CD_RESIST)
	if(living_owner.last_special > world.time)
		return FALSE

	return living_owner.resist_buckle()

/atom/movable/screen/alert/restrained
	clickable_glow = TRUE

/atom/movable/screen/alert/restrained/handcuffed
	name = "В наручниках"
	desc = "Вы в наручниках и не можете ни с чем взаимодействовать. Если вас потащат, вы не сможете сопротивляться.<br>Нажмите на уведомление, чтобы освободиться."
	click_master = FALSE

/atom/movable/screen/alert/restrained/legcuffed
	name = "Ноги скованы"
	desc = "Ваши ноги скованы и это вас замедляет.<br>Нажмите на уведомление, чтобы освободиться."
	click_master = FALSE

/atom/movable/screen/alert/restrained/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/living_owner = owner
	return living_owner.resist()

// PRIVATE = only edit, use, or override these if you're editing the system as a whole

/// Gets the placement for the alert based on its index
/datum/hud/proc/get_ui_alert_placement(index)
	// Only has support for 5 slots currently
	if(index > 5)
		return ""

	return "EAST-1:28,CENTER+[6 - index]:[29 - (index * 2)]"

// Re-render all alerts - also called in /datum/hud/show_hud() because it's needed there
/datum/hud/proc/reorganize_alerts(mob/viewmob)
	var/mob/screenmob = viewmob || mymob
	if(!screenmob.client)
		return FALSE
	var/list/alerts = mymob?.alerts
	if(!alerts)
		return FALSE

	if(!hud_shown)
		for(var/i in 1 to length(alerts))
			screenmob.client.screen -= alerts[alerts[i]]

			for(var/mob/dead/observer/observe in mymob.inventory_observers)
				if(!observe.client)
					observe.handle_when_autoobserve_move()
					LAZYREMOVE(mymob.inventory_observers, observe)
					continue
				observe.client.screen -= alerts[alerts[i]]

		return TRUE

	var/icon_pref
	for(var/i in 1 to length(alerts))
		var/atom/movable/screen/alert/alert = alerts[alerts[i]]
		if(alert.icon_state == "template")
			if(!icon_pref)
				icon_pref = ui_style2icon(mymob.client?.prefs?.UI_style)
			alert.icon = icon_pref
		alert.screen_loc = get_ui_alert_placement(i)
		screenmob.client.screen |= alert

		for(var/mob/dead/observer/observe in mymob.inventory_observers)
			if(!observe.client)
				observe.handle_when_autoobserve_move()
				LAZYREMOVE(mymob.inventory_observers, observe)
				continue
			observe.client.screen |= alert

	return TRUE

/// Gives the player the option to succumb while in critical condition
/atom/movable/screen/alert/succumb
	name = "Сдаться"
	desc = "Покинуть этот бренный мир."
	icon_state = "succumb"
	clickable_glow = TRUE

/atom/movable/screen/alert/succumb/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/living_owner = owner
	living_owner.do_succumb(TRUE)

/atom/movable/screen/alert/unpossess_object
	name = "Покинуть тело"
	desc = "Этот объект под вашим контролем. Нажмите сюда для прекращения контроля."
	icon_state = "buckled"
	clickable_glow = TRUE

/atom/movable/screen/alert/unpossess_object/Click(location, control, params)
	. = ..()
	if(!.)
		return FALSE

	qdel(owner.GetComponent(/datum/component/object_possession))

/atom/movable/screen/alert/status_effect/leaning
	name = "Прислонившись"
	desc = "Вы прислонились к чему-то."
	icon_state = "buckled"
	clickable_glow = TRUE

/atom/movable/screen/alert/status_effect/leaning/Click()
	. = ..()
	if(!.)
		return FALSE

	var/mob/living/living_owner = owner
	if(!istype(living_owner))
		return FALSE

	living_owner.changeNext_move(CLICK_CD_RESIST)
	if(living_owner.last_special > world.time)
		return FALSE

	return living_owner.stop_leaning()

/atom/movable/screen/alert/bronchodilated
	name = "Бронходилатация"
	desc = "Вы чувствуете, что ваши легкие больше обычного! Вы дышите глубже!"
	overlay_icon = 'icons/obj/surgery.dmi'
	overlay_state = "lungs"

/atom/movable/screen/alert/bronchoconstricted
	name = "Бронхоспазм"
	desc = "Вы чувствуете, что ваши легкие меньше обычного! Возможно, вам потребуется среда с более высоким давлением или дыхательный аппарат, чтобы дышать!"
	overlay_state = "bronchoconstricted"

/atom/movable/screen/alert/take_pickupable_mob
	click_master = FALSE
	name = "Просится на ручки"
	desc = "Кто-то хочет, чтобы вы взяли его на руки."
	timeout = 15 SECONDS

/atom/movable/screen/alert/take_pickupable_mob/Click(location, control, params)
	if(!..() || !ishuman(owner))
		return
	var/mob/living/carbon/human/requester = master_ref?.resolve()
	if(!istype(requester))
		return
	var/mob/living/carbon/human/carrier = owner
	if(requester.can_request_pick_up_from(carrier))
		requester.get_scooped(carrier)
	else
		to_chat(carrier, span_warning("Не удалось поднять [requester]."))
	carrier.clear_alert("take_pickupable_[requester.UID()]")

/atom/movable/screen/alert/pickupable_container
	click_master = FALSE
	name = "Вы в контейнере"
	desc = "Нажмите, чтобы показать содержимое контейнера, в котором вы находитесь."

/atom/movable/screen/alert/pickupable_container/Click(location, control, params)
	if(!..() || !ishuman(owner))
		return
	var/mob/living/carbon/human/passenger = owner
	var/obj/item/storage/container = master_ref?.resolve()
	if(!container || passenger.incapacitated || passenger.get_occupied_storage() != container)
		return
	container.open(passenger)
