/// Lava burns a decal while the new turf initializes. The turf must not keep it as a listener: its next signal would runtime.
/datum/unit_test/room_test/change_turf_drops_deleted_listeners

/datum/unit_test/room_test/change_turf_drops_deleted_listeners/Run()
	var/obj/item/pen/pen = allocate(/obj/item/pen, run_loc_floor_top_right)
	// The lava must burn only the blood.
	pen.resistance_flags |= LAVA_PROOF
	burn_blood(pen, pen_first = FALSE)
	// The lava listens to itself from the first item on: blood that burns after that loses its handlers, but stays in the old list.
	burn_blood(pen, pen_first = TRUE)

/// Turns the test turf into lava with blood and `pen` on it, and back. Fails if the burnt blood is still a listener. `pen_first`: the pen is on the turf before the blood.
/datum/unit_test/room_test/change_turf_drops_deleted_listeners/proc/burn_blood(obj/item/pen/pen, pen_first)
	var/turf/turf = run_loc_floor_bottom_left
	var/old_type = turf.type
	if(pen_first)
		pen.forceMove(turf)
	var/obj/effect/decal/cleanable/blood/splatter/blood = allocate(/obj/effect/decal/cleanable/blood/splatter)
	if(!pen_first)
		pen.forceMove(turf)
	TEST_ASSERT(blood in listeners(turf, COMSIG_ATOM_EXITED), "the blood doesn't listen to its turf")

	turf = turf.ChangeTurf(/turf/simulated/floor/lava)
	var/list/deleted = list()
	for(var/signal_type in turf._listen_lookup)
		for(var/datum/listener as anything in listeners(turf, signal_type))
			if(QDELETED(listener))
				deleted += "[signal_type]: [listener.type]"
	if(length(deleted))
		// The turf stays for the next tests, and each signal to a deleted listener is a runtime.
		turf._listen_lookup = null
	var/burnt = QDELETED(blood)
	pen.forceMove(run_loc_floor_top_right)
	turf.ChangeTurf(old_type)

	TEST_ASSERT(burnt, "the lava didn't burn the blood")
	TEST_ASSERT(!length(deleted), "deleted listeners stay on the turf, pen first: [pen_first]: [deleted.Join(", ")]")

/// Returns the listeners of `turf` for `signal_type`, always as a list.
/datum/unit_test/room_test/change_turf_drops_deleted_listeners/proc/listeners(turf/turf, signal_type)
	var/list/listeners = turf._listen_lookup?[signal_type]
	return islist(listeners) ? listeners : list(listeners)

/// Listeners of the old turf must hear the new one, also when the new one got listeners of its own for the same signal.
/datum/unit_test/room_test/change_turf_keeps_listeners

/datum/unit_test/room_test/change_turf_keeps_listeners/Run()
	var/turf/turf = run_loc_floor_bottom_left
	var/old_type = turf.type
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	pen.resistance_flags |= LAVA_PROOF
	var/list/listeners = list(allocate(/datum/change_turf_listener), allocate(/datum/change_turf_listener))
	for(var/datum/change_turf_listener/listener as anything in listeners)
		listener.RegisterSignal(turf, COMSIG_ATOM_EXITED, TYPE_PROC_REF(/datum/change_turf_listener, on_exited))
		// The immerse element listens to this one too, from the moment the pen is on the new lava.
		listener.RegisterSignal(turf, COMSIG_ATOM_ABSTRACT_ENTERED, TYPE_PROC_REF(/datum/change_turf_listener, on_entered))
		turf = turf.ChangeTurf(/turf/simulated/floor/lava)
		for(var/datum/change_turf_listener/heard as anything in listeners)
			heard.entered = 0
			heard.exited = 0
		pen.forceMove(run_loc_floor_top_right)
		pen.forceMove(turf)
		listener.exited_lava = listener.exited
		listener.entered_lava = listener.entered
		turf = turf.ChangeTurf(old_type)
	pen.forceMove(run_loc_floor_top_right)

	for(var/datum/change_turf_listener/listener as anything in listeners)
		TEST_ASSERT_EQUAL(listener.exited_lava, 1, "a listener heard the pen leave the lava a wrong number of times")
		TEST_ASSERT_EQUAL(listener.entered_lava, 1, "a listener heard the pen enter the lava a wrong number of times")
		TEST_ASSERT_EQUAL(listener.exited, 2, "a listener didn't hear the pen leave the floor that came after the lava")

/// A listener that unregisters while the new turf initializes must not come back with the old list.
/datum/unit_test/room_test/change_turf_drops_unregistered_listeners

