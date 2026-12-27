/obj/item/mmi
	name = "Man-Machine Interface"
	desc = "The Warrior's bland acronym, MMI, obscures the true horror of this monstrosity."
	icon = 'icons/obj/assemblies.dmi'
	icon_state = "mmi_empty"
	origin_tech = "biotech=3"
	origin_tech = "biotech=2;programming=3;engineering=2"
	//Revised. Brainmob is now contained directly within object of transfer. MMI in this case.
	var/alien = FALSE
	var/clock = 0
	var/syndiemmi = 0 //Whether or not this is a Syndicate MMI
	var/syndicate = 0 //Used to replace standart modules with the syndicate modules in module pick proc
	var/ninja = FALSE //Like the syndicate, it is necessary to select modules.
	var/mob/living/carbon/brain/brainmob = null//The current occupant.
	var/obj/item/organ/internal/brain/held_brain = null // This is so MMI's aren't brainscrubber 9000's
	var/mob/living/silicon/robot/robot = null//Appears unused.
	var/obj/mecha/mecha = null//This does not appear to be used outside of reference in mecha.dm.
// I'm using this for mechs giving MMIs HUDs now

	var/obj/item/radio/radio = null // For use with the radio MMI upgrade
	var/datum/action/configure_mmi_radio/radio_action = null

	// Used for cases when mmi or one of it's children commits suicide.
	// Needed to fix a rather insane bug when a posibrain/robotic brain commits suicide
	var/dead_icon = "mmi_dead"

	/// Time at which the ghost belonging to the mind in the mmi can be pinged again to be borged
	var/next_possible_ghost_ping

/obj/item/mmi/Destroy()
	QDEL_NULL(brainmob)
	robot = null
	mecha = null
	QDEL_NULL(radio)
	QDEL_NULL(radio_action)
	QDEL_NULL(held_brain)
	return ..()

/obj/item/mmi/update_icon_state()
	if(held_brain)
		icon = held_brain.mmi_icon
		icon_state = held_brain.mmi_icon_state
	else
		icon = initial(icon)
		icon_state = initial(icon_state)

/obj/item/mmi/update_name(updates = ALL)
	. = ..()
	if(brainmob)
		if(alien)
			name = "Man-Machine Interface: Alien - [brainmob.real_name]"
		else
			name = "Man-Machine Interface: [brainmob.real_name]"
	else
		name = initial(name)

