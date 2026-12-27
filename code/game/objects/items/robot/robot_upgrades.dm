// robot_upgrades.dm
// Contains various borg upgrades.

/obj/item/borg/upgrade
	name = "borg upgrade module."
	gender = MALE
	desc = "Защищено FRM."
	icon = 'icons/obj/module.dmi'
	icon_state = "cyborg_upgrade"
	origin_tech = "programming=2"
	var/installed = FALSE
	var/require_module = FALSE
	var/module_type = null
	var/instant_use = FALSE
	var/multiple_use = FALSE

/// Preserve renamed upgrade instances instead of substituting their standard type names.
/obj/item/borg/upgrade/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль улучшения робота",
		GENITIVE = "модуля улучшения робота",
		DATIVE = "модулю улучшения робота",
		ACCUSATIVE = "модуль улучшения робота",
		INSTRUMENTAL = "модулем улучшения робота",
		PREPOSITIONAL = "модуле улучшения робота",
	)

/obj/item/borg/upgrade/proc/action(mob/living/silicon/robot/robot, mob/user)
	if(robot.stat == DEAD)
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] не работает на погибшем роботе!")]")
		return FALSE
	if((locate(src) in robot.upgrades) && !multiple_use)
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] уже установлен[GEND_A_O_Y(src)]!")]")
		return FALSE
	if(module_type && !istype(robot.module, module_type))
		to_chat(robot, span_warning("Ошибка установки улучшения! Подходящее крепление не обнаружено!"))
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("нет подходящего крепления для модуля!")]")
		return FALSE
	return TRUE

/obj/item/borg/upgrade/proc/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!(src in robot.upgrades))
		return FALSE
	return TRUE

/obj/item/borg/upgrade/jump
	name = "cyborg jump module"
	desc = "Позволяет роботу совершать прыжки."
	origin_tech = null
	var/datum/action/cooldown/spell/leap/leap_action

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/jump/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/jump::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль прыжка робота",
		GENITIVE = "модуля прыжка робота",
		DATIVE = "модулю прыжка робота",
		ACCUSATIVE = "модуль прыжка робота",
		INSTRUMENTAL = "модулем прыжка робота",
		PREPOSITIONAL = "модуле прыжка робота",
	)

/obj/item/borg/upgrade/jump/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(locate(/obj/item/borg/upgrade/jump) in robot.upgrades)
		if(user)
			to_chat(user, span_warning("У этого робота уже установлен модуль прыжка."))
		return FALSE

	leap_action = new /datum/action/cooldown/spell/leap
	leap_action.Grant(robot)
	return TRUE

/obj/item/borg/upgrade/jump/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	QDEL_NULL(leap_action)
	return TRUE

/obj/item/borg/upgrade/jump/Destroy()
	QDEL_NULL(leap_action)
	return ..()

/obj/item/borg/upgrade/reset
	name = "cyborg module reset board"
	gender = FEMALE
	desc = "Сбрасывает модуль робота. Уничтожает все установленные улучшения."
	icon_state = "cyborg_upgrade1"
	require_module = TRUE
	instant_use = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/reset/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/reset::name)
		return ..()
	return alist(
		NOMINATIVE = "плата сброса модуля робота",
		GENITIVE = "платы сброса модуля робота",
		DATIVE = "плате сброса модуля робота",
		ACCUSATIVE = "плату сброса модуля робота",
		INSTRUMENTAL = "платой сброса модуля робота",
		PREPOSITIONAL = "плате сброса модуля робота",
	)

/obj/item/borg/upgrade/reset/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(isclocker(robot))
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("робот по неизвестной причине отклоняет сброс!")]")
		return FALSE

	robot.reset_module()
	return TRUE

/obj/item/borg/upgrade/rename
	name = "cyborg reclassification board"
	gender = FEMALE
	desc = "Используется для переименования робота."
	icon_state = "cyborg_upgrade1"
	var/heldname = "Default Name"
	instant_use = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/rename/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/rename::name)
		return ..()
	return alist(
		NOMINATIVE = "плата переименования робота",
		GENITIVE = "платы переименования робота",
		DATIVE = "плате переименования робота",
		ACCUSATIVE = "плату переименования робота",
		INSTRUMENTAL = "платой переименования робота",
		PREPOSITIONAL = "плате переименования робота",
	)

/obj/item/borg/upgrade/rename/attack_self(mob/user)
	var/new_heldname = tgui_input_text(user, "Введите новое имя робота", "Переименование робота", heldname, MAX_NAME_LEN)
	new_heldname = reject_bad_name(new_heldname, TRUE, MAX_NAME_LEN)
	if(!new_heldname)
		return
	heldname = new_heldname

/obj/item/borg/upgrade/rename/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(!robot.allow_rename)
		to_chat(robot, span_warning("Ошибка внутренней диагностики: обнаружен несовместимый модуль улучшения."))
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("обнаружен несовместимый модуль улучшения!")]")
		return FALSE

	if(!robot.shouldRename(heldname))
		robot.rename_self(robot.braintype, TRUE)
	else
		if(heldname == "Default Name")
			robot.custom_name = "" //allows usage of Namepick
			robot.rename_character(robot.name, robot.get_default_name())
		else
			robot.rename_character(robot.name, heldname)
	return TRUE

/mob/living/silicon/robot/proc/shouldRename(newname)
	if(src.stat == CONSCIOUS)
		var/choice = tgui_alert(src, "Активирован протокол переименования. Предложенное имя: [newname]. Продолжить операцию?", "Внимание!", list("Да", "Нет"))
		if(src.stat == CONSCIOUS) //no abuse by using window in unconscious state
			if(isnull("choice"))
				return FALSE
			switch(choice)
				if("Да")
					return TRUE
				if("Нет")
					return FALSE
	return TRUE

/obj/item/borg/upgrade/restart
	name = "cyborg emergency reboot module"
	desc = "Принудительно перезагружает отключённого, но отремонтированного робота и возвращает его в рабочее состояние."
	icon_state = "cyborg_upgrade1"
	instant_use = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/restart/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/restart::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль аварийной перезагрузки робота",
		GENITIVE = "модуля аварийной перезагрузки робота",
		DATIVE = "модулю аварийной перезагрузки робота",
		ACCUSATIVE = "модуль аварийной перезагрузки робота",
		INSTRUMENTAL = "модулем аварийной перезагрузки робота",
		PREPOSITIONAL = "модуле аварийной перезагрузки робота",
	)

