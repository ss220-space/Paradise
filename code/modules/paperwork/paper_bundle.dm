/obj/item/paper_bundle
	name = "paper bundle"
	gender = PLURAL
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "paper"
	item_state = "paper"
	w_class = WEIGHT_CLASS_TINY
	throw_range = 2
	resistance_flags = FLAMMABLE
	throw_speed = 1
	layer = 4
	pressure_resistance = 2
	attack_verb = list("стукнул")
	drop_sound = 'sound/items/handling/drop/paper_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/paper_pickup.ogg'
	scatter_distance = 8
	var/list/papers
	var/amount = 0 //Amount of total items clipped to the paper. Note: If you have 2 paper, this should be 1
	var/photos = 0 //Amount of photos clipped to the paper.
	var/page = 1
	var/screen = 0

	var/list/photo_icon_cache

/obj/item/paper_bundle/Initialize(mapload, default_papers = TRUE)
	. = ..()
	papers = list()
	if(default_papers) // This is to avoid runtime occuring from a paper bundle being created without a paper in it.
		for(var/i = 1 to 2)
			var/obj/item/paper/paper = new(src)
			papers += paper
		amount++

/obj/item/paper_bundle/Destroy()
	QDEL_LIST(papers)
	LAZYNULL(photo_icon_cache)
	return ..()

/obj/item/paper_bundle/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(tool.get_temperature())
		if(resistance_flags & ON_FIRE)
			return ITEM_INTERACT_BLOCKING
		if(!Adjacent(user))
			return ITEM_INTERACT_BLOCKING

		if(HAS_TRAIT(user, TRAIT_CLUMSY) && prob(10))
			user.visible_message(
				span_warning("[user] accidentally ignites [user.p_them()]self!"),
				span_userdanger("You miss the paper and accidentally light yourself on fire!"),
			)
			user.drop_item_ground(tool)
			user.adjust_fire_stacks(1)
			user.IgniteMob()
			return ITEM_INTERACT_SUCCESS

		user.drop_item_ground(src)
		user.visible_message(
			span_danger("[user] lights [src] ablaze with [tool]!"),
			span_danger("You light [src] on fire!"),
		)
		fire_act()
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/paper))
		add_fingerprint(user)
		if(istype(tool, /obj/item/paper/carbon))
			var/obj/item/paper/carbon/carbon_paper = tool
			if(!carbon_paper.iscopy && !carbon_paper.copied)
				to_chat(user, span_notice("Take off the carbon copy first."))
				return ITEM_INTERACT_BLOCKING

		if(istype(tool, /obj/item/paper/contract))
			return ITEM_INTERACT_BLOCKING

		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING

		amount++
		papers += tool
		update_appearance(UPDATE_ICON|UPDATE_DESC)
		to_chat(user, span_notice("You add [(tool.name == "paper") ? "the paper" : tool.name] to [(name == "paper bundle") ? "the paper bundle" : name]."))
		SStgui.update_uis(src)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/photo))
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING

		add_fingerprint(user)
		amount++
		photos++
		papers += tool
		update_appearance(UPDATE_ICON|UPDATE_DESC)
		to_chat(user, span_notice("You add [(tool.name == "photo") ? "the photo" : tool.name] to [(name == "paper bundle") ? "the paper bundle" : name]."))
		SStgui.update_uis(src)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/paper_bundle))
		if(!user.drop_transfer_item_to_loc(tool, src))
			return ITEM_INTERACT_BLOCKING

		add_fingerprint(user)
		var/obj/item/paper_bundle/bundle = tool
		for(var/obj/item/thing as anything in bundle.papers)
			thing.forceMove(src)
			thing.add_fingerprint(user)
			amount++
			if(istype(thing, /obj/item/photo))
				photos++
			papers += thing
		bundle.papers.Cut()
		update_appearance(UPDATE_ICON|UPDATE_DESC)
		to_chat(user, span_notice("You add the [tool.name] to [(name == "paper bundle") ? "the paper bundle" : name]."))
		SStgui.update_uis(src)
		qdel(bundle)
		return ITEM_INTERACT_SUCCESS

	var/writing_stats = tool.get_writing_implement_details()
	if(!writing_stats)
		return ..()

	var/obj/item/paper/active_paper = papers[page]
	if(!istype(active_paper)) // На текущей странице фото, а не бумага
		return ITEM_INTERACT_BLOCKING

	if(writing_stats["interaction_mode"] == MODE_WRITING)
		if(!user.can_write(tool))
			return ITEM_INTERACT_BLOCKING
		if(active_paper.get_total_length() >= MAX_PAPER_LENGTH)
			to_chat(user, span_warning("This sheet of paper is full!"))
			return ITEM_INTERACT_BLOCKING

		ui_interact(user)
		return ITEM_INTERACT_SUCCESS

	if(writing_stats["interaction_mode"] == MODE_STAMPING)
		if(!user.can_read(active_paper) || user.is_blind())
			if(!active_paper.add_stamp(
				writing_stats["stamp_class"],
				rand(0, 300),
				rand(0, 400),
				rand(0, 360),
				writing_stats["stamp_icon_state"],
				stamp_icon = writing_stats["stamp_icon"],
			))
				to_chat(user, span_warning("There is nowhere else you can stamp!"))
				return ITEM_INTERACT_BLOCKING
			user.visible_message(span_notice("[user] blindly stamps [active_paper] in [src] with \the [tool]!"))
			to_chat(user, span_notice("You stamp [active_paper] with \the [tool] the best you can!"))
			playsound(src, 'sound/items/handling/standard_stamp.ogg', 50, vary = TRUE)
		else
			to_chat(user, span_notice("You ready your stamp over the paper!"))
			ui_interact(user)
		return ITEM_INTERACT_SUCCESS

	ui_interact(user)
	return NONE