/obj/item/mmi/attackby(obj/item/I, mob/user, params)
	if(is_internal_organ_brain(I)) //Time to stick a brain in it --NEO
		add_fingerprint(user)
		var/obj/item/organ/internal/brain/brain = I
		if(brainmob)
			to_chat(user, span_warning("The [name] is already occupied."))
			return ATTACK_CHAIN_PROCEED

		if(istype(brain, /obj/item/organ/internal/brain/crystal))
			to_chat(user, span_warning("This brain is too malformed to be able to use with the [src]."))
			return ATTACK_CHAIN_PROCEED

		if(istype(brain, /obj/item/organ/internal/brain/golem))
			to_chat(user, span_warning("You cannot find a way to plug [brain] into [src]."))
			return ATTACK_CHAIN_PROCEED

		if(!brain.brainmob)
			to_chat(user, span_warning("You aren't sure where this brain came from, but you're pretty sure it's useless."))
			return ATTACK_CHAIN_PROCEED

		if(held_brain)
			to_chat(user, span_userdanger("Somehow, this MMI still has a brain in it. Report this to the bug tracker."))
			. = ATTACK_CHAIN_PROCEED
			CRASH("[user] tried to stick a [brain.name] into [src] in [get_area(src)], but the held brain variable wasn't cleared")

		if(brain.brainmob.mind && !brain.brainmob.mind.hasSoul)
			to_chat(user, span_warning("Нельзя поместить в НКИ мозг существа, потерявшего душу."))
			return ATTACK_CHAIN_PROCEED

		if(!user.drop_transfer_item_to_loc(brain, src))
			return ATTACK_CHAIN_PROCEED

		user.visible_message(
			span_notice("[user] has sticked [brain] into [src]."),
			span_notice("You have sticked [brain] into [src]."),
		)
		brainmob = brain.brainmob
		brain.brainmob = null
		brainmob.container = src
		brainmob.forceMove(src)
		brainmob.set_stat(CONSCIOUS)
		brainmob.set_invis_see(initial(brainmob.see_invisible))
		held_brain = brain
		ADD_TRAIT(brainmob, TRAIT_NO_SPELLS, UNIQUE_TRAIT_SOURCE(src)) // Dont use spells, little brain.
		alien = istype(brain, /obj/item/organ/internal/brain/xeno)
		update_appearance(UPDATE_ICON_STATE|UPDATE_NAME)
		if(radio_action)
			radio_action.UpdateButtonIcon()
		SSblackbox.record_feedback("amount", "mmis_filled", 1)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/mmi_radio_upgrade))
		add_fingerprint(user)
		if(radio)
			to_chat(user, span_warning("The [name] already has a radio installed."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] starts to install [I] into [src]."),
			span_notice("You start to install [I] into [src]..."),
		)
		if(!do_after(user, 2 SECONDS, src) || radio)
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] has installed [I] into [src]."),
			span_notice("You have installed [I] into [src]."),
		)
		if(brainmob)
			to_chat(brainmob, span_notice("MMI radio capability installed."))
		install_radio()
		qdel(I)
		return ATTACK_CHAIN_BLOCKED_ALL

	// Maybe later add encryption key support, but that's a pain in the neck atm
	if(brainmob)
		I.attack(brainmob, user, params)//Oh noooeeeee
		// Brainmobs can take damage, but they can't actually die. Maybe should fix.
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/item/mmi/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(!radio)
		to_chat(user, span_warning("There is no radio in [src]!"))
		return
	user.visible_message(
		span_warning("[user] begins to uninstall the radio from [src]..."), \
		span_notice("You start to uninstall the radio from [src]...")
	)
	if(!I.use_tool(src, user, 40, volume = I.tool_volume) || !radio)
		return
	uninstall_radio()
	new /obj/item/mmi_radio_upgrade(get_turf(src))
	user.visible_message(
		span_warning("[user] uninstalls the radio from [src]."), \
		span_notice("You uninstall the radio from [src].")
	)

/obj/item/mmi/attack_self(mob/user)
	if(!brainmob)
		to_chat(user, span_warning("You upend the MMI, but there's nothing in it."))
	else
		to_chat(user, span_notice("You unlock and upend the MMI, spilling the brain onto the floor."))
		dropbrain(get_turf(user))

/**
 * Gives this MMI a brainmob with the identity of `H`. Used for human-->robot people.
 *
 * Arguments:
 * * H: the human whose name and DNA the brainmob takes.
 * * transfer_mind: whether `H`'s mind moves into the brainmob, for MMIs that take one. The plain MMI never takes it.
 */
/obj/item/mmi/proc/transfer_identity(mob/living/carbon/human/H, transfer_mind = TRUE)
	brainmob = new(src)
	brainmob.name = H.real_name
	brainmob.real_name = H.real_name
	brainmob.dna = H.dna.Clone()
	brainmob.container = src

	if(!istype(H.dna.species) || isnull(H.dna.species.return_organ(INTERNAL_ORGAN_BRAIN))) // Diona/buggy people
		held_brain = new(src)
	else // We have a species, and it has a brain
		var/brain_path = H.dna.species.return_organ(INTERNAL_ORGAN_BRAIN)
		if(!ispath(brain_path, /obj/item/organ/internal/brain))
			brain_path = /obj/item/organ/internal/brain
		held_brain = new brain_path(src) // Slime people will keep their slimy brains this way
	held_brain.dna = brainmob.dna.Clone(share_species = TRUE)
	held_brain.name = "[brainmob.name]’s [initial(held_brain.name)]"
	brainmob.update_sight()
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME)

