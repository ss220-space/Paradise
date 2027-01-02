/datum/reagent/phlogiston
	name = "Флогистон"
	id = "phlogiston"
	description = "Похоже, это жидкий огонь."
	color = "#FFAF00"
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "огня"
	var/temp_fire = 4000
	var/temp_deviance = 1000
	var/size_divisor = 40
	var/mob_burning =  6.6 // 33

/datum/reagent/phlogiston/reaction_turf(turf/T, volume)
	if(holder.chem_temp <= T0C - 50)
		return
	var/radius = min(max(0, volume / size_divisor), 8)
	fire_flash_log(holder, id)
	fireflash_sm(T, radius, rand(temp_fire - temp_deviance, temp_fire + temp_deviance), 500)

/datum/reagent/phlogiston/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	if(holder.chem_temp <= T0C - 50)
		return
	M.adjust_fire_stacks(mob_burning)
	M.IgniteMob()
	if(method == REAGENT_INGEST)
		M.adjustFireLoss(min(max(10, volume * 2), 45))
		to_chat(M, span_warning("Жжётся!"))
		M.emote("scream")

/datum/reagent/phlogiston/on_mob_life(mob/living/M)
	if(holder.chem_temp <= T0C - 50)
		return
	M.adjust_fire_stacks(0.4)
	M.IgniteMob()
	return ..()

/datum/reagent/phlogiston/on_spark_act(power_charge, spark_flags)
	if((spark_flags & SPARK_ACT_ENCLOSED) && !ismob(holder.my_atom))
		if(!isobj(holder.my_atom))
			return NONE
		var/obj/target_obj = holder.my_atom
		// Spicy!
		target_obj.take_damage(volume / 3, BURN, FIRE, FALSE)
		return SPARK_ACT_NON_DESTRUCTIVE | SPARK_ACT_KEEP_REAGENT

	var/turf/our_turf = get_turf(holder.my_atom)
	our_turf?.hotspot_expose(holder.chem_temp * 50, volume)
	return SPARK_ACT_NON_DESTRUCTIVE

/datum/reagent/phlogiston/firedust
	name = "Флогистоновая пыль"
	id = "phlogiston_dust"
	description = "А это — твёрдый огонь. Как бы то ни было, это работает."
	temp_fire = 1500
	temp_deviance = 500
	size_divisor = 80
	mob_burning = 3 // 15

/datum/reagent/napalm
	name = "Напалм"
	id = "napalm"
	description = "Легковоспламеняющееся желеобразное топливо."
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "горения"
	color = "#ffb300"
	chemfiresupp = TRUE
	chemfirescpec = TRUE
	burncolor = "#d05006"
	burn_sprite = "red"
	properties = list(PROPERTY_OXIDIZING = 6, PROPERTY_FUELING = 7, PROPERTY_FLOWING = 1)

/datum/reagent/napalm/reaction_temperature(exposed_temperature, exposed_volume)
	if(exposed_temperature > T0C + 100)
		var/radius = min(max(0, volume * 0.15), 8)
		var/turf/T = get_turf(holder.my_atom)
		fire_flash_log(holder, id)
		if(holder)
			holder.del_reagent(type)
		fireflash_sm(T, radius, rand(3000, 6000), 500)

/datum/reagent/napalm/reaction_turf(turf/T, volume)
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(volume)
	T.reagents.add_reagent(/datum/reagent/napalm, volume)

/datum/reagent/napalm/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH)
		if(M.on_fire)
			M.adjust_fire_stacks(14)
			M.emote("scream")

/datum/reagent/napalm/on_mob_life(mob/living/M)
	if(M.on_fire)
		M.adjust_fire_stacks(2)
	return ..()

/datum/reagent/napalm/on_spark_act(power_charge, spark_flags)
	if((spark_flags & SPARK_ACT_ENCLOSED) && !ismob(holder.my_atom))
		if(!isobj(holder.my_atom))
			return NONE
		var/obj/target_obj = holder.my_atom
		// Spicy!
		target_obj.take_damage(volume / 5, BURN, FIRE, FALSE)
		return SPARK_ACT_NON_DESTRUCTIVE | SPARK_ACT_KEEP_REAGENT

	var/turf/our_turf = get_turf(holder.my_atom)
	our_turf?.hotspot_expose(round(holder.chem_temp * 30 * (1 + sqrt(power_charge / STANDARD_CELL_CHARGE)), 1), volume)
	return SPARK_ACT_NON_DESTRUCTIVE

