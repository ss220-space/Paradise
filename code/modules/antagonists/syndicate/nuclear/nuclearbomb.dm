#define NUKE_INTACT 0
#define NUKE_COVER_OFF 1
#define NUKE_COVER_OPEN 2
#define NUKE_SEALANT_OPEN 3
#define NUKE_UNWRENCHED 4
#define NUKE_MOBILE 5
#define NUKE_CORE_EVERYTHING_FINE 6
#define NUKE_CORE_PANEL_EXPOSED 7
#define NUKE_CORE_PANEL_UNWELDED 8
#define NUKE_CORE_FULLY_EXPOSED 9

GLOBAL_VAR(bomb_set)

/obj/machinery/nuclearbomb
	name = "Nuclear Fission Explosive"
	desc = "Uh oh. RUN!!!!"
	icon_state = "nuclearbomb0"
	density = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | NO_MALF_EFFECT
	var/extended = FALSE
	var/lighthack = FALSE
	var/timeleft = 120
	var/timing = FALSE
	var/exploded = FALSE
	var/code
	var/yes_code = FALSE
	var/safety = TRUE
	var/obj/item/disk/nuclear/auth = null
	var/obj/item/nuke_core/plutonium/core = null
	var/removal_stage = NUKE_INTACT
	var/lastentered
	var/is_syndicate = FALSE
	use_power = NO_POWER_USE
	var/previous_level = ""
	var/datum/wires/nuclearbomb/wires = null
	///The same state removal stage is, until someone opens the panel of the nuke. This way we can have someone open the front of the nuke, while keeping track of where in the world we are on the anchoring bolts.
	var/anchor_stage = NUKE_INTACT
	///This is so that we can check if the internal components are sealed up properly when the outer hatch is closed.
	var/core_stage = NUKE_CORE_EVERYTHING_FINE
	///How many sheets of various metals we need to fix it
	var/sheets_to_fix = 5
	var/cinematic_type = STATION_NUKE

/obj/machinery/nuclearbomb/syndicate
	is_syndicate = TRUE
	cinematic_type = SYNDICATE_NUKE

/obj/machinery/nuclearbomb/syndicate/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/antagonist_critical_item, /datum/antagonist/nuclear_operative)

/obj/machinery/nuclearbomb/Initialize(mapload)
	. = ..()
	wires = new/datum/wires/nuclearbomb(src)
	previous_level = SSsecurity_level.get_current_level_as_text()
	GLOB.poi_list |= src
	core = new /obj/item/nuke_core/plutonium(src)
	STOP_PROCESSING(SSobj, core)
	ADD_TRAIT(core, TRAIT_BLOCK_RADIATION, UNIQUE_TRAIT_SOURCE(src)) //Let us not irradiate the vault by default.
	AddElement(/datum/element/high_value_item)
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/nuclearbomb/Destroy()
	SStgui.close_uis(wires)
	QDEL_NULL(wires)
	QDEL_NULL(core)
	GLOB.poi_list.Remove(src)
	return ..()

