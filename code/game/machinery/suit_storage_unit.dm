// SUIT STORAGE UNIT /////////////////
/obj/machinery/suit_storage_unit
	name = "suit storage unit"
	desc = "Промышленный шкаф \"U-Stor-It Storage\" для хранения скафандров любых типов. Встроенное оборудование позволяет дезинфицировать содержимое ультрафиолетом."
	icon = 'icons/obj/machines/suit_storage.dmi'
	icon_state = "classic"
	base_icon_state = "classic"
	anchored = TRUE
	density = TRUE
	max_integrity = 250
	interaction_flags_mouse_drop = NEED_DEXTERITY
	var/obj/item/clothing/suit/space/suit = null
	var/obj/item/clothing/head/helmet/space/helmet = null
	var/obj/item/clothing/mask/mask = null
	var/obj/item/clothing/shoes/magboots/magboots = null
	var/obj/item/storage = null

	var/helmet_type = null
	var/suit_type = null
	var/mask_type = null
	var/magboots_type = null
	var/storage_type = null
	/// This variable acts for replacing modsuits with hardsuits with station trait
	var/hardsuit_type = null

	var/controls_inside = FALSE
	var/locked = FALSE
	var/safeties = TRUE
	var/broken = FALSE
	var/shocked = FALSE//is it shocking anyone that touches it?
	req_access = list()	//the ID needed if ID lock is enabled
	var/datum/wires/suitstorage/wires = null

	var/uv = FALSE
	var/uv_super = FALSE
	var/uv_cycles = 6
	var/message_cooldown
	var/breakout_time = 300

	//abstract these onto machinery eventually
	var/state_open = FALSE
	var/list/occupant_typecache //if set, turned into typecache in Initialize, other wise, defaults to mob/living typecache
	var/atom/movable/occupant = null

	/// Power contributed by this machine to charge the mod suits cell
	var/base_charge_rate = SUIT_STORAGE_CHARGE_MOD

/obj/machinery/suit_storage_unit/get_ru_names_cached()
	if(name != initial(name) && !length(ru_names))
		return null
	return ..()

/obj/machinery/suit_storage_unit/get_ru_names()
	if(initial(name) != /obj/machinery/suit_storage_unit::name)
		return alist()
	return alist(
		NOMINATIVE = "шкаф для скафандра",
		GENITIVE = "шкафа для скафандра",
		DATIVE = "шкафу для скафандра",
		ACCUSATIVE = "шкаф для скафандра",
		INSTRUMENTAL = "шкафом для скафандра",
		PREPOSITIONAL = "шкафе для скафандра",
	)

/obj/machinery/suit_storage_unit/standard_unit
	suit_type    = /obj/item/clothing/suit/space/eva
	helmet_type  = /obj/item/clothing/head/helmet/space/eva
	mask_type    = /obj/item/clothing/mask/breath

/obj/machinery/suit_storage_unit/standard_unit/ertamber
	name = "ERT Amber storage unit"
	suit_type    = /obj/item/clothing/suit/space/ert_eva_amber
	helmet_type  = /obj/item/clothing/head/helmet/space/ert_eva_amber
	mask_type    = /obj/item/clothing/mask/gas/sechailer
	storage_type = /obj/item/tank/internals/oxygen/red

/obj/machinery/suit_storage_unit/standard_unit/ertamber/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра ОБР \"Янтарь\"",
		GENITIVE = "шкафа для скафандра ОБР \"Янтарь\"",
		DATIVE = "шкафу для скафандра ОБР \"Янтарь\"",
		ACCUSATIVE = "шкаф для скафандра ОБР \"Янтарь\"",
		INSTRUMENTAL = "шкафом для скафандра ОБР \"Янтарь\"",
		PREPOSITIONAL = "шкафе для скафандра ОБР \"Янтарь\"",
	)

/obj/machinery/suit_storage_unit/captain
	name = "captain's suit storage unit"
	desc = "Промышленный шкаф \"U-Stor-It Storage\" для хранения скафандров всех типов. Встроенное оборудование позволяет обеззараживать содержимое с помощью ультрафиолетового излучения. Этот шкаф выглядит довольно роскошно."
	suit_type    = /obj/item/mod/control/pre_equipped/magnate
	mask_type    = /obj/item/clothing/mask/gas
	magboots_type = /obj/item/clothing/shoes/magboots/security/captain
	storage_type = /obj/item/tank/internals/oxygen
	req_access = list(ACCESS_CAPTAIN)

/obj/machinery/suit_storage_unit/captain/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра капитана",
		GENITIVE = "шкафа для скафандра капитана",
		DATIVE = "шкафу для скафандра капитана",
		ACCUSATIVE = "шкаф для скафандра капитана",
		INSTRUMENTAL = "шкафом для скафандра капитана",
		PREPOSITIONAL = "шкафе для скафандра капитана",
	)

/obj/machinery/suit_storage_unit/engine
	name = "engineering suit storage unit"
	suit_type    = /obj/item/mod/control/pre_equipped/engineering
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/engine
	mask_type    = /obj/item/clothing/mask/breath
	magboots_type = /obj/item/clothing/shoes/magboots
	req_access = list(ACCESS_ENGINE_EQUIP)

/obj/machinery/suit_storage_unit/engine/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для инженерного скафандра",
		GENITIVE = "шкафа для инженерного скафандра",
		DATIVE = "шкафу для инженерного скафандра",
		ACCUSATIVE = "шкаф для инженерного скафандра",
		INSTRUMENTAL = "шкафом для инженерного скафандра",
		PREPOSITIONAL = "шкафе для инженерного скафандра",
	)