/datum/reagent/fuel
	name = "Сварочное топливо"
	id = "fuel"
	description = "Легковоспламеняющаяся смесь основных углеводородов, в основном ацетилена. Используется как для сварки, так и для органической химии, может быть переработано в более тяжёлое масло."
	color = "#060606"
	drink_icon = "dr_gibb_glass"
	drink_name = "стакан сварочного топлива"
	drink_desc = "Если вы не являетесь промышленным инструментом, это, вероятно, небезопасно для употребления. Хотя ассистенты любят такое пить."
	taste_description = "mistakes"
	process_flags = ORGANIC | SYNTHETIC
	chemfiresupp = TRUE
	intensityfire = BURN_LEVEL_TIER_1
	durationfire = BURN_TIME_TIER_1
	rangefire = 4
	burncolor = "#660000"
	properties = list(PROPERTY_FUELING = 5, PROPERTY_OXIDIZING = 3)
	var/max_radius = 7
	var/min_radius = 0
	var/volume_radius_modifier = -0.15
	var/volume_radius_multiplier = 0.09
	var/explosion_threshold = 100
	var/min_explosion_radius = 0
	var/max_explosion_radius = 4
	var/volume_explosion_radius_multiplier = 0.005
	var/volume_explosion_radius_modifier = 0
	var/combustion_temp = T0C + 200

/datum/reagent/proc/toxic_fuel_proof_species(mob/living/carbon/human/H)
	if(!istype(H))
		return FALSE // skip check

	if(HAS_TRAIT(H, TRAIT_TOXIC_FUEL_PROTECTED))
		return TRUE

	return FALSE

/datum/reagent/fuel/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(!toxic_fuel_proof_species(M))
		update_flags |= M.adjustToxLoss(1, FALSE)
	if(M.on_fire)
		M.adjust_fire_stacks(0.4)
	return ..() | update_flags

/datum/reagent/fuel/reaction_temperature(exposed_temperature, exposed_volume)
	if(exposed_temperature > combustion_temp)
		if(volume < 1)
			if(holder)
				holder.del_reagent(type)
			return

		var/will_explode = volume >= explosion_threshold
		if(will_explode && holder.my_atom)
			// Log beforehand
			holder.my_atom.visible_message(span_danger("[capitalize(holder.my_atom.declent_ru(NOMINATIVE))] взрывается!"))
			message_admins("Fuel explosion ([holder.my_atom], reagent type: [id]) at [COORD(holder.my_atom.loc)]. Last touched by: [holder.my_atom.fingerprintslast ? "[holder.my_atom.fingerprintslast]" : "*null*"].")
			add_game_logs("Fuel explosion ([holder.my_atom], reagent type: [id]) at [COORD(holder.my_atom.loc)]. Last touched by: [holder.my_atom.fingerprintslast ? "[holder.my_atom.fingerprintslast]" : "*null*"].")
			holder.my_atom.investigate_log("A fuel explosion, last touched by [holder.my_atom.fingerprintslast ? "[holder.my_atom.fingerprintslast]" : "*null*"], triggered at [COORD(holder.my_atom.loc)].", INVESTIGATE_BOMB)

		var/turf/T = get_turf(holder.my_atom)
		if(holder) // Delete the fuel from the holder before we trigger the fireball
			holder.del_reagent(type)

		var/radius = min(max(min_radius, volume * volume_radius_multiplier + volume_radius_modifier), max_radius)
		fireflash_sm(T, radius, 2200 + radius * 250, radius * 50)
		if(will_explode)
			var/boomrange = min(max(min_explosion_radius, round(volume * volume_explosion_radius_multiplier + volume_explosion_radius_modifier)), max_explosion_radius)
			explosion(T, devastation_range = -1, heavy_impact_range = -1, light_impact_range = boomrange, flash_range = 1, cause = "Fuel Reaction Temp.")

