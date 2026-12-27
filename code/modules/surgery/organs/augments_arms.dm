/obj/item/organ/internal/cyberimp/arm
	name = "arm-mounted implant"
	desc = "Вы не должны это видеть! Обратитесь к администрации и сообщите об ошибке на GitHub."
	parent_organ_zone = BODY_ZONE_R_ARM
	slot = INTERNAL_ORGAN_R_ARM_DEVICE
	icon_state = "toolkit_generic"
	w_class = WEIGHT_CLASS_NORMAL
	actions_types = list(/datum/action/item_action/organ_action/toggle)
	abstract_type = /obj/item/organ/internal/cyberimp/arm
	/// A ref for the arm we're taking up. Mostly for the unregister signal upon removal
	var/obj/hand
	/// Used to store a list of all items inside, for multi-item implants.
	var/list/items_list = list()// I would use contents, but they shuffle on every activation/deactivation leading to interface inconsistencies.
	/// You can use this var for item path, it would be converted into an item on New().
	var/obj/item/active_item
	var/sound_on = 'sound/mecha/mechmove03.ogg'
	var/sound_off = 'sound/mecha/mechmove03.ogg'

/// Do not apply these fixed case forms to a subtype with a different initial name.
/obj/item/organ/internal/cyberimp/arm/get_ru_names()
	if(initial(name) != /obj/item/organ/internal/cyberimp/arm::name)
		return ..()
	return alist(
		NOMINATIVE = "имплант руки",
		GENITIVE = "импланта руки",
		DATIVE = "импланту руки",
		ACCUSATIVE = "имплант руки",
		INSTRUMENTAL = "имплантом руки",
		PREPOSITIONAL = "импланте руки",
	)

/obj/item/organ/internal/cyberimp/arm/Initialize(mapload)
	. = ..()
	if(ispath(active_item))
		active_item = new active_item(src)

	update_transform()
	slot = parent_organ_zone + "_device"
	items_list = contents.Copy()

/obj/item/organ/internal/cyberimp/arm/Destroy()
	QDEL_NULL(active_item)
	QDEL_LIST(items_list)
	hand = null
	return ..()

/obj/item/organ/internal/cyberimp/arm/proc/update_transform()
	if(parent_organ_zone == BODY_ZONE_R_ARM)
		transform = null
	else // Mirroring the icon
		transform = matrix(-1, 0, 0, 0, 1, 0)

/obj/item/organ/internal/cyberimp/arm/examine(mob/user)
	. = ..()
	. += span_notice("[src] is assembled in the [parent_organ_zone == BODY_ZONE_R_ARM ? "right" : "left"] arm configuration.")
	. += span_notice("You can use a screwdriver to reassemble it.")

/obj/item/organ/internal/cyberimp/arm/screwdriver_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	if(parent_organ_zone == BODY_ZONE_R_ARM)
		parent_organ_zone = BODY_ZONE_L_ARM
	else
		parent_organ_zone = BODY_ZONE_R_ARM
	slot = parent_organ_zone + "_device"
	to_chat(user, span_notice("You modify [src] to be installed on the [parent_organ_zone == BODY_ZONE_R_ARM ? "right" : "left"] arm."))
	update_transform()

/obj/item/organ/internal/cyberimp/arm/insert(mob/living/carbon/arm_owner, special = ORGAN_MANIPULATION_DEFAULT)
	. = ..()
	var/side = parent_organ_zone == BODY_ZONE_R_ARM ? BODY_ZONE_R_ARM : BODY_ZONE_L_ARM
	hand = owner.bodyparts_by_name[side]
	if(hand)
		RegisterSignal(hand, COMSIG_ITEM_ATTACK_SELF, PROC_REF(on_item_attack_self)) //If the limb gets an attack-self, open the menu. Only happens when hand is empty
		RegisterSignal(arm_owner, COMSIG_MOB_KEY_DROP_ITEM_DOWN, PROC_REF(dropkey)) //We're nodrop, but we'll watch for the drop hotkey anyway and then stow if possible.

/obj/item/organ/internal/cyberimp/arm/remove(mob/living/carbon/arm_owner, special = ORGAN_MANIPULATION_DEFAULT)
	Retract()
	if(hand)
		UnregisterSignal(hand, COMSIG_ITEM_ATTACK_SELF)
		UnregisterSignal(arm_owner, COMSIG_MOB_KEY_DROP_ITEM_DOWN)
	. = ..()

/obj/item/organ/internal/cyberimp/arm/proc/on_item_attack_self()
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(ui_action_click))

/obj/item/organ/internal/cyberimp/arm/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	return FALSE

/obj/item/organ/internal/cyberimp/arm/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(prob(15/severity) && owner)
		to_chat(owner, span_warning("[declent_ru(NOMINATIVE)] поражён ЭМИ импульсом!"))
		// give the owner an idea about why his implant is glitching
		Retract()

/obj/item/organ/internal/cyberimp/arm/proc/get_overlay_state()
	return "[augment_state][parent_organ_zone == BODY_ZONE_L_ARM ? "_left" : "_right"]"

/obj/item/organ/internal/cyberimp/arm/render()
	var/mutable_appearance/custom_appearance = ..()
	if(!custom_appearance)
		return FALSE

	custom_appearance.icon_state = get_overlay_state()
	return custom_appearance

/obj/item/organ/internal/cyberimp/arm/extra_render()
	var/mutable_appearance/custom_appearance = ..()
	if(!custom_appearance)
		return FALSE

	custom_appearance.icon_state = "[get_overlay_state()]_hand"
	custom_appearance.layer = -HAND_INTORGAN_LAYER
	return custom_appearance

/**
 * Called when the mob uses the "drop item" hotkey
 *
 * Items inside toolset implants have TRAIT_NODROP, but we can still use the drop item hotkey as a
 * quick way to store implant items. In this case, we check to make sure the user has the correct arm
 * selected, and that the item is actually owned by us, and then we'll hand off the rest to Retract()
**/
/obj/item/organ/internal/cyberimp/arm/proc/dropkey(mob/living/carbon/host)
	SIGNAL_HANDLER
	if(!host)
		return //How did we even get here
	var/obj/current_hand = host.hand ? host.get_organ(BODY_ZONE_L_ARM) : host.get_organ(BODY_ZONE_R_ARM)
	if(hand != current_hand)
		return //wrong hand
	// We should not react to the item when it's not in our hand,
	// it makes no sense and other items with something like TRAIT_NODROP might fuck us very badly
	if(!active_item || active_item != host.get_active_hand())
		return
	if(Retract())
		return COMPONENT_CANCEL_DROP

/obj/item/organ/internal/cyberimp/arm/proc/Retract()
	if(!active_item || (active_item in src))
		return FALSE

	owner.visible_message(span_notice("[owner] убира[PLUR_ET_YUT(owner)] [active_item.declent_ru(ACCUSATIVE)] обратно в [parent_organ_zone == BODY_ZONE_R_ARM ? "правую" : "левую"] руку."),
		span_notice("[DECLENT_RU_CAP(active_item, NOMINATIVE)] втягивается в вашу [parent_organ_zone == BODY_ZONE_R_ARM ? "правую" : "левую"] руку."),
		span_italics("Слышен короткий механический щелчок."))

	owner.drop_item_ground(active_item, force = TRUE, silent = TRUE)
	active_item.forceMove(src)
	active_item = null
	playsound(get_turf(owner), sound_off, 50, TRUE)
	return TRUE