/obj/item/borg/upgrade/restart/action(mob/living/silicon/robot/robot, mob/user)
	if(robot.health < 0)
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("перед использованием модуля необходимо отремонтировать робота!")]")
		return FALSE
	if(robot.shell)
		to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("невозможно установить на оболочку ИИ!")]")
		return FALSE

	if(!robot.key)
		for(var/mob/dead/observer/ghost in GLOB.player_list)
			if(ghost.mind && ghost.mind.current == robot)
				robot.possess_by_player(ghost.key)

	robot.set_stat(CONSCIOUS)
	robot.remove_from_dead_mob_list() //please never forget this ever kthx
	robot.add_to_alive_mob_list()
	robot.notify_ai(ROBOT_NOTIFY_AI_CONNECTED)
	return TRUE

/obj/item/borg/upgrade/vtec
	name = "robotic VTEC Module"
	desc = "Активирует систему VTEC робота, повышая его скорость."
	icon_state = "cyborg_upgrade2"
	require_module = TRUE
	origin_tech = "engineering=4;materials=5;programming=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/vtec/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/vtec::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль VTEC робота",
		GENITIVE = "модуля VTEC робота",
		DATIVE = "модулю VTEC робота",
		ACCUSATIVE = "модуль VTEC робота",
		INSTRUMENTAL = "модулем VTEC робота",
		PREPOSITIONAL = "модуле VTEC робота",
	)

/obj/item/borg/upgrade/vtec/action(mob/living/silicon/robot/robot)
	if(!..())
		return FALSE

	robot.add_movespeed_modifier(/datum/movespeed_modifier/robot_vtec_upgrade)	// Gotta go fast.
	return TRUE

/obj/item/borg/upgrade/vtec/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	robot.remove_movespeed_modifier(/datum/movespeed_modifier/robot_vtec_upgrade)
	return TRUE

/obj/item/borg/upgrade/magboots
	name = "cyborg floor magnet module"
	desc = "Позволяет роботу примагничиваться к полу и эффективно передвигаться в невесомости."
	icon_state = "cyborg_upgrade3"
	origin_tech = "engineering=4;materials=4powerstorage=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/magboots/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/magboots::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль магнитного крепления робота",
		GENITIVE = "модуля магнитного крепления робота",
		DATIVE = "модулю магнитного крепления робота",
		ACCUSATIVE = "модуль магнитного крепления робота",
		INSTRUMENTAL = "модулем магнитного крепления робота",
		PREPOSITIONAL = "модуле магнитного крепления робота",
	)

/obj/item/borg/upgrade/magboots/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(HAS_TRAIT_FROM(robot, TRAIT_NEGATES_GRAVITY, ROBOT_TRAIT))
		return FALSE

	ADD_TRAIT(robot, TRAIT_NEGATES_GRAVITY, ROBOT_TRAIT)
	return TRUE

/obj/item/borg/upgrade/magboots/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	REMOVE_TRAIT(robot, TRAIT_NEGATES_GRAVITY, ROBOT_TRAIT)
	return TRUE

/obj/item/borg/upgrade/disablercooler
	name = "cyborg rapid disabler cooling module"
	desc = "Охлаждает встроенный дизейблер, увеличивая допустимую силу тока и скорость перезарядки."
	icon_state = "cyborg_upgrade3"
	origin_tech = "engineering=4;powerstorage=4;combat=4"
	require_module = TRUE
	module_type = /obj/item/robot_module/security

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/disablercooler/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/disablercooler::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль ускоренного охлаждения дизейблера",
		GENITIVE = "модуля ускоренного охлаждения дизейблера",
		DATIVE = "модулю ускоренного охлаждения дизейблера",
		ACCUSATIVE = "модуль ускоренного охлаждения дизейблера",
		INSTRUMENTAL = "модулем ускоренного охлаждения дизейблера",
		PREPOSITIONAL = "модуле ускоренного охлаждения дизейблера",
	)

/obj/item/borg/upgrade/disablercooler/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/obj/item/gun/energy/disabler/cyborg/disabler = locate() in robot.module.modules
	if(!disabler)
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("у робота нет дизейблера!")]")
		return FALSE

	disabler.charge_delay = max(2 , disabler.charge_delay - 4)
	return TRUE

/obj/item/borg/upgrade/disablercooler/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/obj/item/gun/energy/disabler/cyborg/disabler = locate() in robot.module.modules
	if(!disabler)
		return FALSE

	disabler.charge_delay = initial(disabler.charge_delay)
	return TRUE

/obj/item/borg/upgrade/thrusters
	name = "ion thruster upgrade"
	gender = NEUTER
	desc = "Система ионных двигателей для роботов, работающая от батареи."
	icon_state = "cyborg_upgrade3"
	origin_tech = "engineering=4;powerstorage=4"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/thrusters/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/thrusters::name)
		return ..()
	return alist(
		NOMINATIVE = "улучшение ионных двигателей робота",
		GENITIVE = "улучшения ионных двигателей робота",
		DATIVE = "улучшению ионных двигателей робота",
		ACCUSATIVE = "улучшение ионных двигателей робота",
		INSTRUMENTAL = "улучшением ионных двигателей робота",
		PREPOSITIONAL = "улучшении ионных двигателей робота",
	)

/obj/item/borg/upgrade/thrusters/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	robot.ionpulse = TRUE
	return TRUE

/obj/item/borg/upgrade/thrusters/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(robot.ionpulse_on)
		robot.toggle_ionpulse(silent = TRUE)

	robot.ionpulse = FALSE
	return TRUE

/obj/item/borg/upgrade/ddrill
	name = "mining cyborg diamond drill"
	desc = "Алмазный бур на замену стандартному буру шахтёрского модуля."
	icon_state = "cyborg_upgrade3"
	origin_tech = "engineering=4;materials=5"
	require_module = TRUE
	module_type = /obj/item/robot_module/miner

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/ddrill/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/ddrill::name)
		return ..()
	return alist(
		NOMINATIVE = "алмазный бур робота-шахтёра",
		GENITIVE = "алмазного бура робота-шахтёра",
		DATIVE = "алмазному буру робота-шахтёра",
		ACCUSATIVE = "алмазный бур робота-шахтёра",
		INSTRUMENTAL = "алмазным буром робота-шахтёра",
		PREPOSITIONAL = "алмазном буре робота-шахтёра",
	)

