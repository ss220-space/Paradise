#define ALLOWED_TOOL_BELT_ITEMS list( \
	/obj/item/screwdriver, \
	/obj/item/wirecutters, \
	/obj/item/wrench, \
	/obj/item/weldingtool, \
	/obj/item/crowbar, \
	/obj/item/multitool, \
	/obj/item/stack/cable_coil, \
	/obj/item/clothing/gloves, \
	/obj/item/t_scanner, \
	/obj/item/extinguisher/mini, \
	/obj/item/holosign_creator, \
	/obj/item/analyzer, \
	/obj/item/robotanalyzer, \
	/obj/item/rcd, \
	/obj/item/rpd, \
	/obj/item/flashlight, \
	/obj/item/radio, \
)

/obj/item/storage/belt
	name = "not actually a toolbelt"
	desc = "Базовый тип пояса для переноски предметов."
	gender = MALE
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "utilitybelt"
	item_state = "utility"
	lefthand_file = 'icons/mob/inhands/equipment/belt_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/belt_righthand.dmi'
	slot_flags = ITEM_SLOT_BELT
	attack_verb = list("хлестнул", "стегнул", "проучил")
	max_integrity = 300
	pickup_sound = 'sound/items/handling/pickup/toolbelt_pickup.ogg'
	equip_sound = 'sound/items/handling/equip/toolbelt_equip.ogg'
	drop_sound = 'sound/items/handling/drop/toolbelt_drop.ogg'
	custom_price = PAYCHECK_COMMAND // belts are useful => they're expensive
	abstract_type = /obj/item/storage/belt
	dynamic_storage_size = TRUE

	/// Do we have overlays for items held inside the belt?
	var/use_item_overlays = FALSE

/obj/item/storage/belt/get_ru_names()
	if(initial(name) != /obj/item/storage/belt::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс",
		GENITIVE = "пояса",
		DATIVE = "поясу",
		ACCUSATIVE = "пояс",
		INSTRUMENTAL = "поясом",
		PREPOSITIONAL = "поясе",
	)

/obj/item/storage/belt/Initialize(mapload)
	. = ..()
	if(dynamic_storage_size)
		AddComponent(/datum/component/differentiate_storage_size, storage_with_item_size)

/obj/item/storage/belt/proc/check_menu(mob/living/user)
	if(!istype(user))
		return FALSE
	if(user.incapacitated || !user.Adjacent(src))
		return FALSE
	return TRUE

/obj/item/storage/belt/proc/collect_radial_menu_choices()
	var/list/choices = list()
	for(var/i = length(contents); i >= 1; i--) // Reverse order
		var/obj/item = contents[i]
		choices["[item.declent_ru(NOMINATIVE)]"] = image(icon = item.icon, icon_state = item.icon_state)
	return choices

/obj/item/storage/belt/proc/try_fast_equip_item_from_belt(obj/item/item)
	if(item == null)
		return
	if(!usr.put_in_any_hand_if_possible(item))
		return
	balloon_alert(usr, "снято с пояса")

/obj/item/storage/belt/proc/try_fast_unequip_item_to_belt(obj/item/item)
	if(item == null)
		return
	if(!can_be_inserted(item)) // Detail stop message in check proc
		balloon_alert(usr, "не помещается!")
		return
	if(handle_item_insertion(item))
		balloon_alert(usr, "повешено на пояс")

/obj/item/storage/belt/proc/find_content_by_name(choice)
	for(var/obj/item in contents)
		if(item.declent_ru(NOMINATIVE) == choice)
			return item
	return null

/obj/item/storage/belt/proc/select_item_by_radial_menu(mob/user, list/choices)
	var/choice = show_radial_menu(user, src, choices, custom_check = CALLBACK(src, PROC_REF(check_menu), user))
	if(!check_menu(user))
		return null
	return find_content_by_name(choice)

/obj/item/storage/belt/proc/radial_menu(mob/user)
	if(!check_menu(user))
		return
	var/list/choices = collect_radial_menu_choices()
	if(length(choices) == 0)
		balloon_alert(user, "пояс пуст!")
		return
	if(length(choices) == 1) // Auto extract for single item without radial menu
		var/obj/item/selected = contents[1]
		try_fast_equip_item_from_belt(selected)
		return
	var/obj/item/selected = select_item_by_radial_menu(user, choices)
	try_fast_equip_item_from_belt(selected)

/obj/item/storage/belt/attack_self(mob/user = usr)
	var/obj/item/hand_item = user.get_active_hand()
	if(hand_item)
		try_fast_unequip_item_to_belt(hand_item)
		return
	radial_menu(user)

/obj/item/storage/belt/item_action_slot_check(slot, mob/user, datum/action/action)
	if(slot & ITEM_SLOT_BELT)
		return TRUE

/obj/item/storage/belt/update_overlays()
	. = ..()
	if(!use_item_overlays)
		return
	for(var/obj/item/item in contents)
		var/mutable_appearance/icon = item.get_belt_overlay()
		if(!icon)
			continue
		. += icon

/obj/item/storage/belt/proc/can_use()
	return is_equipped()

/obj/item/storage/belt/deserialize(list/data)
	..()
	update_icon()

/obj/item/storage/belt/utility
	name = "tool-belt" // Utility belt is nicer, but it bamboozles the text parsing.
	desc = "Вмещает различные инструменты."
	use_item_overlays = TRUE
	max_combined_w_class = 18
	max_w_class = WEIGHT_CLASS_NORMAL
	can_hold = ALLOWED_TOOL_BELT_ITEMS
	w_class_override = ALLOWED_TOOL_BELT_ITEMS

/obj/item/storage/belt/utility/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/utility::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс для инструментов",
		GENITIVE = "пояса для инструментов",
		DATIVE = "поясу для инструментов",
		ACCUSATIVE = "пояс для инструментов",
		INSTRUMENTAL = "поясом для инструментов",
		PREPOSITIONAL = "поясе для инструментов",
	)

/obj/item/storage/belt/utility/full/populate_contents()
	new /obj/item/screwdriver(src)
	new /obj/item/wrench(src)
	new /obj/item/weldingtool(src)
	new /obj/item/crowbar(src)
	new /obj/item/wirecutters(src)
	new /obj/item/stack/cable_coil/random(src, 30)
	update_icon()

/obj/item/storage/belt/utility/full/multitool/populate_contents()
	..()
	new /obj/item/multitool(src)
	update_icon()

/obj/item/storage/belt/utility/atmostech/populate_contents()
	new /obj/item/screwdriver(src)
	new /obj/item/wrench(src)
	new /obj/item/weldingtool(src)
	new /obj/item/crowbar(src)
	new /obj/item/wirecutters(src)
	new /obj/item/t_scanner(src)
	new /obj/item/extinguisher/mini(src)
	update_icon()

/obj/item/storage/belt/utility/chief
	name = "advanced toolbelt"
	desc = "Вмещает инструменты и выглядит стильно."
	icon_state = "utilitybelt_ce"
	item_state = "utility_ce"
	storage_slots = 8
	max_combined_w_class = 20 // set of tools + RCD/RPD
	dynamic_storage_size = FALSE

/obj/item/storage/belt/utility/chief/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/utility/chief::name)
		return ..()
	return alist(
		NOMINATIVE = "продвинутый пояс для инструментов",
		GENITIVE = "продвинутого пояса для инструментов",
		DATIVE = "продвинутому поясу для инструментов",
		ACCUSATIVE = "продвинутый пояс для инструментов",
		INSTRUMENTAL = "продвинутым поясом для инструментов",
		PREPOSITIONAL = "продвинутом поясе для инструментов",
	)

/obj/item/storage/belt/utility/chief/full/populate_contents()
	new /obj/item/screwdriver/power(src)
	new /obj/item/crowbar/power(src)
	new /obj/item/weldingtool/experimental(src)
	new /obj/item/multitool(src)
	new /obj/item/stack/cable_coil/random(src, 30)
	new /obj/item/extinguisher/mini(src)
	new /obj/item/analyzer(src)
	update_icon()

