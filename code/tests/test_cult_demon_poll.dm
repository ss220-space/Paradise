/// A cult slaughter demon deleted before its ghost poll starts starts no poll and is held by nothing.
/// The plain slaughter demon, which polls nobody, gives the reference count to compare against.
/datum/unit_test/room_test/cult_demon_deleted_before_poll

/datum/unit_test/room_test/cult_demon_deleted_before_poll/Run()
	var/polls_before = SSghost_spawns.total_polls
	var/mob/living/simple_animal/demon/slaughter/plain = allocate(/mob/living/simple_animal/demon/slaughter)
	var/mob/living/simple_animal/demon/slaughter/cult/cult = allocate(/mob/living/simple_animal/demon/slaughter/cult)
	qdel(plain)
	qdel(cult)
	// Longer than the delay before the demon polls.
	sleep(2 SECONDS)
	var/plain_refs = refcount(plain)
	var/cult_refs = refcount(cult)
	var/polls_started = SSghost_spawns.total_polls - polls_before
	if(cult_refs != plain_refs)
		TEST_FAIL("Something still holds the deleted cult slaughter demon: [cult_refs] references, [plain_refs] on the plain slaughter demon.")
	if(polls_started)
		TEST_FAIL("A deleted cult slaughter demon started [polls_started] ghost polls.")

/// A cult slaughter demon whose ghost poll gives it no player with a client deletes itself.
/datum/unit_test/room_test/cult_demon_without_player_leaves

/datum/unit_test/room_test/cult_demon_without_player_leaves/Run()
	var/mob/living/simple_animal/demon/slaughter/cult/unpicked = allocate(/mob/living/simple_animal/demon/slaughter/cult)
	unpicked.take_candidate(list())
	TEST_ASSERT(QDELETED(unpicked), "A cult slaughter demon nobody signed up for stayed")
	var/mob/living/simple_animal/demon/slaughter/cult/clientless = allocate(/mob/living/simple_animal/demon/slaughter/cult)
	var/mob/living/simple_animal/mouse/candidate = allocate(/mob/living/simple_animal/mouse)
	clientless.take_candidate(list(candidate))
	TEST_ASSERT(QDELETED(clientless), "A cult slaughter demon whose only candidate has no client stayed")
	TEST_ASSERT_NULL(candidate.mind, "A candidate without a client was given the demon's mind")

/// Runs the real ghost poll of a cult slaughter demon and ends it early with no candidates:
/// a demon still alive leaves, a demon deleted during the poll gets no result.
/datum/unit_test/room_test/cult_demon_poll_result

/datum/unit_test/room_test/cult_demon_poll_result/Run()
	var/mob/living/simple_animal/demon/slaughter/cult/unit_test_counter/alive = allocate(/mob/living/simple_animal/demon/slaughter/cult/unit_test_counter)
	var/datum/candidate_poll/alive_poll = wait_for_demon_poll()
	TEST_ASSERT_NOTNULL(alive_poll, "A live cult slaughter demon started no ghost poll")
	SSghost_spawns.polling_finished(alive_poll)
	sleep(1 SECONDS)
	TEST_ASSERT_EQUAL(alive.candidates_taken, 1, "The poll result did not reach the live demon")
	TEST_ASSERT(QDELETED(alive), "A live cult slaughter demon nobody signed up for stayed after its poll")

	var/mob/living/simple_animal/demon/slaughter/cult/unit_test_counter/deleted = allocate(/mob/living/simple_animal/demon/slaughter/cult/unit_test_counter)
	var/datum/candidate_poll/deleted_poll = wait_for_demon_poll()
	TEST_ASSERT_NOTNULL(deleted_poll, "A second cult slaughter demon started no ghost poll")
	qdel(deleted)
	SSghost_spawns.polling_finished(deleted_poll)
	sleep(1 SECONDS)
	TEST_ASSERT_EQUAL(deleted.candidates_taken, 0, "The poll result reached a demon deleted during the poll")

/// Returns the demon ghost poll that starts within 3 seconds, or null.
/datum/unit_test/room_test/cult_demon_poll_result/proc/wait_for_demon_poll()
	var/polls_before = SSghost_spawns.total_polls
	var/give_up_at = world.time + 3 SECONDS
	while(SSghost_spawns.total_polls == polls_before && world.time < give_up_at)
		sleep(1)
	for(var/datum/candidate_poll/poll as anything in SSghost_spawns.currently_polling)
		if(poll.role == ROLE_DEMON && !poll.finished)
			return poll

/// A cult slaughter demon that counts the poll results it gets.
/mob/living/simple_animal/demon/slaughter/cult/unit_test_counter
	/// How many times take_candidate() ran.
	var/candidates_taken = 0

/mob/living/simple_animal/demon/slaughter/cult/unit_test_counter/take_candidate(list/demon_candidates)
	candidates_taken++
	return ..()
