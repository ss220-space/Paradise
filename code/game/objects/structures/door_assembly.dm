/obj/structure/door_assembly
	name = "airlock assembly"
	icon = 'icons/obj/doors/airlocks/station/public.dmi'
	icon_state = "construction"
	density = TRUE
	max_integrity = 200
	cares_about_temperature = TRUE
	var/heat_resistance = 1000
	var/overlays_file = 'icons/obj/doors/airlocks/station/overlays.dmi'
	var/state = AIRLOCK_ASSEMBLY_NEEDS_WIRES
	var/mineral
	var/base_name = "шлюз"
	var/obj/item/airlock_electronics/airlock_electronics
	var/obj/item/access_control/access_electronics
	var/airlock_type = /obj/machinery/door/airlock //the type path of the airlock once completed
	var/glass_type = /obj/machinery/door/airlock/glass
	var/glass = 0 // 0 = glass can be installed. 1 = glass is already installed.
	var/created_name
	var/heat_proof_finished = 0 //whether to heat-proof the finished airlock
	var/previous_assembly = /obj/structure/door_assembly
	var/noglass = FALSE //airlocks with no glass version, also cannot be modified with sheets
	var/material_type = /obj/item/stack/sheet/metal
	var/material_amt = 4

/obj/structure/door_assembly/get_ru_names()
	return alist(
		NOMINATIVE = "сборка шлюза",
		GENITIVE = "сборки шлюза",
		DATIVE = "сборке шлюза",
		ACCUSATIVE = "сборку шлюза",
		INSTRUMENTAL = "сборкой шлюза",
		PREPOSITIONAL = "сборке шлюза",
	)

/obj/structure/door_assembly/Initialize(mapload)
	. = ..()
	update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)

/obj/structure/door_assembly/Destroy()
	QDEL_NULL(airlock_electronics)
	QDEL_NULL(access_electronics)
	return ..()