/datum/reagent/fuel/reaction_turf(turf/T, volume) //Don't spill the fuel, or you'll regret it
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(50)
	T.reagents.add_reagent(/datum/reagent/fuel, volume)

/datum/reagent/fuel/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)//Splashing people with welding fuel to make them easy to ignite!
	if(method == REAGENT_TOUCH)
		if(M.on_fire)
			M.adjust_fire_stacks(6)

/datum/reagent/fuel/on_spark_act(power_charge, spark_flags)
	// Doesn't go boom in open air unless we pass a REALLY high current or if we're hot enough
	if(!(spark_flags & SPARK_ACT_ENCLOSED) && power_charge < STANDARD_BATTERY_VALUE && holder.chem_temp < 474)
		var/turf/our_turf = get_turf(holder.my_atom)
		our_turf?.hotspot_expose(holder.chem_temp * 10, volume)
		return NONE

	var/strengthdiv = 10
	if(spark_flags & SPARK_ACT_WEAKEN_COMMON)
		strengthdiv *= 3 // Noticeably weaker than waterpot, at least put some effort in, cmon

	reagent_explode(holder, volume, strengthdiv = strengthdiv, clear_holder_reagents = FALSE, flame_factor = 1)
	return SPARK_ACT_DESTRUCTIVE | SPARK_ACT_CLEAR_ALL

/datum/reagent/plasma
	name = "Плазма"
	id = "plasma"
	description = "Жидкая форма необычного внеземного соединения."
	color = "#7A2B94"
	taste_description = "пропадающих зря корпоративных активов"
	taste_mult = 1.5

/datum/reagent/plasma/reaction_temperature(exposed_temperature, exposed_volume)
	if(exposed_temperature >= T0C + 100)
		var/turf/T = get_turf(holder.my_atom)
		fire_flash_log(holder, id)
		if(holder)
			holder.del_reagent(type) // Remove first. Else fireflash triggers a reaction again
		fireflash(T, min(max(0, volume / 10), 8))

/datum/reagent/plasma/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(0.5, FALSE)
	if(holder.has_reagent(/datum/reagent/medicine/epinephrine))
		holder.remove_reagent(/datum/reagent/medicine/epinephrine, 2)
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		C.adjust_alien_plasma(10)
	return ..() | update_flags

/datum/reagent/plasma/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)//Splashing people with plasma is stronger than fuel!
	if(method == REAGENT_TOUCH)
		if(M.on_fire)
			M.adjust_fire_stacks(6)

/datum/reagent/plasma/reaction_turf(turf/simulated/T, volume)
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(volume)
	T.reagents.add_reagent(/datum/reagent/plasma, volume)

#define LIQUID_PLASMA_BP (50 + T0C)
#define LIQUID_PLASMA_CHARGE_COEFF 2.7
#define LIQUID_PLASMA_VOLUME_POWER_CAP 7

/datum/reagent/plasma/on_spark_act(power_charge, spark_flags)
	// Tape up your plasma IEDs
	if((spark_flags & SPARK_ACT_WEAKEN_COMMON) && !(spark_flags & SPARK_ACT_ENCLOSED))
		if(holder.chem_temp < LIQUID_PLASMA_BP)
			return NONE
		var/turf/simulated/holder_turf = get_turf(holder.my_atom)
		if(istype(holder_turf))
			holder_turf.atmos_spawn_air(ATMOS_GAS_SPAWN(GAS_PLASMA, volume, holder.chem_temp))
		return SPARK_ACT_NON_DESTRUCTIVE

	// If we have any stabilizing agent in the mix, we need 0.2% of a standard cell value per mol of agent to be spent at once to blow
	// This should allow for some more creative traps to be made with plasma
	var/agent_volume = holder.get_reagent_amount(/datum/reagent/stabilizing_agent)
	if(agent_volume && power_charge < agent_volume * 0.002 * STANDARD_CELL_CHARGE)
		return NONE

	// Plasma explosions become stronger with higher current, and don't care about if they're enclosed or not
	var/power_modifier = max(0, round(sqrt(power_charge / STANDARD_CELL_CHARGE) * LIQUID_PLASMA_CHARGE_COEFF, 1) - 1)
	var/strengthdiv = 5
	if(spark_flags & SPARK_ACT_WEAKEN_COMMON)
		strengthdiv *= 3 // Stronger than waterpot, weaker than methbombs
	var/current_limit = round(volume / LIQUID_PLASMA_VOLUME_POWER_CAP, 1)
	// High current can only get you so far before you get a sharp dropoff
	if(power_modifier > current_limit)
		power_modifier = round(current_limit + log(power_modifier - current_limit + 1), 1)
	reagent_explode(holder, volume, modifier = power_modifier, strengthdiv = strengthdiv, clear_holder_reagents = FALSE, flame_factor = 1)
	return SPARK_ACT_DESTRUCTIVE | SPARK_ACT_CLEAR_ALL

