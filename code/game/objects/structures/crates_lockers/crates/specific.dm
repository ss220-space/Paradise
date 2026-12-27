// MARK: Specific crates
/obj/structure/closet/crate/plastic
	name = "plastic crate"
	desc = "Прямоугольный ящик из пластика."
	icon_state = "plasticcrate"

/obj/structure/closet/crate/plastic/get_ru_names()
	return alist(
		NOMINATIVE = "пластиковый ящик",
		GENITIVE = "пластикового ящика",
		DATIVE = "пластиковому ящику",
		ACCUSATIVE = "пластиковый ящик",
		INSTRUMENTAL = "пластиковым ящиком",
		PREPOSITIONAL = "пластиковом ящике",
	)

/obj/structure/closet/crate/internals
	desc = "Предназначен для хранения снаряжения для дыхания."
	name = "internals crate"
	icon_state = "o2crate"

/obj/structure/closet/crate/internals/get_ru_names()
	return alist(
		NOMINATIVE = "ящик дыхательного снаряжения",
		GENITIVE = "ящика дыхательного снаряжения",
		DATIVE = "ящику дыхательного снаряжения",
		ACCUSATIVE = "ящик дыхательного снаряжения",
		INSTRUMENTAL = "ящиком дыхательного снаряжения",
		PREPOSITIONAL = "ящике дыхательного снаряжения",
	)

/obj/structure/closet/crate/trashcart
	desc = "Тяжёлая металлическая тележка для мусора."
	gender = FEMALE
	name = "trash Cart"
	icon_state = "trashcart"

/obj/structure/closet/crate/trashcart/get_ru_names()
	return alist(
		NOMINATIVE = "мусорная тележка",
		GENITIVE = "мусорной тележки",
		DATIVE = "мусорной тележке",
		ACCUSATIVE = "мусорную тележку",
		INSTRUMENTAL = "мусорной тележкой",
		PREPOSITIONAL = "мусорной тележке",
	)

/obj/structure/closet/crate/trashcart/NTdelivery
	name = "Special Delivery from Central Command"

/obj/structure/closet/crate/trashcart/NTdelivery/get_ru_names()
	return alist(
		NOMINATIVE = "особая доставка Центрального командования",
		GENITIVE = "особой доставки Центрального командования",
		DATIVE = "особой доставке Центрального командования",
		ACCUSATIVE = "особую доставку Центрального командования",
		INSTRUMENTAL = "особой доставкой Центрального командования",
		PREPOSITIONAL = "особой доставке Центрального командования",
	)

/obj/structure/closet/crate/trashcart/gibs
	desc = "Тяжёлая металлическая тележка для мусора. Лучше не спрашивать, что внутри."
	name = "trash cart with gibs"
	icon_state = "trashcartgib"

/obj/structure/closet/crate/trashcart/gibs/get_ru_names()
	return alist(
		NOMINATIVE = "мусорная тележка с ошмётками",
		GENITIVE = "мусорной тележки с ошмётками",
		DATIVE = "мусорной тележке с ошмётками",
		ACCUSATIVE = "мусорную тележку с ошмётками",
		INSTRUMENTAL = "мусорной тележкой с ошмётками",
		PREPOSITIONAL = "мусорной тележке с ошмётками",
	)

/obj/structure/closet/crate/medical
	desc = "Ящик для медицинских поставок."
	name = "medical crate"
	icon_state = "medicalcrate"

/obj/structure/closet/crate/medical/get_ru_names()
	return alist(
		NOMINATIVE = "медицинский ящик",
		GENITIVE = "медицинского ящика",
		DATIVE = "медицинскому ящику",
		ACCUSATIVE = "медицинский ящик",
		INSTRUMENTAL = "медицинским ящиком",
		PREPOSITIONAL = "медицинском ящике",
	)

/obj/structure/closet/crate/rcd
	desc = "Ящик для хранения устройства быстрого строительства."
	name = "RCD crate"

