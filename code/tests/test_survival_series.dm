/// Achievement data stand-in that never queries the database.
/datum/achievement_data/survival_series_test
	initialized = TRUE

/datum/achievement_data/survival_series_test/InitializeData()
	return

/// Temporary Centcom area used by the survival series round-end test.
/area/centcom/survival_series_test

/// Lightweight persistent client for survival series tests that is not registered in the global lists.
/datum/persistent_client/survival_series_test/New(ckey, client)
	achievements = new /datum/achievement_data/survival_series_test("unit_test_survival_series")

/datum/persistent_client/survival_series_test/Destroy(force)
	QDEL_NULL(achievements)
	return QDEL_HINT_QUEUE

/// Checks the skill and loadout points granted by the survival series at the level boundaries.
/datum/unit_test/survival_series_points/Run()
	TEST_ASSERT_EQUAL(get_survival_skill_points(0), 0, "Zero series must give no skill points")
	TEST_ASSERT_EQUAL(get_survival_skill_points(4), 0, "Four series must give no skill points")
	TEST_ASSERT_EQUAL(get_survival_skill_points(5), 1, "Five series must give one skill point")
	TEST_ASSERT_EQUAL(get_survival_skill_points(9), 1, "Nine series must give one skill point")
	TEST_ASSERT_EQUAL(get_survival_skill_points(10), 2, "Ten series must give two skill points")
	TEST_ASSERT_EQUAL(get_survival_skill_points(50), 10, "Fifty series must give ten skill points")

	TEST_ASSERT_EQUAL(get_survival_loadout_points(0), 0, "Zero series must give no loadout points")
	TEST_ASSERT_EQUAL(get_survival_loadout_points(9), 0, "Nine series must give no loadout points")
	TEST_ASSERT_EQUAL(get_survival_loadout_points(10), 1, "Ten series must give one loadout point")
	TEST_ASSERT_EQUAL(get_survival_loadout_points(19), 1, "Nineteen series must give one loadout point")
	TEST_ASSERT_EQUAL(get_survival_loadout_points(20), 2, "Twenty series must give two loadout points")
	TEST_ASSERT_EQUAL(get_survival_loadout_points(50), 5, "Fifty series must give five loadout points")

/// Checks that the survival series score saves the absolute value, including a reset to zero.
/datum/unit_test/survival_series_changed_rows/Run()
	var/datum/award/score/survival_series/award = new
	var/datum/achievement_data/survival_series_test/holder = new("unit_test_survival_series")

	holder.original_cached_data[award.type] = 0
	holder.data[award.type] = 5
	var/list/row = award.get_changed_rows(holder)
	TEST_ASSERT_NOTNULL(row, "An increased series must produce a row")
	TEST_ASSERT_EQUAL(row["value"], 5, "The row must store the absolute series value")
	TEST_ASSERT_EQUAL(row["ckey"], "unit_test_survival_series", "The row must store the owner ckey")
	TEST_ASSERT_EQUAL(row["achievement_key"], SURVIVAL_SERIES_SCORE, "The row must store the survival series key")

	holder.original_cached_data[award.type] = 5
	holder.data[award.type] = 0
	row = award.get_changed_rows(holder)
	TEST_ASSERT_NOTNULL(row, "A reset series must produce a row")
	TEST_ASSERT_EQUAL(row["value"], 0, "The reset row must store zero")

	holder.original_cached_data[award.type] = 0
	holder.data[award.type] = 0
	TEST_ASSERT_NULL(award.get_changed_rows(holder), "An unchanged series must not produce a row")

	qdel(holder)
	qdel(award)

