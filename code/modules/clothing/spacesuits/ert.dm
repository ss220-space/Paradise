
/obj/item/clothing/head/helmet/space/hardsuit/ert
	name = "emergency response team helmet"
	desc = "Бронированный шлем для работы в космосе."
	icon_state = "hardsuit0-ert_commander"
	item_state = "helm-command"
	item_color = "ert_commander"
	armor = list(melee = 45, bullet = 40, laser = 40, energy = 40, bomb = 25, bio = 100, fire = 100, acid = 80)
	resistance_flags = FIRE_PROOF
	var/obj/machinery/camera/portable/camera
	var/has_camera = TRUE
	strip_delay = 130

	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа ОБР",
		GENITIVE = "шлема ИКСа ОБР",
		DATIVE = "шлему ИКСа ОБР",
		ACCUSATIVE = "шлем ИКСа ОБР",
		INSTRUMENTAL = "шлемом ИКСа ОБР",
		PREPOSITIONAL = "шлеме ИКСа ОБР",
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/Initialize(mapload)
	. = ..()
	if(loc)
		var/mob/living/carbon/human/wearer = loc.loc	//loc is the hardsuit, so its loc is the wearer
		if(ishuman(wearer))
			register_camera(wearer)

/obj/item/clothing/head/helmet/space/hardsuit/ert/Destroy()
	QDEL_NULL(camera)
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/ert/attack_self(mob/user)
	if(camera || !has_camera)
		..(user)
	else
		register_camera(user)

/obj/item/clothing/head/helmet/space/hardsuit/ert/proc/register_camera(mob/wearer)
	if(camera || !has_camera)
		return
	camera = new(src, list("ERT"), wearer.name)
	GLOB.cameranet.removeCamera(camera)
	to_chat(wearer, span_notice("User scanned as [camera.c_tag]. Camera activated."))

/obj/item/clothing/head/helmet/space/hardsuit/ert/examine(mob/user)
	. = ..()
	if(in_range(user, src) && has_camera)
		. += span_notice("This helmet has a built-in camera. It's [camera ? "" : "in"]active.")

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 80, acid = 80)

/obj/item/clothing/suit/space/hardsuit/ert
	name = "emergency response team suit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню."
	icon_state = "ert_commander"
	item_state = "suit-command"
	w_class = WEIGHT_CLASS_NORMAL
	armor = list(melee = 45, bullet = 40, laser = 40, energy = 40, bomb = 25, bio = 100, fire = 100, acid = 80)
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/t_scanner, /obj/item/rcd, /obj/item/crowbar, \
	/obj/item/screwdriver, /obj/item/weldingtool, /obj/item/wirecutters, /obj/item/wrench, /obj/item/multitool, \
	/obj/item/radio, /obj/item/analyzer, /obj/item/gun, /obj/item/melee/baton, /obj/item/reagent_containers/spray/pepper, \
	/obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/restraints/handcuffs, /obj/item/melee/energy/sword/saber)
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert
	jetpack = /obj/item/tank/jetpack/suit
	strip_delay = 130
	slowdown = 0
	resistance_flags = FIRE_PROOF
	sprite_sheets = list(
		SPECIES_DRASK = 'icons/mob/clothing/species/drask/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

/obj/item/clothing/suit/space/hardsuit/ert/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС ОБР",
		GENITIVE = "ИКСа ОБР",
		DATIVE = "ИКСу ОБР",
		ACCUSATIVE = "ИКС ОБР",
		INSTRUMENTAL = "ИКСом ОБР",
		PREPOSITIONAL = "ИКСе ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/gamma
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 80, acid = 80)

