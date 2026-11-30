/// Random chameleon looks never pick a type that cannot be built on its own:
/// suit hoods and hardsuit helmets for hats, Lamarr's mask for masks.
/datum/unit_test/chameleon_random_look

/datum/unit_test/chameleon_random_look/Run()
	var/obj/item/clothing/head/chameleon/hat = allocate(/obj/item/clothing/head/chameleon)
	var/datum/action/item_action/chameleon/change/hat/hat_action = locate() in hat.actions
	TEST_ASSERT_NOTNULL(hat_action, "the chameleon hat has no hat action")

	var/list/hat_looks = hat_action.chameleon_list[hat_action.chameleon_name]
	var/suit_bound_looks = 0
	for(var/look_name in hat_looks)
		if(is_suit_bound_head(hat_looks[look_name]))
			suit_bound_looks++
	TEST_ASSERT(suit_bound_looks > 0, "no suit hood or hardsuit helmet among the hat looks, so this test checks nothing")

	var/list/random_hat_looks = hat_action.random_look_names()
	TEST_ASSERT(length(random_hat_looks) > 0, "the hat has no random looks left")
	for(var/look_name in random_hat_looks)
		TEST_ASSERT(!is_suit_bound_head(hat_looks[look_name]), "random hat look [look_name] needs a suit ([hat_looks[look_name]])")

	var/obj/item/clothing/mask/chameleon/mask = allocate(/obj/item/clothing/mask/chameleon)
	var/datum/action/item_action/chameleon/change/mask/mask_action = locate() in mask.actions
	TEST_ASSERT_NOTNULL(mask_action, "the chameleon mask has no mask action")
	var/list/mask_looks = mask_action.random_look_names()
	for(var/look_name in mask_looks)
		TEST_ASSERT(!ispath(mask_looks[look_name], /obj/item/clothing/mask/facehugger/lamarr), "random mask look [look_name] is Lamarr's mask")

/datum/unit_test/chameleon_random_look/proc/is_suit_bound_head(look_type)
	return ispath(look_type, /obj/item/clothing/head/hooded) || ispath(look_type, /obj/item/clothing/head/helmet/space/hardsuit)