/obj/machinery/suit_storage_unit/ce
	name = "chief engineer's suit storage unit"
	suit_type    = /obj/item/mod/control/pre_equipped/advanced
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/engine/elite
	storage_type = /obj/item/tank/internals/oxygen
	mask_type    = /obj/item/clothing/mask/gas
	magboots_type = /obj/item/clothing/shoes/magboots/advance
	req_access = list(ACCESS_CE)

/obj/machinery/suit_storage_unit/ce/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра главного инженера",
		GENITIVE = "шкафа для скафандра главного инженера",
		DATIVE = "шкафу для скафандра главного инженера",
		ACCUSATIVE = "шкаф для скафандра главного инженера",
		INSTRUMENTAL = "шкафом для скафандра главного инженера",
		PREPOSITIONAL = "шкафе для скафандра главного инженера",
	)

/obj/machinery/suit_storage_unit/security
	name = "security suit storage unit"
	suit_type    = /obj/item/mod/control/pre_equipped/security
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/security
	mask_type    = /obj/item/clothing/mask/gas/sechailer
	storage_type = /obj/item/tank/internals/oxygen
	magboots_type = /obj/item/clothing/shoes/magboots/security
	req_access = list(ACCESS_SECURITY)

/obj/machinery/suit_storage_unit/security/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра СБ",
		GENITIVE = "шкафа для скафандра СБ",
		DATIVE = "шкафу для скафандра СБ",
		ACCUSATIVE = "шкаф для скафандра СБ",
		INSTRUMENTAL = "шкафом для скафандра СБ",
		PREPOSITIONAL = "шкафе для скафандра СБ",
	)

/obj/machinery/suit_storage_unit/security/hos
	name = "head of security suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/safeguard_mk_two
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/security/hos
	req_access = list(ACCESS_HOS)

/obj/machinery/suit_storage_unit/security/hos/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра главы службы безопасности",
		GENITIVE = "шкафа для скафандра главы службы безопасности",
		DATIVE = "шкафу для скафандра главы службы безопасности",
		ACCUSATIVE = "шкаф для скафандра главы службы безопасности",
		INSTRUMENTAL = "шкафом для скафандра главы службы безопасности",
		PREPOSITIONAL = "шкафе для скафандра главы службы безопасности",
	)

/obj/machinery/suit_storage_unit/security/warden
	name = "warden's suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/safeguard_mk_one
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/security/warden
	req_access = list(ACCESS_ARMORY)

/obj/machinery/suit_storage_unit/security/warden/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра смотрителя",
		GENITIVE = "шкафа для скафандра смотрителя",
		DATIVE = "шкафу для скафандра смотрителя",
		ACCUSATIVE = "шкаф для скафандра смотрителя",
		INSTRUMENTAL = "шкафом для скафандра смотрителя",
		PREPOSITIONAL = "шкафе для скафандра смотрителя",
	)

/obj/machinery/suit_storage_unit/security/pod_pilot
	name = "pilot's suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/brig_pilot
	req_access = list(ACCESS_PILOT)

/obj/machinery/suit_storage_unit/security/pod_pilot/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра пилота СБ",
		GENITIVE = "шкафа для скафандра пилота СБ",
		DATIVE = "шкафу для скафандра пилота СБ",
		ACCUSATIVE = "шкаф для скафандра пилота СБ",
		INSTRUMENTAL = "шкафом для скафандра пилота СБ",
		PREPOSITIONAL = "шкафе для скафандра пилота СБ",
	)

/obj/machinery/suit_storage_unit/brigmed
	name = "brig physician suit storage unit"
	suit_type    = /obj/item/mod/control/pre_equipped/brigmed
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/security/brigmed
	mask_type    = /obj/item/clothing/mask/gas/sechailer
	storage_type = /obj/item/tank/jetpack/oxygen
	magboots_type = /obj/item/clothing/shoes/magboots/security

/obj/machinery/suit_storage_unit/brigmed/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра бриг-медика",
		GENITIVE = "шкафа для скафандра бриг-медика",
		DATIVE = "шкафу для скафандра бриг-медика",
		ACCUSATIVE = "шкаф для скафандра бриг-медика",
		INSTRUMENTAL = "шкафом для скафандра бриг-медика",
		PREPOSITIONAL = "шкафе для скафандра бриг-медика",
	)

/obj/machinery/suit_storage_unit/atmos
	name = "atmospherics suit storage unit"
	suit_type    = /obj/item/mod/control/pre_equipped/atmospheric
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/engine/atmos
	mask_type    = /obj/item/clothing/mask/gas
	magboots_type = /obj/item/clothing/shoes/magboots/atmos
	req_access = list(ACCESS_ATMOSPHERICS)

/obj/machinery/suit_storage_unit/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра атмосферного специалиста",
		GENITIVE = "шкафа для скафандра атмосферного специалиста",
		DATIVE = "шкафу для скафандра атмосферного специалиста",
		ACCUSATIVE = "шкаф для скафандра атмосферного специалиста",
		INSTRUMENTAL = "шкафом для скафандра атмосферного специалиста",
		PREPOSITIONAL = "шкафе для скафандра атмосферного специалиста",
	)

/obj/machinery/suit_storage_unit/mining
	name = "mining suit storage unit"
	suit_type    = /obj/item/mod/control/pre_equipped/mining/asteroid
	mask_type    = /obj/item/clothing/mask/breath
	req_access = list(ACCESS_MINING_STATION)

/obj/machinery/suit_storage_unit/mining/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для шахтёрского скафандра",
		GENITIVE = "шкафа для шахтёрского скафандра",
		DATIVE = "шкафу для шахтёрского скафандра",
		ACCUSATIVE = "шкаф для шахтёрского скафандра",
		INSTRUMENTAL = "шкафом для шахтёрского скафандра",
		PREPOSITIONAL = "шкафе для шахтёрского скафандра",
	)

