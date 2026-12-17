/obj/item/storage/lockbox
	name = "lockbox"
	desc = "A locked box."
	gender = MALE
	icon = 'icons/obj/storage/boxes.dmi'
	icon_state = "lockbox+l"
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	item_state = "lockbox"
	w_class = WEIGHT_CLASS_BULKY
	max_w_class = WEIGHT_CLASS_NORMAL
	storage_slots = 4
	req_access = list(ACCESS_ARMORY)
	var/locked = TRUE
	var/broken = FALSE
	var/icon_locked = "lockbox+l"
	var/icon_closed = "lockbox"
	var/icon_broken = "lockbox+b"

/obj/item/storage/lockbox/get_ru_names()
	return alist(
		NOMINATIVE = "защищённый кейс",
		GENITIVE = "защищённого кейса",
		DATIVE = "защищённому кейсу",
		ACCUSATIVE = "защищённый кейс",
		INSTRUMENTAL = "защищённым кейсом",
		PREPOSITIONAL = "защищённом кейсе",
	)

/obj/item/storage/lockbox/Initialize(mapload)
	. = ..()
	sync_storage_lock()

/obj/item/storage/lockbox/update_icon_state()
	if(broken)
		icon_state = icon_broken
		return
	icon_state = locked ? icon_locked : icon_closed

/// The storage datum enforces the lock, so it has to follow the locked variable
/obj/item/storage/lockbox/proc/sync_storage_lock()
	atom_storage?.set_locked(locked ? STORAGE_FULLY_LOCKED : STORAGE_NOT_LOCKED)

/obj/item/storage/lockbox/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)	// to allow storing special items
		if(locked)
			add_fingerprint(user)
			to_chat(user, span_warning("Заперто!"))
			return ATTACK_CHAIN_PROCEED
		return ..()

	if(I.GetID())
		add_fingerprint(user)
		if(broken)
			to_chat(user, span_warning("Похоже, [GEND_HE_SHE(src)] сломан[GEND_A_O_Y(src)]."))
			return ATTACK_CHAIN_PROCEED
		if(!check_access(I))
			to_chat(user, span_warning("Доступ запрещён."))
			return ATTACK_CHAIN_PROCEED

		locked = !locked
		sync_storage_lock()
		update_icon()
		if(locked)
			to_chat(user, span_warning("Вы запираете [declent_ru(ACCUSATIVE)]!"))
			if(user.s_active == src)
				user.s_active.close(user)
		else
			to_chat(user, span_warning("Вы отпираете [declent_ru(ACCUSATIVE)]!"))
			origin_tech = null //wipe out any origin tech if it's unlocked in any way so you can't double-dip tech levels at R&D.
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if((istype(I, /obj/item/card/emag) || (istype(I, /obj/item/melee/energy/blade)) && !broken))
		add_fingerprint(user)
		emag_act(user)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	if(locked)
		add_fingerprint(user)
		to_chat(user, span_warning("Заперто!"))
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/item/storage/lockbox/dump_storage(mob/user, obj/item/storage/target)
	if(locked)
		user?.balloon_alert(user, "заперто")
		return
	return ..()

/obj/item/storage/lockbox/show_to(mob/user)
	if(locked)
		to_chat(user, span_warning("Заперто!"))
	else
		..()
	return

/obj/item/storage/lockbox/can_be_inserted(obj/item/W, stop_messages = 0)
	if(!locked)
		return ..()
	if(!stop_messages)
		to_chat(usr, span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] заперт[GEND_A_O_Y(src)]!"))
	return FALSE

/obj/item/storage/lockbox/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(broken)
		return FALSE
	broken = TRUE
	locked = FALSE
	sync_storage_lock()
	desc = "Похоже, [GEND_HE_SHE(src)] сломан[GEND_A_O_Y(src)]."
	update_icon()
	origin_tech = null //wipe out any origin tech if it's unlocked in any way so you can't double-dip tech levels at R&D.
	if(user)
		to_chat(user, span_notice("Вы отпираете [declent_ru(ACCUSATIVE)]."))
	return TRUE

