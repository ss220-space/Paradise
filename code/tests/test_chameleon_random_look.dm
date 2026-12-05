/// Chameleon looks never include a type marked `chameleon_forbidden`:
/// suit hoods and hardsuit helmets for hats, Lamarr's mask for masks.
/datum/unit_test/chameleon_random_look

/datum/unit_test/chameleon_random_look/Run()
	for(var/obj/item/forbidden_type as anything in list(/obj/item/clothing/head/hooded, /obj/item/clothing/head/helmet/space/hardsuit, /obj/item/clothing/mask/facehugger/lamarr))
		TEST_ASSERT(forbidden_type::chameleon_forbidden, "[forbidden_type] can exist only with its suit or as a mob, but is not chameleon_forbidden")

	var/obj/item/clothing/head/chameleon/hat = allocate(/obj/item/clothing/head/chameleon)
	var/datum/action/item_action/chameleon/change/hat/hat_action = locate() in hat.actions
	TEST_ASSERT_NOTNULL(hat_action, "the chameleon hat has no hat action")
	TEST_ASSERT(hat_action.chameleon_typecache[/obj/item/clothing/head/hooded], "suit hoods are not hat types, so this test checks nothing")
	TEST_ASSERT(hat_action.chameleon_typecache[/obj/item/clothing/head/helmet/space/hardsuit], "hardsuit helmets are not hat types, so this test checks nothing")
	check_looks(hat_action)

	var/obj/item/clothing/mask/chameleon/mask = allocate(/obj/item/clothing/mask/chameleon)
	var/datum/action/item_action/chameleon/change/mask/mask_action = locate() in mask.actions
	TEST_ASSERT_NOTNULL(mask_action, "the chameleon mask has no mask action")
	TEST_ASSERT(mask_action.chameleon_typecache[/obj/item/clothing/mask/facehugger/lamarr], "Lamarr's mask is not a mask type, so this test checks nothing")
	check_looks(mask_action)

/datum/unit_test/chameleon_random_look/proc/check_looks(datum/action/item_action/chameleon/change/action)
	var/list/looks = action.chameleon_list[action.chameleon_name]
	TEST_ASSERT(length(looks) > 0, "[action.chameleon_name] has no looks")
	for(var/look_name in looks)
		var/obj/item/look_type = looks[look_name]
		TEST_ASSERT(!look_type::chameleon_forbidden, "[action.chameleon_name] look [look_name] is a forbidden type ([look_type])")