/obj/machinery/suit_storage_unit/lavaland
	name = "mining suit storage unit"
	suit_type = /obj/item/clothing/suit/hooded/explorer
	mask_type = /obj/item/clothing/mask/gas/explorer
	storage_type = /obj/item/gps/mining
	req_access = list(ACCESS_MINING_STATION)

/obj/machinery/suit_storage_unit/lavaland/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для шахтёрского скафандра",
		GENITIVE = "шкафа для шахтёрского скафандра",
		DATIVE = "шкафу для шахтёрского скафандра",
		ACCUSATIVE = "шкаф для шахтёрского скафандра",
		INSTRUMENTAL = "шкафом для шахтёрского скафандра",
		PREPOSITIONAL = "шкафе для шахтёрского скафандра",
	)

/obj/machinery/suit_storage_unit/mining_medic
	name = "mining medical suit storage unit"
	suit_type = /obj/item/clothing/suit/hooded/explorer/mining
	mask_type = /obj/item/clothing/mask/gas/mining_medic
	storage_type = /obj/item/gps/mining
	req_access = list(ACCESS_MEDICAL)

/obj/machinery/suit_storage_unit/mining_medic/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра шахтёрского врача",
		GENITIVE = "шкафа для скафандра шахтёрского врача",
		DATIVE = "шкафу для скафандра шахтёрского врача",
		ACCUSATIVE = "шкаф для скафандра шахтёрского врача",
		INSTRUMENTAL = "шкафом для скафандра шахтёрского врача",
		PREPOSITIONAL = "шкафе для скафандра шахтёрского врача",
	)

/obj/machinery/suit_storage_unit/cmo
	name = "CMO suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/rescue
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/medical
	storage_type = /obj/item/tank/internals/oxygen
	mask_type = /obj/item/clothing/mask/breath
	req_access = list(ACCESS_CMO)

/obj/machinery/suit_storage_unit/cmo/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра главного врача",
		GENITIVE = "шкафа для скафандра главного врача",
		DATIVE = "шкафу для скафандра главного врача",
		ACCUSATIVE = "шкаф для скафандра главного врача",
		INSTRUMENTAL = "шкафом для скафандра главного врача",
		PREPOSITIONAL = "шкафе для скафандра главного врача",
	)

/obj/machinery/suit_storage_unit/qm
	name = "quartermaster suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/loader
	mask_type    = /obj/item/clothing/mask/breath
	req_access = list(ACCESS_QM)

/obj/machinery/suit_storage_unit/qm/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра квартирмейстера",
		GENITIVE = "шкафа для скафандра квартирмейстера",
		DATIVE = "шкафу для скафандра квартирмейстера",
		ACCUSATIVE = "шкаф для скафандра квартирмейстера",
		INSTRUMENTAL = "шкафом для скафандра квартирмейстера",
		PREPOSITIONAL = "шкафе для скафандра квартирмейстера",
	)

/obj/machinery/suit_storage_unit/medical
	name = "medical suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/medical
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/medical
	mask_type = /obj/item/clothing/mask/breath
	req_access = list(ACCESS_MEDICAL)

/obj/machinery/suit_storage_unit/medical/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для медицинского скафандра",
		GENITIVE = "шкафа для медицинского скафандра",
		DATIVE = "шкафу для медицинского скафандра",
		ACCUSATIVE = "шкаф для медицинского скафандра",
		INSTRUMENTAL = "шкафом для медицинского скафандра",
		PREPOSITIONAL = "шкафе для медицинского скафандра",
	)

/obj/machinery/suit_storage_unit/clown
	name = "clown suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/cosmohonk
	req_access = list(ACCESS_CLOWN)

/obj/machinery/suit_storage_unit/clown/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра клоуна",
		GENITIVE = "шкафа для скафандра клоуна",
		DATIVE = "шкафу для скафандра клоуна",
		ACCUSATIVE = "шкаф для скафандра клоуна",
		INSTRUMENTAL = "шкафом для скафандра клоуна",
		PREPOSITIONAL = "шкафе для скафандра клоуна",
	)

/obj/machinery/suit_storage_unit/blueshield
	name = "blueshield suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/praetorian
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/blueshield
	magboots_type = /obj/item/clothing/shoes/magboots/security
	storage_type = /obj/item/tank/internals/oxygen
	req_access = list(ACCESS_BLUESHIELD)

/obj/machinery/suit_storage_unit/blueshield/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра офицера \"Синий Щит\"",
		GENITIVE = "шкафа для скафандра офицера \"Синий Щит\"",
		DATIVE = "шкафу для скафандра офицера \"Синий Щит\"",
		ACCUSATIVE = "шкаф для скафандра офицера \"Синий Щит\"",
		INSTRUMENTAL = "шкафом для скафандра офицера \"Синий Щит\"",
		PREPOSITIONAL = "шкафе для скафандра офицера \"Синий Щит\"",
	)

/obj/machinery/suit_storage_unit/rd
	name = "research director's suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/research
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/rd
	mask_type = /obj/item/clothing/mask/gas
	magboots_type = /obj/item/clothing/shoes/magboots
	req_access = list(ACCESS_RD)

/obj/machinery/suit_storage_unit/rd/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра научного руководителя",
		GENITIVE = "шкафа для скафандра научного руководителя",
		DATIVE = "шкафу для скафандра научного руководителя",
		ACCUSATIVE = "шкаф для скафандра научного руководителя",
		INSTRUMENTAL = "шкафом для скафандра научного руководителя",
		PREPOSITIONAL = "шкафе для скафандра научного руководителя",
	)

/obj/machinery/suit_storage_unit/mime
	name = "mime suit storage unit"
	suit_type = /obj/item/clothing/suit/space/eva/mime
	helmet_type  = /obj/item/clothing/head/helmet/space/eva/mime
	req_access = list(ACCESS_MIME)

