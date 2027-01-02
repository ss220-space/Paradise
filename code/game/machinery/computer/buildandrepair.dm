/obj/item/circuitboard
	/// Use `board_name` instead of this.
	name = "circuit board"
	icon = 'icons/obj/module.dmi'
	icon_state = "circuit_map"
	item_state = "electronic"
	origin_tech = "programming=2"
	w_class = WEIGHT_CLASS_SMALL
	materials = list(MAT_GLASS=200)
	usesound = 'sound/items/deconstruct.ogg'
	greyscale_colors = CIRCUIT_COLOR_GENERIC
	greyscale_config = /datum/greyscale_config/circuit
	flags = /obj/item::flags | NO_NEW_GAGS_PREVIEW
	abstract_type = /obj/item/circuitboard
	/// Use this instead of `name`. Formats as: `circuit board ([board_name])`
	var/board_name = null
	var/build_path = null
	var/board_type = "computer"
	/// Components required by the machine.
	/// Example: list(/obj/item/stock_parts/matter_bin = 5)
	var/list/req_components
	/// Default replacements for req_components, to be used in apply_default_parts instead of req_components types
	/// Example: list(/obj/item/stock_parts/matter_bin = /obj/item/stock_parts/matter_bin/super)
	var/list/def_components
	/// List of atoms/datums to replace the default components placed inside the machine
	var/list/replacement_parts
	/// Components that need to be flatpacked along with the circuitboard so as to replace the defaults
	var/list/obj/item/flatpack_components

/obj/item/circuitboard/Initialize(mapload)
	. = ..()
	if(req_components)
		req_components = string_assoc_list(req_components)
	if(def_components)
		def_components = string_assoc_list(def_components)

/obj/item/circuitboard/computer
	name = "Generic"
	abstract_type = /obj/item/circuitboard/computer

/obj/item/circuitboard/machine
	board_type = "machine"
	abstract_type = /obj/item/circuitboard/machine

/obj/item/circuitboard/drone
	board_type = "drone"
	abstract_type = /obj/item/circuitboard/drone
	var/tech_to_give

/obj/item/circuitboard/Initialize(mapload)
	. = ..()
	format_board_name()

/obj/item/circuitboard/drone/Initialize(mapload)
	. = ..()
	if(!tech_to_give)
		return
	origin_tech = "[tech_to_give]=[rand(3, 6)]"

/obj/item/circuitboard/proc/format_board_name()
	if(board_name) // Should always have this, but just in case.
		name = "[initial(name)] ([board_name])"
	else
		name = "[initial(name)]"

/obj/item/circuitboard/proc/apply_default_parts(obj/machinery/machine)
	if(!req_components && !length(replacement_parts))
		return
	if(LAZYLEN(machine.component_parts))
		// This really shouldn't happen. If it somehow does, print out a stack trace and gracefully handle it.
		stack_trace("apply_defauly_parts called on machine that already had component_parts: [machine]")

		// Remove references of components so it doesn't trigger Exited logic and remove existing parts.
		for(var/obj/item/part as anything in machine.component_parts)
			machine.component_parts -= part
			qdel(part)

	// List of components always contains the circuit board used to build it.
	machine.component_parts = list(src)
	forceMove(machine)

	if(machine.circuit != src)
		// This really shouldn't happen. If it somehow does, print out a stack trace and gracefully handle it.
		stack_trace("apply_default_parts called from a circuit board that does not belong to machine: [machine]")

		QDEL_NULL(machine.circuit)
		machine.circuit = src
	if(replacement_parts)
		for(var/part in replacement_parts)
			if(ispath(part, /obj/item))
				part = new part(machine)
			else if(ismovable(part))
				var/atom/movable/thing = part
				thing.forceMove(machine)
			machine.component_parts += part
		replacement_parts = null
	else
		flatten_component_list(machine)

	machine.RefreshParts()
	return

/**
 * Converts req_components map into a linear list with its datum components resolved
 *
 * Arguments
 * * obj/machinery/machine - if not null adds the parts to the machine directly & will not return anything
*/
/obj/item/circuitboard/proc/flatten_component_list(obj/machinery/machine)
	SHOULD_NOT_OVERRIDE(TRUE)

	. = NONE
	if(QDELETED(machine))
		. = list()

	for(var/comp_path in req_components)
		var/comp_amt = req_components[comp_path]
		if(!comp_amt)
			continue

		if(def_components && def_components[comp_path])
			comp_path = def_components[comp_path]

		if(ispath(comp_path, /obj/item/stack))
			machine.component_parts += new comp_path(machine, comp_amt)
			continue
		for(var/_ in 1 to comp_amt)
			if(!.)
				machine.component_parts += new comp_path(machine)
			else
				. += comp_path

