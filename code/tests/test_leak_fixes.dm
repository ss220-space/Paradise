/// Checks that a slime forgets a mob that is deleted while it is the slime's target, leader or friend.
/datum/unit_test/room_test/slime_forgets_deleted_mobs

/datum/unit_test/room_test/slime_forgets_deleted_mobs/Run()
	var/mob/living/simple_animal/slime/slime = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/target = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/leader = allocate(/mob/living/simple_animal/slime)
	var/mob/living/simple_animal/slime/friend = allocate(/mob/living/simple_animal/slime)

	slime.set_target(target)
	slime.set_leader(leader)
	slime.add_friend(friend)
	TEST_ASSERT_EQUAL(slime.Target, target, "The slime did not take the target")
	TEST_ASSERT_EQUAL(slime.Leader, leader, "The slime did not take the leader")
	TEST_ASSERT(friend in slime.Friends, "The slime did not take the friend")

	qdel(target)
	qdel(leader)
	qdel(friend)

	if(slime.Target)
		TEST_FAIL("The slime kept its deleted target in Target")
	if(slime.Leader)
		TEST_FAIL("The slime kept its deleted leader in Leader")
	if(friend in slime.Friends)
		TEST_FAIL("The slime kept its deleted friend in Friends")

/// Checks that a deleted TTS speaker leaves SStts and gives its local speech channel back to SSsounds, while a live speaker keeps its own.
/datum/unit_test/room_test/tts_frees_deleted_speaker_channel

/datum/unit_test/room_test/tts_frees_deleted_speaker_channel/Run()
	var/mob/living/simple_animal/crab/speaker = allocate(/mob/living/simple_animal/crab)
	var/mob/living/simple_animal/crab/other = allocate(/mob/living/simple_animal/crab)
	var/channel = SStts.get_local_channel_by_owner(speaker)
	var/other_channel = SStts.get_local_channel_by_owner(other)
	TEST_ASSERT(channel, "SStts reserved no local channel for the speaker")
	TEST_ASSERT_NOTEQUAL(channel, other_channel, "Two live speakers got the same local channel")
	TEST_ASSERT_EQUAL(SStts.get_local_channel_by_owner(speaker), channel, "A live speaker did not keep its local channel")
	TEST_ASSERT(SSsounds.using_channels[num2text(channel)], "The speaker's local channel is not reserved in SSsounds")

	qdel(speaker)

	TEST_ASSERT(!(speaker in SStts.tts_local_channels_by_owner), "SStts kept the deleted speaker in tts_local_channels_by_owner")
	TEST_ASSERT_NULL(SSsounds.using_channels[num2text(channel)], "The deleted speaker's local channel was not given back to SSsounds")
	TEST_ASSERT_EQUAL(SStts.get_local_channel_by_owner(other), other_channel, "The live speaker lost its local channel")
	TEST_ASSERT(!(channel in SSsounds.using_channels_by_datum["NO_DATUM"]), "SSsounds still lists the freed channel among the datumless ones")

	// Speech that arrives after the speaker is deleted must not store it again: nothing would free that entry.
	SStts.get_local_channel_by_owner(speaker)
	TEST_ASSERT(!(speaker in SStts.tts_local_channels_by_owner), "A deleted speaker was stored again in tts_local_channels_by_owner")
	TEST_ASSERT(SSsounds.using_channels[num2text(other_channel)], "The live speaker's local channel was freed")

/// Checks that the vent clog event lets go of its vents once it is killed.
/datum/unit_test/room_test/vent_clog_kill_clears_vents

/datum/unit_test/room_test/vent_clog_kill_clears_vents/Run()
	var/obj/machinery/atmospherics/components/unary/vent_scrubber/vent = allocate(/obj/machinery/atmospherics/components/unary/vent_scrubber)
	var/datum/event/vent_clog/event = allocate(/datum/event/vent_clog, null, TRUE)
	event.vents += vent

	event.kill()

	TEST_ASSERT_EQUAL(length(event.vents), 0, "The vent clog event kept its vents after kill()")

/// Checks that a spawners menu lets go of its ghost once the ghost is deleted.
/datum/unit_test/room_test/spawners_menu_forgets_deleted_ghost

/datum/unit_test/room_test/spawners_menu_forgets_deleted_ghost/Run()
	// A ghost made from a body, as on death; one made on a bare turf looks for a latejoin spawn the test map lacks.
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	var/datum/spawners_menu/menu = new(ghost)
	TEST_ASSERT_EQUAL(menu.owner, ghost, "The spawners menu did not take its ghost")

	qdel(ghost)

	TEST_ASSERT_NULL(menu.owner, "The spawners menu kept its deleted ghost in owner")

/// Checks that a ghost reuses one mini-games explorer, and that the explorer and the ghost let go of each other once the ghost is deleted.
/datum/unit_test/room_test/minigames_explorer_forgets_deleted_ghost

/datum/unit_test/room_test/minigames_explorer_forgets_deleted_ghost/Run()
	// A ghost made from a body, as on death; one made on a bare turf looks for a latejoin spawn the test map lacks.
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	// The verb itself runs its body asynchronously through SSverbs, so the test calls the body.
	ghost.__gvb_open_minigames_menu()
	var/datum/minigames_explorer/explorer = ghost.minigames_explorer
	TEST_ASSERT_NOTNULL(explorer, "Opening the mini-games menu made no explorer")
	TEST_ASSERT_EQUAL(explorer.owner, ghost, "The mini-games explorer did not take its ghost")
	ghost.__gvb_open_minigames_menu()
	TEST_ASSERT_EQUAL(ghost.minigames_explorer, explorer, "Opening the mini-games menu again made a new explorer")

	qdel(ghost)

	TEST_ASSERT(QDELETED(explorer), "The mini-games explorer outlived its deleted ghost")
	TEST_ASSERT_NULL(explorer.owner, "The mini-games explorer kept its deleted ghost in owner")
	TEST_ASSERT_NULL(ghost.minigames_explorer, "The deleted ghost still holds its mini-games explorer")

/// Checks that a deleted stationary machinegun lets go of its gun, and a deleted folded one lets go of its structure.
/datum/unit_test/room_test/stationary_machinegun_clears_refs

/datum/unit_test/room_test/stationary_machinegun_clears_refs/Run()
	var/obj/structure/stationary_machinegun/planted = allocate(/obj/structure/stationary_machinegun)
	TEST_ASSERT_NOTNULL(planted.internal_gun, "The machinegun has no internal gun")
	// A buckled gunner is unbuckled during the delete, which still needs the gun.
	TEST_ASSERT(planted.buckle_mob(allocate(/mob/living/carbon/human), force = TRUE), "The machinegun did not buckle the gunner")
	qdel(planted)
	TEST_ASSERT_NULL(planted.internal_gun, "The deleted machinegun kept its internal gun")
	TEST_ASSERT_NULL(planted.item, "The deleted machinegun kept its item")

	// Folded: the structure sits inside its item, as after dragging it onto a user.
	var/obj/structure/stationary_machinegun/folded = allocate(/obj/structure/stationary_machinegun)
	var/obj/item/stationary_machinegun/item = folded.item
	item.forceMove(run_loc_floor_bottom_left)
	folded.forceMove(item)
	TEST_ASSERT_EQUAL(item.origin, folded, "The folded item does not point to its structure")
	qdel(item)
	TEST_ASSERT(QDELETED(folded), "Deleting the folded item did not delete the structure inside it")
	TEST_ASSERT_NULL(item.origin, "The deleted folded item kept its structure in origin")

/// Checks that a spell deleted without RemoveSpell() leaves its mind's and its mob's spell lists.
/datum/unit_test/room_test/deleted_spell_leaves_spell_lists

/datum/unit_test/room_test/deleted_spell_leaves_spell_lists/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.mind_initialize()
	var/datum/action/cooldown/spell/vamp_specialize/mind_spell = new
	human.mind.AddSpell(mind_spell)
	// A mind transfer adds the mind's spells again, so the list can hold a spell twice.
	LAZYADD(human.mind.spell_list, mind_spell)
	var/datum/action/cooldown/spell/vamp_specialize/mob_spell = new
	human.AddSpell(mob_spell)
	TEST_ASSERT(mind_spell in human.mind.spell_list, "The mind did not take the spell")
	TEST_ASSERT(mob_spell in human.mob_spell_list, "The mob did not take the spell")

	// As vamp_specialize/ui_act does once a subclass is picked.
	qdel(mind_spell)
	qdel(mob_spell)

	TEST_ASSERT(!(mind_spell in human.mind.spell_list), "The mind kept the deleted spell in spell_list")
	TEST_ASSERT(!(mob_spell in human.mob_spell_list), "The mob kept the deleted spell in mob_spell_list")

/// Checks that a touch spell forgets its hand when something other than the spell deletes it, and can be cast again.
/datum/unit_test/room_test/touch_spell_forgets_deleted_hand

/datum/unit_test/room_test/touch_spell_forgets_deleted_hand/Run()
	var/mob/living/carbon/human/caster = allocate(/mob/living/carbon/human)
	var/datum/action/cooldown/spell/touch/healtouch/shaman/spell = new
	caster.AddSpell(spell)
	spell.cast(caster)
	var/obj/item/melee/touch_attack/hand = spell.attached_hand
	TEST_ASSERT_NOTNULL(hand, "The spell gave its caster no hand")
	TEST_ASSERT(spell.is_action_active(), "The spell is not active while its hand is out")

	// As the ash rune does once the shaman touches it.
	qdel(hand)

	TEST_ASSERT_NULL(spell.attached_hand, "The spell kept its deleted hand")
	TEST_ASSERT(!spell.is_action_active(), "The spell stayed active without a hand")

	spell.cast(caster)
	TEST_ASSERT_NOTNULL(spell.attached_hand, "The spell gave no new hand after the old one was deleted")
	TEST_ASSERT(spell.attached_hand != hand, "The spell gave its deleted hand again")

	// A hand outside its caster is not dropped when it is deleted, so only the deletion itself can refund the cooldown.
	hand = spell.attached_hand
	hand.forceMove(run_loc_floor_bottom_left)
	spell.next_use_time = world.time + spell.cooldown_time
	qdel(hand)
	TEST_ASSERT_NULL(spell.attached_hand, "The spell kept a hand deleted outside its caster")
	TEST_ASSERT(spell.next_use_time <= world.time, "The spell stayed on cooldown although its hand was not used")

