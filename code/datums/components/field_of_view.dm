#define FOV_ANGLE_ICON 'icons/effects/fov_angles.dmi'
#define FOV_FRAME_SIZE 480
#define FOV_MASK_FILTER "field_of_view"

GLOBAL_VAR_INIT(active_fov_viewers, 0)

/mob/living/proc/fov_set(degrees, black_fov = FALSE)
	if(!IS_FINITE(degrees) || degrees < 0 || degrees > 360)
		return FALSE
	var/handled = SEND_SIGNAL(src, COMSIG_LIVING_FOV_SET, degrees, black_fov)
	if(degrees && !(handled & COMPONENT_FOV_HANDLED))
		return !isnull(AddComponent(/datum/component/field_of_view, degrees, black_fov))
	return TRUE

/datum/component/field_of_view
	var/blind_angle
	var/client/viewer
	var/atom/movable/screen/fov_display/display
	var/atom/movable/screen/fov_mask_master/mask_master
	var/atom/movable/screen/fov_sprite/mask
	var/atom/movable/screen/fov_shadow_relay/shadow
	var/meson_sight = FALSE
	var/atom/movable/screen/fov_meson_tiles/meson_tiles
	var/atom/movable/screen/fov_meson_master/meson_master
	var/datum/plane_master_group/filtered_group
	var/shown = FALSE
	var/view_width
	var/view_height

/datum/component/field_of_view/Initialize(degrees, black_fov = FALSE)
	if(!isliving(parent) || !IS_FINITE(degrees) || degrees <= 0 || degrees > 360)
		return COMPONENT_INCOMPATIBLE
	display = new
	mask_master = new
	mask = new
	shadow = new
	display.vis_contents += list(mask_master, mask, shadow)
	mask_master.filters = filter(type = "alpha", flags = MASK_INVERSE)
	on_fov_set(parent, degrees, black_fov)

/datum/component/field_of_view/RegisterWithParent()
	RegisterSignal(parent, COMSIG_LIVING_FOV_SET, PROC_REF(on_fov_set))
	RegisterSignal(parent, COMSIG_MOB_LOGIN, PROC_REF(on_login))
	RegisterSignal(parent, COMSIG_MOB_LOGOUT, PROC_REF(on_logout))
	RegisterSignal(parent, COMSIG_MOB_HUD_REFRESHED, PROC_REF(refresh))
	RegisterSignal(parent, COMSIG_ATOM_POST_DIR_CHANGE, PROC_REF(on_turn))
	RegisterSignal(parent, COMSIG_MOB_SIGHT_CHANGE, PROC_REF(on_sight_change))
	var/mob/living/owner = parent
	on_turn(owner, null, owner.dir || SOUTH)
	on_login(parent)

/datum/component/field_of_view/UnregisterFromParent()
	on_logout()
	UnregisterSignal(parent, list(COMSIG_LIVING_FOV_SET, COMSIG_MOB_LOGIN, COMSIG_MOB_LOGOUT, COMSIG_MOB_HUD_REFRESHED, COMSIG_ATOM_POST_DIR_CHANGE, COMSIG_MOB_SIGHT_CHANGE))

/datum/component/field_of_view/Destroy(force)
	if(force)
		on_logout()
	. = ..()
	QDEL_NULL(display)
	QDEL_NULL(mask)
	QDEL_NULL(shadow)
	QDEL_NULL(mask_master)
	QDEL_NULL(meson_tiles)
	QDEL_NULL(meson_master)

/datum/component/field_of_view/proc/on_fov_set(datum/source, degrees, black_fov = FALSE)
	SIGNAL_HANDLER
	if(!degrees)
		qdel(src)
		return COMPONENT_FOV_HANDLED
	if(blind_angle != degrees)
		blind_angle = degrees
		mask.set_blind_angle(degrees)
	shadow.alpha = black_fov ? 204 : initial(shadow.alpha)
	return COMPONENT_FOV_HANDLED

/datum/component/field_of_view/proc/on_login(mob/living/source)
	SIGNAL_HANDLER
	if(!source.client)
		return
	if(viewer == source.client)
		refresh()
		return
	viewer = source.client
	RegisterSignal(viewer, COMSIG_VIEW_SET, PROC_REF(resize))
	RegisterSignal(viewer, COMSIG_CLIENT_VIEW_PANNED, PROC_REF(on_pan))
	RegisterSignal(viewer, COMSIG_CLIENT_SET_EYE, PROC_REF(refresh))
	refresh()

