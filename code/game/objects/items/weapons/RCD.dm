/obj/item/rcd
	name = "rapid-construction-device (RCD)"
	desc = "Устройство используемое для быстрого строительства и сноса стен, полов и шлюзов."
	icon = 'icons/obj/tools.dmi'
	icon_state = "rcd"
	righthand_file = 'icons/mob/inhands/tools_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/tools_lefthand.dmi'
	flags = CONDUCT
	item_flags = NOBLUDGEON|NO_MAT_REDEMPTION
	throwforce = 10
	throw_speed = 3
	throw_range = 5
	custom_price = PAYCHECK_CREW * 2
	materials = list(MAT_METAL = 30000)
	origin_tech = "engineering=4;materials=2"
	usesound = 'sound/items/deconstruct.ogg'
	req_access = list(ACCESS_ENGINE)
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 50)
	resistance_flags = FIRE_PROOF
	toolbox_radial_menu_compatibility = TRUE

	//RCD for the borgs or not?
	// If this is a borg RCD we use power instead of matter
	var/borg_rcd = FALSE
	// A multipler which is applied to matter amount checks by borg RCDs. A higher number means more power usage per RCD usage.
	var/power_use_multiplier = 160

	/// The spark system used to create sparks when the user interacts with the RCD.
	var/datum/effect_system/spark_spread/spark_system
	/// The current amount of matter stored.
	var/matter = NONE
	/// The max amount of matter that can be stored.
	var/max_matter = RCD_MATTER_100
	/// The RCD's current build mode.
	var/mode = RCD_MODE_TURF
	/// If the RCD can deconstruct reinforced walls.
	var/canRwall = FALSE
	/// Is the RCD's airlock access selection menu locked?
	var/locked = TRUE
	/// The current airlock type that will be build.
	var/door_type = /obj/machinery/door/airlock
	/// The name that newly build airlocks will receive.
	var/door_name = "Шлюз"
	/// If this is TRUE, any airlocks that gets built will require only ONE of the checked accesses. If FALSE, it will require ALL of them.
	var/one_access = TRUE
	/// Which airlock tab the UI is currently set to display.
	var/ui_tab = RCD_TAB_AIRLOCK_TYPE
	/// A list of access numbers which have been checked off by the user in the UI.
	var/list/selected_accesses = list()
	/// List of areas where we can't deconstruct stuff
	var/static/list/areas_blacklist = list(/area/lavaland/surface/outdoors/necropolis)
	/// An associative list of airlock type paths as keys, and their names as values.
	var/static/list/rcd_door_types = list()

	var/list/current_rcd_door_types = list()
	/// An associative list containing an airlock's name, type path, and image. For use with the UI.
	var/static/list/door_types_ui_list = list()

	var/list/current_door_types_ui_list = list()
	/// An associative list containing all station accesses. Includes their name and access number. For use with the UI.
	var/static/list/door_accesses_list = list()

	var/list/current_door_accesses_list = list()

	var/region_min = REGION_GENERAL
	var/region_max = REGION_COMMAND

	var/fulltile_window = TRUE // Do we place fulltile windows?
	var/window_type = /obj/structure/window/full/reinforced
	var/floor_type = /turf/simulated/floor/plating
	var/wall_type = /turf/simulated/wall
	var/firelock_type = /obj/machinery/door/firedoor
	var/matter_type = /obj/item/rcd_ammo
	var/matter_type_large = /obj/item/rcd_ammo/large