/datum/unit_test/room_test/change_turf_drops_unregistered_listeners/Run()
	var/turf/turf = run_loc_floor_bottom_left
	var/old_type = turf.type
	// The first content, so the new lava has listeners of its own before the blood burns.
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	pen.resistance_flags |= LAVA_PROOF
	var/datum/change_turf_listener/listener = allocate(/datum/change_turf_listener)
	listener.RegisterSignal(turf, COMSIG_ATOM_EXITED, TYPE_PROC_REF(/datum/change_turf_listener, on_exited))
	listener.RegisterSignal(allocate(/obj/effect/decal/cleanable/blood/splatter), COMSIG_QDELETING, TYPE_PROC_REF(/datum/change_turf_listener, stop_listening))

	turf = turf.ChangeTurf(/turf/simulated/floor/lava)
	listener.exited = 0
	pen.forceMove(run_loc_floor_top_right)
	turf.ChangeTurf(old_type)

	TEST_ASSERT(listener.stopped, "the lava didn't burn the blood")
	TEST_ASSERT_EQUAL(listener.exited, 0, "the listener still hears the turf after it unregistered")

/// A listener that registers again while the new turf initializes must be on the list once, not twice.
/datum/unit_test/room_test/change_turf_keeps_listeners_once

/datum/unit_test/room_test/change_turf_keeps_listeners_once/Run()
	var/turf/turf = run_loc_floor_bottom_left
	var/old_type = turf.type
	// The first content, so the new lava has listeners of its own before the blood burns.
	var/obj/item/pen/pen = allocate(/obj/item/pen)
	pen.resistance_flags |= LAVA_PROOF
	var/datum/change_turf_listener/listener = allocate(/datum/change_turf_listener)
	listener.listens_again = TRUE
	listener.RegisterSignal(turf, COMSIG_ATOM_EXITED, TYPE_PROC_REF(/datum/change_turf_listener, on_exited))
	listener.RegisterSignal(allocate(/obj/effect/decal/cleanable/blood/splatter), COMSIG_QDELETING, TYPE_PROC_REF(/datum/change_turf_listener, stop_listening))

	turf = turf.ChangeTurf(/turf/simulated/floor/lava)
	listener.exited = 0
	pen.forceMove(run_loc_floor_top_right)
	var/exited = listener.exited
	turf.ChangeTurf(old_type)

	TEST_ASSERT(listener.stopped, "the lava didn't burn the blood")
	TEST_ASSERT_EQUAL(exited, 1, "the listener heard the pen leave a wrong number of times")

/// A vine changes its turf back from its own Destroy() and unregisters after that. The others on the turf must still hear it.
/datum/unit_test/room_test/change_turf_in_destroy_keeps_listeners

/datum/unit_test/room_test/change_turf_in_destroy_keeps_listeners/Run()
	var/turf/turf = run_loc_floor_bottom_left
	var/old_type = turf.type
	var/old_baseturf = turf.baseturf
	turf = turf.ChangeTurf(/turf/simulated/floor/vines)
	turf.baseturf = old_type
	var/obj/structure/spacevine/vine = allocate(/obj/structure/spacevine)
	vine.mutations += new /datum/spacevine_mutation/space_covering
	var/datum/change_turf_listener/first = allocate(/datum/change_turf_listener)
	var/datum/change_turf_listener/second = allocate(/datum/change_turf_listener)
	first.RegisterSignal(turf, COMSIG_ATOM_ENTERED, TYPE_PROC_REF(/datum/change_turf_listener, on_entered))
	second.RegisterSignal(turf, COMSIG_ATOM_ENTERED, TYPE_PROC_REF(/datum/change_turf_listener, on_entered))

	qdel(vine)
	turf = run_loc_floor_bottom_left
	var/changed_back = turf.type == old_type
	if(!changed_back)
		turf = turf.ChangeTurf(old_type)
	turf.baseturf = old_baseturf
	var/obj/item/pen/pen = allocate(/obj/item/pen, run_loc_floor_top_right)
	pen.forceMove(turf)

	TEST_ASSERT(changed_back, "the vine didn't change the turf back")
	TEST_ASSERT_EQUAL(first.entered, 1, "the first listener heard the pen enter a wrong number of times")
	TEST_ASSERT_EQUAL(second.entered, 1, "the second listener heard the pen enter a wrong number of times")

/// Counts the signals that it hears from a turf.
/datum/change_turf_listener
	/// How many times something entered the turf.
	var/entered = 0
	/// Whether stop_listening() ran, so whether the lava burnt the blood.
	var/stopped = FALSE
	/// Whether stop_listening() registers the exit signal again at once.
	var/listens_again = FALSE
	/// How many times something left the turf.
	var/exited = 0
	/// The value of `entered` while the turf was lava.
	var/entered_lava
	/// The value of `exited` while the turf was lava.
	var/exited_lava

/// Handles both enter signals of the turf: adds one to `entered`.
/datum/change_turf_listener/proc/on_entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	entered++

/// Handles the exit signal of the turf: adds one to `exited`.
/datum/change_turf_listener/proc/on_exited(datum/source, atom/movable/departed, direction)
	SIGNAL_HANDLER
	exited++

/// Handles the deletion of `source`: unregisters the exit signal of the turf under it, and registers it again if `listens_again` is set.
/datum/change_turf_listener/proc/stop_listening(atom/source, force)
	SIGNAL_HANDLER
	UnregisterSignal(source.loc, COMSIG_ATOM_EXITED)
	stopped = TRUE
	if(listens_again)
		RegisterSignal(source.loc, COMSIG_ATOM_EXITED, PROC_REF(on_exited))
