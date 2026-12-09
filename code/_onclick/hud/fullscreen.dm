/mob/proc/overlay_fullscreen(category, type, severity)
	var/atom/movable/screen/fullscreen/screen = screens[category]
	if(!screen || screen.type != type)
		// needs to be recreated
		clear_fullscreen(category, FALSE)
		screens[category] = screen = new type()
	else if((!severity || severity == screen.severity) && (!client || screen.screen_loc != "CENTER-7,CENTER-7" || screen.view == client.view))
		// doesn't need to be updated
		return screen

	screen.icon_state = "[initial(screen.icon_state)][severity]"
	screen.severity = severity
	if(client && screen.should_show_to(src))
		screen.update_for_view(client.view)
		client.screen += screen
		for(var/mob/dead/observer/observe as anything in inventory_observers)
			if(!observe.client)
				observe.handle_when_autoobserve_move()
				LAZYREMOVE(inventory_observers, observe)
				continue
			observe.overlay_fullscreen(category, type, severity)

	if(screen.needs_offsetting)
		SET_PLANE_EXPLICIT(screen, PLANE_TO_TRUE(screen.plane), src)

	return screen

/mob/proc/clear_fullscreen(category, animated = 10)
	var/atom/movable/screen/fullscreen/screen = screens[category]
	if(!screen)
		return

	screens -= category

	if(animated)
		animate(screen, alpha = 0, time = animated)
		addtimer(CALLBACK(src, PROC_REF(clear_fullscreen_after_animate), screen), animated, TIMER_CLIENT_TIME)
	else
		if(client)
			client.screen -= screen
		qdel(screen)

	for(var/mob/dead/observer/observe as anything in inventory_observers)
		if(!observe.client)
			observe.handle_when_autoobserve_move()
			LAZYREMOVE(inventory_observers, observe)
			continue
		observe.clear_fullscreen(category, animated)

/mob/proc/clear_fullscreen_after_animate(atom/movable/screen/fullscreen/screen)
	if(client)
		client.screen -= screen
		for(var/mob/dead/observer/observe as anything in inventory_observers)
			if(!observe.client)
				observe.handle_when_autoobserve_move()
				LAZYREMOVE(inventory_observers, observe)
				continue
			observe.client.screen -= screen
	qdel(screen)

/mob/proc/clear_fullscreens()
	for(var/category in screens)
		clear_fullscreen(category)

/datum/hud/proc/reload_fullscreen()
	if(mymob.client)
		var/atom/movable/screen/fullscreen/screen
		var/list/screens = mymob.screens
		for(var/category in screens)
			screen = screens[category]
			if(screen.should_show_to(mymob))
				screen.update_for_view(mymob.client.view)
				mymob.client.screen |= screen

				for(var/mob/dead/observer/observe in mymob.inventory_observers)
					if(!observe.client)
						observe.handle_when_autoobserve_move()
						LAZYREMOVE(mymob.inventory_observers, observe)
						continue
					observe.client.screen |= screen
			else
				mymob.client.screen -= screen

				for(var/mob/dead/observer/observe in mymob.inventory_observers)
					if(!observe.client)
						observe.handle_when_autoobserve_move()
						LAZYREMOVE(mymob.inventory_observers, observe)
						continue
					observe.client.screen -= screen

/mob/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	if(!same_z_layer)
		relayer_fullscreens()

/mob/proc/relayer_fullscreens()
	var/turf/our_lad = get_turf(src)
	var/offset = GET_TURF_PLANE_OFFSET(our_lad)
	for(var/category, value in screens)
		var/atom/movable/screen/fullscreen/screen = value
		if(screen.needs_offsetting)
			screen.plane = GET_NEW_PLANE(initial(screen.plane), offset)

/atom/movable/screen/fullscreen
	icon = 'icons/mob/screen_full.dmi'
	icon_state = "default"
	screen_loc = "CENTER-7,CENTER-7"
	layer = FULLSCREEN_LAYER
	plane = FULLSCREEN_PLANE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/view = 7
	var/severity = 0
	var/show_when_dead = FALSE
	var/needs_offsetting = TRUE