/// Checks antagonist and high security level protection of the survival series.
/datum/unit_test/survival_series_protection/Run()
	var/datum/mind/mind = new /datum/mind("unit_test_survival_series")
	var/original_gamma_or_delta = SSsecurity_level.gamma_or_delta_declared
	SSsecurity_level.gamma_or_delta_declared = FALSE
	var/regular_antagonist = is_survival_series_antagonist(mind)
	var/regular_protected = is_survival_series_protected(mind)
	SSsecurity_level.gamma_or_delta_declared = original_gamma_or_delta

	TEST_ASSERT(!regular_antagonist, "A regular mind must not be an antagonist")
	TEST_ASSERT(!regular_protected, "A regular mind must not be protected at low security")

	mind.special_role = SPECIAL_ROLE_TRAITOR
	TEST_ASSERT(is_survival_series_antagonist(mind), "A traitor mind must be an antagonist")
	TEST_ASSERT(is_survival_series_protected(mind), "A traitor mind must be protected")
	mind.special_role = null

	var/datum/antagonist/antag = new
	LAZYADD(mind.antag_datums, antag)
	TEST_ASSERT(is_survival_series_antagonist(mind), "A mind with an antagonist datum must be an antagonist")
	TEST_ASSERT(is_survival_series_protected(mind), "A mind with an antagonist datum must be protected")
	LAZYREMOVE(mind.antag_datums, antag)
	qdel(antag)
	TEST_ASSERT(!is_survival_series_antagonist(mind), "Removing the antagonist datum must clear the antagonist status")

	SSsecurity_level.gamma_or_delta_declared = TRUE
	var/protected_after_gamma = is_survival_series_protected(mind)
	SSsecurity_level.gamma_or_delta_declared = original_gamma_or_delta
	TEST_ASSERT(protected_after_gamma, "A regular mind must be protected after gamma or delta")

	qdel(mind)

/// Checks that the survival series reset respects protection and defers writes before loading.
/datum/unit_test/survival_series_reset/Run()
	var/datum/persistent_client/survival_series_test/persistent_client = new
	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 5

	var/mob/living/carbon/human/owner = allocate(/mob/living/carbon/human)
	owner.persistent_client = persistent_client
	persistent_client.mob = owner
	var/datum/mind/mind = new /datum/mind("unit_test_survival_series")
	mind.current = owner

	var/original_gamma_or_delta = SSsecurity_level.gamma_or_delta_declared
	SSsecurity_level.gamma_or_delta_declared = FALSE

	var/series = get_survival_series(persistent_client)
	var/series_for_mind = get_survival_series_for_mind(mind)

	reset_survival_series(mind)
	var/series_after_reset = get_survival_series(persistent_client)

	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 7
	mind.special_role = SPECIAL_ROLE_TRAITOR
	reset_survival_series(mind)
	var/series_after_antag_reset = get_survival_series(persistent_client)
	mind.special_role = null

	SSsecurity_level.gamma_or_delta_declared = TRUE
	reset_survival_series(mind)
	var/series_after_gamma_reset = get_survival_series(persistent_client)
	SSsecurity_level.gamma_or_delta_declared = original_gamma_or_delta

	persistent_client.achievements.data -= SURVIVAL_SERIES_AWARD
	set_survival_series(persistent_client, 3)
	var/series_without_data = persistent_client.achievements.data[SURVIVAL_SERIES_AWARD]
	var/written_series = get_survival_series(persistent_client)

	owner.persistent_client = null
	persistent_client.mob = null
	mind.current = null
	qdel(mind)
	qdel(persistent_client)

	TEST_ASSERT_EQUAL(series, 5, "The survival series must come from the achievements")
	TEST_ASSERT_EQUAL(series_for_mind, 5, "The mind's series must come from its persistent client")
	TEST_ASSERT_EQUAL(series_after_reset, 0, "An unprotected series must reset")
	TEST_ASSERT_EQUAL(series_after_antag_reset, 7, "An antagonist's series must not reset")
	TEST_ASSERT_EQUAL(series_after_gamma_reset, 7, "A series must not reset after gamma or delta")
	TEST_ASSERT_NULL(series_without_data, "The series must stay pending until achievement data loads")
	TEST_ASSERT_EQUAL(written_series, 3, "The pending series must be read back")

