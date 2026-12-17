//Largely beneficial effects go here, even if they have drawbacks. An example is provided in Shadow Mend.

/datum/status_effect/his_grace
	id = "his_grace"
	tick_interval = 0.4 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/his_grace
	var/bloodlust = 0
	var/mend_fractures_chance = 3
	var/regenerate_limbs_chance = 1

/atom/movable/screen/alert/status_effect/his_grace
	name = "Его Светлость"
	desc = "Его Светлость голоден, и вы обязаны Его насытить."
	icon_state = "his_grace"
	alerttooltipstyle = "hisgrace"

/atom/movable/screen/alert/status_effect/his_grace/MouseEntered(location,control,params)
	desc = initial(desc)
	var/datum/status_effect/his_grace/HG = attached_effect
	desc += "[span_fontsize3("<br><b>Текущая кровожадность: [HG.bloodlust]</b>")]\
	<br>Поглотит тебя на уровне кровожадности: [span_boldwarning("[HIS_GRACE_CONSUME_OWNER]")]"
	return ..()

/datum/status_effect/his_grace/on_apply()
	owner.add_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))
	ADD_TRAIT(owner, TRAIT_DEFLECT_BOLAS, HIS_GRACE_TRAIT)
	owner.ignore_slowdown(TRAIT_STATUS_EFFECT(id))
	return ..()

/datum/status_effect/his_grace/on_remove()
	owner.remove_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))
	REMOVE_TRAIT(owner, TRAIT_DEFLECT_BOLAS, HIS_GRACE_TRAIT)
	owner.unignore_slowdown(TRAIT_STATUS_EFFECT(id))

/datum/status_effect/his_grace/tick(seconds_between_ticks)
	var/mob/living/carbon/human/human = owner
	bloodlust = 0
	var/graces = 0
	var/obj/item/his_grace/HG = human.find_item(/obj/item/his_grace)
	if(HG)
		if(HG.bloodthirst > bloodlust)
			bloodlust = HG.bloodthirst
		if(HG.awakened)
			graces++
	if(!graces)
		human.apply_status_effect(/datum/status_effect/his_wrath)
		qdel(src)
		return
	var/update = NONE
	update |= human.heal_overall_damage(2.5, 2.5, updating_health = FALSE, affect_robotic = TRUE)
	update |= human.adjustToxLoss(-2, updating_health = FALSE, forced = TRUE)
	update |= human.adjustOxyLoss(-5, updating_health = FALSE)
	update |= human.adjustCloneLoss(-2.5, FALSE)
	update |= human.setStaminaLoss(0, FALSE)
	if(update)
		human.updatehealth()
	remove_debuffs(human)
	heal_bones(human)
	regenerate_limbs(human)

/datum/status_effect/his_grace/proc/remove_debuffs(mob/living/carbon/human/owner)
	owner.AdjustDizzy(-20 SECONDS)
	owner.AdjustDrowsy(-20 SECONDS)
	owner.SetSleeping(0)
	owner.SetSlowed(0)
	owner.SetConfused(0)

/datum/status_effect/his_grace/proc/heal_bones(mob/living/carbon/human/owner)
	if(prob(100-mend_fractures_chance))
		return

	var/obj/item/organ/external/bodypart = safepick(owner.check_fractures())
	bodypart?.mend_fracture()

/datum/status_effect/his_grace/proc/regenerate_limbs(mob/living/carbon/human/owner)
	if(prob(100-regenerate_limbs_chance))
		return

	owner.check_and_regenerate_organs()

/datum/status_effect/shadow_mend
	id = "shadow_mend"
	duration = 30
	alert_type = /atom/movable/screen/alert/status_effect/shadow_mend

/atom/movable/screen/alert/status_effect/shadow_mend
	name = "Теневой исцеление"
	desc = "Тёмные энергии обволакивают ваши раны, запечатывая их, но за определённую цену. После исцеления вы будете медленно терять здоровье каждые 3 секунды, в течение 30 секунд."
	icon_state = "shadow_mend"

/datum/status_effect/shadow_mend/on_apply()
	owner.visible_message(span_notice("Фиолетовый свет обволакивает тело [owner]!"), span_notice("Фиолетовый свет обволакивает ваше тело!"))
	playsound(owner, 'sound/magic/teleport_app.ogg', 50, TRUE)
	return ..()

/datum/status_effect/shadow_mend/tick(seconds_between_ticks)
	owner.heal_overall_damage(15, 15)

/datum/status_effect/shadow_mend/on_remove()
	owner.visible_message(span_warning("Фиолетовый свет вокруг [owner] становится чёрным!"), span_warning("Щупальца вокруг вас сжимаются и забирают свою цену..."))
	playsound(owner, 'sound/magic/teleport_diss.ogg', 50, TRUE)
	owner.apply_status_effect(STATUS_EFFECT_VOID_PRICE)

/datum/status_effect/shadow_empower
	id = "shadow_empower"
	alert_type = /atom/movable/screen/alert/status_effect/shadow_empower

/atom/movable/screen/alert/status_effect/shadow_empower
	name = "Усиление тьмой"
	desc = "Ваше тело усилено тьмой, и теперь вы исцеляетесь гораздо лучше."
	icon_state = "glare"

/datum/status_effect/shadow_empower/on_apply()
	to_chat(owner, span_revenbignotice("Вы чувствуете себя усиленным тьмой!"))
	playsound(owner, 'sound/magic/teleport_app.ogg', 50, TRUE)
	return TRUE

/datum/status_effect/shadow_empower/tick(seconds_between_ticks)
	if(ishuman(owner) && owner.stat != DEAD)
		var/mob/living/carbon/human/human = owner
		human.heal_overall_damage(1,1)
		human.adjustToxLoss(-0.5)
		human.adjustBrainLoss(-1)
		human.adjustCloneLoss(-0.5)
		human.SetKnockdown(0)
		if(prob(15))
			var/obj/item/organ/external/bodypart = safepick(human.check_fractures())
			bodypart?.mend_fracture()
		if(prob(1))
			human.check_and_regenerate_organs()

/datum/status_effect/shadow_empower/on_remove()
	to_chat(owner, span_revenbignotice("Вы чувствуете истощение! Тьма больше не поддерживает вас!"))
	playsound(owner, 'sound/magic/teleport_diss.ogg', 50, TRUE)

/datum/status_effect/void_price
	id = "void_price"
	duration = 30 SECONDS
	tick_interval = 3 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/void_price
	/// This is how much hp you lose per tick. Each time the buff is refreshed, it increased by 1. Healing too much in a short period of time will cause your swift demise
	var/price = 3

/atom/movable/screen/alert/status_effect/void_price
	name = "Цена бездны"
	desc = "Чёрные щупальца сжимают вас, впиваясь зловещими шипами в вашу плоть."
	icon_state = "shadow_mend"