/obj/machinery/nuclearbomb/examine(mob/user)
	. = ..()
	if(check_rights(R_ADMIN, FALSE))
		. += span_notice("Код от боеголовки [GLOB.nuke_codes[type]].")
	if(!panel_open)
		. += span_notice("The outer panel is <b>screwed shut</b>.")
	switch(removal_stage)
		if(NUKE_INTACT)
			. += span_notice("The anchoring bolt covers are <b>welded shut</b>.")
		if(NUKE_COVER_OFF)
			. += span_notice("The cover plate is <b>pried into</b> place.")
		if(NUKE_COVER_OPEN)
			. += span_notice("The anchoring system sealant is <b>welded shut</b>.")
		if(NUKE_SEALANT_OPEN)
			. += span_notice("The bolts are <b>wrenched</b> in place.")
		if(NUKE_UNWRENCHED)
			. += span_notice("The device can be <b>pried off</b> its anchors.")
		if(NUKE_CORE_EVERYTHING_FINE)
			. += span_notice("The outer panel can be <b>pried open</b> or it can be <i>screwed</i> back on.")
		if(NUKE_CORE_PANEL_EXPOSED)
			. += span_notice("The outer plate can be fixed by <b>[sheets_to_fix] metal sheets</b>, while the inner core plate is <i>welded shut</i>.")
		if(NUKE_CORE_PANEL_UNWELDED)
			. += span_notice("The inner core plate can be <b>welded shut</b> or it can be <i>pried open</i>.")
		if(NUKE_CORE_FULLY_EXPOSED)
			. += span_notice("The inner core plate can be fixed by <b>[sheets_to_fix] titanium sheets</b>, [core ? "or the plutonium core can be <i>removed</i>" : "though the plutonium core is <i>missing</i>"].")

/obj/machinery/nuclearbomb/update_icon_state()
	icon_state = initial(icon_state)
	if(lighthack)
		return

	if(exploded)
		icon_state = "nuclearbomb3"
		return

	if(timing)
		icon_state = "nuclearbomb2"
		return

	if(!safety)
		icon_state = "nuclearbomb1"

/obj/machinery/nuclearbomb/update_overlays()
	. = ..()
	underlays.Cut()

	if(panel_open)
		. += mutable_appearance(icon, "npanel_open")

	if(!lighthack)
		underlays += emissive_appearance(icon, "nuclearbomb_lightmask", src)

/obj/machinery/nuclearbomb/process()
	if(timing)
		GLOB.bomb_set = TRUE // So long as there is one nuke timing, it means one nuke is armed.
		timeleft = max(timeleft - 2, 0) // 2 seconds per process()
		if(timeleft <= 0)
			INVOKE_ASYNC(src, PROC_REF(explode))
	return