/obj/item/circuitboard/examine(mob/user)
	. = ..()
	if(LAZYLEN(req_components))
		var/list/nice_list = list()
		for(var/B in req_components)
			var/atom/A = B
			if(!ispath(A))
				continue
			nice_list += list("[req_components[A]] [initial(A.name)]\s")
		. += span_notice("Required components: [english_list(nice_list)].")

/obj/item/circuitboard/drone/motherboard
	name = "Drone CPU motherboard"
	tech_to_give = "programming"

/obj/item/circuitboard/drone/interface
	name = "Drone neural interface"
	tech_to_give = "biotech"

/obj/item/circuitboard/drone/processor
	name = "Drone suspension processor"
	tech_to_give = "magnets"

/obj/item/circuitboard/drone/controller
	name = "Drone shielding controller"
	tech_to_give = "bluespace"

/obj/item/circuitboard/drone/capacitor
	name = "Drone power capacitor"
	tech_to_give = "powerstorage"

/obj/item/circuitboard/drone/reinforcer
	name = "Drone hull reinforcer"
	tech_to_give = "materials"

/obj/item/circuitboard/drone/system
	name = "Drone auto-repair system"
	tech_to_give = "engineering"

/obj/item/circuitboard/drone/counter
	name = "Drone plasma overcharge counter"
	tech_to_give = "plasmatech"

/obj/item/circuitboard/drone/targetting
	name = "Drone targetting circuitboard"
	tech_to_give = "combat"

/obj/item/circuitboard/drone/core
	name = "Corrupted drone morality core"
	tech_to_give = "syndicate"

/obj/item/circuitboard/message_monitor
	board_name = "Message Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/message_monitor

/obj/item/circuitboard/camera
	board_name = "Camera Monitor"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/security
	origin_tech = "programming=2;combat=2"

/obj/item/circuitboard/camera/telescreen
	board_name = "Telescreen"
	greyscale_colors = CIRCUIT_COLOR_GENERIC
	build_path = /obj/machinery/computer/security/telescreen

/obj/item/circuitboard/camera/telescreen/singularity
	board_name = "Telescreen_Singularity"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/security/telescreen/singularity

/obj/item/circuitboard/camera/telescreen/nfr
	board_name = "Telescreen_NFR"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/security/telescreen/nfr

/obj/item/circuitboard/camera/telescreen/toxin_chamber
	board_name = "Toxins Telescreen"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/security/telescreen/toxin_chamber

/obj/item/circuitboard/camera/telescreen/test_chamber
	board_name = "Test Chamber Telescreen"
	build_path = /obj/machinery/computer/security/telescreen/test_chamber

/obj/item/circuitboard/camera/telescreen/research
	board_name = "Research Monitor"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/security/telescreen/research

/obj/item/circuitboard/camera/telescreen/prison
	board_name = "Prison Monitor"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/security/telescreen/prison

/obj/item/circuitboard/camera/telescreen/entertainment
	board_name = "Entertainment Monitor"
	greyscale_colors = CIRCUIT_COLOR_SERVICE
	build_path = /obj/machinery/computer/security/telescreen/entertainment

/obj/item/circuitboard/camera/wooden_tv
	board_name = "Wooden TV"
	greyscale_colors = CIRCUIT_COLOR_SERVICE
	build_path = /obj/machinery/computer/security/wooden_tv

/obj/item/circuitboard/camera/mining
	board_name = "Outpost Camera Monitor"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/security/mining

/obj/item/circuitboard/camera/engineering
	board_name = "Engineering Camera Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/security/engineering

/obj/item/circuitboard/xenobiology
	board_name = "Xenobiology Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/camera_advanced/xenobio
	origin_tech = "programming=3;biotech=3"

/obj/item/circuitboard/aicore
	board_name = "AI Core"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	origin_tech = "programming=3"
	board_type = "other"

/obj/item/circuitboard/aiupload
	board_name = "AI Upload"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/aiupload
	origin_tech = "programming=4;engineering=4"

/obj/item/circuitboard/borgupload
	board_name = "Cyborg Upload"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/aiupload/cyborg
	origin_tech = "programming=4;engineering=4"

