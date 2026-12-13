#define AUTO_EJECT_DEAD (1<<0)
#define AUTO_EJECT_HEALTHY (1<<1)
#define OCCUPANT_PIXEL_BOUNCE_HIGH 28
#define OCCUPANT_PIXEL_BOUNCE_LOW 22

/obj/machinery/atmospherics/unary/cryo_cell
	name = "cryo cell"
	desc = "Медицинское устройство, представляющее из себя высокую капсулу, напичканную датчиками и сканерами. Судя по всему, она понижает температуру тела субъекта внутри."
	icon = 'icons/obj/machines/cryogenics.dmi'
	icon_state = "pod0"
	density = TRUE
	layer = ABOVE_WINDOW_LAYER
	resistance_flags = null
	interact_offline = 1
	max_integrity = 350
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 100, BOMB = 0, BIO = 100, FIRE = 30, ACID = 30)
	vent_movement = VENTCRAWL_CAN_SEE
	flags = PREVENT_CLICK_UNDER | IGNORE_TURF_PIXEL_OFFSET
	interaction_flags_mouse_drop = NEED_DEXTERITY
	var/temperature_archived
	var/mob/living/carbon/occupant
	/// A separate effect for the occupant, as you can't animate overlays reliably and constantly removing and adding overlays is spamming the subsystem.
	var/obj/effect/occupant_overlay
	var/obj/item/reagent_containers/cup/beaker
	/// Holds two bitflags, AUTO_EJECT_DEAD and AUTO_EJECT_HEALTHY. Used to determine if the cryo cell will auto-eject dead and/or completely health patients.
	var/auto_eject_prefs = NONE

	var/next_trans = 0
	var/current_heat_capacity = 50
	var/efficiency
	var/conduction_coefficient = 1

	var/running_bob_animation = 0 // This is used to prevent threads from building up if update_icons is called multiple times

/obj/machinery/atmospherics/unary/cryo_cell/get_ru_names()
	return alist(
		NOMINATIVE = "криогенная капсула",
		GENITIVE = "криогенной капсулы",
		DATIVE = "криогенной капсуле",
		ACCUSATIVE = "криогенную капсулу",
		INSTRUMENTAL = "криогенной капсулой",
		PREPOSITIONAL = "криогенной капсуле",
	)

/obj/machinery/atmospherics/unary/cryo_cell/power_change(forced = FALSE)
	..()
	if(stat & (BROKEN|NOPOWER))
		set_light_on(FALSE)
	else
		set_light(1.5, 1, LIGHT_COLOR_CYAN)

/obj/machinery/atmospherics/unary/cryo_cell/examine(mob/user)
	. = ..()
	if(occupant)
		if(occupant.is_dead())
			. += span_warning("Вы видите гуманоида внутри. Это [occupant.name]. [GEND_HE_SHE_CAP(occupant)] мертв[GEND_A_O_Y(occupant)]!")
		else
			. += span_notice("Вы видите гуманоида внутри. Это [occupant.name].")
	if(Adjacent(user))
		. += span_notice("Наведите курсор на пациента, зажмите <b>ЛКМ</b> и перетяните на [declent_ru(ACCUSATIVE)], чтобы поместить пациента внутрь.")

