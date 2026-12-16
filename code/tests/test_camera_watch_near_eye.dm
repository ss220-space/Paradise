/// An AI that counts its watched-camera rebuilds and watches with no client, since unit tests can't make one.
/mob/living/silicon/ai/camera_watch_test
	/// How many times the watched-camera list was rebuilt
	var/rebuilds = 0
	/// FALSE stands for an AI that looks away from its eye (no client, or a camera view)
	var/watching = TRUE

/mob/living/silicon/ai/camera_watch_test/looks_through_eye()
	return watching

/mob/living/silicon/ai/camera_watch_test/update_watched_cameras()
	rebuilds++
	return ..()

// An unpowered test room would start the AI's power loss routine.
/mob/living/silicon/ai/camera_watch_test/Life(seconds, times_fired)
	return

/mob/living/silicon/ai/camera_watch_test/Destroy()
	for(var/obj/machinery/ai_powersupply/supply in get_turf(src))
		if(supply.powered_ai == src)
			supply.powered_ai = null
			qdel(supply)
	// Deleting the last AI calls the emergency shuttle, and the test map has no other AI or communications console.
	var/old_cascade = SSshuttle.supermatter_cascade
	SSshuttle.supermatter_cascade = TRUE
	. = ..()
	SSshuttle.supermatter_cascade = old_cascade

/// An advanced camera console that counts its watched-camera rebuilds.
/obj/machinery/computer/camera_advanced/camera_watch_test
	/// How many times the watched-camera list was rebuilt
	var/rebuilds = 0

/obj/machinery/computer/camera_advanced/camera_watch_test/update_watched_cameras()
	rebuilds++
	return ..()

/// Shared setup for the watched-camera tests: an AI and an advanced camera console whose eyes look at the test room.
/datum/unit_test/room_test/camera_watch
	abstract_type = /datum/unit_test/room_test/camera_watch
	/// The consoles the test gave a user, taken back before they are deleted
	var/list/obj/machinery/computer/camera_advanced/consoles = list()

/datum/unit_test/room_test/camera_watch/Destroy()
	// The test user has no client, and taking eye control back reads it.
	for(var/obj/machinery/computer/camera_advanced/console as anything in consoles)
		console.current_user = null
		console.eyeobj?.eye_user = null
	consoles.Cut()
	return ..()

/// Makes a test AI and puts its eye on `eye_turf`.
/datum/unit_test/room_test/camera_watch/proc/make_ai(turf/eye_turf)
	var/mob/living/silicon/ai/camera_watch_test/ai = allocate(/mob/living/silicon/ai/camera_watch_test, run_loc_floor_bottom_left, null, null, TRUE)
	// Initialize makes the AI's power supply half a second later; the AI's Destroy() deletes it once it exists.
	sleep(0.6 SECONDS)
	ai.eyeobj.setLoc(eye_turf, TRUE)
	return ai

/// Makes a test console used by a test human and puts its eye on `eye_turf`.
/datum/unit_test/room_test/camera_watch/proc/make_console(turf/eye_turf)
	var/obj/machinery/computer/camera_advanced/camera_watch_test/console = allocate(/obj/machinery/computer/camera_advanced/camera_watch_test)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	console.CreateEye()
	consoles += console
	console.current_user = user
	console.eyeobj.eye_user = user
	console.eyeobj.setLoc(eye_turf)
	return console

/// Makes a working camera on `camera_turf`.
/datum/unit_test/room_test/camera_watch/proc/make_camera(turf/camera_turf)
	var/obj/machinery/camera/camera = allocate(/obj/machinery/camera, camera_turf)
	// A camera on a station level has a small chance to start switched off.
	if(!camera.can_use())
		camera.toggle_cam(null, FALSE)
	return camera

/// Moves a camera the way a cyborg or body camera moves.
/datum/unit_test/room_test/camera_watch/proc/move_camera(obj/machinery/camera/camera, turf/destination)
	camera.forceMove(destination)
	GLOB.cameranet.updatePortableCamera(camera)