/obj/item/organ/internal/cyberimp/arm/proc/Extend(obj/item/augment)
	if(!(augment in src))
		return

	active_item = augment

	ADD_TRAIT(active_item, TRAIT_NODROP, AUGMENT_TRAIT)
	active_item.resistance_flags = INDESTRUCTIBLE|LAVA_PROOF|FIRE_PROOF|UNACIDABLE|ACID_PROOF
	active_item.slot_flags = NONE
	active_item.w_class = WEIGHT_CLASS_HUGE
	active_item.materials = null

	var/arm_slot = (parent_organ_zone == BODY_ZONE_R_ARM ? ITEM_SLOT_HAND_RIGHT : ITEM_SLOT_HAND_LEFT)
	var/obj/item/arm_item = owner.get_item_by_slot(arm_slot)

	if(arm_item)
		if(!owner.drop_item_ground(arm_item))
			to_chat(owner, span_warning("Your [arm_item] interferes with [src]!"))
			return
		else
			to_chat(owner, span_notice("You drop [arm_item] to activate [src]!"))

	if(parent_organ_zone == BODY_ZONE_R_ARM ? !owner.put_in_r_hand(active_item, silent = TRUE) : !owner.put_in_l_hand(active_item, silent = TRUE))
		to_chat(owner, span_warning("Your [src] fails to activate!"))
		return

	// Activate the hand that now holds our item.
	if(parent_organ_zone == BODY_ZONE_R_ARM ? owner.hand : !owner.hand)
		owner.swap_hand()

	owner.visible_message(span_notice("[owner] extends [active_item] from [owner.p_their()] [parent_organ_zone == BODY_ZONE_R_ARM ? "right" : "left"] arm."),
		span_notice("You extend [active_item] from your [parent_organ_zone == BODY_ZONE_R_ARM ? "right" : "left"] arm."),
		span_italics("You hear a short mechanical noise."))
	playsound(get_turf(owner), sound_on, 50, TRUE)

/obj/item/organ/internal/cyberimp/arm/ui_action_click(mob/user, datum/action/action, leftclick)
	if(crit_fail || (!active_item && !length(contents)))
		to_chat(owner, span_warning("The implant doesn't respond. It seems to be broken..."))
		return

	// You can emag the arm-mounted implant by activating it while holding emag in it's hand.
	var/arm_slot = (parent_organ_zone == BODY_ZONE_R_ARM ? ITEM_SLOT_HAND_RIGHT : ITEM_SLOT_HAND_LEFT)
	var/obj/item/inhand_item = owner.get_item_by_slot(arm_slot)
	if(istype(inhand_item, /obj/item/card/emag) && emag_act(owner, inhand_item))
		return

	if(!active_item || (active_item in src))
		active_item = null
		if(length(contents) == 1)
			Extend(contents[1])
		else
			radial_menu(owner)
	else
		Retract()

/obj/item/organ/internal/cyberimp/arm/proc/check_menu(mob/user)
	return (owner && owner == user && owner.stat != DEAD && (src in owner.internal_organs) && !active_item)

/obj/item/organ/internal/cyberimp/arm/proc/radial_menu(mob/user)
	var/list/choices = list()
	for(var/obj/I in items_list)
		choices["[I.name]"] = image(icon = I.icon, icon_state = I.icon_state)
	var/choice = show_radial_menu(owner, owner, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user))
	if(!check_menu(user))
		return
	var/obj/item/selected
	for(var/obj/item in items_list)
		if(item.name == choice)
			selected = item
			break
	if(istype(selected) && (selected in contents))
		Extend(selected)

/obj/item/organ/internal/cyberimp/arm/gun/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(prob(30/severity) && owner && !crit_fail)
		Retract()
		owner.visible_message(span_danger("A loud bang comes from [owner]'s [parent_organ_zone == BODY_ZONE_R_ARM ? "right" : "left"] arm!"))
		playsound(get_turf(owner), 'sound/weapons/flashbang.ogg', 100, TRUE)
		to_chat(owner, span_userdanger("You feel an explosion erupt inside your [parent_organ_zone == BODY_ZONE_R_ARM ? "right" : "left"] arm as your implant breaks!"))
		owner.adjust_fire_stacks(20)
		owner.IgniteMob()
		owner.adjustFireLoss(25)
		crit_fail = 1

/obj/item/organ/internal/cyberimp/arm/gun/laser
	name = "arm-mounted laser implant"
	desc = "Кибернетический имплант со встроенным лазером, скрытым в руке до использования."
	icon_state = "arm_laser"
	origin_tech = "materials=4;combat=4;biotech=4;powerstorage=4"
	contents = newlist(/obj/item/gun/energy/laser/mounted)

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/gun/laser/get_ru_names()
	return alist(
		NOMINATIVE = "имплант встроенного лазера",
		GENITIVE = "импланта встроенного лазера",
		DATIVE = "импланту встроенного лазера",
		ACCUSATIVE = "имплант встроенного лазера",
		INSTRUMENTAL = "имплантом встроенного лазера",
		PREPOSITIONAL = "импланте встроенного лазера",
	)

/obj/item/organ/internal/cyberimp/arm/gun/laser/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/gun/taser
	name = "arm-mounted taser implant"
	desc = "Кибернетический имплант со встроенным тазером, скрытым в руке до использования."
	icon_state = "arm_taser"
	origin_tech = "materials=5;combat=5;biotech=4;powerstorage=4"
	contents = newlist(/obj/item/gun/energy/gun/advtaser/mounted)

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/gun/taser/get_ru_names()
	return alist(
		NOMINATIVE = "имплант встроенного тазера",
		GENITIVE = "импланта встроенного тазера",
		DATIVE = "импланту встроенного тазера",
		ACCUSATIVE = "имплант встроенного тазера",
		INSTRUMENTAL = "имплантом встроенного тазера",
		PREPOSITIONAL = "импланте встроенного тазера",
	)

/obj/item/organ/internal/cyberimp/arm/gun/taser/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/toolset
	name = "integrated toolset implant"
	desc = "Компактная версия набора инструментов инженерного робота, предназначенная для установки в руку. Содержит все необходимые инструменты."
	icon_state = "toolkit_engineering"
	origin_tech = "materials=3;engineering=4;biotech=3;powerstorage=4"
	contents = newlist(/obj/item/screwdriver/cyborg, /obj/item/wrench/cyborg, /obj/item/weldingtool/largetank/cyborg,
		/obj/item/crowbar/cyborg, /obj/item/wirecutters/cyborg, /obj/item/multitool/cyborg)
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/clothing/belts.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "utilitybelt")
	augment_state = "toolkit_engi"
	do_extra_render = TRUE

/// Do not apply these fixed case forms to a subtype with a different initial name.
/obj/item/organ/internal/cyberimp/arm/toolset/get_ru_names()
	if(initial(name) != /obj/item/organ/internal/cyberimp/arm/toolset::name)
		return ..()
	return alist(
		NOMINATIVE = "имплант набора инструментов",
		GENITIVE = "импланта набора инструментов",
		DATIVE = "импланту набора инструментов",
		ACCUSATIVE = "имплант набора инструментов",
		INSTRUMENTAL = "имплантом набора инструментов",
		PREPOSITIONAL = "импланте набора инструментов",
	)

/obj/item/organ/internal/cyberimp/arm/toolset/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/toolset/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(locate(/obj/item/kitchen/knife/combat/cyborg) in items_list)
		return FALSE
	if(user)
		to_chat(user, span_notice("You unlock [src]'s integrated knife!"))
	items_list += new /obj/item/kitchen/knife/combat/cyborg(src)
	return TRUE

/obj/item/organ/internal/cyberimp/arm/atmostoolset
	name = "integrated atmos toolset implant"
	desc = "Компактная версия набора инструментов инженерного робота, предназначенная для установки в руку. Содержит все необходимые инструменты атмосферного техника."
	icon_state = "atmos_arm_implant"
	origin_tech = "materials=3;engineering=4;biotech=3;powerstorage=4"
	contents = newlist(/obj/item/holosign_creator/atmos, /obj/item/rpd, /obj/item/analyzer, /obj/item/destTagger, /obj/item/extinguisher/mini,
		/obj/item/pipe_painter, /obj/item/wrench/cyborg, /obj/item/weldingtool/largetank/cyborg)
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/tools.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "rpd")
	augment_state = "toolkit_engi"
	do_extra_render = TRUE

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/atmostoolset/get_ru_names()
	return alist(
		NOMINATIVE = "имплант набора инструментов атмосферного техника",
		GENITIVE = "импланта набора инструментов атмосферного техника",
		DATIVE = "импланту набора инструментов атмосферного техника",
		ACCUSATIVE = "имплант набора инструментов атмосферного техника",
		INSTRUMENTAL = "имплантом набора инструментов атмосферного техника",
		PREPOSITIONAL = "импланте набора инструментов атмосферного техника",
	)