/obj/item/borg/upgrade/ddrill/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/pickaxe/drill/cyborg/drill in robot.module.modules)
		qdel(drill)
	for(var/obj/item/shovel/shovel in robot.module.modules)
		qdel(shovel)

	robot.module.modules += new /obj/item/pickaxe/drill/cyborg/diamond(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/ddrill/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/pickaxe/drill/cyborg/diamond/drill in robot.module)
		qdel(drill)

	robot.module.modules += new /obj/item/pickaxe/drill/cyborg(robot.module)
	robot.module.modules += new /obj/item/shovel(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/soh
	name = "mining cyborg satchel of holding"
	gender = FEMALE
	desc = "Блюспейс-сумка на замену стандартной сумке для руды робота-шахтёра."
	icon_state = "cyborg_upgrade3"
	origin_tech = "engineering=4;materials=4;bluespace=4"
	require_module = TRUE
	module_type = /obj/item/robot_module/miner

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/soh/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/soh::name)
		return ..()
	return alist(
		NOMINATIVE = "блюспейс-сумка робота-шахтёра",
		GENITIVE = "блюспейс-сумки робота-шахтёра",
		DATIVE = "блюспейс-сумке робота-шахтёра",
		ACCUSATIVE = "блюспейс-сумку робота-шахтёра",
		INSTRUMENTAL = "блюспейс-сумкой робота-шахтёра",
		PREPOSITIONAL = "блюспейс-сумке робота-шахтёра",
	)

/obj/item/borg/upgrade/soh/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/is_orebag_upgraded

	for(var/obj/item/storage/bag/ore/cyborg/orebag in robot.module.modules)
		is_orebag_upgraded |= orebag.aoe
		qdel(orebag)

	var/obj/item/storage/bag/ore/holding/cyborg/ore_soh = new /obj/item/storage/bag/ore/holding/cyborg(robot.module)
	if(is_orebag_upgraded)
		ore_soh.aoe = TRUE

	robot.module.modules += ore_soh
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/soh/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/storage/bag/ore/holding/cyborg/orebag in robot.module)
		qdel(orebag)

	robot.module.modules += new /obj/item/storage/bag/ore/cyborg(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/jaunter
	name = "mining cyborg wormhole jaunter upgrade"
	desc = "Модуль для установки в робота-шахтёра экспериментального многоразового генератора червоточин, созданного компанией Ward-Takahashi GMB по заказу Nanotrasen. Создание портала расходует 10000 единиц заряда батареи и разрушает установленную бронеплиту. Генератор срабатывает автоматически при падении в пропасть и не поддерживает ручную активацию."
	icon_state = "cyborg_upgrade3"
	origin_tech = "engineering=4;materials=4;bluespace=4"
	require_module = TRUE
	module_type = /obj/item/robot_module/miner

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/jaunter/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/jaunter::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль генератора червоточин робота-шахтёра",
		GENITIVE = "модуля генератора червоточин робота-шахтёра",
		DATIVE = "модулю генератора червоточин робота-шахтёра",
		ACCUSATIVE = "модуль генератора червоточин робота-шахтёра",
		INSTRUMENTAL = "модулем генератора червоточин робота-шахтёра",
		PREPOSITIONAL = "модуле генератора червоточин робота-шахтёра",
	)

/obj/item/borg/upgrade/jaunter/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(locate(/obj/item/wormhole_jaunter/cyborg) in robot.module.modules)
		if(user)
			to_chat(user, span_warning("В этом роботе уже установлен генератор червоточин!"))
		return FALSE

	robot.module.add_module(new /obj/item/wormhole_jaunter/cyborg(robot.module))
	robot.hud_used?.update_robot_modules_display()
	return TRUE

/obj/item/borg/upgrade/jaunter/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(!robot.module)
		return TRUE

	var/obj/item/wormhole_jaunter/cyborg/jaunter = locate() in robot.module.modules
	if(jaunter)
		robot.module.modules -= jaunter
		robot.uneq_module(jaunter)
		qdel(jaunter)

	robot.module.rebuild()
	robot.hud_used?.update_robot_modules_display()
	return TRUE

/obj/item/borg/upgrade/gps
	name = "cyborg gps upgrade"
	gender = NEUTER
	desc = "Улучшенный GPS для роботов."
	icon_state = "cyborg_upgrade3"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/gps/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/gps::name)
		return ..()
	return alist(
		NOMINATIVE = "улучшение GPS робота",
		GENITIVE = "улучшения GPS робота",
		DATIVE = "улучшению GPS робота",
		ACCUSATIVE = "улучшение GPS робота",
		INSTRUMENTAL = "улучшением GPS робота",
		PREPOSITIONAL = "улучшении GPS робота",
	)

/obj/item/borg/upgrade/gps/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE
	robot.gps.upgraded = TRUE
	return TRUE

/obj/item/borg/upgrade/gps/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE
	robot.gps.upgraded = FALSE
	return TRUE

/obj/item/borg/upgrade/abductor_engi
	name = "engineering cyborg abductor upgrade"
	gender = NEUTER
	desc = "Экспериментальное улучшение, заменяющее инструменты робота-инженера на аналоги абдукторов."
	icon_state = "abductor_mod"
	origin_tech = "engineering=6;materials=6;abductor=3"
	require_module = TRUE
	module_type = /obj/item/robot_module/engineering

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/abductor_engi/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/abductor_engi::name)
		return ..()
	return alist(
		NOMINATIVE = "инопланетное улучшение робота-инженера",
		GENITIVE = "инопланетного улучшения робота-инженера",
		DATIVE = "инопланетному улучшению робота-инженера",
		ACCUSATIVE = "инопланетное улучшение робота-инженера",
		INSTRUMENTAL = "инопланетным улучшением робота-инженера",
		PREPOSITIONAL = "инопланетном улучшении робота-инженера",
	)

