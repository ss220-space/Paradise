/*
// Frankly, this is just for chemicals that are sortof 'watery', which really didn't seem to fit under any other file
// Current chems: Water, Space Lube, Space Cleaner, Blood, Fish Water, Holy water
//
//
*/
#define BLOOD_ANTIGEN_A (1 << 0)
#define BLOOD_ANTIGEN_B (1 << 1)

GLOBAL_LIST_INIT(diseases_carrier_reagents, list(
			/datum/reagent/blood,
			/datum/reagent/slimejelly,
			/datum/reagent/medicine/cryoxadone,
		))

/datum/reagent/water
	name = "Вода"
	id = "water"
	description = "Повсеместно распространённое химическое вещество, состоящее из водорода и кислорода."
	reagent_state = LIQUID
	color = "#AAAAAA77" // rgb: 170, 170, 170, 77 (alpha)
	taste_description = "воды"
	var/cooling_temperature = 2
	process_flags = ORGANIC | SYNTHETIC
	drink_icon = "glass_clear"
	drink_name = "Стакан воды"
	drink_desc = "Обычный стакан обычной воды."
	chemfiresupp = TRUE
	intensitymod = -3
	var/water_temperature = COLD_WATER_TEMPERATURE	// As reagents don't have a temperature value, we'll just use 10 celsius.

/// How many wet stacks you get per units of water when it's applied by touch.
#define WATER_TO_WET_STACKS_FACTOR_TOUCH 0.5
/datum/reagent/water/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	M.water_act(volume, water_temperature, src, method)
	if(method & REAGENT_TOUCH)
		M.adjust_wet_stacks(volume * WATER_TO_WET_STACKS_FACTOR_TOUCH) // Water makes you wet, at a 50% water-to-wet-stacks ratio. Which, in turn, gives you some mild protection from being set on fire!

	if(method & (REAGENT_TOUCH)) // wakey wakey eggs and bakey
		M.AdjustDizzy(-2 SECONDS)
		M.AdjustConfused(-2 SECONDS)
		M.AdjustDrowsy(-4 SECONDS)
		M.AdjustJitter(-4 SECONDS)
		M.AdjustSleeping(-15 SECONDS)
		M.adjust_unconscious(-8 SECONDS)
		var/drunkness_restored = HAS_TRAIT(M, TRAIT_WATER_ADAPTATION) ? -0.5 : -0.25
		M.AdjustDrunk(drunkness_restored)

	if((method & REAGENT_INGEST) && HAS_TRAIT(M, TRAIT_WATER_ADAPTATION) && volume >= 4)
		M.adjust_wet_stacks(0.15 * volume)

#undef WATER_TO_WET_STACKS_FACTOR_TOUCH

/datum/reagent/water/reaction_turf(turf/T, volume)
	T.water_act(volume, water_temperature, src)
	var/obj/effect/acid/A = (locate(/obj/effect/acid) in T)
	if(A)
		A.acid_level = max(A.acid_level - volume*  50, 0)

/datum/reagent/water/reaction_obj(obj/O, volume)
	O.water_act(volume, water_temperature, src)

/datum/reagent/water/mineral
	name = "Mineral Water"
	id = "mineral_water"

/datum/reagent/water/mineral/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	affected_mob.adjustToxLoss(-0.05, updating_health = FALSE)
	return STATUS_UPDATE_HEALTH

/datum/reagent/water/salt
	name = "Saltwater"
	id = "salt_water"
	description = "Water, but salty. Smells like... the station infirmary?"
	color = "#aaaaaa9d" // rgb: 170, 170, 170, 77 (alpha)
	taste_description = "the sea"
	cooling_temperature = 3

/datum/reagent/lube
	name = "Космическая смазка"
	id = "lube"
	description = "Вещество, используемое для уменьшения трения между двумя движущимися поверхностями."
	reagent_state = LIQUID
	color = "#1BB1AB"
	harmless = TRUE
	taste_description = "вишни"

/datum/reagent/lube/reaction_turf(turf/simulated/T, volume)
	if(volume >= 1 && istype(T))
		T.MakeSlippery(TURF_WET_LUBE, 120 SECONDS)

