#define PAPERS_PER_OVERLAY 8
#define PAPER_OVERLAY_PIXEL_SHIFT 2
/obj/item/paper_bin
	name = "paper bin"
	desc = "Contains all the paper you'll never need."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "paper_bin0"
	item_state = "paper_bin"
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	throwforce = 1
	throw_speed = 3
	throw_range = 7
	pressure_resistance = 8
	var/obj/item/paper/papertype = /obj/item/paper
	var/total_paper = 30
	var/list/obj/item/paper/paper_stack = list()
	var/obj/item/pen/bin_pen
	///Overlay of the pen on top of the bin.
	var/mutable_appearance/pen_overlay
	///Name of icon that goes over the paper overlays.
	var/bin_overlay_string = "paper_bin_overlay"
	///Overlay that goes over the paper overlays.
	var/mutable_appearance/bin_overlay
	/// Set overlay on center
	var/center_bin_overlay = FALSE

/obj/item/paper_bin/Initialize(mapload)
	. = ..()
	if(mapload)
		var/obj/item/pen/pen = locate(/obj/item/pen) in loc
		if(pen && !bin_pen)
			pen.forceMove(src)
			bin_pen = pen
	update_appearance()

/obj/item/paper_bin/Destroy()
	QDEL_LIST(paper_stack)
	QDEL_NULL(bin_pen)
	return ..()

// TODO: Port /datum/element/drag_pickup from TG instead this copy-past
/obj/item/paper_bin/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(over_object != user || !ishuman(user))
		return

	if(!user.put_in_hands(src, ignore_anim = FALSE))
		return

	add_fingerprint(user)
	user.visible_message(span_notice("[user] picks up [src]."))

/// Returns a fresh piece of paper
/obj/item/paper_bin/proc/generate_paper()
	var/obj/item/paper/paper = new papertype
	if(SSholiday.check_holidays(APRIL_FOOLS))
		if(prob(30))
			paper.add_raw_text("HONK HONK HONK HONK HONK HONK HONK\nHOOOOOOOOOOOOOOOOOOOOOOONK\nAPRIL FOOLS", CRAYON_FONT, COLOR_RED, TRUE)
			if(prob(50))
				paper.stamp(/obj/item/stamp/clown)
			// paper.AddElement(/datum/element/honkspam)
			paper.update_appearance()
	return paper

// TODO: Port TG /obj/proc/dump_contents() instead 6 or more definitions of /proc/dump_contents
/obj/item/paper_bin/proc/dump_contents(atom/droppoint, collapse = FALSE)
	if(!droppoint)
		droppoint = drop_location()
	if(collapse)
		visible_message(span_warning("The stack of paper collapses!"))
	for(var/obj/item/paper/stacked_paper in paper_stack) //first, dump all of the paper that already exists
		stacked_paper.forceMove(droppoint)
		if(!stacked_paper.pixel_y)
			stacked_paper.pixel_y = rand(-3,3)
		if(!stacked_paper.pixel_x)
			stacked_paper.pixel_x = rand(-3,3)
		paper_stack -= stacked_paper
		total_paper -= 1
	for(var/i in 1 to total_paper) //second, generate new paper for the remainder
		var/obj/item/paper/new_paper = generate_paper()
		new_paper.forceMove(droppoint)
		if(!new_paper.pixel_y)
			new_paper.pixel_y = rand(-3,3)
		if(!new_paper.pixel_x)
			new_paper.pixel_x = rand(-3,3)
	if(bin_pen)
		var/obj/item/pen/pen = bin_pen
		pen.forceMove(droppoint)
		bin_pen = null
	total_paper = 0
	update_appearance()

/obj/item/paper_bin/fire_act(exposed_temperature, exposed_volume)
	if(total_paper > 0)
		total_paper = 0
		QDEL_LIST(paper_stack)
		update_appearance()

	..()

// /obj/item/paper_bin/attack_paw(mob/user, list/modifiers)
// 	return attack_hand(user, modifiers)

