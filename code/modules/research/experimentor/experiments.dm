/datum/experimentor_result_handler
	/// The name as seen in the UI
	var/name
	/// The FontAwesome icon for the UI
	var/fa_icon
	/// Which scan type triggers this reaction
	var/scantype
	/// Message to display when the experiment begins; %ITEM% uses the accusative case.
	var/start_message_template
	/// The probability of the experiment reaching critical state
	var/critical_prob
	/// The probability of the experiment with relic object
	var/relic_prob = EFFECT_PROB_VERYLOW
	/// Message to display when the critical state triggers; %ITEM% uses the accusative case.
	var/critical_message_template
	/// The span for the visible message
	var/start_message_type = MSG_TYPE_NOTICE
	/// This reaction handler has bespoke handing
	var/is_special = FALSE

/datum/experimentor_result_handler/proc/execute(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/final_message = replacetext(start_message_template, "%ITEM%", exp_on.declent_ru(ACCUSATIVE))
	machine.show_start_message(final_message, start_message_type)
	handle_malfunctions(machine, exp_on)

	if(QDELETED(exp_on))
		return

	if(isrelic(exp_on))
		var/result = handle_relic(machine, exp_on)
		if(!result)
			machine.fail_experiment()
		return

	var/critical = machine.is_critical_reaction(exp_on)
	if(critical && prob(critical_prob))
		handle_critical(machine, exp_on)
		return

/datum/experimentor_result_handler/proc/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	if(critical_message_template)
		var/final_critical_message = replacetext(critical_message_template, "%ITEM%", exp_on.declent_ru(ACCUSATIVE))
		machine.visible_message(span_notice(final_critical_message))

/datum/experimentor_result_handler/proc/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	return

/datum/experimentor_result_handler/proc/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()

	if(!prob(relic_prob * malf_chance))
		return FALSE

	return TRUE

/// Pokes the object
/datum/experimentor_result_handler/scan/poke
	name = "Манипуляция"
	fa_icon = "hand"
	scantype = SCANTYPE_POKE
	start_message_template = "прощупывает %ITEM% механическими манипуляторами."
	critical_prob = EFFECT_PROB_LOW
	critical_message_template = "Манипуляторы идеально захватывают %ITEM%, повышая точность фокусировки."

/datum/experimentor_result_handler/scan/poke/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	..()
	machine.critical_malfunction_counter++
	machine.RefreshParts()

/datum/experimentor_result_handler/scan/poke/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, уничтожает [exp_on.declent_ru(ACCUSATIVE)] и размахивает манипуляторами, задевая людей поблизости!"))
		for(var/mob/living/nearby_mob in oview(1, machine))
			nearby_mob.apply_damage(15, BRUTE, pick(BODY_ZONE_HEAD, BODY_ZONE_CHEST))
			machine.investigate_log("Experimentor dealt minor brute to [nearby_mob].", INVESTIGATE_EXPERIMENTOR)
		QDEL_NULL(machine.loaded_item)
		return

	if(prob(EFFECT_PROB_LOW * malf_chance))
		machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой!"))
		machine.run_experiment(SCANTYPE_OBLITERATE)
		return

	if(prob(EFFECT_PROB_MEDIUM * malf_chance))
		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой и выбрасывает [exp_on.declent_ru(ACCUSATIVE)]!"))
		var/mob/living/target = locate() in oview(7, machine)
		if(!target)
			return
		var/obj/item/throwing = machine.loaded_item
		machine.investigate_log("Experimentor has thrown [machine.loaded_item] at [key_name(target)]", INVESTIGATE_EXPERIMENTOR)
		machine.item_eject()
		if(throwing)
			throwing.throw_at(target, 10, 1)
		return

/datum/experimentor_result_handler/scan/poke/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	. = ..()

	if(!.)
		return

	machine.visible_message(span_warning("[DECLENT_RU_CAP(exp_on, NOMINATIVE)] начина[PLUR_ET_YUT(exp_on)] вибрировать!"))
	playsound(machine, 'sound/effects/supermatter.ogg', 50, 3, -1)
	machine.item_eject()
	var/turf/spawn_location = get_turf(exp_on)
	do_smoke(range = 1, holder = machine, location = spawn_location)
	var/obj/item/relict_production/strange_teleporter/teleporter = new (spawn_location)
	teleporter.icon_state = exp_on.icon_state
	qdel(exp_on)

/// Infuses it with radiation
/datum/experimentor_result_handler/scan/irradiate
	name = "Облучение"
	fa_icon = "radiation"
	scantype = SCANTYPE_IRRADIATE
	start_message_template = "направляет радиоактивное излучение на %ITEM%!"
	start_message_type = MSG_TYPE_DANGER
	critical_prob = EFFECT_PROB_LOW
	critical_message_template = "Через %ITEM% активирована неизвестная подпрограмма!"

/datum/experimentor_result_handler/scan/irradiate/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	..()
	machine.clone_object_start()
	machine.item_eject()

/datum/experimentor_result_handler/scan/irradiate/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, расплавляет [exp_on.declent_ru(ACCUSATIVE)] и испускает радиацию!"))
		playsound(machine, 'sound/effects/supermatter.ogg', 50, TRUE, -3)
		radiation_pulse(machine, max_range = 6, threshold = 0.3)
		QDEL_NULL(machine.loaded_item)
		return

	if(prob(EFFECT_PROB_LOW * malf_chance))
		machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой и выбрасывает токсичные отходы!"))
		for(var/turf/location in oview(1, machine))
			if(location.density)
				continue

			if(!prob(EFFECT_PROB_VERYHIGH))
				continue

			if(locate(/obj/effect/decal/cleanable/greenglow) in location)
				continue

			new /obj/effect/decal/cleanable/greenglow/filled(location)

		QDEL_NULL(machine.loaded_item)
		return

	if(!prob(EFFECT_PROB_MEDIUM * malf_chance))
		return

	var/savedName = "[exp_on]"
	var/saved_name_ru = exp_on.declent_ru(ACCUSATIVE)
	QDEL_NULL(machine.loaded_item)
	var/new_path = pick_weight_classic(machine.valid_items)
	machine.loaded_item = new new_path(machine)
	machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, превращая [saved_name_ru] в [machine.loaded_item.declent_ru(ACCUSATIVE)]!"))
	machine.investigate_log("Experimentor has transformed [savedName] into [machine.loaded_item]", INVESTIGATE_EXPERIMENTOR)

	if(istype(machine.loaded_item, /obj/item/grenade/chem_grenade))
		var/obj/item/grenade/chem_grenade/chem_grenade = machine.loaded_item
		chem_grenade.prime()

	machine.item_eject()

/datum/experimentor_result_handler/scan/irradiate/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	. = ..()

	if(!.)
		return

	machine.visible_message(span_warning("[DECLENT_RU_CAP(exp_on, NOMINATIVE)] активировал[GEND_A_O_I(exp_on)] неизвестную подпрограмму!"))
	machine.clone_next = TRUE
	QDEL_NULL(machine.loaded_item)

/// Fills the chamber with gas
/datum/experimentor_result_handler/scan/gas
	name = "Газ"
	fa_icon = "cloud"
	scantype = SCANTYPE_GAS
	start_message_template = "заполняет камеру газом, окутывая %ITEM%."
	start_message_type = MSG_TYPE_WARNING
	critical_prob = EFFECT_PROB_LOW
	relic_prob = EFFECT_PROB_LOW
	critical_message_template = "При обработке получена идеальная смесь, окутывающая %ITEM%!"

/datum/experimentor_result_handler/scan/gas/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	..()
	new /obj/item/stack/sheet/mineral/plasma(get_turf(pick(oview(1, machine))))

/datum/experimentor_result_handler/scan/gas/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()
	var/chosenchem

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] уничтожает [exp_on.declent_ru(ACCUSATIVE)], выпуская опасный газ!"))
		chosenchem = pick(
			/datum/reagent/carbon,
			/datum/reagent/radium,
			/datum/reagent/toxin,
			/datum/reagent/consumable/condensedcapsaicin,
			/datum/reagent/psilocybin,
			/datum/reagent/space_drugs,
			/datum/reagent/consumable/ethanol,
			/datum/reagent/consumable/ethanol/beepsky_smash,
		)
		do_chem_smoke(range = 2, holder = machine, location = get_turf(machine), reagent_type = chosenchem, reagent_volume = 375)
		machine.investigate_log("Experimentor has released [chosenchem] smoke.", INVESTIGATE_EXPERIMENTOR)
		playsound(machine, 'sound/effects/smoke.ogg', 50, TRUE, -3)
		QDEL_NULL(machine.loaded_item)
		return

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		machine.visible_message(span_danger("Химическая камера [machine.declent_ru(GENITIVE)] дала течь!"))
		chosenchem = pick(
			/datum/reagent/aslimetoxin,
			/datum/reagent/nanomachines,
			/datum/reagent/acid,
		)
		do_chem_smoke(range = 2, holder = machine, location = get_turf(machine), reagent_type = chosenchem, reagent_volume = 375)
		playsound(machine, 'sound/effects/smoke.ogg', 50, TRUE, -3)
		QDEL_NULL(machine.loaded_item)
		machine.warn_admins(usr, "[chosenchem] smoke")
		machine.investigate_log("Experimentor has released <font color='red'>[chosenchem]</font> smoke!", INVESTIGATE_EXPERIMENTOR)
		return

	if(prob(EFFECT_PROB_LOW * malf_chance))
		machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой и выпускает безвредный газ."))
		do_smoke(range = 1, holder = machine, location = get_turf(machine))
		return

	if(!prob(EFFECT_PROB_MEDIUM * malf_chance))
		return

	machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] расплавляет [exp_on.declent_ru(ACCUSATIVE)], ионизируя воздух вокруг!"))
	empulse(get_turf(machine), 4, 6, cause = machine)
	machine.investigate_log("Experimentor has generated an Electromagnetic Pulse.", INVESTIGATE_EXPERIMENTOR)
	QDEL_NULL(machine.loaded_item)