/// Checks that a touch spell keeps its new hand when an older one is deleted.
/datum/unit_test/room_test/touch_spell_keeps_track_of_new_hand

/datum/unit_test/room_test/touch_spell_keeps_track_of_new_hand/Run()
	var/mob/living/carbon/human/caster = allocate(/mob/living/carbon/human)
	var/datum/action/cooldown/spell/touch/healtouch/shaman/spell = new
	caster.AddSpell(spell)
	spell.cast(caster)
	var/obj/item/melee/touch_attack/old_hand = spell.attached_hand
	old_hand.forceMove(run_loc_floor_bottom_left)
	spell.cast(caster)
	var/obj/item/melee/touch_attack/new_hand = spell.attached_hand
	TEST_ASSERT(new_hand && new_hand != old_hand, "The spell gave no second hand")

	qdel(old_hand)

	TEST_ASSERT(!QDELETED(new_hand), "The new hand was deleted together with the old one")
	TEST_ASSERT_EQUAL(spell.attached_hand, new_hand, "The spell lost track of its new hand")

/// Checks that an aoe spell made without a target keeps its targeting only while it has an owner, and that the targeting always sees the current owner.
/datum/unit_test/room_test/aoe_spell_targeting_follows_owner

/datum/unit_test/room_test/aoe_spell_targeting_follows_owner/Run()
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	var/datum/action/cooldown/spell/aoe/blind/spell = new
	TEST_ASSERT_NULL(spell.targeting, "A new aoe spell made its targeting before it was used")

	spell.Grant(first)
	var/list/targets = spell.get_things_to_cast_on(first)
	TEST_ASSERT_NOTNULL(spell.targeting, "The aoe spell made no targeting for its cast")
	TEST_ASSERT_EQUAL(spell.targeting.owner, first, "The aoe spell's targeting does not see its owner")
	TEST_ASSERT(second in targets, "The aoe spell did not find the mob next to its owner")
	TEST_ASSERT(!(first in targets), "The aoe spell targeted its own owner")

	var/datum/aoe_targeting/old_targeting = spell.targeting
	spell.Grant(second)
	TEST_ASSERT_NULL(spell.targeting, "The aoe spell kept its targeting after it was removed from its first owner")
	TEST_ASSERT(QDELETED(old_targeting), "The aoe spell's old targeting was not deleted")
	targets = spell.get_things_to_cast_on(second)
	TEST_ASSERT_EQUAL(spell.targeting.owner, second, "The aoe spell's targeting did not follow it to the second owner")
	TEST_ASSERT(first in targets, "The moved aoe spell did not find its first owner")
	TEST_ASSERT(!(second in targets), "The moved aoe spell targeted its new owner")

	old_targeting = spell.targeting
	qdel(second)
	TEST_ASSERT_NULL(spell.owner, "The aoe spell kept its deleted owner")
	TEST_ASSERT_NULL(spell.targeting, "An ownerless aoe spell kept its targeting")
	TEST_ASSERT(QDELETED(old_targeting), "The ownerless aoe spell's targeting was not deleted")
	TEST_ASSERT_NULL(old_targeting.parent, "The deleted targeting kept its spell")
	qdel(spell)

/// Checks that a list-target spell made without a target keeps its targeting only while it has an owner, and that the targeting always sees the current owner.
/datum/unit_test/room_test/list_target_spell_targeting_follows_owner

/datum/unit_test/room_test/list_target_spell_targeting_follows_owner/Run()
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	var/datum/action/cooldown/spell/list_target/remotetalk/spell = new
	TEST_ASSERT_NULL(spell.targeting, "A new list-target spell made its targeting before it was used")

	spell.Grant(first)
	spell.get_list_targets(first, spell.target_radius)
	TEST_ASSERT_NOTNULL(spell.targeting, "The list-target spell made no targeting for its cast")
	TEST_ASSERT_EQUAL(spell.targeting.owner, first, "The list-target spell's targeting does not see its owner")

	var/datum/aoe_targeting/old_targeting = spell.targeting
	spell.Grant(second)
	TEST_ASSERT_NULL(spell.targeting, "The list-target spell kept its targeting after it was removed from its first owner")
	TEST_ASSERT(QDELETED(old_targeting), "The list-target spell's old targeting was not deleted")
	spell.get_list_targets(second, spell.target_radius)
	TEST_ASSERT_EQUAL(spell.targeting.owner, second, "The list-target spell's targeting did not follow it to the second owner")

	old_targeting = spell.targeting
	qdel(second)
	TEST_ASSERT_NULL(spell.owner, "The list-target spell kept its deleted owner")
	TEST_ASSERT_NULL(spell.targeting, "An ownerless list-target spell kept its targeting")
	TEST_ASSERT(QDELETED(old_targeting), "The ownerless list-target spell's targeting was not deleted")
	TEST_ASSERT_NULL(old_targeting.parent, "The deleted targeting kept its spell")
	qdel(spell)

/// Checks that the spells a statue and a space dragon give themselves are deleted with them.
/datum/unit_test/room_test/mob_innate_aoe_spells_are_deleted

/datum/unit_test/room_test/mob_innate_aoe_spells_are_deleted/Run()
	for(var/mob_type in list(/mob/living/simple_animal/hostile/statue, /mob/living/simple_animal/hostile/megafauna/dragon/space_dragon))
		var/mob/living/spell_mob = allocate(mob_type)
		var/list/spells = list()
		for(var/datum/action/cooldown/spell/spell in spell_mob.actions)
			spells += spell
		TEST_ASSERT(length(spells), "[mob_type] did not get its spells")
		qdel(spell_mob)
		for(var/datum/action/cooldown/spell/spell as anything in spells)
			if(!QDELETED(spell))
				TEST_FAIL("[spell.type] was not deleted with [mob_type]")
				qdel(spell)

/// Checks that blood drawn from a mob still carries its DNA but does not keep the mob after it is deleted.
/datum/unit_test/room_test/blood_sample_forgets_deleted_donor

/datum/unit_test/room_test/blood_sample_forgets_deleted_donor/Run()
	var/mob/living/carbon/human/lesser/monkey/donor = allocate(/mob/living/carbon/human/lesser/monkey)
	var/obj/item/reagent_containers/cup/glass/drinkingglass/glass = allocate(/obj/item/reagent_containers/cup/glass/drinkingglass)
	var/donor_dna = donor.dna.unique_enzymes
	TEST_ASSERT(donor.transfer_blood_to(glass, 10), "No blood was drawn from the donor")
	var/datum/reagent/blood/blood = glass.reagents.get_reagent(/datum/reagent/blood)
	TEST_ASSERT_NOTNULL(blood, "The glass holds no blood")
	TEST_ASSERT_EQUAL(blood.data["blood_DNA"], donor_dna, "The blood does not carry the donor's DNA")

	qdel(donor)

	for(var/key in blood.data)
		if(blood.data[key] == donor)
			TEST_FAIL("The blood sample kept its deleted donor in data\[[key]\]")

/// Checks that the code reading a blood sample's donor finds the live donor behind the weakref.
/datum/unit_test/room_test/blood_sample_donor_readers

/datum/unit_test/room_test/blood_sample_donor_readers/Run()
	var/mob/living/carbon/human/lesser/monkey/donor = allocate(/mob/living/carbon/human/lesser/monkey)
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/reagent_containers/syringe/syringe = allocate(/obj/item/reagent_containers/syringe)
	var/obj/item/bee_briefcase/briefcase = allocate(/obj/item/bee_briefcase)
	TEST_ASSERT(donor.transfer_blood_to(syringe, 10), "No blood was drawn from the donor")
	var/datum/reagent/blood/blood = syringe.reagents.get_reagent(/datum/reagent/blood)
	TEST_ASSERT_NOTNULL(blood, "The syringe holds no blood")

	var/turf/floor = run_loc_floor_bottom_left
	blood.reaction_turf(floor, 5)
	TEST_ASSERT_NOTNULL(locate(/obj/effect/decal/cleanable/blood) in floor, "Blood from a live human donor left no blood on the floor")

	// The injection empties the syringe.
	briefcase.attackby(syringe, user)
	TEST_ASSERT(donor in briefcase.blood_list, "The bee briefcase did not take the blood's donor as a friend")
	LAZYCLEARLIST(briefcase.blood_list)

/// Checks that a cryopod does not keep its despawned occupant in its recursive contents.
/datum/unit_test/room_test/cryopod_despawn_forgets_occupant

/datum/unit_test/room_test/cryopod_despawn_forgets_occupant/Run()
	var/obj/machinery/cryopod/pod = allocate(/obj/machinery/cryopod)
	pod.control_computer = allocate(/obj/machinery/computer/cryopod)
	pod.syndicate = TRUE
	var/mob/living/carbon/human/occupant = allocate(/mob/living/carbon/human)
	pod.take_occupant(occupant)
	TEST_ASSERT(occupant in LAZYACCESS(pod.important_recursive_contents, RECURSIVE_CONTENTS_HEARING_SENSITIVE), "The pod did not add its occupant to its hearing recursive contents")

	pod.despawn_occupant()

	TEST_ASSERT(QDELETED(occupant), "The pod did not delete its occupant")
	if(occupant in LAZYACCESS(pod.important_recursive_contents, RECURSIVE_CONTENTS_HEARING_SENSITIVE))
		TEST_FAIL("The pod kept its despawned occupant in its hearing recursive contents")

/// Checks that a ghost made inside its body, as ghostize() makes it, is not kept in the body's hearing recursive contents or carried by the body into grid cells.
/datum/unit_test/room_test/ghost_leaves_body_hearing_contents