/obj/machinery/nuclearbomb/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(istype(I, /obj/item/disk/nuclear))
		add_fingerprint(user)
		if(extended)
			if(!user.drop_transfer_item_to_loc(I, src))
				return ..()
			auth = I
			attack_hand(user)
			return ATTACK_CHAIN_BLOCKED_ALL

		to_chat(user, span_notice("You need to deploy [src] first."))
		return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/stack/sheet/mineral/titanium) && removal_stage == NUKE_CORE_FULLY_EXPOSED)
		add_fingerprint(user)
		var/obj/item/stack/stack = I
		if(stack.get_amount() < sheets_to_fix)
			to_chat(user, span_warning("You need at least [sheets_to_fix] sheets of titanium to repair [src]'s inner core plate!"))
			return ATTACK_CHAIN_PROCEED
		if(!do_after(user, 2 SECONDS, src, category = DA_CAT_TOOL) || removal_stage != NUKE_CORE_FULLY_EXPOSED || QDELETED(stack) || !stack.use(sheets_to_fix))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] repairs [src]'s inner core plate."),
			span_notice("You repair [src]'s inner core plate. The radiation is contained."),
		)
		removal_stage = NUKE_CORE_PANEL_UNWELDED
		if(core)
			STOP_PROCESSING(SSobj, core)
			ADD_TRAIT(core, TRAIT_BLOCK_RADIATION, UNIQUE_TRAIT_SOURCE(src))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/stack/sheet/metal) && removal_stage == NUKE_CORE_PANEL_EXPOSED)
		add_fingerprint(user)
		var/obj/item/stack/stack = I
		if(stack.get_amount() < sheets_to_fix)
			to_chat(user, span_warning("You need at least [sheets_to_fix] sheets  of metal to repair [src]'s outer core plate!"))
			return ATTACK_CHAIN_PROCEED
		if(!do_after(user, 2 SECONDS, src, category = DA_CAT_TOOL) || removal_stage != NUKE_CORE_PANEL_EXPOSED || QDELETED(stack) || !stack.use(sheets_to_fix))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] repairs [src]'s outer core plate."),
			span_notice("You repair [src]'s outer core plate."),
		)
		removal_stage = NUKE_CORE_EVERYTHING_FINE
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/nuke_core/plutonium) && removal_stage == NUKE_CORE_FULLY_EXPOSED)
		add_fingerprint(user)
		if(!do_after(user, 2 SECONDS, src, category = DA_CAT_TOOL) || removal_stage != NUKE_CORE_FULLY_EXPOSED)
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] puts [I] back in [src]."),
			span_notice("You put [I] back in [src]."),
		)
		core = I
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/disk/plantgene))
		add_fingerprint(user)
		to_chat(user, span_warning("You try to plant the disk, but despite rooting around, it won't fit! After you branch out to read the instructions, you find out where the problem stems from. You've been bamboo-zled, this isn't a nuclear disk at all!"))
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/machinery/nuclearbomb/crowbar_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(removal_stage == NUKE_COVER_OFF)
		user.visible_message("[user] starts forcing open the bolt covers on [src].", "You start forcing open the anchoring bolt covers with [I]...")
		if(!I.use_tool(src, user, 15, volume = I.tool_volume) || removal_stage != NUKE_COVER_OFF)
			return
		user.visible_message("[user] forces open the bolt covers on [src].", "You force open the bolt covers.")
		removal_stage = NUKE_COVER_OPEN
	if(removal_stage == NUKE_CORE_EVERYTHING_FINE)
		user.visible_message(span_notice("[user] starts removing [src]'s outer core plate..."), span_notice("You start removing [src]'s outer core plate..."))
		if(!I.use_tool(src, user, 40, volume = I.tool_volume) || removal_stage != NUKE_CORE_EVERYTHING_FINE)
			return
		user.visible_message(span_notice("[user] finishes removing [src]'s outer core plate."), span_notice("You finish removing [src]'s outer core plate."))
		new /obj/item/stack/sheet/metal(loc, 5)
		removal_stage = NUKE_CORE_PANEL_EXPOSED

	if(removal_stage == NUKE_CORE_PANEL_UNWELDED)
		user.visible_message(span_notice("[user] starts removing [src]'s inner core plate..."), span_notice("You start removing [src]'s inner core plate..."))
		if(!I.use_tool(src, user, 80, volume = I.tool_volume) || removal_stage != NUKE_CORE_PANEL_UNWELDED)
			return
		user.visible_message(span_notice("[user] finishes removing [src]'s inner core plate."), span_notice("You remove [src]'s inner core plate. You can see the core's green glow!"))
		removal_stage = NUKE_CORE_FULLY_EXPOSED
		new /obj/item/stack/sheet/mineral/titanium(loc, 5)
		if(core)
			START_PROCESSING(SSobj, core)
			REMOVE_TRAIT(core, TRAIT_BLOCK_RADIATION, UNIQUE_TRAIT_SOURCE(src))
	if(removal_stage == NUKE_UNWRENCHED)
		user.visible_message("[user] begins lifting [src] off of the anchors.", "You begin lifting the device off the anchors...")
		if(!I.use_tool(src, user, 80, volume = I.tool_volume) || removal_stage != NUKE_UNWRENCHED)
			return
		user.visible_message("[user] crowbars [src] off of the anchors. It can now be moved.", "You jam the crowbar under the nuclear device and lift it off its anchors. You can now move it!")
		set_anchored(FALSE)
		removal_stage = NUKE_MOBILE

/obj/machinery/nuclearbomb/wrench_act(mob/user, obj/item/I)
	if(!anchored)
		return
	if(removal_stage != NUKE_SEALANT_OPEN)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	user.visible_message("[user] begins unwrenching the anchoring bolts on [src].", "You begin unwrenching the anchoring bolts...")
	if(!I.use_tool(src, user, 50, volume = I.tool_volume) || removal_stage != NUKE_SEALANT_OPEN)
		return
	user.visible_message("[user] unwrenches the anchoring bolts on [src].", "You unwrench the anchoring bolts.")
	removal_stage = NUKE_UNWRENCHED

