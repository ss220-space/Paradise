/// Achievement data stand-in that never queries the database.
/datum/achievement_data/survival_series_test
	initialized = TRUE

/datum/achievement_data/survival_series_test/InitializeData()
	return

/datum/achievement_data/survival_series_test/ensure_award_loaded(award_type)
	return !isnull(data[award_type])

/// Achievement data stand-in that simulates an award loading on demand.
/datum/achievement_data/survival_series_lazy_test
	/// Value loaded into the data when the award is requested.
	var/loaded_value = 0

/datum/achievement_data/survival_series_lazy_test/ensure_award_loaded(award_type)
	if(!isnull(data[award_type]))
		return TRUE
	data[award_type] = loaded_value
	return TRUE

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

/// Checks that the survival series reset respects protection and that it is not written before data loads.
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
	TEST_ASSERT(isnull(series_without_data), "The series must not be written before achievement data loads")

/// Checks that the survival series loads achievement data on demand before reading and writing.
/datum/unit_test/survival_series_lazy_load/Run()
	var/datum/persistent_client/survival_series_test/persistent_client = new
	qdel(persistent_client.achievements)
	persistent_client.achievements = new /datum/achievement_data/survival_series_lazy_test("unit_test_survival_series_lazy")
	var/datum/achievement_data/survival_series_lazy_test/achievements = persistent_client.achievements

	achievements.loaded_value = 0
	set_survival_series(persistent_client, 3)
	var/written_after_load = achievements.data[SURVIVAL_SERIES_AWARD]

	achievements.data -= SURVIVAL_SERIES_AWARD
	achievements.loaded_value = 6
	var/loaded = get_survival_series(persistent_client)

	persistent_client.achievements = null
	qdel(achievements)
	qdel(persistent_client)

	TEST_ASSERT_EQUAL(written_after_load, 3, "The series must be written after the award loads on demand")
	TEST_ASSERT_EQUAL(loaded, 6, "The series must return the value loaded on demand")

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