/obj/item/storage/belt/medical
	name = "medical belt"
	desc = "Универсальный медицинский пояс, предназначенный для размещения и переноски медицинских приспособлений и лекарственных средств. \
			Оборудован рядом карманов и креплений для мелких предметов. Используется медицинским персоналом."
	icon_state = "medicalbelt"
	item_state = "medical"
	use_item_overlays = TRUE
	max_w_class = WEIGHT_CLASS_NORMAL
	can_hold = list(
		/obj/item/healthanalyzer,
		/obj/item/dnainjector,
		/obj/item/reagent_containers/dropper,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/syringe,
		/obj/item/lighter/zippo,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/storage/pill_bottle,
		/obj/item/stack/medical,
		/obj/item/flashlight/pen,
		/obj/item/clothing/mask/surgical,
		/obj/item/clothing/gloves/color/latex,
		/obj/item/reagent_containers/hypospray/autoinjector,
		/obj/item/reagent_containers/hypospray/CMO,
		/obj/item/reagent_containers/hypospray/safety,
		/obj/item/rad_laser,
		/obj/item/sensor_device,
		/obj/item/wrench/medical,
		/obj/item/handheld_defibrillator,
		/obj/item/reagent_containers/applicator,
		/obj/item/radio,
	)
	use_to_pickup = TRUE //Allow medical belt to pick up medicine

/obj/item/storage/belt/medical/get_ru_names()
	return alist(
		NOMINATIVE = "медицинский пояс",
		GENITIVE = "медицинского пояса",
		DATIVE = "медицинскому поясу",
		ACCUSATIVE = "медицинский пояс",
		INSTRUMENTAL = "медицинским поясом",
		PREPOSITIONAL = "медицинском поясе",
	)

/obj/item/storage/belt/medical/filled/populate_contents()
	new /obj/item/reagent_containers/applicator/brute(src)
	new /obj/item/reagent_containers/applicator/burn(src)
	new /obj/item/healthanalyzer/advanced(src)
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/storage/pill_bottle/patch_pack/filled(src)
	new /obj/item/storage/pill_bottle/filled(src)
	update_icon()

/obj/item/storage/belt/medical/filled/paramed/populate_contents()
	new /obj/item/reagent_containers/hypospray/autoinjector(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/salbutamol(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/charcoal(src)
	new /obj/item/reagent_containers/hypospray/autoinjector/traneksam(src)
	new /obj/item/storage/pill_bottle/patch_pack/filled(src)
	new /obj/item/stack/medical/bruise_pack(src)
	new /obj/item/stack/medical/ointment(src)
	update_icon()

/obj/item/storage/belt/medical/response_team/populate_contents()
	new /obj/item/reagent_containers/food/pill/salbutamol(src)
	new /obj/item/reagent_containers/food/pill/salbutamol(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/reagent_containers/food/pill/charcoal(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	new /obj/item/reagent_containers/food/pill/salicylic(src)
	update_icon()

/obj/item/storage/belt/medical/surgery
	name = "surgical belt"
	desc = "Универсальный хирургический пояс, предназначенный для размещения и переноски хирургических инструментов. \
			Оборудован нескользящими вставками для удержания инструментов. Используется хирургическим персоналом."
	icon_state = "surgicalbelt"
	item_state = "surgical"
	max_combined_w_class = 17
	storage_slots = 11
	can_hold = list(
		/obj/item/scalpel,
		/obj/item/hemostat,
		/obj/item/retractor,
		/obj/item/circular_saw,
		/obj/item/bonegel,
		/obj/item/bonesetter,
		/obj/item/FixOVein,
		/obj/item/surgicaldrill,
		/obj/item/cautery,
		/obj/item/radio,
		/obj/item/clothing/gloves/color/latex,
		/obj/item/reagent_containers/spray/cleaner,
	)

/obj/item/storage/belt/medical/surgery/get_ru_names()
	return alist(
		NOMINATIVE = "хирургический пояс",
		GENITIVE = "хирургического пояса",
		DATIVE = "хирургическому поясу",
		ACCUSATIVE = "хирургический пояс",
		INSTRUMENTAL = "хирургическим поясом",
		PREPOSITIONAL = "хирургическом поясе",
	)

/obj/item/storage/belt/medical/surgery/loaded/populate_contents()
	new /obj/item/scalpel(src)
	new /obj/item/hemostat(src)
	new /obj/item/retractor(src)
	new /obj/item/circular_saw(src)
	new /obj/item/bonegel(src)
	new /obj/item/bonesetter(src)
	new /obj/item/FixOVein(src)
	new /obj/item/surgicaldrill(src)
	new /obj/item/cautery(src)

/obj/item/storage/belt/medical/surgery/abductor
	name = "agent surgical belt"
	desc = "Хирургический пояс инопланетного происхождения."
	icon = 'icons/obj/abductor.dmi'
	item_state = "surgical_alien"
	max_combined_w_class = 19
	dynamic_storage_size = FALSE
	can_hold = list(
		/obj/item/scalpel,
		/obj/item/hemostat,
		/obj/item/retractor,
		/obj/item/circular_saw,
		/obj/item/bonegel,
		/obj/item/bonesetter,
		/obj/item/FixOVein,
		/obj/item/surgicaldrill,
		/obj/item/cautery,
		/obj/item/radio,
		/obj/item/clothing/gloves/color/latex,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/spray/cleaner,
	)

/obj/item/storage/belt/medical/surgery/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетный хирургический пояс",
		GENITIVE = "инопланетного хирургического пояса",
		DATIVE = "инопланетному хирургическому поясу",
		ACCUSATIVE = "инопланетный хирургический пояс",
		INSTRUMENTAL = "инопланетным хирургическим поясом",
		PREPOSITIONAL = "инопланетном хирургическом поясе",
	)

/obj/item/storage/belt/medical/surgery/abductor/loaded/populate_contents()
	new /obj/item/scalpel/alien(src)
	new /obj/item/hemostat/alien(src)
	new /obj/item/retractor/alien(src)
	new /obj/item/circular_saw/alien(src)
	new /obj/item/bonegel/alien(src)
	new /obj/item/bonesetter/alien(src)
	new /obj/item/FixOVein/alien(src)
	new /obj/item/surgicaldrill/alien(src)
	new /obj/item/cautery/alien(src)
	new /obj/item/reagent_containers/applicator/abductor/brute(src)
	new /obj/item/reagent_containers/applicator/abductor/burn(src)

/obj/item/storage/belt/botany
	name = "botanist belt"
	desc = "Вмещает различные принадлежности для работы с растениями."
	icon_state = "botanybelt"
	item_state = "botany"
	use_item_overlays = TRUE
	can_hold = list(
		/obj/item/plant_analyzer,
		/obj/item/cultivator,
		/obj/item/hatchet,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/lighter/zippo,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/shovel/spade,
		/obj/item/flashlight/pen,
		/obj/item/seeds,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/reagent_containers/spray/weedspray,
		/obj/item/reagent_containers/spray/pestspray,
		/obj/item/radio,
	)

/obj/item/storage/belt/botany/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/botany::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс ботаника",
		GENITIVE = "пояса ботаника",
		DATIVE = "поясу ботаника",
		ACCUSATIVE = "пояс ботаника",
		INSTRUMENTAL = "поясом ботаника",
		PREPOSITIONAL = "поясе ботаника",
	)

/obj/item/storage/belt/security
	name = "security belt"
	desc = "Предназначен для переноски снаряжения службы безопасности."
	icon_state = "securitybelt"
	item_state = "security"
	storage_slots = 5
	max_w_class = WEIGHT_CLASS_NORMAL
	use_item_overlays = TRUE
	can_hold = list(
		/obj/item/grenade/flashbang,
		/obj/item/grenade/chem_grenade/teargas,
		/obj/item/reagent_containers/spray/pepper,
		/obj/item/restraints/handcuffs,
		/obj/item/flash,
		/obj/item/clothing/glasses,
		/obj/item/ammo_casing/shotgun,
		/obj/item/ammo_box/magazine,
		/obj/item/ammo_box/speedloader,
		/obj/item/reagent_containers/food/snacks/donut,
		/obj/item/reagent_containers/food/snacks/candy/confectionery/toffee,
		/obj/item/kitchen/knife/combat,
		/obj/item/melee/baton/security,
		/obj/item/melee/baton,
		/obj/item/flashlight/seclite,
		/obj/item/holosign_creator/security,
		/obj/item/melee/baton/telescopic,
		/obj/item/restraints/legcuffs/bola,
		/obj/item/forensics/sample_kit/powder,
		/obj/item/forensics/sample_kit,
		/obj/item/eftpos/sec,
		/obj/item/weapon_cell,
		/obj/item/radio,
	)

/obj/item/storage/belt/security/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/security::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс службы безопасности",
		GENITIVE = "пояса службы безопасности",
		DATIVE = "поясу службы безопасности",
		ACCUSATIVE = "пояс службы безопасности",
		INSTRUMENTAL = "поясом службы безопасности",
		PREPOSITIONAL = "поясе службы безопасности",
	)

/obj/item/storage/belt/security/sec/populate_contents()
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/grenade/flashbang(src)
	new /obj/item/flash(src)
	new /obj/item/melee/baton/security/loaded(src)
	update_icon()

/obj/item/storage/belt/security/detective
	name = "detective belt"
	desc = "Старомодный пояс службы безопасности из кожи."
	icon_state = "detective_belt"
	item_state = "detective_belt"

/obj/item/storage/belt/security/detective/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/security/detective::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс детектива",
		GENITIVE = "пояса детектива",
		DATIVE = "поясу детектива",
		ACCUSATIVE = "пояс детектива",
		INSTRUMENTAL = "поясом детектива",
		PREPOSITIONAL = "поясе детектива",
	)

