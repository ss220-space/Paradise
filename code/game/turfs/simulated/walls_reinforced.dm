/turf/simulated/wall/r_wall
	name = "reinforced wall"
	desc = "Огромный кусок укреплённого металла, используемый для разделения помещений."
	icon = 'icons/turf/walls/reinforced_wall.dmi'
	icon_state = "r_wall-0"
	base_icon_state = "r_wall"
	explosion_block = 2
	damage_cap = 600
	max_temperature = 6000
	hardness = 10
	sheet_type = /obj/item/stack/sheet/plasteel
	sheet_amount = 1
	girder_type = /obj/structure/girder/reinforced
	can_dismantle_with_welder = FALSE
	rad_insulation = RAD_HEAVY_INSULATION
	var/d_state = RWALL_INTACT
	var/can_be_reinforced = TRUE

/turf/simulated/wall/r_wall/get_ru_names()
	return alist(
		NOMINATIVE = "укреплённая стена",
		GENITIVE = "укреплённой стены",
		DATIVE = "укреплённой стене",
		ACCUSATIVE = "укреплённую стену",
		INSTRUMENTAL = "укреплённой стеной",
		PREPOSITIONAL = "укреплённой стене",
	)

/turf/simulated/wall/r_wall/add_blob_consume_component()
	AddComponent(/datum/component/blob_turf_consuming, 3)

/turf/simulated/wall/r_wall/examine(mob/user)
	. = ..()
	switch(d_state)
		if(RWALL_INTACT)
			. += span_notice("Внешняя <b>решётка</b> полностью цела.")
		if(RWALL_SUPPORT_LINES)
			. += span_notice("Внешняя <i>решётка</i> перерезана, а опорные линии надёжно <b>прикручены</b> к внешней крышке.")
		if(RWALL_COVER)
			. += span_notice("Опорные линии <i>откручены</i>, а металлическая крышка <b>приварена</b> на место.")
		if(RWALL_CUT_COVER)
			. += span_notice("Металлическая крышка <i>прорезана</i> и <b>слабо держится</b> на каркасе.")
		if(RWALL_BOLTS)
			. += span_notice("Внешняя крышка <i>поддета и снята</i>, а болты, крепящие опорные стержни, <b>затянуты</b> на месте.")
		if(RWALL_SUPPORT_RODS)
			. += span_notice("Болты, крепящие опорные стержни, <i>ослаблены</i>, но всё ещё надёжно <b>приварены</b> к каркасу.")
		if(RWALL_SHEATH)
			. += span_notice("Опорные стержни <i>прорезаны</i>, а внешний кожух <b>слабо держится</b> на каркасе.")

