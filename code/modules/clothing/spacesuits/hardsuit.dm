//Baseline hardsuits
/obj/item/clothing/head/helmet/space/hardsuit
	name = "hardsuit helmet"
	icon_state = "hardsuit0-engineering"
	base_icon_state = "hardsuit"
	item_state = "eng_helm"
	armor = list(MELEE = 10, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 50, ACID = 75)
	item_color = "engineering" //Determines used sprites: hardsuit[on]-[color] and hardsuit[on]-[color]2 (lying down sprite)
	max_integrity = 300
	allowed = list(/obj/item/flashlight)
	light_range = 4
	light_on = FALSE
	chameleon_forbidden = TRUE
	light_system = OVERLAY_LIGHT_DIRECTIONAL
	actions_types = list(/datum/action/item_action/toggle_helmet_light)

	//Species-specific stuff.
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/helmet.dmi',
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hardsuit/get_ru_names()
	if(initial(name) != /obj/item/clothing/head/helmet/space/hardsuit::name)
		return ..()
	return alist(
		NOMINATIVE = "шлем ИКСа",
		GENITIVE = "шлема ИКСа",
		DATIVE = "шлему ИКСа",
		ACCUSATIVE = "шлем ИКСа",
		INSTRUMENTAL = "шлемом ИКСа",
		PREPOSITIONAL = "шлеме ИКСа",
	)

/obj/item/clothing/head/helmet/space/hardsuit/Initialize(mapload, obj/item/clothing/suit/space/hardsuit/parent)
	. = ..()
	if(!istype(parent))
		stack_trace("Investigate hardsuit helmet ([type]). Initialized without proper suit.")

/obj/item/clothing/head/helmet/space/hardsuit/update_icon_state()
	icon_state = "[base_icon_state][light_on]-[item_color]"

/obj/item/clothing/head/helmet/space/hardsuit/attack_self(mob/user)
	toggle_light()

/obj/item/clothing/head/helmet/space/hardsuit/proc/toggle_light(update_buttons = TRUE)
	set_light_on(!light_on)
	update_icon(UPDATE_ICON_STATE)
	update_equipped_item(update_buttons)

/obj/item/clothing/head/helmet/space/hardsuit/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_HEAD)
		return TRUE

/obj/item/clothing/head/helmet/space/hardsuit/proc/display_visor_message(msg)
	var/mob/wearer = loc
	if(msg && ishuman(wearer))
		wearer.show_message("[span_robot(span_bold(msg))]", EMOTE_AUDIBLE)

/obj/item/clothing/head/helmet/space/hardsuit/emp_act(severity)
	..()
	display_visor_message("Зафиксирован [severity > 1 ? "слабый" : "сильный"] электромагнитный импульс!")

/obj/item/clothing/head/helmet/space/hardsuit/extinguish_light(force = FALSE)
	if(light_on)
		toggle_light()
		visible_message(span_danger("[src]'s light fades and turns off."))

/obj/item/clothing/suit/space/hardsuit
	name = "hardsuit"
	desc = "Специальный ИКС для работы в условиях, опасных не только отсутствием атмосферы. Защищает лучше обычного скафандра."
	icon_state = "hardsuit-engineering"
	item_state = "eng_hardsuit"
	max_integrity = 300
	armor = list(MELEE = 10, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 50, ACID = 75)
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals,/obj/item/t_scanner, /obj/item/rcd, /obj/item/rpd)
	siemens_coefficient = 0
	var/obj/item/clothing/head/helmet/space/hardsuit/helmet
	actions_types = list(/datum/action/item_action/toggle_helmet)
	var/helmettype = /obj/item/clothing/head/helmet/space/hardsuit
	jetpack_upgradable = TRUE
	light_on = FALSE
	hide_tail_by_species = list(SPECIES_VOX , SPECIES_VULPKANIN , SPECIES_UNATHI, SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_DRACONOID, SPECIES_TAJARAN)
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form")
	sprite_sheets = list(
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_SKRELL = 'icons/mob/clothing/species/skrell/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
	)

	var/obj/item/hardsuit_taser_proof/taser_proof = null

/obj/item/clothing/suit/space/hardsuit/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/space/hardsuit::name)
		return ..()
	return alist(
		NOMINATIVE = "ИКС",
		GENITIVE = "ИКСа",
		DATIVE = "ИКСу",
		ACCUSATIVE = "ИКС",
		INSTRUMENTAL = "ИКСом",
		PREPOSITIONAL = "ИКСе",
	)

/obj/item/clothing/suit/space/hardsuit/Initialize(mapload)
	. = ..()
	MakeHelmet()

/obj/item/clothing/suit/space/hardsuit/Destroy()
	unequip_helmet()
	helmet = null
	taser_proof?.hardsuit = null
	taser_proof = null
	return ..()

/obj/item/clothing/suit/space/hardsuit/proc/MakeHelmet()
	if(!helmettype || helmet)
		return

	helmet = new helmettype(src, src)
	helmet.update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)
	RegisterSignal(helmet, COMSIG_ITEM_DROPPED, PROC_REF(on_helmet_dropped))
	RegisterSignal(helmet, COMSIG_ITEM_EQUIPPED, PROC_REF(on_helmet_equipped))
	RegisterSignal(helmet, COMSIG_QDELETING, PROC_REF(on_helmet_destroyed))

/obj/item/clothing/suit/space/hardsuit/proc/on_helmet_dropped()
	SIGNAL_HANDLER

	RemoveHelmet()

/obj/item/clothing/suit/space/hardsuit/proc/on_helmet_equipped(datum/source, mob/user, slot)
	SIGNAL_HANDLER

	if(slot & ITEM_SLOT_HEAD)
		return
	RemoveHelmet()

/obj/item/clothing/suit/space/hardsuit/proc/on_helmet_destroyed()
	SIGNAL_HANDLER

	RemoveHelmet()
	helmet = null

/obj/item/clothing/suit/space/hardsuit/equipped(mob/user, slot, initial)
	. = ..()
	RemoveHelmet()

/obj/item/clothing/suit/space/hardsuit/dropped(mob/user, slot, silent = FALSE)
	. = ..()
	RemoveHelmet()

/obj/item/clothing/suit/space/hardsuit/ui_action_click(mob/user, datum/action/action, leftclick)
	ToggleHelmet()

/obj/item/clothing/suit/space/hardsuit/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot == ITEM_SLOT_CLOTH_OUTER) //we only give the mob the ability to toggle the helmet if he's wearing the hardsuit.
		return TRUE

/obj/item/clothing/suit/space/hardsuit/attack_self(mob/user)
	user.changeNext_move(CLICK_CD_MELEE)
	..()