//Commander
/obj/item/clothing/head/helmet/space/hardsuit/ert/commander
	name = "emergency response team commander helmet"
	desc = "Бронированный шлем для работы в космосе. Оснащён синими вставками."
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/commander/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа командира ОБР",
		GENITIVE = "шлема ИКСа командира ОБР",
		DATIVE = "шлему ИКСа командира ОБР",
		ACCUSATIVE = "шлем ИКСа командира ОБР",
		INSTRUMENTAL = "шлемом ИКСа командира ОБР",
		PREPOSITIONAL = "шлеме ИКСа командира ОБР",
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/commander
	name = "elite emergency response team commander helmet"
	icon_state = "hardsuit0-gammacommander"
	item_color = "gammacommander"

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/commander/get_ru_names()
	return alist(
		NOMINATIVE = "элитный шлем ИКСа командира ОБР",
		GENITIVE = "элитного шлема ИКСа командира ОБР",
		DATIVE = "элитному шлему ИКСа командира ОБР",
		ACCUSATIVE = "элитный шлем ИКСа командира ОБР",
		INSTRUMENTAL = "элитным шлемом ИКСа командира ОБР",
		PREPOSITIONAL = "элитном шлеме ИКСа командира ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/commander
	name = "emergency response team commander suit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Оснащён синими вставками."
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/commander

/obj/item/clothing/suit/space/hardsuit/ert/commander/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС командира ОБР",
		GENITIVE = "ИКСа командира ОБР",
		DATIVE = "ИКСу командира ОБР",
		ACCUSATIVE = "ИКС командира ОБР",
		INSTRUMENTAL = "ИКСом командира ОБР",
		PREPOSITIONAL = "ИКСе командира ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/gamma/commander
	name = "elite emergency response team commander suit"
	icon_state = "ert_gcommander"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/commander

/obj/item/clothing/suit/space/hardsuit/ert/gamma/commander/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС командира ОБР",
		GENITIVE = "элитного ИКСа командира ОБР",
		DATIVE = "элитному ИКСу командира ОБР",
		ACCUSATIVE = "элитный ИКС командира ОБР",
		INSTRUMENTAL = "элитным ИКСом командира ОБР",
		PREPOSITIONAL = "элитном ИКСе командира ОБР",
	)

//Security
/obj/item/clothing/head/helmet/space/hardsuit/ert/security
	name = "emergency response team security helmet"
	desc = "Бронированный шлем для работы в космосе. Оснащён красными вставками."
	icon_state = "hardsuit0-ert_security"
	item_state = "syndicate-helm-black-red"
	item_color = "ert_security"

/obj/item/clothing/head/helmet/space/hardsuit/ert/security/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа бойца ОБР",
		GENITIVE = "шлема ИКСа бойца ОБР",
		DATIVE = "шлему ИКСа бойца ОБР",
		ACCUSATIVE = "шлем ИКСа бойца ОБР",
		INSTRUMENTAL = "шлемом ИКСа бойца ОБР",
		PREPOSITIONAL = "шлеме ИКСа бойца ОБР",
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/security
	name = "elite emergency response team security helmet"
	icon_state = "hardsuit0-gammasecurity"
	item_color = "gammasecurity"

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/security/get_ru_names()
	return alist(
		NOMINATIVE = "элитный шлем ИКСа бойца ОБР",
		GENITIVE = "элитного шлема ИКСа бойца ОБР",
		DATIVE = "элитному шлему ИКСа бойца ОБР",
		ACCUSATIVE = "элитный шлем ИКСа бойца ОБР",
		INSTRUMENTAL = "элитным шлемом ИКСа бойца ОБР",
		PREPOSITIONAL = "элитном шлеме ИКСа бойца ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/security
	name = "emergency response team security suit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Оснащён красными вставками."
	icon_state = "ert_security"
	item_state = "syndicate-black-red"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/security

/obj/item/clothing/suit/space/hardsuit/ert/security/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС бойца ОБР",
		GENITIVE = "ИКСа бойца ОБР",
		DATIVE = "ИКСу бойца ОБР",
		ACCUSATIVE = "ИКС бойца ОБР",
		INSTRUMENTAL = "ИКСом бойца ОБР",
		PREPOSITIONAL = "ИКСе бойца ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/gamma/security
	name = "elite emergency response team security suit"
	icon_state = "ert_gsecurity"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/security

/obj/item/clothing/suit/space/hardsuit/ert/gamma/security/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС бойца ОБР",
		GENITIVE = "элитного ИКСа бойца ОБР",
		DATIVE = "элитному ИКСу бойца ОБР",
		ACCUSATIVE = "элитный ИКС бойца ОБР",
		INSTRUMENTAL = "элитным ИКСом бойца ОБР",
		PREPOSITIONAL = "элитном ИКСе бойца ОБР",
	)

