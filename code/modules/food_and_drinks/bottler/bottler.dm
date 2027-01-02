//adjust these to change the maximum capacity of the bottler for each container type
#define MAX_GLASS 10
#define MAX_PLAST 20
#define MAX_METAL 25

//adjust these to change the number of containers the bottler will make per sheet
#define RATIO_GLASS 1
#define RATIO_PLAST 2
#define RATIO_METAL 5

/obj/machinery/bottler
	name = "bottler unit"
	desc = "Смешивает ингредиенты и разливает готовый напиток по бутылкам или банкам."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "bottler_off"
	density = TRUE
	anchored = TRUE
	var/list/slots[3]
	var/list/datum/bottler_recipe/available_recipes
	var/list/acceptable_items
	var/list/containers = list("glass bottle" = 10, "plastic bottle" = 20, "metal can" = 25)
	var/bottling = FALSE

/obj/machinery/bottler/get_ru_names()
	return alist(
		NOMINATIVE = "автомат розлива",
		GENITIVE = "автомата розлива",
		DATIVE = "автомату розлива",
		ACCUSATIVE = "автомат розлива",
		INSTRUMENTAL = "автоматом розлива",
		PREPOSITIONAL = "автомате розлива",
	)

/obj/machinery/bottler/Initialize(mapload)
	. = ..()
	if(!available_recipes)
		available_recipes = list()
		acceptable_items = list()
		//These are going to be acceptable even if they aren't in a recipe
		acceptable_items |= /obj/item/reagent_containers/food/snacks
		acceptable_items |= /obj/item/reagent_containers/cup/soda_cans
		//the rest is based on what is used in recipes so we don't have people destroying the nuke disc
		for(var/type in subtypesof(/datum/bottler_recipe))
			var/datum/bottler_recipe/recipe = new type
			if(recipe.result) // Ignore recipe subtypes that lack a result
				available_recipes += recipe
				for(var/i = 1, i <= length(recipe.ingredients), i++)
					acceptable_items |= recipe.ingredients[i]
			else
				qdel(recipe)

/obj/machinery/bottler/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(is_type_in_list(I, acceptable_items))
		add_fingerprint(user)
		if(istype(I, /obj/item/reagent_containers/food/snacks))
			var/obj/item/reagent_containers/food/snacks/snack = I
			//This prevents us from using empty foods, should one occur due to some sort of error
			if(snack.reagents && !snack.reagents.total_volume)
				to_chat(user, span_warning("Автомат не принимает [snack.declent_ru(ACCUSATIVE)]."))
				return ATTACK_CHAIN_BLOCKED_ALL
			if(!user.drop_transfer_item_to_loc(snack, src))
				return ..()
			insert_item(snack, user)
			return ATTACK_CHAIN_BLOCKED_ALL

		if(istype(I, /obj/item/reagent_containers/cup/soda_cans))
			var/obj/item/reagent_containers/cup/soda_cans/can = I
			if(!can.reagents)
				to_chat(user, span_warning("Автомат не принимает [can.declent_ru(ACCUSATIVE)]."))
				return ATTACK_CHAIN_PROCEED
			//This prevents us from using opened cans that still have something in them
			if(can.canopened && can.reagents.total_volume)
				to_chat(user, span_warning("Для приготовления напитков подходят только запечатанные банки и бутылки."))
				return ATTACK_CHAIN_PROCEED
			if(!user.drop_transfer_item_to_loc(can, src))
				return ..()
			if(can.reagents.total_volume)
				//Full cans that are unopened get inserted for processing as ingredients
				insert_item(can, user)
			else
				//Empty cans get recycled, even if they have somehow remained unopened due to some sort of error
				recycle_container(can)
			return ATTACK_CHAIN_BLOCKED_ALL

		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		insert_item(I, user)
		return ATTACK_CHAIN_BLOCKED_ALL

	//Crushed cans (and bottles) are returnable still
	if(istype(I, /obj/item/trash/can))
		add_fingerprint(user)
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		recycle_container(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	//Sheets of materials can replenish the machine's supply of drink containers (when people inevitably don't return them)
	if(istype(I, /obj/item/stack/sheet))
		add_fingerprint(user)
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		process_sheets(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	//If it doesn't qualify in the above checks, we don't want it. Inform the person so they (ideally) stop trying to put the nuke disc in.
	to_chat(user, span_warning("Похоже, для этого автомата такой предмет не подходит."))
	return ATTACK_CHAIN_PROCEED

/obj/machinery/bottler/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	set_anchored(!anchored)
	if(anchored)
		WRENCH_ANCHOR_MESSAGE
	else
		WRENCH_UNANCHOR_MESSAGE

/obj/machinery/bottler/proc/insert_item(obj/item/O, mob/user)
	if(!O || !user)
		return
	if(slots[1] && slots[2] && slots[3])
		to_chat(user, span_warning("Все лотки заняты. Извлеките ингредиенты или приготовьте напиток."))
		return
	var/slot_inserted = 0
	for(var/i = 1, i <= length(slots), i++)
		if(!slots[i])
			slots[i] = O
			slot_inserted = i
			break
	if(!slot_inserted)
		to_chat(user, span_warning("Что-то пошло не так: автомат выплёвывает [O.declent_ru(ACCUSATIVE)]."))
		O.forceMove(loc)
	else
		to_chat(user, span_notice("Вы кладёте [O.declent_ru(ACCUSATIVE)] в лоток №[slot_inserted]."))
		O.forceMove(src)
	updateUsrDialog()

/obj/machinery/bottler/proc/eject_items(slot)
	var/obj/item/O = null
	if(!slot)
		for(var/i = 1, i <= length(slots), i++)
			if(slots[i])
				O = slots[i]
				O.forceMove(loc)
				slots[i] = null
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] пищит и выгружает содержимое всех лотков."))
	else
		if(slots[slot])		//ensures the tray actually has something to eject so we don't runtime on trying to reference null
			O = slots[slot]
			O.forceMove(loc)
			slots[slot] = null
			visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] пищит и выдаёт [O.declent_ru(ACCUSATIVE)] из лотка №[slot]."))
	updateUsrDialog()