/obj/machinery/nuclearbomb/multitool_act(mob/user, obj/item/I)
	if(!panel_open)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	attack_hand(user)

/obj/machinery/nuclearbomb/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	if(auth || (istype(I, /obj/item/screwdriver/nuke)))
		if(!panel_open)
			panel_open = TRUE
			update_icon(UPDATE_OVERLAYS)
			to_chat(user, "You unscrew the control panel of [src].")
			anchor_stage = removal_stage
			removal_stage = core_stage
		else
			panel_open = FALSE
			update_icon(UPDATE_OVERLAYS)
			to_chat(user, "You screw the control panel of [src] back on.")
			core_stage = removal_stage
			removal_stage = anchor_stage
	else
		if(!panel_open)
			to_chat(user, "[src] emits a buzzing noise, the panel staying locked in.")
		if(panel_open == TRUE)
			panel_open = FALSE
			update_icon(UPDATE_OVERLAYS)
			to_chat(user, "You screw the control panel of [src] back on.")
			core_stage = removal_stage
			removal_stage = anchor_stage
		flick("nuclearbombc", src)

/obj/machinery/nuclearbomb/wirecutter_act(mob/user, obj/item/I)
	if(!panel_open)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	attack_hand(user)

/obj/machinery/nuclearbomb/welder_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(removal_stage == NUKE_INTACT)
		visible_message(span_notice("[user] starts cutting loose the anchoring bolt covers on [src]."),\
						span_notice("You start cutting loose the anchoring bolt covers with [I]..."),\
						span_warning("You hear welding."))
		if(!I.use_tool(src, user, 40, 5, volume = I.tool_volume) || removal_stage != NUKE_INTACT)
			return
		visible_message(span_notice("[user] cuts through the bolt covers on [src]."),\
						span_notice("You cut through the bolt cover."))
		removal_stage = NUKE_COVER_OFF
	if(removal_stage == NUKE_CORE_PANEL_UNWELDED)
		user.visible_message(span_notice("[user] starts welding [src]'s inner core plate..."), span_notice("You start welding [src]'s inner core plate..."))
		if(!I.use_tool(src, user, 40, 5, volume = I.tool_volume) || removal_stage != NUKE_CORE_PANEL_UNWELDED)
			return
		user.visible_message(span_notice("[user] finishes welding [src]'s inner core plate..."), span_notice("You finish welding [src]'s inner core plate..."))
		removal_stage = NUKE_CORE_PANEL_EXPOSED

	else if(removal_stage == NUKE_CORE_PANEL_EXPOSED)
		user.visible_message(span_notice("[user] starts unwelding [src]'s inner core plate..."), span_notice("You start unwelding [src]'s inner core plate..."))
		if(!I.use_tool(src, user, 40, 5, volume = I.tool_volume) || removal_stage != NUKE_CORE_PANEL_EXPOSED)
			return
		user.visible_message(span_notice("[user] finishes unwelding [src]'s inner core plate..."), span_notice("You finish unwelding [src]'s inner core plate..."))
		removal_stage = NUKE_CORE_PANEL_UNWELDED
	if(removal_stage == NUKE_COVER_OPEN)
		visible_message(span_notice("[user] starts cutting apart the anchoring system sealant on [src]."),\
						span_notice("You start cutting apart the anchoring system's sealant with [I]..."),\
						span_warning("You hear welding."))
		if(!I.use_tool(src, user, 40, 5, volume = I.tool_volume) || removal_stage != NUKE_COVER_OPEN)
			return
		visible_message(span_notice("[user] cuts apart the anchoring system sealant on [src]."),\
						span_notice("You cut apart the anchoring system's sealant."))
		removal_stage = NUKE_SEALANT_OPEN