/obj/item/clothing/suit/space/hardsuit/attackby(obj/item/I, mob/user, params)
	. = ..()

	if(ATTACK_CHAIN_CANCEL_CHECK(.))
		return .

	if(istype(I, /obj/item/hardsuit_taser_proof))
		add_fingerprint(user)
		var/obj/item/hardsuit_taser_proof/new_taser_proof = I
		if(user.get_item_by_slot(ITEM_SLOT_CLOTH_OUTER) == src)
			to_chat(user, span_warning("You cannot install the upgrade into [src] while wearing it."))
			return .
		if(taser_proof)
			to_chat(user, span_warning("The [name] already has a taser proof upfrage installed."))
			return .
		if(!user.drop_transfer_item_to_loc(new_taser_proof, src))
			return .
		to_chat(user, span_notice("You have successfully installed the taser proof upgrade into [src]."))
		taser_proof = new_taser_proof
		taser_proof.hardsuit = src
		return .|ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/hardsuit_shield))
		add_fingerprint(user)
		var/obj/item/hardsuit_shield/new_shield = I
		if(user.get_item_by_slot(ITEM_SLOT_CLOTH_OUTER) == src)
			to_chat(user, span_warning("You cannot install the upgrade into [src] while wearing it."))
			return .
		var/datum/component/shielded/shielded = GetComponent(/datum/component/shielded)
		if(istype(shielded))
			to_chat(user, span_warning("The [name] already has a shield installed."))
			return .
		if(!user.drop_transfer_item_to_loc(new_shield, src))
			return .
		to_chat(user, span_notice("You have successfully installed the shield upgrade into [src]."))
		new_shield.attach_to_suit(src)
		return .|ATTACK_CHAIN_BLOCKED_ALL

/obj/item/clothing/suit/space/hardsuit/proc/ToggleHelmet()
	if(suit_adjusted)
		return RemoveHelmet()
	return EngageHelmet()

/obj/item/clothing/suit/space/hardsuit/proc/EngageHelmet()
	var/mob/living/carbon/human/wearer = loc
	if(suit_adjusted || !ishuman(wearer))
		return FALSE
	if(wearer.wear_suit != src)
		to_chat(wearer, span_warning("You must be wearing [src] to engage the helmet!"))
		return FALSE
	if(!helmet)
		to_chat(wearer, span_warning("[src] has no helmet anymore!"))
		return FALSE
	if(wearer.head)
		to_chat(wearer, span_warning("You're already wearing something on your head!"))
		return FALSE
	if(taser_proof?.ert_mindshield_locked)
		if(isertmindshielded(wearer))
			to_chat(wearer, span_notice("Access granted, identity verified..."))
		else
			to_chat(wearer, span_warning("Access denied. The user is not identified!"))
			return FALSE
	if(!wearer.equip_to_slot_if_possible(helmet, ITEM_SLOT_HEAD, initial = TRUE))
		return FALSE
	. = TRUE
	suit_adjusted = TRUE
	playsound(wearer, 'sound/items/rig_deploy.ogg', 110, TRUE)
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)
	to_chat(wearer, span_notice("You engage the helmet on [src]."))
	wearer.update_worn_oversuit()
	wearer.wear_glasses_update(wearer.get_item_by_slot(ITEM_SLOT_EYES))
	for(var/datum/action/action as anything in actions)
		action.UpdateButtonIcon()

/obj/item/clothing/suit/space/hardsuit/proc/RemoveHelmet()
	unequip_helmet()
	if(!suit_adjusted)
		return FALSE
	. = TRUE
	suit_adjusted = FALSE
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)
	playsound(loc, 'sound/items/rig_retract.ogg', 110, TRUE)
	for(var/datum/action/action as anything in actions)
		action.UpdateButtonIcon()

/obj/item/clothing/suit/space/hardsuit/proc/unequip_helmet()
	if(!helmet || helmet.loc == src)
		return
	var/mob/living/carbon/human/wearer = helmet.loc
	if(!ishuman(wearer))
		helmet.forceMove(src)
		return
	wearer.transfer_item_to_loc(helmet, src, force = TRUE, silent = TRUE)
	wearer.update_worn_oversuit()

//Engineering hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/engine
	name = "engineering hardsuit helmet"
	desc = "Шлем для работы в опасной среде с низким давлением. Имеет защиту от радиации."
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 100, ACID = 75)
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/engine/get_ru_names()
	return alist(
		NOMINATIVE = "шлем инженерного ИКСа",
		GENITIVE = "шлема инженерного ИКСа",
		DATIVE = "шлему инженерного ИКСа",
		ACCUSATIVE = "шлем инженерного ИКСа",
		INSTRUMENTAL = "шлемом инженерного ИКСа",
		PREPOSITIONAL = "шлеме инженерного ИКСа",
	)

/obj/item/clothing/head/helmet/space/hardsuit/engine/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/radiation_protected_clothing)

/obj/item/clothing/suit/space/hardsuit/engine
	name = "engineering hardsuit"
	desc = "ИКС для работы в опасной среде с низким давлением. Имеет защиту от радиации."
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 100, ACID = 75)
	resistance_flags = FIRE_PROOF
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine
	dog_fashion = /datum/dog_fashion/back/hardsuit

/obj/item/clothing/suit/space/hardsuit/engine/get_ru_names()
	return alist(
		NOMINATIVE = "инженерный ИКС",
		GENITIVE = "инженерного ИКСа",
		DATIVE = "инженерному ИКСу",
		ACCUSATIVE = "инженерный ИКС",
		INSTRUMENTAL = "инженерным ИКСом",
		PREPOSITIONAL = "инженерном ИКСе",
	)

/obj/item/clothing/suit/space/hardsuit/engine/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/radiation_protected_clothing)

/obj/item/clothing/suit/space/hardsuit/engine/equipped(mob/user, slot)
	. = ..()
	AddComponent(/datum/component/geiger_sound)

/obj/item/clothing/suit/space/hardsuit/engine/dropped()
	. = ..()
	qdel(GetComponent(/datum/component/geiger_sound))

//Atmospherics
/obj/item/clothing/head/helmet/space/hardsuit/engine/atmos
	name = "atmospherics hardsuit helmet"
	desc = "Шлем для работы в опасной среде с низким давлением. Имеет термозащиту."
	icon_state = "hardsuit0-atmos"
	item_state = "atmos_helm"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 100, ACID = 75)
	item_color = "atmos"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT

/obj/item/clothing/head/helmet/space/hardsuit/engine/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "шлем атмосферного ИКСа",
		GENITIVE = "шлема атмосферного ИКСа",
		DATIVE = "шлему атмосферного ИКСа",
		ACCUSATIVE = "шлем атмосферного ИКСа",
		INSTRUMENTAL = "шлемом атмосферного ИКСа",
		PREPOSITIONAL = "шлеме атмосферного ИКСа",
	)

/obj/item/clothing/suit/space/hardsuit/engine/atmos
	name = "atmospherics hardsuit"
	desc = "ИКС для работы в опасной среде с низким давлением. Имеет термозащиту."
	icon_state = "hardsuit-atmos"
	item_state = "atmos_hardsuit"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 100, ACID = 75)
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine/atmos
	dog_fashion = null