//Engineer
/obj/item/clothing/head/helmet/space/hardsuit/ert/engineer
	name = "emergency response team engineer helmet"
	desc = "Бронированный шлем для работы в космосе. Оснащён жёлтыми вставками."
	icon_state = "hardsuit0-ert_engineer"
	item_state = "helm-orange"
	item_color = "ert_engineer"

/obj/item/clothing/head/helmet/space/hardsuit/ert/engineer/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа инженера ОБР",
		GENITIVE = "шлема ИКСа инженера ОБР",
		DATIVE = "шлему ИКСа инженера ОБР",
		ACCUSATIVE = "шлем ИКСа инженера ОБР",
		INSTRUMENTAL = "шлемом ИКСа инженера ОБР",
		PREPOSITIONAL = "шлеме ИКСа инженера ОБР",
	)

//Engineer
/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/engineer
	name = "elite emergency response team engineer helmet"
	icon_state = "hardsuit0-gammaengineer"
	item_color = "gammaengineer"

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/engineer/get_ru_names()
	return alist(
		NOMINATIVE = "элитный шлем ИКСа инженера ОБР",
		GENITIVE = "элитного шлема ИКСа инженера ОБР",
		DATIVE = "элитному шлему ИКСа инженера ОБР",
		ACCUSATIVE = "элитный шлем ИКСа инженера ОБР",
		INSTRUMENTAL = "элитным шлемом ИКСа инженера ОБР",
		PREPOSITIONAL = "элитном шлеме ИКСа инженера ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/engineer
	name = "emergency response team engineer suit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Оснащён жёлтыми вставками."
	icon_state = "ert_engineer"
	item_state = "suit-orange"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/engineer

/obj/item/clothing/suit/space/hardsuit/ert/engineer/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС инженера ОБР",
		GENITIVE = "ИКСа инженера ОБР",
		DATIVE = "ИКСу инженера ОБР",
		ACCUSATIVE = "ИКС инженера ОБР",
		INSTRUMENTAL = "ИКСом инженера ОБР",
		PREPOSITIONAL = "ИКСе инженера ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/gamma/engineer
	name = "elite emergency response team engineer suit"
	icon_state = "ert_gengineer"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/engineer

/obj/item/clothing/suit/space/hardsuit/ert/gamma/engineer/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС инженера ОБР",
		GENITIVE = "элитного ИКСа инженера ОБР",
		DATIVE = "элитному ИКСу инженера ОБР",
		ACCUSATIVE = "элитный ИКС инженера ОБР",
		INSTRUMENTAL = "элитным ИКСом инженера ОБР",
		PREPOSITIONAL = "элитном ИКСе инженера ОБР",
	)

//Medical
/obj/item/clothing/head/helmet/space/hardsuit/ert/medical
	name = "emergency response team medical helmet"
	desc = "Бронированный шлем для работы в космосе. Оснащён белыми вставками."
	icon_state = "hardsuit0-ert_medical"
	item_color = "ert_medical"