/obj/item/borg/upgrade/abductor_engi/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/weldingtool/largetank/cyborg/weldingtool in robot.module.modules)
		qdel(weldingtool)
	for(var/obj/item/screwdriver/cyborg/screwdriver in robot.module.modules)
		qdel(screwdriver)
	for(var/obj/item/wrench/cyborg/wrench in robot.module.modules)
		qdel(wrench)
	for(var/obj/item/crowbar/cyborg/crowbar in robot.module.modules)
		qdel(crowbar)
	for(var/obj/item/wirecutters/cyborg/wirecutters in robot.module.modules)
		qdel(wirecutters)
	for(var/obj/item/multitool/cyborg/multitool in robot.module.modules)
		qdel(multitool)

	robot.module.modules += new /obj/item/weldingtool/abductor(robot.module)
	robot.module.modules += new /obj/item/wrench/abductor(robot.module)
	robot.module.modules += new /obj/item/screwdriver/abductor(robot.module)
	robot.module.modules += new /obj/item/crowbar/abductor(robot.module)
	robot.module.modules += new /obj/item/wirecutters/abductor(robot.module)
	robot.module.modules += new /obj/item/multitool/abductor(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/abductor_engi/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/weldingtool/abductor/weldingtool in robot.module.modules)
		qdel(weldingtool)
	for(var/obj/item/screwdriver/abductor/screwdriver in robot.module.modules)
		qdel(screwdriver)
	for(var/obj/item/wrench/abductor/wrench in robot.module.modules)
		qdel(wrench)
	for(var/obj/item/crowbar/abductor/crowbar in robot.module.modules)
		qdel(crowbar)
	for(var/obj/item/wirecutters/abductor/wirecutters in robot.module.modules)
		qdel(wirecutters)
	for(var/obj/item/multitool/abductor/multitool in robot.module.modules)
		qdel(multitool)

	robot.module.modules += new /obj/item/weldingtool/abductor(robot.module)
	robot.module.modules += new /obj/item/wrench/cyborg(robot.module)
	robot.module.modules += new /obj/item/screwdriver/cyborg(robot.module)
	robot.module.modules += new /obj/item/crowbar/cyborg(robot.module)
	robot.module.modules += new /obj/item/wirecutters/cyborg(robot.module)
	robot.module.modules += new /obj/item/multitool/cyborg(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/abductor_medi
	name = "medical cyborg abductor upgrade"
	gender = NEUTER
	desc = "Экспериментальное улучшение, заменяющее инструменты робота-медика на аналоги абдукторов."
	icon_state = "abductor_mod"
	origin_tech = "biotech=6;materials=6;abductor=2"
	require_module = TRUE
	module_type = /obj/item/robot_module/medical

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/abductor_medi/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/abductor_medi::name)
		return ..()
	return alist(
		NOMINATIVE = "инопланетное улучшение робота-медика",
		GENITIVE = "инопланетного улучшения робота-медика",
		DATIVE = "инопланетному улучшению робота-медика",
		ACCUSATIVE = "инопланетное улучшение робота-медика",
		INSTRUMENTAL = "инопланетным улучшением робота-медика",
		PREPOSITIONAL = "инопланетном улучшении робота-медика",
	)

/obj/item/borg/upgrade/abductor_medi/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/scalpel/laser/laser1/scalpel in robot.module.modules)
		qdel(scalpel)
	for(var/obj/item/hemostat/hemostat in robot.module.modules)
		qdel(hemostat)
	for(var/obj/item/retractor/retractor in robot.module.modules)
		qdel(retractor)
	for(var/obj/item/bonegel/bonegel in robot.module.modules)
		qdel(bonegel)
	for(var/obj/item/FixOVein/fix_o_vein in robot.module.modules)
		qdel(fix_o_vein)
	for(var/obj/item/bonesetter/bonesetter in robot.module.modules)
		qdel(bonesetter)
	for(var/obj/item/circular_saw/circular_saw in robot.module.modules)
		qdel(circular_saw)
	for(var/obj/item/surgicaldrill/surgical_drill in robot.module.modules)
		qdel(surgical_drill)

	robot.module.modules += new /obj/item/scalpel/laser/laser3(robot.module) //no abductor laser scalpel, so next best thing.
	robot.module.modules += new /obj/item/hemostat/alien(robot.module)
	robot.module.modules += new /obj/item/retractor/alien(robot.module)
	robot.module.modules += new /obj/item/bonegel/alien(robot.module)
	robot.module.modules += new /obj/item/FixOVein/alien(robot.module)
	robot.module.modules += new /obj/item/bonesetter/alien(robot.module)
	robot.module.modules += new /obj/item/circular_saw/alien(robot.module)
	robot.module.modules += new /obj/item/surgicaldrill/alien(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/abductor_medi/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/scalpel/laser/laser3/scalpel in robot.module.modules)
		qdel(scalpel)
	for(var/obj/item/hemostat/alien/hemostat in robot.module.modules)
		qdel(hemostat)
	for(var/obj/item/retractor/alien/retractor in robot.module.modules)
		qdel(retractor)
	for(var/obj/item/bonegel/alien/bonegel in robot.module.modules)
		qdel(bonegel)
	for(var/obj/item/FixOVein/alien/fix_o_vein in robot.module.modules)
		qdel(fix_o_vein)
	for(var/obj/item/bonesetter/alien/bonesetter in robot.module.modules)
		qdel(bonesetter)
	for(var/obj/item/circular_saw/alien/circular_saw in robot.module.modules)
		qdel(circular_saw)
	for(var/obj/item/surgicaldrill/alien/surgical_drill in robot.module.modules)
		qdel(surgical_drill)

	robot.module.modules += new /obj/item/scalpel/laser/laser1(robot.module)
	robot.module.modules += new /obj/item/hemostat(robot.module)
	robot.module.modules += new /obj/item/retractor(robot.module)
	robot.module.modules += new /obj/item/bonegel(robot.module)
	robot.module.modules += new /obj/item/FixOVein(robot.module)
	robot.module.modules += new /obj/item/bonesetter(robot.module)
	robot.module.modules += new /obj/item/circular_saw(robot.module)
	robot.module.modules += new /obj/item/surgicaldrill(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/syndicate
	name = "safety override module"
	desc = "Разблокирует скрытые, более смертоносные функции робота."
	icon_state = "cyborg_upgrade3"
	origin_tech = "combat=6;materials=6"
	require_module = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/syndicate/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/syndicate::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль отключения защиты",
		GENITIVE = "модуля отключения защиты",
		DATIVE = "модулю отключения защиты",
		ACCUSATIVE = "модуль отключения защиты",
		INSTRUMENTAL = "модулем отключения защиты",
		PREPOSITIONAL = "модуле отключения защиты",
	)