/obj/structure/closet/crate/rcd/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для РСУ",
		GENITIVE = "ящика для РСУ",
		DATIVE = "ящику для РСУ",
		ACCUSATIVE = "ящик для РСУ",
		INSTRUMENTAL = "ящиком для РСУ",
		PREPOSITIONAL = "ящике для РСУ",
	)

/obj/structure/closet/crate/rcd/populate_contents()
	new /obj/item/rcd_ammo(src)
	new /obj/item/rcd_ammo(src)
	new /obj/item/rcd_ammo(src)
	new /obj/item/rcd(src)

/obj/structure/closet/crate/freezer
	desc = "Морозильный ящик для скоропортящихся грузов."
	name = "Freezer"
	icon_state = "freezer"
	var/target_temp = T0C - 40
	var/cooling_power = 40

/obj/structure/closet/crate/freezer/get_ru_names()
	return alist(
		NOMINATIVE = "морозильник",
		GENITIVE = "морозильника",
		DATIVE = "морозильнику",
		ACCUSATIVE = "морозильник",
		INSTRUMENTAL = "морозильником",
		PREPOSITIONAL = "морозильнике",
	)

/obj/structure/closet/crate/freezer/return_obj_air()
	RETURN_TYPE(/datum/gas_mixture)
	var/datum/gas_mixture/gas = ..()
	if(!gas)
		var/turf/location = get_turf(src)
		gas = location.get_air()
	var/datum/gas_mixture/newgas = gas.copy()
	if(newgas.temperature() <= target_temp)
		return newgas

	if((newgas.temperature() - cooling_power) > target_temp)
		newgas.set_temperature(newgas.temperature() - cooling_power)
	else
		newgas.set_temperature(target_temp)
	return newgas

/obj/structure/closet/crate/can
	desc = "Большой металлический бак для мусора."
	name = "garbage can"
	icon_state = "largebin"
	anchored = TRUE

/obj/structure/closet/crate/can/get_ru_names()
	return alist(
		NOMINATIVE = "мусорный бак",
		GENITIVE = "мусорного бака",
		DATIVE = "мусорному баку",
		ACCUSATIVE = "мусорный бак",
		INSTRUMENTAL = "мусорным баком",
		PREPOSITIONAL = "мусорном баке",
	)

/obj/structure/closet/crate/can/wrench_act(mob/user, obj/item/I)
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	default_unfasten_wrench(user, I, 40)

/obj/structure/closet/crate/radiation
	desc = "Сбоку нанесён знак радиационной опасности."
	name = "radioactive gear crate"
	icon_state = "radiation"

/obj/structure/closet/crate/radiation/get_ru_names()
	return alist(
		NOMINATIVE = "ящик для радиоактивных материалов",
		GENITIVE = "ящика для радиоактивных материалов",
		DATIVE = "ящику для радиоактивных материалов",
		ACCUSATIVE = "ящик для радиоактивных материалов",
		INSTRUMENTAL = "ящиком для радиоактивных материалов",
		PREPOSITIONAL = "ящике для радиоактивных материалов",
	)

/obj/structure/closet/crate/radiation/populate_contents()
	new /obj/item/clothing/suit/radiation(src)
	new /obj/item/clothing/head/radiation(src)
	new /obj/item/clothing/suit/radiation(src)
	new /obj/item/clothing/head/radiation(src)
	new /obj/item/clothing/suit/radiation(src)
	new /obj/item/clothing/head/radiation(src)
	new /obj/item/clothing/suit/radiation(src)
	new /obj/item/clothing/head/radiation(src)

/obj/structure/closet/crate/vault
	desc = "Ящик с ценностями."
	name = "vault crate"
	icon_state = "vaultcrate"

/obj/structure/closet/crate/vault/get_ru_names()
	return alist(
		NOMINATIVE = "ящик с ценностями",
		GENITIVE = "ящика с ценностями",
		DATIVE = "ящику с ценностями",
		ACCUSATIVE = "ящик с ценностями",
		INSTRUMENTAL = "ящиком с ценностями",
		PREPOSITIONAL = "ящике с ценностями",
	)