/// Checks that writes made before award loading are deferred, survive missing awards and still save.
/datum/unit_test/survival_series_preload_write/Run()
	var/datum/persistent_client/survival_series_test/persistent_client = new
	var/datum/achievement_data/survival_series_test/achievements = persistent_client.achievements

	var/datum/award/score/survival_series/original_award = SSachievements.awards[SURVIVAL_SERIES_AWARD]
	SSachievements.awards -= SURVIVAL_SERIES_AWARD

	// A write without an award must stay pending and must not create data or a row.
	set_survival_series(persistent_client, 3)
	var/pending_series = get_survival_series(persistent_client)
	var/written_before_load = achievements.data[SURVIVAL_SERIES_AWARD]
	var/list/rows_without_award = achievements.get_changed_data()
	var/pending_without_award = achievements.pending_values ? achievements.pending_values[SURVIVAL_SERIES_AWARD] : null
	var/data_without_award = achievements.data[SURVIVAL_SERIES_AWARD]

	// Saving once the award exists applies the pending write and clears it.
	var/datum/award/score/survival_series/test_award = new
	SSachievements.awards[SURVIVAL_SERIES_AWARD] = test_award
	var/list/changed_rows = achievements.get_changed_data()
	var/applied_series = achievements.data[SURVIVAL_SERIES_AWARD]
	var/pending_after_apply = achievements.pending_values

	// A direct rewrite after loading replaces the stored value and is not overridden by pending data.
	achievements.data[SURVIVAL_SERIES_AWARD] = 5
	set_survival_series(persistent_client, 4)
	var/overwritten_series = achievements.data[SURVIVAL_SERIES_AWARD]
	var/overwritten_read = get_survival_series(persistent_client)
	var/overwritten_pending = achievements.pending_values

	// Resetting to zero before loading must still save a zero row.
	var/datum/persistent_client/survival_series_test/zero_client = new
	var/datum/achievement_data/survival_series_test/zero_achievements = zero_client.achievements
	set_survival_series(zero_client, 0)
	var/list/zero_rows = zero_achievements.get_changed_data()
	var/zero_data = zero_achievements.data[SURVIVAL_SERIES_AWARD]
	var/zero_pending = zero_achievements.pending_values

	// An increment on unloaded data must not create data or pending values.
	var/datum/persistent_client/survival_series_test/unloaded_client = new
	var/datum/achievement_data/survival_series_test/unloaded_achievements = unloaded_client.achievements
	increase_survival_series(unloaded_client, null)
	var/unloaded_data = unloaded_achievements.data[SURVIVAL_SERIES_AWARD]
	var/unloaded_pending = unloaded_achievements.pending_values
	var/unloaded_series = get_survival_series(unloaded_client)

	if(original_award)
		SSachievements.awards[SURVIVAL_SERIES_AWARD] = original_award
	else
		SSachievements.awards -= SURVIVAL_SERIES_AWARD
	qdel(test_award)

	persistent_client.achievements = null
	qdel(achievements)
	qdel(persistent_client)
	zero_client.achievements = null
	qdel(zero_achievements)
	qdel(zero_client)
	unloaded_client.achievements = null
	qdel(unloaded_achievements)
	qdel(unloaded_client)

	TEST_ASSERT_EQUAL(pending_series, 3, "The preload series must be readable")
	TEST_ASSERT_NULL(written_before_load, "A preload series must stay pending until loading finishes")
	TEST_ASSERT_EQUAL(length(rows_without_award), 0, "A preload write without an award must not produce a row")
	TEST_ASSERT_EQUAL(pending_without_award, 3, "A pending write without an award must be kept")
	TEST_ASSERT_NULL(data_without_award, "A pending write without an award must not create data")
	TEST_ASSERT_EQUAL(length(changed_rows), 1, "A preload write must produce one row once the award exists")
	TEST_ASSERT_EQUAL(changed_rows[1]["value"], 3, "The preload row must store the series value")
	TEST_ASSERT_EQUAL(changed_rows[1]["ckey"], "unit_test_survival_series", "The preload row must store the owner ckey")
	TEST_ASSERT_EQUAL(changed_rows[1]["achievement_key"], SURVIVAL_SERIES_SCORE, "The preload row must store the survival series key")
	TEST_ASSERT_EQUAL(applied_series, 3, "Pending values must be applied to the loaded data")
	TEST_ASSERT_NULL(pending_after_apply, "Pending values must be cleared after saving")
	TEST_ASSERT_EQUAL(overwritten_series, 4, "A write after loading must overwrite the stored value")
	TEST_ASSERT_EQUAL(overwritten_read, 4, "A write after loading must be read back")
	TEST_ASSERT_NULL(overwritten_pending, "A write after loading must not leave pending values")
	TEST_ASSERT_EQUAL(length(zero_rows), 1, "A preload reset to zero must produce one row")
	TEST_ASSERT_EQUAL(zero_rows[1]["value"], 0, "The preload reset row must store zero")
	TEST_ASSERT_EQUAL(zero_data, 0, "A preload reset to zero must be applied to the data")
	TEST_ASSERT_NULL(zero_pending, "A preload reset to zero must clear pending values")
	TEST_ASSERT_NULL(unloaded_data, "An unloaded series increment must not create achievement data")
	TEST_ASSERT_NULL(unloaded_pending, "An unloaded series increment must not create pending values")
	TEST_ASSERT_EQUAL(unloaded_series, 0, "An unloaded series must read as zero")