/obj/item/borg/upgrade/syndicate/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	to_chat(robot, span_warning("Внимание: защитные протоколы отключены."))
	robot.weapons_unlock = TRUE
	return TRUE

/obj/item/borg/upgrade/syndicate/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	to_chat(robot, span_notice("Уведомление: защитные протоколы восстановлены."))
	robot.weapons_unlock = FALSE
	return TRUE

/obj/item/borg/upgrade/lavaproof
	name = "mining cyborg lavaproof chassis"
	gender = NEUTER
	desc = "Комплект специализированных систем охлаждения и изоляции для шасси робота-шахтёра, позволяющий выдерживать воздействие расплавленной породы."
	icon_state = "ash_plating"
	resistance_flags = LAVA_PROOF | FIRE_PROOF
	require_module = TRUE
	module_type = /obj/item/robot_module/miner

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/lavaproof/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/lavaproof::name)
		return ..()
	return alist(
		NOMINATIVE = "лавостойкое шасси робота-шахтёра",
		GENITIVE = "лавостойкого шасси робота-шахтёра",
		DATIVE = "лавостойкому шасси робота-шахтёра",
		ACCUSATIVE = "лавостойкое шасси робота-шахтёра",
		INSTRUMENTAL = "лавостойким шасси робота-шахтёра",
		PREPOSITIONAL = "лавостойком шасси робота-шахтёра",
	)

/obj/item/borg/upgrade/lavaproof/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	ADD_TRAIT(robot, TRAIT_LAVA_IMMUNE, ROBOT_TRAIT)
	return TRUE

/obj/item/borg/upgrade/lavaproof/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	REMOVE_TRAIT(robot, TRAIT_LAVA_IMMUNE, ROBOT_TRAIT)
	return TRUE

/obj/item/borg/upgrade/selfrepair
	name = "self-repair module"
	desc = "Постепенно восстанавливает повреждения робота."
	icon_state = "cyborg_upgrade5"
	require_module = TRUE
	var/repair_amount = -1
	var/repair_tick = TRUE
	var/on = FALSE
	var/powercost = 10
	var/mob/living/silicon/robot/cyborg
	var/datum/action/toggle_action

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/selfrepair/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/selfrepair::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль саморемонта",
		GENITIVE = "модуля саморемонта",
		DATIVE = "модулю саморемонта",
		ACCUSATIVE = "модуль саморемонта",
		INSTRUMENTAL = "модулем саморемонта",
		PREPOSITIONAL = "модуле саморемонта",
	)

/obj/item/borg/upgrade/selfrepair/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	icon_state = "selfrepair_off"
	cyborg = robot
	toggle_action = new /datum/action/item_action/toggle(src)
	toggle_action.Grant(robot)
	return TRUE

/obj/item/borg/upgrade/selfrepair/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	cyborg = null
	toggle_action.Remove(robot)
	QDEL_NULL(toggle_action)
	STOP_PROCESSING(SSobj, src)
	if(!QDELETED(src))
		qdel(src)
	return TRUE

/obj/item/borg/upgrade/selfrepair/Destroy()
	on = FALSE
	return ..()

/obj/item/borg/upgrade/selfrepair/ui_action_click(mob/user, datum/action/action, leftclick)
	on = !on
	if(on)
		to_chat(cyborg, span_notice("Вы активируете модуль саморемонта."))
		activate_sr()
	else
		to_chat(cyborg, span_notice("Вы отключаете модуль саморемонта."))
		deactivate_sr()
	update_icon(UPDATE_ICON_STATE)

/obj/item/borg/upgrade/selfrepair/update_icon_state()
	if(cyborg)
		icon_state = "selfrepair_[on ? "on" : "off"]"
		for(var/datum/action/action as anything in actions)
			action.UpdateButtonIcon()
	else
		icon_state = "cyborg_upgrade5"

/obj/item/borg/upgrade/selfrepair/proc/activate_sr()
	START_PROCESSING(SSobj, src)
	on = TRUE
	balloon_alert(cyborg, "саморемонт начат")
	update_icon(UPDATE_ICON_STATE)

/obj/item/borg/upgrade/selfrepair/proc/deactivate_sr()
	STOP_PROCESSING(SSobj, src)
	on = FALSE
	balloon_alert(cyborg, "саморемонт остановлен")
	update_icon(UPDATE_ICON_STATE)

/obj/item/borg/upgrade/selfrepair/process()
	if(!repair_tick)
		repair_tick = TRUE
		return

	if(cyborg && (cyborg.stat != DEAD) && on)
		if(!cyborg.cell)
			deactivate_sr()
			return

		if(cyborg.cell.charge < powercost * 2)
			balloon_alert(cyborg, "недостаточно энергии для саморемонта")
			deactivate_sr()
			return

		if(cyborg.health < cyborg.maxHealth)
			if(cyborg.health < 0)
				repair_amount = 2.5
				powercost = 30
			else
				repair_amount = 1
				powercost = 10
			cyborg.heal_overall_damage(repair_amount, repair_amount)
			cyborg.cell.use(powercost)
		else
			cyborg.cell.use(5)

		repair_tick = FALSE
		return

	deactivate_sr()

/obj/item/borg/upgrade/storageincreaser
	name = "storage increaser"
	desc = "Расширяет объём хранилища медикаментов робота с помощью блюспейс-технологий."
	icon_state = "cyborg_upgrade2"
	origin_tech = "bluespace=4;materials=5;engineering=3"
	require_module = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/storageincreaser/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/storageincreaser::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль расширения хранилища",
		GENITIVE = "модуля расширения хранилища",
		DATIVE = "модулю расширения хранилища",
		ACCUSATIVE = "модуль расширения хранилища",
		INSTRUMENTAL = "модулем расширения хранилища",
		PREPOSITIONAL = "модуле расширения хранилища",
	)

