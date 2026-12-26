/*
	Station Airlocks Regular
*/

/obj/machinery/door/airlock/command
	icon = 'icons/obj/doors/airlocks/station/command.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_com
	normal_integrity = 450

/obj/machinery/door/airlock/security
	icon = 'icons/obj/doors/airlocks/station/security.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_sec
	normal_integrity = 450

/obj/machinery/door/airlock/engineering
	icon = 'icons/obj/doors/airlocks/station/engineering.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_eng

/obj/machinery/door/airlock/medical
	icon = 'icons/obj/doors/airlocks/station/medical.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_med

/obj/machinery/door/airlock/maintenance
	name = "maintenance access"
	icon = 'icons/obj/doors/airlocks/station/maintenance.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_mai
	normal_integrity = 250

/obj/machinery/door/airlock/maintenance/get_ru_names()
	return alist(
		NOMINATIVE = "технический шлюз",
		GENITIVE = "технического шлюза",
		DATIVE = "техническому шлюзу",
		ACCUSATIVE = "технический шлюз",
		INSTRUMENTAL = "техническим шлюзом",
		PREPOSITIONAL = "техническом шлюзе",
	)

/obj/machinery/door/airlock/maintenance/external
	name = "external airlock access"
	icon = 'icons/obj/doors/airlocks/station/maintenanceexternal.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_extmai

/obj/machinery/door/airlock/maintenance/external/get_ru_names()
	return alist(
		NOMINATIVE = "внешний шлюз",
		GENITIVE = "внешнего шлюза",
		DATIVE = "внешнему шлюзу",
		ACCUSATIVE = "внешний шлюз",
		INSTRUMENTAL = "внешним шлюзом",
		PREPOSITIONAL = "внешнем шлюзе",
	)

/obj/machinery/door/airlock/mining
	name = "mining airlock"
	icon = 'icons/obj/doors/airlocks/station/mining.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_min

/obj/machinery/door/airlock/mining/get_ru_names()
	return alist(
		NOMINATIVE = "шахтёрский шлюз",
		GENITIVE = "шахтёрского шлюза",
		DATIVE = "шахтёрскому шлюзу",
		ACCUSATIVE = "шахтёрский шлюз",
		INSTRUMENTAL = "шахтёрским шлюзом",
		PREPOSITIONAL = "шахтёрском шлюзе",
	)

/obj/machinery/door/airlock/atmos
	name = "atmospherics airlock"
	icon = 'icons/obj/doors/airlocks/station/atmos.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_atmo

/obj/machinery/door/airlock/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "атмосферный шлюз",
		GENITIVE = "атмосферного шлюза",
		DATIVE = "атмосферному шлюзу",
		ACCUSATIVE = "атмосферный шлюз",
		INSTRUMENTAL = "атмосферным шлюзом",
		PREPOSITIONAL = "атмосферном шлюзе",
	)

/obj/machinery/door/airlock/research
	icon = 'icons/obj/doors/airlocks/station/research.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_research

/obj/machinery/door/airlock/freezer
	name = "freezer airlock"
	icon = 'icons/obj/doors/airlocks/station/freezer.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_fre

/obj/machinery/door/airlock/freezer/get_ru_names()
	return alist(
		NOMINATIVE = "морозильный шлюз",
		GENITIVE = "морозильного шлюза",
		DATIVE = "морозильному шлюзу",
		ACCUSATIVE = "морозильный шлюз",
		INSTRUMENTAL = "морозильным шлюзом",
		PREPOSITIONAL = "морозильном шлюзе",
	)

/obj/machinery/door/airlock/science
	icon = 'icons/obj/doors/airlocks/station/science.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_science

//////////////////////////////////
/*
	Station Airlocks Glass
*/

/obj/machinery/door/airlock/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/command/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 400

/obj/machinery/door/airlock/engineering/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/security/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 400

/obj/machinery/door/airlock/medical/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/research/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/mining/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/atmos/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/science/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/maintenance/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/maintenance/external/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 200

//////////////////////////////////
/*
	Station Airlocks Mineral
*/

/obj/machinery/door/airlock/gold
	name = "gold airlock"
	icon = 'icons/obj/doors/airlocks/station/gold.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_gold
	paintable = FALSE

/obj/machinery/door/airlock/gold/get_ru_names()
	return alist(
		NOMINATIVE = "золотой шлюз",
		GENITIVE = "золотого шлюза",
		DATIVE = "золотому шлюзу",
		ACCUSATIVE = "золотой шлюз",
		INSTRUMENTAL = "золотым шлюзом",
		PREPOSITIONAL = "золотом шлюзе",
	)

/obj/machinery/door/airlock/gold/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/silver
	name = "silver airlock"
	icon = 'icons/obj/doors/airlocks/station/silver.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_silver
	paintable = FALSE

/obj/machinery/door/airlock/silver/get_ru_names()
	return alist(
		NOMINATIVE = "серебряный шлюз",
		GENITIVE = "серебряного шлюза",
		DATIVE = "серебряному шлюзу",
		ACCUSATIVE = "серебряный шлюз",
		INSTRUMENTAL = "серебряным шлюзом",
		PREPOSITIONAL = "серебряном шлюзе",
	)

/obj/machinery/door/airlock/silver/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/diamond
	name = "diamond airlock"
	icon = 'icons/obj/doors/airlocks/station/diamond.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_diamond
	normal_integrity = 1000
	explosion_block = 2
	paintable = FALSE

/obj/machinery/door/airlock/diamond/get_ru_names()
	return alist(
		NOMINATIVE = "алмазный шлюз",
		GENITIVE = "алмазного шлюза",
		DATIVE = "алмазному шлюзу",
		ACCUSATIVE = "алмазный шлюз",
		INSTRUMENTAL = "алмазным шлюзом",
		PREPOSITIONAL = "алмазном шлюзе",
	)

/obj/machinery/door/airlock/diamond/glass
	normal_integrity = 950
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/uranium
	name = "uranium airlock"
	icon = 'icons/obj/doors/airlocks/station/uranium.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_uranium
	paintable = FALSE
	/// Cooldown for radiation pulses
	COOLDOWN_DECLARE(radiation_cooldown)
	/// Is this airlock actually radioactive?
	var/actually_radioactive = TRUE

