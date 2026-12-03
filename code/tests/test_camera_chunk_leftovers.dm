/// Tells whether any z level list of the chunk holds the camera.
/proc/camera_chunk_holds(datum/camerachunk/chunk, obj/machinery/camera/camera)
	for(var/z_key in chunk.cameras)
		if(camera in chunk.cameras[z_key])
			return TRUE
	return FALSE

/// Checks that a body camera carried from one camera chunk to another is in no chunk once it is switched off, which deletes it.
/datum/unit_test/room_test/moved_body_camera_leaves_chunks

/datum/unit_test/room_test/moved_body_camera_leaves_chunks/Run()
	var/turf/start = run_loc_floor_bottom_left
	// A chunk is 16 turfs wide and a camera reaches the chunks 8 turfs around it, so 48 turfs away the two share none.
	var/turf/far = locate(start.x + 48, start.y, start.z)
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a second camera chunk")
	// A camera is only put into chunks that already exist.
	var/datum/camerachunk/start_chunk = GLOB.cameranet.getCameraChunk(start.x, start.y, start.z)
	var/datum/camerachunk/far_chunk = GLOB.cameranet.getCameraChunk(far.x, far.y, far.z)

	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/accessory/camera/body_camera = allocate(/obj/item/clothing/accessory/camera)
	body_camera.update_camera_state(wearer, TRUE)
	var/obj/machinery/camera/portable/camera = body_camera.camera
	TEST_ASSERT_NOTNULL(camera, "The body camera made no camera when switched on")
	TEST_ASSERT(camera_chunk_holds(start_chunk, camera), "The switched-on body camera is not in the chunk it is in")

	body_camera.forceMove(far)
	camera.process()
	TEST_ASSERT(camera_chunk_holds(far_chunk, camera), "The moved body camera is not in the chunk it moved to")
	if(camera_chunk_holds(start_chunk, camera))
		TEST_FAIL("The moved body camera is still in the chunk it left")

	body_camera.update_camera_state(wearer, TRUE)
	TEST_ASSERT(QDELETED(camera), "Switching the body camera off did not delete its camera")
	for(var/key in GLOB.cameranet.chunks)
		if(camera_chunk_holds(GLOB.cameranet.chunks[key], camera))
			TEST_FAIL("The deleted body camera is still in the chunk [key]")

/// Checks that a wall camera a new chunk picked up from one turf beyond the range a removal covers leaves that chunk when deleted.
/datum/unit_test/room_test/edge_camera_leaves_new_chunk

/datum/unit_test/room_test/edge_camera_leaves_new_chunk/Run()
	var/turf/start = run_loc_floor_bottom_left
	// The corner of a chunk no other test has made yet: chunk corners sit on multiples of 16.
	var/chunk_x = start.x - (start.x % 16) + 32
	var/chunk_y = start.y - (start.y % 16) + 48
	// 16 turfs right of the chunk's centre: the new chunk looks that far, a removal at the camera's turf does not reach back.
	var/turf/camera_turf = locate(chunk_x + 24, chunk_y + 8, start.z)
	TEST_ASSERT_NOTNULL(camera_turf, "The test level is too small for the edge camera")
	TEST_ASSERT_NULL(GLOB.cameranet.chunkGenerated(chunk_x, chunk_y, start.z), "The chunk for the edge camera exists before the test made it")

	var/obj/machinery/camera/camera = allocate(/obj/machinery/camera, camera_turf)
	// A camera on a station level has a small chance to start switched off.
	if(!camera.can_use())
		camera.toggle_cam(null, FALSE)
	var/datum/camerachunk/chunk = GLOB.cameranet.getCameraChunk(chunk_x, chunk_y, start.z)
	TEST_ASSERT(camera_chunk_holds(chunk, camera), "The new chunk did not pick up the camera 16 turfs from its centre")

	qdel(camera)
	if(camera_chunk_holds(chunk, camera))
		TEST_FAIL("The deleted camera is still in the chunk that picked it up when it was made")

/// Checks that a body camera moved one turf inside its chunk stays in that chunk, so the AI keeps its view through it.
/datum/unit_test/room_test/body_camera_stays_in_own_chunk

/datum/unit_test/room_test/body_camera_stays_in_own_chunk/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/datum/camerachunk/start_chunk = GLOB.cameranet.getCameraChunk(start.x, start.y, start.z)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/accessory/camera/body_camera = allocate(/obj/item/clothing/accessory/camera)
	body_camera.update_camera_state(wearer, TRUE)
	var/obj/machinery/camera/portable/camera = body_camera.camera
	camera.process()
	TEST_ASSERT(camera_chunk_holds(start_chunk, camera), "The body camera is not in its chunk after its first process")

	var/turf/next = locate(start.x + 1, start.y, start.z)
	body_camera.forceMove(next)
	camera.process()
	TEST_ASSERT(camera_chunk_holds(start_chunk, camera), "The body camera moved one turf left its own chunk")
	TEST_ASSERT(start_chunk in camera.camera_chunks, "The body camera's camera_chunks lost its own chunk")
	// Switching it off deletes the camera.
	body_camera.update_camera_state(wearer, TRUE)
