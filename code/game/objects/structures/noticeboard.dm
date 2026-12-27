
#define MAX_ICON_STATES_FOR_NOTICES 12

/obj/structure/noticeboard
	name = "notice board"
	desc = "Доска, на которую прикалывают важные объявления."
	gender = FEMALE
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "nboard"
	anchored = TRUE
	max_integrity = 150
	var/notices = 0

/obj/structure/noticeboard/get_ru_names()
	return alist(
		NOMINATIVE = "доска объявлений",
		GENITIVE = "доски объявлений",
		DATIVE = "доске объявлений",
		ACCUSATIVE = "доску объявлений",
		INSTRUMENTAL = "доской объявлений",
		PREPOSITIONAL = "доске объявлений",
	)

/obj/structure/noticeboard/Initialize(mapload)
	. = ..()
	for(var/obj/item/paper/paper in loc)
		paper.forceMove(src)
		notices++
	update_icon(UPDATE_OVERLAYS)

/obj/structure/noticeboard/update_overlays()
	. = list()
	for(var/I in 1 to notices)
		if(I > MAX_ICON_STATES_FOR_NOTICES)
			break
		. += image(src.icon, icon_state = "[src.icon_state][I]")

/obj/structure/noticeboard/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/paper))	//attaching papers!!
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		add_fingerprint(user)
		notices++
		update_icon(UPDATE_OVERLAYS)
		to_chat(user, span_notice("Вы прикалываете лист к доске объявлений."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/structure/noticeboard/attack_hand(mob/user)
	add_fingerprint(user)
	var/list/dat = list()
	dat += "<b>Доска объявлений</b><br>"
	var/uid = UID()
	for(var/obj/item/paper/P in src)
		dat += "<a href='byond://?src=[uid];read=[P.UID()]'>[P.get_paperwork_display_name()]</a> <a href='byond://?src=[uid];write=[P.UID()]'>Написать</a> <a href='byond://?src=[uid];remove=[P.UID()]'>Снять</a><br>"
	var/datum/browser/popup = new(user, "noticeboard", "Объявления")
	popup.set_content(dat.Join(""))
	popup.open(TRUE)
	onclose(user, "noticeboard")

/obj/structure/noticeboard/screwdriver_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 1 SECONDS, volume = I.tool_volume))
		return
	to_chat(user, span_notice("Вы снимаете [declent_ru(ACCUSATIVE)] при помощи [I.declent_ru(GENITIVE)]."))
	new /obj/item/noticeboard(src.loc)
	for(var/obj/item/paper/paper in src)
		paper.forceMove_turf()
	qdel(src)

/obj/structure/noticeboard/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		new /obj/item/stack/sheet/wood(loc, 5)
		..()

/obj/structure/noticeboard/Topic(href, href_list)
	..()
	usr.set_machine(src)
	if(href_list["remove"])
		if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED))	//For when a player is handcuffed while they have the notice window open
			return
		var/obj/item/paper/paper = locateUID(href_list["remove"])
		if(istype(paper) && paper.loc == src)
			paper.forceMove_turf()	//dump paper on the floor because you're a clumsy fuck
			paper.add_fingerprint(usr)
			add_fingerprint(usr)
			notices--
			update_icon(UPDATE_OVERLAYS)
			usr.put_in_hands(paper, ignore_anim = FALSE)

	if(href_list["write"])
		if(usr.incapacitated || HAS_TRAIT(usr, TRAIT_HANDS_BLOCKED)) //For when a player is handcuffed while they have the notice window open
			return
		var/obj/item/paper/paper = locateUID(href_list["write"])
		if(istype(paper) && paper.loc == src) //ifthe paper's on the board
			if(is_pen(usr.r_hand)) //and you're holding a pen
				add_fingerprint(usr)
				paper.show_content(usr, infolinks = TRUE)
			else if(is_pen(usr.l_hand)) //check other hand for pen
				add_fingerprint(usr)
				paper.show_content(usr, infolinks = TRUE)
			else
				to_chat(usr, span_notice("Нечем писать!"))

	if(href_list["read"])
		var/obj/item/paper/paper = locateUID(href_list["read"])
		if(istype(paper) && paper.loc == src)
			paper.show_content(usr)
	return

/obj/item/noticeboard
	name = "notice board"
	desc = "Доска, на которую прикалывают важные объявления."
	gender = FEMALE
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "nboard"
	resistance_flags = FLAMMABLE

/obj/item/noticeboard/get_ru_names()
	return alist(
		NOMINATIVE = "доска объявлений",
		GENITIVE = "доски объявлений",
		DATIVE = "доске объявлений",
		ACCUSATIVE = "доску объявлений",
		INSTRUMENTAL = "доской объявлений",
		PREPOSITIONAL = "доске объявлений",
	)

/obj/item/noticeboard/screwdriver_act(mob/living/user, obj/item/I)
	if(!isturf(user.loc))
		return
	var/static/list/directions = list("Север" = NORTH, "Восток" = EAST, "Юг" = SOUTH, "Запад" = WEST, "Отмена" = NONE)
	var/direction = tgui_input_list(usr, "С какой стороны закрепить доску?", "Установка доски", directions)
	if(!directions[direction])
		return
	if(QDELETED(src))
		return
	if(!isturf(user.loc) || !Adjacent(user))
		return
	var/obj/structure/noticeboard/noticeboard = new(user.loc)
	switch(directions[direction])
		if(NORTH)
			noticeboard.pixel_y = 32
		if(EAST)
			noticeboard.pixel_x = 32
		if(SOUTH)
			noticeboard.pixel_y = -32
		if(WEST)
			noticeboard.pixel_x = -32
	src.transfer_fingerprints_to(noticeboard)
	to_chat(user, span_notice("Вы закрепляете [noticeboard.declent_ru(ACCUSATIVE)] при помощи [I.declent_ru(GENITIVE)]."))
	qdel(src)

#undef MAX_ICON_STATES_FOR_NOTICES