/obj/item/paper_bundle/fire_act(exposed_temperature, exposed_volume)
	..()
	if(!(resistance_flags & FIRE_PROOF))
		for(var/obj/item/paper/paper in papers)
			paper.clear_paper()
			paper.add_raw_text("*Heat-curled corners and sooty words offer little insight. Whatever was once written on this page has been rendered illegible through fire.*")
			paper.update_appearance()

/obj/item/paper_bundle/examine(mob/user)
	. = ..()
	if(in_range(user, src))
		if(user.is_literate())
			ui_interact(user)
		else
			. += span_notice("You don't know how to read.")
	else
		. += span_notice("It is too far away.")

/obj/item/paper_bundle/attack_self(mob/user)
	ui_interact(user)
	add_fingerprint(user)
	update_appearance(UPDATE_ICON|UPDATE_DESC)

/obj/item/paper_bundle/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/spritesheet_batched/stamps),
		get_asset_datum(/datum/asset/simple/logos),
	)

/obj/item/paper_bundle/ui_interact(mob/user, datum/tgui/ui)
	if(!user.client)
		return
	if(resistance_flags & ON_FIRE)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PaperBundle", name)
		if(!ui.open())
			ui_close(user)
			return
		RegisterSignals(user, list(
			COMSIG_MOB_UNEQUIPPED_ITEM,
			COMSIG_MOB_EQUIPPED_ITEM,
			COMSIG_MOB_SWAP_HANDS,
			COMSIG_MOB_TRANSFORMING_ITEM,
		), PROC_REF(viewer_writing_state_change))
		RegisterSignal(user, COMSIG_MOB_LOGOUT, TYPE_PROC_REF(/datum, ui_close))
		ui.set_autoupdate(FALSE)
		SStgui.update_uis(src)

/obj/item/paper_bundle/ui_close(mob/user)
	. = ..()
	UnregisterSignal(user, list(
		COMSIG_MOB_UNEQUIPPED_ITEM,
		COMSIG_MOB_EQUIPPED_ITEM,
		COMSIG_MOB_SWAP_HANDS,
		COMSIG_MOB_TRANSFORMING_ITEM,
		COMSIG_MOB_LOGOUT,
	))

/obj/item/paper_bundle/proc/viewer_writing_state_change(mob/living/source)
	SIGNAL_HANDLER

	INVOKE_ASYNC(src, TYPE_PROC_REF(/datum, ui_interact), source)

/obj/item/paper_bundle/ui_status(mob/user, datum/ui_state/state)
	if(resistance_flags & ON_FIRE)
		return UI_CLOSE
	if(ismovable(loc) && loc.IsContainedAtomAccessible(src, user))
		return UI_INTERACTIVE
	return ..()

/obj/item/paper_bundle/ui_data(mob/user)
	var/list/data = list()
	if(!length(papers) || QDELETED(src))
		return data
	page = clamp(page, 1, length(papers))
	var/obj/item/active_item = papers[page]

	if(istype(active_item, /obj/item/paper))
		var/obj/item/paper/active_paper = active_item
		var/obj/item/holding = user.get_active_hand()
		data += active_paper.convert_to_data()
		data["held_item_details"] = holding?.get_writing_implement_details()
		data["is_photo"] = FALSE
	else if(istype(active_item, /obj/item/photo))
		var/obj/item/photo/active_photo = active_item
		var/photo_uid = active_photo.UID()
		var/cached_icon = LAZYACCESS(photo_icon_cache, photo_uid)
		if(!cached_icon)
			cached_icon = icon2base64(active_photo.img)
			LAZYSET(photo_icon_cache, photo_uid, cached_icon)
		data["photo_icon"] = cached_icon
		data["paper_color"] = "#ffffff"
		data["paper_name"] = sanitize(active_photo.name)
		data["held_item_details"] = null
		data["is_photo"] = TRUE
		data["photo_scribble"] = active_photo.scribble

	data["bundle_page"] = page
	data["bundle_total"] = length(papers)
	return data

/obj/item/paper_bundle/ui_static_data(mob/user)
	var/list/static_data = list()
	static_data["user_name"] = user.real_name
	static_data["max_length"] = MAX_PAPER_LENGTH
	static_data["max_input_field_length"] = MAX_PAPER_INPUT_FIELD_LENGTH
	static_data["default_pen_font"] = PEN_FONT
	static_data["default_pen_color"] = COLOR_BLACK
	static_data["signature_font"] = FOUNTAIN_PEN_FONT
	return static_data