/obj/item/storage/belt/security/detective/populate_contents()
	new /obj/item/flash(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/holosign_creator/security(src)
	new /obj/item/flashlight/seclite(src)
	update_icon()

/obj/item/storage/belt/security/response_team/populate_contents()
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/melee/baton/security/loaded(src)
	new /obj/item/flash(src)
	new /obj/item/melee/baton/telescopic(src)
	new /obj/item/grenade/flashbang(src)
	update_icon()

/obj/item/storage/belt/security/response_team_gamma/populate_contents()
	new /obj/item/melee/baton/security/loaded(src)
	new /obj/item/reagent_containers/spray/pepper(src)
	new /obj/item/flash(src)
	new /obj/item/grenade/flashbang(src)
	new /obj/item/grenade/flashbang(src)
	update_icon()

/obj/item/storage/belt/security/webbing
	name = "security webbing"
	desc = "Универсальная разгрузка, вмещающая снаряжение службы безопасности."
	icon_state = "securitywebbing"
	item_state = "securitywebbing"
	storage_slots = 6
	use_item_overlays = FALSE
	custom_price = 2 * PAYCHECK_MAX
	/// Fast reload duration
	var/fast_reload_delay = 1.5 SECONDS

/obj/item/storage/belt/security/webbing/get_ru_names()
	return alist(
		NOMINATIVE = "разгрузка СБ",
		GENITIVE = "разгрузки СБ",
		DATIVE = "разгрузке СБ",
		ACCUSATIVE = "разгрузку СБ",
		INSTRUMENTAL = "разгрузкой СБ",
		PREPOSITIONAL = "разгрузке СБ",
	)

/obj/item/storage/belt/security/webbing/ComponentInitialize()
	. = ..()
	var/static/list/hovering_item_typechecks = list(
		/obj/item/gun/projectile/automatic = list(
			SCREENTIP_CONTEXT_LMB = "Быстрая перезарядка",
		),
		/obj/item/gun/energy/specter = list(
			SCREENTIP_CONTEXT_LMB = "Быстрая перезарядка",
		),
		/obj/item/gun/energy/accumulator = list(
			SCREENTIP_CONTEXT_LMB = "Быстрая перезарядка",
		),
	)
	AddElement(/datum/element/contextual_screentip_item_typechecks, hovering_item_typechecks)
	AddElement(/datum/element/contextual_screentip_bare_hands, ctrl_lmb_text = "Достать магазин")

/obj/item/storage/belt/security/webbing/attackby(obj/item/attack_item, mob/user, list/modifiers)
	if(!isgun(attack_item))
		return ..()

	var/obj/item/gun/gun = attack_item
	var/obj/item/magazine = find_fast_reload_magazine(gun)
	if(!magazine)
		return ..()

	add_fingerprint(user)
	INVOKE_ASYNC(src, PROC_REF(do_fast_reload), user, gun, magazine, modifiers)
	return ATTACK_CHAIN_PROCEED_SUCCESS

/// Finds a magazine in the webbing that `gun` can be reloaded from, if any.
/obj/item/storage/belt/security/webbing/proc/find_fast_reload_magazine(obj/item/gun/gun)
	for(var/obj/item/magazine in contents)
		if(gun.can_accept_magazine(magazine))
			return magazine
	return null

/obj/item/storage/belt/security/webbing/CtrlClick(mob/user)
	if(!IsReachableBy(user) || user.incapacitated)
		return ..()
	for(var/obj/item/magazine in contents)
		if(!istype(magazine, /obj/item/ammo_box/magazine) && !istype(magazine, /obj/item/weapon_cell))
			continue
		user.put_in_active_hand(magazine)
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/item/storage/belt/security/webbing/proc/do_fast_reload(mob/user, obj/item/gun/gun, obj/item/magazine, params)
	if(!do_after(user, fast_reload_delay, src, DA_IGNORE_USER_LOC_CHANGE | DA_IGNORE_LYING, max_interact_count = 1))
		return
	if(QDELETED(src) || QDELETED(user) || QDELETED(gun) || QDELETED(magazine) || magazine.loc != src || !user.is_in_hands(gun) || !IsReachableBy(user))
		return

	var/obj/item/old_magazine = gun.get_magazine()
	gun.attackby(magazine, user, params)
	if(gun.get_magazine() != magazine)
		return

	if(!old_magazine || old_magazine == magazine || QDELETED(old_magazine))
		return
	if(!can_be_inserted(old_magazine, TRUE))
		return
	if(old_magazine.loc == user && !user.temporarily_remove_item_from_inventory(old_magazine))
		return
	handle_item_insertion(old_magazine)
	old_magazine.update_appearance()


/obj/item/storage/belt/security/webbing/srt
	name = "SRT webbing"
	desc = "Уникальная и универсальная нагрудная разгрузочная система, вмещающая снаряжение отряда специального назначения."

/obj/item/storage/belt/security/webbing/srt/get_ru_names()
	return alist(
		NOMINATIVE = "разгрузка ОСН",
		GENITIVE = "разгрузки ОСН",
		DATIVE = "разгрузке ОСН",
		ACCUSATIVE = "разгрузку ОСН",
		INSTRUMENTAL = "разгрузкой ОСН",
		PREPOSITIONAL = "разгрузке ОСН",
	)

/obj/item/storage/belt/security/webbing/srt/full/populate_contents()
	new /obj/item/flashlight/seclite(src)
	new /obj/item/kitchen/knife/combat(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/restraints/handcuffs(src)
	new /obj/item/grenade/flashbang(src)
	new /obj/item/grenade/flashbang(src)
	update_icon()

/obj/item/storage/belt/security/webbing/pouch
	name = "pouch"
	desc = "Подсумок на два магазина."
	icon = 'icons/obj/storage.dmi'
	icon_state = "pouch"
	item_state = "pouch"
	storage_slots = 2
	w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS
	can_hold = list(
		/obj/item/ammo_box/magazine,
		/obj/item/weapon_cell,
	)
	custom_price = PAYCHECK_MAX
	fast_reload_delay = 2 SECONDS
	dynamic_storage_size = FALSE

/obj/item/storage/belt/security/webbing/pouch/get_ru_names()
	return alist(
		NOMINATIVE = "подсумок",
		GENITIVE = "подсумка",
		DATIVE = "подсумку",
		ACCUSATIVE = "подсумок",
		INSTRUMENTAL = "подсумком",
		PREPOSITIONAL = "подсумке",
	)

/obj/item/storage/belt/security/webbing/pouch/fast
	name = "fast pouch"
	desc = "Подсумок на два магазина, модифицированный для быстрой перезарядки."
	icon_state = "pouch_fast"
	item_state = "pouch_fast"
	custom_price = 4 * PAYCHECK_MAX
	fast_reload_delay = 0.2 SECONDS

/obj/item/storage/belt/security/webbing/pouch/fast/get_ru_names()
	return alist(
		NOMINATIVE = "продвинутый подсумок",
		GENITIVE = "продвинутого подсумка",
		DATIVE = "продвинутому подсумку",
		ACCUSATIVE = "продвинутый подсумок",
		INSTRUMENTAL = "продвинутым подсумком",
		PREPOSITIONAL = "продвинутом подсумке",
	)


/obj/item/storage/belt/soulstone
	name = "soul stone belt"
	desc = "Designed for ease of access to the shards during a fight, as to not let a single enemy spirit slip away"
	icon_state = "soulstonebelt"
	item_state = "soulstonebelt"
	storage_slots = 6
	use_item_overlays = TRUE
	can_hold = list(/obj/item/soulstone)

/obj/item/storage/belt/soulstone/full/populate_contents()
	for(var/I in 1 to 7)
		new /obj/item/soulstone(src)
	update_icon()

/obj/item/storage/belt/champion
	name = "championship belt"
	desc = "Доказывает всему миру, что Вы — сильнейший!"
	icon_state = "championbelt"
	item_state = "champion"
	materials = list(MAT_GOLD=400)
	storage_slots = 1
	can_hold = list(/obj/item/clothing/mask)

/obj/item/storage/belt/champion/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/champion::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс чемпиона",
		GENITIVE = "пояса чемпиона",
		DATIVE = "поясу чемпиона",
		ACCUSATIVE = "пояс чемпиона",
		INSTRUMENTAL = "поясом чемпиона",
		PREPOSITIONAL = "поясе чемпиона",
	)

/obj/item/storage/belt/military
	name = "military belt"
	desc = "Пояс Синдиката, стилизованный под его экипировку."
	icon_state = "militarybelt"
	item_state = "military"
	max_combined_w_class = 18
	dynamic_storage_size = FALSE
	resistance_flags = FIRE_PROOF

/obj/item/storage/belt/military/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/military::name)
		return ..()
	return alist(
		NOMINATIVE = "военный пояс",
		GENITIVE = "военного пояса",
		DATIVE = "военному поясу",
		ACCUSATIVE = "военный пояс",
		INSTRUMENTAL = "военным поясом",
		PREPOSITIONAL = "военном поясе",
	)

