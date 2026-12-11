// MARK: Reactor Power Output

/obj/machinery/power/reactor_power
	name = "reactor output terminal"
	desc = "Пучок тяжёлых силовых кабелей для отвода энергии, вырабатываемой реактором."
	icon_state = "term"
	plane = FLOOR_PLANE
	layer = WIRE_TERMINAL_LAYER // A bit above wires
	resistance_flags = INDESTRUCTIBLE
	var/obj/machinery/atmospherics/fission_reactor/linked_reactor

/obj/machinery/power/reactor_power/get_ru_names()
	return alist(
		NOMINATIVE = "силовой терминал реактора",
		GENITIVE = "силового терминала реактора",
		DATIVE = "силовому терминалу реактора",
		ACCUSATIVE = "силовой терминал реактора",
		INSTRUMENTAL = "силовым терминалом реактора",
		PREPOSITIONAL = "силовом терминале реактора",
	)

/obj/machinery/power/reactor_power/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

// Needs lateload to prevent reactor not being initialized yet and thus not able to set the link.
/obj/machinery/power/reactor_power/LateInitialize()
	. = ..()
	linked_reactor = GLOB.main_fission_reactor

/obj/machinery/power/reactor_power/should_have_node()
	return TRUE

/obj/machinery/power/reactor_power/process()
	if(linked_reactor && linked_reactor.can_create_power)
		add_avail(max(linked_reactor.final_power, 0))

// MARK: Monitor

/obj/machinery/computer/fission_monitor
	name = "NGCR monitoring console"
	desc = "Следит за состоянием газоохлаждаемого реактора деления корпорации \"Нанотрейзен\"."
	icon_keyboard = "power_key"
	icon_screen = "smmon_0"
	circuit = /obj/item/circuitboard/fission_monitor
	light_color = LIGHT_COLOR_YELLOW
	/// Last status of the active reactor for caching purposes
	var/last_status
	/// Reference to the active reactor
	var/obj/machinery/atmospherics/fission_reactor/active
	/// Is this monitor a controller? Affected by visibility from the reactor
	var/controller = TRUE

/obj/machinery/computer/fission_monitor/get_ru_names()
	return alist(
		NOMINATIVE = "консоль мониторинга NGCR",
		GENITIVE = "консоли мониторинга NGCR",
		DATIVE = "консоли мониторинга NGCR",
		ACCUSATIVE = "консоль мониторинга NGCR",
		INSTRUMENTAL = "консолью мониторинга NGCR",
		PREPOSITIONAL = "консоли мониторинга NGCR",
	)

/obj/machinery/computer/fission_monitor/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/fission_monitor/LateInitialize()
	. = ..()
	active = GLOB.main_fission_reactor
	determine_control()

/obj/machinery/computer/fission_monitor/Destroy()
	active = null
	return ..()

// This can normally never happen, but just in case.
/obj/machinery/computer/fission_monitor/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	determine_control()

/obj/machinery/computer/fission_monitor/proc/determine_control()
	if(!active)
		return
	if(active in oview(12, src))
		controller = TRUE
	else
		controller = FALSE

/obj/machinery/computer/fission_monitor/attack_ai(mob/user)
	attack_hand(user)

/obj/machinery/computer/fission_monitor/attack_hand(mob/user)
	add_fingerprint(user)
	if(stat & (BROKEN|NOPOWER))
		return
	ui_interact(user)

/obj/machinery/computer/fission_monitor/ui_state(mob/user)
	return GLOB.default_state

/obj/machinery/computer/fission_monitor/process()
	if(stat & (NOPOWER|BROKEN))
		return FALSE

	if(active)
		var/new_status = active.get_status()
		if(last_status != new_status)
			last_status = new_status
			icon_screen = "smmon_[last_status]"
			update_icon()

	return TRUE