/datum/unit_test/room_test/ghost_leaves_body_hearing_contents/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	TEST_ASSERT_EQUAL(ghost.loc, get_turf(body), "The ghost did not move from its body to the body's turf")
	TEST_ASSERT(HAS_TRAIT(ghost, TRAIT_HEARING_SENSITIVE), "The ghost is not hearing sensitive")
	if(ghost in LAZYACCESS(body.important_recursive_contents, RECURSIVE_CONTENTS_HEARING_SENSITIVE))
		TEST_FAIL("The body kept its ghost in its hearing recursive contents after the ghost left it")
	qdel(ghost)

	var/turf/body_turf = get_turf(body)
	var/turf/far_turf = locate(body_turf.x + SPATIAL_GRID_CELLSIZE, body_turf.y, body_turf.z)
	if(!far_turf)
		far_turf = locate(body_turf.x - SPATIAL_GRID_CELLSIZE, body_turf.y, body_turf.z)
	TEST_ASSERT_NOTNULL(far_turf, "No turf one grid cell away from the body")
	body.forceMove(far_turf)
	var/datum/spatial_grid_cell/far_cell = SSspatial_grid.get_cell_of(body)
	if(ghost in far_cell.hearing_contents)
		TEST_FAIL("The body carried its deleted ghost into the hearing contents of a new grid cell")

/// Checks that a gas turbine and its compressor drop their links to each other, and a turbine computer drops its compressor, when one of them is deleted.
/datum/unit_test/room_test/turbine_pair_clears_deleted_refs

/datum/unit_test/room_test/turbine_pair_clears_deleted_refs/Run()
	var/turf/compressor_turf = run_loc_floor_bottom_left
	var/turf/turbine_turf = get_step(compressor_turf, NORTH)
	// A compressor faces south by default, so its turbine stands north of it and faces north.
	var/obj/machinery/power/compressor/compressor = allocate(/obj/machinery/power/compressor, compressor_turf)
	var/obj/machinery/computer/turbine_computer/computer = allocate(/obj/machinery/computer/turbine_computer, get_step(compressor_turf, EAST))
	var/obj/machinery/power/turbine/turbine = allocate(/obj/machinery/power/turbine, turbine_turf)
	turbine.setDir(NORTH)
	turbine.locate_machinery()
	TEST_ASSERT_EQUAL(turbine.compressor, compressor, "The turbine did not link to the compressor")
	TEST_ASSERT_EQUAL(compressor.turbine, turbine, "The compressor did not link to the turbine")

	qdel(turbine)
	TEST_ASSERT_NULL(compressor.turbine, "The compressor kept its deleted turbine")
	TEST_ASSERT_NULL(turbine.compressor, "The deleted turbine kept its compressor")
	TEST_ASSERT(compressor.stat & BROKEN, "The compressor is not broken without its turbine")

	turbine = allocate(/obj/machinery/power/turbine, turbine_turf)
	turbine.setDir(NORTH)
	turbine.locate_machinery()
	TEST_ASSERT_EQUAL(compressor.turbine, turbine, "The compressor did not link to a new turbine")
	computer.set_compressor(compressor)
	computer.set_throttle(0.5)
	TEST_ASSERT_EQUAL(compressor.throttle, 0.5, "The turbine computer did not set its compressor's throttle")

	// The compressor moves to another turbine, as a wrench turn does; the old turbine still points at it.
	var/obj/machinery/power/turbine/other_turbine = allocate(/obj/machinery/power/turbine, get_step(turbine_turf, EAST))
	compressor.set_turbine(other_turbine)
	var/obj/machinery/power/turbine/last_turbine = allocate(/obj/machinery/power/turbine, get_step(get_step(compressor_turf, EAST), EAST))
	last_turbine.set_compressor(compressor)
	TEST_ASSERT(!(compressor.stat & BROKEN), "The compressor is broken with a turbine")

	// Deleting a turbine the compressor has left does not unlink the compressor from its new one.
	qdel(turbine)
	TEST_ASSERT_EQUAL(compressor.turbine, other_turbine, "Deleting an old turbine unlinked the compressor from its new one")
	TEST_ASSERT(!(compressor.stat & BROKEN), "Deleting an old turbine broke the compressor")
	TEST_ASSERT_NULL(turbine.compressor, "The deleted old turbine kept the compressor")

	// A turbine that points at the compressor drops it when it is deleted, even when the compressor points elsewhere.
	qdel(compressor)
	TEST_ASSERT_NULL(last_turbine.compressor, "The turbine kept its deleted compressor")
	TEST_ASSERT(last_turbine.stat & BROKEN, "The turbine is not broken without its compressor")
	TEST_ASSERT_NULL(computer.compressor, "The turbine computer kept its deleted compressor")
	// A throttle drag that reaches the computer after its compressor is gone does nothing, without a runtime.
	computer.set_throttle(0.2)
	TEST_ASSERT_NULL(compressor.turbine, "The deleted compressor kept its turbine")

/// Checks that an IPC made a cyborg by Robotize() gets a live positronic MMI with its name, and that no posibrain organ is created and deleted on the way.
/datum/unit_test/room_test/robotize_gives_ipc_positronic_mmi

/datum/unit_test/room_test/robotize_gives_ipc_positronic_mmi/Run()
	var/mob/living/carbon/human/machine/ipc = allocate(/mob/living/carbon/human/machine)
	ipc.real_name = "Robotize Test IPC"
	ipc.dna.real_name = ipc.real_name
	ipc.mind_initialize()
	ipc.mind.assigned_role = JOB_TITLE_CYBORG
	// mind.transfer_to() resets the combos of a known martial art, which reads hud_used, and a body that never had a client has no HUD.
	ipc.mind.martial_art = null
	var/obj/item/organ/internal/brain/own_brain = ipc.get_int_organ(/obj/item/organ/internal/brain)
	var/posibrain_qdels = posibrain_qdel_count()

	var/mob/living/silicon/robot/borg = ipc.Robotize(null, FALSE)
	var/obj/item/mmi/mmi = borg.mmi
	// The borg drops its MMI when deleted, so both go.
	LAZYADD(allocated, list(borg, mmi))

	// Robotize() deletes the IPC's body, and its own posibrain organ with it.
	var/expected_qdels = posibrain_qdels + (QDELETED(own_brain) ? 1 : 0)
	TEST_ASSERT_EQUAL(posibrain_qdel_count(), expected_qdels, "Robotize() created and deleted a posibrain organ for the IPC's MMI")
	TEST_ASSERT(istype(mmi, /obj/item/mmi/robotic_brain/positronic), "The IPC's cyborg got [mmi?.type] instead of a positronic MMI")
	TEST_ASSERT(!QDELETED(mmi), "The IPC's cyborg holds a deleted MMI")
	TEST_ASSERT(!QDELETED(mmi.brainmob), "The IPC's MMI has no live brainmob")
	TEST_ASSERT_EQUAL(mmi.brainmob.real_name, "Robotize Test IPC", "The IPC's MMI brainmob did not take the IPC's name")
	var/obj/item/mmi/robotic_brain/positronic/posibrain = mmi
	TEST_ASSERT(!posibrain.silenced, "The IPC's positronic MMI starts with its speaker off")

/// Returns how many posibrain organs have been deleted this round.
/datum/unit_test/room_test/robotize_gives_ipc_positronic_mmi/proc/posibrain_qdel_count()
	var/datum/qdel_item/trash = SSgarbage.items[/obj/item/organ/internal/brain/mmi_holder/posibrain]
	return trash?.qdels || 0

/// Checks that a human of another species made a cyborg by Robotize() still gets a plain MMI.
/datum/unit_test/room_test/robotize_keeps_plain_mmi_for_other_species

/datum/unit_test/room_test/robotize_keeps_plain_mmi_for_other_species/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.mind_initialize()
	human.mind.assigned_role = JOB_TITLE_CYBORG
	// mind.transfer_to() resets the combos of a known martial art, which reads hud_used, and a body that never had a client has no HUD.
	human.mind.martial_art = null

	var/mob/living/silicon/robot/borg = human.Robotize(null, FALSE)
	var/obj/item/mmi/mmi = borg.mmi
	LAZYADD(allocated, list(borg, mmi))

	TEST_ASSERT_EQUAL(mmi.type, /obj/item/mmi, "A human's cyborg did not get a plain MMI")

/// Checks that a human whose alt title is the English cyborg title gets a robotic brain from Robotize().
/datum/unit_test/room_test/robotize_cyborg_title_gives_robotic_brain

/datum/unit_test/room_test/robotize_cyborg_title_gives_robotic_brain/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	human.mind_initialize()
	human.mind.assigned_role = JOB_TITLE_CYBORG
	human.mind.role_alt_title = JOB_TITLE_CYBORG
	// mind.transfer_to() resets the combos of a known martial art, which reads hud_used, and a body that never had a client has no HUD.
	human.mind.martial_art = null

	var/mob/living/silicon/robot/borg = human.Robotize(null, FALSE)
	var/obj/item/mmi/mmi = borg.mmi
	LAZYADD(allocated, list(borg, mmi))

	TEST_ASSERT_EQUAL(mmi.type, /obj/item/mmi/robotic_brain, "A human with the cyborg alt title did not get a robotic brain")

/// Checks that create_cyborg_mmi() leaves the human's mind in its body: wabbajack calls it before it moves the mind to the cyborg.
/datum/unit_test/room_test/cyborg_mmi_leaves_mind_in_body

/datum/unit_test/room_test/cyborg_mmi_leaves_mind_in_body/Run()
	var/mob/living/carbon/human/machine/ipc = allocate(/mob/living/carbon/human/machine)
	ipc.mind_initialize()
	var/datum/mind/mind = ipc.mind

	var/obj/item/mmi/mmi = ipc.create_cyborg_mmi(run_loc_floor_bottom_left)
	LAZYADD(allocated, mmi)

	TEST_ASSERT_EQUAL(ipc.mind, mind, "create_cyborg_mmi() moved the IPC's mind out of its body")

/// Checks that an IPC turned into a cyborg by wabbajack gets a positronic MMI with its name and its mind in the cyborg, and that the cyborg's own MMI is not left inside it.
/datum/unit_test/room_test/wabbajack_robot_gives_ipc_positronic_mmi