/datum/status_effect/void_price/tick(seconds_between_ticks)
	playsound(owner, 'sound/weapons/bite.ogg', 50, TRUE)
	owner.adjustBruteLoss(price)

/datum/status_effect/void_price/refresh(effect, ...)
	price++
	return ..()

/datum/status_effect/blooddrunk
	id = "blooddrunk"
	duration = 10
	tick_interval = 0
	alert_type = /atom/movable/screen/alert/status_effect/blooddrunk

/atom/movable/screen/alert/status_effect/blooddrunk
	name = "Одурманенный кровью"
	desc = "Вы одурманены кровью! Ваш пульс бьётся в ушах! Ничто не может причинить вам вреда!" //not true, and the item description mentions its actual effect
	icon_state = "blooddrunk"

/datum/status_effect/blooddrunk/on_apply()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.physiology.brute_mod *= 0.1
		human_owner.physiology.burn_mod *= 0.1
		human_owner.physiology.tox_mod *= 0.1
		human_owner.physiology.oxy_mod *= 0.1
		human_owner.physiology.clone_mod *= 0.1
		human_owner.physiology.stamina_mod *= 0.1
	add_attack_logs(owner, owner, "gained blood-drunk stun immunity", ATKLOG_ALL)
	owner.ignore_slowdown(TRAIT_STATUS_EFFECT(id))
	owner.add_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, KNOCKDOWN), priority = 4)
	owner.playsound_local(get_turf(owner), 'sound/effects/singlebeat.ogg', 40, TRUE, use_reverb = FALSE)
	return TRUE

/datum/status_effect/blooddrunk/on_remove()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.physiology.brute_mod *= 10
		human_owner.physiology.burn_mod *= 10
		human_owner.physiology.tox_mod *= 10
		human_owner.physiology.oxy_mod *= 10
		human_owner.physiology.clone_mod *= 10
		human_owner.physiology.stamina_mod *= 10
	add_attack_logs(owner, owner, "lost blood-drunk stun immunity", ATKLOG_ALL)
	owner.unignore_slowdown(TRAIT_STATUS_EFFECT(id))
	owner.remove_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, KNOCKDOWN))

/datum/status_effect/exercised
	id = "Exercised"
	duration = 1200
	alert_type = null

/datum/status_effect/exercised/on_creation(mob/living/new_owner, ...)
	. = ..()
	STOP_PROCESSING(SSfastprocess, src)
	START_PROCESSING(SSprocessing, src) //this lasts 20 minutes, so SSfastprocess isn't needed.

/datum/status_effect/exercised/Destroy()
	. = ..()
	STOP_PROCESSING(SSprocessing, src)

/datum/status_effect/banana_power
	id = "banana_power"
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/banana_power
	/// Basic heal per tick.
	var/basic_heal_amt = 10
	/// This diminishes the healing from eating bananas the higher it is.
	var/tolerance = 1
	/// Number of heal ticks.
	var/instance_duration = 10
	/// A list of integers, one for each remaining banana effect.
	var/list/active_instances = list()

/datum/status_effect/banana_power/on_apply()
	to_chat(owner, span_boldnotice("Сок бананов наполняет ваши вены, вы чувствуете себя непобедимым!"))
	apply_banana_power()
	return TRUE

/datum/status_effect/banana_power/refresh(effect, ...)
	apply_banana_power()
	..()

/datum/status_effect/banana_power/proc/apply_banana_power()
	tolerance++
	active_instances += instance_duration
	owner.remove_CC()
	if(tolerance > 2)
		to_chat(owner, span_warning("Съедание такого количества бананов не усилит исцеление, а только продлит его и сделает слабее!"))

/datum/status_effect/banana_power/tick(seconds_between_ticks)
	var/active_instances_length = length(active_instances)
	if(active_instances_length >= 1)
		var/heal_amount = (active_instances_length / tolerance) * basic_heal_amt
		if(isanimal(owner))
			var/mob/living/simple_animal/s_owner = owner
			s_owner.adjustHealth(-heal_amount)
		else
			var/update = NONE
			update |= owner.heal_overall_damage(heal_amount, heal_amount, updating_health = FALSE)
			update |= owner.heal_damage_type(heal_amount, OXY, FALSE)
			if(update)
				owner.updatehealth("banana_power")
		var/list/expired_instances = list()
		for(var/i in 1 to active_instances_length)
			active_instances[i]--
			if(active_instances[i] <= 0)
				expired_instances += active_instances[i]
		active_instances -= expired_instances
	tolerance = max(tolerance - 0.05, 1)
	if(tolerance <= 1 && !length(active_instances))
		qdel(src)

/atom/movable/screen/alert/status_effect/banana_power
	name = "Сила бананов"
	desc = "Ваше тело наполнено соком бананов, и теперь вы постепенно исцеляете урон!"
	icon = 'icons/mob/actions/actions.dmi'
	icon_state = "banana_power"

//Hippocratic Oath: Applied when the Rod of Asclepius is activated.
/datum/status_effect/hippocraticOath
	id = "Hippocratic Oath"
	tick_interval = 25
	examine_text = span_notice_alt("Кажется, они окружены аурой исцеления и доброжелательности.")
	alert_type = null

	var/datum/component/aura_healing/aura_healing
	var/hand
	var/deathTick = 0

/datum/status_effect/hippocraticOath/on_apply()
	var/static/list/organ_healing = list(
		"brain" = 1.4,
	)

	aura_healing = owner.AddComponent( \
		/datum/component/aura_healing, \
		range = 7, \
		brute_heal = 1.4, \
		burn_heal = 1.4, \
		toxin_heal = 1.4, \
		suffocation_heal = 1.4, \
		stamina_heal = 1.4, \
		clone_heal = 0.4, \
		simple_heal = 1.4, \
		mend_fractures_chance = 5, \
		stop_internal_bleeding_chance = 5, \
		organ_healing = organ_healing, \
		healing_color = "#375637", \
	)

	//Makes the user passive, it's in their oath not to harm!
	ADD_TRAIT(owner, TRAIT_PACIFISM, "hippocraticOath")
	var/datum/atom_hud/med_hud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	med_hud.show_to(owner)
	return ..()

/datum/status_effect/hippocraticOath/on_remove()
	QDEL_NULL(aura_healing)
	REMOVE_TRAIT(owner, TRAIT_PACIFISM, "hippocraticOath")
	var/datum/atom_hud/med_hud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	med_hud.hide_from(owner)