/obj/machinery/suit_storage_unit/mime/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра мима",
		GENITIVE = "шкафа для скафандра мима",
		DATIVE = "шкафу для скафандра мима",
		ACCUSATIVE = "шкаф для скафандра мима",
		INSTRUMENTAL = "шкафом для скафандра мима",
		PREPOSITIONAL = "шкафе для скафандра мима",
	)

/obj/machinery/suit_storage_unit/syndicate
	name = "syndicate suit storage unit"
	suit_type  	 = /obj/item/mod/control/pre_equipped/nuclear
	hardsuit_type = /obj/item/clothing/suit/space/hardsuit/syndi
	mask_type   	= /obj/item/clothing/mask/gas/syndicate
	storage_type	= /obj/item/tank/jetpack/oxygen/harness
	req_access = list(ACCESS_SYNDICATE)
	safeties = FALSE	//in a syndicate base, everything can be used as a murder weapon at a moment's notice.

/obj/machinery/suit_storage_unit/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для скафандра Синдиката",
		GENITIVE = "шкафа для скафандра Синдиката",
		DATIVE = "шкафу для скафандра Синдиката",
		ACCUSATIVE = "шкаф для скафандра Синдиката",
		INSTRUMENTAL = "шкафом для скафандра Синдиката",
		PREPOSITIONAL = "шкафе для скафандра Синдиката",
	)

/obj/machinery/suit_storage_unit/syndicate/comms
	suit_type = /obj/item/mod/control/pre_equipped/elite
	magboots_type = /obj/item/clothing/shoes/magboots/syndie/advance
	req_access = list(ACCESS_SYNDICATE_COMMS_OFFICER)

/obj/machinery/suit_storage_unit/ert
	req_access = list(ACCESS_CENT_GENERAL)

/obj/machinery/suit_storage_unit/gamma
	name = "gamma shielded suit storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/safeguard_mk_two/gamma
	mask_type = /obj/item/clothing/mask/gas/sechailer/swat
	req_access = list(ACCESS_SECURITY)

/obj/machinery/suit_storage_unit/gamma/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для экранированного скафандра \"Гамма\"",
		GENITIVE = "шкафа для экранированного скафандра \"Гамма\"",
		DATIVE = "шкафу для экранированного скафандра \"Гамма\"",
		ACCUSATIVE = "шкаф для экранированного скафандра \"Гамма\"",
		INSTRUMENTAL = "шкафом для экранированного скафандра \"Гамма\"",
		PREPOSITIONAL = "шкафе для экранированного скафандра \"Гамма\"",
	)

/obj/machinery/suit_storage_unit/ert/command
	suit_type    = /obj/item/clothing/suit/space/hardsuit/ert/commander
	mask_type    = /obj/item/clothing/mask/breath
	storage_type = /obj/item/tank/internals/emergency_oxygen/double

/obj/machinery/suit_storage_unit/centcom/director
	name = "corporate storage unit"
	suit_type = /obj/item/mod/control/pre_equipped/corporate
	mask_type = /obj/item/clothing/mask/gas/swat
	storage_type = /obj/item/tank/internals/emergency_oxygen/double
	magboots_type = /obj/item/clothing/shoes/magboots/syndie/advance
	req_access = list(ACCESS_CENT_SPECOPS)

/obj/machinery/suit_storage_unit/centcom/director/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для корпоративного скафандра",
		GENITIVE = "шкафа для корпоративного скафандра",
		DATIVE = "шкафу для корпоративного скафандра",
		ACCUSATIVE = "шкаф для корпоративного скафандра",
		INSTRUMENTAL = "шкафом для корпоративного скафандра",
		PREPOSITIONAL = "шкафе для корпоративного скафандра",
	)

/obj/machinery/suit_storage_unit/ert/security
	suit_type    = /obj/item/clothing/suit/space/hardsuit/ert/security
	mask_type    = /obj/item/clothing/mask/breath
	storage_type = /obj/item/tank/internals/emergency_oxygen/double

/obj/machinery/suit_storage_unit/ert/engineer
	suit_type    = /obj/item/clothing/suit/space/hardsuit/ert/engineer
	mask_type    = /obj/item/clothing/mask/breath
	storage_type = /obj/item/tank/internals/emergency_oxygen/double

/obj/machinery/suit_storage_unit/ert/medical
	suit_type    = /obj/item/clothing/suit/space/hardsuit/ert/medical
	mask_type    = /obj/item/clothing/mask/breath
	storage_type = /obj/item/tank/internals/emergency_oxygen/double

//telecoms NASA SSU. Suits themselves are assigned in Initialize
/obj/machinery/suit_storage_unit/telecoms
	mask_type    = /obj/item/clothing/mask/breath
	storage_type = /obj/item/tank/jetpack/void
	req_access = list(ACCESS_TCOMSAT)

/obj/machinery/suit_storage_unit/radsuit
	name = "radiation suit storage unit"
	suit_type = /obj/item/clothing/suit/radiation
	helmet_type = /obj/item/clothing/head/radiation

/obj/machinery/suit_storage_unit/radsuit/get_ru_names()
	return alist(
		NOMINATIVE = "шкаф для противорадиационного костюма",
		GENITIVE = "шкафа для противорадиационного костюма",
		DATIVE = "шкафу для противорадиационного костюма",
		ACCUSATIVE = "шкаф для противорадиационного костюма",
		INSTRUMENTAL = "шкафом для противорадиационного костюма",
		PREPOSITIONAL = "шкафе для противорадиационного костюма",
	)

