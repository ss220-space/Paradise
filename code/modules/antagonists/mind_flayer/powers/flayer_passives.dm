
/datum/mindflayer_passive
	/// Reference to the mindflayer antag datum that owns this passive
	var/datum/antagonist/mindflayer/flayer
	/// Current level of the passive. Zero means it has not been applied yet.
	var/level = 0
	/// Max level of the passive
	var/max_level = 1
	/// Determines whether the power is always given to the mindflayer or if it must be purchased.
	var/power_type = FLAYER_UNOBTAINABLE_POWER
	/// The initial cost of purchasing the passive.
	var/base_cost = 30
	/// Should this passive's cost increase by a static amount every purchase? 0 means it will stay the base cost for every upgrade.
	var/static_upgrade_increase = 0
	/// The current price to upgrade the passive
	var/current_cost = 0
	/// The class that this passive is for or FLAYER_CATEGORY_GENERAL to make it unrelated to a specific tree
	var/category = FLAYER_CATEGORY_GENERAL
	/// The current `stage` that we are on for our powers. Currently only hides powers of a higher stage.
	var/stage = 1
	/// A brief description of what the passive's upgrades do
	var/upgrade_info = ""
	///The text shown to the player character when bought
	var/gain_text = "Someone forgot to add this text"
	///The text we want to show the player in the shop
	var/purchase_text = ""
	///The text shown to the player character on upgrade
	var/upgrade_text = "Uh oh someone forgot to add upgrade text!"
	/// If the passive checks for a nullification implant/effect, set to FALSE to make it usable despite nullification
	var/checks_nullification = TRUE
	/// Does this passive need to process
	var/should_process = FALSE
	/// The name of the passive
	var/name = "Mindflayer Passive"
	/// The description of the passive
	var/desc = "A mindflayer passive."
	/// Owner mob
	var/mob/owner
	/// Runtime-only guard set while effects are re-applied after a body transfer, so on_apply() does not level up or message again.
	var/reapplying = FALSE

/datum/mindflayer_passive/New()
	. = ..()
	current_cost = base_cost

/datum/mindflayer_passive/Destroy(force, ...)
	. = ..()
	if(flayer && owner && !QDELETED(owner))
		on_remove()
	STOP_PROCESSING(SSobj, src)
	if(flayer)
		flayer.powers -= src
	flayer = null
	owner = null

///This is where most passive's effects get applied
/datum/mindflayer_passive/proc/on_apply()
	SHOULD_CALL_PARENT(TRUE)
	if(reapplying)
		return TRUE
	flayer.send_swarm_message(level ? upgrade_text : gain_text) //This will only be false when level = 0, when first bought
	level++
	current_cost += static_upgrade_increase
	if(level != 1) // Purchasing a passive also calls this proc
		SSblackbox.record_feedback("nested tally", "mindflayer_abilities", 1, "[name] upgraded [level]")
	return TRUE

/// Re-applies the passive's current level effects to a new body after a mind transfer.
///
/// Arguments:
/// * new_body - body that now owns the passive's antag datum
/datum/mindflayer_passive/proc/transfer_to_body(mob/living/new_body)
	if(!new_body || QDELETED(new_body))
		return
	on_remove()
	owner = new_body
	reapplying = TRUE
	on_apply()
	reapplying = FALSE

/datum/mindflayer_passive/proc/on_remove()
	return

/// Checks whether this passive can be applied to the given mob.
///
/// Arguments:
/// * user - mob that is about to receive the passive
///
/// Returns TRUE if the passive's requirements are met.
/datum/mindflayer_passive/proc/can_apply_to(mob/living/user)
	return TRUE

/datum/mindflayer_passive/process()
	return PROCESS_KILL