#undef LIQUID_PLASMA_BP
#undef LIQUID_PLASMA_CHARGE_COEFF
#undef LIQUID_PLASMA_VOLUME_POWER_CAP

/datum/reagent/thermite
	name = "Термит"
	id = "thermite"
	description = "Термит вызывает алюминотермическую реакцию, известную как термитная реакция. Может использоваться для плавления замков. Или стен."
	color = "#673910" // rgb: 103, 57, 16
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "ржавчины"
	chemfiresupp = TRUE
	burncolor = "#ffb300"
	properties = list(PROPERTY_FUELING = 7, PROPERTY_OXIDIZING = 5)

/datum/reagent/thermite/reaction_mob(mob/living/M, method= REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH)
		if(M.on_fire)
			M.adjust_fire_stacks(20)

/datum/reagent/thermite/reaction_temperature(exposed_temperature, exposed_volume)
	var/turf/simulated/S = holder.my_atom
	if(!istype(S))
		return

	if(exposed_temperature >= T0C + 100)
		var/datum/reagents/Holder = holder
		var/Volume = volume
		fire_flash_log(holder, id)
		Holder.del_reagent(type)
		fireflash_sm(S, 0, rand(20000, 25000) + Volume * 2500, 0, 0, 1)

/datum/reagent/thermite/reaction_turf(turf/simulated/S, volume)
	if(istype(S))
		if(!S.reagents)
			S.create_reagents(volume)
		S.reagents.add_reagent(/datum/reagent/thermite, volume)
		S.melting_olay = mutable_appearance('icons/effects/effects.dmi', icon_state = "thermite")
		S.add_overlay(S.melting_olay)
		if(S.active_hotspot)
			S.reagents.temperature_reagents(S.active_hotspot.temperature, 10, 300)

/datum/reagent/glycerol
	name = "Глицерин"
	id = "glycerol"
	description = "Глицерин — это простое полиольное соединение. Глицерин обладает сладким вкусом и низкой токсичностью."
	color = "#808080" // rgb: 128, 128, 128
	taste_description = "сладости"

/datum/reagent/stabilizing_agent
	name = "Стабилизирующий агент"
	id = "stabilizing_agent"
	description = "Химикат, который стабилизирует обычно летучие соединения, не позволяя им немедленно вступать в реакцию."
	color = "#FFFF00"
	taste_description = "стабильности"

/datum/reagent/clf3
	name = "Трифторид хлора"
	id = "clf3"
	description = "Крайне летучее вещество, обращаться с ним следует с особой осторожностью."
	color = "#FF0000"
	metabolization_rate = 10 * REAGENTS_METABOLISM
	process_flags = ORGANIC | SYNTHETIC
	taste_mult = 0
	chemfiresupp = TRUE
	burncolor = "#ff9300"
	properties = list(PROPERTY_OXIDIZING = 9)

/datum/reagent/clf3/on_mob_life(mob/living/M)
	if(M.on_fire)
		M.adjust_fire_stacks(1)
	return ..()

/datum/reagent/clf3/reaction_turf(turf/T, volume)
	if(volume < 3)
		return
	var/radius = min((volume - 3) * 0.15, 3)
	fire_flash_log(holder, id)
	fireflash_sm(T, radius, 4500 + volume * 500, 350)

/datum/reagent/clf3/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH || method == REAGENT_INGEST)
		M.adjust_fire_stacks(10)
		M.IgniteMob()
	if(method == REAGENT_INGEST)
		M.adjustFireLoss(min(max(15, volume * 2.5), 90))
		to_chat(M, span_warning("Жжётся!"))
		M.emote("scream")