//copied from /obj/effect/nasavoidsuitspawner
/obj/machinery/suit_storage_unit/telecoms/Initialize(mapload)
	switch(pick(list("red", "green", "ntblue", "purple", "yellow", "ltblue")))
		if("red")
			helmet_type = /obj/item/clothing/head/helmet/space/nasavoid
			suit_type = /obj/item/clothing/suit/space/nasavoid
		if("green")
			helmet_type =  /obj/item/clothing/head/helmet/space/nasavoid/green
			suit_type = /obj/item/clothing/suit/space/nasavoid/green
		if("ntblue")
			helmet_type =  /obj/item/clothing/head/helmet/space/nasavoid/ntblue
			suit_type = /obj/item/clothing/suit/space/nasavoid/ntblue
		if("purple")
			helmet_type = /obj/item/clothing/head/helmet/space/nasavoid/purple
			suit_type = /obj/item/clothing/suit/space/nasavoid/purple
		if("yellow")
			helmet_type =  /obj/item/clothing/head/helmet/space/nasavoid/yellow
			suit_type = /obj/item/clothing/suit/space/nasavoid/yellow
		if("ltblue")
			helmet_type =  /obj/item/clothing/head/helmet/space/nasavoid/ltblue
			suit_type = /obj/item/clothing/suit/space/nasavoid/ltblue
	. = ..()

/obj/machinery/suit_storage_unit/Initialize(mapload)
	. = ..()
	wires = new(src)
	if(HAS_TRAIT(SSstation, STATION_TRAIT_OUTDATED_HARDSUITS) && !isnull(hardsuit_type))
		suit = new hardsuit_type(src)
	if(isnull(suit) && suit_type)
		suit = new suit_type(src)
	if(helmet_type)
		helmet = new helmet_type(src)
	if(mask_type)
		mask = new mask_type(src)
	if(magboots_type)
		magboots = new magboots_type(src)
	if(storage_type)
		storage = new storage_type(src)
	update_icon(UPDATE_OVERLAYS)

	//move this into machinery eventually...
	if(occupant_typecache)
		occupant_typecache = typecacheof(occupant_typecache)

/obj/machinery/suit_storage_unit/Destroy()
	SStgui.close_uis(wires)
	QDEL_NULL(wires)
	return ..()

/obj/machinery/suit_storage_unit/examine(mob/user)
	. = ..()
	. += " На панели управления висит предупреждение:<br>[span_danger("\"ПОМЕЩЕНИЕ БИОЛОГИЧЕСКИХ ОБЪЕКТОВ ВНУТРЬ ШКАФА СТРОГО ЗАПРЕЩЕНО.\"")]"

/obj/machinery/suit_storage_unit/update_overlays()
	. = ..()
	//if things aren't powered, these show anyways
	if(panel_open)
		. += "[base_icon_state]_panel"
	if(state_open)
		. += "[base_icon_state]_open"
		if(suit)
			. += "[base_icon_state]_suit"
		if(helmet)
			. += "[base_icon_state]_helm"
		if(storage)
			. += "[base_icon_state]_storage"
	if(!(broken || stat & NOPOWER))
		if(state_open)
			. += "[base_icon_state]_lights_open"
		else
			if(uv)
				if(uv_super)
					. += "[base_icon_state]_super"
				. += "[base_icon_state]_lights_red"
			else
				. += "[base_icon_state]_lights_closed"
		//top lights
		if(uv)
			if(uv_super)
				. += "[base_icon_state]_uvstrong"
			else
				. += "[base_icon_state]_uv"
		else if(locked)
			. += "[base_icon_state]_locked"
		else
			. += "[base_icon_state]_ready"