// SELF-BUFF PASSIVES
/datum/mindflayer_passive/armored_plating
	name = "Бронированная Обшивка"
	purchase_text = "Увеличивает нашу естественную броню."
	upgrade_text = "Рой добавляет новые слои бронированных нанитов, ещё сильнее укрепляя обшивку."
	upgrade_info = "Дополнительно увеличивает базовую броню на 10%"
	gain_text = "Вы чувствуете, как Рой укрепляет ваш корпус."
	power_type = FLAYER_PURCHASABLE_POWER
	max_level = 3
	/// Armor of the owner before this passive was applied, so it can be restored later
	var/datum/armor/base_armor
	/// How much armor is added to every rating per level
	var/armor_per_level = 10

/datum/mindflayer_passive/armored_plating/on_apply()
	..()
	var/mob/living/carbon/human/human = owner
	if(!ishuman(human))
		return
	if(!human.physiology.armor)
		return
	if(!base_armor)
		base_armor = human.physiology.armor
	human.physiology.armor = base_armor.modifyAllRatings(armor_per_level * level)

/datum/mindflayer_passive/armored_plating/on_remove()
	var/mob/living/carbon/human/human = owner
	if(ishuman(human) && base_armor)
		human.physiology.armor = base_armor
	base_armor = null

/datum/mindflayer_passive/fluid_feet
	name = "Плавные ноги"
	purchase_text = "Сделайте свои шаги бесшумными, а затем усовершенствуйте навык, чтобы практически исключить риск поскользнуться."
	upgrade_text = "Ваши стопы становятся ещё более податливыми, словно растекаясь по полу. Вы ощущаете странную устойчивость."
	gain_text = "Ваши конечности начинают медленно плавиться, сливаясь с полом."
	upgrade_info = "Станьте практически неуязвимыми для поскальзывания."
	power_type = FLAYER_PURCHASABLE_POWER
	max_level = 2

