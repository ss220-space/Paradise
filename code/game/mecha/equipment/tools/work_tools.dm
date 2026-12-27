//Hydraulic clamp, Kill clamp, RCD, Mime RCD, ATMOS module(Extinguisher, Cable layer, Holowall), Engineering toolset.

/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp
	name = "hydraulic clamp"
	gender = MALE
	desc = "Оборудование инженерных экзоскелетов. Поднимает предметы и помещает их в грузовой отсек."
	icon_state = "mecha_clamp"
	equip_cooldown = 1.5 SECONDS
	energy_drain = 10
	var/dam_force = 20
	harmful = TRUE
	module_type = MECH_EQUIPMENT_WORKING

/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/action(atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!chassis)
		return FALSE
	if(isobj(target))
		var/obj/O = target
		if(ismecha(O) || isspacepod(O)) //no fun allowed
			return FALSE

		if(istype(target, /obj/machinery/atmospherics/reactor_chamber))
			var/obj/machinery/atmospherics/reactor_chamber/chamber = target
			if(chamber.chamber_state != CHAMBER_OPEN) // we need to handle this a bit special
				chamber.attack_hand(chassis.occupant)
				return FALSE
			if(chamber.held_rod)
				if(length(chassis.cargo) >= chassis.cargo_capacity)
					occupant_message(span_warning("Not enough room in the cargo compartment!"))
					return FALSE
				chamber.held_rod.add_hiddenprint(chassis.occupant)
				chassis.visible_message(span_notice("[chassis] lifts [target] and starts to load it into the cargo compartment."))
				LAZYADD(chassis.cargo,  chamber.held_rod)
				chamber.held_rod.forceMove(chassis)
				chamber.held_rod = null
				playsound(chamber.loc, 'sound/machines/podopen.ogg', 50, 1)
				chamber.update_icon(UPDATE_OVERLAYS)
				return FALSE

			for(var/obj/item/nuclear_rod/rod in chassis.cargo)
				rod.add_hiddenprint(chassis.occupant)
				chamber.held_rod = rod
				rod.forceMove(chamber)
				LAZYREMOVE(chassis.cargo, rod)
				playsound(chamber.loc, 'sound/machines/podclose.ogg', 50, 1)
				chamber.update_icon(UPDATE_OVERLAYS)
				return FALSE

		if(!O.anchored)
			if(length(chassis.cargo) < chassis.cargo_capacity)
				chassis.visible_message("[chassis] lifts [target] and starts to load it into cargo compartment.")
				O.set_anchored(TRUE)
				if(do_after_cooldown(target))
					LAZYADD(chassis.cargo, O)
					O.loc = chassis
					O.set_anchored(FALSE)
					occupant_message(span_notice("[target] successfully loaded."))
					return TRUE
				else
					O.set_anchored(initial(O.anchored))
			else
				occupant_message(span_warning("Not enough room in cargo compartment!"))
		else
			occupant_message(span_warning("[target] is firmly secured!"))
		return FALSE
	if(isliving(target))
		var/mob/living/M = target
		if(chassis.occupant.a_intent == INTENT_HARM)
			M.take_overall_damage(dam_force)
			if(!M)
				return FALSE
			M.apply_damage(round(dam_force/2), OXY)
			target.visible_message(span_danger("[chassis] squeezes [target]."), \
								span_userdanger("[chassis] squeezes [target]."),\
								span_italics("You hear something crack."))
			add_attack_logs(chassis.occupant, M, "Squeezed with [src] ([uppertext(chassis.occupant.a_intent)]) ([uppertext(damtype)])")
			start_cooldown()
		else if(M.stat == DEAD && issilicon(M) || chassis.cargo_expanded)
			if(ismegafauna(M))
				occupant_message(span_warning("БЕГИ, ИДИОТ, НЕ ВРЕМЯ ДЛЯ ОБНИМАШЕК!!!"))
				return FALSE
			if(!M.anchored)
				if(length(chassis.cargo) < chassis.cargo_capacity)
					chassis.visible_message("[chassis] lifts [target] and starts to load it into cargo compartment.")
					M.set_anchored(TRUE)
					if(do_after_cooldown(target))
						LAZYADD(chassis.cargo, M)
						M.loc = chassis
						M.set_anchored(FALSE)
						occupant_message(span_notice("[target] successfully loaded."))
						return TRUE
					else
						M.set_anchored(initial(M.anchored))
				else
					occupant_message(span_warning("Not enough room in cargo compartment!"))
			else
				occupant_message(span_warning("[target] is buckled to something!"))
			return FALSE
		else
			step_away(M,chassis)
			occupant_message(span_notice("You push [target] out of the way."))
			chassis.visible_message(span_notice("[chassis] pushes [target] out of the way."))
			start_cooldown()
		return TRUE

