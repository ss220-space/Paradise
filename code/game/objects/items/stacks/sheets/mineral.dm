/*
Mineral Sheets
	Contains:
		- Sandstone
		- Diamond
		- Uranium
		- Plasma
		- Gold
		- Silver
		- Bananium
		- Tranqillite
		- Enriched Uranium
		- Platinum
		- Alien Alloy
		- Adamantine
*/

GLOBAL_LIST_INIT(sandstone_recipes, list ( \
	new/datum/stack_recipe("pile of dirt", /obj/machinery/hydroponics/soil, 3, time = 1 SECONDS, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("sandstone door", /obj/structure/mineral_door/sandstone, 10, time = 4 SECONDS, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("Assistant Statue", /obj/structure/statue/sandstone/assistant, 5, time = 4 SECONDS, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("Sandstone Plate", /obj/structure/bed/sandstone, 15, time = 4 SECONDS, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("Breakdown into sand", /obj/item/stack/ore/glass, 1, one_per_turf = 0, on_floor = 1), \
	new/datum/stack_recipe("tribal oven", /obj/machinery/kitchen_machine/tribal_oven, 20, time = 4 SECONDS, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(silver_recipes, list ( \
	new/datum/stack_recipe("silver door", /obj/structure/mineral_door/silver, 10, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("silver tile", /obj/item/stack/tile/mineral/silver, 1, 4, 20), \
	null, \
	new/datum/stack_recipe("Janitor Statue", /obj/structure/statue/silver/janitor, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("Sec Officer Statue", /obj/structure/statue/silver/sec, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("Sec Borg Statue", /obj/structure/statue/silver/secborg, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("Med Doctor Statue", /obj/structure/statue/silver/md, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("Med Borg Statue", /obj/structure/statue/silver/medborg, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(diamond_recipes, list ( \
	new/datum/stack_recipe("diamond door", /obj/structure/mineral_door/transparent/diamond, 10, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("diamond tile", /obj/item/stack/tile/mineral/diamond, 1, 4, 20),  \
	null, \
	new/datum/stack_recipe("Captain Statue", /obj/structure/statue/diamond/captain, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("AI Hologram Statue", /obj/structure/statue/diamond/ai1, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("AI Core Statue", /obj/structure/statue/diamond/ai2, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(uranium_recipes, list ( \
	new/datum/stack_recipe("uranium door", /obj/structure/mineral_door/uranium, 10, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("uranium tile", /obj/item/stack/tile/mineral/uranium, 1, 4, 20), \
	null, \
	new/datum/stack_recipe("Nuke Statue", /obj/structure/statue/uranium/nuke, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("Engineer Statue", /obj/structure/statue/uranium/eng, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(gold_recipes, list ( \
	new/datum/stack_recipe("golden door", /obj/structure/mineral_door/gold, 10, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("gold tile", /obj/item/stack/tile/mineral/gold, 1, 4, 20), \
	null, \
	new/datum/stack_recipe("HoS Statue", /obj/structure/statue/gold/hos, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("HoP Statue", /obj/structure/statue/gold/hop, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("CE Statue", /obj/structure/statue/gold/ce, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("RD Statue", /obj/structure/statue/gold/rd, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("CMO Statue", /obj/structure/statue/gold/cmo, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("Simple Crown", /obj/item/clothing/head/crown, 5, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(plasma_recipes, list ( \
	new/datum/stack_recipe/dangerous("plasma door", /obj/structure/mineral_door/transparent/plasma, 10, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe/dangerous("plasma tile", /obj/item/stack/tile/mineral/plasma, 1, 4, 20), \
	null, \
	new/datum/stack_recipe/dangerous("Scientist Statue", /obj/structure/statue/plasma/scientist, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe/dangerous("Xenomorph Statue", /obj/structure/statue/plasma/xeno, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(bananium_recipes, list ( \
	new/datum/stack_recipe("bananium tile", /obj/item/stack/tile/mineral/bananium, 1, 4, 20), \
	null, \
	new/datum/stack_recipe("Clown Statue", /obj/structure/statue/bananium/clown, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("bananium computer frame", /obj/structure/computerframe/HONKputer, 20, time = 25, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("bananium grenade casing", /obj/item/grenade/bananade/casing, 4, on_floor = 1, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(tranquillite_recipes, list ( \
	new/datum/stack_recipe("invisible wall", /obj/structure/barricade/mime, 5, one_per_turf = 1, on_floor = 1, time = 5 SECONDS, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("silent tile", /obj/item/stack/tile/mineral/tranquillite, 1, 4, 20), \
	null, \
	new/datum/stack_recipe("Mime Statue", /obj/structure/statue/tranquillite/mime, 5, one_per_turf = 1, on_floor = 1, time = 4 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(abductor_recipes, list ( \
	new/datum/stack_recipe("alien bed", /obj/structure/bed/abductor, 2, one_per_turf = 1, on_floor = 1, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("alien locker", /obj/structure/closet/abductor, 1, time = 15, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("alien table frame", /obj/structure/table_frame/abductor, 1, time = 15, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("alien airlock assembly", /obj/structure/door_assembly/door_assembly_abductor, 4, time = 2 SECONDS, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD), \
	null, \
	new/datum/stack_recipe("alien floor tile", /obj/item/stack/tile/mineral/abductor, 1, 4, 20), \
	new/datum/stack_recipe("alien chair", /obj/structure/chair/comfy/abductor,  2, one_per_turf = 1, on_floor = 1, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	new/datum/stack_recipe("alien computer frame", /obj/structure/computerframe/abductor,  4, time = 25, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD)
	))

GLOBAL_LIST_INIT(adamantine_recipes, list(
	new /datum/stack_recipe("incomplete servant golem shell", /obj/item/golem_shell/servant, req_amount = 1, res_amount = 1, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD), \
	))

GLOBAL_LIST_INIT(snow_recipes, list(
	new/datum/stack_recipe("snowman", /obj/structure/snowman, 5, one_per_turf = 1, on_floor = 1), \
	new/datum/stack_recipe("Snowball", /obj/item/snowball, 1)
	))

/obj/item/stack/sheet/mineral
	throw_speed = 3

/obj/item/stack/sheet/mineral/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	scatter_atom()

/obj/item/stack/sheet/mineral/scatter_atom(offset_x, offset_y)
	pixel_x = base_pixel_x + rand(-4, 0) + offset_x
	pixel_y = base_pixel_y + rand(-4, 0) + offset_y

/obj/item/stack/sheet/mineral/sandstone
	name = "sandstone brick"
	gender = MALE
	desc = "Плотный кирпич из спрессованного песка и камня."
	singular_name = "sandstone brick"
	icon_state = "sheet-sandstone"
	throw_range = 5
	sheettype = "sandstone"
	materials = list(MAT_GLASS=MINERAL_MATERIAL_AMOUNT)

/obj/item/stack/sheet/mineral/sandstone/get_ru_names()
	return alist(
		NOMINATIVE = "кирпич из песчаника",
		GENITIVE = "кирпича из песчаника",
		DATIVE = "кирпичу из песчаника",
		ACCUSATIVE = "кирпич из песчаника",
		INSTRUMENTAL = "кирпичом из песчаника",
		PREPOSITIONAL = "кирпиче из песчаника",
	)

/obj/item/stack/sheet/mineral/sandstone/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.sandstone_recipes

/obj/item/stack/sheet/mineral/sandstone/fifty
	amount = 50

/*
 * Sandbags
 */

/obj/item/stack/sheet/mineral/sandbags
	name = "sandbags"
	desc = "Мешки с песком для сооружения укреплений."
	gender = PLURAL
	icon_state = "sandbags"
	singular_name = "sandbag"
	layer = LOW_ITEM_LAYER
	merge_type = /obj/item/stack/sheet/mineral/sandbags

/obj/item/stack/sheet/mineral/sandbags/get_ru_names()
	return alist(
		NOMINATIVE = "мешки с песком",
		GENITIVE = "мешков с песком",
		DATIVE = "мешкам с песком",
		ACCUSATIVE = "мешки с песком",
		INSTRUMENTAL = "мешками с песком",
		PREPOSITIONAL = "мешках с песком",
	)

GLOBAL_LIST_INIT(sandbag_recipes, list ( \
	new/datum/stack_recipe("sandbags", /obj/structure/barricade/sandbags, 1, time = 25, one_per_turf = 1, on_floor = 1), \
	))

/obj/item/stack/sheet/mineral/sandbags/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.sandbag_recipes

/obj/item/emptysandbag
	name = "empty sandbag"
	gender = MALE
	desc = "Мешок, который можно наполнить песком."
	icon_state = "sandbag"
	w_class = WEIGHT_CLASS_TINY

/obj/item/emptysandbag/get_ru_names()
	return alist(
		NOMINATIVE = "пустой мешок для песка",
		GENITIVE = "пустого мешка для песка",
		DATIVE = "пустому мешку для песка",
		ACCUSATIVE = "пустой мешок для песка",
		INSTRUMENTAL = "пустым мешком для песка",
		PREPOSITIONAL = "пустом мешке для песка",
	)

/obj/item/emptysandbag/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/ore/glass))
		add_fingerprint(user)
		var/obj/item/stack/ore/glass/sand = I
		if(loc == user && !user.can_unEquip(src))
			return ATTACK_CHAIN_PROCEED
		if(!sand.use(1))
			to_chat(user, span_warning("Недостаточно песка."))
			return ATTACK_CHAIN_PROCEED
		to_chat(user, span_notice("Вы наполняете мешок песком."))
		var/obj/item/stack/sheet/mineral/sandbags/sandbag = new(drop_location())
		qdel(src)
		user.put_in_hands(sandbag, ignore_anim = FALSE)
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/stack/sheet/mineral/diamond
	name = "diamond"
	desc = "Твёрдый прозрачный минерал. Используется в передовых технологиях."
	gender = MALE
	icon_state = "sheet-diamond"
	protolathe_name = "diamond"
	item_state = "sheet-diamond"
	singular_name = "diamond"
	origin_tech = "materials=6"
	sheettype = "diamond"
	merge_type = /obj/item/stack/sheet/mineral/diamond
	materials = list(MAT_DIAMOND=MINERAL_MATERIAL_AMOUNT)
	point_value = 25

/obj/item/stack/sheet/mineral/diamond/get_ru_names()
	return alist(
		NOMINATIVE = "алмаз",
		GENITIVE = "алмаза",
		DATIVE = "алмазу",
		ACCUSATIVE = "алмаз",
		INSTRUMENTAL = "алмазом",
		PREPOSITIONAL = "алмазе",
	)

/obj/item/stack/sheet/mineral/diamond/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.diamond_recipes

/obj/item/stack/sheet/mineral/diamond/fifty
	amount = 50

/obj/item/stack/sheet/mineral/uranium
	name = "uranium"
	desc = "Листы урана промышленной чистоты."
	gender = MALE
	icon_state = "sheet-uranium"
	protolathe_name = "uranium"
	item_state = "sheet-uranium"
	singular_name = "uranium sheet"
	origin_tech = "materials=5"
	sheettype = "uranium"
	merge_type = /obj/item/stack/sheet/mineral/uranium
	materials = list(MAT_URANIUM=MINERAL_MATERIAL_AMOUNT)
	point_value = 20

/obj/item/stack/sheet/mineral/uranium/get_ru_names()
	return alist(
		NOMINATIVE = "уран",
		GENITIVE = "урана",
		DATIVE = "урану",
		ACCUSATIVE = "уран",
		INSTRUMENTAL = "ураном",
		PREPOSITIONAL = "уране",
	)

/obj/item/stack/sheet/mineral/uranium/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.uranium_recipes

/obj/item/stack/sheet/mineral/uranium/fifty
	amount = 50

/obj/item/stack/sheet/mineral/plasma
	name = "solid plasma"
	desc = "Затвердевшая плазма. При нагревании выделяет горючий газ."
	gender = FEMALE
	icon_state = "sheet-plasma"
	protolathe_name = "solid_plasma"
	item_state = "sheet-plasma"
	singular_name = "plasma sheet"
	origin_tech = "plasmatech=2;materials=2"
	sheettype = "plasma"
	merge_type = /obj/item/stack/sheet/mineral/plasma
	materials = list(MAT_PLASMA=MINERAL_MATERIAL_AMOUNT)
	resistance_flags = FLAMMABLE
	max_integrity = 100
	point_value = 20

/obj/item/stack/sheet/mineral/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "твёрдая плазма",
		GENITIVE = "твёрдой плазмы",
		DATIVE = "твёрдой плазме",
		ACCUSATIVE = "твёрдую плазму",
		INSTRUMENTAL = "твёрдой плазмой",
		PREPOSITIONAL = "твёрдой плазме",
	)

/obj/item/stack/sheet/mineral/plasma/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.plasma_recipes

/obj/item/stack/sheet/mineral/plasma/fifty
	amount = 50

/obj/item/stack/sheet/mineral/plasma/welder_act(mob/user, obj/item/I)
	if(I.use_tool(src, user, volume = I.tool_volume))
		log_and_set_aflame(user, I)
	return TRUE

/obj/item/stack/sheet/mineral/plasma/attackby(obj/item/I, mob/user, params)
	if(I.get_temperature())
		log_and_set_aflame(user, I)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

/obj/item/stack/sheet/mineral/plasma/proc/log_and_set_aflame(mob/user, obj/item/I)
	add_attack_logs(user, src, "Ignited [amount] amount, using [I]", ATKLOG_FEW)
	investigate_log("was <font color='red'><b>ignited</b></font> by [key_name_log(user)] in [amount] amount.", INVESTIGATE_ATMOS)
	fire_act()

/obj/item/stack/sheet/mineral/plasma/fire_act(exposed_temperature, exposed_volume)
	..()
	atmos_spawn_air(ATMOS_GAS_SPAWN(GAS_PLASMA, amount * 10, PLASMA_HEAT_TEMP))
	qdel(src)

/obj/item/stack/sheet/mineral/gold
	name = "gold"
	desc = "Слитки золота промышленной чистоты."
	icon_state = "sheet-gold"
	protolathe_name = "gold"
	item_state = "sheet-gold"
	singular_name = "gold bar"
	origin_tech = "materials=4"
	sheettype = "gold"
	merge_type = /obj/item/stack/sheet/mineral/gold
	materials = list(MAT_GOLD=MINERAL_MATERIAL_AMOUNT)
	point_value = 20

/obj/item/stack/sheet/mineral/gold/get_ru_names()
	return alist(
		NOMINATIVE = "золото",
		GENITIVE = "золота",
		DATIVE = "золоту",
		ACCUSATIVE = "золото",
		INSTRUMENTAL = "золотом",
		PREPOSITIONAL = "золоте",
	)

/obj/item/stack/sheet/mineral/gold/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.gold_recipes

/obj/item/stack/sheet/mineral/gold/fifty
	amount = 50

/obj/item/stack/sheet/mineral/silver
	name = "silver"
	desc = "Слитки серебра промышленной чистоты."
	icon_state = "sheet-silver"
	protolathe_name = "silver"
	item_state = "sheet-silver"
	singular_name = "silver bar"
	origin_tech = "materials=4"
	sheettype = "silver"
	merge_type = /obj/item/stack/sheet/mineral/silver
	materials = list(MAT_SILVER=MINERAL_MATERIAL_AMOUNT)
	point_value = 20

/obj/item/stack/sheet/mineral/silver/get_ru_names()
	return alist(
		NOMINATIVE = "серебро",
		GENITIVE = "серебра",
		DATIVE = "серебру",
		ACCUSATIVE = "серебро",
		INSTRUMENTAL = "серебром",
		PREPOSITIONAL = "серебре",
	)

/obj/item/stack/sheet/mineral/silver/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.silver_recipes

/obj/item/stack/sheet/mineral/silver/fifty
	amount = 50

/obj/item/stack/sheet/mineral/bananium
	name = "bananium"
	desc = "Редкий жёлтый минерал. Используется в производстве экипировки клоунов."
	gender = MALE
	icon_state = "sheet-clown"
	protolathe_name = "bananium"
	singular_name = "bananium sheet"
	origin_tech = "materials=4"
	sheettype = "bananium"
	merge_type = /obj/item/stack/sheet/mineral/bananium
	materials = list(MAT_BANANIUM=MINERAL_MATERIAL_AMOUNT)
	point_value = 50

/obj/item/stack/sheet/mineral/bananium/get_ru_names()
	return alist(
		NOMINATIVE = "бананиум",
		GENITIVE = "бананиума",
		DATIVE = "бананиуму",
		ACCUSATIVE = "бананиум",
		INSTRUMENTAL = "бананиумом",
		PREPOSITIONAL = "бананиуме",
	)

/obj/item/stack/sheet/mineral/bananium/fifty
	amount = 50

/obj/item/stack/sheet/mineral/bananium/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.bananium_recipes

/obj/item/stack/sheet/mineral/tranquillite
	name = "tranquillite"
	desc = "Редкий минерал, из которого создают предметы мимов."
	gender = MALE
	icon_state = "sheet-mime"
	singular_name = "beret"
	origin_tech = "materials=4"
	sheettype = "tranquillite"
	merge_type = /obj/item/stack/sheet/mineral/tranquillite
	materials = list(MAT_TRANQUILLITE=MINERAL_MATERIAL_AMOUNT)
	wall_allowed = FALSE	//no tranquilite walls in code
	point_value = 50

/obj/item/stack/sheet/mineral/tranquillite/get_ru_names()
	return alist(
		NOMINATIVE = "транквилит",
		GENITIVE = "транквилита",
		DATIVE = "транквилиту",
		ACCUSATIVE = "транквилит",
		INSTRUMENTAL = "транквилитом",
		PREPOSITIONAL = "транквилите",
	)

/obj/item/stack/sheet/mineral/tranquillite/fifty
	amount = 50

/obj/item/stack/sheet/mineral/tranquillite/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.tranquillite_recipes

/*
 * Titanium
 */
/obj/item/stack/sheet/mineral/titanium
	name = "titanium"
	desc = "Листы прочного и лёгкого металла."
	gender = MALE
	icon_state = "sheet-titanium"
	item_state = "sheet-titanium"
	singular_name = "titanium sheet"
	throw_speed = 1
	sheettype = "titanium"
	merge_type = /obj/item/stack/sheet/mineral/titanium
	materials = list(MAT_TITANIUM=MINERAL_MATERIAL_AMOUNT)
	point_value = 20

/obj/item/stack/sheet/mineral/titanium/get_ru_names()
	return alist(
		NOMINATIVE = "титан",
		GENITIVE = "титана",
		DATIVE = "титану",
		ACCUSATIVE = "титан",
		INSTRUMENTAL = "титаном",
		PREPOSITIONAL = "титане",
	)

GLOBAL_LIST_INIT(titanium_recipes, list(
	new/datum/stack_recipe("titanium tile", /obj/item/stack/tile/mineral/titanium, 1, 4, 20),
	new/datum/stack_recipe("surgical tray", /obj/structure/table/tray, 2, one_per_turf = 1, on_floor = 1, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	))

/obj/item/stack/sheet/mineral/titanium/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.titanium_recipes

/obj/item/stack/sheet/mineral/titanium/fifty
	amount = 50

/*
 * Plastitanium
 */
/obj/item/stack/sheet/mineral/plastitanium
	name = "plastitanium"
	desc = "Листы сплава титана и плазмы."
	gender = MALE
	icon_state = "sheet-plastitanium"
	item_state = "sheet-plastitanium"
	singular_name = "plastitanium sheet"
	throw_speed = 1
	sheettype = "plastitanium"
	merge_type = /obj/item/stack/sheet/mineral/plastitanium
	materials = list(MAT_TITANIUM=2000, MAT_PLASMA=2000)
	point_value = 45

/obj/item/stack/sheet/mineral/plastitanium/get_ru_names()
	return alist(
		NOMINATIVE = "пластитан",
		GENITIVE = "пластитана",
		DATIVE = "пластитану",
		ACCUSATIVE = "пластитан",
		INSTRUMENTAL = "пластитаном",
		PREPOSITIONAL = "пластитане",
	)

/obj/item/stack/sheet/mineral/plastitanium/fifty
	amount = 50

GLOBAL_LIST_INIT(plastitanium_recipes, list(
	new/datum/stack_recipe("plas-titanium tile", /obj/item/stack/tile/mineral/plastitanium, 1, 4, 20),
	//adding syndie crate recipe here - Furu
	new/datum/stack_recipe("Suspicious crate", /obj/structure/closet/crate/syndicate, 10, 1, time = 20, one_per_turf = 1, on_floor = 1, modifier_name = CONSTRUCTING_SPEED_MOD),

	//adding syndie airlocks recipe's here - Furu
	//WIP

	new /datum/stack_recipe_list("Evil airlock assemblies", list(

		new /datum/stack_recipe("Syndicate public airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_public, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate security airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_sec, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate cargo airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_cargo, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate atmospherics airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_atmos, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate research airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_research, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate medical airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_med, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate maintenance airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_maint, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate command airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_com, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate freezer airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_freezer, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate external maintenance airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_extmai, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("Syndicate engineering airlock assembly", /obj/structure/door_assembly/syndicate/door_assembly_syndie_engi, 4, time = 50, one_per_turf = 1, on_floor = 1, modifier_name = BUILDING_SPEED_MOD),

		//If i ever decide to make the rest syndie door types, here is the reference to what was not made - Furu
		/*
		new /datum/stack_recipe("standard airlock assembly", /obj/structure/door_assembly, 4, time = 50, one_per_turf = 1, on_floor = 1),
		new /datum/stack_recipe("science airlock assembly", /obj/structure/door_assembly/door_assembly_science, 4, time = 50, one_per_turf = 1, on_floor = 1),
		new /datum/stack_recipe("external airlock assembly", /obj/structure/door_assembly/door_assembly_ext, 4, time = 50, one_per_turf = 1, on_floor = 1),
		new /datum/stack_recipe("airtight hatch assembly", /obj/structure/door_assembly/door_assembly_hatch, 4, time = 50, one_per_turf = 1, on_floor = 1),
		new /datum/stack_recipe("maintenance hatch assembly", /obj/structure/door_assembly/door_assembly_mhatch, 4, time = 50, one_per_turf = 1, on_floor = 1),
		new /datum/stack_recipe("multi-tile airlock assembly", /obj/structure/door_assembly/multi_tile, 8, time = 50, one_per_turf = 1, on_floor = 1),
		*/
	))
	))

/obj/item/stack/sheet/mineral/plastitanium/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.plastitanium_recipes

//Alien Alloy
/obj/item/stack/sheet/mineral/abductor
	name = "alien alloy"
	desc = "Необычный сплав инопланетного происхождения."
	gender = MALE
	icon = 'icons/obj/abductor.dmi'
	icon_state = "sheet-abductor"
	item_state = "sheet-abductor"
	singular_name = "alien alloy sheet"
	throw_speed = 1
	origin_tech = "materials=6;abductor=1"
	sheettype = "abductor"
	materials = list(MAT_METAL = 4000, MAT_PLASMA = 4000)

/obj/item/stack/sheet/mineral/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетный сплав",
		GENITIVE = "инопланетного сплава",
		DATIVE = "инопланетному сплаву",
		ACCUSATIVE = "инопланетный сплав",
		INSTRUMENTAL = "инопланетным сплавом",
		PREPOSITIONAL = "инопланетном сплаве",
	)

/obj/item/stack/sheet/mineral/abductor/fifty
	amount = 50

/obj/item/stack/sheet/mineral/abductor/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.abductor_recipes

/obj/item/stack/sheet/mineral/adamantine
	name = "adamantine"
	gender = MALE
	desc = "Необычный минерал, используемый для создания разумных големов."
	icon_state = "sheet-adamantine"
	protolathe_name = "adamantine"
	item_state = "sheet-adamantine"
	singular_name = "adamantine sheet"
	origin_tech = "materials=5"
	merge_type = /obj/item/stack/sheet/mineral/adamantine
	wall_allowed = FALSE

/obj/item/stack/sheet/mineral/adamantine/get_ru_names()
	return alist(
		NOMINATIVE = "адамантин",
		GENITIVE = "адамантина",
		DATIVE = "адамантину",
		ACCUSATIVE = "адамантин",
		INSTRUMENTAL = "адамантином",
		PREPOSITIONAL = "адамантине",
	)

/obj/item/stack/sheet/mineral/adamantine/fifty
	amount = 50

/obj/item/stack/sheet/mineral/adamantine/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.adamantine_recipes

/*
 * Mythril
 */
/obj/item/stack/sheet/mineral/mythril
	name = "mythril"
	gender = MALE
	desc = "Редкий минерал, используемый для изготовления хитиновой брони."
	icon_state = "sheet-mythril"
	//item_state = "sheet-mythril"
	singular_name = "mythril sheet"
	origin_tech = "materials=7"
	merge_type = /obj/item/stack/sheet/mineral/mythril
	wall_allowed = FALSE

/obj/item/stack/sheet/mineral/mythril/get_ru_names()
	return alist(
		NOMINATIVE = "мифрил",
		GENITIVE = "мифрила",
		DATIVE = "мифрилу",
		ACCUSATIVE = "мифрил",
		INSTRUMENTAL = "мифрилом",
		PREPOSITIONAL = "мифриле",
	)

/obj/item/stack/sheet/mineral/mythril/fifty
	amount = 50

/*
 * Snow
 */
/obj/item/stack/sheet/mineral/snow
	name = "snow"
	desc = "Блоки спрессованного снега."
	gender = MALE
	icon_state = "sheet-snow"
	//item_state = "sheet-snow"
	singular_name = "snow block"
	force = 1
	throwforce = 2
	merge_type = /obj/item/stack/sheet/mineral/snow

/obj/item/stack/sheet/mineral/snow/get_ru_names()
	return alist(
		NOMINATIVE = "снег",
		GENITIVE = "снега",
		DATIVE = "снегу",
		ACCUSATIVE = "снег",
		INSTRUMENTAL = "снегом",
		PREPOSITIONAL = "снеге",
	)

/obj/item/stack/sheet/mineral/snow/fifty
	amount = 50

/obj/item/stack/sheet/mineral/snow/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.snow_recipes

//Metal Hydrogen
GLOBAL_LIST_INIT(metalhydrogen_recipes, list(
	new /datum/stack_recipe("incomplete servant golem shell", /obj/item/golem_shell/servant, req_amount=20, res_amount=1),
	//new /datum/stack_recipe("ancient armor", /obj/item/clothing/suit/armor/elder_atmosian, req_amount = 5, res_amount = 1),
	//new /datum/stack_recipe("ancient helmet", /obj/item/clothing/head/helmet/elder_atmosian, req_amount = 3, res_amount = 1),
	new /datum/stack_recipe("metallic hydrogen axe", /obj/item/twohanded/fireaxe/metal_h2_axe, req_amount = 15, res_amount = 1),
	//new /datum/stack_recipe("metallic hydrogen bolts", /obj/item/ammo_casing/rebar/hydrogen, req_amount = 1, res_amount = 1),
	))

/obj/item/stack/sheet/mineral/metal_hydrogen
	name = "metal hydrogen"
	desc = "Водород в твёрдом металлическом состоянии."
	gender = MALE
	icon_state = "sheet-metalhydrogen"
	item_state = null
	singular_name = "metal hydrogen sheet"
	resistance_flags = FIRE_PROOF | LAVA_PROOF | ACID_PROOF
	merge_type = /obj/item/stack/sheet/mineral/metal_hydrogen
	wall_allowed = FALSE

/obj/item/stack/sheet/mineral/metal_hydrogen/get_ru_names()
	return alist(
		NOMINATIVE = "металлический водород",
		GENITIVE = "металлического водорода",
		DATIVE = "металлическому водороду",
		ACCUSATIVE = "металлический водород",
		INSTRUMENTAL = "металлическим водородом",
		PREPOSITIONAL = "металлическом водороде",
	)

/obj/item/stack/sheet/mineral/metal_hydrogen/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.metalhydrogen_recipes

/obj/item/stack/sheet/mineral/zaukerite
	name = "zaukerite"
	desc = "Твёрдые кристаллы заукерита."
	gender = MALE
	icon_state = "zaukerite"
	item_state = "sheet-zaukerite"
	singular_name = "zaukerite crystal"
	merge_type = /obj/item/stack/sheet/mineral/zaukerite
	wall_allowed = FALSE

/obj/item/stack/sheet/mineral/zaukerite/get_ru_names()
	return alist(
		NOMINATIVE = "заукерит",
		GENITIVE = "заукерита",
		DATIVE = "заукериту",
		ACCUSATIVE = "заукерит",
		INSTRUMENTAL = "заукеритом",
		PREPOSITIONAL = "заукерите",
	)
