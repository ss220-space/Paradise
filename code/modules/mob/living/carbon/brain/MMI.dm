/obj/item/mmi
	name = "Man-Machine Interface"
	gender = MALE
	desc = "Безликая аббревиатура НКИ в устах воина скрывает истинный ужас этого чудовищного устройства."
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

/// Localizes generated occupant labels without caching an individual mind name by type.
/obj/item/mmi/get_ru_names_cached()
	if(name == initial(name) || length(ru_names))
		return ..()
	// Other code can assign the raw name directly.
	var/name_prefix = "Man-Machine Interface: "
	var/localized_prefix = ""
	if(findtextEx(name, "[name_prefix]Alien - ") == 1)
		name_prefix += "Alien - "
		localized_prefix = "ксеноморф — "
	if(findtextEx(name, name_prefix) == 1)
		var/alist/interface_names = get_interface_ru_names()
		var/display_suffix = localized_prefix + copytext(name, length(name_prefix) + 1)
		for(var/case_id in NOMINATIVE to PREPOSITIONAL)
			interface_names[case_id] = "[interface_names[case_id]]: [display_suffix]"
		return interface_names
	name_prefix = "[initial(name)]: "
	if(findtextEx(name, name_prefix) != 1)
		return null
	var/alist/names = ..()
	if(!length(names))
		return null
	names = names.Copy()
	var/name_suffix = copytext(name, length(name_prefix) + 1)
	for(var/case_id in NOMINATIVE to PREPOSITIONAL)
		names[case_id] = "[names[case_id]]: [name_suffix]"
	return names

/// Returns six Russian case forms for the default name, delegating for subtypes with a different default name.
/obj/item/mmi/get_ru_names()
	if(initial(name) != /obj/item/mmi::name)
		return ..()
	return get_interface_ru_names()

/// Returns a fresh set of six interface declensions for use with occupant names.
/obj/item/mmi/proc/get_interface_ru_names()
	return alist(
		NOMINATIVE = "нейрокомпьютерный интерфейс (НКИ)",
		GENITIVE = "нейрокомпьютерного интерфейса (НКИ)",
		DATIVE = "нейрокомпьютерному интерфейсу (НКИ)",
		ACCUSATIVE = "нейрокомпьютерный интерфейс (НКИ)",
		INSTRUMENTAL = "нейрокомпьютерным интерфейсом (НКИ)",
		PREPOSITIONAL = "нейрокомпьютерном интерфейсе (НКИ)",
	)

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
	ru_names = null