/obj/machinery/bottler/proc/recycle_container(obj/item/O)
	if(!O)
		return
	var/con_type
	var/max_define
	if(istype(O, /obj/item/trash/can))
		var/obj/item/trash/can/C = O
		if(C.is_glass)
			con_type = "glass bottle"
			max_define = MAX_GLASS
		else if(C.is_plastic)
			con_type = "plastic bottle"
			max_define = MAX_PLAST
		else
			con_type = "metal can"
			max_define = MAX_METAL
	else if(istype(O, /obj/item/reagent_containers/cup/soda_cans))
		var/obj/item/reagent_containers/cup/soda_cans/C = O
		if(C.is_glass)
			con_type = "glass bottle"
			max_define = MAX_GLASS
		else if(C.is_plastic)
			con_type = "plastic bottle"
			max_define = MAX_PLAST
		else
			con_type = "metal can"
			max_define = MAX_METAL
	if(con_type)
		if(containers[con_type] < max_define)
			containers[con_type]++
			visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] коротко жужжит, подготавливая тару к повторному использованию."))
			qdel(O)
			updateUsrDialog()
		else
			visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] не принимает тару: отсек заполнен. Сначала разлейте напитки."))
			O.forceMove(loc)

/obj/machinery/bottler/proc/process_sheets(obj/item/stack/sheet/S)
	if(!S)
		return
	S.forceMove(loc)
	var/con_type
	var/max_define
	var/mat_ratio
	//Glass sheets for glass bottles (1 bottle per sheet)
	if(istype(S, /obj/item/stack/sheet/glass))
		con_type = "glass bottle"
		max_define = MAX_GLASS
		mat_ratio = RATIO_GLASS
	else if(istype(S, /obj/item/stack/sheet/plastic))
		con_type = "plastic bottle"
		max_define = MAX_PLAST
		mat_ratio = RATIO_PLAST
	else if(istype(S, /obj/item/stack/sheet/metal))
		con_type = "metal can"
		max_define = MAX_METAL
		mat_ratio = RATIO_METAL
	else
		visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] возвращает неподходящий материал."))
		return
	var/missing
	var/sheets_needed
	var/sheets_to_use
	if(con_type)
		missing = max_define - containers[con_type]
		sheets_needed = round(missing / mat_ratio, 1)
		if(missing % mat_ratio)
			sheets_needed += 1
		sheets_to_use = min(sheets_needed, S.amount)
	if(missing)
		visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] с гулом перерабатывает материал в тару. Израсходовано листов: [sheets_to_use]."))
		containers[con_type] += sheets_to_use * mat_ratio
		containers[con_type] = min(containers[con_type], max_define)
		S.use(sheets_to_use)
	else
		visible_message(span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] возвращает материал: отсек для такой тары уже заполнен."))