/obj/machinery/computer/fission_monitor/multitool_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!I.multitool_check_buffer(user))
		return
	var/obj/item/multitool/multitool = I
	if(istype(multitool.buffer, /obj/machinery/atmospherics/fission_reactor))
		active = multitool.buffer
		to_chat(user, span_notice("Вы загружаете данные связывания из буфера в [declent_ru(ACCUSATIVE)]."))

/obj/machinery/computer/fission_monitor/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ReactorMonitor", DECLENT_RU_CAP(src, NOMINATIVE))
		ui.open()

	return TRUE

/obj/machinery/computer/fission_monitor/ui_data(mob/user)
	var/list/data = list()
	// If we somehow dont have an engine anymore, handle it here.
	if(!active)
		return
	if(active.stat & BROKEN)
		active = null
		return

	var/datum/gas_mixture/air = active.air_contents
	var/power_kilowatts = round((active.final_power / 1000), 1)

	data["venting"] = active.venting
	data["NGCR_integrity"] = active.get_reactor_integrity()
	data["NGCR_power"] = power_kilowatts
	data["NGCR_ambienttemp"] = air.temperature()
	data["NGCR_ambientpressure"] = air.return_pressure()
	data["NGCR_coefficient"] = active.reactivity_multiplier
	if(active.control_lockout)
		data["NGCR_throttle"] = 0
	else
		data["NGCR_throttle"] = 100 - active.desired_power
	data["NGCR_operatingpower"] = 100 - active.operating_power
	var/list/gasdata = list()
	var/max_moles = air.total_moles()
	var/list/datum/reactor_gas_effect/gas_data = GLOB.reactor_coolant_effects
	var/list/gas_ids = GAS_META[META_GAS_ID]
	for(var/gas, amount in air.moles)
		var/list/gas_info = list()
		gas_info["name"] = gas_ids[gas]
		gas_info["amount"] = amount
		gas_info["portion"] = round(100 * amount / max_moles, 0.01)
		gas_info["desc"] = gas_data[gas]?.desc
		gasdata.Add(list(gas_info))
	data["gases"] = gasdata
	gasdata = list()
	max_moles = active.moderator_gas.total_moles()
	gas_data = GLOB.reactor_moderator_effects
	for(var/gas, amount in active.moderator_gas.moles)
		var/list/gas_info = list()
		gas_info["name"] = gas_ids[gas]
		gas_info["amount"] = amount
		gas_info["portion"] = round(100 * amount / max_moles, 0.01)
		gas_info["desc"] = gas_data[gas]?.desc
		gasdata.Add(list(gas_info))
	data["moderator_gasses"] = gasdata
	data["controlling"] = controller

	return data

/obj/machinery/computer/fission_monitor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return

	if(stat & (BROKEN|NOPOWER))
		return

	if(action == "set_throttle")
		if(!controller)
			visible_message(span_warning("Ошибка: реактор вышел из зоны видимости лазерного наведения."))
			playsound(src, 'sound/machines/buzz-sigh.ogg', 50, TRUE)
			return
		var/temp_number = text2num(params["NGCR_throttle"])
		active.desired_power = 100 - temp_number

	if(action == "toggle_vent")
		if(!controller)
			visible_message(span_warning("Ошибка: реактор вышел из зоны видимости лазерного наведения."))
			playsound(src, 'sound/machines/buzz-sigh.ogg', 50, TRUE)
			return
		if(active.vent_lockout)
			playsound(src, 'sound/machines/buzz-sigh.ogg', 50, TRUE)
			visible_message(span_warning("ОШИБКА: Сервоприводы вентиляции не отвечают. Требуется ручное закрытие."))
		else
			active.venting = !active.venting

// MARK: Slag

/obj/item/slag
	name = "corium slag"
	desc = "Огромная глыба активного ядерного топлива, спёкшаяся с конструкционными металлами реактора."
	icon = 'icons/effects/effects.dmi'
	icon_state = "big_molten"
	move_resist = MOVE_FORCE_STRONG // Massive chunk of metal slag, shouldnt be moving it without carrying.
	w_class = WEIGHT_CLASS_HUGE
	force = 15
	throwforce = 10