/// Returns null if `watched` holds exactly the cameras a full rebuild for `eye` gives, otherwise what differs.
/datum/unit_test/room_test/camera_watch/proc/watched_mismatch(list/datum/weakref/watched, mob/camera/aiEye/eye)
	var/list/obj/machinery/camera/expected = GLOB.cameranet.get_cameras_in_view(eye, AI_CAMERA_WATCH_RANGE)
	var/list/obj/machinery/camera/current = list()
	for(var/datum/weakref/camera_ref as anything in watched)
		var/obj/machinery/camera/camera = camera_ref.resolve()
		if(!camera)
			return "holds a deleted camera"
		current[camera] = TRUE
	for(var/obj/machinery/camera/camera as anything in expected)
		if(!current[camera])
			return "lacks [camera.c_tag] at [camera.x],[camera.y]"
	for(var/obj/machinery/camera/camera as anything in current)
		if(!expected[camera])
			return "still holds [camera.c_tag] at [camera.x],[camera.y]"
	return null

/// Fails the test if the AI's or the console's watched list differs from a full rebuild.
/datum/unit_test/room_test/camera_watch/proc/check_watched(mob/living/silicon/ai/ai, obj/machinery/computer/camera_advanced/console, step)
	var/mismatch = watched_mismatch(ai.watched_cameras, ai.eyeobj)
	if(mismatch)
		TEST_FAIL("After [step], the AI's watched list [mismatch]")
	mismatch = watched_mismatch(console.watched_cameras, console.eyeobj)
	if(mismatch)
		TEST_FAIL("After [step], the console's watched list [mismatch]")

/// Fails the test unless the camera sits in a chunk and in none of the eye's visible chunks.
/datum/unit_test/room_test/camera_watch/proc/assert_far_from_eye(obj/machinery/camera/camera, mob/camera/aiEye/eye)
	TEST_ASSERT(length(camera.camera_chunks), "The far camera is in no camera chunk")
	for(var/datum/camerachunk/chunk as anything in camera.camera_chunks)
		TEST_ASSERT(!(chunk in eye.visibleCameraChunks), "The far camera is in a chunk the eye sees")

/// Adds, moves, removes and deletes a camera far from the eye.
/datum/unit_test/room_test/camera_watch/proc/change_far_camera(turf/far)
	// A camera is only put into chunks that already exist.
	GLOB.cameranet.getCameraChunk(far.x, far.y, far.z)
	var/obj/machinery/camera/camera = make_camera(far)
	move_camera(camera, locate(far.x + 1, far.y, far.z))
	camera.toggle_cam(null, FALSE)
	camera.toggle_cam(null, FALSE)
	qdel(camera)

/// Returns a turf 48 tiles right of the room: the eye sees chunks up to 31 tiles away and a camera reaches chunks 8 tiles around it, so they share none.
/datum/unit_test/room_test/camera_watch/proc/far_turf()
	var/turf/start = run_loc_floor_bottom_left
	return locate(start.x + 48, start.y, start.z)

/// Checks that a camera changing far from the AI eye does not rebuild the AI's watched list.
/datum/unit_test/room_test/camera_watch/ai_far_change

/datum/unit_test/room_test/camera_watch/ai_far_change/Run()
	var/turf/far = far_turf()
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a camera chunk out of the eye's sight")
	var/mob/living/silicon/ai/camera_watch_test/ai = make_ai(run_loc_floor_bottom_left)
	TEST_ASSERT(ai.watched_cameras_synced, "Moving the AI eye did not rebuild the AI's watched list")
	var/obj/machinery/camera/probe = make_camera(far)
	assert_far_from_eye(probe, ai.eyeobj)
	qdel(probe)

	var/rebuilds_before = ai.rebuilds
	change_far_camera(far)
	TEST_ASSERT_EQUAL(ai.rebuilds, rebuilds_before, "Camera changes out of the AI eye's chunks rebuilt the AI's watched list")

/// Checks that a camera changing far from a console eye does not rebuild the console's watched list.
/datum/unit_test/room_test/camera_watch/console_far_change

