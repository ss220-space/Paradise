// MARK: GLASS
GLOBAL_LIST_INIT(glass_recipes, list(
	new /datum/stack_recipe_list("fish", list(
		new /datum/stack_recipe("wall aquarium", /obj/machinery/fishtank/wall, 4, time = 4 SECONDS, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("fish tank", /obj/machinery/fishtank/tank, 3, time = 2 SECONDS, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("fishbowl", /obj/machinery/fishtank/bowl, 1, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		)),
	new /datum/stack_recipe/window("directional window", /obj/structure/window/basic, on_floor = TRUE, check_direction = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	new /datum/stack_recipe/window("fulltile window", /obj/structure/window/full/basic, 2, on_floor = TRUE, is_fulltile = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	new /datum/stack_recipe("glass ashtray", /obj/item/storage/ashtray/glass, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
))

/obj/item/stack/sheet/glass
	name = "glass"
	desc = "СТЕКЛОТАРА БЕЗ ТАРЫ! Это же сдают в снабжение в обмен на кредиты."
	singular_name = "glass sheet"
	icon_state = "sheet-glass"
	protolathe_name = "glass"
	item_state = "sheet-glass"
	materials = list(MAT_GLASS=MINERAL_MATERIAL_AMOUNT)
	matter_amount = 1
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 100)
	resistance_flags = ACID_PROOF
	created_window = /obj/structure/window/basic
	full_window = /obj/structure/window/full/basic
	merge_type = /obj/item/stack/sheet/glass
	point_value = 1

/obj/item/stack/sheet/glass/get_ru_names()
	 return alist(
		NOMINATIVE = "лист стекла",
		GENITIVE = "листа стекла",
		DATIVE = "листу стекла",
		ACCUSATIVE = "лист стекла",
		INSTRUMENTAL = "листом стекла",
		PREPOSITIONAL = "листе стекла",
	)

/obj/item/stack/sheet/glass/fifty
	amount = 50

/obj/item/stack/sheet/glass/cyborg
	materials = list()
	is_cyborg = TRUE
	energy_type = /datum/robot_energy_storage/glass
	cyborg_construction_stack = /obj/item/stack/sheet/glass

/obj/item/stack/sheet/glass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.glass_recipes

/obj/item/stack/sheet/glass/attackby(obj/item/I, mob/user, params)
	if(iscoil(I))
		add_fingerprint(user)
		var/obj/item/stack/cable_coil/coil = I
		if(coil.get_amount() < 5)
			to_chat(user, span_warning("There is not enough wire in this coil. You need five lengths."))
			return ATTACK_CHAIN_PROCEED
		if(get_amount() < 1)
			to_chat(user, span_warning("There is not enough [name] sheets."))
			return ATTACK_CHAIN_PROCEED
		coil.use(5)
		to_chat(user, span_notice("You attach wire to [src]."))
		var/obj/item/stack/light_w/light = new(drop_location())
		light.add_fingerprint(user)
		use(1)
		user.put_in_hands(light, ignore_anim = FALSE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(istype(I, /obj/item/stack/rods))
		add_fingerprint(user)
		var/obj/item/stack/rods/rods = I
		if(rods.get_amount() < 1)
			to_chat(user, span_warning("There is not enough rods."))
			return ATTACK_CHAIN_PROCEED
		if(get_amount() < 1)
			to_chat(user, span_warning("There is not enough glass sheets."))
			return ATTACK_CHAIN_PROCEED
		rods.use(1)
		to_chat(user, span_notice("You attach rods to [src]."))
		var/obj/item/stack/sheet/rglass/rglass = new(drop_location())
		rglass.add_fingerprint(user)
		use(1)
		user.put_in_hands(rglass, ignore_anim = FALSE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

// MARK: REINFORCED GLASS
GLOBAL_LIST_INIT(reinforced_glass_recipes, list (
	new/datum/stack_recipe/window("windoor frame", /obj/structure/windoor_assembly, 5, time = 0, on_floor = TRUE, check_direction = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe/window("directional reinforced window", /obj/structure/window/reinforced, time = 1 SECONDS, on_floor = TRUE, check_direction = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe/window("fulltile reinforced window", /obj/structure/window/full/reinforced, 2, time = 1 SECONDS, on_floor = TRUE, is_fulltile = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD) \
))

/obj/item/stack/sheet/rglass
	name = "reinforced glass"
	desc = "Стекло, в котором торчат прутья или что-то вроде них."
	singular_name = "reinforced glass sheet"
	icon_state = "sheet-rglass"
	materials = list(MAT_METAL=MINERAL_MATERIAL_AMOUNT/2, MAT_GLASS=MINERAL_MATERIAL_AMOUNT)
	matter_amount = 1.5
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 70, ACID = 100)
	resistance_flags = ACID_PROOF
	origin_tech = "materials=2"
	created_window = /obj/structure/window/reinforced
	full_window = /obj/structure/window/full/reinforced
	merge_type = /obj/item/stack/sheet/rglass
	point_value = 4

/obj/item/stack/sheet/rglass/get_ru_names()
	 return alist(
		NOMINATIVE = "армированное стекло",
		GENITIVE = "армированного стекла",
		DATIVE = "армированному стеклу",
		ACCUSATIVE = "армированное стекло",
		INSTRUMENTAL = "армированным стеклом",
		PREPOSITIONAL = "армированном стекле",
	)

/obj/item/stack/sheet/rglass/fifty
	amount = 50

/obj/item/stack/sheet/rglass/cyborg
	materials = list()
	is_cyborg = 1
	energy_type = /datum/robot_energy_storage/metal
	var/datum/robot_energy_storage/glasource
	var/metcost = 2
	var/glacost = 1

/obj/item/stack/sheet/rglass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.reinforced_glass_recipes

/obj/item/stack/sheet/rglass/cyborg/get_amount()
	return min(round(source.energy / metcost), round(glasource.energy / glacost))

/obj/item/stack/sheet/rglass/cyborg/use(used, transfer = FALSE, check = TRUE) // Requires special checks, because it uses two storages
	if(get_amount(used)) //ensure we still have enough energy if called in a do_after chain
		source.use_charge(used * metcost)
		glasource.use_charge(used * glacost)
		return TRUE

/obj/item/stack/sheet/rglass/cyborg/add(amount)
	source.add_charge(amount * metcost)
	glasource.add_charge(amount * glacost)

// MARK: PLASMA GLASS
GLOBAL_LIST_INIT(pglass_recipes, list (
	new/datum/stack_recipe/window("directional window", /obj/structure/window/plasmabasic, time = 1 SECONDS, on_floor = TRUE, check_direction = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe/window("fulltile window", /obj/structure/window/full/plasmabasic, 2, time = 1 SECONDS, on_floor = TRUE, is_fulltile = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD) \
))

/obj/item/stack/sheet/plasmaglass
	name = "plasma glass"
	desc = "A very strong and very resistant sheet of a plasma-glass alloy."
	singular_name = "glass sheet"
	icon_state = "sheet-plasmaglass"
	item_state = "sheet-pglass"
	materials = list(MAT_PLASMA = MINERAL_MATERIAL_AMOUNT, MAT_GLASS = MINERAL_MATERIAL_AMOUNT)
	matter_amount = 4
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 75, ACID = 100)
	resistance_flags = ACID_PROOF
	origin_tech = "plasmatech=2;materials=2"
	created_window = /obj/structure/window/plasmabasic
	full_window = /obj/structure/window/full/plasmabasic
	can_craft_in_gripper = TRUE
	point_value = 19

/obj/item/stack/sheet/plasmaglass/fifty
	amount = 50

/obj/item/stack/sheet/plasmaglass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.pglass_recipes

/obj/item/stack/sheet/plasmaglass/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/rods))
		add_fingerprint(user)
		var/obj/item/stack/rods/rods = I
		if(rods.get_amount() < 1)
			to_chat(user, span_warning("There is not enough rods."))
			return ATTACK_CHAIN_PROCEED
		if(get_amount() < 1)
			to_chat(user, span_warning("There is not enough [name] sheets."))
			return ATTACK_CHAIN_PROCEED
		rods.use(1)
		to_chat(user, span_notice("You attach rods to [src]."))
		var/obj/item/stack/sheet/plasmarglass/rglass = new(drop_location())
		rglass.add_fingerprint(user)
		use(1)
		user.put_in_hands(rglass, ignore_anim = FALSE)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

// MARK: R-PLASMA GLASS
GLOBAL_LIST_INIT(prglass_recipes, list (
	new/datum/stack_recipe/window("directional reinforced window", /obj/structure/window/plasmareinforced, time = 1 SECONDS, on_floor = TRUE, check_direction = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe/window("fulltile reinforced window", /obj/structure/window/full/plasmareinforced, 2, time = 1 SECONDS, on_floor = TRUE, is_fulltile = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD) \
))

/obj/item/stack/sheet/plasmarglass
	name = "reinforced plasma glass"
	desc = "Plasma glass which seems to have rods or something stuck in them."
	singular_name = "reinforced plasma glass sheet"
	icon_state = "sheet-plasmarglass"
	item_state = "sheet-prglass"
	materials = list(MAT_METAL=MINERAL_MATERIAL_AMOUNT/2, MAT_GLASS=MINERAL_MATERIAL_AMOUNT, MAT_PLASMA = MINERAL_MATERIAL_AMOUNT)
	matter_amount = 6
	armor = list(MELEE = 20, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 100)
	resistance_flags = ACID_PROOF
	origin_tech = "plasmatech=2;materials=2"
	created_window = /obj/structure/window/plasmareinforced
	full_window = /obj/structure/window/full/plasmareinforced
	can_craft_in_gripper = TRUE
	point_value = 23

/obj/item/stack/sheet/plasmarglass/fifty
	amount = 50

/obj/item/stack/sheet/plasmarglass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.prglass_recipes

// MARK: TITANIUM GLASS
GLOBAL_LIST_INIT(titaniumglass_recipes, list(
	new/datum/stack_recipe/window("shuttle window", /obj/structure/window/full/shuttle, 2, time = 1 SECONDS, on_floor = TRUE, is_fulltile = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD)
	))

/obj/item/stack/sheet/titaniumglass
	name = "titanium glass"
	desc = "A glass sheet made out of a titanium-silicate alloy."
	singular_name = "titanium glass sheet"
	icon_state = "sheet-titaniumglass"
	item_state = "sheet-rglass"
	materials = list(MAT_TITANIUM=MINERAL_MATERIAL_AMOUNT, MAT_GLASS=MINERAL_MATERIAL_AMOUNT)
	matter_amount = 4
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 100)
	resistance_flags = ACID_PROOF
	merge_type = /obj/item/stack/sheet/titaniumglass
	full_window = /obj/structure/window/full/shuttle

/obj/item/stack/sheet/titaniumglass/fifty
	amount = 50

/obj/item/stack/sheet/titaniumglass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.titaniumglass_recipes

// MARK: PLASTITANIUM GLASS
GLOBAL_LIST_INIT(plastitaniumglass_recipes, list(
	new/datum/stack_recipe/window("plastitanium window", /obj/structure/window/plastitanium, 2, time = 1 SECONDS, on_floor = TRUE, is_fulltile = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD)
	))

/obj/item/stack/sheet/plastitaniumglass
	name = "plastitanium glass"
	desc = "A glass sheet made out of a plasma-titanium-silicate alloy."
	singular_name = "plastitanium glass sheet"
	icon_state = "sheet-plastitaniumglass"
	item_state = "sheet-rglass"
	materials = list(MAT_TITANIUM=MINERAL_MATERIAL_AMOUNT, MAT_PLASMA=MINERAL_MATERIAL_AMOUNT, MAT_GLASS=MINERAL_MATERIAL_AMOUNT)
	matter_amount = 6
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 80, ACID = 100)
	resistance_flags = ACID_PROOF
	merge_type = /obj/item/stack/sheet/plastitaniumglass
	full_window = /obj/structure/window/plastitanium

/obj/item/stack/sheet/plastitaniumglass/fifty
	amount = 50

/obj/item/stack/sheet/plastitaniumglass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.plastitaniumglass_recipes

// MARK: ABDUCTOR GLASS
GLOBAL_LIST_INIT(alglass_recipes, list (
	new/datum/stack_recipe/window("directional window", /obj/structure/window/abductor, time = 1 SECONDS, on_floor = TRUE, check_direction = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe/window("fulltile window", /obj/structure/window/full/abductor, 2, time = 1 SECONDS, on_floor = TRUE, is_fulltile = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD) \
))

/obj/item/stack/sheet/abductorglass
	name = "alien glass"
	desc = "Alien glass which seems to vibrate every second."
	singular_name = "alien plasma glass sheet"
	icon_state = "sheet-alienglass"
	item_state = "sheet-alienglass"
	materials = list(MAT_METAL=MINERAL_MATERIAL_AMOUNT/2, MAT_GLASS=MINERAL_MATERIAL_AMOUNT, MAT_PLASMA = MINERAL_MATERIAL_AMOUNT)
	matter_amount = 8
	armor = list(MELEE = 20, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 100)
	resistance_flags = ACID_PROOF
	created_window = /obj/structure/window/abductor
	full_window = /obj/structure/window/full/abductor

/obj/item/stack/sheet/abductorglass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.alglass_recipes