/obj/item/organ/internal/cyberimp/arm/atmostoolset/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/hacking
	name = "hacking arm implant"
	desc = "Небольшой имплант руки с улучшенной отвёрткой, кусачками и мультитулом для инженеров и работы с оборудованием на месте. Несмотря на название, вполне легален."
	origin_tech = "materials=3;engineering=4;biotech=3;powerstorage=4;abductor=3"
	contents = newlist(/obj/item/screwdriver/cyborg, /obj/item/wirecutters/cyborg, /obj/item/multitool/abductor)
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/device.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "hacktool")
	augment_state = "toolkit_engi"

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/hacking/get_ru_names()
	return alist(
		NOMINATIVE = "имплант набора инструментов для взлома",
		GENITIVE = "импланта набора инструментов для взлома",
		DATIVE = "импланту набора инструментов для взлома",
		ACCUSATIVE = "имплант набора инструментов для взлома",
		INSTRUMENTAL = "имплантом набора инструментов для взлома",
		PREPOSITIONAL = "импланте набора инструментов для взлома",
	)

/obj/item/organ/internal/cyberimp/arm/hacking/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/esword
	name = "arm-mounted energy blade"
	desc = "An illegal, and highly dangerous cybernetic implant that can project a deadly blade of concentrated enregy."
	contents = newlist(/obj/item/melee/energy/blade/hardlight)
	origin_tech = "materials=4;combat=5;biotech=3;powerstorage=2;syndicate=5"

/obj/item/organ/internal/cyberimp/arm/medibeam
	name = "integrated medical beamgun"
	desc = "Кибернетический имплант, позволяющий направлять лечебный луч из руки."
	contents = newlist(/obj/item/gun/medbeam)
	origin_tech = "materials=5;combat=2;biotech=5;powerstorage=4;syndicate=1"
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/chronos.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "chronogun")
	augment_state = "toolkit_med"
	do_extra_render = TRUE

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/medibeam/get_ru_names()
	return alist(
		NOMINATIVE = "имплант лечебного луча",
		GENITIVE = "импланта лечебного луча",
		DATIVE = "импланту лечебного луча",
		ACCUSATIVE = "имплант лечебного луча",
		INSTRUMENTAL = "имплантом лечебного луча",
		PREPOSITIONAL = "импланте лечебного луча",
	)

/obj/item/organ/internal/cyberimp/arm/flash
	name = "integrated high-intensity photon projector" //Why not
	desc = "Встроенный в руку мощный световой проектор, который можно использовать как флешер."
	contents = newlist(/obj/item/flash/armimplant)
	origin_tech = "materials=4;combat=3;biotech=4;magnets=4;powerstorage=3"
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/device.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "flash")
	augment_state = "toolkit"
	do_extra_render = TRUE

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/flash/get_ru_names()
	return alist(
		NOMINATIVE = "имплант флешера",
		GENITIVE = "импланта флешера",
		DATIVE = "импланту флешера",
		ACCUSATIVE = "имплант флешера",
		INSTRUMENTAL = "имплантом флешера",
		PREPOSITIONAL = "импланте флешера",
	)

/obj/item/organ/internal/cyberimp/arm/flash/Initialize(mapload)
	. = ..()
	if(locate(/obj/item/flash/armimplant) in items_list)
		var/obj/item/flash/armimplant/F = locate(/obj/item/flash/armimplant) in items_list
		F.I = src

/obj/item/organ/internal/cyberimp/arm/flash/Extend(obj/item/item)
	. = ..()
	active_item.set_light_range(7)
	active_item.set_light_on(TRUE)

/obj/item/organ/internal/cyberimp/arm/flash/Retract()
	if(!active_item || (active_item in src))
		return FALSE
	active_item.set_light_on(FALSE)
	return ..()

/obj/item/organ/internal/cyberimp/arm/baton
	name = "arm electrification implant"
	desc = "An illegal combat implant that allows the user to administer disabling shocks from their arm."
	contents = newlist(/obj/item/borg/stun)
	origin_tech = "materials=3;combat=5;biotech=4;powerstorage=4;syndicate=3"
	augment_state = "toolkit"
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/combat
	name = "combat cybernetics implant"
	desc = "A powerful cybernetic implant that contains combat modules built into the user's arm"
	contents = newlist(/obj/item/melee/energy/blade/hardlight, /obj/item/gun/medbeam, /obj/item/borg/stun, /obj/item/flash/armimplant)
	origin_tech = "materials=5;combat=7;biotech=5;powerstorage=5;syndicate=6;programming=5"

/obj/item/organ/internal/cyberimp/arm/combat/Initialize(mapload)
	. = ..()
	if(locate(/obj/item/flash/armimplant) in items_list)
		var/obj/item/flash/armimplant/F = locate(/obj/item/flash/armimplant) in items_list
		F.I = src

/obj/item/organ/internal/cyberimp/arm/combat/centcom
	name = "NT specops cybernetics implant"
	desc = "An extremely powerful cybernetic implant that contains combat and utility modules used by NT special forces."
	contents = newlist(/obj/item/gun/energy/pulse/pistol/m1911, /obj/item/door_remote/omni, /obj/item/melee/energy/blade/hardlight, /obj/item/reagent_containers/hypospray/combat/nanites, /obj/item/gun/medbeam, /obj/item/borg/stun, /obj/item/implanter/mindshield, /obj/item/flash/armimplant)
	icon = 'icons/obj/weapons/energy.dmi'
	icon_state = "m1911"
	emp_proof = TRUE

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade
	sound_on = 'sound/weapons/wristblades_on.ogg'
	sound_off = 'sound/weapons/wristblades_off.ogg'

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/horlex
	name = "hidden blade implant"
	desc = "A blade designed to be hidden just beneath the skin. The brain is directly linked to this bad boy, allowing it to spring into action."
	contents = newlist(/obj/item/melee/mantisblade)
	origin_tech = "materials=6;combat=6;biotech=6;syndicate=4;programming=5;"
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/surgery.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "syndie_mantis")
	icon_state = "syndie_mantis"
	emp_proof = TRUE

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/horlex/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/shellguard
	name = "hidden blade implant"
	desc = "A blade designed to be hidden just beneath the skin. The brain is directly linked to this bad boy, allowing it to spring into action."
	contents = newlist(/obj/item/melee/mantisblade/shellguard)
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/surgery.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "mantis")
	origin_tech = "materials=6;combat=6;biotech=6;programming=5;"
	icon_state = "mantis"

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/shellguard/l
	parent_organ_zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(crit_fail)
		return
	crit_fail = TRUE
	Retract()
	addtimer(CALLBACK(src, PROC_REF(reboot)), 10 SECONDS)

/obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/proc/reboot()
	crit_fail = FALSE

