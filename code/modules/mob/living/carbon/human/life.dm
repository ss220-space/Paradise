/mob/living/carbon/human/Life(seconds, times_fired)
	set invisibility = FALSE

	if(HAS_TRAIT(src, TRAIT_NO_TRANSFORM))
		return

	var/obj/structure/bed/medical_stasis/bed = buckled
	if(istype(bed))
		if(!bed.advance_life_clock())
			return stat != DEAD
		times_fired = life_tick + 1

	. = ..(seconds, times_fired)

	if(QDELETED(src))
		return FALSE

	life_tick++
	dna.species.handle_body_temperature(src, seconds)
	voice = GetVoice()
	tts_seed = GetTTSVoice()

	if(.) // not dead
		handle_pain()
		handle_heartbeat()
		// Handles liver failure effects, if we lack a liver
		handle_liver(seconds)
		dna.species.handle_life(src)

		// Analgesia and recent exertion can change without a new injury.
		if(client && healthdoll)
			update_health_hud()
		if(!client)
			dna.species.handle_npc(src)

	if(stat != DEAD)
		//Stuff jammed in your limbs hurts
		handle_embedded_objects()

	if(stat == DEAD)
		handle_decay()
		if(isnucleation(src) && !uses_crystal_trauma())
			dna.species.handle_death(FALSE, src)

	//Update our name based on whether our face is obscured/disfigured
	name = get_visible_name()
	pulse = handle_pulse(times_fired)

	var/datum/antagonist/vampire/vamp = mind?.has_antag_datum(/datum/antagonist/vampire)
	if(vamp && life_tick == 1)
		regenerate_icons() // Make sure the inventory updates

	var/datum/antagonist/ninja/ninja = mind?.has_antag_datum(/datum/antagonist/ninja)
	if(ninja)
		ninja.handle_ninja()
		if(life_tick == 1)
			regenerate_icons() // Make sure the inventory updates

	if(player_ghosted > 0 && stat == CONSCIOUS && job && !HAS_TRAIT(src, TRAIT_RESTRAINED))
		handle_ghosted()

	if(stat != DEAD)
		return TRUE

/mob/living/carbon/human/proc/handle_ghosted()
	if(key)
		player_ghosted = 0
	else
		player_ghosted++
		if(player_ghosted % 150 == 0)
			force_cryo_human(src)

/mob/living/carbon/human/handle_SSD(seconds_per_tick)
	. = ..()
	if(!. || !job || istype(loc, /obj/machinery/cryopod) || !CONFIG_GET(number/auto_cryo_ssd_mins))
		return .

	if(player_logged < (CONFIG_GET(number/auto_cryo_ssd_mins) MINUTES))
		return .

	var/turf/our_turf = get_turf(src)
	if(!our_turf || !is_station_level(our_turf.z))
		return .

	cryo_ssd(src)
	var/area/our_area = get_area(src)
	if(our_area.fast_despawn)
		force_cryo_human(src)

/mob/living/carbon/human/calculate_affecting_pressure(pressure)
	if(isclothing(wear_suit) && isclothing(head))
		var/obj/item/clothing/suit = wear_suit
		var/obj/item/clothing/helmet = head
		// Complete set of pressure-proof suit worn, assume fully sealed.
		if((suit.clothing_flags & STOPSPRESSUREDAMAGE) && (helmet.clothing_flags & STOPSPRESSUREDAMAGE))
			return ONE_ATMOSPHERE

	if(ismovable(loc))
		/// If we're in a space with 0.5 content pressure protection, it averages the values, for example.
		var/atom/movable/occupied_space = loc
		return (occupied_space.contents_pressure_protection * ONE_ATMOSPHERE + (1 - occupied_space.contents_pressure_protection) * pressure)

	return pressure