/datum/reagent/space_cleaner
	name = "Космочист"
	id = "cleaner"
	description = "Состав, используемый для очистки поверхностей. Теперь на 50% больше гипохлорита натрия!"
	reagent_state = LIQUID
	color = "#61C2C2"
	harmless = TRUE
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "средства для мытья полов"
	var/clean_types = CLEAN_WASH

/datum/reagent/space_cleaner/reaction_obj(obj/O, volume)
	. = ..()
	O?.wash_tg(clean_types)

/datum/reagent/space_cleaner/reaction_turf(turf/T, volume)
	. = ..()
	if(volume < 1)
		return

	T.wash_tg(clean_types, TRUE)

/datum/reagent/space_cleaner/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	. = ..()
	if(!(method & (REAGENT_TOUCH)))
		return

	M.wash_tg(clean_types)

/datum/reagent/space_cleaner/on_mob_life(mob/living/carbon/affected_mob)
	var/update_flags = STATUS_UPDATE_NONE
	if(affected_mob.adjustToxLoss(0.5 * REM, updating_health = FALSE))
		. = STATUS_UPDATE_ALL

	if(HAS_TRAIT(affected_mob, TRAIT_TOXINLOVER) || prob(5))
		for(var/obj/item/organ/organ as anything in affected_mob.internal_organs)
			if(organ.parent_organ_zone == BODY_ZONE_CHEST || organ.parent_organ_zone == BODY_ZONE_PRECISE_MOUTH)
				organ.wash_tg(clean_types|CLEAN_RAD)
	return ..() | update_flags

/datum/reagent/blood
	data = list("donor"=null,"diseases"=null,"blood_DNA"=null,"blood_type"=null,"blood_species"=null,"blood_colour"=BLOOD_COLOR_RED,"resistances"=null,"trace_chem"=null,"mind"=null,"ckey"=null,"gender"=null,"real_name"=null,"cloneable"=null,"factions"=null, "dna" = null)
	name = "Кровь"
	id = "blood"
	reagent_state = LIQUID
	color = "#770000" // rgb: 40, 0, 0
	metabolization_rate = 12.5 * REAGENTS_METABOLISM //fast rate so it disappears fast.
	drink_icon = "glass_red"
	drink_name = "Стакан томатного сока"
	drink_desc = "Стоп, а это точно томатный сок?"
	taste_description = "крови"
	taste_mult = 1.3

/datum/reagent/blood/proc/get_antigens(blood_type)
	var/antigens = null

	if(findtext(blood_type, "AB"))
		antigens = (BLOOD_ANTIGEN_A | BLOOD_ANTIGEN_B)
	else if(findtext(blood_type, "A"))
		antigens = BLOOD_ANTIGEN_A
	else if(findtext(blood_type, "B"))
		antigens = BLOOD_ANTIGEN_B

	return antigens

/datum/reagent/blood/proc/mix_blood_type(list/mix_data)
	var/blood_type = null
	var/antigens = get_antigens(data["blood_type"])
	var/antigens2 = get_antigens(mix_data["blood_type"])
	var/rh = (findtext(data["blood_type"], "+") > 0)
	var/rh2 = (findtext(mix_data["blood_type"], "+") > 0)

	var/combined_antigens = antigens | antigens2
	var/combined_rh = rh || rh2

	if(!combined_antigens)
		blood_type = "O"
	else if(combined_antigens == (BLOOD_ANTIGEN_A | BLOOD_ANTIGEN_B))
		blood_type = "AB"
	else if(combined_antigens & BLOOD_ANTIGEN_A)
		blood_type = "A"
	else if(combined_antigens & BLOOD_ANTIGEN_B)
		blood_type = "B"

	blood_type += combined_rh ? "+" : "-"
	return blood_type

/datum/reagent/blood/proc/merge_type_and_species(list/mix_data)
	if(!data || !mix_data)
		return FALSE

	if(data["blood_type"] != mix_data["blood_type"])
		data["blood_type"] = mix_blood_type(mix_data)

	if(data["blood_species"] != mix_data["blood_species"])
		data["blood_species"] = "Unsorted"

