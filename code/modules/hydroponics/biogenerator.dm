/// The base amount of plants that can be stored before taking our matter bin into account.
#define BASE_MAX_STORABLE_PLANTS 40

/obj/machinery/biogenerator
	name = "biogenerator"
	desc = "Перерабатывает растения в биомассу, из которой можно изготовить полезные вещи."
	icon = 'icons/obj/machines/biogenerator.dmi'
	icon_state = "biogen-empty"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 40
	/// Is the biogenerator curretly grinding up plants?
	var/processing = FALSE
	/// The container that is used to store reagents from certain products.
	var/obj/item/reagent_containers/cup/container
	/// The amount of biomass stored in the machine.
	var/biomass = 0
	/// Used to modify the cost of producing items. A higher number means cheaper costs.
	var/efficiency = 0
	/// Used to modify how much biomass is produced by grinding plants. A higher number means more biomass.
	var/productivity = 0
	/// A list of plants currently stored plants in the biogenerator.
	var/list/stored_plants = list()
	/// The maximum amount of plants the biogenerator can store.
	var/max_storable_plants = BASE_MAX_STORABLE_PLANTS
	/// A reference to the biogenerator's research, which contains designs that it can build.
	var/datum/research/files
	/// A list which holds all categories and items the biogenator has available. Used with the UI to save having to rebuild this every time someone opens it.
	var/list/product_list = list()
	/// The [/datum/design]'s categories which can be produced by this machine and can be uploaded via a disk.
	var/static/list/categories = list(BIOGEN_CHEMICALS, BIOGEN_ORGANIC, BIOGEN_LEATHER_CLOTH, BIOGEN_CUBES, BIOGEN_FOOD)

/obj/machinery/biogenerator/get_ru_names()
	return alist(
		NOMINATIVE = "биогенератор",
		GENITIVE = "биогенератора",
		DATIVE = "биогенератору",
		ACCUSATIVE = "биогенератор",
		INSTRUMENTAL = "биогенератором",
		PREPOSITIONAL = "биогенераторе",
	)

/obj/machinery/biogenerator/Initialize(mapload)
	. = ..()
	files = new(src)
	component_parts = list()
	component_parts += new /obj/item/circuitboard/biogenerator(null)
	component_parts += new /obj/item/stock_parts/matter_bin(null)
	component_parts += new /obj/item/stock_parts/manipulator(null)
	component_parts += new /obj/item/stack/sheet/glass(null)
	component_parts += new /obj/item/stack/cable_coil(null, 1)
	RefreshParts()

/obj/machinery/biogenerator/Destroy()
	QDEL_NULL(container)
	QDEL_NULL(files)
	QDEL_LIST(stored_plants)
	return ..()

/obj/machinery/biogenerator/ex_act(severity, target)
	container?.ex_act(severity, target)
	return ..()

/obj/machinery/biogenerator/handle_atom_del(atom/A)
	..()
	if(A != container)
		return
	container = null
	update_icon(UPDATE_ICON_STATE)
	SStgui.update_uis(src)

/obj/machinery/biogenerator/RefreshParts()
	var/effeciency_prev = efficiency
	efficiency = 0
	productivity = 0
	max_storable_plants = BASE_MAX_STORABLE_PLANTS

	for(var/obj/item/stock_parts/matter_bin/B in component_parts)
		productivity += B.rating
		max_storable_plants *= B.rating
	for(var/obj/item/stock_parts/manipulator/M in component_parts)
		efficiency += M.rating

	if(effeciency_prev != efficiency)
		update_ui_product_list() // We have have a higher `efficiency` now, and need to re-calc the product costs.

/obj/machinery/biogenerator/update_icon_state()
	if(panel_open)
		icon_state = "biogen-empty-o"
	else if(!container)
		icon_state = "biogen-empty"
	else if(!processing)
		icon_state = "biogen-stand"
	else
		icon_state = "biogen-work"

/obj/machinery/biogenerator/screwdriver_act(mob/living/user, obj/item/I)
	if(!default_deconstruction_screwdriver(user, "biogen-empty-o", "biogen-empty", I))
		return FALSE
	if(container)
		container.forceMove(loc)
		container = null
	return TRUE

/obj/machinery/biogenerator/crowbar_act(mob/living/user, obj/item/I)
	return default_deconstruction_crowbar(user, I)