/obj/item/borg/upgrade/storageincreaser/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(istype(robot.module, /obj/item/robot_module/miner))
		var/obj/item/storage/bag/kaboom/cyborg/satchel = robot.module.emag
		satchel.storage_slots = 15
		satchel.upgraded = TRUE
		robot.module.emag = satchel
		robot.module.emag.update_icon(UPDATE_ICON_STATE)

	if(istype(robot.module, /obj/item/robot_module/janitor))
		for(var/obj/item/storage/bag/trash/cyborg/bag in robot.module.modules)
			qdel(bag)

		robot.module.modules += new /obj/item/storage/bag/trash/bluespace/cyborg(robot.module)
		robot.module.rebuild()

	for(var/datum/robot_energy_storage/energy_storage in robot.module.storages)
		energy_storage.max_energy *= 3
		energy_storage.recharge_rate *= 2
		energy_storage.energy = energy_storage.max_energy
	return TRUE

/obj/item/borg/upgrade/storageincreaser/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(istype(robot.module, /obj/item/robot_module/miner))
		var/obj/item/storage/bag/kaboom/cyborg/satchel = robot.module.emag
		satchel.storage_slots = 5
		satchel.upgraded = FALSE
		robot.module.emag = satchel
		robot.module.emag.update_icon(UPDATE_ICON_STATE)

	if(istype(robot.module, /obj/item/robot_module/janitor))
		for(var/obj/item/storage/bag/trash/bluespace/cyborg/bag in robot.module.modules)
			qdel(bag)

		robot.module.modules += new /obj/item/storage/bag/trash/cyborg(robot.module)
		robot.module.rebuild()

	for(var/datum/robot_energy_storage/energy_storage in robot.module.storages)
		energy_storage.max_energy = initial(energy_storage.max_energy)
		energy_storage.recharge_rate = initial(energy_storage.recharge_rate)
		energy_storage.energy = initial(energy_storage.max_energy)
	return TRUE

/obj/item/borg/upgrade/hypospray
	name = "cyborg hypospray upgrade"
	gender = NEUTER
	desc = "Добавляет новые вещества и заменяет некоторые имеющиеся более эффективными."
	icon_state = "cyborg_upgrade2"
	origin_tech = "biotech=6;materials=5"
	require_module = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/hypospray/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/hypospray::name)
		return ..()
	return alist(
		NOMINATIVE = "улучшение гипоспрея робота",
		GENITIVE = "улучшения гипоспрея робота",
		DATIVE = "улучшению гипоспрея робота",
		ACCUSATIVE = "улучшение гипоспрея робота",
		INSTRUMENTAL = "улучшением гипоспрея робота",
		PREPOSITIONAL = "улучшении гипоспрея робота",
	)

/obj/item/borg/upgrade/hypospray/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/list/hypos_to_add = list()
	for(var/obj/item/reagent_containers/borghypo/hypospray in robot.module.modules)
		if(hypospray.upgrade_path)
			var/obj/item/reagent_containers/borghypo/borghypo = new hypospray.upgrade_path(robot.module)
			borghypo.bypass_protection = hypospray.bypass_protection
			qdel(hypospray)
			hypos_to_add += borghypo

	for(var/hypo in hypos_to_add)
		var/obj/item/reagent_containers/borghypo/hypospray = hypo
		robot.module.modules += hypospray

	if(length(hypos_to_add))
		robot.module.rebuild()
		return TRUE

	to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("у робота нет гипоспрея!")]")
	return FALSE

/obj/item/borg/upgrade/hypospray/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE
	var/obj/item/reagent_containers/borghypo/basic/upgraded/borghypo_basic = locate() in robot.module.modules
	if(borghypo_basic)
		var/obj/item/reagent_containers/borghypo/basic/hypo = new /obj/item/reagent_containers/borghypo/basic(robot.module)
		robot.module.modules += hypo
		hypo.bypass_protection = borghypo_basic.bypass_protection
		qdel(borghypo_basic)
		robot.module.rebuild()
		return TRUE

	var/obj/item/reagent_containers/borghypo/upgraded/borghypo = locate() in robot.module.modules
	if(borghypo)
		var/obj/item/reagent_containers/borghypo/hypo = new /obj/item/reagent_containers/borghypo(robot.module)
		robot.module.modules += hypo
		hypo.bypass_protection = borghypo.bypass_protection
		qdel(borghypo)
		robot.module.rebuild()
		return TRUE

	return FALSE

/obj/item/borg/upgrade/hypospray_pierce
	name = "cyborg hypospray advanced injector"
	desc = "Оснащает гипоспрей робота усовершенствованным инъектором, способным проникать через плотные ткани и материалы."
	icon_state = "cyborg_upgrade2"
	origin_tech = "materials=4;biotech=5;engineering=5"
	require_module = TRUE

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/hypospray_pierce/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/hypospray_pierce::name)
		return ..()
	return alist(
		NOMINATIVE = "усовершенствованный инъектор гипоспрея робота",
		GENITIVE = "усовершенствованного инъектора гипоспрея робота",
		DATIVE = "усовершенствованному инъектору гипоспрея робота",
		ACCUSATIVE = "усовершенствованный инъектор гипоспрея робота",
		INSTRUMENTAL = "усовершенствованным инъектором гипоспрея робота",
		PREPOSITIONAL = "усовершенствованном инъекторе гипоспрея робота",
	)

/obj/item/borg/upgrade/hypospray_pierce/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/was_upgraded = FALSE
	for(var/obj/item/reagent_containers/borghypo/hypo in robot.module.modules)
		if(hypo.bypass_protection)
			continue
		hypo.bypass_protection = TRUE
		was_upgraded = TRUE

	if(!was_upgraded)
		to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("у робота нет гипоспрея, который можно улучшить!")]")
		return FALSE

	return TRUE

/obj/item/borg/upgrade/hypospray_pierce/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/was_deactivated = FALSE
	for(var/obj/item/reagent_containers/borghypo/hypo in robot.module.modules)
		hypo.bypass_protection = initial(hypo.bypass_protection)
		was_deactivated = TRUE

	if(!was_deactivated)
		return FALSE

	return TRUE

/obj/item/borg/upgrade/mitocholide_spray
	name = "medical cyborg mitocholide spray upgrade"
	desc = "Устанавливаемый модуль для роботов-медиков, добавляющий встроенный герметичный распылитель с митоколидом."
	icon_state = "cyborg_upgrade2"
	origin_tech = "biotech=5;materials=5;engineering=4"
	require_module = TRUE
	module_type = /obj/item/robot_module/medical