/datum/reagent/blood/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(data && data["diseases"])
		for(var/datum/disease/virus/V in data["diseases"])
			if(method == REAGENT_TOUCH)
				V.Contract(M, act_type = BLOOD, need_protection_check = TRUE, act_type = CONTACT)
			else
				V.Contract(M, act_type = BLOOD, need_protection_check = FALSE)

	if(method == REAGENT_INGEST && iscarbon(M))
		var/mob/living/carbon/C = M
		if(C.get_blood_type() == /datum/reagent/blood)
			if(!data || !(data["blood_type"] in get_safe_blood(C.dna.blood_type)) || !(data["blood_species"] == C.dna.species.blood_species))
				C.reagents.add_reagent(/datum/reagent/toxin, volume * 0.5)
			else
				C.receive_blood_volume(volume, data["dilution_fraction"])

/datum/reagent/blood/on_new(list/data)
	if(istype(data))
		SetViruses(src, data)

/datum/reagent/blood/on_merge(list/mix_data, amount)
	if(data && volume > 0 && (data["dilution_fraction"] || mix_data?["dilution_fraction"]))
		data = data.Copy()
		data["dilution_fraction"] = ((volume - amount) * data["dilution_fraction"] + amount * mix_data?["dilution_fraction"]) / volume
	merge_diseases_data(mix_data)

	if(!data || !mix_data)
		return TRUE

	merge_type_and_species(mix_data)

	data["cloneable"] = 0 //On mix, consider the genetic sampling unviable for pod cloning, or else we won't know who's even getting cloned, etc
	if(mix_data["blood_color"])
		color = mix_data["blood_color"]

	return TRUE

/datum/reagent/blood/on_update(atom/A)
	if(data["blood_color"])
		color = data["blood_color"]
	return ..()

/datum/reagent/blood/reaction_turf(turf/simulated/T, volume)//splash the blood all over the place
	if(!istype(T))
		return
	if(volume < 3)
		return
	var/donor = data["donor"]
	if(isweakref(donor))
		var/datum/weakref/donor_ref = donor
		donor = donor_ref.resolve()
	if(!donor || ishuman(donor))
		var/obj/effect/decal/cleanable/blood/blood_prop = locate() in T //find some blood here
		if(!blood_prop) //first blood!
			blood_prop = new(T)
			blood_prop.blood_DNA[data["blood_DNA"]] = data["blood_type"]

	else if(isalien(donor))
		var/obj/effect/decal/cleanable/blood/xeno/blood_prop = locate() in T
		if(!blood_prop)
			blood_prop = new(T)
			blood_prop.blood_DNA["UNKNOWN DNA STRUCTURE"] = "X*"

/datum/reagent/blood/synthetic
	id = "sblood"

/datum/reagent/blood/synthetic/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(data && data["diseases"])
		for(var/datum/disease/virus/V in data["diseases"])
			if(method == REAGENT_TOUCH)
				V.Contract(M, need_protection_check = TRUE, act_type = CONTACT)
			else
				V.Contract(M, need_protection_check = FALSE)

/datum/reagent/blood/synthetic/vox
	name = "Синтетическая кровь (Азот)"
	id = "sbloodvox"
	data = list("donor"=null,"diseases"=null,"blood_DNA"=null,"blood_type"=null,"blood_species"=null,"blood_colour"="#6093dc","resistances"=null,"trace_chem"=null,"mind"=null,"ckey"=null,"gender"=null,"real_name"=null,"cloneable"=null,"factions"=null, "dna" = null)
	color = "#6093dc"

/datum/reagent/blood/synthetic/vox/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	..()

	if(method == REAGENT_INGEST && iscarbon(M))
		var/mob/living/carbon/C = M
		if(C.get_blood_type() == /datum/reagent/blood)
			if(!data || !(C.dna.species.blood_species == "Vox"))
				C.reagents.add_reagent(/datum/reagent/toxin, volume * 0.5)
				if(C.stat != DEAD)
					C.adjustOxyLoss(4)
			else
				C.blood_volume = min(C.blood_volume + round(volume, 0.1), BLOOD_VOLUME_NORMAL)

/datum/reagent/blood/synthetic/oxy
	name = "Синтетическая кровь (Кислород)"
	id = "sbloodoxy"
	data = list("donor"=null,"diseases"=null,"blood_DNA"=null,"blood_type"=null,"blood_species"=null,"blood_colour"="#e8479d","resistances"=null,"trace_chem"=null,"mind"=null,"ckey"=null,"gender"=null,"real_name"=null,"cloneable"=null,"factions"=null, "dna" = null)
	color = "#e8479d"