/obj/item/clothing/head/helmet/space/hardsuit/ert/medical/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа медика ОБР",
		GENITIVE = "шлема ИКСа медика ОБР",
		DATIVE = "шлему ИКСа медика ОБР",
		ACCUSATIVE = "шлем ИКСа медика ОБР",
		INSTRUMENTAL = "шлемом ИКСа медика ОБР",
		PREPOSITIONAL = "шлеме ИКСа медика ОБР",
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/medical
	name = "elite emergency response team medical helmet"
	icon_state = "hardsuit0-gammamedical"
	item_color = "gammamedical"

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/medical/get_ru_names()
	return alist(
		NOMINATIVE = "элитный шлем ИКСа медика ОБР",
		GENITIVE = "элитного шлема ИКСа медика ОБР",
		DATIVE = "элитному шлему ИКСа медика ОБР",
		ACCUSATIVE = "элитный шлем ИКСа медика ОБР",
		INSTRUMENTAL = "элитным шлемом ИКСа медика ОБР",
		PREPOSITIONAL = "элитном шлеме ИКСа медика ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/medical
	name = "emergency response team medical suit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Оснащён белыми вставками."
	icon_state = "ert_medical"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/medical

/obj/item/clothing/suit/space/hardsuit/ert/medical/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС медика ОБР",
		GENITIVE = "ИКСа медика ОБР",
		DATIVE = "ИКСу медика ОБР",
		ACCUSATIVE = "ИКС медика ОБР",
		INSTRUMENTAL = "ИКСом медика ОБР",
		PREPOSITIONAL = "ИКСе медика ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/gamma/medical
	name = "elite emergency response team medical suit"
	icon_state = "ert_gmedical"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/medical

/obj/item/clothing/suit/space/hardsuit/ert/gamma/medical/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС медика ОБР",
		GENITIVE = "элитного ИКСа медика ОБР",
		DATIVE = "элитному ИКСу медика ОБР",
		ACCUSATIVE = "элитный ИКС медика ОБР",
		INSTRUMENTAL = "элитным ИКСом медика ОБР",
		PREPOSITIONAL = "элитном ИКСе медика ОБР",
	)

//Janitor
/obj/item/clothing/head/helmet/space/hardsuit/ert/janitor
	name = "emergency response team janitor helmet"
	desc = "Бронированный шлем для работы в космосе. Оснащён фиолетовыми вставками."
	icon_state = "hardsuit0-ert_janitor"
	item_color = "ert_janitor"

/obj/item/clothing/head/helmet/space/hardsuit/ert/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа уборщика ОБР",
		GENITIVE = "шлема ИКСа уборщика ОБР",
		DATIVE = "шлему ИКСа уборщика ОБР",
		ACCUSATIVE = "шлем ИКСа уборщика ОБР",
		INSTRUMENTAL = "шлемом ИКСа уборщика ОБР",
		PREPOSITIONAL = "шлеме ИКСа уборщика ОБР",
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/janitor
	name = "elite emergency response team janitor helmet"
	icon_state = "hardsuit0-gammajanitor"
	item_color = "gammajanitor"

/obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "элитный шлем ИКСа уборщика ОБР",
		GENITIVE = "элитного шлема ИКСа уборщика ОБР",
		DATIVE = "элитному шлему ИКСа уборщика ОБР",
		ACCUSATIVE = "элитный шлем ИКСа уборщика ОБР",
		INSTRUMENTAL = "элитным шлемом ИКСа уборщика ОБР",
		PREPOSITIONAL = "элитном шлеме ИКСа уборщика ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/janitor
	name = "emergency response team janitor suit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Оснащён фиолетовыми вставками."
	icon_state = "ert_janitor"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/janitor

/obj/item/clothing/suit/space/hardsuit/ert/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС уборщика ОБР",
		GENITIVE = "ИКСа уборщика ОБР",
		DATIVE = "ИКСу уборщика ОБР",
		ACCUSATIVE = "ИКС уборщика ОБР",
		INSTRUMENTAL = "ИКСом уборщика ОБР",
		PREPOSITIONAL = "ИКСе уборщика ОБР",
	)

/obj/item/clothing/suit/space/hardsuit/ert/gamma/janitor
	name = "elite emergency response team janitor suit"
	icon_state = "ert_gjanitor"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/gamma/janitor

