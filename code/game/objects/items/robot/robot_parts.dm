/obj/item/robot_parts
	name = "robot parts"
	gender = PLURAL
	icon = 'icons/obj/robot_parts.dmi'
	item_state = "buildpipe"
	icon_state = "blank"
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	var/list/part = null
	var/model_info = "Unbranded"

/// Preserve custom part names while allowing the standard generated robot-part label.
/obj/item/robot_parts/get_ru_names_cached()
	if(name != initial(name) && name != "robot [initial(name)]" && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/get_ru_names()
	if(initial(name) != /obj/item/robot_parts::name)
		return ..()
	return alist(
		NOMINATIVE = "детали робота",
		GENITIVE = "деталей робота",
		DATIVE = "деталям робота",
		ACCUSATIVE = "детали робота",
		INSTRUMENTAL = "деталями робота",
		PREPOSITIONAL = "деталях робота",
	)

/obj/item/robot_parts/Initialize(mapload, model)
	. = ..()
	if(model_info && model)
		model_info = model
		var/datum/robolimb/R = GLOB.all_robolimbs[model]
		if(R)
			if(length(get_ru_names_cached()))
				set_ru_names_suffix(" ([R.company])")
			name = "[R.company] [initial(name)]"
			desc = "[R.desc]"
			if(icon_exists(R.icon, icon_state))
				icon = R.icon
	else
		name = "robot [initial(name)]"
	AddComponent(/datum/component/surgery_initiator/limb, forced_surgery = /datum/surgery/attach_robotic_limb)

/obj/item/robot_parts/attack_self(mob/user)
	var/choice = tgui_input_list(user, "Выберите производителя конечности", "Выбор производителя конечности", GLOB.selectable_robolimbs)
	if(!choice)
		return
	if(loc != user)
		return
	model_info = choice
	to_chat(usr, span_notice("Вы выбираете модель конечности от [choice]."))

/obj/item/robot_parts/l_arm
	name = "left arm"
	gender = FEMALE
	desc = "Каркас конечности, покрытый псевдомышцами и оболочкой с низкой электропроводностью."
	icon_state = "l_arm"
	part = list(BODY_ZONE_L_ARM, BODY_ZONE_PRECISE_L_HAND)

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/l_arm/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/l_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "левая рука робота",
		GENITIVE = "левой руки робота",
		DATIVE = "левой руке робота",
		ACCUSATIVE = "левую руку робота",
		INSTRUMENTAL = "левой рукой робота",
		PREPOSITIONAL = "левой руке робота",
	)

/obj/item/robot_parts/r_arm
	name = "right arm"
	gender = FEMALE
	desc = "Каркас конечности, покрытый псевдомышцами и оболочкой с низкой электропроводностью."
	icon_state = "r_arm"
	part = list(BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_R_HAND)

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/r_arm/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/r_arm::name)
		return ..()
	return alist(
		NOMINATIVE = "правая рука робота",
		GENITIVE = "правой руки робота",
		DATIVE = "правой руке робота",
		ACCUSATIVE = "правую руку робота",
		INSTRUMENTAL = "правой рукой робота",
		PREPOSITIONAL = "правой руке робота",
	)

/obj/item/robot_parts/l_leg
	name = "left leg"
	gender = FEMALE
	desc = "Каркас конечности, покрытый псевдомышцами и оболочкой с низкой электропроводностью."
	icon_state = "l_leg"
	part = list(BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT)

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/l_leg/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/l_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "левая нога робота",
		GENITIVE = "левой ноги робота",
		DATIVE = "левой ноге робота",
		ACCUSATIVE = "левую ногу робота",
		INSTRUMENTAL = "левой ногой робота",
		PREPOSITIONAL = "левой ноге робота",
	)

/obj/item/robot_parts/r_leg
	name = "right leg"
	gender = FEMALE
	desc = "Каркас конечности, покрытый псевдомышцами и оболочкой с низкой электропроводностью."
	icon_state = "r_leg"
	part = list(BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT)

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/r_leg/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/r_leg::name)
		return ..()
	return alist(
		NOMINATIVE = "правая нога робота",
		GENITIVE = "правой ноги робота",
		DATIVE = "правой ноге робота",
		ACCUSATIVE = "правую ногу робота",
		INSTRUMENTAL = "правой ногой робота",
		PREPOSITIONAL = "правой ноге робота",
	)