/obj/item/circuitboard/med_data
	board_name = "Medical Records"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/med_data
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/pandemic
	board_name = "PanD.E.M.I.C. 2200"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/pandemic
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/scan_consolenew
	board_name = "DNA Machine"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/scan_consolenew
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/communications
	board_name = "Communications Console"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/communications
	origin_tech = "programming=3;magnets=3"

/obj/item/circuitboard/card
	board_name = "ID Computer"
	greyscale_colors = CIRCUIT_COLOR_COMMAND
	build_path = /obj/machinery/computer/card
	origin_tech = "programming=3"

/obj/item/circuitboard/card/minor
	board_name = "Dept ID Computer"
	build_path = /obj/machinery/computer/card/minor
	var/target_dept = TARGET_DEPT_GENERIC

/obj/item/circuitboard/card/minor/hos
	board_name = "Sec ID Computer"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/card/minor/hos
	target_dept = TARGET_DEPT_SEC

/obj/item/circuitboard/card/minor/cmo
	board_name = "Medical ID Computer"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/card/minor/cmo
	target_dept = TARGET_DEPT_MED

/obj/item/circuitboard/card/minor/qm
	board_name = "Supply ID Computer"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/card/minor/qm
	target_dept = TARGET_DEPT_SUP

/obj/item/circuitboard/card/minor/rd
	board_name = "Science ID Computer"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/card/minor/rd
	target_dept = TARGET_DEPT_SCI

/obj/item/circuitboard/card/minor/ce
	board_name = "Engineering ID Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/card/minor/ce
	target_dept = TARGET_DEPT_ENG

/obj/item/circuitboard/card/centcom
	board_name = "CentComm ID Computer"
	build_path = /obj/machinery/computer/card/centcom

/obj/item/circuitboard/teleporter
	board_name = "Teleporter Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/teleporter
	origin_tech = "programming=3;bluespace=3;plasmatech=3"

/obj/item/circuitboard/secure_data
	board_name = "Security Records"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/secure_data
	origin_tech = "programming=2;combat=2"

/obj/item/circuitboard/stationalert_engineering
	board_name = "Station Alert Console - Engineering"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/station_alert

/obj/item/circuitboard/stationalert
	board_name = "Station Alert Console"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/station_alert

/obj/item/circuitboard/atmos_alert
	board_name = "Atmospheric Alert Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/atmos_alert

/obj/item/circuitboard/atmoscontrol
	board_name = "Central Atmospherics Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/atmoscontrol

/obj/item/circuitboard/air_management
	board_name = "Atmospheric Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/general_air_control

/obj/item/circuitboard/injector_control
	board_name = "Injector Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/general_air_control/fuel_injection

/obj/item/circuitboard/pod
	board_name = "Massdriver Control"
	build_path = /obj/machinery/computer/pod

/obj/item/circuitboard/pod/deathsquad
	board_name = "Deathsquad Massdriver Control"
	build_path = /obj/machinery/computer/pod/deathsquad

/obj/item/circuitboard/robotics
	board_name = "Robotics Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/robotics
	origin_tech = "programming=3"

/obj/item/circuitboard/drone_control
	board_name = "Drone Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/drone_control
	origin_tech = "programming=3"

/obj/item/circuitboard/cloning
	board_name = "Biomass Pod Console"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/cloning
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/arcade/battle
	board_name = "Arcade Battle"
	build_path = /obj/machinery/computer/arcade/battle
	origin_tech = "programming=1"

/obj/item/circuitboard/arcade/orion_trail
	board_name = "Orion Trail"
	build_path = /obj/machinery/computer/arcade/orion_trail
	origin_tech = "programming=1"

/obj/item/circuitboard/arcade/slotmachine
	board_name = "Slotmachine"
	build_path = /obj/machinery/computer/slot_machine
	origin_tech = "programming=1"

/obj/item/circuitboard/solar_control
	board_name = "Solar Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/power/solar_control
	origin_tech = "programming=2;powerstorage=2"

/obj/item/circuitboard/powermonitor
	board_name = "Power Monitor"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/monitor
	origin_tech = "programming=2;powerstorage=2"

/obj/item/circuitboard/powermonitor/secret
	board_name = "Outdated Power Monitor"
	build_path = /obj/machinery/computer/monitor/secret

/obj/item/circuitboard/olddoor
	board_name = "DoorMex"
	build_path = /obj/machinery/computer/pod/old