/turf/simulated/wall/r_wall/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	add_fingerprint(user)

	if(d_state == RWALL_SUPPORT_LINES)
		if(!istype(I, /obj/item/stack/rods))
			to_chat(user, span_warning("Вам нужен один стержень, чтобы заменить внешнюю решётку."))
			return .
		var/obj/item/stack/rods/rods = I
		if(!rods.use(1))
			to_chat(user, span_warning("Вам нужен хотя бы один стержень, чтобы заменить внешнюю решётку."))
			return .
		d_state = RWALL_INTACT
		update_icon()
		to_chat(user, span_notice("Вы заменяете внешнюю решётку."))
		return .|ATTACK_CHAIN_SUCCESS

	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(d_state != RWALL_INTACT)
		if(!istype(I, /obj/item/stack/sheet/metal))
			to_chat(user, span_warning("Вам нужны листы металла, чтобы починить повреждения."))
			return .
		var/obj/item/stack/sheet/metal/metal = I
		if(metal.get_amount() < d_state)
			to_chat(user, span_warning("Вам нужно как минимум [d_state] лист[DECL_0_A_OV(d_state)] металла, чтобы починить повреждения."))
			return .
		to_chat(user, span_notice("Вы начинаете латать стену [metal.declent_ru(INSTRUMENTAL)]..."))
		if(!do_after(user, max(2 SECONDS * d_state, 10 SECONDS) * metal.toolspeed * building_mod, src, category = DA_CAT_TOOL, max_interact_count = 1) || d_state == RWALL_INTACT || QDELETED(metal))
			return .
		if(!metal.use(d_state))
			to_chat(user, span_warning("В какой-то момент ремонта вы потеряли немного металла, или состояние стены изменилось. Убедитесь, что у вас есть [d_state] лист[DECL_0_A_OV(d_state)] металла, прежде чем пытаться снова."))
			return .
		d_state = RWALL_INTACT
		update_icon()
		QUEUE_SMOOTH_NEIGHBORS(src)
		to_chat(user, span_notice("Вы устраняете последние повреждения."))
		return .|ATTACK_CHAIN_SUCCESS

	if(istype(I, /obj/item/stack/sheet/plasteel))
		var/obj/item/stack/sheet/plasteel/plasteel = I
		if(!can_be_reinforced)
			to_chat(user, span_notice("Стена уже покрыта!"))
			return .
		to_chat(user, span_notice("Вы начинаете наносить на стену дополнительный слой покрытия [plasteel.declent_ru(INSTRUMENTAL)]..."))
		if(!do_after(user, 4 SECONDS * plasteel.toolspeed * building_mod, src, category = DA_CAT_TOOL, max_interact_count = 1) || d_state != RWALL_INTACT || QDELETED(plasteel))
			return .
		if(!plasteel.use(2))
			to_chat(user, span_warning("У вас недостаточно [plasteel.declent_ru(GENITIVE)] для этого!"))
			return .
		to_chat(user, span_notice("Вы наносите на стену дополнительный слой покрытия."))
		ChangeTurf(/turf/simulated/wall/r_wall/coated)
		update_icon()
		QUEUE_SMOOTH_NEIGHBORS(src)
		can_be_reinforced = FALSE
		return .|ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/wall/r_wall/welder_act(mob/user, obj/item/I)
	if(reagents?.get_reagent_amount(/datum/reagent/thermite) && I.use_tool(src, user, volume = I.tool_volume))
		thermitemelt(user)
		return TRUE
	if(!(d_state in list(RWALL_COVER, RWALL_SUPPORT_RODS, RWALL_CUT_COVER)))
		return ..()
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(d_state == RWALL_COVER)
		to_chat(user, span_notice("Вы начинаете прорезать металлическую крышку..."))
		if(I.use_tool(src, user, 6 SECONDS * building_mod, volume = I.tool_volume) && d_state == RWALL_COVER)
			d_state = RWALL_CUT_COVER
			to_chat(user, span_notice("Вы с силой нажимаете на крышку, и она отходит."))
	else if(d_state == RWALL_SUPPORT_RODS)
		to_chat(user, span_notice("Вы начинаете прорезать опорные стержни..."))
		if(I.use_tool(src, user, 10 SECONDS * building_mod, volume = I.tool_volume) && d_state == RWALL_SUPPORT_RODS)
			d_state = RWALL_SHEATH
	else if(d_state == RWALL_CUT_COVER)
		to_chat(user, span_notice("Вы начинаете приваривать металлическую крышку обратно к каркасу..."))
		if(I.use_tool(src, user, 6 SECONDS * building_mod, volume = I.tool_volume) && d_state == RWALL_CUT_COVER)
			to_chat(user, span_notice("Металлическая крышка надёжно приварена к каркасу."))
			d_state = RWALL_COVER
	update_icon()

/turf/simulated/wall/r_wall/crowbar_act(mob/user, obj/item/I)
	if(!(d_state in list(RWALL_CUT_COVER, RWALL_SHEATH, RWALL_BOLTS)))
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	switch(d_state)
		if(RWALL_CUT_COVER)
			to_chat(user, span_notice("Вы изо всех сил пытаетесь поддеть крышку..."))
			if(!I.use_tool(src, user, 10 SECONDS * building_mod, volume = I.tool_volume) || d_state != RWALL_CUT_COVER)
				return
			d_state = RWALL_BOLTS
			to_chat(user, span_notice("Вы поддеваете и снимаете крышку."))
		if(RWALL_SHEATH)
			to_chat(user, span_notice("Вы изо всех сил пытаетесь поддеть внешний кожух..."))
			if(!I.use_tool(src, user, 10 SECONDS * building_mod, volume = I.tool_volume))
				return
			if(dismantle_wall())
				to_chat(user, span_notice("Вы поддеваете и снимаете внешний кожух."))

		if(RWALL_BOLTS)
			to_chat(user, span_notice("Вы начинаете поддевать крышку, чтобы вернуть её на место..."))
			playsound(src, I.usesound, 100, TRUE)
			if(!I.use_tool(src, user, 2 SECONDS * building_mod, volume = I.tool_volume) || d_state != RWALL_BOLTS)
				return
			d_state = RWALL_CUT_COVER
			to_chat(user, span_notice("Металлическая крышка возвращена на место."))
	update_icon()

/turf/simulated/wall/r_wall/screwdriver_act(mob/user, obj/item/I)
	if(d_state != RWALL_SUPPORT_LINES && d_state != RWALL_COVER)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	var/state_check = d_state
	if(d_state == RWALL_SUPPORT_LINES)
		to_chat(user, span_notice("Вы начинаете освобождать опорные линии..."))
	else
		to_chat(user, span_notice("Вы начинаете закреплять опорные линии..."))
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || state_check != d_state)
		return
	if(d_state == RWALL_SUPPORT_LINES)
		d_state = RWALL_COVER
		to_chat(user, span_notice("Вы освобождаете опорные линии."))
	else
		d_state = RWALL_SUPPORT_LINES
		to_chat(user, span_notice("Опорные линии закреплены."))
	update_icon()