/obj/item/slag/get_ru_names()
	return alist(
		NOMINATIVE = "кориумвый шлак",
		GENITIVE = "кориумового шлака",
		DATIVE = "кориумовому шлаку",
		ACCUSATIVE = "кориумовый шлак",
		INSTRUMENTAL = "кориумовым шлаком",
		PREPOSITIONAL = "кориумовом шлаке",
	)

/obj/item/slag/Initialize(mapload)
	. = ..()
	scatter_atom()
	AddElement(/datum/element/radioactive, 10, chance = 80)
	START_PROCESSING(SSprocessing, src)

/obj/item/slag/process()
	. = ..()
	radiation_pulse(src, 6, chance = 50)

// MARK: Starter Grenade

/obj/item/grenade/nuclear_starter
	name = "Neutronic Agitator"
	desc = "Бросаемое устройство, способное вызвать искусственный запуск в камерах со стержнями. Не действует на камеры в неправильном положении или без стержней."

/obj/item/grenade/nuclear_starter/get_ru_names()
	return alist(
		NOMINATIVE = "нейтронный агитатор",
		GENITIVE = "нейтронного агитатора",
		DATIVE = "нейтронному агитатору",
		ACCUSATIVE = "нейтронный агитатор",
		INSTRUMENTAL = "нейтронным агитатором",
		PREPOSITIONAL = "нейтронном агитаторе",
	)

/obj/item/grenade/nuclear_starter/deconstruct(disassembled)
	qdel(src)

/obj/item/grenade/nuclear_starter/prime()
	playsound(src.loc, 'sound/weapons/bsg_explode.ogg', 50, TRUE, -3)
	var/obj/effect/temp_visual/neutronic/warp = new(loc)
	warp.pixel_x += 16
	warp.pixel_y += 16
	warp.transform = matrix().Scale(0.01, 0.01)
	animate(warp, time = 0.5 SECONDS, transform = matrix().Scale(1, 1))
	var/list/chamber_list = list()
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber in range(3, loc))
		chamber_list += chamber
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber in chamber_list)
		if(chamber.chamber_state == CHAMBER_DOWN && chamber.held_rod)
			chamber.operational = TRUE
			chamber.update_icon(UPDATE_OVERLAYS)
	for(var/obj/machinery/atmospherics/reactor_chamber/chamber in chamber_list)
		if(chamber.check_status())
			chamber.requirements_met = TRUE
		else
			chamber.requirements_met = FALSE
		chamber.update_icon(UPDATE_OVERLAYS)
	qdel(src)

/obj/effect/temp_visual/neutronic
	icon = 'icons/effects/light_352.dmi'
	icon_state = "light"
	plane = DISPLACEMENT_PLANE
	appearance_flags = PIXEL_SCALE|LONG_GLIDE
	duration = 0.5 SECONDS
	pixel_x = -176
	pixel_y = -176

// MARK: Rad Proof Pool

/turf/simulated/floor/plasteel/reactor_pool
	name = "holding pool"
	icon = 'icons/obj/fission/pool.dmi'
	icon_state = "pool_round"
	footstep = FOOTSTEP_WATER
	barefootstep = FOOTSTEP_WATER
	clawfootstep = FOOTSTEP_WATER
	heavyfootstep = FOOTSTEP_WATER
	/// Holds our pool controller
	var/obj/machinery/poolcontroller/linkedcontroller
	/// Holds our effect overlay
	var/obj/item/effect/pool_overlay/effect
	/// Whether the immerse element has been added yet or not
	var/immerse_added = FALSE

/turf/simulated/floor/plasteel/reactor_pool/get_ru_names()
	return alist(
		NOMINATIVE = "защитный бассейн",
		GENITIVE = "защитного бассейна",
		DATIVE = "защитному бассейну",
		ACCUSATIVE = "защитный бассейн",
		INSTRUMENTAL = "защитным бассейном",
		PREPOSITIONAL = "защитном бассейне",
	)