//This is pretty much just for the death-ripley
/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/kill
	name = "KILL CLAMP"
	desc = "They won't know what clamped them!"
	energy_drain = 0

/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/kill/action(atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(!chassis)
		return FALSE

	if(!isliving(target))
		return ..()

	var/mob/living/M = target
	if(M.stat == DEAD)
		return FALSE
	if(chassis.occupant.a_intent == INTENT_HARM)
		target.visible_message(
			span_danger("[chassis] destroys [target] in an unholy fury."),
			span_userdanger("[chassis] destroys [target] in an unholy fury.")
		)
		M.gib()
	else
		step_away(M,chassis)
		target.visible_message("[chassis] tosses [target] like a piece of paper.")
	start_cooldown()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/cargo_upgrade
	name = "Cargo expansion upgrade"
	gender = MALE
	desc = "Модуль рабочего экзоскелета, позволяющий превратить ваш \"Рипли\" в катафалк, зоопарк или бронетранспортёр."
	icon_state = "tesla"
	origin_tech = "materials=5;bluespace=6;"
	selectable = MODULE_SELECTABLE_NONE
	module_type = MECH_EQUIPMENT_WORKING

/obj/item/mecha_parts/mecha_equipment/cargo_upgrade/attach_act(obj/mecha/mech)
	chassis.cargo_expanded = TRUE
	chassis.cargo_capacity = 40

/obj/item/mecha_parts/mecha_equipment/cargo_upgrade/detach_act(obj/mecha/mech)
	chassis.cargo_capacity = initial(chassis.cargo_capacity)

/obj/item/mecha_parts/mecha_equipment/rcd
	name = "Mounted RCD"
	desc = "Устройство быстрого строительства для экзоскелета. (Можно установить на любой экзоскелет.)"
	icon_state = "mecha_rcd"
	origin_tech = "materials=4;bluespace=3;magnets=4;powerstorage=4;engineering=4"
	energy_drain = 500
	range = MECHA_MELEE|MECHA_RANGED
	item_flags = NO_MAT_REDEMPTION
	var/obj/item/rcd/mecha_ref/rcd_holder
	usesound = 'sound/items/deconstruct.ogg'
	module_type = MECH_EQUIPMENT_WORKING

/obj/item/mecha_parts/mecha_equipment/rcd/Initialize(mapload)
	. = ..()
	GLOB.rcd_list += src
	rcd_holder = new(src)
	rcd_holder.holder_ref = WEAKREF(src)
	rcd_holder.power_use_multiplier = energy_drain
	rcd_holder.canRwall = TRUE

/obj/item/mecha_parts/mecha_equipment/rcd/Destroy()
	GLOB.rcd_list -= src
	QDEL_NULL(rcd_holder)
	return ..()

/obj/item/mecha_parts/mecha_equipment/rcd/attach_act(obj/mecha/mech)
	rcd_holder.chassis = mech

/obj/item/mecha_parts/mecha_equipment/rcd/action(atom/target, list/modifiers)
	if(!action_checks(target) || get_dist(chassis, target)>3)
		return FALSE
	var/area/check_area = get_area(target)
	if(check_area?.type in rcd_holder.areas_blacklist)
		to_chat(chassis.occupant, span_warning("Something prevents you from using [rcd_holder] in here..."))
		return FALSE
	playsound(chassis, 'sound/machines/click.ogg', 50, TRUE)
	chassis.can_move = world.time + 2 SECONDS	// We don't move while we build
	var/rcd_act_result = target.rcd_act(chassis.occupant, rcd_holder, rcd_holder.mode)
	if(rcd_act_result == RCD_NO_ACT) //if our rcd_act was not implemented/impossible to do - we can move again
		chassis.can_move = 0

/obj/item/mecha_parts/mecha_equipment/rcd/proc/check_menu(mob/living/carbon/user)
	return (user && chassis.occupant == user && user.stat != DEAD)

/obj/item/mecha_parts/mecha_equipment/rcd/self_occupant_attack()
	radial_menu(chassis.occupant)

/obj/item/mecha_parts/mecha_equipment/rcd/proc/radial_menu(mob/living/carbon/user)
	if(!check_menu(user))
		return
	var/list/choices = list(
		RCD_MODE_AIRLOCK = image(icon = 'icons/obj/interface.dmi', icon_state = "airlock"),
		RCD_MODE_DECON = image(icon = 'icons/obj/interface.dmi', icon_state = "delete"),
		RCD_MODE_WINDOW = image(icon = 'icons/obj/interface.dmi', icon_state = "grillewindow"),
		RCD_MODE_TURF = image(icon = 'icons/obj/interface.dmi', icon_state = "wallfloor"),
		RCD_MODE_FIRELOCK = image(icon = 'icons/obj/interface.dmi', icon_state = "firelock"),
	)
	choices -= rcd_holder.mode // Get rid of the current mode, clicking it won't do anything.
	var/choice = show_radial_menu(user, chassis, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user))
	if(!check_menu(user))
		return
	switch(choice)
		if(RCD_MODE_AIRLOCK, RCD_MODE_DECON, RCD_MODE_WINDOW, RCD_MODE_TURF, RCD_MODE_FIRELOCK)
			rcd_holder.mode = choice
		else
			return
	switch(rcd_holder.mode)
		if(RCD_MODE_DECON)
			occupant_message("Switched RCD to Deconstruct.")
		if(RCD_MODE_TURF)
			occupant_message("Switched RCD to Construct.")
		if(RCD_MODE_AIRLOCK)
			occupant_message("Switched RCD to Construct Airlock.")
		if(RCD_MODE_WINDOW)
			occupant_message("Switched RCD to Construct Windows.")
		if(RCD_MODE_FIRELOCK)
			occupant_message("Switched RCD to Construct Firelock.")
	playsound(get_turf(chassis), 'sound/effects/pop.ogg', 50, FALSE)