/obj/machinery/bottler/proc/select_recipe()
	for(var/datum/bottler_recipe/recipe in available_recipes)
		var/number_matches = 0
		for(var/i = 1, i <= length(slots), i++)
			var/obj/item/O = slots[i]
			if(istype(O, recipe.ingredients[i]))
				number_matches++
		if(number_matches == 3)
			return recipe
	return null

/obj/machinery/bottler/proc/dispense_empty_container(container)
	var/con_type
	var/obj/item/reagent_containers/cup/soda_cans/bottler/drink_container
	switch(container)
		if(1)	//glass bottle
			con_type = "glass bottle"
			drink_container = /obj/item/reagent_containers/cup/soda_cans/bottler/glass_bottle
		if(2)	//plastic bottle
			con_type = "plastic bottle"
			drink_container = /obj/item/reagent_containers/cup/soda_cans/bottler/plastic_bottle
		if(3)	//metal can
			con_type = "metal can"
			drink_container = /obj/item/reagent_containers/cup/soda_cans/bottler/metal_can
	if(containers[con_type])
		//empties aren't sealed, so let's open it quietly
		drink_container = new drink_container()
		drink_container.canopened = TRUE
		drink_container.container_type |= OPENCONTAINER
		drink_container.forceMove(loc)
		containers[con_type]--

/obj/machinery/bottler/proc/process_ingredients(container)
	//stop if we have ZERO ingredients (what would you process?)
	if(!slots[1] && !slots[2] && !slots[3])
		visible_message(span_warning("Лотки пусты! Сначала загрузите ингредиенты."))
		return
	//prep a container
	var/obj/item/reagent_containers/cup/soda_cans/bottler/drink_container
	var/con_type
	switch(container)
		if(1)	//glass bottle
			con_type = "glass bottle"
			drink_container = /obj/item/reagent_containers/cup/soda_cans/bottler/glass_bottle
		if(2)	//plastic bottle
			con_type = "plastic bottle"
			drink_container = /obj/item/reagent_containers/cup/soda_cans/bottler/plastic_bottle
		if(3)	//metal can
			con_type = "metal can"
			drink_container = /obj/item/reagent_containers/cup/soda_cans/bottler/metal_can

	if(!con_type)
		visible_message(span_warning("Ошибка 404: тара для напитка не найдена."))
		return
	if(!containers[con_type])
		visible_message(span_warning("Ошибка 503: выбранная тара закончилась."))
		return
	else
		drink_container = new drink_container()
		containers[con_type]--
	//select and process a recipe based on inserted ingredients
	visible_message(span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] гудит, смешивая ингредиенты..."))
	bottling = TRUE
	update_icon(UPDATE_ICON_STATE)
	var/datum/bottler_recipe/recipe_to_use = select_recipe()
	if(!recipe_to_use)
		//bad recipe, ruins the drink
		var/contents = pick("густая жижа", "едкий осадок", "неописуемая бурда", "мерзкое на вид варево", "нечто жидкое и жуткое")
		visible_message(span_warning("В [drink_container.declent_ru(PREPOSITIONAL)] булькает [contents]..."))
		drink_container.reagents.add_reagent(pick(/datum/reagent/questionmark, /datum/reagent/toxic_slurry, /datum/reagent/consumable/meatslurry, /datum/reagent/glowing_slurry, /datum/reagent/fishwater), pick(30, 50))
		drink_container.name = "Liquid Mistakes"
		drink_container.set_drink_label("Жидкая ошибка")
		drink_container.desc = "ВНИМАНИЕ: за вкус содержимого никто не ручается. Пейте на свой страх и риск."
	else
		//good recipe, make it
		visible_message(span_notice("В [drink_container.declent_ru(ACCUSATIVE)] льётся аппетитный на вид напиток!"))
		drink_container.reagents.add_reagent(recipe_to_use.result, 50)
		drink_container.name = "[recipe_to_use.name]"
		drink_container.set_drink_label(recipe_to_use.ru_name)
		drink_container.desc = "[recipe_to_use.description]"
	flick("bottler_on", src)
	spawn(45)
		resetSlots()
		bottling = FALSE
		update_icon(UPDATE_ICON_STATE)
		drink_container.forceMove(loc)
		updateUsrDialog()

/obj/machinery/bottler/attack_ai(mob/user)
	attack_hand(user)

/obj/machinery/bottler/attack_ghost(mob/user)
	attack_hand(user)

