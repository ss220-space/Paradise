/obj/item/cartridge
	name = "generic cartridge"
	desc = "A data cartridge for portable microcomputers."
	icon = 'icons/obj/pda.dmi'
	icon_state = "cart"
	item_state = "electronic"
	w_class = WEIGHT_CLASS_TINY

	var/obj/item/integrated_radio/radio = null

	var/charges = 0

	var/list/stored_data = list()
	var/list/programs = list()
	var/list/messenger_plugins = list()

/obj/item/cartridge/Destroy()
	QDEL_NULL(radio)
	QDEL_LIST(programs)
	QDEL_LIST(messenger_plugins)
	return ..()

/obj/item/cartridge/proc/update_programs(obj/item/pda/pda)
	for(var/A in programs)
		var/datum/data/pda/P = A
		P.pda = pda
	for(var/A in messenger_plugins)
		var/datum/data/pda/messenger_plugin/P = A
		P.pda = pda

/obj/item/cartridge/proc/stamp_act(stamp)
	var/result = FALSE
	for(var/A in programs)
		var/datum/data/pda/P = A
		result = result || P.stamp_act(stamp)
	for(var/A in messenger_plugins)
		var/datum/data/pda/messenger_plugin/P = A
		result = result || P.stamp_act(stamp)
	return result

/obj/item/cartridge/proc/on_id_updated()
	for(var/A in programs)
		var/datum/data/pda/P = A
		P.on_id_updated()
	for(var/A in messenger_plugins)
		var/datum/data/pda/messenger_plugin/P = A
		P.on_id_updated()

/obj/item/cartridge/engineering
	name = "Power-ON Cartridge"
	icon_state = "cart-e"
	programs = list(
		new/datum/data/pda/app/power,
	)

/obj/item/cartridge/atmos
	name = "BreatheDeep Cartridge"
	icon_state = "cart-a"
	programs = list(new/datum/data/pda/utility/scanmode/gas)

/obj/item/cartridge/medical
	name = "Med-U Cartridge"
	icon_state = "cart-m"
	programs = list(
		new/datum/data/pda/app/crew_records/medical,
		new/datum/data/pda/utility/scanmode/medical,
	)

/obj/item/cartridge/chemistry
	name = "ChemWhiz Cartridge"
	icon_state = "cart-chem"
	programs = list(new/datum/data/pda/utility/scanmode/reagent)

/obj/item/cartridge/security
	name = "R.O.B.U.S.T. Cartridge"
	icon_state = "cart-s"
	programs = list(
		new/datum/data/pda/app/crew_records/security,
		new/datum/data/pda/app/secbot_control,
	)

/obj/item/cartridge/security/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/beepsky(src)

/obj/item/cartridge/detective
	name = "D.E.T.E.C.T. Cartridge"
	icon_state = "cart-s"
	programs = list(
		new/datum/data/pda/app/crew_records/medical,
		new/datum/data/pda/utility/scanmode/medical,
		new/datum/data/pda/app/crew_records/security,
	)

/obj/item/cartridge/janitor
	name = "CustodiPRO Cartridge"
	gender = MALE
	desc = "Локатор уборщика показывает, где находятся швабры, вёдра, тележки и чистоботы."
	icon_state = "cart-j"
	programs = list(new/datum/data/pda/app/janitor)

/obj/item/cartridge/janitor/get_ru_names()
	return alist(
		NOMINATIVE = "картридж \"Клининг-ПРО\"",
		GENITIVE = "картриджа \"Клининг-ПРО\"",
		DATIVE = "картриджу \"Клининг-ПРО\"",
		ACCUSATIVE = "картридж \"Клининг-ПРО\"",
		INSTRUMENTAL = "картриджем \"Клининг-ПРО\"",
		PREPOSITIONAL = "картридже \"Клининг-ПРО\"",
	)

/obj/item/cartridge/lawyer
	name = "P.R.O.V.E. Cartridge"
	icon_state = "cart-s"
	programs = list(new/datum/data/pda/app/crew_records/security)

/obj/item/cartridge/clown
	name = "Honkworks 5.0"
	gender = MALE
	desc = "Картридж клоуна. Даже КПК иногда хочется похонкать."
	icon_state = "cart-clown"
	charges = 5
	programs = list(new/datum/data/pda/utility/honk)
	messenger_plugins = list(new/datum/data/pda/messenger_plugin/virus/clown)

/obj/item/cartridge/clown/get_ru_names()
	return alist(
		NOMINATIVE = "картридж \"Хонкворкс 5.0\"",
		GENITIVE = "картриджа \"Хонкворкс 5.0\"",
		DATIVE = "картриджу \"Хонкворкс 5.0\"",
		ACCUSATIVE = "картридж \"Хонкворкс 5.0\"",
		INSTRUMENTAL = "картриджем \"Хонкворкс 5.0\"",
		PREPOSITIONAL = "картридже \"Хонкворкс 5.0\"",
	)

/obj/item/cartridge/mime
	name = "Gestur-O 1000"
	gender = MALE
	desc = "Картридж мима для розыгрышей в полной тишине."
	icon_state = "cart-mi"
	charges = 5
	messenger_plugins = list(new/datum/data/pda/messenger_plugin/virus/mime)

/obj/item/cartridge/mime/get_ru_names()
	return alist(
		NOMINATIVE = "картридж \"Жест-О 1000\"",
		GENITIVE = "картриджа \"Жест-О 1000\"",
		DATIVE = "картриджу \"Жест-О 1000\"",
		ACCUSATIVE = "картридж \"Жест-О 1000\"",
		INSTRUMENTAL = "картриджем \"Жест-О 1000\"",
		PREPOSITIONAL = "картридже \"Жест-О 1000\"",
	)