/obj/item/circuitboard/syndicatedoor
	board_name = "ProComp Executive"
	build_path = /obj/machinery/computer/pod/old/syndicate

/obj/item/circuitboard/swfdoor
	board_name = "Magix"
	build_path = /obj/machinery/computer/pod/old/swf

/obj/item/circuitboard/prisoner
	board_name = "Prisoner Management"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/prisoner

/obj/item/circuitboard/brigcells
	board_name = "Brig Cell Control"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/brigcells

/obj/item/circuitboard/sm_monitor
	board_name = "Supermatter Monitoring Console"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/sm_monitor
	origin_tech = "programming=2;powerstorage=2"

/obj/item/circuitboard/fission_monitor
	board_name = "NGCR Monitoring Console"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/fission_monitor
	origin_tech = "programming=2;powerstorage=2"

// RD console circuits, so that de/reconstructing one of the special consoles doesn't ruin everything forever
/obj/item/circuitboard/rdconsole
	board_name = "RD Console"
	desc = "Swipe a Scientist level ID or higher to reconfigure."
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/rdconsole/core
	req_access = list(ACCESS_TOX) // This is for adjusting the type of computer we're building - in case something messes up the pre-existing robotics or mechanics consoles
	var/list/access_types = list("R&D Core", "Robotics", "E.X.P.E.R.I-MENTOR", "Mechanics", "Public", "Cargo")

/obj/item/circuitboard/rdconsole/robotics
	board_name = "RD Console - Robotics"
	build_path = /obj/machinery/computer/rdconsole/robotics

/obj/item/circuitboard/rdconsole/experiment
	board_name = "RD Console - E.X.P.E.R.I-MENTOR"
	build_path = /obj/machinery/computer/rdconsole/experiment

/obj/item/circuitboard/rdconsole/mechanics
	board_name = "RD Console - Mechanics"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/rdconsole/mechanics

/obj/item/circuitboard/rdconsole/public
	board_name = "RD Console - Public"
	build_path = /obj/machinery/computer/rdconsole/public

/obj/item/circuitboard/rdconsole/cargo
	name = "RD Console - Cargo"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/rdconsole/cargo

/obj/item/circuitboard/roboquest
	board_name = "Robotics Request Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/roboquest

/obj/item/circuitboard/mecha_control
	board_name = "Exosuit Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/mecha

/obj/item/circuitboard/pod_locater
	board_name = "Pod Location Console"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/podtracker

/obj/item/circuitboard/rdservercontrol
	board_name = "RD Server Control"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/rdservercontrol

/obj/item/circuitboard/crew
	board_name = "Crew Monitoring Computer"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/crew
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/mech_bay_power_console
	board_name = "Mech Bay Power Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/mech_bay_power_console
	origin_tech = "programming=3;powerstorage=3"

/obj/item/circuitboard/ordercomp
	board_name = "Supply Ordering Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplycomp/public
	origin_tech = "programming=3"

/obj/item/circuitboard/supplycomp
	board_name = "Supply Shuttle Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplycomp
	origin_tech = "programming=3"
	var/contraband_enabled = 0

/obj/item/circuitboard/supplyquest
	board_name = "Supply Quest Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplyquest
	origin_tech = "programming=3"

/obj/item/circuitboard/questcons
	board_name = "Supply Quest Monitor"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/supplyquest/workers
	origin_tech = "programming=3"

/obj/item/circuitboard/syndicatesupplycomp
	board_name = "Syndicate Supply Pad Console"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/syndie_supplycomp
	origin_tech = "programming=3;syndicate=3"

/obj/item/circuitboard/syndicatesupplycomp/public
	board_name = "Syndicate Public Supply Pad Console"
	build_path = /obj/machinery/computer/syndie_supplycomp/public

/obj/item/circuitboard/syndicate_teleporter
	board_name = "Syndicate Redspace Teleporter"
	icon_state = "syndicate_circuit"
	greyscale_config = null
	build_path = /obj/machinery/computer/syndicate_depot/teleporter/taipan
	origin_tech = "programming=6;bluespace=5;syndicate=8"

/obj/item/circuitboard/operating
	board_name = "Operating Computer"
	greyscale_colors = CIRCUIT_COLOR_MEDICAL
	build_path = /obj/machinery/computer/operating
	origin_tech = "programming=2;biotech=3"

/obj/item/circuitboard/shuttle
	board_name = "Shuttle"
	build_path = /obj/machinery/computer/shuttle
	var/shuttleId
	var/possible_destinations = ""