/obj/item/clothing/suit/space/hardsuit/engine/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "атмосферный ИКС",
		GENITIVE = "атмосферного ИКСа",
		DATIVE = "атмосферному ИКСу",
		ACCUSATIVE = "атмосферный ИКС",
		INSTRUMENTAL = "атмосферным ИКСом",
		PREPOSITIONAL = "атмосферном ИКСе",
	)

//Chief Engineer's hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/engine/elite
	name = "advanced hardsuit helmet"
	desc = "Улучшенный шлем для работы в опасной среде с низким давлением. Отполирован до блеска."
	icon_state = "hardsuit0-white"
	item_state = "ce_helm"
	armor = list(MELEE = 40, BULLET = 5, LASER = 10, ENERGY = 25, BOMB = 50, BIO = 100, FIRE = 100, ACID = 90)
	item_color = "white"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT

/obj/item/clothing/head/helmet/space/hardsuit/engine/elite/get_ru_names()
	return alist(
		NOMINATIVE = "шлем улучшенного ИКСа",
		GENITIVE = "шлема улучшенного ИКСа",
		DATIVE = "шлему улучшенного ИКСа",
		ACCUSATIVE = "шлем улучшенного ИКСа",
		INSTRUMENTAL = "шлемом улучшенного ИКСа",
		PREPOSITIONAL = "шлеме улучшенного ИКСа",
	)

/obj/item/clothing/suit/space/hardsuit/engine/elite
	name = "advanced hardsuit"
	desc = "Улучшенный ИКС для работы в опасной среде с низким давлением. Отполирован до блеска."
	icon_state = "hardsuit-white"
	item_state = "ce_hardsuit"
	armor = list(MELEE = 40, BULLET = 5, LASER = 10, ENERGY = 25, BOMB = 50, BIO = 100, FIRE = 100, ACID = 90)
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/engine/elite
	jetpack = /obj/item/tank/jetpack/suit
	dog_fashion = null

/obj/item/clothing/suit/space/hardsuit/engine/elite/get_ru_names()
	return alist(
		NOMINATIVE = "улучшенный ИКС",
		GENITIVE = "улучшенного ИКСа",
		DATIVE = "улучшенному ИКСу",
		ACCUSATIVE = "улучшенный ИКС",
		INSTRUMENTAL = "улучшенным ИКСом",
		PREPOSITIONAL = "улучшенном ИКСе",
	)

//Mining hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/mining
	name = "mining hardsuit helmet"
	desc = "Шлем для работы в опасной среде с низким давлением. Имеет усиленные пластины."
	icon_state = "hardsuit0-mining"
	item_state = "mining_helm"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 50, BIO = 100, FIRE = 50, ACID = 75)
	item_color = "mining"
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF
	light_range = 7

/obj/item/clothing/head/helmet/space/hardsuit/mining/get_ru_names()
	return alist(
		NOMINATIVE = "шлем шахтёрского ИКСа",
		GENITIVE = "шлема шахтёрского ИКСа",
		DATIVE = "шлему шахтёрского ИКСа",
		ACCUSATIVE = "шлем шахтёрского ИКСа",
		INSTRUMENTAL = "шлемом шахтёрского ИКСа",
		PREPOSITIONAL = "шлеме шахтёрского ИКСа",
	)

/obj/item/clothing/suit/space/hardsuit/mining
	name = "mining hardsuit"
	desc = "ИКС для работы в опасной среде с низким давлением. Имеет усиленные пластины."
	icon_state = "hardsuit-mining"
	item_state = "mining_hardsuit"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 15, BOMB = 50, BIO = 100, FIRE = 50, ACID = 75)
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF
	allowed = ALLOWED_MINING_SUIT_ITEMS
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/mining

/obj/item/clothing/suit/space/hardsuit/mining/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрский ИКС",
		GENITIVE = "шахтёрского ИКСа",
		DATIVE = "шахтёрскому ИКСу",
		ACCUSATIVE = "шахтёрский ИКС",
		INSTRUMENTAL = "шахтёрским ИКСом",
		PREPOSITIONAL = "шахтёрском ИКСе",
	)

//Syndicate hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/syndi
	name = "blood-red hardsuit helmet"
	desc = "Улучшенный двухрежимный шлем для специальных операций. В режиме перемещения. Собственность Горлексских Мародёров."
	alt_desc = " Боевой режим: улучшенный двухрежимный шлем для специальных операций. Собственность Горлексских Мародёров."
	icon_state = "hardsuit0-syndi"
	item_state = "syndie_helm"
	armor = list(MELEE = 40, BULLET = 50, LASER = 30, ENERGY = 30, BOMB = 35, BIO = 100, FIRE = 50, ACID = 90)
	item_color = "syndi"
	var/on = FALSE
	var/obj/item/clothing/suit/space/hardsuit/syndi/linkedsuit = null
	actions_types = list(/datum/action/item_action/toggle_helmet_mode)
	visor_flags_inv = HIDEMASK|HIDEGLASSES|HIDENAME|HIDETAIL
	visor_flags= STOPSPRESSUREDAMAGE
	var/combat_slow = 0
	var/eva_slow = 1

/obj/item/clothing/head/helmet/space/hardsuit/syndi/get_ru_names()
	return alist(
		NOMINATIVE = "шлем кроваво-красного ИКСа",
		GENITIVE = "шлема кроваво-красного ИКСа",
		DATIVE = "шлему кроваво-красного ИКСа",
		ACCUSATIVE = "шлем кроваво-красного ИКСа",
		INSTRUMENTAL = "шлемом кроваво-красного ИКСа",
		PREPOSITIONAL = "шлеме кроваво-красного ИКСа",
	)

/obj/item/clothing/head/helmet/space/hardsuit/syndi/Destroy()
	linkedsuit = null
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/syndi/update_icon_state()
	icon_state = "hardsuit[on]-[item_color]"

/obj/item/clothing/head/helmet/space/hardsuit/syndi/update_name(updates = ALL)
	. = ..()
	name = "[initial(name)][on ? "" : " (combat)"]"
	if(length(get_ru_names_cached()))
		set_ru_names_suffix(on ? "" : " (боевой режим)")

/obj/item/clothing/head/helmet/space/hardsuit/syndi/update_desc(updates = ALL)
	. = ..()
	desc = "[initial(desc)][on ? "" : alt_desc]"

/obj/item/clothing/head/helmet/space/hardsuit/syndi/attack_self(mob/user)
	adjust_headgear(user)