/**
 * Makes the MMI for a cyborg built from this human and gives it their identity, but not their mind or key.
 *
 * Machine species get a positronic brain whatever `mmi_type` says: a plain MMI would build their posibrain organ,
 * which deletes itself when it has no owner and would stay in the MMI as a deleted `held_brain`.
 * Its speaker starts on, so the player can still talk once the cyborg is destroyed.
 *
 * Arguments:
 * * new_loc: where the MMI is created.
 * * mmi_type: the MMI type for every other species.
 *
 * Returns the new MMI.
 */
/mob/living/carbon/human/proc/create_cyborg_mmi(atom/new_loc, mmi_type = /obj/item/mmi)
	var/obj/item/mmi/new_mmi
	if(ismachineperson(src))
		var/obj/item/mmi/robotic_brain/positronic/posibrain = new(new_loc)
		posibrain.silenced = FALSE
		new_mmi = posibrain
	else
		new_mmi = new mmi_type(new_loc)
	new_mmi.transfer_identity(src, FALSE)
	return new_mmi

//I made this proc as a way to have a brainmob be transferred to any created brain, and to solve the
//problem i was having with alien/nonalien brain drops.
/obj/item/mmi/proc/dropbrain(turf/dropspot)
	if(isnull(held_brain))
		stack_trace("[src] at [loc] attempted to drop brain without a contained brain in [get_area(src)].")
		to_chat(brainmob, span_userdanger("Your MMI did not contain a brain! We'll make a new one for you, but you'd best report this to the bugtracker!"))
		held_brain = new(dropspot) // Let's not ruin someone's round because of something dumb -- Crazylemon
		held_brain.dna = brainmob.dna.Clone(share_species = TRUE)
		held_brain.name = "[brainmob.name]’s [initial(held_brain.name)]"

	brainmob.container = null//Reset brainmob mmi var.
	brainmob.forceMove(held_brain) //Throw mob into brain.
	brainmob.add_to_respawnable_list()
	brainmob.remove_from_alive_mob_list()//Get outta here
	held_brain.brainmob = brainmob//Set the brain to use the brainmob
	held_brain.brainmob.cancel_camera()
	REMOVE_TRAIT(brainmob, TRAIT_NO_SPELLS, UNIQUE_TRAIT_SOURCE(src))
	brainmob = null//Set mmi brainmob var to null
	held_brain.forceMove(dropspot)
	held_brain = null
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME)

/obj/item/mmi/examine(mob/user)
	. = ..()
	if(radio)
		. += span_notice("A radio is installed on [src].")

/obj/item/mmi/proc/install_radio()
	radio = new(src)
	radio.set_broadcasting(TRUE)
	radio_action = new(radio, src)
	if(brainmob && brainmob.loc == src)
		radio_action.Grant(brainmob)

/obj/item/mmi/proc/uninstall_radio()
	QDEL_NULL(radio)
	QDEL_NULL(radio_action)

/obj/item/mmi/proc/apply_effects(mob/living/silicon/robot)
	return

/obj/item/mmi/proc/greet(mob/living/silicon/robot/borg)
	return FALSE

/obj/item/mmi/emp_act(severity)
	if(!brainmob)
		return
	else
		switch(severity)
			if(1)
				brainmob.emp_damage += rand(20,30)
			if(2)
				brainmob.emp_damage += rand(10,20)
			if(3)
				brainmob.emp_damage += rand(0,10)
	..()

/obj/item/mmi/Destroy()
	if(isrobot(loc))
		var/mob/living/silicon/robot/borg = loc
		borg.mmi = null
	QDEL_NULL(brainmob)
	QDEL_NULL(held_brain)
	QDEL_NULL(radio)
	QDEL_NULL(radio_action)
	return ..()

