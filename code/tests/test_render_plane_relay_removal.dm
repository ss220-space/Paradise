/// Stands in for a client, which listens for the deletion of every relay it shows.
/datum/relay_listener_standin

/// Does nothing on purpose: the test checks that the relay's own deletion drops this registration, which a client's handler would drop itself.
/datum/relay_listener_standin/proc/on_relay_qdeleted(datum/source)
	SIGNAL_HANDLER

/// A relay removed from its plane master is deleted, so no listener keeps it alive, and re-adding the relay leaves one live relay.
/datum/unit_test/render_plane_relay_removal

/datum/unit_test/render_plane_relay_removal/Run()
	var/mob/living/carbon/human/viewer = allocate(/mob/living/carbon/human)
	var/datum/plane_master_group/hudless/group = allocate(/datum/plane_master_group/hudless)
	group.our_mob = viewer
	group.show_hud()
	var/atom/movable/screen/plane_master/rendering_plate/light_mask/mask = group.get_plane(RENDER_PLANE_LIGHT_MASK)
	TEST_ASSERT_NOTNULL(mask, "the hudless group has no light mask plane")
	mask.handle_sight(viewer, NONE, NONE)

	var/atom/movable/render_plane_relay/watched = mask.get_relay_to(RENDER_PLANE_GAME)
	TEST_ASSERT_NOTNULL(watched, "the light mask has no relay to the game plane")
	var/datum/relay_listener_standin/listener = allocate(/datum/relay_listener_standin)
	listener.RegisterSignal(watched, COMSIG_QDELETING, TYPE_PROC_REF(/datum/relay_listener_standin, on_relay_qdeleted))

	mask.handle_sight(viewer, SEE_AVOID_TURF_BLACKNESS, NONE)
	TEST_ASSERT_NULL(mask.get_relay_to(RENDER_PLANE_GAME), "the relay to the game plane was not removed")
	TEST_ASSERT(QDELETED(watched), "a relay with a listener was removed from its plane master but not deleted")
	TEST_ASSERT(!LAZYACCESS(listener._signal_procs, watched), "the listener still tracks a removed relay")

	mask.handle_sight(viewer, NONE, SEE_AVOID_TURF_BLACKNESS)
	var/atom/movable/render_plane_relay/unwatched = mask.get_relay_to(RENDER_PLANE_GAME)
	TEST_ASSERT_NOTNULL(unwatched, "the relay to the game plane was not added back")
	TEST_ASSERT_NOTEQUAL(unwatched, watched, "a deleted relay was reused")
	TEST_ASSERT(!QDELETED(unwatched), "the re-added relay is deleted")
	var/live_relays = 0
	for(var/atom/movable/render_plane_relay/relay as anything in mask.relays)
		if(relay.plane == RENDER_PLANE_GAME && !QDELETED(relay))
			live_relays++
	TEST_ASSERT_EQUAL(live_relays, 1, "the light mask should have one live relay to the game plane")

	mask.handle_sight(viewer, SEE_AVOID_TURF_BLACKNESS, NONE)
	TEST_ASSERT(QDELETED(unwatched), "a relay without a listener was removed from its plane master but not deleted")

	watched = null
	unwatched = null
	mask.handle_sight(viewer, NONE, SEE_AVOID_TURF_BLACKNESS)