/datum/status_effect/hippocraticOath/tick(seconds_between_ticks)
	if(owner.stat == DEAD)
		if(deathTick < 4)
			deathTick += 1
		else
			owner.visible_message(span_notice("Душа [owner] поглощается посохом, освобождая предыдущую змею от её обязанностей."))
			var/mob/living/simple_animal/hostile/retaliate/poison/snake/healSnake = new(owner.loc)
			var/list/chems = list(/datum/reagent/medicine/bicaridine, /datum/reagent/medicine/perfluorodecalin, /datum/reagent/medicine/kelotane)
			healSnake.poison_type = pick(chems)
			healSnake.name = "Asclepius's Snake"
			healSnake.real_name = "Asclepius's Snake"
			healSnake.desc = "Мистическая змея, ранее заключённая в Посохе Асклепия, теперь освобождена от своей ноши. В отличие от обычной змеи, её укусы содержат химические вещества с лёгкими целебными свойствами."
			new /obj/effect/decal/cleanable/ash(owner.loc)
			new /obj/item/rod_of_asclepius(owner.loc)
			qdel(owner)
	else
		if(ishuman(owner))
			var/mob/living/carbon/human/itemUser = owner
			var/obj/item/heldItem = (hand ==  1 ? itemUser.l_hand : itemUser.r_hand)
			if(!heldItem || !istype(heldItem, /obj/item/rod_of_asclepius)) //Checks to make sure the rod is still in their hand
				var/obj/item/rod_of_asclepius/newRod = new(itemUser.loc)
				newRod.activated()
				if(hand)
					itemUser.drop_l_hand(TRUE)
					if(itemUser.put_in_l_hand(newRod, TRUE))
						to_chat(itemUser, span_notice("Посох Асклепия внезапно вырастает из вашей руки!"))
					else
						if(!itemUser.get_organ(BODY_ZONE_L_ARM))
							new /obj/item/organ/external/arm(itemUser)
						new /obj/item/organ/external/hand(itemUser)
						itemUser.update_body()
						itemUser.put_in_l_hand(newRod, TRUE)
						to_chat(itemUser, span_notice("Ваша рука внезапно отрастает, и Посох Асклепия всё ещё прикреплён к ней!"))
				else
					itemUser.drop_r_hand(TRUE)
					if(itemUser.put_in_r_hand(newRod, TRUE))
						to_chat(itemUser, span_notice("Посох Асклепия внезапно вырастает из вашей руки!"))
					else
						if(!itemUser.get_organ(BODY_ZONE_R_ARM))
							new /obj/item/organ/external/arm/right(itemUser)
						new /obj/item/organ/external/hand/right(itemUser)
						itemUser.update_body()
						itemUser.put_in_r_hand(newRod, TRUE)
						to_chat(itemUser, span_notice("Ваша рука внезапно отрастает, и Посох Асклепия всё ещё прикреплён к ней!"))

			//Because a servant of medicines stops at nothing to help others, lets keep them on their toes and give them an additional boost.
			if(itemUser.health < itemUser.maxHealth)
				new /obj/effect/temp_visual/heal(get_turf(itemUser), "#375637")
			var/update = NONE
			update |= itemUser.heal_overall_damage(1.5, 1.5, updating_health = FALSE)
			update |= itemUser.heal_damages(oxy = 1.5, clone = 0.5, stamina = 1.5, brain = 1.5, updating_health = FALSE)
			update |= itemUser.adjustToxLoss(-1.5, updating_health = FALSE, forced = TRUE)
			if(update)
				owner.updatehealth("Hippocratic Oath")

/atom/movable/screen/alert/status_effect/regenerative_core
	name = "Регенеративное ядро"
	desc = "Вы можете двигаться быстрее, чем ваше повреждённое тело обычно позволяет!"
	icon_state = "regenerative_core"

/datum/status_effect/regenerative_core
	id = "Regenerative Core"
	duration = 1 MINUTES
	status_type = STATUS_EFFECT_REPLACE
	alert_type = /atom/movable/screen/alert/status_effect/regenerative_core

/datum/status_effect/regenerative_core/on_apply()
	owner.ignore_slowdown(TRAIT_STATUS_EFFECT(id))
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.add_fracture_ignore_trait(src)

	owner.heal_overall_damage(25, 25, affect_robotic = TRUE)
	owner.remove_CC()
	owner.set_bodytemperature(owner.get_body_temp_normal(apply_change = FALSE))
	if(!ishuman(owner))
		return TRUE
	var/mob/living/carbon/human/H = owner
	H.set_coretemperature(H.get_body_temp_normal())
	if(is_mining_level(H.z) || istype(get_area(H), /area/ruin/space/bubblegum_arena))
		for(var/obj/item/organ/external/bodypart as anything in H.bodyparts)
			bodypart.stop_internal_bleeding()
			bodypart.stop_arterial_bleeding()
			if(bodypart.has_fracture() && bodypart.fracture.can_mend_by_aura_heal)
				bodypart.mend_fracture()
	else
		to_chat(owner, span_warning("...Но ядро ослаблено, оно не достаточно близко к остальным легионам некрополя."))
	return TRUE

/datum/status_effect/regenerative_core/on_remove()
	owner.unignore_slowdown(TRAIT_STATUS_EFFECT(id))
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/human_owner = owner
	human_owner.remove_fracture_ignore_trait(src)

/atom/movable/screen/alert/status_effect/fleshmend
	name = "Регенерация плоти"
	desc = "Наши раны быстро заживают."
	icon_state = "fleshmend"

/datum/status_effect/fleshmend
	id = "fleshmend"
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/fleshmend
	/// This diminishes the healing of fleshmend the higher it is.
	var/tolerance = 0
	/// This diminishes the healing of fleshmend if the user is cold when it is activated
	var/freezing = FALSE
	/// Number of heal ticks.
	var/instance_duration = 10
	/// A list of integers, one for each remaining instance of fleshmend.
	var/list/active_instances = list()
	var/ticks = 0

/datum/status_effect/fleshmend/on_apply()
	apply_new_fleshmend()
	return TRUE

/datum/status_effect/fleshmend/refresh(effect, ...)
	apply_new_fleshmend()
	..()

/datum/status_effect/fleshmend/proc/apply_new_fleshmend()
	tolerance += 1
	active_instances += instance_duration
	freezing = (owner.bodytemperature + 50 <= owner.get_body_temp_normal())

	if(freezing || tolerance > 1)
		owner.balloon_alert(owner, "эффективность регенерации снижена")
	else
		owner.balloon_alert(owner, "быстрая регенерация плоти")


