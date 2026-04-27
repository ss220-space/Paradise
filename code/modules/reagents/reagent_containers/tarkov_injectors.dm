/// Basic Tarkov injector
/obj/item/reagent_containers/hypospray/autoinjector/tarkov
	name = "tarkov autoinjector"
	desc = "Инъектор из таркова. Вы не должны видеть это описание."
	icon = 'icons/obj/medicine/tarkov_injectors.dmi'
	icon_state = "Obdolbos2"
	list_reagents = list()
	allow_empty = TRUE
	/// Alert for effect
	var/alert_type = null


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

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/show_alert(mob/living/target)
	if(alert_type)
		target.throw_alert(name, alert_type)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/clear_alert(mob/living/target)
	target.clear_alert(name)

/datum/movespeed_modifier/tarkov
	movetypes = GROUND
	blacklisted_movetypes = (FLYING|FLOATING)
	conflicts_with = MOVE_CONFLICT_GOTTAGOFAST


// MARK: P22
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/p22
	name = "autoinjector P22"
	desc = "Боевой стимулятор. Разработан Terra Group Labs, с маркировкой P22. Позволяет получать меньшие повреждения костям и сосудам при физическом воздействии за счет пассивного включения в работу внутренней мускулатуры."
	icon_state = "P22"
	alert_type = /atom/movable/screen/alert/tarkov/p22
	var/effect_duration = 300 SECONDS
	var/damage_mod = 1.25

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/p22/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(!ishuman(target))
		return
	show_alert(target)
	var/mob/living/carbon/human/human_target = target
	human_target.add_fracture_ignore_trait(src)
	RegisterSignal(human_target, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(get_damage_mod))
	addtimer(CALLBACK(src, PROC_REF(on_finish_effect), human_target), effect_duration)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/p22/proc/on_finish_effect(mob/living/carbon/human/human_target)
	human_target.remove_fracture_ignore_trait(src)
	UnregisterSignal(human_target, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	clear_alert(human_target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/p22/proc/get_damage_mod(datum/source, list/damage_mods, damage_amount, damagetype, def_zone, sharp, obj/item/used_weapon)
	SIGNAL_HANDLER
	if(damagetype == BRUTE)
		damage_mods += damage_mod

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
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj1
	name = "stimulator SJ-1"
	desc = "Боевой стимулятор. Используется для увеличения силы и выносливости перед боем. Уменьшает ощущение боли. Разрешен к применению бойцами спецподразделений. Разработан Terra Group Labs, с маркировкой SJ1. Имеет побочные эффекты."
	icon_state = "SJ1"
	alert_type = /atom/movable/screen/alert/tarkov/sj1
	var/effect_duration = 180 SECONDS
	var/stamina_mod = 0.9

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj1/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	show_alert(target)
	target.apply_status_effect(/datum/status_effect/sport_grouped/strength_level_delta, src, 1)
	RegisterSignal(target, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(get_stamina_damage_mod))
	ADD_TRAIT(target, TRAIT_IGNOREDAMAGESLOWDOWN, UNIQUE_TRAIT_SOURCE(src))
	addtimer(CALLBACK(src, PROC_REF(on_finish_effect), target), effect_duration)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj1/proc/get_stamina_damage_mod(datum/source, list/damage_mods, damage_amount, damagetype, def_zone, sharp, obj/item/used_weapon)
	SIGNAL_HANDLER
	if(damagetype == STAMINA)
		damage_mods += stamina_mod

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj1/proc/on_finish_effect(mob/living/carbon/target)
	target.remove_status_effect(/datum/status_effect/sport_grouped/strength_level_delta, src)
	UnregisterSignal(target, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	REMOVE_TRAIT(target, TRAIT_IGNOREDAMAGESLOWDOWN, UNIQUE_TRAIT_SOURCE(src))
	clear_alert(target)
	target.throw_alert(name, /atom/movable/screen/alert/tarkov/sj1/debuff)
	target.add_movespeed_modifier(/datum/movespeed_modifier/tarkov/sj1)
	addtimer(CALLBACK(src, PROC_REF(on_finish_debuff_effect), target), effect_duration)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj1/proc/on_finish_debuff_effect(mob/living/carbon/target)
	target.remove_movespeed_modifier(/datum/movespeed_modifier/tarkov/sj1)
	clear_alert(target)

/atom/movable/screen/alert/tarkov/sj1
	name = "Стимулятор SJ-1"
	desc = "Вы чувствуете себя сильнее и не обращаете внимания на боль."
	icon_state = "SJ1"

/atom/movable/screen/alert/tarkov/sj1/debuff
	desc = "Вы чувствуете слабость во всем теле."

/datum/movespeed_modifier/tarkov/sj1
	multiplicative_slowdown = 0.3

// MARK: Stimulator SJ-12
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj12
	name = "battle stimulator SJ-12"
	desc = "Разработан для бойцов спецподразделений. Замедляет работу некоторых функций организма и они временно начинают работать с профицитом потребления энергии. Препарат заставляет выбрасывать вазопрессин в гипоталамусе, что приводит к изменению работы надпочечников, снижает температуру тела и повышает внимательность."
	icon_state = "SJ12"
	alert_type = /atom/movable/screen/alert/tarkov/sj12
	var/effect_duration = 180 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj12/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	show_alert(target)
	ADD_TRAIT(target, TRAIT_BADASS, UNIQUE_TRAIT_SOURCE(src))
	target.add_movespeed_modifier(/datum/movespeed_modifier/tarkov/sj12)
	addtimer(CALLBACK(src, PROC_REF(on_finish_effect), target), effect_duration)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/sj12/proc/on_finish_effect(mob/living/carbon/target)
	REMOVE_TRAIT(target, TRAIT_BADASS, UNIQUE_TRAIT_SOURCE(src))
	target.remove_movespeed_modifier(/datum/movespeed_modifier/tarkov/sj12)
	clear_alert(target)

/atom/movable/screen/alert/tarkov/sj12
	name = "Боевой стимулятор SJ-12"
	desc = "Ваша скорость и внимательность повышена."
	icon_state = "SJ12"

/datum/movespeed_modifier/tarkov/sj12
	multiplicative_slowdown = -0.2