/obj/item/mecha_parts/mecha_equipment/rcd/Topic(href,href_list)
	..()
	if(href_list["mode"])
		rcd_holder.mode = href_list["mode"]
		switch(rcd_holder.mode)
			if(RCD_MODE_DECON)
				occupant_message("Switched RCD to Deconstruct.")
			if(RCD_MODE_TURF)
				occupant_message("Switched RCD to Construct.")
			if(RCD_MODE_AIRLOCK)
				occupant_message("Switched RCD to Construct Airlock.")
			if(RCD_MODE_WINDOW)
				occupant_message("Switched RCD to Construct Windows.")
			if(RCD_MODE_FIRELOCK)
				occupant_message("Switched RCD to Construct Firelock.")

/obj/item/mecha_parts/mecha_equipment/rcd/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_MODE,
		"mode" = rcd_holder.mode,
		"mode_label" = "РЦД"
	)

	return data

/obj/item/mecha_parts/mecha_equipment/rcd/handle_ui_act(action, list/params)
	var/static/list/modes = list(RCD_MODE_TURF = 2, RCD_MODE_AIRLOCK = 3, RCD_MODE_WINDOW = 4, RCD_MODE_DECON = 5,  RCD_MODE_FIRELOCK = 1) // cursed, need another way
	if(action == "change_mode")
		rcd_holder.mode = modes[modes[rcd_holder.mode]]

		return TRUE

/obj/item/mecha_parts/mecha_equipment/mimercd
	name = "mounted MRCD"
	desc = "Устройство быстрого строительства мима для экзоскелета. (Можно установить на \"Молчун\".)"
	icon_state = "mecha_rcd"
	origin_tech = "materials=4;bluespace=3;magnets=4;powerstorage=4;engineering=4"
	equip_cooldown = 1 SECONDS
	energy_drain = 250
	range = MECHA_MELEE | MECHA_RANGED
	module_type = MECH_EQUIPMENT_MIME

/obj/item/mecha_parts/mecha_equipment/mimercd/action(atom/target, list/modifiers)
	if(istype(target, /turf/space/transit))//>implying these are ever made -Sieve
		return
	if(!isturf(target))
		target = get_turf(target)
	if(!action_checks(target) || get_dist(chassis, target)>3)
		return

	if(isfloorturf(target))
		occupant_message("Building Wall...")
		if(do_after_cooldown(target))
			new /obj/structure/barricade/mime/mrcd(target)
			chassis.spark_system.start()