/obj/item/clothing/suit/space/hardsuit/ert/gamma/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "элитный ИКС уборщика ОБР",
		GENITIVE = "элитного ИКСа уборщика ОБР",
		DATIVE = "элитному ИКСу уборщика ОБР",
		ACCUSATIVE = "элитный ИКС уборщика ОБР",
		INSTRUMENTAL = "элитным ИКСом уборщика ОБР",
		PREPOSITIONAL = "элитном ИКСе уборщика ОБР",
	)

//Paranormal
/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal
	name = "paranormal response unit helmet"
	desc = "Шлем, который носят специалисты по борьбе с паранормальными угрозами."
	icon_state = "hardsuit0-ert_paranormal"
	item_color = "ert_paranormal"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	actions_types = null
	has_camera = FALSE
	sprite_sheets = list(
		SPECIES_GREY = 'icons/mob/clothing/species/grey/helmet.dmi',
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/helmet.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/helmet.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/helmet.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа отряда паранормального реагирования",
		GENITIVE = "шлема ИКСа отряда паранормального реагирования",
		DATIVE = "шлему ИКСа отряда паранормального реагирования",
		ACCUSATIVE = "шлем ИКСа отряда паранормального реагирования",
		INSTRUMENTAL = "шлемом ИКСа отряда паранормального реагирования",
		PREPOSITIONAL = "шлеме ИКСа отряда паранормального реагирования",
	)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal
	name = "paranormal response team suit"
	desc = "В этот ИКС встроены мощные обереги от всевозможных паранормальных угроз."
	icon_state = "hardsuit-paranormal"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal
	jetpack = null
	sprite_sheets = list(
		SPECIES_TAJARAN = 'icons/mob/clothing/species/tajaran/suit.dmi',
		SPECIES_UNATHI = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_BASIC = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_ASHWALKER_SHAMAN = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_DRACONOID = 'icons/mob/clothing/species/unathi/suit.dmi',
		SPECIES_VOX = 'icons/mob/clothing/species/vox/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)
	allowed = list(/obj/item/nullrod/claymore, /obj/item/storage/belt/claymore, /obj/item/gun/energy,/obj/item/reagent_containers/spray/pepper,/obj/item/gun/projectile,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/flashlight/seclite,/obj/item/kitchen/knife/combat)
	hide_tail_by_species = list(SPECIES_TAJARAN, SPECIES_UNATHI, SPECIES_ASHWALKER_BASIC, SPECIES_ASHWALKER_SHAMAN, SPECIES_DRACONOID, SPECIES_VOX, SPECIES_VULPKANIN)
	var/obj/item/nullrod/inner_nullrod

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС отряда паранормального реагирования",
		GENITIVE = "ИКСа отряда паранормального реагирования",
		DATIVE = "ИКСу отряда паранормального реагирования",
		ACCUSATIVE = "ИКС отряда паранормального реагирования",
		INSTRUMENTAL = "ИКСом отряда паранормального реагирования",
		PREPOSITIONAL = "ИКСе отряда паранормального реагирования",
	)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/Initialize(mapload)
	. = ..()
	inner_nullrod = new /obj/item/nullrod(src)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/Destroy()
	QDEL_NULL(inner_nullrod)
	return ..()

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor
	name = "inquisitor's helmet"
	icon_state = "hardsuit0-inquisitor"
	item_color = "inquisitor"
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 80, acid = 80)

/obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа инквизитора",
		GENITIVE = "шлема ИКСа инквизитора",
		DATIVE = "шлему ИКСа инквизитора",
		ACCUSATIVE = "шлем ИКСа инквизитора",
		INSTRUMENTAL = "шлемом ИКСа инквизитора",
		PREPOSITIONAL = "шлеме ИКСа инквизитора",
	)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/inquisitor
	name = "inquisitor's hardsuit"
	icon_state = "hardsuit-inquisitor"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/paranormal/inquisitor
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 80, acid = 80)

