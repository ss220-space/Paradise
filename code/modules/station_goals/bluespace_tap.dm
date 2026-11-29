#define HARVESTER_MOTHERLODE_POINTS 45000

/datum/station_goal/bluespace_tap
	name = "Bluespace Harvester"
	var/goal = HARVESTER_MOTHERLODE_POINTS

/datum/station_goal/bluespace_tap/get_report()
	return {"<b>Эксперимент \"Блюспейс Сборщик\"</b><br>
	Очередная исследовательская станция изобрела устройство под названием Блюспейс Сборщик.
	Оно проходит через блюспейс в другие измерения и ищет полезные, интересные вещи.<br>
	Из-за непредвиденных обстоятельств, крупномасштабная проверка прототипа была отменена на оригинальной станции. Она запланирована на вашем объекте.
	Добудьте плату, создайте Блюспейс Сборщик и подключите к нему провод питания. Накопите [goal] очков добычи до конца смены, чтобы извлечь крупную партию находок.
	<br><br>
	Помните, что сборщик — экспериментальная установка. При высоких нагрузках возможны аномалии. Следите за сообщениями в инженерном радиоканале.
	<br>
	Научное Управление \"Нанотрейзен\""}

/datum/station_goal/bluespace_tap/proc/get_highscore()
	. = 0

	for(var/obj/machinery/power/bluespace_tap/harvester in SSmachines.get_by_type(/obj/machinery/power/bluespace_tap))
		. = max(., harvester.total_points)

/datum/station_goal/bluespace_tap/check_completion()
	return ..() || get_highscore() >= goal

/datum/station_goal/bluespace_tap/print_result()
	..()
	var/highscore = get_highscore()
	to_chat(world, "[span_bold("Bluespace Harvester Highscore")]: [highscore >= goal ? "[span_greenannounce("[highscore]")]": "[span_boldannounceooc("[highscore]")]"]")

/datum/data/bluespace_tap_product
	var/product_name
	var/product_cost
	var/list/loot_by_rarity
	var/reward_interval

/datum/data/bluespace_tap_product/New(name, cost, interval, common, uncommon, rare)
	..()
	product_name = name
	product_cost = cost
	reward_interval = interval
	loot_by_rarity = list()
	loot_by_rarity[common] = 60
	loot_by_rarity[uncommon] = 30
	loot_by_rarity[rare] = 10

/obj/item/circuitboard/machine/bluespace_tap
	board_name = "Bluespace Harvester"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/power/bluespace_tap
	origin_tech = "engineering=2;combat=2;bluespace=3"
	req_components = list(
		/obj/item/stock_parts/capacitor/quadratic = 5, //Probably okay, right?
		/obj/item/stack/ore/bluespace_crystal = 5,
	)

/obj/machinery/power/bluespace_tap
	name = "Bluespace harvester"
	desc = "Экспериментальная установка, которая извлекает предметы из других измерений."
	icon = 'icons/obj/machines/bluespace_tap.dmi'
	icon_state = "bluespace_tap"
	base_icon_state = "bluespace_tap"
	max_integrity = 300
	pixel_x = -32
	pixel_y = -32
	density = TRUE
	interact_offline = TRUE
	light_range = 1
	light_color = "#353535"
	light_on = FALSE

	var/desired_mining_power = 0
	var/mining_power = 0
	var/stabilizer_power = 0
	var/stabilizers = TRUE
	var/stabilizer_priority = TRUE
	var/auto_shutdown = TRUE
	var/dirty = FALSE
	var/radiation_timer
	var/points = 0
	var/total_points = 0
	var/next_motherlode = HARVESTER_MOTHERLODE_POINTS
	var/list/active_nether_portals = list()
	var/portals_pending = 0
	/// Each machine earns its own milestone rewards. Purchase prices are shared across the round.
	var/list/next_rewards = list()
	var/static/list/product_list = list(
		new /datum/data/bluespace_tap_product("Одежда", 5000, 7500,
			/obj/effect/spawner/lootdrop/bluespace_tap/clothes_common,
			/obj/effect/spawner/lootdrop/bluespace_tap/clothes_uncommon,
			/obj/effect/spawner/lootdrop/bluespace_tap/clothes_rare,
		),
		new /datum/data/bluespace_tap_product("Еда", 6000, 10000,
			/obj/effect/spawner/lootdrop/bluespace_tap/food_common,
			/obj/effect/spawner/lootdrop/bluespace_tap/food_uncommon,
			/obj/effect/spawner/lootdrop/bluespace_tap/food_rare,
		),
		new /datum/data/bluespace_tap_product("Культурный артефакт", 15000, 15000,
			/obj/effect/spawner/lootdrop/bluespace_tap/cultural_common,
			/obj/effect/spawner/lootdrop/bluespace_tap/cultural_uncommon,
			/obj/effect/spawner/lootdrop/bluespace_tap/cultural_rare,
		),
		new /datum/data/bluespace_tap_product("Биологический артефакт", 20000, 20000,
			/obj/effect/spawner/lootdrop/bluespace_tap/organic_common,
			/obj/effect/spawner/lootdrop/bluespace_tap/organic_uncommon,
			/obj/effect/spawner/lootdrop/bluespace_tap/organic_rare,
		),
	)