/obj/item/storage/belt/military/sst
	icon_state = "assaultbelt"
	item_state = "assault"

/obj/item/storage/belt/military/traitor
	name = "tool-belt"
	desc = "Вмещает различные инструменты. У этой модели есть дополнительные отсеки."
	icon_state = "utilitybelt"
	item_state = "utility"
	use_item_overlays = TRUE // So it will still show tools in it in case sec get lazy and just glance at it.
	w_class_override = ALLOWED_TOOL_BELT_ITEMS

/obj/item/storage/belt/military/traitor/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/military/traitor::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс для инструментов",
		GENITIVE = "пояса для инструментов",
		DATIVE = "поясу для инструментов",
		ACCUSATIVE = "пояс для инструментов",
		INSTRUMENTAL = "поясом для инструментов",
		PREPOSITIONAL = "поясе для инструментов",
	)

/obj/item/storage/belt/military/traitor/hacker/populate_contents()
	new /obj/item/screwdriver(src, "red")
	new /obj/item/wrench(src)
	new /obj/item/weldingtool/largetank(src)
	new /obj/item/crowbar/small(src)
	new /obj/item/wirecutters(src, "red")
	new /obj/item/multitool/ai_detect(src)
	new /obj/item/stack/cable_coil(src, 30, COLOR_RED)
	update_icon()

/obj/item/storage/belt/military/traitor/sec
	name = "security belt"
	desc = "Предназначен для переноски снаряжения службы безопасности."
	icon_state = "securitybelt"
	item_state = "security"

/obj/item/storage/belt/military/traitor/sec/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/military/traitor/sec::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс службы безопасности",
		GENITIVE = "пояса службы безопасности",
		DATIVE = "поясу службы безопасности",
		ACCUSATIVE = "пояс службы безопасности",
		INSTRUMENTAL = "поясом службы безопасности",
		PREPOSITIONAL = "поясе службы безопасности",
	)

/obj/item/storage/belt/grenade
	name = "grenadier belt"
	desc = "A belt for holding grenades."
	icon_state = "assaultbelt"
	item_state = "assault"
	storage_slots = 30
	max_combined_w_class = 60
	display_contents_with_number = 1
	can_hold = list(
		/obj/item/grenade,
		/obj/item/lighter,
		/obj/item/reagent_containers/cup/glass/bottle/molotov,
	)

/obj/item/storage/belt/grenade/full/populate_contents()
	for(var/I in 1 to 4)// Four of each
		new /obj/item/grenade/smokebomb(src)
		new /obj/item/grenade/gluon(src)
	for(var/I in 1 to 10)//10
		new /obj/item/grenade/frag(src)
	for(var/I in 1 to 2)//2
		new /obj/item/grenade/gas/plasma(src)
		new /obj/item/grenade/empgrenade(src)
		new /obj/item/grenade/syndieminibomb(src)
	new /obj/item/grenade/chem_grenade/facid(src) //1
	new /obj/item/grenade/chem_grenade/saringas(src) //1

/obj/item/storage/belt/grenade/nonlethal/populate_contents()
	for(var/I in 1 to 14)
		new /obj/item/grenade/smokebomb(src) //14
	for(var/I in 1 to 6)
		new /obj/item/grenade/chem_grenade/teargas(src)	//6
	for(var/I in 1 to 4)
		new /obj/item/grenade/chem_grenade/metalfoam(src) //4
	for(var/I in 1 to 2)//2
		new /obj/item/grenade/chem_grenade/lube(src) //2
		new /obj/item/grenade/chem_grenade/drugs(src) //2
		new /obj/item/grenade/gas/knockout(src)	//2

/obj/item/storage/belt/grenade/frag/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/grenade/frag(src)

/obj/item/storage/belt/grenade/frag/contact/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/grenade/frag/contact(src)

/obj/item/storage/belt/grenade/demolitionist/populate_contents()
	for(var/I in 1 to 5)
		new /obj/item/grenade/frag(src)
		new /obj/item/grenade/gluon(src)
		new /obj/item/grenade/smokebomb(src)
		new /obj/item/grenade/plastic/c4(src)
	for(var/I in 1 to 2)
		new /obj/item/grenade/empgrenade(src)

/obj/item/storage/belt/rocketman
	name = "rocket belt"
	desc = "A belt for holding rockets."
	icon_state = "assaultbelt"
	item_state = "assault"
	max_combined_w_class = 30 //just to be sure..
	max_w_class = WEIGHT_CLASS_NORMAL //Rockets are normal
	can_hold = /obj/item/ammo_casing/caseless/rocket

/obj/item/storage/belt/rocketman/get_ru_names()
	return alist(
		NOMINATIVE = "пояс с ракетами",
		GENITIVE = "пояса с ракетами",
		DATIVE = "поясу с ракетами",
		ACCUSATIVE = "пояс с ракетами",
		INSTRUMENTAL = "поясом с ракетами",
		PREPOSITIONAL = "поясе с ракетами",
	)

/obj/item/storage/belt/rocketman/populate_contents()
	for(var/I in 1 to 3)
		new /obj/item/ammo_casing/caseless/rocket(src)
	for(var/I in 1 to 3)
		new /obj/item/ammo_casing/caseless/rocket/hedp(src)

/obj/item/storage/belt/military/abductor
	name = "agent belt"
	desc = "Пояс, используемый агентами Похитителей."
	icon = 'icons/obj/abductor.dmi'
	icon_state = "belt"
	item_state = "security"

/obj/item/storage/belt/military/abductor/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/military/abductor::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс агента",
		GENITIVE = "пояса агента",
		DATIVE = "поясу агента",
		ACCUSATIVE = "пояс агента",
		INSTRUMENTAL = "поясом агента",
		PREPOSITIONAL = "поясе агента",
	)

/obj/item/storage/belt/military/abductor/full/populate_contents()
	new /obj/item/screwdriver/abductor(src)
	new /obj/item/wrench/abductor(src)
	new /obj/item/weldingtool/abductor(src)
	new /obj/item/crowbar/abductor(src)
	new /obj/item/wirecutters/abductor(src)
	new /obj/item/multitool/abductor(src)
	new /obj/item/stack/cable_coil(src, 30, COLOR_WHITE)

/obj/item/storage/belt/military/assault
	name = "assault belt"
	desc = "Тактический пояс."
	icon_state = "assaultbelt"
	item_state = "assault"
	storage_slots = 6

/obj/item/storage/belt/military/assault/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/military/assault::name)
		return ..()
	return alist(
		NOMINATIVE = "тактический пояс",
		GENITIVE = "тактического пояса",
		DATIVE = "тактическому поясу",
		ACCUSATIVE = "тактический пояс",
		INSTRUMENTAL = "тактическим поясом",
		PREPOSITIONAL = "тактическом поясе",
	)

/obj/item/storage/belt/military/assault/marines/full/populate_contents()
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m12g(src)
	new /obj/item/ammo_box/magazine/m45(src)
	new /obj/item/ammo_box/magazine/m45(src)
	update_icon()