/datum/component/field_of_view/proc/on_logout()
	SIGNAL_HANDLER
	hide_cone()
	if(viewer)
		UnregisterSignal(viewer, list(COMSIG_VIEW_SET, COMSIG_CLIENT_VIEW_PANNED, COMSIG_CLIENT_SET_EYE))
		viewer = null

/datum/component/field_of_view/proc/refresh()
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	var/datum/plane_master_group/group = owner.hud_used?.get_plane_group(PLANE_GROUP_MAIN)
	if(!viewer || viewer.eye != owner || !group)
		hide_cone()
		return
	if(group != filtered_group)
		hide_cone()
		filtered_group = group
		RegisterSignal(group, COMSIG_GROUP_PLANE_ADDED, PROC_REF(mask_plane))
		RegisterSignal(owner, COMSIG_LIVING_FOV_SOUND_CUE, PROC_REF(on_sound_cue))
		GLOB.active_fov_viewers++
		shown = TRUE
	set_meson_sight(!owner.hud_used.should_sight_scale(owner.sight))
	for(var/key, value in group.plane_masters)
		mask_plane(group, value)
	show_sprites()

/datum/component/field_of_view/proc/show_sprites()
	var/mob/living/owner = parent
	viewer.screen |= display
	resize()
	on_turn(owner, null, owner.dir)

/datum/component/field_of_view/proc/hide_cone()
	if(!shown)
		return
	shown = FALSE
	set_meson_sight(FALSE)
	GLOB.active_fov_viewers--
	UnregisterSignal(parent, COMSIG_LIVING_FOV_SOUND_CUE)
	UnregisterSignal(filtered_group, COMSIG_GROUP_PLANE_ADDED)
	viewer?.screen -= display
	for(var/key, value in filtered_group?.plane_masters)
		var/atom/movable/screen/plane_master/plane = value
		if(plane.get_filter(FOV_MASK_FILTER))
			plane.remove_filter(FOV_MASK_FILTER)
	filtered_group = null

/datum/component/field_of_view/proc/mask_plane(datum/plane_master_group/source, atom/movable/screen/plane_master/master)
	SIGNAL_HANDLER
	switch(master.real_plane)
		if(FLOOR_PLANE, WALL_PLANE)
			if(meson_sight && !master.get_filter(FOV_MASK_FILTER))
				master.add_filter(FOV_MASK_FILTER, 10, layering_filter(render_source = FOV_MESON_RENDER_TARGET, color = "#48484848", flags = FILTER_OVERLAY, blend_mode = BLEND_INSET_OVERLAY))
			else if(!meson_sight && master.get_filter(FOV_MASK_FILTER))
				master.remove_filter(FOV_MASK_FILTER)
		if(BELOW_GAME_PLANE, CULT_VEIL_PLANE, GAME_PLANE, ABOVE_GAME_PLANE, SEETHROUGH_PLANE, MASSIVE_OBJ_PLANE, HIGH_GAME_PLANE, ABOVE_LIGHTING_PLANE, EMISSIVE_PLANE, RENDER_PLANE_SPECULAR)
			if(!master.get_filter(FOV_MASK_FILTER))
				master.add_filter(FOV_MASK_FILTER, 10, alpha_mask_filter(render_source = FIELD_OF_VISION_BLOCKER_RENDER_TARGET, flags = MASK_INVERSE))

/datum/component/field_of_view/proc/on_sight_change(mob/living/owner, new_sight)
	SIGNAL_HANDLER
	if(shown && meson_sight != !owner.hud_used.should_sight_scale(new_sight))
		addtimer(CALLBACK(src, PROC_REF(refresh_meson_sight)), 0, TIMER_UNIQUE)

/datum/component/field_of_view/proc/refresh_meson_sight()
	var/mob/living/owner = parent
	if(!shown || !set_meson_sight(!owner.hud_used.should_sight_scale(owner.sight)))
		return
	for(var/key, value in filtered_group.plane_masters)
		mask_plane(filtered_group, value)
	show_sprites()

/datum/component/field_of_view/proc/set_meson_sight(enabled)
	if(enabled == meson_sight)
		return FALSE
	meson_sight = enabled
	if(enabled)
		if(!meson_tiles)
			meson_tiles = new
			meson_master = new
		display.vis_contents += list(meson_tiles, meson_master)
		shadow.filters = filter(type = "alpha", render_source = FOV_MESON_RENDER_TARGET, flags = MASK_INVERSE)
		RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(update_meson_tiles))
		RegisterSignal(SSdcs, COMSIG_GLOB_SIGHT_BLOCKER_CHANGED, PROC_REF(on_blocker_changed))
	else
		UnregisterSignal(parent, COMSIG_MOVABLE_MOVED)
		UnregisterSignal(SSdcs, COMSIG_GLOB_SIGHT_BLOCKER_CHANGED)
		display.vis_contents -= list(meson_tiles, meson_master)
		shadow.filters = null
		meson_tiles.origin = null
		meson_tiles.overlays.Cut()
	return TRUE