/obj/machinery/biogenerator/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(processing)
		to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] занят переработкой."))
		return ATTACK_CHAIN_PROCEED

	if(exchange_parts(user, I))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	add_fingerprint(user)
	if(iscup(I))
		if(panel_open)
			to_chat(user, span_warning("Сначала закройте сервисную панель."))
			return ATTACK_CHAIN_PROCEED
		if(container)
			to_chat(user, span_warning("Внутри уже есть ёмкость: [container.declent_ru(NOMINATIVE)]."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		container = I
		to_chat(user, span_notice("Вы вставили [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."))
		update_icon(UPDATE_ICON_STATE)
		SStgui.update_uis(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/storage/bag/plants))
		var/obj/item/storage/bag/plants/bag = I
		if(length(stored_plants) >= max_storable_plants)
			to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] больше нет места для растений."))
			return ATTACK_CHAIN_PROCEED
		for(var/obj/item/reagent_containers/food/snacks/grown/grown in bag.contents)
			if(length(stored_plants) >= max_storable_plants)
				break
			bag.remove_from_storage(grown, src)
			grown.add_fingerprint(user)
			stored_plants += grown
		if(length(stored_plants) < max_storable_plants)
			to_chat(user, span_notice("Вы пересыпали растения из [bag.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]."))
		else
			to_chat(user, span_notice("Вы заполнили [declent_ru(ACCUSATIVE)] доверху."))
		SStgui.update_uis(src)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/reagent_containers/food/snacks/grown))
		if(length(stored_plants) >= max_storable_plants)
			to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] больше нет места для растений."))
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ..()
		stored_plants += I
		to_chat(user, span_notice("Вы загрузили [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."))
		SStgui.update_uis(src)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/disk/design_disk))
		var/obj/item/disk/design_disk/disk = I
		user.visible_message(
			span_notice("[user] начина[PLUR_ET_YUT(user)] загружать данные с [disk.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы начинаете загружать данные с [disk.declent_ru(GENITIVE)] в [declent_ru(ACCUSATIVE)]..."),
			span_italics("Слышно стрекотание дисковода."),
		)
		processing = TRUE
		SStgui.update_uis(src)
		if(!do_after(user, 1 SECONDS, src))
			processing = FALSE
			SStgui.update_uis(src)
			return ATTACK_CHAIN_PROCEED
		processing = FALSE
		if(files.AddDesign2Known(disk.blueprint))
			to_chat(user, span_notice("Вы добавили новые чертежи в память [declent_ru(GENITIVE)]."))
			update_ui_product_list()
		else
			to_chat(user, span_warning("Данные с [disk.declent_ru(GENITIVE)] уже есть в памяти [declent_ru(GENITIVE)]."))
			SStgui.update_uis(src)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	to_chat(user, span_warning("В [declent_ru(ACCUSATIVE)] нельзя поместить [I.declent_ru(ACCUSATIVE)]."))
	return ATTACK_CHAIN_PROCEED

/**
 * Builds/Updates the `product_list` used by the UI.
 */
/obj/machinery/biogenerator/proc/update_ui_product_list()
	product_list = list()
	for(var/category in categories)
		product_list[category] = list()

	for(var/V in files.known_designs)
		var/datum/design/D = files.known_designs[V]
		for(var/category in categories)
			if(!(category in D.category))
				continue
			product_list[category][D.name] = list(
				"name" = D.name,
				"id" = D.id,
				"cost" = D.materials[MAT_BIOMASS] / efficiency,
				"needs_container" = length(D.make_reagents)
			)

	SStgui.update_uis(src)

/obj/machinery/biogenerator/attack_hand(mob/user)
	if(..())
		return
	ui_interact(user)

/obj/machinery/biogenerator/attack_ghost(mob/user)
	ui_interact(user)

/obj/machinery/biogenerator/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Biogenerator", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/machinery/biogenerator/ui_data(mob/user)
	var/list/data = list(
		"processing" = processing,
		"biomass" = biomass,
		"has_plants" = length(stored_plants) ? TRUE : FALSE
	)
	if(container)
		data["container"] = TRUE
		data["container_curr_reagents"] = container.reagents.total_volume
		data["container_max_reagents"] = container.reagents.maximum_volume
	else
		data["container"] = FALSE

	return data

/obj/machinery/biogenerator/ui_static_data(mob/user)
	return list("product_list" = product_list)

