///////////////////////////////////////Stock Parts /////////////////////////////////

/obj/item/storage/part_replacer
	name = "Rapid Part Exchange Device"
	desc = "Special mechanical module made to store, sort, and apply standard machine parts."
	icon = 'icons/obj/storage/boxes.dmi'
	icon_state = "RPED"
	righthand_file = 'icons/mob/inhands/storage_righthand.dmi'
	lefthand_file = 'icons/mob/inhands/storage_lefthand.dmi'
	item_state = "rped"
	w_class = WEIGHT_CLASS_HUGE
	can_hold = list(/obj/item/stock_parts)
	storage_slots = 50
	use_to_pickup = 1
	allow_quick_gather = 1
	allow_quick_empty = 1
	display_contents_with_number = 1
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 100
	var/works_from_distance = 0
	var/primary_sound = 'sound/items/rped.ogg'
	var/alt_sound = null
	usesound = 'sound/items/rped.ogg'

/obj/item/storage/part_replacer/afterattack(obj/machinery/target, mob/user, proximity_flag, list/modifiers, status)
	if(!proximity_flag && works_from_distance && istype(target))
		// Make sure its in range
		if(get_dist(src, target) <= (user.client.maxview() + 2))
			if(target.component_parts)
				target.exchange_parts(user, src)
				user.Beam(target, icon_state = "rped_upgrade", icon = 'icons/effects/effects.dmi', time = 0.5 SECONDS)
		else
			message_admins("\[EXPLOIT] [key_name_admin(user)] attempted to upgrade machinery with a BRPED via a camera console. (Attempted range exploit)")
			playsound(src, 'sound/machines/synth_no.ogg', 15, TRUE)
			to_chat(user, span_notice("ERROR: [target] is out of [src]'s range!"))

/obj/item/storage/part_replacer/bluespace
	name = "bluespace rapid part exchange device"
	desc = "A version of the RPED that allows for replacement of parts and scanning from a distance, along with higher capacity for parts."
	icon_state = "BS_RPED"
	item_state = "bs_rped"
	w_class = WEIGHT_CLASS_NORMAL
	storage_slots = 400
	max_combined_w_class = 800
	works_from_distance = 1
	primary_sound = 'sound/items/pshoom.ogg'
	alt_sound = 'sound/items/pshoom_2.ogg'
	usesound = 'sound/items/pshoom.ogg'
	toolspeed = 0.5
	var/empty_mode = 4 //То, что выгружаем. Если меньше или равно, то выгружаем

/obj/item/storage/part_replacer/bluespace/tier4/populate_contents()
	for(var/amount in 1 to 30)
		new /obj/item/stock_parts/capacitor/quadratic(src)
		new /obj/item/stock_parts/manipulator/femto(src)
		new /obj/item/stock_parts/matter_bin/bluespace(src)
		new /obj/item/stock_parts/micro_laser/quadultra(src)
		new /obj/item/stock_parts/scanning_module/triphasic(src)
		new /obj/item/stock_parts/cell/bluespace(src)

/obj/item/storage/part_replacer/bluespace/experimental/populate_contents()
	for(var/amount in 1 to 30)
		new /obj/item/stock_parts/capacitor/purple(src)
		new /obj/item/stock_parts/manipulator/purple(src)
		new /obj/item/stock_parts/matter_bin/purple(src)
		new /obj/item/stock_parts/micro_laser/purple(src)
		new /obj/item/stock_parts/scanning_module/purple(src)
		new /obj/item/stock_parts/cell/bluespace(src)

/obj/item/storage/part_replacer/bluespace/drop_inventory(mob/user)
	if(user)
		if(user.a_intent == INTENT_HARM) //Меняем режим выгрузки
			empty_mode--
			if(empty_mode < 0)
				empty_mode = 4
			to_chat(user, span_notice("[src.name] будет выгружать предметы рангом [empty_mode] и ниже."))
			return

		hide_from(user)

	var/turf/loc_turf = get_turf(src)
	for(var/obj/item/stock_parts/part in contents)
		if(part.rating <= empty_mode)
			remove_from_storage(part, loc_turf)
			CHECK_TICK

/obj/item/storage/part_replacer/proc/play_rped_sound()
	//Plays the sound for RPED exchanging or installing parts.
	if(alt_sound && prob(3))
		playsound(src, alt_sound, 40, TRUE)
	else
		playsound(src, primary_sound, 40, TRUE)

//Sorts stock parts inside an RPED by their rating.
//Only use /obj/item/stock_parts/ with this sort proc!
/proc/cmp_rped_sort(obj/item/stock_parts/A, obj/item/stock_parts/B)
	return B.rating - A.rating

/obj/item/stock_parts
	abstract_type = /obj/item/stock_parts
	name = "stock part"
	desc = "What?"
	gender = PLURAL
	icon = 'icons/obj/stock_parts.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/rating = 1
	usesound = 'sound/items/deconstruct.ogg'
	pickup_sound = 'sound/items/handling/pickup/component_pickup.ogg'
	drop_sound = 'sound/items/handling/drop/component_drop.ogg'

