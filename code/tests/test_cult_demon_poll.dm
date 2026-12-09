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