/datum/unit_test/room_test/camera_watch/console_far_change/Run()
	var/turf/far = far_turf()
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a camera chunk out of the eye's sight")
	var/obj/machinery/computer/camera_advanced/camera_watch_test/console = make_console(run_loc_floor_bottom_left)
	TEST_ASSERT(console.watched_cameras_synced, "Moving the console eye did not rebuild the console's watched list")
	var/obj/machinery/camera/probe = make_camera(far)
	assert_far_from_eye(probe, console.eyeobj)
	qdel(probe)

	var/rebuilds_before = console.rebuilds
	change_far_camera(far)
	TEST_ASSERT_EQUAL(console.rebuilds, rebuilds_before, "Camera changes out of the console eye's chunks rebuilt the console's watched list")

/// Checks that a camera added next to the eye goes into the AI's and the console's watched lists.
/datum/unit_test/room_test/camera_watch/near_add

/datum/unit_test/room_test/camera_watch/near_add/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/mob/living/silicon/ai/camera_watch_test/ai = make_ai(start)
	var/obj/machinery/computer/camera_advanced/camera_watch_test/console = make_console(start)

	var/obj/machinery/camera/camera = make_camera(locate(start.x + 1, start.y, start.z))
	TEST_ASSERT(camera in GLOB.cameranet.get_cameras_in_view(ai.eyeobj, AI_CAMERA_WATCH_RANGE), "A full rebuild does not see the camera next to the eye")
	TEST_ASSERT(ai.watched_cameras[WEAKREF(camera)], "The AI's watched list lacks the camera added next to its eye")
	TEST_ASSERT(console.watched_cameras[WEAKREF(camera)], "The console's watched list lacks the camera added next to its eye")
	check_watched(ai, console, "adding a camera next to the eye")

/// Checks that after camera adds, removals, deletions and moves, and eye moves, the watched lists equal a full rebuild.
/datum/unit_test/room_test/camera_watch/matches_full_rebuild

/datum/unit_test/room_test/camera_watch/matches_full_rebuild/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/far = far_turf()
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a camera chunk out of the eye's sight")
	GLOB.cameranet.getCameraChunk(far.x, far.y, far.z)
	var/mob/living/silicon/ai/camera_watch_test/ai = make_ai(start)
	var/obj/machinery/computer/camera_advanced/camera_watch_test/console = make_console(start)
	check_watched(ai, console, "moving the eyes")

	var/obj/machinery/camera/first = make_camera(locate(start.x + 1, start.y, start.z))
	var/obj/machinery/camera/second = make_camera(locate(start.x + 3, start.y + 1, start.z))
	var/obj/machinery/camera/far_camera = make_camera(far)
	check_watched(ai, console, "adding cameras")
	TEST_ASSERT(ai.watched_cameras[WEAKREF(first)] && ai.watched_cameras[WEAKREF(second)], "The AI does not watch through the two cameras next to its eye")

	first.toggle_cam(null, FALSE)
	check_watched(ai, console, "switching a watched camera off")
	first.toggle_cam(null, FALSE)
	check_watched(ai, console, "switching it back on")

	move_camera(second, far)
	check_watched(ai, console, "moving a watched camera out of the eye's chunks")
	move_camera(second, locate(start.x + 2, start.y, start.z))
	check_watched(ai, console, "moving it back next to the eye")

	qdel(first)
	check_watched(ai, console, "deleting a watched camera")

	ai.eyeobj.setLoc(locate(start.x + 4, start.y, start.z))
	console.eyeobj.setLoc(locate(start.x + 4, start.y, start.z))
	check_watched(ai, console, "moving the eyes along the room")

	move_camera(far_camera, locate(start.x + 3, start.y, start.z))
	check_watched(ai, console, "moving a far camera next to the eyes")

/// Checks that a cleared watched list is rebuilt on the next camera change, even a far one, and that an AI that stops watching drops its list.
/datum/unit_test/room_test/camera_watch/rebuild_after_clear