/obj/item/organ/internal/cyberimp/arm/surgery
	name = "Inugami toolset implant"
	desc = "Набор хирургических инструментов, спрятанный за потайной панелью на руке пользователя."
	icon = 'icons/map_icons/items/_item.dmi'
	post_init_icon_state = "armimp"
	icon_state = "/obj/item/organ/internal/cyberimp/arm/surgery"
	item_state = "armimp"
	greyscale_config = /datum/greyscale_config/armimp
	greyscale_config_inhand_left = /datum/greyscale_config/armimp_inhand_left
	greyscale_config_inhand_right = /datum/greyscale_config/armimp_inhand_right
	greyscale_colors = "#ffffff#269a9d#269a9d#269a9d"
	contents = newlist(
		/obj/item/retractor/augment,
		/obj/item/hemostat/augment,
		/obj/item/cautery/augment,
		/obj/item/bonesetter/augment,
		/obj/item/scalpel/augment,
		/obj/item/circular_saw/augment,
		/obj/item/bonegel/augment,
		/obj/item/FixOVein/augment,
		/obj/item/surgicaldrill/augment,
	)
	origin_tech = "materials=3;engineering=3;biotech=3;programming=2;magnets=3"
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/storage.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "duffel-med")
	augment_state = "toolkit_med"
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/surgery/get_ru_names()
	return alist(
		NOMINATIVE = "имплант хирургических инструментов",
		GENITIVE = "импланта хирургических инструментов",
		DATIVE = "импланту хирургических инструментов",
		ACCUSATIVE = "имплант хирургических инструментов",
		INSTRUMENTAL = "имплантом хирургических инструментов",
		PREPOSITIONAL = "импланте хирургических инструментов",
	)

/obj/item/organ/internal/cyberimp/arm/surgery/adv
	desc = "Набор лазерных хирургических инструментов, спрятанный за потайной панелью на руке пользователя. Новейшая разработка Inugami!"
	icon_state = "/obj/item/organ/internal/cyberimp/arm/surgery/adv"
	greyscale_colors = "#ffffff#89d640#89d640#89d640"
	contents = newlist(
		/obj/item/scalpel/laser/laser3,
		/obj/item/hemostat/laser,
		/obj/item/retractor/laser,
		/obj/item/surgicaldrill/laser,
		/obj/item/circular_saw/laser,
		/obj/item/bonesetter/laser,
		/obj/item/bonegel,
		/obj/item/FixOVein,
		)
	origin_tech = "materials=5;biotech=3;magnets=4"
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "surgerykit_advanced")

/obj/item/organ/internal/cyberimp/arm/surgery/adv/get_ru_names()
	return alist(
		NOMINATIVE = "имплант Inugami",
		GENITIVE = "импланта Inugami",
		DATIVE = "импланту Inugami",
		ACCUSATIVE = "имплант Inugami",
		INSTRUMENTAL = "имплантом Inugami",
		PREPOSITIONAL = "импланте Inugami",
	)

/obj/item/organ/internal/cyberimp/arm/surgery/adv/ert
	name = "NT-Med toolset implant"
	desc = "Набор хирургических инструментов для военных нужд, спрятанный за потайной панелью на руке пользователя. Крайне редкая модель, используется военными врачами корпорации Nanotrasen."
	icon_state = "/obj/item/organ/internal/cyberimp/arm/surgery/adv/ert"
	greyscale_colors = "#8f8a8a#89d640#89d640#89d640"
	contents = newlist(
		/obj/item/bodyanalyzer/advanced,
		/obj/item/scalpel/laser/manager,
		/obj/item/surgicaldrill/laser,
		/obj/item/circular_saw/laser,
		/obj/item/bonesetter/laser,
		/obj/item/bonegel,
		/obj/item/FixOVein,
		)
	origin_tech = "materials=8;biotech=4;magnets=5;programming=4"
	emp_proof = TRUE

/obj/item/organ/internal/cyberimp/arm/surgery/adv/ert/get_ru_names()
	return alist(
		NOMINATIVE = "имплант NT-Med",
		GENITIVE = "импланта NT-Med",
		DATIVE = "импланту NT-Med",
		ACCUSATIVE = "имплант NT-Med",
		INSTRUMENTAL = "имплантом NT-Med",
		PREPOSITIONAL = "импланте NT-Med",
	)

/obj/item/organ/internal/cyberimp/arm/surgery/alien
	name = "alien surgical toolset implant"
	desc = "Набор экспериментальных хирургических инструментов, спрятанный за потайной панелью на руке пользователя."
	icon_state = "/obj/item/organ/internal/cyberimp/arm/surgery/alien"
	greyscale_colors = "#848fe6#8b045c#5005d4#7e79ad"
	contents = newlist(
		/obj/item/scalpel/alien,
		/obj/item/hemostat/alien,
		/obj/item/retractor/alien,
		/obj/item/circular_saw/alien,
		/obj/item/surgicaldrill/alien,
		/obj/item/cautery/alien,
		/obj/item/bonegel/alien,
		/obj/item/bonesetter/alien,
		/obj/item/FixOVein/alien,
		)
	origin_tech = "materials=4;biotech=3;abductor=2"
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "surgerykit_alien")

/obj/item/organ/internal/cyberimp/arm/surgery/alien/get_ru_names()
	return alist(
		NOMINATIVE = "инородный имплант",
		GENITIVE = "инородного импланта",
		DATIVE = "инородному импланту",
		ACCUSATIVE = "инородный имплант",
		INSTRUMENTAL = "инородным имплантом",
		PREPOSITIONAL = "инородном импланте",
	)

/datum/action/item_action/organ_action/toggle/abductor_belt
	button_icon = 'icons/obj/abductor.dmi'
	button_icon_state = "belt"

/obj/item/organ/internal/cyberimp/arm/toolset_abductor
	name = "alien toolset implant"
	desc = "Инопланетный набор инструментов, предназначенный для установки в руку субъекта."
	icon_state = "toolkit_engineering"
	origin_tech = "materials=5;engineering=5;plasmatech=5;powerstorage=4;abductor=3"
	materials = list(MAT_METAL = 20000, MAT_SILVER = 10000, MAT_PLASMA = 9000, MAT_TITANIUM = 8000, MAT_DIAMOND = 8000)
	contents = newlist(/obj/item/screwdriver/abductor, /obj/item/wirecutters/abductor, /obj/item/crowbar/abductor, /obj/item/wrench/abductor, /obj/item/weldingtool/abductor, /obj/item/multitool/abductor)
	actions_types = list(/datum/action/item_action/organ_action/toggle/abductor_belt)
	augment_state = "toolkit_engi"
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/toolset_abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетный имплант с инструментами",
		GENITIVE = "инопланетного импланта с инструментами",
		DATIVE = "инопланетному импланту с инструментами",
		ACCUSATIVE = "инопланетный имплант с инструментами",
		INSTRUMENTAL = "инопланетным имплантом с инструментами",
		PREPOSITIONAL = "инопланетном импланте с инструментами",
	)

/obj/item/organ/internal/cyberimp/arm/toolset_abductor/l
	parent_organ_zone = BODY_ZONE_L_ARM
	slot = INTERNAL_ORGAN_L_ARM_DEVICE

/datum/action/item_action/organ_action/toggle/abductor_janibelt
	button_icon = 'icons/obj/clothing/belts.dmi'
	button_icon_state = "janibelt_abductor"

/obj/item/organ/internal/cyberimp/arm/janitorial_abductor
	name = "alien janitorial toolset implant"
	desc = "Набор инопланетных инструментов для уборки, предназначенный для установки в руку субъекта."
	icon_state = "toolkit_janitor"
	item_state = "janitor_arm_implant"
	origin_tech = "materials=5;engineering=5;biotech=5;powerstorage=4;abductor=2"
	materials = list(MAT_METAL = 20000, MAT_SILVER = 10000, MAT_PLASMA = 9000, MAT_TITANIUM = 8000, MAT_DIAMOND = 8000)
	contents = newlist(/obj/item/mop/advanced/abductor, /obj/item/soap/syndie/abductor, /obj/item/lightreplacer/bluespace/abductor, /obj/item/holosign_creator/janitor, /obj/item/melee/flyswatter/abductor, /obj/item/reagent_containers/spray/cleaner/safety/abductor)
	actions_types = list(/datum/action/item_action/organ_action/toggle/abductor_janibelt)
	augment_state = "toolkit_jani"
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/janitorial_abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетный имплант с инструментами для уборки",
		GENITIVE = "инопланетного импланта с инструментами для уборки",
		DATIVE = "инопланетному импланту с инструментами для уборки",
		ACCUSATIVE = "инопланетный имплант с инструментами для уборки",
		INSTRUMENTAL = "инопланетным имплантом с инструментами для уборки",
		PREPOSITIONAL = "инопланетном импланте с инструментами для уборки",
	)