/obj/machinery/atmospherics/unary/cryo_cell/Initialize(mapload)
	. = ..()
	initialize_directions = dir
	component_parts = list()
	component_parts += new /obj/item/circuitboard/cryo_tube(null)
	component_parts += new /obj/item/stock_parts/matter_bin(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/cable_coil(null, 1)
	RefreshParts()

/obj/machinery/atmospherics/unary/cryo_cell/upgraded/Initialize(mapload)
	. = ..()
	component_parts = list()
	component_parts += new /obj/item/circuitboard/cryo_tube(null)
	component_parts += new /obj/item/stock_parts/matter_bin/super(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/cable_coil(null, 1)
	RefreshParts()

/obj/machinery/atmospherics/unary/cryo_cell/RefreshParts()
	var/C
	for(var/obj/item/stock_parts/matter_bin/M in component_parts)
		C += M.rating
	current_heat_capacity = 50 * C
	efficiency = C

/obj/machinery/atmospherics/unary/cryo_cell/atmos_init()
	..()
	if(node)
		return
	for(var/cdir in GLOB.cardinal)
		node = find_connecting(cdir)
		if(node)
			break

/obj/machinery/atmospherics/unary/cryo_cell/Destroy()
	QDEL_NULL(beaker)
	QDEL_NULL(occupant_overlay)
	return ..()

/obj/machinery/atmospherics/unary/cryo_cell/ex_act(severity, target)
	if(occupant)
		occupant.ex_act(severity, target)
	if(beaker)
		beaker.ex_act(severity, target)
	return ..()

/obj/machinery/atmospherics/unary/cryo_cell/handle_atom_del(atom/A)
	..()
	if(A == beaker)
		beaker = null
		updateUsrDialog()
	if(A == occupant)
		occupant = null
		updateUsrDialog()
		update_icon()

/obj/machinery/atmospherics/unary/cryo_cell/on_deconstruction()
	if(beaker)
		beaker.forceMove(drop_location())
		beaker = null

/obj/machinery/atmospherics/unary/cryo_cell/mouse_drop_receive(atom/movable/O, mob/living/user, params)
	if(O.loc == user) //no you can't pull things out of your ass
		return
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED)) //are you cuffed, dying, lying, stunned or other
		return
	if(get_dist(user, src) > 1 || get_dist(user, O) > 1 || user.contents.Find(src)) // is the mob anchored, too far away from you, or are you too far away from the source
		return
	if(!ismob(O)) //humans only
		return
	if(isanimal(O) || issilicon(O)) //animals and robutts dont fit
		return
	if(!ishuman(user) && !isrobot(user)) //No ghosts or mice putting people into the sleeper
		return
	if(user.loc==null) // just in case someone manages to get a closet into the blue light dimension, as unlikely as that seems
		return
	if(!isturf(user.loc) || !isturf(O.loc)) // are you in a container/closet/pod/etc?
		return
	if(occupant)
		balloon_alert(user, "внутри кто-то есть!")
		return
	var/mob/living/L = O
	if(!istype(L) || L.buckled)
		return
	if(L.abiotic())
		balloon_alert(user, "руки субъекта заняты!")
		return
	if(L.has_buckled_mobs()) //mob attached to us
		to_chat(user, span_warning("[L] не помест[PLUR_IT_YAT(L)]ся в [declent_ru(ACCUSATIVE)], пока на [GEND_ON_IN_HIM(L)] сидит слайм!"))
		return
	if(!put_mob(L))
		return
	if(L == user)
		visible_message("[user] начинает[PLUR_ET_YUT(user)] залезать в [declent_ru(ACCUSATIVE)].")
	else
		visible_message("[user] начина[PLUR_ET_YUT(user)] укладывать [L] в [declent_ru(ACCUSATIVE)].")
		add_attack_logs(user, L, "put into a cryo cell at [COORD(src)].", ATKLOG_ALL)
		if(user.pulling == L)
			user.stop_pulling()
	SStgui.update_uis(src)

/obj/machinery/atmospherics/unary/cryo_cell/process()
	..()
	if(!occupant)
		return

	if((auto_eject_prefs & AUTO_EJECT_DEAD) && occupant.stat == DEAD)
		auto_eject(AUTO_EJECT_DEAD)
		return
	if((auto_eject_prefs & AUTO_EJECT_HEALTHY) && occupant.stat != DEAD && !occupant.has_organic_damage() && !occupant.has_mutated_organs())
		auto_eject(AUTO_EJECT_HEALTHY)
		return

	if(on && air_contents)
		process_occupant()

	return TRUE

