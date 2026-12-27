/datum/flick_viewer_standin
	var/list/images = list()

/datum/unit_test/flick_overlay_client_refs/Run()
	var/image/shown = image('icons/effects/effects.dmi', icon_state = "nothing")
	var/datum/flick_viewer_standin/viewer = new
	var/datum/flick_viewer_standin/gone_viewer = new
	viewer.images += shown
	gone_viewer.images += shown

	var/baseline = refcount(viewer)
	var/list/viewer_refs = list(WEAKREF(viewer), WEAKREF(gone_viewer))
	TEST_ASSERT_EQUAL(refcount(viewer), baseline, "a weakref list must not hold the viewer")

	qdel(gone_viewer)
	remove_image_from_client_refs(shown, viewer_refs)
	TEST_ASSERT(!(shown in viewer.images), "the image was not removed from a live viewer")
	TEST_ASSERT(shown in gone_viewer.images, "a deleted viewer must be skipped, not resolved")
	qdel(viewer)