/obj/item/circuitboard/labor_shuttle
	board_name = "Labor Shuttle"
	greyscale_colors = CIRCUIT_COLOR_SECURITY
	build_path = /obj/machinery/computer/shuttle/labor

/obj/item/circuitboard/labor_shuttle/one_way
	board_name = "Prisoner Shuttle Console"
	build_path = /obj/machinery/computer/shuttle/labor/one_way

/obj/item/circuitboard/ferry
	board_name = "Transport Ferry"
	build_path = /obj/machinery/computer/shuttle/ferry

/obj/item/circuitboard/ferry/request
	board_name = "Transport Ferry Console"
	build_path = /obj/machinery/computer/shuttle/ferry/request

/obj/item/circuitboard/mining_shuttle
	board_name = "Mining Shuttle"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/shuttle/mining

/obj/item/circuitboard/explorer_shuttle
	board_name = "Explorer Shuttle"
	greyscale_colors = CIRCUIT_COLOR_SUPPLY
	build_path = /obj/machinery/computer/shuttle/explorer

/obj/item/circuitboard/ruins_transport_shuttle
	board_name = "Transport Shuttle"
	build_path = /obj/machinery/computer/shuttle/ruins_transport_shuttle

/obj/item/circuitboard/ruins_civil_shuttle
	board_name = "Regular Civilian Shuttle"
	build_path = /obj/machinery/computer/shuttle/ruins_civil_shuttle

/obj/item/circuitboard/white_ship
	board_name = "White Ship"
	build_path = /obj/machinery/computer/shuttle/white_ship

/obj/item/circuitboard/shuttle/syndicate
	board_name = "Syndicate Shuttle"
	build_path = /obj/machinery/computer/shuttle/syndicate

/obj/item/circuitboard/shuttle/syndicate/recall
	board_name = "Syndicate Shuttle Recall Terminal"
	build_path = /obj/machinery/computer/shuttle/syndicate/recall

/obj/item/circuitboard/shuttle/syndicate/drop_pod
	board_name = "Syndicate Drop Pod"
	build_path = /obj/machinery/computer/shuttle/syndicate/drop_pod

/obj/item/circuitboard/shuttle/nt/drop_pod
	board_name = "Nanotrasen Drop Pod"
	build_path = /obj/machinery/computer/shuttle/nt/drop_pod

/obj/item/circuitboard/shuttle/golem_ship
	board_name = "Golem Ship"
	build_path = /obj/machinery/computer/shuttle/golem_ship

/obj/item/circuitboard/HolodeckControl
	board_name = "Holodeck Control"
	build_path = /obj/machinery/computer/HolodeckControl
	origin_tech = "programming=4"

/obj/item/circuitboard/aifixer
	board_name = "AI Integrity Restorer"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/aifixer
	origin_tech = "programming=2;biotech=2"

/obj/item/circuitboard/telesci_console
	board_name = "Telepad Control Console"
	greyscale_colors = CIRCUIT_COLOR_SCIENCE
	build_path = /obj/machinery/computer/telescience
	origin_tech = "programming=3;bluespace=3;plasmatech=4"

/obj/item/circuitboard/large_tank_control
	board_name = "Atmospheric Tank Control"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/general_air_control/large_tank_control
	origin_tech = "programming=2;engineering=3;materials=2"

/obj/item/circuitboard/turbine_computer
	board_name = "Turbine Computer"
	greyscale_colors = CIRCUIT_COLOR_ENGINEERING
	build_path = /obj/machinery/computer/turbine_computer
	origin_tech = "programming=4;engineering=4;powerstorage=4"

/obj/item/circuitboard/portrait_printer
	board_name = "Portrait Printer"
	greyscale_colors = CIRCUIT_COLOR_SERVICE
	build_path = /obj/machinery/computer/portrait_printer

/obj/item/circuitboard/HONKputer
	board_name = "HONKputer"
	build_path = /obj/machinery/computer/HONKputer
	icon = 'icons/obj/machines/HONKputer.dmi'
	icon_state = "bananium_board"
	greyscale_config = null
	board_type = "HONKputer"


/obj/item/circuitboard/broken
	board_name = "Broken curcuit"
	build_path = null