/atom/movable/screen/fullscreen/proc/update_for_view(client_view)
	if(screen_loc == "CENTER-7,CENTER-7" && view != client_view)
		var/list/actualview = getviewsize(client_view)
		view = client_view
		transform = matrix(actualview[1]/FULLSCREEN_OVERLAY_RESOLUTION_X, 0, 0, 0, actualview[2]/FULLSCREEN_OVERLAY_RESOLUTION_Y, 0)

/atom/movable/screen/fullscreen/proc/should_show_to(mob/mymob)
	if(!show_when_dead && mymob.stat == DEAD)
		return FALSE
	return TRUE

/atom/movable/screen/fullscreen/Destroy()
	severity = 0
	return ..()

/atom/movable/screen/fullscreen/brute
	icon_state = "brutedamageoverlay"
	layer = UI_DAMAGE_LAYER

/atom/movable/screen/fullscreen/oxy
	icon_state = "oxydamageoverlay"
	layer = UI_DAMAGE_LAYER

/atom/movable/screen/fullscreen/crit
	icon_state = "passage"
	layer = CRIT_LAYER

/atom/movable/screen/fullscreen/blind
	icon_state = "blackimageoverlay"
	layer = BLIND_LAYER

/atom/movable/screen/fullscreen/impaired
	icon_state = "impairedoverlay"

/atom/movable/screen/fullscreen/flash
	icon = 'icons/mob/screen_gen.dmi'
	screen_loc = "WEST,SOUTH to EAST,NORTH"
	icon_state = "flash"

/atom/movable/screen/fullscreen/flash/noise
	icon_state = "noise"

/atom/movable/screen/fullscreen/revenant
	icon_state = "passage"
	color = "#1d0029ff"

/atom/movable/screen/fullscreen/high
	icon_state = "druggy"
	plane = LIGHTING_PLANE
	layer = LIGHTING_ABOVE_ALL + 1 //Infinity plus one (not actually)
	blend_mode = BLEND_MULTIPLY

/atom/movable/screen/fullscreen/high/update_for_view(client_view)

	animate(src, flags = ANIMATION_END_NOW) //Stop all animations.

	. = ..()

	color = COLOR_MATRIX_IDENTITY //We convert it early to avoid a sudden weird jitter.
	alpha = 0

	animate(src, alpha = 255, time = 5 SECONDS) //Fade in.

	addtimer(CALLBACK(src, PROC_REF(start_hue_rotation)), 5 SECONDS)

/atom/movable/screen/fullscreen/high/proc/start_hue_rotation()
	animate(src, color = color_matrix_rotate_hue(1), loop = -1, time = 2 SECONDS) //Start the loop.
	var/step_precision = 18 //Larger is more precise rotations.
	for(var/current_step in 1 to (step_precision - 1)) //We do the -1 here because 360 == 0 when it comes to angles.
		animate(
			color = color_matrix_rotate_hue(current_step * 360 / step_precision),
			time = 2 SECONDS,
		)

/atom/movable/screen/fullscreen/payback
	icon_state = "payback"
	show_when_dead = TRUE

/atom/movable/screen/fullscreen/cinematic_backdrop
	icon = 'icons/mob/screen_gen.dmi'
	screen_loc = "WEST,SOUTH to EAST,NORTH"
	icon_state = "flash"
	plane = SPLASHSCREEN_PLANE
	layer = CINEMATIC_LAYER
	color = "#000000"
	show_when_dead = TRUE

/atom/movable/screen/fullscreen/curse
	icon_state = "curse"
	layer = CURSE_LAYER

/atom/movable/screen/fullscreen/bloody_screen
	icon_state = "bloody_screen"
	layer = BLOODY_SCREEN_LAYER

/atom/movable/screen/fullscreen/lighting_backdrop
	icon = 'icons/mob/screen_gen.dmi'
	icon_state = "flash"
	screen_loc = "WEST,SOUTH to EAST,NORTH"
	plane = LIGHTING_PLANE
	layer = LIGHTING_ABOVE_ALL
	blend_mode = BLEND_OVERLAY
	show_when_dead = TRUE
	needs_offsetting = FALSE

//Provides darkness to the back of the lighting plane
/atom/movable/screen/fullscreen/lighting_backdrop/lit
	invisibility = INVISIBILITY_LIGHTING
	layer = BACKGROUND_LAYER+21
	color = "#000"