/obj/structure/door_assembly/examine(mob/user)
	. = ..()
	var/doorname = ""
	if(created_name)
		doorname = ", на ней написано: '[created_name]'"
	switch(state)
		if(AIRLOCK_ASSEMBLY_NEEDS_WIRES)
			if(anchored)
				. += span_notice("Анкерные болты <b>затянуты</b> на месте, но в сервисной панели не хватает <i>проводки</i>.")
			else
				. += span_notice("Сборка <b>сварена</b>, но анкерные болты <i>не затянуты</i>.")
		if(AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS)
			. += span_notice("Сервисная панель <b>подключена</b>, но слот для схемы <i>пуст</i>.")
		if(AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
			. += span_notice("Схема <b>слабо держится</b> в своём слоте, но сервисная панель <i>откручена и открыта</i>.")
			if(access_electronics)
				. += span_notice("Схема контроля доступа подключена к своему слоту.")
			else
				. += span_notice("Слот контроля доступа пуст.")
	if(!mineral && !glass && !noglass)
		. += span_notice("Есть <i>пустые</i> слоты для стеклянных окон и минеральных покрытий.")
	else if(!mineral && glass && !noglass)
		. += span_notice("Есть <i>пустые</i> слоты для минеральных покрытий.")
	else if(mineral && !glass && !noglass)
		. += span_notice("Есть <i>пустые</i> слоты для стеклянных окон.")
	else
		. += span_notice("табличка[doorname].")

/obj/structure/door_assembly/attack_hand(mob/living/carbon/human/user)
	if(user.a_intent == INTENT_HARM && ishuman(user) && (user.dna.species.obj_damage + user.physiology.punch_obj_damage > 0))
		add_fingerprint(user)
		user.changeNext_move(CLICK_CD_MELEE)
		attack_generic(user, user.dna.species.obj_damage + user.physiology.punch_obj_damage)
		return
	. = ..()

/obj/structure/door_assembly/attackby(obj/item/I, mob/user, params)
	if(is_pen(I))
		// The door assembly gets renamed to "Assembly - Foobar",
		// but the `t` returned from the proc is just "Foobar" without the prefix.
		var/new_name = rename_interactive(user, I)
		if(!isnull(new_name))
			created_name = new_name
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/stack/sheet))
		add_fingerprint(user)
		var/obj/item/stack/sheet/new_sheet = I
		if(noglass)	// yes it blocks all the sheets, dont ask why
			to_chat(user, span_warning("Вы не можете добавить [new_sheet.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]!"))
			return ATTACK_CHAIN_PROCEED
		if(glass || mineral)
			to_chat(user, span_warning("Эта [name] уже улучшена другим материалом!"))
			return ATTACK_CHAIN_PROCEED
		if((!istype(new_sheet , /obj/item/stack/sheet/rglass) && !istype(new_sheet, /obj/item/stack/sheet/glass)) && \
			!(new_sheet.sheettype && (istype(new_sheet, /obj/item/stack/sheet/mineral) || istype(new_sheet, /obj/item/stack/sheet/wood))))
			to_chat(user, span_warning("Этот материал несовместим с [declent_ru(INSTRUMENTAL)]!"))
			return ATTACK_CHAIN_PROCEED
		if(new_sheet.get_amount() < 2)
			to_chat(user, span_warning("Вам нужно как минимум два листа [new_sheet.declent_ru(GENITIVE)]!"))
			return ATTACK_CHAIN_PROCEED
		new_sheet.play_tool_sound(src)
		user.visible_message(
			span_notice("[user.declent_ru(NOMINATIVE)] добавляет [new_sheet.declent_ru(ACCUSATIVE)] в сборку шлюза."),
			span_notice("Вы начинаете устанавливать [new_sheet.declent_ru(ACCUSATIVE)] в сборку шлюза..."),
		)
		CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
		if(!do_after(user, 4 SECONDS * new_sheet.toolspeed * building_mod, src, category = DA_CAT_TOOL) || QDELETED(new_sheet) || glass || mineral)
			return ATTACK_CHAIN_PROCEED
		var/cached_sheettype = new_sheet.sheettype
		var/cached_name = new_sheet.name
		if(!new_sheet.use(2))
			to_chat(user, span_warning("В какой-то момент строительства вы потеряли немного материала. Убедитесь, что у вас есть два листа, прежде чем пытаться снова."))
			return ATTACK_CHAIN_PROCEED
		if(cached_sheettype)	// not glass
			to_chat(user, span_notice("Вы устанавливаете обшивку [cached_sheettype] в сборку шлюза."))
			var/assembly_path = text2path("/obj/structure/door_assembly/door_assembly_[cached_sheettype]")
			var/obj/structure/door_assembly/door_assembly = new assembly_path(loc)
			transfer_fingerprints_to(door_assembly)
			door_assembly.add_fingerprint(user)
			transfer_assembly_vars(src, door_assembly, TRUE)
			return ATTACK_CHAIN_BLOCKED_ALL
		to_chat(user, span_notice("Вы устанавливаете окна [cached_name] в сборку шлюза."))
		glass = TRUE
		if(new_sheet.type == /obj/item/stack/sheet/rglass)
			heat_proof_finished = TRUE //reinforced glass makes the airlock heat-proof
		update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	switch(state)
		if(AIRLOCK_ASSEMBLY_NEEDS_WIRES)
			if(!iscoil(I))
				return ..()
			add_fingerprint(user)
			var/obj/item/stack/cable_coil/coil = I
			if(!anchored)
				to_chat(user, span_warning("Сначала нужно закрепить сборку шлюза!"))
				return ATTACK_CHAIN_PROCEED
			if(coil.get_amount() < 1)
				to_chat(user, span_warning("Нужен один кусок кабеля, чтобы подключить сборку шлюза!"))
				return ATTACK_CHAIN_PROCEED
			coil.play_tool_sound(src)
			user.visible_message(
				span_notice("[user.declent_ru(NOMINATIVE)] подключа[PLUR_ET_YUT(user)] сборку шлюза."),
				span_notice("Вы начинаете подключать сборку шлюза..."),
			)
			CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
			if(!do_after(user, 4 SECONDS * coil.toolspeed * building_mod, src, category = DA_CAT_TOOL) || state != AIRLOCK_ASSEMBLY_NEEDS_WIRES || QDELETED(coil))
				return ATTACK_CHAIN_PROCEED
			if(!coil.use(1))
				to_chat(user, span_warning("В какой-то момент строительства вы потеряли немного кабеля. Убедитесь, что у вас есть один кусок, прежде чем пытаться снова."))
				return ATTACK_CHAIN_PROCEED
			to_chat(user, span_notice("Вы подключаете сборку шлюза."))
			state = AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS
			update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)
			return ATTACK_CHAIN_PROCEED_SUCCESS

		if(AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS)
			if(!istype(I, /obj/item/airlock_electronics))
				return ..()
			add_fingerprint(user)
			var/obj/item/airlock_electronics/new_circuit = I
			if(new_circuit.icon_state == "door_electronics_smoked")	// no time to change this now, FFS
				to_chat(user, span_warning("[I.declent_ru(NOMINATIVE)] не работает."))
				return ATTACK_CHAIN_PROCEED
			if(new_circuit.access_electronics)
				if(access_electronics)
					to_chat(user, span_warning("В сборке шлюза уже есть [access_electronics.declent_ru(NOMINATIVE)]."))
					return ATTACK_CHAIN_PROCEED
				if(new_circuit.access_electronics.obj_flags & EMAGGED)
					to_chat(user, span_warning("В [new_circuit.declent_ru(PREPOSITIONAL)] установлена неисправная [new_circuit.access_electronics.declent_ru(NOMINATIVE)]."))
					return ATTACK_CHAIN_PROCEED
			new_circuit.play_tool_sound(src)
			user.visible_message(
				span_notice("[user.declent_ru(NOMINATIVE)] начинает устанавливать электронику шлюза в сборку шлюза."),
				span_notice("Вы начинаете устанавливать электронику шлюза в сборку шлюза..."),
			)
			CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
			if(!do_after(user, 4 SECONDS * new_circuit.toolspeed * building_mod, src, category = DA_CAT_TOOL) || state != AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS || I.icon_state == "door_electronics_smoked" || (new_circuit.access_electronics && (access_electronics || new_circuit.access_electronics.obj_flags & EMAGGED)))
				return ATTACK_CHAIN_PROCEED
			if(!user.drop_transfer_item_to_loc(new_circuit, src))
				return ATTACK_CHAIN_PROCEED
			state = AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER
			QDEL_NULL(access_electronics)
			airlock_electronics = new_circuit
			var/feedback = "Вы устанавливаете электронику шлюза"
			if(new_circuit.access_electronics)
				feedback += " с прикреплённой к ней схемой контроля доступа"
				new_circuit.access_electronics.forceMove(src)
				access_electronics = new_circuit.access_electronics
				new_circuit.access_electronics = null
			to_chat(user, span_notice("[feedback]."))
			update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)
			return ATTACK_CHAIN_BLOCKED_ALL

		if(AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
			if(!istype(I, /obj/item/access_control))
				return ..()
			add_fingerprint(user)
			var/obj/item/access_control/control = I
			if(access_electronics)
				to_chat(user, span_warning("В сборке шлюза уже есть [access_electronics.declent_ru(NOMINATIVE)]."))
				return ATTACK_CHAIN_PROCEED
			if(control.obj_flags & EMAGGED)
				to_chat(user, span_warning("[DECLENT_RU_CAP(control, NOMINATIVE)] не работает."))
				return ATTACK_CHAIN_PROCEED
			control.play_tool_sound(src)
			user.visible_message(
				span_notice("[user.declent_ru(NOMINATIVE)] устанавлива[PLUR_ET_YUT(user)] электронику контроля доступа в сборку шлюза."),
				span_notice("Вы начинаете устанавливать электронику контроля доступа в сборку шлюза..."),
			)
			CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
			if(!do_after(user, 4 SECONDS * control.toolspeed * building_mod, src, category = DA_CAT_TOOL) || state != AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER || access_electronics || control.obj_flags & EMAGGED)
				return ATTACK_CHAIN_PROCEED
			if(!user.drop_transfer_item_to_loc(control, src))
				return ATTACK_CHAIN_PROCEED
			to_chat(user, span_notice("Вы устанавливаете электронику контроля доступа."))
			access_electronics = control
			return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/door_assembly/crowbar_act(mob/user, obj/item/I)
	if(state != AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message("[user.declent_ru(NOMINATIVE)] извлека[PLUR_ET_YUT(user)] электронику из сборки шлюза...", "Вы начинаете извлекать электронику из сборки шлюза...")
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || state != AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
		return
	to_chat(user, span_notice("Вы извлекаете электронику шлюза."))
	state = AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS
	name = "wired airlock assembly"

	if(!airlock_electronics)
		airlock_electronics = new /obj/item/airlock_electronics(loc)
	else
		airlock_electronics.forceMove(loc)
		airlock_electronics = null

	if(access_electronics)
		access_electronics.forceMove(loc)
		access_electronics = null

	update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)

/obj/structure/door_assembly/screwdriver_act(mob/user, obj/item/I)
	if(state != AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message("[user.declent_ru(NOMINATIVE)] заверша[PLUR_ET_YUT(user)] сборку шлюза...", \
							span_notice("Вы начинаете завершать сборку шлюза..."))
	. = TRUE
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || state != AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
		return
	to_chat(user, span_notice("Вы завершаете сборку шлюза."))
	var/obj/machinery/door/airlock/door
	if(glass)
		door = new glass_type(loc)
	else
		door = new airlock_type(loc)
	door.remove_shielding()
	door.setDir(dir)
	door.heat_proof = heat_proof_finished
	if(created_name)
		door.name = created_name
	else
		door.name = base_name
	door.previous_airlock = previous_assembly

	if(access_electronics?.shell)
		door.AddComponent( \
			/datum/component/shell, \
			unremovable_circuit_components = list(new /obj/item/circuit_component/airlock, new /obj/item/circuit_component/airlock_access_event), \
			capacity = SHELL_CAPACITY_LARGE, \
			shell_flags = SHELL_FLAG_ALLOW_FAILURE_ACTION|SHELL_FLAG_REQUIRE_ANCHOR \
		)

	door.airlock_electronics = airlock_electronics
	door.id_tag = airlock_electronics.id
	airlock_electronics.forceMove(door)
	airlock_electronics = null

	if(access_electronics)
		door.has_access_electronics = TRUE
		door.access_electronics = access_electronics
		door.unres_sides = access_electronics.unres_access_from
		door.req_access = access_electronics.selected_accesses
		door.check_one_access = access_electronics.one_access
		access_electronics.forceMove(door)
		access_electronics = null
	else
		door.has_access_electronics = FALSE

	door.update_appearance()
	qdel(src)

/obj/structure/door_assembly/wirecutter_act(mob/user, obj/item/I)
	if(state != AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message("[user.declent_ru(NOMINATIVE)] перереза[PLUR_ET_YUT(user)] провода сборки шлюза...", "Вы начинаете перерезать провода сборки шлюза...")
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || state != AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS)
		return
	to_chat(user, span_notice("Вы перерезаете провода сборки шлюза."))
	new/obj/item/stack/cable_coil(get_turf(user), 1)
	state = AIRLOCK_ASSEMBLY_NEEDS_WIRES
	update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)

/obj/structure/door_assembly/wrench_act(mob/user, obj/item/I)
	if(state != AIRLOCK_ASSEMBLY_NEEDS_WIRES)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(anchored)
		user.visible_message("[user.declent_ru(NOMINATIVE)] открепля[PLUR_ET_YUT(user)] сборку шлюза от пола...", "Вы начинаете откреплять сборку шлюза от пола...")
	else
		user.visible_message("[user.declent_ru(NOMINATIVE)] закрепля[PLUR_ET_YUT(user)] сборку шлюза на полу...", "Вы начинаете закреплять сборку шлюза на полу...")
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || state != AIRLOCK_ASSEMBLY_NEEDS_WIRES)
		return
	to_chat(user, span_notice("Вы [anchored ? "от" : "за"]крепляете сборку шлюза."))
	set_anchored(!anchored)