/datum/experimentor_result_handler/scan/gas/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	. = ..()

	if(!.)
		return

	machine.visible_message("[DECLENT_RU_CAP(exp_on, NOMINATIVE)] достига[PLUR_ET_YUT(exp_on)] состояния идеальной смеси!")
	playsound(machine, 'sound/effects/supermatter.ogg', 50, 3, -1)
	machine.item_eject()
	var/turf/spawn_location = get_turf(exp_on)
	do_smoke(range = 1, holder = machine, location = spawn_location)
	new /obj/item/relict_production/perfect_mix(spawn_location)
	qdel(exp_on)

/// Heats the object
/datum/experimentor_result_handler/scan/heat
	name = "Нагрев"
	fa_icon = "fire"
	scantype = SCANTYPE_HEAT
	start_message_template = "нагревает %ITEM%."
	critical_prob = EFFECT_PROB_LOW
	relic_prob = EFFECT_PROB_LOW
	critical_message_template = "Система аварийного охлаждения тихо звенит, охлаждая %ITEM%!"

/datum/experimentor_result_handler/scan/heat/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	..()
	playsound(machine, 'sound/machines/ding.ogg', 50, TRUE)
	var/obj/item/reagent_containers/cup/glass/coffee_cup/small/coffee/experimentor/heat/cup = new (get_turf(pick(oview(1, machine))))
	machine.investigate_log("Experimentor has made a cup of [cup.selected_reagent] coffee.", INVESTIGATE_EXPERIMENTOR)