//Provides whiteness in case you don't see lights so everything is still visible
/atom/movable/screen/fullscreen/lighting_backdrop/unlit
	layer = BACKGROUND_LAYER+20

/atom/movable/screen/fullscreen/see_through_darkness
	icon_state = "nightvision"
	plane = LIGHTING_PLANE
	layer = LIGHTING_ABOVE_ALL
	blend_mode = BLEND_ADD
	show_when_dead = TRUE

/atom/movable/screen/fullscreen/fog
	icon = 'icons/mob/screen_fog.dmi'
	icon_state = "fog"
	color = "#FF0000"

/// An effect which tracks the cursor's location on the screen
/atom/movable/screen/fullscreen/cursor_catcher
	icon_state = "fullscreen_blocker" // Fullscreen semi transparent icon
	plane = HUD_PLANE
	mouse_opacity = MOUSE_OPACITY_ICON
	default_click = TRUE
	/// The mob whose cursor we are tracking.
	var/mob/owner
	/// Client view size of the scoping mob.
	var/list/view_list
	/// Pixel x relative to the hovered tile we send to the scope component.
	var/given_x
	/// Pixel y relative to the hovered tile we send to the scope component.
	var/given_y
	/// The turf we send to the scope component.
	var/turf/given_turf
	/// Mouse parameters, for calculation.
	var/mouse_params

/// Links this up with a mob
/atom/movable/screen/fullscreen/cursor_catcher/proc/assign_to_mob(mob/owner)
	src.owner = owner
	view_list = getviewsize(owner.client.view)
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_move))
	RegisterSignal(owner, COMSIG_VIEWDATA_UPDATE, PROC_REF(on_viewdata_update))
	calculate_params()

/// Update when the mob we're assigned to has moved
/atom/movable/screen/fullscreen/cursor_catcher/proc/on_move(atom/source, atom/oldloc, dir, forced)
	SIGNAL_HANDLER

	if(!given_turf)
		return
	var/x_offset = source.loc.x - oldloc.x
	var/y_offset = source.loc.y - oldloc.y
	given_turf = locate(given_turf.x + x_offset, given_turf.y + y_offset, given_turf.z)

/// Update when our screen size changes
/atom/movable/screen/fullscreen/cursor_catcher/proc/on_viewdata_update(datum/source, view)
	SIGNAL_HANDLER

	view_list = getviewsize(view)

/atom/movable/screen/fullscreen/cursor_catcher/MouseEntered(location, control, params)
	. = ..()
	MouseMove(location, control, params)
	if(usr == owner)
		calculate_params()

/atom/movable/screen/fullscreen/cursor_catcher/MouseMove(location, control, params)
	if(usr != owner)
		return
	mouse_params = params

/atom/movable/screen/fullscreen/cursor_catcher/proc/calculate_params()
	var/list/modifiers = params2list(mouse_params)
	var/icon_x = text2num(LAZYACCESS(modifiers, VIS_X))
	if(isnull(icon_x))
		icon_x = text2num(LAZYACCESS(modifiers, ICON_X))
	var/icon_y = text2num(LAZYACCESS(modifiers, VIS_Y))
	if(isnull(icon_y))
		icon_y = text2num(LAZYACCESS(modifiers, ICON_Y))
	var/our_x = round(icon_x / ICON_SIZE_X)
	var/our_y = round(icon_y / ICON_SIZE_Y)
	given_turf = locate(owner.x + our_x - round(view_list[1]/2), owner.y + our_y - round(view_list[2]/2), owner.z)
	given_x = round(icon_x - ICON_SIZE_X * our_x, 1)
	given_y = round(icon_y - ICON_SIZE_Y * our_y, 1)

/atom/movable/screen/fullscreen/fullyblack
	icon_state = "fullyblack"
	layer = BLIND_LAYER

/atom/movable/screen/fullscreen/fpv_signal_backdrop
	icon_state = "fullyblack"
	layer = FPV_SIGNAL_BACKDROP_LAYER

#undef FULLSCREEN_LAYER
#undef BLIND_LAYER
#undef CRIT_LAYER