/obj/item/mecha_parts/mecha_equipment/multimodule
	name = "multi module"
	var/list/modules = list()
	var/obj/item/mecha_parts/mecha_equipment/targeted_module
	range = MECHA_MELEE | MECHA_RANGED

/obj/item/mecha_parts/mecha_equipment/multimodule/Initialize(mapload)
	. = ..()
	for(var/module in modules)
		var/obj/item/mecha_parts/mecha_equipment/new_module = new module(src)
		modules[module] = new_module

/obj/item/mecha_parts/mecha_equipment/multimodule/Destroy()
	for(var/key, value in modules)
		if(!value)
			return
		qdel(value)
		modules -= key
	targeted_module = null
	. = ..()

/obj/item/mecha_parts/mecha_equipment/multimodule/is_ranged()//add a distance restricted equipment. Why not?
	return targeted_module?.is_ranged()

/obj/item/mecha_parts/mecha_equipment/multimodule/is_melee()
	return targeted_module?.is_melee()

/obj/item/mecha_parts/mecha_equipment/multimodule/attach_act(obj/mecha/mech)
	for(var/thing in modules)
		var/obj/item/mecha_parts/mecha_equipment/module = modules[thing]
		module.chassis = chassis
		module.attach_act(mech)

/obj/item/mecha_parts/mecha_equipment/multimodule/detach_act()
	for(var/thing in modules)
		var/obj/item/mecha_parts/mecha_equipment/module = modules[thing]
		module.detach_act()
		module.chassis = null
		module.set_ready_state(TRUE)

/obj/item/mecha_parts/mecha_equipment/multimodule/action(atom/target, list/modifiers)
	targeted_module.action(target, modifiers)

/obj/item/mecha_parts/mecha_equipment/multimodule/self_occupant_attack()
	radial_menu(chassis.occupant)

/obj/item/mecha_parts/mecha_equipment/multimodule/proc/check_menu(mob/living/carbon/user)
	return (user && chassis.occupant == user && user.stat != DEAD)

/obj/item/mecha_parts/mecha_equipment/multimodule/proc/radial_menu(mob/living/carbon/user)
	var/list/choices = list()
	for(var/thing in modules)
		var/obj/item/mecha_parts/mecha_equipment/module = modules[thing]
		choices["[module.name]"] = image(icon = module.icon, icon_state = module.icon_state)
	var/choice = show_radial_menu(user, chassis, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user))
	if(!check_menu(user))
		return
	var/obj/item/mecha_parts/mecha_equipment/selected
	for(var/thing in modules)
		var/obj/item/mecha_parts/mecha_equipment/module = modules[thing]
		if(module.name == choice)
			selected = module
			break
	if(selected)
		targeted_module = selected
		occupant_message("Switched to [targeted_module]")

/obj/item/mecha_parts/mecha_equipment/multimodule/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_MULTI,
	)

	if(!targeted_module)
		return data

	data["targeted_module"] = list("name" = targeted_module.declent_ru(NOMINATIVE),
		"snowflake" = targeted_module.get_snowflake_data(),
		"ref" = targeted_module.UID())

	return data

/obj/item/mecha_parts/mecha_equipment/multimodule/handle_ui_act(action, list/params)
	if(action == "switch_module")
		var/obj/item/mecha_parts/mecha_equipment/new_module = locateUID(params["module"])
		if(!istype(new_module) || modules[new_module.type] != new_module)
			return FALSE
		targeted_module = new_module
		occupant_message("Switched to [targeted_module]")
		return TRUE

	return targeted_module.handle_ui_act(action, params)

/obj/item/mecha_parts/mecha_equipment/multimodule/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/storage/bible))
		var/obj/item/mecha_parts/mecha_equipment/extinguisher/extinguisher = locate() in src
		if(extinguisher?.reagents && user.mind && HAS_MIND_TRAIT(user, TRAIT_HOLY))
			var/obj/item/storage/bible/bible = I
			bible.add_holy_water(user, extinguisher)
			return ATTACK_CHAIN_PROCEED
	return ..()

/obj/item/mecha_parts/mecha_equipment/multimodule/atmos_module
	name = "ATMOS module"
	gender = MALE
	desc = "Оборудование инженерных экзоскелетов. Прокладывает кабель по пути движения экзоскелета."
	icon_state = "mecha_atmos"
	modules = list(
		/obj/item/mecha_parts/mecha_equipment/cable_layer,
		/obj/item/mecha_parts/mecha_equipment/extinguisher,
		/obj/item/mecha_parts/mecha_equipment/holowall,
	)