/mob/living/carbon/human/handle_disabilities()
	//Vision //god knows why this is here
	var/obj/item/organ/vision = dna?.species?.get_vision_organ(src)
	if(vision == NO_VISION_ORGAN)
		SetEyeBlind(0)
		SetEyeBlurry(0)
	else if(!vision || vision.is_traumatized())	// Vision organs cut out or broken? Permablind.
		SetEyeBlind(4 SECONDS)

	if(getBrainLoss() >= 60 && stat != DEAD && !uses_machine_trauma())
		if(prob(3))
			var/list/s1 = list(
				"Я [pick("ПОНИ","ЯЩЕР","ТАЯРА","КОТЁНОК","ВУЛЬП","ДРАСК","ПТИЧКА","ВОКСИК","МАШИНА","БОЕВОЙ МЕХ","РАКЕТА")] [pick("НЬЕЕЕЕЕЕЕЕЕЕ","СКРЭЭЭЭЭЭЭЭЭ","МЯУ","НЯ~","РАВР","ГАВ-ГАВ","ХИССССС","ВРУУУМ-ВРУУУУМ","ПИУ-ПИУ","ЧУ-ЧУ")]!",
				"Без кислорода блоб не распространяется?",
				"КАПИТАН — КОМДОН",
				"[pick("", "Этот чёртов маньяк,")] [pick("Жордж", "Джордж", "Горж", "Грудж")] [pick("Меленс", "Мэлонс", "Мвырлнс")] убивает меня ПАМА;ГИТЕ!!!",
				"Можишь пж дать [pick("теликенез","халга","эпелепсию")]?",
				"ООООО МОЯ ОБОРОНА",
				"Джонни, эти синдикатовцы даже в СБ!",
				"Блоп в турбине",
				"не бей пж!11!",
				"АХАХААХАХАХАХАХАХХАХХАХАХ!",
				"ПАМАГИТЕ ЩЕТКУРИТИ",
				"ВОКсЫ нЕ мОГут ЛюБИТь",
				"Мой папа владеет этой станцией",
				"Повар добавил [pick("ПРОТЕИН", "туолетную воду", "муравьёв", "энзимы","акулу","виТамины","РеАктивный МутАген","ТеСлиум","сКрэКтониум")] в [pick("мой суп","мою шОверму","мой рЭйнбургер","мой зеЛёный Сольент","мои СушИ","мой борш")]!",
				"У ОБЕЗЬЯН ТАЗЕРЫ!",
				"кМ потраТел мои ;поенты на [pick("бОевые дробавики","ризИновые перЧатке","кУчу херни!")]",
				"EI'NATH!",
				"ПОДЪЁМ ХРЮШКИ!",
				"эта [pick("был мой младшей брат!!","была мая невеста","был мой осТавшЕйся друк","был Мой деДдом","былА мая люБов","была моя жена","был мой муж","маИ малЕнькие ДеТи","МаЯ разУмнАя коШка","быЛ мой косЯк")]!!!"
			)

			var/list/s2 = list(
				"ФУС РО ДА",
				"Гребаные мандарины!!!",
				"Праверь меня",
				"Моё лицо!",
				"СПОКОЙНО БЛЯТЬ!",
				"ВАААААААААГХ!!!",
				"Папробуй догани!",
				"ЗА ИМПЕРАТОРА!",
				"У кЛоунА лиМитка!",
				"это всё дварфы, чел, всё дварфы",
				"СПЕЙС МАРИНЫ",
				"Мввыы ссдееллалии этво вво имя хаосса",
				"Фотареалистичные тикстуры",
				"Любоф цвятёт",
				"ПАКЕТЫ!!!",
				"[pick("ГДЕ МОЙ","МНЕ НУЖЕН","ДАЙ МНЕ МОЙ","ОКУНИ МЕНЯ В")] [pick("ДЕРМАЛИН","АЛКИЗИН","ДИЛОВИН","ИНАПРОВАЛИН","БИКАРДИН","ГИПЕРЗИН","КЕЛОТАН","ЛЕПОРАЗИН","СОЛЬ","МАННИТОЛ","КРИОКСАДОН","СПЕЙС ЛУБ","КАППУЛЕТИУМ","ЛСД")]!",
				"ВоИмЯФлАфИ",
				"У меНя еСтЬ Лююди на Цк!!!",
				"П-п-помогите т-т-теха",
				"Ани идут, ани ИДУТ! АНИ ИДУТ!!!",
				"КОНЕЦ БЛИЗОК!",
				"Помогите [pick("маг","убийца","генокрад","культ","морф","демон","нюка","вампир!","воксы!","клоун!")] [pick("в турбине","на мостике","на ЦК","в медбее","в бриге","в инженерке","на базе синдиката","на спутнике ИИ","в моей голове","в дормах")]!",
				"Я ГОТОВ УМЕРЕТЬ ВО ИМЯ [pick("РИТУАЛА","СВОБОДЫ","ЗАРПЛАТЫ","ОЧКОВ","ТЕХНОЛОГИЙ","СОБАКИ","СИРОПА","ПУШИСТЫХ ДРУЗЕЙ","ЛУТА ИЗ ГЕЙТА")]",
				"УБИЙ ИХ, [pick("ПЕТУХ","КИРА-КЛОЙН","КЛУВНИ","МИМАНЬЯК","БОМБЯЩИЯ ТАЯРА","ОФЕЦЕР","МОРФЛЕНГ","НАС-РИ")]!"
			)
			switch(pick(1,2,3))
				if(1)
					say(pick(s1))
				if(2)
					say(pick(s2))
				if(3)
					emote("drool")

/mob/living/carbon/human/breathe()
	// A ventilator breath has already passed through the lungs. Do not inhale a second time.
	if(ventilator_tank_active && world.time - last_assisted_breath < 6 SECONDS)
		return
	if(uses_field_trauma() && has_clonepod_support())
		return
	if(uses_field_trauma() && !field_respiratory_rate())
		if(isobj(loc))
			var/obj/enclosure = loc
			enclosure.handle_internal_lifeform(src, 0)
		return
	if(HAS_TRAIT(src, TRAIT_NO_BREATH))
		return
	if(istype(loc, /obj/machinery/atmospherics/unary/cryo_cell) && uses_field_trauma())
		var/obj/machinery/atmospherics/unary/cryo_cell/cell = loc
		var/obj/item/organ/internal/lungs/lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)
		if(istype(lungs))
			lungs.sample_field_atmosphere(src, cell.air_contents)
		return
	return ..()

/mob/living/carbon/human/check_breath(datum/gas_mixture/breath)
	var/obj/item/organ/internal/lungs/human_lungs = get_organ_slot(INTERNAL_ORGAN_LUNGS)

	if(human_lungs && !human_lungs.is_dead())
		return human_lungs.check_breath(breath, src)

	var/oxy_damage = SUFFOCATION_OXYLOSS + 1
	if(health <= HEALTH_THRESHOLD_CRIT)
		oxy_damage *= /*(HAS_TRAIT(src, TRAIT_NOCRITDAMAGE) ? 0 :*/ SUFFOCATION_OXYLOSS_CRIT_MODIFIER/*)*/

	if(oxy_damage > 0 && !uses_field_trauma())
		apply_damage(oxy_damage, OXY)

	failed_last_breath = TRUE
	switch(dna?.species?.get_breath_type())
		if(GAS_O2, null) // null means use oxyloss alert by default
			throw_alert(ALERT_NOT_ENOUGH_OXYGEN, /atom/movable/screen/alert/not_enough_oxy)
		if(GAS_PLASMA)
			throw_alert(ALERT_NOT_ENOUGH_PLASMA, /atom/movable/screen/alert/not_enough_plas)
		if(GAS_CO2)
			throw_alert(ALERT_NOT_ENOUGH_CO2, /atom/movable/screen/alert/not_enough_co2)
		if(GAS_N2)
			throw_alert(ALERT_NOT_ENOUGH_NITRO, /atom/movable/screen/alert/not_enough_nitro)
		else
			stack_trace("Unsupported breath type for species [dna.species.name] in check_breath()")

	return FALSE