/obj/machinery/atmospherics/unary/cryo_cell/process_atmos(seconds)
	if(!node)
		return FALSE

	if(!on)
		return FALSE

	if(air_contents)
		temperature_archived = air_contents.temperature()
		heat_gas_contents()

	if(abs(temperature_archived-air_contents.temperature()) > 1)
		parent.update = TRUE

/obj/machinery/atmospherics/unary/cryo_cell/AllowDrop()
	return FALSE

/obj/machinery/atmospherics/unary/cryo_cell/relaymove(mob/user)
	if(user.stat)
		return
	go_out()
	return

/obj/machinery/atmospherics/unary/cryo_cell/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/cryo_cell/attack_hand(mob/user)
	if(..())
		return TRUE

	if(user == occupant)
		return

	if(panel_open)
		balloon_alert(usr, "техпанель открыта!")
		return

	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/atmospherics/unary/cryo_cell/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Cryo", "Криогенная капсула")
		ui.open()

/obj/machinery/atmospherics/unary/cryo_cell/ui_data(mob/user)
	var/list/data = list()
	data["isOperating"] = on
	data["hasOccupant"] = occupant ? TRUE : FALSE

	var/occupantData[0]
	if(occupant)
		occupantData["name"] = occupant.name
		occupantData["stat"] = occupant.stat
		var/mob/living/carbon/human/patient = occupant
		if(istype(patient) && patient.uses_field_trauma())
			occupantData["treatment"] = patient.field_treatment_readout()
		else
			occupantData["health"] = occupant.health
			occupantData["maxHealth"] = occupant.maxHealth
			occupantData["minHealth"] = HEALTH_THRESHOLD_DEAD
			occupantData["bruteLoss"] = occupant.getBruteLoss()
			occupantData["oxyLoss"] = occupant.getOxyLoss()
			occupantData["toxLoss"] = occupant.getToxLoss()
			occupantData["fireLoss"] = occupant.getFireLoss()
		occupantData["bodyTemperature"] = occupant.bodytemperature
	data["occupant"] = occupantData

	data["cellTemperature"] = round(air_contents.temperature())
	data["cellTemperatureStatus"] = "good"
	if(air_contents.temperature() > T0C) // if greater than 273.15 kelvin (0 celcius)
		data["cellTemperatureStatus"] = "bad"
	else if(air_contents.temperature() > TCRYO)
		data["cellTemperatureStatus"] = "average"

	data["isBeakerLoaded"] = beaker ? TRUE : FALSE
	data["beakerLabel"] = null
	data["beakerVolume"] = 0
	if(beaker)
		data["beakerLabel"] = DECLENT_RU_CAP(beaker, NOMINATIVE)
		if(beaker.reagents && length(beaker.reagents.reagent_list))
			for(var/datum/reagent/R in beaker.reagents.reagent_list)
				data["beakerVolume"] += R.volume

	data["auto_eject_healthy"] = (auto_eject_prefs & AUTO_EJECT_HEALTHY) ? TRUE : FALSE
	data["auto_eject_dead"] = (auto_eject_prefs & AUTO_EJECT_DEAD) ? TRUE : FALSE
	return data

/obj/machinery/atmospherics/unary/cryo_cell/ui_act(action, params)
	if(..() || usr == occupant)
		return
	if(stat & (NOPOWER|BROKEN))
		return

	. = TRUE
	switch(action)
		if("switchOn")
			on = TRUE
			update_icon()
		if("switchOff")
			on = FALSE
			update_icon()
		if("auto_eject_healthy_on")
			auto_eject_prefs |= AUTO_EJECT_HEALTHY
		if("auto_eject_healthy_off")
			auto_eject_prefs &= ~AUTO_EJECT_HEALTHY
		if("auto_eject_dead_on")
			auto_eject_prefs |= AUTO_EJECT_DEAD
		if("auto_eject_dead_off")
			auto_eject_prefs &= ~AUTO_EJECT_DEAD
		if("ejectBeaker")
			if(!beaker)
				return
			beaker.forceMove(get_step(loc, SOUTH))
			beaker = null
		if("ejectOccupant")
			if(!occupant || isslime(usr) || ispAI(usr))
				return
			add_attack_logs(usr, occupant, "ejected from cryo cell at [COORD(src)]", ATKLOG_ALL)
			go_out()
		else
			return FALSE

	add_fingerprint(usr)