/obj/machinery/nuclearbomb/attack_ghost(mob/user)
	attack_hand(user)

/obj/machinery/nuclearbomb/attack_hand(mob/user)
	if(..())
		return TRUE
	add_fingerprint(user)
	if(!panel_open)
		return ui_interact(user)
	if(removal_stage != NUKE_CORE_FULLY_EXPOSED || !core)
		return wires.Interact(user)
	if(timing) //removing the core is less risk then cutting wires, and doesnt take long, so we should not let crew do it while the nuke is armed. You can however get to it, without the special screwdriver, if you put the NAD in.
		to_chat(user, span_warning("[core] won't budge, metal clamps keep it in!"))
		return
	user.visible_message(span_notice("[user] starts to pull [core] out of [src]!"), span_notice("You start to pull [core] out of [src]!"))
	if(do_after(user, 5 SECONDS, src))
		user.visible_message(span_notice("[user] pulls [core] out of [src]!"), span_notice("You pull [core] out of [src]! Might want to put it somewhere safe."))
		core.forceMove(loc)
		core = null

/obj/machinery/nuclearbomb/ui_state(mob/user)
	return GLOB.physical_state

/obj/machinery/nuclearbomb/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "NuclearBomb", name)
		ui.open()

/obj/machinery/nuclearbomb/ui_data(mob/user)
	var/list/data = list()
	data["extended"] = extended
	data["authdisk"] = is_auth(user)
	data["diskname"] = auth ? auth.name : FALSE
	data["authcode"] = yes_code
	data["authfull"] = data["authdisk"] && data["authcode"]
	data["safe"] = safety ? "Safe" : "Engaged"
	data["time"] = timeleft
	data["timer"] = timing
	data["safety"] = safety
	data["anchored"] = anchored
	if(is_auth(user))
		if(yes_code)
			data["codemsg"] = "CLEAR CODE"
		else if(code)
			data["codemsg"] = "RE-ENTER CODE"
		else
			data["codemsg"] = "ENTER CODE"
	else
		data["codemsg"] = "-----"
	return data

/obj/machinery/nuclearbomb/proc/is_auth(mob/user)
	if(auth)
		return TRUE
	else if(user.can_admin_interact())
		return TRUE
	else
		return FALSE