/obj/item/storage/lockbox/hear_talk(mob/living/M, list/message_pieces)
	if(locked)
		return

	..()

/obj/item/storage/lockbox/hear_message(mob/living/M, msg)
	return

/obj/item/storage/lockbox/mindshield
	name = "Lockbox (Mindshield Implants)"
	req_access = list(ACCESS_SECURITY)

/obj/item/storage/lockbox/mindshield/get_ru_names()
	return alist(
		NOMINATIVE = "кейс с имплантами защиты разума",
		GENITIVE = "кейса с имплантами защиты разума",
		DATIVE = "кейсу с имплантами защиты разума",
		ACCUSATIVE = "кейс с имплантами защиты разума",
		INSTRUMENTAL = "кейсом с имплантами защиты разума",
		PREPOSITIONAL = "кейсе с имплантами защиты разума",
	)

/obj/item/storage/lockbox/mindshield/populate_contents()
	new /obj/item/implantcase/mindshield(src)
	new /obj/item/implantcase/mindshield(src)
	new /obj/item/implantcase/mindshield(src)
	new /obj/item/implanter/mindshield(src)

/obj/item/storage/lockbox/mindshield/ert
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/lockbox/sibyl_system_mod
	name = "lockbox (Sibyl System Mods)"
	desc = "Contains proprietary Sibyl System mods for energy guns."
	max_w_class = WEIGHT_CLASS_TINY
	storage_slots = 10
	req_access = list(ACCESS_SECURITY)

/obj/item/storage/lockbox/sibyl_system_mod/get_ru_names()
	return alist(
		NOMINATIVE = "кейс с модулями Sibyl System",
		GENITIVE = "кейса с модулями Sibyl System",
		DATIVE = "кейсу с модулями Sibyl System",
		ACCUSATIVE = "кейс с модулями Sibyl System",
		INSTRUMENTAL = "кейсом с модулями Sibyl System",
		PREPOSITIONAL = "кейсе с модулями Sibyl System",
	)

/obj/item/storage/lockbox/sibyl_system_mod/populate_contents()
	for(var/i in 1 to 10)
		new /obj/item/gun_module/sibyl(src)

/obj/item/storage/lockbox/clusterbang
	name = "lockbox (clusterbang)"
	desc = "You have a bad feeling about opening this."
	req_access = list(ACCESS_SECURITY)

/obj/item/storage/lockbox/clusterbang/get_ru_names()
	return alist(
		NOMINATIVE = "кейс с кластерной гранатой",
		GENITIVE = "кейса с кластерной гранатой",
		DATIVE = "кейсу с кластерной гранатой",
		ACCUSATIVE = "кейс с кластерной гранатой",
		INSTRUMENTAL = "кейсом с кластерной гранатой",
		PREPOSITIONAL = "кейсе с кластерной гранатой",
	)

/obj/item/storage/lockbox/clusterbang/populate_contents()
	new /obj/item/grenade/clusterbuster(src)

/obj/item/storage/lockbox/suppression
	name = "Lockbox (Suppression Implants)"
	desc = "Содержит био-чипы \"Подавление\" для ограничения навыков боевых искусств."
	req_access = list(ACCESS_SECURITY)

/obj/item/storage/lockbox/suppression/get_ru_names()
	return alist(
		NOMINATIVE = "кейс с имплантами подавления",
		GENITIVE = "кейса с имплантами подавления",
		DATIVE = "кейсу с имплантами подавления",
		ACCUSATIVE = "кейс с имплантами подавления",
		INSTRUMENTAL = "кейсом с имплантами подавления",
		PREPOSITIONAL = "кейсе с имплантами подавления",
	)

/obj/item/storage/lockbox/suppression/populate_contents()
	new /obj/item/implantcase/suppression(src)
	new /obj/item/implanter/suppression(src)