/datum/unit_test/room_test/wabbajack_robot_gives_ipc_positronic_mmi/Run()
	var/mob/living/carbon/human/machine/ipc = allocate(/mob/living/carbon/human/machine)
	ipc.real_name = "Wabbajack Test IPC"
	ipc.dna.real_name = ipc.real_name
	ipc.mind_initialize()
	var/datum/mind/mind = ipc.mind
	// mind.transfer_to() resets the combos of a known martial art, which reads hud_used, and a body that never had a client has no HUD.
	mind.martial_art = null

	var/mob/living/silicon/robot/borg = wabbajack(ipc, "РОБОТ")
	TEST_ASSERT(isrobot(borg), "wabbajack() with the robot outcome made [borg?.type] instead of a cyborg")
	var/obj/item/mmi/mmi = borg.mmi
	LAZYADD(allocated, list(borg, mmi))

	TEST_ASSERT(istype(mmi, /obj/item/mmi/robotic_brain/positronic), "The IPC's cyborg got [mmi?.type] instead of a positronic MMI")
	TEST_ASSERT(!QDELETED(mmi.brainmob), "The IPC's MMI has no live brainmob")
	TEST_ASSERT_EQUAL(mmi.brainmob.real_name, "Wabbajack Test IPC", "The IPC's MMI brainmob did not take the IPC's name")
	TEST_ASSERT_EQUAL(borg.mind, mind, "The IPC's mind did not move to the cyborg")
	var/mmi_count = 0
	for(var/obj/item/mmi/held_mmi in borg)
		mmi_count++
	TEST_ASSERT_EQUAL(mmi_count, 1, "The cyborg kept the MMI it was created with beside the IPC's one")

/// Checks that each syndicate cyborg type, the ninja one included, holds only the MMI it uses after spawning.
/datum/unit_test/room_test/syndicate_cyborgs_spawn_with_one_mmi

/datum/unit_test/room_test/syndicate_cyborgs_spawn_with_one_mmi/Run()
	var/list/failed_types = list()
	for(var/borg_type in typesof(/mob/living/silicon/robot/syndicate))
		var/mob/living/silicon/robot/borg = allocate(borg_type)
		var/mmi_count = 0
		for(var/obj/item/mmi/held_mmi in borg)
			mmi_count++
		if(mmi_count != 1)
			failed_types += "[borg_type] ([mmi_count])"
	TEST_ASSERT(!length(failed_types), "Syndicate cyborgs spawned with spare MMIs: [jointext(failed_types, ", ")]")

/// Stands in for a `/client` holding the player panel's selection; unit tests cannot create a client.
/datum/vuap_admin_standin
	/// Same var as `/client`, read and written by the player panel helpers.
	var/datum/weakref/vuap_selected_mob_ref
	/// Same var as `/client`: the ckey the player panel looks the player up by.
	var/selectedPlayerCkey
	/// Same var as `/client`: the admin holder whose `Topic()` the panel's actions call.
	var/datum/vuap_holder_standin/holder

/// Checks that the player panel's selection resolves to a live ghost without holding it, and forgets it once it is deleted.
/datum/unit_test/room_test/vuap_selection_forgets_deleted_ghost

/datum/unit_test/room_test/vuap_selection_forgets_deleted_ghost/Run()
	// A ghost made from a body, as on death; one made on a bare turf looks for a latejoin spawn the test map lacks.
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	var/datum/vuap_admin_standin/admin = new
	var/baseline = refcount(ghost)

	vuap_select_mob(admin, ghost)
	var/ghost_refs = refcount(ghost)
	var/mob/selected = vuap_selected_mob(admin)
	qdel(ghost)
	var/mob/selected_after_delete = vuap_selected_mob(admin)
	qdel(admin)

	TEST_ASSERT_EQUAL(ghost_refs, baseline, "The player panel selection kept a hard reference to the ghost")
	TEST_ASSERT_EQUAL(selected, ghost, "The player panel selection did not resolve to the live ghost")
	TEST_ASSERT_NULL(selected_after_delete, "The player panel selection still resolves to the deleted ghost")

/// Checks that the player panel data falls back to its defaults when nothing is selected.
/datum/unit_test/vuap_panel_data_without_selection

/datum/unit_test/vuap_panel_data_without_selection/Run()
	var/mob/living/carbon/human/viewer = allocate(/mob/living/carbon/human)
	var/datum/vuap_personal/panel = new
	var/list/data = panel.ui_data(viewer)
	qdel(panel)
	TEST_ASSERT_NOTNULL(data, "The player panel data was not built")
	TEST_ASSERT_EQUAL(data["characterName"], "NO_CHARACTER", "The player panel data without a selection lost its defaults")

/// Stands in for an admin's `/datum/admins`; records the panel's `Topic()` call instead of acting on it.
/datum/vuap_holder_standin
	/// Same var as `/datum/admins`, read by `RawHrefToken()`.
	var/href_token = "vuap_test_token"
	/// The `href_list` of the last `Topic()` call.
	var/list/last_href_list

/datum/vuap_holder_standin/Topic(href, list/href_list)
	last_href_list = href_list

/// Stands in for the admin's mob, as `usr` and as the panel's tgui user.
/datum/vuap_user_standin
	/// Same var as `/mob`: the admin's client.
	var/datum/vuap_admin_standin/client

/// Stands in for the player panel's `/datum/tgui`; counts the data updates it is asked to send.
/datum/vuap_tgui_standin
	/// Same var as `/datum/tgui`, checked by `/datum/ui_act()`.
	var/status = UI_INTERACTIVE
	/// Same var as `/datum/tgui`: the viewer.
	var/datum/vuap_user_standin/user
	/// How many times `send_update()` was called.
	var/updates_sent = 0

/datum/vuap_tgui_standin/proc/send_update()
	updates_sent++

/// Checks that the player panel acts on the player found by ckey once the selected ghost is deleted, and that Refresh sends data when no player is found.
/datum/unit_test/room_test/vuap_panel_acts_after_ghost_deleted

/datum/unit_test/room_test/vuap_panel_acts_after_ghost_deleted/Run()
	var/player_ckey = "vuappaneltestplayer"
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	var/datum/vuap_admin_standin/admin = new
	var/datum/vuap_holder_standin/holder = new
	admin.holder = holder
	var/datum/vuap_user_standin/admin_mob = new
	admin_mob.client = admin
	var/datum/vuap_tgui_standin/ui = new
	ui.user = admin_mob
	var/datum/vuap_personal/panel = new

	// The panel was opened on the ghost; the player went back to the body, which deleted the ghost.
	vuap_select_mob(admin, ghost)
	qdel(ghost)
	body.ckey = player_ckey
	admin.selectedPlayerCkey = player_ckey
	var/body_uid = body.UID()
	// The panel's actions and RawHrefToken() read the admin through usr.
	var/old_usr = usr
	usr = admin_mob
	panel.ui_act("smite", list(), ui)
	var/smite_target = LAZYACCESS(holder.last_href_list, "Smite")
	holder.last_href_list = null
	panel.ui_act("logs", list(), ui)
	var/logs_target = LAZYACCESS(holder.last_href_list, "open_logging_view")
	usr = old_usr
	body.ckey = null

	// Neither the ckey nor the deleted selection finds anyone.
	admin.selectedPlayerCkey = null
	usr = admin_mob
	panel.ui_act("refresh", list(), ui)
	usr = old_usr
	var/updates_sent = ui.updates_sent

	// The GC queue keeps deleted datums until their check, so links between them would fail each other's check.
	ui.user = null
	admin_mob.client = null
	admin.holder = null
	qdel(panel)
	qdel(ui)
	qdel(admin_mob)
	qdel(holder)
	qdel(admin)

	TEST_ASSERT_EQUAL(smite_target, body_uid, "Smite in the player panel did not target the player found by ckey")
	TEST_ASSERT_EQUAL(logs_target, body_uid, "Logs in the player panel did not target the player found by ckey")
	TEST_ASSERT_EQUAL(updates_sent, 1, "Refresh in the player panel sent no data when no player was found")

/// Checks that Smite and Logs in the player panel act on the live mob the panel was opened on, not on the mob its player has moved to.
/datum/unit_test/room_test/vuap_panel_acts_on_live_selected_mob

/datum/unit_test/room_test/vuap_panel_acts_on_live_selected_mob/Run()
	var/player_ckey = "vuappanelliveplayer"
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	var/mob/dead/observer/ghost = new(body)
	ghost.ckey = player_ckey
	var/datum/vuap_admin_standin/admin = new
	var/datum/vuap_holder_standin/holder = new
	admin.holder = holder
	var/datum/vuap_user_standin/admin_mob = new
	admin_mob.client = admin
	var/datum/vuap_tgui_standin/ui = new
	ui.user = admin_mob
	var/datum/vuap_personal/panel = new

	// The panel was opened on the body; its player has ghosted since.
	vuap_select_mob(admin, body)
	admin.selectedPlayerCkey = player_ckey
	var/body_uid = body.UID()
	// The panel's actions and RawHrefToken() read the admin through usr.
	var/old_usr = usr
	usr = admin_mob
	panel.ui_act("smite", list(), ui)
	var/smite_target = LAZYACCESS(holder.last_href_list, "Smite")
	holder.last_href_list = null
	panel.ui_act("logs", list(), ui)
	var/logs_target = LAZYACCESS(holder.last_href_list, "open_logging_view")
	usr = old_usr

	ghost.ckey = null
	// The GC queue keeps deleted datums until their check, so links between them would fail each other's check.
	ui.user = null
	admin_mob.client = null
	admin.holder = null
	qdel(panel)
	qdel(ui)
	qdel(admin_mob)
	qdel(holder)
	qdel(admin)
	qdel(ghost)

	TEST_ASSERT_EQUAL(smite_target, body_uid, "Smite in the player panel did not target the live mob it was opened on")
	TEST_ASSERT_EQUAL(logs_target, body_uid, "Logs in the player panel did not target the live mob it was opened on")

