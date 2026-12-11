/datum/personal_crafting
	var/busy
	var/viewing_category = 1 //typical powergamer starting on the Weapons tab
	var/viewing_subcategory = 1
	var/list/categories = list(
				CAT_WEAPONRY,
				CAT_ROBOT,
				CAT_MISC,
				CAT_PRIMAL,
				CAT_FOOD,
				CAT_DECORATIONS,
				CAT_CLOTHING)
	var/list/subcategories = list(
						list(//Weapon subcategories
							CAT_WEAPON,
							CAT_AMMO),
						CAT_NONE, //Robot subcategories
						CAT_NONE, //Misc subcategories
						list(//Tribal subcategories
							CAT_ARMOR,
							CAT_WEAPONS,
							CAT_MISC2),
						list(//Food subcategories
							CAT_CAKE,
							CAT_SUSHI,
							CAT_SANDWICH,
							CAT_MISCFOOD),
						list(//Decoration subcategories
							CAT_DECORATION,
							CAT_HOLIDAY,
							CAT_LARGE_DECORATIONS),
						CAT_CLOTHING) //Clothing subcategories
	var/display_craftable_only = FALSE

GLOBAL_LIST_INIT(crafting_category_icons, list(
	CAT_WEAPONRY = "crosshairs",
	CAT_ROBOT = "robot",
	CAT_MISC = "toolbox",
	CAT_PRIMAL = "bone",
	CAT_FOOD = "utensils",
	CAT_DECORATIONS = "gem",
	CAT_CLOTHING = "tshirt",
))

GLOBAL_LIST_INIT(crafting_tool_samples, list(
	TOOL_CROWBAR = /obj/item/crowbar,
	TOOL_MULTITOOL = /obj/item/multitool,
	TOOL_SCREWDRIVER = /obj/item/screwdriver,
	TOOL_WIRECUTTER = /obj/item/wirecutters,
	TOOL_WRENCH = /obj/item/wrench,
	TOOL_WELDER = /obj/item/weldingtool,
	TOOL_ANALYZER = /obj/item/analyzer,
	TOOL_MINING = /obj/item/pickaxe,
))

GLOBAL_LIST_EMPTY(crafting_ru_names)

/*	This is what procs do:
	get_environment - gets a list of things accessable for crafting by user
	get_surroundings - takes a list of things and makes a list of key-types to values-amounts of said type in the list
	check_contents - takes a recipe and a key-type list and checks if said recipe can be done with available stuff
	check_tools - takes recipe, a key-type list, and a user and checks if there are enough tools to do the stuff, checks bugs one level deep
	construct_item - takes a recipe and a user, call all the checking procs, calls do_after, checks all the things again, calls requirements_deletion, creates result, calls CheckParts of said result with argument being list returned by deel_reqs
	requirements_deletion - takes recipe and a user, loops over the recipes reqs var and tries to find everything in the list make by get_environment and delete it/add to parts list, then returns the said list
*/

/proc/check_contents(list/reqs, list/chem_catalysts, list/blacklist, list/contents)
	contents = contents["other"]
	main_loop:
		for(var/A in reqs)
			var/needed_amount = reqs[A]
			for(var/B in contents)
				if(ispath(B, A))
					if(blacklist.Find(B))
						continue
					if(contents[B] >= reqs[A])
						continue main_loop
					else
						needed_amount -= contents[B]
						if(needed_amount <= 0)
							continue main_loop
						else
							continue
			return 0
	for(var/A in chem_catalysts)
		if(contents[A] < chem_catalysts[A])
			return 0
	return 1

/proc/get_environment(mob/user)
	. = list()
	. += user.r_hand
	. += user.l_hand
	if(!isturf(user.loc))
		return
	var/list/L = block(get_step(user, SOUTHWEST), get_step(user, NORTHEAST))
	for(var/A in L)
		var/turf/T = A
		if(T.Adjacent(user))
			for(var/B in T)
				var/atom/movable/AM = B
				if(AM.flags & HOLOGRAM)
					continue
				. += AM
	for(var/slot in list(ITEM_SLOT_POCKET_RIGHT, ITEM_SLOT_POCKET_LEFT))
		. += user.get_item_by_slot(slot)