/obj/item/borg/upgrade/mitocholide_spray/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/mitocholide_spray::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль распылителя митоколида",
		GENITIVE = "модуля распылителя митоколида",
		DATIVE = "модулю распылителя митоколида",
		ACCUSATIVE = "модуль распылителя митоколида",
		INSTRUMENTAL = "модулем распылителя митоколида",
		PREPOSITIONAL = "модуле распылителя митоколида",
	)

/obj/item/borg/upgrade/mitocholide_spray/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	if(locate(/obj/item/reagent_containers/spray/mitocholide) in robot.module.modules)
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("в этом юните уже установлен распылитель митоколида!")]")
		return FALSE

	robot.module.add_module(new /obj/item/reagent_containers/spray/mitocholide(robot.module))
	return TRUE

/obj/item/borg/upgrade/mitocholide_spray/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..() || !robot.module)
		return FALSE

	for(var/obj/item/reagent_containers/spray/mitocholide/spray in robot.module.modules.Copy())
		if(spray in list(robot.module_state_1, robot.module_state_2, robot.module_state_3))
			robot.uneq_module(spray)
		qdel(spray)

	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/syndie_rcd
	name = "Syndicate cyborg RCD upgrade"
	gender = NEUTER
	desc = "Экспериментальное улучшение, заменяющее УБС робота на версию Синдиката."
	icon_state = "syndicate_cyborg_upgrade"
	origin_tech = "engineering=6;materials=6;syndicate=5"

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/syndie_rcd/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/syndie_rcd::name)
		return ..()
	return alist(
		NOMINATIVE = "улучшение УБС робота Синдиката",
		GENITIVE = "улучшения УБС робота Синдиката",
		DATIVE = "улучшению УБС робота Синдиката",
		ACCUSATIVE = "улучшение УБС робота Синдиката",
		INSTRUMENTAL = "улучшением УБС робота Синдиката",
		PREPOSITIONAL = "улучшении УБС робота Синдиката",
	)

/obj/item/borg/upgrade/syndie_rcd/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/obj/item/rcd/borg/borg_rcd = locate() in robot.module.modules
	if(!borg_rcd)
		if(user)
			to_chat(user, "[span_danger("ОШИБКА УСТАНОВКИ УЛУЧШЕНИЯ: ")]" + "[span_notice("у робота нет УБС!")]")
		return FALSE

	for(borg_rcd in robot.module.modules)
		qdel(borg_rcd)

	robot.module.modules += new /obj/item/rcd/syndicate/borg(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/syndie_rcd/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/obj/item/rcd/syndicate/borg/borg_rcd = locate() in robot.module.modules
	if(!borg_rcd)
		return FALSE

	for(borg_rcd in robot.module.modules)
		qdel(borg_rcd)

	robot.module.modules += new /obj/item/rcd/borg(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/bs_beaker
	name = "blue space beaker"
	desc = "Блюспейс-стакан для сервисного робота."
	icon_state = "cyborg_upgrade3"
	origin_tech = "bluespace=4;materials=5"
	require_module = TRUE
	module_type = /obj/item/robot_module/butler

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/bs_beaker/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/bs_beaker::name)
		return ..()
	return alist(
		NOMINATIVE = "блюспейс-стакан сервисного робота",
		GENITIVE = "блюспейс-стакана сервисного робота",
		DATIVE = "блюспейс-стакану сервисного робота",
		ACCUSATIVE = "блюспейс-стакан сервисного робота",
		INSTRUMENTAL = "блюспейс-стаканом сервисного робота",
		PREPOSITIONAL = "блюспейс-стакане сервисного робота",
	)

/obj/item/borg/upgrade/bs_beaker/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/reagent_containers/cup/bucket/container in robot.module.modules)
		qdel(container)

	robot.module.modules += new /obj/item/reagent_containers/cup/beaker/bluespace(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/bs_beaker/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/reagent_containers/cup/beaker/bluespace/container2 in robot.module)
		qdel(container2)

	robot.module.modules += new /obj/item/reagent_containers/cup/bucket(robot.module)
	robot.module.rebuild()
	return TRUE

/obj/item/borg/upgrade/mounted_seat
	name = "robotic mounted seat module"
	desc = "Встроенное сиденье, позволяющее окружающим ездить на роботе."
	icon_state = "seat_module"
	require_module = TRUE
	origin_tech = "engineering=3;materials=3;"
	var/datum/action/innate/toggle_seat/toggle_action = new
	var/datum/action/innate/launch_riders/launch_action = new

/obj/item/borg/upgrade/mounted_seat/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/mounted_seat::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль встроенного сиденья",
		GENITIVE = "модуля встроенного сиденья",
		DATIVE = "модулю встроенного сиденья",
		ACCUSATIVE = "модуль встроенного сиденья",
		INSTRUMENTAL = "модулем встроенного сиденья",
		PREPOSITIONAL = "модуле встроенного сиденья",
	)

/obj/item/borg/upgrade/mounted_seat/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		if(user)
			balloon_alert(user, "нет эффекта!")
		return FALSE
	obj_flags |= EMAGGED
	if(user)
		balloon_alert(user, "регуляторы мощности взломаны!")
	return TRUE

/obj/item/borg/upgrade/mounted_seat/action(mob/living/silicon/robot/robot)
	if(!..())
		return FALSE

	robot.AddElement(/datum/element/ridable, /datum/component/riding/creature/cyborg)
	toggle_action.Grant(robot, src)
	if(obj_flags & EMAGGED)
		launch_action.Grant(robot, src)
	return TRUE

/obj/item/borg/upgrade/mounted_seat/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	robot.RemoveElement(/datum/element/ridable, /datum/component/riding/creature/cyborg)
	toggle_action.Remove(robot, src)
	launch_action.Remove(robot, src) //REMOVE IT!!!
	return TRUE

/datum/action/innate/toggle_seat
	name = "Выдвинуть/задвинуть cидение"
	desc = "Переключите режим своего встроенного сиденья."
	button_icon_state = "seat_on"

/datum/action/innate/toggle_seat/Activate()
	if(!isrobot(usr))
		return

	var/mob/living/silicon/robot/robot = usr
	robot.toggle_seat()

	button_icon_state = robot.can_buckle ? "seat_on" : "seat_off"
	UpdateButtonIcon()