/obj/item/rcd/Initialize(mapload)
	. = ..()
	spark_system = new /datum/effect_system/spark_spread
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)
	GLOB.rcd_list += src

	if(!length(rcd_door_types))
		rcd_door_types = list(
			/obj/machinery/door/airlock = "Стандартный",
			/obj/machinery/door/airlock/glass = "Стандартный (Стеклянный)",
			/obj/machinery/door/airlock/command = "Командный",
			/obj/machinery/door/airlock/command/glass = "Командный (Стеклянный)",
			/obj/machinery/door/airlock/security = "Охрана",
			/obj/machinery/door/airlock/security/glass = "Охрана (Стеклянный)",
			/obj/machinery/door/airlock/engineering = "Инженерный",
			/obj/machinery/door/airlock/engineering/glass = "Инженерный (Стеклянный)",
			/obj/machinery/door/airlock/atmos = "Атмосферный",
			/obj/machinery/door/airlock/atmos/glass = "Атмосферный (Стеклянный)",
			/obj/machinery/door/airlock/mining = "Шахтёрский",
			/obj/machinery/door/airlock/mining/glass = "Шахтёрский (Стеклянный)",
			/obj/machinery/door/airlock/medical = "Медицинский",
			/obj/machinery/door/airlock/medical/glass = "Медицинский (Стеклянный)",
			/obj/machinery/door/airlock/research = "Исследовательский",
			/obj/machinery/door/airlock/research/glass = "Исследовательский (Стеклянный)",
			/obj/machinery/door/airlock/science = "Научный",
			/obj/machinery/door/airlock/science/glass = "Научный (Стеклянный)",
			/obj/machinery/door/airlock/maintenance = "Технический",
			/obj/machinery/door/airlock/maintenance/glass = "Технический (Стеклянный)",
			/obj/machinery/door/airlock/maintenance/external = "Внешний технический",
			/obj/machinery/door/airlock/maintenance/external/glass = "Внеш. техн. (Стеклянный)",
			/obj/machinery/door/airlock/external = "Внешний",
			/obj/machinery/door/airlock/external/glass = "Внешний (Стеклянный)",
			/obj/machinery/door/airlock/hatch = "Герметичный люк",
			/obj/machinery/door/airlock/maintenance_hatch = "Технический люк",
			/obj/machinery/door/airlock/freezer = "Холодильник",
		)
	if(!length(door_types_ui_list))
		for(var/type in rcd_door_types)
			door_types_ui_list += list(list(
				"name" = rcd_door_types[type],
				"type" = type,
				"image" = get_airlock_image(type)
			))
	if(!length(door_accesses_list))
		for(var/access in get_all_accesses())
			door_accesses_list += list(list(
				"name" = get_access_desc(access),
				"id" = access
			))

	current_rcd_door_types = rcd_door_types
	current_door_types_ui_list = door_types_ui_list
	current_door_accesses_list = door_accesses_list

/obj/item/rcd/examine(mob/user)
	. = ..()
	. += span_notice("Материи: [matter]/[max_matter] единиц.")
	. += span_notice("Режим: [mode].")

/obj/item/rcd/Destroy()
	QDEL_NULL(spark_system)
	GLOB.rcd_list -= src
	return ..()

/**
 * Creates and returns a base64 icon of the given `airlock_type`.
 *
 * This is used for airlock icon previews in the UI.
 *
 * Arugments:
 * * airlock_type - an airlock typepath.
 */
/obj/item/rcd/proc/get_airlock_image(airlock_type)
	var/obj/machinery/door/airlock/proto = new airlock_type(null)
	proto.icon_state = "closed"
	if(!proto.glass)
		proto.add_overlay("fill_closed")
	var/icon/I = getFlatIcon(proto, no_anim = TRUE)
	qdel(proto)
	return "[icon2base64(I)]"

/**
 * Runs a series of pre-checks before opening the radial menu to the user.
 *
 * Arguments:
 * * user - the mob trying to open the radial menu.
 */
/obj/item/rcd/proc/check_menu(mob/living/user)
	if(!istype(user))
		return FALSE
	if(user.incapacitated || !user.Adjacent(src))
		return FALSE
	return TRUE

/obj/item/rcd/attackby(obj/item/item, mob/user, params)
	if(rcd_reload(item, user))
		return ..()
	add_fingerprint(user)
	return ATTACK_CHAIN_BLOCKED_ALL