/datum/status_effect/fleshmend/tick(seconds_between_ticks)
	if(LAZYLEN(active_instances) >= 1)
		var/heal_amount = (length(active_instances) / tolerance) * (freezing ? 2 : 10)
		var/blood_restore = 30 * length(active_instances)
		var/update = NONE

		update |= owner.heal_overall_damage(heal_amount, heal_amount, updating_health = FALSE)
		update |= owner.heal_damage_type(heal_amount, OXY, FALSE)

		if(update)
			owner.updatehealth("fleshmend")

		if(!HAS_TRAIT(owner, TRAIT_NO_BLOOD_RESTORE))
			owner.setBlood(min(owner.blood_volume + blood_restore, BLOOD_VOLUME_NORMAL))

		var/list/expired_instances = list()

		for(var/i in 1 to length(active_instances))
			active_instances[i]--

			if(active_instances[i] <= 0)
				expired_instances += active_instances[i]

		active_instances -= expired_instances

	tolerance = max(tolerance - 0.1, 1)

	if(length(active_instances) <= 0)
		qdel(src)

/atom/movable/screen/alert/status_effect/epinephrine
	name = "Выброс адреналина"
	desc = "Даёт защиту от оглушения."
	icon_state = "epinephrine"

/datum/status_effect/epinephrine
	id = "epinephrine"
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/epinephrine
	duration = 5 SECONDS

/datum/status_effect/epinephrine/on_apply()
	owner.balloon_alert(owner, "адреналин наполняет силой!")
	owner.SetSleeping(0)
	owner.SetParalysis(0)
	owner.SetStunned(0)
	owner.SetWeakened(0)
	owner.SetKnockdown(0)
	owner.setStaminaLoss(0)
	owner.set_resting(FALSE, instant = TRUE)
	owner.get_up(instant = TRUE)
	owner.add_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))
	owner.ignore_slowdown(TRAIT_STATUS_EFFECT(id))
	var/mob/living/carbon/human/human_owner = owner
	human_owner.add_fracture_ignore_trait(src)
	return TRUE

/datum/status_effect/epinephrine/on_remove()
	owner.remove_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))
	owner.unignore_slowdown(TRAIT_STATUS_EFFECT(id))
	var/mob/living/carbon/human/human_owner = owner
	human_owner.remove_fracture_ignore_trait(src)

/datum/status_effect/epinephrine/refresh(effect, ...)
	. = ..()

	owner.balloon_alert(owner, "адреналин наполняет силой!")
	owner.SetSleeping(0)
	owner.SetParalysis(0)
	owner.SetStunned(0)
	owner.SetWeakened(0)
	owner.SetKnockdown(0)
	owner.setStaminaLoss(0)
	owner.set_resting(FALSE, instant = TRUE)
	owner.get_up(instant = TRUE)

/datum/status_effect/speedlegs
	id = "gottagofast"
	alert_type = null
	var/stacks = 0
	/// A reference to the changeling's changeling antag datum.
	var/datum/antagonist/changeling/cling

/datum/status_effect/speedlegs/on_apply()
	cling = IS_CHANGELING(owner)
	owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/strained_muscles)
	cling.chem_charges -= CLING_MUSCLES_CHEMICALCOST
	return TRUE

/datum/status_effect/speedlegs/tick(seconds_between_ticks)
	if(owner.stat || owner.staminaloss >= owner.get_max_stamina() || cling.chem_charges <= (stacks * CLING_MUSCLES_MODIFICATOR) + CLING_CHEM_RECHARGE_RATE)
		owner.balloon_alert(owner, "мы истощены!")
		owner.Knockdown(6 SECONDS)
		qdel(src)
	else
		stacks++
		if(stacks == CLING_MUSCLES_STACKS)
			owner.balloon_alert(owner, "наши ноги болят!")
		else if(stacks > CLING_MUSCLES_STACKS) //Warning message that the stacks are getting too high
			cling.chem_charges -= (stacks * CLING_MUSCLES_MODIFICATOR) + CLING_CHEM_RECHARGE_RATE  //At first the changeling may regenerate chemicals fast enough to nullify fatigue, but it will stack

/datum/status_effect/speedlegs/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/strained_muscles)
	if(stacks >= CLING_MUSCLES_STACKS)
		owner.balloon_alert(owner, "наши мышцы истощены")
		owner.Knockdown(6 SECONDS)
		owner.emote("gasp")
	else
		owner.balloon_alert(owner, "наши мышцы расслабляются")
	cling = null

/datum/status_effect/chameleon
	id = "chameleonskin"
	alert_type = null
	var/stacks = 0
	var/datum/antagonist/changeling/cling

/datum/status_effect/chameleon/on_apply()
	cling = IS_CHANGELING(owner)
	cling.chem_charges -= CLING_CHAMELEON_CHEMICALCOST
	owner.balloon_alert(owner, "кожа становится прозрачной!")
	return TRUE

/datum/status_effect/chameleon/tick(seconds_between_ticks)
	if(owner.stat || cling.chem_charges <= CLING_CHAMELEON_CONSUMPTION + CLING_CHEM_RECHARGE_RATE)
		qdel(src)
	else
		cling.chem_charges -= CLING_CHAMELEON_CONSUMPTION
		if((world.time - owner.last_movement) >= 10)
			owner.alpha_add(standartize_alpha(-50), ALPHA_SOURCE_CHAMELEON_CLING)
		else
			owner.alpha_add(standartize_alpha(150), ALPHA_SOURCE_CHAMELEON_CLING)

/datum/status_effect/chameleon/on_remove()
	owner.balloon_alert(owner, "кожа снова видна")
	owner.alpha_set(1, ALPHA_SOURCE_CHAMELEON_CLING)
	cling = null

/datum/status_effect/panacea
	id = "panacea"
	duration = 20 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null

/datum/status_effect/panacea/tick(seconds_between_ticks)
	owner.heal_damages(tox = 30, brain = 5)
	owner.AdjustDrunk(-12 SECONDS)
	owner.reagents.remove_all_type(/datum/reagent/consumable/ethanol, 5)
	for(var/datum/reagent/reagent in owner.reagents.reagent_list)
		if(!reagent.harmless)
			owner.reagents.remove_reagent(reagent.type, 2)

/datum/status_effect/terror/regeneration
	id = "terror_regen"
	duration = 250
	alert_type = null

/datum/status_effect/terror/regeneration/tick(seconds_between_ticks)
	owner.adjustBruteLoss(-6)

/datum/status_effect/terror/food_regen
	id = "terror_food_regen"
	duration = 250
	alert_type = null

/datum/status_effect/terror/food_regen/tick(seconds_between_ticks)
	owner.adjustBruteLoss(-(owner.maxHealth/20))

/datum/status_effect/hope
	id = "hope"
	tick_interval = 2 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/hope

/atom/movable/screen/alert/status_effect/hope
	name = "Надежда"
	desc = "Луч надежды сквозь отчаяние."
	icon_state = "hope"