/obj/machinery/door/airlock/uranium/get_ru_names()
	return alist(
		NOMINATIVE = "урановый шлюз",
		GENITIVE = "уранового шлюза",
		DATIVE = "урановому шлюзу",
		ACCUSATIVE = "урановый шлюз",
		INSTRUMENTAL = "урановым шлюзом",
		PREPOSITIONAL = "урановом шлюзе",
	)

/obj/machinery/door/airlock/uranium/process()
	if(actually_radioactive && COOLDOWN_FINISHED(src, radiation_cooldown))
		if(prob(50))
			radiate()
		COOLDOWN_START(src, radiation_cooldown, 20)

/obj/machinery/door/airlock/uranium/proc/radiate()
	radiation_pulse(
		src,
		max_range = 2,
		threshold = RAD_LIGHT_INSULATION,
		chance = URANIUM_IRRADIATION_CHANCE,
		minimum_exposure_time = URANIUM_RADIATION_MINIMUM_EXPOSURE_TIME,
	)

/obj/machinery/door/airlock/uranium/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/plasma
	name = "plasma airlock"
	desc = "Это ничем хорошим не кончится."
	icon = 'icons/obj/doors/airlocks/station/plasma.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_plasma
	paintable = FALSE

/obj/machinery/door/airlock/plasma/get_ru_names()
	return alist(
		NOMINATIVE = "плазменный шлюз",
		GENITIVE = "плазменного шлюза",
		DATIVE = "плазменному шлюзу",
		ACCUSATIVE = "плазменный шлюз",
		INSTRUMENTAL = "плазменным шлюзом",
		PREPOSITIONAL = "плазменном шлюзе",
	)

/obj/machinery/door/airlock/plasma/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature > 300)
		PlasmaBurn(exposed_temperature)

/obj/machinery/door/airlock/plasma/proc/ignite(exposed_temperature)
	if(exposed_temperature > 300)
		PlasmaBurn(exposed_temperature)

/obj/machinery/door/airlock/plasma/proc/PlasmaBurn(temperature)
	atmos_spawn_air(ATMOS_GAS_SPAWN(GAS_PLASMA, 500, PLASMA_HEAT_TEMP))
	var/obj/structure/door_assembly/DA
	DA = new /obj/structure/door_assembly(loc)
	if(glass)
		DA.glass = TRUE
	if(heat_proof)
		DA.heat_proof_finished = TRUE
	DA.update_appearance(UPDATE_NAME|UPDATE_ICON)
	qdel(src)

/obj/machinery/door/airlock/plasma/attackby(obj/item/I, mob/user, params)
	if(I.get_temperature() > 300)
		add_fingerprint(user)
		add_attack_logs(user, src, "ignited using [I]", ATKLOG_FEW)
		investigate_log("was <font color='red'><b>ignited</b></font> by [key_name_log(user)]", INVESTIGATE_ATMOS)
		ignite(I.get_temperature())
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/machinery/door/airlock/plasma/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/bananium
	name = "bananium airlock"
	desc = "Хонкхонкхонк"
	icon = 'icons/obj/doors/airlocks/station/bananium.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_bananium
	doorOpen = 'sound/items/bikehorn.ogg'
	doorClose = 'sound/items/bikehorn.ogg'
	paintable = FALSE

/obj/machinery/door/airlock/bananium/get_ru_names()
	return alist(
		NOMINATIVE = "бананиумовый шлюз",
		GENITIVE = "бананиумового шлюза",
		DATIVE = "бананиумовому шлюзу",
		ACCUSATIVE = "бананиумовый шлюз",
		INSTRUMENTAL = "бананиумовым шлюзом",
		PREPOSITIONAL = "бананиумовом шлюзе",
	)

/obj/machinery/door/airlock/bananium/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/tranquillite
	name = "tranquillite airlock"
	desc = "..."
	icon = 'icons/obj/doors/airlocks/station/freezer.dmi'
/*	doorOpen = null // it's silent!
	doorClose = null
	doorDeni = null
	boltUp = null
	boltDown = null*/
	paintable = FALSE

/obj/machinery/door/airlock/tranquillite/get_ru_names()
	return alist(
		NOMINATIVE = "транквиллитовый шлюз",
		GENITIVE = "транквиллитового шлюза",
		DATIVE = "транквиллитовому шлюзу",
		ACCUSATIVE = "транквиллитовый шлюз",
		INSTRUMENTAL = "транквиллитовым шлюзом",
		PREPOSITIONAL = "транквиллитовом шлюзе",
	)

/obj/machinery/door/airlock/sandstone
	name = "sandstone airlock"
	icon = 'icons/obj/doors/airlocks/station/sandstone.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_sandstone
	paintable = FALSE

/obj/machinery/door/airlock/sandstone/get_ru_names()
	return alist(
		NOMINATIVE = "песчаниковый шлюз",
		GENITIVE = "песчаникового шлюза",
		DATIVE = "песчаниковому шлюзу",
		ACCUSATIVE = "песчаниковый шлюз",
		INSTRUMENTAL = "песчаниковым шлюзом",
		PREPOSITIONAL = "песчаниковом шлюзе",
	)

/obj/machinery/door/airlock/sandstone/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/wood
	name = "wooden airlock"
	icon = 'icons/obj/doors/airlocks/station/wood.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_wood
	paintable = FALSE

/obj/machinery/door/airlock/wood/get_ru_names()
	return alist(
		NOMINATIVE = "деревянный шлюз",
		GENITIVE = "деревянного шлюза",
		DATIVE = "деревянному шлюзу",
		ACCUSATIVE = "деревянный шлюз",
		INSTRUMENTAL = "деревянным шлюзом",
		PREPOSITIONAL = "деревянном шлюзе",
	)

/obj/machinery/door/airlock/wood/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/titanium
	name = "shuttle airlock"
	assemblytype = /obj/structure/door_assembly/door_assembly_titanium
	icon = 'icons/obj/doors/airlocks/shuttle/shuttle.dmi'
	overlays_file = 'icons/obj/doors/airlocks/shuttle/overlays.dmi'
	normal_integrity = 400
	paintable = FALSE

/obj/machinery/door/airlock/titanium/get_ru_names()
	return alist(
		NOMINATIVE = "шлюз шаттла",
		GENITIVE = "шлюза шаттла",
		DATIVE = "шлюзу шаттла",
		ACCUSATIVE = "шлюз шаттла",
		INSTRUMENTAL = "шлюзом шаттла",
		PREPOSITIONAL = "шлюзе шаттла",
	)