/obj/item/circuitboard/supplycomp/multitool_act(mob/living/user, obj/item/I)
	. = TRUE
	var/catastasis // Why is it called this
	var/opposite_catastasis
	if(contraband_enabled)
		catastasis = "BROAD"
		opposite_catastasis = "STANDARD"
	else
		catastasis = "STANDARD"
		opposite_catastasis = "BROAD"

	var/choice = tgui_alert(user, "Current receiver spectrum is set to: [catastasis]", "Multitool-Circuitboard interface", list("Switch to [opposite_catastasis]", "Cancel"))
	if(!choice || choice == "Cancel")
		return

	contraband_enabled = !contraband_enabled
	playsound(src, 'sound/effects/pop.ogg', 50)

/obj/item/circuitboard/rdconsole/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	if(I.GetID() || is_pda(I))
		add_fingerprint(user)
		if(!allowed(user))
			to_chat(user, span_warning("Access Denied"))
			return ATTACK_CHAIN_PROCEED
		user.visible_message(
			span_notice("[user] waves [user.p_their()] ID past [src]'s access protocol scanner."),
			span_notice("You swipe your ID past [src]'s access protocol scanner."),
		)
		var/console_choice = tgui_input_list(user, "What do you want to configure the access to?", "Access Modification", access_types)
		if(!console_choice || !Adjacent(user) || QDELETED(I) || I.loc != user)
			return ATTACK_CHAIN_BLOCKED_ALL
		switch(console_choice)
			if("R&D Core")
				board_name = "RD Console"
				build_path = /obj/machinery/computer/rdconsole/core
			if("Robotics")
				board_name = "RD Console - Robotics"
				build_path = /obj/machinery/computer/rdconsole/robotics
			if("E.X.P.E.R.I-MENTOR")
				board_name = "RD Console - E.X.P.E.R.I-MENTOR"
				build_path = /obj/machinery/computer/rdconsole/experiment
			if("Mechanics")
				board_name = "RD Console - Mechanics"
				build_path = /obj/machinery/computer/rdconsole/mechanics
			if("Public")
				board_name = "RD Console - Public"
				build_path = /obj/machinery/computer/rdconsole/public
			if("Cargo")
				board_name = "RD Console - Cargo"
				build_path = /obj/machinery/computer/rdconsole/cargo
		format_board_name()
		to_chat(user, span_notice("Access protocols set to '[console_choice]'."))
		return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

// Construction | Deconstruction
#define STATE_EMPTY 1 // Add a circuitboard | Weld to destroy
#define STATE_CIRCUIT 2 // Screwdriver the cover closed | Crowbar the circuit
#define STATE_NOWIRES 3 // Add wires | Screwdriver the cover open
#define STATE_WIRES 4 // Add glass | Remove wires
#define STATE_GLASS 5 // Screwdriver to complete | Crowbar glass out

/obj/structure/computerframe
	name = "computer frame"
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "comp_frame_1"
	density = TRUE
	anchored = TRUE
	max_integrity = 100
	var/state = STATE_EMPTY
	var/obj/item/circuitboard/circuit = null
	interaction_flags_click = NEED_HANDS | ALLOW_RESTING | NEED_DEXTERITY

/obj/structure/computerframe/Initialize(mapload, obj/item/circuitboard/circuit)
	. = ..()

	if(ispath(circuit))
		src.circuit = new circuit(src)
		state = STATE_GLASS
	if(istype(circuit))
		src.circuit = circuit
		state = STATE_GLASS

/obj/structure/computerframe/examine(mob/user)
	. = ..()
	. += span_notice("It is [anchored ? "<b>bolted</b> to the floor" : "<b>unbolted</b>"].")
	switch(state)
		if(STATE_EMPTY)
			. += span_notice("The frame is <b>welded together</b>, but it is missing a <i>circuit board</i>.")
		if(STATE_CIRCUIT)
			. += span_notice("A circuit board is <b>firmly connected</b>, but the cover is <i>unscrewed and open</i>.")
		if(STATE_NOWIRES)
			. += span_notice("The cover is <b>screwed shut</b>, but the frame is missing <i>wiring</i>.")
		if(STATE_WIRES)
			. += span_notice("The frame is <b>wired</b>, but the <i>glass</i> is missing.")
		if(STATE_GLASS)
			. += span_notice("The glass is <b>loosely connected</b> and needs to be <i>screwed into place</i>.")
	if(!anchored)
		. += span_notice("Alt-Click to rotate it.")

