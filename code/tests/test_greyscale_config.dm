/// Makes sure items using GAGS have all the icon states needed to work
/datum/unit_test/greyscale_item_icon_states

/datum/unit_test/greyscale_item_icon_states/Run()
	for(var/obj/item/item_path as anything in subtypesof(/obj/item))
		var/held_icon_state = initial(item_path.item_state) || initial(item_path.icon_state)

		var/datum/greyscale_config/lefthand = SSgreyscale.configurations["[initial(item_path.greyscale_config_inhand_left)]"]
		if(lefthand && !lefthand.icon_states[held_icon_state])
			TEST_FAIL("[lefthand.debug_name()] is missing a sprite for the held lefthand for [item_path]. Expected icon state: '[held_icon_state]'")

		var/datum/greyscale_config/righthand = SSgreyscale.configurations["[initial(item_path.greyscale_config_inhand_right)]"]
		if(righthand && !righthand.icon_states[held_icon_state])
			TEST_FAIL("[righthand.debug_name()] is missing a sprite for the held righthand for [item_path]. Expected icon state: '[held_icon_state]'")

		var/datum/greyscale_config/belt = SSgreyscale.configurations["[initial(item_path.greyscale_config_belt)]"]
		var/belt_icon = initial(item_path.belt_icon) || initial(item_path.icon_state)
		if(belt && !belt.icon_states[belt_icon])
			TEST_FAIL("[belt.debug_name()] is missing a sprite for the belt overlay for [item_path]. Expected icon state: '[belt_icon]'")


/// Makes sure every cached GAGS icon still has its file in tmp/, which icon_metadata() reads from disk
/datum/unit_test/greyscale_cached_icon_files

/datum/unit_test/greyscale_cached_icon_files/Run()
	TEST_ASSERT(length(SSgreyscale.gags_cache), "the GAGS cache is empty; greyscale previews should have filled it during init")
	var/list/missing = list()
	for(var/uid in SSgreyscale.gags_cache)
		var/file_path = "[SSgreyscale.gags_cache[uid]]"
		if(!fexists(file_path))
			missing += file_path
	if(length(missing))
		TEST_FAIL("[length(missing)] of [length(SSgreyscale.gags_cache)] cached GAGS icons have no file on disk, e.g. [jointext(missing.Copy(1, min(length(missing), 5) + 1), ", ")]")