/obj/item/storage/lockbox/suppression/cargo

/obj/item/storage/lockbox/suppression/cargo/populate_contents()
	for(var/i in 1 to 3)
		new /obj/item/implantcase/suppression(src)
	new /obj/item/implanter/suppression(src)

/obj/item/storage/lockbox/medal
	name = "medal box"
	desc = "A locked box used to store medals of honor."
	gender = FEMALE
	icon_state = "medalbox+l"
	item_state = "medalbox"
	w_class = WEIGHT_CLASS_NORMAL
	max_w_class = WEIGHT_CLASS_SMALL
	max_combined_w_class = 20
	storage_slots = 12
	req_access = list(ACCESS_CAPTAIN)
	icon_locked = "medalbox+l"
	icon_closed = "medalbox"
	icon_broken = "medalbox+b"

/obj/item/storage/lockbox/medal/get_ru_names()
	return alist(
		NOMINATIVE = "коробка для медалей",
		GENITIVE = "коробки для медалей",
		DATIVE = "коробке для медалей",
		ACCUSATIVE = "коробку для медалей",
		INSTRUMENTAL = "коробкой для медалей",
		PREPOSITIONAL = "коробке для медалей",
	)

/obj/item/storage/lockbox/medal/populate_contents()
	new /obj/item/clothing/accessory/medal/gold/captain(src)
	new /obj/item/clothing/accessory/medal/silver/leadership(src)
	new /obj/item/clothing/accessory/medal/silver/valor(src)
	new /obj/item/clothing/accessory/medal/heart(src)

/obj/item/storage/lockbox/t4
	name = "lockbox (T4)"
	desc = "Contains three T4 breaching charges."
	req_access = list(ACCESS_CENT_SPECOPS)
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/lockbox/t4/get_ru_names()
	return alist(
		NOMINATIVE = "кейс с зарядами T4",
		GENITIVE = "кейса с зарядами T4",
		DATIVE = "кейсу с зарядами T4",
		ACCUSATIVE = "кейс с зарядами T4",
		INSTRUMENTAL = "кейсом с зарядами T4",
		PREPOSITIONAL = "кейсе с зарядами T4",
	)

/obj/item/storage/lockbox/t4/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/grenade/plastic/x4/thermite(src)

/obj/item/storage/lockbox/research

/obj/item/storage/lockbox/research/deconstruct(disassembled = TRUE) // Get wrecked, Science nerds
	qdel(src)

/obj/item/storage/lockbox/research/large
	name = "Large lockbox"
	desc = "A large lockbox"
	max_w_class = WEIGHT_CLASS_BULKY
	max_combined_w_class = 4 //The sum of the w_classes of all the items in this storage item.
	storage_slots = 1

/obj/item/storage/lockbox/research/large/get_ru_names()
	return alist(
		NOMINATIVE = "большой защищённый кейс",
		GENITIVE = "большого защищённого кейса",
		DATIVE = "большому защищённому кейсу",
		ACCUSATIVE = "большой защищённый кейс",
		INSTRUMENTAL = "большим защищённым кейсом",
		PREPOSITIONAL = "большом защищённом кейсе",
	)

/obj/item/storage/lockbox/research/modsuit
	name = "Plating lockbox"
	desc = "Большой защитный кейс. Электронный замок выглядит довольно уязвимым."

/obj/item/storage/lockbox/research/modsuit/get_ru_names()
	return alist(
		NOMINATIVE = "кейс с бронёй МОД-костюма",
		GENITIVE = "кейса с бронёй МОД-костюма",
		DATIVE = "кейсу с бронёй МОД-костюма",
		ACCUSATIVE = "кейс с бронёй МОД-костюма",
		INSTRUMENTAL = "кейсом с бронёй МОД-костюма",
		PREPOSITIONAL = "кейсе с бронёй МОД-костюма",
	)