// These two procs are important for when an MMI pilots a mech
// (Brainmob "enters/leaves" the MMI when piloting)
// Also neatly handles basically every case where a brain
// is inserted or removed from an MMI
/obj/item/mmi/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(radio && isbrain(arrived))
		radio_action.Grant(arrived)

/obj/item/mmi/Exited(atom/movable/gone, direction)
	. = ..()
	if(radio && isbrain(gone))
		radio_action.Remove(gone)

/obj/item/mmi/syndie
	name = "Syndicate Man-Machine Interface"
	desc = "Syndicate's own brand of MMI. It enforces laws designed to help Syndicate agents achieve their goals upon cyborgs created with it, but doesn't fit in Nanotrasen AI cores."
	gender = MALE
	origin_tech = "biotech=4;programming=4;syndicate=2"
	syndiemmi = 1
	var/datum/action/innate/overdrive/overdrive = new

/obj/item/mmi/syndie/get_ru_names()
	return alist(
		NOMINATIVE = "НКИ \"Синдиката\"",
		GENITIVE = "НКИ \"Синдиката\"",
		DATIVE = "НКИ \"Синдиката\"",
		ACCUSATIVE = "НКИ \"Синдиката\"",
		INSTRUMENTAL = "НКИ \"Синдиката\"",
		PREPOSITIONAL = "НКИ \"Синдиката\"",
	)

/obj/item/mmi/syndie/apply_effects(mob/living/silicon/robot/borg)
	if(!overdrive.used)
		overdrive.Grant(borg)

/obj/item/mmi/syndie/greet(mob/living/silicon/robot/borg)
	to_chat(borg, span_warning("Вы стали роботом, но ваша личность осталась нетронутой. Вы помните, кто вы и какие у вас цели. Вы не обязаны подчиняться законам или следовать указаниям ИИ."))
	borg.playsound_local(null, 'sound/ambience/antag/emaggedborg.ogg', 100, FALSE)
	return TRUE

/obj/item/mmi/syndie/Destroy()
	QDEL_NULL(overdrive)
	return ..()

/obj/item/mmi/attempt_become_organ(obj/item/organ/external/parent, mob/living/carbon/human/target, special = ORGAN_MANIPULATION_DEFAULT)
	if(!brainmob)
		return FALSE
	if(!parent)
		log_debug("Attempting to insert into a null parent!")
		return FALSE
	if(target.get_organ_slot(INTERNAL_ORGAN_BRAIN))	// one brain at a time
		return FALSE
	var/obj/item/organ/internal/brain/mmi_holder/holder = new
	holder.parent_organ_zone = parent.limb_zone
	forceMove(holder)
	holder.stored_mmi = src
	holder.update_from_mmi()
	if(brainmob?.mind)
		brainmob.mind.transfer_to(target)
	holder.insert(target, ORGAN_MANIPULATION_NOEFFECT)
	return TRUE

// As a synthetic, the only limit on visibility is view range
/obj/item/mmi/contents_ui_distance(src_object, mob/living/user)
	. = ..()
	if((src_object in view(user.client)) && get_dist(src_object, src) <= user.client.maxview())
		return UI_INTERACTIVE	// interactive (green visibility)
	return user.shared_living_ui_distance()

/datum/action/configure_mmi_radio
	name = "Настроить радио MMI"
	desc = "Настроить радио, установленное в вашем MMI."
	check_flags = AB_CHECK_CONSCIOUS
	var/obj/item/mmi = null

/datum/action/configure_mmi_radio/New(Target, obj/item/mmi/M)
	. = ..()
	mmi = M

/datum/action/configure_mmi_radio/Trigger(mob/clicker, trigger_flags)
	if(!..())
		return FALSE
	target.ui_interact(clicker)
	return TRUE

/datum/action/configure_mmi_radio/Destroy()
	mmi = null
	return ..()

/datum/action/configure_mmi_radio/UpdateButtonIcon()
	if(!mmi)
		return
	return ..()
