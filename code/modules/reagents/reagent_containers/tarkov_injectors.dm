/// MARK: Basic Tarkov injector
/obj/item/reagent_containers/hypospray/autoinjector/tarkov
	name = "tarkov autoinjector"
	desc = "Инъектор из таркова. Вы не должны видеть это описание."
	icon = 'icons/obj/medicine/tarkov_injectors.dmi'
	icon_state = "Obdolbos2"
	list_reagents = list()
	allow_empty = TRUE

	// Runtime temp variables
	/// Multiplicative slowdown modifier temp datum
	var/datum/movespeed_modifier/tarkov/movespeed_mod = null
	/// Damage mods
	var/alist/damage_mods = null
	/// Bloodloss amount modificator
	var/bleeding_mod = 1
	/// Bleeding regeneration modificator
	var/bleeding_regen = 1

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/update_icon_state()
	icon_state = "[initial(icon_state)][spent ? "_empty" : ""]"

/atom/movable/screen/alert/tarkov
	icon = 'icons/obj/medicine/tarkov_injectors.dmi'
	name = "Эффекты из Таркова"
	desc = "Вы не должны это видеть в игре."
	icon_state = "Obdolbos2"

/atom/movable/screen/alert/status_effect/tarkov
	icon = 'icons/obj/medicine/tarkov_injectors.dmi'
	name = "Эффекты из Таркова"
	desc = "Вы не должны это видеть в игре."
	icon_state = "Obdolbos2"

/datum/movespeed_modifier/tarkov
	movetypes = GROUND
	blacklisted_movetypes = (FLYING|FLOATING)
	conflicts_with = MOVE_CONFLICT_GOTTAGOFAST

// MARK: Buff injector
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff
	/// Duration of buff effects
	var/buff_duration = 0
	/// Show alert for buff effects
	var/buff_alert = null
	/// Debuff exists flag (if false - ignore debuff procs)
	var/exists_debuff = FALSE
	/// Duration of debuff effects
	var/debuff_duration = 0
	/// Shown alert for debuff effects
	var/debuff_alert = null