/turf/simulated/floor/plasteel/reactor_pool/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_INITIALIZED_ON, PROC_REF(initialized_on))
	RegisterSignal(src, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON, TYPE_PROC_REF(/turf, on_atom_inited))
	AddElement(/datum/element/watery_tile)
	return INITIALIZE_HINT_LATELOAD

/turf/simulated/floor/plasteel/reactor_pool/LateInitialize()
	. = ..()
	effect = new(src)

///We lazily add the immerse element when something is spawned or crosses this turf and not before.
/turf/simulated/floor/plasteel/reactor_pool/on_atom_inited(datum/source, atom/movable/movable)
	. = ..()
	UnregisterSignal(src, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON)
	make_immersed(movable)

///Makes this turf immersable, return true if we actually did anything so child procs don't have to repeat our checks
/turf/simulated/floor/plasteel/reactor_pool/proc/make_immersed(atom/movable/triggering_atom)
	if(immerse_added || is_type_in_typecache(triggering_atom, GLOB.immerse_ignored_movable))
		return FALSE
	AddElement(/datum/element/immerse, "immerse", 180)
	immerse_added = TRUE
	return TRUE

/turf/simulated/floor/plasteel/reactor_pool/crowbar_act(mob/user, obj/item/I)
	return

/turf/simulated/floor/plasteel/reactor_pool/proc/initialized_on(atom/A)
	SIGNAL_HANDLER // COMSIG_ATOM_INITIALIZED_ON
	if(!linkedcontroller)
		return
	if(istype(A, /obj/effect/decal/cleanable)) // Better a typecheck than looping through thousands of turfs everyday
		linkedcontroller.decalinpool += A

/turf/simulated/floor/plasteel/reactor_pool/Entered(atom/movable/AM, atom/OldLoc)
	. = ..()
	make_immersed(AM)
	if(!linkedcontroller)
		return
	if(ismob(AM))
		linkedcontroller.mobinpool += AM

/turf/simulated/floor/plasteel/reactor_pool/Exited(atom/movable/AM, direction)
	. = ..()
	if(!linkedcontroller)
		return
	if(ismob(AM))
		linkedcontroller.mobinpool -= AM

/turf/simulated/floor/plasteel/reactor_pool/ChangeTurf(turf/simulated/floor/T, defer_change = FALSE, keep_icon = TRUE, after_flags = NONE, copy_existing_baseturf = TRUE)
	QDEL_NULL(effect)
	return ..()

/turf/simulated/floor/plasteel/reactor_pool/Destroy()
	QDEL_NULL(effect)
	UnregisterSignal(src, list(COMSIG_ATOM_INITIALIZED_ON, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON))
	return ..()

/turf/simulated/floor/plasteel/reactor_pool/wall
	icon_state = "pool_wall_round"

/turf/simulated/floor/plasteel/reactor_pool/wall/ladder
	icon_state = "ladder_wall_round"

/turf/simulated/floor/plasteel/reactor_pool/wall/filter
	icon_state = "filter_wall_round"

/turf/simulated/floor/plasteel/reactor_pool/square
	icon_state = "pool_sharp_square"

/obj/structure/railing/pool_lining
	name = "pool lining"
	icon = 'icons/obj/fission/pool.dmi'
	icon_state = "poolborder"
	flags = ON_BORDER | NODECONSTRUCT | INDESTRUCTIBLE
	max_integrity = 200

/obj/structure/railing/pool_lining/get_ru_names()
	return alist(
		NOMINATIVE = "бортик бассейна",
		GENITIVE = "бортика бассейна",
		DATIVE = "бортику бассейна",
		ACCUSATIVE = "бортик бассейна",
		INSTRUMENTAL = "бортиком бассейна",
		PREPOSITIONAL = "бортике бассейна",
	)