/obj/structure/computerframe/deconstruct(disassembled = TRUE)
	if(!(obj_flags & NODECONSTRUCT))
		var/location = drop_location()
		drop_computer_materials(location)

		if(circuit)
			circuit.forceMove(location)

		if(state >= STATE_WIRES)
			new /obj/item/stack/cable_coil(location, 5)

		if(state == STATE_GLASS)
			new /obj/item/stack/sheet/glass(location, 2)

	state = STATE_EMPTY
	circuit = null

	return ..() // will qdel the frame

/obj/structure/computerframe/Destroy()
	if(istype(circuit))
		qdel(circuit)

	circuit = null

	return ..()

/obj/structure/computerframe/click_alt(mob/user)
	if(anchored)
		to_chat(user, span_warning("The frame is anchored to the floor!"))
		return CLICK_ACTION_BLOCKING
	setDir(turn(dir, 90))
	return CLICK_ACTION_SUCCESS

/obj/structure/computerframe/obj_break(damage_flag)
	. = ..()
	deconstruct()

/obj/structure/computerframe/proc/drop_computer_materials(location)
	new /obj/item/stack/sheet/metal(location, 5)

/obj/structure/computerframe/update_icon_state()
	icon_state = "comp_frame_[state]"

/obj/structure/computerframe/welder_act(mob/user, obj/item/I)
	if(state != STATE_EMPTY)
		return FALSE
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return .
	WELDER_ATTEMPT_SLICING_MESSAGE
	if(!I.use_tool(src, user, 5 SECONDS, volume = I.tool_volume))
		return .
	WELDER_SLICING_SUCCESS_MESSAGE
	deconstruct(TRUE)

/obj/structure/computerframe/wrench_act(mob/living/user, obj/item/I)
	. = TRUE
	CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
	if(!I.use_tool(src, user, 2 SECONDS * construction_mod, volume = I.tool_volume))
		return .
	set_anchored(!anchored)
	to_chat(user, span_notice("You [anchored ? "fasten the frame into place" : "unfasten the frame"]."))

/obj/structure/computerframe/crowbar_act(mob/living/user, obj/item/I)
	if(state != STATE_CIRCUIT && state != STATE_GLASS)
		return FALSE
	. = TRUE

	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .

	switch(state)
		if(STATE_CIRCUIT)
			to_chat(user, span_notice("You remove the circuit board."))
			state = STATE_EMPTY
			name = initial(name)
			circuit.forceMove_turf()
			circuit = null
			update_icon(UPDATE_ICON_STATE)
		if(STATE_GLASS)
			to_chat(user, span_notice("You remove the glass panel."))
			state = STATE_WIRES
			new /obj/item/stack/sheet/glass(drop_location(), 2)
			update_icon(UPDATE_ICON_STATE)

/obj/structure/computerframe/screwdriver_act(mob/living/user, obj/item/I)
	if(state != STATE_CIRCUIT && state != STATE_NOWIRES && state != STATE_GLASS)
		return FALSE

	. = TRUE

	if(!I.use_tool(src, user, volume = I.tool_volume))
		return

	switch(state)
		if(STATE_CIRCUIT)
			to_chat(user, span_notice("You screw the circuit board into place."))
			state = STATE_NOWIRES
			update_icon(UPDATE_ICON_STATE)

		if(STATE_NOWIRES)
			to_chat(user, span_notice("You unfasten the circuit board."))
			state = STATE_CIRCUIT
			update_icon(UPDATE_ICON_STATE)

		if(STATE_GLASS)
			if(!anchored)
				to_chat(user, span_warning("Monitor can't be properly connected to the unfastened frame!"))
				return

			to_chat(user, span_notice("You connect the monitor."))
			if(circuit.build_path)
				new circuit.build_path(get_turf(src), src)
			else
				to_chat(user, span_warning("You connect the monitor, but it doesn't work. Maybe the circuit is broken?"))

/obj/structure/computerframe/wirecutter_act(mob/living/user, obj/item/I)
	if(state != STATE_WIRES)
		return FALSE
	. = TRUE
	if(!I.use_tool(src, user, volume = I.tool_volume))
		return .
	to_chat(user, span_notice("You remove the cables."))
	new /obj/item/stack/cable_coil(drop_location(), 5)
	state = STATE_NOWIRES
	update_icon(UPDATE_ICON_STATE)