/datum/experimentor_result_handler/scan/heat/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		var/turf/start = get_turf(machine)
		var/mob/target_mob = locate(/mob/living) in view(machine, 3)
		var/turf/target_turf = get_turf(target_mob)

		if(!target_turf)
			return

		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] опасно перегревается и выпускает пылающий шар топлива!"))
		machine.investigate_log("Experimentor has launched a <font color='red'>fireball</font> at [target_mob]!", INVESTIGATE_EXPERIMENTOR)
		var/obj/projectile/magic/fireball/fireball = new (start)
		fireball.preparePixelProjectile(target_turf, start)
		fireball.fire()
		return

	if(prob(EFFECT_PROB_LOW * malf_chance))
		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, расплавляет [exp_on.declent_ru(ACCUSATIVE)] и выбрасывает пламя!"))
		explosion(machine, devastation_range = -1, heavy_impact_range = 0, light_impact_range = 0, adminlog = FALSE, ignorecap = FALSE, flame_range = 2, cause = "Experimentor Fire")
		machine.investigate_log("Experimentor started a fire.", INVESTIGATE_EXPERIMENTOR)
		QDEL_NULL(machine.loaded_item)
		return

	if(prob(EFFECT_PROB_MEDIUM * malf_chance))
		machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, расплавляет [exp_on.declent_ru(ACCUSATIVE)] и выпускает горячий воздух!"))
		var/datum/milla_safe/experimentor_temperature/milla = new()
		milla.invoke_async(machine, 100000, 1000)
		machine.investigate_log("Experimentor has released hot air.", INVESTIGATE_EXPERIMENTOR)
		QDEL_NULL(machine.loaded_item)
		return

	if(!prob(EFFECT_PROB_MEDIUM * malf_chance))
		return

	machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой и включает аварийную систему охлаждения!"))
	do_smoke(range = 1, holder = machine, location = get_turf(machine))
	for(var/mob/living/nearby_mob in oview(1, machine))
		nearby_mob.apply_damage(5, BURN, pick(BODY_ZONE_HEAD, BODY_ZONE_CHEST))
		machine.investigate_log("Experimentor has dealt minor burn damage to [key_name(nearby_mob)]", INVESTIGATE_EXPERIMENTOR)
	machine.item_eject()

