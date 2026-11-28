// Surveillance Monitor
/datum/action/cooldown/spell/flayer/surveillance_monitor
	name = "Жучок-камера"
	desc = "Позволяет нам взламывать камеры компьютеров. Щелкните правой кнопкой мыши на способность, чтобы получить доступ ко всем взломанным камерам."
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_INTRUDER
	cooldown_time = 1 SECONDS
	button_icon = 'icons/obj/device.dmi'
	button_icon_state = "camera_bug"
	base_cost = 50
	static_upgrade_increase = 15
	spell_max_level = 4
	upgrade_info = "Улучшение увеличивает количество камер, которые вы можете взломать, на 6."
	click_to_activate = TRUE
	unset_after_click = TRUE
	/// An internal camera bug
	var/obj/item/camera_bug/internal_camera
	/// How many computers can we have hacked at most?
	var/maximum_hacked_computers = 6
	/// List of references to the bugs inside the computers that we hacked
	var/list/active_bugs = list()

/datum/action/cooldown/spell/flayer/surveillance_monitor/Destroy(force, ...)
	. = ..()
	QDEL_LIST_CONTENTS(active_bugs)
	if(!QDELETED(internal_camera))
		QDEL_NULL(internal_camera)

/datum/action/cooldown/spell/flayer/surveillance_monitor/Trigger(mob/clicker, trigger_flags, atom/target)
	if(trigger_flags & TRIGGER_SECONDARY_ACTION)
		if(!internal_camera)
			internal_camera = new /obj/item/camera_bug(clicker)
			internal_camera.integrated_console.network = list("camera_bug[internal_camera.UID()]")
		internal_camera.ui_interact(clicker)
		return CLICK_ACTION_SUCCESS
	return ..()

/datum/action/cooldown/spell/flayer/surveillance_monitor/is_valid_target(atom/target)
	. = ..()
	if(. & SPELL_CANCEL_CAST)
		return TRUE
	if(!istype(target, /obj/machinery/computer))
		flayer.send_swarm_message("Это не компьютер.")
		unset_click_ability(owner)
		return TRUE
	if(!in_range(owner, target))
		unset_click_ability(owner)
		return TRUE
	if(.)
		. &= ~SPELL_CANCEL_CAST
	return FALSE

/datum/action/cooldown/spell/flayer/surveillance_monitor/cast(atom/cast_on)
	var/mob/living/user = owner
	if(!internal_camera)
		internal_camera = new /obj/item/camera_bug(user)

	if(length(active_bugs) >= maximum_hacked_computers)
		var/to_destroy = tgui_input_list(user, "Выберите активную камеру, которую нужно уничтожить.", "Достигнут максимальный лимит камер.", active_bugs)
		if(to_destroy)
			active_bugs -= to_destroy
			QDEL_NULL(to_destroy)
		return TRUE

	var/obj/machinery/computer/target = cast_on
	var/obj/item/wall_bug/computer_bug/nanobot = new /obj/item/wall_bug/computer_bug(target)
	nanobot.name += " - [get_area_name(target)]"
	nanobot.link_to_camera(internal_camera)
	active_bugs += nanobot
	flayer.send_swarm_message("Блок наблюдения [internal_camera.connections] развёрнут.")
	return TRUE

/datum/action/cooldown/spell/flayer/surveillance_monitor/on_apply()
	..()
	maximum_hacked_computers += 6

// Enhanced Voice Mod - mimics another person's voice
/datum/action/cooldown/spell/flayer/voice_synthesizer
	name = "Модулятор голоса"
	desc = "Позволяет настроить наш вокальный модулятор так, чтобы звучать как другой человек."
	button_icon = 'icons/obj/clothing/masks.dmi'
	button_icon_state = "voice_modulator"
	category = FLAYER_CATEGORY_INTRUDER
	cooldown_time = 1 SECONDS
	base_cost = 40

/datum/action/cooldown/spell/flayer/voice_synthesizer/cast(atom/cast_on)
	var/mob/living/user = owner
	if(flayer.mimicking)
		flayer.mimicking = ""
		flayer.tts_mimicking = ""
		user.balloon_alert(user, "говорим своим голосом")
		return FALSE

	var/mimic_voice
	var/mimic_voice_tts
	var/mimic_option = tgui_alert(user, "Чей голос мы хотим повторить?", "Модулятор голоса", list("Выбрать голос", "Создать голос", "Отмена"))

	switch(mimic_option)
		if("Выбрать голос")
			var/mob/living/carbon/human/human = tgui_input_list(user, "Чей голос мы хотим повторить?", "Модулятор голоса", GLOB.human_list)
			if(!human)
				return FALSE
			mimic_voice = human.real_name
			mimic_voice_tts = human.dna.tts_seed_dna

		if("Создать голос")
			mimic_voice = reject_bad_name(tgui_input_text(user, "Какое имя будет использоваться?", "Модулятор голоса", max_length = MAX_NAME_LEN), TRUE)
			if(!mimic_voice)
				user.balloon_alert(user, "голос не подошёл")
				return FALSE
			mimic_voice_tts = user.select_voice(user, override = TRUE)

		if("Отмена")
			return FALSE

	flayer.mimicking = mimic_voice
	flayer.tts_mimicking = mimic_voice_tts
	user.balloon_alert(user, "говорим голосом [mimic_voice]")
	flayer.send_swarm_message("Мы настраиваем параметры голосового модулятора, чтобы подражать <b>[mimic_voice]</b>.")
	flayer.send_swarm_message("Используйте способность снова, чтобы вернуть свой голос.")
	return TRUE