/datum/component/field_of_view/proc/on_blocker_changed(datum/source, turf/changed)
	SIGNAL_HANDLER
	var/turf/origin = meson_tiles.origin
	if(origin && changed.z == origin.z && abs(changed.x - origin.x) <= meson_tiles.radius_x && abs(changed.y - origin.y) <= meson_tiles.radius_y)
		meson_tiles.origin = null
		addtimer(CALLBACK(src, PROC_REF(update_meson_tiles)), 0, TIMER_UNIQUE)

/datum/component/field_of_view/proc/update_meson_tiles()
	SIGNAL_HANDLER
	if(meson_sight)
		meson_tiles.update(get_turf(parent), meson_tiles.radius_x, meson_tiles.radius_y)

/datum/component/field_of_view/proc/on_sound_cue(mob/living/listener, turf/origin)
	SIGNAL_HANDLER
	if(listener.stat != CONSCIOUS || HAS_TRAIT(listener, TRAIT_DEAF) || get_dist(listener, origin) <= 1)
		return NONE
	var/angle_from_front = abs(closer_angle_difference(dir2angle(mask.dir), get_angle(listener, origin)))
	if(angle_from_front >= (360 - blind_angle) / 2)
		return COMPONENT_SHOW_FOV_CUE
	return NONE

/datum/component/field_of_view/proc/on_turn(mob/source, old_dir, new_dir)
	SIGNAL_HANDLER
	var/facing = EWCOMPONENT(new_dir) || NSCOMPONENT(new_dir)
	if(!facing || mask.dir == facing)
		return
	var/list/offset = dir2offset(facing)
	var/front_offset = ICON_SIZE_ALL / 2
	mask.pixel_x = (ICON_SIZE_X - FOV_FRAME_SIZE) / 2 + offset[1] * front_offset
	mask.pixel_y = (ICON_SIZE_Y - FOV_FRAME_SIZE) / 2 + offset[2] * front_offset
	var/static/list/apertures[WEST]
	if(!apertures[facing])
		apertures[facing] = icon(FOV_ANGLE_ICON, "aperture", facing)
	animate(mask_master.filters[1], icon = apertures[facing], time = 0, flags = ANIMATION_PARALLEL)
	mask.dir = facing

/datum/component/field_of_view/proc/resize()
	SIGNAL_HANDLER
	if(!shown)
		return
	var/list/size = view_to_pixels(viewer.view)
	view_width = size[1]
	view_height = size[2]
	shadow.pixel_x = (ICON_SIZE_X - view_width) / 2
	shadow.pixel_y = (ICON_SIZE_Y - view_height) / 2
	on_pan(viewer, viewer.pixel_x, viewer.pixel_y, 0, ANIMATION_END_NOW)

/datum/component/field_of_view/proc/on_pan(client/source, offset_x, offset_y, duration, animation_flags)
	SIGNAL_HANDLER
	if(!shown)
		return
	var/extent = max(view_width + 2 * abs(offset_x), view_height + 2 * abs(offset_y)) + ICON_SIZE_ALL
	var/scale = max(1, extent / FOV_FRAME_SIZE)
	var/matrix/placement = matrix(scale, 0, -offset_x, 0, scale, -offset_y)
	animate(mask, transform = placement, time = duration, flags = animation_flags)
	animate(mask_master.filters[1], x = -offset_x, y = -offset_y, time = duration, flags = animation_flags)
	if(!meson_sight)
		return
	var/radius_x = ceil(((view_width - ICON_SIZE_X) / 2 + abs(offset_x)) / ICON_SIZE_X)
	var/radius_y = ceil(((view_height - ICON_SIZE_Y) / 2 + abs(offset_y)) / ICON_SIZE_Y)
	meson_tiles.update(get_turf(parent), radius_x, radius_y)
	animate(meson_tiles, transform = matrix().Translate(-offset_x, -offset_y), time = duration, flags = animation_flags)