/obj/structure/door_assembly/welder_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(mineral)
		// damn wood
		var/mineral_path = (mineral == "wood") ? /obj/item/stack/sheet/wood : text2path("/obj/item/stack/sheet/mineral/[mineral]")
		visible_message(span_notice("[user.declent_ru(NOMINATIVE)] отварива[PLUR_ET_YUT(user)] обшивку [mineral] от [declent_ru(GENITIVE)]."),\
			span_notice("Вы начинаете отваривать обшивку [mineral] от [declent_ru(GENITIVE)]..."),\
			span_warning("Вы слышите сварку."))
		if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume))
			return
		to_chat(user, span_notice("Вы отвариваете обшивку [mineral]."))
		new mineral_path(loc, 2)
		var/obj/structure/door_assembly/PA = new previous_assembly(loc)
		transfer_assembly_vars(src, PA)
	else if(glass)
		visible_message(span_notice("[user.declent_ru(NOMINATIVE)] выварива[PLUR_ET_YUT(user)] стеклянную панель из [declent_ru(GENITIVE)]."),\
			span_notice("Вы начинаете вываривать стеклянную панель из [declent_ru(GENITIVE)]..."),\
			span_warning("Вы слышите сварку."))
		if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume))
			return
		to_chat(user, span_notice("Вы вывариваете стеклянную панель."))
		if(heat_proof_finished)
			new /obj/item/stack/sheet/rglass(loc)
			heat_proof_finished = FALSE
		else
			new /obj/item/stack/sheet/glass(loc)
		glass = FALSE
		update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)
	else if(!anchored)
		visible_message(span_warning("[user.declent_ru(NOMINATIVE)] разбира[PLUR_ET_YUT(user)] [declent_ru(ACCUSATIVE)]."), \
			span_notice("Вы начинаете разбирать [declent_ru(ACCUSATIVE)]..."),\
			span_warning("Вы слышите сварку."))
		if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume))
			return
		to_chat(user, span_notice("Вы разбираете сборку шлюза."))
		deconstruct(TRUE)

