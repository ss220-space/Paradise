#define OBDOLBOS_INTOXICATION "intoxication"
#define OBDOLBOS_EXHAUSTION "exhaustion"
#define OBDOLBOS_NECROSIS "necrosis"
#define OBDOLBOS_BLEEDING "bleeding"
#define OBDOLBOS_PERSONALITY "personality"
#define OBDOLBOS_FLATULENCE "flatulence"
#define OBDOLBOS_HALLUCINATIONS "hallucinations"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov
	name = "tarkov autoinjector"
	desc = "Инъектор из Таркова. Вы не должны видеть это описание."
	icon = 'icons/obj/medicine/tarkov_injectors.dmi'
	icon_state = "Obdolbos2"
	list_reagents = list()
	allow_empty = TRUE
	var/datum/movespeed_modifier/tarkov/movespeed_mod
	var/datum/movespeed_modifier/tarkov/debuff_movespeed_mod
	var/alist/damage_mods
	var/bleeding_mod = 1
	var/bleeding_regen = 1
	/// Override for injectors whose empty sprite does not match the default naming scheme.
	var/empty_icon_state

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/update_icon_state()
	icon_state = spent ? (empty_icon_state || "[initial(icon_state)]_empty") : initial(icon_state)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/has_active_effect(mob/living/target)
	return LAZYACCESS(target.alerts, name)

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

/datum/movespeed_modifier/tarkov/debuff

// MARK: Buff injector
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff
	var/buff_duration = 0
	var/buff_alert
	var/buff_tick_interval = 0
	var/exists_debuff = FALSE
	var/debuff_duration = 0
	var/debuff_alert
	var/debuff_tick_interval = 0
	var/debuff_start_delay = 0
	var/buff_active = FALSE
	var/debuff_active = FALSE
	var/buff_timer_id
	var/buff_tick_timer_id
	var/debuff_timer_id
	var/debuff_tick_timer_id
	var/mob/living/carbon/active_target

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(QDELETED(target) || buff_active)
		return
	if(!can_start_buff(target))
		return
	buff_active = TRUE
	active_target = target
	on_start_buff(target)
	show_alert(target, buff_alert)
	if(buff_tick_interval)
		buff_tick_timer_id = addtimer(CALLBACK(src, PROC_REF(process_buff_tick), target), buff_tick_interval, TIMER_LOOP|TIMER_STOPPABLE)
	if(exists_debuff && debuff_start_delay)
		debuff_timer_id = addtimer(CALLBACK(src, PROC_REF(start_debuff), target), debuff_start_delay, TIMER_STOPPABLE)
	buff_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_buff_timer), target), buff_duration, TIMER_STOPPABLE)