/obj/item/clothing/head/helmet/space/hardsuit/syndi/adjust_headgear(mob/living/carbon/human/user, toggle = TRUE)
	if(user && !isturf(user.loc))
		to_chat(user, span_warning("You cannot toggle your helmet while in [user.loc]!" ))
		return
	if(toggle)
		on = !on
		if(on != light_on)
			toggle_light(update_buttons = FALSE)
	if(user)
		to_chat(user, span_notice("You switch your hardsuit to [on ? "EVA mode, sacrificing speed for space protection." : "combat mode and can now run at full speed."]"))
		playsound(loc, 'sound/items/rig_deploy.ogg', 110, TRUE)
	if(on)
		clothing_flags |= visor_flags
		flags_cover |= (HEADCOVERSEYES|HEADCOVERSMOUTH)
		flags_inv |= visor_flags_inv
		flags_inv_transparent |= visor_flags_inv_transparent
		cold_protection |= HEAD
		ADD_TRAIT(src, TRAIT_RADIATION_PROTECTED_CLOTHING, UNIQUE_TRAIT_SOURCE(src))
	else
		clothing_flags &= ~visor_flags
		flags_cover &= ~(HEADCOVERSEYES|HEADCOVERSMOUTH)
		flags_inv &= ~visor_flags_inv
		flags_inv_transparent &= ~visor_flags_inv_transparent
		cold_protection &= ~HEAD
		REMOVE_TRAIT(src, TRAIT_RADIATION_PROTECTED_CLOTHING, UNIQUE_TRAIT_SOURCE(src))
	update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)
	user?.update_head(src, toggle_off = !on)
	for(var/datum/action/action as anything in actions)
		action.UpdateButtonIcon()
	update_linked_hardsuit(toggle)

/obj/item/clothing/head/helmet/space/hardsuit/syndi/proc/update_linked_hardsuit(toggle = TRUE)
	if(!linkedsuit)
		return

	if(toggle)
		linkedsuit.on = !linkedsuit.on

	if(linkedsuit.on)
		linkedsuit.slowdown = eva_slow
		linkedsuit.clothing_flags |= STOPSPRESSUREDAMAGE
		linkedsuit.cold_protection |= (UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS|TAIL)
		ADD_TRAIT(src, TRAIT_RADIATION_PROTECTED_CLOTHING, UNIQUE_TRAIT_SOURCE(src))
	else
		linkedsuit.slowdown = combat_slow
		linkedsuit.clothing_flags &= ~STOPSPRESSUREDAMAGE
		linkedsuit.cold_protection &= ~(UPPER_TORSO|LOWER_TORSO|LEGS|FEET|ARMS|HANDS|TAIL)
		REMOVE_TRAIT(src, TRAIT_RADIATION_PROTECTED_CLOTHING, UNIQUE_TRAIT_SOURCE(src))

	linkedsuit.update_appearance(UPDATE_ICON_STATE|UPDATE_NAME|UPDATE_DESC)
	linkedsuit.update_equipped_item()

/obj/item/clothing/suit/space/hardsuit/syndi
	name = "blood-red hardsuit"
	desc = "Улучшенный двухрежимный ИКС для специальных операций. В режиме перемещения. Собственность Горлексских Мародёров."
	alt_desc = " Боевой режим: улучшенный двухрежимный ИКС для специальных операций. Собственность Горлексских Мародёров."
	icon_state = "hardsuit0-syndi"
	item_state = "syndie_hardsuit"
	armor = list(MELEE = 40, BULLET = 50, LASER = 30, ENERGY = 30, BOMB = 35, BIO = 100, FIRE = 50, ACID = 90)
	item_color = "syndi"
	w_class = WEIGHT_CLASS_NORMAL
	var/on = FALSE
	actions_types = list(/datum/action/item_action/toggle_hardsuit_mode)

	allowed = list(/obj/item/gun, /obj/item/ammo_box,/obj/item/ammo_casing, /obj/item/melee/baton, /obj/item/melee/energy/sword, /obj/item/restraints/handcuffs, /obj/item/tank/internals)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi
	jetpack = /obj/item/tank/jetpack/suit

/obj/item/clothing/suit/space/hardsuit/syndi/get_ru_names()
	if(initial(name) != /obj/item/clothing/suit/space/hardsuit/syndi::name)
		return ..()
	return alist(
		NOMINATIVE = "кроваво-красный ИКС",
		GENITIVE = "кроваво-красного ИКСа",
		DATIVE = "кроваво-красному ИКСу",
		ACCUSATIVE = "кроваво-красный ИКС",
		INSTRUMENTAL = "кроваво-красным ИКСом",
		PREPOSITIONAL = "кроваво-красном ИКСе",
	)

/obj/item/clothing/suit/space/hardsuit/syndi/on/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/head/helmet/space/hardsuit/syndi/our_helmet = helmet
	our_helmet?.adjust_headgear(toggle = TRUE)

/obj/item/clothing/suit/space/hardsuit/syndi/Initialize(mapload)
	. = ..()
	var/obj/item/clothing/head/helmet/space/hardsuit/syndi/our_helmet = helmet
	our_helmet?.linkedsuit = src
	our_helmet?.adjust_headgear(toggle = FALSE)

/obj/item/clothing/suit/space/hardsuit/syndi/update_icon_state()
	icon_state = "hardsuit[on]-[item_color]"

/obj/item/clothing/suit/space/hardsuit/syndi/update_name(updates = ALL)
	. = ..()
	name = "[initial(name)][on ? "" : " (combat)"]"
	if(length(get_ru_names_cached()))
		set_ru_names_suffix(on ? "" : " (боевой режим)")

/obj/item/clothing/suit/space/hardsuit/syndi/update_desc(updates = ALL)
	. = ..()
	desc = "[initial(desc)][on ? "" : alt_desc]"

/obj/item/clothing/suit/space/hardsuit/syndi/EngageHelmet()
	. = ..()
	if(. && on && !light_on)
		helmet.toggle_light()

//Elite Syndie suit
/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite
	name = "elite syndicate hardsuit helmet"
	desc = "Элитный шлем Синдиката с усиленной бронёй и защитой от огня. В режиме перемещения. Собственность Горлексских Мародёров."
	icon_state = "hardsuit0-syndielite"
	armor = list(MELEE = 60, BULLET = 60, LASER = 50, ENERGY = 40, BOMB = 55, BIO = 100, FIRE = 100, ACID = 100)
	item_color = "syndielite"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/get_ru_names()
	return alist(
		NOMINATIVE = "шлем элитного ИКСа Синдиката",
		GENITIVE = "шлема элитного ИКСа Синдиката",
		DATIVE = "шлему элитного ИКСа Синдиката",
		ACCUSATIVE = "шлем элитного ИКСа Синдиката",
		INSTRUMENTAL = "шлемом элитного ИКСа Синдиката",
		PREPOSITIONAL = "шлеме элитного ИКСа Синдиката",
	)

/obj/item/clothing/suit/space/hardsuit/syndi/elite
	name = "elite syndicate hardsuit"
	desc = "Элитный ИКС Синдиката с усиленной бронёй и термозащитой. В режиме перемещения."
	icon_state = "hardsuit0-syndielite"
	armor = list(MELEE = 60, BULLET = 60, LASER = 50, ENERGY = 40, BOMB = 55, BIO = 100, FIRE = 100, ACID = 100)
	item_color = "syndielite"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite

/obj/item/clothing/suit/space/hardsuit/syndi/elite/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС Синдиката",
		GENITIVE = "элитного ИКСа Синдиката",
		DATIVE = "элитному ИКСу Синдиката",
		ACCUSATIVE = "элитный ИКС Синдиката",
		INSTRUMENTAL = "элитным ИКСом Синдиката",
		PREPOSITIONAL = "элитном ИКСе Синдиката",
	)

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/comms
	name = "Comms Officer elite syndicate hardsuit helmet"
	desc = "Элитный шлем Синдиката с усиленной бронёй и защитой от огня. Выполнен в стиле контрактника."
	icon_state = "hardsuit0-commsoff"
	item_color = "commsoff"

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/comms/get_ru_names()
	return alist(
		NOMINATIVE = "шлем элитного ИКСа офицера связи",
		GENITIVE = "шлема элитного ИКСа офицера связи",
		DATIVE = "шлему элитного ИКСа офицера связи",
		ACCUSATIVE = "шлем элитного ИКСа офицера связи",
		INSTRUMENTAL = "шлемом элитного ИКСа офицера связи",
		PREPOSITIONAL = "шлеме элитного ИКСа офицера связи",
	)
/obj/item/clothing/suit/space/hardsuit/syndi/elite/comms
	name = "Comms Officer elite syndicate hardsuit"
	desc = "Элитный ИКС Синдиката с усиленной бронёй и защитой от огня. Выполнен в стиле контрактника."
	icon_state = "hardsuit0-commsoff"
	item_color = "commsoff"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/comms

/obj/item/clothing/suit/space/hardsuit/syndi/elite/comms/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС офицера связи",
		GENITIVE = "элитного ИКСа офицера связи",
		DATIVE = "элитному ИКСу офицера связи",
		ACCUSATIVE = "элитный ИКС офицера связи",
		INSTRUMENTAL = "элитным ИКСом офицера связи",
		PREPOSITIONAL = "элитном ИКСе офицера связи",
	)

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/med
	name = "Elite medical syndicate hardsuit helmet"
	desc = "Элитный шлем Синдиката, изготовленный специально для медиков."
	icon_state = "hardsuit0-smedelite"
	item_state = "hardsuit0-smedelite"
	item_color = "smedelite"

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/med/get_ru_names()
	return alist(
		NOMINATIVE = "шлем элитного медицинского ИКСа Синдиката",
		GENITIVE = "шлема элитного медицинского ИКСа Синдиката",
		DATIVE = "шлему элитного медицинского ИКСа Синдиката",
		ACCUSATIVE = "шлем элитного медицинского ИКСа Синдиката",
		INSTRUMENTAL = "шлемом элитного медицинского ИКСа Синдиката",
		PREPOSITIONAL = "шлеме элитного медицинского ИКСа Синдиката",
	)

/obj/item/clothing/suit/space/hardsuit/syndi/elite/med
	name = "Elite medical syndicate hardsuit helmet"
	desc = "Элитный ИКС Синдиката, изготовленный специально для медиков."
	icon_state = "hardsuit0-smedelite"
	item_state = "hardsuit0-smedelite"
	item_color = "smedelite"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/med

/obj/item/clothing/suit/space/hardsuit/syndi/elite/med/get_ru_names()
	return alist(
		NOMINATIVE = "элитный медицинский ИКС Синдиката",
		GENITIVE = "элитного медицинского ИКСа Синдиката",
		DATIVE = "элитному медицинскому ИКСу Синдиката",
		ACCUSATIVE = "элитный медицинский ИКС Синдиката",
		INSTRUMENTAL = "элитным медицинским ИКСом Синдиката",
		PREPOSITIONAL = "элитном медицинском ИКСе Синдиката",
	)

//Strike team hardsuits
/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/sst
	icon_state = "hardsuit0-sst"
	armor = list(melee = 70, bullet = 70, laser = 50, energy = 40, bomb = 80, bio = 100, fire = 100, acid = 100) //Almost as good as DS gear, but unlike DS can switch to combat for mobility
	item_color = "sst"
	combat_slow = -0.1
	eva_slow = 0

/obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/sst/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/radiation_protected_clothing)

/obj/item/clothing/suit/space/hardsuit/syndi/elite/sst
	icon_state = "hardsuit0-sst"
	armor = list(melee = 70, bullet = 70, laser = 50, energy = 40, bomb = 80, bio = 100, fire = 100, acid = 100)
	item_color = "sst"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/elite/sst

/obj/item/clothing/suit/space/hardsuit/syndi/freedom
	name = "eagle suit"
	desc = "Улучшенный лёгкий ИКС из синтетических перьев и материалов, устойчивых к космосу. Встроена кобура."
	icon_state = "freedom"
	item_state = "freedom"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/syndi/freedom
	sprite_sheets = null

/obj/item/clothing/suit/space/hardsuit/syndi/freedom/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС орла",
		GENITIVE = "ИКСа орла",
		DATIVE = "ИКСу орла",
		ACCUSATIVE = "ИКС орла",
		INSTRUMENTAL = "ИКСом орла",
		PREPOSITIONAL = "ИКСе орла",
	)

/obj/item/clothing/suit/space/hardsuit/syndi/freedom/update_icon_state()
	return

/obj/item/clothing/head/helmet/space/hardsuit/syndi/freedom
	name = "eagle helmet"
	desc = "Улучшенный космический шлем в форме орлиной головы."
	icon_state = "griffinhat"
	item_state = "griffinhat"
	sprite_sheets = null

/obj/item/clothing/head/helmet/space/hardsuit/syndi/freedom/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа орла",
		GENITIVE = "шлема ИКСа орла",
		DATIVE = "шлему ИКСа орла",
		ACCUSATIVE = "шлем ИКСа орла",
		INSTRUMENTAL = "шлемом ИКСа орла",
		PREPOSITIONAL = "шлеме ИКСа орла",
	)

/obj/item/clothing/head/helmet/space/hardsuit/syndi/freedom/update_icon_state()
	return

//Soviet hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/soviet
	name = "Soviet hardsuit helmet"
	desc = "Шлем военного образца с красной звездой СССП."
	icon_state = "hardsuit0-soviet"
	item_state = "hardsuit0-soviet"
	item_color = "soviet"
	armor = list(MELEE = 35, BULLET = 15, LASER = 30,ENERGY = 10, BOMB = 10, BIO = 100, FIRE = 75, ACID = 75)

