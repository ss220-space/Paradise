/// A per-mob action speed modifier, which View Variables must keep editable.
/datum/actionspeed_modifier/shared_instance_guard_test
	variable = TRUE

/// A per-mob movespeed modifier, which View Variables must keep editable.
/datum/movespeed_modifier/shared_instance_guard_test
	variable = TRUE

/// Checks that every entry of each shared cache carries `DF_SHARED_INSTANCE`.
/datum/unit_test/shared_instance_caches_flagged

/datum/unit_test/shared_instance_caches_flagged/Run()
	// The modifier caches fill on first use.
	get_cached_actionspeed_modifier(/datum/actionspeed_modifier/base)
	get_cached_movespeed_modifier(/datum/movespeed_modifier/yellow_orb)

	var/list/chemical_reactions = list()
	for(var/reagent in GLOB.chemical_reactions_list)
		chemical_reactions |= GLOB.chemical_reactions_list[reagent]

	var/list/caches = list(
		"actionspeed_modification_cache" = GLOB.actionspeed_modification_cache,
		"movespeed_modification_cache" = GLOB.movespeed_modification_cache,
		"armor_cache" = GLOB.armor_cache,
		"armor_by_type" = GLOB.armor_by_type,
		"species_prototypes" = GLOB.species_prototypes,
		"tts_seeds" = SStts.tts_seeds,
		"elements_by_type" = SSdcs.elements_by_type,
		"all_languages" = GLOB.all_languages,
		"strippable_human_items" = GLOB.strippable_human_items,
		"strippable_alien_humanoid_items" = GLOB.strippable_alien_humanoid_items,
		"strippable_corgi_items" = GLOB.strippable_corgi_items,
		"strippable_muhtar_items" = GLOB.strippable_muhtar_items,
		"strippable_slugcat_items" = GLOB.strippable_slugcat_items,
		"strippable_snake_items" = GLOB.strippable_snake_items,
		"strippable_mouse_items" = GLOB.strippable_mouse_items,
		"strippable_parrot_items" = GLOB.strippable_parrot_items,
		"chemical_reactions_list" = chemical_reactions,
	)
	for(var/cache_name in caches)
		var/list/cache = caches[cache_name]
		if(!length(cache))
			TEST_FAIL("[cache_name] is empty, so the walk checks nothing")
			continue
		for(var/key in cache)
			var/datum/entry = cache[key] || key
			if(!(entry.datum_flags & DF_SHARED_INSTANCE))
				TEST_FAIL("[cache_name] holds [entry.type] without DF_SHARED_INSTANCE")
				break

/// Checks that View Variables refuses to edit a shared instance, the flag included, and still edits a per-mob modifier.
/datum/unit_test/shared_instance_refuses_vv_edit

/datum/unit_test/shared_instance_refuses_vv_edit/Run()
	var/datum/actionspeed_modifier/cached = get_cached_actionspeed_modifier(/datum/actionspeed_modifier/base)
	var/old_flags = cached.datum_flags
	var/old_slowdown = cached.multiplicative_slowdown
	var/flags_edited = cached.vv_edit_var(NAMEOF(cached, datum_flags), NONE)
	var/flags_after = cached.datum_flags
	cached.datum_flags = old_flags
	var/slowdown_edited = cached.vv_edit_var(NAMEOF(cached, multiplicative_slowdown), 0)
	var/slowdown_after = cached.multiplicative_slowdown
	cached.multiplicative_slowdown = old_slowdown
	cached.datum_flags = old_flags

	var/datum/armor/shared_armor = getArmor()
	var/old_armor_flags = shared_armor.datum_flags
	var/old_armor_tag = shared_armor.tag
	var/old_armor_melee = shared_armor.melee
	var/armor_edited = shared_armor.vv_edit_var(NAMEOF(shared_armor, melee), 50)
	var/armor_melee_after = shared_armor.melee
	var/armor_tag_after = shared_armor.tag
	shared_armor.melee = old_armor_melee
	shared_armor.tag = old_armor_tag
	shared_armor.datum_flags = old_armor_flags

	TEST_ASSERT_NOT(flags_edited, "vv_edit_var() let datum_flags of a shared instance be cleared")
	TEST_ASSERT_EQUAL(flags_after, old_flags, "datum_flags of a shared instance changed")
	TEST_ASSERT_NOT(slowdown_edited, "vv_edit_var() accepted an edit of the shared base actionspeed modifier")
	TEST_ASSERT_EQUAL(slowdown_after, old_slowdown, "The shared base actionspeed modifier changed")
	TEST_ASSERT_NOT(armor_edited, "vv_edit_var() accepted an edit of a shared armor datum")
	TEST_ASSERT_EQUAL(armor_melee_after, old_armor_melee, "A shared armor datum's melee rating changed")
	TEST_ASSERT_EQUAL(armor_tag_after, old_armor_tag, "A refused edit changed a shared armor datum's tag")

	var/datum/actionspeed_modifier/own_actionspeed = new /datum/actionspeed_modifier/shared_instance_guard_test
	var/actionspeed_accepted = own_actionspeed.vv_edit_var(NAMEOF(own_actionspeed, multiplicative_slowdown), 2)
	var/actionspeed_after = own_actionspeed.multiplicative_slowdown
	qdel(own_actionspeed)
	var/datum/movespeed_modifier/own_movespeed = new /datum/movespeed_modifier/shared_instance_guard_test
	var/movespeed_accepted = own_movespeed.vv_edit_var(NAMEOF(own_movespeed, multiplicative_slowdown), 2)
	var/movespeed_after = own_movespeed.multiplicative_slowdown
	var/flag_set = own_movespeed.vv_edit_var(NAMEOF(own_movespeed, datum_flags), own_movespeed.datum_flags | DF_SHARED_INSTANCE)
	var/flag_after = own_movespeed.datum_flags & DF_SHARED_INSTANCE
	var/text_flags_set = own_movespeed.vv_edit_var(NAMEOF(own_movespeed, datum_flags), "[DF_SHARED_INSTANCE]")
	qdel(own_movespeed)
	TEST_ASSERT_NOT(flag_set, "vv_edit_var() let DF_SHARED_INSTANCE be set on a datum")
	TEST_ASSERT_NOT(flag_after, "A refused edit set DF_SHARED_INSTANCE")
	TEST_ASSERT_NOT(text_flags_set, "vv_edit_var() accepted a text value for datum_flags")
	TEST_ASSERT(actionspeed_accepted, "vv_edit_var() refused an edit of a per-mob actionspeed modifier")
	TEST_ASSERT_EQUAL(actionspeed_after, 2, "The per-mob actionspeed modifier was not edited")
	TEST_ASSERT(movespeed_accepted, "vv_edit_var() refused an edit of a per-mob movespeed modifier")
	TEST_ASSERT_EQUAL(movespeed_after, 2, "The per-mob movespeed modifier was not edited")

