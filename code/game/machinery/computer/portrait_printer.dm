/// how much paper it takes from the printer to create a canvas.
#define CANVAS_PAPER_COST 10
/**
 * ## the art gallery viewer/printer!
 *
 * Program that lets the curator (or anyone really) browse all of the portraits in the database
 * Stationary consoles can also print them out as they please as long as they've enough paper
 */
/obj/machinery/computer/portrait_printer
	name = "Portrait Printer"
	desc = "\"Галактика искусств\" Марлоу Триби. Консоль подключается к художественной платформе сообщества Спинвард-сектора для просмотра и печати картин. Печать доступна только на стационарных консолях."
	use_power = ACTIVE_POWER_USE
	idle_power_usage = 20
	active_power_usage = 80
	light_color = LIGHT_COLOR_DIM_YELLOW
	circuit = /obj/item/circuitboard/portrait_printer
	/**
	* The last input in the search tab, stored here and reused in the UI to show successive users if
	* the current list of paintings is limited to the results of a search or not.
	*/
	/// The amount of paper currently stored in the cosole
	var/stored_paper = 10
	///The max amount of paper that can be held at once.
	var/max_paper = 30
	var/search_string
	/// Whether the search function will check the title of the painting or the author's name.
	var/search_mode = PAINTINGS_FILTER_SEARCH_TITLE
	/// Stores the result of the search, for later access.
	var/list/matching_paintings

/obj/machinery/computer/portrait_printer/get_ru_names()
	return alist(
		NOMINATIVE = "принтер картин",
		GENITIVE = "принтера картин",
		DATIVE = "принтеру картин",
		ACCUSATIVE = "принтер картин",
		INSTRUMENTAL = "принтером картин",
		PREPOSITIONAL = "принтере картин",
	)

/obj/machinery/computer/portrait_printer/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	ui_interact(user)

/obj/machinery/computer/portrait_printer/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "NtosPortraitPrinter")
		ui.open()

/obj/machinery/computer/portrait_printer/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	. = ..()
	if(istype(tool, /obj/item/paper))
		return paper_act(user, tool)

/obj/machinery/computer/portrait_printer/proc/paper_act(mob/user, obj/item/paper/new_paper)
	if(stored_paper >= max_paper)
		balloon_alert(user, "нет места!")
		return ITEM_INTERACT_BLOCKING
	if(!user.temporarily_remove_item_from_inventory(new_paper))
		return ITEM_INTERACT_BLOCKING
	balloon_alert(user, "бумага вставлена")
	qdel(new_paper)
	playsound(src, 'sound/machines/computer/paper_insert.ogg', 40, vary = TRUE)
	stored_paper++
	return ITEM_INTERACT_SUCCESS

/obj/machinery/computer/portrait_printer/examine(mob/user)
	. = ..()
	if(IsReachableBy(user))
		. += span_notice("Бумага: [stored_paper] / [max_paper].")

/obj/machinery/computer/portrait_printer/ui_static_data(mob/user)
	. = ..()
	.["is_console"] = TRUE

/obj/machinery/computer/portrait_printer/ui_data(mob/user)
	var/list/data = list()
	data["paintings"] = matching_paintings || SSpersistent_paintings.painting_ui_data()
	data["search_string"] = search_string
	data["search_mode"] = search_mode == PAINTINGS_FILTER_SEARCH_TITLE ? "Название" : "Автор"
	return data

/obj/machinery/computer/portrait_printer/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/portraits)
	)

/obj/machinery/computer/portrait_printer/ui_act(action, params, datum/tgui/ui, datum/ui_state/state)
	. = ..()

	if(!isliving(ui.user))
		return

	switch(action)
		if("search")
			if(search_string != params["to_search"])
				search_string = params["to_search"]
				generate_matching_paintings_list()
			. = TRUE
		if("change_search_mode")
			search_mode = search_mode == PAINTINGS_FILTER_SEARCH_TITLE ? PAINTINGS_FILTER_SEARCH_CREATOR : PAINTINGS_FILTER_SEARCH_TITLE
			generate_matching_paintings_list()
			. = TRUE
		if("print")
			print_painting(params["selected"])
		/*
		if("download")
			download_painting(params["selected"])
		*/

/obj/machinery/computer/portrait_printer/proc/generate_matching_paintings_list()
	matching_paintings = null
	if(!search_string)
		return
	matching_paintings = SSpersistent_paintings.painting_ui_data(filter = search_mode, search_text = search_string)

/obj/machinery/computer/portrait_printer/proc/print_painting(selected_painting)
	if(stored_paper < CANVAS_PAPER_COST)
		to_chat(usr, span_notice("Ошибка печати: требуется не менее [CANVAS_PAPER_COST] лист[DECL_A_OV_OV(CANVAS_PAPER_COST)] бумаги."))
		return

	//canvas printing!
	var/datum/painting/chosen_portrait = locateUID(selected_painting)

	var/obj/item/canvas/new_canvas = chosen_portrait.spawn_canvas(get_turf(src))
	if(!new_canvas)
		to_chat(usr, span_notice("Ошибка печати: неизвестная ошибка."))
		return

	stored_paper -= CANVAS_PAPER_COST
	to_chat(usr, span_notice("Вы напечатали картину \"[chosen_portrait.title]\" на новом холсте."))
	playsound(src, 'sound/machines/printer.ogg', 100, TRUE)

/obj/machinery/computer/portrait_printer/mouse_drop_receive(atom/dropping, mob/user, params)
	. = ..()
	if(istype(dropping, /obj/item/paper_bin))
		paper_bin_act(dropping, user)

/obj/machinery/computer/portrait_printer/proc/paper_bin_act(obj/item/paper_bin/bin, mob/user)
	if(bin.amount == 0)
		balloon_alert(user, "корзина пустая!")
		return
	for(var/obj/item/paper/paper in bin.contents)
		if(stored_paper >= max_paper)
			return
		qdel(paper)
		stored_paper++
		bin.amount--
	var/transfer_amount = min(bin.amount, max_paper - stored_paper)
	stored_paper += transfer_amount
	bin.amount -= transfer_amount
	bin.update_appearance(UPDATE_ICON)
	playsound(src, 'sound/machines/computer/paper_insert.ogg', 40, vary = TRUE)

/*
/obj/machinery/computer/portrait_printer/proc/download_painting(selected_painting)
	var/datum/painting/chosen_portrait = locate(selected_painting) in SSpersistent_paintings.paintings
	var/icon/portrait_icon = chosen_portrait.get_icon()
	var/datum/computer_file/image/image_file = new(portrait_icon, display_name = chosen_portrait.title, source_photo_or_painting = chosen_portrait)
	if(!computer.store_file(image_file, usr))
		to_chat(usr, span_notice("Unable to download [chosen_portrait.title].[/datum/computer_file/image::filetype]."))
		return
	to_chat(usr, span_notice("Downloaded [chosen_portrait.title].[/datum/computer_file/image::filetype]."))
*/
#undef CANVAS_PAPER_COST