/obj/machinery/door/airlock/titanium/glass
	normal_integrity = 350
	opacity = FALSE
	glass = TRUE

//////////////////////////////////
/*
	Station2 Airlocks
*/

/obj/machinery/door/airlock/public
	icon = 'icons/obj/doors/airlocks/station2/glass.dmi'
	overlays_file = 'icons/obj/doors/airlocks/station2/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_public

/obj/machinery/door/airlock/public/glass
	opacity = FALSE
	glass = TRUE

//////////////////////////////////
/*
	External Airlocks
*/

/obj/machinery/door/airlock/external
	name = "external airlock"
	icon = 'icons/obj/doors/airlocks/external/external.dmi'
	overlays_file = 'icons/obj/doors/airlocks/external/overlays.dmi'
	note_overlay_file = 'icons/obj/doors/airlocks/external/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_ext
	doorOpen = 'sound/machines/airlock_ext_open.ogg'
	doorClose = 'sound/machines/airlock_ext_close.ogg'

/obj/machinery/door/airlock/external/get_ru_names()
	return alist(
		NOMINATIVE = "внешний шлюз",
		GENITIVE = "внешнего шлюза",
		DATIVE = "внешнему шлюзу",
		ACCUSATIVE = "внешний шлюз",
		INSTRUMENTAL = "внешним шлюзом",
		PREPOSITIONAL = "внешнем шлюзе",
	)

/obj/machinery/door/airlock/external/glass
	opacity = FALSE
	glass = TRUE

//////////////////////////////////
/*
	CentCom Airlocks
*/

/obj/machinery/door/airlock/centcom
	icon = 'icons/obj/doors/airlocks/centcom/centcom.dmi'
	overlays_file = 'icons/obj/doors/airlocks/centcom/overlays.dmi'
	opacity = FALSE
	explosion_block = 2
	assemblytype = /obj/structure/door_assembly/door_assembly_centcom
	normal_integrity = 1000
	security_level = 6
	obj_flags = parent_type::obj_flags|NO_EMAG
	resistance_flags = INDESTRUCTIBLE

/////////////////////////////////
/*
	Vault Airlocks
*/

/obj/machinery/door/airlock/vault
	name = "vault door"
	icon = 'icons/obj/doors/airlocks/vault/vault.dmi'
	overlays_file = 'icons/obj/doors/airlocks/vault/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_vault
	explosion_block = 2
	normal_integrity = 400 // reverse engieneerd: 400 * 1.5 (sec lvl 6) = 600 = original
	security_level = 6
	paintable = FALSE

/obj/machinery/door/airlock/vault/get_ru_names()
	return alist(
		NOMINATIVE = "дверь хранилища",
		GENITIVE = "двери хранилища",
		DATIVE = "двери хранилища",
		ACCUSATIVE = "дверь хранилища",
		INSTRUMENTAL = "дверью хранилища",
		PREPOSITIONAL = "двери хранилища",
	)


/obj/machinery/door/airlock/vault/rcd_deconstruct_act(mob/user, obj/item/rcd/our_rcd)
	if(!our_rcd.canRwall)
		balloon_alert(user, "нельзя деконструировать!")
		return RCD_NO_ACT
	. = ..()

//////////////////////////////////
/*
	Hatch Airlocks
*/

/obj/machinery/door/airlock/hatch
	name = "airtight hatch"
	icon = 'icons/obj/doors/airlocks/hatch/centcom.dmi'
	overlays_file = 'icons/obj/doors/airlocks/hatch/overlays.dmi'
	note_overlay_file = 'icons/obj/doors/airlocks/hatch/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_hatch
	paintable = FALSE

/obj/machinery/door/airlock/hatch/get_ru_names()
	return alist(
		NOMINATIVE = "герметичный люк",
		GENITIVE = "герметичного люка",
		DATIVE = "герметичному люку",
		ACCUSATIVE = "герметичный люк",
		INSTRUMENTAL = "герметичным люком",
		PREPOSITIONAL = "герметичном люке",
	)

/obj/machinery/door/airlock/hatch/syndicate
	name = "syndicate hatch"
	req_access = list(ACCESS_SYNDICATE)

/obj/machinery/door/airlock/hatch/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "люк Синдиката",
		GENITIVE = "люка Синдиката",
		DATIVE = "люку Синдиката",
		ACCUSATIVE = "люк Синдиката",
		INSTRUMENTAL = "люком Синдиката",
		PREPOSITIONAL = "люке Синдиката",
	)

/obj/machinery/door/airlock/hatch/syndicate/command
	name = "Command Center"
	req_access = list(ACCESS_SYNDICATE_COMMAND)
	explosion_block = 2
	normal_integrity = 1000
	security_level = 6
	obj_flags = parent_type::obj_flags|NO_EMAG

/obj/machinery/door/airlock/hatch/syndicate/command/get_ru_names()
	return alist(
		NOMINATIVE = "Центр управления",
		GENITIVE = "Центра управления",
		DATIVE = "Центру управления",
		ACCUSATIVE = "Центр управления",
		INSTRUMENTAL = "Центром управления",
		PREPOSITIONAL = "Центре управления",
	)

/obj/machinery/door/airlock/hatch/syndicate/vault
	name = "syndicate vault hatch"
	req_access = list(ACCESS_SYNDICATE_LEADER)
	icon = 'icons/obj/doors/airlocks/vault/vault.dmi'
	overlays_file = 'icons/obj/doors/airlocks/vault/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_vault
	security_level = 6
	hackProof = TRUE
	aiControlDisabled = AICONTROLDISABLED_ON

/obj/machinery/door/airlock/hatch/syndicate/vault/get_ru_names()
	return alist(
		NOMINATIVE = "люк хранилища Синдиката",
		GENITIVE = "люка хранилища Синдиката",
		DATIVE = "люку хранилища Синдиката",
		ACCUSATIVE = "люк хранилища Синдиката",
		INSTRUMENTAL = "люком хранилища Синдиката",
		PREPOSITIONAL = "люке хранилища Синдиката",
	)

/obj/machinery/door/airlock/hatch/gamma
	name = "gamma level hatch"
	id_tag = "gamma_home"
	hackProof = TRUE
	aiControlDisabled = AICONTROLDISABLED_ON
	resistance_flags = FIRE_PROOF | ACID_PROOF
	is_special = TRUE