/obj/item/rcd/proc/rcd_reload(obj/item/item, mob/user)
	if(istype(item, /obj/item/rcd_ammo))
		if(matter >= max_matter)
			balloon_alert(user, "картридж не вместится!")
			return

		var/obj/item/rcd_ammo/rcd_ammo = item
		if(rcd_ammo.type == matter_type || rcd_ammo.type == matter_type_large)
			matter = min(matter + rcd_ammo.ammoamt, max_matter)
			qdel(rcd_ammo)
			playsound(loc, 'sound/machines/click.ogg', 50, TRUE)
			to_chat(user, span_notice("Материи в RCD [matter]/[max_matter] единиц."))
			return
		else
			balloon_alert(user, "картридж не подойдёт!")
			return

	else if(isstack(item))
		var/obj/item/stack/sheet = item
		if(sheet.matter_amount <= 0 || sheet.is_cyborg)
			balloon_alert(user, "материал не подойдёт!")
			return

		var/maxsheets = round((max_matter - matter) / sheet.matter_amount)
		if(maxsheets > 0)
			var/amount_to_use = min(sheet.amount, maxsheets)
			sheet.use(amount_to_use)
			matter += sheet.matter_amount * amount_to_use
			playsound(loc, 'sound/machines/click.ogg', 50, TRUE)
			to_chat(user, span_notice("Материи в RCD [matter]/[max_matter] единиц."))
			return

		balloon_alert(user, "материал не вместится!")
		return
	else
		return TRUE

/**
 * Creates and displays a radial menu to a user when they trigger the `attack_self` of the RCD.
 *
 * Arguments:
 * * user - the mob trying to open the RCD radial.
 */
/obj/item/rcd/proc/radial_menu(mob/user)
	if(!check_menu(user))
		return
	var/list/choices = list(
		RCD_MODE_AIRLOCK = image(icon = 'icons/obj/interface.dmi', icon_state = "airlock"),
		RCD_MODE_DECON = image(icon = 'icons/obj/interface.dmi', icon_state = "delete"),
		RCD_MODE_WINDOW = image(icon = 'icons/obj/interface.dmi', icon_state = "grillewindow"),
		RCD_MODE_TURF = image(icon = 'icons/obj/interface.dmi', icon_state = "wallfloor"),
		RCD_MODE_FIRELOCK = image(icon = 'icons/obj/interface.dmi', icon_state = "firelock"),
		RCD_MODE_UI = image(icon = 'icons/obj/interface.dmi', icon_state = "ui_interact")
	)
	choices -= mode // Get rid of the current mode, clicking it won't do anything.
	var/choice = show_radial_menu(user, src, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user))
	if(!check_menu(user))
		return
	switch(choice)
		if(RCD_MODE_AIRLOCK, RCD_MODE_DECON, RCD_MODE_WINDOW, RCD_MODE_TURF, RCD_MODE_FIRELOCK)
			mode = choice
		if(RCD_MODE_UI)
			ui_interact(user)
			return
		else
			return
	playsound(src, 'sound/effects/pop.ogg', 50, FALSE)
	to_chat(user, span_notice("Вы сменили режим RCD на: [choice]."))

/obj/item/rcd/attack_self(mob/user)
	//Change the mode // Oh I thought the UI was just for fucking staring at
	radial_menu(user)

/obj/item/rcd/attack_self_tk(mob/user)
	radial_menu(user)

/obj/item/rcd/click_alt(mob/user)
	add_fingerprint(user)
	ui_interact(user)
	return CLICK_ACTION_SUCCESS

/obj/item/rcd/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/rcd/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RCD", "Устройство быстрого строительства")
		ui.open()

/obj/item/rcd/ui_data(mob/user)
	var/list/data = list(
		"tab" = ui_tab,
		"mode" = mode,
		"locked" = locked,
		"matter" = matter,
		"door_type" = door_type,
		"door_name" = door_name,
		"one_access" = one_access,
		"selected_accesses" = selected_accesses,
		"modal" = ui_modal_data(src)
	)
	return data

/obj/item/rcd/ui_static_data(mob/user)
	var/list/data = list(
		"max_matter" = max_matter,
		"regions" = get_accesslist_static_data(region_min, region_max),
		"door_accesses_list" = current_door_accesses_list,
		"door_types_ui_list" = current_door_types_ui_list
	)
	return data