/// Checks that the mob death signal resets the survival series unless the mind is protected.
/datum/unit_test/survival_series_death/Run()
	var/datum/persistent_client/survival_series_test/persistent_client = new
	var/mob/living/carbon/human/owner = allocate(/mob/living/carbon/human)
	owner.persistent_client = persistent_client
	persistent_client.mob = owner
	var/datum/mind/mind = new /datum/mind("unit_test_survival_series_death")
	mind.current = owner

	var/original_gamma_or_delta = SSsecurity_level.gamma_or_delta_declared
	SSsecurity_level.gamma_or_delta_declared = FALSE
	mind.register_survival_series_signals_for_user(owner)

	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 5
	SEND_SIGNAL(owner, COMSIG_MOB_DEATH, FALSE)
	var/series_after_death = persistent_client.achievements.data[SURVIVAL_SERIES_AWARD]

	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 5
	mind.special_role = SPECIAL_ROLE_TRAITOR
	SEND_SIGNAL(owner, COMSIG_MOB_DEATH, FALSE)
	var/series_after_antag_death = persistent_client.achievements.data[SURVIVAL_SERIES_AWARD]
	mind.special_role = null

	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 5
	SSsecurity_level.gamma_or_delta_declared = TRUE
	SEND_SIGNAL(owner, COMSIG_MOB_DEATH, FALSE)
	var/series_after_gamma_death = persistent_client.achievements.data[SURVIVAL_SERIES_AWARD]
	SSsecurity_level.gamma_or_delta_declared = FALSE

	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 5
	SEND_SIGNAL(owner, COMSIG_MOB_DEATH, FALSE)
	var/series_after_second_death = persistent_client.achievements.data[SURVIVAL_SERIES_AWARD]

	SSsecurity_level.gamma_or_delta_declared = original_gamma_or_delta
	mind.unregister_survival_series_signals(owner)
	owner.persistent_client = null
	persistent_client.mob = null
	mind.current = null
	qdel(mind)
	qdel(persistent_client)

	TEST_ASSERT_EQUAL(series_after_death, 0, "An unprotected series must reset on death")
	TEST_ASSERT_EQUAL(series_after_antag_death, 5, "An antagonist's series must not reset on death")
	TEST_ASSERT_EQUAL(series_after_gamma_death, 5, "A series must not reset on death after gamma or delta")
	TEST_ASSERT_EQUAL(series_after_second_death, 0, "The death handler must keep resetting the series")