/obj/machinery/bottler/attack_hand(mob/user)
	if(stat & BROKEN)
		return

	if(..())
		return TRUE

	add_fingerprint(user)
	interact(user)

/obj/machinery/bottler/interact(mob/user)
	user.set_machine(src)
	//html ahoy
	var/dat = {"<!DOCTYPE html><meta charset="UTF-8">"}
	if(bottling)
		dat = "<h2>Идёт розлив, подождите...</h2>"
	else
		dat += "<table border='1' style='width:75%'>"
		dat += "<tr>"
		dat += "<th colspan='3'>Запас тары</th>"
		dat += "</tr>"
		dat += "<tr>"
		dat += "<td>Стеклянные бутылки: [containers["glass bottle"]]</td>"
		dat += "<td>Пластиковые бутылки: [containers["plastic bottle"]]</td>"
		dat += "<td>Металлические банки: [containers["metal can"]]</td>"
		dat += "</tr>"
		dat += "<tr>"
		if(containers["glass bottle"])
			dat += "<td><a href='byond://?src=[UID()];dispense=1'>Выдать</a></td>"
		else
			dat += "<td>Нет в наличии</td>"
		if(containers["plastic bottle"])
			dat += "<td><a href='byond://?src=[UID()];dispense=2'>Выдать</a></td>"
		else
			dat += "<td>Нет в наличии</td>"
		if(containers["metal can"])
			dat += "<td><a href='byond://?src=[UID()];dispense=3'>Выдать</a></td>"
		else
			dat += "<td>Нет в наличии</td>"
		dat += "</tr>"
		dat += "</table>"
		dat += "<hr>"
		dat += "<table border='1' style='width:75%'>"
		dat += "<tr>"
		dat += "<th colspan='4'>Лотки для ингредиентов</th>"
		dat += "</tr>"

		dat += "<tr>"
		for(var/i = 1, i <= length(slots), i++)
			var/obj/O = slots[i]
			if(O)
				dat += "<td>[icon2html(O, user)]<br>[O.declent_ru(NOMINATIVE)]</td>"
			else
				dat += "<td>Пусто</td>"

		if(slots[1] && slots[2] && slots[3])
			dat += "<td><a href='byond://?src=[UID()];process=1'>Приготовить напиток</a></td>"
		else
			dat += "<td>Не хватает ингредиентов</td>"
		dat += "</tr>"

		dat += "<tr>"
		for(var/i = 1, i <= length(slots), i++)
			if(slots[i])
				dat += "<td><a href='byond://?src=[UID()];eject=[i]'>Извлечь</a></td>"
			else
				dat += "<td>—</td>"
		dat += "<td><a href='byond://?src=[UID()];eject=0'>Извлечь всё</a></td>"
		dat += "</tr>"
		dat += "</table>"
		dat += "<hr>"
		dat += "<p>Загрузите три ингредиента и нажмите \"Приготовить напиток\". Перед началом розлива выберите тару.</p>"
		dat += "<p>Чтобы пополнить запас тары, загрузите пустые бутылки и банки либо листы стекла, пластика или металла.</p>"
	var/datum/browser/popup = new(user, "bottler", "Автомат розлива", 575, 400)
	popup.set_content(dat)
	popup.open()

/obj/machinery/bottler/Topic(href, href_list)
	if(..())
		return 1
	if(bottling)
		return

	add_fingerprint(usr)
	usr.set_machine(src)

	if(href_list["process"])
		var/list/choices = list("Стеклянная бутылка" = 1, "Пластиковая бутылка" = 2, "Металлическая банка" = 3)
		var/selection = tgui_input_list(usr, "Во что разлить напиток?", "Выбор тары", choices)
		if(!selection)
			return
		else
			selection = choices[selection]
			process_ingredients(selection)

	if(href_list["eject"])
		var/slot = text2num(href_list["eject"])
		eject_items(slot)

	if(href_list["dispense"])
		var/container = text2num(href_list["dispense"])
		dispense_empty_container(container)

	updateUsrDialog()
	return

/obj/machinery/bottler/update_icon_state()
	if(stat & BROKEN)
		icon_state = "bottler_broken"
	else if(bottling)
		icon_state = "bottler_on"
	else
		icon_state = "bottler_off"

/obj/machinery/bottler/proc/resetSlots()
	QDEL_LIST_ASSOC_VAL(slots)
	slots.len = 3

#undef MAX_GLASS
#undef MAX_PLAST
#undef MAX_METAL
#undef RATIO_GLASS
#undef RATIO_PLAST
#undef RATIO_METAL
