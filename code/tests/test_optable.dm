/// Checks that grabbing a carbon from the next tile onto an operating table moves it onto the table and buckles it.
/// Guards `grab_attack()` buckling with `check_loc = FALSE`.
/datum/unit_test/room_test/optable_grab_buckles_adjacent

/datum/unit_test/room_test/optable_grab_buckles_adjacent/Run()
	var/turf/table_turf = run_loc_floor_bottom_left
	var/turf/next_turf = get_step(table_turf, EAST)
	TEST_ASSERT(next_turf in available_turfs, "the tile east of the bottom left corner is not in the test room")
	var/obj/machinery/optable/table = allocate(/obj/machinery/optable, table_turf)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, next_turf)
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, next_turf)

	table.grab_attack(grabber, patient)

	TEST_ASSERT_EQUAL(patient.loc, table_turf, "the grabbed carbon was not moved onto the table")
	TEST_ASSERT_EQUAL(patient.buckled, table, "the grabbed carbon was not buckled to the table")

/// Checks that a carbon grabbed from two tiles away, which cannot be buckled, is not tracked as a patient.
/// Guards the `buckle_mob()` result check in `grab_attack()`.
/datum/unit_test/room_test/optable_grab_out_of_reach_not_marked

/datum/unit_test/room_test/optable_grab_out_of_reach_not_marked/Run()
	var/turf/table_turf = run_loc_floor_bottom_left
	var/turf/next_turf = get_step(table_turf, EAST)
	var/turf/far_turf = get_step(next_turf, EAST)
	TEST_ASSERT(far_turf in available_turfs, "the tile two east of the bottom left corner is not in the test room")
	var/obj/machinery/optable/table = allocate(/obj/machinery/optable, table_turf)
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, far_turf)
	var/mob/living/carbon/human/grabber = allocate(/mob/living/carbon/human, next_turf)

	table.grab_attack(grabber, patient)

	TEST_ASSERT_NULL(patient.buckled, "a carbon two tiles from the table was buckled to it")
	TEST_ASSERT(!LAZYACCESS(table._signal_procs, patient), "the table tracks a carbon it could not buckle")

/// Checks that a patient breathing from the table's tank stops breathing from it once the table is deconstructed.
/// Guards `set_patient(null)` in `/obj/machinery/optable/deconstruct()`, which closes the externals before the tank is dropped.
/datum/unit_test/room_test/optable_deconstruct_closes_externals

/datum/unit_test/room_test/optable_deconstruct_closes_externals/Run()
	var/obj/machinery/optable/table = allocate(/obj/machinery/optable)
	var/obj/item/tank/internals/oxygen/tank = allocate(/obj/item/tank/internals/oxygen, table)
	table.air_tank = tank
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	table.set_patient(patient)
	TEST_ASSERT_EQUAL(table.patient, patient, "the table did not take the patient")
	patient.open_internals(tank, is_external = TRUE)
	TEST_ASSERT_EQUAL(patient.external, tank, "the patient did not start breathing from the table's tank")

	table.deconstruct()

	TEST_ASSERT_NULL(patient.external, "the patient still breathes from the tank of a deconstructed table")