/obj/item/clothing/suit/space/hardsuit/ert/paranormal/inquisitor/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС инквизитора",
		GENITIVE = "ИКСа инквизитора",
		DATIVE = "ИКСу инквизитора",
		ACCUSATIVE = "ИКС инквизитора",
		INSTRUMENTAL = "ИКСом инквизитора",
		PREPOSITIONAL = "ИКСе инквизитора",
	)

// Solgov

/obj/item/clothing/head/helmet/space/hardsuit/ert/solgov
	name = "Trans-Solar Federation Specops Marine helmet"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	desc = "Бронированный шлем для работы в космосе. Используется морской пехотой Транс-Солнечной Федерации."
	icon_state = "hardsuit0-solgovmarine"
	item_state = "hardsuit0-solgovmarine"
	item_color = "solgovmarine"
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 100, acid = 50)

/obj/item/clothing/head/helmet/space/hardsuit/ert/solgov/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа спецназа Транс-Солнечной Федерации",
		GENITIVE = "шлема ИКСа спецназа Транс-Солнечной Федерации",
		DATIVE = "шлему ИКСа спецназа Транс-Солнечной Федерации",
		ACCUSATIVE = "шлем ИКСа спецназа Транс-Солнечной Федерации",
		INSTRUMENTAL = "шлемом ИКСа спецназа Транс-Солнечной Федерации",
		PREPOSITIONAL = "шлеме ИКСа спецназа Транс-Солнечной Федерации",
	)

/obj/item/clothing/suit/space/hardsuit/ert/solgov
	name = "Trans-Solar Federation Specops Marine hardsuit"
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Используется морской пехотой Транс-Солнечной Федерации."
	icon_state = "ert_solgov_marine"
	item_state = "ert_solgov_marine"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/solgov
	species_restricted = list(SPECIES_HUMAN, SPECIES_SLIMEPERSON, SPECIES_SKELETON, SPECIES_NUCLEATION, SPECIES_MACHINEPERSON)
	armor = list(melee = 65, bullet = 50, laser = 50, energy = 50, bomb = 50, bio = 100, fire = 100, acid = 50)

/obj/item/clothing/suit/space/hardsuit/ert/solgov/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС спецназа Транс-Солнечной Федерации",
		GENITIVE = "ИКСа спецназа Транс-Солнечной Федерации",
		DATIVE = "ИКСу спецназа Транс-Солнечной Федерации",
		ACCUSATIVE = "ИКС спецназа Транс-Солнечной Федерации",
		INSTRUMENTAL = "ИКСом спецназа Транс-Солнечной Федерации",
		PREPOSITIONAL = "ИКСе спецназа Транс-Солнечной Федерации",
	)

/obj/item/clothing/head/helmet/space/hardsuit/ert/solgov/command
	name = "Trans-Solar Federation Specops Lieutenant helmet"
	desc = "Бронированный шлем для работы в космосе. Золотые вставки обозначают звание лейтенанта морской пехоты Транс-Солнечной Федерации."
	icon_state = "hardsuit0-solgovcommand"
	item_state = "hardsuit0-solgovcommand"
	item_color = "solgovcommand"

/obj/item/clothing/head/helmet/space/hardsuit/ert/solgov/command/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
		GENITIVE = "шлема ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
		DATIVE = "шлему ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
		ACCUSATIVE = "шлем ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
		INSTRUMENTAL = "шлемом ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
		PREPOSITIONAL = "шлеме ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
	)

/obj/item/clothing/suit/space/hardsuit/ert/solgov/command
	name = "Trans-Solar Federation Specops Lieutenant hardsuit"
	desc = "Бронированный ИКС для работы в космосе, устойчивый к огню. Золотые вставки обозначают звание лейтенанта морской пехоты Транс-Солнечной Федерации."
	icon_state = "ert_solgov_command"
	item_state = "ert_solgov_command"
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/ert/solgov/command

	//Deathsquad hardsuit