/obj/machinery/atmospherics/unary/cryo_cell/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(exchange_parts(user, I))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(iscup(I))
		add_fingerprint(user)
		var/obj/item/reagent_containers/cup/glass = I
		if(beaker)
			balloon_alert(user, "слот для ёмкости занят!")
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(glass, src))
			return ..()
		beaker = glass
		add_attack_logs(user, null, "Added [glass] containing [glass.reagents.log_list()] to a cryo cell at [COORD(src)]")
		visible_message(span_notice("[user] вставля[PLUR_ET_YUT(user)] [glass] в [declent_ru(ACCUSATIVE)]."))
		balloon_alert(user, "ёмкость установлена")
		SStgui.update_uis(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/machinery/atmospherics/unary/cryo_cell/grab_attack(mob/living/grabber, atom/movable/grabbed_thing)
	. = TRUE
	if(grabber.grab_state < GRAB_AGGRESSIVE || !ismob(grabbed_thing))
		return .
	if(panel_open)
		balloon_alert(grabber, "техпанель открыта!")
		return .
	if(occupant)
		balloon_alert(grabber, "внутри кто-то есть!")
		return .
	if(grabbed_thing.has_buckled_mobs()) //mob attached to us
		to_chat(grabber, span_warning("[grabbed_thing] не помест[PLUR_IT_YAT(grabbed_thing)]ся в [declent_ru(ACCUSATIVE)], пока на [GEND_ON_IN_HIM(grabbed_thing)] сидит слайм!"))
		return .
	if(put_mob(grabbed_thing))
		return

/obj/machinery/atmospherics/unary/cryo_cell/crowbar_act(mob/user, obj/item/I)
	if(default_deconstruction_crowbar(user, I))
		return

/obj/machinery/atmospherics/unary/cryo_cell/screwdriver_act(mob/user, obj/item/I)
	if(occupant || on)
		balloon_alert(user, "машина работает!")
		return TRUE
	if(default_deconstruction_screwdriver(user, "pod0-o", "pod0", I))
		return TRUE

/obj/machinery/atmospherics/unary/cryo_cell/update_icon_state()
	icon_state = "pod[on]" //set the icon properly every time

/obj/machinery/atmospherics/unary/cryo_cell/update_overlays()
	. = ..()

	if(occupant_overlay)
		QDEL_NULL(occupant_overlay)

	if(!occupant)
		. += "lid[on]" //if no occupant, just put the lid overlay on, and ignore the rest
		return

	if(occupant)
		occupant_overlay = new(get_turf(src))
		occupant_overlay.icon = occupant.icon
		occupant_overlay.icon_state = occupant.icon_state
		occupant_overlay.overlays = occupant.overlays
		occupant_overlay.pixel_z = OCCUPANT_PIXEL_BOUNCE_LOW
		occupant_overlay.layer = layer + 0.01

		if(on)
			animate(occupant_overlay, time = 3 SECONDS, loop = -1, easing = QUAD_EASING, pixel_z = OCCUPANT_PIXEL_BOUNCE_HIGH)
			animate(time = 3 SECONDS, loop = -1, easing = QUAD_EASING, pixel_z = OCCUPANT_PIXEL_BOUNCE_LOW)

		. += mutable_appearance(icon = icon, icon_state = "lid[on]", layer = occupant_overlay.layer + 0.01)

/obj/machinery/atmospherics/unary/cryo_cell/proc/process_occupant()
	if(!on || air_contents.total_moles() < 10)
		return

	if(occupant)
		if(occupant.bodytemperature < T0C)
			var/stun_time = (max(5 / efficiency, (1 / occupant.bodytemperature) * 2000/efficiency)) STATUS_EFFECT_CONSTANT
			occupant.Sleeping(stun_time)
			occupant.Paralyse(stun_time)
			if(air_contents.get_gas(/datum/gas/oxygen) > 2)
				if(occupant.getOxyLoss())
					occupant.relieve_hypoxia(6)
			else
				occupant.relieve_hypoxia(1.2)
		if(beaker && next_trans == 0)
			var/proportion = 10 * min(1/beaker.volume, 1)
			var/volume = 10
			// Yes, this means you can get more bang for your buck with a beaker of SF vs a patch
			// But it also means a giant beaker of SF won't heal people ridiculously fast 4 cheap
			for(var/datum/reagent/reagent in beaker.reagents.reagent_list)
				if(!reagent.can_synth) //prevents from dupe blacklisted reagents as for emagged odysseus
					proportion = min(proportion, 1)
					volume = 1
			beaker.reagents.reaction(occupant, REAGENT_TOUCH, proportion)
			beaker.reagents.trans_to(occupant, 1, volume)
	next_trans++
	if(next_trans == 17)
		next_trans = 0

/obj/machinery/atmospherics/unary/cryo_cell/handle_internal_lifeform(mob/lifeform_inside_me, breath_request, datum/gas_mixture/environment)
	if(breath_request <= 0)
		return null

	//return breathable air
	var/datum/gas_mixture/air1 = air_contents
	var/breath_percentage = breath_request / air1.volume
	. = air1.remove(air1.total_moles() * breath_percentage)

	//update molar changes throughout the pipenet
	parent?.update = 1

/obj/machinery/atmospherics/unary/cryo_cell/proc/heat_gas_contents()
	if(!occupant)
		return
	var/cold_protection = 0
	var/temperature_delta = air_contents.temperature() - occupant.bodytemperature // The only semi-realistic thing here: share temperature between the cell and the occupant.

	if(ishuman(occupant))
		var/mob/living/carbon/human/H = occupant
		cold_protection = H.get_cold_protection(air_contents.temperature())

	if(abs(temperature_delta) > 1)
		var/air_heat_capacity = air_contents.heat_capacity()

		var/heat = (1 - cold_protection) * conduction_coefficient * temperature_delta * \
			(air_heat_capacity * current_heat_capacity / (air_heat_capacity + current_heat_capacity))

		air_contents.set_temperature(clamp(air_contents.temperature() - heat / air_heat_capacity, TCMB, INFINITY))
		occupant.adjust_bodytemperature(heat / current_heat_capacity, TCMB)
		if(ishuman(occupant))
			var/mob/living/carbon/human/humi = occupant
			humi.adjust_coretemperature(humi.bodytemperature - humi.coretemperature)

/obj/machinery/atmospherics/unary/cryo_cell/proc/go_out()
	if(!occupant)
		return
	var/turf/drop_loc = get_step(loc, SOUTH)	//this doesn't account for walls or anything, but i don't forsee that being a problem.
	occupant.forceMove(drop_loc)
	occupant.set_bodytemperature(occupant.get_body_temp_normal())
	if(ishuman(occupant))
		var/mob/living/carbon/human/humi = occupant
		humi.set_coretemperature(occupant.get_body_temp_normal())
	occupant = null
	update_icon(UPDATE_OVERLAYS)
	// eject trash the occupant dropped
	for(var/atom/movable/thing in (contents - component_parts - beaker))
		thing.forceMove(drop_loc)

/obj/machinery/atmospherics/unary/cryo_cell/force_eject_occupant(mob/target)
	go_out()

/// Called when either the occupant is dead and the AUTO_EJECT_DEAD flag is present, OR the occupant is alive, has no external damage, and the AUTO_EJECT_HEALTHY flag is present.
/obj/machinery/atmospherics/unary/cryo_cell/proc/auto_eject(eject_flag)
	on = FALSE
	go_out()
	switch(eject_flag)
		if(AUTO_EJECT_HEALTHY)
			playsound(loc, 'sound/machines/ding.ogg', 50, TRUE)
		if(AUTO_EJECT_DEAD)
			playsound(loc, 'sound/machines/buzz-sigh.ogg', 40)
	SStgui.update_uis(src)

/obj/machinery/atmospherics/unary/cryo_cell/proc/put_mob(mob/living/carbon/M)
	if(!istype(M))
		balloon_alert(usr, "невозможно!")
		return
	if(occupant)
		balloon_alert(usr, "внутри кто-то есть!")
		return
	if(M.abiotic())
		balloon_alert(usr, "руки субъекта заняты!")
		return
	if(!node)
		balloon_alert(usr, "не подключено!")
		return

	add_fingerprint(usr)
	if(M == usr)
		visible_message("[usr] начина[PLUR_ET_YUT(usr)] залезать в [declent_ru(ACCUSATIVE)].")
	else
		visible_message("[usr] начина[PLUR_ET_YUT(usr)] укладывать [M] в [declent_ru(ACCUSATIVE)].")

	if(!do_after(usr, 2 SECONDS, M))
		return

	M.forceMove(src)
	if(M.stat != DEAD && (M.medical_crisis() || M.IsSleeping()))
		to_chat(M, span_boldnotice("Вас окружает холодная жидкость. Кожа начинает замерзать."))
	occupant = M
	update_icon(UPDATE_OVERLAYS)
	M.ExtinguishMob()
	return TRUE

/obj/machinery/atmospherics/unary/cryo_cell/click_alt(mob/living/carbon/user)
	go_out()
	add_fingerprint(user)
	return CLICK_ACTION_SUCCESS

GAME_VERB_SRC(/obj/machinery/atmospherics/unary/cryo_cell, move_eject, oview(1), "Извлечь пациента", VERB_CATEGORY_HIDDEN)
	if(usr == occupant)//If the user is inside the tube...
		if(usr.stat == DEAD)
			return
		to_chat(usr, span_notice("Активация протокола аварийного извлечения. Время ожидания: одна минута."))
		sleep(60 SECONDS)
		if(!src || !usr || !occupant || (occupant != usr)) //Check if someone's released/replaced/bombed him already
			return
		go_out()//and release him from the eternal prison.
	else
		if(usr.default_can_use_topic(src) != UI_INTERACTIVE)
			return
		if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED)) //are you cuffed, dying, lying, stunned or other
			return
		add_attack_logs(usr, occupant, "Ejected from cryo cell at [COORD(src)]")
		go_out()
	add_fingerprint(usr)