/datum/action/innate/launch_riders
	name = "Выкинуть всех пассажиров"
	desc = "Скидывает пассажиров, сидящих на Вашем сиденье."
	button_icon_state = "launch_riders"

/datum/action/innate/launch_riders/Activate()
	if(!isrobot(usr))
		return

	var/mob/living/silicon/robot/robot = usr
	robot.eject_riders_harmfull()

/obj/item/borg/upgrade/mounted_seat/pre_emaged
	name = "VERY STRANGE robotic mounted seat module"
	obj_flags = parent_type::obj_flags|EMAGGED

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/borg/upgrade/mounted_seat/pre_emaged/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/mounted_seat/pre_emaged::name)
		return ..()
	return alist(
		NOMINATIVE = "очень странный модуль встроенного сиденья",
		GENITIVE = "очень странного модуля встроенного сиденья",
		DATIVE = "очень странному модулю встроенного сиденья",
		ACCUSATIVE = "очень странный модуль встроенного сиденья",
		INSTRUMENTAL = "очень странным модулем встроенного сиденья",
		PREPOSITIONAL = "очень странном модуле встроенного сиденья",
	)

/obj/item/borg/upgrade/abductor_jani
	name = "janitorial cyborg abductor upgrade"
	gender = NEUTER
	desc = "Экспериментальное улучшение, заменяющее инструменты робота-уборщика на инопланетные версии."
	icon_state = "abductor_mod"
	origin_tech = "biotech=6;materials=6;abductor=2"
	materials = list(MAT_METAL = 10000, MAT_SILVER = 7500, MAT_PLASMA = 2500, MAT_TITANIUM = 7500, MAT_DIAMOND = 5000) //Base abductor jani tools *5
	require_module = TRUE
	module_type = /obj/item/robot_module/janitor

/obj/item/borg/upgrade/abductor_jani/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/abductor_jani::name)
		return ..()
	return alist(
		NOMINATIVE = "инопланетное улучшение робота-уборщика",
		GENITIVE = "инопланетного улучшения робота-уборщика",
		DATIVE = "инопланетному улучшению робота-уборщика",
		ACCUSATIVE = "инопланетное улучшение робота-уборщика",
		INSTRUMENTAL = "инопланетным улучшением робота-уборщика",
		PREPOSITIONAL = "инопланетном улучшении робота-уборщика",
	)

/obj/item/borg/upgrade/abductor_jani/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	for(var/obj/item/mop/advanced/cyborg/mop in robot.module.modules)
		qdel(mop)
	for(var/obj/item/soap/soap in robot.module.modules)
		qdel(soap)
	for(var/obj/item/lightreplacer/cyborg/lightreplacer in robot.module.modules)
		qdel(lightreplacer)
	for(var/obj/item/melee/flyswatter/flyswatter in robot.module.modules)
		qdel(flyswatter)
	for(var/obj/item/reagent_containers/spray/cleaner/spray in robot.module.modules)
		qdel(spray)

	robot.module.modules += new /obj/item/mop/advanced/abductor(robot.module)
	robot.module.modules += new /obj/item/soap/syndie/abductor(robot.module)
	robot.module.modules += new /obj/item/lightreplacer/bluespace/abductor(robot.module)
	robot.module.modules += new /obj/item/melee/flyswatter/abductor(robot.module)
	robot.module.modules += new /obj/item/reagent_containers/spray/cleaner/safety/abductor(robot.module)
	robot.module.rebuild()
	return TRUE


/obj/item/borg/upgrade/ai
	name = "B.O.R.I.S. module"
	desc = "Модуль Блюспейс Ориентированной Роботической Искусственной Сети. При установке в робота, позволяет ИИ управлять им напрямую."
	icon_state = "r_boris"

/obj/item/borg/upgrade/ai/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/ai::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль Б.О.Р.И.С.",
		GENITIVE = "модуля Б.О.Р.И.С.",
		DATIVE = "модулю Б.О.Р.И.С.",
		ACCUSATIVE = "модуль Б.О.Р.И.С.",
		INSTRUMENTAL = "модулем Б.О.Р.И.С.",
		PREPOSITIONAL = "модуле Б.О.Р.И.С.",
	)

/obj/item/borg/upgrade/ai/action(mob/living/silicon/robot/robot, mob/living/user = usr)
	. = ..()
	if(!.)
		return .
	if(robot.key)
		to_chat(user, span_warning("Зафиксированы активные вычислительные процессы. Подключение невозможно."))
		return FALSE
	robot.make_shell(src)

/obj/item/borg/upgrade/ai/deactivate(mob/living/silicon/robot/robot, mob/living/user = usr)
	if(!..())
		return FALSE

	robot.undeploy()
	robot.revert_shell()
	return TRUE

/obj/item/borg/upgrade/borg_mining_sat_upgr
	name = "mining cyborg satchel upgrade"
	desc = "Магнитное улучшение сумки для руды, позволяющее собирать руду в области 3 на 3."
	icon_state = "cyborg_upgrade3"
	origin_tech = "magnets=3,materials=3;engineering=2"
	require_module = TRUE
	module_type = /obj/item/robot_module/miner

/obj/item/borg/upgrade/borg_mining_sat_upgr/get_ru_names()
	if(initial(name) != /obj/item/borg/upgrade/borg_mining_sat_upgr::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль рудного магнита",
		GENITIVE = "модуля рудного магнита",
		DATIVE = "модулю рудного магнита",
		ACCUSATIVE = "модуль рудного магнита",
		INSTRUMENTAL = "модулем рудного магнита",
		PREPOSITIONAL = "модуле рудного магнита",
	)

/obj/item/borg/upgrade/borg_mining_sat_upgr/action(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/changed = FALSE

	for(var/obj/item/storage/bag/ore/mining_satchel in robot.module.modules)
		mining_satchel.aoe = TRUE
		changed = TRUE

	return changed

/obj/item/borg/upgrade/borg_mining_sat_upgr/deactivate(mob/living/silicon/robot/robot, mob/user)
	if(!..())
		return FALSE

	var/changed = FALSE

	for(var/obj/item/storage/bag/ore/mining_satchel in robot.module.modules)
		mining_satchel.aoe = FALSE
		changed = TRUE

	return changed