/obj/item/paper_bundle/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user

	switch(action)
		if("prev_page")
			if(!user.can_admin_interact() && !((src in user.contents) || (istype(loc, /obj/item/folder) && (loc in user.contents))))
				to_chat(user, span_notice("You need to hold it in your hands to change pages."))
				return TRUE
			if(page > 1)
				page--
				playsound(loc, SFX_PAGE_TURN, 50, TRUE)
				SStgui.update_uis(src)
			return TRUE

		if("next_page")
			if(!user.can_admin_interact() && !((src in user.contents) || (istype(loc, /obj/item/folder) && (loc in user.contents))))
				to_chat(user, span_notice("You need to hold it in your hands to change pages."))
				return TRUE
			if(page < length(papers))
				page++
				playsound(loc, SFX_PAGE_TURN, 50, TRUE)
				SStgui.update_uis(src)
			return TRUE

		if("remove_page")
			if(!((src in user.contents) || (istype(loc, /obj/item/folder) && (loc in user.contents))))
				to_chat(user, span_notice("You need to hold it in your hands to remove pages."))
				return TRUE
			var/obj/item/removed = papers[page]
			papers -= removed
			if(istype(removed, /obj/item/photo))
				photos--
				LAZYREMOVE(photo_icon_cache, removed.UID())
			amount--
			if(page > length(papers))
				page = max(1, length(papers))

			if(length(papers) == 1)
				var/obj/item/last_item = papers[1]
				papers -= last_item
				var/atom/old_loc = loc
				ui.close()
				removed.forceMove_turf()
				user.put_in_hands(removed, ignore_anim = FALSE)
				if(old_loc == user)
					last_item.forceMove_turf()
					user.temporarily_remove_item_from_inventory(src, force = TRUE)
					user.put_in_hands(last_item, ignore_anim = FALSE)
				else
					last_item.forceMove(old_loc)
				qdel(src)
				old_loc?.update_appearance()
				return TRUE

			removed.forceMove_turf()
			user.put_in_hands(removed, ignore_anim = FALSE)
			to_chat(user, span_notice("You remove the [removed.name] from the bundle."))
			update_appearance(UPDATE_ICON|UPDATE_DESC)
			SStgui.update_uis(src)
			return TRUE

	var/obj/item/paper/active_paper = papers[page]
	if(istype(active_paper))
		. = active_paper.ui_act(action, params, ui)
		if(.)
			SStgui.update_uis(src)
		return .

	return FALSE

GAME_VERB_SRC(/obj/item/paper_bundle, rename, usr, "Переименовать пачку", VERB_CATEGORY_HIDDEN)

	var/n_name = tgui_input_text(usr, "What would you like to label the bundle?", "Bundle Labelling", name)
	if(!Adjacent(usr) || !n_name || usr.stat)
		return
	name = "[(n_name ? "[n_name]" : "paper bundle")]"
	add_fingerprint(usr)
	return

GAME_VERB_SRC(/obj/item/paper_bundle, remove_all, usr, "Распустить пачку", VERB_CATEGORY_HIDDEN)
	if(!Adjacent(usr) || usr.stat)
		return
	to_chat(usr, span_notice("You loosen the bundle."))
	for(var/obj/item/page in papers)
		page.forceMove_turf(usr.loc)
		page.layer = initial(page.layer)
		page.plane = initial(page.plane)
		page.add_fingerprint(usr)
	LAZYCLEARLIST(papers)
	usr.temporarily_remove_item_from_inventory(src)
	qdel(src)
	return

/obj/item/paper_bundle/update_desc(updates = ALL)
	. = ..()
	if(amount == (photos - 1))
		desc = "[photos] photos clipped together." // In case you clip 2 photos together and remove the paper
		return

	else if(((amount + 1) - photos) >= 2) // extra papers + original paper - photos
		desc = "[(amount + 1) - photos] papers clipped to each other."

	else
		desc = "A single sheet of paper."
	if(photos)
		desc += "\nThere [photos == 1 ? "is a photo" : "are [photos] photos"] attached to it."

/obj/item/paper_bundle/update_icon_state()
	if(length(contents))
		var/obj/item/paper/P = contents[1]
		icon_state = P.icon_state // must have an icon_state to show up on clipboards

/obj/item/paper_bundle/update_overlays()
	. = ..()
	underlays.Cut()

	var/counter = 0
	for(var/obj/item/thing as anything in papers)
		if(istype(thing, /obj/item/paper))
			if(length(underlays) >= 3)
				continue
			var/image/sheet = image('icons/obj/service/bureaucracy.dmi', thing.icon_state)
			sheet.pixel_w -= min(1 * counter, 2)
			sheet.pixel_z -= min(1 * counter, 2)
			pixel_w = min(0.5 * counter, 1)
			pixel_z = min(1 * counter, 2)
			underlays += sheet
			counter++

		else if(istype(thing, /obj/item/photo))
			var/obj/item/photo/picture = thing
			. += picture.tiny

	. += "clip"

