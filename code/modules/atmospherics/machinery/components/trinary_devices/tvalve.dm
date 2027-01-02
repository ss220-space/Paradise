#define TVALVE_STATE_STRAIGHT 0
#define TVALVE_STATE_SIDE 1

/obj/machinery/atmospherics/components/trinary/tvalve
	icon_state = "map_mtvalve0"
	pipe_state = "tvalve"

	name = "manual switching valve"
	desc = "A pipe valve."

	can_unwrench = TRUE
	construction_type = /obj/item/pipe/trinary/flippable
	custom_reconcilation = TRUE
	/// Type of valve (manual or digital), used to set the icon of the component in update_icon_nopipes()
	var/valve_type = MANUAL_VALVE

	var/state = TVALVE_STATE_STRAIGHT

	var/switching = FALSE

/obj/machinery/atmospherics/components/trinary/tvalve/bypass
	icon_state = "map_mtvalve1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/flipped
	icon_state = "map_mtvalvem0"
	flipped = 1

/obj/machinery/atmospherics/components/trinary/tvalve/flipped/bypass
	icon_state = "map_mtvalvem1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/examine(mob/user)
	. = ..()
	. += span_notice("Click this to toggle the mode. The direction with the dot is where the gas will flow to. The gas flows from the opposite side or the one with the uninterrupted line.")

/obj/machinery/atmospherics/components/trinary/tvalve/update_icon_nopipes(animation = FALSE)
	var/flipstate = flipped ? "m" : ""
	if(animation)
		var/mutable_appearance/center = mutable_appearance(icon, "[valve_type]tvalve[flipstate][state][!state]")
		center.dir = dir
		PIPING_LAYER_DOUBLE_SHIFT(center, piping_layer)
		flick_overlay_view(center, 1 SECONDS)
	icon_state = ""

/obj/machinery/atmospherics/components/trinary/tvalve/update_overlays()
	. = ..()
	var/flipstate = flipped ? "m" : ""
	var/mutable_appearance/center = mutable_appearance(icon, "[valve_type]tvalve[flipstate][state]")
	PIPING_LAYER_DOUBLE_SHIFT(center, piping_layer)
	. += center

/obj/machinery/atmospherics/components/trinary/tvalve/proc/switch_side()
	if(state == TVALVE_STATE_STRAIGHT)
		go_to_side()
	else
		go_straight()
	SEND_SIGNAL(src, COMSIG_TVALVE_SET_STATE, state)

/obj/machinery/atmospherics/components/trinary/tvalve/proc/go_to_side()
	if(state == TVALVE_STATE_SIDE)
		return FALSE
	state = TVALVE_STATE_SIDE
	update_icon(UPDATE_ICON_STATE)
	reconcile_after_switch()
	investigate_log("was set to side by [usr ? key_name_log(usr) : "a remote signal"]", INVESTIGATE_ATMOS)
	return TRUE

/obj/machinery/atmospherics/components/trinary/tvalve/proc/go_straight()
	if(state == TVALVE_STATE_STRAIGHT)
		return FALSE
	state = TVALVE_STATE_STRAIGHT
	update_icon(UPDATE_ICON_STATE)
	reconcile_after_switch()
	investigate_log("was set to straight by [usr ? key_name_log(usr) : "a remote signal"]", INVESTIGATE_ATMOS)
	return TRUE

/obj/machinery/atmospherics/components/trinary/tvalve/return_pipenets_for_reconcilation(datum/pipeline/requester)
	. = list()
	if(!state)
		if(requester != parents[2]) // otherwise dc'd side connects to both other sides!
			. |= parents[1]
			. |= parents[3]
	else
		if(requester != parents[3])
			. |= parents[1]
			. |= parents[2]

/obj/machinery/atmospherics/components/trinary/tvalve/proc/reconcile_after_switch()
	update_parents()
	var/datum/pipeline/parent1 = parents[1]
	if(parent1)
		parent1.reconcile_air()

/obj/machinery/atmospherics/components/trinary/tvalve/attack_ai(mob/user)
	return

/obj/machinery/atmospherics/components/trinary/tvalve/attack_ghost(mob/user)
	if(user.can_advanced_admin_interact())
		return attack_hand(user)

/obj/machinery/atmospherics/components/trinary/tvalve/attack_ai(mob/user)
	return

/obj/machinery/atmospherics/components/trinary/tvalve/attack_ghost(mob/user)
	if(user.can_advanced_admin_interact())
		return attack_hand(user)

/obj/machinery/atmospherics/components/trinary/tvalve/attack_hand(mob/user)
	add_fingerprint(usr)
	if(switching)
		return
	switching = TRUE
	update_icon_nopipes(TRUE)
	addtimer(CALLBACK(src, PROC_REF(finish_interact)), 1 SECONDS)

/obj/machinery/atmospherics/components/trinary/tvalve/proc/finish_interact()
	switching = FALSE
	switch_side()