/obj/item/organ/internal/cyberimp/arm/janitorial_abductor/l
	parent_organ_zone = BODY_ZONE_L_ARM
	slot = INTERNAL_ORGAN_L_ARM_DEVICE

/obj/item/organ/internal/cyberimp/arm/janitorial
	name = "janitorial toolset implant"
	desc = "Набор уборочного инвентаря, спрятанный за потайной панелью на руке пользователя."
	icon_state = "toolkit_janitor"
	item_state = "janitor_arm_implant"
	contents = newlist(/obj/item/mop/advanced, /obj/item/soap, /obj/item/lightreplacer, /obj/item/holosign_creator/janitor, /obj/item/melee/flyswatter, /obj/item/reagent_containers/spray/cleaner/safety)
	origin_tech = "materials=3;engineering=4;biotech=3"
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/clothing/belts.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "janibelt")
	augment_state = "toolkit_jani"
	do_extra_render = TRUE

/// Do not apply these fixed case forms to a subtype with a different initial name.
/obj/item/organ/internal/cyberimp/arm/janitorial/get_ru_names()
	if(initial(name) != /obj/item/organ/internal/cyberimp/arm/janitorial::name)
		return ..()
	return alist(
		NOMINATIVE = "имплант уборочного инвентаря",
		GENITIVE = "импланта уборочного инвентаря",
		DATIVE = "импланту уборочного инвентаря",
		ACCUSATIVE = "имплант уборочного инвентаря",
		INSTRUMENTAL = "имплантом уборочного инвентаря",
		PREPOSITIONAL = "импланте уборочного инвентаря",
	)

/obj/item/organ/internal/cyberimp/arm/janitorial/l
	parent_organ_zone = BODY_ZONE_L_ARM
	slot = INTERNAL_ORGAN_L_ARM_DEVICE

/obj/item/organ/internal/cyberimp/arm/botanical
	name = "botanical toolset implant"
	desc = "Набор ботанических инструментов, спрятанный за потайной панелью на руке пользователя."
	icon_state = "toolkit_hydro"
	item_state = "botanical_arm_implant"
	contents = newlist(/obj/item/plant_analyzer, /obj/item/cultivator, /obj/item/hatchet, /obj/item/shovel/spade, /obj/item/wirecutters, /obj/item/wrench)
	origin_tech = "materials=3;engineering=4;biotech=3"
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/clothing/belts.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "botanybelt")
	augment_state = "toolkit_hydro"
	do_extra_render = TRUE

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/botanical/get_ru_names()
	return alist(
		NOMINATIVE = "имплант ботанических инструментов",
		GENITIVE = "импланта ботанических инструментов",
		DATIVE = "импланту ботанических инструментов",
		ACCUSATIVE = "имплант ботанических инструментов",
		INSTRUMENTAL = "имплантом ботанических инструментов",
		PREPOSITIONAL = "импланте ботанических инструментов",
	)

/obj/item/organ/internal/cyberimp/arm/botanical/l
	parent_organ_zone = BODY_ZONE_L_ARM
	slot = INTERNAL_ORGAN_L_ARM_DEVICE

// lets make IPCs even *more* vulnerable to EMPs!
/obj/item/organ/internal/cyberimp/arm/power_cord
	name = "APC-compatible power adapter implant"
	desc = "An implant commonly installed inside IPCs in order to allow them to easily collect energy from their environment"
	icon_state = "toolkit_ipc"
	species_type = /datum/species/machine
	origin_tech = "materials=3;biotech=2;powerstorage=3"
	contents = newlist(/obj/item/apc_powercord)

/obj/item/organ/internal/cyberimp/arm/power_cord/emp_act(severity)
	// To allow repair via nanopaste/screwdriver
	// also so IPCs don't also catch on fire and fall even more apart upon EMP
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	damage = 1
	crit_fail = TRUE

/obj/item/organ/internal/cyberimp/arm/power_cord/surgeryize()
	if(crit_fail && owner)
		to_chat(owner, span_notice("Your [src] feels functional again."))
	crit_fail = FALSE

/obj/item/apc_powercord
	name = "power cable"
	desc = "Insert into a nearby APC to draw power from it."
	icon = 'icons/obj/engines_and_power/power.dmi'
	icon_state = "wire1"
	item_flags = NOBLUDGEON
	var/drawing_power = FALSE

/obj/item/apc_powercord/afterattack(atom/target, mob/user, proximity_flag, list/modifiers, status)
	if(!isapc(target) || !ishuman(user) || !proximity_flag)
		return ..()
	if(drawing_power)
		to_chat(user, span_warning("You're already charging."))
		return
	user.changeNext_move(attack_speed)
	var/obj/machinery/power/apc/A = target
	var/mob/living/carbon/human/H = user
	if(H.get_int_organ(/obj/item/organ/internal/cell))
		if((A.obj_flags & EMAGGED) || A.stat & BROKEN)
			do_sparks(3, TRUE, A)
			to_chat(H, span_warning("The APC power currents surge erratically, damaging your chassis!"))
			H.adjustFireLoss(10)
		else if(A.cell && A.cell.charge > 0)
			if(H.nutrition >= NUTRITION_LEVEL_WELL_FED)
				to_chat(user, span_warning("You are already fully charged!"))
			else
				INVOKE_ASYNC(src, PROC_REF(powerdraw_loop), A, H)
		else
			to_chat(user, span_warning("There is no charge to draw from that APC."))
	else
		to_chat(user, span_warning("You lack a cell in which to store charge!"))

/obj/item/apc_powercord/proc/powerdraw_loop(obj/machinery/power/apc/A, mob/living/carbon/human/H)
	H.visible_message(span_notice("[H] inserts a power connector into \the [A]."), span_notice("You begin to draw power from \the [A]."))
	drawing_power = TRUE
	while(do_after(H, 1 SECONDS, A))
		if(loc != H)
			to_chat(H, span_warning("You must keep your connector out while charging!"))
			break
		if(A.cell.charge == 0)
			to_chat(H, span_warning("\The [A] has no more charge."))
			break
		A.charging = APC_IS_CHARGING
		if(A.cell.charge >= 500)
			H.adjust_nutrition(50)
			A.cell.charge -= 500
			to_chat(H, span_notice("You siphon off some of the stored charge for your own use."))
		else
			H.adjust_nutrition(A.cell.charge * 0.1)
			A.cell.charge = 0
			to_chat(H, span_notice("You siphon off the last of \the [A]'s charge."))
			break
		if(H.nutrition > NUTRITION_LEVEL_WELL_FED)
			to_chat(H, span_notice("You are now fully charged."))
			break
	H.visible_message(span_notice("[H] unplugs from \the [A]."), span_notice("You unplug from \the [A]."))
	drawing_power = FALSE

/obj/item/organ/internal/cyberimp/arm/telebaton
	name = "telebaton implant"
	desc = "Telescopic baton implant. Does what it says on the tin" // A better description

	contents = newlist(/obj/item/melee/baton)
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/items.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "baton")
	augment_state = "toolkit"
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/advmop
	name = "advanced mop implant"
	desc = "Улучшенная швабра, встроенная в кибернетический имплант руки."

	contents = newlist(/obj/item/mop/advanced)
	action_icon = list(/datum/action/item_action/organ_action/toggle = 'icons/obj/janitor.dmi')
	action_icon_state = list(/datum/action/item_action/organ_action/toggle = "advmop")
	augment_state = "toolkit_jani"
	do_extra_render = TRUE

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/advmop/get_ru_names()
	return alist(
		NOMINATIVE = "имплант улучшенной швабры",
		GENITIVE = "импланта улучшенной швабры",
		DATIVE = "импланту улучшенной швабры",
		ACCUSATIVE = "имплант улучшенной швабры",
		INSTRUMENTAL = "имплантом улучшенной швабры",
		PREPOSITIONAL = "импланте улучшенной швабры",
	)