/datum/reagent/blood/synthetic/oxy/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	..()

	if(method == REAGENT_INGEST && iscarbon(M))
		var/mob/living/carbon/C = M
		if(C.get_blood_type() == /datum/reagent/blood)
			if(!data || C.dna.species.blood_species == "Vox")
				C.reagents.add_reagent(/datum/reagent/toxin, volume * 0.5)
				if(C.stat != DEAD)
					C.adjustOxyLoss(4)
			else
				C.blood_volume = min(C.blood_volume + round(volume, 0.1), BLOOD_VOLUME_NORMAL)

/datum/reagent/vaccine
	//data must contain virus type
	name = "Вакцина"
	id = "vaccine"
	color = "#C81040" // rgb: 200, 16, 64
	taste_description = "антител"

/datum/reagent/vaccine/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(islist(data) && (method == REAGENT_INGEST))
		for(var/thing in M.diseases)
			var/datum/disease/D = thing
			if(D.GetDiseaseID() in data)
				D.cure()
		LAZYOR(M.resistances, data)

/datum/reagent/vaccine/on_merge(list/data)
	if(istype(data))
		data |= data.Copy()

/datum/reagent/fishwater
	name = "Аквариумная вода"
	id = "fishwater"
	description = "Вонючая вода из аквариума. Мерзость!"
	reagent_state = LIQUID
	color = "#757547"
	taste_description = "блевотины"

/datum/reagent/fishwater/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(method == REAGENT_INGEST)
		to_chat(M, "Для чего вы это выпили?")

/datum/reagent/fishwater/on_mob_life(mob/living/M)
	if(prob(30))		// Nasty, you drank this stuff? 30% chance of the fakevomit (non-stunning version)
		if(prob(50))	// 50/50 chance of green vomit vs normal vomit
			M.fakevomit(1)
		else
			M.fakevomit(0)
	return ..()

/datum/reagent/fishwater/toiletwater
	name = "Вода из унитаза"
	id = "toiletwater"
	description = "Грязная вода, которую взяли из унитаза. Абсолютно отвратительно."
	taste_description = "жидкого дерьма"

/datum/reagent/fishwater/toiletwater/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume) //For shennanigans
	return

/datum/reagent/holywater
	name = "Вода"
	id = "holywater"
	description = "Повсеместно распространённое химическое вещество, состоящее из водорода и кислорода."
	reagent_state = LIQUID
	color = "#0064C8" // rgb: 0, 100, 200
	process_flags = ORGANIC | SYNTHETIC
	drink_icon = "glass_clear"
	drink_name = "Стакан воды"
	drink_desc = "Обычный стакан обычной воды."
	taste_description = "воды"
	devil_regen_ignored = TRUE