/atom/movable/screen/fov_display
	icon = null
	screen_loc = "CENTER"
	clear_with_screen = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/fov_meson_master
	icon = null
	screen_loc = "CENTER"
	appearance_flags = PLANE_MASTER | NO_CLIENT_COLOR
	clear_with_screen = FALSE
	plane = FOV_MESON_PLANE
	render_target = FOV_MESON_RENDER_TARGET
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/fov_meson_tiles
	icon = null
	screen_loc = "CENTER"
	clear_with_screen = FALSE
	plane = FOV_MESON_PLANE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/turf/origin
	var/radius_x
	var/radius_y

/atom/movable/screen/fov_meson_tiles/proc/update(turf/center, new_radius_x, new_radius_y)
	if(origin == center && radius_x == new_radius_x && radius_y == new_radius_y)
		return
	origin = center
	radius_x = new_radius_x
	radius_y = new_radius_y
	if(!origin)
		overlays.Cut()
		return
	var/list/visible = list()
	FOR_DVIEW(var/turf/tile, "[2 * radius_x + 1]x[2 * radius_y + 1]", origin, 0)
		visible[tile] = TRUE
	FOR_DVIEW_END
	var/list/spans = list()
	var/x_max = min(world.maxx, origin.x + radius_x)
	var/start_x
	for(var/turf/tile as anything in RECT_TURFS(radius_x, radius_y, origin))
		var/end_x
		if(visible[tile])
			if(!start_x)
				continue
			end_x = tile.x - 1
		else
			if(!start_x)
				start_x = tile.x
			if(tile.x < x_max)
				continue
			end_x = tile.x
		var/mutable_appearance/span = mutable_appearance('icons/effects/alphacolors.dmi', "white")
		span.color = "#303030"
		var/offset_x = ICON_SIZE_X * ((start_x + end_x) / 2 - origin.x)
		var/offset_y = ICON_SIZE_Y * (tile.y - origin.y)
		span.transform = matrix(end_x - start_x + 1, 0, offset_x, 0, 1, offset_y)
		spans += span
		start_x = null
	overlays = spans

/atom/movable/screen/fov_mask_master
	icon = null
	clear_with_screen = FALSE
	screen_loc = "CENTER"
	appearance_flags = PLANE_MASTER | NO_CLIENT_COLOR
	plane = FIELD_OF_VISION_BLOCKER_PLANE
	render_target = FIELD_OF_VISION_BLOCKER_RENDER_TARGET
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/fov_shadow_relay
	icon = null
	clear_with_screen = FALSE
	render_source = FIELD_OF_VISION_BLOCKER_RENDER_TARGET
	screen_loc = "SCREEN_SOUTHWEST"
	plane = FULLSCREEN_PLANE
	layer = FLASH_LAYER - 1
	alpha = 89
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/fov_sprite
	icon = FOV_ANGLE_ICON
	dir = NONE
	clear_with_screen = FALSE
	appearance_flags = TILE_BOUND
	plane = FIELD_OF_VISION_BLOCKER_PLANE
	layer = FLASH_LAYER - 1
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/fov_sprite/proc/set_blind_angle(degrees)
	if(degrees == 90 || degrees == 180 || degrees == 270)
		icon_state = "[degrees]"
		color = null
		return
	icon_state = "angle"
	var/gain = degrees == 360 ? 0 : 18
	var/threshold = degrees == 360 ? 1 : 0.5 + gain * degrees / 360
	color = list(
		0, 0, 0, -gain * 256 / 257,
		0, 0, 0, -gain / 257,
		0, 0, 0, 0,
		0, 0, 0, threshold,
	)

/proc/play_fov_effect(atom/source, radius, state, direction = SOUTH, rotation = 0)
	if(!GLOB.active_fov_viewers)
		return
	var/turf/origin = get_turf(source)
	if(!origin)
		return
	var/list/recipients = list()
	for(var/mob/living/listener in get_hearers_in_view(radius, origin, RECURSIVE_CONTENTS_CLIENT_MOBS))
		if(SEND_SIGNAL(listener, COMSIG_LIVING_FOV_SOUND_CUE, origin) & COMPONENT_SHOW_FOV_CUE)
			recipients += listener.client
	if(!length(recipients))
		return
	var/image/cue = image('icons/effects/fov_effects.dmi', origin, state, HUD_LAYER, direction)
	cue.plane = FULLSCREEN_PLANE
	cue.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	if(rotation)
		cue.transform = matrix().Turn(rotation)
	flick_overlay(cue, recipients, 3 SECONDS)

#undef FOV_ANGLE_ICON
#undef FOV_FRAME_SIZE
#undef FOV_MASK_FILTER
