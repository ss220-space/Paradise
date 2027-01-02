#define CAMERA_FILTER_TEST_NETWORK "camera filter test"

/// Checks which cameras a camera console lists: only named ones on an available network and, when given, an available z-level.
/datum/unit_test/room_test/camera_console_filter

/datum/unit_test/room_test/camera_console_filter/Run()
	var/obj/machinery/camera/listed = allocate(/obj/machinery/camera, null, list(CAMERA_FILTER_TEST_NETWORK), "camera filter test listed")
	var/obj/machinery/camera/other_network = allocate(/obj/machinery/camera, null, list("camera filter test other"), "camera filter test other network")
	var/obj/machinery/camera/untagged = allocate(/obj/machinery/camera, null, list(CAMERA_FILTER_TEST_NETWORK))
	untagged.c_tag = null

	var/list/refs = list()
	for(var/list/camera_data in GLOB.cameranet.get_available_cameras_data(list(CAMERA_FILTER_TEST_NETWORK)))
		refs += camera_data["ref"]
	TEST_ASSERT(listed.UID() in refs, "A named camera on the console's network is not listed")
	TEST_ASSERT(!(other_network.UID() in refs), "A camera on another network is listed")
	TEST_ASSERT(!(untagged.UID() in refs), "A camera without a name is listed")

	refs.Cut()
	for(var/list/camera_data in GLOB.cameranet.get_available_cameras_data(list(CAMERA_FILTER_TEST_NETWORK), list(listed.z)))
		refs += camera_data["ref"]
	TEST_ASSERT(listed.UID() in refs, "A camera on the console's z-level is not listed")

	refs.Cut()
	for(var/list/camera_data in GLOB.cameranet.get_available_cameras_data(list(CAMERA_FILTER_TEST_NETWORK), list(listed.z + 1)))
		refs += camera_data["ref"]
	TEST_ASSERT(!(listed.UID() in refs), "A camera on another z-level is listed")

#undef CAMERA_FILTER_TEST_NETWORK