/// Checks that an AI blackboard key set through the API lets go of its datum when cleared or when the datum is deleted, and that the tracking signal stays while another key or another controller holds the datum.
/datum/unit_test/room_test/ai_blackboard_tracks_deleted_datum

/datum/unit_test/room_test/ai_blackboard_tracks_deleted_datum/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/mob/living/carbon/human/lesser/monkey/other_monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	var/datum/ai_controller/other_controller = other_monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	TEST_ASSERT_NOTNULL(other_controller, "The other monkey has no AI controller")
	var/obj/item/target = allocate(/obj/item/screwdriver)
	var/base_refs = refcount(target)
	var/base_traits = length(target._status_traits)

	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, target)
	// TEST_ASSERT_EQUAL keeps both operands in locals, which would count against the refcount baseline
	if(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET] != target)
		TEST_FAIL("set_blackboard_key did not store the datum")
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET)
	TEST_ASSERT_NULL(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET], "clear_blackboard_key left the datum in the key")
	TEST_ASSERT_EQUAL(refcount(target), base_refs, "A cleared key left a reference to its datum")
	TEST_ASSERT_EQUAL(length(target._status_traits), base_traits, "A cleared key left its tracking trait on the datum")

	var/obj/item/replacement = allocate(/obj/item/wrench)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, target)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, replacement)
	TEST_ASSERT_EQUAL(refcount(target), base_refs, "An overwritten key left a reference to its old datum")
	TEST_ASSERT_EQUAL(length(target._status_traits), base_traits, "An overwritten key left its tracking trait on the old datum")
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET)

	other_controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, target)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, target)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_GIVE_TARGET, target)
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET)
	qdel(target)
	if(controller.blackboard[BB_MONKEY_CURRENT_GIVE_TARGET] == target)
		TEST_FAIL("A key kept its deleted datum after another key of the same controller was cleared")
	if(other_controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET] == target)
		TEST_FAIL("The other controller kept the deleted datum")

	// A controller that clears a datum another controller still tracks keeps its deletion signal until the datum or this controller is deleted.
	var/obj/item/shared = allocate(/obj/item/crowbar)
	other_controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, shared)
	var/other_refs = refcount(shared)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, shared)
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET)
	QDEL_NULL(monkey.ai_controller)
	TEST_ASSERT_EQUAL(refcount(shared), other_refs, "A deleted controller kept its tracking signal on a datum another controller still holds")

/// Checks that a deleted datum leaves every list of the blackboard when a list holds itself, as an item, as an associated value and through another list.
/datum/unit_test/room_test/ai_blackboard_forgets_deleted_datum_in_cyclic_lists

/datum/unit_test/room_test/ai_blackboard_forgets_deleted_datum_in_cyclic_lists/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	var/obj/item/target = allocate(/obj/item/screwdriver)
	var/list/outer = list()
	var/list/inner = list(target)
	UNTYPED_LIST_ADD(outer, outer)
	UNTYPED_LIST_ADD(outer, inner)
	UNTYPED_LIST_ADD(outer, target)
	UNTYPED_LIST_ADD(inner, outer)
	outer["self"] = outer

	// The press key registers the deletion signal; the list key holds the cycle the handler walks.
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, target)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_GIVE_TARGET, outer)
	var/started = REALTIMEOFDAY
	qdel(target)
	var/walk_time = REALTIMEOFDAY - started
	var/left_in_inner = (target in inner)
	var/left_in_outer = (target in outer)
	// A list that holds itself is never garbage collected.
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_GIVE_TARGET)
	outer.Cut()
	inner.Cut()
	if(left_in_outer)
		TEST_FAIL("A deleted datum stayed in a blackboard list that holds itself")
	if(left_in_inner)
		TEST_FAIL("A deleted datum stayed in a blackboard list reached only through a cycle")
	// The target leaves the lists on the first pass either way. A walk that queues the same list again and again ends only when BYOND can't grow the queue any more, minutes later.
	if(walk_time > 10 SECONDS)
		TEST_FAIL("Removing a deleted datum from blackboard lists that hold themselves took [walk_time / 10] seconds")

/// Checks that a list key lets go of an inner value replaced through the API once no other entry of the list holds it, as a key or a value, and that number entries in the list are skipped.
/datum/unit_test/room_test/ai_blackboard_untracks_replaced_list_value

/datum/unit_test/room_test/ai_blackboard_untracks_replaced_list_value/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	var/obj/item/first_key = allocate(/obj/item/screwdriver)
	var/obj/item/second_key = allocate(/obj/item/crowbar)
	var/obj/item/old_value = allocate(/obj/item/wrench)
	var/obj/item/new_value = allocate(/obj/item/wirecutters)
	var/base_refs = refcount(old_value)
	var/base_traits = length(old_value._status_traits)

	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, first_key, old_value)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, second_key, old_value)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, first_key, new_value)
	if(length(old_value._status_traits) == base_traits)
		TEST_FAIL("A list key stopped tracking a value it still holds under another key")
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, second_key, new_value)
	TEST_ASSERT_EQUAL(refcount(old_value), base_refs, "A list key kept a reference to an inner value it replaced")
	TEST_ASSERT_EQUAL(length(old_value._status_traits), base_traits, "A list key left its tracking trait on an inner value it replaced")

	var/obj/item/held_as_key = allocate(/obj/item/multitool)
	var/key_traits = length(held_as_key._status_traits)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, held_as_key, TRUE)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, first_key, held_as_key)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, first_key, new_value)
	if(length(held_as_key._status_traits) == key_traits)
		TEST_FAIL("A list key stopped tracking a replaced value it still holds as a key")

	// The number is larger than the list, so reading it as an index would runtime
	var/list/blacklist = controller.blackboard[BB_MONKEY_BLACKLISTITEMS]
	blacklist += 30
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, second_key, old_value)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, second_key, new_value)
	blacklist -= 30

/// Checks that the blackboard refuses a datum that is already being deleted, and tracks a perfect copy, which gets the original's tracking traits but not its signals.
/datum/unit_test/room_test/ai_blackboard_tracks_copies_and_refuses_deleted

/datum/unit_test/room_test/ai_blackboard_tracks_copies_and_refuses_deleted/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")

	var/obj/item/previous = allocate(/obj/item/wrench)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, previous)
	var/obj/item/doomed = allocate(/obj/item/screwdriver)
	qdel(doomed)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, doomed)
	if(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET] == doomed)
		TEST_FAIL("The blackboard stored a datum that was already deleted")
	if(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET] == previous)
		TEST_FAIL("Setting a deleted datum left the key's older value")
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, doomed, TRUE)
	if(doomed in controller.blackboard[BB_MONKEY_BLACKLISTITEMS])
		TEST_FAIL("The blackboard stored a deleted datum in a list key")

	var/obj/item/original = allocate(/obj/item/screwdriver)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, original)
	var/obj/item/copy = DuplicateObject(original, perfectcopy = TRUE, sameloc = TRUE)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, copy)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET], copy, "set_blackboard_key did not store the perfect copy")
	qdel(copy)
	if(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET] == copy)
		TEST_FAIL("The blackboard kept a deleted perfect copy of a tracked datum")

/// Checks that a turf held in the blackboard leaves it when ChangeTurf replaces the turf, and that the new turf, which keeps the old turf's signals, gets no deletion signal from the controller.
/datum/unit_test/room_test/ai_blackboard_forgets_replaced_turf

/datum/unit_test/room_test/ai_blackboard_forgets_replaced_turf/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	var/turf/tile = run_loc_floor_top_right
	var/original_type = tile.type
	var/replacement_type = (original_type == /turf/simulated/floor/plating) ? /turf/simulated/floor/plasteel : /turf/simulated/floor/plating

	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, tile)
	var/listened_before = listens_for_deletion(controller, tile)
	var/turf/replaced = tile.ChangeTurf(replacement_type)
	var/key_kept = !isnull(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET])
	var/listened_after = listens_for_deletion(controller, replaced)
	// A tracking trait left on the turf would keep the next clear from dropping the signal.
	controller.set_blackboard_key(BB_MONKEY_CURRENT_GIVE_TARGET, replaced)
	var/tracked_again = (controller.blackboard[BB_MONKEY_CURRENT_GIVE_TARGET] == replaced)
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_GIVE_TARGET)
	var/listened_after_clear = listens_for_deletion(controller, replaced)
	// Restored before asserting: a failed assertion returns from Run().
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET)
	replaced.ChangeTurf(original_type)

	TEST_ASSERT(listened_before, "set_blackboard_key did not register the deletion signal on the turf")
	TEST_ASSERT(!key_kept, "The blackboard kept a turf that ChangeTurf replaced")
	TEST_ASSERT(!listened_after, "The new turf kept the controller's deletion signal after ChangeTurf replaced the tracked turf")
	TEST_ASSERT(tracked_again, "set_blackboard_key did not store the new turf")
	TEST_ASSERT(!listened_after_clear, "Clearing the new turf left the controller's deletion signal on it")

/// Returns TRUE if the controller is registered for the turf's deletion signal, on either side of the registration.
/datum/unit_test/room_test/ai_blackboard_forgets_replaced_turf/proc/listens_for_deletion(datum/ai_controller/controller, turf/tile)
	var/listeners = tile._listen_lookup?[COMSIG_QDELETING]
	var/in_lookup = islist(listeners) ? (controller in listeners) : (listeners == controller)
	var/list/controller_procs = controller._signal_procs?[tile]
	return in_lookup || !isnull(controller_procs?[COMSIG_QDELETING])

/// Checks that a monkey forgets a deleted item it blacklisted, also after the item was its press target.
/datum/unit_test/room_test/monkey_ai_forgets_deleted_blacklisted_item

