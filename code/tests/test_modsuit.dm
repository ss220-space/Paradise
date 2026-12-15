/// Checks all pre-equipped MODsuit paths to see if they have something set wrong.
/datum/unit_test/modsuit_checks

/datum/unit_test/modsuit_checks/Run()
	var/list/paths = typesof(/obj/item/mod/control/pre_equipped)

	for(var/modpath in paths)
		var/obj/item/mod/control/pre_equipped/mod = new modpath()
		TEST_ASSERT(mod.theme, "[modpath] spawned without a theme.")
		var/list/modules = list()
		var/complexity_max = mod.complexity_max
		var/complexity = 0
		for(var/obj/item/mod/module/module as anything in mod.applied_modules + mod.theme.inbuilt_modules)
			module = new module()
			complexity += module.complexity
			TEST_ASSERT(complexity <= complexity_max, "[modpath] starting modules reach above max complexity.")
			TEST_ASSERT(module.has_required_parts(mod.mod_parts), "[modpath] initial module [module.type] is not supported by its parts.")
			for(var/obj/item/mod/module/module_to_check as anything in modules)
				TEST_ASSERT(!is_type_in_list(module, module_to_check.incompatible_modules), "[modpath] initial module [module.type] is incompatible with initial module [module_to_check.type]")
				TEST_ASSERT(!is_type_in_list(module_to_check, module.incompatible_modules), "[modpath] initial module [module.type] is incompatible with initial module [module_to_check.type]")
			modules += module

/// Checks that the ash accretion module gives every MODsuit part its mining armor back when it deactivates.
/datum/unit_test/modsuit_ash_accretion_restores_armor

/datum/unit_test/modsuit_ash_accretion_restores_armor/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/mod/control/pre_equipped/mining/mod = allocate(/obj/item/mod/control/pre_equipped/mining)
	var/obj/item/mod/module/ash_accretion/ash = locate() in mod.modules
	TEST_ASSERT_NOTNULL(ash, "The mining MODsuit has no ash accretion module")
	var/datum/armor/mining = get_armor_by_type(/datum/armor/mod_theme_mining)
	// One tile of ash, as the module's move handler adds it.
	for(var/obj/item/part as anything in mod.get_parts(TRUE))
		part.armor = part.armor.attachArmor(ash.armor_mod_1.armor)
		TEST_ASSERT_NOTEQUAL(part.armor, mining, "Ash armor did not change [part.type] armor")
	mod.wearer = wearer
	ash.traveled_tiles = 1
	ash.on_part_deactivation()
	mod.wearer = null
	for(var/obj/item/part as anything in mod.get_parts(TRUE))
		TEST_ASSERT_EQUAL(part.armor, mining, "[part.type] armor after ash accretion deactivates is [part.armor || "null"]")