//ATTACK HAND IGNORING PARENT RETURN VALUE
/obj/item/paper_bin/attack_hand(mob/user, list/modifiers)
	if(isliving(user))
		var/mob/living/living_mob = user
		if(!(living_mob.mobility_flags & MOBILITY_PICKUP))
			return
	user.changeNext_move(CLICK_CD_RAPID)
	if(at_overlay_limit())
		dump_contents(drop_location(), TRUE)
		return
	if(bin_pen)
		var/obj/item/pen/pen = bin_pen
		pen.add_fingerprint(user)
		pen.forceMove(user.loc)
		user.put_in_hands(pen)
		to_chat(user, span_notice("You take [pen] out of [src]."))
		bin_pen = null
		update_appearance()
	else if(total_paper > 0)
		var/obj/item/paper/top_paper = pop(paper_stack) || generate_paper()
		total_paper -= 1
		top_paper.add_fingerprint(user)
		top_paper.forceMove(user.loc)
		user.put_in_hands(top_paper)
		to_chat(user, span_notice("You take [top_paper] out of [src]."))
		update_appearance()
	else
		to_chat(user, span_warning("[src] is empty!"))
	add_fingerprint(user)

/obj/item/paper_bin/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(at_overlay_limit())
		dump_contents(drop_location(), TRUE)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/paper))
		if(!user.transfer_item_to_loc(tool, src, silent = FALSE))
			return ITEM_INTERACT_BLOCKING
		to_chat(user, span_notice("You put [tool] in [src]."))
		paper_stack += tool
		total_paper += 1
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/pen) && !bin_pen)
		if(!user.transfer_item_to_loc(tool, src, silent = FALSE))
			return ITEM_INTERACT_BLOCKING
		to_chat(user, span_notice("You put [tool] in [src]."))
		bin_pen = tool
		update_appearance()
		return ITEM_INTERACT_SUCCESS

	return NONE

/obj/item/paper_bin/proc/at_overlay_limit()
	return overlays.len >= MAX_ATOM_OVERLAYS - 1

/obj/item/paper_bin/proc/remove_paper(amount = 1)
	var/obj/item/paper/top_paper = pop(paper_stack)
	if(top_paper)
		qdel(top_paper)
	total_paper -= amount

/obj/item/paper_bin/examine(mob/user)
	. = ..()
	if(total_paper)
		. += "It contains [total_paper > 1 ? "[total_paper] papers" : "one paper"]."
	else
		. += "It doesn't contain anything."

/obj/item/paper_bin/update_icon_state()
	var/initial_state = "[initial(icon_state)]"
	if(total_paper < 1)
		icon_state = "[initial_state]0"
	else
		icon_state = initial_state
	return ..()

/obj/item/paper_bin/update_overlays()
	. = ..()

	var/static/obj/item/paper/reference_paper
	if (isnull(reference_paper))
		reference_paper = new /obj/item/paper

	if(bin_pen)
		pen_overlay = mutable_appearance(bin_pen.icon, bin_pen.icon_state)

	if(!bin_overlay)
		bin_overlay = mutable_appearance(icon, bin_overlay_string)

	if(total_paper > 0)
		if(total_paper > length(paper_stack))
			SET_PLANE_EXPLICIT(reference_paper, initial(reference_paper.plane), src)
			reference_paper.update_appearance() // Ensures all our overlays are on the right plane
		for(var/paper_number in 1 to total_paper)
			if(paper_number != total_paper && paper_number % PAPERS_PER_OVERLAY != 0) //only top paper and every nth paper get overlays
				continue

			var/obj/item/paper/current_paper = paper_number > (total_paper - paper_stack.len) \
				? paper_stack[paper_stack.len - (total_paper - paper_number + 1) + 1] \
				: reference_paper

			var/mutable_appearance/paper_overlay = mutable_appearance(current_paper.icon, current_paper.icon_state)
			if(current_paper == reference_paper)
				paper_overlay.color = initial(papertype.color)
				if(initial(papertype.show_written_words) && initial(papertype.default_raw_text))
					paper_overlay.icon_state += "_words"
			else
				paper_overlay.color = current_paper.color
			paper_overlay.pixel_z = paper_number/PAPERS_PER_OVERLAY - PAPER_OVERLAY_PIXEL_SHIFT //gives the illusion of stacking
			. += paper_overlay
			if(paper_number == total_paper) //this is our top paper
				. += current_paper.overlays //add overlays only for top paper
				if(center_bin_overlay)
					bin_overlay.pixel_z = paper_overlay.pixel_z //keeps binding centred on stack
				if(bin_pen)
					pen_overlay.pixel_z = paper_overlay.pixel_z //keeps pen on top of stack
		. += bin_overlay

	if(bin_pen)
		. += pen_overlay