/datum/unit_test/room_test/monkey_ai_forgets_deleted_blacklisted_item/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	var/obj/item/item = allocate(/obj/item/screwdriver)

	controller.set_blackboard_key(BB_MONKEY_PICKUPTARGET, item)
	var/datum/ai_behavior/monkey_equip/equip = GET_AI_BEHAVIOR(/datum/ai_behavior/monkey_equip)
	equip.finish_action(controller, FALSE)
	TEST_ASSERT(controller.blackboard[BB_MONKEY_BLACKLISTITEMS][item], "A failed pickup did not blacklist the item")

	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, item)
	controller.clear_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET)
	qdel(item)
	if(item in controller.blackboard[BB_MONKEY_BLACKLISTITEMS])
		TEST_FAIL("The monkey kept a deleted item in its blacklist")

/// Checks that a deleted AI controller takes its tracking traits off the datums in its blackboard.
/datum/unit_test/room_test/ai_controller_destroy_untracks_blackboard

/datum/unit_test/room_test/ai_controller_destroy_untracks_blackboard/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	var/obj/item/target = allocate(/obj/item/screwdriver)
	var/obj/item/blacklisted = allocate(/obj/item/screwdriver)
	var/base_traits = length(target._status_traits)
	var/base_blacklisted_traits = length(blacklisted._status_traits)

	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, target)
	controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, blacklisted, TRUE)
	QDEL_NULL(monkey.ai_controller)
	TEST_ASSERT_EQUAL(length(target._status_traits), base_traits, "A deleted controller left its tracking trait on a key's datum")
	TEST_ASSERT_EQUAL(length(blacklisted._status_traits), base_blacklisted_traits, "A deleted controller left its tracking trait on a datum in a list key")

/// Checks that pressing an object or giving an item clears the key that held the target.
/datum/unit_test/room_test/monkey_ai_clears_finished_targets

/datum/unit_test/room_test/monkey_ai_clears_finished_targets/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/mob/living/carbon/human/lesser/monkey/receiver = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/controller = monkey.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The monkey has no AI controller")
	var/obj/item/pressed = allocate(/obj/item/screwdriver)

	controller.set_blackboard_key(BB_MONKEY_CURRENT_PRESS_TARGET, pressed)
	var/datum/ai_behavior/use_on_object/press = GET_AI_BEHAVIOR(/datum/ai_behavior/use_on_object)
	press.perform(1, controller, BB_MONKEY_CURRENT_PRESS_TARGET)
	TEST_ASSERT_NULL(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET], "A finished press left its target in the key")

	TEST_ASSERT(monkey.put_in_active_hand(pressed) || monkey.get_active_hand() == pressed, "The monkey holds nothing to give")
	// give waits a real second in do_after; either AI moving a monkey would cut it short
	controller.set_ai_status(AI_STATUS_OFF)
	receiver.ai_controller?.set_ai_status(AI_STATUS_OFF)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_GIVE_TARGET, receiver)
	var/datum/ai_behavior/give/give = GET_AI_BEHAVIOR(/datum/ai_behavior/give)
	give.perform(1, controller, BB_MONKEY_CURRENT_GIVE_TARGET)
	TEST_ASSERT_NULL(controller.blackboard[BB_MONKEY_CURRENT_GIVE_TARGET], "A finished give left its receiver in the key")

/// Runs the monkey's planning until it writes the wanted target into the key, as its idle shenanigans do.
/datum/unit_test/room_test/proc/plan_monkey_until(datum/ai_controller/monkey/controller, key, atom/wanted)
	var/datum/ai_planning_subtree/subtree = SSai_controllers.ai_subtrees[/datum/ai_planning_subtree/monkey_tree]
	// A long delta_time makes the per-second shenanigan roll always pass.
	for(var/attempt in 1 to 3000)
		subtree.SelectBehaviors(controller, 1000)
		if(controller.blackboard[key] == wanted)
			return TRUE
	return FALSE

/// Checks that a monkey that picked its own chest to press lets go of it when a species change deletes the chest (hunt 54589).
/datum/unit_test/room_test/monkey_ai_forgets_pressed_organ

/datum/unit_test/room_test/monkey_ai_forgets_pressed_organ/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/monkey/controller = monkey.ai_controller
	TEST_ASSERT(istype(controller), "The monkey has no monkey AI controller")
	var/obj/item/organ/external/chest = monkey.get_organ(BODY_ZONE_CHEST)
	TEST_ASSERT_NOTNULL(chest, "The monkey has no chest")

	TEST_ASSERT(plan_monkey_until(controller, BB_MONKEY_CURRENT_PRESS_TARGET, chest), "The monkey never picked its own chest to press")
	monkey.set_species(/datum/species/human, retain_damage = TRUE, keep_missing_bodyparts = TRUE)
	TEST_ASSERT(QDELETED(chest), "The species change did not delete the old chest")
	if(controller.blackboard[BB_MONKEY_CURRENT_PRESS_TARGET] == chest)
		TEST_FAIL("The monkey AI kept its deleted chest as the press target")
	if(controller.current_movement_target == chest)
		TEST_FAIL("The monkey AI kept its deleted chest as the movement target")
	controller.CancelActions()

/// Checks that a monkey forgets a deleted mob it picked to give an item to.
/datum/unit_test/room_test/monkey_ai_forgets_deleted_give_target

/datum/unit_test/room_test/monkey_ai_forgets_deleted_give_target/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/mob/living/carbon/human/lesser/monkey/receiver = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/monkey/controller = monkey.ai_controller
	TEST_ASSERT(istype(controller), "The monkey has no monkey AI controller")
	TEST_ASSERT(monkey.put_in_active_hand(allocate(/obj/item/screwdriver)), "The monkey could not take an item to give")

	TEST_ASSERT(plan_monkey_until(controller, BB_MONKEY_CURRENT_GIVE_TARGET, receiver), "The monkey never picked the other monkey to give its item to")
	qdel(receiver)
	if(controller.blackboard[BB_MONKEY_CURRENT_GIVE_TARGET] == receiver)
		TEST_FAIL("The monkey AI kept the deleted mob as its give target")
	if(controller.current_movement_target == receiver)
		TEST_FAIL("The monkey AI kept the deleted mob as its movement target")
	controller.CancelActions()

/// Makes a dog notice an item the thrower throws and lands the item at the thrower's feet. The dog's AI is off, so nothing but the deletion can end the fetch.
/datum/unit_test/room_test/proc/make_dog_fetch(mob/living/simple_animal/pet/dog/dog, mob/living/carbon/human/thrower, obj/item/toy)
	var/datum/ai_controller/dog/controller = dog.ai_controller
	controller.set_ai_status(AI_STATUS_OFF)
	thrower.put_in_active_hand(toy)
	controller.listened_throw(SSdcs, thrower)
	thrower.drop_item_ground(toy)
	var/datum/thrownthing/throwing = allocate(/datum/thrownthing, toy, get_turf(toy), NORTH, 1, 1, thrower)
	SEND_SIGNAL(toy, COMSIG_MOVABLE_THROW_LANDED, throwing)
	return controller

/// Checks that a dog lets go of a thrown item that is deleted after it landed (live scan, round 54939).
/datum/unit_test/room_test/dog_ai_forgets_deleted_fetch_target

/datum/unit_test/room_test/dog_ai_forgets_deleted_fetch_target/Run()
	var/mob/living/simple_animal/pet/dog/dog = allocate(/mob/living/simple_animal/pet/dog/corgi)
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human)
	var/obj/item/toy = allocate(/obj/item/screwdriver)
	var/datum/ai_controller/dog/controller = make_dog_fetch(dog, thrower, toy)
	TEST_ASSERT(controller.blackboard[BB_FETCH_TARGET] == toy, "The dog did not pick the thrown item to fetch")
	TEST_ASSERT(controller.blackboard[BB_FETCH_DELIVER_TO] == thrower, "The dog did not pick the thrower to bring the item to")
	TEST_ASSERT(controller.current_movement_target == toy, "The dog does not go to the thrown item")

	qdel(toy)
	if(controller.blackboard[BB_FETCH_TARGET] == toy)
		TEST_FAIL("The dog AI kept the deleted item as its fetch target")
	if(controller.current_movement_target == toy)
		TEST_FAIL("The dog AI kept the deleted item as its movement target")
	TEST_ASSERT_EQUAL(length(controller.current_behaviors), 0, "The dog AI kept fetching a deleted item")

/// Checks that a dog lets go of the person it brings an item to and of the carried item when they are deleted.
/datum/unit_test/room_test/dog_ai_forgets_deleted_thrower_and_carried_item

/datum/unit_test/room_test/dog_ai_forgets_deleted_thrower_and_carried_item/Run()
	var/mob/living/simple_animal/pet/dog/dog = allocate(/mob/living/simple_animal/pet/dog/corgi)
	var/mob/living/carbon/human/thrower = allocate(/mob/living/carbon/human)
	var/obj/item/toy = allocate(/obj/item/screwdriver)
	var/datum/ai_controller/dog/controller = make_dog_fetch(dog, thrower, toy)

	var/datum/ai_behavior/fetch/fetch = GET_AI_BEHAVIOR(/datum/ai_behavior/fetch)
	fetch.perform(1, controller)
	controller.SelectBehaviors(1)
	var/datum/ai_behavior/simple_equip/equip = GET_AI_BEHAVIOR(/datum/ai_behavior/simple_equip)
	TEST_ASSERT(equip in controller.current_behaviors, "The dog did not go on to pick the item up")
	equip.perform(1, controller)
	TEST_ASSERT(controller.blackboard[BB_SIMPLE_CARRY_ITEM] == toy, "The dog did not pick the item up")
	if(controller.current_movement_target == toy)
		TEST_FAIL("The dog AI still goes to the item it carries")

	controller.SelectBehaviors(1)
	TEST_ASSERT(controller.current_movement_target == thrower, "The dog does not bring the item to the thrower")
	qdel(thrower)
	if(controller.blackboard[BB_FETCH_DELIVER_TO] == thrower)
		TEST_FAIL("The dog AI kept the deleted thrower as its delivery target")
	if(controller.current_movement_target == thrower)
		TEST_FAIL("The dog AI kept the deleted thrower as its movement target")

	qdel(toy)
	if(controller.blackboard[BB_SIMPLE_CARRY_ITEM] == toy)
		TEST_FAIL("The dog AI kept the deleted item it carried")