/datum/reagent/holywater/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustJitter(-10 SECONDS)
	if(current_cycle >= 30)		// 12 units, 60 seconds @ metabolism 0.4 units & tick rate 2.0 sec
		M.AdjustStuttering(8 SECONDS, bound_lower = 0, bound_upper = 40 SECONDS)
		M.Dizzy(10 SECONDS)
		if(isclocker(M) && prob(5))
			M.AdjustClockSlur(10 SECONDS)
			M.say(pick("Виа Ра'вар!", "П'рес Ни", "Ню'нс те Рен", "Эт Деф'Фре", "РЕЛО'ЙЕ АР СЕЙЖ", "Рик'гуай'ни", "Уй'а Рад кос", "Уо Ром'тис!", "Руп'ру ге"))
		if(iscultist(M))
			for(var/datum/action/innate/cult/blood_magic/BM in M.actions)
				for(var/datum/action/innate/cult/blood_spell/BS in BM.spells)
					to_chat(M, span_cultlarge("Ваша кровавая магия ослабевает из-за святой воды в вашем организме!"))
					qdel(BS)
			if(prob(5))
				M.AdjustCultSlur(10 SECONDS)//5 seems like a good number...
				M.say(pick("Ав'те Нар'си","Па'лид Морс","ИНО ИНО ОРА АНА","САТ АНА!","Дайм'ниодиес Арс'иай Ле'ионес","Игкау'хом'нау ен Кеосу","Хо Дьяк'нос ту Ап'айрон","Ар'ж На'си","Диабо ас Во'исцум","Си гн'ам Ко'ну"))
		else if(HAS_TRAIT(M, TRAIT_EVIL) && prob(25)) //Congratulations, your committment to evil has now made holy water a deadly poison to you!
			M.emote("scream")
			update_flags |= M.adjustFireLoss(1.5, updating_health = FALSE)

	if(current_cycle >= 75 && prob(33))	// 30 units, 150 seconds
		M.AdjustConfused(6 SECONDS)
		if(isvampirethrall(M))
			M.mind.remove_antag_datum(/datum/antagonist/mindslave/thrall)
			holder.remove_reagent(type, volume)
			M.visible_message(span_biggerdanger("[M] отшатыва[PLUR_ET_YUT(M)]ся, [GEND_HIS_HER(M)] кожа окрашивается в яркий цвет, [GEND_HE_SHE(M)] вновь обрета[PLUR_ET_YUT(M)] чувство контроля над собой!"))
			M.SetJitter(0)
			M.SetStuttering(0)
			M.SetConfused(0)
			return

		if(iscultist(M))
			SSticker.mode.remove_cultist(M.mind)
			holder.remove_reagent(type, volume)	// maybe this is a little too perfect and a max() cap on the statuses would be better??
			M.SetJitter(0)
			M.SetStuttering(0)
			M.SetConfused(0)
			if(ishuman(M)) // Unequip all cult clothing
				var/mob/living/carbon/human/H = M
				for(var/I in H.contents - (H.bodyparts | H.internal_organs)) // Satanic liver NYI
					if(is_type_in_list(I, CULT_CLOTHING))
						H.drop_item_ground(I)
			return
		else if(HAS_TRAIT(M, TRAIT_EVIL)) //At this much holy water, you're probably going to fucking melt. good luck
			update_flags |= M.adjustFireLoss(5, updating_health = FALSE)

		if(isclocker(M))
			SSticker.mode.remove_clocker(M.mind)
			holder.remove_reagent(type, volume)
			M.SetJitter(0)
			M.SetStuttering(0)
			M.SetConfused(0)
			if(ishuman(M)) // Unequip all cult clothing
				var/mob/living/carbon/human/H = M
				for(var/I in H.contents - (H.bodyparts | H.internal_organs))
					if(is_type_in_list(I, CLOCK_CLOTHING))
						H.drop_item_ground(I)

	var/datum/antagonist/vampire/vamp = M.mind?.has_antag_datum(/datum/antagonist/vampire)
	if(ishuman(M) && vamp && !vamp.get_ability(/datum/vampire_passive/full) && prob(80))
		var/mob/living/carbon/V = M
		if(vamp.bloodusable)
			M.Stuttering(2 SECONDS)
			M.Jitter(60 SECONDS)
			update_flags |= M.adjustStaminaLoss(5, FALSE)
			if(prob(20))
				M.emote("scream")
			vamp.base_nullification()
			vamp.bloodusable = max(vamp.bloodusable - 3,0)
			var/vomit_stun = 8 SECONDS
			if(vamp.bloodusable)
				V.vomit(lost_nutrition = 0, vomit_flags = VOMIT_CATEGORY_BLOOD, stun_base_time = vomit_stun)
				if(!vomit_stun)
					V.adjustBruteLoss(3)
			else
				holder.remove_reagent(type, volume)
				V.vomit(lost_nutrition = 0, stun_base_time = vomit_stun)
				return
		else
			if(!vamp.bloodtotal)
				return ..() | update_flags
			switch(current_cycle)
				if(1 to 4)
					to_chat(M, span_warning("Вы чувствуете, как что-то начинает бурлить в ваших жилах!"))
					vamp.base_nullification()
				if(5 to 12)
					to_chat(M, span_danger("Вы чувствуете сильное жжение внутри!"))
					update_flags |= M.adjustFireLoss(1, FALSE)
					M.Stuttering(2 SECONDS)
					M.Jitter(40 SECONDS)
					if(prob(20))
						M.emote("scream")
					vamp.base_nullification()
				if(13 to INFINITY)
					M.visible_message(span_danger("[M] внезапно вспыхива[PLUR_ET_YUT(M)]!"),
									span_danger("Внезапно святая вода внутри вас начинает гореть!"))
					M.fire_stacks = min(5, M.fire_stacks + 3)
					M.IgniteMob()
					update_flags |= M.adjustFireLoss(3, FALSE)
					M.Stuttering(2 SECONDS)
					M.Jitter(60 SECONDS)
					if(prob(40))
						M.emote("scream")
					vamp.base_nullification()

	return ..() | update_flags

