/// `getFlatIcon()` and `icon_state_dir_count()` answer "does this state have directions" as BYOND's per-direction extraction does,
/// and no call with an /icon object adds a key to `GLOB.icon_states_cache` or `GLOB.icon_states_cache_lookup`.
/datum/unit_test/flat_icon_states_cache
	/// The nameless resource file the test adds to the icon states caches, removed in `Destroy()`
	var/rsc_icon

/datum/unit_test/flat_icon_states_cache/Destroy()
	if(!isnull(rsc_icon))
		GLOB.icon_states_cache -= rsc_icon
		GLOB.icon_states_cache_lookup -= rsc_icon
	return ..()

/datum/unit_test/flat_icon_states_cache/Run()
	// beach.dmi: "water" has 1 dir, "beach-corner" 4, "beach" 8. syndirat.dmi: "syndirat" has 4 dirs in a normal and a movement state of the same name, "syndirat_dead" 1.
	// view_portal.dmi: the "" state, which getFlatIcon() falls back to, has 1 dir and "arrow" 4.
	var/list/files = list('icons/turf/beach.dmi', 'icons/mob/syndirat.dmi', 'icons/misc/view_portal.dmi')
	for(var/file in files)
		icon_states_fast(file)
		check_dir_counts(file, "[file]")
	check_dir_counts(icon('icons/turf/beach.dmi'), "runtime-built icon of beach.dmi")
	TEST_ASSERT_EQUAL(icon_state_dir_count('icons/turf/beach.dmi', "water"), 1, "icon_state_dir_count() of beach.dmi 'water'")
	TEST_ASSERT_EQUAL(icon_state_dir_count('icons/turf/beach.dmi', "beach-corner"), 4, "icon_state_dir_count() of beach.dmi 'beach-corner'")
	TEST_ASSERT_EQUAL(icon_state_dir_count('icons/turf/beach.dmi', "beach"), 8, "icon_state_dir_count() of beach.dmi 'beach'")
	TEST_ASSERT_EQUAL(icon_state_dir_count('icons/mob/syndirat.dmi', "syndirat"), 4, "icon_state_dir_count() of syndirat.dmi 'syndirat'")

	check_flat_dir('icons/turf/beach.dmi', "water", FALSE)
	check_flat_dir('icons/turf/beach.dmi', "beach-corner", TRUE)
	check_flat_dir('icons/turf/beach.dmi', "beach", TRUE)
	check_flat_dir('icons/mob/syndirat.dmi', "syndirat", TRUE)
	check_flat_dir('icons/mob/syndirat.dmi', "syndirat_dead", FALSE)
	// items.dmi "bola" has a 1-dir normal state and a 4-dir movement state; BYOND's icon() reads both, so it counts as directional
	TEST_ASSERT(icon_state_dir_count('icons/obj/items.dmi', "bola") > 1, "icon_state_dir_count() of a 1-dir state whose movement state has 4 dirs")

	var/states_length = length(GLOB.icon_states_cache)
	var/lookup_length = length(GLOB.icon_states_cache_lookup)
	for(var/i in 1 to 3)
		getFlatIcon(image('icons/turf/beach.dmi', icon_state = "beach-corner", dir = NORTH))
		getFlatIcon(image('icons/mob/syndirat.dmi', icon_state = "syndirat", dir = WEST))
		getFlatIcon(image('icons/turf/beach.dmi', icon_state = "water", dir = EAST))
		var/icon/fresh_icon = icon('icons/turf/beach.dmi', "beach", NORTH)
		var/list/fresh_states = icon_states(fresh_icon)
		TEST_ASSERT_EQUAL(length(fresh_states), 1, "an /icon object extracted from one state")
		TEST_ASSERT(icon_exists(fresh_icon, fresh_states[1]), "icon_exists() lost the state of an /icon object")
		TEST_ASSERT(!icon_exists(fresh_icon, "no_such_state"), "icon_exists() found a missing state in an /icon object")
		TEST_ASSERT_EQUAL(jointext(icon_states_fast(fresh_icon), ","), jointext(fresh_states, ","), "icon_states_fast() of an /icon object")
		icon_state_dir_count(fresh_icon, fresh_states[1])
	TEST_ASSERT_EQUAL(length(GLOB.icon_states_cache), states_length, "getFlatIcon() or an /icon object added keys to GLOB.icon_states_cache")
	TEST_ASSERT_EQUAL(length(GLOB.icon_states_cache_lookup), lookup_length, "getFlatIcon() or an /icon object added keys to GLOB.icon_states_cache_lookup")

	// An atom's icon set to a changed runtime-built icon becomes a nameless resource file, which rustg can't read
	var/icon/changed_icon = icon('icons/turf/beach.dmi')
	changed_icon.Blend(rgb(1, 1, 1), ICON_ADD)
	var/image/holder = image(changed_icon)
	rsc_icon = holder.icon
	if(length("[rsc_icon]"))
		TEST_FAIL("A runtime-built icon got the resource name '[rsc_icon]', so the icon_states() path is not covered")
		return
	check_dir_counts(rsc_icon, "nameless resource of beach.dmi")
	// BYOND's extraction can't tell 4 directions from 8, so a nameless resource reports 4 for the 8-direction state
	TEST_ASSERT_EQUAL(icon_state_dir_count(rsc_icon, "beach"), 4, "icon_state_dir_count() of nameless resource state 'beach'")
	var/list/stored_dirs = GLOB.icon_states_cache_lookup[rsc_icon]
	TEST_ASSERT(islist(stored_dirs), "A nameless resource file got no states cache entry")
	for(var/state in stored_dirs)
		// -1 is icons.dm's ICON_STATE_DIRS_UNKNOWN, undefined outside that file
		TEST_ASSERT(stored_dirs[state] != -1, "The BYOND direction check of nameless resource state '[state]' was not stored, so it reruns on every call")