/// Returns whether the buff effect can be started on the target. Override to block the effect while keeping the injection sound and spent injector.
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/can_start_buff(mob/living/carbon/target)
	return TRUE

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_start_buff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_buff_tick(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/process_buff_tick(mob/living/carbon/target)
	if(QDELETED(target) || QDELETED(src))
		return
	on_buff_tick(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/finish_buff_timer(mob/living/carbon/target)
	if(!buff_active)
		return
	buff_active = FALSE
	buff_timer_id = null
	if(buff_tick_timer_id)
		deltimer(buff_tick_timer_id)
		buff_tick_timer_id = null
	if(!QDELETED(target))
		on_finish_buff(target)
	if(!debuff_active)
		clear_alert(target)
	if(!exists_debuff || debuff_active)
		return
	start_debuff(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_finish_buff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/start_debuff(mob/living/carbon/target)
	if(debuff_active || QDELETED(target))
		return
	debuff_active = TRUE
	on_start_debuff(target)
	show_alert(target, debuff_alert)
	if(debuff_tick_interval)
		debuff_tick_timer_id = addtimer(CALLBACK(src, PROC_REF(process_debuff_tick), target), debuff_tick_interval, TIMER_LOOP|TIMER_STOPPABLE)
	debuff_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_debuff_timer), target), debuff_duration, TIMER_STOPPABLE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_start_debuff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_debuff_tick(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/process_debuff_tick(mob/living/carbon/target)
	if(QDELETED(target) || QDELETED(src))
		return
	on_debuff_tick(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/finish_debuff_timer(mob/living/carbon/target)
	if(!debuff_active)
		return
	debuff_active = FALSE
	debuff_timer_id = null
	if(debuff_tick_timer_id)
		deltimer(debuff_tick_timer_id)
		debuff_tick_timer_id = null
	if(!QDELETED(target))
		on_finish_debuff(target)
	clear_alert(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/proc/on_finish_debuff(mob/living/carbon/target)
	return

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/Destroy()
	if(buff_timer_id)
		deltimer(buff_timer_id)
	if(buff_tick_timer_id)
		deltimer(buff_tick_timer_id)
	if(debuff_timer_id)
		deltimer(debuff_timer_id)
	if(debuff_tick_timer_id)
		deltimer(debuff_tick_timer_id)
	if(!QDELETED(active_target))
		if(buff_active)
			on_finish_buff(active_target)
		if(debuff_active)
			on_finish_debuff(active_target)
		if(buff_active || debuff_active)
			clear_alert(active_target)
	active_target = null
	return ..()

// MARK: Template methods
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/show_alert(mob/living/target, alert_type)
	if(alert_type && !QDELETED(target))
		target.throw_alert(name, alert_type)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/clear_alert(mob/living/target)
	if(!QDELETED(target))
		target.clear_alert(name)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_strength_buff(mob/living/target, strength_delta)
	target.apply_status_effect(/datum/status_effect/sport_grouped/strength_level_delta, src, strength_delta)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_strength_buff(mob/living/target)
	target.remove_status_effect(/datum/status_effect/sport_grouped/strength_level_delta, src)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_movespeed_slowdown(mob/living/target, slowdown)
	remove_movespeed_slowdown(target)
	movespeed_mod = new()
	movespeed_mod.multiplicative_slowdown = slowdown
	target.add_movespeed_modifier(movespeed_mod)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_movespeed_slowdown(mob/living/target)
	if(!movespeed_mod)
		return
	target.remove_movespeed_modifier(movespeed_mod)
	movespeed_mod = null

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/add_debuff_movespeed_slowdown(mob/living/target, slowdown)
	remove_debuff_movespeed_slowdown(target)
	debuff_movespeed_mod = new /datum/movespeed_modifier/tarkov/debuff()
	debuff_movespeed_mod.multiplicative_slowdown = slowdown
	target.add_movespeed_modifier(debuff_movespeed_mod)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/remove_debuff_movespeed_slowdown(mob/living/target)
	if(!debuff_movespeed_mod)
		return
	target.remove_movespeed_modifier(debuff_movespeed_mod)
	debuff_movespeed_mod = null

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
	if(!damage_mods)
		return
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

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/damage_eyes(mob/living/carbon/human/target, damage)
	var/obj/item/organ/internal/eyes/eyes = target.get_int_organ(/obj/item/organ/internal/eyes)
	if(eyes)
		eyes.internal_receive_damage(damage)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/regrow_one_limb(mob/living/carbon/human/target)
	var/datum/species/species = target.dna?.species
	if(!species)
		return FALSE
	var/list/missing_limbs = list()
	for(var/limb_zone in species.has_limbs)
		if(!target.bodyparts_by_name[limb_zone])
			missing_limbs += limb_zone
	if(!length(missing_limbs))
		return FALSE
	var/limb_zone = pick(missing_limbs)
	var/list/organ_data = species.has_limbs[limb_zone]
	var/limb_path = organ_data["path"]
	new limb_path(target)
	target.recalculate_limbs_status()
	return TRUE

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/proc/mend_body(mob/living/carbon/human/target)
	for(var/obj/item/organ/external/bodypart as anything in target.bodyparts)
		bodypart.mend_fracture()
		bodypart.stop_internal_bleeding()
		bodypart.stop_arterial_bleeding()
		bodypart.stop_bleeding()

// MARK: P22
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22
	name = "autoinjector P22"
	desc = "Боевой стимулятор Terra Group Labs с маркировкой P22. На время действия защищает от новых переломов и кровотечений, но повышает получаемый физический урон."
	icon_state = "P22"
	buff_alert = /atom/movable/screen/alert/tarkov/p22
	buff_duration = 300 SECONDS
	var/damage_mod = 1.25

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22/get_ru_names()
	return alist(
		NOMINATIVE = "препарат 22",
		GENITIVE = "препарата 22",
		DATIVE = "препарату 22",
		ACCUSATIVE = "препарат 22",
		INSTRUMENTAL = "препаратом 22",
		PREPOSITIONAL = "препарате 22",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22/on_start_buff(mob/living/carbon/target)
	add_damage_mod(target, BRUTE, damage_mod)
	add_trait(target, TRAIT_PREVENT_FRACTURE)
	add_trait(target, TRAIT_BLEEDING_IMMUNE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/p22/on_finish_buff(mob/living/carbon/target)
	remove_damage_mod(target, BRUTE)
	remove_trait(target, TRAIT_PREVENT_FRACTURE)
	remove_trait(target, TRAIT_BLEEDING_IMMUNE)

/atom/movable/screen/alert/tarkov/p22
	name = "Препарат 22"
	desc = "Вы не будете получать новые переломы, внутренние и артериальные кровотечения."
	icon_state = "P22"

// MARK: Antidote xTG-12
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/xtg_12
	name = "antidote xTG-12"
	desc = "Снимает большую часть известных ядов и токсинов. Выводит реагенты из крови, а токсины преобразует в физический урон. Может ухудшить самочувствие."
	icon_state = "TG12"
	custom_price = 500

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/xtg_12/get_ru_names()
	return alist(
		NOMINATIVE = "антидот XTG-12",
		GENITIVE = "антидота XTG-12",
		DATIVE = "антидоту XTG-12",
		ACCUSATIVE = "антидот XTG-12",
		INSTRUMENTAL = "антидотом XTG-12",
		PREPOSITIONAL = "антидоте XTG-12",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/xtg_12/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(!QDELETED(target))
		target.apply_status_effect(/datum/status_effect/antidote_xtg_12)

/datum/status_effect/antidote_xtg_12
	id = "antidote_xtg_12"
	duration = 60 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/tarkov/xtg_12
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
	if(owner.get_damage_amount(TOX) <= 0)
		return
	update |= owner.heal_damage_type(tox_heal_amount, damagetype = TOX, updating_health = FALSE)
	update |= owner.adjustBruteLoss(brute_damage_amount, updating_health = FALSE, forced = TRUE)
	if(update)
		owner.updatehealth("heal")

/atom/movable/screen/alert/status_effect/tarkov/xtg_12
	name = "Антидот XTG-12"
	desc = "Выводит реагенты из тела и нейтрализует токсины."
	icon_state = "TG12"

// MARK: Stimulator SJ-1
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1
	name = "stimulator SJ-1"
	desc = "Боевой стимулятор Terra Group Labs с маркировкой SJ1. Повышает силу, снижает урон по выносливости и притупляет боль. После окончания действия вызывает слабость."
	icon_state = "SJ1"
	buff_alert = /atom/movable/screen/alert/tarkov/sj1
	buff_duration = 180 SECONDS
	exists_debuff = TRUE
	debuff_duration = 30 SECONDS
	debuff_alert = /atom/movable/screen/alert/tarkov/sj1/debuff

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj1/get_ru_names()
	return alist(
		NOMINATIVE = "стимулятор SJ-1",
		GENITIVE = "стимулятора SJ-1",
		DATIVE = "стимулятору SJ-1",
		ACCUSATIVE = "стимулятор SJ-1",
		INSTRUMENTAL = "стимулятором SJ-1",
		PREPOSITIONAL = "стимуляторе SJ-1",
	)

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
	name = "battle stimulator SJ-12 \"Krolik\""
	desc = "Боевой стимулятор для бойцов спецподразделений. Повышает скорость и внимательность, снижая температуру тела."
	icon_state = "SJ12"
	buff_alert = /atom/movable/screen/alert/tarkov/sj12
	buff_duration = 180 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj12/get_ru_names()
	return alist(
		NOMINATIVE = "боевой стимулятор SJ-12 \"Кролик\"",
		GENITIVE = "боевого стимулятора SJ-12 \"Кролик\"",
		DATIVE = "боевому стимулятору SJ-12 \"Кролик\"",
		ACCUSATIVE = "боевой стимулятор SJ-12 \"Кролик\"",
		INSTRUMENTAL = "боевым стимулятором SJ-12 \"Кролик\"",
		PREPOSITIONAL = "боевом стимуляторе SJ-12 \"Кролик\"",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj12/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_BADASS)
	add_movespeed_slowdown(target, -0.2)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj12/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_BADASS)
	remove_movespeed_slowdown(target)

/atom/movable/screen/alert/tarkov/sj12
	name = "Боевой стимулятор SJ-12 \"Кролик\""
	desc = "Ваша скорость и внимательность повышены."
	icon_state = "SJ12"

// MARK: Stimulator SJ-6
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6
	name = "battle stimulator SJ-6"
	desc = "Боевой стимулятор Terra Group Labs с маркировкой SJ6. Усиливает организм, ускоряет регенерацию и даёт возможность совершать прыжки. После окончания действия истощает организм."
	icon_state = "SJ6"
	buff_alert = /atom/movable/screen/alert/tarkov/sj6
	buff_duration = 240 SECONDS
	buff_tick_interval = 1 SECONDS
	exists_debuff = TRUE
	debuff_duration = 60 SECONDS
	debuff_tick_interval = 2 SECONDS
	debuff_alert = /atom/movable/screen/alert/tarkov/sj6_debuff
	var/had_jump_gene = FALSE

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/get_ru_names()
	return alist(
		NOMINATIVE = "боевой стимулятор SJ-6",
		GENITIVE = "боевого стимулятора SJ-6",
		DATIVE = "боевому стимулятору SJ-6",
		ACCUSATIVE = "боевой стимулятор SJ-6",
		INSTRUMENTAL = "боевым стимулятором SJ-6",
		PREPOSITIONAL = "боевом стимуляторе SJ-6",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_start_buff(mob/living/carbon/target)
	add_strength_buff(target, 1)
	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		if(!human_target.dna)
			return
		had_jump_gene = human_target.dna.GetSEState(GLOB.jumpblock)
		if(!had_jump_gene)
			human_target.force_gene_block(GLOB.jumpblock, TRUE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_buff_tick(mob/living/carbon/target)
	target.heal_overall_damage(0.5, 0.5)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_finish_buff(mob/living/carbon/target)
	remove_strength_buff(target)
	if(ishuman(target) && !had_jump_gene)
		var/mob/living/carbon/human/human_target = target
		if(human_target.dna)
			human_target.force_gene_block(GLOB.jumpblock, FALSE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_start_debuff(mob/living/carbon/target)
	add_movespeed_slowdown(target, 0.2)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_debuff_tick(mob/living/carbon/target)
	shake_camera(target, 2 SECONDS, 1)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj6/on_finish_debuff(mob/living/carbon/target)
	remove_movespeed_slowdown(target)

/atom/movable/screen/alert/tarkov/sj6
	name = "Боевой стимулятор SJ-6"
	desc = "Возможности вашего организма повышены."
	icon_state = "SJ6"

/atom/movable/screen/alert/tarkov/sj6_debuff
	desc = "Ваш организм истощен."

// MARK: Stimulator SJ-9
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj9
	name = "experimental stimulator SJ-9"
	desc = "Экспериментальный стимулятор для скрытных операций. Понижает температуру тела и затрудняет обнаружение тепловизорами."
	icon_state = "SJ9"
	empty_icon_state = "S9_empty"
	buff_alert = /atom/movable/screen/alert/tarkov/sj9
	buff_duration = 300 SECONDS
	buff_tick_interval = 1 SECONDS
	var/tick_counter = 0

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj9/get_ru_names()
	return alist(
		NOMINATIVE = "экспериментальный стимулятор SJ-9",
		GENITIVE = "экспериментального стимулятора SJ-9",
		DATIVE = "экспериментальному стимулятору SJ-9",
		ACCUSATIVE = "экспериментальный стимулятор SJ-9",
		INSTRUMENTAL = "экспериментальным стимулятором SJ-9",
		PREPOSITIONAL = "экспериментальном стимуляторе SJ-9",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj9/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_HIDE_FROM_THERMALS)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj9/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_HIDE_FROM_THERMALS)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/sj9/on_buff_tick(mob/living/carbon/target)
	tick_counter++
	if(tick_counter % 5 || !prob(5))
		return
	target.adjust_bodytemperature(-30)

/atom/movable/screen/alert/tarkov/sj9
	name = "Экспериментальный стимулятор SJ-9"
	desc = "Температура тела понижена, вас сложнее заметить тепловизорами."
	icon_state = "SJ9"

// MARK: Zagustin
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin
	name = "injector \"Zagustin\""
	desc = "Гемостатическое средство. Временно уменьшает кровопотерю и ускоряет заживление ран. Несовместимо с другими кровоостанавливающими препаратами."
	icon_state = "Zagustin"
	buff_alert = /atom/movable/screen/alert/tarkov/zagustin
	buff_duration = 180 SECONDS
	buff_tick_interval = 1 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/get_ru_names()
	return alist(
		NOMINATIVE = "гемостатическое средство \"Загустин\"",
		GENITIVE = "гемостатического средства \"Загустин\"",
		DATIVE = "гемостатическому средству \"Загустин\"",
		ACCUSATIVE = "гемостатическое средство \"Загустин\"",
		INSTRUMENTAL = "гемостатическим средством \"Загустин\"",
		PREPOSITIONAL = "гемостатическом средстве \"Загустин\"",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/can_start_buff(mob/living/carbon/target)
	return !(target.reagents.has_reagent(/datum/reagent/medicine/traneksam_acid) || has_active_effect(target))

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/on_start_buff(mob/living/carbon/target)
	add_bleeding_mod(target, 0.1)
	add_bleeding_regen(target, 5)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/on_buff_tick(mob/living/carbon/target)
	if(target.reagents.has_reagent(/datum/reagent/heparin))
		finish_buff_timer(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/zagustin/on_finish_buff(mob/living/carbon/target)
	remove_bleeding_mod(target)
	remove_bleeding_regen(target)

/atom/movable/screen/alert/tarkov/zagustin
	name = "Кровоостанавливающее средство \"Загустин\""
	desc = "Уменьшает кровопотерю и ускоряет заживление кровотечений."
	icon_state = "Zagustin"

// MARK: Obdolbos
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos
	name = "experimental cocktail \"Obdolbos\""
	desc = "Шприц с самодельным препаратом неизвестного состава. Усиливает организм и ускоряет регенерацию, но может вызвать тяжёлые побочные эффекты."
	icon_state = "Obdolbos"
	buff_alert = /atom/movable/screen/alert/tarkov/obdolbos
	buff_duration = 600 SECONDS
	buff_tick_interval = 1 SECONDS
	var/negative_effect
	var/flatulence_cooldown = 0
	/// Timer id for the delayed negative effect.
	var/negative_effect_timer_id
	/// Timer id for restoring stamina regeneration after exhaustion.
	var/restore_stam_regen_timer_id

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/get_ru_names()
	return alist(
		NOMINATIVE = "экспериментальный коктейль \"Обдолбос\"",
		GENITIVE = "экспериментального коктейля \"Обдолбос\"",
		DATIVE = "экспериментальному коктейлю \"Обдолбос\"",
		ACCUSATIVE = "экспериментальный коктейль \"Обдолбос\"",
		INSTRUMENTAL = "экспериментальным коктейлем \"Обдолбос\"",
		PREPOSITIONAL = "экспериментальном коктейле \"Обдолбос\"",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/on_start_buff(mob/living/carbon/target)
	var/current_strength = target.get_strength_level_number()
	add_strength_buff(target, current_strength < 3 ? 3 - current_strength : 1)
	add_movespeed_slowdown(target, -0.3)
	if(prob(50))
		return
	negative_effect = pick(
		OBDOLBOS_INTOXICATION,
		OBDOLBOS_EXHAUSTION,
		OBDOLBOS_NECROSIS,
		OBDOLBOS_BLEEDING,
		OBDOLBOS_PERSONALITY,
		OBDOLBOS_FLATULENCE,
		OBDOLBOS_HALLUCINATIONS,
	)
	negative_effect_timer_id = addtimer(CALLBACK(src, PROC_REF(apply_negative_effect), target, negative_effect), rand(5, 30) SECONDS, TIMER_STOPPABLE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/Destroy()
	if(negative_effect_timer_id)
		deltimer(negative_effect_timer_id)
		negative_effect_timer_id = null
	if(restore_stam_regen_timer_id)
		deltimer(restore_stam_regen_timer_id)
		if(!QDELETED(active_target))
			restore_stam_regen(active_target)
		restore_stam_regen_timer_id = null
	return ..()

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/on_buff_tick(mob/living/carbon/target)
	if(prob(20))
		target.heal_overall_damage(2, 2)
	if(negative_effect == OBDOLBOS_FLATULENCE && world.time >= flatulence_cooldown && prob(5))
		flatulence_cooldown = world.time + 10 SECONDS
		target.emote("fart")
	if(negative_effect != OBDOLBOS_HALLUCINATIONS)
		return
	if(prob(5))
		target.hallucinate_living(pick("sounds", "message", "fake_alert", "battle"))
	if(prob(2))
		shake_camera(target, 5 SECONDS, 1)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/on_finish_buff(mob/living/carbon/target)
	remove_strength_buff(target)
	remove_movespeed_slowdown(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/proc/apply_negative_effect(mob/living/carbon/target, effect)
	negative_effect_timer_id = null
	if(QDELETED(target) || QDELETED(src) || !ishuman(target))
		return
	var/mob/living/carbon/human/human_target = target
	switch(effect)
		if(OBDOLBOS_INTOXICATION)
			target.emote("vomit")
			var/list/obj/item/organ/internal/organs = list()
			for(var/obj/item/organ/internal/organ as anything in human_target.internal_organs)
				if(istype(organ, /obj/item/organ/internal/liver) || istype(organ, /obj/item/organ/internal/eyes))
					continue
				organs += organ
			for(var/i in 1 to min(5, length(organs)))
				var/obj/item/organ/internal/organ = pick_n_take(organs)
				organ.internal_receive_damage(30)
			var/obj/item/organ/internal/liver/liver = human_target.get_int_organ(/obj/item/organ/internal/liver)
			if(liver)
				liver.internal_receive_damage(liver.max_damage)
		if(OBDOLBOS_EXHAUSTION)
			target.setStaminaLoss(target.get_max_stamina())
			target.Knockdown(30 SECONDS)
			target.stam_regen_start_modifier *= 2
			restore_stam_regen_timer_id = addtimer(CALLBACK(src, PROC_REF(restore_stam_regen), target), 180 SECONDS, TIMER_STOPPABLE)
		if(OBDOLBOS_NECROSIS)
			target.emote("cry")
			var/list/obj/item/organ/external/limbs = list()
			for(var/obj/item/organ/external/bodypart as anything in human_target.bodyparts)
				if(bodypart.limb_zone in list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT))
					limbs += bodypart
			if(length(limbs))
				var/obj/item/organ/external/limb = pick(limbs)
				limb.necrotize()
		if(OBDOLBOS_BLEEDING)
			target.emote("scream")
			for(var/i in 1 to 2)
				var/obj/item/organ/external/bodypart = pick(human_target.bodyparts)
				bodypart.internal_bleeding()
			for(var/i in 1 to 2)
				var/obj/item/organ/external/bodypart = pick(human_target.bodyparts)
				bodypart.heavy_bleeding()
			human_target.add_splatter_floor(get_turf(human_target))
		if(OBDOLBOS_PERSONALITY)
			scramble(TRUE, target, 100)
		if(OBDOLBOS_FLATULENCE)
			flatulence_cooldown = world.time + 10 SECONDS
		if(OBDOLBOS_HALLUCINATIONS)
			target.hallucinate_living(pick("sounds", "message", "fake_alert", "battle"))

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/obdolbos/proc/restore_stam_regen(mob/living/carbon/target)
	restore_stam_regen_timer_id = null
	if(!QDELETED(target))
		target.stam_regen_start_modifier /= 2

/atom/movable/screen/alert/tarkov/obdolbos
	name = "Экспериментальный коктейль \"Обдолбос\""
	desc = "Вы чувствуете небывалый прилив сил. Наверное."
	icon_state = "Obdolbos"

// MARK: PNB
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/pnb
	name = "experimental stimulator PNB"
	desc = "Экспериментальный стимулятор с маркировкой ПНБ. Запускает гипертонус мышц, останавливает кровотечения, лечит переломы и восстанавливает одну утраченную конечность. Имеет тяжёлые побочные эффекты."
	icon_state = "PNB"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/pnb/get_ru_names()
	return alist(
		NOMINATIVE = "экспериментальный стимулятор ПНБ",
		GENITIVE = "экспериментального стимулятора ПНБ",
		DATIVE = "экспериментальному стимулятору ПНБ",
		ACCUSATIVE = "экспериментальный стимулятор ПНБ",
		INSTRUMENTAL = "экспериментальным стимулятором ПНБ",
		PREPOSITIONAL = "экспериментальном стимуляторе ПНБ",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/pnb/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(QDELETED(target) || !ishuman(target))
		return
	var/mob/living/carbon/human/human_target = target
	regrow_one_limb(human_target)
	mend_body(human_target)
	human_target.heal_overall_damage(50, 50)
	human_target.adjust_nutrition(-250)
	human_target.Weaken(15 SECONDS)
	human_target.apply_status_effect(/datum/status_effect/pnb_aftermath)

/datum/status_effect/pnb_aftermath
	id = "pnb_aftermath"
	duration = 60 SECONDS
	alert_type = /atom/movable/screen/alert/tarkov/pnb
	var/tick_counter = 0

/datum/status_effect/pnb_aftermath/tick(seconds_between_ticks)
	tick_counter++
	if(tick_counter % 3 == 0 && tick_counter <= 15)
		owner.emote("scream")
	shake_camera(owner, 2 SECONDS, 1)

/atom/movable/screen/alert/tarkov/pnb
	name = "Экспериментальный стимулятор ПНБ"
	desc = "Организм работает на пределе возможностей."
	icon_state = "PNB"

// MARK: 3-(b-TG)
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg
	name = "experimental injector 3-(b-TG)"
	desc = "Экспериментальный препарат \"Ворон\". Даёт подобие теплового зрения, но постепенно повреждает глаза. После окончания действия зрение временно ухудшается."
	icon_state = "BTG"
	buff_alert = /atom/movable/screen/alert/tarkov/btg
	buff_duration = 10 MINUTES
	buff_tick_interval = 1 SECONDS
	var/eye_damage_chance = 2
	var/withdrawal_damage = 5

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg/get_ru_names()
	return alist(
		NOMINATIVE = "экспериментальный препарат \"Ворон\"",
		GENITIVE = "экспериментального препарата \"Ворон\"",
		DATIVE = "экспериментальному препарату \"Ворон\"",
		ACCUSATIVE = "экспериментальный препарат \"Ворон\"",
		INSTRUMENTAL = "экспериментальным препаратом \"Ворон\"",
		PREPOSITIONAL = "экспериментальном препарате \"Ворон\"",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_THERMAL_VISION)
	target.update_sight()

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg/on_buff_tick(mob/living/carbon/target)
	if(!ishuman(target) || !prob(eye_damage_chance))
		return
	var/mob/living/carbon/human/human_target = target
	damage_eyes(human_target, 1)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_THERMAL_VISION)
	target.update_sight()
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/human_target = target
	damage_eyes(human_target, withdrawal_damage)
	human_target.EyeBlurry(15 SECONDS)
	human_target.apply_status_effect(/datum/status_effect/tarkov_btg_withdrawal)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg/low_quality
	name = "degraded injector 3-(b-TG)"
	desc = "Повреждённый экспериментальный препарат \"Ворон\". Действует слабее и быстрее изнашивает глаза."
	buff_duration = 5 MINUTES
	eye_damage_chance = 5
	withdrawal_damage = 10

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/btg/low_quality/get_ru_names()
	return alist(
		NOMINATIVE = "повреждённый экспериментальный препарат \"Ворон\"",
		GENITIVE = "повреждённого экспериментального препарата \"Ворон\"",
		DATIVE = "повреждённому экспериментальному препарату \"Ворон\"",
		ACCUSATIVE = "повреждённый экспериментальный препарат \"Ворон\"",
		INSTRUMENTAL = "повреждённым экспериментальным препаратом \"Ворон\"",
		PREPOSITIONAL = "повреждённом экспериментальном препарате \"Ворон\"",
	)

/datum/status_effect/tarkov_btg_withdrawal
	id = "tarkov_btg_withdrawal"
	duration = 1 MINUTES

/datum/status_effect/tarkov_btg_withdrawal/tick(seconds_between_ticks)
	shake_camera(owner, 2 SECONDS, 1)

/atom/movable/screen/alert/tarkov/btg
	name = "Экспериментальный препарат \"Ворон\""
	desc = "Вы видите тепловые силуэты, но глаза постепенно повреждаются."
	icon_state = "BTG"

// MARK: Meldonin
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin
	name = "injector \"Meldonin\""
	desc = "Боевой стимулятор Terra Group Labs. На время действия защищает от декомпрессии. После окончания действия вызывает кислородное голодание и слабость."
	icon_state = "Meldonin"
	custom_price = 300
	buff_alert = /atom/movable/screen/alert/tarkov/meldonin
	buff_duration = 300 SECONDS
	exists_debuff = TRUE
	debuff_duration = 60 SECONDS
	debuff_tick_interval = 1 SECONDS
	debuff_alert = /atom/movable/screen/alert/tarkov/meldonin/debuff
	var/debuff_tick_counter = 0

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin/get_ru_names()
	return alist(
		NOMINATIVE = "препарат Мельдонин",
		GENITIVE = "препарата Мельдонин",
		DATIVE = "препарату Мельдонин",
		ACCUSATIVE = "препарат Мельдонин",
		INSTRUMENTAL = "препаратом Мельдонин",
		PREPOSITIONAL = "препарате Мельдонин",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_RESIST_LOW_PRESSURE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_RESIST_LOW_PRESSURE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin/on_start_debuff(mob/living/carbon/target)
	add_debuff_movespeed_slowdown(target, 0.15)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin/on_debuff_tick(mob/living/carbon/target)
	debuff_tick_counter++
	if(debuff_tick_counter <= 30)
		target.adjustOxyLoss(5)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/meldonin/on_finish_debuff(mob/living/carbon/target)
	remove_debuff_movespeed_slowdown(target)

/atom/movable/screen/alert/tarkov/meldonin
	name = "Препарат Мельдонин"
	desc = "Организм защищён от декомпрессии."
	icon_state = "Meldonin"

/atom/movable/screen/alert/tarkov/meldonin/debuff
	desc = "Вам не хватает воздуха, движения замедлены."

// MARK: Trimadol
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol
	name = "injector \"Trimadol\""
	desc = "Опиоидный анальгетик для бойцов спецподразделений. Ускоряет восстановление выносливости, снимает боль и немного повышает скорость. После окончания действия истощает организм."
	icon_state = "Trimadol"
	buff_alert = /atom/movable/screen/alert/tarkov/trimadol
	buff_duration = 90 SECONDS
	exists_debuff = TRUE
	debuff_duration = 60 SECONDS
	debuff_start_delay = 60 SECONDS
	debuff_tick_interval = 1 SECONDS
	debuff_alert = /atom/movable/screen/alert/tarkov/trimadol/debuff
	/// Timer id for removing the stamina regeneration block during the debuff.
	var/remove_stamina_block_timer_id

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/get_ru_names()
	return alist(
		NOMINATIVE = "препарат Тримадол",
		GENITIVE = "препарата Тримадол",
		DATIVE = "препарату Тримадол",
		ACCUSATIVE = "препарат Тримадол",
		INSTRUMENTAL = "препаратом Тримадол",
		PREPOSITIONAL = "препарате Тримадол",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)
	add_trait(target, TRAIT_NO_PAIN)
	add_trait(target, TRAIT_NO_PAIN_HUD)
	add_movespeed_slowdown(target, -0.2)
	target.stam_regen_start_modifier *= 0.1
	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		human_target.physiology.knockdown_mod *= 0.5

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)
	remove_trait(target, TRAIT_NO_PAIN)
	remove_trait(target, TRAIT_NO_PAIN_HUD)
	remove_movespeed_slowdown(target)
	target.stam_regen_start_modifier *= 10
	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		human_target.physiology.knockdown_mod /= 0.5

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/Destroy()
	if(remove_stamina_block_timer_id)
		deltimer(remove_stamina_block_timer_id)
		remove_stamina_block_timer_id = null
	if(!QDELETED(active_target))
		remove_trait(active_target, TRAIT_BLOCK_STAMINA_REGEN)
	return ..()

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/on_start_debuff(mob/living/carbon/target)
	add_trait(target, TRAIT_BLOCK_STAMINA_REGEN)
	target.adjust_nutrition(-60)
	remove_stamina_block_timer_id = addtimer(CALLBACK(src, PROC_REF(remove_stamina_block), target), 30 SECONDS, TIMER_STOPPABLE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/on_debuff_tick(mob/living/carbon/target)
	shake_camera(target, 2 SECONDS, 1)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/on_finish_debuff(mob/living/carbon/target)
	remove_stamina_block(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/trimadol/proc/remove_stamina_block(mob/living/carbon/target)
	remove_stamina_block_timer_id = null
	if(!QDELETED(src) && !QDELETED(target))
		remove_trait(target, TRAIT_BLOCK_STAMINA_REGEN)

/atom/movable/screen/alert/tarkov/trimadol
	name = "Препарат Тримадол"
	desc = "Боль притуплена, выносливость восстанавливается быстрее."
	icon_state = "Trimadol"

/atom/movable/screen/alert/tarkov/trimadol/debuff
	desc = "Организм истощён, выносливость не восстанавливается."

// MARK: Propital
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/propital
	name = "injector \"Propital\""
	desc = "Регенеративный препарат. Ускоряет заживление тканей, помогает при переломах и кровотечениях. Наносит генетический урон и расходует питательные вещества."
	icon_state = "Propital"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/propital/get_ru_names()
	return alist(
		NOMINATIVE = "инъектор \"Пропитал\"",
		GENITIVE = "инъектора \"Пропитал\"",
		DATIVE = "инъектору \"Пропитал\"",
		ACCUSATIVE = "инъектор \"Пропитал\"",
		INSTRUMENTAL = "инъектором \"Пропитал\"",
		PREPOSITIONAL = "инъекторе \"Пропитал\"",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/propital/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(QDELETED(target))
		return
	target.apply_status_effect(/datum/status_effect/propital_heal)
	target.adjustCloneLoss(15)

/datum/status_effect/propital_heal
	id = "propital_heal"
	duration = 30 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/tarkov/propital
	var/heal_amount = 10

/datum/status_effect/propital_heal/tick(seconds_between_ticks)
	var/update = NONE
	update |= owner.heal_overall_damage(heal_amount, heal_amount, updating_health = FALSE)
	if(prob(10) && ishuman(owner))
		update |= heal_random_injure(owner)
	if(update)
		owner.updatehealth("heal")
	owner.adjust_nutrition(-5)

/datum/status_effect/propital_heal/proc/heal_random_injure(mob/living/carbon/human/human)
	var/list/obj/item/organ/external/injures = list()
	for(var/obj/item/organ/external/bodypart as anything in human.bodyparts)
		if(isnull(bodypart) || bodypart.is_robotic())
			continue
		if(bodypart.has_fracture() || bodypart.has_arterial_bleeding() || bodypart.has_internal_bleeding())
			injures += bodypart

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

// MARK: eTG-change
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/etg
	name = "stimulator eTG-change"
	desc = "Мощный стимулятор процессов регенерации. Мгновенно снимает оглушение и замедление, восстанавливает половину выносливости."
	icon_state = "ETG"
	custom_price = 250

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/etg/get_ru_names()
	return alist(
		NOMINATIVE = "стимулятор eTG",
		GENITIVE = "стимулятора eTG",
		DATIVE = "стимулятору eTG",
		ACCUSATIVE = "стимулятор eTG",
		INSTRUMENTAL = "стимулятором eTG",
		PREPOSITIONAL = "стимуляторе eTG",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/etg/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(QDELETED(target))
		return
	target.SetStunned(0)
	target.SetWeakened(0)
	target.SetKnockdown(0)
	target.SetImmobilized(0)
	target.SetParalysis(0)
	target.SetSlowed(0)
	target.setStaminaLoss(target.getStaminaLoss() * 0.5)
	target.set_resting(FALSE, instant = TRUE)
	target.get_up(instant = TRUE)

// MARK: MULE
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/mule
	name = "stimulator M.U.L.E."
	desc = "Muscule Ultra Large Exciter. Позволяет организму долгое время переносить повышенные нагрузки и игнорировать замедление от переноски грузов. После окончания действия расходует силы."
	icon_state = "MULE"
	buff_alert = /atom/movable/screen/alert/tarkov/mule
	buff_duration = 300 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/mule/get_ru_names()
	return alist(
		NOMINATIVE = "стимулятор MULE",
		GENITIVE = "стимулятора MULE",
		DATIVE = "стимулятору MULE",
		ACCUSATIVE = "стимулятор MULE",
		INSTRUMENTAL = "стимулятором MULE",
		PREPOSITIONAL = "стимуляторе MULE",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/mule/on_start_buff(mob/living/carbon/target)
	var/current_strength = target.get_strength_level_number()
	if(current_strength < 5)
		add_strength_buff(target, 5 - current_strength)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/mule/on_finish_buff(mob/living/carbon/target)
	remove_strength_buff(target)
	target.adjust_nutrition(-30)
	target.adjustStaminaLoss(target.get_max_stamina() * 0.5)

/atom/movable/screen/alert/tarkov/mule
	name = "Стимулятор MULE"
	desc = "Вам не страшны тяжёлые нагрузки."
	icon_state = "MULE"

// MARK: Perfotoran
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/perfa
	name = "stimulator Perfotoran"
	desc = "Кровезаменитель с функцией переноса кислорода. Выводит реагенты и радиацию, лечит токсины и кислородное голодание. Не работает при мёртвой печени."
	icon_state = "Perfa"
	custom_price = 300
	buff_alert = /atom/movable/screen/alert/tarkov/perfa
	buff_duration = 180 SECONDS
	buff_tick_interval = 1 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/perfa/get_ru_names()
	return alist(
		NOMINATIVE = "стимулятор Перфоторан",
		GENITIVE = "стимулятора Перфоторан",
		DATIVE = "стимулятору Перфоторан",
		ACCUSATIVE = "стимулятор Перфоторан",
		INSTRUMENTAL = "стимулятором Перфоторан",
		PREPOSITIONAL = "стимуляторе Перфоторан",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/perfa/can_start_buff(mob/living/carbon/target)
	if(has_active_effect(target))
		return FALSE
	var/obj/item/organ/internal/liver/liver = target.get_int_organ(/obj/item/organ/internal/liver)
	return liver && !liver.is_dead()

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/perfa/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	if(!QDELETED(target) && has_active_effect(target))
		target.adjustToxLoss(35)
	return ..()

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/perfa/on_buff_tick(mob/living/carbon/target)
	var/obj/item/organ/internal/liver/liver = target.get_int_organ(/obj/item/organ/internal/liver)
	if(!liver || liver.is_dead())
		finish_buff_timer(target)
		return
	if(target.reagents.total_volume > 0)
		target.reagents.remove_any(3)
	target.heal_damages(tox = 5, oxy = 5)
	var/datum/component/irradiated/radiation = target.GetComponent(/datum/component/irradiated)
	if(radiation)
		qdel(radiation)

/atom/movable/screen/alert/tarkov/perfa
	name = "Стимулятор Перфоторан"
	desc = "Организм очищается от токсинов и радиации."
	icon_state = "Perfa"

// MARK: L1
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/l1
	name = "noradrenaline injector"
	desc = "Одноразовый шприц с препаратом L1 на основе норадреналина. Мгновенно снимает оглушение и восстанавливает силы."
	icon_state = "L1"

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/l1/get_ru_names()
	return alist(
		NOMINATIVE = "инъектор норадреналина",
		GENITIVE = "инъектора норадреналина",
		DATIVE = "инъектору норадреналина",
		ACCUSATIVE = "инъектор норадреналина",
		INSTRUMENTAL = "инъектором норадреналина",
		PREPOSITIONAL = "инъекторе норадреналина",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/l1/on_success_inject(mob/living/carbon/target, mob/living/user, def_zone)
	. = ..()
	if(QDELETED(target))
		return
	target.SetStunned(0)
	target.SetWeakened(0)
	target.SetKnockdown(0)
	target.SetImmobilized(0)
	target.SetParalysis(0)
	target.setStaminaLoss(0)
	target.set_resting(FALSE, instant = TRUE)
	target.get_up(instant = TRUE)
	target.apply_status_effect(/datum/status_effect/adrenaline)

// MARK: Adrenaline
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/adrenaline
	name = "adrenaline injector"
	desc = "Стерильный одноразовый шприц с адреналином. Временно повышает скорость и восстановление выносливости, притупляет боль и переломы, но делает организм уязвимее к физическому урону."
	icon_state = "Adrenalin"
	buff_alert = /atom/movable/screen/alert/tarkov/adrenaline
	buff_duration = 60 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/adrenaline/get_ru_names()
	return alist(
		NOMINATIVE = "инъектор адреналина",
		GENITIVE = "инъектора адреналина",
		DATIVE = "инъектору адреналина",
		ACCUSATIVE = "инъектор адреналина",
		INSTRUMENTAL = "инъектором адреналина",
		PREPOSITIONAL = "инъекторе адреналина",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/adrenaline/on_start_buff(mob/living/carbon/target)
	add_movespeed_slowdown(target, -0.3)
	target.stam_regen_start_modifier *= 0.5
	add_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)
	add_fracture_effect_ignore(target)
	add_damage_mod(target, BRUTE, 1.2)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/adrenaline/on_finish_buff(mob/living/carbon/target)
	remove_movespeed_slowdown(target)
	target.stam_regen_start_modifier *= 2
	remove_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)
	remove_fracture_effect_ignore(target)
	remove_damage_mod(target, BRUTE)

/atom/movable/screen/alert/tarkov/adrenaline
	name = "Инъектор адреналина"
	desc = "Скорость и восстановление выносливости повышены."
	icon_state = "Adrenalin"

// MARK: Morphine
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/morphine
	name = "morphine injector"
	desc = "Одноразовый шприц с морфием. Снимает боль и игнорирует переломы, но может вызвать сонливость."
	icon_state = "Morphine"
	empty_icon_state = "Morhine_empty"
	buff_alert = /atom/movable/screen/alert/tarkov/morphine
	buff_duration = 180 SECONDS
	buff_tick_interval = 1 SECONDS

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/morphine/get_ru_names()
	return alist(
		NOMINATIVE = "инъектор с морфием",
		GENITIVE = "инъектора с морфием",
		DATIVE = "инъектору с морфием",
		ACCUSATIVE = "инъектор с морфием",
		INSTRUMENTAL = "инъектором с морфием",
		PREPOSITIONAL = "инъекторе с морфием",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/morphine/on_start_buff(mob/living/carbon/target)
	add_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)
	add_trait(target, TRAIT_NO_PAIN)
	add_trait(target, TRAIT_NO_PAIN_HUD)
	add_fracture_effect_ignore(target)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/morphine/on_buff_tick(mob/living/carbon/target)
	if(prob(1))
		target.Sleeping(10 SECONDS)
	if(prob(5))
		target.emote("yawn")

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/morphine/on_finish_buff(mob/living/carbon/target)
	remove_trait(target, TRAIT_IGNOREDAMAGESLOWDOWN)
	remove_trait(target, TRAIT_NO_PAIN)
	remove_trait(target, TRAIT_NO_PAIN_HUD)
	remove_fracture_effect_ignore(target)

/atom/movable/screen/alert/tarkov/morphine
	name = "Инъектор с морфием"
	desc = "Боль и переломы больше не мешают вам."
	icon_state = "Morphine"

// MARK: AHF1-M
/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m
	name = "hemostatic AHF1-M"
	desc = "Военный коагулянт на основе антигемофильного фактора. Останавливает текущие кровотечения, ускоряет их заживление и защищает от новых. Расходует питательные вещества."
	icon_state = "ANFIM"
	custom_price = 900
	buff_alert = /atom/movable/screen/alert/tarkov/ahf1m
	buff_duration = 300 SECONDS
	buff_tick_interval = 3 SECONDS
	var/bleeding_immunity_timer_id
	/// Timer id for healing one internal bleeding after the buff starts.
	var/heal_internal_bleeding_timer_id

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/get_ru_names()
	return alist(
		NOMINATIVE = "кровоостанавливающий препарат AHF1-M",
		GENITIVE = "кровоостанавливающего препарата AHF1-M",
		DATIVE = "кровоостанавливающему препарату AHF1-M",
		ACCUSATIVE = "кровоостанавливающий препарат AHF1-M",
		INSTRUMENTAL = "кровоостанавливающим препаратом AHF1-M",
		PREPOSITIONAL = "кровоостанавливающем препарате AHF1-M",
	)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/Destroy()
	if(bleeding_immunity_timer_id)
		deltimer(bleeding_immunity_timer_id)
		bleeding_immunity_timer_id = null
	if(heal_internal_bleeding_timer_id)
		deltimer(heal_internal_bleeding_timer_id)
		heal_internal_bleeding_timer_id = null
	return ..()

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/on_start_buff(mob/living/carbon/target)
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/human_target = target
	for(var/obj/item/organ/external/bodypart as anything in human_target.bodyparts)
		if(bodypart.bleeding_amount > 0)
			bodypart.suppress_bloodloss(human_target, human_target, bodypart.bleeding_amount, 300 SECONDS)
	add_bleeding_regen(human_target, 2)
	add_trait(human_target, TRAIT_BLEEDING_IMMUNE)
	bleeding_immunity_timer_id = addtimer(CALLBACK(src, PROC_REF(remove_bleeding_immunity), human_target), 180 SECONDS, TIMER_STOPPABLE)
	heal_internal_bleeding_timer_id = addtimer(CALLBACK(src, PROC_REF(heal_internal_bleeding), human_target), 180 SECONDS, TIMER_STOPPABLE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/on_buff_tick(mob/living/carbon/target)
	target.adjust_nutrition(-1)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/on_finish_buff(mob/living/carbon/target)
	remove_bleeding_regen(target)
	remove_trait(target, TRAIT_BLEEDING_IMMUNE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/proc/remove_bleeding_immunity(mob/living/carbon/target)
	bleeding_immunity_timer_id = null
	if(!QDELETED(src) && !QDELETED(target))
		remove_trait(target, TRAIT_BLEEDING_IMMUNE)

/obj/item/reagent_containers/hypospray/autoinjector/tarkov/buff/ahf1m/proc/heal_internal_bleeding(mob/living/carbon/human/target)
	heal_internal_bleeding_timer_id = null
	if(QDELETED(src) || QDELETED(target))
		return
	for(var/obj/item/organ/external/bodypart as anything in target.bodyparts)
		if(bodypart.has_internal_bleeding())
			bodypart.stop_internal_bleeding()
			return

/atom/movable/screen/alert/tarkov/ahf1m
	name = "Кровоостанавливающий препарат AHF1-M"
	desc = "Кровотечения остановлены, новые не появляются."
	icon_state = "ANFIM"

#undef OBDOLBOS_INTOXICATION
#undef OBDOLBOS_EXHAUSTION
#undef OBDOLBOS_NECROSIS
#undef OBDOLBOS_BLEEDING
#undef OBDOLBOS_PERSONALITY
#undef OBDOLBOS_FLATULENCE
#undef OBDOLBOS_HALLUCINATIONS
