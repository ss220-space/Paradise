// Sleeper, and Syringe gun

/obj/item/mecha_parts/mecha_equipment/medical
	module_type = MECH_EQUIPMENT_MEDICAL

/obj/item/mecha_parts/mecha_equipment/medical/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/mecha_parts/mecha_equipment/medical/attach_act(obj/mecha/mech)
	START_PROCESSING(SSobj, src)

/obj/item/mecha_parts/mecha_equipment/medical/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/process()
	if(!chassis)
		STOP_PROCESSING(SSobj, src)
		return TRUE

/obj/item/mecha_parts/mecha_equipment/proc/get_reagent_data(list/datum/reagent/reagent_list)
	. = list()
	if(!length(reagent_list))
		return

	for(var/datum/reagent/reagent as anything in reagent_list)
		. += list(list("name" = reagent.name, "id" = "[reagent.type]", "volume" = round(reagent.volume, 0.01)))

/obj/item/mecha_parts/mecha_equipment/medical/detach_act()
	STOP_PROCESSING(SSobj, src)

/obj/item/mecha_parts/mecha_equipment/medical/sleeper
	name = "mounted sleeper"
	gender = FEMALE
	desc = "Оборудование медицинских экзоскелетов. Встроенная медицинская капсула стабилизирует состояние пациентов и позволяет вводить вещества из запасов экзоскелета."
	icon = 'icons/obj/machines/cryogenic2.dmi'
	icon_state = "sleeper"
	origin_tech = "engineering=3;biotech=3;plasmatech=2"
	energy_drain = 20
	equip_cooldown = 2 SECONDS
	var/mob/living/carbon/patient = null
	var/inject_amount = 10
	salvageable = FALSE
	/// List of reagents IDs, which will use touch reaction instead of ingest, upon injecting the patient.
	var/static/list/reagent_ingest_blacklist = list(
		/datum/reagent/medicine/styptic_powder,
		/datum/reagent/medicine/silver_sulfadiazine,
		/datum/reagent/medicine/synthflesh
	)

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/AllowDrop()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/Destroy()
	for(var/atom/movable/AM in src)
		AM.forceMove(get_turf(src))
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/Exit(atom/movable/leaving, direction)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/action(mob/living/carbon/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!istype(target))
		return FALSE
	if(!patient_insertion_check(target))
		return FALSE
	if(get_dist(chassis, target) > 1)
		occupant_message(span_warning("[target] слишком далеко для погрузки."))
		return FALSE
	occupant_message(span_notice("You start putting [target] into [src]..."))
	chassis.visible_message(span_warning("[chassis] starts putting [target] into \the [src]."))
	if(!do_after_cooldown(target))
		return FALSE
	if(!patient_insertion_check(target))
		return FALSE
	target.forceMove(src)
	patient = target
	START_PROCESSING(SSobj, src)
	occupant_message(span_notice("[target] successfully loaded into [src]. Life support functions engaged."))
	chassis.visible_message(span_warning("[chassis] loads [target] into [src]."))

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/patient_insertion_check(mob/living/carbon/target)
	if(target.buckled)
		occupant_message(span_warning("[target] will not fit into the sleeper because [target.p_they()] [target.p_are()] buckled to [target.buckled]!"))
		return FALSE
	if(target.has_buckled_mobs())
		occupant_message(span_warning("[target] will not fit into the sleeper because of the creatures attached to it!"))
		return FALSE
	if(patient)
		occupant_message(span_warning("The sleeper is already occupied!"))
		return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/go_out(force)
	if(!action_checks(src) && !force)	// Patiens always can leave this cage.
		return FALSE
	if(!patient)
		return FALSE
	patient.forceMove(get_turf(src))
	occupant_message("[patient] ejected. Life support functions disabled.")
	STOP_PROCESSING(SSobj, src)
	patient = null

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/can_detach()
	if(patient)
		occupant_message(span_warning("Unable to detach [src] - equipment occupied!"))
		return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/get_snowflake_data()
	var/list/data = list("snowflake_id" = MECHA_SNOWFLAKE_ID_SLEEPER)

	if(isnull(patient))
		return data

	var/patient_state
	switch(patient.stat)
		if(CONSCIOUS)
			patient_state = "Conscious"
		if(UNCONSCIOUS)
			patient_state = "Unconscious"
		if(DEAD)
			patient_state = "*Dead*"
		else
			patient_state = "Unknown"

	var/core_temp = ""
	if(ishuman(patient))
		var/mob/living/carbon/human/humi = patient
		core_temp = humi.bodytemperature-T0C

	data["patient"] = list(
		"patient_name" = patient.name,
		"patient_health" = patient.health/patient.maxHealth,
		"patient_state" = patient_state,
		"core_temp" = core_temp,
		"brute_loss" = patient.getBruteLoss(),
		"burn_loss" = patient.getFireLoss(),
		"toxin_loss" = patient.getToxLoss(),
		"oxygen_loss" = patient.getOxyLoss(),
	)

	data["contained_reagents"] = get_reagent_data(patient.reagents.reagent_list)
	data["has_brain_damage"] = patient.getBrainLoss() != 0
	data["has_clone_damage"] = patient.getCloneLoss() != 0

	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/shooter = locate(/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun) in chassis
	if(shooter)
		data["injectible_reagents"] = get_reagent_data(shooter.reagents.reagent_list)

	return data

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/handle_ui_act(action, list/params)
	if(action == "eject")
		go_out()
		return TRUE

	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/shooter = locate() in chassis
	if(!shooter)
		return FALSE

	if(action == "inject_reagent")
		var/reagent_type = text2path(params["reagent"])
		if(!ispath(reagent_type))
			return FALSE
		var/datum/reagent/medication = shooter.reagents.has_reagent(reagent_type)
		if(!medication)
			return FALSE
		inject_reagent(medication, shooter)

	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/inject_reagent(datum/reagent/R, obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/SG)
	if(!action_checks(src))
		return FALSE

	if(!R || !patient || !SG || !(SG in chassis.equipment))
		return

	var/to_inject = min(R.volume, inject_amount)
	if(to_inject)
		occupant_message("Applying [to_inject] units of [R.name] to [patient].")
		add_attack_logs(chassis.occupant, patient, "Injected with [name] containing [R], transferred [to_inject] units", R.harmless ? ATKLOG_ALMOSTALL : null)
		var/datum/reagents/chosen_reagent = new(to_inject)
		chosen_reagent.add_reagent(R.type, to_inject)
		SG.reagents.remove_reagent(R.type, to_inject, TRUE)
		var/fraction = min(inject_amount / to_inject, 1)
		var/method = REAGENT_INGEST
		for(var/r_type in reagent_ingest_blacklist)
			if(istype(R, r_type))
				method = REAGENT_TOUCH
				break

		chosen_reagent.reaction(patient, method, fraction)
		chosen_reagent.trans_to(patient, to_inject)
		start_cooldown()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/container_resist_act()
	go_out(TRUE)

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/process()
	if(..())
		return
	if(!chassis.has_charge(energy_drain))
		set_ready_state(TRUE)
		occupant_message("[src] deactivated - no power.")
		STOP_PROCESSING(SSobj, src)
		return
	var/mob/living/carbon/M = patient
	if(!M)
		return
	if(M.health > 0)
		M.adjustOxyLoss(-1)
	M.AdjustStunned(-8 SECONDS)
	M.AdjustWeakened(-8 SECONDS)
	if(M.reagents.get_reagent_amount(/datum/reagent/medicine/epinephrine) < 5)
		M.reagents.add_reagent(/datum/reagent/medicine/epinephrine, 5)
	chassis.use_power(energy_drain)

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun
	name = "exosuit syringe gun"
	gender = MALE
	desc = "Оборудование медицинских экзоскелетов. Химический синтезатор со шприцемётом. Вещества внутри поддерживаются в стазисе, поэтому реакции не происходят."
	icon = 'icons/obj/weapons/projectile.dmi'
	icon_state = "syringegun"
	var/list/syringes
	var/list/known_reagents
	var/list/processed_reagents
	var/max_syringes = 10
	var/max_volume = 75 //max reagent volume
	var/synth_speed = 5 //[num] reagent units per cycle
	energy_drain = 10
	/// Toggler for alternative "analyze reagents" mode.
	var/mode = FIRE_SYRINGE_MODE
	range = MECHA_MELEE | MECHA_RANGED
	equip_cooldown = 1 SECONDS
	origin_tech = "materials=3;biotech=4;magnets=4"

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/Initialize(mapload)
	. = ..()
	create_reagents(max_volume)
	reagents.set_reacting(FALSE)
	syringes = new
	known_reagents = list(/datum/reagent/medicine/epinephrine = "Эпинефрин", /datum/reagent/medicine/charcoal = "Активированный уголь")
	processed_reagents = new

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/detach_act()
	STOP_PROCESSING(SSobj, src)
	if(istype(loc, /obj/mecha/medical/odysseus))
		var/obj/mecha/medical/odysseus/O = loc
		for(var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/S in O.equipment)
			S.detach()

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/critfail()
	..()
	if(reagents)
		reagents.set_reacting(TRUE)

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/get_snowflake_data()
	var/list/analyzed_reagents = list() // we need to make this list because .tsk wont map over an indexed array

	for(var/reagent_type in known_reagents)
		var/datum/reagent/known_reagent = GLOB.chemical_reagents_list[reagent_type]
		analyzed_reagents += list(list(
			"name" = known_reagent ? known_reagent.name : "[reagent_type]",
			"id" = "[reagent_type]",
			"enabled" = (reagent_type in processed_reagents),
		))

	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_SYRINGE,
		"mode" = mode == FIRE_SYRINGE_MODE ? "Launch" : "Analyze",
		"mode_label" = "Action",
		"syringe" = LAZYLEN(syringes),
		"max_syringe" = max_syringes,
		"reagents" = reagents.total_volume,
		"total_reagents" = reagents.maximum_volume,
		"analyzed_reagents" = analyzed_reagents,
		"contained_reagents" =  get_reagent_data(reagents.reagent_list)
	)

	return data

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/proc/synthesize(reagent)
	if(length(processed_reagents) >= synth_speed)
		occupant_message("Достигнут максимум одновременных реагентов.")
		return

	if(!reagent || !(reagent in known_reagents))
		occupant_message("ОШИБКА. Неизвестный реагент.")
		return

	processed_reagents += reagent

	if(length(processed_reagents) != 1)
		return

	START_PROCESSING(SSobj, src)
	occupant_message("Реагенты синтезируются.")

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/handle_ui_act(action, list/params)
	switch(action)
		if("change_mode")
			mode = !mode
			return TRUE
		if("purge_all")
			reagents.clear_reagents()
			return TRUE
		if("purge_reagent")
			var/reagent_type = text2path(params["reagent"])
			if(!ispath(reagent_type))
				return FALSE
			reagents.del_reagent(reagent_type)
			return TRUE
		if("toggle_reagent")
			var/reagent_type = text2path(params["reagent"])
			if(!ispath(reagent_type))
				return FALSE
			if(reagent_type in processed_reagents)
				processed_reagents -= reagent_type
			else
				synthesize(reagent_type)
			return TRUE

	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/action(atom/movable/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(issyringe(target) || isstorage(target))
		if(get_dist(src, target) < 2)
			for(var/obj/structure/D in target.loc)//Basic level check for structures in the way (Like grilles and windows)
				if(!(D.CanPass(target, get_dir(D, loc))))
					occupant_message("Unable to load syringe.")
					return FALSE
			for(var/obj/machinery/door/D in target.loc)//Checks for doors
				if(!(D.CanPass(target, get_dir(D, loc))))
					occupant_message("Unable to load syringe.")
					return FALSE
			return start_syringe_loading(target)
	if(mode == ANALYZE_SYRINGE_MODE)
		return analyze_reagents(target)
	if(!is_faced_target(target))
		return FALSE
	if(!length(syringes))
		occupant_message(span_alert("No syringes loaded."))
		return FALSE
	if(reagents.total_volume<=0)
		occupant_message(span_alert("No available reagents to load syringe with."))
		return FALSE
	var/turf/target_turf = get_turf(target)
	var/obj/item/reagent_containers/syringe/mechsyringe = syringes[1]
	mechsyringe.forceMove(get_turf(chassis))
	reagents.trans_to(mechsyringe, min(mechsyringe.volume, reagents.total_volume))
	syringes -= mechsyringe
	mechsyringe.icon = 'icons/obj/chemical.dmi'
	mechsyringe.icon_state = "syringeproj"
	playsound(chassis, 'sound/items/syringeproj.ogg', 50, TRUE)
	start_cooldown()
	INVOKE_ASYNC(src, PROC_REF(async_syringe_gun_action), mechsyringe, target_turf)

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/proc/async_syringe_gun_action(obj/item/reagent_containers/syringe/mechsyringe, turf/target_turf)
	var/mob/originaloccupant = chassis.occupant
	var/original_target_zone = originaloccupant.zone_selected
	src = null //if src is deleted, still process the syringe
	var/max_range = 6
	for(var/i=0, i<max_range, i++)
		if(!mechsyringe)
			break
		if(!step_towards(mechsyringe, target_turf))
			break

		var/list/mobs = new
		for(var/mob/living/carbon/M in mechsyringe.loc)
			mobs += M
		var/mob/living/carbon/M = safepick(mobs)
		if(M)
			var/R
			mechsyringe.visible_message(span_danger("[M] was hit by the syringe!"))
			if(M.can_inject(originaloccupant, TRUE, original_target_zone))
				if(mechsyringe.reagents)
					for(var/datum/reagent/A in mechsyringe.reagents.reagent_list)
						R += "[A.type] ("
						R += num2text(A.volume) + "),"
				add_attack_logs(originaloccupant, M, "Shot with [src] containing [R], transferred [mechsyringe.reagents.total_volume] units")
				mechsyringe.reagents.reaction(M, REAGENT_INGEST)
				mechsyringe.reagents.trans_to(M, mechsyringe.reagents.total_volume)
				M.take_organ_damage(2)
			break
		else if(mechsyringe.loc == target_turf)
			break
		sleep(1)

	if(mechsyringe)
		// Revert the syringe icon to normal one once it stops flying.
		mechsyringe.icon_state = initial(mechsyringe.icon_state)
		mechsyringe.icon = initial(mechsyringe.icon)
		mechsyringe.update_icon()

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	playsound(loc, SFX_SPARKS, 50, TRUE)
	user.visible_message(span_warning("Sparks fly out of the [src]!</span>"), span_notice("You short out the safeties on[src]."))
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/proc/load_syringe(obj/item/reagent_containers/syringe/syringe)
	if(length(syringes) >= max_syringes)
		occupant_message("The [src] syringe chamber is full.")
		return FALSE
	syringe.reagents.trans_to(src, syringe.reagents.total_volume)
	syringe.forceMove(src)
	syringes += syringe
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/proc/start_syringe_loading(obj/item/ammunition)
	var/lock_n_load = 0
	if(issyringe(ammunition))
		if(!load_syringe(ammunition))
			return FALSE
	else
		var/obj/item/storage/storage = ammunition
		for(var/obj/item/reagent_containers/syringe/syringe in storage.contents)
			if(!load_syringe(syringe))
				break
			lock_n_load ++
		if(!lock_n_load)
			return FALSE
	occupant_message("Syringe[lock_n_load > 1 ? "s (x[lock_n_load])" : ""] loaded.")
	start_cooldown()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/proc/analyze_reagents(atom/A)
	if(get_dist(src, A) >= 4)
		occupant_message("The object is too far away.")
		return FALSE
	if(!A.reagents || ismob(A))
		occupant_message(span_alert("No reagent info gained from [A]."))
		return FALSE
	occupant_message("Analyzing reagents...")
	for(var/datum/reagent/R in A.reagents.reagent_list)
		if(((obj_flags & EMAGGED) && (R.id in strings(CHEMISTRY_TOOLS_FILE, "traitor_poison_bottle")) || R.can_synth) && add_known_reagent(R.type, R.name))
			occupant_message("Reagent analyzed, identified as [R.name] and added to database.")
	occupant_message("Analyzis complete.")

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/proc/add_known_reagent(r_type, r_name)
	if(!(r_type in known_reagents))
		known_reagents += r_type
		known_reagents[r_type] = r_name
		return TRUE
	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/process()
	if(..())
		return
	if(!length(processed_reagents) || reagents.total_volume >= reagents.maximum_volume || !chassis.has_charge(energy_drain))
		occupant_message(span_alert("Синтезирование реагентов остановлено."))
		processed_reagents.Cut()
		STOP_PROCESSING(SSobj, src)
		return
	var/amount = synth_speed / processed_reagents.len
	for(var/reagent in processed_reagents)
		reagents.add_reagent(reagent, amount)
		chassis.use_power(energy_drain)

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade
	name = "additional system for the reproduction of reagents"
	gender = FEMALE
	desc = "Улучшение шприцемёта. Увеличивает скорость синтеза и максимальный объём веществ. Требует установленной системы шприцемёта."
	icon_state = "beaker_upgrade"
	origin_tech = "materials=5;engineering=5;biotech=6"
	energy_drain = 10
	selectable = MODULE_SELECTABLE_NONE
	var/improv_max_volume = 300
	var/imrov_synth_speed = 20

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/can_attach(obj/mecha/mech)
	if(!..())
		return FALSE
	var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/module = locate() in mech.equipment
	if(module)
		return TRUE
	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/attach_act(obj/mecha/mech)
	for(var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/sgun in chassis.equipment)
		sgun.max_volume = improv_max_volume
		sgun.synth_speed = imrov_synth_speed
		sgun.reagents.maximum_volume = improv_max_volume

/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/detach_act()
	for(var/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/sgun in chassis.equipment)
		sgun.max_volume = initial(sgun.max_volume)
		sgun.synth_speed = initial(sgun.synth_speed)
		sgun.reagents.maximum_volume = sgun.max_volume

/obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw
	name = "rescue jaw"
	gender = MALE
	desc = "Аварийный спасательный захват, предназначенный для помощи спасателям в доступе к пострадавшим. Открывает двери и устраняет препятствия."
	icon_state = "mecha_clamp"	//can work, might use a blue resprite later but I think it works for now
	equip_cooldown = 1.5 SECONDS
	energy_drain = 10
	var/dam_force = 20
	module_type = MECH_EQUIPMENT_MEDICAL | MECH_EQUIPMENT_FIREFIGHTER

/obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw/action(atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(isobj(target))
		if(!is_door(target))//early return if we're not trying to open a door
			return FALSE
		set_ready_state(FALSE)
		var/obj/machinery/door/D = target	//the door we want to open
		D.try_to_crowbar(chassis.occupant, src)//use the door's crowbar function
		set_ready_state(TRUE)
	else if(isliving(target))	//interact with living beings
		var/mob/living/M = target
		if(chassis.occupant.a_intent == INTENT_HARM)//the patented, medical rescue claw is incapable of doing harm. Worry not.
			target.visible_message(span_notice("[chassis] gently boops [target] on the nose, its hydraulics hissing as safety overrides slow a brutal punch down at the last second."), \
								span_notice("[chassis] gently boops [target] on the nose, its hydraulics hissing as safety overrides slow a brutal punch down at the last second."))
		else
			push_aside(chassis, M)//out of the way, I have people to save!
			occupant_message(span_notice("You gently push [target] out of the way."))
			chassis.visible_message(span_notice("[chassis] gently pushes [target] out of the way."))
		start_cooldown()

/obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw/proc/push_aside(obj/mecha/M, mob/living/L)
	switch(get_dir(M, L))
		if(NORTH, SOUTH)
			if(prob(50))
				step(L, WEST)
			else
				step(L, EAST)
		if(WEST, EAST)
			if(prob(50))
				step(L, NORTH)
			else
				step(L, SOUTH)

/obj/item/mecha_parts/mecha_equipment/medical/beamgun
	name = "Medical Beamgun"
	desc = "Передает целебные наниты своим сфокусированным лучом прямо из вашего уютного меха. Не скрещивайте лучи!"
	icon_state = "mech_beamgun"
	origin_tech = "bluespace=6;biotech=6;powerstorage=6"
	equip_cooldown = 1.5 SECONDS
	energy_drain = 50
	range = MECHA_MELEE | MECHA_RANGED
	var/obj/item/gun/medbeam/mech/mbeam

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/get_ru_names()
	return alist(
		NOMINATIVE = "Медицинская Лучпушка",
		GENITIVE = "Медицинской Лучпушки",
		DATIVE = "Медицинской Лучпушке",
		ACCUSATIVE = "Медицинскую Лучпушку",
		INSTRUMENTAL = "Медицинской Лучпушкой",
		PREPOSITIONAL = "Медицинская Лучпушке",
	)

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/Initialize(mapload)
	. = ..()
	mbeam = new(src)

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/Destroy(force)
	QDEL_NULL(mbeam)
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/process()
	. = ..()

	if(.)
		return TRUE

	if(!chassis.use_power(energy_drain))
		set_ready_state(TRUE)
		occupant_message("[src] deactivated - no power.")
		return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/action(mob/target, list/modifiers)
	if(!mbeam.fast_fire(target, loc))
		STOP_PROCESSING(SSobj, src)
		return

	START_PROCESSING(SSobj, src)

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/detach()
	STOP_PROCESSING(SSobj, src)
	mbeam.LoseTarget()
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/beamgun/handle_occupant_exit()
	. = ..()
	mbeam.LoseTarget()

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/medical/sleeper::name)
		return ..()
	return alist(
		NOMINATIVE = "встроенная медкапсула",
		GENITIVE = "встроенной медкапсулы",
		DATIVE = "встроенной медкапсуле",
		ACCUSATIVE = "встроенную медкапсулу",
		INSTRUMENTAL = "встроенной медкапсулой",
		PREPOSITIONAL = "встроенной медкапсуле",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/medical/syringe_gun::name)
		return ..()
	return alist(
		NOMINATIVE = "шприцемёт экзоскелета",
		GENITIVE = "шприцемёта экзоскелета",
		DATIVE = "шприцемёту экзоскелета",
		ACCUSATIVE = "шприцемёт экзоскелета",
		INSTRUMENTAL = "шприцемётом экзоскелета",
		PREPOSITIONAL = "шприцемёте экзоскелета",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/medical/syringe_gun_upgrade::name)
		return ..()
	return alist(
		NOMINATIVE = "дополнительная система синтеза веществ",
		GENITIVE = "дополнительной системы синтеза веществ",
		DATIVE = "дополнительной системе синтеза веществ",
		ACCUSATIVE = "дополнительную систему синтеза веществ",
		INSTRUMENTAL = "дополнительной системой синтеза веществ",
		PREPOSITIONAL = "дополнительной системе синтеза веществ",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/medical/rescue_jaw::name)
		return ..()
	return alist(
		NOMINATIVE = "спасательный захват",
		GENITIVE = "спасательного захвата",
		DATIVE = "спасательному захвату",
		ACCUSATIVE = "спасательный захват",
		INSTRUMENTAL = "спасательным захватом",
		PREPOSITIONAL = "спасательном захвате",
	)