// USED IN DEATHWHISPERS

/// Environment handlers for species
/mob/living/carbon/human/handle_environment(datum/gas_mixture/environment, seconds_per_tick)
	// If we are in a cryo bed do not process life functions
	if(istype(loc, /obj/machinery/atmospherics/unary/cryo_cell))
		return

	dna.species.handle_environment(src, environment, seconds_per_tick)

///FIRE CODE
/mob/living/carbon/human/handle_fire()
	. = ..()
	if(!. || HAS_TRAIT(src, TRAIT_RESIST_HEAT))
		return
	var/thermal_protection_main = get_main_thermal_protection()
	var/thermal_protection_secondary = get_secondary_thermal_protection()

	if(thermal_protection_main >= FIRE_IMMUNITY_MAX_TEMP_PROTECT)
		return

	if(thermal_protection_main >= FIRE_SUIT_MAX_TEMP_PROTECT)
		adjust_bodytemperature(11 * (1 - thermal_protection_secondary))
	else
		adjust_bodytemperature((BODYTEMP_HEATING_MAX + (fire_stacks * 12)) * (1 - thermal_protection_secondary))
		var/datum/antagonist/vampire/vamp = mind?.has_antag_datum(/datum/antagonist/vampire)
		if(vamp && !vamp.get_ability(/datum/vampire_passive/full) && stat != DEAD)
			vamp.bloodusable = max(vamp.bloodusable - 5, 0)

/mob/living/carbon/human/proc/get_main_thermal_protection()
	if(HAS_TRAIT(src, TRAIT_RESIST_HEAT))
		return FIRE_IMMUNITY_MAX_TEMP_PROTECT

	var/thermal_protection = 0 //Simple check to estimate how protected we are against multiple temperatures
	if(wear_suit)
		if(wear_suit.max_heat_protection_temperature >= FIRE_SUIT_MAX_TEMP_PROTECT)
			thermal_protection += (wear_suit.max_heat_protection_temperature*0.7)
	if(head)
		if(head.max_heat_protection_temperature >= FIRE_HELM_MAX_TEMP_PROTECT)
			thermal_protection += (head.max_heat_protection_temperature*THERMAL_PROTECTION_HEAD)
	thermal_protection = round(thermal_protection)
	return thermal_protection

/mob/living/carbon/human/proc/get_secondary_thermal_protection()
	var/result = 0

	result += getarmor(BODY_ZONE_HEAD, FIRE) / 100 * THERMAL_PROTECTION_HEAD
	result += getarmor(BODY_ZONE_CHEST, FIRE) / 100 * THERMAL_PROTECTION_UPPER_TORSO
	result += getarmor(BODY_ZONE_PRECISE_GROIN, FIRE) / 100 * THERMAL_PROTECTION_LOWER_TORSO

	result += getarmor(BODY_ZONE_L_ARM, FIRE) / 100 * THERMAL_PROTECTION_ARM_LEFT
	result += getarmor(BODY_ZONE_PRECISE_L_HAND, FIRE) / 100 * THERMAL_PROTECTION_HAND_LEFT
	result += getarmor(BODY_ZONE_R_ARM, FIRE) / 100 * THERMAL_PROTECTION_ARM_RIGHT
	result += getarmor(BODY_ZONE_PRECISE_R_HAND, FIRE) / 100 * THERMAL_PROTECTION_HAND_RIGHT

	result += getarmor(BODY_ZONE_L_LEG, FIRE) / 100 * THERMAL_PROTECTION_LEG_LEFT
	result += getarmor(BODY_ZONE_PRECISE_L_FOOT, FIRE) / 100 * THERMAL_PROTECTION_FOOT_LEFT
	result += getarmor(BODY_ZONE_R_LEG, FIRE) / 100 * THERMAL_PROTECTION_LEG_RIGHT
	result += getarmor(BODY_ZONE_PRECISE_R_FOOT, FIRE) / 100 * THERMAL_PROTECTION_FOOT_RIGHT

	return result

//END FIRE CODE