/obj/item/robot_parts/chest
	name = "torso"
	gender = MALE
	desc = "Усиленный корпус с логическими платами робота и отсеком для стандартной батареи."
	icon_state = "chest"
	part = list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_CHEST)
	var/wired = FALSE
	var/obj/item/stock_parts/cell/cell = null

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/chest/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/chest::name)
		return ..()
	return alist(
		NOMINATIVE = "торс робота",
		GENITIVE = "торса робота",
		DATIVE = "торсу робота",
		ACCUSATIVE = "торс робота",
		INSTRUMENTAL = "торсом робота",
		PREPOSITIONAL = "торсе робота",
	)

/obj/item/robot_parts/chest/Destroy()
	QDEL_NULL(cell)
	return ..()

/obj/item/robot_parts/head
	name = "head"
	gender = FEMALE
	desc = "Стандартный усиленный корпус для мозга с нейронным разъёмом для подключения к позвоночнику и шарнирными креплениями датчиков."
	icon_state = "head"
	part = list(BODY_ZONE_HEAD)
	var/obj/item/flash/flash1 = null
	var/obj/item/flash/flash2 = null

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/head/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/head::name)
		return ..()
	return alist(
		NOMINATIVE = "голова робота",
		GENITIVE = "головы робота",
		DATIVE = "голове робота",
		ACCUSATIVE = "голову робота",
		INSTRUMENTAL = "головой робота",
		PREPOSITIONAL = "голове робота",
	)

/obj/item/robot_parts/head/Destroy()
	QDEL_NULL(flash1)
	QDEL_NULL(flash2)
	return ..()

/obj/item/robot_parts/robot_suit
	name = "endoskeleton"
	gender = MALE
	desc = "Сложный металлический каркас со стандартными разъёмами для конечностей и креплениями псевдомышц."
	icon_state = "robo_suit"
	model_info = null
	var/obj/item/robot_parts/l_arm/l_arm = null
	var/obj/item/robot_parts/r_arm/r_arm = null
	var/obj/item/robot_parts/l_leg/l_leg = null
	var/obj/item/robot_parts/r_leg/r_leg = null
	var/obj/item/robot_parts/chest/chest = null
	var/obj/item/robot_parts/head/head = null

	var/created_name = ""
	var/mob/living/silicon/ai/forced_ai
	var/locomotion = 1
	var/lawsync = 1
	var/aisync = 1
	var/panel_locked = 1

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/robot_parts/robot_suit/get_ru_names()
	if(initial(name) != /obj/item/robot_parts/robot_suit::name)
		return ..()
	return alist(
		NOMINATIVE = "эндоскелет робота",
		GENITIVE = "эндоскелета робота",
		DATIVE = "эндоскелету робота",
		ACCUSATIVE = "эндоскелет робота",
		INSTRUMENTAL = "эндоскелетом робота",
		PREPOSITIONAL = "эндоскелете робота",
	)

/obj/item/robot_parts/robot_suit/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/robot_parts/robot_suit/Destroy()
	QDEL_NULL(l_arm)
	QDEL_NULL(r_arm)
	QDEL_NULL(l_leg)
	QDEL_NULL(r_leg)
	QDEL_NULL(chest)
	QDEL_NULL(head)
	forced_ai = null
	return ..()

/obj/item/robot_parts/robot_suit/attack_self(mob/user)
	return

/obj/item/robot_parts/robot_suit/update_overlays()
	. = ..()
	if(l_arm)
		. += "l_arm+o"
	if(r_arm)
		. += "r_arm+o"
	if(chest)
		. += "chest+o"
	if(l_leg)
		. += "l_leg+o"
	if(r_leg)
		. += "r_leg+o"
	if(head)
		. += "head+o"