// Flesh Facsimile - disguise as a target
/datum/action/cooldown/spell/flayer/skin_suit
	name = "Факсимильная внешность"
	desc = "Позволяет нам перестроить свою поверхность, чтобы походить на кого-то, кого мы видим."
	button_icon_state = "genetic_poly"
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_INTRUDER
	cooldown_time = 120 SECONDS
	base_cost = 80
	stage = 2
	spell_max_level = 3
	upgrade_info = "Уменьшает время перезарядки на 30 секунд."
	click_to_activate = TRUE
	unset_after_click = FALSE

/datum/action/cooldown/spell/flayer/skin_suit/Destroy(force, ...)
	flayer?.remove_ability(/datum/action/cooldown/spell/flayer/voice_synthesizer)
	return ..()

/datum/action/cooldown/spell/flayer/skin_suit/is_valid_target(atom/target)
	return isliving(target) && target != owner

/datum/action/cooldown/spell/flayer/skin_suit/cast(atom/cast_on)
	var/mob/living/user = owner
	var/mob/living/target = cast_on
	if(!istype(target))
		return FALSE
	user.apply_status_effect(STATUS_EFFECT_MAGIC_DISGUISE, target)

/datum/action/cooldown/spell/flayer/skin_suit/spell_purchased()
	flayer.add_ability(new /datum/action/cooldown/spell/flayer/voice_synthesizer)

/datum/action/cooldown/spell/flayer/skin_suit/on_apply()
	..()
	cooldown_time -= 30 SECONDS

// Heat Sink - vent coolant to scald attackers
/datum/action/cooldown/spell/flayer/heat_sink
	name = "Теплоотвод"
	desc = "Слейте охлаждающую жидкость, чтобы создать облако дыма и дезориентировать нападающих."
	button_icon_state = "smoke"
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_INTRUDER
	cooldown_time = 30 SECONDS
	base_cost = 75
	stage = 3
	spell_max_level = 3
	upgrade_info = "Увеличение количества пара уменьшение перезарядки на 5 секунд."
	var/smoke_effects_spawned = 5

/datum/action/cooldown/spell/flayer/heat_sink/cast(atom/cast_on)
	var/mob/living/user = owner
	var/datum/effect_system/fluid_spread/smoke/smoke = new()
	user.smoke_delay = TRUE
	smoke.set_up(amount = smoke_effects_spawned, holder = user, location = get_turf(user))
	smoke.start()

/datum/action/cooldown/spell/flayer/heat_sink/on_apply()
	..()
	cooldown_time = max(cooldown_time - 5 SECONDS, 1 SECONDS)
	smoke_effects_spawned += 2

// Override Key - create a nanite mass to convert cyborgs
/datum/action/cooldown/spell/flayer/override_key
	name = "Административный доступ к синтетикам"
	desc = "Позволяет нам зарядить руку массой нанитов, которая перехватывает законы киборгов."
	button_icon_state = "magnet"
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_INTRUDER
	cooldown_time = 2 SECONDS
	base_cost = 150
	stage = 3
	var/hand_type = /obj/item/melee/swarm_hand

/datum/action/cooldown/spell/flayer/override_key/cast(atom/cast_on)
	var/mob/living/user = owner
	if(istype(user.l_hand, hand_type))
		qdel(user.l_hand)
		return
	if(istype(user.r_hand, hand_type))
		qdel(user.r_hand)
		return

	var/obj/item/melee/swarm_hand/funny_hand = new hand_type
	if(!user.put_in_hands(funny_hand))
		cling.send_swarm_message("Наши руки сейчас заняты.")
		qdel(funny_hand)
		return

// Swarm hand - item used to convert cyborgs
/obj/item/melee/swarm_hand
	name = "Масса нанитов"
	desc = "Позволяет перехватить управление любым киборгом, переписам ему законы, к которому вы прикоснётесь, после 7-секундной задержки."
	icon = 'icons/obj/weapons/magical_weapons.dmi'
	icon_state = "disintegrate"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	color = COLOR_BLACK
	item_flags = ABSTRACT | NOBLUDGEON
	w_class = WEIGHT_CLASS_HUGE
	var/conversion_time = 7 SECONDS

/obj/item/melee/swarm_hand/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/melee/swarm_hand/attack(mob/living/target, mob/living/user, list/modifiers, def_zone)
	. = ..()
	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(!isrobot(target))
		to_chat(user, span_warning("[src] не оказывает эффекта на эту цель!"))
		return ATTACK_CHAIN_BLOCKED_ALL

	var/mob/living/silicon/robot/borg = target
	borg.visible_message(
		span_danger("[user] прикладыва[PLUR_ET_YUT(user)] руки к [borg] и начинает передавать энергию!"),
		span_userdanger("[user] прикладыва[PLUR_ET_YUT(user)] руки к вам и начинает передавать энергию!")
	)
	if(borg.emagged || !borg.is_emaggable)
		to_chat(user, span_notice("Ваша попытка перехвата проваливается, даже не начавшись."))
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(!do_mob(user, borg, conversion_time, hidden = TRUE))
		to_chat(user, span_notice("Ваша концентрация нарушена."))
		qdel(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	to_chat(user, span_notice("Масса роя исчезает внутри киборга."))
	INVOKE_ASYNC(src, PROC_REF(emag_borg), borg, user)
	qdel(src)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/melee/swarm_hand/proc/emag_borg(mob/living/silicon/robot/borg, mob/living/user)
	if(QDELETED(borg) || QDELETED(user))
		return

	borg.make_mindflayer_robot(user)
	return TRUE