/obj/machinery/door/airlock/hatch/gamma/get_ru_names()
	return alist(
		NOMINATIVE = "люк уровня \"гамма\"",
		GENITIVE = "люка уровня \"гамма\"",
		DATIVE = "люку уровня \"гамма\"",
		ACCUSATIVE = "люк уровня \"гамма\"",
		INSTRUMENTAL = "люком уровня гамма\"",
		PREPOSITIONAL = "люке уровня \"гамма\"",
	)

/obj/machinery/door/airlock/hatch/gamma/attackby(obj/item/I, mob/user, params)
	if(!issilicon(user) && isElectrified() && shock(user, 75))
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/detective_scanner))
		return ATTACK_CHAIN_PROCEED

	if(istype(I, /obj/item/grenade/plastic/c4))
		add_fingerprint(user)
		to_chat(user, span_warning("Люк покрыт составом, который препятствует прилипанию кумулятивного заряда!"))
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/mecha_parts/mecha_equipment/rcd) || istype(I, /obj/item/rcd))
		add_fingerprint(user)
		to_chat(user, span_warning("Люк изготовлен из современного композитного материала, который невозможно разобрать с помощью RCD."))
		return ATTACK_CHAIN_BLOCKED_ALL

	return ..()

/obj/machinery/door/airlock/hatch/gamma/welder_act(mob/user, obj/item/I)
	if(shock_user(user, 75))
		return
	if(operating || !density)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, amount = 0, volume = I.tool_volume))
		return
	welded = !welded
	visible_message(span_notice("[user.declent_ru(NOMINATIVE)] [welded ? "приварива[PLUR_ET_YUT(src)]" : "отваривае[PLUR_ET_YUT(src)]"] [declent_ru(ACCUSATIVE)]!"),\
					span_notice("Вы [welded ? "привариваете" : "отвариваете"] [declent_ru(ACCUSATIVE)]!"),\
					span_italics("Вы слышите сварку."))
	update_icon()

/obj/machinery/door/airlock/maintenance_hatch
	name = "maintenance hatch"
	icon = 'icons/obj/doors/airlocks/hatch/maintenance.dmi'
	overlays_file = 'icons/obj/doors/airlocks/hatch/overlays.dmi'
	note_overlay_file = 'icons/obj/doors/airlocks/hatch/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_mhatch
	paintable = FALSE

/obj/machinery/door/airlock/maintenance_hatch/get_ru_names()
	return alist(
		NOMINATIVE = "технический люк",
		GENITIVE = "технического люка",
		DATIVE = "техническому люку",
		ACCUSATIVE = "технический люк",
		INSTRUMENTAL = "техническим люком",
		PREPOSITIONAL = "техническом люке",
	)

/obj/machinery/door/airlock/hatch/secure
	aiControlDisabled = TRUE
	hackProof = TRUE

//////////////////////////////////
/*
	High Security Airlocks
*/

/obj/machinery/door/airlock/highsecurity
	name = "high tech security airlock"
	icon = 'icons/obj/doors/airlocks/highsec/highsec.dmi'
	overlays_file = 'icons/obj/doors/airlocks/highsec/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_highsecurity
	explosion_block = 2
	normal_integrity = 500
	security_level = 1
	damage_deflection = 30
	paintable = FALSE

/obj/machinery/door/airlock/highsecurity/get_ru_names()
	return alist(
		NOMINATIVE = "высокотехнологичный защищённый шлюз",
		GENITIVE = "высокотехнологичного защищённого шлюза",
		DATIVE = "высокотехнологичному защищённому шлюзу",
		ACCUSATIVE = "высокотехнологичный защищённый шлюз",
		INSTRUMENTAL = "высокотехнологичным защищённым шлюзом",
		PREPOSITIONAL = "высокотехнологичном защищённом шлюзе",
	)

/obj/machinery/door/airlock/highsecurity/rcd_deconstruct_act(mob/user, obj/item/rcd/our_rcd)
	if(!our_rcd.canRwall)
		balloon_alert(user, "нельзя деконструировать!")
		return RCD_NO_ACT
	. = ..()

/obj/machinery/door/airlock/highsecurity/red
	name = "secure armory airlock"
	hackProof = TRUE
	aiControlDisabled = AICONTROLDISABLED_ON

/obj/machinery/door/airlock/highsecurity/red/get_ru_names()
	return alist(
		NOMINATIVE = "защищённый шлюз оружейной",
		GENITIVE = "защищённого шлюза оружейной",
		DATIVE = "защищённому шлюзу оружейной",
		ACCUSATIVE = "защищённый шлюз оружейной",
		INSTRUMENTAL = "защищённым шлюзом оружейной",
		PREPOSITIONAL = "защищённом шлюзе оружейной",
	)

/obj/machinery/door/airlock/highsecurity/red/Initialize(mapload)
	. = ..()
	if(!is_station_level(z))
		return
	RegisterSignal(SSsecurity_level, COMSIG_SECURITY_LEVEL_CHANGED, PROC_REF(on_security_level_update))

/obj/machinery/door/airlock/highsecurity/red/proc/on_security_level_update(datum/source, previous_level_number, new_level_number)
	SIGNAL_HANDLER

	if(new_level_number >= SEC_LEVEL_RED)
		unlock(TRUE)
	else
		lock(TRUE)

/obj/machinery/door/airlock/highsecurity/red/attackby(obj/item/I, mob/user, params)
	if(!issilicon(user) && isElectrified() && shock(user, 75))
		add_fingerprint(user)
		return ATTACK_CHAIN_BLOCKED_ALL

	if(istype(I, /obj/item/detective_scanner))
		return ATTACK_CHAIN_PROCEED

	return ..()

/obj/machinery/door/airlock/highsecurity/red/welder_act(mob/user, obj/item/I)
	if(shock_user(user, 75))
		return
	if(operating || !density)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	welded = !welded
	visible_message(span_notice("[user.declent_ru(NOMINATIVE)] [welded ? "приварива[PLUR_ET_YUT(src)]" : "отваривае[PLUR_ET_YUT(src)]"] [declent_ru(ACCUSATIVE)]!"),\
					span_notice("Вы [welded ? "привариваете" : "отвариваете"] [declent_ru(ACCUSATIVE)]!"),\
					span_italics("Вы слышите сварку."))
	update_icon()