/datum/status_effect/hope/tick(seconds_between_ticks)
	if(owner.stat == DEAD || owner.health <= HEALTH_THRESHOLD_DEAD) // No dead healing, or healing in dead crit
		return
	if(owner.health > 50)
		if(prob(0.5))
			hope_message()
		return
	var/heal_multiplier = min(3, ((50 - owner.health) / 50 + 1)) // 1 hp at 50 health, 2 at 0, 3 at -50
	var/update = NONE
	update |= owner.heal_overall_damage(heal_multiplier * 0.5, heal_multiplier * 0.5, updating_health = FALSE)
	update |= owner.heal_damage_type(heal_multiplier, OXY, FALSE)
	if(update)
		owner.updatehealth("hope")
	if(prob(heal_multiplier * 2))
		hope_message()

/datum/status_effect/hope/proc/hope_message()
	var/list/hope_messages = list(
		"Вы чувствуете, как вас переполняет [pick("надежда", "решимость", "сила", "ярость", "адреналин", "робаст")]!",
		"Не вздумайте сдаваться!",
		"Вы видишьте как [pick("друзья", "семья", "коллеги")] [pick("болеют за вас", "поддерживают вас", "переживают за вас")].",
		"Вы не можете сдаться, продолжайте жить!",
		"Вы пережили и не такое — соберите свою волю в кулак!",
		"Люди нуждаются в вас, не [pick("сдавайтесь", "останавливайтесь", "уходите", "колеблитесь", "теряйте надежду")]!",
		"Этот человек не такой робастный, как вы!",
		"Вы РОБАСТ, не позволяйте никому говорить обратное!",
		"[owner], не теряйте надежду, будущее станции зависит от вас!",
		"Не идите за светом, пока что!"
	)
	var/list/un_hopeful_messages = list("НЕ СМЕЙ СДОХНУТЬ, ТРУС!",
							"Git Gud, [owner]",
							"Держу пари, [pick("вокс", "вульпа", "ниан", "таяра", "лысый")] справился бы лучше, чем ты!",
							"Ты слышишь, как люди смеются над тобой за то, что тебя заробастили.")
	if(prob(99))
		to_chat(owner, span_notice("[pick(hope_messages)]"))
	else
		to_chat(owner, span_cultitalic("[pick(un_hopeful_messages)]"))

/datum/status_effect/thrall_net
	id = "thrall_net"
	tick_interval = 2 SECONDS
	alert_type = null
	var/blood_cost_per_tick = 5
	var/list/target_UIDs = list()
	var/datum/antagonist/vampire/vamp

/datum/status_effect/thrall_net/on_creation(mob/living/new_owner, datum/antagonist/vampire/V, ...)
	. = ..()
	vamp = V
	START_PROCESSING(SSfastprocess, src)
	target_UIDs += owner.UID()
	var/list/view_cache = view(7, owner)
	for(var/datum/mind/M in owner.mind.som.serv)
		if(!M.has_antag_datum(/datum/antagonist/mindslave/thrall))
			continue

		if(!(M.current in view_cache))
			continue

		if(M.current.stat == DEAD)
			continue

		target_UIDs += M.current.UID()
		M.current.Beam(owner, "sendbeam", time = 2 SECONDS, maxdistance = 7)

/datum/status_effect/thrall_net/tick(seconds_between_ticks)
	var/total_damage = 0
	var/list/view_cache = view(7, owner)
	for(var/uid in target_UIDs)
		var/mob/living/L = locateUID(uid)
		if(!(L in view_cache) || L.stat == DEAD)
			target_UIDs -= uid
			continue
		total_damage += (L.maxHealth - L.health)
		L.Beam(owner, "sendbeam", time = 2 SECONDS, maxdistance = 7)

	var/average_damage = total_damage / length(target_UIDs)

	for(var/uid in target_UIDs)
		var/mob/living/L = locateUID(uid)
		var/current_damage = L.maxHealth - L.health
		if(current_damage == average_damage)
			continue
		if(current_damage > average_damage)
			var/heal_amount = current_damage - average_damage
			L.heal_ordered_damage(heal_amount, list(BRUTE, BURN, TOX, OXY, CLONE))
		else
			var/damage_amount = average_damage - current_damage
			L.adjustFireLoss(damage_amount)

	vamp.bloodusable = max(vamp.bloodusable - blood_cost_per_tick, 0)
	if(!vamp.bloodusable || length(target_UIDs) <= 1) // if there is one left in the list, its only the vampire.
		qdel(src)

/datum/status_effect/thrall_net/on_remove()
	. = ..()
	vamp = null

/datum/status_effect/bloodswell
	id = "bloodswell"
	duration = 30 SECONDS
	tick_interval = 0
	alert_type = /atom/movable/screen/alert/status_effect/blood_swell
	var/bonus_damage_applied = FALSE

/atom/movable/screen/alert/status_effect/blood_swell
	name = "Кровавый прилив"
	desc = "Ваше тело наполнено багровой магией, ваша устойчивость к атакам значительно повысилась!"
	icon = 'icons/mob/actions/actions.dmi'
	icon_state = "blood_swell_status"

/datum/status_effect/bloodswell/on_apply()
	. = ..()
	if(!. || !ishuman(owner))
		return FALSE

	var/mob/living/carbon/human/human_owner = owner

	ADD_TRAIT(human_owner, TRAIT_NO_GUNS, VAMPIRE_TRAIT)

	human_owner.physiology.brute_mod *= 0.3
	human_owner.physiology.burn_mod *= 0.6
	human_owner.physiology.stamina_mod *= 0.3
	human_owner.physiology.stun_mod *= 0.3

	var/datum/antagonist/vampire/V = human_owner.mind.has_antag_datum(/datum/antagonist/vampire)
	if(V.get_ability(/datum/vampire_passive/blood_swell_upgrade))
		bonus_damage_applied = TRUE
		human_owner.physiology.punch_damage_low += 14
		human_owner.physiology.punch_damage_high += 14
		human_owner.physiology.punch_stun_threshold += 10	//higher chance to stun but not 100%

/datum/status_effect/bloodswell/on_remove()
	if(!ishuman(owner))
		return

	var/mob/living/carbon/human/human_owner = owner

	REMOVE_TRAIT(human_owner, TRAIT_NO_GUNS, VAMPIRE_TRAIT)

	human_owner.physiology.brute_mod /= 0.3
	human_owner.physiology.burn_mod /= 0.6
	human_owner.physiology.stamina_mod /= 0.3
	human_owner.physiology.stun_mod /= 0.3

	if(bonus_damage_applied)
		bonus_damage_applied = FALSE
		human_owner.physiology.punch_damage_low -= 14
		human_owner.physiology.punch_damage_high -= 14
		human_owner.physiology.punch_stun_threshold -= 10

/datum/status_effect/blood_rush
	id = "bloodrush"
	alert_type = /atom/movable/screen/alert/status_effect/blood_rush
	duration = 10 SECONDS

/datum/status_effect/blood_rush/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/blood_rush)
	return TRUE

/datum/status_effect/blood_rush/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/blood_rush)