/obj/item/mecha_parts/mecha_equipment/cable_layer
	name = "cable layer"
	desc = "Equipment for engineering exosuits. Lays cable along the exosuit's path."
	icon_state = "mecha_wire"
	module_type = MECH_EQUIPMENT_WORKING
	var/obj/structure/cable/last_piece
	var/obj/item/stack/cable_coil/cable
	var/max_cable = 1000

/obj/item/mecha_parts/mecha_equipment/cable_layer/Initialize(mapload)
	cable = new(src, 0)
	. = ..()

/obj/item/mecha_parts/mecha_equipment/cable_layer/Destroy()
	QDEL_NULL(cable)
	last_piece = null
	. = ..()

/obj/item/mecha_parts/mecha_equipment/cable_layer/attach_act()
	RegisterSignal(chassis, COMSIG_MOVABLE_MOVED, PROC_REF(layCable))

/obj/item/mecha_parts/mecha_equipment/cable_layer/detach_act()
	UnregisterSignal(chassis, COMSIG_MOVABLE_MOVED)

/obj/item/mecha_parts/mecha_equipment/cable_layer/action(atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	if(iscoil(target))
		var/obj/item/stack/cable_coil/target_coil = target
		var/cur_amount = cable? cable.amount : 0
		var/to_load = max(max_cable - cur_amount,0)
		if(to_load)
			to_load = min(target_coil.amount, to_load)
			if(!cable)
				cable = new(src, 0)
			cable.amount += to_load
			target_coil.use(to_load)
			occupant_message(span_notice("[to_load] meters of cable successfully loaded."))
			return TRUE
		else
			occupant_message(span_warning("Reel is full."))
	if(isturf(target))
		target.attackby(cable, chassis)
		return TRUE
	else
		occupant_message(span_warning("Unable to load from [target] - no cable found."))
	return FALSE

/obj/item/mecha_parts/mecha_equipment/cable_layer/handle_ui_act(action, list/params)
	switch(action)
		if("toggle")
			set_ready_state(!equip_ready)
			occupant_message("[src] [equip_ready?"dea":"a"]ctivated.")
			return TRUE

		if("cut")
			if(!cable || !cable.amount)
				occupant_message("There's no more cable on the reel.")
				return FALSE

			var/m = round(tgui_input_number(chassis.occupant, "Please specify the length of cable to cut", "Cut cable", min(cable.amount,30)), 1)
			m = min(m, cable.amount)
			if(m)
				use_cable(m)
				new /obj/item/stack/cable_coil(get_turf(chassis), m)
			return TRUE

	return FALSE

/obj/item/mecha_parts/mecha_equipment/cable_layer/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_CABLE,
		"cable" = cable?.amount
	)

	return data

/obj/item/mecha_parts/mecha_equipment/cable_layer/proc/use_cable(amount)
	if(!cable || cable.amount<1)
		set_ready_state(TRUE)
		occupant_message("Cable depleted, [src] deactivated.")
		return FALSE
	if(cable.amount < amount)
		occupant_message("No enough cable to finish the task.")
		return FALSE
	cable.use(amount)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/cable_layer/proc/reset()
	last_piece = null

/obj/item/mecha_parts/mecha_equipment/cable_layer/proc/dismantleFloor(turf/new_turf)
	if(isfloorturf(new_turf))
		var/turf/simulated/floor/T = new_turf
		if(!istype(T, /turf/simulated/floor/plating))
			T.make_plating(TRUE)
	return !new_turf.intact

/obj/item/mecha_parts/mecha_equipment/cable_layer/proc/layCable(obj/mecha/M, atom/OldLoc, Dir, Forced = FALSE)
	var/turf/new_turf = get_turf(M)
	if(equip_ready || !istype(new_turf) || !dismantleFloor(new_turf))
		return reset()
	for(var/obj/structure/cable/LC in new_turf)		// check to make sure there's not a cable there already
		return reset()
	if(!use_cable(1))
		return reset()
	var/obj/structure/cable/NC = new(new_turf)
	NC.cable_color(CABLE_HEX_COLOR_RED)
	NC.update_icon(UPDATE_ICON_STATE)

	NC.mergeConnectedNetworks(NC)

	//NC.mergeConnectedNetworksOnTurf()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/extinguisher
	name = "extinguisher"
	desc = "Equipment for engineering exosuits. A rapid-firing high capacity fire extinguisher."
	icon_state = "mecha_exting"
	equip_cooldown = 1.5 SECONDS
	range = MECHA_MELEE | MECHA_RANGED
	module_type = MECH_EQUIPMENT_WORKING