/obj/machinery/nuclearbomb/ui_act(action, params)
	if(..())
		return
	. = TRUE
	if(exploded)
		return
	if(SSticker?.mode?.blob_stage == BLOB_STAGE_STORM)
		to_chat(usr, span_notice("Плотное облако спор не дает вам разглядеть кнопки на боеглоловке и что-либо с ней сделать."))
		return
	switch(action)
		if("deploy")
			if(removal_stage != NUKE_MOBILE)
				set_anchored(TRUE)
				visible_message(span_warning("With a steely snap, bolts slide out of [src] and anchor it to the flooring!"))
			else
				visible_message(span_warning("[src] makes a highly unpleasant crunching noise. It looks like the anchoring bolts have been cut."))
			if(!lighthack)
				flick("nuclearbombc", src)
			extended = TRUE
			return
		if("auth")
			if(auth)
				if(!usr.get_active_hand() && Adjacent(usr))
					auth.forceMove_turf()
					usr.put_in_hands(auth, ignore_anim = FALSE)
				else
					auth.forceMove(get_turf(src))
				yes_code = FALSE
				auth = null
			else
				var/obj/item/I = usr.get_active_hand()
				if(istype(I, /obj/item/disk/nuclear))
					usr.drop_transfer_item_to_loc(I, src)
					auth = I
			return
	if(!is_auth(usr)) // All requests below here require NAD inserted.
		return FALSE
	switch(action)
		if("code")
			if(yes_code) // Clear code
				code = null
				yes_code = FALSE
				return
			// If no code set, enter new one
			var/tempcode = tgui_input_number(usr, "Code", "Input Code", max_value = 999999)
			if(isnull(tempcode))
				return
			code = tempcode
			if(code == GLOB.nuke_codes[type])
				yes_code = TRUE
				code = null
			else
				code = "ERROR"
			return

	if(!yes_code) // All requests below here require both NAD inserted AND code correct
		return

	switch(action)
		if("toggle_anchor")
			if(removal_stage == NUKE_MOBILE)
				set_anchored(FALSE)
				visible_message(span_warning("[src] makes a highly unpleasant crunching noise. It looks like the anchoring bolts have been cut."))
			else if(isinspace())
				to_chat(usr, span_warning("There is nothing to anchor to!"))
				return FALSE
			else
				set_anchored(!anchored)
				if(anchored)
					visible_message(span_warning("With a steely snap, bolts slide out of [src] and anchor it to the flooring."))
				else
					visible_message(span_warning("The anchoring bolts slide back into the depths of [src]."))
			return
		if("set_time")
			var/time = tgui_input_number(usr, "Detonation time (seconds, min 120, max 600)", "Input Time", 120, 600, 120)
			if(isnull(time))
				return
			timeleft = time
		if("toggle_safety")
			safety = !(safety)
			if(safety)
				if(!is_syndicate)
					SSsecurity_level.set_level(previous_level)
				timing = FALSE
				GLOB.bomb_set = FALSE
			update_icon()
		if("toggle_armed")
			if(safety)
				to_chat(usr, span_notice("The safety is still on."))
				return
			if(!core)
				to_chat(usr, span_danger("[src]'s screen blinks red! There is no plutonium core in [src]!"))
				return
			if(isblobinfected(usr.mind))
				to_chat(usr, span_notice("Что-то внутри вас не дает вам это сделать."))
				return
			timing = !(timing)
			update_icon()
			if(timing)
				if(!safety)
					message_admins("[key_name_admin(usr)] engaged a nuclear bomb [ADMIN_JMP(src)]")
					if(!is_syndicate)
						SSsecurity_level.set_level(SEC_LEVEL_DELTA)
					GLOB.bomb_set = TRUE // There can still be issues with this resetting when there are multiple bombs. Not a big deal though for Nuke
					SSshuttle?.add_hostile_environment(src)
				else
					GLOB.bomb_set = TRUE
			else
				if(!is_syndicate)
					SSsecurity_level.set_level(previous_level)
				GLOB.bomb_set = FALSE
				SSshuttle?.remove_hostile_environment(src)

/obj/machinery/nuclearbomb/blob_act(obj/structure/blob/B)
	if(exploded)
		return
	if(timing)	//boom
		INVOKE_ASYNC(src, PROC_REF(explode))
		return
	//if no boom then we need to let the blob capture our nuke
	var/turf/T = get_turf(src)
	if(!T)
		return
	if(locate(/obj/structure/blob) in T)
		return
	var/obj/structure/blob/special/captured_nuke/N = new(T, B.overmind, src)
	N.overmind = B.overmind
	N.update_blob()

/obj/machinery/nuclearbomb/zap_act(power, zap_flags)
	. = ..()
	if(zap_flags & ZAP_MACHINE_EXPLOSIVE)
		qdel(src)//like the singulo, tesla deletes it. stops it from exploding over and over