/datum/unit_test/room_test/camera_watch/rebuild_after_clear/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/far = far_turf()
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a camera chunk out of the eye's sight")
	GLOB.cameranet.getCameraChunk(far.x, far.y, far.z)
	var/mob/living/silicon/ai/camera_watch_test/ai = make_ai(start)
	var/obj/machinery/computer/camera_advanced/camera_watch_test/console = make_console(start)
	var/obj/machinery/camera/near = make_camera(locate(start.x + 1, start.y, start.z))
	TEST_ASSERT(ai.watched_cameras[WEAKREF(near)] && console.watched_cameras[WEAKREF(near)], "The AI and the console do not watch through the camera next to their eyes")

	// Logging in empties the list and moves the eye without setLoc(), so only the next camera change can refill it.
	ai.clear_watched_cameras()
	console.clear_watched_cameras()
	var/obj/machinery/camera/far_camera = make_camera(far)
	// Both checked before stopping, so each handler's rebuild is seen on its own.
	if(!ai.watched_cameras[WEAKREF(near)])
		TEST_FAIL("A camera change after the AI's list was cleared did not rebuild it")
	if(!console.watched_cameras[WEAKREF(near)])
		TEST_FAIL("A camera change after the console's list was cleared did not rebuild it")
	check_watched(ai, console, "a far camera change after clearing the lists")

	ai.watching = FALSE
	move_camera(far_camera, locate(far.x + 1, far.y, far.z))
	TEST_ASSERT(!length(ai.watched_cameras), "An AI that stopped watching kept its watched list after a camera change")
	TEST_ASSERT(!near.watchers[WEAKREF(ai)], "A camera still counts an AI that stopped watching as its watcher")
	ai.watching = TRUE
	move_camera(far_camera, far)
	TEST_ASSERT(ai.watched_cameras[WEAKREF(near)], "An AI that watches again did not rebuild its list on the next camera change")

/// Checks that a dead AI drops its watched list on the next camera change.
/datum/unit_test/room_test/camera_watch/dead_ai_stops_watching

/datum/unit_test/room_test/camera_watch/dead_ai_stops_watching/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/far = far_turf()
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a camera chunk out of the eye's sight")
	GLOB.cameranet.getCameraChunk(far.x, far.y, far.z)
	var/mob/living/silicon/ai/camera_watch_test/ai = make_ai(start)
	var/obj/machinery/camera/near = make_camera(locate(start.x + 1, start.y, start.z))
	TEST_ASSERT(ai.watched_cameras[WEAKREF(near)], "The AI does not watch through the camera next to its eye")

	// Set directly: death() would run the AI's whole death routine in the test room.
	ai.stat = DEAD
	make_camera(far)
	var/still_watched = length(ai.watched_cameras)
	ai.stat = CONSCIOUS
	TEST_ASSERT(!still_watched, "A dead AI kept its watched list after a camera change")

/// Checks that an eye carried by a moving object, as in a mech the AI pilots, keeps the watched list in step.
/datum/unit_test/room_test/camera_watch/eye_carried

/datum/unit_test/room_test/camera_watch/eye_carried/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/far = far_turf()
	TEST_ASSERT_NOTNULL(far, "The test level is too narrow for a camera chunk out of the eye's sight")
	GLOB.cameranet.getCameraChunk(far.x, far.y, far.z)
	var/mob/living/silicon/ai/camera_watch_test/ai = make_ai(start)
	var/obj/machinery/camera/near = make_camera(locate(start.x + 1, start.y, start.z))
	TEST_ASSERT(ai.watched_cameras[WEAKREF(near)], "The AI does not watch through the camera next to its eye")
	var/obj/item/paper/carrier = allocate(/obj/item/paper, start)
	// What ai_enter_mech() does with the eye
	ai.eyeobj.forceMove(carrier)
	ai.eyeobj.RegisterSignal(carrier, COMSIG_MOVABLE_MOVED, TYPE_PROC_REF(/mob/camera/aiEye, update_visibility))
	carrier.forceMove(locate(far.x + 2, far.y, far.z))
	make_camera(locate(start.x + 2, start.y, start.z))
	var/mismatch = watched_mismatch(ai.watched_cameras, ai.eyeobj)
	ai.eyeobj.UnregisterSignal(carrier, COMSIG_MOVABLE_MOVED)
	ai.eyeobj.forceMove(start)
	if(mismatch)
		TEST_FAIL("An eye carried away by a moving object, then a camera change by its old place: AI watched list [mismatch]")