/obj/item/rcd/ui_act(action, list/params)
	if(..())
		return

	if(prob(20))
		spark_system.start()

	if(ui_act_modal(action, params))
		return TRUE

	. = TRUE
	switch(action)
		if("set_tab")
			var/tab = text2num(params["tab"])
			if(!(tab in list(RCD_TAB_AIRLOCK_TYPE, RCD_TAB_AIRLOCK_ACCESS)))
				return FALSE
			ui_tab = tab

		if("mode")
			var/new_mode = params["mode"]
			if(!(new_mode in list(RCD_MODE_TURF, RCD_MODE_AIRLOCK, RCD_MODE_DECON, RCD_MODE_WINDOW, RCD_MODE_FIRELOCK)))
				return FALSE
			mode = new_mode

		if("door_type")
			var/new_door_type = text2path(params["door_type"])
			if(!(new_door_type in current_rcd_door_types))
				message_admins("[span_warning("RCD Door HREF exploit")] attempted by [ADMIN_FULLMONTY(usr)]!")
				return FALSE
			door_type = new_door_type

		if("set_lock")
			if(!allowed(usr))
				to_chat(usr, span_warning("В доступе отказано."))
				return FALSE
			locked = params["new_lock"] == "lock" ? TRUE : FALSE

		if("set_one_access")
			one_access = params["access"] == "one" ? TRUE : FALSE

		if("set")
			var/access = text2num(params["access"])
			if(isnull(access))
				return
			if(access in selected_accesses)
				selected_accesses -= access
			else
				selected_accesses |= access

		if("grant_region")
			var/region = text2num(params["region"])
			if(isnull(region) || region < region_min || region > region_max)
				return
			selected_accesses |= get_region_accesses(region)

		if("deny_region")
			var/region = text2num(params["region"])
			if(isnull(region) || region < region_min || region > region_max)
				return
			selected_accesses -= get_region_accesses(region)

		if("clear_all")
			selected_accesses = list()

		if("grant_all")
			selected_accesses = get_all_accesses()

/**
 * Called in ui_act() to process modal actions
 *
 * Arguments:
 * * action - The action passed by tgui
 * * params - The params passed by tgui
 */
/obj/item/rcd/proc/ui_act_modal(action, list/params)
	. = TRUE
	switch(ui_modal_act(src, action, params))
		if(UI_MODAL_OPEN)
			ui_modal_input(src, "renameAirlock", "Введите новое название:", value = door_name, max_length = UI_MODAL_INPUT_MAX_LENGTH_NAME)
		if(UI_MODAL_ANSWER)
			var/answer = params["answer"]
			if(!answer)
				return
			door_name = sanitize(copytext(answer, 1, UI_MODAL_INPUT_MAX_LENGTH_NAME))
		else
			return FALSE

/obj/item/rcd/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	rcd_interact(interacting_with, user, mode)

/obj/item/rcd/interact_with_atom_secondary(atom/interacting_with, mob/living/user, list/modifiers)
	rcd_interact(interacting_with, user, RCD_MODE_DECON)
	return ITEM_INTERACT_SUCCESS

/obj/item/construction/rcd/handle_openspace_click(turf/target, mob/user, list/modifiers)
	interact_with_atom(target, user, modifiers)

/obj/item/rcd/proc/rcd_interact(atom/target, mob/user, rcd_mode)
	if(istype(target, /obj/item/rcd_ammo))
		rcd_reload(target, user)
		return
	var/area/check_area = get_area(target)
	if(check_area?.type in areas_blacklist)
		balloon_alert(user, "здесь не работает!")
		return FALSE
	target.rcd_act(user, src, rcd_mode)
	SStgui.update_uis(src)

/**
 * Called in each of the four build modes after an object is successfully built.
 *
 * Subtracts the amount of matter used from `matter`.
 *
 * Arguments:
 * * amount - the amount of matter that was used.
 */
/obj/item/rcd/proc/useResource(amount, mob/user)
	if(!borg_rcd)
		if(matter < amount)
			return FALSE
		matter -= amount
		SStgui.update_uis(src)
		return TRUE

	if(!isrobot(user))
		return FALSE

	var/mob/living/silicon/robot/R = user
	return R.cell.use(amount * power_use_multiplier)

