// This is the parent of all projectile effects, impact muzzle and tracer.

/obj/effect/projectile
	name = "pew"
	icon = 'icons/obj/weapons/guns/projectiles.dmi'
	icon_state = null
	layer = HITSCAN_PROJECTILE_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = LONG_GLIDE

/obj/effect/projectile/singularity_pull(atom/singularity, current_size)
	return

/obj/effect/projectile/singularity_act()
	return

/obj/effect/projectile/proc/scale_to(nx, ny, override = TRUE)
	var/matrix/matrix
	if(!override)
		matrix = transform
	else
		matrix = new
	matrix.Scale(nx, ny)
	transform = matrix

/obj/effect/projectile/proc/turn_to(angle, override = TRUE)
	var/matrix/matrix
	if(!override)
		matrix = transform
	else
		matrix = new
	matrix.Turn(angle)
	transform = matrix

/obj/effect/projectile/Initialize(mapload, angle_override, p_x, p_y, color_override, scaling = 1)
	if(angle_override && p_x && p_y && color_override && scaling)
		apply_vars(angle_override, p_x, p_y, color_override, scaling)
	return ..()

/obj/effect/projectile/proc/apply_vars(angle_override, p_x = 0, p_y = 0, color_override, scaling = 1, new_loc, increment = 0)
	var/mutable_appearance/look = mutable_appearance(icon, icon_state, layer)
	SET_PLANE_EXPLICIT(look, GAME_PLANE, new_loc || src)
	look.appearance_flags = RESET_COLOR | RESET_ALPHA
	look.pixel_w = p_x
	look.pixel_z = p_y

	if(color_override)
		look.color = color_override
		look.appearance_flags = RESET_ALPHA
	else
		look.appearance_flags = RESET_COLOR | RESET_ALPHA

	icon_state = null
	add_overlay(look)
	scale_to(1, scaling, FALSE)
	turn_to(angle_override, FALSE)

	if(!isnull(new_loc)) // If you want to null it just delete it...
		forceMove(new_loc)

	for(var/i in 1 to increment)
		pixel_x += round((sin(angle_override) + 16 * sin(angle_override) * 2), 1)
		pixel_y += round((cos(angle_override) + 16 * cos(angle_override) * 2), 1)

/obj/effect/projectile_lighting
	var/owner

/obj/effect/projectile_lighting/Initialize(mapload, color, range, intensity, owner_key)
	. = ..()
	set_light(range, intensity, color)
	owner = owner_key

/// Fading blue beam segment left on the flight path by gauss projectiles.
/obj/effect/temp_visual/gauss_beam
	icon = 'icons/effects/gauss_tracer.dmi'
	icon_state = "gauss_beam"
	duration = 0.3 SECONDS
	randomdir = FALSE

/obj/effect/temp_visual/gauss_beam/Initialize(mapload, angle = 0, offset_x = 0, offset_y = 0, length = ICON_SIZE_ALL)
	. = ..()
	pixel_x = offset_x
	pixel_y = offset_y

	var/matrix/beam_matrix = matrix()
	beam_matrix.Scale(0.4, length / ICON_SIZE_ALL)
	beam_matrix.Turn(angle)
	transform = beam_matrix

	alpha = 180
	animate(src, alpha = 0, time = duration, easing = EASE_OUT)