/obj/machinery/nuclearbomb/proc/explode()
	if(safety)
		timing = FALSE
		update_icon()
		return
	exploded = TRUE
	yes_code = FALSE
	safety = TRUE
	update_icon()
	playsound(src,'sound/machines/alarm.ogg', 100, FALSE, 5)
	if(SSticker?.mode)
		SSticker.mode.explosion_in_progress = 1
	sleep(100)

	GLOB.enter_allowed = 0

	var/off_station = 0
	var/turf/bomb_location = get_turf(src)
	if(bomb_location && is_station_level(bomb_location.z))
		if(isspacearea(get_area(bomb_location)))
			off_station = 1
	else
		off_station = 2

	if(SSticker)
		var/obj/docking_port/mobile/syndie_shuttle = SSshuttle.getShuttle("syndicate")
		if(syndie_shuttle)
			SSticker.mode.syndies_didnt_escape = is_station_level(syndie_shuttle.z)
		SSticker.mode.nuke_off_station = off_station
		SSticker.station_explosion_cinematic(off_station, cinematic_type)
		if(SSticker.mode)
			SSticker.mode.explosion_in_progress = 0
			if(off_station == 1)
				to_chat(world, "<b>A nuclear device was set off, but the explosion was out of reach of the station!</b>")
			else if(off_station == 2)
				to_chat(world, "<b>A nuclear device was set off, but the device was not on the station!</b>")
			else
				to_chat(world, "<b>The station was destroyed by the nuclear blast!</b>")

			SSticker.mode.station_was_nuked = (off_station < 2)	//offstation==1 is a draw. the station becomes irradiated and needs to be evacuated.
															//kinda shit but I couldn't  get permission to do what I wanted to do.

			if(!SSticker.mode.check_finished())//If the mode does not deal with the nuke going off so just reboot because everyone is stuck as is
				SSticker.reboot_helper("Station destroyed by Nuclear Device.", "nuke - unhandled ending")
				return
	return

/obj/machinery/nuclearbomb/proc/reset_lighthack_callback()
	lighthack = !lighthack
	update_icon()

/obj/machinery/nuclearbomb/proc/reset_safety_callback()
	safety = !safety
	update_icon()
	if(safety == 1)
		if(!is_syndicate)
			SSsecurity_level.set_level(previous_level)
		visible_message(span_notice("The [src] quiets down."))
	else
		visible_message(span_notice("The [src] emits a quiet whirling noise!"))

#define NUCLEAR_DISK_SECURE_THRESHOLD 250 SECONDS
#define NUCLEAR_DISK_WEIGHT_INCREMENT 10

//==========DAT FUKKEN DISK===============
/obj/item/disk/nuclear
	name = "nuclear authentication disk"
	desc = "Better keep this safe."
	icon_state = "nucleardisk"
	max_integrity = 250
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 30, BIO = 0, FIRE = 100, ACID = 100)
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	var/fake = FALSE
	var/unrestricted = FALSE

/obj/item/disk/nuclear/unrestricted
	desc = "Seems to have been stripped of its safeties, you better not lose it."
	unrestricted = TRUE

/obj/item/disk/nuclear/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSobj, src)
	AddElement(/datum/element/high_value_item)
	AddElement(/datum/element/bed_tuckable, mapload, 6, -4, 90)

	if(!fake && !unrestricted)
		AddComponent(/datum/component/stationloving)
		AddComponent(/datum/component/keep_me_secure, CALLBACK(src, PROC_REF(secured_process)), CALLBACK(src, PROC_REF(unsecured_process)), 10)
		GLOB.poi_list |= src
	else
		// Ensure fake disks still have examine text, but dont actually do anything
		AddComponent(/datum/component/keep_me_secure)

/obj/item/disk/nuclear/Destroy()
	GLOB.poi_list -= src
	return ..()

/obj/item/disk/nuclear/proc/secured_process(last_move)
	var/turf/new_turf = get_turf(src)
	var/datum/event_meta/loneop = GLOB.lone_operative_meta
	if(istype(loneop) && prob(loneop.weight))
		loneop.weight = max(loneop.weight - NUCLEAR_DISK_WEIGHT_INCREMENT, 0)
		if(loneop.weight % (5 * NUCLEAR_DISK_WEIGHT_INCREMENT) == 0 && num_station_players() > 1)
			message_admins("[src] is secured (currently in [ADMIN_VERBOSEJMP(new_turf)]). The weight of Lone Operative is now [loneop.weight].")
		log_game("[src] being secured has reduced the weight of the Lone Operative event to [loneop.weight].")