/datum/experimentor_result_handler/scan/heat/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	. = ..()

	if(!.)
		return

	machine.visible_message("[DECLENT_RU_CAP(exp_on, NOMINATIVE)] начина[PLUR_ET_YUT(exp_on)] дрожать, а издалека доносятся звуки разбушевавшихся животных!")
	playsound(machine, 'sound/effects/supermatter.ogg', 50, 3, -1)
	machine.item_eject()
	var/turf/spawn_location = get_turf(exp_on)
	do_smoke(range = 1, holder = machine, location = spawn_location)
	var/obj/item/relict_production/pet_spray/relic = new (get_turf(spawn_location))
	relic.icon_state = exp_on.icon_state
	qdel(exp_on)

/// Cools the object
/datum/experimentor_result_handler/scan/cold
	name = "Охлаждение"
	fa_icon = "snowflake"
	scantype = SCANTYPE_COLD
	start_message_template = "охлаждает %ITEM%."
	critical_prob = EFFECT_PROB_LOW
	relic_prob = EFFECT_PROB_LOW
	critical_message_template = "Система аварийного охлаждения тихо звенит, охлаждая %ITEM%!"

/datum/experimentor_result_handler/scan/cold/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	..()
	playsound(machine, 'sound/machines/ding.ogg', 50, TRUE)
	var/obj/item/reagent_containers/cup/glass/coffee_cup/small/coffee/experimentor/cold/cup = new (get_turf(pick(oview(1, machine))))
	machine.investigate_log("Experimentor has made a cup of [cup.selected_reagent] coffee.", INVESTIGATE_EXPERIMENTOR)