/obj/item/storage/belt/military/assault/marines/cats/full/populate_contents()
	new /obj/item/ammo_box/magazine/cats12g(src)
	new /obj/item/ammo_box/magazine/cats12g(src)
	new /obj/item/ammo_box/magazine/cats12g(src)
	new /obj/item/ammo_box/magazine/cats12g/beanbang(src)
	new /obj/item/ammo_box/magazine/cats12g/beanbang(src)
	new /obj/item/ammo_box/magazine/cats12g/large(src)
	update_icon()

/obj/item/storage/belt/military/assault/marines/elite/full/populate_contents()
	new /obj/item/ammo_box/magazine/m556(src)
	new /obj/item/ammo_box/magazine/m556(src)
	new /obj/item/ammo_box/magazine/m556(src)
	new /obj/item/ammo_box/magazine/m45(src)
	new /obj/item/ammo_box/magazine/m45(src)
	update_icon()

/obj/item/storage/belt/military/assault/soviet/full/populate_contents()
	new /obj/item/ammo_box/magazine/ak814(src)
	new /obj/item/ammo_box/magazine/ak814(src)
	new /obj/item/ammo_box/magazine/ak814(src)
	new /obj/item/grenade/plastic/x4/thermite(src)
	new /obj/item/grenade/plastic/x4/thermite(src)
	new /obj/item/storage/pill_bottle/sovietstimulants(src)

/obj/item/storage/belt/military/assault/gammaert/full/populate_contents()
	new /obj/item/storage/belt/security/webbing/pouch/fast(src)
	new /obj/item/storage/belt/security/webbing/pouch/fast(src)
	new /obj/item/storage/belt/security/webbing/pouch/fast(src)
	new /obj/item/melee/baton/telescopic(src)

/obj/item/storage/belt/military/assault/rsh_12/full/populate_contents()
	new	/obj/item/gun/projectile/revolver/rsh_12/admin(src)
	new /obj/item/ammo_box/c12_dot_7X55(src)
	new /obj/item/ammo_box/c12_dot_7X55(src)
	new /obj/item/ammo_box/c12_dot_7X55(src)

/obj/item/storage/belt/janitor
	name = "janibelt"
	desc = "Пояс с креплениями для уборочного инвентаря."
	icon_state = "janibelt"
	item_state = "janibelt"
	storage_slots = 6
	max_w_class = WEIGHT_CLASS_BULKY // So the light replacer can fit.
	use_item_overlays = TRUE
	can_hold = list(
		/obj/item/grenade/chem_grenade/cleaner,
		/obj/item/lightreplacer,
		/obj/item/flashlight,
		/obj/item/reagent_containers/spray,
		/obj/item/soap,
		/obj/item/holosign_creator/janitor,
		/obj/item/melee/flyswatter,
		/obj/item/radio,
		/obj/item/door_remote/janikeyring,
	)

/obj/item/storage/belt/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "пояс уборщика",
		GENITIVE = "пояса уборщика",
		DATIVE = "поясу уборщика",
		ACCUSATIVE = "пояс уборщика",
		INSTRUMENTAL = "поясом уборщика",
		PREPOSITIONAL = "поясе уборщика",
	)

/obj/item/storage/belt/janitor/full/populate_contents()
	new /obj/item/lightreplacer(src)
	new /obj/item/holosign_creator/janitor(src)
	new /obj/item/reagent_containers/spray/cleaner(src)
	new /obj/item/soap(src)
	new /obj/item/grenade/chem_grenade/cleaner(src)
	new /obj/item/grenade/chem_grenade/cleaner(src)
	update_icon()

/obj/item/storage/belt/janitor/ert/populate_contents()
	new /obj/item/lightreplacer(src)
	new /obj/item/holosign_creator/janitor(src)
	new /obj/item/reagent_containers/spray/cleaner(src)
	new /obj/item/soap/ert(src)
	new /obj/item/grenade/chem_grenade/cleaner(src)
	new /obj/item/grenade/chem_grenade/cleaner(src)
	update_icon()

/obj/item/storage/belt/lazarus
	name = "trainer's belt"
	desc = "Для шахтёров-мастеров — хранит капсулы Лазаря."
	icon_state = "lazarusbelt_0"
	item_state = "lazbelt"
	w_class = WEIGHT_CLASS_BULKY
	max_combined_w_class = 6
	storage_slots = 6
	can_hold = list(
		/obj/item/mobcapsule,
		/obj/item/radio,
	)

/obj/item/storage/belt/lazarus/get_ru_names()
	return alist(
		NOMINATIVE = "пояс тренера",
		GENITIVE = "пояса тренера",
		DATIVE = "поясу тренера",
		ACCUSATIVE = "пояс тренера",
		INSTRUMENTAL = "поясом тренера",
		PREPOSITIONAL = "поясе тренера",
	)

/obj/item/storage/belt/lazarus/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_ICON_STATE)

/obj/item/storage/belt/lazarus/update_icon_state()
	icon_state = "lazarusbelt_[length(contents)]"

/obj/item/storage/belt/lazarus/attackby(obj/item/I, mob/user, params)
	var/amount = length(contents)
	. = ..()
	if(amount != length(contents))
		update_icon(UPDATE_ICON_STATE)

/obj/item/storage/belt/bandolier
	name = "bandolier"
	desc = "Патронташ для хранения патронов к дробовику."
	icon_state = "bandolier_0"
	item_state = "bandolier"
	base_icon_state = "bandolier"
	storage_slots = 16
	max_combined_w_class = 16
	display_contents_with_number = TRUE
	can_hold = list(/obj/item/ammo_casing/shotgun)

/obj/item/storage/belt/bandolier/get_ru_names()
	return alist(
		NOMINATIVE = "патронташ",
		GENITIVE = "патронташа",
		DATIVE = "патронташу",
		ACCUSATIVE = "патронташ",
		INSTRUMENTAL = "патронташем",
		PREPOSITIONAL = "патронташе",
	)

/obj/item/storage/belt/bandolier/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/storage/belt/bandolier/full/populate_contents()
	for(var/I in 1 to 16)
		new /obj/item/ammo_casing/shotgun/beanbag(src)
	update_icon()

/obj/item/storage/belt/bandolier/booze/populate_contents()
	for(var/I in 1 to 16)
		new /obj/item/ammo_casing/shotgun/beanbag/fake(src)
	update_icon()

/obj/item/storage/belt/bandolier/update_icon_state()
	icon_state = "[base_icon_state]_[length(contents)]"

/obj/item/storage/belt/bandolier/attackby(obj/item/I, mob/user, params)
	var/amount = length(contents)
	. = ..()
	if(amount != length(contents))
		update_icon(UPDATE_ICON_STATE)

/obj/item/storage/belt/holster
	name = "shoulder holster"
	desc = "Кобура, предназначенная для хранения пистолета."
	icon_state = "holster"
	item_state = "holster"
	storage_slots = 1
	max_w_class = WEIGHT_CLASS_NORMAL
	can_hold = list(
		/obj/item/gun/projectile/automatic/pistol/stechkin,
		/obj/item/gun/projectile/revolver/detective,
		/obj/item/gun/projectile/automatic/toy/pistol,
	)

/obj/item/storage/belt/wands
	name = "wand belt"
	desc = "A belt designed to hold various rods of power. A veritable fanny pack of exotic magic."
	icon_state = "soulstonebelt"
	item_state = "soulstonebelt"
	storage_slots = 6
	use_item_overlays = TRUE
	can_hold = list(/obj/item/gun/magic/wand)

/obj/item/storage/belt/wands/full/populate_contents()
	new /obj/item/gun/magic/wand/death(src)
	new /obj/item/gun/magic/wand/resurrection(src)
	new /obj/item/gun/magic/wand/polymorph(src)
	new /obj/item/gun/magic/wand/teleport(src)
	new /obj/item/gun/magic/wand/door(src)
	new /obj/item/gun/magic/wand/fireball(src)

	for(var/obj/item/gun/magic/wand/wand in contents)
		wand.max_charges = initial(wand.max_charges)
		wand.charges = wand.max_charges
	update_icon()

/obj/item/storage/belt/fannypack
	name = "fannypack"
	gender = FEMALE
	desc = "Забавная поясная сумка для мелких предметов."
	icon_state = "fannypack_leather"
	item_state = "fannypack_leather"
	storage_slots = 3

/obj/item/storage/belt/fannypack/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack::name)
		return ..()
	return alist(
		NOMINATIVE = "поясная сумка",
		GENITIVE = "поясной сумки",
		DATIVE = "поясной сумке",
		ACCUSATIVE = "поясную сумку",
		INSTRUMENTAL = "поясной сумкой",
		PREPOSITIONAL = "поясной сумке",
	)