/// Checks that a monkey forgets a deleted weapon, a deleted enemy and a deleted disposal unit.
/datum/unit_test/room_test/monkey_ai_forgets_deleted_combat_targets

/datum/unit_test/room_test/monkey_ai_forgets_deleted_combat_targets/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/monkey/controller = monkey.ai_controller
	TEST_ASSERT(istype(controller), "The monkey has no monkey AI controller")
	controller.set_ai_status(AI_STATUS_OFF)

	var/obj/item/weapon = allocate(/obj/item/crowbar)
	controller.TryFindWeapon()
	TEST_ASSERT(controller.blackboard[BB_MONKEY_PICKUPTARGET] == weapon, "The monkey did not pick the crowbar")
	qdel(weapon)
	if(controller.blackboard[BB_MONKEY_PICKUPTARGET] == weapon)
		TEST_FAIL("The monkey AI kept the deleted weapon as its pickup target")
	if(controller.current_movement_target == weapon)
		TEST_FAIL("The monkey AI kept the deleted weapon as its movement target")
	TEST_ASSERT_EQUAL(length(controller.blackboard[BB_MONKEY_BLACKLISTITEMS]), 0, "The monkey blacklisted something after its weapon was deleted")

	var/mob/living/carbon/human/enemy = allocate(/mob/living/carbon/human)
	var/datum/ai_planning_subtree/subtree = SSai_controllers.ai_subtrees[/datum/ai_planning_subtree/monkey_tree]
	controller.retaliate(enemy)
	TEST_ASSERT_EQUAL(controller.blackboard[BB_MONKEY_ENEMIES][enemy], MONKEY_HATRED_AMOUNT, "The monkey does not hate its attacker")
	subtree.SelectBehaviors(controller, 1)
	TEST_ASSERT(controller.blackboard[BB_MONKEY_CURRENT_ATTACK_TARGET] == enemy, "The monkey did not attack its enemy")
	qdel(enemy)
	if(controller.blackboard[BB_MONKEY_CURRENT_ATTACK_TARGET] == enemy)
		TEST_FAIL("The monkey AI kept the deleted enemy as its attack target")
	if(controller.current_movement_target == enemy)
		TEST_FAIL("The monkey AI kept the deleted enemy as its movement target")
	if(enemy in controller.blackboard[BB_MONKEY_ENEMIES])
		TEST_FAIL("The monkey AI kept the deleted enemy in its list of enemies")

	// The monkey goes to the disposal unit when the body it carries there is deleted, then the other way around.
	var/obj/machinery/disposal/disposal = allocate(/obj/machinery/disposal)
	var/datum/ai_behavior/disposal_mob/dispose = GET_AI_BEHAVIOR(/datum/ai_behavior/disposal_mob)
	for(var/delete_body in list(TRUE, FALSE))
		var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
		body.death()
		controller.retaliate(body)
		subtree.SelectBehaviors(controller, 1)
		TEST_ASSERT(controller.blackboard[BB_MONKEY_TARGET_DISPOSAL] == disposal, "The monkey did not pick the disposal unit for the body")
		if(delete_body)
			controller.current_movement_target = disposal
			qdel(body)
		else
			qdel(disposal)
		dispose.perform(1, controller, BB_MONKEY_CURRENT_ATTACK_TARGET, BB_MONKEY_TARGET_DISPOSAL)
		TEST_ASSERT_NULL(controller.blackboard[BB_MONKEY_CURRENT_ATTACK_TARGET], "The monkey did not forget the body")
		TEST_ASSERT_NULL(controller.blackboard[BB_MONKEY_TARGET_DISPOSAL], "The monkey did not forget the disposal unit")
		TEST_ASSERT_NULL(controller.current_movement_target, "The monkey still goes somewhere with half of its disposal plan deleted")

/// Checks that a monkey that calmed down takes its tracking trait off the former enemy.
/datum/unit_test/room_test/ai_blackboard_untracks_removed_list_key

/datum/unit_test/room_test/ai_blackboard_untracks_removed_list_key/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/monkey/controller = monkey.ai_controller
	TEST_ASSERT(istype(controller), "The monkey has no monkey AI controller")
	var/mob/living/carbon/human/enemy = allocate(/mob/living/carbon/human)
	var/base_traits = length(enemy._status_traits)

	controller.retaliate(enemy)
	TEST_ASSERT_EQUAL(length(enemy._status_traits), base_traits + 1, "The monkey does not track its enemy")
	// No hatred left, so the monkey calms down after this attack.
	controller.set_blackboard_key_assoc(BB_MONKEY_ENEMIES, enemy, 0)
	var/datum/ai_behavior/monkey_attack_mob/attack = GET_AI_BEHAVIOR(/datum/ai_behavior/monkey_attack_mob)
	attack.monkey_attack(controller, enemy, 1, FALSE)
	if(enemy in controller.blackboard[BB_MONKEY_ENEMIES])
		TEST_FAIL("The former enemy stayed in the list")
	TEST_ASSERT_EQUAL(length(enemy._status_traits), base_traits, "The removed enemy kept the tracking trait")

/// Checks that a giant lizard forgets the food it was going to eat when the food is deleted.
/datum/unit_test/room_test/giant_lizard_ai_forgets_deleted_food

/datum/unit_test/room_test/giant_lizard_ai_forgets_deleted_food/Run()
	var/mob/living/simple_animal/hostile/giant_lizard/lizard = allocate(/mob/living/simple_animal/hostile/giant_lizard)
	var/datum/ai_controller/giant_lizard/controller = lizard.ai_controller
	TEST_ASSERT(istype(controller), "The lizard has no giant lizard AI controller")
	controller.set_ai_status(AI_STATUS_OFF)
	var/obj/item/reagent_containers/food/snacks/meat/meat = allocate(/obj/item/reagent_containers/food/snacks/meat)

	var/datum/ai_planning_subtree/subtree = SSai_controllers.ai_subtrees[/datum/ai_planning_subtree/giant_lizard_hunt_food]
	subtree.SelectBehaviors(controller, 1)
	TEST_ASSERT(controller.blackboard[BB_LIZARD_FOOD_TARGET] == meat, "The lizard did not pick the meat")
	qdel(meat)
	if(controller.blackboard[BB_LIZARD_FOOD_TARGET] == meat)
		TEST_FAIL("The lizard AI kept the deleted meat as its food target")
	if(controller.current_movement_target == meat)
		TEST_FAIL("The lizard AI kept the deleted meat as its movement target")

/// Checks that a basic mob forgets a deleted target it found with its targeting behavior.
/datum/unit_test/room_test/basic_mob_ai_forgets_deleted_target

/datum/unit_test/room_test/basic_mob_ai_forgets_deleted_target/Run()
	var/mob/living/basic/cockroach/hauberoach/roach = allocate(/mob/living/basic/cockroach/hauberoach)
	var/datum/ai_controller/controller = roach.ai_controller
	TEST_ASSERT_NOTNULL(controller, "The roach has no AI controller")
	controller.set_ai_status(AI_STATUS_OFF)
	var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human)

	var/datum/ai_behavior/find_potential_targets/find = GET_AI_BEHAVIOR(/datum/ai_behavior/find_potential_targets)
	find.perform(1, controller, BB_BASIC_MOB_CURRENT_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
	TEST_ASSERT(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET] == prey, "The roach did not find its prey")
	controller.queue_behavior(/datum/ai_behavior/basic_melee_attack, BB_BASIC_MOB_CURRENT_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
	TEST_ASSERT(controller.current_movement_target == prey, "The roach does not go to its prey")
	qdel(prey)
	if(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET] == prey)
		TEST_FAIL("The roach AI kept the deleted prey as its target")
	if(controller.current_movement_target == prey)
		TEST_FAIL("The roach AI kept the deleted prey as its movement target")

/// Checks that a dog told to fetch an item lets go of it when it is deleted, also while the dog goes somewhere else.
/datum/unit_test/room_test/dog_ai_forgets_deleted_pointed_item

/datum/unit_test/room_test/dog_ai_forgets_deleted_pointed_item/Run()
	var/mob/living/simple_animal/pet/dog/dog = allocate(/mob/living/simple_animal/pet/dog/corgi)
	var/mob/living/carbon/human/friend = allocate(/mob/living/carbon/human)
	var/obj/item/toy = allocate(/obj/item/screwdriver)
	var/datum/ai_controller/dog/controller = dog.ai_controller
	controller.set_ai_status(AI_STATUS_OFF)
	controller.set_blackboard_key(BB_DOG_ORDER_MODE, DOG_COMMAND_FETCH)
	controller.check_point(friend, toy)
	TEST_ASSERT(controller.blackboard[BB_FETCH_TARGET] == toy, "The dog did not pick the item it was pointed at")
	TEST_ASSERT(controller.blackboard[BB_FETCH_DELIVER_TO] == friend, "The dog did not pick the friend to bring the item to")

	controller.current_movement_target = friend
	qdel(toy)
	if(controller.blackboard[BB_FETCH_TARGET] == toy)
		TEST_FAIL("The dog AI kept the deleted item as its fetch target")
	var/datum/ai_behavior/fetch/fetch = GET_AI_BEHAVIOR(/datum/ai_behavior/fetch)
	fetch.perform(1, controller)
	if(fetch in controller.current_behaviors)
		TEST_FAIL("The dog AI kept fetching a deleted item")
	TEST_ASSERT_NULL(controller.blackboard[BB_FETCH_DELIVER_TO], "The dog AI kept its delivery target after the fetch ended")

/// Checks that a monkey recruited against an enemy forgets the enemy when it is deleted.
/datum/unit_test/room_test/monkey_ai_forgets_deleted_recruit_enemy

