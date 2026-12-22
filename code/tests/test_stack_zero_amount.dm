/// Checks that taking zero units out of a stack leaves no stack behind: neither a live empty one nor a deleted one on the floor.
/datum/unit_test/room_test/stack_take_zero_amount

/datum/unit_test/room_test/stack_take_zero_amount/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/list/stack_types = list(
		/obj/item/stack/ore/bluespace_crystal/artificial,
		/obj/item/stack/sheet/metal,
	)
	for(var/stack_type in stack_types)
		var/obj/item/stack/stack = allocate(stack_type)
		var/obj/item/stack/taken = stack.change_stack(human, 0)
		TEST_ASSERT_EQUAL(stack.amount, 1, "[stack_type] lost units when zero were taken")
		if(isnull(taken))
			continue
		TEST_FAIL("[stack_type]: taking zero units made a [QDELETED(taken) ? "deleted" : "live"] stack in [taken.loc ? taken.loc.type : "nullspace"]")
		if(!QDELETED(taken))
			qdel(taken)
		taken.move_to_null_space()

/// Checks that a protolathe print of a stack that merges into a stack already lying at the lathe leaves no deleted stack on the floor.
/datum/unit_test/room_test/protolathe_print_merging_stack

/datum/unit_test/room_test/protolathe_print_merging_stack/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/obj/machinery/computer/rdconsole/console = allocate(/obj/machinery/computer/rdconsole)
	var/obj/machinery/r_n_d/protolathe/lathe = allocate(/obj/machinery/r_n_d/protolathe)
	var/datum/design/bluespace_crystal/design = new

	console.finish_machine(human, 3, TRUE, lathe, design, 1)

	var/printed = 0
	for(var/obj/item/stack/ore/bluespace_crystal/artificial/crystal in lathe.loc)
		if(QDELETED(crystal))
			TEST_FAIL("The print left a deleted [crystal.type] on [lathe.loc.type]")
			crystal.move_to_null_space()
			continue
		printed += crystal.amount
		qdel(crystal)
	TEST_ASSERT_EQUAL(printed, 3, "The print did not give three crystals")