/obj/machinery/power/bluespace_tap/get_ru_names()
	return alist(
		NOMINATIVE = "блюспейс сборщик",
		GENITIVE = "блюспейс сборщика",
		DATIVE = "блюспейс сборщику",
		ACCUSATIVE = "блюспейс сборщик",
		INSTRUMENTAL = "блюспейс сборщиком",
		PREPOSITIONAL = "блюспейс сборщике",
	)

/obj/machinery/power/bluespace_tap/Initialize(mapload)
	. = ..()
	for(var/datum/data/bluespace_tap_product/product as anything in product_list)
		next_rewards[product] = product.reward_interval
	component_parts = list(new /obj/item/circuitboard/machine/bluespace_tap(null))
	for(var/i in 1 to 5)
		component_parts += new /obj/item/stock_parts/capacitor/quadratic(null)
		component_parts += new /obj/item/stack/ore/bluespace_crystal(null)
	AddComponent(/datum/component/multitile, list(
		list(1, 1, 1),
		list(1, MACH_CENTER, 1),
		list(1, 0, 1),
	))
	if(!powernet)
		connect_to_network()

/obj/machinery/power/bluespace_tap/should_have_node()
	return TRUE

/obj/machinery/power/bluespace_tap/examine(mob/user)
	. = ..()
	if(dirty)
		. += span_warning("Сборщик забит грязью. Вымойте его, чтобы возобновить добычу.")

/obj/machinery/power/bluespace_tap/Destroy()
	for(var/obj/structure/spawner/nether/bluespace_tap/portal as anything in active_nether_portals)
		portal.harvester = null
	active_nether_portals.Cut()
	return ..()

/obj/machinery/power/bluespace_tap/wash_tg(clean_types)
	. = ..()
	if(dirty && (clean_types & CLEAN_TYPE_LIGHT_DECAL))
		dirty = FALSE
		update_icon(UPDATE_OVERLAYS)
		return . | COMPONENT_CLEANED | COMPONENT_CLEANED_GAIN_XP

/obj/machinery/power/bluespace_tap/update_icon_state()
	icon_state = current_icon_state()

/obj/machinery/power/bluespace_tap/proc/current_icon_state()
	if(portals_pending || length(active_nether_portals))
		return "cascade_tap"
	if(!avail())
		return base_icon_state
	return "[base_icon_state][get_icon_state_number()]"

/obj/machinery/power/bluespace_tap/update_overlays()
	. = ..()
	if(portals_pending || length(active_nether_portals))
		. += "cascade"
		set_light(15, 5, COLOR_RED, l_on = TRUE)
	else if(avail())
		. += dirty ? "screen_dirty" : "screen"
		. += emissive_appearance(icon, "light_mask", src)
		set_light(1, 1, initial(light_color), l_on = TRUE)
	else
		set_light_on(FALSE)

/obj/machinery/power/bluespace_tap/proc/get_icon_state_number()
	switch(mining_power)
		if(50 KILO to 3 MEGA)
			return 1
		if(3 MEGA to 8 MEGA)
			return 2
		if(8 MEGA to 11 MEGA)
			return 3
		if(11 MEGA to 15 MEGA)
			return 4
		if(15 MEGA to INFINITY)
			return 5
		else
			return 0