/datum/experimentor_result_handler/scan/cold/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		machine.visible_message(span_danger("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, разбивает [exp_on.declent_ru(ACCUSATIVE)] и выпускает опасное облако охлаждающей жидкости!"))
		do_chem_smoke(range = 2, holder = machine, location = get_turf(machine), reagent_type = /datum/reagent/consumable/frostoil, reagent_volume = 375)
		machine.investigate_log("Experimentor has released frostoil gas.", INVESTIGATE_EXPERIMENTOR)
		playsound(machine, 'sound/effects/smoke.ogg', 50, TRUE, -3)
		QDEL_NULL(machine.loaded_item)
		return

	if(prob(EFFECT_PROB_LOW * malf_chance))
		machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой, разбивает [exp_on.declent_ru(ACCUSATIVE)] и выпускает холодный воздух!"))
		var/datum/milla_safe/experimentor_temperature/milla = new()
		milla.invoke_async(machine, -75000, 1000, TCMB)
		machine.investigate_log("Experimentor has released cold air.", INVESTIGATE_EXPERIMENTOR)
		QDEL_NULL(machine.loaded_item)
		return

	if(!prob(EFFECT_PROB_MEDIUM * malf_chance))
		return

	machine.visible_message(span_warning("[DECLENT_RU_CAP(machine, NOMINATIVE)] даёт сбой и выбрасывает [exp_on.declent_ru(ACCUSATIVE)] вместе с порывом холодного воздуха!"))
	var/datum/effect_system/fluid_spread/smoke/freezing/smoke = new
	smoke.set_up(range = 1, holder = machine, location = get_turf(machine))
	smoke.start()
	machine.item_eject()

/datum/milla_safe/experimentor_temperature

/datum/milla_safe/experimentor_temperature/on_run(obj/machinery/r_n_d/experimentor/experimentor, delta, min_new_temp)
	var/turf/location = get_turf(experimentor)
	var/datum/gas_mixture/env = get_turf_air(location)

	var/transfer_moles = 0.25 * env.total_moles()
	var/datum/gas_mixture/removed = env.remove(transfer_moles)
	if(removed)
		var/heat_capacity = removed.heat_capacity()
		if(heat_capacity == 0 || heat_capacity == null)
			heat_capacity = 1
		removed.set_temperature(max(min_new_temp, (removed.temperature() * heat_capacity + delta) / heat_capacity))
	env.merge(removed)

/datum/experimentor_result_handler/scan/cold/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	. = ..()

	if(!.)
		return

	machine.visible_message("[DECLENT_RU_CAP(exp_on, NOMINATIVE)] изда[PLUR_YOT_YUT(exp_on)] громкий хлопок!")
	playsound(machine, 'sound/effects/supermatter.ogg', 50, 3, -1)
	machine.item_eject()
	var/turf/spawn_location = get_turf(exp_on)
	do_smoke(range = 1, holder = machine, location = spawn_location)
	var/obj/item/relict_production/rapid_dupe/relic = new (get_turf(spawn_location))
	relic.icon_state = exp_on.icon_state
	qdel(exp_on)

/// Crushes the object
/datum/experimentor_result_handler/scan/obliterate
	name = "Раздавливание"
	fa_icon = "trash"
	scantype = SCANTYPE_OBLITERATE
	start_message_template = "запускает дробильный механизм и уничтожает %ITEM%!"
	start_message_type = MSG_TYPE_WARNING
	critical_prob = EFFECT_PROB_LOW
	relic_prob = EFFECT_PROB_LOW
	critical_message_template = "Дробильный механизм медленно и плавно опускается, расплющивая %ITEM%!"