/obj/machinery/suit_storage_unit/attackby(obj/item/I, mob/user, params)
	if(shocked && shock(user, 100))
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(user.a_intent == INTENT_HARM)
		return ..()

	if(state_open)
		add_fingerprint(user)
		if(!is_operational())
			return ..()
		add_fingerprint(user)
		if(!store_item(I, user))
			to_chat(user, span_warning("[DECLENT_RU_CAP(I, NOMINATIVE)] не помеща[PLUR_ET_YUT(I)]ся в шкаф!"))
			return ..()
		update_icon(UPDATE_OVERLAYS)
		SStgui.update_uis(src)
		to_chat(user, span_notice("Вы помещаете [I.declent_ru(ACCUSATIVE)] в отсек для хранения."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/machinery/suit_storage_unit/screwdriver_act(mob/user, obj/item/I)
	if(!I.use_tool(src, user, 0, volume = 0))
		return
	. = TRUE
	if(shocked && !(stat & NOPOWER))
		if(shock(user, 100))
			return
	default_deconstruction_screwdriver(user, icon_state, icon_state, I)
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/suit_storage_unit/wirecutter_act(mob/user, obj/item/I)
	if(!panel_open)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	wires.Interact(user)

/obj/machinery/suit_storage_unit/multitool_act(mob/user, obj/item/I)
	if(!panel_open)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	wires.Interact(user)

/obj/machinery/suit_storage_unit/proc/store_item(obj/item/I, mob/user)
	. = FALSE
	if(panel_open)
		return .
	if((istype(I, /obj/item/clothing/suit/space) || istype(I, suit_type)  || ismodcontrol(I))  && !suit)
		. = user.drop_transfer_item_to_loc(I, src)
		if(.)
			suit = I
	else if(istype(I, /obj/item/clothing/head/helmet) && !helmet)
		. = user.drop_transfer_item_to_loc(I, src)
		if(.)
			helmet = I
	else if(istype(I, /obj/item/clothing/mask) && !mask)
		. = user.drop_transfer_item_to_loc(I, src)
		if(.)
			mask = I
	else if(istype(I, /obj/item/clothing/shoes/magboots) && !magboots)
		. = user.drop_transfer_item_to_loc(I, src)
		if(.)
			magboots = I
	else if((istype(I, /obj/item/tank) || istype(I, storage_type)) && !storage)
		. = user.drop_transfer_item_to_loc(I, src)
		if(.)
			storage = I

/obj/machinery/suit_storage_unit/power_change(forced = FALSE)
	..() //we don't check parent return here because `is_operational` cares about other flags in stat
	if(!is_operational() && state_open)
		open_machine()
		dump_contents()
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/suit_storage_unit/proc/dump_contents()
	dropContents()
	helmet = null
	suit = null
	mask = null
	magboots = null
	storage = null
	occupant = null

/obj/machinery/suit_storage_unit/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		open_machine()
		dump_contents()
		new /obj/item/stack/sheet/metal (loc, 2)
	qdel(src)

/obj/machinery/suit_storage_unit/mouse_drop_receive(atom/A, mob/user, params)
	if(user.incapacitated || HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) || !Adjacent(user) || !Adjacent(A) || !isliving(A))
		return
	var/mob/living/target = A
	if(!state_open)
		to_chat(user, span_warning("Дверцы шкафа закрыты!"))
		return
	if(!is_operational())
		to_chat(user, span_warning("Шкаф не работает!"))
		return
	if(occupant || helmet || suit || storage)
		to_chat(user, span_warning("Внутри слишком мало места!"))
		return

	if(target == user)
		user.visible_message(span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] начина[PLUR_ET_YUT(user)] протискиваться в шкаф!"), span_notice("Вы начинаете протискиваться в шкаф..."))
	else
		target.visible_message(span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся затолкать [target.declent_ru(ACCUSATIVE)] в шкаф!"), span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся затолкать Вас в шкаф!"))

	if(!do_after(user, 3 SECONDS, target, NONE))
		return

	if(occupant || helmet || suit || storage)
		return

	if(target == user)
		user.visible_message(span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] забира[PLUR_ET_YUT(user)]ся в шкаф и закрыва[PLUR_ET_YUT(user)] за собой дверь!"), span_notice("Вы забираетесь в тесный шкаф и закрываете дверь."))
	else
		target.visible_message(span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] заталкива[PLUR_ET_YUT(user)] [target.declent_ru(ACCUSATIVE)] в шкаф и закрыва[PLUR_ET_YUT(user)] дверь!"), span_userdanger("[DECLENT_RU_CAP(user, NOMINATIVE)] заталкива[PLUR_ET_YUT(user)] Вас в шкаф и закрыва[PLUR_ET_YUT(user)] дверь!"))
	close_machine(target)
	add_fingerprint(user)

/**
 * UV decontamination sequence.
 * Duration is determined by the uv_cycles var.
 * Effects determined by the uv_super var.
 * * If FALSE, all atoms (and their contents) contained are cleared of radiation. If a mob is inside, they are burned every cycle.
 * * If TRUE, all items contained are destroyed, and burn damage applied to the mob is increased. All wires will be cut at the end.
 * All atoms still inside at the end of all cycles are ejected from the unit.
*/
/obj/machinery/suit_storage_unit/proc/cook()
	var/mob/living/mob_occupant = occupant
	if(uv_cycles)
		uv_cycles--
		uv = TRUE
		locked = TRUE
		if(mob_occupant)
			if(uv_super)
				mob_occupant.adjustFireLoss(rand(20, 36))
			else
				mob_occupant.adjustFireLoss(rand(10, 16))
			if(iscarbon(mob_occupant) && mob_occupant.stat < UNCONSCIOUS)
				//Awake, organic and screaming
				mob_occupant.emote("scream")
		addtimer(CALLBACK(src, PROC_REF(cook)), 5 SECONDS)
	else
		uv_cycles = initial(uv_cycles)
		uv = FALSE
		locked = FALSE
		if(uv_super)
			visible_message(span_warning("Дверь шкафа открывается с громким скрипом. Изнутри вырывается облако едкого чёрного дыма."))
			playsound(src, 'sound/machines/airlock_alien_prying.ogg', 50, TRUE)
			var/datum/effect_system/fluid_spread/smoke/bad/black/smoke = new
			smoke.set_up(0, holder = src, location = src)
			smoke.start()
			QDEL_NULL(helmet)
			QDEL_NULL(mask)
			QDEL_NULL(magboots)
			QDEL_NULL(storage)
			QDEL_NULL(suit)
		else
			if(!mob_occupant)
				visible_message(span_notice("Дверь шкафа открывается. Жёлтые индикаторы сменяются мягким зелёным светом."))
			else
				visible_message(span_warning("Дверь шкафа открывается, обдавая Вас тошнотворным запахом горелой плоти."))
				qdel(mob_occupant.GetComponent(/datum/component/irradiated))
			playsound(src, 'sound/machines/airlock_close.ogg', 25, TRUE)
			var/list/things_to_clear = list() //Done this way since using GetAllContents on the SSU itself would include circuitry and such.
			if(suit)
				things_to_clear += suit
				things_to_clear += suit.get_all_contents()
			if(helmet)
				things_to_clear += helmet
				things_to_clear += helmet.get_all_contents()
			if(mask)
				things_to_clear += mask
				things_to_clear += mask.get_all_contents()
			//if(mod)
			//	things_to_clear += mod
			//	things_to_clear += mod.get_all_contents()
			if(storage)
				things_to_clear += storage
				things_to_clear += storage.get_all_contents()
			if(mob_occupant)
				things_to_clear += mob_occupant
				things_to_clear += mob_occupant.get_all_contents()
			for(var/atom/movable/dirty_movable in things_to_clear) //Scorches away blood and forensic evidence, although the SSU itself is unaffected
				dirty_movable.wash_tg(CLEAN_ALL)
		if(occupant)
			dump_contents()
		update_icon(UPDATE_OVERLAYS)
		SStgui.update_uis(src)