/obj/machinery/atmospherics/components/trinary/tvalve/bypass
	icon_state = "map_tvalve1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/flipped
	icon_state = "map_tvalvem0"
	flipped = TRUE

/obj/machinery/atmospherics/components/trinary/tvalve/flipped/bypass
	icon_state = "map_tvalvem1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/digital		// can be controlled by AI
	name = "digital switching valve"
	desc = "A digitally controlled valve."
	valve_type = DIGITAL_VALVE
	icon_state = "map_dtvalve0"
	pipe_state = "dtvalve"

/obj/machinery/atmospherics/components/binary/valve/digital/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/usb_port, typecacheof(list(/obj/item/circuit_component/digital_tvalve), only_root_path = TRUE))

/obj/machinery/atmospherics/components/trinary/tvalve/digital/update_overlays()
	if(!powered())
		var/flipstate = flipped ? "m" : ""
		var/mutable_appearance/center = mutable_appearance(icon, "dtvalve[flipstate]nopower")
		PIPING_LAYER_DOUBLE_SHIFT(center, piping_layer)
		. += center
		return
	return ..()

/obj/machinery/atmospherics/components/trinary/tvalve/digital/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/atmospherics/components/trinary/tvalve/digital/attack_hand(mob/user)
	if(!powered())
		return
	if(!allowed(user) && !user.can_advanced_admin_interact())
		to_chat(user, span_alert("Access denied."))
		return
	..()

/obj/machinery/atmospherics/components/trinary/tvalve/digital/bypass
	icon_state = "map_dtvalve1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/digital/flipped
	icon_state = "map_dtvalvem0"
	flipped = TRUE

/obj/machinery/atmospherics/components/trinary/tvalve/digital/flipped/bypass
	icon_state = "map_dtvalvem1"
	state = TVALVE_STATE_SIDE

/obj/item/circuit_component/digital_tvalve
	display_name = "Цифровой тринарный клапан"
	desc = "Интерфейс для связи с цифровым тринарным клапаном."

	var/obj/machinery/atmospherics/components/trinary/tvalve/digital/attached_tvalve

	var/datum/port/input/go_straight
	var/datum/port/input/go_side
	var/datum/port/input/toggle

	var/datum/port/output/is_side
	var/datum/port/output/went_straight
	var/datum/port/output/went_side

/obj/item/circuit_component/digital_tvalve/Destroy()
	if(attached_tvalve)
		unregister_usb_parent(attached_tvalve)
	go_straight = null
	go_side = null
	toggle = null
	is_side = null
	went_straight = null
	went_side = null
	return ..()

/obj/item/circuit_component/digital_tvalve/populate_ports()
	go_straight = add_input_port("Прямой режим", PORT_TYPE_SIGNAL)
	go_side = add_input_port("Боковой режим", PORT_TYPE_SIGNAL)
	toggle = add_input_port("Переключить", PORT_TYPE_SIGNAL)

	is_side = add_output_port("Боковой режим", PORT_TYPE_BOOLEAN)
	went_straight = add_output_port("Перешёл в прямой", PORT_TYPE_SIGNAL)
	went_side = add_output_port("Перешёл в боковой", PORT_TYPE_SIGNAL)

/obj/item/circuit_component/digital_tvalve/register_usb_parent(atom/movable/shell)
	. = ..()
	if(!istype(shell, /obj/machinery/atmospherics/components/trinary/tvalve/digital))
		return

	attached_tvalve = shell
	RegisterSignal(attached_tvalve, COMSIG_TVALVE_SET_STATE, PROC_REF(handle_tvalve_toggled))

/obj/item/circuit_component/digital_tvalve/unregister_usb_parent(atom/movable/shell)
	UnregisterSignal(attached_tvalve, COMSIG_TVALVE_SET_STATE)
	attached_tvalve = null
	return ..()

/obj/item/circuit_component/digital_tvalve/proc/handle_tvalve_toggled(datum/source, new_state)
	SIGNAL_HANDLER
	var/side = (new_state == TVALVE_STATE_SIDE)
	is_side.set_output(side)
	if(side)
		went_side.set_output(COMPONENT_SIGNAL)
	else
		went_straight.set_output(COMPONENT_SIGNAL)

/obj/item/circuit_component/digital_tvalve/input_received(datum/port/input/port)

	if(!attached_tvalve)
		return

	if(COMPONENT_TRIGGERED_BY(go_straight, port) && attached_tvalve.state != TVALVE_STATE_STRAIGHT)
		attached_tvalve.go_straight()
	if(COMPONENT_TRIGGERED_BY(go_side, port) && attached_tvalve.state != TVALVE_STATE_SIDE)
		attached_tvalve.go_to_side()
	if(COMPONENT_TRIGGERED_BY(toggle, port))
		attached_tvalve.switch_side()

#undef TVALVE_STATE_STRAIGHT
#undef TVALVE_STATE_SIDE