/obj/item/storage/belt/fannypack/black
	name = "black fannypack"
	icon_state = "fannypack_black"
	item_state = "fannypack_black"

/obj/item/storage/belt/fannypack/black/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/black::name)
		return ..()
	return alist(
		NOMINATIVE = "чёрная поясная сумка",
		GENITIVE = "чёрной поясной сумки",
		DATIVE = "чёрной поясной сумке",
		ACCUSATIVE = "чёрную поясную сумку",
		INSTRUMENTAL = "чёрной поясной сумкой",
		PREPOSITIONAL = "чёрной поясной сумке",
	)

/obj/item/storage/belt/fannypack/red
	name = "red fannypack"
	icon_state = "fannypack_red"
	item_state = "fannypack_red"

/obj/item/storage/belt/fannypack/red/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/red::name)
		return ..()
	return alist(
		NOMINATIVE = "красная поясная сумка",
		GENITIVE = "красной поясной сумки",
		DATIVE = "красной поясной сумке",
		ACCUSATIVE = "красную поясную сумку",
		INSTRUMENTAL = "красной поясной сумкой",
		PREPOSITIONAL = "красной поясной сумке",
	)

/obj/item/storage/belt/fannypack/purple
	name = "purple fannypack"
	icon_state = "fannypack_purple"
	item_state = "fannypack_purple"

/obj/item/storage/belt/fannypack/purple/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/purple::name)
		return ..()
	return alist(
		NOMINATIVE = "фиолетовая поясная сумка",
		GENITIVE = "фиолетовой поясной сумки",
		DATIVE = "фиолетовой поясной сумке",
		ACCUSATIVE = "фиолетовую поясную сумку",
		INSTRUMENTAL = "фиолетовой поясной сумкой",
		PREPOSITIONAL = "фиолетовой поясной сумке",
	)

/obj/item/storage/belt/fannypack/blue
	name = "blue fannypack"
	icon_state = "fannypack_blue"
	item_state = "fannypack_blue"

/obj/item/storage/belt/fannypack/blue/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/blue::name)
		return ..()
	return alist(
		NOMINATIVE = "синяя поясная сумка",
		GENITIVE = "синей поясной сумки",
		DATIVE = "синей поясной сумке",
		ACCUSATIVE = "синюю поясную сумку",
		INSTRUMENTAL = "синей поясной сумкой",
		PREPOSITIONAL = "синей поясной сумке",
	)

/obj/item/storage/belt/fannypack/orange
	name = "orange fannypack"
	icon_state = "fannypack_orange"
	item_state = "fannypack_orange"

/obj/item/storage/belt/fannypack/orange/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/orange::name)
		return ..()
	return alist(
		NOMINATIVE = "оранжевая поясная сумка",
		GENITIVE = "оранжевой поясной сумки",
		DATIVE = "оранжевой поясной сумке",
		ACCUSATIVE = "оранжевую поясную сумку",
		INSTRUMENTAL = "оранжевой поясной сумкой",
		PREPOSITIONAL = "оранжевой поясной сумке",
	)

/obj/item/storage/belt/fannypack/white
	name = "white fannypack"
	icon_state = "fannypack_white"
	item_state = "fannypack_white"

/obj/item/storage/belt/fannypack/white/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/white::name)
		return ..()
	return alist(
		NOMINATIVE = "белая поясная сумка",
		GENITIVE = "белой поясной сумки",
		DATIVE = "белой поясной сумке",
		ACCUSATIVE = "белую поясную сумку",
		INSTRUMENTAL = "белой поясной сумкой",
		PREPOSITIONAL = "белой поясной сумке",
	)

/obj/item/storage/belt/fannypack/green
	name = "green fannypack"
	icon_state = "fannypack_green"
	item_state = "fannypack_green"

/obj/item/storage/belt/fannypack/green/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/green::name)
		return ..()
	return alist(
		NOMINATIVE = "зелёная поясная сумка",
		GENITIVE = "зелёной поясной сумки",
		DATIVE = "зелёной поясной сумке",
		ACCUSATIVE = "зелёную поясную сумку",
		INSTRUMENTAL = "зелёной поясной сумкой",
		PREPOSITIONAL = "зелёной поясной сумке",
	)

/obj/item/storage/belt/fannypack/pink
	name = "pink fannypack"
	icon_state = "fannypack_pink"
	item_state = "fannypack_pink"

/obj/item/storage/belt/fannypack/pink/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/pink::name)
		return ..()
	return alist(
		NOMINATIVE = "розовая поясная сумка",
		GENITIVE = "розовой поясной сумки",
		DATIVE = "розовой поясной сумке",
		ACCUSATIVE = "розовую поясную сумку",
		INSTRUMENTAL = "розовой поясной сумкой",
		PREPOSITIONAL = "розовой поясной сумке",
	)

/obj/item/storage/belt/fannypack/cyan
	name = "cyan fannypack"
	icon_state = "fannypack_cyan"
	item_state = "fannypack_cyan"

/obj/item/storage/belt/fannypack/cyan/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/cyan::name)
		return ..()
	return alist(
		NOMINATIVE = "голубая поясная сумка",
		GENITIVE = "голубой поясной сумки",
		DATIVE = "голубой поясной сумке",
		ACCUSATIVE = "голубую поясную сумку",
		INSTRUMENTAL = "голубой поясной сумкой",
		PREPOSITIONAL = "голубой поясной сумке",
	)

/obj/item/storage/belt/fannypack/yellow
	name = "yellow fannypack"
	icon_state = "fannypack_yellow"
	item_state = "fannypack_yellow"

/obj/item/storage/belt/fannypack/yellow/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/fannypack/yellow::name)
		return ..()
	return alist(
		NOMINATIVE = "жёлтая поясная сумка",
		GENITIVE = "жёлтой поясной сумки",
		DATIVE = "жёлтой поясной сумке",
		ACCUSATIVE = "жёлтую поясную сумку",
		INSTRUMENTAL = "жёлтой поясной сумкой",
		PREPOSITIONAL = "жёлтой поясной сумке",
	)

/obj/item/storage/belt/rapier
	name = "rapier sheath"
	desc = "Can hold rapiers."
	icon_state = "sheath"
	item_state = "sheath"
	storage_slots = 1
	w_class = WEIGHT_CLASS_BULKY
	max_w_class = WEIGHT_CLASS_BULKY // So the rapier will fit
	can_hold = list(/obj/item/melee/rapier/captain)

/obj/item/storage/belt/rapier/populate_contents()
	new /obj/item/melee/rapier/captain(src)
	update_appearance(UPDATE_ICON_STATE)

/obj/item/storage/belt/rapier/attack_hand(mob/user)
	if(loc != user)
		return ..()

	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(H.incapacitated)
		return

	if(length(contents))
		var/obj/item/I = contents[1]
		H.visible_message(span_notice("[H] takes [I] out of [src]."), span_notice("You take [I] out of [src]."))
		H.put_in_hands(I, ignore_anim = FALSE)
		update_icon()
	else
		to_chat(user, span_warning("[src] is empty!"))

/obj/item/storage/belt/rapier/handle_item_insertion(obj/item/W, prevent_warning)
	if(!..())
		return
	playsound(src, 'sound/weapons/blade_sheath.ogg', 20)

/obj/item/storage/belt/rapier/remove_from_storage(obj/item/W, atom/new_location)
	if(!..())
		return
	playsound(src, 'sound/weapons/blade_unsheath.ogg', 20)

/obj/item/storage/belt/rapier/update_icon_state()
	icon_state = initial(icon_state)
	item_state = initial(item_state)
	if(length(contents))
		icon_state = "[icon_state]-rapier"
		item_state = "[item_state]-rapier"
	update_equipped_item(update_speedmods = FALSE)

/obj/item/storage/belt/rapier/syndie
	name = "suspicious rapier sheath"
	desc = "A sinister, thin sheath, suitable for a rapier."
	icon_state = "syndie_sheath"
	item_state = "syndie_sheath"
	can_hold = list(/obj/item/melee/rapier/syndie)

/obj/item/storage/belt/rapier/syndie/populate_contents()
	new /obj/item/melee/rapier/syndie(src)
	update_appearance(UPDATE_ICON_STATE)