/obj/machinery/suit_storage_unit/relaymove(mob/user)
	if(locked)
		if(message_cooldown <= world.time)
			message_cooldown = world.time + 50
			to_chat(user, span_warning("Дверь шкафа не поддаётся!"))
		return
	open_machine()
	dump_contents()

/obj/machinery/suit_storage_unit/container_resist_act(mob/living/user)
	if(!locked)
		open_machine()
		dump_contents()
		return
	user.visible_message(
		span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся выбить дверцы шкафа!"),
		span_notice("Вы начинаете выбивать дверцы... (это займёт около [DisplayTimeText(breakout_time)].)"),
		span_hear("Вы слышите глухой удар из шкафа."),
	)
	if(do_after(user, (breakout_time), target = src))
		if(!user || user.stat != CONSCIOUS || user.loc != src)
			return
		user.visible_message(
			span_warning("[DECLENT_RU_CAP(user, NOMINATIVE)] выбира[PLUR_ET_YUT(user)]ся из шкафа!"),
			span_notice("Вам удаётся выбраться из шкафа!"),
		)
		open_machine()
		dump_contents()

	add_fingerprint(user)
	if(locked)
		visible_message(
			span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] пыта[PLUR_ET_YUT(user)]ся выбить дверцы шкафа!"),
			span_notice("Вы начинаете выбивать дверцы..."),
		)
		addtimer(CALLBACK(src, PROC_REF(resist_open), user), 30 SECONDS)
	else
		open_machine()
		dump_contents()

/obj/machinery/suit_storage_unit/proc/resist_open(mob/user)
	if(!state_open && occupant && (user in src) && !user.stat) // Check they're still here.
		visible_message(span_notice("[DECLENT_RU_CAP(user, NOMINATIVE)] вырыва[PLUR_ET_YUT(user)]ся из шкафа!"), \
			span_notice("Вы выбираетесь из тесного шкафа!"))
		open_machine()

//eventually move these onto the parent....

/obj/machinery/suit_storage_unit/proc/open_machine(drop = TRUE)
	state_open = TRUE
	if(drop)
		dropContents()
	update_icon(UPDATE_OVERLAYS)
	SStgui.update_uis(src)

/obj/machinery/suit_storage_unit/dropContents()
	var/turf/T = get_turf(src)
	for(var/atom/movable/A in contents)
		A.forceMove(T)
	occupant = null

/obj/machinery/suit_storage_unit/proc/close_machine(atom/movable/target = null)
	state_open = FALSE
	if(!target)
		for(var/am in loc)
			if(!(occupant_typecache ? is_type_in_typecache(am, occupant_typecache) : isliving(am)))
				continue
			var/atom/movable/AM = am
			if(AM.has_buckled_mobs())
				continue
			if(isliving(AM))
				var/mob/living/L = am
				if(L.buckled || L.mob_size >= MOB_SIZE_LARGE)
					continue
			target = am

	var/mob/living/mobtarget = target
	if(target && !target.has_buckled_mobs() && (!isliving(target) || !mobtarget.buckled))
		occupant = target
		target.forceMove(src)
	SStgui.update_uis(src)
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/suit_storage_unit/attack_hand(mob/user)
	if(..() || (stat & NOPOWER))
		return
	if(shocked && shock(user, 100))
		return
	if(panel_open) //The maintenance panel is open. Time for some shady stuff
		wires.Interact(user)
		return
	ui_interact(user)

/obj/machinery/suit_storage_unit/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SuitStorage", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/machinery/suit_storage_unit/ui_data(mob/user)
	var/list/data = list(
		"locked" = locked,
		"open" = state_open,
		"broken" = broken,
		"helmet" = helmet ? DECLENT_RU_CAP(helmet, NOMINATIVE) : null,
		"suit" = suit ? DECLENT_RU_CAP(suit, NOMINATIVE) : null,
		"magboots" = magboots ? DECLENT_RU_CAP(magboots, NOMINATIVE) : null,
		"mask" = mask ? DECLENT_RU_CAP(mask, NOMINATIVE) : null,
		"storage" = storage ? DECLENT_RU_CAP(storage, NOMINATIVE) : null,
		"uv" = uv
	)
	return data

/obj/machinery/suit_storage_unit/ui_act(action, list/params)
	if(..())
		return
	add_fingerprint(usr)
	if(!controls_inside && usr == occupant)
		return
	if(shocked && !(stat & NOPOWER))
		if(shock(usr, 100))
			return FALSE

	. = TRUE
	switch(action)
		if("dispense_helmet")
			dispense_helmet()
		if("dispense_suit")
			dispense_suit()
		if("dispense_mask")
			dispense_mask()
		if("dispense_magboots")
			dispense_magboots()
		if("dispense_storage")
			dispense_storage()
		if("toggle_open")
			toggle_open(usr)
		if("toggle_lock")
			toggle_lock(usr)
		if("cook")
			cook()
		if("eject_occupant")
			eject_occupant(usr)
	update_icon(UPDATE_OVERLAYS)

/obj/machinery/suit_storage_unit/proc/dispense_helmet()
	if(!helmet)
		return
	else
		helmet.forceMove(loc)
		if(ishuman(usr))
			usr.put_in_active_hand(helmet, ignore_anim = FALSE)
		helmet = null

/obj/machinery/suit_storage_unit/proc/dispense_suit()
	if(!suit)
		return
	else
		suit.forceMove(loc)
		if(ishuman(usr))
			usr.put_in_active_hand(suit, ignore_anim = FALSE)
		suit = null

/obj/machinery/suit_storage_unit/proc/dispense_mask()
	if(!mask)
		return
	else
		mask.forceMove(loc)
		if(ishuman(usr))
			usr.put_in_active_hand(mask, ignore_anim = FALSE)
		mask = null