/obj/structure/closet/crate/wooden //i'm sure hope this won't be used as cheese strat to obtain cargo points
	name = "wooden crate"
	desc = "Ящик, сделанный из дерева."
	icon_state = "wooden_crate"

/obj/structure/closet/crate/wooden/get_ru_names()
	return alist(
		NOMINATIVE = "деревянный ящик",
		GENITIVE = "деревянного ящика",
		DATIVE = "деревянному ящику",
		ACCUSATIVE = "деревянный ящик",
		INSTRUMENTAL = "деревянным ящиком",
		PREPOSITIONAL = "деревянном ящике",
	)

/obj/structure/closet/crate/hydroponics
	name = "hydroponics crate"
	desc = "Всё, что нужно в борьбе с сорняками и вредителями."
	icon_state = "hydrocrate"

/obj/structure/closet/crate/hydroponics/get_ru_names()
	return alist(
		NOMINATIVE = "ящик гидропоники",
		GENITIVE = "ящика гидропоники",
		DATIVE = "ящику гидропоники",
		ACCUSATIVE = "ящик гидропоники",
		INSTRUMENTAL = "ящиком гидропоники",
		PREPOSITIONAL = "ящике гидропоники",
	)

/obj/structure/closet/crate/hydroponics/prespawned
	//This exists so the prespawned hydro crates spawn with their contents.

// Do I need the definition above? Who knows!
/obj/structure/closet/crate/hydroponics/prespawned/populate_contents()
	new /obj/item/reagent_containers/cup/bucket(src)
	new /obj/item/reagent_containers/cup/bucket(src)
	new /obj/item/screwdriver(src)
	new /obj/item/screwdriver(src)
	new /obj/item/wrench(src)
	new /obj/item/wrench(src)
	new /obj/item/wirecutters(src)
	new /obj/item/wirecutters(src)
	new /obj/item/shovel/spade(src)
	new /obj/item/shovel/spade(src)
	new /obj/item/storage/box/beakers(src)
	new /obj/item/storage/box/beakers(src)
	new /obj/item/hand_labeler(src)
	new /obj/item/hand_labeler(src)

/obj/structure/closet/crate/sci
	name = "science crate"
	desc = "Ящик для поставок научному отделу."
	icon_state = "scicrate"

/obj/structure/closet/crate/sci/get_ru_names()
	return alist(
		NOMINATIVE = "научный ящик",
		GENITIVE = "научного ящика",
		DATIVE = "научному ящику",
		ACCUSATIVE = "научный ящик",
		INSTRUMENTAL = "научным ящиком",
		PREPOSITIONAL = "научном ящике",
	)

/obj/structure/closet/crate/engineering/electrical
	name = "electrical engineering crate"
	desc = "Ящик для перевозки электротехнического оборудования."
	icon_state = "electricalcrate"

/obj/structure/closet/crate/engineering/electrical/get_ru_names()
	return alist(
		NOMINATIVE = "ящик электротехника",
		GENITIVE = "ящика электротехника",
		DATIVE = "ящику электротехника",
		ACCUSATIVE = "ящик электротехника",
		INSTRUMENTAL = "ящиком электротехника",
		PREPOSITIONAL = "ящике электротехника",
	)

/obj/structure/closet/crate/tape/populate_contents()
	if(prob(10))
		new /obj/item/bikehorn/rubberducky(src)

//crates of gear in the free golem ship
/obj/structure/closet/crate/golemgear/populate_contents()
	new /obj/item/storage/backpack/industrial(src)
	new /obj/item/shovel(src)
	new /obj/item/pickaxe(src)
	new /obj/item/t_scanner/adv_mining_scanner/lesser(src)
	new /obj/item/storage/bag/ore(src)
	new /obj/item/clothing/glasses/meson(src)
	new /obj/item/card/id/golem(src)
	new /obj/item/flashlight/lantern(src)

//syndie crates by Furukai
/obj/structure/closet/crate/syndicate
	desc = "Похоже на собственность зловещей корпорации!"
	icon_state = "syndiecrate"
	material_drop = /obj/item/stack/sheet/mineral/plastitanium