//////////////////////////////////
/*
	Shuttle Airlocks
*/

/obj/machinery/door/airlock/shuttle
	name = "shuttle airlock"
	icon = 'icons/obj/doors/airlocks/shuttle/shuttle.dmi'
	overlays_file = 'icons/obj/doors/airlocks/shuttle/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_shuttle
	paintable = FALSE

/obj/machinery/door/airlock/shuttle/get_ru_names()
	return alist(
		NOMINATIVE = "шлюз шаттла",
		GENITIVE = "шлюза шаттла",
		DATIVE = "шлюзу шаттла",
		ACCUSATIVE = "шлюз шаттла",
		INSTRUMENTAL = "шлюзом шаттла",
		PREPOSITIONAL = "шлюзе шаттла",
	)

/obj/machinery/door/airlock/shuttle/glass
	opacity = FALSE
	glass = TRUE

/obj/machinery/door/airlock/abductor
	name = "alien airlock"
	desc = "С текущим уровнем технологий человечества на взлом этого продвинутого шлюза могут уйти годы... а может, стоит попробовать отвёртку?"
	icon = 'icons/obj/doors/airlocks/abductor/abductor_airlock.dmi'
	overlays_file = 'icons/obj/doors/airlocks/abductor/overlays.dmi'
	note_overlay_file = 'icons/obj/doors/airlocks/external/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_abductor
	damage_deflection = 30
	explosion_block = 3
	hackProof = TRUE
	aiControlDisabled = AICONTROLDISABLED_ON
	normal_integrity = 700
	security_level = 1
	paintable = FALSE

/obj/machinery/door/airlock/abductor/get_ru_names()
	return alist(
		NOMINATIVE = "инопланетный шлюз",
		GENITIVE = "инопланетного шлюза",
		DATIVE = "инопланетному шлюзу",
		ACCUSATIVE = "инопланетный шлюз",
		INSTRUMENTAL = "инопланетным шлюзом",
		PREPOSITIONAL = "инопланетном шлюзе",
	)

//////////////////////////////////
/*
	Cult Airlocks
*/

/obj/machinery/door/airlock/cult
	name = "cult airlock"
	icon = 'icons/obj/doors/airlocks/cult/runed/cult.dmi'
	overlays_file = 'icons/obj/doors/airlocks/cult/runed/cult-overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_cult
	damage_deflection = 10
	hackProof = TRUE
	aiControlDisabled = AICONTROLDISABLED_ON
	paintable = FALSE
	/// Spawns an effect when opening
	var/openingoverlaytype = /obj/effect/temp_visual/cult/door
	/// Will the door let anyone through
	var/friendly = FALSE
	/// Is this door currently concealed
	var/stealthy = FALSE
	/// Door sprite when concealed
	var/stealth_icon = 'icons/obj/doors/airlocks/station/maintenance.dmi'
	/// Door overlays when concealed (Bolt lights, maintenance panel, etc.)
	var/stealth_overlays = 'icons/obj/doors/airlocks/station/overlays.dmi'
	/// Is the concealed airlock glass
	var/stealth_glass = FALSE
	/// Opacity when concealed (For glass doors)
	var/stealth_opacity = TRUE
	/// Inner airlock material (Glass, plasteel)
	var/stealth_airlock_material = null

/obj/machinery/door/airlock/cult/get_ru_names()
	return alist(
		NOMINATIVE = "шлюз культа",
		GENITIVE = "шлюза культа",
		DATIVE = "шлюзу культа",
		ACCUSATIVE = "шлюз культа",
		INSTRUMENTAL = "шлюзом культа",
		PREPOSITIONAL = "шлюзе культа",
	)

/obj/machinery/door/airlock/cult_fake
	name = "cult airlock"
	icon = 'icons/obj/doors/airlocks/cult/runed/cult.dmi'
	overlays_file = 'icons/obj/doors/airlocks/cult/runed/cult-overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_cult_fake

/obj/machinery/door/airlock/cult_fake/get_ru_names()
	return alist(
		NOMINATIVE = "шлюз культа",
		GENITIVE = "шлюза культа",
		DATIVE = "шлюзу культа",
		ACCUSATIVE = "шлюз культа",
		INSTRUMENTAL = "шлюзом культа",
		PREPOSITIONAL = "шлюзе культа",
	)

/obj/machinery/door/airlock/cult_fake/Initialize(mapload)
	. = ..()
	icon = SSticker.cultdat?.airlock_runed_icon_file
	overlays_file = SSticker.cultdat?.airlock_runed_overlays_file
	update_icon()

/obj/machinery/door/airlock/cult/Initialize(mapload)
	. = ..()
	icon = SSticker.cultdat?.airlock_runed_icon_file
	overlays_file = SSticker.cultdat?.airlock_runed_overlays_file
	update_icon()
	new openingoverlaytype(loc)

/obj/machinery/door/airlock/cult/canAIControl(mob/user)
	return (iscultist(user) && !isAllPowerLoss())

/obj/machinery/door/airlock/cult/allowed(mob/living/L)
	if(!density)
		return TRUE
	if(friendly || iscultist(L) || isshade(L)|| isconstruct(L))
		if(!stealthy)
			new openingoverlaytype(loc)
		return TRUE
	else
		if(!stealthy)
			new /obj/effect/temp_visual/cult/sac(loc)
			var/atom/throwtarget
			throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(L, src)))
			SEND_SOUND(L, pick(sound('sound/hallucinations/turn_around1.ogg', 0, TRUE, 50), sound('sound/hallucinations/turn_around2.ogg', 0, TRUE, 50)))
			L.Weaken(4 SECONDS)
			L.throw_at(throwtarget, 5, 1,src)
		return FALSE

/obj/machinery/door/airlock/cult/cult_conceal()
	icon = stealth_icon
	overlays_file = stealth_overlays
	set_opacity(stealth_opacity)
	glass = stealth_glass
	airlock_material = stealth_airlock_material
	name = "airlock"
	desc = "Оно открывается и закрывается. Фантастика!"
	stealthy = TRUE
	update_icon()

/obj/machinery/door/airlock/cult/cult_reveal()
	icon = SSticker.cultdat?.airlock_runed_icon_file
	overlays_file = SSticker.cultdat?.airlock_runed_overlays_file
	set_opacity(initial(opacity))
	glass = initial(glass)
	airlock_material = initial(airlock_material)
	name = initial(name)
	desc = initial(desc)
	stealthy = initial(stealthy)
	update_icon()