/proc/get_surroundings(mob/user)
	. = list()
	.["other"] = list() //paths go in here
	.["toolsother"] = list() // items go in here
	for(var/obj/item/I in get_environment(user))
		if(I.flags & HOLOGRAM)
			continue
		if(isstack(I))
			var/obj/item/stack/S = I
			.["other"][I.type] += S.amount
		else
			if(is_reagent_container(I))
				var/obj/item/reagent_containers/RC = I
				if(RC.is_drainable())
					for(var/datum/reagent/A in RC.reagents.reagent_list)
						.["other"][A.type] += A.volume
			.["other"][I.type] += 1
		.["toolsother"][I] += 1

/proc/get_possible_tools(mob/user, list/contents)
	var/list/possible_tools = list()
	for(var/obj/item/I in user.contents) //searchs the inventory of the mob
		if(isstorage(I))
			for(var/obj/item/SI in I.contents)
				if(SI.tool_behaviour) //filters for tool behaviours
					possible_tools += SI
		if(I.tool_behaviour)
			possible_tools += I

	possible_tools |= contents["toolsother"] // this add contents to possible_tools
	return possible_tools

/proc/check_tools(mob/user, list/tools, list/contents)
	if(!length(tools))
		return TRUE
	var/list/possible_tools = get_possible_tools(user, contents)
	var/list/tools_used = list()
	main_loop: // checks if all tools found are usable with the recipe
		for(var/A in tools)
			for(var/obj/item/I in possible_tools)
				if(A == I.tool_behaviour)
					tools_used += I
					continue main_loop
			return FALSE
	for(var/obj/item/T in tools_used)
		if(!T.tool_start_check(null, user, 0)) //Check if all our tools are valid for their use
			return FALSE
	return TRUE

/proc/get_possible_pathtools(mob/user, list/contents)
	var/list/other_possible_tools = list()
	for(var/obj/item/I in user.contents) // searchs the inventory of the mob
		if(isstorage(I))
			for(var/obj/item/SI in I.contents)
				other_possible_tools += SI.type	// filters type paths
		other_possible_tools += I.type

	other_possible_tools |= contents["other"] // this adds contents to the other_possible_tools
	return other_possible_tools

/proc/check_pathtools(mob/user, list/pathtools, list/contents)
	if(!length(pathtools)) //does not run if no tools are needed
		return TRUE
	var/list/other_possible_tools = get_possible_pathtools(user, contents)
	main_loop: // checks if all tools found are usable with the recipe
		for(var/A in pathtools)
			for(var/I in other_possible_tools)
				if(ispath(I,A))
					continue main_loop
			return FALSE
	return TRUE

/datum/personal_crafting/proc/construct_item(mob/user, datum/crafting_recipe/R)
	var/list/contents = get_surroundings(user)
	var/send_feedback = 1
	if(!check_contents(R.reqs, R.chem_catalysts, R.blacklist, contents))
		return ", не хватает компонентов."
	if(!check_tools(user, R.tools, contents))
		return ", не хватает инструмента."
	if(!check_pathtools(user, R.pathtools, contents))
		return ", не хватает инструмента."

	if(!do_after(user, R.time, user))
		return "."
	contents = get_surroundings(user)

	if(!check_contents(R.reqs, R.chem_catalysts, R.blacklist, contents))
		return ", не хватает компонентов."
	if(!check_tools(user, R.tools, contents))
		return ", не хватает инструмента."
	if(!check_pathtools(user, R.pathtools, contents))
		return ", не хватает инструмента."

	var/list/parts = requirements_deletion(R.reqs, R.blacklist, R.parts, user)
	if(!parts)
		return ", не хватает компонентов."

	var/result_list = R.result
	if(!islist(result_list))
		result_list = list(result_list)
	for(var/result in result_list)
		var/atom/movable/I = new result(get_turf(user.loc))
		I.add_fingerprint(user)
		user.investigate_log("[key_name_log(user)] crafted [I]", INVESTIGATE_CRAFTING)
		I.CheckParts(parts, R)
		if(isitem(I))
			user.put_in_hands(I)

		if(send_feedback)
			SSblackbox.record_feedback("tally", "object_crafted", 1, I.type)
	return 0