/obj/item/clothing/head/helmet/space/hardsuit/soviet/get_ru_names()
	return alist(
		NOMINATIVE = "шлем советского ИКСа",
		GENITIVE = "шлема советского ИКСа",
		DATIVE = "шлему советского ИКСа",
		ACCUSATIVE = "шлем советского ИКСа",
		INSTRUMENTAL = "шлемом советского ИКСа",
		PREPOSITIONAL = "шлеме советского ИКСа",
	)

/obj/item/clothing/suit/space/hardsuit/soviet
	name = "Soviet hardsuit"
	desc = "Советский боевой ИКС, рассчитанный на максимальную скорость и подвижность. На груди флаг СССП."
	icon_state = "hardsuit-soviet"
	item_state = "hardsuit-soviet"
	species_restricted = list(SPECIES_HUMAN, SPECIES_SLIMEPERSON, SPECIES_SKELETON, SPECIES_NUCLEATION, SPECIES_MACHINEPERSON, SPECIES_KIDAN, SPECIES_PLASMAMAN)  // Until the xenos textures are created
	slowdown = 0.5
	armor = list(MELEE = 35, BULLET = 15, LASER = 30, ENERGY = 10, BOMB = 10, BIO = 100, FIRE = 75, ACID = 75)
	allowed = list(/obj/item/gun,/obj/item/flashlight,/obj/item/tank/internals,/obj/item/melee/baton,/obj/item/reagent_containers/spray/pepper,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/restraints/handcuffs)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/soviet
	jetpack = /obj/item/tank/jetpack/suit

/obj/item/clothing/suit/space/hardsuit/soviet/get_ru_names()
	return alist(
		NOMINATIVE = "советский ИКС",
		GENITIVE = "советского ИКСа",
		DATIVE = "советскому ИКСу",
		ACCUSATIVE = "советский ИКС",
		INSTRUMENTAL = "советским ИКСом",
		PREPOSITIONAL = "советском ИКСе",
	)

/obj/item/clothing/head/helmet/space/hardsuit/soviet/commander
	name = "Soviet command hardsuit helmet"
	desc = "Шлем военного образца с красной командирской полосой."
	icon_state = "hardsuit0-soviet-commander"
	item_state = "hardsuit0-soviet-commander"
	item_color = "soviet-commander"

/obj/item/clothing/head/helmet/space/hardsuit/soviet/commander/get_ru_names()
	return alist(
		NOMINATIVE = "шлем командирского ИКСа СССП",
		GENITIVE = "шлема командирского ИКСа СССП",
		DATIVE = "шлему командирского ИКСа СССП",
		ACCUSATIVE = "шлем командирского ИКСа СССП",
		INSTRUMENTAL = "шлемом командирского ИКСа СССП",
		PREPOSITIONAL = "шлеме командирского ИКСа СССП",
	)

/obj/item/clothing/suit/space/hardsuit/soviet/commander
	name = "Soviet command hardsuit"
	desc = "Советский боевой ИКС командования, рассчитанный на максимальную скорость и подвижность."
	icon_state = "hardsuit-soviet-commander"
	item_state = "hardsuit-soviet-commander"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/soviet/commander

/obj/item/clothing/suit/space/hardsuit/soviet/commander/get_ru_names()
	return alist(
		NOMINATIVE = "командирский ИКС СССП",
		GENITIVE = "командирского ИКСа СССП",
		DATIVE = "командирскому ИКСу СССП",
		ACCUSATIVE = "командирский ИКС СССП",
		INSTRUMENTAL = "командирским ИКСом СССП",
		PREPOSITIONAL = "командирском ИКСе СССП",
	)

//Medical hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/medical
	name = "medical hardsuit helmet"
	desc = "Шлем для опасной среды с низким давлением. Изготовлен из облегчённых материалов для удобства, но не защищает глаза от яркого света."
	icon_state = "hardsuit0-medical"
	item_state = "medical_helm"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 5, BOMB = 10, BIO = 100, FIRE = 60, ACID = 75)
	item_color = "medical"
	flash_protect = FLASH_PROTECTION_NONE
	examine_extensions = EXAMINE_HUD_SCIENCE

/obj/item/clothing/head/helmet/space/hardsuit/medical/get_ru_names()
	return alist(
		NOMINATIVE = "шлем медицинского ИКСа",
		GENITIVE = "шлема медицинского ИКСа",
		DATIVE = "шлему медицинского ИКСа",
		ACCUSATIVE = "шлем медицинского ИКСа",
		INSTRUMENTAL = "шлемом медицинского ИКСа",
		PREPOSITIONAL = "шлеме медицинского ИКСа",
	)

/obj/item/clothing/suit/space/hardsuit/medical
	name = "medical hardsuit"
	desc = "ИКС для опасной среды с низким давлением, изготовленный из облегчённых материалов для удобства."
	icon_state = "hardsuit-medical"
	item_state = "medical_hardsuit"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 5, BOMB = 10, BIO = 100, FIRE = 60, ACID = 75)
	allowed = list(/obj/item/flashlight,/obj/item/tank/internals,/obj/item/storage/firstaid,/obj/item/healthanalyzer,/obj/item/stack/medical,/obj/item/rad_laser)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/medical
	slowdown = 0.5

/obj/item/clothing/suit/space/hardsuit/medical/get_ru_names()
	return alist(
		NOMINATIVE = "медицинский ИКС",
		GENITIVE = "медицинского ИКСа",
		DATIVE = "медицинскому ИКСу",
		ACCUSATIVE = "медицинский ИКС",
		INSTRUMENTAL = "медицинским ИКСом",
		PREPOSITIONAL = "медицинском ИКСе",
	)

//Security
/obj/item/clothing/head/helmet/space/hardsuit/security
	name = "security hardsuit helmet"
	desc = "Шлем для опасной среды с низким давлением. Имеет дополнительный слой брони."
	icon_state = "hardsuit0-sec"
	item_state = "sec_helm"
	armor = list(MELEE = 45, BULLET = 25, LASER = 30,ENERGY = 20, BOMB = 10, BIO = 100, FIRE = 75, ACID = 75)
	item_color = "sec"

/obj/item/clothing/head/helmet/space/hardsuit/security/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа СБ",
		GENITIVE = "шлема ИКСа СБ",
		DATIVE = "шлему ИКСа СБ",
		ACCUSATIVE = "шлем ИКСа СБ",
		INSTRUMENTAL = "шлемом ИКСа СБ",
		PREPOSITIONAL = "шлеме ИКСа СБ",
	)

/obj/item/clothing/head/helmet/space/hardsuit/security/warden
	name = "warden's hardsuit helmet"
	icon_state = "hardsuit0-warden"
	armor = list(MELEE = 50, BULLET = 30, LASER = 30,ENERGY = 20, BOMB = 15, BIO = 100, FIRE = 80, ACID = 85)
	item_color = "warden"

/obj/item/clothing/head/helmet/space/hardsuit/security/warden/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа смотрителя",
		GENITIVE = "шлема ИКСа смотрителя",
		DATIVE = "шлему ИКСа смотрителя",
		ACCUSATIVE = "шлем ИКСа смотрителя",
		INSTRUMENTAL = "шлемом ИКСа смотрителя",
		PREPOSITIONAL = "шлеме ИКСа смотрителя",
	)