/obj/machinery/suit_storage_unit/proc/dispense_magboots()
	if(!magboots)
		return
	else
		magboots.forceMove(loc)
		if(ishuman(usr))
			usr.put_in_active_hand(magboots, ignore_anim = FALSE)
		magboots = null

/obj/machinery/suit_storage_unit/proc/dispense_storage()
	if(!storage)
		return
	else
		storage.forceMove(loc)
		if(ishuman(usr))
			usr.put_in_active_hand(storage, ignore_anim = FALSE)
		storage = null

/obj/machinery/suit_storage_unit/proc/toggle_open(mob/user)
	if(locked || uv)
		to_chat(user, span_danger("Не удаётся открыть шкаф."))
		return
	if(occupant)
		eject_occupant(user)
		return
	state_open = !state_open

/obj/machinery/suit_storage_unit/proc/toggle_lock(mob/user)
	if(!allowed(user))
		to_chat(user, span_warning("Доступ запрещён."))
		return
	if(occupant && safeties)
		to_chat(user, span_warning("Система безопасности не позволяет запирать шкаф, пока внутри обнаружено живое существо."))
		return
	if(state_open)
		return
	if(obj_flags & EMAGGED)
		to_chat(user, span_warning("Запорный механизм, похоже, не работает."))
		return
	locked = !locked

/obj/machinery/suit_storage_unit/proc/eject_occupant(mob/user)
	if(locked)
		return

	if(!occupant)
		return

	if(user)
		if(user != occupant)
			to_chat(occupant, span_warning("Шкаф выталкивает Вас наружу!"))
		if(user.loc != loc)
			to_chat(occupant, span_warning("Вы покидаете тесный шкаф."))
	occupant.forceMove(loc)
	occupant = null
	if(!state_open)
		state_open = TRUE
	update_icon(UPDATE_OVERLAYS)
	return

/obj/machinery/suit_storage_unit/force_eject_occupant(mob/target)
	eject_occupant()

GAME_VERB_SRC(/obj/machinery/suit_storage_unit, get_out, oview(1), "Извлечь находящегося внутри", VERB_CATEGORY_HIDDEN)

	if(usr.stat)
		return
	eject_occupant(usr)
	add_fingerprint(usr)
	SStgui.update_uis(src)
	update_icon(UPDATE_OVERLAYS)
	return

/obj/machinery/suit_storage_unit/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/suit_storage_unit/proc/check_electrified_callback()
	if(!wires.is_cut(WIRE_ELECTRIFY))
		shocked = FALSE

/obj/machinery/suit_storage_unit/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	locked = FALSE
	update_icon(UPDATE_OVERLAYS)
	SStgui.update_uis(src)
	do_sparks(5, FALSE, loc)
	playsound(loc, SFX_SPARKS, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
	if(user)
		to_chat(user, span_warning("Вы выжигаете запорный механизм, навсегда разблокируя шкаф."))
	return TRUE

/obj/machinery/suit_storage_unit/shove_impact(mob/living/target, mob/living/attacker)
	if(target.incapacitated || HAS_TRAIT(target, TRAIT_HANDS_BLOCKED) || target.buckled)
		return
	if(!state_open && !locked)
		state_open = TRUE
		update_icon(UPDATE_OVERLAYS)
		return ..()

	if(broken)
		return ..()

	if((occupant) || (helmet) || (suit) || (storage))
		return ..()

	close_machine(target)
	return TRUE

//pirate ssu
/obj/machinery/suit_storage_unit/industrial
	name = "industrial suit storage unit"
	desc = "Промышленный шкаф для хранения и обеззараживания облучённого снаряжения. Оснащён механизмом ультрафиолетовой обработки. Небольшая предупреждающая этикетка запрещает помещать внутрь органику."
	icon_state = "industrial"
	base_icon_state = "industrial"

/obj/machinery/suit_storage_unit/industrial/get_ru_names()
	return alist(
		NOMINATIVE = "промышленный шкаф для снаряжения",
		GENITIVE = "промышленного шкафа для снаряжения",
		DATIVE = "промышленному шкафу для снаряжения",
		ACCUSATIVE = "промышленный шкаф для снаряжения",
		INSTRUMENTAL = "промышленным шкафом для снаряжения",
		PREPOSITIONAL = "промышленном шкафе для снаряжения",
	)

/obj/machinery/suit_storage_unit/pirate
	suit_type    = /obj/item/clothing/suit/space/eva/pirate
	helmet_type  = /obj/item/clothing/head/helmet/space/eva/pirate
	mask_type    = /obj/item/clothing/mask/gas
	storage_type = /obj/item/tank/internals/oxygen

/obj/machinery/suit_storage_unit/industrial/pirate_leader
	suit_type    = /obj/item/clothing/suit/space/eva/pirate/leader
	helmet_type  = /obj/item/clothing/head/helmet/space/eva/pirate/leader
	mask_type    = /obj/item/clothing/mask/gas
	storage_type = /obj/item/tank/internals/oxygen

/obj/machinery/suit_storage_unit/process(seconds_per_tick)
	var/list/cells_to_charge = list()
	for(var/obj/item/charging in list(suit, helmet, mask, storage))
		if(!charging)
			continue
		var/obj/item/stock_parts/cell/cell_charging = charging.get_cell()
		if(!istype(cell_charging) || cell_charging.charge == cell_charging.maxcharge)
			continue

		cells_to_charge += cell_charging

	var/cell_count = length(cells_to_charge)
	if(cell_count <= 0)
		return

	var/charge_per_item = base_charge_rate / cell_count
	for(var/obj/item/stock_parts/cell/cell as anything in cells_to_charge)
		cell.give(charge_per_item)