/obj/item/storage/lockbox/research/modsuit/emp_act(severity) //I want emp to get around it, it's not a gun, I just want people not to always make sec / med modsuits.
	. = ..()
	if(!broken || !prob(50 / severity))
		return

	locked = FALSE
	sync_storage_lock()
	broken = TRUE
	update_icon(UPDATE_ICON_STATE)
	origin_tech = null //wipe out any origin tech if it's unlocked in any way so you can't double-dip tech levels at R&D.

/obj/item/storage/lockbox/research/mantis
	name = "lockbox(hidden blade implant)"
	req_access = list(ACCESS_ARMORY)

/obj/item/storage/lockbox/research/mantis/get_ru_names()
	return alist(
		NOMINATIVE = "кейс со скрытым клинком",
		GENITIVE = "кейса со скрытым клинком",
		DATIVE = "кейсу со скрытым клинком",
		ACCUSATIVE = "кейс со скрытым клинком",
		INSTRUMENTAL = "кейсом со скрытым клинком",
		PREPOSITIONAL = "кейсе со скрытым клинком",
	)

/obj/item/storage/lockbox/research/mantis/populate_contents()
	new /obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/shellguard(src)
	new /obj/item/organ/internal/cyberimp/arm/toolset/mantisblade/shellguard/l(src)

/obj/item/storage/lockbox/medal/hardmode_box
	name = "HRD-MDE program medal box"
	desc = "A locked box used to store medals of pride. Use a fauna research disk on the box to transmit the data and print a medal."
	req_access = list(ACCESS_MINING) //No grubby assistant hands on my hard earned medals
	can_hold = list(/obj/item/clothing/accessory, /obj/item/coin) //Whoops almost gave miners boxes that could store 12 legion cores. Scoped to accessory if they want to store neclaces or hope or something in there. Or a coin collection.
	var/list/completed_fauna = list()
	var/number_of_megafauna = 7 //Increase this if new megafauna are added.

/obj/item/storage/lockbox/medal/hardmode_box/get_ru_names()
	return alist(
		NOMINATIVE = "коробка для медалей программы HRD-MDE",
		GENITIVE = "коробки для медалей программы HRD-MDE",
		DATIVE = "коробке для медалей программы HRD-MDE",
		ACCUSATIVE = "коробку для медалей программы HRD-MDE",
		INSTRUMENTAL = "коробкой для медалей программы HRD-MDE",
		PREPOSITIONAL = "коробке для медалей программы HRD-MDE",
	)

/obj/item/storage/lockbox/medal/hardmode_box/Initialize(mapload)
	. = ..()
	number_of_megafauna = length(subtypesof(/obj/item/disk/fauna_research))

/obj/item/storage/lockbox/medal/hardmode_box/populate_contents()
	return

/obj/item/storage/lockbox/medal/hardmode_box/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/disk/fauna_research))
		var/obj/item/disk/fauna_research/disky = I
		if(!user.drop_transfer_item_to_loc(disky, src))
			return ..()
		add_fingerprint(user)
		var/atom/drop_loc = drop_location()
		var/obj/item/pride = new disky.output(drop_loc)
		to_chat(user, span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] принимает [disky.declent_ru(ACCUSATIVE)] и печатает [pride.declent_ru(ACCUSATIVE)]."))
		qdel(disky)
		if(!is_type_in_list(pride, completed_fauna))
			completed_fauna += pride.type
			if(length(completed_fauna) == number_of_megafauna)
				to_chat(user, span_notice("[DECLENT_RU_CAP(src, NOMINATIVE)] печатает очень красивую медаль."))
				var/obj/item/clothing/accessory/medal/gold/heroism/hardmode_full/accomplishment = new(drop_loc)
				user.put_in_hands(accomplishment, ignore_anim = FALSE)
		user.put_in_hands(pride, ignore_anim = FALSE)
		return ATTACK_CHAIN_BLOCKED_ALL
	return ..()