/obj/item/stock_parts/Initialize(mapload)
	. = ..()
	pixel_x = base_pixel_x + rand(-5, 5)
	pixel_y = base_pixel_y + rand(-5, 5)

//Rank 1
/obj/item/stock_parts/capacitor
	name = "capacitor"
	desc = "Базовый конденсатор, используемый при сборке различных устройств."
	icon_state = "capacitor"
	origin_tech = "powerstorage=1"
	materials = list(MAT_METAL=50, MAT_GLASS=50)

/obj/item/stock_parts/capacitor/get_ru_names()
	return alist(
		NOMINATIVE = "конденсатор",
		GENITIVE = "конденсатора",
		DATIVE = "конденсатору",
		ACCUSATIVE = "конденсатор",
		INSTRUMENTAL = "конденсатором",
		PREPOSITIONAL = "конденсаторе",
	)

/obj/item/stock_parts/scanning_module
	name = "scanning module"
	desc = "Компактный высокоточный сканирующий модуль для некоторых устройств."
	icon_state = "scan_module"
	origin_tech = "magnets=1"
	materials = list(MAT_METAL=50, MAT_GLASS=20)

/obj/item/stock_parts/scanning_module/get_ru_names()
	 return alist(
		NOMINATIVE = "сканирующий модуль",
		GENITIVE = "сканирующего модуля",
		DATIVE = "сканирующему модулю",
		ACCUSATIVE = "сканирующий модуль",
		INSTRUMENTAL = "сканирующим модулем",
		PREPOSITIONAL = "сканирующем модуле",
	)

/obj/item/stock_parts/manipulator
	name = "micro-manipulator"
	desc = "Крошечный манипулятор для некоторых устройств."
	icon_state = "micro_mani"
	origin_tech = "materials=1;programming=1"
	materials = list(MAT_METAL=30)

/obj/item/stock_parts/manipulator/get_ru_names()
	return alist(
		NOMINATIVE = "манипулятор",
		GENITIVE = "манипулятора",
		DATIVE = "манипулятору",
		ACCUSATIVE = "манипулятор",
		INSTRUMENTAL = "манипулятором",
		PREPOSITIONAL = "манипуляторе",
	)

/obj/item/stock_parts/micro_laser
	name = "micro-laser"
	desc = "Крошечный лазер для некоторых устройств."
	icon_state = "micro_laser"
	origin_tech = "magnets=1"
	materials = list(MAT_METAL=10, MAT_GLASS=20)

/obj/item/stock_parts/micro_laser/get_ru_names()
	 return alist(
		NOMINATIVE = "микролазер",
		GENITIVE = "микролазера",
		DATIVE = "микролазеру",
		ACCUSATIVE = "микролазер",
		INSTRUMENTAL = "микролазером",
		PREPOSITIONAL = "микролазере",
	)

/obj/item/stock_parts/matter_bin
	name = "matter bin"
	desc = "Контейнер для сжатой материи, готовой к переработке."
	icon_state = "matter_bin"
	origin_tech = "materials=1"
	materials = list(MAT_METAL=80)



//Rank 2

/obj/item/stock_parts/capacitor/adv
	name = "advanced capacitor"
	desc = "An advanced capacitor used in the construction of a variety of devices."
	icon_state = "adv_capacitor"
	origin_tech = "powerstorage=3"
	rating = 2
	materials = list(MAT_METAL=50, MAT_GLASS=50)

/obj/item/stock_parts/scanning_module/adv
	name = "advanced scanning module"
	icon_state = "adv_scan_module"
	origin_tech = "magnets=3"
	rating = 2
	materials = list(MAT_METAL=50, MAT_GLASS=20)

/obj/item/stock_parts/manipulator/nano
	name = "nano-manipulator"
	icon_state = "nano_mani"
	origin_tech = "materials=3;programming=2"
	rating = 2
	materials = list(MAT_METAL=30)

/obj/item/stock_parts/micro_laser/high
	name = "high-power micro-laser"
	icon_state = "high_micro_laser"
	origin_tech = "magnets=3"
	rating = 2
	materials = list(MAT_METAL=10, MAT_GLASS=20)

/obj/item/stock_parts/matter_bin/adv
	name = "advanced matter bin"
	icon_state = "advanced_matter_bin"
	origin_tech = "materials=3"
	rating = 2
	materials = list(MAT_METAL=80)

/obj/item/stock_parts/matter_bin/get_ru_names()
	return alist(
		NOMINATIVE = "контейнер материи",
		GENITIVE = "контейнера материи",
		DATIVE = "контейнеру материи",
		ACCUSATIVE = "контейнер материи",
		INSTRUMENTAL = "контейнером материи",
		PREPOSITIONAL = "контейнере материи",
	)

//Rating 3

/obj/item/stock_parts/capacitor/super
	name = "super capacitor"
	desc = "A super-high capacity capacitor used in the construction of a variety of devices."
	icon_state = "super_capacitor"
	origin_tech = "powerstorage=4;engineering=4"
	rating = 3
	materials = list(MAT_METAL=50, MAT_GLASS=50)