/// Checks that View Variables and admin proc calls refuse to delete a shared instance, and that per-mob datums stay deletable.
/datum/unit_test/shared_instance_refuses_vv_delete

/datum/unit_test/shared_instance_refuses_vv_delete/Run()
	var/datum/actionspeed_modifier/cached = get_cached_actionspeed_modifier(/datum/actionspeed_modifier/base)
	TEST_ASSERT_NOT(cached.can_vv_delete(), "The shared base actionspeed modifier allows admin deletion")
	var/datum/language/language = GLOB.all_languages[LANGUAGE_GALACTIC_COMMON]
	TEST_ASSERT_NOTNULL(language, "No Galactic Common language")
	TEST_ASSERT_NOT(language.can_vv_delete(), "A shared language allows admin deletion")

	var/datum/actionspeed_modifier/own_actionspeed = new /datum/actionspeed_modifier/shared_instance_guard_test
	var/own_deletable = own_actionspeed.can_vv_delete()
	qdel(own_actionspeed)
	TEST_ASSERT(own_deletable, "A per-mob actionspeed modifier refuses admin deletion")

	var/list/own_strippables = create_strippable_list(list(/datum/strippable_item/pet_collar))
	var/datum/strippable_item/own_strippable = own_strippables[own_strippables[1]]
	var/own_strippable_deletable = own_strippable.can_vv_delete()
	qdel(own_strippable)
	TEST_ASSERT(own_strippable_deletable, "A per-mob strippable item refuses admin deletion")

	var/datum/proc_target = new
	var/datum/protected = admin_proccall_protected_deletion(proc_target, "qdel_and_find_ref_if_fail", list(cached, TRUE))
	qdel(proc_target)
	TEST_ASSERT_EQUAL(protected, cached, "An admin call of a datum's qdel_and_find_ref_if_fail() can delete a shared instance")

/// Checks that the per-object "Modify Armor" write changes only that object and keeps every rating in its place.
/datum/unit_test/set_armor_from_list_keeps_ratings

/datum/unit_test/set_armor_from_list_keeps_ratings/Run()
	var/obj/item/edited = allocate(/obj/item)
	var/obj/item/other = allocate(/obj/item)
	var/datum/armor/shared_armor = edited.armor
	var/list/shared_ratings = shared_armor.getList()
	// Nine different values, so a rating passed to the wrong slot shows.
	var/list/new_ratings = list(MELEE = 11, BULLET = 12, LASER = 13, ENERGY = 14, BOMB = 15, BIO = 16, FIRE = 17, ACID = 18, MAGIC = 19)
	var/list/armor_cache_before = GLOB.armor_cache.Copy()

	var/set_on_live = edited.set_armor_from_list(new_ratings)
	var/obj/item/deleted = allocate(/obj/item)
	qdel(deleted)
	var/set_on_deleted = deleted.set_armor_from_list(new_ratings)
	var/datum/armor/new_armor = edited.armor
	var/list/edited_ratings = new_armor.getList()
	edited.set_armor_from_list(list(MELEE = 21))
	var/datum/armor/partial_armor = edited.armor
	var/list/partial_ratings = partial_armor.getList()
	var/datum/armor/other_armor = other.armor
	var/list/shared_ratings_after = shared_armor.getList()

	edited.set_armor(shared_armor)
	for(var/datum/armor/made as anything in list(new_armor, partial_armor))
		if(made != shared_armor && armor_cache_before[made.tag] != made)
			qdel(made, TRUE)

	TEST_ASSERT(set_on_live, "set_armor_from_list() refused a live object")
	TEST_ASSERT_NOT(set_on_deleted, "set_armor_from_list() set armor on a deleted object")
	TEST_ASSERT_NOTEQUAL(new_armor, shared_armor, "set_armor_from_list() kept the shared armor datum")
	for(var/rating in new_ratings)
		TEST_ASSERT_EQUAL(edited_ratings[rating], new_ratings[rating], "set_armor_from_list() set [rating] wrong")
	for(var/rating in new_ratings)
		TEST_ASSERT_EQUAL(partial_ratings[rating], rating == MELEE ? 21 : new_ratings[rating], "set_armor_from_list() with only MELEE set [rating] wrong")
	TEST_ASSERT_EQUAL(other_armor, shared_armor, "set_armor_from_list() changed another object's armor")
	for(var/rating in shared_ratings)
		TEST_ASSERT_EQUAL(shared_ratings_after[rating], shared_ratings[rating], "set_armor_from_list() changed [rating] of the shared armor datum")
