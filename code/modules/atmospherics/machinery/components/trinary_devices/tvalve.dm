#define TVALVE_STATE_STRAIGHT 0
#define TVALVE_STATE_SIDE 1

/obj/machinery/atmospherics/components/trinary/tvalve
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/tvalve.dmi'
	icon_state = "map_tvalve0"

	name = "manual switching valve"
	desc = "A pipe valve."

	can_unwrench = TRUE

	var/state = TVALVE_STATE_STRAIGHT

	var/switching = FALSE

/obj/machinery/atmospherics/components/trinary/tvalve/bypass
	icon_state = "map_tvalve1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/flipped
	icon_state = "map_tvalvem0"
	flipped = 1

/obj/machinery/atmospherics/components/trinary/tvalve/flipped/bypass
	icon_state = "map_tvalvem1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/examine(mob/user)
	. = ..()
	. += span_notice("Click this to toggle the mode. The direction with the dot is where the gas will flow to. The gas flows from the opposite side or the one with the uninterrupted line.")

/obj/machinery/atmospherics/components/trinary/tvalve/update_icon_nopipes(animation = FALSE)
	var/flipstate = flipped ? "m" : ""
	var/layer_suffix = set_overlay_offset(piping_layer)
	if(animation)
		flick("tvalve[flipstate][state][!state]-[layer_suffix]", src)
	icon_state = "tvalve[flipstate][state]-[layer_suffix]"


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
	icon = 'icons/obj/pipes_and_stuff/atmospherics/atmos/digital_tvalve.dmi'

/obj/machinery/atmospherics/components/binary/valve/digital/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/usb_port, typecacheof(list(/obj/item/circuit_component/digital_tvalve), only_root_path = TRUE))

/obj/machinery/atmospherics/components/trinary/tvalve/digital/update_icon_nopipes(animation = FALSE)
	var/flipstate = flipped ? "m" : ""
	var/layer_suffix = set_overlay_offset(piping_layer)
	if(!powered())
		icon_state = "tvalve[flipstate]nopower-[layer_suffix]"
		return
	return ..(animation)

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
	icon_state = "map_tvalve1"
	state = TVALVE_STATE_SIDE

/obj/machinery/atmospherics/components/trinary/tvalve/digital/flipped
	icon_state = "map_tvalvem0"
	flipped = TRUE

/obj/machinery/atmospherics/components/trinary/tvalve/digital/flipped/bypass
	icon_state = "map_tvalvem1"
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