/proc/requirements_deletion(list/reqs, list/blacklist, list/parts, mob/user)
	var/list/surroundings = get_environment(user)
	var/list/parts_used = list()
	var/list/reagent_containers_for_deletion = list()
	var/list/item_stacks_for_deletion = list()
	for(var/atom/movable/thing in surroundings)
		if(thing.type in blacklist)
			surroundings -= thing

	for(var/thing in reqs)
		var/needed_amount = reqs[thing]
		if(ispath(thing, /datum/reagent))
			var/datum/reagent/part_reagent = locate(thing) in parts_used
			if(!part_reagent)
				part_reagent = new thing()
				parts_used += part_reagent

			for(var/obj/item/reagent_containers/container in surroundings)
				var/datum/reagent/contained_reagent = container.reagents.get_reagent(thing)
				if(!contained_reagent)
					continue

				var/extracted_amount = min(contained_reagent.volume, needed_amount)
				if(reagent_containers_for_deletion[container] == null)
					reagent_containers_for_deletion[container] = list()

				reagent_containers_for_deletion[container][contained_reagent] = extracted_amount

				part_reagent.volume += extracted_amount
				part_reagent.data += contained_reagent.data
				needed_amount -= extracted_amount
				if(needed_amount <= 0)
					break

			if(needed_amount > 0)
				stack_trace("While crafting requirements_deletion, some of [thing] went missing (still need [needed_amount])!")
				continue // ignore the error, and continue crafting for player's benefit

		else if(ispath(thing, /obj/item/stack))
			var/obj/item/stack/part_stack = locate(thing) in parts_used
			if(!part_stack)
				part_stack = new thing()
				part_stack.amount = 0
				parts_used += part_stack

			for(var/obj/item/stack/item_stack in (surroundings - item_stacks_for_deletion))
				if(!istype(item_stack, thing))
					continue

				var/extracted_amount = min(item_stack.amount, needed_amount)
				item_stacks_for_deletion[item_stack] = extracted_amount
				part_stack.amount += extracted_amount
				needed_amount -= extracted_amount
				if(needed_amount <= 0)
					break

			if(needed_amount > 0)
				stack_trace("While crafting requirements_deletion, some of [thing] went missing (still need [needed_amount])!")
				continue

		else
			for(var/i in 1 to needed_amount)
				var/atom/movable/part_atom = locate(thing) in (surroundings - parts_used)
				if(!part_atom)
					stack_trace("While crafting requirements_deletion, the [thing] went missing!")
					continue
				parts_used += part_atom

	for(var/obj/item/reagent_containers/container_to_clear as anything in reagent_containers_for_deletion)
		for(var/datum/reagent/reagent_to_delete as anything in reagent_containers_for_deletion[container_to_clear])
			var/amount_to_delete = reagent_containers_for_deletion[container_to_clear][reagent_to_delete]

			if(amount_to_delete < reagent_to_delete.volume)
				reagent_to_delete.volume -= amount_to_delete
			else
				container_to_clear.reagents.reagent_list -= reagent_to_delete
			container_to_clear.reagents.conditional_update(container_to_clear)
			container_to_clear.update_icon()

	for(var/obj/item/stack/stack_to_delete as anything in item_stacks_for_deletion)
		var/amount_to_delete = item_stacks_for_deletion[stack_to_delete]
		stack_to_delete.use(amount_to_delete)

	// Sort out the used parts into the ones we need to return (denoted by parts),
	// and the ones we need to delete (the rest of reqs)
	var/parts_returned = list()
	for(var/part_path in parts)
		for(var/i in 1 to parts[part_path])
			var/part = locate(part_path) in parts_used
			if(!part)
				stack_trace("Part [part_path] went missing")
			parts_returned += part
			parts_used -= part
	QDEL_LIST(parts_used)

	return parts_returned

/datum/personal_crafting/ui_state(mob/user)
	return GLOB.not_incapacitated_state