// This proc returns a number made up of the flags for body parts which you are protected on. (such as HEAD, UPPER_TORSO, LOWER_TORSO, etc. See setup.dm for the full list)
/mob/living/carbon/human/proc/get_heat_protection_flags(temperature) //Temperature is the temperature you're being exposed to.
	var/thermal_protection_flags = 0
	//Handle normal clothing
	if(head)
		if(head.max_heat_protection_temperature && head.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= head.heat_protection
	if(wear_suit)
		if(wear_suit.max_heat_protection_temperature && wear_suit.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= wear_suit.heat_protection
	if(w_uniform)
		if(w_uniform.max_heat_protection_temperature && w_uniform.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= w_uniform.heat_protection
	if(shoes)
		if(shoes.max_heat_protection_temperature && shoes.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= shoes.heat_protection
	if(gloves)
		if(gloves.max_heat_protection_temperature && gloves.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= gloves.heat_protection
	if(neck)
		if(neck.max_heat_protection_temperature && neck.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= neck.heat_protection
	if(wear_mask)
		if(wear_mask.max_heat_protection_temperature && wear_mask.max_heat_protection_temperature >= temperature)
			thermal_protection_flags |= wear_mask.heat_protection

	return thermal_protection_flags

/mob/living/carbon/human/get_heat_protection(temperature) //Temperature is the temperature you're being exposed to.

	if(HAS_TRAIT(src, TRAIT_RESIST_HEAT))
		return 1

	var/thermal_protection_flags = get_heat_protection_flags(temperature)

	var/thermal_protection = heat_protection

	if(thermal_protection_flags)
		if(thermal_protection_flags & HEAD)
			thermal_protection += THERMAL_PROTECTION_HEAD
		if(thermal_protection_flags & UPPER_TORSO)
			thermal_protection += THERMAL_PROTECTION_UPPER_TORSO
		if(thermal_protection_flags & LOWER_TORSO)
			thermal_protection += THERMAL_PROTECTION_LOWER_TORSO
		if(thermal_protection_flags & LEG_LEFT)
			thermal_protection += THERMAL_PROTECTION_LEG_LEFT
		if(thermal_protection_flags & LEG_RIGHT)
			thermal_protection += THERMAL_PROTECTION_LEG_RIGHT
		if(thermal_protection_flags & FOOT_LEFT)
			thermal_protection += THERMAL_PROTECTION_FOOT_LEFT
		if(thermal_protection_flags & FOOT_RIGHT)
			thermal_protection += THERMAL_PROTECTION_FOOT_RIGHT
		if(thermal_protection_flags & ARM_LEFT)
			thermal_protection += THERMAL_PROTECTION_ARM_LEFT
		if(thermal_protection_flags & ARM_RIGHT)
			thermal_protection += THERMAL_PROTECTION_ARM_RIGHT
		if(thermal_protection_flags & HAND_LEFT)
			thermal_protection += THERMAL_PROTECTION_HAND_LEFT
		if(thermal_protection_flags & HAND_RIGHT)
			thermal_protection += THERMAL_PROTECTION_HAND_RIGHT

	return min(1, round(thermal_protection, 0.001))

	//See proc/get_heat_protection_flags(temperature) for the description of this proc.
/mob/living/carbon/human/proc/get_cold_protection_flags(temperature)
	var/thermal_protection_flags = 0
	//Handle normal clothing

	if(head)
		if(head.min_cold_protection_temperature && head.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= head.cold_protection
	if(wear_suit)
		if(wear_suit.min_cold_protection_temperature && wear_suit.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= wear_suit.cold_protection
	if(w_uniform)
		if(w_uniform.min_cold_protection_temperature && w_uniform.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= w_uniform.cold_protection
	if(shoes)
		if(shoes.min_cold_protection_temperature && shoes.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= shoes.cold_protection
	if(gloves)
		if(gloves.min_cold_protection_temperature && gloves.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= gloves.cold_protection
	if(neck)
		if(neck.min_cold_protection_temperature && neck.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= neck.cold_protection
	if(wear_mask)
		if(wear_mask.min_cold_protection_temperature && wear_mask.min_cold_protection_temperature <= temperature)
			thermal_protection_flags |= wear_mask.cold_protection

	return thermal_protection_flags

/mob/living/carbon/human/get_cold_protection(temperature)

	if(HAS_TRAIT(src, TRAIT_RESIST_COLD))
		return 1 //Fully protected from the cold.

	temperature = max(temperature, TCMB) //There is an occasional bug where the temperature is miscalculated in areas with a small amount of gas on them, so this is necessary to ensure that that bug does not affect this calculation. Space's temperature is 2.7K and most suits that are intended to protect against any cold, protect down to 2.0K.
	var/thermal_protection_flags = get_cold_protection_flags(temperature)

	var/thermal_protection = cold_protection
	if(thermal_protection_flags)
		if(thermal_protection_flags & HEAD)
			thermal_protection += THERMAL_PROTECTION_HEAD
		if(thermal_protection_flags & UPPER_TORSO)
			thermal_protection += THERMAL_PROTECTION_UPPER_TORSO
		if(thermal_protection_flags & LOWER_TORSO)
			thermal_protection += THERMAL_PROTECTION_LOWER_TORSO
		if(thermal_protection_flags & LEG_LEFT)
			thermal_protection += THERMAL_PROTECTION_LEG_LEFT
		if(thermal_protection_flags & LEG_RIGHT)
			thermal_protection += THERMAL_PROTECTION_LEG_RIGHT
		if(thermal_protection_flags & FOOT_LEFT)
			thermal_protection += THERMAL_PROTECTION_FOOT_LEFT
		if(thermal_protection_flags & FOOT_RIGHT)
			thermal_protection += THERMAL_PROTECTION_FOOT_RIGHT
		if(thermal_protection_flags & ARM_LEFT)
			thermal_protection += THERMAL_PROTECTION_ARM_LEFT
		if(thermal_protection_flags & ARM_RIGHT)
			thermal_protection += THERMAL_PROTECTION_ARM_RIGHT
		if(thermal_protection_flags & HAND_LEFT)
			thermal_protection += THERMAL_PROTECTION_HAND_LEFT
		if(thermal_protection_flags & HAND_RIGHT)
			thermal_protection += THERMAL_PROTECTION_HAND_RIGHT

	return min(1, round(thermal_protection, 0.001))

/mob/living/carbon/human/proc/get_covered_bodyparts()
	var/covered = 0

	if(head)
		covered |= head.body_parts_covered
	if(wear_suit)
		covered |= wear_suit.body_parts_covered
	if(w_uniform)
		covered |= w_uniform.body_parts_covered
	if(shoes)
		covered |= shoes.body_parts_covered
	if(gloves)
		covered |= gloves.body_parts_covered
	if(neck)
		covered |= neck.body_parts_covered
	if(wear_mask)
		covered |= wear_mask.body_parts_covered

	return covered

/mob/living/carbon/human/handle_chemicals_in_body()
	..()

	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return 0	//godmode

	var/is_vamp = isvampire(src)

	if(!HAS_TRAIT(src, TRAIT_NO_HUNGER) || is_vamp)
		if(HAS_TRAIT_FROM(src, TRAIT_FAT, FATNESS_TRAIT))
			if(overeatduration < 100)
				REMOVE_TRAIT(src, TRAIT_FAT, FATNESS_TRAIT)
		else
			if(overeatduration > 500 && !HAS_TRAIT(src, TRAIT_NO_FAT))
				ADD_TRAIT(src, TRAIT_FAT, FATNESS_TRAIT)

		// nutrition decrease
		if(nutrition >= 0 && stat != DEAD)
			// THEY HUNGER
			var/hunger_rate = is_vamp ? HUNGER_FACTOR_VAMPIRE : HUNGER_FACTOR * dna.species.hunger_drain_mod * physiology.hunger_mod
			if(satiety > 0)
				satiety--

			if(satiety < 0)
				satiety++
				if(prob(round(-satiety/40)))
					Jitter(10 SECONDS)

				hunger_rate *= 3

			var/list/hunger_mods = list()
			SEND_SIGNAL(src, COMSIG_GET_HUNGER_MODS, hunger_mods)
			for(var/mod in hunger_mods)
				hunger_rate *= mod

			if(uses_machine_trauma())
				var/obj/item/organ/internal/cell/cell = get_organ_slot(INTERNAL_ORGAN_HEART)
				hunger_rate *= istype(cell) ? cell.power_drain_multiplier() : 0
			if(recovering_organs)
				hunger_rate *= ORGAN_RECOVERY_HUNGER_MULTIPLIER
			adjust_nutrition(-hunger_rate)

		if(nutrition > NUTRITION_LEVEL_FULL)
			if(overeatduration < 600) //capped so people don't take forever to unfat
				overeatduration++

		else
			if(overeatduration > 1)
				if(HAS_TRAIT(src, TRAIT_OBESITY))
					overeatduration -= 1 // Those with obesity gene take twice as long to unfat
				else
					overeatduration -= 2

		if(!ismachineperson(src) && !isLivingSSD(src) && nutrition < NUTRITION_LEVEL_HYPOGLYCEMIA) //Gosh damn snowflakey IPCs
			var/datum/disease/critical/hypoglycemia/D = new
			D.Contract(src)

		//metabolism change
		if(nutrition > NUTRITION_LEVEL_FAT)
			metabolism_efficiency = 1
		else if(nutrition > NUTRITION_LEVEL_FED && satiety > 80)
			if(metabolism_efficiency != 1.25)
				to_chat(src, span_notice("Вы чувствуете прилив сил."))
				metabolism_efficiency = 1.25
		else if(nutrition < NUTRITION_LEVEL_STARVING + 50)
			if(metabolism_efficiency != 0.8)
				to_chat(src, span_notice("Вы чувствуете вялость."))
			metabolism_efficiency = 0.8
		else
			if(metabolism_efficiency == 1.25)
				to_chat(src, span_notice("Прилив сил проходит."))
			metabolism_efficiency = 1

	if(HAS_TRAIT(src, TRAIT_NO_INTORGANS))
		return

	handle_trace_chems()

/mob/living/carbon/human/proc/has_booze() //checks if the human has ethanol or its subtypes inside
	for(var/A in reagents.reagent_list)
		var/datum/reagent/R = A
		if(istype(R, /datum/reagent/consumable/ethanol))
			return 1
	return 0

/mob/living/carbon/human/handle_critical_condition()
	if(uses_machine_trauma())
		return
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return 0

	if(uses_crystal_trauma())
		var/obj/item/organ/internal/core = get_organ_slot(INTERNAL_ORGAN_STRANGE_CRYSTAL)
		if(getBrainLoss() >= 120 || !core || core.is_dead())
			death()
		return

	if(uses_field_trauma())
		if(field_brain_dead())
			death()
		return

	var/guaranteed_death_threshold = health + (getOxyLoss() * 0.5) - (getFireLoss() * 0.67) - (getBruteLoss() * 0.67)

	if(getBrainLoss() >= 120 || (guaranteed_death_threshold) <= -500)
		death()
		return

	if(getBrainLoss() >= 100) // braindeath
		AdjustLoseBreath(20 SECONDS, bound_lower = 0, bound_upper = 50 SECONDS)
		Weaken(60 SECONDS)

	if(!check_death_method())
		if(health <= HEALTH_THRESHOLD_DEAD)
			var/deathchance = min(99, ((getBrainLoss() * -5) + (health + (getOxyLoss() / 2))) * -0.01)
			if(prob(deathchance))
				death()
				return

		if(health <= HEALTH_THRESHOLD_CRIT)
			if(get_perceived_trauma(shock_reduction()) <= 0)
				if(prob(5))
					emote(pick("faint", "collapse", "cry", "moan", "gasp", "shudder", "shiver"))
				SetStuttering(10 SECONDS)
				if(prob(7))
					AdjustConfused(4 SECONDS)
				if(prob(5))
					Paralyse(4 SECONDS)
			switch(health)
				if(-INFINITY to -100)
					adjustOxyLoss(1)
					if(prob(health * -0.1))
						if(ishuman(src))
							var/mob/living/carbon/human/H = src
							H.set_heartattack(TRUE)
					if(prob(health * -0.2))
						var/datum/disease/critical/heart_failure/D = new
						D.Contract(src)
					Paralyse(10 SECONDS)
				if(-99 to -80)
					adjustOxyLoss(1)
					if(prob(4))
						to_chat(src, span_userdanger("Грудь пронзает боль..."))
						Paralyse(4 SECONDS)
						var/datum/disease/critical/heart_failure/D = new
						D.Contract(src)
				if(-79 to -50)
					adjustOxyLoss(1)
					if(prob(10))
						var/datum/disease/critical/shock/D = new
						D.Contract(src)
					if(prob(health * -0.08))
						var/datum/disease/critical/heart_failure/D = new
						D.Contract(src)
					if(prob(6))
						to_chat(src, span_userdanger("Вы чувствуете [pick("себя ужасно", "себя отвратительно", "себя, как дерьмо", "себя очень плохо", "тепло", "покалывание", "себя очень, очень плохо", "себя кошмарно")]!"))
						Weaken(6 SECONDS)
					if(prob(3))
						Paralyse(4 SECONDS)
				if(-49 to 0)
					adjustOxyLoss(1)
					if(prob(3))
						var/datum/disease/critical/shock/D = new
						D.Contract(src)
					if(prob(5))
						to_chat(src, span_userdanger("Вы чувствуете [pick("себя ужасно", "себя отвратительно", "себя, как дерьмо", "боль", "онемение", "холод", "покалывание", "себя кошмарно")]!"))
						Knockdown(6 SECONDS)

/mob/living/carbon/human/update_health_hud()
	if(!client)
		return
	if(dna.species.update_health_hud())
		return
	else
		if(SEND_SIGNAL(src, COMSIG_HUMAN_UPDATING_HEALTH_HUD, health) & COMPONENT_OVERRIDE_HEALTH_HUD)
			return
		var/shock_reduction = 0
		if(HAS_TRAIT(src, TRAIT_NO_PAIN_HUD))
			shock_reduction = INFINITY
		else
			shock_reduction = shock_reduction()

		if(healths)
			var/field_profile = uses_field_trauma()
			var/crystal_profile = uses_crystal_trauma()
			var/machine_profile = uses_machine_trauma()
			var/health_amount = health
			var/condition_band
			if(field_profile)
				condition_band = field_condition_band()
				health_amount = maxHealth * (1 - condition_band * 0.25)
			else if(!crystal_profile && !machine_profile)
				health_amount = get_perceived_trauma(shock_reduction)
			var/living_hud = ..(health_amount)
			var/atom/movable/screen/healths/indicator = healths
			if(istype(indicator))
				indicator.show_field_skull((field_profile || crystal_profile || machine_profile) && !HAS_TRAIT(src, TRAIT_FAKEDEATH) && field_brain_dead())
				indicator.name = field_profile ? field_condition_text(condition_band) : initial(indicator.name)
			if((field_profile && (undergoing_cardiac_arrest() || HAS_TRAIT(src, TRAIT_FAKEDEATH))) || (machine_profile && ipc_shutdown_reason()))
				healths.icon_state = "health7"
			if(living_hud)
				switch(hal_screwyhud)
					if(SCREWYHUD_CRIT)
						healths.icon_state = "health6"
					if(SCREWYHUD_DEAD)
						healths.icon_state = "health7"
					if(SCREWYHUD_HEALTHY)
						healths.icon_state = "health0"

		if(healthdoll)
			update_pain_doll(shock_reduction)

		if(uses_field_trauma())
			if(can_succumb())
				throw_alert("succumb", /atom/movable/screen/alert/succumb/cardiac_arrest)
			else
				clear_alert("succumb")
		else if(!uses_machine_trauma() && health <= HEALTH_THRESHOLD_CRIT && get_perceived_trauma(shock_reduction) < 0)
			throw_alert("succumb", /atom/movable/screen/alert/succumb)
		else
			clear_alert("succumb")

/mob/living/carbon/human/proc/update_pain_doll(reduction = shock_reduction())
	var/list/new_overlays = list()
	var/crystal_trauma = uses_crystal_trauma()
	healthdoll.name = crystal_trauma ? "Целостность кристаллического тела" : initial(healthdoll.name)
	healthdoll.desc = crystal_trauma ? "Цвет показывает глубину трещин. Самая тёмная отметка означает разрушение участка. Нажмите, чтобы осмотреть себя." : initial(healthdoll.desc)
	var/ipc = uses_machine_trauma()
	if(ipc)
		healthdoll.name = "Состояние шасси"
		healthdoll.desc = "Цвет показывает повреждения обшивки и внутренних модулей. Самая тёмная отметка означает отказ привода, потерю датчика или отключение шасси."
	healthdoll.icon_state = "healthdoll_DEAD"
	if(stat == DEAD)
		var/obj/item/organ/external/tail/tail = get_organ(BODY_ZONE_TAIL)
		if(tail?.dna?.species?.tail)
			new_overlays += "[tail.dna.species.tail]_DEAD"
	else
		var/sensitivity = (stat == CONSCIOUS && !HAS_TRAIT(src, TRAIT_NO_PAIN_HUD)) ? pain_sensitivity(reduction) : 0
		var/field_profile = uses_field_trauma()
		for(var/obj/item/organ/external/part as anything in bodyparts)
			var/zone = part.limb_zone
			if(istype(part, /obj/item/organ/external/tail) && part.dna?.species?.tail)
				zone = part.dna.species.tail
			else if(istype(part, /obj/item/organ/external/wing) && part.dna?.species?.wing)
				zone = part.dna.species.wing
			new_overlays += "[zone][ipc ? part.ipc_doll_level() : (crystal_trauma ? part.crystal_crack_level() : part.pain_doll_level(sensitivity, field_profile))]"
			if(part.is_robotic())
				var/mutable_appearance/hatch = healthdoll.robotic_hatch(zone)
				if(hatch)
					new_overlays += hatch
				continue
			if(!HAS_TRAIT(src, TRAIT_NO_BLOOD) && SSblood.external_bleed_rate(part, field_profile, part.has_assisted_pressure()) > 0)
				new_overlays += "[zone]_b"

	var/list/cached = healthdoll.cached_healthdoll_overlays
	healthdoll.cut_overlay(cached - new_overlays)
	healthdoll.add_overlay(new_overlays - cached)
	healthdoll.cached_healthdoll_overlays = new_overlays

/mob/living/carbon/human/proc/handle_embedded_objects()
	for(var/obj/item/organ/external/bodypart as anything in bodyparts)
		for(var/obj/item/thing in bodypart.embedded_objects)
			if(istype(thing, /obj/item/embedded/lodged_bullet))
				if(bodypart.can_signal_pain() && !HAS_TRAIT(src, TRAIT_STASIS))
					var/obj/item/embedded/lodged_bullet/bullet = thing
					bullet.irritate(src, bodypart)
				continue
			if(prob(thing.embedded_pain_chance))
				apply_damage(thing.w_class * thing.embedded_pain_multiplier, def_zone = bodypart)
				if(bodypart.can_signal_pain() && has_pain())
					to_chat(src, span_userdanger("[DECLENT_RU_CAP(thing, NOMINATIVE)] в ваш[GEND_EM_EI_EM_IH(bodypart)] [GLOB.body_zone[bodypart.limb_zone][PREPOSITIONAL]] причиняет боль!"))

			if(prob(thing.embedded_fall_chance))
				bodypart.remove_embedded_object(thing)
				apply_damage(thing.w_class * thing.embedded_fall_pain_multiplier, def_zone = bodypart)
				visible_message(
					span_danger("[DECLENT_RU_CAP(thing, NOMINATIVE)] выпадает из [GLOB.body_zone[bodypart.limb_zone][GENITIVE]] [name]!"),
					span_danger("[DECLENT_RU_CAP(thing, NOMINATIVE)] выпадает из [GEND_YOURS(bodypart)] [GLOB.body_zone[bodypart.limb_zone][GENITIVE]]!"),
				)

/mob/living/carbon/human/proc/handle_pulse(times_fired)
	if(uses_field_trauma())
		var/rate = field_heart_rate(reading = TRUE)
		var/strength = field_pulse_strength()
		if(!rate || strength < 0.07)
			return PULSE_NONE
		if(strength < 0.35)
			return PULSE_THREADY
		switch(rate)
			if(1 to 59)
				return PULSE_SLOW
			if(60 to 90)
				return PULSE_NORM
			if(91 to 120)
				return PULSE_FAST
		return PULSE_2FAST
	if(times_fired % 5 == 1)
		return pulse	//update pulse every 5 life ticks (~1 tick/sec, depending on server load)

	if(HAS_TRAIT(src, TRAIT_NO_BLOOD))
		return PULSE_NONE //No blood, no pulse.

	if(stat == DEAD)
		return PULSE_NONE	//that's it, you're dead, nothing can influence your pulse

	if(undergoing_cardiac_arrest())
		return PULSE_NONE

	var/temp = PULSE_NORM

	if(blood_volume <= BLOOD_VOLUME_BAD)//how much blood do we have
		temp = PULSE_THREADY	//not enough :(

	if(HAS_TRAIT(src, TRAIT_FAKEDEATH))
		temp = PULSE_NONE		//pretend that we're dead. unlike actual death, can be inflienced by meds

	if(reagents)
		for(var/datum/reagent/R in reagents.reagent_list)
			if(R.heart_rate_decrease)
				if(temp <= PULSE_THREADY && temp >= PULSE_NORM)
					temp--
					break

		for(var/datum/reagent/R in reagents.reagent_list)//handles different chems' influence on pulse
			if(R.heart_rate_increase)
				if(temp <= PULSE_FAST && temp >= PULSE_NONE)
					temp++
					break

		for(var/datum/reagent/R in reagents.reagent_list) //To avoid using fakedeath
			if(R.heart_rate_stop)
				temp = PULSE_NONE
				break

	return temp

/mob/living/carbon/human/proc/handle_decay()
	var/decaytime = world.time - timeofdeath

	if(HAS_TRAIT(src, TRAIT_NO_DECAY))
		return

	if(reagents?.has_reagent(/datum/reagent/formaldehyde)) //embalming fluid stops decay
		return

	if(decaytime <= 6000) //10 minutes for decaylevel1 -- stinky
		return

	if(decaytime > 6000 && decaytime <= 12000)//20 minutes for decaylevel2 -- bloated and very stinky
		decaylevel = 1

	if(decaytime > 12000 && decaytime <= 18000)//30 minutes for decaylevel3 -- rotting and gross
		decaylevel = 2

	if(decaytime > 18000 && decaytime <= 27000)//45 minutes for decaylevel4 -- skeleton
		decaylevel = 3

	if(decaytime > 27000)
		decaylevel = 4
		makeSkeleton()
		return //No puking over skeletons, they don't smell at all!

	if(!isturf(loc))
		return

	for(var/mob/living/carbon/human/H in view(decaylevel, src) - src)
		if(prob(0.3 * decaylevel))
			var/datum/disease/virus/cadaver/D = new()
			D.Contract(H, CONTACT, need_protection_check = TRUE)
		if(prob(2))
			var/obj/item/clothing/mask/M = H.wear_mask
			if(M && (M.flags_cover & MASKCOVERSMOUTH))
				continue
			if(HAS_TRAIT(H, TRAIT_NO_BREATH))
				continue //no puking if you can't smell!
			// Humans can lack a mind datum, y'know
			if(H.mind && (H.mind.assigned_role == JOB_TITLE_DETECTIVE || H.mind.assigned_role == JOB_TITLE_CORONER))
				continue //too cool for puke
			to_chat(H, span_warning("Вы чувствуете тошнотворный запах..."))
			H.fakevomit()

/mob/living/carbon/human/proc/handle_heartbeat()
	if(uses_field_trauma())
		if(!field_beat_timer)
			play_field_heartbeat()
		return
	var/client/C = src.client
	if(C && C.prefs.sound & SOUND_HEARTBEAT) //disable heartbeat by pref
		var/obj/item/organ/internal/heart/H = get_int_organ(/obj/item/organ/internal/heart)

		if(!H) //H.status will runtime if there is no H (obviously)
			return

		if(H.is_robotic()) //Handle robotic hearts specially with a wuuuubb. This also applies to machine-people.
			if(isinspace())
				//PULSE_THREADY - maximum value for pulse, currently it 5.
				//High pulse value corresponds to a fast rate of heartbeat.
				//Divided by 2, otherwise it is too slow.
				var/rate = (PULSE_THREADY - 2)/2 //machine people (main target) have no pulse, manually subtract standard human pulse (2). Mechanic-heart humans probably have a pulse, but 'advanced neural systems' keep the heart rate steady, or something

				if(heartbeat >= rate)
					heartbeat = 0
					SEND_SOUND(src, sound('sound/effects/electheart.ogg', channel = CHANNEL_HEARTBEAT, volume = 30))//Credit to GhostHack (www.ghosthack.de) for sound.

				else
					heartbeat++
				return
			return

		if(pulse == PULSE_NONE)
			return

		if(pulse >= PULSE_2FAST || isinspace())
			//PULSE_THREADY - maximum value for pulse, currently it 5.
			//High pulse value corresponds to a fast rate of heartbeat.
			//Divided by 2, otherwise it is too slow.
			var/rate = (PULSE_THREADY - pulse)/2

			if(heartbeat >= rate)
				heartbeat = 0
				SEND_SOUND(src, sound('sound/effects/singlebeat.ogg', channel = CHANNEL_HEARTBEAT, volume = 50))
			else
				heartbeat++

/*
	Called by life(), instead of having the individual hud items update icons each tick and check for status changes
	we only set those statuses and icons upon changes.  Then those HUD items will simply add those pre-made images.
	This proc below is only called when those HUD elements need to change as determined by the mobs hud_updateflag.
*/

/mob/living/carbon/human/proc/can_heartattack()
	if(HAS_TRAIT(src, TRAIT_NO_BLOOD) && !dna.species.forced_heartattack)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_NO_INTORGANS))
		return FALSE
	return TRUE

/mob/living/carbon/human/proc/undergoing_cardiac_arrest()
	if(!can_heartattack())
		return FALSE
	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(istype(heart))
		if(heart.is_dead())
			return TRUE
		if(heart.beating)
			return FALSE
	return TRUE

/mob/living/carbon/human/proc/set_heartattack(status)
	if(!can_heartattack())
		return FALSE

	var/obj/item/organ/internal/heart/heart = get_organ_slot(INTERNAL_ORGAN_HEART)
	if(!istype(heart))
		return FALSE

	if(uses_field_trauma())
		if(status)
			pulse = PULSE_NONE
			if(!heart.beating && stat != DEAD)
				return TRUE
			return heart.Stop((stat == DEAD || heart.is_robotic()) ? FIELD_RHYTHM_ASYSTOLE : FIELD_RHYTHM_FIBRILLATION)
		if(heart.is_dead() || stat == DEAD || field_circulating_volume() <= BLOOD_VOLUME_SURVIVE || (heart.is_robotic() && !heart.field_function()))
			return FALSE
		if(!heart.beating)
			cardiac_debt = 0
			cardiac_warning_stage = 0
			heart.Restart()
		pulse = handle_pulse(0)
		return TRUE
	if(status)
		heart.Stop()
	else
		heart.Restart()
	return TRUE

/mob/living/carbon/human/handle_heartattack()
	if(uses_field_trauma())
		return // SSblood accounts for the loss of effective flow.
	if(!can_heartattack() || !undergoing_cardiac_arrest() || reagents.has_reagent(/datum/reagent/medicine/corazone))
		return
	if(getOxyLoss())
		adjustBrainLoss(3)
	else if(prob(10))
		adjustBrainLoss(1)
	Weaken(10 SECONDS)
	AdjustLoseBreath(40 SECONDS, bound_lower = 0, bound_upper = 50 SECONDS)
	adjustOxyLoss(20)

// Need this in species.
//#undef HUMAN_MAX_OXYLOSS
//#undef HUMAN_CRIT_MAX_OXYLOSS