/obj/item/stock_parts/scanning_module/phasic
	name = "phasic scanning module"
	desc = "A compact, high resolution phasic scanning module used in the construction of certain devices."
	icon_state = "super_scan_module"
	origin_tech = "magnets=4;engineering=4"
	rating = 3
	materials = list(MAT_METAL=50, MAT_GLASS=20)

/obj/item/stock_parts/manipulator/pico
	name = "pico-manipulator"
	icon_state = "pico_mani"
	origin_tech = "materials=4;programming=4;engineering=4"
	rating = 3
	materials = list(MAT_METAL=30)

/obj/item/stock_parts/micro_laser/ultra
	name = "ultra-high-power micro-laser"
	icon_state = "ultra_high_micro_laser"
	origin_tech = "magnets=4;engineering=4"
	rating = 3
	materials = list(MAT_METAL=10, MAT_GLASS=20)

/obj/item/stock_parts/matter_bin/super
	name = "super matter bin"
	icon_state = "super_matter_bin"
	origin_tech = "materials=4;engineering=4"
	rating = 3
	materials = list(MAT_METAL=80)

//Rating 4

/obj/item/stock_parts/capacitor/quadratic
	name = "quadratic capacitor"
	desc = "An capacity capacitor used in the construction of a variety of devices."
	icon_state = "quadratic_capacitor"
	origin_tech = "powerstorage=5;materials=4;engineering=4"
	rating = 4
	materials = list(MAT_METAL=50, MAT_GLASS=50)

/obj/item/stock_parts/scanning_module/triphasic
	name = "triphasic scanning module"
	desc = "A compact, ultra resolution triphasic scanning module used in the construction of certain devices."
	icon_state = "triphasic_scan_module"
	origin_tech = "magnets=5;materials=4;engineering=4"
	rating = 4
	materials = list(MAT_METAL=50, MAT_GLASS=20)

/obj/item/stock_parts/manipulator/femto
	name = "femto-manipulator"
	icon_state = "femto_mani"
	origin_tech = "materials=6;programming=4;engineering=4"
	rating = 4
	materials = list(MAT_METAL=30)

/obj/item/stock_parts/micro_laser/quadultra
	name = "quad-ultra micro-laser"
	icon_state = "quadultra_micro_laser"
	origin_tech = "magnets=5;materials=4;engineering=4"
	rating = 4
	materials = list(MAT_METAL=10, MAT_GLASS=20)

/obj/item/stock_parts/matter_bin/bluespace
	name = "bluespace matter bin"
	icon_state = "bluespace_matter_bin"
	origin_tech = "materials=6;programming=4;engineering=4"
	rating = 4
	materials = list(MAT_METAL=80)

//Rating 5

/obj/item/stock_parts/capacitor/purple
	name = "experimental capacitor"
	desc = "An capacity capacitor used in the construction of a variety of devices."
	icon_state = "ps_capacitor"
	origin_tech = "powerstorage=6;materials=5;engineering=5"
	rating = 5
	materials = list(MAT_METAL=50, MAT_GLASS=50)

/obj/item/stock_parts/scanning_module/purple
	name = "experimental scanning module"
	desc = "A compact, ultra resolution triphasic scanning module used in the construction of certain devices."
	icon_state = "ps_scan_module"
	origin_tech = "magnets=5;materials=5;engineering=5"
	rating = 5
	materials = list(MAT_METAL=50, MAT_GLASS=20)

/obj/item/stock_parts/manipulator/purple
	name = "experimental manipulator"
	icon_state = "ps_mani"
	origin_tech = "materials=6;programming=5;engineering=5"
	rating = 5
	materials = list(MAT_METAL=30)

/obj/item/stock_parts/micro_laser/purple
	name = "experimental micro-laser"
	icon_state = "ps_micro_laser"
	origin_tech = "magnets=6;materials=5;engineering=5"
	rating = 5
	materials = list(MAT_METAL=10, MAT_GLASS=20)

/obj/item/stock_parts/matter_bin/purple
	name = "experimental matter bin"
	icon_state = "ps_matter_bin"
	origin_tech = "materials=6;programming=5;engineering=5"
	rating = 5
	materials = list(MAT_METAL=80)

/obj/item/research//Makes testing much less of a pain -Sieve
	name = "research"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "capacitor"
	desc = "A debug item for research."
	origin_tech = "materials=8;programming=8;magnets=8;powerstorage=8;bluespace=8;combat=8;biotech=8;syndicate=8;engineering=8;plasmatech=8;abductor=8;toxins=8"

/obj/item/stack/debug_resource //This also makes material filling less of a pain
	name = "resources"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "high_micro_laser"
	desc = "A debug item for filling protolathes or furnaces with all types of resources"
	materials = list(
		MAT_METAL=8000, MAT_GLASS=8000, MAT_SILVER=8000, MAT_GOLD=8000, MAT_DIAMOND=8000, MAT_URANIUM=8000,
		MAT_PLASMA=8000, MAT_BLUESPACE=8000, MAT_BANANIUM=8000, MAT_TRANQUILLITE=8000, MAT_TITANIUM=8000
	)