/datum/reagent/holywater/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	// Vampires have their powers weakened by holy water applied to the skin.
	if(!ishuman(M) || !M.mind)
		return

	var/mob/living/carbon/human/target = M

	var/datum/antagonist/vampire/vamp = target.mind.has_antag_datum(/datum/antagonist/vampire)
	if(vamp && !vamp.get_ability(/datum/vampire_passive/full))

		if(method == REAGENT_TOUCH)
			if(target.wear_mask)
				to_chat(target, span_warning("Ваша маска защищает вас от святой воды!"))
				return
			else if(target.head)
				to_chat(target, span_warning("Ваш шлем защищает вас от святой воды!"))
				return
			else
				to_chat(target, span_warning("Вы чувствуете, как ваши силы ослабевают из-за внезапного святого присутствия рядом!"))
				vamp.adjust_nullification(5, 2)

/datum/reagent/holywater/reaction_turf(turf/simulated/T, volume)
	if(!istype(T))
		return
	if(volume>=10)
		for(var/obj/effect/rune/R in T)
			qdel(R)
	T.Bless()

/datum/reagent/fuel/unholywater		//if you somehow managed to extract this from someone, dont splash it on yourself and have a smoke
	name = "Нечестивая вода"
	id = "unholywater"
	description = "Что-то, что не должно существовать в этой реальности."
	metabolization_rate = 2.5 * REAGENTS_METABOLISM
	taste_description = "серы"

/datum/reagent/fuel/unholywater/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(iscultist(M))
		M.AdjustDrowsy(-10 SECONDS)
		M.AdjustParalysis(-2 SECONDS)
		M.AdjustStunned(-4 SECONDS)
		M.AdjustWeakened(-4 SECONDS)
		M.AdjustKnockdown(-4 SECONDS)
		update_flags |= M.adjustToxLoss(-2, FALSE)
		update_flags |= M.adjustFireLoss(-2, FALSE)
		update_flags |= M.adjustOxyLoss(-2, FALSE)
		update_flags |= M.adjustBruteLoss(-2, FALSE)
	else
		update_flags |= M.adjustBrainLoss(3, FALSE)
		update_flags |= M.adjustToxLoss(1, FALSE)
		update_flags |= M.adjustFireLoss(2, FALSE)
		update_flags |= M.adjustOxyLoss(2, FALSE)
		update_flags |= M.adjustBruteLoss(2, FALSE)
		M.AdjustCultSlur(20 SECONDS) //CUASE WHY THE HELL NOT
	return ..() | update_flags

/datum/reagent/hellwater
	name = "Адская вода"
	id = "hell_water"
	description = "ЖЖЁТСЯ, КАК ЖЖЁТСЯ!"
	process_flags = ORGANIC | SYNTHETIC		//Admin-bus has no brakes! KILL THEM ALL.
	metabolization_rate = 2.5 * REAGENTS_METABOLISM
	can_synth = FALSE
	taste_description = "ожогов"

/datum/reagent/hellwater/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.fire_stacks = min(5, M.fire_stacks + 3)
	M.IgniteMob()			//Only problem with igniting people is currently the commonly availible fire suits make you immune to being on fire
	update_flags |= M.adjustToxLoss(1, FALSE)
	update_flags |= M.adjustFireLoss(1, FALSE)		//Hence the other damages... ain't I a bastard?
	update_flags |= M.adjustBrainLoss(5, FALSE)
	return ..() | update_flags

/datum/reagent/liquidgibs
	name = "Жидкие ошмётки"
	id = "liquidgibs"
	color = "#FF9966"
	description = "Вы даже думать не хотите, что это такое."
	reagent_state = LIQUID
	taste_description = "мяса"