/datum/experimentor_result_handler/scan/obliterate/handle_critical(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	..()
	new /obj/item/stack/sheet/plasteel(get_turf(pick(oview(1, machine))))

/datum/experimentor_result_handler/scan/obliterate/handle_malfunctions(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/malf_chance = machine.get_malfunction_chance()

	var/obj/machinery/r_n_d/protolathe/linked_lathe = machine?.linked_console?.linked_lathe

	if(linked_lathe)
		var/datum/component/material_container/linked_materials = linked_lathe.GetComponent(/datum/component/material_container)
		for(var/material in exp_on.materials)
			linked_materials.insert_amount(min((linked_materials.max_amount - linked_materials.total_amount), (exp_on.materials[material])), material)

	if(prob(EFFECT_PROB_VERYLOW * malf_chance))
		machine.visible_message(span_danger("Дробильный механизм [machine.declent_ru(GENITIVE)] многократно превышает допустимую мощность и прорывает пространство-время!"))
		playsound(machine, 'sound/effects/supermatter.ogg', 50, TRUE, -3)
		machine.investigate_log("Experimentor has triggered the 'throw things' reaction.", INVESTIGATE_EXPERIMENTOR)

		for(var/atom/movable/atom_movable in oview(7, machine))
			if(!atom_movable.anchored)
				atom_movable.throw_at(machine, 10, 1)
		return

	if(prob(EFFECT_PROB_LOW * malf_chance))
		machine.visible_message(span_danger("Дробильный механизм [machine.declent_ru(GENITIVE)] превышает допустимую мощность на одну ступень, нарушая пространство-время!"))
		playsound(machine, 'sound/effects/supermatter.ogg', 50, TRUE, -3)
		machine.investigate_log("Experimentor has triggered the 'minor throw things' reaction.", INVESTIGATE_EXPERIMENTOR)

		var/list/throw_at = list()
		for(var/atom/movable/atom_movable in oview(7, machine))
			if(!atom_movable.anchored)
				throw_at.Add(atom_movable)

		for(var/counter in 1 to length(throw_at))
			var/atom/movable/cast = throw_at[counter]
			cast.throw_at(pick(throw_at), 10, 1)
		return

	QDEL_NULL(machine.loaded_item)

/datum/experimentor_result_handler/scan/obliterate/handle_relic(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	. = ..()
	if(!.)
		return

	machine.visible_message(span_warning("Дробильный механизм [machine.declent_ru(GENITIVE)] медленно и плавно опускается, расплющивая [exp_on.declent_ru(ACCUSATIVE)]!"))
	machine.item_eject()
	machine.critical_malfunction_counter++
	var/static/list/obj/item/stack/sheet/mineral/minreals
	if(!minreals)
		minreals = list(
			/obj/item/stack/sheet/mineral/diamond,
			/obj/item/stack/sheet/mineral/gold,
			/obj/item/stack/sheet/glass,
			/obj/item/stack/sheet/metal,
			/obj/item/stack/sheet/mineral/plasma,
			/obj/item/stack/sheet/mineral/silver,
			/obj/item/stack/sheet/mineral/titanium,
			/obj/item/stack/sheet/mineral/uranium,
			/obj/item/stack/sheet/mineral/tranquillite,
			/obj/item/stack/sheet/mineral/bananium
		)
	// Plastinium and abductor alloy are alloys, not processed ores.
	for(var/i in 1 to 3)
		var/material_type = pick(minreals)
		var/obj/item/stack/sheet/mineral/material = new material_type(get_turf(exp_on))
		material.amount = 10
	qdel(exp_on)

/// Experiment failure
/datum/experimentor_result_handler/fail
	start_message_type = MSG_TYPE_WARNING
	is_special = TRUE

/datum/experimentor_result_handler/fail/execute(obj/machinery/r_n_d/experimentor/machine, obj/item/exp_on)
	var/a = pick("громыха[PLUR_ET_YUT(exp_on)]", "тряс[PLUR_YOT_UT(exp_on)]ся", "вибриру[PLUR_ET_YUT(exp_on)]", "вздрагива[PLUR_ET_YUT(exp_on)]", "сигнал[PLUR_IT_YAT(exp_on)]")
	var/b = pick("смина[PLUR_ET_YUT(exp_on)]ся", "враща[PLUR_ET_YUT(exp_on)]ся", "выворачива[PLUR_ET_YUT(exp_on)]ся наизнанку", "разбива[PLUR_ET_YUT(exp_on)]ся", "руга[PLUR_ET_YUT(exp_on)]ся")
	machine.visible_message(span_warning("[DECLENT_RU_CAP(exp_on, NOMINATIVE)] [a] и [b]. Эксперимент провалился."))