/datum/personal_crafting/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PersonalCrafting", "Крафт")
		ui.open()

/datum/personal_crafting/proc/close(mob/user)
	var/datum/tgui/ui = SStgui.get_open_ui(user, src, "main")
	if(ui)
		ui.close()

/datum/personal_crafting/ui_data(mob/user)
	var/list/data = list()
	var/list/subs = list()
	var/cur_subcategory = CAT_NONE
	var/list/category_data = list()

	if(islist(subcategories[viewing_category]))
		subs = subcategories[viewing_category]
		cur_subcategory = subs[viewing_subcategory]

	for(var/category in categories)
		category_data += list(list(
			"name" = category,
			"icon" = GLOB.crafting_category_icons[category],
		))

	data["busy"] = busy
	data["display_craftable_only"] = display_craftable_only
	data["categories"] = category_data
	data["viewing_category"] = viewing_category
	data["subcategories"] = subs
	data["viewing_subcategory"] = viewing_subcategory
	data["recipes"] = get_recipes_data(user, categories[viewing_category], cur_subcategory)
	return data

/datum/personal_crafting/proc/get_recipes_data(mob/user, category, subcategory)
	. = list()
	var/list/surroundings = get_surroundings(user)

	for(var/rec in GLOB.crafting_recipes)
		var/datum/crafting_recipe/recipe = rec

		if(!recipe.always_availible && !(recipe.type in user?.mind?.learned_recipes)) //User doesn't actually know how to make this.
			continue

		if((recipe.category != category) || (recipe.subcategory != subcategory))
			continue
		. += list(build_recipe_data(user, recipe, surroundings))

/datum/personal_crafting/ui_act(action, list/params)
	if(..())
		return

	. = TRUE

	switch(action)
		if("make")
			var/datum/crafting_recipe/TR = locateUID(params["make"])
			if(!istype(TR))
				return
			busy = TRUE
			SStgui.update_uis(src)
			var/fail_msg = construct_item(usr, TR)
			if(!fail_msg)
				to_chat(usr, span_notice("Создано: [get_crafting_ru_name(TR.get_result_path())]."))
				if(TR.alert_admins_on_craft)
					message_admins("[key_name_admin(usr)] has created a [TR.name] at [ADMIN_COORDJMP(usr)]")
			else
				to_chat(usr, span_warning("Не удалось создать[fail_msg]"))
			busy = FALSE
			SStgui.update_uis(src)

		if("set_category")
			var/category_index = params["category"]
			if(!isnum(category_index) || category_index < 1 || category_index > length(categories))
				return
			viewing_category = category_index
			viewing_subcategory = 1

		if("set_subcategory")
			if(!islist(subcategories[viewing_category]))
				return
			var/list/subs = subcategories[viewing_category]
			var/subcategory_index = params["subcategory"]
			if(!isnum(subcategory_index) || subcategory_index < 1 || subcategory_index > length(subs))
				return
			viewing_subcategory = subcategory_index

		if("toggle_recipes")
			display_craftable_only = !display_craftable_only

/datum/personal_crafting/proc/build_recipe_data(mob/user, datum/crafting_recipe/recipe, list/surroundings)
	var/atom/result_path = recipe.get_result_path()
	var/list/materials = list()
	var/list/tools = list()

	for(var/req_path in recipe.reqs)
		materials += list(get_crafting_entry(req_path, recipe.reqs[req_path]))
	for(var/catalyst_path in recipe.chem_catalysts)
		materials += list(get_crafting_entry(catalyst_path, recipe.chem_catalysts[catalyst_path]))
	for(var/tool_behaviour in recipe.tools)
		tools += list(get_crafting_entry(GLOB.crafting_tool_samples[tool_behaviour]))
	for(var/tool_path in recipe.pathtools)
		tools += list(get_crafting_entry(tool_path))

	var/list/missing = get_missing_requirements(user, recipe, surroundings)

	var/list/data = list()
	data["ref"] = recipe.UID()
	data["name"] = get_crafting_ru_name(result_path)
	data["desc"] = initial(result_path.desc)
	data["icon"] = initial(result_path.icon)
	data["icon_state"] = initial(result_path.icon_state)
	data["materials"] = materials
	data["tools"] = tools
	data["missing"] = missing
	data["can_craft"] = !length(missing)
	return data