/// Checks that `icon_state_dir_count() > 1` matches BYOND's per-direction state extraction for every state of `file`.
/// A missing state is only checked for 0: `getFlatIcon()` never asks about one, and BYOND's extraction of a missing state isn't empty.
/datum/unit_test/flat_icon_states_cache/proc/check_dir_counts(file, label)
	var/list/states = icon_states(file)
	TEST_ASSERT(length(states), "[label] has no states")
	TEST_ASSERT_EQUAL(icon_state_dir_count(file, "no_such_state"), 0, "[label]: icon_state_dir_count() of a missing state")
	for(var/state in states)
		var/byond_directional = length(icon_states(icon(file, state, NORTH))) \
			|| length(icon_states(icon(file, state, EAST))) \
			|| length(icon_states(icon(file, state, WEST)))
		var/dir_count = icon_state_dir_count(file, state)
		if((dir_count > 1) != !!byond_directional)
			TEST_FAIL("[label], state '[state]': icon_state_dir_count() is [dir_count], but BYOND extraction says [byond_directional ? "directional" : "one direction"]")

/// Checks that `getFlatIcon()` of `state` facing NORTH draws the NORTH frame when the state is directional, and the SOUTH frame otherwise.
/datum/unit_test/flat_icon_states_cache/proc/check_flat_dir(file, state, directional)
	var/right_dir = directional ? NORTH : SOUTH
	var/wrong_dir = directional ? SOUTH : NORTH
	var/expected = icon2base64(icon(icon(file, state, right_dir), "", SOUTH, TRUE))
	if(expected == icon2base64(icon(icon(file, state, wrong_dir), "", SOUTH, TRUE)))
		TEST_FAIL("[file] '[state]': the NORTH and SOUTH frames match, so this case can't tell them apart")
		return
	var/flat = icon2base64(getFlatIcon(image(file, icon_state = state, dir = NORTH)))
	TEST_ASSERT(flat == expected, "getFlatIcon() of [file] '[state]' facing NORTH drew the [dir2text(wrong_dir)] frame or nothing")