/obj/item/disk/nuclear/proc/unsecured_process(last_move)
	var/turf/new_turf = get_turf(src)
	/// How comfy is our disk?
	var/disk_comfort_level = 0

	//Go through and check for items that make disk comfy
	for(var/obj/comfort_item in loc)
		if(istype(comfort_item, /obj/item/bedsheet) || istype(comfort_item, /obj/structure/bed))
			disk_comfort_level++

	if(last_move < world.time - NUCLEAR_DISK_SECURE_THRESHOLD && prob((world.time - NUCLEAR_DISK_SECURE_THRESHOLD - last_move) * 0.0001))
		var/datum/event_meta/loneop = GLOB.lone_operative_meta
		if(!istype(loneop))
			return
		loneop.weight += NUCLEAR_DISK_WEIGHT_INCREMENT
		if(loneop.weight % (5 * NUCLEAR_DISK_WEIGHT_INCREMENT) == 0 && num_station_players() > 1)
			if(disk_comfort_level >= 2)
				visible_message(span_notice("[src] sleeps soundly. Sleep tight, disky."))
			message_admins("[src] is unsecured in [ADMIN_VERBOSEJMP(new_turf)]. The weight of Lone Operative is now [loneop.weight].")
		log_game("[src] was left unsecured in [loc_name(new_turf)]. Weight of the Lone Operative event increased to [loneop.weight].")

/obj/item/disk/nuclear/examine(mob/user)
	. = ..()
	if(!fake)
		return

	if(isobserver(user) || HAS_MIND_TRAIT(user, TRAIT_DISK_VERIFIER))
		. += span_warning("The serial numbers on [src] are incorrect.")

/obj/item/disk/nuclear/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[DECLENT_RU_CAP(user, NOMINATIVE)] запускает протокол \"ДЕЛЬТА\"! Похоже, [DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся совершить самоубийство!"))
	playsound(src, 'sound/announcer/alarm/nuke_alarm.ogg', 50, -1, TRUE)
	for(var/i in 1 to 100)
		addtimer(CALLBACK(user, TYPE_PROC_REF(/atom, add_atom_colour), (i % 2)? COLOR_VIBRANT_LIME : COLOR_RED, ADMIN_COLOUR_PRIORITY), i)
	addtimer(CALLBACK(src, PROC_REF(manual_suicide), user), 101)
	return OBLITERATION

/obj/item/disk/nuclear/proc/manual_suicide(mob/living/user)
	user.remove_atom_colour(ADMIN_COLOUR_PRIORITY)
	user.visible_message(span_suicide("[DECLENT_RU_CAP(user, NOMINATIVE)] гибн[PLUR_ET_YUT(user)] от ядерного взрыва!"))

	var/turf/epicenter = get_turf(user)
	new /obj/effect/temp_visual/explosion(epicenter, 1, LIGHT_COLOR_LAVA, TRUE, FALSE)
	playsound(epicenter, SFX_EXPLOSION, 40, TRUE)
	for(var/mob/nearby_mob in range(5, epicenter))
		shake_camera(nearby_mob, 3, 3)
	user.gib()

#undef NUKE_INTACT
#undef NUKE_COVER_OFF
#undef NUKE_COVER_OPEN
#undef NUKE_SEALANT_OPEN
#undef NUKE_UNWRENCHED
#undef NUKE_MOBILE
#undef NUKE_CORE_EVERYTHING_FINE
#undef NUKE_CORE_PANEL_EXPOSED
#undef NUKE_CORE_PANEL_UNWELDED
#undef NUKE_CORE_FULLY_EXPOSED
#undef NUCLEAR_DISK_SECURE_THRESHOLD
#undef NUCLEAR_DISK_WEIGHT_INCREMENT