/obj/structure/railing/pool_lining/ex_act(severity)
	if(severity == EXPLODE_HEAVY || severity == EXPLODE_DEVASTATE)
		qdel(src)

/obj/item/effect/pool_overlay
	name = "holding pool"
	desc = "вода"
	icon = 'icons/misc/beach.dmi'
	icon_state = "seadeep"
	alpha = 75
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE

/obj/item/effect/pool_overlay/get_ru_names()
	return alist(
		NOMINATIVE = "защитный бассейн",
		GENITIVE = "защитного бассейна",
		DATIVE = "защитному бассейну",
		ACCUSATIVE = "защитный бассейн",
		INSTRUMENTAL = "защитным бассейном",
		PREPOSITIONAL = "защитном бассейне",
	)

/obj/structure/railing/corner/pool_corner
	name = "pool lining"
	icon = 'icons/obj/fission/pool.dmi'
	icon_state = "bordercorner"

/obj/structure/railing/corner/pool_corner/get_ru_names()
	return alist(
		NOMINATIVE = "бортик бассейна",
		GENITIVE = "бортика бассейна",
		DATIVE = "бортику бассейна",
		ACCUSATIVE = "бортик бассейна",
		INSTRUMENTAL = "бортиком бассейна",
		PREPOSITIONAL = "бортике бассейна",
	)

/obj/structure/railing/corner/pool_corner/inner
	icon_state = "innercorner"

/obj/machinery/poolcontroller/invisible/nuclear
	srange = 6
	deep_water = TRUE

/obj/machinery/poolcontroller/invisible/nuclear/Initialize(mapload)
	var/contents_loop = linked_area
	if(!linked_area)
		contents_loop = range(srange, src)

	for(var/turf/simulated/floor/plasteel/reactor_pool/T in contents_loop)
		T.linkedcontroller = src
		linkedturfs += T
	return ..()

/obj/machinery/poolcontroller/invisible/nuclear/Destroy()
	for(var/turf/simulated/floor/plasteel/reactor_pool/W in linkedturfs)
		if(W.linkedcontroller == src)
			W.linkedcontroller = null
	return ..()

/obj/machinery/poolcontroller/invisible/nuclear/processMob()
	for(var/mob/M in mobinpool)
		if(!istype(get_turf(M), /turf/simulated/floor/plasteel/reactor_pool))
			mobinpool -= M
			continue

		M.wash_tg(CLEAN_RAD|CLEAN_WASH)

		if(isliving(M))
			var/mob/living/L = M
			L.ExtinguishMob()
			L.adjust_fire_stacks(-20) //Douse ourselves with water to avoid fire more easily

		if(ishuman(M))
			handleDrowning(M)

// MARK: Fab upgrade

/obj/item/rod_fabricator_upgrade
	name = "Nuclear Fabricator Upgrade"
	desc = "Диск с проектами, содержащий головокружительное количество чертежей и улучшений для изготовления ядерных стержней."
	icon = 'icons/obj/module.dmi'
	icon_state = "datadisk5"
	drop_sound = 'sound/items/handling/drop/disk_drop.ogg'
	pickup_sound =  'sound/items/handling/pickup/disk_pickup.ogg'

/obj/item/rod_fabricator_upgrade/get_ru_names()
	return alist(
		NOMINATIVE = "улучшение ядерного фабрикатора",
		GENITIVE = "улучшения ядерного фабрикатора",
		DATIVE = "улучшению ядерного фабрикатора",
		ACCUSATIVE = "улучшение ядерного фабрикатора",
		INSTRUMENTAL = "улучшением ядерного фабрикатора",
		PREPOSITIONAL = "улучшении ядерного фабрикатора",
	)

// MARK: Chamber Doors

/obj/effect/temp_visual/chamber_closing
	icon = 'icons/obj/fission/reactor_chamber.dmi'
	icon_state = "doors_closing"
	duration = 0.7 SECONDS
	layer = ABOVE_ALL_MOB_LAYER + 0.03