/obj/item/organ/internal/cyberimp/arm/cargo
	name = "integrated cargo implant"
	desc = "Всё необходимое для работы в отделе снабжения, кроме вилочного погрузчика."
	origin_tech = "materials=3;engineering=4;biotech=3;powerstorage=4"
	icon_state = "toolkit_cargo"
	contents = newlist(
		/obj/item/stamp/granted,
		/obj/item/stamp/denied,
		/obj/item/hand_labeler,
		/obj/item/clipboard,
		/obj/item/pen/multi,
	)
	actions_types = list(/datum/action/item_action/organ_action/toggle/stamp)

/// Returns the six default Russian case forms.
/obj/item/organ/internal/cyberimp/arm/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "имплант инструментов снабжения",
		GENITIVE = "импланта инструментов снабжения",
		DATIVE = "импланту инструментов снабжения",
		ACCUSATIVE = "имплант инструментов снабжения",
		INSTRUMENTAL = "имплантом инструментов снабжения",
		PREPOSITIONAL = "импланте инструментов снабжения",
	)

/datum/action/item_action/organ_action/toggle/stamp
	button_icon = 'icons/obj/bureaucracy.dmi'
	button_icon_state = "stamp-ok"

/datum/action/item_action/organ_action/toggle/v1_arm
	button_icon = 'icons/obj/items.dmi'
	button_icon_state = "v1_arm"

/obj/item/organ/internal/cyberimp/arm/v1_arm
	name = "vortex feedback arm implant"
	desc = "An implant, that when deployed surrounds the users arm in armor and circuitry, allowing them to redirect nearby projectiles with feedback from the vortex anomaly core."
	origin_tech = "combat=6;magnets=6;biotech=6;engineering=6"
	materials = list(MAT_GOLD = 5000, MAT_URANIUM = 4000, MAT_METAL = 10000, MAT_TITANIUM = 2000, MAT_BLUESPACE = 2000)
	icon = 'icons/obj/items.dmi'
	icon_state = "v1_arm"
	parent_organ_zone = BODY_ZONE_L_ARM //Left arm by default
	slot = INTERNAL_ORGAN_L_ARM_DEVICE
	contents = newlist(/obj/item/shield/v1_arm)
	actions_types = list(/datum/action/item_action/organ_action/toggle/v1_arm)
	augment_state = "v1_arm"
	do_extra_render = TRUE
	var/disabled = FALSE

/obj/item/organ/internal/cyberimp/arm/v1_arm/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	disabled = TRUE
	addtimer(VARSET_CALLBACK(src, disabled, FALSE), 10 SECONDS)

/obj/item/organ/internal/cyberimp/arm/v1_arm/Extend(obj/item/item)
	if(disabled)
		to_chat(owner, span_warning("Your arm fails to extend!"))
		return FALSE
	..()

/obj/item/organ/internal/cyberimp/arm/v1_arm/Retract()
	if(disabled)
		to_chat(owner, span_warning("Your arm fails to retract!"))
		return FALSE
	..()

/obj/item/shield/v1_arm
	name = "vortex feedback arm"
	desc = "A modification to a users arm, allowing them to use a vortex core energy feedback, to parry, reflect, and even empower projectile attacks. Rumors that it runs on the user's blood are unconfirmed."
	icon_state = "v1_arm"
	sprite_sheets_inhand = list(SPECIES_DRASK = 'icons/mob/clothing/species/drask/held.dmi', SPECIES_VOX = 'icons/mob/clothing/species/vox/held.dmi')
	force = 20 //bonk, not sharp
	attack_verb = list("slamed", "punched", "parried", "judged", "styled on", "disrespected", "interrupted", "gored")
	hitsound = 'sound/effects/bang.ogg'
	light_power = 3
	light_color = "#9933ff"
	light_system = OVERLAY_LIGHT
	hit_reaction_chance = -1
	flags = ABSTRACT
	/// The damage the reflected projectile will be increased by
	var/reflect_damage_boost = 10
	/// The cap of the reflected damage. Damage will not be increased above 50, however it will not be reduced to 50 either.
	var/reflect_damage_cap = 50
	var/disabled = FALSE
	var/force_when_disabled = 5 //still basically a metal pipe, just hard to move

/obj/item/shield/v1_arm/emp_act(severity)
	if(disabled)
		return
	. = ..()
	to_chat(loc, span_warning("Your arm seises up!"))
	disabled = TRUE
	force = force_when_disabled
	addtimer(CALLBACK(src, PROC_REF(reboot)), 10 SECONDS)

/obj/item/shield/v1_arm/proc/reboot()
	disabled = FALSE
	force = initial(force)

/obj/item/shield/v1_arm/add_parry_component()
	AddComponent(/datum/component/parry, _stamina_constant = 2, _stamina_coefficient = 0.35, _parry_time_out_time = PARRY_SHIELD_TIMEOUT, _parryable_attack_types = ALL_ATTACK_TYPES, _parry_cooldown = (4 / 3) SECONDS, _no_parry_sound = TRUE) // 0.3333 seconds of cooldown for 75% uptime, countered by ions and plasma pistols

/obj/item/shield/v1_arm/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = ITEM_ATTACK)
	if(disabled)
		return HIT_RESULT_FAILED
	// Hit by a melee weapon or blocked a projectile
	. = ..()

	if(!.) // they did not block the attack
		return

	if(!(. & COMPONENT_BLOCK_PERFECT)) // a normal block
		owner.visible_message(span_danger("[owner] blocks [attack_text] with [src]!"))
		playsound(src, 'sound/weapons/effects/ric3.ogg', 100, TRUE)
		return HIT_RESULT_SUCCESS

	set_light_range(3)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, set_light_range), 0), 0.25 SECONDS)

	if(isprojectile(hitby))
		var/obj/projectile/projectile_hitby = hitby
		if(projectile_hitby.shield_buster || istype(projectile_hitby, /obj/projectile/ion)) //EMP's and unpariable attacks, after all.
			return HIT_RESULT_FAILED

		if(projectile_hitby.reflectability == REFLECTABILITY_NEVER) //only 1 magic spell does this, but hey, needed
			owner.visible_message(span_danger("[owner] blocks [attack_text] with [src]!"))
			playsound(src, 'sound/weapons/effects/ric3.ogg', 100, TRUE)
			return HIT_RESULT_SUCCESS

		projectile_hitby.damage = clamp((projectile_hitby.damage + 10), projectile_hitby.damage, reflect_damage_cap)
		var/sound = SFX_EXPLOSION
		projectile_hitby.hitsound = sound
		projectile_hitby.hitsound_wall = sound
		projectile_hitby.add_overlay(mutable_appearance('icons/obj/weapons/guns/projectiles.dmi', "parry"))
		playsound(src, 'sound/weapons/v1_parry.ogg', 100, TRUE)
		owner.visible_message(span_danger("[owner] parries [attack_text] with [src]!"))
		add_attack_logs(projectile_hitby.firer, src, "hit by [projectile_hitby.type] but got parried by [src]")
		return HIT_RESULT_REFLECY_BACK

	owner.visible_message(span_danger("[owner] parries [attack_text] with [src]!"))
	playsound(src, 'sound/weapons/v1_parry.ogg', 100, TRUE)
	if(attack_type == THROWN_PROJECTILE_ATTACK)
		if(!isitem(hitby))
			return HIT_RESULT_SUCCESS
		var/obj/item/item_hitby = hitby
		addtimer(CALLBACK(item_hitby, TYPE_PROC_REF(/atom/movable, throw_at), locateUID(item_hitby.thrownby), 10, 4, owner), 0.2 SECONDS) //Timer set to 0.2 seconds to ensure item finshes the throwing to prevent double embeds
		return HIT_RESULT_SUCCESS

	if(isitem(hitby))
		melee_attack_chain(owner, hitby.loc)
	else
		melee_attack_chain(owner, hitby)
	return HIT_RESULT_SUCCESS