/obj/item/clothing/suit/space/hardsuit/security/warden
	name = "warden's hardsuit"
	icon_state = "hardsuit-warden"
	armor = list(MELEE = 50, BULLET = 30, LASER = 30,ENERGY = 20, BOMB = 15, BIO = 100, FIRE = 80, ACID = 85)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/warden

/obj/item/clothing/suit/space/hardsuit/security/warden/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС смотрителя",
		GENITIVE = "ИКСа смотрителя",
		DATIVE = "ИКСу смотрителя",
		ACCUSATIVE = "ИКС смотрителя",
		INSTRUMENTAL = "ИКСом смотрителя",
		PREPOSITIONAL = "ИКСе смотрителя",
	)

/obj/item/clothing/suit/space/hardsuit/security
	name = "security hardsuit"
	desc = "ИКС для опасной среды с низким давлением. Имеет дополнительный слой брони."
	icon_state = "hardsuit-sec"
	item_state = "sec_hardsuit"
	armor = list(MELEE = 45, BULLET = 25, LASER = 30, ENERGY = 20, BOMB = 10, BIO = 100, FIRE = 75, ACID = 75)
	allowed = list(/obj/item/gun,/obj/item/flashlight,/obj/item/tank/internals,/obj/item/melee/baton,/obj/item/reagent_containers/spray/pepper,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/restraints/handcuffs)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security

/obj/item/clothing/suit/space/hardsuit/security/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС СБ",
		GENITIVE = "ИКСа СБ",
		DATIVE = "ИКСу СБ",
		ACCUSATIVE = "ИКС СБ",
		INSTRUMENTAL = "ИКСом СБ",
		PREPOSITIONAL = "ИКСе СБ",
	)

/obj/item/clothing/head/helmet/space/hardsuit/security/hos
	name = "head of security's hardsuit helmet"
	desc = "Массивный шлем для опасной среды с низким давлением. Имеет дополнительный слой брони."
	icon_state = "hardsuit0-hos"
	armor = list(MELEE = 55, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 25, BIO = 100, FIRE = 95, ACID = 95)
	item_color = "hos"

/obj/item/clothing/head/helmet/space/hardsuit/security/hos/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа главы службы безопасности",
		GENITIVE = "шлема ИКСа главы службы безопасности",
		DATIVE = "шлему ИКСа главы службы безопасности",
		ACCUSATIVE = "шлем ИКСа главы службы безопасности",
		INSTRUMENTAL = "шлемом ИКСа главы службы безопасности",
		PREPOSITIONAL = "шлеме ИКСа главы службы безопасности",
	)

/obj/item/clothing/suit/space/hardsuit/security/hos
	name = "head of security's hardsuit"
	desc = "Массивный ИКС для опасной среды с низким давлением. Имеет дополнительный слой брони."
	icon_state = "hardsuit-hos"
	armor = list(MELEE = 55, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 25, BIO = 100, FIRE = 95, ACID = 95)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/hos
	jetpack = /obj/item/tank/jetpack/suit

/obj/item/clothing/suit/space/hardsuit/security/hos/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС главы службы безопасности",
		GENITIVE = "ИКСа главы службы безопасности",
		DATIVE = "ИКСу главы службы безопасности",
		ACCUSATIVE = "ИКС главы службы безопасности",
		INSTRUMENTAL = "ИКСом главы службы безопасности",
		PREPOSITIONAL = "ИКСе главы службы безопасности",
	)

/obj/item/clothing/head/helmet/space/hardsuit/security/brigmed
	name = "brig physician's hardsuit helmet"
	desc = "Улучшенный медицинский шлем с дополнительным слоем брони."
	icon_state = "hardsuit0-brigmed"
	armor = list(MELEE = 30, BULLET = 10, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 60, ACID = 75)
	item_color = "brigmed"
	flash_protect = FLASH_PROTECTION_NONE
	examine_extensions = EXAMINE_HUD_SCIENCE

/obj/item/clothing/head/helmet/space/hardsuit/security/brigmed/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа бриг-медика",
		GENITIVE = "шлема ИКСа бриг-медика",
		DATIVE = "шлему ИКСа бриг-медика",
		ACCUSATIVE = "шлем ИКСа бриг-медика",
		INSTRUMENTAL = "шлемом ИКСа бриг-медика",
		PREPOSITIONAL = "шлеме ИКСа бриг-медика",
	)

/obj/item/clothing/suit/space/hardsuit/security/brigmed
	name = "brig physician's hardsuit"
	desc = "Улучшенный медицинский ИКС с дополнительным слоем брони."
	icon_state = "hardsuit-brigmed"
	item_state = "hardsuit-brigmed"
	armor = list(MELEE = 30, BULLET = 10, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 100, FIRE = 60, ACID = 75)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/security/brigmed
	slowdown = 0.5

/obj/item/clothing/suit/space/hardsuit/security/brigmed/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС бриг-медика",
		GENITIVE = "ИКСа бриг-медика",
		DATIVE = "ИКСу бриг-медика",
		ACCUSATIVE = "ИКС бриг-медика",
		INSTRUMENTAL = "ИКСом бриг-медика",
		PREPOSITIONAL = "ИКСе бриг-медика",
	)

//Blueshield hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/blueshield
	name = "blueshield's hardsuit helmet"
	desc = "Массивный бронированный шлем офицера \"Синий Щит\" с синими вставками и эмблемой. Защищает от космического вакуума и огня."
	icon_state = "hardsuit0-blueshield"
	item_state = "hardsuit0-blueshield"
	armor = list(MELEE = 50, BULLET = 30, LASER = 30, ENERGY = 25, BOMB = 25, BIO = 100, FIRE = 85, ACID = 85)
	item_color = "blueshield"

/obj/item/clothing/head/helmet/space/hardsuit/blueshield/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа офицера \"Синий Щит\"",
		GENITIVE = "шлема ИКСа офицера \"Синий Щит\"",
		DATIVE = "шлему ИКСа офицера \"Синий Щит\"",
		ACCUSATIVE = "шлем ИКСа офицера \"Синий Щит\"",
		INSTRUMENTAL = "шлемом ИКСа офицера \"Синий Щит\"",
		PREPOSITIONAL = "шлеме ИКСа офицера \"Синий Щит\"",
	)

/obj/item/clothing/suit/space/hardsuit/blueshield
	name = "blueshield's hardsuit"
	desc = "Массивный бронированный ИКС офицера \"Синий Щит\" с синими вставками и эмблемой. Защищает от космического вакуума и огня."
	icon_state = "hardsuit-blueshield"
	item_state = "hardsuit-blueshield"
	armor = list(MELEE = 50, BULLET = 30, LASER = 30, ENERGY = 25, BOMB = 25, BIO = 100, FIRE = 85, ACID = 85)
	item_color = "blueshield"
	allowed = list(/obj/item/gun,/obj/item/flashlight,/obj/item/tank/internals,/obj/item/melee/baton,/obj/item/reagent_containers/spray/pepper,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/restraints/handcuffs)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/blueshield
	jetpack = /obj/item/tank/jetpack/suit