/**
 * Called in each of the four build modes before an object gets build. Makes sure there is enough matter to build the object.
 *
 * Arguments:
 * * amount - an amount of matter to check for
 */
/obj/item/rcd/proc/checkResource(amount, mob/user)
	if(!borg_rcd)
		return matter >= amount

	if(!isrobot(user))
		return FALSE

	var/mob/living/silicon/robot/R = user
	return R.cell.charge >= (amount * power_use_multiplier)

/obj/item/rcd/borg
	canRwall = TRUE
	borg_rcd = TRUE

/obj/item/rcd/borg/syndicate
	power_use_multiplier = 80

/**
 * Called from malf AI's "detonate RCD" ability.
 *
 * Creates a delayed explosion centered around the RCD.
 */
/obj/item/rcd/proc/detonate_pulse()
	if(is_taipan(z) || is_admin_level(z)) //Защищает тайпан и админские Z-lvla от взрыва RCD
		return
	audible_message(
		span_danger("<b>[src] begins to vibrate and buzz loudly!</b>"),
		span_danger("<b>[src] begins vibrating violently!</b>")
	)
	// 5 seconds to get rid of it
	addtimer(CALLBACK(src, PROC_REF(detonate_pulse_explode)), 50)

/**
 * Called in `/obj/item/rcd/proc/detonate_pulse()` via callback.
 */
/obj/item/rcd/proc/detonate_pulse_explode()
	explosion(src, devastation_range = 0, heavy_impact_range = 0, light_impact_range = 3, flame_range = 1, adminlog = TRUE, cause = "AI detonate RCD")
	qdel(src)

/obj/item/rcd/preloaded
	matter = 100

/obj/item/rcd/combat
	icon_state = "combat-rcd"
	item_state = "combat_rcd"
	name = "combat RCD"
	max_matter = RCD_MATTER_500
	matter = RCD_MATTER_500
	canRwall = TRUE

/obj/item/rcd/combat/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/high_value_item)

/obj/item/rcd_ammo
	name = "compressed matter cartridge"
	desc = "Сильно сжатая материя для RCD."
	icon = 'icons/obj/weapons/ammo.dmi'
	icon_state = "rcd"
	righthand_file = 'icons/mob/inhands/tools_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/tools_lefthand.dmi'
	item_state = "rcdammo"
	origin_tech = "materials=3"
	materials = list(MAT_METAL=16000, MAT_GLASS=8000)
	var/ammoamt = 20

/obj/item/rcd_ammo/get_ru_names()
	 return alist(
		NOMINATIVE = "картридж сжатой материи",
		GENITIVE = "картриджа сжатой материи",
		DATIVE = "картриджу сжатой материи",
		ACCUSATIVE = "картридж сжатой материи",
		INSTRUMENTAL = "картриджем сжатой материи",
		PREPOSITIONAL = "картридже сжатой материи",
	)

/obj/item/rcd_ammo/large
	ammoamt = 100

/obj/item/rcd/mecha_ref
	abstract_type = /obj/item/rcd/mecha_ref
	name = "Mecha inner RCD"
	desc = "Вы не должены этого видеть, напишите баг-репорт."
	power_use_multiplier = 250
	var/obj/mecha/chassis = null
	/// Weakref to the mecha equipment module that owns this internal RCD.
	var/datum/weakref/holder_ref

/obj/item/rcd/mecha_ref/Destroy()
	var/obj/item/mecha_parts/mecha_equipment/rcd/holder = holder_ref?.resolve()
	if(holder)
		holder.rcd_holder = null
	holder_ref = null
	chassis = null
	return ..()

/obj/item/rcd/mecha_ref/useResource(amount, mob/user)
	if(!chassis)
		return
	chassis.spark_system.start()
	return chassis.use_power(power_use_multiplier)

/obj/item/rcd/mecha_ref/checkResource(amount, mob/user)
	if(!chassis || !chassis.cell)
		return 0
	return chassis.cell.charge >= power_use_multiplier