/obj/item/v1_arm_shell
	name = "vortex feedback arm implant frame"
	desc = "Имплант, ожидающий установки ядра вихревой аномалии."
	icon_state = "v1_arm"
	materials = list(MAT_GOLD = 5000, MAT_URANIUM = 4000, MAT_METAL = 10000, MAT_TITANIUM = 2000, MAT_BLUESPACE = 2000)

/// Returns the six default Russian case forms.
/obj/item/v1_arm_shell/get_ru_names()
	return alist(
		NOMINATIVE = "основание импланта руки с вихревой обратной связью",
		GENITIVE = "основания импланта руки с вихревой обратной связью",
		DATIVE = "основанию импланта руки с вихревой обратной связью",
		ACCUSATIVE = "основание импланта руки с вихревой обратной связью",
		INSTRUMENTAL = "основанием импланта руки с вихревой обратной связью",
		PREPOSITIONAL = "основании импланта руки с вихревой обратной связью",
	)

/obj/item/v1_arm_shell/attackby(obj/item/item, mob/living/user, list/modifiers)
	if(istype(item, /obj/item/assembly/signaler/core/vortex/tier3))
		to_chat(user, span_notice("You insert [item] into the back of the hand, and the implant begins to boot up."))
		new /obj/item/organ/internal/cyberimp/arm/v1_arm(get_turf(src))
		qdel(src)
		qdel(item)
	return ..()

/obj/item/organ/internal/cyberimp/arm/muscle
	name = "strong-arm empowered musculature implant"
	desc = "При установке этот кибернетический имплант усиливает мышцы руки, обеспечивая увеличивающуюся с каждым ударом силу. Достаточно установить только в одну руку."
	icon_state = "muscle_imp"
	parent_organ_zone = BODY_ZONE_L_ARM //Left arm by default
	slot = INTERNAL_ORGAN_L_ARM_DEVICE
	actions_types = list()
	augment_state = "strongarm"
	materials = list(MAT_GOLD = 5000, MAT_METAL = 10000, MAT_TITANIUM = 3000, MAT_BLUESPACE = 2000)
	var/datum/martial_art/muscle_implant/muscle_implant

/obj/item/organ/internal/cyberimp/arm/muscle/get_ru_names()
	return alist(
		NOMINATIVE = "имплант усиленной мускулатуры \"Сильная рука\"",
		GENITIVE = "импланта усиленной мускулатуры \"Сильная рука\"",
		DATIVE = "импланту усиленной мускулатуры \"Сильная рука\"",
		ACCUSATIVE = "имплант усиленной мускулатуры \"Сильная рука\"",
		INSTRUMENTAL = "имплантом усиленной мускулатуры \"Сильная рука\"",
		PREPOSITIONAL = "импланте усиленной мускулатуры \"Сильная рука\"",
	)

/obj/item/organ/internal/cyberimp/arm/muscle/Initialize(mapload)
	. = ..()
	muscle_implant = new()

/obj/item/organ/internal/cyberimp/arm/muscle/Destroy()
	QDEL_NULL(muscle_implant)
	return ..()

/obj/item/organ/internal/cyberimp/arm/muscle/insert(mob/living/carbon/arm_owner, special, dont_remove_slot)
	. = ..()
	muscle_implant.teach(arm_owner, TRUE)

/obj/item/organ/internal/cyberimp/arm/muscle/remove(mob/living/carbon/arm_owner, special)
	. = ..()
	muscle_implant.remove(arm_owner)

/obj/item/organ/internal/cyberimp/arm/muscle/emp_act(severity)
	. = ..()
	if(emp_proof)
		return
	muscle_implant.emp_act(severity, owner)

// Razorwire implant, long reach whip made of extremely thin wire, ouch!

/obj/item/melee/razorwire
	name = "implanted razorwire"
	desc = "Длинный отрезок мономолекулярной нити, встроенный в тыльную сторону вашей руки. \
		Невероятно тонкая и безупречно острая, она без труда прорежет органические материалы; \
		даже с нескольких шагов. Однако результат против чего-либо более прочного будет сильно различаться."
	icon = 'icons/obj/weapons/energy_melee.dmi'
	icon_state = "razorwire"
	righthand_file = 'icons/mob/inhands/implants_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/implants_lefthand.dmi'
	w_class = WEIGHT_CLASS_BULKY
	sharp = TRUE
	force = 25
	armour_penetration = -10
	reach = 2
	hitsound = 'sound/weapons/whip.ogg'
	attack_verb = list("полосует", "хлещет", "стегает", "рассекает")

/obj/item/melee/razorwire/get_ru_names()
	return alist(
		NOMINATIVE = "имплантированная моноструна",
		GENITIVE = "имплантированной моноструны",
		DATIVE = "имплантированной моноструне",
		ACCUSATIVE = "имплантированную моноструну",
		INSTRUMENTAL = "имплантированной моноструной",
		PREPOSITIONAL = "имплантированной моноструне",
	)

/obj/item/melee/razorwire/ComponentInitialize()
	. = ..()
	AddComponent( \
		/datum/component/cleave_attack, \
		afterswing_slowdown = 0, \
		swing_sound = SFX_ENERGY_SWORD_SWING \
	)
	AddElement(/datum/element/item_skins)

/obj/item/melee/razorwire/Initialize(mapload)
	. = ..()
	var/random_colour = pick("razorwire", "razorwire_teal", "razorwire_yellow", "razorwire_purple", "razorwire_green")
	icon_state = random_colour
	update_icon()

/obj/item/melee/razorwire/examine_more(mob/user)
	. = ..()
	. += "<i>Побочный продукт ошибок корпорации \"Киберсан\", превратившихся в концепцию, — катушка моноструны сама по себе является примечательной случайностью. \
	Она состоит из тонкого нитевидного лазера, которым можно манипулировать и размахивать, как хлыстом. Разработанная для простоты развёртывания, нить выходит из запястья, \
	позволяя пользователям с имплантом совершать широкие взмахи и точные порезы по мягким целям. Это та же энергия, что и в других распространённых энергетических оружиях, таких как мечи и кинжалы.</i>"
	. += "<i>Инвестиции \"Киберсан\" в разработку энергетического оружия непреднамеренно привели к созданию катушки моноструны. Изначально пытаясь создать энергетический меч, \
	они получили материал, который, хотя и был перегрет и правильно скомпонован, не смог сохранить форму твёрдого клинка. Заинтригованная этой ошибкой, \
	\"Киберсан\" повторила процесс, получив энергию толщиной с проволоку. После нескольких прототипов они достигли длинной энергоподобной нити. \
	Дальнейшие инновации позволили им спрятать это в контейнере размером с предплечье, \
	с заменой кисти и запястья из того же прочного материала, что используется для сдерживания энергетического оружия. Они назвали это моноструной.</i>"
	. += "<i>Пользуясь популярностью у убийц за скрытность и эффективность, \"Киберсан\" проявляет осторожность в распространении, отдавая предпочтение клиентам в своей милости. \
	Она уступает другим энергетическим оружиям из-за более тонкого и свободного давления, однако ценится больше как вспомогательное оружие для незащищённых мягких целей.</i>"

/datum/action/item_action/organ_action/toggle/razorwire
	button_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "razorwire"