/datum/reagent/sorium
	name = "Сорий"
	id = "sorium"
	description = "Отправляет всё в полет от точки взрыва."
	color = "#FFA500"
	taste_description = "горького воздуха"

/datum/reagent/sorium/reaction_turf(turf/T, volume) // oh no
	if(volume < 1)
		return
	if(prob(75))
		return
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(50)
	T.reagents.add_reagent(/datum/reagent/sorium, 5)

/datum/reagent/sorium/on_spark_act(power_charge, spark_flags)
	goonchem_vortex(get_turf(holder.my_atom), FALSE, volume)
	return SPARK_ACT_NON_DESTRUCTIVE

/datum/reagent/liquid_dark_matter
	name = "Жидкая тёмная материя"
	id = "liquid_dark_matter"
	description = "Всасывает всё в точку взрыва."
	color = "#800080"
	taste_description = "горького вакуума"

/datum/reagent/liquid_dark_matter/reaction_turf(turf/T, volume) //Oh gosh, why
	if(volume < 4)
		return
	if(prob(75))
		return
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(50)
	T.reagents.add_reagent(/datum/reagent/liquid_dark_matter, 5)

/datum/reagent/liquid_dark_matter/on_spark_act(power_charge, spark_flags)
	goonchem_vortex(get_turf(holder.my_atom), TRUE, volume)
	return SPARK_ACT_NON_DESTRUCTIVE

/datum/reagent/blackpowder
	name = "Чёрный порох"
	id = "blackpowder"
	description = "Взрывается. Сильно взрывается."
	metabolization_rate = 0.125 * REAGENTS_METABOLISM
	penetrates_skin = TRUE
	taste_description = "взрывов"

/datum/reagent/blackpowder/reaction_turf(turf/T, volume) //oh shit
	if(volume >= 5 && !isspaceturf(T))
		if(!locate(/obj/effect/decal/cleanable/dirt/blackpowder) in T) //let's not have hundreds of decals of black powder on the same turf
			new /obj/effect/decal/cleanable/dirt/blackpowder(T)

/datum/reagent/blackpowder/on_spark_act(power_charge, spark_flags)
	// Gunpowder doesn't blow in presence of stabilizing agent but instead consumes it every time it'd get triggered
	var/agent_volume = holder.get_reagent_amount(/datum/reagent/stabilizing_agent)
	if(agent_volume)
		var/sapped_amt = 0.1 + round(power_charge / (0.1 * STANDARD_CELL_CHARGE), 0.01)
		holder.remove_reagent(/datum/reagent/stabilizing_agent, sapped_amt)
		if(agent_volume > sapped_amt)
			return NONE

	if(power_charge >= STANDARD_CELL_CHARGE || holder.chem_temp >= 474)
		reagent_explode(holder, volume, modifier = 5, strengthdiv = 10, clear_holder_reagents = FALSE, flame_factor = 1)
		return SPARK_ACT_DESTRUCTIVE | SPARK_ACT_CLEAR_ALL

	holder.my_atom?.visible_message(span_boldnotice("Вокруг чёрного пороха начинают лететь искры!"))
	if(!(spark_flags & SPARK_ACT_ENCLOSED))
		do_sparks(2, TRUE, get_turf(holder.my_atom))
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(reagent_explode), holder, volume, 5, 10), rand(5 SECONDS, 10 SECONDS))
	return SPARK_ACT_NON_DESTRUCTIVE // just wait a bit...

/datum/reagent/flash_powder
	name = "Порошок-вспышка"
	id = "flash_powder"
	description = "Создаёт очень яркую вспышку."
	color = "#FFFF00"
	penetrates_skin = TRUE
	taste_description = "соли"

/datum/reagent/flash_powder/reaction_turf(turf/simulated/T, volume)
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(volume)
	T.reagents.add_reagent(/datum/reagent/flash_powder, volume)

