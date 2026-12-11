#define WALL_GIRDER_COST 2
#define COMPUTER_FRAME_COST 5
#define MACHINE_FRAME_COST 5
#define FLOOR_TILE_COST 1
#define METALL_ROD_COST 1

#define WALL_GIRDER_TIME 5 SECONDS
#define COMPUTER_FRAME_TIME 2.5 SECONDS
#define MACHINE_FRAME_TIME 2.5 SECONDS
#define FLOOR_TILE_TIME 0.5 SECONDS
#define METALL_ROD_TIME 0.5 SECONDS

// MARK: METAL
GLOBAL_LIST_INIT(metal_recipes, list(
	new /datum/stack_recipe_list("sofas", list(
		new /datum/stack_recipe("sofa (middle)", /obj/structure/chair/sofa, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("sofa (left)", /obj/structure/chair/sofa/left, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("sofa (right)", /obj/structure/chair/sofa/right, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("sofa (corner)", /obj/structure/chair/sofa/corner, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD)
	)),
	new /datum/stack_recipe_list("corporate sofas", list(
		new /datum/stack_recipe("sofa (middle)", /obj/structure/chair/sofa/corp, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("sofa (left)", /obj/structure/chair/sofa/corp/left, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("sofa (right)", /obj/structure/chair/sofa/corp/right, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("sofa (corner)", /obj/structure/chair/sofa/corp/corner, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("seats", list(
		new /datum/stack_recipe("stool", /obj/structure/chair/stool, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("barstool", /obj/structure/chair/stool/bar, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("chair", /obj/structure/chair, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("barber chair", /obj/structure/chair/barber, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("wheelchair", /obj/vehicle/ridden/wheelchair, 15, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("dark office chair", /obj/structure/chair/office/dark, 1, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("light office chair", /obj/structure/chair/office/light, 1, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("white shuttle seat", /obj/structure/chair/comfy/shuttle, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("black shuttle seat", /obj/structure/chair/comfy/shuttle/dark, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("comfy chairs", list(
		new /datum/stack_recipe("beige comfy chair", /obj/structure/chair/comfy/beige, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("black comfy chair", /obj/structure/chair/comfy/black, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("blue comfy chair", /obj/structure/chair/comfy/blue, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("brown comfy chair", /obj/structure/chair/comfy/brown, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("green comfy chair", /obj/structure/chair/comfy/green, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("lime comfy chair", /obj/structure/chair/comfy/lime, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("purple comfy chair", /obj/structure/chair/comfy/purp, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("red comfy chair", /obj/structure/chair/comfy/red, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("teal comfy chair", /obj/structure/chair/comfy/teal, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("wall-mounted", list(
		new /datum/stack_recipe("button frame", /obj/item/mounted/frame/door_control, time = 5 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("mass driver button frame", /obj/item/mounted/frame/driver_button, time = 5 SECONDS, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("light switch frame", /obj/item/mounted/frame/light_switch, time = 5 SECONDS, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("light fixture frame", /obj/item/mounted/frame/light_fixture, 2, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("small light fixture frame", /obj/item/mounted/frame/light_fixture/small, TRUE, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("APC frame", /obj/item/mounted/frame/apc_frame, 2, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("air alarm frame", /obj/item/mounted/frame/alarm_frame, 2, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("extinguisher cabinet frame", /obj/item/mounted/frame/extinguisher, 2, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("fire alarm frame", /obj/item/mounted/frame/firealarm, 2, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("intercom frame", /obj/item/mounted/frame/intercom, 2, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("shower", /obj/item/mounted/shower, 5, time = 1 SECONDS, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("torch holder", /obj/item/mounted/frame/torch_holder, 2, time = 3 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("construction", list(
		new /datum/stack_recipe("crate shelf parts", /obj/item/rack_parts/cargo_shelf, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("floor tile", /obj/item/stack/tile/plasteel, FLOOR_TILE_COST, 4, 20, time = FLOOR_TILE_TIME, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe/rods("metal rod", /obj/item/stack/rods, METALL_ROD_COST, 2, 50, time = METALL_ROD_TIME, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("rack parts", /obj/item/rack_parts, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("gun rack parts", /obj/item/rack_parts/gunrack_parts, time = 1 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("computer frame", /obj/structure/computerframe, COMPUTER_FRAME_COST, time = COMPUTER_FRAME_TIME, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("machine frame", /obj/machinery/constructable_frame/machine_frame, MACHINE_FRAME_COST, time = MACHINE_FRAME_TIME, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("closet", /obj/structure/closet, 2, time = 1.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("floor light fixture frame", /obj/item/mounted/frame/light_fixture/floor, 3, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("firelock frame", /obj/structure/firelock_frame, 3, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("meatspike frame", /obj/structure/kitchenspike_frame, 5, time = 2.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("reflector frame", /obj/structure/reflector, 5, time = 2.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("turret frame", /obj/machinery/porta_turret_construct, 5, time = 2.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("wall girders", /obj/structure/girder, WALL_GIRDER_COST, time = WALL_GIRDER_TIME, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("stairs frame", /obj/structure/stairs_frame, 15, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("airlock assemblies", list(
		new /datum/stack_recipe("standard airlock assembly", /obj/structure/door_assembly, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("public airlock assembly", /obj/structure/door_assembly/door_assembly_public, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("command airlock assembly", /obj/structure/door_assembly/door_assembly_com, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("security airlock assembly", /obj/structure/door_assembly/door_assembly_sec, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("engineering airlock assembly", /obj/structure/door_assembly/door_assembly_eng, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("mining airlock assembly", /obj/structure/door_assembly/door_assembly_min, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("atmospherics airlock assembly", /obj/structure/door_assembly/door_assembly_atmo, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("research airlock assembly", /obj/structure/door_assembly/door_assembly_research, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("science airlock assembly", /obj/structure/door_assembly/door_assembly_science, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("medical airlock assembly", /obj/structure/door_assembly/door_assembly_med, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("maintenance airlock assembly", /obj/structure/door_assembly/door_assembly_mai, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("external maintenance airlock assembly", /obj/structure/door_assembly/door_assembly_extmai, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("external airlock assembly", /obj/structure/door_assembly/door_assembly_ext, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("docking airlock assembly", /obj/structure/door_assembly/door_assembly_docking, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("docking support airlock assembly", /obj/structure/door_assembly/door_assembly_docking_support, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("shuttle hatch docking assembly", /obj/structure/door_assembly/door_assembly_docking_shuttle, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("shuttle hatch docking support assembly", /obj/structure/door_assembly/door_assembly_docking_shuttle_support, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("airtight hatch docking assembly", /obj/structure/door_assembly/door_assembly_docking_hatch, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("airtight hatch docking support assembly", /obj/structure/door_assembly/door_assembly_docking_hatch_support, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("freezer airlock assembly", /obj/structure/door_assembly/door_assembly_fre, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("airtight hatch assembly", /obj/structure/door_assembly/door_assembly_hatch, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("maintenance hatch assembly", /obj/structure/door_assembly/door_assembly_mhatch, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
		new /datum/stack_recipe("multi-tile airlock assembly", /obj/structure/door_assembly/multi_tile, 8, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = BUILDING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("gym equipment", list(
		new /datum/stack_recipe("bench press", /obj/structure/weightmachine/weightlifter, 5, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("chest press", /obj/structure/weightmachine/stacklifter, 5, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
	)),
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("grenade casing", /obj/item/grenade/chem_grenade, time = 0.5 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("canister", /obj/machinery/portable_atmospherics/canister, 10, time = 1.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("bed", /obj/structure/bed, 2, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
		new /datum/stack_recipe("psychiatrist bed", /obj/structure/bed/psych, 5, one_per_turf = TRUE, on_floor = TRUE, time = 2 SECONDS, modifier_name = CONSTRUCTING_SPEED_MOD),
	)),
))

/obj/item/stack/sheet/metal
	name = "metal"
	desc = "Sheets made out of metal."
	singular_name = "metal sheet"
	icon_state = "sheet-metal"
	protolathe_name = "metal"
	materials = list(MAT_METAL=MINERAL_MATERIAL_AMOUNT)
	matter_amount = 1
	throwforce = 10.0
	flags = CONDUCT
	resistance_flags = FIRE_PROOF
	merge_type = /obj/item/stack/sheet/metal
	point_value = 2

/obj/item/stack/sheet/metal/Initialize(mapload)
	. = ..()
	register_item_context()

/obj/item/stack/sheet/metal/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	. = ..()

	if(get_amount() > WALL_GIRDER_COST)
		context[SCREENTIP_CONTEXT_RMB] = "Сделать балку"
		. = CONTEXTUAL_SCREENTIP_SET

/obj/item/stack/sheet/metal/examine(mob/user)
	. = ..()
	. += span_notice("Используйте <b>ПКМ</b> на пустом тайле, чтобы построить балку.")
	. += span_notice("Используйте <b>ЛКМ</b> кусачками, чтобы сделать плитку пола.")
	. += span_notice("Используйте <b>ПКМ</b> кусачками, чтобы сделать металические стержни.")
	. += span_notice("Используйте <b>ЛКМ</b> гаечным ключом, чтобы сделать корпус механизма.")
	. += span_notice("Используйте <b>ПКМ</b> гаечным ключом, чтобы сделать корпус компьютера.")

/obj/item/wrench/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	. = ..()

	if(!(istype(target, /obj/item/stack/sheet/metal)))
		return

	var/obj/item/stack/stack_target = target
	if(stack_target.get_amount() > COMPUTER_FRAME_COST)
		context[SCREENTIP_CONTEXT_LMB] = "Сделать корпус механизма"
		. = CONTEXTUAL_SCREENTIP_SET

	if(stack_target.get_amount() > MACHINE_FRAME_COST)
		context[SCREENTIP_CONTEXT_RMB] = "Сделать корпус компьютера"
		. = CONTEXTUAL_SCREENTIP_SET

/obj/item/wirecutters/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	. = ..()

	if(!(istype(target, /obj/item/stack/sheet/metal)))
		return

	var/obj/item/stack/stack_target = target
	if(stack_target.get_amount() > FLOOR_TILE_COST)
		context[SCREENTIP_CONTEXT_LMB] = "Сделать плитку пола"
		. = CONTEXTUAL_SCREENTIP_SET

	if(stack_target.get_amount() > METALL_ROD_COST)
		context[SCREENTIP_CONTEXT_RMB] = "Сделать металические стержни"
		. = CONTEXTUAL_SCREENTIP_SET

/obj/item/stack/sheet/metal/cyborg
	materials = list()
	cyborg_construction_stack = /obj/item/stack/sheet/metal
	cost = 4
	energy_type = /datum/robot_energy_storage/metal

/obj/item/stack/sheet/metal/fifty
	amount = 50

/obj/item/stack/sheet/metal/ratvar_act()
	new /obj/item/stack/sheet/brass(loc, amount)
	qdel(src)

/obj/item/stack/sheet/metal/narsie_act()
	new /obj/item/stack/sheet/runed_metal(loc, amount)
	qdel(src)

/obj/item/stack/sheet/metal/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.metal_recipes

/obj/item/stack/sheet/metal/wirecutter_act(mob/living/user, obj/item/tool)
	if(get_amount() < FLOOR_TILE_COST)
		user.balloon_alert(user, "не хватает металла!")
		return ITEM_INTERACT_BLOCKING

	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, mod)
	var/calculated_time = FLOOR_TILE_TIME * mod

	if(tool.use_tool(src, user, delay = calculated_time, volume = tool.tool_volume))
		var/obj/item/stack/tile/plasteel/four/new_item = new(user.loc)
		use(FLOOR_TILE_COST)
		user.put_in_inactive_hand(new_item)
		return ITEM_INTERACT_SUCCESS

/obj/item/stack/sheet/metal/wirecutter_act_secondary(mob/living/user, obj/item/tool)
	if(get_amount() < METALL_ROD_COST)
		user.balloon_alert(user, "не хватает металла!")
		return ITEM_INTERACT_BLOCKING

	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, mod)
	var/calculated_time = METALL_ROD_TIME * mod

	if(tool.use_tool(src, user, delay = calculated_time, volume = tool.tool_volume))
		var/obj/item/stack/rods/two/new_item = new(user.loc)
		use(METALL_ROD_COST)
		user.put_in_inactive_hand(new_item)
		return ITEM_INTERACT_SUCCESS

/obj/item/stack/sheet/metal/wrench_act(mob/living/user, obj/item/tool)
	var/turf/simulated/floor/build_on = get_turf(user)
	if(!user.Adjacent(build_on))
		return ITEM_INTERACT_BLOCKING
	if(!issimulatedturf(build_on))
		user.balloon_alert(user, "нельзя поставить здесь!")
		return ITEM_INTERACT_BLOCKING
	if(get_amount() < MACHINE_FRAME_COST)
		user.balloon_alert(user, "не хватает металла!")
		return ITEM_INTERACT_BLOCKING

	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, mod)
	var/calculated_time = MACHINE_FRAME_TIME * mod

	if(tool.use_tool(src, user, delay = calculated_time, volume = tool.tool_volume))
		new /obj/machinery/constructable_frame/machine_frame(user.loc)
		use(MACHINE_FRAME_COST)
		return ITEM_INTERACT_SUCCESS

/obj/item/stack/sheet/metal/wrench_act_secondary(mob/living/user, obj/item/tool)
	var/turf/simulated/floor/build_on = get_turf(user)
	if(!user.Adjacent(build_on))
		return ITEM_INTERACT_BLOCKING
	if(!issimulatedturf(build_on))
		user.balloon_alert(user, "нельзя поставить здесь!")
		return ITEM_INTERACT_BLOCKING
	if(get_amount() < COMPUTER_FRAME_COST)
		user.balloon_alert(user, "не хватает металла!")
		return ITEM_INTERACT_BLOCKING

	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, mod)
	var/calculated_time = COMPUTER_FRAME_TIME * mod

	if(tool.use_tool(src, user, delay = calculated_time, volume = tool.tool_volume))
		new /obj/structure/computerframe(user.loc)
		use(COMPUTER_FRAME_COST)
		return ITEM_INTERACT_SUCCESS

/obj/item/stack/sheet/metal/interact_with_atom_secondary(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isfloorturf(interacting_with))
		return NONE
	var/turf/simulated/floor/build_on = interacting_with
	if(!user.Adjacent(build_on))
		return ITEM_INTERACT_BLOCKING
	if(isgroundlessturf(build_on))
		user.balloon_alert(user, "нельзя поставить здесь!")
		return ITEM_INTERACT_BLOCKING
	if(build_on.is_blocked_turf())
		user.balloon_alert(user, "что-то мешает!")
		return ITEM_INTERACT_BLOCKING

	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, mod)
	var/cost = WALL_GIRDER_COST
	var/time = WALL_GIRDER_TIME * mod
	if(get_amount() < cost)
		user.balloon_alert(user, "не хватает металла!")
		return ITEM_INTERACT_BLOCKING
	if(!do_after(user, time, build_on))
		return ITEM_INTERACT_BLOCKING
	if(build_on.is_blocked_turf())
		user.balloon_alert(user, "что-то мешает!")
		return ITEM_INTERACT_BLOCKING
	if(!use(cost))
		user.balloon_alert(user, "не хватает!")
		return ITEM_INTERACT_BLOCKING
	new /obj/structure/girder(build_on)
	return ITEM_INTERACT_SUCCESS

// MARK: PLASTEEL
GLOBAL_LIST_INIT(plasteel_recipes, list(
	new /datum/stack_recipe_list("airlock assemblies", list(
		new /datum/stack_recipe("high security airlock assembly", /obj/structure/door_assembly/door_assembly_highsecurity, 6, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("vault door assembly", /obj/structure/door_assembly/door_assembly_vault, 8, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
	)),
	null,
	new /datum/stack_recipe("AI core", /obj/structure/AIcore, 4, time = 5 SECONDS, one_per_turf = TRUE),
	new /datum/stack_recipe("bomb assembly", /obj/machinery/syndicatebomb/empty, 3, time = 5 SECONDS),
	new /datum/stack_recipe("mass Driver frame", /obj/machinery/mass_driver_frame, 3, time = 5 SECONDS, one_per_turf = TRUE),
	new /datum/stack_recipe("metal crate", /obj/structure/closet/crate, 10, time = 5 SECONDS, one_per_turf = TRUE),
	new /datum/stack_recipe("surgery Table", /obj/machinery/optable, 5, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
))

/obj/item/stack/sheet/plasteel
	name = "plasteel"
	singular_name = "plasteel sheet"
	desc = "This sheet is an alloy of iron and plasma."
	protolathe_name = "metal"
	icon_state = "sheet-plasteel"
	item_state = "sheet-plasteel"
	materials = list(MAT_METAL=MINERAL_MATERIAL_AMOUNT, MAT_PLASMA=MINERAL_MATERIAL_AMOUNT)
	matter_amount = 8
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 80)
	resistance_flags = FIRE_PROOF
	throwforce = 10
	flags = CONDUCT
	origin_tech = "materials=2"
	merge_type = /obj/item/stack/sheet/plasteel
	can_craft_in_gripper = TRUE
	point_value = 23

/obj/item/stack/sheet/plasteel/five
	amount = 5

/obj/item/stack/sheet/plasteel/fifteen
	amount = 15

/obj/item/stack/sheet/plasteel/fifty
	amount = 50

/obj/item/stack/sheet/plasteel/lowplasma
	desc = "This sheet is an alloy of iron and plasma. There are an special barcode 'Low Plasma Level'"
	materials = list(MAT_METAL=2000, MAT_PLASMA=400)

/obj/item/stack/sheet/plasteel/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.plasteel_recipes

// MARK: WOOD
GLOBAL_LIST_INIT(wood_recipes, list(
	new /datum/stack_recipe_list("farming", list(
		new /datum/stack_recipe("apiary", /obj/structure/beebox, 40, time = 5 SECONDS),
		new /datum/stack_recipe("drying rack", /obj/machinery/smartfridge/drying_rack, 10, time = 1.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("fermenting barrel", /obj/structure/fermenting_barrel, 30, time = 5 SECONDS),
		new /datum/stack_recipe("honey frame", /obj/item/honey_frame, 5, time = 1 SECONDS),
		new /datum/stack_recipe("loom", /obj/structure/loom, 10, time = 1.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("rake", /obj/item/cultivator/rake, 5, time = 1 SECONDS),
	)),
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("baseball bat", /obj/item/melee/baseball_bat, 5, time = 1.5 SECONDS),
		new /datum/stack_recipe("firebrand", /obj/item/match/firebrand, 2, time = 10 SECONDS),
		new /datum/stack_recipe("ore box", /obj/structure/ore_box, 4, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("rifle stock", /obj/item/weaponcrafting/stock, 10, time = 4 SECONDS),
		new /datum/stack_recipe("torch", /obj/item/flashlight/flare/torch, 5, time = 2 SECONDS),
		new /datum/stack_recipe("wooden bucket", /obj/item/reagent_containers/cup/bucket/wooden, 3, time = 1 SECONDS),
		new /datum/stack_recipe("wooden buckler", /obj/item/shield/riot/buckler, 20, time = 4 SECONDS),
		new /datum/stack_recipe("wooden sandals", /obj/item/clothing/shoes/sandal),
		new /datum/stack_recipe("painting frame", /obj/item/wallframe/painting, 1, time = 1 SECONDS),
		new /datum/stack_recipe("easel", /obj/structure/easel, 5, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("wood structures", list(
		new /datum/stack_recipe("bookcase", /obj/structure/bookcase, 5, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("coat rack", /obj/structure/coatrack, 10, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("coffin", /obj/structure/closet/coffin, 5, time = 1.5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("display case chassis", /obj/structure/displaycase_chassis, 5, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("dog bed", /obj/structure/bed/dogbed, 10, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("dresser", /obj/structure/dresser, 30, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("notice board", /obj/item/noticeboard, 5, time = 1 SECONDS),
		new /datum/stack_recipe("tribune", /obj/structure/tribune, 5, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wood table frame", /obj/structure/table_frame/wood, 2, time = 1 SECONDS),
		new /datum/stack_recipe("wooden barricade", /obj/structure/barricade/wooden, 5, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wooden bed", /obj/structure/bed/wooden, 10, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wooden chair", /obj/structure/chair/wood, 3, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wooden crate", /obj/structure/closet/crate/wooden, 20, time = 1 SECONDS),
		new /datum/stack_recipe("wooden door", /obj/structure/mineral_door/wood, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wooden rack", /obj/structure/rack/wooden, 5, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wooden stool", /obj/structure/chair/stool/wooden, 2, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("wooden railing", /obj/structure/railing/wooden, 5, time = 4 SECONDS, on_floor = TRUE, one_per_turf = TRUE),
		new /datum/stack_recipe("wooden railing corner (right)", /obj/structure/railing/wooden/cornerr, 5, time = 4 SECONDS, on_floor = TRUE, one_per_turf = TRUE),
		new /datum/stack_recipe("wooden railing corner (left)", /obj/structure/railing/wooden/cornerl, 5, time = 4 SECONDS, on_floor = TRUE, one_per_turf = TRUE),
		new /datum/stack_recipe("wooden railing end (right)", /obj/structure/railing/wooden/endr, 5, time = 4 SECONDS, on_floor = TRUE, one_per_turf = TRUE),
		new /datum/stack_recipe("wooden railing end (left)", /obj/structure/railing/wooden/endl, 5, time = 4 SECONDS, on_floor = TRUE, one_per_turf = TRUE),
		new /datum/stack_recipe("birch floor tile", /obj/item/stack/tile/wood/birch, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("cherry floor tile", /obj/item/stack/tile/wood/cherry, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("fancy birch floor tile", /obj/item/stack/tile/wood/fancy/birch, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("fancy cherry floor tile", /obj/item/stack/tile/wood/fancy/cherry, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("fancy light oak floor tile", /obj/item/stack/tile/wood/fancy/light, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("fancy oak floor tile", /obj/item/stack/tile/wood/fancy/oak, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("oak floor tile", /obj/item/stack/tile/wood/oak, res_amount = 4, max_res_amount = 20),
		new /datum/stack_recipe("wood floor tile", /obj/item/stack/tile/wood, res_amount = 4, max_res_amount = 20),
	)),
	new /datum/stack_recipe_list("pews", list(
		new /datum/stack_recipe("pew (middle)", /obj/structure/chair/sofa/pew, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("pew (left)", /obj/structure/chair/sofa/pew/left, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("pew (right)", /obj/structure/chair/sofa/pew/right, one_per_turf = TRUE, on_floor = TRUE),
	)),
	null,
))

/obj/item/stack/sheet/wood
	name = "wooden planks"
	desc = "One can only guess that this is a bunch of wood."
	gender = PLURAL
	singular_name = "wood plank"
	icon_state = "sheet-wood"
	item_state = "sheet-wood"
	sheettype = "wood"
	origin_tech = "materials=1;biotech=1"
	resistance_flags = FLAMMABLE
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 0)
	merge_type = /obj/item/stack/sheet/wood

/obj/item/stack/sheet/wood/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.wood_recipes

/obj/item/stack/sheet/wood/fifty
	amount = 50

/obj/item/stack/sheet/wood/cyborg
	is_cyborg = TRUE
	cyborg_construction_stack = /obj/item/stack/sheet/wood
	energy_type = /datum/robot_energy_storage/wood
	cost = 4

// MARK: CLOTH
GLOBAL_LIST_INIT(cloth_recipes, list(
	new /datum/stack_recipe_list("cloth clothings", list(
		new /datum/stack_recipe("white beanie", /obj/item/clothing/head/beanie, 2),
		new /datum/stack_recipe("white gloves", /obj/item/clothing/gloves/color/white, 3),
		new /datum/stack_recipe("white jumpsuit", /obj/item/clothing/under/color/white, 3),
		new /datum/stack_recipe("white scarf", /obj/item/clothing/accessory/scarf/white),
		new /datum/stack_recipe("white shoes", /obj/item/clothing/shoes/color/white, 2),
		new /datum/stack_recipe("white footwraps", /obj/item/clothing/shoes/footwraps, 2),
		new /datum/stack_recipe("white softcap", /obj/item/clothing/head/soft/mime, 2),
		null,
		new /datum/stack_recipe("blindfold", /obj/item/clothing/glasses/sunglasses/blindfold, 3),
		new /datum/stack_recipe("fake blindfold", /obj/item/clothing/glasses/sunglasses/blindfold_fake, 2),
		new /datum/stack_recipe("fingerless gloves", /obj/item/clothing/gloves/fingerless),
		new /datum/stack_recipe_list("towels", list(
			new /datum/stack_recipe("short towel", /obj/item/clothing/suit/towel/short, 2),
			new /datum/stack_recipe("short towel alt", /obj/item/clothing/suit/towel/short/alt, 2),
			new /datum/stack_recipe("long towel", /obj/item/clothing/suit/towel, 3),
			new /datum/stack_recipe("long towel alt", /obj/item/clothing/suit/towel/alt, 3),
		)),
	)),
	new /datum/stack_recipe_list("cloth bags", list(
		new /datum/stack_recipe("backpack", /obj/item/storage/backpack, 4),
		new /datum/stack_recipe("dufflebag", /obj/item/storage/backpack/duffel, 6),
		new /datum/stack_recipe("garmentbag", /obj/item/storage/garmentbag, 8),
		null,
		new /datum/stack_recipe_list("job specific bags", list(
			new /datum/stack_recipe("bio bag", /obj/item/storage/bag/bio, 4),
			new /datum/stack_recipe("book bag", /obj/item/storage/bag/books, 4),
			new /datum/stack_recipe("chemistry bag", /obj/item/storage/bag/chemistry, 4),
			new /datum/stack_recipe("construction bag", /obj/item/storage/bag/construction, 4),
			new /datum/stack_recipe("fish bag", /obj/item/storage/bag/fish, 4),
			new /datum/stack_recipe("mining satchel", /obj/item/storage/bag/ore, 4),
			new /datum/stack_recipe("plant bag", /obj/item/storage/bag/plants, 4),
			new /datum/stack_recipe("money bag", /obj/item/storage/bag/money, 3),
		)),
	)),
	new /datum/stack_recipe_list("construction", list(
		new /datum/stack_recipe("bedsheet", /obj/item/bedsheet, 3),
		new /datum/stack_recipe("empty sandbag", /obj/item/emptysandbag, 4),
		new /datum/stack_recipe("wicker bed", /obj/structure/bed/wicker, 10, one_per_turf = TRUE, on_floor = TRUE, time = 5 SECONDS),
		new /datum/stack_recipe("punching bag", /obj/structure/punching_bag, 10, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("improvised gauze", /obj/item/stack/medical/bruise_pack/improvised, res_amount = 2, max_res_amount = 6),
		new /datum/stack_recipe("rag", /obj/item/rag),
		new/datum/stack_recipe("19x19 canvas", /obj/item/canvas/nineteen_nineteen, 3),
		new/datum/stack_recipe("23x19 canvas", /obj/item/canvas/twentythree_nineteen, 4),
		new/datum/stack_recipe("23x23 canvas", /obj/item/canvas/twentythree_twentythree, 5),
	)),
	null,
))

/obj/item/stack/sheet/cloth
	name = "cloth"
	desc = "Is it cotton? Linen? Denim? Burlap? Canvas? You can't tell."
	singular_name = "cloth roll"
	icon_state = "sheet-cloth"
	origin_tech = "materials=2"
	resistance_flags = FLAMMABLE
	force = 0
	throwforce = 0
	merge_type = /obj/item/stack/sheet/cloth
	drop_sound = 'sound/items/handling/drop/cloth_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/cloth_pickup.ogg'

/obj/item/stack/sheet/cloth/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.cloth_recipes

/obj/item/stack/sheet/cloth/ten
	amount = 10

/obj/item/stack/sheet/cloth/fifty
	amount = 50

// MARK: DURATHREAD
GLOBAL_LIST_INIT(durathread_recipes, list(
	new/datum/stack_recipe("durathread bandana", /obj/item/clothing/mask/bandana/durathread, time = 2.5 SECONDS),
	new/datum/stack_recipe("durathread beanie", /obj/item/clothing/head/beanie/durathread, 2, time = 4 SECONDS),
	new/datum/stack_recipe("durathread beret", /obj/item/clothing/head/beret/durathread, 2, time = 4 SECONDS),
	new/datum/stack_recipe("durathread duffelbag", /obj/item/storage/backpack/duffel/durathread, 6, time = 4 SECONDS),
	new/datum/stack_recipe("durathread jumpsuit", /obj/item/clothing/under/misc/durathread, 4, time = 4 SECONDS),
))

/obj/item/stack/sheet/durathread
	name = "durathread"
	desc = "A fabric sown from incredibly durable threads, known for its usefulness in armor production."
	singular_name = "durathread roll"
	icon_state = "sheet-durathread"
	resistance_flags = FLAMMABLE
	force = 0
	throwforce = 0
	merge_type = /obj/item/stack/sheet/durathread
	drop_sound = 'sound/items/handling/drop/cloth_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/cloth_pickup.ogg'

/obj/item/stack/sheet/durathread/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.durathread_recipes

/obj/item/stack/sheet/durathread/fifty
	amount = 50

/obj/item/stack/sheet/cotton
	name = "raw cotton bundle"
	desc = "A bundle of raw cotton ready to be spun on the loom."
	singular_name = "raw cotton ball"
	icon_state = "sheet-cotton"
	resistance_flags = FLAMMABLE
	force = 0
	throwforce = 0
	merge_type = /obj/item/stack/sheet/cotton
	var/pull_effort = 30
	var/loom_result = /obj/item/stack/sheet/cloth

/obj/item/stack/sheet/cotton/durathread
	name = "raw durathread bundle"
	desc = "A bundle of raw durathread ready to be spun on the loom."
	singular_name = "raw durathread ball"
	icon_state = "sheet-durathreadraw"
	merge_type = /obj/item/stack/sheet/cotton/durathread
	pull_effort = 70
	loom_result = /obj/item/stack/sheet/durathread

// MARK: CARDBOARD
GLOBAL_LIST_INIT(cardboard_recipes, list(
	new /datum/stack_recipe_list("clothes", list(
		new /datum/stack_recipe("cardborg helmet", /obj/item/clothing/head/cardborg),
		new /datum/stack_recipe("cardborg suit", /obj/item/clothing/suit/cardborg, 3),
	)),
	new /datum/stack_recipe_list("storage", list(
		new /datum/stack_recipe("box", /obj/item/storage/box),
		new /datum/stack_recipe("large box", /obj/item/storage/box/large, 4),
		new /datum/stack_recipe("mouse traps", /obj/item/storage/box/mousetraps),
		new /datum/stack_recipe("light tubes", /obj/item/storage/box/lights/tubes),
		new /datum/stack_recipe("light bulbs", /obj/item/storage/box/lights/bulbs),
		new /datum/stack_recipe("donut box", /obj/item/storage/fancy/donut_box/empty),
		new /datum/stack_recipe("pizza box", /obj/item/pizzabox),
		new /datum/stack_recipe("glowstick box", /obj/item/storage/fancy/glowsticks_box/empty, 2),
		new /datum/stack_recipe("patch pack", /obj/item/storage/pill_bottle/patch_pack, 2),
	)),
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("folder", /obj/item/folder),
		new /datum/stack_recipe("cardboard tube", /obj/item/c_tube),
		new /datum/stack_recipe("cardboard cutout", /obj/item/twohanded/cardboard_cutout, 5),
		new /datum/stack_recipe("cardboard box", /obj/structure/closet/cardboard, 4),
	)),
	null,
))

/obj/item/stack/sheet/cardboard
	name = "cardboard"
	desc = "Large sheets of card, like boxes folded flat."
	singular_name = "cardboard sheet"
	icon_state = "sheet-card"
	item_state = "sheet-card"
	resistance_flags = FLAMMABLE
	merge_type = /obj/item/stack/sheet/cardboard

/obj/item/stack/sheet/cardboard/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.cardboard_recipes

/obj/item/stack/sheet/cardboard/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stamp/clown) && !isstorage(loc))
		add_fingerprint(user)
		var/atom/droploc = drop_location()
		if(!use(1))
			to_chat(user, span_warning("There is not enough cardboard."))
			return ATTACK_CHAIN_PROCEED
		playsound(droploc, 'sound/items/bikehorn.ogg', 50, TRUE, -1)
		to_chat(user, span_notice("You stamp the cardboard! It's a clown box! Honk!"))
		var/obj/item/storage/box/clown/new_box = new(droploc)
		new_box.add_fingerprint(user)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/stack/sheet/cardboard/fifty
	amount = 50

// MARK: RUNED METAL
GLOBAL_LIST_INIT(cult_recipes, list(
	new /datum/stack_recipe_list("structures", list(
		new /datum/stack_recipe/cult("runed door (stuns non-cultists)", /obj/machinery/door/airlock/cult, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe/cult("runed girder (used to make cult walls)", /obj/structure/girder/cult, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe/cult("pylon (heals nearby cultists)", /obj/structure/cult/functional/pylon, 4, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
	)),
	new /datum/stack_recipe_list("workstations", list(
		new /datum/stack_recipe/cult("forge (crafts shielded robes, flagellant's robes, and mirror shields)", /obj/structure/cult/functional/forge, 3, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe/cult("archives (crafts zealot's blindfolds, shuttle curse orbs, and veil shifters)", /obj/structure/cult/functional/archives, 3, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe/cult("altar (crafts eldritch whetstones, construct shells, and flasks of unholy water)", /obj/structure/cult/functional/altar, 3, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
	)),
))

GLOBAL_LIST_INIT(cult_fake_recipes, list(
	new /datum/stack_recipe_list("structures", list(
		new /datum/stack_recipe/cult("runed door", /obj/machinery/door/airlock/cult_fake, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = FALSE),
		new /datum/stack_recipe/cult("runed girder", /obj/structure/girder/cult_fake, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = FALSE),
		new /datum/stack_recipe/cult("pylon", /obj/structure/cult/pylon, 4, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = FALSE),
		new /datum/stack_recipe("engraved floor tile", /obj/item/stack/tile/harsie, res_amount = 4, max_res_amount = 20),
	)),
	new /datum/stack_recipe_list("workstations", list(
		new /datum/stack_recipe/cult("forge", /obj/structure/cult/forge, 3, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = FALSE),
		new /datum/stack_recipe/cult("archives", /obj/structure/cult/archives, 3, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = FALSE),
		new /datum/stack_recipe/cult("altar", /obj/structure/cult/altar, 3, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = FALSE),
	)),
))

/obj/item/stack/sheet/runed_metal
	name = "runed metal"
	desc = "Sheets of cold metal with shifting inscriptions writ upon them."
	singular_name = "runed metal sheet"
	icon_state = "sheet-runed"
	item_state = "sheet-runed"
	sheettype = "runed"
	merge_type = /obj/item/stack/sheet/runed_metal
	matter_amount = 8

/obj/item/stack/sheet/runed_metal_fake
	name = "runed metal"
	desc = "Sheets of cold metal with shifting inscriptions writ upon them. is that math formulas?"
	singular_name = "runed metal sheet"
	icon_state = "sheet-runed"
	item_state = "sheet-runed"
	sheettype = "runed"
	merge_type = /obj/item/stack/sheet/runed_metal_fake
	matter_amount = 8

/obj/item/stack/sheet/runed_metal/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	icon_state = SSticker.cultdat?.runed_metal_icon_state

/obj/item/stack/sheet/runed_metal/ratvar_act()
	new /obj/item/stack/sheet/brass(loc, amount)
	qdel(src)

/obj/item/stack/sheet/runed_metal/attack_self(mob/living/user)
	if(isclocker(user))
		user.visible_message(span_warning("[user] drops [src] with burning wounds appearing!"), \
		span_cultlarge("\"Go ahead. Try again.\""))
		user.drop_from_active_hand()
		user.adjustFireLoss(20)
		return
	if(!iscultist(user))
		to_chat(user, span_warning("Only one with forbidden knowledge could hope to work this metal..."))
		return
	if(!is_level_reachable(user.z))
		to_chat(user, span_warning("The energies of this place interfere with the metal shaping!"))
		return

	return ..()

/datum/stack_recipe/cult
	one_per_turf = TRUE
	on_floor = TRUE

/datum/stack_recipe/cult/post_build(obj/item/stack/S, obj/result)
	if(ishuman(S.loc))
		var/mob/living/carbon/human/H = S.loc
		H.bleed(5)
	..()

/obj/item/stack/sheet/runed_metal/ten
	amount = 10

/obj/item/stack/sheet/runed_metal/fifty
	amount = 50

/obj/item/stack/sheet/runed_metal_fake/ten
	amount = 10

/obj/item/stack/sheet/runed_metal_fake/fifty
	amount = 50

/obj/item/stack/sheet/runed_metal/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.cult_recipes

/obj/item/stack/sheet/runed_metal_fake/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.cult_fake_recipes

// MARK: BRASS
GLOBAL_LIST_INIT(brass_recipes, list(
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("brass chair", /obj/structure/chair/brass, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("bronze ashtray", /obj/item/storage/ashtray/bronze, 2, one_per_turf = TRUE, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("structures", list(
		new /datum/stack_recipe("altar of credence", /obj/structure/clockwork/functional/altar, 4, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("eternal workshop", /obj/structure/clockwork/functional/workshop, 4, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("herald's beacon", /obj/structure/clockwork/functional/beacon, 6, time = 8 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("cogscarab fabricator", /obj/structure/clockwork/functional/cogscarab_fabricator, 5, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("wall gear", /obj/structure/clockwork/wall_gear, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("brass table frame", /obj/structure/table_frame/brass, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("clockwork floor tile", /obj/item/stack/tile/clockwork, res_amount = 4, max_res_amount = 20),
	)),
	new /datum/stack_recipe_list("windows and doors", list(
		new /datum/stack_recipe/window("brass windoor", /obj/machinery/door/window/clockwork, 2, time = 3 SECONDS, on_floor = TRUE, check_direction = TRUE),
		new /datum/stack_recipe/window("directional brass window", /obj/structure/window/reinforced/clockwork, on_floor = TRUE, check_direction = TRUE),
		new /datum/stack_recipe/window("fulltile brass window", /obj/structure/window/reinforced/clockwork/fulltile, 2, on_floor = TRUE, is_fulltile = TRUE),
	)),
))

GLOBAL_LIST_INIT(fake_brass_recipes, list(
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("brass chair", /obj/structure/chair/brass/fake, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("bronze ashtray", /obj/item/storage/ashtray/bronze, 2, one_per_turf = TRUE, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("structures", list(
		new /datum/stack_recipe("altar of credence", /obj/structure/clockwork/altar, 4, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("eternal workshop", /obj/structure/clockwork/workshop, 4, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("herald's beacon", /obj/structure/clockwork/beacon, 6, time = 8 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("wall gear", /obj/structure/clockwork/wall_gear/fake, time = 1 SECONDS, one_per_turf = TRUE, on_floor = TRUE, cult_structure = TRUE),
		new /datum/stack_recipe("brass table frame", /obj/structure/table_frame/brass/fake, time = 5 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("clockwork floor tile", /obj/item/stack/tile/clockwork, res_amount = 4, max_res_amount = 20),
	)),
	new /datum/stack_recipe_list("windows and doors", list(
		new /datum/stack_recipe/window("brass windoor", /obj/machinery/door/window/clockwork_fake, 2, time = 3 SECONDS, on_floor = TRUE, check_direction = TRUE),
		new /datum/stack_recipe/window("directional brass window", /obj/structure/window/reinforced/clockworkfake, on_floor = TRUE, check_direction = TRUE),
		new /datum/stack_recipe/window("fulltile brass window", /obj/structure/window/reinforced/clockworkfake/fulltile, 2, on_floor = TRUE, is_fulltile = TRUE),
	)),
))

/obj/item/stack/sheet/brass
	name = "brass"
	desc = "Specially hand-crafted sheets of brass."
	singular_name = "brass sheet"
	icon_state = "sheet-brass"
	item_state = "sheet-brass"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	throwforce = 10
	merge_type = /obj/item/stack/sheet/brass
	matter_amount = 8

/obj/item/stack/sheet/brass/narsie_act()
	new /obj/item/stack/sheet/runed_metal(loc, amount)
	qdel(src)

/obj/item/stack/sheet/brass/attack_self(mob/living/user)
	if(iscultist(user))
		user.visible_message(
			span_warning("[user] drops [src] with burning wounds appearing!"),
			span_clocklarge("\"How dare you even to hold this piece of my art?\"")
		)
		user.drop_from_active_hand()
		user.adjustFireLoss(20)
		return
	if(!isclocker(user))
		to_chat(user, span_warning("Only one with forbidden knowledge could hope to work this metal..."))
		return
	if(!is_level_reachable(user.z))
		to_chat(user, span_warning("The energies of this place interfere with the metal shaping!"))
		return

	return ..()

/obj/item/stack/sheet/brass/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.brass_recipes

/obj/item/stack/sheet/brass/ten
	amount = 10

/obj/item/stack/sheet/brass/fifty
	amount = 50

/obj/item/stack/sheet/brass/cyborg
	materials = list()
	is_cyborg = TRUE
	cyborg_construction_stack = /obj/item/stack/sheet/brass
	energy_type = /datum/robot_energy_storage/brass

/obj/item/stack/sheet/brass_fake
	name = "brass"
	desc = "Specially hand-crafted sheets of brass. These ones look tarnished. "
	singular_name = "brass sheet"
	icon_state = "sheet-brass"
	item_state = "sheet-brass"
	resistance_flags = FIRE_PROOF | ACID_PROOF
	throwforce = 10
	merge_type = /obj/item/stack/sheet/brass_fake
	matter_amount = 8

/obj/item/stack/sheet/brass_fake/narsie_act()
	qdel(src)

/obj/item/stack/sheet/brass_fake/attack_self(mob/living/user)
	if(iscultist(user))
		user.visible_message(
			span_clocklarge("\"I can't resist you.. bloody fool..\"")
		)
	if(!isclocker(user))
		to_chat(user, span_warning("Only my followers have to work with it...but I can't prevent it."))
	if(!is_level_reachable(user.z))
		to_chat(user, span_warning("The energies of this place interfere with the metal shaping!"))
		return

	return ..()

/obj/item/stack/sheet/brass_fake/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.fake_brass_recipes

/obj/item/stack/sheet/brass_fake/fifty
	amount = 50

// MARK: BONES
/obj/item/stack/sheet/bone
	name = "bones"
	icon = 'icons/obj/mining.dmi'
	icon_state = "bone"
	singular_name = "bone"
	desc = "Кто-то выпил их молоко."
	force = 7
	origin_tech = "materials=2;biotech=2"

/obj/item/stack/sheet/bone/get_ru_names()
	return alist(
		NOMINATIVE = "кости",
		GENITIVE = "костей",
		DATIVE = "костям",
		ACCUSATIVE = "кости",
		INSTRUMENTAL = "костями",
		PREPOSITIONAL = "костях",
	)

/obj/item/stack/sheet/razor_sharp_teeth
	name = "razor sharp teeth"
	desc = "Бритвенно-острые зубы, добытые из пасти лавового хищника. Прекрасно подходят для стрел."
	gender = PLURAL
	icon = 'icons/obj/lavaland/lava_fishing.dmi'
	icon_state = "razor_sharp_teeth"
	lefthand_file = 'icons/mob/inhands/lavaland/fish_items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/lavaland/fish_items_righthand.dmi'
	item_state = "razor_sharp_teeth"
	singular_name = "razor sharp tooth"
	throw_range = 7
	throwforce = 15
	origin_tech = "materials=4;biotech=5"

/obj/item/stack/sheet/razor_sharp_teeth/get_ru_names()
	return alist(
		NOMINATIVE = "бритвенно-острые зубы",
		GENITIVE = "бритвенно-острых зубов",
		DATIVE = "бритвенно-острым зубам",
		ACCUSATIVE = "бритвенно-острые зубы",
		INSTRUMENTAL = "бритвенно-острыми зубами",
		PREPOSITIONAL = "бритвенно-острых зубах",
	)

// MARK: PLASTIC
GLOBAL_LIST_INIT(plastic_recipes, list(
	new /datum/stack_recipe_list("storage", list(
		new /datum/stack_recipe("plastic bag", /obj/item/storage/bag/plasticbag, 3, on_floor = TRUE),
		new /datum/stack_recipe("baggie", /obj/item/reagent_containers/cup/beaker/plastic_baggie/drugs, 1, on_floor = TRUE),
		new /datum/stack_recipe("plastic crate", /obj/structure/closet/crate/plastic, 10, one_per_turf = TRUE, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("fluid containers", list(
		new /datum/stack_recipe("water bottle", /obj/item/reagent_containers/cup/beaker/waterbottle/empty, on_floor = TRUE),
		new /datum/stack_recipe("large water bottle", /obj/item/reagent_containers/cup/beaker/waterbottle/large/empty, 3, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("misc", list(
		new /datum/stack_recipe("plastic ashtray", /obj/item/storage/ashtray/, 2, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("plastic flaps", /obj/structure/plasticflaps, 5, time = 4 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("warning cone", /obj/item/clothing/head/cone, 5, on_floor = TRUE),
		new /datum/stack_recipe("wet floor sign", /obj/item/caution, 2),
		new /datum/stack_recipe("пластиковый стул", /obj/structure/chair/plastic, 2, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("plastic utensils", list(
		new /datum/stack_recipe("plastic fork", /obj/item/kitchen/utensil/pfork, on_floor = TRUE),
		new /datum/stack_recipe("plastic knife", /obj/item/kitchen/knife/plastic, on_floor = TRUE),
		new /datum/stack_recipe("plastic spoon", /obj/item/kitchen/utensil/pspoon, on_floor = TRUE),
		new /datum/stack_recipe("plastic spork", /obj/item/kitchen/utensil/pspork, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("plastic moulds", list(
		new /datum/stack_recipe("ball mould", /obj/item/kitchen/mould/ball, on_floor = TRUE),
		new /datum/stack_recipe("bean mould", /obj/item/kitchen/mould/bean, on_floor = TRUE),
		new /datum/stack_recipe("bear mould", /obj/item/kitchen/mould/bear, on_floor = TRUE),
		new /datum/stack_recipe("cane mould", /obj/item/kitchen/mould/cane, on_floor = TRUE),
		new /datum/stack_recipe("cash mould", /obj/item/kitchen/mould/cash, on_floor = TRUE),
		new /datum/stack_recipe("coin mould", /obj/item/kitchen/mould/coin, on_floor = TRUE),
		new /datum/stack_recipe("sucker mould", /obj/item/kitchen/mould/loli, on_floor = TRUE),
		new /datum/stack_recipe("worm mould", /obj/item/kitchen/mould/worm, on_floor = TRUE),
	)),
	new /datum/stack_recipe_list("plastic signs", list(
		new /datum/stack_recipe("barber shop", /obj/structure/sign/barber, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("biohazard", /obj/structure/sign/biohazard, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("botany", /obj/structure/sign/botany, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("cargo", /obj/structure/sign/cargo, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("cargo department", /obj/structure/sign/directions/cargo, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("chemistry", /obj/structure/sign/chemistry, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("chinese restaurant", /obj/structure/sign/chinese, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("custodian", /obj/structure/sign/custodian, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("dangerous alien life", /obj/structure/sign/xeno_warning_mining, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("deathsposal", /obj/structure/sign/deathsposal, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("doors", /obj/structure/sign/doors, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("drop pods", /obj/structure/sign/drop, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("engineering department", /obj/structure/sign/directions/engineering, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("engineering", /obj/structure/sign/engineering, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("escape arm", /obj/structure/sign/directions/evac, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("evacuation", /obj/structure/sign/evac, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("exam room", /obj/structure/sign/examroom, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("explosives", /obj/structure/sign/explosives, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("explosives alt", /obj/structure/sign/explosives/alt, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("external airlock", /obj/structure/sign/vacuum/external, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("fire", /obj/structure/sign/fire, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("green cross", /obj/structure/sign/medbay/greencross, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("hazardous radiation", /obj/structure/sign/radiation, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("high voltage", /obj/structure/sign/electricshock, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("holy", /obj/structure/sign/holy, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("medical bay", /obj/structure/sign/directions/medical, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("medical lifestar", /obj/structure/sign/medbay, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("no smoking", /obj/structure/sign/nosmoking_1, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("no smoking alt", /obj/structure/sign/nosmoking_2, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("pods", /obj/structure/sign/pods, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("radioactive area", /obj/structure/sign/radiation/rad_area, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("red cross", /obj/structure/sign/medbay/redcross, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("research division", /obj/structure/sign/directions/science, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("restroom", /obj/structure/sign/restroom, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("science", /obj/structure/sign/science, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("secure area", /obj/structure/sign/securearea, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("security", /obj/structure/sign/security, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("security department", /obj/structure/sign/directions/security, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("vacuum", /obj/structure/sign/vacuum, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("xenobio", /obj/structure/sign/xenobio, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
		new /datum/stack_recipe("xenobio slime", /obj/structure/sign/xenobio/slime, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
	)),
))

/obj/item/stack/sheet/plastic
	name = "plastic"
	desc = "Compress dinosaur over millions of years, then refine, split and mold, and voila! You have plastic."
	protolathe_name = "silver"
	singular_name = "plastic sheet"
	icon_state = "sheet-plastic"
	item_state = "sheet-plastic"
	throwforce = 7
	origin_tech = "materials=1;biotech=1"
	materials = list(MAT_PLASTIC = MINERAL_MATERIAL_AMOUNT)
	merge_type = /obj/item/stack/sheet/plastic

/obj/item/stack/sheet/plastic/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.plastic_recipes

/obj/item/stack/sheet/plastic/five
	amount = 5

/obj/item/stack/sheet/plastic/ten
	amount = 10

/obj/item/stack/sheet/plastic/fifty
	amount = 50

// MARK: BAMBOO
GLOBAL_LIST_INIT(bamboo_recipes, list(
	new /datum/stack_recipe_list("weapons", list(
		new /datum/stack_recipe("bamboo spear", /obj/item/twohanded/bamboospear, 25, time = 9 SECONDS),
		new /datum/stack_recipe("blow gun", /obj/item/gun/syringe/blowgun, 10, time = 7 SECONDS),
		new /datum/stack_recipe("punji sticks trap", /obj/structure/punji_sticks, 5, time = 3 SECONDS, one_per_turf = TRUE, on_floor = TRUE),
	)),
))

/obj/item/stack/sheet/bamboo
	name = "bamboo cuttings"
	desc = "Finely cut bamboo sticks."
	singular_name = "cut bamboo"
	icon_state = "sheet-bamboo"
	sheettype = "bamboo"
	force = 10
	throwforce = 10
	armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 50, ACID = 0)
	resistance_flags = FLAMMABLE
	merge_type = /obj/item/stack/sheet/bamboo

/obj/item/stack/sheet/bamboo/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.bamboo_recipes

/obj/item/stack/sheet/bamboo/fifty
	amount = 50

// MARK: CHEESE
GLOBAL_LIST_INIT(cheese_recipes, list(
	new /datum/stack_recipe("Cheesus statue", /obj/structure/statue/cheese/cheesus, 5, one_per_turf = TRUE, time = 10 SECONDS, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
))

/obj/item/stack/sheet/cheese
	name = "reinforced cheese"
	desc = "A stack of cheese that seems sturdier than regular cheese."
	icon_state = "sheet-cheese"
	singular_name = "reinforced cheese block"
	sheettype = "cheese"
	max_amount = 15
	resistance_flags = FLAMMABLE
	merge_type = /obj/item/stack/sheet/cheese

/obj/item/stack/sheet/cheese/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.cheese_recipes

/obj/item/stack/sheet/cheese/fifteen
	amount = 15

// MARK: GINGERBREAD
GLOBAL_LIST_INIT(gingerbread_recipes, list(
	new /datum/stack_recipe("Gingerbread door", /obj/structure/mineral_door/ginger, 10, time = 2 SECONDS, one_per_turf = TRUE, on_floor = TRUE, modifier_name = CONSTRUCTING_SPEED_MOD),
))

/obj/item/stack/sheet/gingerbread
	name = "gingerbread"
	desc = "A brick of gingerbread that seems sturdier than regular one."
	icon_state = "sheet-gingerbread"
	singular_name = "gingerbread block"
	sheettype = "gingerbread"
	force = 1
	throwforce = 2
	merge_type = /obj/item/stack/sheet/gingerbread

/obj/item/stack/sheet/gingerbread/five
	amount = 5

/obj/item/stack/sheet/gingerbread/fifty
	amount = 50

/obj/item/stack/sheet/gingerbread/Initialize(mapload, new_amount, merge = TRUE)
	. = ..()
	recipes = GLOB.gingerbread_recipes

#undef WALL_GIRDER_COST
#undef COMPUTER_FRAME_COST
#undef MACHINE_FRAME_COST
#undef FLOOR_TILE_COST
#undef METALL_ROD_COST

#undef WALL_GIRDER_TIME
#undef COMPUTER_FRAME_TIME
#undef MACHINE_FRAME_TIME
#undef FLOOR_TILE_TIME
#undef METALL_ROD_TIME