/obj/item/organ/internal/cyberimp/arm/razorwire
	name = "razorwire spool implant"
	desc = "Встроенная катушка моноструны, которую можно использовать как оружие, хлеща ею по врагам. \
		Встроена в тыльную сторону вашей руки — постарайтесь не запутаться."
	contents = newlist(/obj/item/melee/razorwire)
	icon_state = "razorwire"
	actions_types = list(/datum/action/item_action/organ_action/toggle/razorwire)
	origin_tech = "combat=5;biotech=5;syndicate=2"
	materials = list(MAT_METAL = 5000, MAT_SILVER = 2000, MAT_DIAMOND = 2000, MAT_BLUESPACE = 2000)
	augment_state = "razor" // Note: By default the autosurgeons apply the highest level of cover plating.
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/razorwire/get_ru_names()
	return alist(
		NOMINATIVE = "имплант катушки моноструны",
		GENITIVE = "импланта катушки моноструны",
		DATIVE = "импланту катушки моноструны",
		ACCUSATIVE = "имплант катушки моноструны",
		INSTRUMENTAL = "имплантом катушки моноструны",
		PREPOSITIONAL = "импланте катушки моноструны",
	)

/obj/item/organ/internal/cyberimp/arm/razorwire/examine_more(mob/user)
	. = ..()
	for(var/obj/item in contents)
		return item.examine_more(user)

// Shell launch system, an arm mounted single-shot shotgun that comes out of your arm

/obj/item/gun/projectile/revolver/doublebarrel/shell_launcher
	name = "shell launch system"
	desc = "Пушка, удобно размещённая в отсеке предплечья. Это устройство способно стрелять практически любым патроном для дробовика."
	icon_state = "shell_cannon"
	righthand_file = 'icons/mob/inhands/implants_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/implants_lefthand.dmi'
	weapon_weight = WEAPON_LIGHT
	mag_type = /obj/item/ammo_box/magazine/internal/shot/shell_cannon
	can_reskin = FALSE
	can_sawoff = FALSE

/obj/item/gun/projectile/revolver/doublebarrel/shell_launcher/get_ru_names()
	return alist(
		NOMINATIVE = "система запуска снарядов",
		GENITIVE = "системы запуска снарядов",
		DATIVE = "системе запуска снарядов",
		ACCUSATIVE = "систему запуска снарядов",
		INSTRUMENTAL = "системой запуска снарядов",
		PREPOSITIONAL = "системе запуска снарядов",
	)

/obj/item/gun/projectile/revolver/doublebarrel/shell_launcher/proc/missfire(mob/living/carbon/human/human, our_organ)
	to_chat(human, span_warning("Ваша [declent_ru(NOMINATIVE)] да[PLUR_YOT_YUT(src)] осечку!"))
	fast_fire(human, human, zone_override = our_organ)

/obj/item/gun/projectile/revolver/doublebarrel/shell_launcher/examine_more(mob/user)
	. = ..()
	. += "<i>Классика \"Шеллгард\", система запуска снарядов (SLS) изначально была тяжёлым оружейным аксессуаром для МОД-костюма, \
	позже разработанным в тактический дробовик-имплант для предплечья. Хотя компактная конструкция исключает использование крупных боеприпасов, таких как ракеты или горящая плазма, \
	она превосходно стреляет различными мелкими снарядами, как энергетическими, так и кинетическими, благодаря своему продвинутому стволу из плазменного сплава.</i>"
	. += "<i>Адаптация аксессуара, предназначенного для рукавицы механического костюма, создала значительные трудности, \
	прежде всего в миниатюризации ствола и компонентов без ущерба для производительности. Ограничения изначально повредили её восприятию на рынке. \
	Однако руководители позже переориентировали свою нишу на скрытое ношение и универсальные снаряды, \
	сосредоточившись на развёртываемости и скрытности через нейронную активацию. \
	Смена подхода привела к тому, что SLS стала рекламироваться как мощное и компактное оружие скрытого ношения, легко скрываемое и надёжно смертоносное.</i>"
	. += "<i>Несмотря на первоначальные проблемы, сегодня SLS пользуется большой популярностью на рынке имплантов, высоко ценится среди убийц, \
	наёмников и любителей огнестрельного оружия. Её привлекательность заключается не только в скрытности, но и в совместимости с ассортиментом модульных продуктов \"Шеллгард\", \
	а также в потенциале, выходящем за рамки заявленных возможностей.</i>"

/obj/item/ammo_box/magazine/internal/shot/shell_cannon
	name = "shell launch system internal magazine"
	ammo_type = /obj/item/ammo_casing/shotgun/rubbershot
	max_ammo = 1

/obj/item/ammo_box/magazine/internal/shot/shell_cannon/get_ru_names()
	return alist(
		NOMINATIVE = "внутренний магазин системы запуска снарядов",
		GENITIVE = "внутреннего магазина системы запуска снарядов",
		DATIVE = "внутреннему магазину системы запуска снарядов",
		ACCUSATIVE = "внутренний магазин системы запуска снарядов",
		INSTRUMENTAL = "внутренним магазином системы запуска снарядов",
		PREPOSITIONAL = "внутреннем магазине системы запуска снарядов",
	)

/datum/action/item_action/organ_action/toggle/shell_cannon
	button_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "shell_cannon"

/obj/item/organ/internal/cyberimp/arm/shell_launcher
	name = "shell launch system implant"
	desc = "Установленный однозарядный корпус для пушки запуска снарядов; способен стрелять патронами двенадцатого калибра."
	contents = newlist(/obj/item/gun/projectile/revolver/doublebarrel/shell_launcher)
	icon_state = "shell_cannon"
	actions_types = list(/datum/action/item_action/organ_action/toggle/shell_cannon)
	augment_state = "razor"
	do_extra_render = TRUE

/obj/item/organ/internal/cyberimp/arm/shell_launcher/get_ru_names()
	return alist(
		NOMINATIVE = "имплант системы запуска снарядов",
		GENITIVE = "импланта системы запуска снарядов",
		DATIVE = "импланту системы запуска снарядов",
		ACCUSATIVE = "имплант системы запуска снарядов",
		INSTRUMENTAL = "имплантом системы запуска снарядов",
		PREPOSITIONAL = "импланте системы запуска снарядов",
	)

/obj/item/organ/internal/cyberimp/arm/shell_launcher/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(!owner)
		return
	if(emp_proof)
		return
	Retract()
	for(var/obj/item/gun/projectile/revolver/doublebarrel/shell_launcher/gun in contents)
		if(!gun?.chambered?.BB)//found a spent ammo
			return

		if(istype(gun.chambered, /obj/item/ammo_casing/shotgun/ion))
			emp_proof = TRUE //This kills the server without it. Do not remove this.
			gun.missfire(owner, parent_organ_zone)
			emp_proof = FALSE
			to_chat(owner, span_warning("Осечка [gun.chambered.declent_ru(GENITIVE)] приводит к поломке вашего [declent_ru(GENITIVE)]!"))
			necrotize()
			return
		if(istype(gun.chambered, /obj/item/ammo_casing/shotgun/frag12))
			gun.missfire(owner, parent_organ_zone)
			var/obj/item/organ/external/probable_organ = owner.get_bodypart(parent_organ_zone)
			if(probable_organ) //In case it gets popped off by the damage
				probable_organ.droplimb(FALSE, DROPLIMB_BLUNT)
			return
		if(istype(gun.chambered, /obj/item/ammo_casing/shotgun/pulseslug))
			gun.missfire(owner, parent_organ_zone)
			var/obj/item/organ/external/probable_organ = owner.get_bodypart(parent_organ_zone)
			if(probable_organ) //In case it gets popped off by the damage
				probable_organ.droplimb(FALSE, DROPLIMB_BURN)
			return
		gun.chambered.BB.damage *= 2 //Stronger since it is inside you
		gun.missfire(owner, parent_organ_zone)

/obj/item/organ/internal/cyberimp/arm/shell_launcher/examine_more(mob/user)
	. = ..()
	for(var/obj/item in contents)
		return item.examine_more(user)