/obj/item/robot_parts/robot_suit/proc/check_completion()
	if(l_arm && r_arm)
		if(l_leg && r_leg)
			if(chest && head)
				SSblackbox.record_feedback("amount", "cyborg_frames_built", 1)
				return TRUE
	return FALSE

/obj/item/robot_parts/robot_suit/proc/install_cell(mob/living/silicon/robot/target)
	var/datum/robot_component/cell_component = target.components["power cell"]
	cell_component.install(chest.cell)
	chest.cell = null

/obj/item/robot_parts/robot_suit/proc/check_locomotion(mob/living/silicon/robot/target)
	if(locomotion)
		return
	target.set_lockcharge(TRUE)
	to_chat(target, span_warning("Ошибка: сервоприводы не отвечают."))

/obj/item/robot_parts/robot_suit/proc/check_lawsync()
	if(!aisync)
		lawsync = FALSE
	if(obj_flags & EMAGGED)
		aisync = FALSE
		lawsync = FALSE

/obj/item/robot_parts/robot_suit/proc/get_new_laws(obj/item/mmi/new_mmi)
	if(new_mmi.syndicate)	// ffs
		aisync = FALSE
		lawsync = FALSE
		return new /datum/ai_laws/syndicate_override
	if(new_mmi.ninja)
		aisync = FALSE
		lawsync = FALSE
		return new /datum/ai_laws/ninja_override
	if(new_mmi.clock)
		aisync = FALSE
		lawsync = FALSE
		return new /datum/ai_laws/ratvar

/obj/item/robot_parts/robot_suit/proc/apply_debug_stats(mob/living/silicon/robot/target)
		target.custom_name = created_name
		target.rename_character(target.real_name, target.get_default_name())
		target.locked = panel_locked

/obj/item/robot_parts/robot_suit/proc/give_new_laws(mob/living/silicon/robot/target, datum/ai_laws/laws_to_give)
	if(laws_to_give)
		target.laws = laws_to_give
		return
	if(lawsync)
		return
	target.lawupdate = FALSE
	target.make_laws()

/obj/item/robot_parts/robot_suit/proc/check_special_role(obj/item/mmi/mmi, mob/living/silicon/robot/target, mob/living/user)
	if(mmi.greet(target) && !target.mind.special_role)
		return
	target.mind.store_memory("Как робот, вы обязаны прежде всего подчиняться своим кремниевым законам и управляющему ИИ. Для ваших целей вы будете считаться погибшим.")
	to_chat(target, span_userdanger("Вы стали роботом!"))
	to_chat(target, span_danger("Вы обязаны прежде всего подчиняться своим кремниевым законам и управляющему ИИ. Для ваших целей вы будете считаться погибшим."))

/obj/item/robot_parts/robot_suit/proc/process_clocker_cyborg(mob/living/silicon/robot/target)
	if(!target.mmi.clock) // so robots created from vessel have magic
		return
	target.UnlinkSelf()
	SSticker.mode.add_clock_actions(target.mind)

/obj/item/robot_parts/robot_suit/proc/process_job_task(mob/living/target)
	var/datum/job_objective/make_cyborg/task = target.mind.findJobTask(/datum/job_objective/make_cyborg)
	if(!istype(task))
		return
	task.unit_completed()

/obj/item/robot_parts/robot_suit/multitool_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!check_completion())
		to_chat(user, span_warning("Перед отладкой необходимо собрать эндоскелет!"))
		return .
	Interact(user)