/*
/obj/item/cartridge/botanist
	name = "Green Thumb v4.20"
	icon_state = "cart-b"
	access_flora = 1
*/

/obj/item/cartridge/signal
	name = "generic signaler cartridge"
	desc = "A data cartridge with an integrated radio signaler module."
	programs = list(new/datum/data/pda/app/signaller)

/obj/item/cartridge/signal/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/signal(src)

/obj/item/cartridge/signal/toxins
	name = "Signal Ace 2"
	desc = "Complete with integrated radio signaler!"
	icon_state = "cart-tox"
	programs = list(
		new/datum/data/pda/utility/scanmode/gas,
		new/datum/data/pda/utility/scanmode/reagent,
		new/datum/data/pda/app/signaller,
	)

/obj/item/cartridge/quartermaster
	name = "Space Parts & Space Vendors Cartridge"
	desc = "Perfect for the Quartermaster on the go!"
	icon_state = "cart-q"
	programs = list(
		new/datum/data/pda/app/supply,
		new/datum/data/pda/app/mule_control,
	)

/obj/item/cartridge/quartermaster/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/mule(src)

/obj/item/cartridge/head
	name = "Easy-Record DELUXE"
	icon_state = "cart-h"
	programs = list(new/datum/data/pda/app/status_display)

/obj/item/cartridge/hop
	name = "HumanResources9001"
	icon_state = "cart-h"
	programs = list(
		new/datum/data/pda/app/crew_records/security,
		new/datum/data/pda/app/janitor,
		new/datum/data/pda/app/supply,
		new/datum/data/pda/app/mule_control,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/hop/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/mule(src)

/obj/item/cartridge/hos
	name = "R.O.B.U.S.T. DELUXE"
	icon_state = "cart-hos"
	programs = list(
		new/datum/data/pda/app/crew_records/security,
		new/datum/data/pda/app/secbot_control,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/hos/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/beepsky(src)

/obj/item/cartridge/ce
	name = "Power-On DELUXE"
	icon_state = "cart-ce"
	programs = list(
		new/datum/data/pda/app/power,
		new/datum/data/pda/utility/scanmode/gas,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/cmo
	name = "Med-U DELUXE"
	icon_state = "cart-cmo"
	programs = list(
		new/datum/data/pda/app/crew_records/medical,
		new/datum/data/pda/utility/scanmode/medical,
		new/datum/data/pda/utility/scanmode/reagent,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/rd
	name = "Signal Ace DELUXE"
	icon_state = "cart-rd"
	programs = list(
		new/datum/data/pda/utility/scanmode/gas,
		new/datum/data/pda/utility/scanmode/reagent,
		new/datum/data/pda/app/signaller,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/rd/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/signal(src)

/obj/item/cartridge/captain
	name = "Value-PAK Cartridge"
	desc = "Now with 200% more value!"
	icon_state = "cart-c"
	programs = list(
		new/datum/data/pda/app/power,
		new/datum/data/pda/utility/scanmode/gas,
		new/datum/data/pda/app/crew_records/medical,
		new/datum/data/pda/utility/scanmode/medical,
		new/datum/data/pda/utility/scanmode/reagent,
		new/datum/data/pda/app/crew_records/security,
		new/datum/data/pda/app/secbot_control,
		new/datum/data/pda/app/janitor,
		new/datum/data/pda/app/supply,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/captain/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/beepsky(src)

/obj/item/cartridge/supervisor
	name = "Easy-Record DELUXE"
	icon_state = "cart-h"
	programs = list(
		new/datum/data/pda/app/crew_records/security,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/centcom
	name = "Value-PAK Cartridge"
	desc = "Now with 200% more value!"
	icon_state = "cart-c"
	programs = list(
		new/datum/data/pda/app/power,
		new/datum/data/pda/utility/scanmode/gas,
		new/datum/data/pda/app/crew_records/medical,
		new/datum/data/pda/utility/scanmode/medical,
		new/datum/data/pda/utility/scanmode/reagent,
		new/datum/data/pda/app/crew_records/security,
		new/datum/data/pda/app/secbot_control,
		new/datum/data/pda/app/janitor,
		new/datum/data/pda/app/supply,
		new/datum/data/pda/app/status_display,
	)

/obj/item/cartridge/centcom/Initialize(mapload)
	. = ..()
	radio = new /obj/item/integrated_radio/beepsky(src)

/obj/item/cartridge/syndicate
	name = "Detomatix Cartridge"
	var/initial_remote_door_id = "smindicate" //Make sure this matches the syndicate shuttle's shield/door id!!	//don't ask about the name, testing.
	charges = 4
	programs = list(new/datum/data/pda/utility/toggle_door)
	messenger_plugins = list(new/datum/data/pda/messenger_plugin/virus/detonate)

/obj/item/cartridge/syndicate/Initialize(mapload)
	. = ..()
	var/datum/data/pda/utility/toggle_door/D = programs[1]
	if(istype(D))
		D.remote_door_id = initial_remote_door_id

/obj/item/cartridge/frame
	name = "F.R.A.M.E. cartridge"
	charges = 5
	var/telecrystals = 0
	messenger_plugins = list(new/datum/data/pda/messenger_plugin/virus/frame)

/obj/item/cartridge/frame/get_ru_names()
	return alist(
		NOMINATIVE = "картридж П.О.Д.С.Т.А.В.А.",
		GENITIVE = "картриджа П.О.Д.С.Т.А.В.А.",
		DATIVE = "картриджу П.О.Д.С.Т.А.В.А.",
		ACCUSATIVE = "картридж П.О.Д.С.Т.А.В.А.",
		INSTRUMENTAL = "картриджем П.О.Д.С.Т.А.В.А.",
		PREPOSITIONAL = "картридже П.О.Д.С.Т.А.В.А.",
	)