/datum/reagent/flash_powder/on_spark_act(power_charge, spark_flags)
	var/turf/location = get_turf(holder.my_atom)
	if(!(spark_flags & SPARK_ACT_ENCLOSED))
		do_sparks(2, TRUE, location)
	else if(!(holder.flags & TRANSPARENT) || (!isturf(holder.my_atom.loc) && !ismob(holder.my_atom.loc))) // nope
		return SPARK_ACT_NON_DESTRUCTIVE

	var/range = max(1, round(volume / 15, 1))
	holder.my_atom?.flash_lighting_fx(range = (range + 2))
	bang(location, holder.my_atom, range, flash = TRUE, bang = FALSE)
	return SPARK_ACT_NON_DESTRUCTIVE

/datum/reagent/smoke_powder
	name = "Дымный порошок"
	id = "smoke_powder"
	description = "Создаёт большое облако дыма, в котором могут находиться реагенты."
	color = "#808080"
	taste_description = "дыма"

/datum/reagent/smoke_powder/reaction_turf(turf/simulated/T, volume)
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(volume)
	T.reagents.add_reagent(/datum/reagent/smoke_powder, 10)

/datum/reagent/smoke_powder/on_spark_act(power_charge, spark_flags)
	// Can't really make a cloud of smoke if we're inside of an enclosed container
	// ...unless we're a mob, in which case this is pretty cursed
	if((spark_flags & SPARK_ACT_ENCLOSED) && !ismob(holder.my_atom))
		return NONE
	var/turf/location = get_turf(holder.my_atom)
	playsound(location, 'sound/effects/smoke.ogg', 50, TRUE, -3)
	if(iscarbon(holder.my_atom))
		var/mob/living/carbon/victim = holder.my_atom
		if(victim.stat != DEAD)
			victim.visible_message(span_warning("[victim] начина[PLUR_ET_YUT(victim)] сильно кашлять дымом!"))
		var/obj/item/organ/internal/lungs/lungs = victim.get_int_organ(/obj/item/organ/internal/lungs)
		lungs?.internal_receive_damage(volume / 15)
	var/datum/effect_system/fluid_spread/smoke/chem/smoke = new
	smoke.set_up(amount = round(volume / 1.5), carry = holder, location = location)
	smoke.start(TRUE)
	return SPARK_ACT_NON_DESTRUCTIVE | SPARK_ACT_CLEAR_ALL

/datum/reagent/sonic_powder
	name = "Звуковой порошок"
	id = "sonic_powder"
	description = "Производит оглушительный шум."
	color = "#0000FF"
	penetrates_skin = TRUE
	taste_description = "шума"

/datum/reagent/sonic_powder/reaction_turf(turf/simulated/T, volume)
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(volume)
	T.reagents.add_reagent(/datum/reagent/sonic_powder, volume)

/datum/reagent/sonic_powder/on_spark_act(power_charge, spark_flags)
	var/turf/location = get_turf(holder.my_atom)
	if(!location)
		return NONE
	var/range = max(1, round(volume / 15, 1))
	bang(location, holder.my_atom, range, flash = FALSE, bang = TRUE)
	return SPARK_ACT_NON_DESTRUCTIVE

/datum/reagent/cryostylane
	name = "Криостилан"
	id = "cryostylane"
	description = "Синтезируется с температурой в 20К. Пока в реакции с кислородом, медленно охлаждает все остальные вещества в теле существа до 0K."
	color = "#B2B2FF" // rgb: 139, 166, 233
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "леденящей язык горечи"

/datum/reagent/cryostylane/on_new(data)
	..()
	START_PROCESSING(SSprocessing, src)

/datum/reagent/cryostylane/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/datum/reagent/cryostylane/on_mob_life(mob/living/M) //TODO: code freezing into an ice cube
	if(M.reagents.has_reagent(/datum/reagent/oxygen))
		M.reagents.remove_reagent(/datum/reagent/oxygen, 1)
		M.adjust_bodytemperature(-30)
		if(ishuman(M))
			var/mob/living/carbon/human/humi = M
			humi.adjust_coretemperature(-30)
	return ..()

/datum/reagent/cryostylane/process()
	if(..())
		if(holder.has_reagent(/datum/reagent/oxygen))
			holder.remove_reagent(/datum/reagent/oxygen, 2)
			holder.remove_reagent(/datum/reagent/cryostylane, 2)
			holder.temperature_reagents(holder.chem_temp - 200)