/obj/item/clothing/suit/space/hardsuit/ert/solgov/command/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС лейтенанта спецназа Транс-Солнечной Федерации",
		GENITIVE = "ИКСа лейтенанта спецназа Транс-Солнечной Федерации",
		DATIVE = "ИКСу лейтенанта спецназа Транс-Солнечной Федерации",
		ACCUSATIVE = "ИКС лейтенанта спецназа Транс-Солнечной Федерации",
		INSTRUMENTAL = "ИКСом лейтенанта спецназа Транс-Солнечной Федерации",
		PREPOSITIONAL = "ИКСе лейтенанта спецназа Транс-Солнечной Федерации",
	)
/obj/item/clothing/head/helmet/space/hardsuit/deathsquad
	name = "deathsquad helmet"
	desc = "Это не красная краска. Это настоящая кровь."
	icon_state = "deathsquad"
	item_state = "deathsquad"
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 10, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	vision_flags = SEE_MOBS
	actions_types = null
	lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE //don't render darkness while wearing these
	see_in_dark = 8
	HUDType = MEDHUD
	strip_delay = 130
	sprite_sheets = list(
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/helmet.dmi',
	)

/obj/item/clothing/head/helmet/space/hardsuit/deathsquad/get_ru_names()
	return alist(
		NOMINATIVE = "шлем ИКСа отряда смерти",
		GENITIVE = "шлема ИКСа отряда смерти",
		DATIVE = "шлему ИКСа отряда смерти",
		ACCUSATIVE = "шлем ИКСа отряда смерти",
		INSTRUMENTAL = "шлемом ИКСа отряда смерти",
		PREPOSITIONAL = "шлеме ИКСа отряда смерти",
	)

/obj/item/clothing/head/helmet/space/hardsuit/deathsquad/update_icon_state()
	return

/obj/item/clothing/suit/space/hardsuit/deathsquad
	name = "deathsquad suit"
	desc = "Современный тяжёлый бронированный ИКС, защищающий от большинства видов повреждений."
	icon_state = "deathsquad"
	item_state = "swat_suit"
	allowed = list(/obj/item/gun,/obj/item/ammo_box,/obj/item/ammo_casing,/obj/item/melee/baton,/obj/item/restraints/handcuffs,/obj/item/tank/internals,/obj/item/kitchen/knife/combat)
	armor = list(MELEE = 80, BULLET = 80, LASER = 50, ENERGY = 10, BOMB = 100, BIO = 100, FIRE = 100, ACID = 100)
	flags_inv = HIDESHOES|HIDEJUMPSUIT|HIDETAIL
	max_heat_protection_temperature = FIRE_IMMUNITY_MAX_TEMP_PROTECT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	helmettype = /obj/item/clothing/head/helmet/space/hardsuit/deathsquad
	jetpack = /obj/item/tank/jetpack/suit
	strip_delay = 130
	slowdown = 0
	dog_fashion = /datum/dog_fashion/back/deathsquad

	sprite_sheets = list(
		SPECIES_MONKEY = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_FARWA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_WOLPIN = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_NEARA = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_STOK = 'icons/mob/clothing/species/monkey/suit.dmi',
		SPECIES_VULPKANIN = 'icons/mob/clothing/species/vulpkanin/suit.dmi',
	)

	taser_proof = /obj/item/hardsuit_taser_proof/ert_locked

/obj/item/clothing/suit/space/hardsuit/deathsquad/get_ru_names()
	return alist(
		NOMINATIVE = "ИКС отряда смерти",
		GENITIVE = "ИКСа отряда смерти",
		DATIVE = "ИКСу отряда смерти",
		ACCUSATIVE = "ИКС отряда смерти",
		INSTRUMENTAL = "ИКСом отряда смерти",
		PREPOSITIONAL = "ИКСе отряда смерти",
	)

/obj/item/clothing/suit/space/hardsuit/deathsquad/update_icon_state()
	return