/atom/movable/screen/alert/status_effect/blood_rush
	name = "Кровавый рывок"
	desc = "Ваше тело наполнено магией крови, увеличивая вашу скорость передвижения."
	icon = 'icons/mob/actions/actions.dmi'
	icon_state = "blood_rush_status"

/datum/status_effect/dragon_strength //less powerfull than hope, but works the same way
	id = "dragon strength"
	tick_interval = 3 SECONDS
	alert_type = null

/datum/status_effect/dragon_strength/tick(seconds_between_ticks)
	if(owner.stat == DEAD || owner.health <= HEALTH_THRESHOLD_DEAD) // No dead healing, or healing in dead crit
		return
	if(owner.health > 30)
		if(prob(2))
			war_message()
		return
	var/heal_multiplier = min(3, ((40 - owner.health) / 50 + 1)) // 1 hp at 40 health, 2 at -10, 3 at -60
	var/update = NONE
	update |= owner.heal_overall_damage(heal_multiplier * 0.5, heal_multiplier * 0.5, updating_health = FALSE)
	update |= owner.heal_damage_type(heal_multiplier, OXY, FALSE)
	if(update)
		owner.updatehealth("dragon strength")
	if(prob(5))
		hope_message()

/datum/status_effect/dragon_strength/proc/hope_message()
	var/list/hope_messages = list(
		"Вы наполняетесь [pick("решимостью", "силой", "робастом", "мощью")].",
		"Ваши самые приятные воспоминания проносятся перед глазами.",
		"Ты не можешь сдаться, продолжай!",
		"Соберись, тряпка!",
		"Ты — сильнейший охотник, ты справишься!",
		"Не забывай, как ты получил этот амулет, охотник!",
		"Все эти люди не такие мощные, как ты!",
		"Ты РОБАСТ, не смей сдохнуть сейчас!",
		"Какие-то тупые шрамы тебя не остановят!",
		"У тебя ещё есть монстры, которых нужно убить, не умирай!"
	)
	to_chat(owner, span_notice("[pick(hope_messages)]"))

/datum/status_effect/dragon_strength/proc/war_message()
	var/list/war_messages = list(
		"Вы чувствуете невероятную силу в своём сердце.",
		"Вы чувствуете приятный запах человеческой крови.",
		"Вы чувствуете завистливые взгляды.",
		"Вам хочется кого-нибудь убить.",
		"Все ваши славные битвы проносятся перед глазами.",
		"Никто не сможет победить вас.",
		"Вы чувствуете огонь в своей душе.",
		"Не забывай, как ты получил этот амулет, охотник."
	)
	to_chat(owner, span_warning("[pick(war_messages)]"))

/atom/movable/screen/alert/status_effect/dash
	name = "Рывок"
	desc = "Вы способны совершать рывок!"
	icon = 'icons/mob/actions/actions.dmi'
	icon_state = "genetic_jump"

/datum/status_effect/dash
	id = "dash"
	duration = 5 SECONDS
	tick_interval = 0
	alert_type = /atom/movable/screen/alert/status_effect/dash

/datum/status_effect/drill_payback
	alert_type = null
	var/drilled_successfully = FALSE
	var/times_warned = 0
	var/obj/structure/safe/drilled

/datum/status_effect/drill_payback/on_creation(mob/living/new_owner, obj/structure/safe/safe)
	drilled = safe
	return ..()

/datum/status_effect/drill_payback/on_apply()
	owner.overlay_fullscreen("payback", /atom/movable/screen/fullscreen/payback, 0)
	addtimer(CALLBACK(src, PROC_REF(payback_phase_2)), 2.7 SECONDS)
	return TRUE

/datum/status_effect/drill_payback/proc/payback_phase_2()
	owner.clear_fullscreen("payback")
	owner.overlay_fullscreen("payback", /atom/movable/screen/fullscreen/payback, 1)

/datum/status_effect/drill_payback/tick(seconds_between_ticks)
	if(!drilled_successfully && (get_dist(owner, drilled) >= 9)) // No privelegies for that who leave his target.
		to_chat(owner, span_userdanger("Возвращайся в укрытие, они сейчас доберутся до дрели!"))
		times_warned++
		if(times_warned >= 6)
			owner.remove_status_effect(STATUS_EFFECT_DRILL_PAYBACK)
			return
	if(owner.stat != DEAD)
		var/update = NONE
		update |= owner.heal_overall_damage(3, 3, updating_health = FALSE)
		update |= owner.heal_damage_type(25, STAMINA, FALSE)
		if(update)
			owner.updatehealth("drill_payback")

/datum/status_effect/drill_payback/on_remove()
	..()
	owner.clear_fullscreen("payback")

/atom/movable/screen/alert/status_effect/lavaland_freaky_leg
	name = "Жуткие ноги"
	desc = "Поедание человеческих конечностей себя оправдало!"
	icon_state = "freaky_legs"

/datum/status_effect/lavaland_no_pain
	id = "Freaky Legs"
	duration = 1 MINUTES
	status_type = STATUS_EFFECT_REPLACE
	alert_type = /atom/movable/screen/alert/status_effect/lavaland_freaky_leg

/datum/status_effect/lavaland_no_pain/on_apply()
	owner.ignore_slowdown(TRAIT_STATUS_EFFECT(id))
	return TRUE