/obj/machinery/power/bluespace_tap/process()
	var/available = surplus()
	if(available > 1 MEGA)
		available = FLOOR(available, 1 MEGA)
	var/emagged = !!(obj_flags & EMAGGED)
	if(emagged)
		desired_mining_power = available

	// Mining is stable through 15 MW. Between 15 and 30 MW the stabilization
	// requirement ramps up to one watt per watt mined.
	var/needed = max(0, desired_mining_power - clamp(30 MEGA - desired_mining_power, 0, 15 MEGA))
	stabilizer_power = 0
	if(stabilizers && !emagged)
		var/budget = max(0, available - desired_mining_power)
		if(stabilizer_priority)
			var/stable_mining = FLOOR(max(available / 2, (available + 30 MEGA) / 3), 1 MEGA)
			budget = max(0, available - stable_mining)
		stabilizer_power = min(needed, budget)
	mining_power = min(desired_mining_power, available - stabilizer_power)
	add_load(mining_power + stabilizer_power)
	if(icon_state != current_icon_state())
		update_icon()
	if(!mining_power)
		return

	if(!dirty)
		var/mined = min(20, 2 * mining_power / (50 KILO)) + (4 + emagged) * mining_power / (1 MEGA)
		points += mined
		total_points += mined
		for(var/datum/data/bluespace_tap_product/product as anything in product_list)
			if(total_points >= next_rewards[product])
				next_rewards[product] += product.reward_interval
				produce(product, !stabilizers || emagged)
				announce("Извлечена находка категории «[product.product_name]».")
		if(total_points >= next_motherlode)
			next_motherlode += HARVESTER_MOTHERLODE_POINTS
			produce_motherlode()

	var/unstable_power = max(0, mining_power - clamp(30 MEGA - mining_power, 0, 15 MEGA) - stabilizer_power)
	if(!portals_pending && !length(active_nether_portals) && prob(unstable_power / (10 MEGA) + emagged * 5))
		GLOB.major_announcement.announce(
			message = "Скачок мощности блюспейс-сборщика. Обнаружены внепространственные объекты в районе [get_area(src)]. [emagged ? "Отказ аварийной защиты!" : auto_shutdown ? "Запущено аварийное отключение." : "Автоотключение заблокировано оператором."]",
			new_title = ANNOUNCE_BLUESPACETAP_RU,
			new_sound = 'sound/AI/harvester.ogg',
		)
		if(auto_shutdown && !emagged)
			desired_mining_power = 0
		portals_pending = rand(1, 3) + round(max(0, mining_power - 15 MEGA) / (30 MEGA))
		open_nether_portal()

	var/megawatts = mining_power / (1 MEGA)
	if(prob(5 * megawatts / (megawatts + 250) + emagged * 5))
		var/static/list/events = subtypesof(/datum/bluespace_tap_event)
		run_event(pick(events))

/obj/machinery/power/bluespace_tap/proc/open_nether_portal()
	var/turf/location = locate(clamp(x + rand(-5, 5), 1, world.maxx), clamp(y + rand(-5, 5), 1, world.maxy), z)
	var/obj/structure/spawner/nether/bluespace_tap/portal = new(location)
	portal.harvester = src
	portal.max_mobs += round(max(0, mining_power - 15 MEGA) / (20 MEGA))
	active_nether_portals += portal
	portals_pending--
	update_icon()
	if(portals_pending)
		addtimer(CALLBACK(src, PROC_REF(open_nether_portal)), rand(3, 5) SECONDS)

/obj/machinery/power/bluespace_tap/proc/announce(message)
	radio_announce(message, DECLENT_RU_CAP(src, NOMINATIVE), ENG_FREQ, src)

/obj/machinery/power/bluespace_tap/proc/produce(datum/data/bluespace_tap_product/product, extra_chance)
	var/list/local_spawns = get_reward_turfs()
	spawn_reward(product, length(local_spawns) ? pick(local_spawns) : get_turf(src))
	if(extra_chance && prob(25))
		var/list/remote_spawns = get_reward_turfs(TRUE)
		if(length(remote_spawns))
			spawn_reward(product, pick(remote_spawns))

/obj/machinery/power/bluespace_tap/proc/produce_motherlode()
	announce("Скачок мощности! Ожидается крупная партия находок в районе сборщика и по всей станции.")
	var/list/local_spawns = get_reward_turfs()
	var/list/remote_spawns = get_reward_turfs(TRUE)
	for(var/datum/data/bluespace_tap_product/product as anything in product_list)
		for(var/i in 1 to 5)
			spawn_reward(product, length(local_spawns) ? pick(local_spawns) : get_turf(src))
			if(length(remote_spawns))
				spawn_reward(product, pick(remote_spawns))

/obj/machinery/power/bluespace_tap/proc/get_reward_turfs(remote = FALSE)
	var/list/result = list()
	if(!remote)
		for(var/turf/tile in view(3, src))
			if(!tile.is_blocked_turf(exclude_mobs = TRUE))
				result += tile
		return result
	for(var/turf/tile in GLOB.maintenance_loot_spawns)
		if(!tile.is_blocked_turf(exclude_mobs = TRUE))
			result += tile
	return result

/obj/machinery/power/bluespace_tap/proc/spawn_reward(datum/data/bluespace_tap_product/product, turf/location)
	var/reward_type = pickweight(product.loot_by_rarity)
	new /obj/effect/temp_visual/bluespace_tap_portal(location)
	playsound(location, 'sound/magic/blink.ogg', 50, TRUE)
	new reward_type(location)
	flick_overlay_view("flash", 0.5 SECONDS)