/turf/simulated/wall/r_wall/wirecutter_act(mob/user, obj/item/I)
	if(d_state != RWALL_INTACT)
		return
	. = TRUE
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 1 SECONDS * building_mod, volume = I.tool_volume))
		return
	d_state = RWALL_SUPPORT_LINES
	update_icon()
	new /obj/item/stack/rods(src)
	to_chat(user, span_notice("Вы перерезаете внешнюю решётку."))

/turf/simulated/wall/r_wall/wrench_act(mob/user, obj/item/I)
	if(d_state != RWALL_BOLTS && d_state != RWALL_SUPPORT_RODS)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	var/state_check = d_state
	if(d_state == RWALL_BOLTS)
		to_chat(user, span_notice("Вы начинаете ослаблять анкерные болты, крепящие опорные стержни к их каркасу..."))
	else
		to_chat(user, span_notice("Вы начинаете затягивать болты, крепящие опорные стержни к их каркасу..."))
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || state_check != d_state)
		return
	if(d_state == RWALL_BOLTS)
		d_state = RWALL_SUPPORT_RODS
		to_chat(user, span_notice("Вы вынимаете болты, крепящие опорные стержни."))
	else
		d_state = RWALL_BOLTS
		to_chat(user, span_notice("Вы затягиваете болты, крепящие опорные стержни."))
	update_icon()

/turf/simulated/wall/r_wall/try_decon(obj/item/I, mob/user, params)
	if(d_state != RWALL_COVER && d_state != RWALL_SUPPORT_RODS)	//Plasma cutter only works in the deconstruction steps!
		return FALSE
	if(!iswelder(I))
		return FALSE
	CALCULATE_SKILL_MOD(user, BUILDING_SPEED_MOD, building_mod)
	if(d_state == RWALL_COVER)
		to_chat(user, span_notice("Вы начинаете прорезать металлическую крышку..."))
		if(!I.use_tool(src, user, 4 SECONDS * building_mod, volume = I.tool_volume) || d_state != RWALL_COVER)
			return FALSE
		d_state = RWALL_CUT_COVER
		update_icon()
		to_chat(user, span_notice("Вы с силой нажимаете на крышку, и она отходит."))
		return TRUE
	to_chat(user, span_notice("Вы начинаете прорезать опорные стержни..."))
	if(!I.use_tool(src, user, 7 SECONDS * building_mod, volume = I.tool_volume) || d_state != RWALL_SUPPORT_RODS)
		return FALSE
	d_state = RWALL_SHEATH
	update_icon()
	return TRUE

/turf/simulated/wall/r_wall/try_destroy(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/pickaxe/drill/diamonddrill))
		to_chat(user, span_notice("Вы начинаете бурить стену..."))

		if(do_after(user, 80 SECONDS * I.toolspeed, src, category = DA_CAT_TOOL, max_interact_count = 1)) // Diamond drill has 0.25 toolspeed, so 200
			to_chat(user, span_notice("Ваша дрель пробивает последний слой укреплённой обшивки."))
			dismantle_wall()
		return TRUE

	if(istype(I, /obj/item/pickaxe/drill/jackhammer))
		to_chat(user, span_notice("Вы начинаете дезинтегрировать стену..."))
		var/obj/item/pickaxe/drill/jackhammer/jh = I
		if(do_after(user, 100 SECONDS * jh.wall_toolspeed, src, category = DA_CAT_TOOL, max_interact_count = 1)) // Jackhammer has 0.1 toolspeed, so 100
			to_chat(user, span_notice("Ваш звуковой отбойный молоток дезинтегрирует укреплённую обшивку."))
			dismantle_wall()
		return TRUE

	if(istype(I, /obj/item/twohanded/required/pyro_claws))
		to_chat(user, span_notice("Вы начинаете плавить стену..."))
		if(do_after(user, 15 SECONDS * I.toolspeed, src, category = DA_CAT_TOOL, max_interact_count = 1)) // claws has 0.5 toolspeed, so 7.5 seconds
			to_chat(user, span_notice("Вы плавите укреплённую обшивку с помощью [I.declent_ru(GENITIVE)]."))
			dismantle_wall()
		return TRUE

/turf/simulated/wall/r_wall/wall_singularity_pull(current_size)
	if(current_size >= STAGE_FIVE)
		if(prob(30))
			dismantle_wall()

/turf/simulated/wall/r_wall/update_icon_state()
	if(d_state)
		icon_state = "r_wall-d-[d_state]"
		smooth = NONE
		clear_smooth_overlays()
	else
		smooth = SMOOTH_BITMASK
		QUEUE_SMOOTH(src)

/turf/simulated/wall/r_wall/devastate_wall()
	new sheet_type(src, sheet_amount)
	new /obj/item/stack/sheet/metal(src, 2)

/turf/simulated/wall/r_wall/rcd_deconstruct_act(mob/user, obj/item/rcd/our_rcd)
	if(!our_rcd.canRwall)
		balloon_alert(user, "нельзя деконструировать!")
		return RCD_NO_ACT
	. = ..()