/obj/machinery/door/airlock/cult/narsie_act()
	return

/obj/machinery/door/airlock/cult/ratvar_act()
	new /obj/machinery/door/airlock/clockwork(get_turf(src))
	qdel(src)

/obj/machinery/door/airlock/cult/friendly
	friendly = TRUE

/obj/machinery/door/airlock/cult/glass
	glass = TRUE
	opacity = FALSE

/obj/machinery/door/airlock/cult_fake/glass
	glass = TRUE
	opacity = FALSE

/obj/machinery/door/airlock/cult/glass/Initialize(mapload)
	. = ..()
	update_icon()

/obj/machinery/door/airlock/cult/glass/friendly
	friendly = TRUE

/obj/machinery/door/airlock/cult/unruned
	icon = 'icons/obj/doors/airlocks/cult/unruned/cult.dmi'
	overlays_file = 'icons/obj/doors/airlocks/cult/unruned/cult-overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_cult/unruned
	openingoverlaytype = /obj/effect/temp_visual/cult/door/unruned

/obj/machinery/door/airlock/cult/unruned/Initialize(mapload)
	. = ..()
	icon = SSticker.cultdat?.airlock_unruned_icon_file
	overlays_file = SSticker.cultdat?.airlock_unruned_overlays_file
	update_icon()

/obj/machinery/door/airlock/cult/unruned/friendly
	friendly = TRUE

/obj/machinery/door/airlock/cult/unruned/glass
	glass = TRUE
	opacity = FALSE

/obj/machinery/door/airlock/cult/unruned/glass/Initialize(mapload)
	. = ..()
	update_icon()

/obj/machinery/door/airlock/cult/unruned/glass/friendly
	friendly = TRUE

/obj/machinery/door/airlock/cult/weak
	name = "brittle cult airlock"
	desc = "Шлюз, поспешно искажённый кровавой магией; в этом состоянии он необычайно хрупок."
	normal_integrity = 150
	damage_deflection = 5
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/obj/machinery/door/airlock/cult/weak/get_ru_names()
	return alist(
		NOMINATIVE = "хрупкий шлюз культа",
		GENITIVE = "хрупкого шлюза культа",
		DATIVE = "хрупкому шлюзу культа",
		ACCUSATIVE = "хрупкий шлюз культа",
		INSTRUMENTAL = "хрупким шлюзом культа",
		PREPOSITIONAL = "хрупком шлюзе культа",
	)

//////////////////////////////////
/*
	Clockwork Airlocks
*/

/obj/machinery/door/airlock/clockwork
	name = "clockwork airlock"
	icon = 'icons/obj/doors/airlocks/clockwork/pinion_airlock.dmi'
	overlays_file = 'icons/obj/doors/airlocks/clockwork/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/door_assembly_clock
	damage_deflection = 10
	hackProof = TRUE
	aiControlDisabled = AICONTROLDISABLED_ON
	paintable = FALSE
	/// Will the door let anyone through
	var/friendly = FALSE

/obj/machinery/door/airlock/clockwork/get_ru_names()
	return alist(
		NOMINATIVE = "шлюз часового механизма",
		GENITIVE = "шлюза часового механизма",
		DATIVE = "шлюзу часового механизма",
		ACCUSATIVE = "шлюз часового механизма",
		INSTRUMENTAL = "шлюзом часового механизма",
		PREPOSITIONAL = "шлюзе часового механизма",
	)

/obj/machinery/door/airlock/clockwork/Initialize(mapload)
	. = ..()
	new /obj/effect/temp_visual/ratvar/door(get_turf(src))

/obj/machinery/door/airlock/clockwork/canAIControl(mob/user)
	return (isclocker(user) && !isAllPowerLoss())

/obj/machinery/door/airlock/clockwork/allowed(mob/living/L)
	if(!density)
		return TRUE
	if(friendly || isclocker(L))
		return TRUE
	else
		new /obj/effect/temp_visual/ratvar/door(loc)
		var/atom/throwtarget
		throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(L, src)))
		SEND_SOUND(L, pick(sound('sound/hallucinations/turn_around1.ogg', 0, TRUE, 50), sound('sound/hallucinations/turn_around2.ogg', 0, TRUE, 50)))
		L.Weaken(4 SECONDS)
		L.throw_at(throwtarget, 5, 1,src)
		return FALSE

/obj/machinery/door/airlock/clockwork/narsie_act()
	new /obj/machinery/door/airlock/cult(get_turf(src))
	qdel(src)

/obj/machinery/door/airlock/clockwork/ratvar_act()
	return

/obj/machinery/door/airlock/clockwork/friendly
	friendly = TRUE

/obj/machinery/door/airlock/clockwork/glass
	glass = TRUE
	opacity = FALSE

/obj/machinery/door/airlock/clockwork/glass/friendly
	friendly = TRUE

/obj/machinery/door/airlock/clockwork/weak
	name = "brittle clockwork airlock"
	desc = "Шлюз, вручную обращённый в латунную движущуюся конструкцию."
	normal_integrity = 150
	damage_deflection = 5
	armor = list(MELEE = 0, BULLET = 0, LASER = 0,ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

/obj/machinery/door/airlock/clockwork/weak/get_ru_names()
	return alist(
		NOMINATIVE = "хрупкий шлюз часового механизма",
		GENITIVE = "хрупкого шлюза часового механизма",
		DATIVE = "хрупкому шлюзу часового механизма",
		ACCUSATIVE = "хрупкий шлюз часового механизма",
		INSTRUMENTAL = "хрупким шлюзом часового механизма",
		PREPOSITIONAL = "хрупком шлюзе часового механизма",
	)

//////////////////////////////////
/*
	Syndie airlocks by Furukai
*/

/obj/machinery/door/airlock/syndicate
	name = "evil looking airlock"
	desc = "Зачем у него эти вентиляторы?"
	overlays_file = 'icons/obj/doors/airlocks/syndicate/overlays.dmi'
	note_overlay_file = 'icons/obj/doors/airlocks/syndicate/overlays.dmi'
	paintable = FALSE

/obj/machinery/door/airlock/syndicate/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз",
		GENITIVE = "зловещего шлюза",
		DATIVE = "зловещему шлюзу",
		ACCUSATIVE = "зловещий шлюз",
		INSTRUMENTAL = "зловещим шлюзом",
		PREPOSITIONAL = "зловещем шлюзе",
	)