/obj/effect/temp_visual/bluespace_tap_portal
	name = "bluespace harvester portal"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "portal"
	randomdir = FALSE

/obj/machinery/power/bluespace_tap/attack_hand(mob/user)
	if(..())
		return TRUE

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/power/bluespace_tap/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/power/bluespace_tap/attack_ai(mob/user)
	ui_interact(user)

/obj/machinery/power/bluespace_tap/ui_data(mob/user)
	var/list/products = list()
	for(var/i in 1 to length(product_list))
		var/datum/data/bluespace_tap_product/product = product_list[i]
		products += list(list("key" = i, "name" = product.product_name, "price" = product.product_cost))
	return list(
		"desiredPower" = desired_mining_power,
		"miningPower" = mining_power,
		"stabilizerPower" = stabilizer_power,
		"availablePower" = surplus(),
		"points" = points,
		"totalPoints" = total_points,
		"product" = products,
		"autoShutdown" = auto_shutdown,
		"stabilizers" = stabilizers,
		"stabilizerPriority" = stabilizer_priority,
		"emagged" = !!(obj_flags & EMAGGED),
		"dirty" = dirty,
		"portaling" = !!(portals_pending || length(active_nether_portals)),
	)

/obj/machinery/power/bluespace_tap/ui_act(action, params)
	if(..())
		return TRUE
	if(action == "vend")
		var/key = text2num(params["target"])
		if(!IS_FINITE(key) || key != round(key) || key < 1 || key > length(product_list))
			return FALSE
		var/datum/data/bluespace_tap_product/product = product_list[key]
		if(points < product.product_cost)
			return FALSE
		points -= product.product_cost
		product.product_cost = round(1.2 * product.product_cost, 1)
		produce(product, TRUE)
		return TRUE
	if(obj_flags & EMAGGED)
		return FALSE
	switch(action)
		if("set")
			var/requested = text2num(params["power"])
			if(!IS_FINITE(requested))
				return FALSE
			desired_mining_power = requested > 1 MEGA ? FLOOR(requested, 1 MEGA) : max(0, requested)
		if("auto_shutdown")
			auto_shutdown = !auto_shutdown
		if("stabilizers")
			stabilizers = !stabilizers
		if("stabilizer_priority")
			stabilizer_priority = !stabilizer_priority
		else
			return FALSE
	return TRUE

/obj/machinery/power/bluespace_tap/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BluespaceTap", name)
		ui.open()

//emaging provides slightly more points but at much greater risk
/obj/machinery/power/bluespace_tap/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	do_sparks(5, FALSE, src)
	if(user)
		user.visible_message(span_warning("[user] переписыва[PLUR_ET_YUT(user)] протоколы безопасности [declent_ru(GENITIVE)]."), span_warning("Вы переписываете протоколы безопасности."))
	return TRUE

/obj/structure/spawner/nether/bluespace_tap
	spawn_time = 30 SECONDS
	max_mobs = 5
	max_integrity = 250
	var/obj/machinery/power/bluespace_tap/harvester

/obj/structure/spawner/nether/bluespace_tap/Destroy()
	if(harvester)
		harvester.active_nether_portals -= src
		harvester.update_icon()
		harvester = null
	return ..()

/obj/structure/spawner/nether/bluespace_tap/deconstruct(disassembled)
	new /obj/item/stack/ore/bluespace_crystal(loc)
	return ..()

/obj/item/paper/bluespace_tap
	name = "Инструкция по эксплуатации блюспейс-сборщика"
	info = {"<h1>Блюспейс-сборщик</h1>
		<p>Соберите установку на кабельном узле. Для корпуса требуется площадка 3×3 м.
		Установите плату, пять квадратичных конденсаторов и пять блюспейс-кристаллов.</p>
		<p>Задайте мощность добычи. Установка использует избыток энергии в сети.
		Выше 15 МВт для стабильной добычи потребуется дополнительная энергия. Приоритет стабилизаторов ограничивает добычу при нехватке питания.
		Автоотключение останавливает добычу при открытии враждебных порталов.</p>
		<p>Очки можно тратить на находки. Каждые 7500 очков сборщик также выдаёт одежду, каждые 10000 — еду,
		каждые 15000 — культурный артефакт и каждые 20000 — биологический. Каждые 45000 очков
		крупная партия распределяется между установкой и станцией. Потраченные очки учитываются в общей добыче.</p>
		<p>Следите за инженерным радиоканалом. Если сборщик загрязнится, вымойте его, чтобы возобновить добычу.</p>"}

#undef HARVESTER_MOTHERLODE_POINTS