/obj/item/storage/belt/rapier/centcomm
	name = "centcomm rapier sheath"
	desc = "Украшенные ножны, корпоративный кич в комплекте."
	icon_state = "centcomm_sheath"
	item_state = "centcomm_sheath"
	can_hold = list(/obj/item/melee/rapier/centcomm)

/obj/item/storage/belt/rapier/centcomm/populate_contents()
	new /obj/item/melee/rapier/centcomm(src)
	update_appearance(UPDATE_ICON_STATE)

/**
 * MARK: Bluespace belt
 */

/obj/item/storage/belt/bluespace
	name = "Belt of Holding"
	desc = "Вершина технологий удержания штанов."
	icon_state = "holdingbelt"
	item_state = "holdingbelt"
	storage_slots = 14
	w_class = WEIGHT_CLASS_BULKY
	max_combined_w_class = 21 // = 14 * 1.5, not 14 * 2.  This is deliberate
	origin_tech = "bluespace=5;materials=4;engineering=4;plasmatech=5"
	can_hold = list()
	w_class_override = list(
		/obj/item/screwdriver,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/weldingtool,
		/obj/item/crowbar,
		/obj/item/multitool,
		/obj/item/stack/cable_coil,
		/obj/item/clothing/gloves,
		/obj/item/t_scanner,
		/obj/item/extinguisher/mini,
		/obj/item/holosign_creator,
		/obj/item/analyzer,
		/obj/item/robotanalyzer,
		/obj/item/rcd,
		/obj/item/rpd,
		/obj/item/flashlight,
		/obj/item/radio,
		/obj/item/handheld_defibrillator,
	)

/obj/item/storage/belt/bluespace/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/bluespace::name)
		return ..()
	return alist(
		NOMINATIVE = "блюспейс-пояс",
		GENITIVE = "блюспейс-пояса",
		DATIVE = "блюспейс-поясу",
		ACCUSATIVE = "блюспейс-пояс",
		INSTRUMENTAL = "блюспейс-поясом",
		PREPOSITIONAL = "блюспейс-поясе",
	)

/obj/item/storage/belt/bluespace/owlman
	name = "Owlman's utility belt"
	desc = "Иногда люди выбирают правосудие. Иногда правосудие выбирает Вас..."
	icon_state = "securitybelt"
	item_state = "security"
	storage_slots = 6
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 18
	allow_quick_empty = 1
	can_hold = list(
		/obj/item/grenade/smokebomb,
		/obj/item/restraints/legcuffs/bola,
	)

	var/smokecount = 0
	var/bolacount = 0
	var/cooldown = 0

/obj/item/storage/belt/bluespace/owlman/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/bluespace/owlman::name)
		return ..()
	return alist(
		NOMINATIVE = "пояс Человека-Совы",
		GENITIVE = "пояса Человека-Совы",
		DATIVE = "поясу Человека-Совы",
		ACCUSATIVE = "пояс Человека-Совы",
		INSTRUMENTAL = "поясом Человека-Совы",
		PREPOSITIONAL = "поясе Человека-Совы",
	)

/obj/item/storage/belt/bluespace/owlman/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)
	START_PROCESSING(SSobj, src)
	cooldown = world.time

/obj/item/storage/belt/bluespace/owlman/populate_contents()
	for(var/I in 1 to 4)
		new /obj/item/grenade/smokebomb(src)
	new /obj/item/restraints/legcuffs/bola(src)
	new /obj/item/restraints/legcuffs/bola(src)

/obj/item/storage/belt/bluespace/owlman/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/storage/belt/bluespace/owlman/process()
	if(cooldown < world.time - 600)
		smokecount = 0
		var/obj/item/grenade/smokebomb/S
		for(S in src)
			smokecount++
		bolacount = 0
		var/obj/item/restraints/legcuffs/bola/B
		for(B in src)
			bolacount++
		if(smokecount < 4)
			while(smokecount < 4)
				new /obj/item/grenade/smokebomb(src)
				smokecount++
		if(bolacount < 2)
			while(bolacount < 2)
				new /obj/item/restraints/legcuffs/bola(src)
				bolacount++
		cooldown = world.time
		update_icon()
		if(ishuman(loc))
			var/mob/living/carbon/human/H = loc
			if(H.belt && H.belt == src)
				if(H.s_active && H.s_active == src)
					H.s_active.show_to(H)

/obj/item/storage/belt/bluespace/attack(mob/living/target, mob/living/user, params, def_zone, skip_attack_anim = FALSE)
	return ATTACK_CHAIN_PROCEED

/obj/item/storage/belt/bluespace/admin
	name = "Admin's Tool-belt"
	desc = "Holds everything for those that run everything."
	icon_state = "soulstonebelt"
	item_state = "soulstonebelt"
	w_class = 10 // permit holding other storage items
	storage_slots = 28
	max_w_class = 10
	max_combined_w_class = 280
	can_hold = list()

/obj/item/storage/belt/bluespace/admin/populate_contents()
	new /obj/item/crowbar(src)
	new /obj/item/screwdriver(src)
	new /obj/item/weldingtool/hugetank(src)
	new /obj/item/wirecutters(src)
	new /obj/item/wrench(src)
	new /obj/item/multitool(src)
	new /obj/item/stack/cable_coil(src)

	new /obj/item/restraints/handcuffs(src)
	new /obj/item/dnainjector/xraymut(src)
	new /obj/item/dnainjector/firemut(src)
	new /obj/item/dnainjector/telemut(src)
	new /obj/item/dnainjector/hulkmut(src)

/obj/item/storage/belt/bluespace/sandbox
	name = "Sandbox Mode Toolbelt"
	desc = "Holds whatever, you can spawn your own damn stuff."
	w_class = 10 // permit holding other storage items
	storage_slots = 28
	max_w_class = 10
	max_combined_w_class = 280
	can_hold = list()

/obj/item/storage/belt/bluespace/sandbox/populate_contents()
	new /obj/item/crowbar(src)
	new /obj/item/screwdriver(src)
	new /obj/item/weldingtool/hugetank(src)
	new /obj/item/wirecutters(src)
	new /obj/item/wrench(src)
	new /obj/item/multitool(src)
	new /obj/item/stack/cable_coil(src)
	new /obj/item/analyzer(src)
	new /obj/item/healthanalyzer(src)

/obj/item/storage/belt/mining
	name = "explorer's webbing"
	desc = "Универсальная нагрудная система, высоко ценимая шахтёрами и охотниками."
	icon_state = "explorer1"
	item_state = "explorer1"
	storage_slots = 6
	max_w_class = WEIGHT_CLASS_BULKY
	max_combined_w_class = 20
	can_hold = list(
		/obj/item/crowbar,
		/obj/item/screwdriver,
		/obj/item/weldingtool,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/multitool,
		/obj/item/flashlight,
		/obj/item/stack/cable_coil,
		/obj/item/extinguisher/mini,
		/obj/item/radio,
		/obj/item/clothing/gloves,
		/obj/item/pickaxe,
		/obj/item/shovel,
		/obj/item/resonator,
		/obj/item/grenade/plastic/miningcharge,
		/obj/item/storage/bag/plants,
		/obj/item/storage/bag/ore,
		/obj/item/stack/ore,
		/obj/item/gem,
		/obj/item/gps,
		/obj/item/survivalcapsule,
		/obj/item/mining_scanner,
		/obj/item/t_scanner/adv_mining_scanner,
		/obj/item/wormhole_jaunter,
		/obj/item/stack/marker_beacon,
		/obj/item/kitchen/knife,
		/obj/item/stack/sheet/animalhide,
		/obj/item/stack/sheet/sinew,
		/obj/item/stack/sheet/bone,
		/obj/item/organ/internal/regenerative_core,
		/obj/item/hivelordstabilizer,
		/obj/item/storage/pill_bottle,
		/obj/item/reagent_containers/hypospray,
		/obj/item/reagent_containers/food/pill,
		/obj/item/reagent_containers/cup/glass,
		/obj/item/stack/medical,
		/obj/item/lighter,
		/obj/item/storage/fancy/cigarettes,
	)

/obj/item/storage/belt/mining/get_ru_names()
	return alist(
		NOMINATIVE = "разгрузка исследователя",
		GENITIVE = "разгрузки исследователя",
		DATIVE = "разгрузке исследователя",
		ACCUSATIVE = "разгрузку исследователя",
		INSTRUMENTAL = "разгрузкой исследователя",
		PREPOSITIONAL = "разгрузке исследователя",
	)