/datum/status_effect/lavaland_no_pain/on_remove()
	owner.unignore_slowdown(TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/lavaland_eternal_bleeding_fix
	name = "Густая красная паста"
	desc = "Вы чувствуете, как вам становится слегка лучше."
	icon_state = "thick_red_paste"

/datum/status_effect/lavaland_eternal_bleeding_fix
	id = "Lavaland Eternal Bleeding"
	status_type = STATUS_EFFECT_REPLACE
	duration = 30 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/lavaland_eternal_bleeding_fix

/datum/status_effect/lavaland_eternal_bleeding_fix/tick(seconds_between_ticks)
	if(ishuman(owner))
		var/mob/living/carbon/human/hum = owner
		for(var/obj/item/organ/external/bodypart as anything in hum.bodyparts)
			if((bodypart.has_internal_bleeding() || bodypart.has_arterial_bleeding()) && prob(7))
				to_chat(hum, span_notice("Вы чувствуете сильное жжение в [bodypart.declent_ru(PREPOSITIONAL)], а затем облегчение. Судя по всему, ваши повреждённые кровеносные сосуды восстанавливаются!"))
				bodypart.stop_internal_bleeding()
				bodypart.stop_arterial_bleeding()

/atom/movable/screen/alert/status_effect/lavaland_night_vision
	name = "Ксено-сетчатка"
	desc = "Вы начинаете лучше видеть в темноте."
	icon_state = "xeno_sticks"

/datum/status_effect/lavaland_night_vision
	id = "Lavaland Night Vision"
	status_type = STATUS_EFFECT_REFRESH
	duration = 450 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/lavaland_night_vision

/datum/status_effect/lavaland_night_vision/on_apply()
	if(ishuman(owner))
		var/mob/living/carbon/human/human = owner
		human.set_vision_override(/datum/vision_override/nightvision)
	return TRUE

/datum/status_effect/lavaland_night_vision/on_remove()
	if(ishuman(owner))
		var/mob/living/carbon/human/human = owner
		human.set_vision_override(null)

/atom/movable/screen/alert/status_effect/lavaland_blood_regen
	name = "Кроветворение"
	desc = "Вы чувствуете, что ваша кровь начала восстанавливаться быстрее."
	icon_state = "abu_ghosh"

/datum/status_effect/lavaland_blood_regen
	id = "Lavaland Blood Regeneration"
	status_type = STATUS_EFFECT_REFRESH
	duration = 5 MINUTES
	alert_type = /atom/movable/screen/alert/status_effect/lavaland_blood_regen

/datum/status_effect/lavaland_blood_regen/tick(seconds_between_ticks)
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(!HAS_TRAIT(H, TRAIT_NO_BLOOD) && !HAS_TRAIT(H, TRAIT_NO_BLOOD_RESTORE) && H.blood_volume < BLOOD_VOLUME_NORMAL)
			H.blood_volume += 0.4

/datum/status_effect/drask_coma
	id = "drask_coma"
	tick_interval = 2 SECONDS

	var/temp_step
	var/cached_sleep_time

/datum/status_effect/drask_coma/on_creation(
	mob/living/new_owner,
	duration = 300 SECONDS,
	temp_step = 10,
	)
	src.duration = duration
	src.temp_step = temp_step

	return ..()

/datum/status_effect/drask_coma/on_apply()
	to_chat(owner, span_notice("Ваш метаболизм полностью остановлен."))

	cached_sleep_time = world.time
	owner.AdjustSleeping(duration)
	RegisterSignal(owner, COMSIG_MOB_STATCHANGE, PROC_REF(stat_change))

	return TRUE

/datum/status_effect/drask_coma/proc/stat_change(datum/source, new_stat, old_stat)
	SIGNAL_HANDLER

	if(new_stat == CONSCIOUS || new_stat == DEAD)
		qdel(src)

/datum/status_effect/drask_coma/tick(seconds_between_ticks)
	owner.adjust_bodytemperature(-temp_step)

/datum/status_effect/drask_coma/on_remove()
	to_chat(owner, span_notice("Вы чувствуете прилив сил и наконец просыпаетесь."))

	var/elapsed_time = world.time - cached_sleep_time

	if(elapsed_time < duration)
		owner.AdjustSleeping(-(duration - elapsed_time))

	UnregisterSignal(owner, COMSIG_MOB_STATCHANGE)

/atom/movable/screen/alert/status_effect/adrenaline
	name = "Прилив адреналина"
	desc = "Твоя стамина полностью восстановлена. Длительность станов уменьшена."
	icon_state = "adrenaline"

/datum/status_effect/adrenaline
	id = "adrenaline"
	duration = 5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/adrenaline

/datum/status_effect/adrenaline/on_apply()
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= owner.setStaminaLoss(0, FALSE)
	owner.add_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))
	return TRUE | update_flags

/datum/status_effect/adrenaline/on_remove()
	owner.remove_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))

/atom/movable/screen/alert/status_effect/adrenaline/prototype
	desc = "Твоя стамина полностью восстановлена. Регенерация увеличена, а длительность станов уменьшена."

/datum/status_effect/adrenaline/prototype
	alert_type = /atom/movable/screen/alert/status_effect/adrenaline/prototype
	var/heal_amount = 15

/datum/status_effect/adrenaline/prototype/tick(seconds_between_ticks)
	var/update = NONE
	update |= owner.heal_overall_damage(heal_amount, heal_amount, updating_health = FALSE)
	if(update)
		owner.updatehealth("adrenaline")


/atom/movable/screen/alert/status_effect/heal
	name = "Лечение нанитами"
	desc = "Регенерация увеличена."
	icon_state = "red_cross"

/datum/status_effect/heal
	id = "heal"
	duration = 8 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/heal
	var/heal_amount = 10

/datum/status_effect/heal/tick(seconds_between_ticks)
	var/update = NONE
	update |= owner.heal_overall_damage(heal_amount, heal_amount, updating_health = FALSE)
	if(update)
		owner.updatehealth("heal")

/datum/status_effect/adrenaline/on_remove()
	owner.remove_status_effect_absorption(source = id, effect_type = list(STUN, WEAKEN, STAMCRIT, PARALYZE, KNOCKDOWN))

/// Gives you a brief period of anti-gravity
/datum/status_effect/jump_jet
	id = "jump_jet"
	alert_type = null
	duration = 5 SECONDS

/datum/status_effect/jump_jet/on_apply()
	owner.AddElement(/datum/element/forced_gravity, 0)
	return TRUE

/datum/status_effect/jump_jet/on_remove()
	owner.RemoveElement(/datum/element/forced_gravity, 0)


/// Gives a short period of time when the fracture occurs.
/datum/status_effect/ignore_fracture
	id = "ignore_fracture"
	alert_type = null
	duration = 10 SECONDS

/datum/status_effect/ignore_fracture/on_creation(
		mob/living/new_owner,
		duration = 10 SECONDS,
	)
	src.duration = duration
	return ..()

/datum/status_effect/ignore_fracture/on_apply()
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/human_owner = owner
	human_owner.add_fracture_ignore_trait(src)
	return TRUE

/datum/status_effect/ignore_fracture/on_remove()
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/human_owner = owner
	human_owner.remove_fracture_ignore_trait(src)

// MindFlayer
// Rejuv
/atom/movable/screen/alert/status_effect/flayer_rejuv
	name = "Регенерация"
	desc = "Рой восстанавливает ваши повреждения."
	icon_state = "drunk2"

#define TERMINATOR_STAMINA_RESTORE_PER_TICK -60 // Constant stamina regeneration in Terminator mode

/datum/status_effect/flayer_rejuv
	id = "rejuvination"
	duration = 5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/flayer_rejuv
	var/heal_amount = 5 // 25 total healing of both brute and burn at base

/datum/status_effect/flayer_rejuv/on_creation(mob/living/new_owner, extra_duration, extra_heal_amount)
	if(isnum(extra_duration))
		duration += extra_duration
	if(isnum(extra_heal_amount))
		heal_amount += extra_heal_amount
	return ..()