/obj/item/mmi/attackby(obj/item/I, mob/user, params)
	if(is_internal_organ_brain(I)) //Time to stick a brain in it --NEO
		add_fingerprint(user)
		var/obj/item/organ/internal/brain/brain = I
		if(brainmob)
			to_chat(user, span_warning("[DECLENT_RU_CAP(src, NOMINATIVE)] уже занят[GEND_A_O_Y(src)]."))
			return ATTACK_CHAIN_PROCEED

		if(istype(brain, /obj/item/organ/internal/brain/crystal))
			to_chat(user, span_warning("Этот мозг слишком сильно деформирован, чтобы использовать его в [declent_ru(PREPOSITIONAL)]."))
			return ATTACK_CHAIN_PROCEED

		if(istype(brain, /obj/item/organ/internal/brain/golem))
			to_chat(user, span_warning("Вам не удаётся подключить [brain.declent_ru(ACCUSATIVE)] к [declent_ru(DATIVE)]."))
			return ATTACK_CHAIN_PROCEED

		if(!brain.brainmob)
			to_chat(user, span_warning("Вы не знаете, откуда взялся этот мозг, но уверены, что он бесполезен."))
			return ATTACK_CHAIN_PROCEED

		if(held_brain)
			to_chat(user, span_userdanger("По какой-то причине в НКИ остался мозг. Сообщите об этом в баг-трекере."))
			. = ATTACK_CHAIN_PROCEED
			CRASH("[user] tried to stick a [brain.name] into [src] in [get_area(src)], but the held brain variable wasn't cleared")

		if(brain.brainmob.mind && !brain.brainmob.mind.hasSoul)
			to_chat(user, span_warning("Нельзя поместить в НКИ мозг существа, потерявшего душу."))
			return ATTACK_CHAIN_PROCEED

		if(!user.drop_transfer_item_to_loc(brain, src))
			return ATTACK_CHAIN_PROCEED

		user.visible_message(
			span_notice("[user] поместил[GEND_A_O_I(user)] [brain.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы помещаете [brain.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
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
			to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] уже установлено радио."))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] начал[GEND_A_O_I(user)] устанавливать [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы начинаете устанавливать [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]..."),
		)
		if(!do_after(user, 2 SECONDS, src) || radio)
			return ATTACK_CHAIN_PROCEED
		if(!user.drop_transfer_item_to_loc(I, src))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] установил[GEND_A_O_I(user)] [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
			span_notice("Вы устанавливаете [I.declent_ru(ACCUSATIVE)] в [declent_ru(ACCUSATIVE)]."),
		)
		if(brainmob)
			to_chat(brainmob, span_notice("Установлен модуль радиосвязи НКИ."))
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
		to_chat(user, span_warning("В [declent_ru(PREPOSITIONAL)] нет радио!"))
		return
	user.visible_message(
		span_warning("[user] начал[GEND_A_O_I(user)] демонтировать радио из [declent_ru(GENITIVE)]..."), \
		span_notice("Вы начинаете демонтировать радио из [declent_ru(GENITIVE)]...")
	)
	if(!I.use_tool(src, user, 40, volume = I.tool_volume) || !radio)
		return
	uninstall_radio()
	new /obj/item/mmi_radio_upgrade(get_turf(src))
	user.visible_message(
		span_warning("[user] демонтировал[GEND_A_O_I(user)] радио из [declent_ru(GENITIVE)]."), \
		span_notice("Вы демонтируете радио из [declent_ru(GENITIVE)].")
	)

/obj/item/mmi/attack_self(mob/user)
	if(!brainmob)
		to_chat(user, span_warning("Вы переворачиваете НКИ, но в нём ничего нет."))
	else
		to_chat(user, span_notice("Вы разблокируете и переворачиваете НКИ, вываливая мозг на пол."))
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
		to_chat(brainmob, span_userdanger("В Вашем НКИ не оказалось мозга! Для Вас будет создан новый, но лучше сообщите об этом в баг-трекере!"))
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
		. += span_notice("В [declent_ru(PREPOSITIONAL)] установлено радио.")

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
	desc = "Нейрокомпьютерный интерфейс Синдиката. На созданных с его помощью роботов распространяются законы, призванные помогать агентам Синдиката достигать их целей. Несовместим с ядрами ИИ \"Нанотрейзен\"."
	origin_tech = "biotech=4;programming=4;syndicate=2"
	syndiemmi = 1
	var/datum/action/innate/overdrive/overdrive = new

/obj/item/mmi/syndie/get_ru_names()
	return alist(
		NOMINATIVE = "нейрокомпьютерный интерфейс (НКИ) \"Синдиката\"",
		GENITIVE = "нейрокомпьютерного интерфейса (НКИ) \"Синдиката\"",
		DATIVE = "нейрокомпьютерному интерфейсу (НКИ) \"Синдиката\"",
		ACCUSATIVE = "нейрокомпьютерный интерфейс (НКИ) \"Синдиката\"",
		INSTRUMENTAL = "нейрокомпьютерным интерфейсом (НКИ) \"Синдиката\"",
		PREPOSITIONAL = "нейрокомпьютерном интерфейсе (НКИ) \"Синдиката\"",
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
	name = "Настроить радио НКИ"
	desc = "Настроить радио, установленное в Вашем НКИ."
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