/obj/item/mecha_parts/mecha_equipment/extinguisher/Initialize(mapload)
	create_reagents(1000)
	reagents.add_reagent(/datum/reagent/water, 1000)
	. = ..()

/obj/item/mecha_parts/mecha_equipment/extinguisher/action(atom/target, list/modifiers) //copypasted from extinguisher. TODO: Rewrite from scratch.
	if(!action_checks(target) || get_dist(chassis, target)>3)
		return FALSE

	if(istype(target, /obj/structure/reagent_dispensers/watertank) && get_dist(chassis,target) <= 1)
		var/obj/structure/reagent_dispensers/watertank/WT = target
		WT.reagents.trans_to(src, 1000)
		occupant_message(span_notice("Extinguisher refilled."))
		playsound(chassis, 'sound/effects/refill.ogg', 50, TRUE, -6)
	else
		if(reagents.total_volume > 0)
			playsound(chassis, 'sound/effects/extinguish.ogg', 75, TRUE, -3)
			var/direction = get_dir(chassis,target)
			var/turf/T = get_turf(target)
			var/turf/T1 = get_step(T,turn(direction, 90))
			var/turf/T2 = get_step(T,turn(direction, -90))

			var/list/the_targets = list(T, T1, T2)
			start_cooldown()
			water_effect(the_targets)

/obj/item/mecha_parts/mecha_equipment/extinguisher/proc/water_effect(list/the_targets)
	set waitfor = FALSE

	for(var/i in 0 to 5)
		var/obj/effect/particle_effect/water/water_effect = new (get_turf(chassis))

		if(!water_effect)
			return

		var/turf/my_target = pick(the_targets)
		var/datum/reagents/reagents = new (5)
		water_effect.reagents = reagents
		reagents.my_atom = water_effect
		reagents.trans_to(water_effect, 1)

		for(var/j in 0 to 3)
			if(QDELETED(water_effect) || !water_effect.reagents)
				return

			step_towards(water_effect, my_target)

			if(QDELETED(water_effect) || !water_effect.reagents)
				return

			var/turf/water_turf = get_turf(water_effect)
			if(!water_turf)
				continue

			water_effect.reagents.reaction(water_turf)
			for(var/atom/atom in water_turf)
				if(QDELETED(water_effect) || !water_effect.reagents)
					return
				water_effect.reagents.reaction(atom)
				if(isliving(atom)) //For extinguishing mobs on fire
					var/mob/living/living_mob = atom
					living_mob.ExtinguishMob()

			if(water_effect.loc == my_target)
				break

			sleep(2)

/obj/item/mecha_parts/mecha_equipment/extinguisher/on_reagent_change()
	return

/obj/item/mecha_parts/mecha_equipment/extinguisher/get_snowflake_data()
	return list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_EXTINGUISHER,
		"reagents" = reagents.total_volume,
		"total_reagents" = reagents.maximum_volume,
	)

/obj/item/mecha_parts/mecha_equipment/holowall
	name = "holowall module"
	desc = "Equipment for engineering exosuits. With it, you can build atmos holographic barriers."
	icon_state = "mecha_wholegen"
	energy_drain = 100
	equip_cooldown = 0.5 SECONDS
	range = MECHA_MELEE | MECHA_RANGED
	module_type = MECH_EQUIPMENT_WORKING
	var/max_barriers = 5
	var/list/barriers = list()
	var/creation_time = 0 //time to create a holosbarriers in deciseconds.
	var/holocreator_busy = FALSE //to prevent placing multiple holo barriers at once

/obj/item/mecha_parts/mecha_equipment/holowall/Destroy()
	QDEL_LIST(barriers)
	. = ..()