/datum/status_effect/flayer_rejuv/on_apply()
	owner.SetWeakened(0)
	owner.SetStunned(0)
	owner.SetKnockdown(0)
	owner.SetParalysis(0)
	owner.SetSleeping(0)
	owner.SetConfused(0)
	owner.setStaminaLoss(0)
	owner.set_resting(FALSE, instant = TRUE)
	owner.get_up(instant = TRUE)
	return ..()

/datum/status_effect/flayer_rejuv/tick()
	if(!ishuman(owner) || owner.stat == DEAD)
		return

	var/mob/living/carbon/human/flayer = owner
	flayer.adjustBruteLoss(-heal_amount)
	flayer.adjustFireLoss(-heal_amount)
	flayer.updatehealth()
	if(flayer.has_status_effect(STATUS_EFFECT_TERMINATOR_FORM))
		flayer.adjustStaminaLoss(TERMINATOR_STAMINA_RESTORE_PER_TICK)

#undef TERMINATOR_STAMINA_RESTORE_PER_TICK

// Quicksilver Form
/atom/movable/screen/alert/status_effect/quicksilver_form
	name = "Форма ртути"
	desc = "Ваше тело гораздо менее твердое."
	icon_state = "high"

/datum/status_effect/quicksilver_form
	id = "quicksilver_form"
	duration = 10 SECONDS
	tick_interval = 0
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/quicksilver_form
	/// Temporary storage of the owner's flags to restore them properly after the ability is over
	var/temporary_flag_storage
	/// Do we also reflect projectiles
	var/should_deflect = FALSE

/datum/status_effect/quicksilver_form/on_creation(mob/living/new_owner, extra_duration, reflect_projectiles)
	if(isnum(extra_duration))
		duration += extra_duration
	should_deflect = reflect_projectiles
	return ..()

/datum/status_effect/quicksilver_form/refresh(effect, extra_duration, reflect_projectiles)
	. = ..()
	if(isnum(extra_duration))
		duration += extra_duration
	should_deflect = reflect_projectiles
	if(should_deflect)
		ADD_TRAIT(owner, TRAIT_DEFLECTS_PROJECTILES, UNIQUE_TRAIT_SOURCE(src))
	else
		REMOVE_TRAIT(owner, TRAIT_DEFLECTS_PROJECTILES, UNIQUE_TRAIT_SOURCE(src))

/datum/status_effect/quicksilver_form/on_apply()
	var/obj/item/item_one = owner.get_active_hand()
	if(item_one && !HAS_TRAIT(item_one, TRAIT_NODROP))
		item_one.equip_to_best_slot(owner)
	var/obj/item/item_two = owner.get_inactive_hand()
	if(item_two && !HAS_TRAIT(item_two, TRAIT_NODROP))
		// Equip to best slot only works for the item in the active hand. As such, if we detect an item, we swap, equip, then swap back
		owner.swap_hand()
		item_two.equip_to_best_slot(owner)
		owner.swap_hand()
	if(should_deflect)
		ADD_TRAIT(owner, TRAIT_DEFLECTS_PROJECTILES, UNIQUE_TRAIT_SOURCE(src))
	ADD_TRAIT(owner, TRAIT_HANDS_BLOCKED, "[id]")
	temporary_flag_storage = owner.pass_flags
	owner.pass_flags |= (PASSTABLE | PASSGLASS | PASSGRILLE | PASSMOB | PASSFENCE | PASSDOOR)
	owner.add_atom_colour(COLOR_WEBSAFE_DARK_GRAY, TEMPORARY_COLOUR_PRIORITY)
	return TRUE

/datum/status_effect/quicksilver_form/on_remove()
	REMOVE_TRAIT(owner, TRAIT_DEFLECTS_PROJECTILES, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_HANDS_BLOCKED, "[id]")
	owner.pass_flags = temporary_flag_storage
	owner.remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, COLOR_SILVER)

// Overclock
#define COMBUSTION_TEMPERATURE 500

/atom/movable/screen/alert/status_effect/overclock
	name = "Разгон"
	desc = "Вы чувствуете прилив энергии и жар."
	icon_state = "high"

/datum/status_effect/overclock
	id = "overclock"
	alert_type = /atom/movable/screen/alert/status_effect/overclock
	var/heat_per_tick = 5
	var/stacks = 0
	var/danger_stack_amount = 20

/datum/status_effect/overclock/on_creation(mob/living/new_owner, new_heating)
	if(isnum(new_heating))
		heat_per_tick = new_heating
	..()

/datum/status_effect/overclock/on_apply()
	owner.next_move_modifier -= 0.5
	owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/overclock)
	return TRUE

/datum/status_effect/overclock/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/overclock)
	owner.next_move_modifier += 0.5

/datum/status_effect/overclock/tick()
	owner.bodytemperature += heat_per_tick * ((stacks >= danger_stack_amount) ? 2 : 1) // After 20 seconds the heat penalty doubles
	if(owner.bodytemperature >= COMBUSTION_TEMPERATURE)
		owner.adjust_fire_stacks(5)
		owner.IgniteMob()
		to_chat(owner, span_userdanger("Ваши компоненты не выдерживают нагрева и воспламеняются!"))
		qdel(src)
	stacks += 1
	if(stacks == danger_stack_amount)
		to_chat(owner, span_userdanger("Ваши компоненты подвергаются опасной перегрузке!"))

#undef COMBUSTION_TEMPERATURE

// Terminator form
/atom/movable/screen/alert/status_effect/terminator_form
	name = "T.E.R.M.I.N.A.T.O.R."
	desc = "Ваш организм способен на короткое время выйти за пределы своих возможностей."
	icon_state = "high"

/datum/status_effect/terminator_form
	id = "terminator_form"
	duration = 1 MINUTES
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/terminator_form
	var/mutable_appearance/eye

/datum/status_effect/terminator_form/on_apply()
	owner.status_flags |= TERMINATOR_FORM
	ADD_TRAIT(owner, TRAIT_IGNOREDAMAGESLOWDOWN, UNIQUE_TRAIT_SOURCE(src))
	ADD_TRAIT(owner, TRAIT_UNCONSCIOUS_IMMUNE, UNIQUE_TRAIT_SOURCE(src))
	var/mutable_appearance/overlay = mutable_appearance('icons/mob/clothing/eyes.dmi', "terminator", ABOVE_MOB_LAYER)
	owner.add_overlay(overlay)
	eye = overlay
	return TRUE

/datum/status_effect/terminator_form/on_remove()
	owner.status_flags &= ~TERMINATOR_FORM
	REMOVE_TRAIT(owner, TRAIT_IGNOREDAMAGESLOWDOWN, UNIQUE_TRAIT_SOURCE(src))
	REMOVE_TRAIT(owner, TRAIT_UNCONSCIOUS_IMMUNE, UNIQUE_TRAIT_SOURCE(src))
	owner.cut_overlay(eye)
	owner.update_stat("terminator form removed")
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.handle_critical_condition()