/obj/machinery/biogenerator/ui_act(action, list/params)
	if(..())
		return

	. = TRUE
	switch(action)
		if("activate")
			process_plants(usr)
		if("detach_container")
			detach_container()
		if("eject_plants")
			eject_plants()
		if("create")
			var/datum/design/D = files.known_designs[params["id"]]
			if(!D)
				return
			var/amount = clamp(text2num(params["amount"]), 1, 10)
			create_product(D, amount)

/**
 * Tells the biogenerator to grind up any stored plants, and produce an appropriate amount of biomass.
 *
 * Argumens:
 * * mob/user - the mob who activated the biogenerator
 */
/obj/machinery/biogenerator/proc/process_plants(mob/user)
	if(stat & (NOPOWER | BROKEN))
		return
	if(processing)
		to_chat(user, span_warning("Дождитесь окончания переработки!"))
		return

	processing = TRUE
	SStgui.update_uis(src)
	update_icon(UPDATE_ICON_STATE)

	var/plants_processed = length(stored_plants)
	for(var/obj/plant as anything in stored_plants)
		var/plant_biomass = plant.reagents.get_reagent_amount(/datum/reagent/consumable/nutriment) + plant.reagents.get_reagent_amount(/datum/reagent/consumable/nutriment/plantmatter)
		biomass += max(plant_biomass, 0.1) * 10 * productivity
		qdel(plant)

	stored_plants.Cut()
	playsound(loc, 'sound/machines/blender.ogg', 50, TRUE)
	use_power(plants_processed * 150)
	addtimer(CALLBACK(src, PROC_REF(biogenerator_end_processing)), (plants_processed * 5) / productivity)

/obj/machinery/biogenerator/proc/biogenerator_end_processing()
	processing = FALSE
	SStgui.update_uis(src)
	update_icon(UPDATE_ICON_STATE)

/**
 * Ejects the biogenerator's stored plants
 */
/obj/machinery/biogenerator/proc/eject_plants()
	for(var/obj/plant as anything in stored_plants)
		plant.forceMove(get_turf(src))
	stored_plants.Cut()
	SStgui.update_uis(src)

/**
 * Check if the biogenerator has enough biomass to create the passed in design `D`, times the `mutiplier`.
 *
 * Arguments:
 * * datum/design/D - the design we want to create
 * * multiplier - how many of this design should be built
 */
/obj/machinery/biogenerator/proc/check_cost(datum/design/D, multiplier = 1)
	if(!D.materials[MAT_BIOMASS] || ((D.materials[MAT_BIOMASS] / efficiency) * multiplier) > biomass)
		return FALSE
	return TRUE

/**
 * Check if the biogenerator's `container` can hold the reagents we're trying to give it.
 *
 * Arguments:
 * * datum/design/D - the design we want to create reagents from
 * * multiplier - how many of this design should be built
 */
/obj/machinery/biogenerator/proc/check_container_volume(datum/design/D, multiplier = 1)
	var/sum_reagents = 0
	for(var/R in D.make_reagents)
		sum_reagents +=  D.make_reagents[R]
	sum_reagents *= multiplier

	if(container.reagents.total_volume + sum_reagents > container.reagents.maximum_volume)
		return FALSE
	return TRUE

/**
 * Create biogenerator products and subtracts the appropriate biomass cost.
 *
 * Arguments:
 * * datum/design/D - the design we want to create, or create reagents from
 * * amount - how many of this design should be built
 */
/obj/machinery/biogenerator/proc/create_product(datum/design/D, amount)
	// Creating stack-based items like cloth or cardboard.
	if(ispath(D.build_path, /obj/item/stack))
		if(!check_cost(D, amount))
			return
		new D.build_path(get_turf(src), amount)

	// Filling the `container` with reagents.
	else if(length(D.make_reagents))
		if(!check_container_volume(D, amount))
			return
		for(var/R in D.make_reagents)
			container.reagents.add_reagent(R, D.make_reagents[R] * amount)

	// Creating all other items, such as monkey cubes or nutriment bottles.
	else
		if(!check_cost(D, amount))
			return
		for(var/i in 1 to amount)
			new D.build_path(get_turf(src))

	biomass -= (D.materials[MAT_BIOMASS] / efficiency) * amount
	SStgui.update_uis(src)
	update_icon(UPDATE_ICON_STATE)

/**
 * Detach the `container` from the biogenerator.
 */
/obj/machinery/biogenerator/proc/detach_container()
	if(!container)
		return
	container.forceMove(get_turf(src))
	container = null
	update_icon(UPDATE_ICON_STATE)

#undef BASE_MAX_STORABLE_PLANTS
