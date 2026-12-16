#define TRACK_TEST_NAME "track list test dummy"
// Sorts before the humans' name, so the list order shows that humans still come first.
#define TRACK_TEST_ANIMAL_NAME "a track list test crab"

/// Checks that the AI's track list yields when the tick runs over, and that two builds running at once each return their own list with one name per mob.
/datum/unit_test/room_test/ai_track_list_yields
	/// The track lists under test
	var/datum/trackable/track
	/// What each collect_mobs() call returned, in the order they returned
	var/list/results = list()

/datum/unit_test/room_test/ai_track_list_yields/Destroy()
	QDEL_NULL(track)
	results = null
	return ..()

/// Runs one track list build and keeps what it returns.
/datum/unit_test/room_test/ai_track_list_yields/proc/collect()
	results += list(track.collect_mobs())

/// Starts a track list build with the tick marked as over, so its first tick check yields.
/datum/unit_test/room_test/ai_track_list_yields/proc/start_collect_over_tick()
	var/old_ticklimit = Master.current_ticklimit
	Master.current_ticklimit = 0
	INVOKE_ASYNC(src, PROC_REF(collect))
	Master.current_ticklimit = old_ticklimit

/datum/unit_test/room_test/ai_track_list_yields/Run()
	var/obj/machinery/camera/camera = allocate(/obj/machinery/camera)
	// A camera on a station level has a small chance to start switched off.
	if(!camera.can_use())
		camera.toggle_cam(null, FALSE)
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/deleted = allocate(/mob/living/carbon/human)
	for(var/mob/living/carbon/human/dummy as anything in list(first, second, deleted))
		// Human Life() resets the name from real_name.
		dummy.real_name = TRACK_TEST_NAME
		dummy.name = TRACK_TEST_NAME
	var/mob/living/simple_animal/crab/crab = allocate(/mob/living/simple_animal/crab)
	crab.wander = FALSE
	crab.name = TRACK_TEST_ANIMAL_NAME
	track = new

	start_collect_over_tick()
	TEST_ASSERT_EQUAL(length(results), 0, "The track list was built in one go with the tick over its limit")
	start_collect_over_tick()
	qdel(deleted)
	var/deadline = world.time + 30 SECONDS
	UNTIL(length(results) == 2 || world.time > deadline)
	TEST_ASSERT_EQUAL(length(results), 2, "The track list builds did not finish within 30 seconds")
	TEST_ASSERT(results[1] != results[2], "Two track list builds returned the same list")

	for(var/build in 1 to 2)
		var/list/result = results[build]
		var/list/test_names = list()
		var/list/test_mobs = list()
		for(var/name in result)
			if(findtext(name, TRACK_TEST_NAME) == 1)
				test_names += name
				test_mobs += result[name]
		TEST_ASSERT_EQUAL(length(test_names), 2, "Build [build] holds [length(test_names)] names for the 2 test mobs left: [jointext(test_names, ", ")]")
		TEST_ASSERT(TRACK_TEST_NAME in test_names, "Build [build] tracks no test mob under the plain name")
		TEST_ASSERT("[TRACK_TEST_NAME] (2)" in test_names, "Build [build] tracks no test mob under the numbered name")
		TEST_ASSERT((first in test_mobs) && (second in test_mobs), "A test mob is missing from build [build]")
		TEST_ASSERT(!(deleted in test_mobs), "The mob deleted during the builds is in build [build]")
		TEST_ASSERT_EQUAL(result[TRACK_TEST_ANIMAL_NAME], crab, "Build [build] does not track the test crab under its name")
		var/human_index = result.Find(TRACK_TEST_NAME)
		var/animal_index = result.Find(TRACK_TEST_ANIMAL_NAME)
		TEST_ASSERT(human_index && animal_index, "Build [build] did not return the tracked test mobs")
		TEST_ASSERT(human_index < animal_index, "Build [build] put the test crab before the humans")

#undef TRACK_TEST_NAME
#undef TRACK_TEST_ANIMAL_NAME