/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	on_start_buff(target)
	show_alert(target, buff_alert)
	addtimer(CALLBACK(src, PROC_REF(finish_buff_timer), target), buff_duration)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_start_buff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/finish_buff_timer(mob/living/carbon/target)
	on_finish_buff(target)
	clear_alert(target)
	if(!exists_debuff)
		return
	on_start_debuff(target)
	show_alert(target, debuff_alert)
	addtimer(CALLBACK(src, PROC_REF(finish_debuff_timer), target), debuff_duration)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_finish_buff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_start_debuff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/finish_debuff_timer(mob/living/carbon/target)
	on_finish_debuff(target)
	clear_alert(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_finish_debuff(mob/living/carbon/target)
	return


/// MARK: Template methods
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/show_alert(mob/living/target, alert_type)
	if(alert_type)
		target.throw_alert(name, alert_type)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/clear_alert(mob/living/target)
	target.clear_alert(name)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_strength_buff(mob/living/target, strength_delta)
	target.apply_status_effect(/datum/status_effect/sport_grouped/strength_level_delta, src, strength_delta)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_strength_buff(mob/living/target)
	target.remove_status_effect(/datum/status_effect/sport_grouped/strength_level_delta, src)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_movespeed_slowdown(mob/living/target, slowdown)
	movespeed_mod = new()
	movespeed_mod.multiplicative_slowdown = slowdown
	target.add_movespeed_modifier(movespeed_mod)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_movespeed_slowdown(mob/living/target)
	movespeed_mod = null
	target.remove_movespeed_modifier(movespeed_mod)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_trait(mob/living/carbon/target, trait)
	ADD_TRAIT(target, trait, UNIQUE_TRAIT_SOURCE(src))

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_trait(mob/living/carbon/target, trait)
	REMOVE_TRAIT(target, trait, UNIQUE_TRAIT_SOURCE(src))

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_damage_mod(mob/living/carbon/target, damage_type, damage_mod)
	if(!damage_mods)
		damage_mods = alist()
		RegisterSignal(target, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(get_damage_mod))
	damage_mods[damage_type] = damage_mod

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_damage_mod(mob/living/carbon/target, damage_type)
	damage_mods -= damage_type
	if(!length(damage_mods))
		UnregisterSignal(target, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
		damage_mods = null

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/get_damage_mod(datum/source, list/damage_mods, damage_amount, damagetype, def_zone, sharp, obj/item/used_weapon)
	SIGNAL_HANDLER
	if(damagetype in src.damage_mods)
		damage_mods += src.damage_mods[damagetype]

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_fracture_effect_ignore(mob/living/carbon/target)
	var/mob/living/carbon/human/human_target = target
	if(!istype(human_target))
		return
	human_target.add_fracture_ignore_trait(src)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_fracture_effect_ignore(mob/living/carbon/target)
	var/mob/living/carbon/human/human_target = target
	if(!istype(human_target))
		return
	human_target.remove_fracture_ignore_trait(src)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_bleeding_mod(mob/living/carbon/target, bleeding_mod)
	RegisterSignal(target, COMSIG_MOB_GET_BLEEDING_MOD, PROC_REF(get_bleeding_mod))
	src.bleeding_mod = bleeding_mod

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_bleeding_mod(mob/living/carbon/target)
	UnregisterSignal(target, COMSIG_MOB_GET_BLEEDING_MOD)
	bleeding_mod = 1

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/get_bleeding_mod(datum/source, list/bleeding_mods)
	SIGNAL_HANDLER
	bleeding_mods += bleeding_mod

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_bleeding_regen(mob/living/carbon/target, bleeding_regen)
	RegisterSignal(target, COMSIG_MOB_GET_BLEEDING_REGEN_MOD, PROC_REF(get_bleeding_regen))
	src.bleeding_regen = bleeding_regen

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_bleeding_regen(mob/living/carbon/target)
	UnregisterSignal(target, COMSIG_MOB_GET_BLEEDING_REGEN_MOD)
	bleeding_regen = 1

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/get_bleeding_regen(datum/source, list/bleeding_regen_mods)
	SIGNAL_HANDLER
	bleeding_regen_mods += bleeding_regen


// MARK: P22
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22
	name = "autoinjector P22"
	desc = "Боевой стимулятор. Разработан Terra Group Labs, с маркировкой P22. Позволяет получать меньшие повреждения костям и сосудам при физическом воздействии за счет пассивного включения в работу внутренней мускулатуры."
	icon_state = "P22"
	buff_alert = /atom/movable/screen/alert/tarkov/p22
	buff_duration = 300 SECONDS
	var/damage_mod = 1.25

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22/on_start_buff(mob/living/carbon/target)
	add_damage_mod(target, BRUTE, 1.25)
	add_fracture_effect_ignore(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22/on_finish_buff(mob/living/carbon/target)
	remove_damage_mod(target, BRUTE)
	remove_fracture_effect_ignore(target)

/atom/movable/screen/alert/tarkov/p22
	name = "Препарат 22"
	desc = "Вы не будете получать новые переломы, внутренние и артериальные кровотечения."
	icon_state = "P22"


// MARK: Antidote xTG-12
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/xtg_12
	name = "antidote xTG-12"
	desc = "Снимает большую часть известных ядов и токсинов, используемых в боевой промышленности. Может быть использован для снятия последствий от воздействия природных ядов. Дает иммунитет к отравлениям на время нахождения компонентов в крови."
	icon_state = "TG12"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/xtg_12/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	target.apply_status_effect(/datum/status_effect/antidote_xtg_12)

/datum/status_effect/antidote_xtg_12
	id = "antidote_xtg_12"
	duration = 60 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heal
	var/normal_tox_reduce_reagents = 50
	var/normal_tox_reduce = 10
	var/force_tox_reduce = 100
	var/tox_heal_amount = 5
	var/brute_damage_amount = 3
	alert_type = /atom/movable/screen/alert/status_effect/tarkov/xtg_12

/datum/status_effect/antidote_xtg_12/tick(seconds_between_ticks)
	if(owner.reagents.total_volume > 0)
		if(owner.reagents.total_volume > normal_tox_reduce_reagents)
			var/mob/living/carbon/carbon_owner = owner
			if(istype(carbon_owner))
				carbon_owner.vomit()
			owner.reagents.remove_any(force_tox_reduce)
		else
			owner.reagents.remove_any(normal_tox_reduce)

	var/update = NONE
	var/tox_damage = owner.get_damage_amount(TOX)
	if(tox_damage <= 0)
		return
	update |= owner.heal_damage_type(tox_heal_amount, damagetype = TOX, updating_health = FALSE)
	update |= owner.adjustBruteLoss(brute_damage_amount, updating_health = FALSE, forced = TRUE)
	if(update)
		owner.updatehealth("heal")

/atom/movable/screen/alert/status_effect/tarkov/xtg_12
	name = "Антидот xTG-12"
	desc = "Выводит все реагенты из тела."
	icon_state = "TG12"


// MARK: Stimulator SJ-1
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1
	name = "stimulator SJ-1"
	desc = "Боевой стимулятор. Используется для увеличения силы и выносливости перед боем. Уменьшает ощущение боли. Разрешен к применению бойцами спецподразделений. Разработан Terra Group Labs, с маркировкой SJ1. Имеет побочные эффекты."
	icon_state = "SJ1"
	buff_alert = /atom/movable/screen/alert/tarkov/sj1
	buff_duration = 180 SECONDS
	exists_debuff = TRUE
	debuff_duration = 180 SECONDS
	debuff_alert = /atom/movable/screen/alert/tarkov/sj1/debuff

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1/on_start_buff(mob/living/carbon/target)
	add_damage_mod(target, STAMINA, 0.9)
	add_strength_buff(target, 1)
	add_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1/on_finish_buff(mob/living/carbon/target)
	remove_damage_mod(target, STAMINA)
	remove_strength_buff(target)
	remove_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1/on_start_debuff(mob/living/carbon/target)
	add_movespeed_slowdown(target, 0.3)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1/on_finish_debuff(mob/living/carbon/target)
	remove_movespeed_slowdown(target)

/atom/movable/screen/alert/tarkov/sj1
	name = "Стимулятор SJ-1"
	desc = "Вы чувствуете себя сильнее и не обращаете внимания на боль."
	icon_state = "SJ1"

/atom/movable/screen/alert/tarkov/sj1/debuff
	desc = "Вы чувствуете слабость во всем теле."


// MARK: Stimulator SJ-12
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj12
	name = "battle stimulator SJ-12"
	desc = "Разработан для бойцов спецподразделений. Замедляет работу некоторых функций организма и они временно начинают работать с профицитом потребления энергии. Препарат заставляет выбрасывать вазопрессин в гипоталамусе, что приводит к изменению работы надпочечников, снижает температуру тела и повышает внимательность."
	icon_state = "SJ12"
	buff_alert = /atom/movable/screen/alert/tarkov/sj12
	buff_duration = 180 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj12/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_BADASS)
	add_movespeed_slowdown(target, -0.2)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj12/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_BADASS)
	remove_movespeed_slowdown(target)

/atom/movable/screen/alert/tarkov/sj12
	name = "Боевой стимулятор SJ-12"
	desc = "Ваша скорость и внимательность повышена."
	icon_state = "SJ12"


// MARK: Stimulator SJ-6
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6
	name = "battle stimulator SJ-6"
	desc = "Боевой стимулятор. Используется для расширения способностей организма перед боем."
	icon_state = "SJ6"
	buff_alert = /atom/movable/screen/alert/tarkov/sj6
	buff_duration = 240 SECONDS
	exists_debuff = TRUE
	debuff_duration = 60 SECONDS
	debuff_alert = /atom/movable/screen/alert/tarkov/sj6_debuff

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_start_buff(mob/living/carbon/target)
	add_strength_buff(target, 1)
	//TODO add jump gene
	//TODO add regen 0.5 brute/burn

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_finish_buff(mob/living/carbon/target)
	remove_strength_buff(target)
	//TODO remove jump gene
	//TODO remove regen 0.5 brute/burn

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_start_debuff(mob/living/carbon/target)
	add_movespeed_slowdown(target, 0.2)
	//TODO add screen shake

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_finish_debuff(mob/living/carbon/target)
	remove_movespeed_slowdown(target)
	//TODO remove screen shake

/atom/movable/screen/alert/tarkov/sj6
	name = "Боевой стимулятор SJ-6"
	desc = "Возможности вашего организма повышены."
	icon_state = "SJ6"

/atom/movable/screen/alert/tarkov/sj6_debuff
	desc = "Ваш организм истощен."


// MARK: Zagustin
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin
	name = "injector \"Zagustin\""
	desc = "Ингибирует активаторы профибринолизина и тормозит его превращение в фибринолизин. Временно уменьшает кровопотерю и увеличивает регенерацию ран."
	icon_state = "Zagustin"
	buff_alert = /atom/movable/screen/alert/tarkov/zagustin
	buff_duration = 240 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/on_start_buff(mob/living/carbon/target)
	add_bleeding_mod(target, 0.1)
	add_bleeding_regen(target, 5)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/on_finish_buff(mob/living/carbon/target)
	remove_bleeding_mod(target)
	remove_bleeding_regen(target)

/atom/movable/screen/alert/tarkov/zagustin
	name = "Кровоостанавливающее средство \"Загустин\""
	desc = "Уменьшает кровопотерю и ускоряет заживление кровотечений."
	icon_state = "Zagustin"


// MARK: Propital
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/propital
	name = "injector \"Propital\""
	desc = "Стимулирует процессы регенерации, за счет усиления биосинтеза пуриновых и пиримидиновых оснований, РНК, функциональных и ферментативных клеточных элементов. Повышает метаболизм, здоровье и жизнеспособность. Имеет длительные побочные эффекты."
	icon_state = "Propital"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/propital/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	target.apply_status_effect(/datum/status_effect/propital_heal)
	target.adjustCloneLoss(15)

/datum/status_effect/propital_heal
	id = "heal"
	duration = 8 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/tarkov/propital
	var/heal_amount = 10

/datum/status_effect/propital_heal/tick(seconds_between_ticks)
	var/update = NONE
	update |= owner.heal_overall_damage(heal_amount, heal_amount, updating_health = FALSE)
	if(prob(30) && ishuman(owner))
		update |= heal_random_injure(owner)
	if(update)
		owner.updatehealth("heal")
	owner.adjust_nutrition(-5)

/datum/status_effect/propital_heal/proc/heal_random_injure(mob/living/carbon/human/human)
	var/list/obj/item/organ/external/injures = list()
	for(var/obj/item/organ/external/bodypart as anything in human.bodyparts)
		if(isnull(bodypart) || bodypart.is_robotic())
			continue
		if(bodypart.has_fracture())
			injures += bodypart
			continue
		if(bodypart.has_arterial_bleeding())
			injures += bodypart
			continue
		if(bodypart.has_internal_bleeding())
			injures += bodypart
			continue

	if(!length(injures))
		return FALSE

	var/obj/item/organ/external/bodypart = pick(injures)
	if(bodypart.has_fracture())
		bodypart.mend_fracture()
		return TRUE
	if(bodypart.has_arterial_bleeding())
		bodypart.stop_arterial_bleeding()
		return TRUE
	if(bodypart.has_internal_bleeding())
		bodypart.stop_internal_bleeding()
		return TRUE
	return FALSE

/atom/movable/screen/alert/status_effect/tarkov/propital
	name = "Регенеративный препарат \"Пропитал\""
	desc = "Регенерация тела."
	icon_state = "Propital"
