#define LIGHTFLOOR_RADIAL_RADIUS 48

/turf/simulated/floor/light
	name = "light floor"
	light_range = 5
	icon_state = "light_on"
	floor_tile = /obj/item/stack/tile/light
	var/on = TRUE
	var/bulb_broken = FALSE
	var/state
	/// Currently selected light floor mode singleton (or initial typepath before Initialize).
	var/datum/lightfloor_mode/mode = /datum/lightfloor_mode/cyan
	/// Whether players can toggle the light by hand or change its mode with a multitool.
	var/can_modify_colour = TRUE
	/// Cached associative list of mode names to radial menu icon images.
	var/static/list/choices

/turf/simulated/floor/light/Initialize(mapload)
	. = ..()
	if(!isnull(state))
		if(state == 0)
			bulb_broken = TRUE
		else
			for(var/mode_name in GLOB.lightfloor_modes)
				var/datum/lightfloor_mode/floor_mode = GLOB.lightfloor_modes[mode_name]
				if(floor_mode.legacy_state == state)
					mode = floor_mode
					break
	if(ispath(mode))
		mode = GLOB.lightfloor_modes[initial(mode.name)]
	if(!LAZYLEN(choices))
		choices = list()
		for(var/mode_name in GLOB.lightfloor_modes)
			var/datum/lightfloor_mode/floor_mode = GLOB.lightfloor_modes[mode_name]
			choices[mode_name] = image(icon = icon, icon_state = floor_mode.icon_state)
	update_icon()

/turf/simulated/floor/light/broken_states()
	return list("light_broken")

/turf/simulated/floor/light/update_icon_state()
	if(!on || bulb_broken || !mode)
		set_light_on(FALSE)
		icon_state = "light_off"
		return

	icon_state = mode.icon_state
	set_light(light_range, null, mode.light_color, l_on = TRUE)

/turf/simulated/floor/light/BeforeChange()
	set_light_on(FALSE)
	return ..()

/turf/simulated/floor/light/attack_hand(mob/user)
	if(!can_modify_colour)
		return
	toggle_light(!on)

/turf/simulated/floor/light/attackby(obj/item/attacking_item, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(istype(attacking_item, /obj/item/light/bulb))
		if(!bulb_broken)
			to_chat(user, span_notice("Лампочка выглядит исправной, менять её не нужно."))
			return .
		if(!user.drop_transfer_item_to_loc(attacking_item, src))
			return .
		qdel(attacking_item)
		bulb_broken = FALSE
		var/datum/lightfloor_mode/default_mode = /datum/lightfloor_mode/cyan
		mode = GLOB.lightfloor_modes[initial(default_mode.name)]
		update_icon()
		to_chat(user, span_notice("Вы заменили лампочку."))
		return . | ATTACK_CHAIN_BLOCKED_ALL

/turf/simulated/floor/light/multitool_act(mob/user, obj/item/multitool)
	. = TRUE
	if(!can_modify_colour)
		return
	if(bulb_broken)
		to_chat(user, span_warning("Похоже, лампочка перегорела."))
		return

	var/choice = show_radial_menu(
		user,
		src,
		choices,
		radius = LIGHTFLOOR_RADIAL_RADIUS,
		require_near = TRUE,
		tooltips = TRUE,
		custom_check = CALLBACK(src, PROC_REF(check_menu), user, multitool),
	)
	if(!choice || !check_menu(user, multitool) || !can_modify_colour || bulb_broken)
		return

	var/datum/lightfloor_mode/new_mode = GLOB.lightfloor_modes[choice]
	if(!new_mode || new_mode == mode)
		return

	if(!multitool.use_tool(src, user, 0, volume = multitool.tool_volume))
		return

	mode = new_mode
	update_icon()

/// Validates that the floor tile, user, and active multitool remain valid while the radial menu is open.
/turf/simulated/floor/light/proc/check_menu(mob/user, obj/item/multitool)
	if(!istype(src, /turf/simulated/floor/light))
		return FALSE
	if(!user || !user.client || user.stat != CONSCIOUS || !Adjacent(user))
		return FALSE
	if(user.get_active_hand() != multitool || multitool.tool_behaviour != TOOL_MULTITOOL)
		return FALSE
	return TRUE

/turf/simulated/floor/light/proc/toggle_light(light)
	on = light
	update_icon()

/turf/simulated/floor/light/extinguish_light(force = FALSE)
	if(on)
		toggle_light(FALSE)
		visible_message(span_danger("[src] flickers and falls dark."))

/turf/simulated/floor/light/colour_cycle
	mode = /datum/lightfloor_mode/rainbow
	can_modify_colour = FALSE

/turf/simulated/floor/light/colour_cycle/dancefloor_a
	name = "dancefloor"
	desc = "Funky floor."
	mode = /datum/lightfloor_mode/dancefloor_a

/turf/simulated/floor/light/colour_cycle/dancefloor_b
	name = "dancefloor"
	desc = "Funky floor."
	mode = /datum/lightfloor_mode/dancefloor_b

/turf/simulated/floor/light/lavaland_air
	atmos_mode = ATMOS_MODE_EXPOSED_TO_ENVIRONMENT
	atmos_environment = LAVALAND_DEFAULT_ATMOS
	initial_gas_mix = null

/turf/simulated/floor/light/airless
	initial_gas_mix = AIRLESS_ATMOS

#undef LIGHTFLOOR_RADIAL_RADIUS