/obj/item/clothing/suit/space/hardsuit/blueshield/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС офицера \"Синий Щит\"",
		GENITIVE = "ИКСа офицера \"Синий Щит\"",
		DATIVE = "ИКСу офицера \"Синий Щит\"",
		ACCUSATIVE = "ИКС офицера \"Синий Щит\"",
		INSTRUMENTAL = "ИКСом офицера \"Синий Щит\"",
		PREPOSITIONAL = "ИКСе офицера \"Синий Щит\"",
	)

//Research Director hardsuit
/obj/item/clothing/head/helmet/space/hardsuit/rd
	name = "Research Director Hardsuit Helmet"
	desc = "Прототип шлема для исследований в опасной среде с низким давлением. На визоре вспыхивают научные данные."
	icon_state = "hardsuit0-rd"
	item_state = "rd"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 5, BOMB = 100, BIO = 100, FIRE = 60, ACID = 80)
	item_color = "rd"
	examine_extensions = EXAMINE_HUD_SCIENCE
	var/explosion_detection_dist = 40

/obj/item/clothing/head/helmet/space/hardsuit/rd/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа директора исследований",
		GENITIVE = "шлема ИКСа директора исследований",
		DATIVE = "шлему ИКСа директора исследований",
		ACCUSATIVE = "шлем ИКСа директора исследований",
		INSTRUMENTAL = "шлемом ИКСа директора исследований",
		PREPOSITIONAL = "шлеме ИКСа директора исследований",
	)

/obj/item/clothing/head/helmet/space/hardsuit/rd/equipped(mob/living/carbon/human/user, slot, initial = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_HEAD)
		GLOB.doppler_arrays += src //Needed to sense the kabooms

/obj/item/clothing/head/helmet/space/hardsuit/rd/dropped(mob/living/carbon/human/user, slot, silent = FALSE)
	. = ..()
	if(slot == ITEM_SLOT_HEAD)
		GLOB.doppler_arrays -= src

/obj/item/clothing/head/helmet/space/hardsuit/rd/proc/sense_explosion(x0, y0, z0, devastation_range, heavy_impact_range,
		light_impact_range, took, orig_dev_range, orig_heavy_range, orig_light_range)
	var/turf/T = get_turf(src)
	var/dx = abs(x0 - T.x)
	var/dy = abs(y0 - T.y)
	var/distance = 40
	if(T.z != z0)
		return
	if(dx > dy)
		distance = dx
	else
		distance = dy
	if(distance > explosion_detection_dist)
		return
	display_visor_message("Зафиксирован взрыв! Радиус эпицентра: [devastation_range], Внешний радиус: [heavy_impact_range], Радиус ударной волны: [light_impact_range].")

/obj/item/clothing/suit/space/hardsuit/rd
	name = "Research Director Hardsuit"
	desc = "Прототип ИКСа для опасной среды с низким давлением. Усилен защитными пластинами для работы со взрывчатыми и опасными исследовательскими материалами."
	icon_state = "hardsuit-rd"
	item_state = "hardsuit-rd"
	armor = list(MELEE = 30, BULLET = 5, LASER = 10, ENERGY = 5, BOMB = 100, BIO = 100, FIRE = 60, ACID = 80)
	max_heat_protection_temperature = FIRE_SUIT_MAX_TEMP_PROTECT //Same as an emergency firesuit. Not ideal for extended exposure.
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/gun/energy/wormhole_projector,
	/obj/item/hand_tele, /obj/item/aicard)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/rd
	jetpack = /obj/item/tank/jetpack/suit

/obj/item/clothing/suit/space/hardsuit/rd/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС директора исследований",
		GENITIVE = "ИКСа директора исследований",
		DATIVE = "ИКСу директора исследований",
		ACCUSATIVE = "ИКС директора исследований",
		INSTRUMENTAL = "ИКСом директора исследований",
		PREPOSITIONAL = "ИКСе директора исследований",
	)

//Singuloth armor
/obj/item/clothing/head/helmet/space/hardsuit/singuloth
	name = "singuloth knight's helmet"
	desc = "Адамантиевый шлем главы ордена рыцарей Сингулота, сияющий священным светом."
	icon_state = "hardsuit0-singuloth"
	item_state = "singuloth_helm"
	armor = list(melee = 45, bullet = 25, laser = 30, energy = 10, bomb = 25, bio = 100, fire = 95, acid = 95)
	item_color = "singuloth"
	sprite_sheets = null

/obj/item/clothing/head/helmet/space/hardsuit/singuloth/get_ru_names()
	return alist(
		NOMINATIVE = "шлем рыцаря Сингулота",
		GENITIVE = "шлема рыцаря Сингулота",
		DATIVE = "шлему рыцаря Сингулота",
		ACCUSATIVE = "шлем рыцаря Сингулота",
		INSTRUMENTAL = "шлемом рыцаря Сингулота",
		PREPOSITIONAL = "шлеме рыцаря Сингулота",
	)

/obj/item/clothing/suit/space/hardsuit/singuloth
	name = "singuloth knight's armor"
	desc = "Церемониальный доспех главы ордена рыцарей Сингулота из чистого кованого адамантия."
	icon_state = "hardsuit-singuloth"
	item_state = "singuloth_hardsuit"
	armor = list(melee = 45, bullet = 25, laser = 30, energy = 10, bomb = 25, bio = 100, fire = 95, acid = 95)
	clothing_flags = STOPSPRESSUREDAMAGE
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/singuloth
	sprite_sheets = null

/obj/item/clothing/suit/space/hardsuit/singuloth/get_ru_names()
	return alist(
		NOMINATIVE = "доспех рыцаря Сингулота",
		GENITIVE = "доспеха рыцаря Сингулота",
		DATIVE = "доспеху рыцаря Сингулота",
		ACCUSATIVE = "доспех рыцаря Сингулота",
		INSTRUMENTAL = "доспехом рыцаря Сингулота",
		PREPOSITIONAL = "доспехе рыцаря Сингулота",
	)

/obj/item/clothing/suit/space/hardsuit/singuloth/deathmatch
	slowdown = 0

//Battlemage Hardsuit — code\modules\clothing\suits\wiz_robe.dm
//Deathsquad Hardsuit — code\modules\clothing\spacesuits\ert.dm
//Prototype RIG Hardsuit — code\modules\awaymissions\mission_code\ruins\oldstation.dm
//Contractor Hardsuit - code\modules\antagonists\traitor\contractor\items\contractor_hardsuit.dm