/obj/item/mecha_parts/mecha_equipment/holowall/action(atom/target, list/modifiers) //copypasted from extinguisher. TODO: Rewrite from scratch.
	if(!action_checks(target) || get_dist(chassis, target) > 5)
		return FALSE

	if(!is_faced_target(target))
		return FALSE

	var/turf/T = get_turf(target)
	var/obj/structure/holosign/barrier/atmos/H = locate() in T
	if(H)
		occupant_message(span_notice("You use [src] to deactivate [H]."))
		qdel(H)
	else
		if(!T.is_blocked_turf(exclude_mobs = TRUE)) //can't put holograms on a tile that has dense stuff
			if(holocreator_busy)
				occupant_message(span_notice("[src] is busy creating a hologram."))
				return FALSE
			if(length(barriers) >= max_barriers)
				occupant_message(span_notice("[src] is projecting at max capacity!"))
				return FALSE
			else
				playsound(loc, 'sound/machines/click.ogg', 20, TRUE)
				if(creation_time)
					holocreator_busy = TRUE
					if(!do_after_mecha(target, creation_time))
						holocreator_busy = FALSE
						return
					holocreator_busy = FALSE
					if(length(barriers) >= max_barriers)
						return
					if(T.is_blocked_turf(exclude_mobs = TRUE)) //don't try to sneak dense stuff on our tile during the wait.
						return
				H = new /obj/structure/holosign/barrier/atmos(T, src)
				chassis.use_power(energy_drain)
				occupant_message(span_notice("You create [H] with [src]."))
				start_cooldown()

/obj/item/mecha_parts/mecha_equipment/holowall/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_HOLO,
		"max_barriers" = max_barriers,
		"total_barriers" = length(barriers)
	)

	return data

/obj/item/mecha_parts/mecha_equipment/holowall/handle_ui_act(action, list/params)
	if(action == "remove_all")
		if(!length(barriers))
			return FALSE

		for(var/H in barriers)
			qdel(H)
		occupant_message(span_notice("You clear all active holobarriers."))
		return TRUE

	return FALSE

/obj/item/mecha_parts/mecha_equipment/eng_toolset
	name = "Engineering toolset"
	gender = MALE
	desc = "Оборудование инженерных экзоскелетов. Предоставляет набор качественных инструментов."
	icon_state = "mecha_toolset"
	item_state = "toolbox_green"
	lefthand_file = 'icons/goonstation/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/goonstation/mob/inhands/items_righthand.dmi'
	force = 10
	equip_cooldown = 1.5 SECONDS
	energy_drain = 100
	harmful = TRUE
	module_type = MECH_EQUIPMENT_WORKING
	var/list/items_list = newlist(/obj/item/screwdriver/cyborg, /obj/item/wrench/cyborg, /obj/item/weldingtool/experimental/mecha,
		/obj/item/crowbar/cyborg, /obj/item/wirecutters/cyborg, /obj/item/multitool/cyborg)
	var/obj/item/selected_item
	var/emag_item = /obj/item/kitchen/knife/combat/cyborg/mecha

/obj/item/mecha_parts/mecha_equipment/eng_toolset/Initialize(mapload)
	. = ..()
	for(var/obj/item/item as anything in items_list)
		ADD_TRAIT(item, TRAIT_NODROP, type)
		item.resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
		item.slot_flags = NONE
		item.w_class = WEIGHT_CLASS_HUGE
		item.materials = null
		item.tool_enabled = TRUE
	selected_item = pick(items_list)

/obj/item/mecha_parts/mecha_equipment/eng_toolset/get_snowflake_data()
	var/list/data = list(
		"snowflake_id" = MECHA_SNOWFLAKE_ID_TOOLSET,
		"selected_item" = selected_item.declent_ru(NOMINATIVE),
	)

	var/list/items = list()
	for(var/obj/item/cur_item as anything in items_list)
		items[cur_item.declent_ru(NOMINATIVE)] = cur_item.UID()
	data["items"] = items

	return data

/obj/item/mecha_parts/mecha_equipment/eng_toolset/handle_ui_act(action, list/params)
	if(action == "change_tool")
		var/obj/item/new_item = locateUID(params["selected_item"])
		if(!(new_item in items_list))
			return FALSE
		selected_item = new_item
		occupant_message("Switched to [selected_item]")
		return TRUE

	return FALSE