/// Checks the end-of-round survival series increment, ckey deduplication and eligibility filters.
/datum/unit_test/room_test/survival_series_round_end/Run()
	var/turf/centcom_turf = run_loc_floor_bottom_left
	var/turf/normal_turf = get_step(centcom_turf, EAST)
	var/datum/space_level/zlevel = GLOB.space_manager.get_zlev(centcom_turf.z)
	var/list/saved_flags = zlevel.flags.Copy()
	var/area/original_area = centcom_turf.loc
	var/area/centcom/survival_series_test/test_area = new

	var/datum/game_mode/original_mode = SSticker.mode
	var/datum/game_mode/test_mode = new /datum/game_mode
	SSticker.mode = test_mode
	var/datum/station_goal/goal = new
	goal.completed = TRUE
	test_mode.station_goals += goal

	var/list/datum/mind/saved_minds = SSticker.minds.Copy()

	var/datum/persistent_client/survival_series_test/duplicate_client = new
	duplicate_client.achievements.data[SURVIVAL_SERIES_AWARD] = 0
	var/mob/living/carbon/human/duplicate_one = allocate(/mob/living/carbon/human, centcom_turf)
	duplicate_one.persistent_client = duplicate_client
	duplicate_client.mob = duplicate_one
	var/datum/mind/duplicate_one_mind = new /datum/mind("unit_test_survival_series_dup")
	duplicate_one_mind.current = duplicate_one

	var/mob/living/carbon/human/duplicate_two = allocate(/mob/living/carbon/human, centcom_turf)
	duplicate_two.persistent_client = duplicate_client
	var/datum/mind/duplicate_two_mind = new /datum/mind("unit_test_survival_series_dup")
	duplicate_two_mind.current = duplicate_two

	var/datum/persistent_client/survival_series_test/antag_client = new
	antag_client.achievements.data[SURVIVAL_SERIES_AWARD] = 0
	var/mob/living/carbon/human/antag_owner = allocate(/mob/living/carbon/human, centcom_turf)
	antag_owner.persistent_client = antag_client
	antag_client.mob = antag_owner
	var/datum/mind/antag_mind = new /datum/mind("unit_test_survival_series_antag")
	antag_mind.current = antag_owner
	antag_mind.special_role = SPECIAL_ROLE_TRAITOR

	var/datum/persistent_client/survival_series_test/normal_client = new
	normal_client.achievements.data[SURVIVAL_SERIES_AWARD] = 0
	var/mob/living/carbon/human/normal_owner = allocate(/mob/living/carbon/human, normal_turf)
	normal_owner.persistent_client = normal_client
	normal_client.mob = normal_owner
	var/datum/mind/normal_mind = new /datum/mind("unit_test_survival_series_normal")
	normal_mind.current = normal_owner

	SSticker.minds += list(duplicate_one_mind, duplicate_two_mind, antag_mind, normal_mind)
	zlevel.flags |= ADMIN_LEVEL
	centcom_turf.change_area(original_area, test_area)

	process_survival_series_round_end()

	var/duplicate_series = duplicate_client.achievements.data[SURVIVAL_SERIES_AWARD]
	var/antag_series = antag_client.achievements.data[SURVIVAL_SERIES_AWARD]
	var/normal_series = normal_client.achievements.data[SURVIVAL_SERIES_AWARD]

	centcom_turf.change_area(test_area, original_area)
	qdel(test_area)
	zlevel.flags = saved_flags

	qdel(goal)
	SSticker.mode = original_mode
	qdel(test_mode)
	SSticker.minds = saved_minds

	duplicate_one.persistent_client = null
	duplicate_two.persistent_client = null
	duplicate_client.mob = null
	antag_owner.persistent_client = null
	antag_client.mob = null
	normal_owner.persistent_client = null
	normal_client.mob = null
	duplicate_one_mind.current = null
	duplicate_two_mind.current = null
	antag_mind.current = null
	normal_mind.current = null
	qdel(duplicate_one_mind)
	qdel(duplicate_two_mind)
	qdel(antag_mind)
	qdel(normal_mind)
	qdel(duplicate_client)
	qdel(antag_client)
	qdel(normal_client)

	TEST_ASSERT_EQUAL(duplicate_series, 1, "The survival series must increase once per ckey on Centcom")
	TEST_ASSERT_EQUAL(antag_series, 0, "An antagonist must not get a survival series increase")
	TEST_ASSERT_EQUAL(normal_series, 0, "A crew member outside Centcom must not get a survival series increase")

