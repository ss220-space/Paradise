/// Checks who `get_broadcast_receivers()` returns for a common frequency message, and that each receiver is listed once.
/datum/unit_test/room_test/radio_broadcast_receivers

/datum/unit_test/room_test/radio_broadcast_receivers/Run()
	var/turf/near_turf = run_loc_floor_bottom_left
	var/turf/intercept_turf = run_loc_floor_top_right
	var/turf/far_turf
	var/far_distance = 0
	for(var/turf/candidate as anything in available_turfs)
		var/distance = min(get_dist(candidate, near_turf), get_dist(candidate, intercept_turf))
		if(distance > far_distance)
			far_turf = candidate
			far_distance = distance
	var/obj/item/radio/common_radio = allocate(/obj/item/radio, near_turf)
	TEST_ASSERT(far_distance > common_radio.canhear_range, "the test room has no turf out of radio range of both corners")
	TEST_ASSERT(get_dist(near_turf, intercept_turf) > common_radio.canhear_range, "the test room corners are in radio range of each other")

	// A second common radio by the same listener: it is heard through both, and must still be listed once.
	allocate(/obj/item/radio, near_turf)
	var/mob/living/carbon/human/near_listener = allocate(/mob/living/carbon/human, near_turf)

	// A radio on an antag frequency with a syndicate key intercepts the common frequency.
	var/obj/item/radio/intercept_radio = allocate(/obj/item/radio, intercept_turf)
	intercept_radio.syndiekey = allocate(/obj/item/encryptionkey/syndicate/nukeops, intercept_turf)
	intercept_radio.set_frequency(SYND_FREQ)
	var/mob/living/carbon/human/intercept_listener = allocate(/mob/living/carbon/human, intercept_turf)

	var/mob/living/carbon/human/far_listener = allocate(/mob/living/carbon/human, far_turf)
	var/mob/living/carbon/human/permanent_listener = allocate(/mob/living/carbon/human, far_turf)

	var/datum/tcomms_message/message = new
	message.freq = PUB_FREQ
	message.connection = SSradio.return_frequency(PUB_FREQ)
	message.zlevels = list(near_turf.z)

	// The near listener is also a permanent listener, so it is found twice and must be listed once.
	var/list/added_listeners = list(near_listener, permanent_listener) - GLOB.permanent_radio_listeners
	GLOB.permanent_radio_listeners += added_listeners
	var/list/receivers
	try
		receivers = get_broadcast_receivers(message)
	catch(var/exception/caught)
		TEST_FAIL("get_broadcast_receivers() raised: [caught]")
	GLOB.permanent_radio_listeners -= added_listeners
	qdel(message)

	TEST_ASSERT_NOTNULL(receivers, "get_broadcast_receivers() returned nothing")
	TEST_ASSERT_EQUAL(length(receivers), length(unique_list(receivers)), "a receiver is listed more than once")
	TEST_ASSERT(near_listener in receivers, "the listener next to the common radios is not a receiver")
	TEST_ASSERT(intercept_listener in receivers, "the listener next to the intercepting radio is not a receiver")
	TEST_ASSERT(permanent_listener in receivers, "the permanent radio listener is not a receiver")
	TEST_ASSERT(!(far_listener in receivers), "a listener out of range of every radio is a receiver")
