/// Basic Tarkov injector
/obj/item/reagent_containers/hypospray/autoinjector/tarkov
	name = "tarkov autoinjector"
	desc = "Инъектор из таркова. Вы не должны видеть это описание."
	icon = 'icons/obj/medicine/tarkov_injectors.dmi'
	icon_state = "Obdolbos2"
	list_reagents = list()
	allow_empty = TRUE

// MARK: P22
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/p22
	name = "autoinjector P22"
	desc = "Боевой стимулятор. Разработан Terra Group Labs, с маркировкой P22. Позволяет получать меньшие повреждения костям и сосудам при физическом воздействии за счет пассивного включения в работу внутренней мускулатуры."
	icon_state = "P22"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/p22/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	//TODO vakons: доделать после мержа PR#9036 будет использовать эффект игнора переломов оттуда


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