/obj/machinery/atmospherics/unary/cryo_cell/narsie_act()
	go_out()
	new /obj/effect/gibspawner/generic(get_turf(loc)) //I REPLACE YOUR TECHNOLOGY WITH FLESH!
	color = "red"//force the icon to red
	light_color = COLOR_SOFT_RED

/obj/machinery/atmospherics/unary/cryo_cell/ratvar_act()
	go_out()
	new /obj/effect/decal/cleanable/blood/gibs/clock(get_turf(src))
	qdel(src)

/datum/data/function/proc/reset()
	return

/datum/data/function/proc/r_input(href, href_list, mob/user)
	return

/datum/data/function/proc/display()
	return

/obj/machinery/atmospherics/unary/cryo_cell/get_remote_view_fullscreens(mob/user)
	user.overlay_fullscreen("remote_view", /atom/movable/screen/fullscreen/impaired, 1)

/obj/machinery/atmospherics/unary/cryo_cell/update_remote_sight(mob/living/user)
	return //we don't see the pipe network while inside cryo.

/obj/machinery/atmospherics/unary/cryo_cell/can_see_pipes()
	return FALSE // you can't see the pipe network when inside a cryo cell.

#undef AUTO_EJECT_HEALTHY
#undef AUTO_EJECT_DEAD
#undef OCCUPANT_PIXEL_BOUNCE_HIGH
#undef OCCUPANT_PIXEL_BOUNCE_LOW