/obj/item/clothing/suit/space/ert_eva_amber
	name = "ERT Amber Spacesuit"
	icon_state = "ert_eva_amber"
	item_state = "ert_evasuit"
	desc = "Лёгкий скафандр для защиты от космического вакуума во время миротворческих миссий."
	w_class = WEIGHT_CLASS_NORMAL
	armor = list(melee = 20, bullet = 20, laser = 20, energy = 15, bomb = 10, bio = 100, fire = 50, acid = 65)
	allowed = list(/obj/item/flashlight, /obj/item/tank/internals, /obj/item/t_scanner, /obj/item/rcd, /obj/item/crowbar, \
	/obj/item/screwdriver, /obj/item/weldingtool, /obj/item/wirecutters, /obj/item/wrench, /obj/item/multitool, \
	/obj/item/radio, /obj/item/analyzer, /obj/item/gun, /obj/item/melee/baton, /obj/item/reagent_containers/spray/pepper, \
	/obj/item/ammo_box, /obj/item/ammo_casing, /obj/item/restraints/handcuffs)
	strip_delay = 130
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form", SPECIES_VOX)

/obj/item/clothing/suit/space/ert_eva_amber/get_ru_names()
	return alist(
		NOMINATIVE = "аварийный скафандр ОБР \"Янтарь\"",
		GENITIVE = "аварийного скафандра ОБР \"Янтарь\"",
		DATIVE = "аварийному скафандру ОБР \"Янтарь\"",
		ACCUSATIVE = "аварийный скафандр ОБР \"Янтарь\"",
		INSTRUMENTAL = "аварийным скафандром ОБР \"Янтарь\"",
		PREPOSITIONAL = "аварийном скафандре ОБР \"Янтарь\"",
	)

/obj/item/clothing/head/helmet/space/ert_eva_amber
	name = "ERT Amber Space helmet"
	icon_state = "ert_eva_amber"
	item_state = "ert_eva_helmet"
	desc = "Лёгкий шлем для защиты от космического вакуума во время миссии. Внутри есть активируемая камера."
	flags_inv = HIDEMASK|HIDEHEADSETS|HIDEGLASSES
	armor = list(melee = 20, bullet = 20, laser = 20, energy = 15, bomb = 10, bio = 100, fire = 50, acid = 65)
	flash_protect = FLASH_PROTECTION_NONE
	var/obj/machinery/camera/portable/camera
	var/has_camera = TRUE
	species_restricted = list("exclude", SPECIES_WRYN, "lesser form", SPECIES_VOX)

/obj/item/clothing/head/helmet/space/ert_eva_amber/get_ru_names()
	return alist(
		NOMINATIVE = "аварийный шлем ОБР \"Янтарь\"",
		GENITIVE = "аварийного шлема ОБР \"Янтарь\"",
		DATIVE = "аварийному шлему ОБР \"Янтарь\"",
		ACCUSATIVE = "аварийный шлем ОБР \"Янтарь\"",
		INSTRUMENTAL = "аварийным шлемом ОБР \"Янтарь\"",
		PREPOSITIONAL = "аварийном шлеме ОБР \"Янтарь\"",
	)

/obj/item/clothing/head/helmet/space/ert_eva_amber/Initialize(mapload)
	. = ..()
	if(loc)
		var/mob/living/carbon/human/wearer = loc.loc	//loc is the hardsuit, so its loc is the wearer
		if(ishuman(wearer))
			register_camera(wearer)

/obj/item/clothing/head/helmet/space/ert_eva_amber/attack_self(mob/user)
	if(camera || !has_camera)
		..(user)
	else
		register_camera(user)

/obj/item/clothing/head/helmet/space/ert_eva_amber/proc/register_camera(mob/wearer)
	if(camera || !has_camera)
		return
	camera = new(src, list("ERT"), wearer.name)
	GLOB.cameranet.removeCamera(camera)
	to_chat(wearer, span_notice("User scanned as [camera.c_tag]. Camera activated."))

/obj/item/clothing/head/helmet/space/ert_eva_amber/examine(mob/user)
	. = ..()
	if(in_range(user, src) && has_camera)
		. += span_notice("This helmet has a built-in camera. It's [camera ? "" : "in"]active.")