/obj/machinery/door/airlock/syndicate/build_access_electronics()
	access_electronics = new /obj/item/access_control/syndicate(src)
	access_electronics.selected_accesses = length(req_access) ? req_access : list()
	access_electronics.one_access = check_one_access

/obj/machinery/door/airlock/syndicate/security
	name = "evil looking security airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/security.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_sec
	normal_integrity = 500

/obj/machinery/door/airlock/syndicate/security/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз охраны",
		GENITIVE = "зловещего шлюза охраны",
		DATIVE = "зловещему шлюзу охраны",
		ACCUSATIVE = "зловещий шлюз охраны",
		INSTRUMENTAL = "зловещим шлюзом охраны",
		PREPOSITIONAL = "зловещем шлюзе охраны",
	)

/obj/machinery/door/airlock/syndicate/security/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 450

/obj/machinery/door/airlock/syndicate/public
	name = "evil looking public airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/public.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_public
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/public/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий общественный шлюз",
		GENITIVE = "зловещего общественного шлюза",
		DATIVE = "зловещему общественному шлюзу",
		ACCUSATIVE = "зловещий общественный шлюз",
		INSTRUMENTAL = "зловещим общественным шлюзом",
		PREPOSITIONAL = "зловещем общественном шлюзе",
	)

/obj/machinery/door/airlock/syndicate/public/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 300

/obj/machinery/door/airlock/syndicate/atmos
	name = "evil looking atmos airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/atmos.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_atmos
	normal_integrity = 400

/obj/machinery/door/airlock/syndicate/atmos/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий атмосферный шлюз",
		GENITIVE = "зловещего атмосферного шлюза",
		DATIVE = "зловещему атмосферному шлюзу",
		ACCUSATIVE = "зловещий атмосферный шлюз",
		INSTRUMENTAL = "зловещим атмосферным шлюзом",
		PREPOSITIONAL = "зловещем атмосферном шлюзе",
	)

/obj/machinery/door/airlock/syndicate/atmos/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/maintenance
	name = "evil looking maintenance airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/maintenance.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_maint

/obj/machinery/door/airlock/syndicate/maintenance/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий технический шлюз",
		GENITIVE = "зловещего технического шлюза",
		DATIVE = "зловещему техническому шлюзу",
		ACCUSATIVE = "зловещий технический шлюз",
		INSTRUMENTAL = "зловещим техническим шлюзом",
		PREPOSITIONAL = "зловещем техническом шлюзе",
	)

/obj/machinery/door/airlock/syndicate/maintenance/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 250

/obj/machinery/door/airlock/syndicate/medical
	name = "evil looking medbay airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/medical.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_med
	normal_integrity = 400

/obj/machinery/door/airlock/syndicate/medical/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз медотсека",
		GENITIVE = "зловещего шлюза медотсека",
		DATIVE = "зловещему шлюзу медотсека",
		ACCUSATIVE = "зловещий шлюз медотсека",
		INSTRUMENTAL = "зловещим шлюзом медотсека",
		PREPOSITIONAL = "зловещем шлюзе медотсека",
	)

/obj/machinery/door/airlock/syndicate/medical/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/cargo
	name = "evil looking cargo airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/cargo.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_cargo
	normal_integrity = 400

/obj/machinery/door/airlock/syndicate/cargo/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз карго",
		GENITIVE = "зловещего шлюза карго",
		DATIVE = "зловещему шлюзу карго",
		ACCUSATIVE = "зловещий шлюз карго",
		INSTRUMENTAL = "зловещим шлюзом карго",
		PREPOSITIONAL = "зловещем шлюзе карго",
	)

/obj/machinery/door/airlock/syndicate/cargo/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/research
	name = "evil looking research airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/research.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_research
	normal_integrity = 400

/obj/machinery/door/airlock/syndicate/research/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз исследований",
		GENITIVE = "зловещего шлюза исследований",
		DATIVE = "зловещему шлюзу исследований",
		ACCUSATIVE = "зловещий шлюз исследований",
		INSTRUMENTAL = "зловещим шлюзом исследований",
		PREPOSITIONAL = "зловещем шлюзе исследований",
	)

/obj/machinery/door/airlock/syndicate/research/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/engineering
	name = "evil looking engineering airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/engineering.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_engi
	normal_integrity = 450

/obj/machinery/door/airlock/syndicate/engineering/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз инженерии",
		GENITIVE = "зловещего шлюза инженерии",
		DATIVE = "зловещему шлюзу инженерии",
		ACCUSATIVE = "зловещий шлюз инженерии",
		INSTRUMENTAL = "зловещим шлюзом инженерии",
		PREPOSITIONAL = "зловещем шлюзе инженерии",
	)

/obj/machinery/door/airlock/syndicate/engineering/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 400

/obj/machinery/door/airlock/syndicate/command
	name = "evil looking command airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/command.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_com
	normal_integrity = 500

/obj/machinery/door/airlock/syndicate/command/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий шлюз командования",
		GENITIVE = "зловещего шлюза командования",
		DATIVE = "зловещему шлюзу командования",
		ACCUSATIVE = "зловещий шлюз командования",
		INSTRUMENTAL = "зловещим шлюзом командования",
		PREPOSITIONAL = "зловещем шлюзе командования",
	)

/obj/machinery/door/airlock/syndicate/command/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 450

/obj/machinery/door/airlock/syndicate/freezer
	name = "evil looking freezer airlock"
	desc = "Внутри даже не холодно..."
	icon = 'icons/obj/doors/airlocks/syndicate/freezer.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_freezer
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/freezer/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий морозильный шлюз",
		GENITIVE = "зловещего морозильного шлюза",
		DATIVE = "зловещему морозильному шлюзу",
		ACCUSATIVE = "зловещий морозильный шлюз",
		INSTRUMENTAL = "зловещим морозильным шлюзом",
		PREPOSITIONAL = "зловещем морозильном шлюзе",
	)

/obj/machinery/door/airlock/syndicate/freezer/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 300

/obj/machinery/door/airlock/syndicate/extmai
	name = "evil looking external maintenance airlock"
	icon = 'icons/obj/doors/airlocks/syndicate/maintenanceexternal.dmi'
	assemblytype = /obj/structure/door_assembly/syndicate/door_assembly_syndie_extmai
	normal_integrity = 350