/obj/structure/computerframe/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()

	switch(state)
		if(STATE_EMPTY)
			if(!istype(I, /obj/item/circuitboard))
				return ..()

			add_fingerprint(user)

			if(!circuit_compatibility_check(I))
				to_chat(user, span_warning("[src] does not accept circuit boards of this type!"))
				return ATTACK_CHAIN_PROCEED

			if(!user.drop_transfer_item_to_loc(I, src))
				return ..()

			var/obj/item/circuitboard/new_circuit = I
			new_circuit.play_tool_sound(src)
			to_chat(user, span_notice("You place [new_circuit] inside [src]."))
			name += " ([new_circuit.board_name])"
			state = STATE_CIRCUIT
			circuit = new_circuit
			update_icon(UPDATE_ICON_STATE)
			return ATTACK_CHAIN_BLOCKED_ALL

		if(STATE_NOWIRES)
			if(!iscoil(I))
				return ..()
			add_fingerprint(user)
			var/obj/item/stack/cable_coil/coil = I
			if(coil.get_amount() < 5)
				to_chat(user, span_warning("You need five lengths of cable to wire the frame."))
				return ATTACK_CHAIN_PROCEED
			coil.play_tool_sound(src)
			to_chat(user, span_notice("You start to add cables to the frame..."))
			CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
			if(!do_after(user, 2 SECONDS * coil.toolspeed * construction_mod, src, category = DA_CAT_TOOL) || state != STATE_NOWIRES || QDELETED(coil))
				return ATTACK_CHAIN_PROCEED
			if(!coil.use(5))
				to_chat(user, span_warning("At some point during construction you lost some cable. Make sure you have five lengths before trying again."))
				return ATTACK_CHAIN_PROCEED
			state = STATE_WIRES
			update_icon(UPDATE_ICON_STATE)
			to_chat(user, span_notice("You add cables to the frame."))
			return ATTACK_CHAIN_PROCEED_SUCCESS

		if(STATE_WIRES)
			if(!istype(I, /obj/item/stack/sheet/glass))
				return ..()
			add_fingerprint(user)
			var/obj/item/stack/sheet/glass/glass = I
			if(glass.get_amount() < 2)
				to_chat(user, span_warning("You need two sheets of glass for this."))
				return ATTACK_CHAIN_PROCEED
			glass.play_tool_sound(src)
			to_chat(user, span_notice("You start to add the glass panel to the frame..."))
			CALCULATE_SKILL_MOD(user, CONSTRUCTING_SPEED_MOD, construction_mod)
			if(!do_after(user, 2 SECONDS * glass.toolspeed * construction_mod, src, category = DA_CAT_TOOL) || state != STATE_WIRES || QDELETED(glass))
				return ATTACK_CHAIN_PROCEED
			if(!glass.use(2))
				to_chat(user, span_warning("At some point during construction you lost some glass. Make sure you have two sheets before trying again."))
				return ATTACK_CHAIN_PROCEED
			to_chat(user, span_notice("You put in the glass panel."))
			state = STATE_GLASS
			update_icon(UPDATE_ICON_STATE)
			return ATTACK_CHAIN_PROCEED_SUCCESS

	return ..()

/obj/structure/computerframe/proc/on_construction(obj/machinery/computer/computer)
	forceMove(computer)

/obj/structure/computerframe/proc/circuit_compatibility_check(obj/item/circuitboard/circuit)
	return circuit.board_type == "computer"

/obj/structure/computerframe/HONKputer
	name = "Bananium Computer-frame"
	icon = 'icons/obj/machines/HONKputer.dmi'

/obj/structure/computerframe/HONKputer/drop_computer_materials(location)
	new /obj/item/stack/sheet/mineral/bananium(location, 20)

/obj/structure/computerframe/HONKputer/circuit_compatibility_check(obj/item/circuitboard/circuit)
	return circuit.board_type == "HONKputer"

/obj/structure/computerframe/abductor
	icon_state = "comp_frame_alien1"

/obj/structure/computerframe/abductor/update_icon_state()
	icon_state = "comp_frame_alien[state]"

/obj/structure/computerframe/abductor/on_construction(obj/machinery/computer/computer)
	..()
	computer.abductor = TRUE
	computer.max_integrity = 400
	computer.update_integrity(400)

/obj/structure/computerframe/abductor/drop_computer_materials(location)
	new /obj/item/stack/sheet/mineral/abductor(location, 4)

/obj/structure/computerframe/cargo
	name = "cargo R&D console frame"
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "cargocomp_unscrewed"

#undef STATE_EMPTY
#undef STATE_CIRCUIT
#undef STATE_NOWIRES
#undef STATE_WIRES
#undef STATE_GLASS
