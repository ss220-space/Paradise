/obj/item/pipe_painter/window_painter
	name = "window painter"
	icon_state = "window_painter"
	var/mode = "paint"
	var/colour = "#ffffff"

	var/list/paintable_windows = list(
			/obj/structure/window/reinforced,
			/obj/structure/window/basic,
			/obj/structure/window/full/reinforced,
			/obj/structure/window/full/basic,
			/obj/machinery/door/window)

/obj/item/pipe_painter/window_painter/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)
	mode = "paint"

/obj/item/pipe_painter/window_painter/attack_self(mob/user)
	var/choice = tgui_input_list(user, "Painter options", , list("Pipette", "Choose Color", "Color Presets"))
	switch(choice)
		if("Pipette")
			mode = "pipette"
		if("Choose Color")
			mode = "paint"
			var/new_color = tgui_input_color(user, "Choose Color")
			if(isnull(new_color))
				return
			colour = new_color
			update_icon(UPDATE_OVERLAYS)
		if("Color Presets")
			mode = "paint"
			colour = tgui_input_list(usr, "Which color do you want to use?", name, GLOB.pipe_colors, colour)
			update_icon(UPDATE_OVERLAYS)

/obj/item/pipe_painter/window_painter/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!is_type_in_list(target, paintable_windows) || !in_range(user, target))
		return

	var/obj/structure/window/W = target

	if(mode == "paint")
		W.color = colour
		playsound(loc, usesound, 30, TRUE)
	else
		colour = W.color
		mode = "paint"
		to_chat(user, span_notice("You copy color of this window."))
		update_icon(UPDATE_OVERLAYS)

/obj/item/pipe_painter/window_painter/update_overlays()
	. = ..()
	var/mutable_appearance/colour_overlay = mutable_appearance(icon, "window_painter_colour")
	colour_overlay.color = colour
	. += colour_overlay