/datum/mindflayer_passive/fluid_feet/on_apply()
	..()
	switch(level)
		if(FLAYER_POWER_LEVEL_ONE)
			ADD_TRAIT(owner, TRAIT_SILENT_FOOTSTEPS, UNIQUE_TRAIT_SOURCE(src))
		if(FLAYER_POWER_LEVEL_TWO)
			ADD_TRAIT(owner, TRAIT_NO_SLIP_ICE, UNIQUE_TRAIT_SOURCE(src))
			ADD_TRAIT(owner, TRAIT_NO_SLIP_WATER, UNIQUE_TRAIT_SOURCE(src))
			ADD_TRAIT(owner, TRAIT_NO_SLIP_SLIDE, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/fluid_feet/on_remove()
	REMOVE_TRAIT(owner, TRAIT_SILENT_FOOTSTEPS, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_NO_SLIP_ICE, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_NO_SLIP_WATER, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_NO_SLIP_SLIDE, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/badass
	name = "Задиристость"
	purchase_text = "Делает нас круче: позволяет использовать огнестрельное оружие в обеих руках без каких-либо штрафов."
	gain_text = "Активация протоколов \"безразличия к взрывам\"."
	power_type = FLAYER_PURCHASABLE_POWER
	category = FLAYER_CATEGORY_DESTROYER
	base_cost = 50
	stage = 2

/datum/mindflayer_passive/badass/on_apply()
	..()
	ADD_TRAIT(owner, TRAIT_BADASS, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/badass/on_remove()
	REMOVE_TRAIT(owner, TRAIT_BADASS, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/emp_resist
	name = "Внутренняя клетка Фарадея"
	purchase_text = "Повышает сопротивляемость воздействию ЭМИ."
	upgrade_text = "Клетка Фарадея функционирует с максимальной эффективностью."
	upgrade_info = "Иммунитет к электромагнитным импульсам."
	gain_text = "Клетка Фарадея функционирует."
	power_type = FLAYER_PURCHASABLE_POWER
	max_level = 2
	static_upgrade_increase = 30

/datum/mindflayer_passive/emp_resist/on_apply()
	..()
	switch(level)
		if(FLAYER_POWER_LEVEL_ONE)
			ADD_TRAIT(owner, TRAIT_EMP_RESIST, UNIQUE_TRAIT_SOURCE(src))
		if(FLAYER_POWER_LEVEL_TWO)
			ADD_TRAIT(owner, TRAIT_EMP_IMMUNE, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/emp_resist/on_remove()
	REMOVE_TRAIT(owner, TRAIT_EMP_IMMUNE, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_EMP_RESIST, UNIQUE_TRAIT_SOURCE(src))


/datum/mindflayer_passive/shock_resist
	name = "Изолированное шасси"
	purchase_text = "Станьте невосприимчивыми к поражению электрическим током."
	gain_text = "Внешний слой нашего корпуса становится немного толще."
	power_type = FLAYER_PURCHASABLE_POWER

/datum/mindflayer_passive/shock_resist/on_apply()
	..()
	ADD_TRAIT(owner, TRAIT_SHOCKIMMUNE, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/shock_resist/on_remove()
	REMOVE_TRAIT(owner, TRAIT_SHOCKIMMUNE, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/regen
	name = "Размножающиеся наниты"
	purchase_text = "Получите пассивный восстанавливающий эффект."
	upgrade_info = "Увеличивает количество пассивного лечения."
	upgrade_text = "Наш ремонт ускоряется."
	gain_text = "Перенаправление ресурсов на ремонт шасси."
	power_type = FLAYER_PURCHASABLE_POWER
	max_level = 3
	base_cost = 50
	should_process = TRUE

/datum/mindflayer_passive/regen/process()
	if(!owner || QDELETED(owner))
		return PROCESS_KILL
	if(isspaceturf(get_turf(owner))) // No healing in space
		return
	if(ishuman(owner))
		var/mob/living/carbon/human/human = owner
		human.adjustBruteLoss(-level)
		human.adjustFireLoss(-level)

/datum/mindflayer_passive/fix_components
	name = "Внутреннее применение наномашин"
	purchase_text = "Медленно восстанавливайте повреждения, нанесенные вашим органам."
	gain_text = "Применение восстановительных Роев к внутренним компонентам."
	upgrade_text = "Наш ремонт ускоряется."
	upgrade_info = "Ускоряет восстановление повреждений внутренних органов."
	power_type = FLAYER_PURCHASABLE_POWER
	should_process = TRUE
	base_cost = 40
	max_level = 2
	var/heal_modifier = 0.4 // Same speed as mito

/datum/mindflayer_passive/fix_components/process()
	if(!owner || QDELETED(owner))
		return PROCESS_KILL
	if(!ishuman(owner) || owner.stat == DEAD)
		return
	var/mob/living/carbon/human/human = owner
	for(var/obj/item/organ/internal/I in human.internal_organs)
		I.heal_internal_damage(heal_modifier * level, TRUE)
		if(istype(I, /obj/item/organ/internal/cyberimp))
			var/obj/item/organ/internal/cyberimp/implant = I
			implant.crit_fail = FALSE

/datum/mindflayer_passive/eye_enhancement
	name = "Повышенная оптическая чувствительность"
	purchase_text = "Настройте наши оптические датчики так, чтобы они лучше видели в темноте."
	gain_text = "Апертура фокусирующей оптической линзы."
	upgrade_info = "Получите способность видеть добычу сквозь стены."
	upgrade_text = "Увеличение длины волны от видимого диапазона до инфракрасного."
	power_type = FLAYER_PURCHASABLE_POWER
	max_level = 2
	base_cost = 40
	static_upgrade_increase = 20

/datum/mindflayer_passive/eye_enhancement/on_apply()
	..()
	switch(level)
		if(FLAYER_POWER_LEVEL_ONE)
			ADD_TRAIT(owner, TRAIT_NIGHT_VISION, UNIQUE_TRAIT_SOURCE(src))
		if(FLAYER_POWER_LEVEL_TWO)
			ADD_TRAIT(owner, TRAIT_THERMAL_VISION, UNIQUE_TRAIT_SOURCE(src))
	var/mob/living/carbon/human/to_enhance = owner //Gotta make sure it calls the right update_sight()
	if(!ishuman(to_enhance))
		return
	to_enhance.update_sight()

/datum/mindflayer_passive/eye_enhancement/on_remove()
	REMOVE_TRAIT(owner, TRAIT_NIGHT_VISION, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_THERMAL_VISION, UNIQUE_TRAIT_SOURCE(src))
	var/mob/living/carbon/human/to_enhance = owner
	if(ishuman(to_enhance))
		to_enhance.update_sight()

/datum/mindflayer_passive/drain_speed
	name = "Эффективность поглощения Роя"
	purchase_text = "Добавляет множитель к количеству Роев, поглощаемых за секунду."
	gain_text = "Наши ментальные сифоны становятся сильнее."
	upgrade_text = "Скорость передачи энергии увеличилась на 100%"
	upgrade_info = "Дальнейшее увеличение скорости выкачивания Роя."
	power_type = FLAYER_PURCHASABLE_POWER
	max_level = 3
	base_cost = 50
	static_upgrade_increase = 50

/datum/mindflayer_passive/drain_speed/on_apply()
	..()
	flayer.drain_multiplier = initial(flayer.drain_multiplier) + 0.5 * level

/datum/mindflayer_passive/drain_speed/on_remove()
	flayer.drain_multiplier = initial(flayer.drain_multiplier)

/datum/mindflayer_passive/improved_joints
	name = "Усиленные соединения"
	purchase_text = "Предотвращает потерю ваших конечностей из-за повреждений."
	gain_text = "Искусственная скелетная структура усилена."
	power_type = FLAYER_PURCHASABLE_POWER
	base_cost = 50

/datum/mindflayer_passive/improved_joints/on_apply()
	..()
	ADD_TRAIT(owner, TRAIT_IPC_JOINTS_SEALED, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/improved_joints/on_remove()
	REMOVE_TRAIT(owner, TRAIT_IPC_JOINTS_SEALED, UNIQUE_TRAIT_SOURCE(src))

/datum/mindflayer_passive/telescopic_eyes
	name = "Телескопические глаза"
	purchase_text = "Позволяет использовать глаза в качестве оптического прицела, увеличивая дальность обзора."
	gain_text = "Точное управление оптикой активировано."
	power_type = FLAYER_PURCHASABLE_POWER
	base_cost = 40
	var/obj/item/organ/internal/eyes/optical_sensor/user_eyes

/datum/mindflayer_passive/telescopic_eyes/can_apply_to(mob/living/user)
	if(!ishuman(user))
		return FALSE
	var/mob/living/carbon/human/human = user
	return !!human.get_int_organ(/obj/item/organ/internal/eyes)

/datum/mindflayer_passive/telescopic_eyes/on_apply()
	var/mob/living/carbon/human/human = owner
	if(!ishuman(human))
		return FALSE
	user_eyes = human.get_int_organ(/obj/item/organ/internal/eyes)
	if(!user_eyes)
		return FALSE
	. = ..()
	user_eyes.AddComponent(/datum/component/scope, item_action_type = /datum/action/item_action/organ_action/toggle, flags = SCOPE_CLICK_MIDDLE, zoom_method = ZOOM_METHOD_ITEM_ACTION)
	for(var/datum/action/action in user_eyes.actions)
		action.background_icon_state = "bg_flayer"
		action.Grant(human)

/datum/mindflayer_passive/telescopic_eyes/on_remove()
	if(user_eyes && !QDELETED(user_eyes))
		var/datum/component/scope/zoom = user_eyes.GetComponent(/datum/component/scope)
		if(zoom)
			zoom.RemoveComponent()
	user_eyes = null

/datum/mindflayer_passive/ultimate_drain
	name = "Идеальный симбиоз"
	purchase_text = "Увеличивает количество поглощения единиц Роя в секунду в десять раз!"
	gain_text = "Это тело служит нам очень хорошо!"
	power_type = FLAYER_PURCHASABLE_POWER
	base_cost = 400
	stage = FLAYER_CAPSTONE_STAGE
	category = FLAYER_CATEGORY_INTRUDER
	/// How much do we multiply the drain amount?
	var/drain_multiplier_amount = 10

/datum/mindflayer_passive/ultimate_drain/on_apply()
	..()
	flayer.drain_amount = initial(flayer.drain_amount) * drain_multiplier_amount // 0.5 becomes 5 brain damage per tick

/datum/mindflayer_passive/ultimate_drain/on_remove()
	flayer.drain_amount = initial(flayer.drain_amount)

/datum/mindflayer_passive/torque_enhancer
	name = "Усилитель крутящего момента"
	purchase_text = "Позволяет нам наносить больше урона ударами без оружия."
	gain_text = "Усиленные поршни приводов."
	upgrade_text = "Увеличение длины плеча рычага."
	upgrade_info = "Еще большее повышение урона кулаками."
	power_type = FLAYER_PURCHASABLE_POWER
	base_cost = 75
	max_level = 3
	stage = 3
	category = FLAYER_CATEGORY_DESTROYER
	/// A reference to our martial art
	var/datum/martial_art/torque/style

/datum/mindflayer_passive/torque_enhancer/on_apply()
	..()
	var/mob/living/carbon/human/human = owner
	if(!ishuman(human))
		return
	if(!style)
		style = new()
		style.teach(human)
	style.level = level

/datum/mindflayer_passive/torque_enhancer/on_remove()
	var/mob/living/carbon/human/human = owner
	if(style)
		if(ishuman(human))
			style.remove(human)
		QDEL_NULL(style)

/datum/mindflayer_passive/radio_jammer
	name = "Деструктивное вмешательство"
	purchase_text = "Мы генерируем вокруг себя сигнал радиопомех ближнего действия."
	gain_text = "Возможен локальный перебой в работе средств связи."
	upgrade_info = "Увеличивают дальность действия нашего сигнала помех. Достигнув пика мощности, мы становимся невидимыми для камер ИИ."
	upgrade_text = "Наш сигнал становится всё сильнее."
	power_type = FLAYER_PURCHASABLE_POWER
	base_cost = 80
	max_level = 3
	static_upgrade_increase = 40 // Upgrading this doesn't really do a ton except being more annoying and letting people triangulate your location easier
	category = FLAYER_CATEGORY_INTRUDER
	stage = 2
	/// The internal jammer of the ability
	var/obj/item/jammer/internal_jammer

/datum/mindflayer_passive/radio_jammer/on_apply()
	..()
	if(!internal_jammer)
		internal_jammer = new /obj/item/jammer(owner) //Shove it in the flayer's chest

	internal_jammer.range = 15 + ((level - 1) * 5) // Each level adds 5 tiles to the jammer range
	internal_jammer.active = TRUE
	GLOB.active_jammers |= internal_jammer

	if(level == FLAYER_POWER_LEVEL_THREE)
		ADD_TRAIT(owner, TRAIT_AI_UNTRACKABLE, UNIQUE_TRAIT_SOURCE(src))
		to_chat(owner, span_notice("Вы ощущаете лёгкую дрожь, когда активируются кибернетические маскировочные устройства.."))

/datum/mindflayer_passive/radio_jammer/on_remove()
	QDEL_NULL(internal_jammer) // Destroying the jammer removes it from GLOB.active_jammers
	REMOVE_TRAIT(owner, TRAIT_AI_UNTRACKABLE, UNIQUE_TRAIT_SOURCE(src))
	to_chat(owner, span_notice("Вы ощущаете лёгкую дрожь, когда кибернетические маскировочные устройства отключаются."))