/obj/machinery/door/airlock/syndicate/extmai/get_ru_names()
	return alist(
		NOMINATIVE = "зловещий внешний технический шлюз",
		GENITIVE = "зловещего внешнего технического шлюза",
		DATIVE = "зловещему внешнему техническому шлюзу",
		ACCUSATIVE = "зловещий внешний технический шлюз",
		INSTRUMENTAL = "зловещим внешним техническим шлюзом",
		PREPOSITIONAL = "зловещем внешнем техническом шлюзе",
	)

/obj/machinery/door/airlock/syndicate/extmai/glass
	opacity = FALSE
	glass = TRUE
	normal_integrity = 300

/obj/machinery/door/airlock/syndicate/extmai/glass/attack_hand(mob/living/carbon/human/user)
	. = ..()
	if(user.a_intent == INTENT_HARM && ishuman(user) && (user.dna.species.obj_damage + user.physiology.punch_obj_damage > 0))
		return

/obj/machinery/door/airlock/syndicate/extmai/glass/jail
	name = "Cell"
	locked = TRUE
	req_access = list(ACCESS_SYNDICATE_COMMAND)
	id_tag = "syndicate_jail_cell"
	resistance_flags = INDESTRUCTIBLE

/obj/machinery/door/airlock/syndicate/extmai/glass/jail/get_ru_names()
	return alist(
		NOMINATIVE = "камера",
		GENITIVE = "камеры",
		DATIVE = "камере",
		ACCUSATIVE = "камеру",
		INSTRUMENTAL = "камерой",
		PREPOSITIONAL = "камере",
	)

/*
	Misc Airlocks
*/

//Terribly sorry for the code doubling, but things go derpy otherwise.
/obj/machinery/door/airlock/multi_tile
	name = "large airlock"
	dir = EAST
	width = 2
	icon = 'icons/obj/doors/airlocks/glass_large/glass_large.dmi'
	overlays_file = 'icons/obj/doors/airlocks/glass_large/overlays.dmi'
	note_overlay_file = 'icons/obj/doors/airlocks/glass_large/overlays.dmi'
	assemblytype = /obj/structure/door_assembly/multi_tile
	paintable = FALSE

/obj/machinery/door/airlock/multi_tile/get_ru_names()
	return alist(
		NOMINATIVE = "большой шлюз",
		GENITIVE = "большого шлюза",
		DATIVE = "большому шлюзу",
		ACCUSATIVE = "большой шлюз",
		INSTRUMENTAL = "большим шлюзом",
		PREPOSITIONAL = "большом шлюзе",
	)

/obj/machinery/door/airlock/multi_tile/narsie_act()
	return

/obj/machinery/door/airlock/multi_tile/ratvar_act()
	return

/obj/machinery/door/airlock/multi_tile/glass
	opacity = FALSE
	glass = TRUE

/*
	Moonpost prefabs
*/
/obj/machinery/door/airlock/moonoutpost_emagged
	density = 0
	icon_state = "open"
	id_tag = "awaydorm4"
	locked = 1
	name = "Dorm 1"
	opacity = 0
	obj_flags = parent_type::obj_flags|EMAGGED

/obj/machinery/door/airlock/moonoutpost_emagged/get_ru_names()
	return alist(
		NOMINATIVE = "дормиторий 1",
		GENITIVE = "дормитория 1",
		DATIVE = "дормиторию 1",
		ACCUSATIVE = "дормиторий 1",
		INSTRUMENTAL = "дормиторием 1",
		PREPOSITIONAL = "дормитории 1",
	)

/obj/machinery/door/airlock/research/moonoutpost_emagged
	density = 0
	icon_state = "open"
	locked = 1
	name = "Xenobiology Lab"
	opacity = 0
	req_access = list(271)
	obj_flags = parent_type::obj_flags|EMAGGED

/obj/machinery/door/airlock/research/moonoutpost_emagged/get_ru_names()
	return alist(
		NOMINATIVE = "ксенобиологическая лаборатория",
		GENITIVE = "ксенобиологической лаборатории",
		DATIVE = "ксенобиологической лаборатории",
		ACCUSATIVE = "ксенобиологическую лабораторию",
		INSTRUMENTAL = "ксенобиологической лабораторией",
		PREPOSITIONAL = "ксенобиологической лаборатории",
	)

/obj/machinery/door/airlock/command/moonoutpost_emagged
	density = 0
	icon_state = "open"
	locked = 1
	name = "Research Director's Office"
	opacity = 0
	req_access = list(271)
	obj_flags = parent_type::obj_flags|EMAGGED

/obj/machinery/door/airlock/command/moonoutpost_emagged/get_ru_names()
	return alist(
		NOMINATIVE = "кабинет научного руководителя",
		GENITIVE = "кабинета научного руководителя",
		DATIVE = "кабинету научного руководителя",
		ACCUSATIVE = "кабинет научного руководителя",
		INSTRUMENTAL = "кабинетом научного руководителя",
		PREPOSITIONAL = "кабинете научного руководителя",
	)

/obj/machinery/door/airlock/public/glass/moonoutpost_emagged
	density = 0
	icon_state = "open"
	locked = 1
	name = "Dormitories"
	obj_flags = parent_type::obj_flags|EMAGGED


/obj/machinery/door/airlock/public/glass/moonoutpost_emagged/get_ru_names()
	return alist(
		NOMINATIVE = "дормиторий",
		GENITIVE = "дормитория",
		DATIVE = "дормиторию",
		ACCUSATIVE = "дормиторий",
		INSTRUMENTAL = "дормиторием",
		PREPOSITIONAL = "дормитории",
	)

/*
	Centcom
*/
/obj/machinery/door/airlock/gold/glass/centcom_no_emag
	frequency = 2000
	obj_flags = parent_type::obj_flags|NO_EMAG
	id_tag = "CC-OP3-Ext"
	locked = 1
	name = "Zone 3"

/obj/machinery/door/airlock/gold/glass/centcom_no_emag/get_ru_names()
	return alist(
		NOMINATIVE = "зона 3",
		GENITIVE = "зоны 3",
		DATIVE = "зоне 3",
		ACCUSATIVE = "зону 3",
		INSTRUMENTAL = "зоной 3",
		PREPOSITIONAL = "зоне 3",
	)