/datum/reagent/cryostylane/reaction_mob(mob/living/M, method = REAGENT_TOUCH, volume)
	if(method == REAGENT_TOUCH)
		M.ExtinguishMob()

/datum/reagent/cryostylane/reaction_turf(turf/simulated/T, volume)
	if(!istype(T))
		return
	if(volume >= 3)
		T.MakeSlippery(TURF_WET_ICE, 120 SECONDS)
	if(volume >= 5)
		for(var/mob/living/simple_animal/slime/M in T)
			M.adjustToxLoss(rand(15,30))

/datum/reagent/pyrosium
	name = "Пирозий"
	id = "pyrosium"
	description = "Синтезируется с температурой в 20К.  Пока в реакции с кислородом, медленно нагревает все остальные вещества в теле существа до 0K."
	color = "#B20000" // rgb: 139, 166, 233
	process_flags = ORGANIC | SYNTHETIC
	taste_description = "обжигающей язык горечи"

/datum/reagent/pyrosium/on_new(data)
	..()
	START_PROCESSING(SSprocessing, src)

/datum/reagent/pyrosium/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/datum/reagent/pyrosium/on_mob_life(mob/living/M)
	if(M.reagents.has_reagent(/datum/reagent/oxygen))
		M.reagents.remove_reagent(/datum/reagent/oxygen, 1)
		M.adjust_bodytemperature(30)
		if(ishuman(M))
			var/mob/living/carbon/human/affected_human = M
			affected_human.adjust_coretemperature(30)
	return ..()

/datum/reagent/pyrosium/process()
	if(..())
		if(holder.has_reagent(/datum/reagent/oxygen))
			holder.remove_reagent(/datum/reagent/oxygen, 2)
			holder.remove_reagent(/datum/reagent/pyrosium, 2)
			holder.temperature_reagents(holder.chem_temp + 200)

/datum/reagent/firefighting_foam
	name = "Противопожарная пена"
	id = "firefighting_foam"
	description = "Тетрахлорид углерода — это пена, используемая для тушения пожаров."
	color = "#A0A090"
	var/cooling_temperature = 3 // more effective than water
	taste_description = "пены для огнетушителей"

/datum/reagent/firefighting_foam/reaction_obj(obj/O, volume)
	O.extinguish()

/datum/reagent/firefighting_foam/reaction_turf(turf/simulated/T, volume)
	if(!istype(T))
		return
	new /obj/effect/decal/cleanable/flour/foam(T) //foam mess; clears up quickly.
	T.quench(1000, cooling_temperature)

/datum/reagent/plasma_dust
	name = "Плазменная пыль"
	id = "plasma_dust"
	description = "Тонкая пыль из плазмы. Это химическое вещество обладает необычными мутагенными свойствами как для вирусов, так и для слаймов."
	color = "#500064" // rgb: 80, 0, 100
	taste_description = "пропадающих зря корпоративных активов"
	taste_mult = 1.5

/datum/reagent/plasma_dust/reaction_temperature(exposed_temperature, exposed_volume)
	if(exposed_temperature >= T0C + 100)
		var/turf/T = get_turf(holder.my_atom)
		fire_flash_log(holder, id)
		if(holder)
			holder.del_reagent(type) // Remove first. Else fireflash triggers a reaction again
		fireflash(T, min(max(0, volume / 10), 8))

/datum/reagent/plasma_dust/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	update_flags |= M.adjustToxLoss(3, FALSE)
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		C.adjust_alien_plasma(20)
	return ..() | update_flags

/datum/reagent/plasma_dust/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)//Splashing people with plasma dust is stronger than fuel!
	if(method == REAGENT_TOUCH)
		M.adjust_fire_stacks(volume / 5)
		return
	..()

/datum/reagent/plasma_dust/reaction_turf(turf/simulated/T, volume)
	if(isspaceturf(T))
		return
	if(!T.reagents)
		T.create_reagents(volume)
	T.reagents.add_reagent(/datum/reagent/plasma_dust, volume)

/datum/reagent/methane
	name = "Метан"
	id = "methane"
	description = "Легковоспламеняющийся углеводород, который может очень быстро распространять огонь, а при определённых концентрациях даже взрываться. Используется главным образом как топливо для получения тепла и света или для производства органических химикатов."
	color = "#0064C8"
	chemfiresupp = TRUE
	burncolor = "#00a5ff"
	burncolormod = 1.5
	properties = list(PROPERTY_FLOWING = 3, PROPERTY_FUELING = 2)

