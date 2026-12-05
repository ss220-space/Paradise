#define UPDATE_BUFFER (2.5 SECONDS)

// CAMERA CHUNK
//
// A 16x16 grid of the map with a list of turfs that can be seen, are visible and are dimmed.
// Allows the AI Eye to stream these chunks and know what it can and cannot see.

/datum/camerachunk
	///turfs our cameras cant see but are inside our grid. associative list of the form: list(obscured turf = static image on that turf)
	var/list/obscuredTurfs = list()
	///turfs our cameras can see inside our grid
	var/list/visibleTurfs = list()
	var/list/obscured = list()
	///cameras that can see into our grid
	///indexed by the z level of the camera
	var/list/cameras = list()
	///list of all turfs, associative with that turf's static image
	///turf -> /image
	var/list/turfs = list()
	///camera mobs that can see turfs in our grid
	var/list/seenby = list()
	///images currently in use on obscured turfs.
	var/list/active_static_images = list()

	var/changed = 0
	var/x = 0
	var/y = 0
	var/z = 0
	var/lower_z
	var/upper_z

// Add an AI eye to the chunk, then update if changed.

/datum/camerachunk/proc/add(mob/camera/aiEye/eye)
	eye.visibleCameraChunks += src
	seenby += eye
	if(changed)
		update()

	var/client/client = eye.GetViewerClient()
	if(client && eye.use_static)
		client.images += active_static_images

// Remove an AI eye from the chunk, then update if changed.

/datum/camerachunk/proc/remove(mob/camera/aiEye/eye, remove_static_with_last_chunk = TRUE)
	eye.visibleCameraChunks -= src
	seenby -= eye

	var/client/client = eye.GetViewerClient()
	if(client && eye.use_static)
		client.images -= active_static_images

/// Puts a camera into this chunk's list for a z level and takes it out of the lists of the chunk's other z levels.
/datum/camerachunk/proc/add_camera(obj/machinery/camera/camera, z_level)
	var/z_key = "[z_level]"
	for(var/other_key in cameras)
		if(other_key != z_key)
			cameras[other_key] -= camera
	// You can't have the same camera in the list twice.
	cameras[z_key] |= camera
	LAZYOR(camera.camera_chunks, src)

/// Takes a camera out of this chunk on every z level.
/datum/camerachunk/proc/remove_camera(obj/machinery/camera/camera)
	for(var/z_key in cameras)
		cameras[z_key] -= camera
	LAZYREMOVE(camera.camera_chunks, src)

// Updates the chunk, makes sure that it doesn't update too much. If the chunk isn't being watched it will
// instead be flagged to update the next time an AI Eye moves near it.

/datum/camerachunk/proc/hasChanged(update_now = 0, update_delay_buffer = UPDATE_BUFFER)
	if(length(seenby) || update_now)
		addtimer(CALLBACK(src, PROC_REF(update)), update_delay_buffer, TIMER_UNIQUE)
	else
		changed = TRUE

/// The actual updating. It gathers the visible turfs from cameras and puts them into the appropiate lists.
/// Accepts an optional partial_update argument, that blocks any calls out to chunks that could affect us, like above or below
/datum/camerachunk/proc/update(partial_update = FALSE)
	var/list/updated_visible_turfs = list()

	for(var/z_level in lower_z to upper_z)
		for(var/obj/machinery/camera/current_camera as anything in cameras["[z_level]"])
			if(!current_camera || !current_camera.can_use() || !current_camera.can_AI_see())
				continue

			var/turf/point = locate(src.x + (CHUNK_SIZE / 2), src.y + (CHUNK_SIZE / 2), z_level)
			if(get_dist(point, current_camera) > CHUNK_SIZE + (CHUNK_SIZE / 2))
				continue

			for(var/turf/vis_turf in current_camera.camera_see())
				if(turfs[vis_turf])
					updated_visible_turfs[vis_turf] = vis_turf

	///new turfs that we couldnt see last update but can now
	var/list/newly_visible_turfs = updated_visible_turfs - visibleTurfs
	///turfs that we could see last update but cant see now
	var/list/newly_obscured_turfs = visibleTurfs - updated_visible_turfs

	for(var/mob/camera/aiEye/client_eye as anything in seenby)
		var/client/client = client_eye.ai?.client || client_eye.client
		if(!client)
			continue

		client.images -= active_static_images

	for(var/turf/visible_turf as anything in newly_visible_turfs)
		var/image/static_image = obscuredTurfs[visible_turf]
		if(!static_image)
			continue

		active_static_images -= static_image
		obscuredTurfs -= visible_turf

	for(var/turf/obscured_turf as anything in newly_obscured_turfs)
		if(obscuredTurfs[obscured_turf])
			continue

		var/image/static_image = turfs[obscured_turf]
		if(!static_image)
			stack_trace("somehow a camera chunk used a turf it didn't contain!!")
			break

		obscuredTurfs[obscured_turf] = static_image
		active_static_images += static_image
	visibleTurfs = updated_visible_turfs

	changed = FALSE

	for(var/mob/camera/aiEye/client_eye as anything in seenby)
		var/client/client = client_eye.ai?.client || client_eye.client
		if(!client)
			continue

		client.images += active_static_images

/// Create a new camera chunk, since the chunks are made as they are needed.
/datum/camerachunk/New(x, y, lower_z)
	x = GET_CHUNK_COORD(x)
	y = GET_CHUNK_COORD(y)

	src.x = x
	src.y = y
	src.lower_z = lower_z
	var/turf/upper_turf = get_highest_turf(locate(x, y, lower_z))
	src.upper_z = upper_turf.z

	for(var/z_level in lower_z to upper_z)
		var/list/local_cameras = list()
		for(var/maybe_camera in urange(CHUNK_SIZE, locate(x + (CHUNK_SIZE / 2), y + (CHUNK_SIZE / 2), z_level)))
			if(istype(maybe_camera, /obj/machinery/camera))
				var/obj/machinery/camera/definetly_camera = maybe_camera
				if(definetly_camera.can_use())
					local_cameras += definetly_camera

			else if(isrobot(maybe_camera))
				var/mob/living/silicon/robot/iron_cameraman = maybe_camera
				if(iron_cameraman.camera?.can_use())
					local_cameras += iron_cameraman.camera

			else if(isAI(maybe_camera))
				var/mob/living/silicon/ai/TV_camera = maybe_camera
				if(TV_camera.builtInCamera?.can_use())
					local_cameras += TV_camera.builtInCamera
		cameras["[z_level]"] = local_cameras

		var/image/mirror_from = GLOB.cameranet.obscured_images[GET_Z_PLANE_OFFSET(z_level) + 1]
		for(var/turf/lad as anything in block(max(x, 1), max(y, 1), z_level, min(x + CHUNK_SIZE - 1, world.maxx), min(y + CHUNK_SIZE - 1, world.maxy), z_level))
			var/image/our_image = new /image(mirror_from)
			our_image.loc = lad
			turfs[lad] = our_image

		for(var/obj/machinery/camera/camera as anything in local_cameras)
			if(!camera)
				continue

			LAZYOR(camera.camera_chunks, src)
			if(!camera.can_use())
				continue

			for(var/turf/vis_turf in camera.camera_see())
				if(turfs[vis_turf])
					visibleTurfs[vis_turf] = vis_turf

	for(var/turf/obscured_turf as anything in turfs - visibleTurfs)
		var/image/new_static = turfs[obscured_turf]
		active_static_images += new_static
		obscuredTurfs[obscured_turf] = new_static

#undef UPDATE_BUFFER
#undef CHUNK_SIZE
#undef GET_CHUNK_COORD