/datum/unit_test/room_test/monkey_ai_forgets_deleted_recruit_enemy/Run()
	var/mob/living/carbon/human/lesser/monkey/monkey = allocate(/mob/living/carbon/human/lesser/monkey)
	var/mob/living/carbon/human/lesser/monkey/recruit = allocate(/mob/living/carbon/human/lesser/monkey)
	var/mob/living/carbon/human/enemy = allocate(/mob/living/carbon/human)
	var/datum/ai_controller/monkey/controller = monkey.ai_controller
	var/datum/ai_controller/monkey/recruit_controller = recruit.ai_controller
	controller.set_ai_status(AI_STATUS_OFF)
	recruit_controller.set_ai_status(AI_STATUS_OFF)
	controller.set_blackboard_key(BB_MONKEY_CURRENT_ATTACK_TARGET, enemy)
	var/datum/ai_behavior/recruit_monkeys/recruiting = GET_AI_BEHAVIOR(/datum/ai_behavior/recruit_monkeys)
	// A long delta_time makes the per-second recruit roll always pass.
	recruiting.perform(1000, controller)
	TEST_ASSERT_EQUAL(recruit_controller.blackboard[BB_MONKEY_ENEMIES][enemy], MONKEY_RECRUIT_HATED_AMOUNT, "The monkey did not recruit the other one")
	qdel(enemy)
	if(enemy in recruit_controller.blackboard[BB_MONKEY_ENEMIES])
		TEST_FAIL("The recruited monkey kept the deleted enemy in its list of enemies")

/// Checks that a monkey keeps its next plan when the item it was stealing or the disposal unit it was stuffing is deleted.
/datum/unit_test/room_test/monkey_ai_keeps_new_plan_after_deleted_target

/datum/unit_test/room_test/monkey_ai_keeps_new_plan_after_deleted_target/Run()
	var/mob/living/carbon/human/lesser/monkey/thief = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/monkey/thief_controller = thief.ai_controller
	thief_controller.set_ai_status(AI_STATUS_OFF)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/obj/item/weapon = allocate(/obj/item/crowbar)
	victim.put_in_active_hand(weapon)
	thief_controller.TryFindWeapon()
	var/datum/ai_behavior/monkey_equip/pickpocket/steal = GET_AI_BEHAVIOR(/datum/ai_behavior/monkey_equip/pickpocket)
	steal.perform(1, thief_controller)
	TEST_ASSERT(thief_controller.blackboard[BB_MONKEY_PICKPOCKETING], "The monkey did not start to steal the crowbar")
	qdel(weapon)

	var/mob/living/carbon/human/lesser/monkey/stuffer = allocate(/mob/living/carbon/human/lesser/monkey)
	var/datum/ai_controller/monkey/stuffer_controller = stuffer.ai_controller
	stuffer_controller.set_ai_status(AI_STATUS_OFF)
	var/obj/machinery/disposal/disposal = allocate(/obj/machinery/disposal)
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human)
	body.death()
	stuffer_controller.set_blackboard_key(BB_MONKEY_CURRENT_ATTACK_TARGET, body)
	stuffer_controller.set_blackboard_key(BB_MONKEY_TARGET_DISPOSAL, disposal)
	stuffer_controller.current_movement_target = disposal
	stuffer_controller.queue_behavior(/datum/ai_behavior/disposal_mob, BB_MONKEY_CURRENT_ATTACK_TARGET, BB_MONKEY_TARGET_DISPOSAL)
	var/datum/ai_behavior/disposal_mob/dispose = GET_AI_BEHAVIOR(/datum/ai_behavior/disposal_mob)
	INVOKE_ASYNC(dispose, TYPE_PROC_REF(/datum/ai_behavior/disposal_mob, try_disposal_mob), stuffer_controller, BB_MONKEY_CURRENT_ATTACK_TARGET, BB_MONKEY_TARGET_DISPOSAL)
	TEST_ASSERT(stuffer_controller.blackboard[BB_MONKEY_DISPOSING], "The monkey did not start to stuff the body")
	qdel(disposal)

	for(var/datum/ai_controller/monkey/controller as anything in list(thief_controller, stuffer_controller))
		TEST_ASSERT_EQUAL(length(controller.current_behaviors), 0, "The monkey kept its plan after the target was deleted")
		controller.set_blackboard_key(BB_MONKEY_CURRENT_ATTACK_TARGET, victim)
		controller.current_movement_target = victim
		controller.queue_behavior(/datum/ai_behavior/monkey_attack_mob)
	// Both waits of the old plans end within this time.
	sleep(MONKEY_ITEM_SNATCH_DELAY + 1 SECONDS)
	if(thief_controller.current_movement_target != victim)
		TEST_FAIL("The end of the old theft took the movement target of the new plan")
	if(stuffer_controller.current_movement_target != victim)
		TEST_FAIL("The end of the old stuffing took the movement target of the new plan")
	thief_controller.CancelActions()
	stuffer_controller.CancelActions()

/// Checks that a basic mob forgets the closet its target hides in when the closet is deleted.
/datum/unit_test/room_test/basic_mob_ai_forgets_deleted_hiding_location

/datum/unit_test/room_test/basic_mob_ai_forgets_deleted_hiding_location/Run()
	var/mob/living/basic/cockroach/hauberoach/roach = allocate(/mob/living/basic/cockroach/hauberoach)
	var/datum/ai_controller/controller = roach.ai_controller
	controller.set_ai_status(AI_STATUS_OFF)
	for(var/behavior_type in list(/datum/ai_behavior/basic_melee_attack, /datum/ai_behavior/basic_ranged_attack))
		var/obj/structure/closet/closet = allocate(/obj/structure/closet)
		var/mob/living/carbon/human/prey = allocate(/mob/living/carbon/human, closet)
		controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, prey)
		var/datum/ai_behavior/attack = GET_AI_BEHAVIOR(behavior_type)
		attack.perform(1, controller, BB_BASIC_MOB_CURRENT_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
		TEST_ASSERT(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION] == closet, "The roach did not find the closet its prey hides in ([behavior_type])")
		controller.queue_behavior(behavior_type, BB_BASIC_MOB_CURRENT_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
		TEST_ASSERT(controller.current_movement_target == closet, "The roach does not go to the closet its prey hides in ([behavior_type])")
		qdel(closet)
		if(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION] == closet)
			TEST_FAIL("The roach AI kept the deleted closet as the hiding location ([behavior_type])")
		if(controller.current_movement_target == closet)
			TEST_FAIL("The roach AI kept the deleted closet as its movement target ([behavior_type])")
		TEST_ASSERT_EQUAL(length(controller.current_behaviors), 0, "The roach AI kept attacking a deleted closet ([behavior_type])")

/// Checks that a looping sound started again while it plays is in the list of looping sounds once, so that stopping it takes it out.
/datum/unit_test/room_test/looping_sound_is_listed_once

/datum/unit_test/room_test/looping_sound_is_listed_once/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human)
	var/datum/looping_sound/sound = human.breathing_loop
	// As every breath from internals does.
	for(var/i in 1 to 3)
		sound.start()
	TEST_ASSERT_EQUAL(times_listed(sound), 1, "Times a playing sound is in the list after three starts")

	sound.stop()
	TEST_ASSERT_EQUAL(times_listed(sound), 0, "Times a stopped sound is in the list")

	sound.start()
	TEST_ASSERT_EQUAL(times_listed(sound), 1, "Times a sound is in the list after it was stopped and started again")
	qdel(sound)
	TEST_ASSERT_EQUAL(times_listed(sound), 0, "Times a deleted sound is in the list")

/// Returns how many times `sound` is in the list of looping sounds.
/datum/unit_test/room_test/looping_sound_is_listed_once/proc/times_listed(datum/looping_sound/sound)
	. = 0
	for(var/datum/looping_sound/listed as anything in GLOB.looping_sounds)
		if(listed == sound)
			.++

/// Checks that the experimentor drops an item it ejects, but forgets one that was deleted inside it, as a grenade it made and set off is.
/datum/unit_test/room_test/experimentor_does_not_eject_deleted_item

/datum/unit_test/room_test/experimentor_does_not_eject_deleted_item/Run()
	var/obj/machinery/r_n_d/experimentor/experimentor = allocate(/obj/machinery/r_n_d/experimentor)
	var/obj/item/crowbar/kept = allocate(/obj/item/crowbar, experimentor)
	experimentor.loaded_item = kept
	experimentor.item_eject()
	TEST_ASSERT(isturf(kept.loc), "The experimentor did not eject its item")
	TEST_ASSERT_NULL(experimentor.loaded_item, "The experimentor kept the item it ejected")

	var/obj/item/crowbar/deleted = allocate(/obj/item/crowbar, experimentor)
	experimentor.loaded_item = deleted
	experimentor.clone_mode = TRUE
	experimentor.clone_count = 3
	qdel(deleted)
	experimentor.item_eject()
	TEST_ASSERT_NULL(deleted.loc, "The experimentor put a deleted item on the floor")
	TEST_ASSERT_NULL(experimentor.loaded_item, "The experimentor kept its deleted item")
	TEST_ASSERT(!experimentor.clone_mode && !experimentor.clone_count, "The experimentor would copy the next item in place of the deleted one")

/// Checks that a research machine that is deleted drops the item in it, but not one that was deleted inside it.
/datum/unit_test/room_test/research_machine_does_not_drop_deleted_item

/datum/unit_test/room_test/research_machine_does_not_drop_deleted_item/Run()
	var/obj/machinery/r_n_d/destructive_analyzer/analyzer = allocate(/obj/machinery/r_n_d/destructive_analyzer)
	var/obj/item/crowbar/kept = allocate(/obj/item/crowbar, analyzer)
	analyzer.loaded_item = kept
	qdel(analyzer)
	TEST_ASSERT(isturf(kept.loc), "A deleted research machine did not drop its item")
	TEST_ASSERT_NULL(analyzer.loaded_item, "A deleted research machine kept the item it dropped")

	analyzer = allocate(/obj/machinery/r_n_d/destructive_analyzer)
	var/obj/item/crowbar/deleted = allocate(/obj/item/crowbar, analyzer)
	analyzer.loaded_item = deleted
	qdel(deleted)
	qdel(analyzer)
	TEST_ASSERT_NULL(deleted.loc, "A deleted research machine put a deleted item on the floor")
	TEST_ASSERT_NULL(analyzer.loaded_item, "A deleted research machine kept its deleted item")