/obj/item/storage/belt/mining/vendor/Initialize(mapload)
	. = ..()
	new /obj/item/survivalcapsule(src)
	new /obj/item/grenade/plastic/miningcharge/lesser(src)
	new /obj/item/grenade/plastic/miningcharge/lesser(src)
	new /obj/item/wormhole_jaunter(src)

/obj/item/storage/belt/mining/alt
	icon_state = "explorer2"
	item_state = "explorer2"

/obj/item/storage/belt/mining/primitive
	name = "hunter's belt"
	desc = "Универсальный пояс, сплетённый из сухожилий."
	icon_state = "hunter_belt"
	item_state = "ebelt"
	use_item_overlays = TRUE
	can_hold = list(
		/obj/item/flashlight/lantern,
		/obj/item/pickaxe,
		/obj/item/shovel,
		/obj/item/cultivator/wooden,
		/obj/item/hatchet,
		/obj/item/kitchen/knife,
		/obj/item/stack/sheet/animalhide,
		/obj/item/stack/sheet/sinew,
		/obj/item/stack/sheet/bone,
		/obj/item/organ/internal/regenerative_core,
		/obj/item/hivelordstabilizer,
		/obj/item/stack/ore,
		/obj/item/reagent_containers/applicator,
		/obj/item/reagent_containers/food/snacks/grown,
		/obj/item/reagent_containers/food/snacks/bait,
		/obj/item/reagent_containers/food/snacks/charred_krill,
		/obj/item/reagent_containers/food/snacks/lavaland,
		/obj/item/whetstone,
		/obj/item/lavaland_dye,
		/obj/item/conductive_organ,
		/obj/item/stack/sheet/cartilage_plate,
		/obj/item/stack/sheet/razor_sharp_teeth,
		/obj/item/circular_saw_blade,
		/obj/item/t_scanner/adv_mining_scanner/bleary_eye,
		/obj/item/acid_bladder,
	)
	cant_hold = list(/obj/item/pickaxe/drill)

/obj/item/storage/belt/mining/primitive/get_ru_names()
	return alist(
		NOMINATIVE = "охотничий пояс",
		GENITIVE = "охотничьего пояса",
		DATIVE = "охотничьему поясу",
		ACCUSATIVE = "охотничий пояс",
		INSTRUMENTAL = "охотничьим поясом",
		PREPOSITIONAL = "охотничьем поясе",
	)

/obj/item/storage/belt/chef
	name = "culinary tool apron"
	desc = "Фартук с карманами для кухонных инструментов и оборудования."
	icon_state = "chefbelt"
	item_state = "chefbelt"
	storage_slots = 10
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 25
	can_hold = list(
		/obj/item/kitchen/utensil,
		/obj/item/kitchen/knife,
		/obj/item/kitchen/rollingpin,
		/obj/item/kitchen/mould,
		/obj/item/kitchen/sushimat,
		/obj/item/kitchen/cutter,
		/obj/item/assembly/mousetrap,
		/obj/item/reagent_containers/spray/pestspray,
		/obj/item/reagent_containers/cup/glass/flask,
		/obj/item/reagent_containers/cup/glass/drinkingglass,
		/obj/item/reagent_containers/cup/glass/bottle,
		/obj/item/reagent_containers/cup/soda_cans,
		/obj/item/reagent_containers/cup/glass/shaker,
		/obj/item/reagent_containers/food/snacks,
		/obj/item/reagent_containers/condiment,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/radio,
	)
	custom_price = PAYCHECK_LOWER

/obj/item/storage/belt/chef/get_ru_names()
	if(initial(name) != /obj/item/storage/belt/chef::name)
		return ..()
	return alist(
		NOMINATIVE = "фартук повара",
		GENITIVE = "фартука повара",
		DATIVE = "фартуку повара",
		ACCUSATIVE = "фартук повара",
		INSTRUMENTAL = "фартуком повара",
		PREPOSITIONAL = "фартуке повара",
	)

/obj/item/storage/belt/chef/artist
	name = "delicate apron"
	desc = "Фартук с карманами. Идеально подойдёт лучшим мясникам!"
	icon_state = "cabelt"
	item_state = "cabelt"

/obj/item/storage/belt/chef/artist/get_ru_names()
	return alist(
		NOMINATIVE = "фартук мясника",
		GENITIVE = "фартука мясника",
		DATIVE = "фартуку мясника",
		ACCUSATIVE = "фартук мясника",
		INSTRUMENTAL = "фартуком мясника",
		PREPOSITIONAL = "фартуке мясника",
	)

/obj/item/storage/belt/chef/artistred
	name = "red delicate apron"
	desc = "Красный фартук с карманами. Идеально подойдёт лучшим мясникам!"
	icon_state = "cabeltred"
	item_state = "cabeltred"

/obj/item/storage/belt/chef/artistred/get_ru_names()
	return alist(
		NOMINATIVE = "красный фартук мясника",
		GENITIVE = "красного фартука мясника",
		DATIVE = "красному фартуку мясника",
		ACCUSATIVE = "красный фартук мясника",
		INSTRUMENTAL = "красным фартуком мясника",
		PREPOSITIONAL = "красном фартуке мясника",
	)

/obj/item/storage/belt/claymore
	name = "holy claymore sheath"
	desc = "Can hold claymore."
	icon_state = "sheath_holy"
	item_state = "sheath_holy"
	storage_slots = 1
	w_class = WEIGHT_CLASS_BULKY
	max_w_class = WEIGHT_CLASS_BULKY
	can_hold = list(/obj/item/nullrod/claymore)
	var/claymore_path = /obj/item/nullrod/claymore
	var/sheath_sound = 'sound/weapons/blade_holy_sheath.ogg'
	var/unsheath_sound = 'sound/weapons/blade_holy_unsheath.ogg'

/obj/item/storage/belt/claymore/dark
	name = "dark claymore sheath"
	icon_state = "sheath_dark"
	item_state = "sheath_dark"
	claymore_path = /obj/item/nullrod/claymore/darkblade
	sheath_sound = 'sound/weapons/blade_dark_sheath.ogg'
	unsheath_sound = 'sound/weapons/blade_dark_unsheath.ogg'

/obj/item/storage/belt/claymore/update_icon_state()
	if(length(contents))
		icon_state = "[initial(icon_state)]_blade"
		item_state = "[initial(icon_state)]_blade"
	else
		icon_state = initial(icon_state)
		item_state = initial(item_state)
	update_equipped_item(update_speedmods = FALSE)

/obj/item/storage/belt/claymore/populate_contents()
	new claymore_path(src)
	update_icon(UPDATE_ICON_STATE)

/obj/item/storage/belt/claymore/attack_hand(mob/user)
	if(loc != user)
		return ..()

	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(H.incapacitated)
		return

	if(length(contents))
		var/obj/item/I = contents[1]
		H.visible_message(span_notice("[H] takes [I] out of [src]."), span_notice("You take [I] out of [src]."))
		H.put_in_hands(I, ignore_anim = FALSE)
		update_icon(UPDATE_ICON_STATE)
	else
		to_chat(user, span_warning("[src] is empty!"))

/obj/item/storage/belt/claymore/handle_item_insertion(obj/item/W, prevent_warning)
	if(!..())
		return
	playsound(src, sheath_sound, 20)

/obj/item/storage/belt/claymore/remove_from_storage(obj/item/W, atom/new_location)
	if(!..())
		return
	playsound(src, unsheath_sound, 20)

#undef ALLOWED_TOOL_BELT_ITEMS

/obj/item/storage/belt/plague_talisman
	name = "Runic Belt"
	desc = "Пояс, предназначенный для безопасного хранения чумных талисманов. Лучше надеяться, что он не начнёт протекать..."
	icon_state = "soulstonebelt"
	item_state = "soulstonebelt"
	storage_slots = 5
	use_item_overlays = TRUE
	can_hold = list(
		/obj/item/plague_talisman,
	)

/obj/item/storage/belt/plague_talisman/get_ru_names()
	return alist(
		NOMINATIVE = "рунический пояс",
		GENITIVE = "рунического пояса",
		DATIVE = "руническому поясу",
		ACCUSATIVE = "рунический пояс",
		INSTRUMENTAL = "руническим поясом",
		PREPOSITIONAL = "руническом поясе",
	)

/obj/item/storage/belt/plague_talisman/populate_contents()
	for(var/count in 1 to storage_slots)
		new /obj/item/plague_talisman(src)
	update_icon()


/// Does not use type-cached case forms for a custom belt name without its own declensions.
/obj/item/storage/belt/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()
