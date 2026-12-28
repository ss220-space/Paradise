/// An atom that another init pass adds during the late loop gets its own LateInitialize(), once.
/datum/unit_test/room_test/late_init_nested/Run()
	SSatoms.map_loader_begin()
	var/obj/effect/late_init_test_atom/first = allocate(/obj/effect/late_init_test_atom)
	var/obj/effect/late_init_test_atom/second = allocate(/obj/effect/late_init_test_atom)
	SSatoms.map_loader_stop()
	first.added_meanwhile = second

	SSatoms.InitializeAtoms(list(first), FALSE)
	TEST_ASSERT_EQUAL(first.late_inits, 1, "The first atom got the wrong number of LateInitialize() calls")
	TEST_ASSERT_EQUAL(second.late_inits, 0, "The late loop ran an atom that was added meanwhile")

	SSatoms.InitializeAtoms(list(), FALSE)
	TEST_ASSERT_EQUAL(first.late_inits, 1, "The next pass ran LateInitialize() on the first atom again")
	TEST_ASSERT_EQUAL(second.late_inits, 1, "The atom that was added during the late loop got the wrong number of LateInitialize() calls")

/// A whole init pass inside the late loop leaves the atoms of the outer pass to the outer pass.
/datum/unit_test/room_test/late_init_pass_in_late_loop/Run()
	SSatoms.map_loader_begin()
	var/obj/effect/late_init_test_atom/first = allocate(/obj/effect/late_init_test_atom)
	var/obj/effect/late_init_test_atom/second = allocate(/obj/effect/late_init_test_atom)
	var/obj/effect/late_init_test_atom/nested = allocate(/obj/effect/late_init_test_atom)
	SSatoms.map_loader_stop()
	first.nested_pass = list(nested)

	SSatoms.InitializeAtoms(list(first, second), FALSE)
	TEST_ASSERT_EQUAL(first.late_inits, 1, "The first atom of the outer pass got the wrong number of LateInitialize() calls")
	TEST_ASSERT_EQUAL(second.late_inits, 1, "The second atom of the outer pass got the wrong number of LateInitialize() calls")
	TEST_ASSERT_EQUAL(nested.late_inits, 1, "The atom of the nested pass got the wrong number of LateInitialize() calls")

/obj/effect/late_init_test_atom
	/// How many times LateInitialize() ran
	var/late_inits = 0
	/// Initialized during this atom's LateInitialize(), as another pass does while the late loop sleeps
	var/atom/added_meanwhile
	/// Atoms that go through a whole init pass during this atom's LateInitialize()
	var/list/nested_pass

/obj/effect/late_init_test_atom/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/effect/late_init_test_atom/LateInitialize()
	. = ..()
	late_inits++
	if(added_meanwhile)
		SSatoms.InitAtom(added_meanwhile, list(TRUE))
		added_meanwhile = null
	if(nested_pass)
		var/list/atoms = nested_pass
		nested_pass = null
		SSatoms.InitializeAtoms(atoms, FALSE)