/obj/item/robot_parts/robot_suit/attackby(obj/item/I, mob/living/user, params)
	if(is_pen(I))
		to_chat(user, span_warning("Для переименования [declent_ru(GENITIVE)] необходим мультитул!"))
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/stack/sheet/metal) && !l_arm && !r_arm && !l_leg && !r_leg && !chest && !head)
		add_fingerprint(user)
		var/obj/item/stack/sheet/metal/metal = I
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(!metal.use(1))
			to_chat(user, span_warning("Для продолжения сборки нужен один лист металла."))
			return ATTACK_CHAIN_PROCEED
		var/obj/item/bot_assembly/ed209_assembly/ed209_assembly = new(drop_location())
		qdel(src)
		to_chat(user, span_notice("Вы подготавливаете каркас боевого робота."))
		user.put_in_hands(ed209_assembly, ignore_anim = FALSE)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/robot_parts/l_leg))
		add_fingerprint(user)
		if(l_leg)
			to_chat(user, span_warning("[DECLENT_RU_CAP(l_leg, NOMINATIVE)] уже установлен[GEND_A_O_Y(l_leg)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		l_leg = I
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/robot_parts/r_leg))
		add_fingerprint(user)
		if(r_leg)
			to_chat(user, span_warning("[DECLENT_RU_CAP(r_leg, NOMINATIVE)] уже установлен[GEND_A_O_Y(r_leg)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		r_leg = I
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/robot_parts/l_arm))
		add_fingerprint(user)
		if(l_arm)
			to_chat(user, span_warning("[DECLENT_RU_CAP(l_arm, NOMINATIVE)] уже установлен[GEND_A_O_Y(l_arm)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		l_arm = I
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/robot_parts/r_arm))
		add_fingerprint(user)
		if(r_arm)
			to_chat(user, span_warning("[DECLENT_RU_CAP(r_arm, NOMINATIVE)] уже установлен[GEND_A_O_Y(r_arm)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		r_arm = I
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/robot_parts/chest))
		add_fingerprint(user)
		if(chest)
			to_chat(user, span_warning("[DECLENT_RU_CAP(chest, NOMINATIVE)] уже установлен[GEND_A_O_Y(chest)]."))
			return ATTACK_CHAIN_PROCEED
		var/obj/item/robot_parts/chest/new_chest = I
		if(!new_chest.wired)
			to_chat(user, span_warning("Сначала необходимо подключить проводку к [new_chest.declent_ru(DATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!new_chest.cell)
			to_chat(user, span_warning("Сначала необходимо установить батарею в [new_chest.declent_ru(ACCUSATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(new_chest, src))
			return ..()
		chest = new_chest
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/robot_parts/head))
		add_fingerprint(user)
		if(head)
			to_chat(user, span_warning("[DECLENT_RU_CAP(head, NOMINATIVE)] уже установлен[GEND_A_O_Y(head)]."))
			return ATTACK_CHAIN_PROCEED
		var/obj/item/robot_parts/head/new_head = I
		if(!new_head.flash1 || !new_head.flash2)
			to_chat(user, span_warning("Сначала необходимо установить два флешера в [new_head.declent_ru(ACCUSATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(new_head, src))
			return ..()
		head = new_head
		update_icon(UPDATE_OVERLAYS)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/borg/upgrade/ai))

		. = ATTACK_CHAIN_PROCEED
		add_fingerprint(user)
		var/obj/item/borg/upgrade/ai/module = I
		if(!check_completion())
			to_chat(user, span_warning("Модуль Б.О.Р.И.С. необходимо устанавливать в последнюю очередь!"))
			return .

		if(!isturf(loc))
			to_chat(user, span_warning("Для точной установки [module.declent_ru(GENITIVE)] каркас должен стоять на полу."))
			return .

		check_lawsync()

		if(iscarbon(user))
			var/mob/living/carbon/carbon = user
			if(carbon.drop_item_ground(module))
				qdel(module)
		var/mob/living/silicon/robot/new_shell = new /mob/living/silicon/robot/shell(get_turf(src))
		if(QDELETED(new_shell))
			return .

		. = ATTACK_CHAIN_BLOCKED_ALL

		process_job_task(user)
		apply_debug_stats(new_shell)
		new_shell.job = JOB_TITLE_CYBORG
		install_cell(new_shell)
		forceMove(new_shell)
		new_shell.robot_suit = src
		check_locomotion(new_shell)
		return .

	if(is_mmi(I))

		. = ATTACK_CHAIN_PROCEED
		add_fingerprint(user)
		var/obj/item/mmi/new_mmi = I
		if(!check_completion())
			to_chat(user, span_warning("НКИ необходимо устанавливать в последнюю очередь!"))
			return .

		if(new_mmi.clock && !isclocker(user))
			to_chat(user, span_danger("Вас охватывает непреодолимый ужас при попытке поместить сосуд души в каркас."))
			user.Confused(20 SECONDS)
			user.Jitter(12 SECONDS)
			return ATTACK_CHAIN_BLOCKED_ALL

		if(!isturf(loc))
			to_chat(user, span_warning("Для точной установки [new_mmi.declent_ru(GENITIVE)] каркас должен стоять на полу."))
			return .

		if(!new_mmi.brainmob)
			to_chat(user, span_warning("Нет смысла устанавливать пустой НКИ в каркас."))
			return .

		if(!new_mmi.brainmob.key)
			var/ghost_can_reenter = FALSE
			if(new_mmi.brainmob.mind)
				for(var/mob/dead/observer/observer in GLOB.player_list)
					if(observer.can_reenter_corpse && observer.mind == new_mmi.brainmob.mind)
						ghost_can_reenter = TRUE
						if(new_mmi.next_possible_ghost_ping < world.time)
							observer.notify_cloning("Кто-то пытается превратить вас в робота! Вернитесь в своё тело, если хотите стать роботом!", 'sound/voice/liveagain.ogg', src)
							new_mmi.next_possible_ghost_ping = world.time + 30 SECONDS // Avoid spam
						break
			if(ghost_can_reenter)
				to_chat(user, span_warning("[DECLENT_RU_CAP(new_mmi, NOMINATIVE)] неактивен. Попробуйте позже."))
			else
				to_chat(user, span_warning("[DECLENT_RU_CAP(new_mmi, NOMINATIVE)] совсем не реагирует, использовать его бессмысленно."))
			return .

		if(jobban_isbanned(new_mmi.brainmob, JOB_TITLE_CYBORG) || jobban_isbanned(new_mmi.brainmob, "nonhumandept"))
			to_chat(user, span_warning("[DECLENT_RU_CAP(new_mmi, NOMINATIVE)] не подходит для управления роботом!"))
			return .

		if(new_mmi.brainmob.stat == DEAD)
			to_chat(user, span_warning("Нет смысла устанавливать в каркас НКИ с погибшим оператором."))
			return .

		if(new_mmi.brainmob.mind in SSticker.mode.head_revolutionaries)
			to_chat(user, span_warning("Каркас издаёт пронзительный сигнал и выводит предупреждение \"Аномальная энграмма памяти\". Установка [new_mmi.declent_ru(GENITIVE)] отклонена."))
			return .

		var/datum/ai_laws/laws_to_give
		check_lawsync()
		laws_to_give = get_new_laws(new_mmi)

		var/mob/living/silicon/robot/new_borg = new(loc, (obj_flags & EMAGGED), TRUE, FALSE, aisync, forced_ai)
		if(QDELETED(new_borg))	// somehow??? jesus fucking christ
			return .

		if(!user.drop_transfer_item_to_loc(new_mmi, src))
			return ..()

		. = ATTACK_CHAIN_BLOCKED_ALL

		process_job_task(user)
		new_borg.invisibility = INVISIBILITY_NONE
		new_mmi.forceMove(new_borg) //Should fix cybros run time erroring when blown up. It got deleted before, along with the frame.
		//Transfer debug settings to new mob
		apply_debug_stats(new_borg)
		give_new_laws(new_borg, laws_to_give)
		new_mmi.brainmob.mind.transfer_to(new_borg)

		SSticker?.score?.save_silicon_laws(new_borg, user, "robot construction", log_all_laws = TRUE)

		check_special_role(new_mmi, new_borg, user)
		new_borg.job = JOB_TITLE_CYBORG
		install_cell(new_borg)
		new_borg.mmi = new_mmi
		new_borg.Namepick()

		SSblackbox.record_feedback("amount", "cyborg_birth", 1)

		forceMove(new_borg)
		new_borg.robot_suit = src
		new_borg.mmi.apply_effects(new_borg)
		process_clocker_cyborg(new_borg)
		check_locomotion(new_borg)
		return .

	return ..()

/obj/item/robot_parts/robot_suit/proc/Interact(mob/user)
			var/t1 = "Designation: <a href='byond://?src=[UID()];Name=1'>[(created_name ? "[created_name]" : "Default Cyborg")]</a><br>\n"
			t1 += "Master AI: <a href='byond://?src=[UID()];Master=1'>[(forced_ai ? "[forced_ai.name]" : "Automatic")]</a><br><br>\n"

			t1 += "LawSync Port: <a href='byond://?src=[UID()];Law=1'>[(lawsync ? "Open" : "Closed")]</a><br>\n"
			t1 += "AI Connection Port: <a href='byond://?src=[UID()];AI=1'>[(aisync ? "Open" : "Closed")]</a><br>\n"
			t1 += "Servo Motor Functions: <a href='byond://?src=[UID()];Loco=1'>[(locomotion ? "Unlocked" : "Locked")]</a><br>\n"
			t1 += "Panel Lock: <a href='byond://?src=[UID()];Panel=1'>[(panel_locked ? "Engaged" : "Disengaged")]</a><br>\n"
			var/datum/browser/popup = new(user, "robotdebug", "Cyborg Boot Debug", 310, 220)
			popup.set_content(t1)
			popup.open()

/obj/item/robot_parts/robot_suit/Topic(href, href_list)
	var/mob/living/living_user = usr
	if(living_user.incapacitated || !Adjacent(living_user))
		return
	var/obj/item/item_in_hand = living_user.get_active_hand()
	if(item_in_hand.tool_behaviour != TOOL_MULTITOOL)
		to_chat(living_user, span_warning("Вам нужен мультитул!"))
		return

	if(href_list["Name"])
		var/new_name = reject_bad_name(tgui_input_text(usr, "Введите новое обозначение. Для сброса оставьте поле пустым.", "Отладка робота", created_name), 1)
		if(!in_range(src, usr) && loc != usr)
			return
		if(new_name)
			created_name = new_name
		else
			created_name = ""

	else if(href_list["Master"])
		if(!(obj_flags & EMAGGED))
			forced_ai = select_active_ai(usr)
		if(!forced_ai)
			to_chat(usr, span_error("Активные ИИ не обнаружены."))

	else if(href_list["Law"])
		lawsync = !lawsync
	else if(href_list["AI"])
		aisync = !aisync
	else if(href_list["Loco"])
		locomotion = !locomotion
	else if(href_list["Panel"])
		panel_locked = !panel_locked

	add_fingerprint(usr)
	Interact(usr)
	return

/obj/item/robot_parts/chest/attackby(obj/item/I, mob/living/user, params)
	if(iscell(I))
		add_fingerprint(user)
		if(cell)
			to_chat(user, span_warning("Батарея уже установлена."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		cell = I
		to_chat(user, span_notice("Вы устанавливаете батарею."))
		return ATTACK_CHAIN_BLOCKED_ALL

	if(iscoil(I))
		add_fingerprint(user)
		var/obj/item/stack/cable_coil/coil = I
		if(wired)
			to_chat(user, span_warning("Проводка уже подключена к [declent_ru(DATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!coil.use(1))
			to_chat(user, span_warning("Для этого нужно больше кабеля."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы подключаете проводку к [declent_ru(DATIVE)]."))
		wired = TRUE
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/robot_parts/head/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/flash))
		add_fingerprint(user)
		if(isrobot(user))
			to_chat(user, span_warning("И как вы собираетесь это сделать?"))
			return ATTACK_CHAIN_PROCEED
		if(flash1 && flash2)
			to_chat(user, span_warning("Оба флешера уже установлены."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		if(flash1)
			flash2 = I
		else
			flash1 = I
		to_chat(user, span_notice("Вы устанавливаете флешер в глазницу."))
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/stock_parts/manipulator))
		add_fingerprint(user)
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		new /mob/living/simple_animal/spiderbot(drop_location())
		qdel(I)
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/robot_parts/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		if(user)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] уже взломан[GEND_A_O_Y(src)]!"))
		return FALSE
	obj_flags |= EMAGGED
	if(user)
		to_chat(user, span_warning("Вы вставляете считыватель в порт [declent_ru(GENITIVE)] и отключаете защиту."))
	return TRUE