/datum/reagent/liquidgibs/reaction_turf(turf/T, volume) //yes i took it from synthflesh...
	if(volume >= 5 && !isspaceturf(T))
		new /obj/effect/decal/cleanable/blood/gibs/cleangibs(T)
		playsound(T, 'sound/effects/splat.ogg', 50, TRUE, -3)

/datum/reagent/lye
	name = "Щёлочь"
	id = "lye"
	description = "Также известна как гидроксид натрия."
	reagent_state = LIQUID
	color = "#FFFFD6" // very very light yellow
	taste_description = "едкой кислоты"//don't drink lye, kids

/datum/reagent/drying_agent
	name = "Сушильный агент"
	id = "drying_agent"
	description = "Используется для осушения различных поверхностей."
	reagent_state = LIQUID
	color = "#A70FFF"
	taste_description = "сухости"

/datum/reagent/drying_agent/reaction_turf(turf/simulated/T, volume)
	if(istype(T))
		T.MakeDry(TURF_WET_WATER)

/datum/reagent/drying_agent/reaction_obj(obj/O, volume)
	if(istype(O, /obj/item/clothing/shoes/galoshes))
		var/t_loc = get_turf(O)
		qdel(O)
		new /obj/item/clothing/shoes/galoshes/dry(t_loc)

/datum/reagent/status_effect
	id = "status_effect"
	metabolization_rate = REAGENTS_METABOLISM / 4
	/// Type of status effect that applys on reagent add, and deleats on reagent deleat.
	var/status_effect_type

/datum/reagent/status_effect/on_mob_add(mob/living/user)
	. = ..()
	user.apply_status_effect(status_effect_type)

/datum/reagent/status_effect/on_mob_delete(mob/living/user)
	. = ..()
	user.remove_status_effect(status_effect_type)

/datum/reagent/status_effect/creatine
	name = "Креатин"
	id = "creatine"
	description = "Вещество участвующее в энергетическом обмене в мышечных и нервных клетках."
	color = "#dcbf00"
	taste_description = "соды"
	status_effect_type = /datum/status_effect/sport_reagents/creatine

/datum/reagent/status_effect/creatine/liquid
	name = "Разбавленный креатин"
	id = "creatine_liquid"
	description = "Смесь воды и креатина."
	reagent_state = LIQUID
	status_effect_type = /datum/status_effect/sport_reagents/creatine/liquid

/datum/reagent/status_effect/guarana
	name = "Экстракт гуараны"
	id = "guarana"
	description = "Вещество временно стимулирующее мышечную активность."
	color = "#dc3b00"
	taste_description = "горечи"
	status_effect_type = /datum/status_effect/sport_reagents/guarana

/datum/reagent/status_effect/steroids
	name = "Стероиды"
	id = "steroids"
	description = "Используется для ускоренного развития мышц. \
					Не рекомендуется употреблять обладающим хвостом, беременным, перенесшим тяжелую травму, переболевшим ветрянкой, состоящим из слизи и бесхвостым."
	reagent_state = LIQUID
	color = "#c2ff34"
	taste_description = "силы"
	status_effect_type = /datum/status_effect/sport_reagents/steroids

/datum/reagent/status_effect/steroids/on_mob_life(mob/living/target)
	. = ..()
	if(!ishuman(target))
		return

	if(!(target.dna.species.bodyflags & HAS_HAIR))
		return

	if(!prob(3))
		return

	var/mob/living/carbon/human/human = target
	var/obj/item/organ/external/head/head_organ = human.get_organ(BODY_ZONE_HEAD)
	if(!head_organ)
		return

	if(head_organ.f_style != "Shaved" || head_organ.h_style != "Bald")
		target.visible_message(span_warning("Волосы [target] внезапно осыпаются!"), \
								span_userdanger("Ваши волосы внезапно осыпаются!"))

	head_organ.f_style = "Shaved"
	head_organ.h_style = "Bald"
	human.update_hair()
	human.update_fhair()
	ADD_TRAIT(human, TRAIT_BALD, id)

#undef BLOOD_ANTIGEN_A
#undef BLOOD_ANTIGEN_B