/obj/item/paper_bin/construction
	name = "construction paper bin"
	desc = "Contains all the paper you'll never need, IN COLOR!"
	papertype = /obj/item/paper/construction

/obj/item/paper_bin/bundlenatural
	name = "natural paper bundle"
	desc = "A bundle of paper created using traditional methods."
	icon_state = "paper_stack"
	papertype = /obj/item/paper/natural
	resistance_flags = FLAMMABLE
	bin_overlay_string = "paper_bundle_overlay"
	center_bin_overlay = TRUE
	// custom_materials = list(/datum/material/wood = SHEET_MATERIAL_AMOUNT)
	///Cable this bundle is held together with.
	var/obj/item/stack/cable_coil/binding_cable

/obj/item/paper_bin/bundlenatural/Initialize(mapload)
	binding_cable = new(src, 2)
	binding_cable.cable_color(CABLE_COLOR_BROWN)
	binding_cable.desc += " Non-natural."
	return ..()

/obj/item/paper_bin/bundlenatural/dump_contents(atom/droppoint)
	. = ..()
	binding_cable.forceMove(droppoint)
	binding_cable = null
	qdel(src)

/obj/item/paper_bin/bundlenatural/update_overlays()
	bin_overlay = mutable_appearance(icon, bin_overlay_string)
	bin_overlay.color = binding_cable.color
	return ..()

/obj/item/paper_bin/bundlenatural/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(total_paper == 0)
		deconstruct(FALSE)

/obj/item/paper_bin/bundlenatural/deconstruct(disassembled)
	dump_contents(drop_location())
	return ..()

/obj/item/paper_bin/bundlenatural/fire_act(exposed_temperature, exposed_volume)
	qdel(src)

/obj/item/paper_bin/bundlenatural/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/paper/carbon))
		to_chat(user, span_warning("[tool] won't fit into [src]."))
		return ITEM_INTERACT_BLOCKING

	if(tool.get_sharpness())
		if(!tool.use_tool(src, user, 1 SECONDS))
			return ITEM_INTERACT_BLOCKING
		to_chat(user, span_notice("You slice the cable from [src]."))
		deconstruct(TRUE)
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/item/paper_bin/carbon
	name = "carbon paper bin"
	desc = "Contains all the paper you'll ever need, in duplicate!"
	icon_state = "paper_bin_carbon0"
	papertype = /obj/item/paper/carbon
	bin_overlay_string = "paper_bin_carbon_overlay"

/obj/item/paper_bin/nanotrasen
	name = "nanotrasen paper bin"
	desc = "Contains all the Nanotrasen letterhead paper you'll never need."
	papertype = /obj/item/paper/nanotrasen

/obj/item/paper_bin/syndicate
	name = "syndicate paper bin"
	desc = "Contains all the Syndicate letterhead paper you'll never need."
	papertype = /obj/item/paper/syndicate

/obj/item/paper_bin/ussp
	name = "ussp paper bin"
	desc = "Contains all the USSP letterhead paper you'll never need."
	papertype = /obj/item/paper/ussp

/obj/item/paper_bin/solgov
	name = "solgov paper bin"
	desc = "Contains all the Solgov letterhead paper you'll never need."
	papertype = /obj/item/paper/solgov

#undef PAPERS_PER_OVERLAY
#undef PAPER_OVERLAY_PIXEL_SHIFT