/obj/item/mecha_parts/mecha_equipment/eng_toolset/action(atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	selected_item.melee_attack_chain(chassis.occupant, target, modifiers)
	if(isliving(target))
		chassis.do_attack_animation(target)
		start_cooldown()
	chassis.use_power(energy_drain)

/obj/item/mecha_parts/mecha_equipment/eng_toolset/self_occupant_attack()
	radial_menu(chassis.occupant)

/obj/item/mecha_parts/mecha_equipment/eng_toolset/proc/check_menu(mob/living/carbon/user)
	return (user && chassis.occupant == user && user.stat != DEAD)

/obj/item/mecha_parts/mecha_equipment/eng_toolset/proc/radial_menu(mob/living/carbon/user)
	var/list/choices = list()
	for(var/obj/item/I as anything in items_list)
		choices["[I.name]"] = image(icon = I.icon, icon_state = I.icon_state)
	var/choice = show_radial_menu(user, chassis, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user))
	if(!check_menu(user))
		return
	var/obj/item/selected
	for(var/obj/item/item as anything in items_list)
		if(item.name == choice)
			selected = item
			break
	if(selected)
		extend(selected)

/obj/item/mecha_parts/mecha_equipment/eng_toolset/proc/extend(obj/item/selected)
	if(selected in items_list)
		selected_item = selected
		occupant_message("Switched to [selected_item]")

/obj/item/mecha_parts/mecha_equipment/eng_toolset/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	var/obj/item/emag_thing = new emag_item
	items_list.Add(emag_thing)
	ADD_TRAIT(emag_thing, TRAIT_NODROP, type)
	playsound(loc, SFX_SPARKS, 50, TRUE)
	user.visible_message(span_warning("Sparks fly out of [name]"), span_notice("You short out the safeties on [name]."))
	return TRUE

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/hydraulic_clamp::name)
		return ..()
	return alist(
		NOMINATIVE = "гидравлический захват",
		GENITIVE = "гидравлического захвата",
		DATIVE = "гидравлическому захвату",
		ACCUSATIVE = "гидравлический захват",
		INSTRUMENTAL = "гидравлическим захватом",
		PREPOSITIONAL = "гидравлическом захвате",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/cargo_upgrade/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/cargo_upgrade/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/cargo_upgrade::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль расширения грузового отсека",
		GENITIVE = "модуля расширения грузового отсека",
		DATIVE = "модулю расширения грузового отсека",
		ACCUSATIVE = "модуль расширения грузового отсека",
		INSTRUMENTAL = "модулем расширения грузового отсека",
		PREPOSITIONAL = "модуле расширения грузового отсека",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/rcd/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/rcd/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/rcd::name)
		return ..()
	return alist(
		NOMINATIVE = "встроенное УБС",
		GENITIVE = "встроенного УБС",
		DATIVE = "встроенному УБС",
		ACCUSATIVE = "встроенное УБС",
		INSTRUMENTAL = "встроенным УБС",
		PREPOSITIONAL = "встроенном УБС",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/mimercd/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/mimercd/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/mimercd::name)
		return ..()
	return alist(
		NOMINATIVE = "встроенное УБС мима",
		GENITIVE = "встроенного УБС мима",
		DATIVE = "встроенному УБС мима",
		ACCUSATIVE = "встроенное УБС мима",
		INSTRUMENTAL = "встроенным УБС мима",
		PREPOSITIONAL = "встроенном УБС мима",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/multimodule/atmos_module/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/multimodule/atmos_module/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/multimodule/atmos_module::name)
		return ..()
	return alist(
		NOMINATIVE = "модуль ATMOS",
		GENITIVE = "модуля ATMOS",
		DATIVE = "модулю ATMOS",
		ACCUSATIVE = "модуль ATMOS",
		INSTRUMENTAL = "модулем ATMOS",
		PREPOSITIONAL = "модуле ATMOS",
	)

/// Returns null for a renamed instance without explicit Russian forms, otherwise uses the type cache.
/obj/item/mecha_parts/mecha_equipment/eng_toolset/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mecha_parts/mecha_equipment/eng_toolset/get_ru_names()
	if(initial(name) != /obj/item/mecha_parts/mecha_equipment/eng_toolset::name)
		return ..()
	return alist(
		NOMINATIVE = "набор инженерных инструментов",
		GENITIVE = "набора инженерных инструментов",
		DATIVE = "набору инженерных инструментов",
		ACCUSATIVE = "набор инженерных инструментов",
		INSTRUMENTAL = "набором инженерных инструментов",
		PREPOSITIONAL = "наборе инженерных инструментов",
	)