/datum/reagent/oxidizing_agent
	name = "Окислитель"
	id = "oxidizing_agent"
	description = "Синтезированный высокоочищенный окислитель, который, скорее всего, крайне вреден для употребления человеком."
	color = "#c4c4c4"
	chemfiresupp = TRUE
	properties = list(PROPERTY_OXIDIZING = 6)
	intensitymod = 1
	radiusmod = -0.12
	burncolor = "#a9ecff"
	burncolormod = 2

/datum/reagent/octogen
	name = "Октоген"
	id = "octogen"
	description = "Октоген, также известный как HMX или «Взрывчатка Её Величества», — мощное и относительно нечувствительное взрывчатое вещество. Это одна из самых сильнодействующих доступных химических взрывчаток, превосходящая циклонит (RDX)."
	color = "#F5F5F5"
	chemfiresupp = TRUE
	properties = list(PROPERTY_OXIDIZING = 2)

/datum/reagent/hexamine
	name = "Гексамин"
	id = "hexamine"
	description = "Кристаллическое соединение, находящее множество применений: от пищевых добавок, производства пластмасс и лечения инфекций мочевыводящих путей до использования в качестве бездымного нагревательного элемента в военных пайках и создания нескольких видов взрывчатых веществ."
	color = "#f0f0f0"
	chemfiresupp = TRUE
	durationmod = 0.5
	burncolor = "#ff9900"

/datum/reagent/toxin/paraformaldehyde
	name = "Параформальдегид"
	id = "paraformaldehyde"
	description = "Полимеризованная форма формальдегида, которая медленно образуется в холодном водном растворе."
	color = "#e0e0e0"

/datum/reagent/ammoniumnitrate
	name = "Нитрат аммония"
	id = "ammonium_nitrate"
	description = "Белое кристаллическое соединение, используемое в сельском хозяйстве в качестве азотного удобрения с высоким содержанием азота. Сам по себе нитрат аммония не взрывоопасен, но быстро становится таковым при смешивании с мазутом."
	color = "#e5e5e5"
	chemfiresupp = TRUE
	durationmod = -0.2
	intensitymod = 0.5
	burncolor = "#ff9900"

/datum/reagent/toxin/iron_phoride_sulfate
	name = "Сульфат форида железа"
	id = "iron_phoride_sulfate"
	description = "Сульфат железа, соединённый с фороном, образует прочное и долговечное вещество, обычно предлагаемое в качестве добавки к бронеплитам. Практически не нашло применения из-за своей горючести."
	color = "#4b1f5e"
	properties = list(PROPERTY_OXIDIZING = 3)

/datum/reagent/toxin/phoron
	name = "Форон"
	id = "phoron"
	description = "Особая форма металлической плазмы, не встречающаяся на Земле. Хотя форон чрезвычайно горюч и крайне токсичен, его высокая энергетическая плотность делает его одним из лучших альтернативных видов твёрдого топлива. Жидкий форон часто используется в исследовательских целях, а в медицинской промышленности — как катализатор для многих сложных химических веществ."
	color = "#e71b00"
	chemfiresupp = TRUE
	intensitymod = 0.4
	durationmod = -0.8
	radiusmod = 0.05
	burncolor = "#e01e1e"
	burncolormod = 3

/datum/reagent/toxin/iron_sulfate
	name = "Сульфат железа"
	id = "iron_sulfate"
	description = "Реактивный сульфидный материал, часто используемый в качестве промежуточного или исходного компонента в различных химических процессах."
	color = "#303030"

/datum/reagent/toxin/potassium_chloride
	name = "Хлорид калия"
	id = "potassium_chloride"
	description = "Горькая на вкус соль, которую можно использовать как приправу, но в больших количествах она может вызвать остановку сердца. По этой причине она на протяжении многих лет использовалась как компонент смертельных инъекций."
	color = COLOR_WHITE
	chemfiresupp = TRUE
	intensitymod = 0.1
	burncolor = COLOR_PURPLE
	burncolormod = 5