/obj/structure/door_assembly/update_overlays()
	. = ..()
	if(!glass)
		. += get_airlock_overlay("fill_construction", icon)
	else if(glass)
		. += get_airlock_overlay("glass_construction", overlays_file)
	. += get_airlock_overlay("panel_c[state+1]", overlays_file)

/obj/structure/door_assembly/update_name(updates = ALL)
	. = ..()
	name = ""
	switch(state)
		if(AIRLOCK_ASSEMBLY_NEEDS_WIRES)
			if(anchored)
				name = "secured "
		if(AIRLOCK_ASSEMBLY_NEEDS_ELECTRONICS)
			name = "wired "
		if(AIRLOCK_ASSEMBLY_NEEDS_SCREWDRIVER)
			name = "near finished "
	name += "[heat_proof_finished ? "heat-proofed " : ""][glass ? "window " : ""][base_name] assembly"

/obj/structure/door_assembly/proc/transfer_assembly_vars(obj/structure/door_assembly/source, obj/structure/door_assembly/target, previous = FALSE)
	target.glass = source.glass
	target.heat_proof_finished = source.heat_proof_finished
	target.created_name = source.created_name
	target.state = source.state
	target.anchored = source.anchored
	if(previous)
		target.previous_assembly = source.type
	if(airlock_electronics)
		target.airlock_electronics = source.airlock_electronics
		source.airlock_electronics.forceMove(target)
	if(access_electronics)
		target.access_electronics = source.access_electronics
		source.access_electronics.forceMove(target)
	target.update_appearance(UPDATE_NAME|UPDATE_OVERLAYS)
	qdel(source)

/obj/structure/door_assembly/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		var/turf/T = get_turf(src)
		if(!disassembled)
			material_amt = rand(2,4)
		new material_type(T, material_amt)
		if(glass)
			if(disassembled)
				if(heat_proof_finished)
					new /obj/item/stack/sheet/rglass(T)
				else
					new /obj/item/stack/sheet/glass(T)
			else
				new /obj/item/shard(T)
		if(mineral)
			var/mineral_path
			if(mineral == "wood")
				mineral_path = /obj/item/stack/sheet/wood
			else
				mineral_path = text2path("/obj/item/stack/sheet/mineral/[mineral]")
			new mineral_path(T, 2)
	qdel(src)

/obj/structure/door_assembly/temperature_expose(exposed_temperature, exposed_volume, base_structure_expose = FALSE)
	..()
	if(exposed_temperature > (T0C + heat_resistance))
		take_damage(round(exposed_volume / 100), BURN, 0, 0)