/datum/personal_crafting/proc/get_missing_requirements(mob/user, datum/crafting_recipe/recipe, list/surroundings)
	. = list()
	var/list/available = surroundings["other"]

	for(var/req_path in recipe.reqs)
		var/missing_amount = recipe.reqs[req_path] - get_crafting_available_amount(req_path, recipe.blacklist, available)
		if(missing_amount > 0)
			. += "[get_crafting_ru_name(req_path)] x[missing_amount]"

	for(var/catalyst_path in recipe.chem_catalysts)
		var/missing_amount = recipe.chem_catalysts[catalyst_path] - (available[catalyst_path] || 0)
		if(missing_amount > 0)
			. += "[get_crafting_ru_name(catalyst_path)] x[missing_amount]"

	var/list/possible_tools = get_possible_tools(user, surroundings)
	for(var/tool_behaviour in recipe.tools)
		if(!crafting_has_tool_behaviour(possible_tools, tool_behaviour))
			. += get_crafting_ru_name(GLOB.crafting_tool_samples[tool_behaviour])

	var/list/possible_pathtools = get_possible_pathtools(user, surroundings)
	for(var/tool_path in recipe.pathtools)
		if(!crafting_has_pathtool(possible_pathtools, tool_path))
			. += get_crafting_ru_name(tool_path)

/proc/get_crafting_available_amount(req_path, list/blacklist, list/available)
	. = 0
	for(var/available_path in available)
		if(!ispath(available_path, req_path) || (available_path in blacklist))
			continue
		. += available[available_path]

/proc/crafting_has_tool_behaviour(list/possible_tools, tool_behaviour)
	for(var/obj/item/tool_item in possible_tools)
		if(tool_item.tool_behaviour == tool_behaviour)
			return TRUE
	return FALSE

/proc/crafting_has_pathtool(list/possible_pathtools, tool_path)
	for(var/possible_path in possible_pathtools)
		if(ispath(possible_path, tool_path))
			return TRUE
	return FALSE

/proc/get_crafting_entry(path, amount = 1)
	var/atom/icon_source = ispath(path, /datum/reagent) ? /obj/item/reagent_containers/cup/beaker : path
	return list(
		"name" = get_crafting_ru_name(path),
		"icon" = initial(icon_source.icon),
		"icon_state" = initial(icon_source.icon_state),
		"amount" = amount,
	)

/proc/get_crafting_ru_name(path)
	if(ispath(path, /datum/reagent))
		var/datum/reagent/reagent_path = path
		return initial(reagent_path.name)
	if(ispath(path, /mob/living/simple_animal)) //do not create simple animal, use name variable
		var/mob/living/simple_animal/animal_path = path
		return initial(animal_path.name)
	if(isnull(GLOB.crafting_ru_names[path]))
		GLOB.crafting_ru_names[path] = resolve_crafting_ru_name(path)
	return GLOB.crafting_ru_names[path]

/// Resolves the name from the shared cache, or from a temporary instance when the type was never created yet.
/// The instance is placed inside a disposable holder, so objects spawned by its Initialize() are deleted together with the holder.
/proc/resolve_crafting_ru_name(path)
	var/alist/cached_names = GLOB.cached_ru_names[path]
	if(length(cached_names) && cached_names[NOMINATIVE])
		return cached_names[NOMINATIVE]
	var/atom/holder = new /obj/effect/abstract()
	var/atom/sample = new path(holder)
	if(!isnull(sample))
		. = sample.declent_ru(NOMINATIVE)
	for(var/atom/movable/spawned in holder.contents.Copy())
		qdel(spawned)
	qdel(holder)
	if(isnull(.))
		var/atom/atom_path = path
		return initial(atom_path.name)

//Mind helpers

/datum/mind/proc/teach_crafting_recipe(R)
	if(!learned_recipes)
		learned_recipes = list()
	learned_recipes |= R