/// Checks that refreshing survival series skill points only applies the delta and keeps spent points.
/datum/unit_test/survival_series_skill_refresh/Run()
	var/datum/persistent_client/survival_series_test/persistent_client = new
	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 10
	var/mob/living/carbon/human/owner = allocate(/mob/living/carbon/human)
	owner.persistent_client = persistent_client
	persistent_client.mob = owner
	var/datum/mind/mind = new /datum/mind("unit_test_survival_series_skill_refresh")
	mind.current = owner
	owner.mind = mind

	// Skills are not initialized yet, so refresh must leave the mind untouched.
	mind.free_skill_points = 7
	mind.actual_free_skill_points = 3
	mind.refresh_survival_skill_points()
	var/uninitialized_free = mind.free_skill_points
	var/uninitialized_actual = mind.actual_free_skill_points

	// A series of ten grants two points when applied points start at zero.
	mind.applied_survival_skill_points = 0
	mind.free_skill_points = 0
	mind.actual_free_skill_points = ACTUAL_FREE_SKILL_POINTS_NOT_SET
	mind.refresh_survival_skill_points()
	var/initial_free = mind.free_skill_points
	var/initial_applied = mind.applied_survival_skill_points
	var/initial_actual = mind.actual_free_skill_points

	// An opened upgrade window keeps its remaining points and receives only the delta (3 - 1 = 2).
	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 15
	mind.applied_survival_skill_points = 1
	mind.free_skill_points = 0
	mind.actual_free_skill_points = 3
	mind.refresh_survival_skill_points()
	var/opened_free = mind.free_skill_points
	var/opened_actual = mind.actual_free_skill_points
	var/opened_applied = mind.applied_survival_skill_points

	// Resetting the series subtracts the delta and clamps points at zero.
	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 0
	mind.applied_survival_skill_points = 2
	mind.free_skill_points = 1
	mind.actual_free_skill_points = 1
	mind.refresh_survival_skill_points()
	var/reset_free = mind.free_skill_points
	var/reset_actual = mind.actual_free_skill_points
	var/reset_applied = mind.applied_survival_skill_points

	// Achievement data refreshes its registered owner's mind.
	var/persistent_ckey = persistent_client.achievements.owner_ckey
	var/datum/persistent_client/original_persistent_client = GLOB.persistent_clients_by_ckey[persistent_ckey]
	GLOB.persistent_clients_by_ckey[persistent_ckey] = persistent_client
	persistent_client.achievements.data[SURVIVAL_SERIES_AWARD] = 10
	mind.applied_survival_skill_points = 0
	mind.free_skill_points = 0
	mind.actual_free_skill_points = ACTUAL_FREE_SKILL_POINTS_NOT_SET
	persistent_client.achievements.refresh_owner_survival_skill_points()
	var/owner_refresh_free = mind.free_skill_points
	if(original_persistent_client)
		GLOB.persistent_clients_by_ckey[persistent_ckey] = original_persistent_client
	else
		GLOB.persistent_clients_by_ckey -= persistent_ckey

	owner.persistent_client = null
	persistent_client.mob = null
	owner.mind = null
	mind.current = null
	qdel(mind)
	qdel(persistent_client)

	TEST_ASSERT_EQUAL(uninitialized_free, 7, "An uninitialized mind must keep its free skill points")
	TEST_ASSERT_EQUAL(uninitialized_actual, 3, "An uninitialized mind must keep its actual free skill points")
	TEST_ASSERT_EQUAL(initial_free, 2, "A series of ten must add two free skill points")
	TEST_ASSERT_EQUAL(initial_applied, 2, "Applied survival skill points must track the granted points")
	TEST_ASSERT_EQUAL(initial_actual, ACTUAL_FREE_SKILL_POINTS_NOT_SET, "An unopened window must stay unset")
	TEST_ASSERT_EQUAL(opened_free, 2, "A delta refresh must add the new points to free skill points")
	TEST_ASSERT_EQUAL(opened_actual, 5, "A delta refresh must add the new points to remaining window points")
	TEST_ASSERT_EQUAL(opened_applied, 3, "Applied survival skill points must update to the new total")
	TEST_ASSERT_EQUAL(reset_free, 0, "A series reset must subtract points and not go below zero")
	TEST_ASSERT_EQUAL(reset_actual, 0, "A series reset must clamp remaining window points at zero")
	TEST_ASSERT_EQUAL(reset_applied, 0, "Applied survival skill points must reset to zero")
	TEST_ASSERT_EQUAL(owner_refresh_free, 2, "Achievement data load must refresh the owner's skill points")
